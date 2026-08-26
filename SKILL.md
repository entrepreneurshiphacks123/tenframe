---
name: tenframe
description: Use when planning or storyboarding an AI video or video ad before generating it — building a 10-frame / 15-second "contact sheet" storyboard, then turning it into a Seedance 2.5 (or Veo/Sora) video with a synced voiceover. Triggers on "storyboard", "video ad", "storyboard an ad", "plan a video", "contact sheet", "shot list", "animatic", "seedance prompt", "veo prompt", "tenframe", "AI video plan", "turn this into a video", "origami ad", "paper animation", "slice of life", "day in the life ad", "3D explainer", "explainer short", "history vlog", "time travel vlog", "POV documentary".
---

# Tenframe — Storyboard → AI Video

> **MODEL NOTE — read first.** This skill runs a multi-step pipeline (script → storyboard image → video → audio post). It is **best on Claude Opus**. On **Sonnet it is still reliable IF you run the bundled scripts in `scripts/` instead of hand-rolling the API/ffmpeg commands** — those scripts encode gotchas that cost real time to discover (fal payload limits, ffmpeg font/quoting quirks, voiceover timing). Rule of thumb: **when a step has a script, run the script.** Don't improvise it. If a user is on Sonnet and asks for "best quality," suggest they switch to Opus for the creative-direction step, then either model can run the scripts.

## Overview

Tenframe builds a **storyboard contact sheet** — 10 frames × 1.5s = a 15-second video laid out as one reference image — then uses it two ways:
1. **As a generation reference** so the video model holds character/setting/product continuity across all shots.
2. **As the source for a Seedance 2.5 video prompt** (a shot-by-shot brief), rendered and finished with a voiceover.

**Core principle:** the storyboard is the consistency anchor. Ten loose shot descriptions drift; one contact sheet + a shot list that references it holds continuity. **Script first, storyboard second, video third.**

**Direct-to-model by design:** prompts go straight into Seedance via fal (or Veo/Sora via their APIs). Never route through third-party ad-agent platforms or wrappers (Higgsfield, Creatify, etc.) — styles they showcase get distilled into a style preset here and rendered through our own pipeline.

## Setup

One-time. See `SETUP.md`. You need: `ffmpeg`, a **fal.ai** key (video) and an **OpenAI** key (storyboard image + voiceover), exported as `FAL_API_KEY` and `OPENAI_API_KEY`.

## The Pipeline

Work in a fresh project folder. Each step has a script — run it.

0. **(Recurring character) Build/load a character sheet FIRST.** If the video features a person who must look consistent (a founder, the user, a spokesperson), lock their likeness before storyboarding — see `references/character-sheet.md` and `scripts/character_sheet/`. If they already have a canonical sheet (kept under `assets/characters/<name>/`, local-only), just load and pass it as the reference image. This is the upstream fix for "the face keeps changing."
1. **Creative direction (co-write FIRST).** Get the *story* before any pixels (Rule 1). Confirm **aspect ratio + duration** (Rule 2). Present the beat arc as a draft, get approval.
2. **Pick the STYLE — ASK, never assume.** Present the styles from `references/style-presets.md` as a numbered list with their one-line "user says" triggers, plus "9. Something else (describe it)". Ask which one, and wait for an answer before building anything. If the user already named a look ("make it claymation", "a POV history vlog"), map it to the numbered style, state which one you matched, and confirm. Styles **6, 7, and 8 each pair with their own pipeline file** — read it before boarding:

   | # | Style | Also read |
   |---|---|---|
   | 1 | Premium 3D Animation | none |
   | 2 | Claymation | none |
   | 3 | Realistic UGC Ad | none |
   | 4 | POV-Style Ad (hands only, no face) | none |
   | 5 | Origami / Paper-Craft | none |
   | 6 | Cinematic Slice-of-Life | `references/slice-of-life.md` |
   | 7 | Exaggerated 3D Explainer (vertical short) | `references/explainer-3d.md` |
   | 8 | POV Documentary (time-travel vlog) | `references/pov-doc.md` |

