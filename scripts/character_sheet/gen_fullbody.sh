#!/usr/bin/env bash
# Generate a full-body turnaround (front/3-4/side/back) from a real-face reference.
# Front is generated first, then used as the wardrobe/build continuity reference for the others.
# Recolor wardrobe pieces with a targeted recolor pass if the model anchors on the wrong color
# (gpt-image tends to copy the reference shirt color onto the pants — recolor fixes it reliably).
# Usage: gen_fullbody.sh <face_ref.png> <out_dir> "<BUILD/wardrobe one-liner>"
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: gen_fullbody.sh <face_ref.png> <out_dir> [\"build/wardrobe\"]"; exit 1; }
: "${OPENAI_API_KEY:?export OPENAI_API_KEY first}"
REF="$1"; OUT="$2"; SPEC="${3:-an average-build adult, black tee, grey joggers, white sneakers}"
mkdir -p "$OUT"
edit () { # <prompt> <out.png> <ref1> [ref2]
  local p="$1" o="$2" r1="$3" r2="${4:-}"; local args=(-F "image[]=@$r1"); [ -n "$r2" ] && args+=(-F "image[]=@$r2")
  curl -s https://api.openai.com/v1/images/edits -H "Authorization: Bearer $OPENAI_API_KEY" \
    -F model=gpt-image-2 "${args[@]}" -F size=1024x1536 -F quality=high -F prompt="$p" -o /tmp/_fb.json
  python3 - "$o" <<PY
import json,base64,sys
d=json.load(open("/tmp/_fb.json"))
if "data" not in d: sys.exit("err: "+json.dumps(d)[:300])
open(sys.argv[1],"wb").write(base64.b64decode(d["data"][0]["b64_json"])); print("saved",sys.argv[1])
PY
}
COMMON="Plain seamless light-grey studio background, soft even lighting, contact shadow under feet. Photorealistic, ENTIRE figure head to feet in frame with headroom above and floor below. No text, no props, no other people."
edit "Full-body standing studio photo of THIS exact man — match face, hair, beard, skin tone exactly to the reference; unmistakably the same person. $SPEC. Front view, standing straight, arms relaxed at sides. $COMMON" "$OUT/front.png" "$REF"
for spec in "tq:Turned three-quarters toward his left (3/4 view), face visible." \
            "side:Full side profile, 90 degrees, facing left." \
            "back:Viewed from behind (back view), facing away."; do
  name="${spec%%:*}"; ang="${spec#*:}"
  edit "Full-body standing studio photo of THIS exact man — match face, hair, build, and OUTFIT exactly to the references ($SPEC). $ang Arms relaxed at sides. Same person, same wardrobe colors, same build. $COMMON" "$OUT/$name.png" "$OUT/front.png" "$REF"
done
echo "full-body turnaround in $OUT  (front, tq, side, back)"
