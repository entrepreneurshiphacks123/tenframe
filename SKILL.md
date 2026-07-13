---
name: tenframe
description: Use when planning or storyboarding an AI video or video ad before generating it — building a 10-frame / 15-second "contact sheet" storyboard, then turning it into a Seedance 2.0 (or Veo/Sora) video with a synced voiceover. Triggers on "storyboard", "video ad", "storyboard an ad", "plan a video", "contact sheet", "shot list", "animatic", "seedance prompt", "veo prompt", "tenframe", "AI video plan", "turn this into a video", "origami ad", "paper animation", "slice of life", "day in the life ad".
---

# Tenframe — Storyboard → AI Video

> **MODEL NOTE — read first.** This skill runs a multi-step pipeline (script → storyboard image → video → audio post). It is **best on Claude Opus**. On **Sonnet it is still reliable IF you run the bundled scripts in `scripts/` instead of hand-rolling the API/ffmpeg commands** — those scripts encode gotchas that cost real time to discover (fal payload limits, ffmpeg font/quoting quirks, voiceover timing). Rule of thumb: **when a step has a script, run the script.** Don't improvise it. If a user is on Sonnet and asks for "best quality," suggest they switch to Opus for the creative-direction step, then either model can run the scripts.

## Overview

Tenframe builds a **storyboard contact sheet** — 10 frames × 1.5s = a 15-second video laid out as one reference image — then uses it two ways:
1. **As a generation reference** so the video model holds character/setting/product continuity across all shots.
2. **As the source for a Seedance 2.0 video prompt** (a shot-by-shot brief), rendered and finished with a voiceover.

**Core principle:** the storyboard is the consistency anchor. Ten loose shot descriptions drift; one contact sheet + a shot list that references it holds continuity. **Script first, storyboard second, video third.**

**Direct-to-model by design:** prompts go straight into Seedance via fal (or Veo/Sora via their APIs). Never route through third-party ad-agent platforms or wrappers (Higgsfield, Creatify, etc.) — styles they showcase get distilled into a style preset here and rendered through our own pipeline.

## Setup

One-time. See `SETUP.md`. You need: `ffmpeg`, a **fal.ai** key (video) and an **OpenAI** key (storyboard image + voiceover), exported as `FAL_API_KEY` and `OPENAI_API_KEY`.

## The Pipeline

Work in a fresh project folder. Each step has a script — run it.

0. **(Recurring character) Build/load a character sheet FIRST.** If the video features a person who must look consistent (a founder, the user, a spokesperson), lock their likeness before storyboarding — see `references/character-sheet.md` and `scripts/character_sheet/`. If they already have a canonical sheet (kept under `assets/characters/<name>/`, local-only), just load and pass it as the reference image. This is the upstream fix for "the face keeps changing."
1. **Creative direction (co-write FIRST).** Get the *story* before any pixels (Rule 1). Confirm **aspect ratio + duration** (Rule 2). Present the beat arc as a draft, get approval.
2. **Build the sheet prompt** — fill `references/storyboard-anatomy.md` with a style block from `references/style-presets.md`.
3. **Generate the sheet** — `scripts/gen_sheet.sh <prompt.txt> <sheet.png> [product.png] [person.png]`. Pass the real product image as a reference (Rule 4).
4. **Write + generate the VO** — `scripts/gen_vo.sh <vo.txt> <vo.mp3> [voice]`.
5. **Convert to Seedance prompt(s)** — `references/seedance-conversion.md`. One prompt per 15s clip (30s = two).
6. **Render** — `scripts/render_seedance.sh <prompt.txt> <clip.mp4> <duration> <aspect> <sheet.png> [product.png] [person.png]`.
7. **Assemble** — `scripts/assemble.sh <final.mp4> <vo.mp3> <clip1.mp4> [clip2.mp4 ...]` (concats clips, fits VO to length, mixes VO over ducked ambient).

## Hard Rules (the lessons — do not skip)

