---
name: tenframe
description: Use when planning or storyboarding an AI video or video ad before generating it — building a 10-frame / 15-second "contact sheet" storyboard, then turning it into a Seedance 2.5 (or Veo/Sora) video with a synced voiceover. Triggers on "storyboard", "video ad", "storyboard an ad", "plan a video", "contact sheet", "shot list", "animatic", "seedance prompt", "veo prompt", "tenframe", "AI video plan", "turn this into a video", "origami ad", "paper animation", "slice of life", "day in the life ad", "3D explainer", "explainer short", "history vlog", "time travel vlog", "POV documentary", "stickman", "stick figure", "code-drawn", "animate this with code", "no AI video", "case board", "what can tenframe do".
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
   If you already have a 15-second script, it is a ready VO and beat arc for the sheet.
2. **RECOMMEND the style. Never make the user pick from a list or remember a number.** Read what they want to say, then come back with one pick and up to two backups:
   - Call each by its plain name ("paper cards on a desk", "claymation"), never "style 16". Numbers are for you to find files.
   - One sentence on why it fits this message and this audience, plus rough cost (code-drawn is free).
   - Show it: open or send a sample picture of the pick if one exists.
   - End with "Want me to go with [pick]?" and wait for the yes before building.
   If they already named a look ("make it claymation"), use it and say so. If they ask to see everything, show the names with one plain line each.

   | What the video has to do | Recommend | Backup |
   |---|---|---|
   | Answer questions, compare, show numbers, prices, dates or reviews | Code-drawn film (16) | Paper collage explainer (14) |
   | Win trust in a real person or founder | Film the real person. Then In-car (12) script | Code-drawn film (16) with their real photo |
   | Show how something works inside the body or a machine | Inside-the-body cartoon (9) | Giant 3D explainer (7) |
   | Make a point or bust a myth | Paper collage explainer (14) | Chalkboard (10) |
   | Show a feeling or a frustrating problem | Stickman (15) | Claymation (2) |
   | Show the product in a daily routine | Slice of life (6) | Through your own eyes (4) |
   | Look like a customer filmed it | Phone-shot ad (3), never as a fake review | In-car (12) |
   | Tell a warm family story | Claymation (2) | Premium 3D (1) or Origami (5) |
   | Be playful and stop the scroll | Toy bricks (11) | Claymation (2) |
   | Debate or explain through talking | Two-person podcast (13) | In-car (12) |
   | Tell a history story | Time-travel vlog (8) | Code-drawn film (16) timeline |

   Don't recommend the same style as their last video unless it won.
   Styles **6, 7, 8, 14, 15 and 16 each pair with their own pipeline file** — read it before boarding:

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
   | 9 | 2D Cel Body-World (hand-drawn, inside-the-body) | `references/explainer-3d.md` for structure |
   | 10 | Chalkboard Explainer | none |
   | 11 | Brick-Built Toy Animation | none |
   | 12 | In-Car Confessional | none |
   | 13 | Two-Hander Podcast | none |
   | 14 | Vox-Style Motion Explainer | `references/vox-explainer.md` |
   | 15 | Stickman Kinetic Explainer (faceless line animation) | `references/stickman.md` |
   | 16 | Code-Drawn Film (you write the animation, no AI video, no API cost) | `references/code-drawn.md` |

3. **Build the sheet prompt** — fill `references/storyboard-anatomy.md` with a style block from `references/style-presets.md`.
4. **Generate the sheet, then STOP and get approval (Gate B, Rule 1).** Show the user the sheet and wait for a yes before step 5. — **`scripts/gen_sheet_seedream.sh <prompt.txt> <sheet.png> [w] [h] [ref1 ref2 ...]` is the DEFAULT for every sheet** (Seedream; passing refs switches it to the v5 edit endpoint, up to 10). Pass the real product image as a reference (Rule 4). `scripts/gen_sheet.sh` (gpt-image-2) is legacy fallback only, and never for photoreal humans headed to Seedance (Rule 11).
5. **Write + generate the VO** — `scripts/gen_vo.sh <vo.txt> <vo.mp3> [voice]`.
   VO line 1 and frames 1-2 carry a BENS hook (Big, Easy, New or Safe: the hook promises at least one) so the first 6 seconds hold; on-screen hook text still goes in post per Rule 3.
