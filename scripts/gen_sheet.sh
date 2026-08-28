#!/usr/bin/env bash
# Generate a storyboard contact sheet PNG via OpenAI gpt-image-2.
# Usage: gen_sheet.sh <prompt.txt> <out.png> [size] [quality] [reference.png ...]
#   size:    1536x1024 (default, landscape) | 1024x1536 (portrait, use for 9:16 boards) | 1024x1024
#   quality: high (default) | medium | low
#   A LANDSCAPE board cannot hold a tall stack of panels: it silently crops to the first
#   panel or two. Match the board's shape to the layout you asked for.
#   References (real product photo / founder photo) are passed via /v1/images/edits so
#   the product/person is the REAL one, not invented. Requires OPENAI_API_KEY.
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: gen_sheet.sh <prompt.txt> <out.png> [ref ...]"; exit 1; }
: "${OPENAI_API_KEY:?export OPENAI_API_KEY first}"
PROMPT="$1"; OUT="$2"; SIZE="${3:-1536x1024}"; Q="${4:-high}"
[ $# -ge 4 ] && shift 4 || shift $#
TMP="$(mktemp).json"
if [ $# -gt 0 ]; then
  args=(); for img in "$@"; do args+=(-F "image[]=@$img"); done
  curl -s https://api.openai.com/v1/images/edits \
    -H "Authorization: Bearer $OPENAI_API_KEY" \
    -F model=gpt-image-2 "${args[@]}" -F size="$SIZE" -F quality="$Q" \
    -F prompt="$(cat "$PROMPT")" -o "$TMP"
else
  curl -s https://api.openai.com/v1/images/generations \
    -H "Authorization: Bearer $OPENAI_API_KEY" -H "Content-Type: application/json" \
    -d "$(python3 -c 'import json,sys;print(json.dumps({"model":"gpt-image-2","prompt":open(sys.argv[1]).read(),"size":sys.argv[2],"quality":sys.argv[3],"n":1}))' "$PROMPT" "$SIZE" "$Q")" -o "$TMP"
fi
python3 - "$OUT" "$TMP" <<'PY'
import json,base64,sys,os
out,resp=sys.argv[1],sys.argv[2]; d=json.load(open(resp))
if "data" not in d: sys.exit("image error: "+json.dumps(d)[:400])
open(out,"wb").write(base64.b64decode(d["data"][0]["b64_json"])); print("saved",out,os.path.getsize(out),"bytes")
PY
rm -f "$TMP"
