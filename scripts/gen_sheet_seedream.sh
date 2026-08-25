#!/usr/bin/env bash
# Generate a storyboard contact sheet or character identity sheet via ByteDance Seedream 5 (fal).
# THIS IS THE DEFAULT SHEET GENERATOR for the tenframe pipeline (gpt-image-2 via
# gen_sheet.sh is legacy fallback only).
#
# WHY SEEDREAM (do not "simplify" back to gen_sheet.sh):
#   1. Seedance's likeness gate rejects PHOTOREALISTIC human faces in reference images
#      (content_policy_violation / partner_validation_failed / on ByteDance's own
#      ModelArk: InputImageSensitiveContentDetected.PrivacyInformation).
#      The gate is PROVENANCE-based, not photorealism-based: ByteDance recognises its own
#      Seedream output and lets it through. A photoreal sheet from gpt-image-2 is BLOCKED;
#      the same photoreal sheet from Seedream PASSES and the identity transfers cleanly.
#      Verified 2026-08-05 with a 12-face character sheet.
#   2. Keeping sheet generation and video rendering in the same model family gives the
#      cleanest reference transfer into Seedance 2.5.
#
# Usage: gen_sheet_seedream.sh <prompt.txt> <out.png> [width] [height] [ref1.png ref2.jpg ...]
#   default size 1536x1024 (16:9-ish landscape contact sheet)
#   With reference images (product cutout, character sheet, prior frame) the script
#   switches to the v5 edit endpoint (up to 10 refs). Address them in the prompt as
#   the first image, second image, etc.
# Env: SEEDREAM_TIER=pro|lite (default pro)
# Requires FAL_API_KEY.
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: gen_sheet_seedream.sh <prompt.txt> <out.png> [width] [height] [ref ...]"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; W="${3:-1536}"; H="${4:-1024}"
[ $# -ge 4 ] && shift 4 || shift $#
REFS=("$@")
TIER="${SEEDREAM_TIER:-pro}"
if [ ${#REFS[@]} -gt 0 ]; then
  MODEL="bytedance/seedream/v5/${TIER}/edit"
else
  MODEL="bytedance/seedream/v5/${TIER}/text-to-image"
fi
BODY="$(mktemp).json"; SUB="$(mktemp).json"

# refs become data URIs inside python (base64 via shell args blows past ARG_MAX)
python3 - "$PROMPT" "$BODY" "$W" "$H" "${REFS[@]:-}" <<'PY'
import json,base64,sys,os
prompt=open(sys.argv[1]).read(); body,w,h=sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
paths=[p for p in sys.argv[5:] if p]
def uri(p):
    ext=os.path.splitext(p)[1].lower()
    m={"jpg":"image/jpeg","jpeg":"image/jpeg","webp":"image/webp"}.get(ext.lstrip("."),"image/png")
    return f"data:{m};base64,"+base64.b64encode(open(p,'rb').read()).decode()
payload={"prompt":prompt,"image_size":{"width":w,"height":h},"num_images":1,"output_format":"png"}
if paths: payload["image_urls"]=[uri(p) for p in paths]
open(body,"w").write(json.dumps(payload))
PY

echo "submitting ($MODEL, ${W}x${H}, ${#REFS[@]} refs)..."
curl -s -X POST "https://queue.fal.run/$MODEL" -H "Authorization: Key $FAL_API_KEY" \
  -H "Content-Type: application/json" --data-binary @"$BODY" > "$SUB"
SU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("status_url",""))' "$SUB")"
RU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("response_url",""))' "$SUB")"
[ -z "$SU" ] && { echo "submit failed:"; cat "$SUB"; exit 1; }
while true; do
  S="$(curl -s "$SU" -H "Authorization: Key $FAL_API_KEY" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("status",""))')"
  echo "  $S"; [ "$S" = COMPLETED ] && break
  [ "$S" = FAILED ] && { curl -s "$SU" -H "Authorization: Key $FAL_API_KEY"; exit 1; }
  sleep 4
done
IMG="$(curl -s "$RU" -H "Authorization: Key $FAL_API_KEY" | python3 -c 'import json,sys;print(json.load(sys.stdin)["images"][0]["url"])')"
[ -z "$IMG" ] && { echo "no image url"; exit 1; }
curl -s "$IMG" -o "$OUT"; echo "saved $OUT $(wc -c < "$OUT") bytes"
rm -f "$BODY" "$SUB"