6. **Convert to Seedance prompt(s)** — `references/seedance-conversion.md`. Seedance 2.5 renders up to 30s in ONE pass: a 30s spot = two 15s sheets passed together in one prompt. Beyond 30s = multiple clips.
7. **Render** — `scripts/render_seedance.sh <prompt.txt> <clip.mp4> <duration> <aspect> <sheet.png> [product.png] [person.png]`.
8. **Assemble** — `scripts/assemble.sh <final.mp4> <vo.mp3> <clip1.mp4> [clip2.mp4 ...]` (concats clips, fits VO to length, mixes VO over ducked ambient). Optional music bed: `TENFRAME_MUSIC=bed.mp3` (see `gen_music.sh`), sidechain-ducked under the VO.
9. **Caption, then deliver (Rule 13).** Only once the VO is FINAL. Align, write `.ass`, burn in. A cut without captions is not delivered.

## Hard Rules (the lessons — do not skip)

1. **Creative direction before generation — ALWAYS, even on "just build it."** Don't invent the story/angle/POV. Co-write the beat arc and get sign-off first. "Just build it" means *don't ask 20 questions* — state the angle + assumptions in one pass and confirm. A finished storyboard before the script is agreed = the cardinal failure.

   **TWO sign-off gates, not one. Both are hard stops.**
   - **Gate A, the script.** Never board before the beat arc is agreed.
   - **Gate B, the storyboard.** After the sheet renders, **PUT IT IN FRONT OF THE USER AND WAIT.** Reading the file into your own context is not showing it, that only shows you. Open it (`open` on macOS, `xdg-open` on Linux, `start` on Windows) or send it as a file, then stop. Do not write the Seedance prompt, do not fire a render, do not generate plates. The sheet costs cents and the render costs dollars, so the board is the last cheap place to catch a wrong character, a wrong product, a dead beat or a crossed axis.

   The violation, by name: generating the sheet and firing the render in the same turn because the script was already approved. Script approval is not board approval. It happened on the supplement explainer, 2026-08-25, and the render fired on a board the user had never seen.

   **A cleared blocker is not an approval.** If you asked a question to unblock yourself ("what is the promo code?", "which aspect ratio?") and the user answers it, they answered that question. They did not approve the work. Approval is the user saying yes to the specific artifact in front of them. Nothing else counts, and their continuing to give you direction is not it either.

   **These gates are about APPROVAL, not about cost.** A free render does not lower the bar, it removes the only thing that was accidentally enforcing it. Style 14 renders for nothing on `capture_html.sh`, and on 2026-08-27 that is exactly how a full 30-second spot got built and scored with no approved copy and no board at all. When the render is free, the gate is the ONLY thing left. Hold it harder, not looser.
