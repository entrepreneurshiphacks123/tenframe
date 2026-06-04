---
name: tenframe
description: Use when planning or storyboarding an AI video or video ad before generating it — building a 10-frame / 15-second "contact sheet" storyboard, then turning it into a Seedance 2.0 (or Veo/Sora) video with a synced voiceover. Triggers on "storyboard", "video ad", "storyboard an ad", "plan a video", "contact sheet", "shot list", "animatic", "seedance prompt", "veo prompt", "tenframe", "AI video plan", "turn this into a video".
---

# Tenframe — Storyboard → AI Video

> **MODEL NOTE — read first.** This skill runs a multi-step pipeline (script → storyboard image → video → audio post). It is **best on Claude Opus**. On **Sonnet it is still reliable IF you run the bundled scripts in `scripts/` instead of hand-rolling the API/ffmpeg commands** — those scripts encode gotchas that cost real time to discover (fal payload limits, ffmpeg font/quoting quirks, voiceover timing). Rule of thumb: **when a step has a script, run the script.** Don't improvise it. If a user is on Sonnet and asks for "best quality," suggest they switch to Opus for the creative-direction step, then either model can run the scripts.

## Overview

Tenframe builds a **storyboard contact sheet** — 10 frames × 1.5s = a 15-second video laid out as one reference image — then uses it two ways:
1. **As a generation reference** so the video model holds character/setting/product continuity across all shots.
2. **As the source for a Seedance 2.0 video prompt** (a shot-by-shot brief), rendered and finished with a voiceover.

**Core principle:** the storyboard is the consistency anchor. Ten loose shot descriptions drift; one contact sheet + a shot list that references it holds continuity. **Script first, storyboard second, video third.**

## Setup

One-time. See `SETUP.md`. You need: `ffmpeg`, a **fal.ai** key (video) and an **OpenAI** key (storyboard image + voiceover), exported as `FAL_API_KEY` and `OPENAI_API_KEY`.

## The Pipeline

Work in a fresh project folder. Each step has a script — run it.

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
4. **Never let the model invent the product/person.** If a real product or founder image exists, pass it as a **reference image** (`gen_sheet.sh` and `render_seedance.sh` both take reference images). The image guarantees fidelity — the words don't. Keep text descriptions short.
5. **Each sheet = 15s / 10 frames / 1.5s / 2×5 grid.** That's one unit. The storyboard image can stay 16:9 (readable grid); the *video* aspect is set on the render.
6. **Storyboard captions are the model's paraphrase, not canonical.** Image models won't typeset 10 cards of exact copy. Treat your written shot list + VO as the source of truth; the sheet is a visual reference.
7. **You invent the 4 legend icons per topic.** No fixed library; one is usually a clock (TIME).
8. **Never name copyrighted studios in image prompts** ("Pixar"/"Disney"/"Aardman"). Use the descriptive style blocks — written to clear moderation.

## Reference files
- `references/storyboard-anatomy.md` — sheet spec + the prompt template
- `references/style-presets.md` — 4 style blocks (Premium 3D / Claymation / UGC / POV)
- `references/seedance-conversion.md` — storyboard → Seedance: the `@`-reference grammar, camera language, fal endpoints + pricing

## Scripts (`scripts/`)
| Script | Does |
|---|---|
| `gen_sheet.sh` | Storyboard contact sheet via gpt-image-2 (uses references if given) |
| `gen_vo.sh` | Voiceover via OpenAI TTS |
| `render_seedance.sh` | fal Seedance 2.0 reference-to-video (aspect/duration args, payload-safe) |
| `assemble.sh` | Concat clips + fit VO + mix VO over ducked ambient |

## Common mistakes
- Generating a sheet before the script is agreed → drift + rework. Co-write first.
- Assuming 16:9/15s → wrong format. Confirm both.
- Describing the product in words instead of passing its image → wrong product.
- Hand-rolling the fal/ffmpeg commands on Sonnet → the bundled scripts exist because those commands have sharp edges. Run them.
