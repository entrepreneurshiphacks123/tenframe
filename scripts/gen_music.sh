#!/usr/bin/env bash
# Instrumental music bed via fal. Usage: gen_music.sh <prompt.txt|"prompt"> <out.mp3> [seconds]
#   Default 30s. Keep beds INSTRUMENTAL: a vocal track fights the voiceover.
#   For a track WITH sung/rapped vocals use MiniMax Music 2.6 instead (better diction);
#   ACE-Step is the cheap instrumental/scratch tier.
# Requires FAL_API_KEY.
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: gen_music.sh <prompt.txt|\"prompt\"> <out.mp3> [seconds]"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
SRC="$1"; OUT="$2"; SECS="${3:-30}"
PROMPT="$SRC"; [ -f "$SRC" ] && PROMPT="$(cat "$SRC")"
BODY="$(python3 -c 'import json,sys;print(json.dumps({"tags":sys.argv[1],"lyrics":"[inst]","duration":float(sys.argv[2])}))' "$PROMPT" "$SECS")"
echo "submitting (fal-ai/ace-step, ${SECS}s instrumental)..."
REQ="$(curl -sS -X POST "https://queue.fal.run/fal-ai/ace-step" \
  -H "Authorization: Key $FAL_API_KEY" -H "Content-Type: application/json" -d "$BODY")"
RID="$(python3 -c 'import json,sys;print(json.load(sys.stdin).get("request_id",""))' <<<"$REQ")"
[ -z "$RID" ] && { echo "no request_id — raw response:"; echo "$REQ" | head -c 600; exit 1; }
for _ in $(seq 1 90); do
  ST="$(curl -sS "https://queue.fal.run/fal-ai/ace-step/requests/$RID/status" -H "Authorization: Key $FAL_API_KEY")"
  S="$(python3 -c 'import json,sys;print(json.load(sys.stdin).get("status",""))' <<<"$ST")"
  echo "  $S"; [ "$S" = "COMPLETED" ] && break; [ "$S" = "FAILED" ] && { echo "$ST"; exit 1; }; sleep 5
done
RES="$(curl -sS "https://queue.fal.run/fal-ai/ace-step/requests/$RID" -H "Authorization: Key $FAL_API_KEY")"
URL="$(python3 -c '
import json,sys
d=json.load(sys.stdin)
for k in ("audio","audio_file","output"):
    v=d.get(k)
    if isinstance(v,dict) and v.get("url"): print(v["url"]); break
    if isinstance(v,str) and v.startswith("http"): print(v); break
else: print("")' <<<"$RES")"
[ -z "$URL" ] && { echo "no audio url — raw response:"; echo "$RES" | head -c 600; exit 1; }
curl -sS -L "$URL" -o "$OUT"
echo "saved $OUT ($(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")s)"