2. **Confirm STYLE + FORMAT before generating — the style by name, aspect ratio, duration.** Default paid-social is **9:16 vertical**, not 16:9. Never assume. Seedance 2.5 renders up to **30s in a single pass** (structure a 30s arc across two sheets in one prompt, e.g. pain → payoff); beyond 30s = multiple clips via `assemble.sh`. The 2.0 cheap-test tier still caps at 15s.
3. **On-screen text → post overlay, never the model.** AI video/image garble logos, ingredient lists, claims ("NAC"→"NNA"). If text must be exact, add it in post; the VO can carry it. If the user dislikes overlays, leave the model's footage as-is rather than forcing text.
4. **Never let the model invent the product/person.** If a real product or founder image exists, pass it as a **reference image** (`gen_sheet.sh` and `render_seedance.sh` both take reference images). The image guarantees fidelity — the words don't. Keep text descriptions short. For a **recurring person**, the strongest reference is a **character sheet** (Step 0 / `references/character-sheet.md`) — real face, every angle + expression, pupils leveled — not a single still.
5. **Each sheet = 15s / 10 frames / 1.5s / 2×5 grid.** That's one unit. The storyboard image can stay 16:9 (readable grid); the *video* aspect is set on the render.
6. **Storyboard captions are the model's paraphrase, not canonical.** Image models won't typeset 10 cards of exact copy. Treat your written shot list + VO as the source of truth; the sheet is a visual reference.
7. **You invent the 4 legend icons per topic.** No fixed library; one is usually a clock (TIME).
8. **Never name copyrighted studios in image prompts** ("Pixar"/"Disney"/"Aardman"). Use the descriptive style blocks — written to clear moderation.
9. **Storyboards SHOW motion — they are not portraits.** Every panel encodes movement with boarding vocabulary: a subject **motion arrow** (figure drawn mid-stride), a **camera-move label** (`DOLLY BACK` / `TRACK WITH` / `PUSH IN`), **action/speed lines** on moving elements, and a subject **position that PROGRESSES** panel to panel. A row of centered portraits is a failed board. Prompt the image model for these arrows/labels explicitly. (See `references/walk-and-talk.md`.)
10. **Walk-and-talk = continuous motion through space.** The subject walks the WHOLE time; the camera tracks backward with them (parallax = travel); chaos/gags are **stations** they walk PAST; the camera stops only at the payoff. It is NOT a talking-head, NOT VO-over-b-roll, NOT chaos around a stationary host. Reference: Dollar Shave Club. (See `references/walk-and-talk.md`.)
11. **Photoreal humans in a Seedance reference → build the sheet with SEEDREAM.** Seedance rejects photorealistic faces in `image_urls` (`partner_validation_failed`); the gate is ByteDance's, so every provider hits it. The gate is **unstable session to session** (it has read as provenance-based and as face-based on different days), and it rejects **cartoon faces too**, not just photoreal ones: a Seedream 3D-cartoon sheet was blocked on 2026-08-25. So probe, never assume. Fire one 4s/480p render with the sheet; input rejections happen pre-render and are free. If it bounces, fall back to character-in-TEXT plus humanless location plates. Use `gen_sheet_seedream.sh`. **Real people are the exception**: don't launder a real face through Seedream — switch renderer (Runway Gen-4 References / Kling / Veo / self-hosted Wan). See `references/character-sheet.md`.

12. **Every format has one named tell. Check it before shipping.** Not "it looks AI" but the specific defect: eyes that never break contact, dialogue that never overlaps, motion at constant velocity with no weight, clay that is too clean, chalk drawn faster than speech, brick seams off the grid, in-car light that never moves. `references/ai-tells.md` has all seven with the fix. The QC pass costs twenty minutes a batch and is the step everyone skips, because the ad already looks finished.

13. **Captions are mandatory before delivery, and they come LAST.** No vertical/social cut ships without burned-in captions: most of the feed watches muted. Captions are built by **forced alignment against the FINAL voice track**, so they are the last step, after the VO is locked. Captioning a scratch or draft VO is wasted work, because every word timing moves when the real read lands. Method: word-level timestamps from Whisper (we already have the exact script, so this is alignment, not blind ASR) → write `.ass` with word-by-word karaoke highlight, big, bold, centred, inside the 9:16 safe area → burn with `ffmpeg -vf "ass=captions.ass" -c:a copy`. **Never let the video model render text** (Rule 3): it garbles, and it cannot be timed.

   **EXCEPTION: Style 14 (Vox) ships WITHOUT burned-in captions.** Steven's call, 2026-08-28. That format bakes its copy into the poster stills, so the on-screen words are already there, already sized, already part of the design. Adding a caption band under them double-prints the message and fights a layout that was composed full-frame. The muted-feed argument is already satisfied by the posters. Do not offer captions on a Vox cut, and do not reserve a caption band when composing its posters.