3. **Build the sheet prompt** — fill `references/storyboard-anatomy.md` with a style block from `references/style-presets.md`.
4. **Generate the sheet** — **`scripts/gen_sheet_seedream.sh <prompt.txt> <sheet.png> [w] [h] [ref1 ref2 ...]` is the DEFAULT for every sheet** (Seedream; passing refs switches it to the v5 edit endpoint, up to 10). Pass the real product image as a reference (Rule 4). `scripts/gen_sheet.sh` (gpt-image-2) is legacy fallback only, and never for photoreal humans headed to Seedance (Rule 11).
5. **Write + generate the VO** — `scripts/gen_vo.sh <vo.txt> <vo.mp3> [voice]`.
6. **Convert to Seedance prompt(s)** — `references/seedance-conversion.md`. Seedance 2.5 renders up to 30s in ONE pass: a 30s spot = two 15s sheets passed together in one prompt. Beyond 30s = multiple clips.
7. **Render** — `scripts/render_seedance.sh <prompt.txt> <clip.mp4> <duration> <aspect> <sheet.png> [product.png] [person.png]`.
8. **Assemble** — `scripts/assemble.sh <final.mp4> <vo.mp3> <clip1.mp4> [clip2.mp4 ...]` (concats clips, fits VO to length, mixes VO over ducked ambient).

## Hard Rules (the lessons — do not skip)

1. **Creative direction before generation — ALWAYS, even on "just build it."** Don't invent the story/angle/POV. Co-write the beat arc and get sign-off first. "Just build it" means *don't ask 20 questions* — state the angle + assumptions in one pass and confirm. A finished storyboard before the script is agreed = the cardinal failure.
2. **Confirm STYLE + FORMAT before generating — style number, aspect ratio, duration.** Default paid-social is **9:16 vertical**, not 16:9. Never assume. Seedance 2.5 renders up to **30s in a single pass** (structure a 30s arc across two sheets in one prompt, e.g. pain → payoff); beyond 30s = multiple clips via `assemble.sh`. The 2.0 cheap-test tier still caps at 15s.
3. **On-screen text → post overlay, never the model.** AI video/image garble logos, ingredient lists, claims ("NAC"→"NNA"). If text must be exact, add it in post; the VO can carry it. If the user dislikes overlays, leave the model's footage as-is rather than forcing text.
4. **Never let the model invent the product/person.** If a real product or founder image exists, pass it as a **reference image** (`gen_sheet.sh` and `render_seedance.sh` both take reference images). The image guarantees fidelity — the words don't. Keep text descriptions short. For a **recurring person**, the strongest reference is a **character sheet** (Step 0 / `references/character-sheet.md`) — real face, every angle + expression, pupils leveled — not a single still.
5. **Each sheet = 15s / 10 frames / 1.5s / 2×5 grid.** That's one unit. The storyboard image can stay 16:9 (readable grid); the *video* aspect is set on the render.
6. **Storyboard captions are the model's paraphrase, not canonical.** Image models won't typeset 10 cards of exact copy. Treat your written shot list + VO as the source of truth; the sheet is a visual reference.
7. **You invent the 4 legend icons per topic.** No fixed library; one is usually a clock (TIME).
8. **Never name copyrighted studios in image prompts** ("Pixar"/"Disney"/"Aardman"). Use the descriptive style blocks — written to clear moderation.
9. **Storyboards SHOW motion — they are not portraits.** Every panel encodes movement with boarding vocabulary: a subject **motion arrow** (figure drawn mid-stride), a **camera-move label** (`DOLLY BACK` / `TRACK WITH` / `PUSH IN`), **action/speed lines** on moving elements, and a subject **position that PROGRESSES** panel to panel. A row of centered portraits is a failed board. Prompt the image model for these arrows/labels explicitly. (See `references/walk-and-talk.md`.)
10. **Walk-and-talk = continuous motion through space.** The subject walks the WHOLE time; the camera tracks backward with them (parallax = travel); chaos/gags are **stations** they walk PAST; the camera stops only at the payoff. It is NOT a talking-head, NOT VO-over-b-roll, NOT chaos around a stationary host. Reference: Dollar Shave Club. (See `references/walk-and-talk.md`.)
11. **Photoreal humans in a Seedance reference → build the sheet with SEEDREAM.** Seedance rejects photorealistic faces in `image_urls` (`partner_validation_failed`); the gate is ByteDance's, so every provider hits it. It is **provenance-based, not photorealism-based** — the identical photoreal sheet was BLOCKED from gpt-image-2 and PASSED from Seedream, identity intact (verified 2026-08-05). Use `gen_sheet_seedream.sh`. **Real people are the exception**: don't launder a real face through Seedream — switch renderer (Runway Gen-4 References / Kling / Veo / self-hosted Wan). See `references/character-sheet.md`.

