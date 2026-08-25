#!/usr/bin/env bash
# Voiceover via OpenAI TTS. Usage: gen_vo.sh <text.txt> <out.mp3> [voice] [instructions]
#   voices: coral (default, warm female), nova, sage, shimmer, alloy, onyx, echo, fable
#   instructions: optional voice-direction string (character voice, pace, texture).
#     A recurring character should use ONE canonical instructions string, stored in
#     their voice guide, so the voice never drifts between clips.
#   Tip: ~28-32 words ≈ 15s. Write the copy to fit the clip; don't over-write.
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: gen_vo.sh <text.txt> <out.mp3> [voice] [instructions]"; exit 1; }
: "${OPENAI_API_KEY:?export OPENAI_API_KEY first}"
TXT="$1"; OUT="$2"; VOICE="${3:-coral}"
INSTR="${4:-Warm, sincere, natural pacing. Match the emotional arc of the copy.}"
curl -s https://api.openai.com/v1/audio/speech \
  -H "Authorization: Bearer $OPENAI_API_KEY" -H "Content-Type: application/json" \
  -d "$(python3 -c 'import json,sys;print(json.dumps({"model":"gpt-4o-mini-tts","voice":sys.argv[2],"input":open(sys.argv[1]).read().strip(),"instructions":sys.argv[3]}))' "$TXT" "$VOICE" "$INSTR")" \
  -o "$OUT"
echo "saved $OUT"