14. **End-frame conditioning beats a camera move — and it moves your VO timing.** Panning a camera over a finished poster is a slideshow. Passing that poster as the **end frame** (`render_i2v_kling.sh` / `render_i2v_endframe.sh`) makes the model ASSEMBLE it: elements slide in, letters land word by word, ticks stamp down a list, a circle draws itself. That is the technique that made the supplement Vox spot read as motion design instead of a deck.

   **The consequence you must plan for: the poster is only fully on screen in the LAST ~1s of its clip.** Everything before it is assembly. So a voiceover written against beat STARTS lands a full beat early, every time. On that build "glutathione" was spoken at 11.98s while the GLUTATHIONE poster arrived at 24s. Generate **one VO file per line**, place each so it FINISHES as its poster settles, and verify with `silencedetect` against the real clip boundaries instead of trusting the plan. Also check the script ORDER against the POSTER order: a line about competitors playing over a poster of your own product is a mismatch no re-timing can fix.


## Reference files
- `references/storyboard-anatomy.md` — sheet spec + the prompt template
- `references/ai-tells.md` — **the QC layer.** The one named giveaway that kills each format (eyes that never break, dialogue that never overlaps, motion with no weight, clay that is too clean) and the cheap fix for each. Run it before anything goes live.
- `references/style-presets.md` — **the style menu (Step 2).** 16 blocks: Premium 3D / Claymation / UGC / POV Ad / Origami Paper-Craft / Cinematic Slice-of-Life / Exaggerated 3D Explainer / POV Documentary / 2D Cel Body-World / Chalkboard / Brick-Built Toy / In-Car / Two-Hander Podcast / Vox-Style Motion Explainer / Stickman Kinetic Explainer / Code-Drawn Film
- `references/scriptcraft.md` — **how to write the thing before you render it.** The 6 laws, the banned AI tells, the per-beat formula, and what changes when the script is an ad. Read before writing any narrative script; mandatory for styles 7 and 8
- `references/explainer-3d.md` — **Style 7:** vertical 3D explainer. Idea filter, character bible + drift table, shot vocabulary, one-pass vs per-shot routes, QC gate
- `references/pov-doc.md` — **Style 8:** first-person POV documentary. The host fork (synthetic on Seedance vs a real face on Runway/Kling/Veo), voice routes, per-scene issue checklist, fal cost ladder
- `references/slice-of-life.md` — the slice-of-life format: per-beat rendering (3-5 beats hard-cut, not one 15s prompt), synthetic character identity sheets for invented archetypes, between-beat continuity rules, 5-point audit, DTC recipes. Read before boarding any day-in-the-life / ritual / quiet-moment ad.
- `references/walk-and-talk.md` — what a walk-and-talk is + how to board motion (arrows, camera moves, station blocking). Read before boarding any walking/moving shot.
- `references/seedance-conversion.md` — storyboard → Seedance 2.5: the `[Image1]`/`[Video1]`/`[Audio1]` reference grammar, camera language, fal endpoints + pricing
- `references/stickman.md` — **Style 15:** faceless stick-figure line animation. Setup gate (ratio + theme, never silent), the character lock repeated per prompt, the color-notation and pure-canvas traps, `rapid scene changes` wording, density law, QC gate. The one style with no likeness gate.
- `references/code-drawn.md` — **Style 16:** the whole shot is drawn in HTML by you and captured frame by frame. Free to render, spells everything right. Ships with a working template in `templates/code-drawn/`.
- `references/cutting-rules.md` — **how to cut any film so it looks edited, not assembled.** Shot length, holds, repeats, camera, which engine for which shot. Read before Step 8 on anything with more than one clip.
- `references/character-sheet.md` — **Step 0:** build a photoreal likeness lock for a recurring character (real face → retouch → pupil-level → turnaround + expressions + full-body). Also covers the **Seedance likeness gate**, the synthetic-character fast path via Seedream, and the **Wan + LoRA scale path** for campaigns. Read before any video featuring a recurring person.

