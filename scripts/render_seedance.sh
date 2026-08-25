#!/usr/bin/env bash
# Render one Seedance clip on fal (reference-to-video). Default model: Seedance 2.5.
# Usage: render_seedance.sh <prompt.txt> <out.mp4> <duration> <aspect> <ref ...>
#   duration: 4-30 seconds on 2.5 (single pass; no stitching needed up to 30s).
#             4-15 on the 2.0 tiers.
#   aspect:   9:16 | 16:9 | 4:3 | 3:4 | 1:1 | 21:9 | auto
#   refs:     any mix of files, routed by extension —
#               images (.png .jpg .jpeg .webp .gif .avif) -> image_urls
#               video  (.mp4 .mov .webm)                  -> video_urls
#               audio  (.mp3 .wav .m4a)                   -> audio_urls
#             Address them in the prompt as [Image1], [Video1], [Audio1], ...
#             numbered per-type in the order given. (2.0 legacy grammar was @Image1.)
# Env: TENFRAME_TIER=2.5|fast|legacy (default 2.5)
#        2.5    -> bytedance/seedance-2.5/reference-to-video (4-30s, 480p/720p)
#        fast   -> bytedance/seedance-2.0/fast/reference-to-video (cheap test tier)
#        legacy -> bytedance/seedance-2.0/reference-to-video
#      TENFRAME_RES=480p|720p (default 720p; 1080p exists only on 2.0 legacy)
#      TENFRAME_AUDIO=false to disable generated audio (2.5 generates joint AV;
#        keep it on unless the cut is music-driven in post)
# Requires FAL_API_KEY.
#
# NOTE: references are sent as data URIs built from files inside python — NOT as
# shell args — because base64 of a 2MB image blows past ARG_MAX. Do not "simplify" this.
set -euo pipefail
[ $# -lt 5 ] && { echo "usage: render_seedance.sh <prompt.txt> <out.mp4> <duration> <aspect> <ref ...>"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; DUR="$3"; AR="$4"; shift 4
TIER="${TENFRAME_TIER:-2.5}"; RES="${TENFRAME_RES:-720p}"
case "$TIER" in
  fast)   MODEL="bytedance/seedance-2.0/fast/reference-to-video";;
  legacy) MODEL="bytedance/seedance-2.0/reference-to-video";;
  *)      MODEL="bytedance/seedance-2.5/reference-to-video";;
esac
BODY="$(mktemp).json"; SUB="$(mktemp).json"
python3 - "$PROMPT" "$BODY" "$RES" "$DUR" "$AR" "$@" <<'PY'
import json,base64,sys,os
prompt=open(sys.argv[1]).read(); body,res,dur,ar=sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5]; paths=sys.argv[6:]
ga = os.environ.get("TENFRAME_AUDIO","true").strip().lower() != "false"
MIME={".png":"image/png",".jpg":"image/jpeg",".jpeg":"image/jpeg",".webp":"image/webp",
      ".gif":"image/gif",".avif":"image/avif",".mp4":"video/mp4",".mov":"video/quicktime",
      ".webm":"video/webm",".mp3":"audio/mpeg",".wav":"audio/wav",".m4a":"audio/mp4"}
def uri(p):
    ext=os.path.splitext(p)[1].lower()
    m=MIME.get(ext)
    if not m: sys.exit(f"unsupported reference type: {p}")
    return m, f"data:{m};base64,"+base64.b64encode(open(p,'rb').read()).decode()
imgs,vids,auds=[],[],[]
for p in paths:
    m,u=uri(p)
    (imgs if m.startswith("image") else vids if m.startswith("video") else auds).append(u)
payload={"prompt":prompt,"resolution":res,"duration":str(dur),"aspect_ratio":ar,"generate_audio":ga}
if imgs: payload["image_urls"]=imgs
if vids: payload["video_urls"]=vids
if auds: payload["audio_urls"]=auds
open(body,"w").write(json.dumps(payload))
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