1. **Creative direction before generation — ALWAYS, even on "just build it."** Don't invent the story/angle/POV. Co-write the beat arc and get sign-off first. "Just build it" means *don't ask 20 questions* — state the angle + assumptions in one pass and confirm. A finished storyboard before the script is agreed = the cardinal failure.
2. **Confirm FORMAT before generating — aspect ratio + duration.** Default paid-social is **9:16 vertical**, not 16:9. Never assume. Seedance caps at **15s/clip**; longer = multiple clips concatenated (30s = two parts, e.g. Part 1 pain / Part 2 payoff).
3. **On-screen text → post overlay, never the model.** AI video/image garble logos, ingredient lists, claims ("NAC"→"NNA"). If text must be exact, add it in post; the VO can carry it. If the user dislikes overlays, leave the model's footage as-is rather than forcing text.
4. **Never let the model invent the product/person.** If a real product or founder image exists, pass it as a **reference image** (`gen_sheet.sh` and `render_seedance.sh` both take reference images). The image guarantees fidelity — the words don't. Keep text descriptions short. For a **recurring person**, the strongest reference is a **character sheet** (Step 0 / `references/character-sheet.md`) — real face, every angle + expression, pupils leveled — not a single still.
5. **Each sheet = 15s / 10 frames / 1.5s / 2×5 grid.** That's one unit. The storyboard image can stay 16:9 (readable grid); the *video* aspect is set on the render.
6. **Storyboard captions are the model's paraphrase, not canonical.** Image models won't typeset 10 cards of exact copy. Treat your written shot list + VO as the source of truth; the sheet is a visual reference.
7. **You invent the 4 legend icons per topic.** No fixed library; one is usually a clock (TIME).
8. **Never name copyrighted studios in image prompts** ("Pixar"/"Disney"/"Aardman"). Use the descriptive style blocks — written to clear moderation.
9. **Storyboards SHOW motion — they are not portraits.** Every panel encodes movement with boarding vocabulary: a subject **motion arrow** (figure drawn mid-stride), a **camera-move label** (`DOLLY BACK` / `TRACK WITH` / `PUSH IN`), **action/speed lines** on moving elements, and a subject **position that PROGRESSES** panel to panel. A row of centered portraits is a failed board. Prompt the image model for these arrows/labels explicitly. (See `references/walk-and-talk.md`.)
10. **Walk-and-talk = continuous motion through space.** The subject walks the WHOLE time; the camera tracks backward with them (parallax = travel); chaos/gags are **stations** they walk PAST; the camera stops only at the payoff. It is NOT a talking-head, NOT VO-over-b-roll, NOT chaos around a stationary host. Reference: Dollar Shave Club. (See `references/walk-and-talk.md`.)

## Reference files
- `references/storyboard-anatomy.md` — sheet spec + the prompt template
- `references/style-presets.md` — 6 style blocks (Premium 3D / Claymation / UGC / POV / Origami Paper-Craft / Cinematic Slice-of-Life)
- `references/slice-of-life.md` — the slice-of-life format: per-beat rendering (3-5 beats hard-cut, not one 15s prompt), synthetic character identity sheets for invented archetypes, between-beat continuity rules, 5-point audit, DTC recipes. Read before boarding any day-in-the-life / ritual / quiet-moment ad.
- `references/walk-and-talk.md` — what a walk-and-talk is + how to board motion (arrows, camera moves, station blocking). Read before boarding any walking/moving shot.
- `references/seedance-conversion.md` — storyboard → Seedance: the `@`-reference grammar, camera language, fal endpoints + pricing
- `references/character-sheet.md` — **Step 0:** build a photoreal likeness lock for a recurring character (real face → retouch → pupil-level → turnaround + expressions + full-body). Read before any video featuring a recurring person.

## Scripts (`scripts/`)
| Script | Does |
|---|---|
| `gen_sheet.sh` | Storyboard contact sheet via gpt-image-2 (uses references if given) |
| `gen_vo.sh` | Voiceover via OpenAI TTS |
| `render_seedance.sh` | fal Seedance 2.0 reference-to-video (aspect/duration args, payload-safe) |
| `assemble.sh` | Concat clips + fit VO + mix VO over ducked ambient |
| `character_sheet/` | **Step 0 toolkit** — `setup.sh`, `extract_frames.sh`, `retouch.sh` (+ `prompts/`), `gen_fullbody.sh`, `cutout_level.py` (pupil leveling), `cutout_body.py`, `compose.py`. Builds a character sheet from a capture video. |

## Common mistakes
- Generating a sheet before the script is agreed → drift + rework. Co-write first.
- Assuming 16:9/15s → wrong format. Confirm both.
- Describing the product in words instead of passing its image → wrong product.
- Hand-rolling the fal/ffmpeg commands on Sonnet → the bundled scripts exist because those commands have sharp edges. Run them.
