#!/usr/bin/env bash
# Image-to-video with a SINGLE start frame and NO tail lock — the model invents the geometry it
# travels into. This is the opposite trade from render_i2v_kling.sh: you get real parallax and
# threshold-crossing (a walkthrough) and you accept hallucination risk. Always QC mid-frames.
#
# Usage: render_i2v_travel.sh <prompt.txt> <out.mp4> <start.png> [seconds]
# Env: TRAVEL_MODEL (default fal-ai/kling-video/o1/image-to-video)
#      TRAVEL_START_KEY (default start_image_url)   CFG (default 0.5)
#      TRAVEL_DURATION  verbatim duration value when the model wants its own format
#                       (Kling: "5"/"10"; Veo 3.1: "4s"/"6s"/"8s")
set -euo pipefail
[ $# -lt 3 ] && { echo "usage: render_i2v_travel.sh <prompt.txt> <out.mp4> <start.png> [secs]"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; START="$3"; SECS="${4:-5}"
mkdir -p "$(dirname "$OUT")"
MODEL="${TRAVEL_MODEL:-fal-ai/kling-video/o1/image-to-video}"
BODY="$(mktemp).json"; SUB="$(mktemp).json"
python3 - "$PROMPT" "$START" "$SECS" "$BODY" <<'PY'
import json, base64, sys, mimetypes, os
prompt, start, secs, out = sys.argv[1:5]
def uri(p):
    m = mimetypes.guess_type(p)[0] or "image/png"
    return f"data:{m};base64," + base64.b64encode(open(p, "rb").read()).decode()
SK = os.environ.get("TRAVEL_START_KEY", "start_image_url")
payload = {
    "prompt": open(prompt).read(),
    SK: uri(start),
    # Kling wants "5"/"10"; Veo wants "4s"/"6s"/"8s". TRAVEL_DURATION overrides verbatim.
    "duration": os.environ.get("TRAVEL_DURATION") or ("10" if int(float(secs)) >= 8 else "5"),
    "cfg_scale": float(os.environ.get("CFG", "0.5")),
    # architecture negative, not the product-ad one
    "negative_prompt": ("warping walls, bending straight lines, morphing furniture, changing decor, "
                        "extra furniture, rooms that change shape, people, pets, text, watermark, "
                        "camera shake, lighting change, flicker"),
}
json.dump(payload, open(out, "w"))
PY
echo "submitting ($MODEL, ${SECS}s, SINGLE frame — generative travel)..."
curl -s -X POST "https://queue.fal.run/$MODEL" -H "Authorization: Key $FAL_API_KEY" \
  -H "Content-Type: application/json" --data-binary @"$BODY" > "$SUB"
STATUS_URL="$(python3 -c "import json,sys;print(json.load(open('$SUB')).get('status_url',''))")"
RESP_URL="$(python3 -c "import json,sys;print(json.load(open('$SUB')).get('response_url',''))")"
[ -z "$STATUS_URL" ] && { echo "submit failed:"; cat "$SUB"; exit 2; }
for i in $(seq 1 120); do
  S="$(curl -s -H "Authorization: Key $FAL_API_KEY" "$STATUS_URL" | python3 -c "import json,sys;print(json.load(sys.stdin).get('status',''))")"
  [ "$S" = "COMPLETED" ] && break
  [ "$S" = "FAILED" ] && { echo "render FAILED"; curl -s -H "Authorization: Key $FAL_API_KEY" "$STATUS_URL"; exit 3; }
  sleep 5
done
URL="$(curl -s -H "Authorization: Key $FAL_API_KEY" "$RESP_URL" | python3 -c "import json,sys;d=json.load(sys.stdin);print(d.get('video',{}).get('url',''))")"
[ -z "$URL" ] && { echo "no video url"; curl -s -H "Authorization: Key $FAL_API_KEY" "$RESP_URL"; exit 4; }
curl -sL "$URL" -o "$OUT"
echo "saved $OUT"
