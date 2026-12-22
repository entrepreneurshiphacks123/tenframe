# Tenframe

**Storyboard → AI video, the right way.** Tenframe is a Claude Code / Claude.ai skill that turns an idea into a **10-frame storyboard contact sheet**, then into a finished short video (Seedance 2.5) with a synced voiceover — keeping your character, setting, and **real product** consistent across every shot.

It exists because "ask an AI video model for 10 shots" drifts badly. A single contact sheet used as a reference is the consistency anchor. Tenframe enforces the workflow that actually ships: **script first → storyboard → video → audio**.

## What you get
- A reusable skill (`SKILL.md`) that co-writes the script with you, recommends the best of **16 visual styles** for what you want to say, builds the storyboard, and runs the pipeline.
- Battle-tested scripts (`scripts/`) for the fiddly parts — fal rendering, voiceover, and ffmpeg assembly — so it's reliable even on smaller models.
- Reference guides for the storyboard spec, the style menu, scriptcraft, and the Seedance 2.5 prompt grammar.

## The 16 styles
You never have to pick from this list. Say what the video is about and Tenframe recommends a look by name, says why, and waits for your yes. Six of them carry their own pipeline file, and every one of them has a named AI tell to check before shipping (`references/ai-tells.md`).

| # | Style | Format |
|---|---|---|
| 1 | Premium 3D Animation | any |
| 2 | Claymation | any |
| 3 | Realistic UGC Ad | any |
| 4 | POV-Style Ad (hands only) | any |
| 5 | Origami / Paper-Craft | any |
| 6 | Cinematic Slice-of-Life | `references/slice-of-life.md` |
| 7 | Exaggerated 3D Explainer | 9:16, 20-60s. `references/explainer-3d.md` |
| 8 | POV Documentary (time-travel vlog) | 16:9, ~3 min. `references/pov-doc.md` |
| 9 | 2D Cel Body-World (hand-drawn) | any |
| 10 | Chalkboard Explainer | any |
| 11 | Brick-Built Toy Animation | any |
| 12 | In-Car Confessional | any |
| 13 | Two-Hander Podcast | any |
| 14 | Vox-Style Motion Explainer | any. `references/vox-explainer.md` |
| 15 | Stickman Kinetic Explainer | any. `references/stickman.md` |
| 16 | Code-Drawn Film (free to render) | any. `references/code-drawn.md` |

## Quickstart
1. **Install** — clone, then make the skill discoverable (see [SETUP.md](SETUP.md)):
   ```bash
   git clone <your-fork-url> tenframe
   ln -s "$(pwd)/tenframe" ~/.claude/skills/tenframe   # Claude Code
   ```
2. **Keys** — export `FAL_API_KEY` (video) and `OPENAI_API_KEY` (storyboard image + VO). See [SETUP.md](SETUP.md).
3. **Use it** — in Claude, say *"storyboard a 30s video ad for &lt;brand&gt;"* (or `/tenframe`). It will co-write the script, recommend a style and wait for your yes, confirm aspect ratio + duration, build the sheet, and run the pipeline.

## The pipeline
`creative direction → style choice → sheet prompt → gen_sheet_seedream.sh → gen_vo.sh → seedance prompt → render_seedance.sh → assemble.sh`

Each step is in `SKILL.md`. The scripts:

| Script | Does |
|---|---|
| `scripts/gen_sheet_seedream.sh` | **Default** storyboard contact sheet (Seedream 5; pass your real product photo as a reference). Best odds against Seedance's likeness gate, but probe it, see `references/seedance-conversion.md` |
| `scripts/gen_sheet.sh` | Legacy fallback (gpt-image-2). Never for photoreal humans headed to Seedance |
| `scripts/gen_vo.sh` | Voiceover (OpenAI TTS) |
| `scripts/render_seedance.sh` | Seedance 2.5 reference-to-video on fal (4-30s single pass; image/video/audio refs routed by extension; payload-safe) |
| `scripts/assemble.sh` | Concat clips + fit VO + mix over ducked ambient |

## Model
Best on **Claude Opus** (the creative-direction step benefits most). On **Sonnet** it stays reliable **as long as you run the bundled scripts** rather than improvising the API/ffmpeg calls — they encode the gotchas. See the MODEL NOTE at the top of `SKILL.md`.

## Cost (per video, approx)
Seedance 2.5 720p ≈ **$0.47/sec** → 15s ≈ ~$7, 30s ≈ ~$14. At 480p ≈ **$0.22/sec** → 30s ≈ ~$6.60. Plus a few cents for the storyboard image and TTS.

**Always iterate at 480p, then re-fire the locked prompt at 720p.** The 2.0 fast tier (`TENFRAME_TIER=fast`, ~$0.24/sec, 4-15s) is there for a cheap smoke test. Rates verified on fal 2026-08-11; check fal for current.

## License
MIT — see [LICENSE](LICENSE).

*Built by Steven Ellis (Scale With Steven).*