## Scripts (`scripts/`)
| Script | Does |
|---|---|
| `gen_sheet_seedream.sh` | **DEFAULT sheet generator** — ByteDance Seedream 5 (text-to-image, or v5 edit with up to 10 refs). Best odds against Seedance's likeness gate; probe, don't assume |
| `gen_sheet.sh` | Legacy fallback via gpt-image-2. **Never for photoreal humans headed to Seedance** — see Rule 11 |
| `gen_vo.sh` | Voiceover via OpenAI TTS |
| `render_seedance.sh` | fal Seedance 2.5 reference-to-video (4-30s single pass; image/video/audio refs routed by extension; `TENFRAME_TIER=fast` = 2.0 cheap-test tier) |
| `assemble.sh` | Concat clips + fit VO + mix VO over ducked ambient |
| `render_i2v_kling.sh` | **Kling v2.5 turbo pro i2v with a TAIL FRAME** — animates INTO a designed composition. Accepts faces where ByteDance rejects them. Duration is "5" or "10" ONLY; native 1080x1920 |
| `render_i2v_endframe.sh` | Same end-frame technique on Seedance, when you need a duration Kling cannot give you |
| `slice_sheet.py` | Slice a contact sheet into individual panel images for per-shot referencing. Passing the whole grid transfers STYLE but not BLOCKING — each panel is ~260x180 in the sheet and gets downsampled again. See `references/stickman.md` § Slice the board |
| `capture_html.sh` | Frame-perfect CDP capture of an HTML animatic (crisp type, free re-renders) |
| `cut_gate.py` | Checks a finished film for the picture mistakes people notice: shots too short, the same picture twice, text gone too fast. `python3 scripts/cut_gate.py film.mp4` |
| `render_h3.sh` | Second renderer (MiniMax H3 on fal), up to 15s and 4K. Use it when Seedance rejects a render or you want more resolution for less money |
| `render_i2v_travel.sh` | One start frame, camera travels INTO the scene (walkthroughs) |
| `render_muse.py` | Muse Video 2 on fal. Best for one physical action: something slides, drops, pours or shuts |
| `gen_music.sh` | Instrumental bed via fal ACE-Step. Keep it instrumental: vocals fight the VO |
| `gen_captions.sh` | Forced-alignment captions from the FINAL VO (Rule 13) |
| `motion_onsets.py` | Frame-difference peaks — the only moments an SFX hit can land on. Few onsets = continuous motion = do not build an SFX bed |
| `duck_music.py` | Ducks a music bed under the VO. Use instead of `sidechaincompress`, which hangs on this material |
| `character_sheet/` | **Step 0 toolkit** — `setup.sh`, `extract_frames.sh`, `retouch.sh` (+ `prompts/`), `gen_fullbody.sh`, `cutout_level.py` (pupil leveling), `cutout_body.py`, `compose.py`. Builds a character sheet from a capture video. |

## Common mistakes
- Generating a sheet before the script is agreed → drift + rework. Co-write first.
- Generating the sheet and rendering in the same turn → paying for a board nobody approved. Stop at the sheet, every time.
- Assuming 16:9/15s → wrong format. Confirm both.
- Describing the product in words instead of passing its image → wrong product.
- Timing the VO to when each beat BEGINS, on a cut built from end frames → every line lands a beat early (Rule 14).
- Building an SFX bed by repeating one sample at a regular interval → it comb-filters into an audible pitched tone. Measure peak/median on the bed; under ~30x is noise, hundreds means you made a note.
- Running ANY paid render in the FOREGROUND. The 10-minute tool limit kills the polling loop, you lose the `status_url`, and the job finishes on fal with nobody listening — billed, undelivered. A 30s/720p Seedance pass exceeds it; so does a **15s/2K H3 pass**, which is why "only for anything over 15s" was the wrong rule and cost a second render. **Every `render_*.sh` call runs detached. No duration or price is low enough to be an exception.**
- Hand-rolling the fal/ffmpeg commands on Sonnet → the bundled scripts exist because those commands have sharp edges. Run them.

## After the render
1. Play the whole film once with the sound on and once muted.
2. Run `python3 scripts/cut_gate.py final.mp4` and look at every flag. A flag is a question, not a verdict: a long pan over one scene can trip it.
3. Check the style's one tell in `references/ai-tells.md`.
4. Show the user the finished file and say plainly what you checked and what you did not.
