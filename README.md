# Tenframe

**Storyboard → AI video, the right way.** Tenframe is a Claude Code / Claude.ai skill that turns an idea into a **10-frame storyboard contact sheet**, then into a finished short video (Seedance 2.0) with a synced voiceover — keeping your character, setting, and **real product** consistent across every shot.

It exists because "ask an AI video model for 10 shots" drifts badly. A single contact sheet used as a reference is the consistency anchor. Tenframe enforces the workflow that actually ships: **script first → storyboard → video → audio**.

## What you get
- A reusable skill (`SKILL.md`) that co-writes the script with you, builds the storyboard, and runs the pipeline.
- Battle-tested scripts (`scripts/`) for the fiddly parts — fal rendering, voiceover, and ffmpeg assembly — so it's reliable even on smaller models.
- Reference guides for the storyboard spec, style presets, and the Seedance prompt grammar.

## Quickstart
1. **Install** — clone, then make the skill discoverable (see [SETUP.md](SETUP.md)):
   ```bash
   git clone <your-fork-url> tenframe
   ln -s "$(pwd)/tenframe" ~/.claude/skills/tenframe   # Claude Code
   ```
2. **Keys** — export `FAL_API_KEY` (video) and `OPENAI_API_KEY` (storyboard image + VO). See [SETUP.md](SETUP.md).
3. **Use it** — in Claude, say *"storyboard a 30s video ad for &lt;brand&gt;"* (or `/tenframe`). It will co-write the script, confirm aspect ratio + duration, build the sheet, and run the pipeline.

## The pipeline
`creative direction → sheet prompt → gen_sheet.sh → gen_vo.sh → seedance prompt → render_seedance.sh → assemble.sh`

Each step is in `SKILL.md`. The scripts:

| Script | Does |
|---|---|
| `scripts/gen_sheet.sh` | Storyboard contact sheet (gpt-image-2; pass your real product/founder photo as a reference) |
| `scripts/gen_vo.sh` | Voiceover (OpenAI TTS) |
| `scripts/render_seedance.sh` | Seedance 2.0 reference-to-video on fal (aspect/duration args, payload-safe) |
| `scripts/assemble.sh` | Concat clips + fit VO + mix over ducked ambient |

## Model
Best on **Claude Opus** (the creative-direction step benefits most). On **Sonnet** it stays reliable **as long as you run the bundled scripts** rather than improvising the API/ffmpeg calls — they encode the gotchas. See the MODEL NOTE at the top of `SKILL.md`.

## Cost (per video, approx)
Seedance Fast 720p ≈ **$0.24/sec** → 15s ≈ ~$3.60, 30s ≈ ~$7.20. Plus a few cents for the storyboard image and TTS. Validate at 5s (~$1.20) before committing.

## License
MIT — see [LICENSE](LICENSE).

*Built by Steven Ellis (Scale With Steven).*