## Reference files
- `references/storyboard-anatomy.md` — sheet spec + the prompt template
- `references/style-presets.md` — **the style menu (Step 2).** 8 blocks: Premium 3D / Claymation / UGC / POV Ad / Origami Paper-Craft / Cinematic Slice-of-Life / Exaggerated 3D Explainer / POV Documentary
- `references/scriptcraft.md` — **how to write the thing before you render it.** The 6 laws, the banned AI tells, the per-beat formula, and what changes when the script is an ad. Read before writing any narrative script; mandatory for styles 7 and 8
- `references/explainer-3d.md` — **Style 7:** vertical 3D explainer. Idea filter, character bible + drift table, shot vocabulary, one-pass vs per-shot routes, QC gate
- `references/pov-doc.md` — **Style 8:** first-person POV documentary. The host fork (synthetic on Seedance vs a real face on Runway/Kling/Veo), voice routes, per-scene issue checklist, fal cost ladder
- `references/slice-of-life.md` — the slice-of-life format: per-beat rendering (3-5 beats hard-cut, not one 15s prompt), synthetic character identity sheets for invented archetypes, between-beat continuity rules, 5-point audit, DTC recipes. Read before boarding any day-in-the-life / ritual / quiet-moment ad.
- `references/walk-and-talk.md` — what a walk-and-talk is + how to board motion (arrows, camera moves, station blocking). Read before boarding any walking/moving shot.
- `references/seedance-conversion.md` — storyboard → Seedance 2.5: the `[Image1]`/`[Video1]`/`[Audio1]` reference grammar, camera language, fal endpoints + pricing
- `references/character-sheet.md` — **Step 0:** build a photoreal likeness lock for a recurring character (real face → retouch → pupil-level → turnaround + expressions + full-body). Also covers the **Seedance likeness gate**, the synthetic-character fast path via Seedream, and the **Wan + LoRA scale path** for campaigns. Read before any video featuring a recurring person.

## Scripts (`scripts/`)
| Script | Does |
|---|---|
| `gen_sheet_seedream.sh` | **DEFAULT sheet generator** — ByteDance Seedream 5 (text-to-image, or v5 edit with up to 10 refs). Best odds against Seedance's likeness gate; probe, don't assume |
| `gen_sheet.sh` | Legacy fallback via gpt-image-2. **Never for photoreal humans headed to Seedance** — see Rule 11 |
| `gen_vo.sh` | Voiceover via OpenAI TTS |
| `render_seedance.sh` | fal Seedance 2.5 reference-to-video (4-30s single pass; image/video/audio refs routed by extension; `TENFRAME_TIER=fast` = 2.0 cheap-test tier) |
| `assemble.sh` | Concat clips + fit VO + mix VO over ducked ambient |
| `character_sheet/` | **Step 0 toolkit** — `setup.sh`, `extract_frames.sh`, `retouch.sh` (+ `prompts/`), `gen_fullbody.sh`, `cutout_level.py` (pupil leveling), `cutout_body.py`, `compose.py`. Builds a character sheet from a capture video. |

## Common mistakes
- Generating a sheet before the script is agreed → drift + rework. Co-write first.
- Assuming 16:9/15s → wrong format. Confirm both.
- Describing the product in words instead of passing its image → wrong product.
- Hand-rolling the fal/ffmpeg commands on Sonnet → the bundled scripts exist because those commands have sharp edges. Run them.

## Editing & QC: Diffusion Studio (added 2026-08-12)
For composition, editing and media QC, prefer the **Diffusion Studio `dapi` CLI**
(installed: app + `dapi` on PATH; skill lives at `~/dev/MCB/basis/.claude/skills/editor/`
— PromptScript skills can't install globally, so invoke it when working in that repo,
or run `dapi` directly anywhere). What it replaces/upgrades in this pipeline:
- **Audio QC you can't do by transcript alone**: `dapi media listen` answers "is there
  clapping / reverb / a register problem in this track" with timestamps. Use it on
  every VO master BEFORE shipping (this gap cost a full delivery cycle on 2026-08-12).
- **True karaoke captions**: `dapi media transcribe` gives word-level timings.
- **Frame-accurate composition**: JSX timelines via `dapi mount` + `dapi node render`
  replace the Playwright realtime-capture pipeline (which can drift on <video> decode).
- **Verification**: `dapi node capture` for frames; `dapi media grab --auto` for QC strips.
