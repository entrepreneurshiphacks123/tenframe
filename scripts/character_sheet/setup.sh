#!/usr/bin/env bash
# One-time setup for the character-sheet pipeline.
# Creates an isolated venv with rembg (background removal), mediapipe (pupil leveling),
# scipy + pillow, and downloads the face-landmarker model.
# Usage: setup.sh [venv_dir]   (default: ./.csvenv next to your project)
set -euo pipefail
VENV="${1:-.csvenv}"
python3 -m venv "$VENV"
"$VENV/bin/pip" install -q --upgrade pip
"$VENV/bin/pip" install -q "rembg[cpu]" mediapipe scipy pillow numpy
HERE="$(cd "$(dirname "$0")" && pwd)"
MODEL="$HERE/face_landmarker.task"
if [ ! -f "$MODEL" ]; then
  curl -sL -o "$MODEL" \
    "https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/1/face_landmarker.task"
fi
echo "character-sheet venv ready: $VENV"
echo "model: $MODEL"
