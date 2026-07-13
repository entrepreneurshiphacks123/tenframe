#!/usr/bin/env bash
# Subtle, identity-locked face retouch via gpt-image-2 edits.
# Crops the source frame to a head-and-shoulders portrait, then retouches.
# Usage: retouch.sh <frame.jpg> <out.png> <prompt.txt> [crop_geom]
#   crop_geom defaults to 900:1200:140:200 (W:H:X:Y) tuned for a 1080x1920 phone-cam frame.
#   For teeth-showing expressions (smile/laugh) use prompts/mouth_lock.txt to preserve the smile.
# Requires OPENAI_API_KEY (or fetch inline: $(security find-generic-password -s OPENAI_API_KEY -w)).
set -euo pipefail
[ $# -lt 3 ] && { echo "usage: retouch.sh <frame> <out.png> <prompt.txt> [crop_geom]"; exit 1; }
: "${OPENAI_API_KEY:?export OPENAI_API_KEY first}"
FRAME="$1"; OUT="$2"; PROMPT="$3"; GEOM="${4:-900:1200:140:200}"
TMPC="$(mktemp).png"; TMPJ="$(mktemp).json"
ffmpeg -y -i "$FRAME" -vf "crop=$GEOM,scale=1024:1536" "$TMPC" 2>/dev/null
curl -s https://api.openai.com/v1/images/edits \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -F model=gpt-image-2 -F "image[]=@$TMPC" \
  -F size=1024x1536 -F quality=high -F prompt="$(cat "$PROMPT")" -o "$TMPJ"
python3 - "$OUT" "$TMPJ" <<'PY'
import json,base64,sys
out,resp=sys.argv[1],sys.argv[2]; d=json.load(open(resp))
if "data" not in d: sys.exit("error: "+json.dumps(d)[:400])
open(out,"wb").write(base64.b64decode(d["data"][0]["b64_json"])); print("saved",out)
PY
rm -f "$TMPC" "$TMPJ"
