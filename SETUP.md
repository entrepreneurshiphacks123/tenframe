# Setup

## 1. Prerequisites
- **ffmpeg** — `brew install ffmpeg` (macOS) or your package manager.
- **python3** — used by the scripts (standard library only; no pip installs).
- **Google Chrome and Node 22+** - only for Style 16 (code-drawn) and Style 14. No API key needed for Style 16.
- **numpy and opencv-python** - only for `cut_gate.py`: `python3 -m pip install numpy opencv-python`.
- **curl** — preinstalled on macOS/Linux.

## 2. API keys
You need two keys, exported as environment variables:

| Var | For | Get it |
|---|---|---|
| `FAL_API_KEY` | Seedream storyboard sheets + Seedance 2.5 video | https://fal.ai (official ByteDance partner) |
| `OPENAI_API_KEY` | Voiceover (TTS), and the legacy gpt-image-2 sheet fallback | https://platform.openai.com |

Export them in your shell profile (`~/.zshrc` / `~/.bashrc`):
```bash
export FAL_API_KEY="..."
export OPENAI_API_KEY="..."
```
Then `source ~/.zshrc`. The scripts read these from the environment — they are never written to disk.

> Prefer a secrets manager? Set the env var from it at run time, e.g.
> `export FAL_API_KEY="$(your-secret-tool get fal)"`. Don't commit keys.

## 3. Install the skill
**Claude Code:** symlink (or copy) this folder into your skills dir:
```bash
ln -s "$(pwd)/tenframe" ~/.claude/skills/tenframe
```
**Claude.ai Project:** paste `SKILL.md` into the project's custom instructions and upload the `references/*.md` as knowledge files. (The scripts run locally, so the full pipeline needs Claude Code or a local terminal.)

## 4. Verify
```bash
ffmpeg -version | head -1
python3 -c "import json,base64; print('py ok')"
: "${FAL_API_KEY:?missing}"; : "${OPENAI_API_KEY:?missing}"; echo "keys present"
```

## 5. Run a cheap end-to-end test
Validate at 480p before any full render. A 5-second 2.5 probe is ~$1.10:
```bash
TENFRAME_RES=480p scripts/render_seedance.sh prompt.txt test.mp4 5 9:16 sheet.png
```
Cheaper still, the 2.0 fast tier (~$1.20 for 5s): `TENFRAME_TIER=fast scripts/render_seedance.sh ...`

## Troubleshooting
- **`submit failed` from fal** — check `FAL_API_KEY`; a 401 means bad key, a 405 on a GET is normal (key is fine).
- **Image looks wrong / invented product** — pass the real product photo as a reference to `gen_sheet.sh`.
- **Garbled text in the video** — expected; AI video can't typeset. Leave it clean or add text in post; the VO carries the words.
- **VO doesn't line up** — use per-clip VO segments (`"seg1.mp3,seg2.mp3"`) in `assemble.sh`, and keep each segment ~28–32 words per 15s.
