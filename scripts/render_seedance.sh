#!/usr/bin/env bash
# Render one Seedance 2.0 clip on fal (reference-to-video).
# Usage: render_seedance.sh <prompt.txt> <out.mp4> <duration> <aspect> <ref.(png|jpg)> [ref2 ...]
#   duration: 4-15 (seconds, per clip)   aspect: 9:16 | 16:9 | 1:1 | 4:3 | 21:9
#   refs are referenced in the prompt as @Image1, @Image2, ... in the order given.
# Env: TENFRAME_TIER=fast|standard (default fast)   TENFRAME_RES=720p|1080p|480p (default 720p)
# Requires FAL_API_KEY.
#
# NOTE: image references are sent as data URIs built from files inside python — NOT as
# shell args — because base64 of a 2MB image blows past ARG_MAX. Do not "simplify" this.
set -euo pipefail
[ $# -lt 5 ] && { echo "usage: render_seedance.sh <prompt.txt> <out.mp4> <duration> <aspect> <ref ...>"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; DUR="$3"; AR="$4"; shift 4
TIER="${TENFRAME_TIER:-fast}"; RES="${TENFRAME_RES:-720p}"
case "$TIER" in
  fast) MODEL="bytedance/seedance-2.0/fast/reference-to-video";;
  *)    MODEL="bytedance/seedance-2.0/reference-to-video";;
esac
BODY="$(mktemp).json"; SUB="$(mktemp).json"
python3 - "$PROMPT" "$BODY" "$RES" "$DUR" "$AR" "$@" <<'PY'
import json,base64,sys,os
prompt=open(sys.argv[1]).read(); body,res,dur,ar=sys.argv[2],sys.argv[3],int(sys.argv[4]),sys.argv[5]; paths=sys.argv[6:]
ga = os.environ.get("TENFRAME_AUDIO","true").strip().lower() != "false"   # ambient foley on by default; set TENFRAME_AUDIO=false for music-driven cuts
def uri(p):
    m="image/jpeg" if p.lower().endswith((".jpg",".jpeg")) else "image/png"
    return f"data:{m};base64,"+base64.b64encode(open(p,'rb').read()).decode()
open(body,"w").write(json.dumps({"prompt":prompt,"image_urls":[uri(p) for p in paths],
  "resolution":res,"duration":dur,"aspect_ratio":ar,"generate_audio":ga}))
PY
echo "submitting ($MODEL, ${DUR}s, $AR, $RES)..."
curl -s -X POST "https://queue.fal.run/$MODEL" -H "Authorization: Key $FAL_API_KEY" -H "Content-Type: application/json" --data-binary @"$BODY" > "$SUB"
SU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("status_url",""))' "$SUB")"
RU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("response_url",""))' "$SUB")"
[ -z "$SU" ] && { echo "submit failed:"; cat "$SUB"; exit 1; }
while true; do
  S="$(curl -s "$SU" -H "Authorization: Key $FAL_API_KEY" | python3 -c 'import json,sys;print(json.loads(sys.stdin.read()).get("status",""))')"
  echo "  $S"; [ "$S" = COMPLETED ] && break
  [ "$S" = FAILED ] && { curl -s "$SU" -H "Authorization: Key $FAL_API_KEY"; exit 1; }
  sleep 6
done
VURL="$(curl -s "$RU" -H "Authorization: Key $FAL_API_KEY" | python3 -c '
import json,sys
d=json.loads(sys.stdin.read())
def find(o):
    if isinstance(o,dict):
        if isinstance(o.get("url"),str) and ".mp4" in o["url"]: return o["url"]
        for v in o.values():
            r=find(v)
            if r: return r
    if isinstance(o,list):
        for v in o:
            r=find(v)
            if r: return r
    return ""
print(find(d))')"
[ -z "$VURL" ] && { echo "no video url — raw response:"; curl -s "$RU" -H "Authorization: Key $FAL_API_KEY" | head -c 400; echo; exit 1; }
curl -s "$VURL" -o "$OUT"; echo "saved $OUT"
rm -f "$BODY" "$SUB"
