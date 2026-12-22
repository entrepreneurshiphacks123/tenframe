#!/usr/bin/env bash
# Image-to-video with a TAIL FRAME, on Kling.  The generated motion CONVERGES on the end image, so the
# clip animates INTO a designed composition instead of panning across it.
# Usage: render_i2v_endframe.sh <prompt.txt> <out.mp4> <start.png> <end.png> [seconds]
# Env: TENFRAME_RES=480p|720p|1080p (default 480p)
#
# WHY THIS EXISTS: moving a camera over a finished poster is a slideshow. Passing the poster
# as end_image_url makes the model assemble the frame, which is what reads as motion design.
set -euo pipefail
[ $# -lt 4 ] && { echo "usage: render_i2v_endframe.sh <prompt.txt> <out.mp4> <start.png> <end.png> [secs]"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; START="$3"; END="$4"; SECS="${5:-6}"
mkdir -p "$(dirname "$OUT")"
RES="${TENFRAME_RES:-n/a}"  # Kling has no resolution param
MODEL="${KLING_MODEL:-fal-ai/kling-video/v2.5-turbo/pro/image-to-video}"
BODY="$(mktemp).json"; SUB="$(mktemp).json"
# payload written by python, never via shell args: base64 of a 2MB image blows past ARG_MAX
python3 - "$PROMPT" "$START" "$END" "$SECS" "$RES" "$BODY" <<'PY'
import json,base64,sys,mimetypes
prompt,start,end,secs,res,out = sys.argv[1:7]
def uri(p):
    m = mimetypes.guess_type(p)[0] or "image/png"
    return f"data:{m};base64," + base64.b64encode(open(p,'rb').read()).decode()
# Kling takes tail_image_url (not end_image_url) and only accepts 5 or 10 second durations.
# It has no resolution parameter. cfg_scale trades prompt adherence against motion freedom;
# 0.5 keeps the assembly readable without freezing the frame.
import os
# Kling O1 names the keyframe fields start_image_url/end_image_url; v2.5 uses image_url/tail_image_url.
SK = os.environ.get("KLING_START_KEY", "image_url")
EK = os.environ.get("KLING_END_KEY", "tail_image_url")
payload = {
    "prompt": open(prompt).read(),
    SK: uri(start),
    EK: uri(end),
    "duration": "10" if int(float(secs)) >= 8 else "5",
    "cfg_scale": 0.5,
    "negative_prompt": "stretched product, elongated bottle, thin distorted bottle, uneven scaling, squashed proportions, new text, extra lettering, watermark, distorted product label, warped faces, blur, morphing artifacts",
}
json.dump(payload, open(out,"w"))
PY
echo "submitting ($MODEL, ${SECS}s, tail-frame locked)..."
curl -s -X POST "https://queue.fal.run/$MODEL" -H "Authorization: Key $FAL_API_KEY" \
  -H "Content-Type: application/json" --data-binary @"$BODY" > "$SUB"
# Use the status/response URLs fal RETURNS. Do NOT rebuild them from the model id: fal drops
# the sub-path, so ".../seedance-2.5/image-to-video/requests/<id>" 404s while
# ".../seedance-2.5/requests/<id>" is correct. Constructing them by hand silently breaks polling.
RID="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("request_id",""))' "$SUB")"
STATUS_URL="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("status_url",""))' "$SUB")"
RESP_URL="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("response_url",""))' "$SUB")"
[ -z "$RID" ] && { echo "no request_id — raw:"; head -c 700 "$SUB"; exit 1; }
ST="$(mktemp).json"; RJ="$(mktemp).json"
for _ in $(seq 1 160); do
  curl -s "$STATUS_URL" -H "Authorization: Key $FAL_API_KEY" > "$ST"
  S="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("status",""))' "$ST" 2>/dev/null || echo "")"
  echo "  ${S:-...}"; [ "$S" = "COMPLETED" ] && break
  [ "$S" = "FAILED" ] && { cat "$ST"; exit 1; }; sleep 6
done
curl -s "$RESP_URL" -H "Authorization: Key $FAL_API_KEY" > "$RJ"
URL="$(python3 -c '
import json,sys
d=json.load(open(sys.argv[1])); v=d.get("video") or {}
print(v.get("url") or "")' "$RJ")"
[ -z "$URL" ] && { echo "no video url — raw:"; head -c 700 "$RJ"; exit 1; }
curl -s -L "$URL" -o "$OUT"; echo "saved $OUT"
rm -f "$BODY" "$SUB" "$ST" "$RJ"
