#!/usr/bin/env bash
# Extract full-res frames (1 per second) from an expression-capture video.
# Usage: extract_frames.sh <video> <out_dir> [fps]
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: extract_frames.sh <video> <out_dir> [fps]"; exit 1; }
VID="$1"; OUT="$2"; FPS="${3:-1}"
mkdir -p "$OUT"
ffmpeg -y -i "$VID" -vf "fps=$FPS" -q:v 2 "$OUT/s%02d.jpg" 2>/dev/null
echo "extracted $(ls "$OUT"/s*.jpg | wc -l | tr -d ' ') frames to $OUT"
echo "Now view them and pick the best frame per angle/expression (sharpest, on-expression)."
