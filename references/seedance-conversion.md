# Storyboard → Seedance 2.0 Video

How to turn a finished contact sheet into a clean Seedance video. Run `scripts/render_seedance.sh` — it handles auth, payload encoding, polling, and download. This file is the *prompt* craft.

## Why it works
Seedance 2.0 takes image + text references and does native audio, physics, and camera control. The contact sheet is your **consistency lock**: hand it ONE image showing character + every beat, then tell it "animate the shots in order." Continuity comes from the image; motion/timing from the text. **Never write a Seedance prompt without attaching the sheet.**

## The 6 rules that make it land
1. **One action per shot** — 1.5s renders one beat, not three.
2. **Lock timing** — "15 seconds, 10 shots, ~1.5s each, clean cuts."
3. **Reference the sheet by order** — "animate the shots in order; do not skip, reorder, merge, or invent."
4. **Direct the camera per shot** — push-in on reveals, top-down on pours, handheld follow on walking.
5. **Audio = environment/foley only for ads** — "no background music, no dialogue/voiceover" (add the VO in post). Native music is generic; ambient reads as real.
6. **Always add negatives** — "no on-screen text, no extra characters, no warped hands, no scene cuts mid-shot, no style drift."

## Native `@` reference grammar
fal assigns each reference image a role; refer to them in the prompt as `@Image1`, `@Image2`, … in the order you pass them to `render_seedance.sh`.

| Purpose | Syntax |
|---|---|
| Master storyboard | `@Image1 as the master storyboard reference` |
| Exact product | `@Image2 — match this product exactly` |
| Person likeness | `@Image3 — sculpt/render the person to resemble this` |

**Camera language Seedance honors:** push in, pull back, pan, tilt, track/follow, orbit, whip pan, dolly zoom; extreme close-up → wide/establishing; bird's-eye, first-person POV, crane, fisheye.

**On-screen text:** AI video garbles text (logos, ingredient lists). Keep `generate_audio` for ambient, put "no on-screen text" in negatives, and add any required text in post — or leave the footage clean.

## fal endpoints (use `reference-to-video` for the sheet)
- `bytedance/seedance-2.0/reference-to-video` — uses image(s) as reference (NOT a literal first frame). **This is the one for a contact sheet.** Fast variant: `bytedance/seedance-2.0/fast/reference-to-video`.
- `bytedance/seedance-2.0/image-to-video` — animates the literal image as frame 1 (use only with a clean single still, never the 10-panel grid).
- Schema: `prompt` (req), `image_urls` (array; ≤9, ≤30MB each), `resolution` (480p/720p/1080p), `duration` (auto/4–15s), `aspect_ratio` (auto/16:9/9:16/…), `generate_audio` (bool). Endpoint: `POST https://queue.fal.run/<model-id>`.

## Pricing (fal, verified 2026-06; check fal for current)
| Tier | 720p |
|---|---|
| Fast (`.../fast/...`) | ~$0.24/sec |
| Standard | ~$0.30/sec |

15s ≈ ~$3.60 (fast) / ~$4.50 (standard). 30s = two 15s clips. Validate cheaply at 5s (~$1.20) before a full render. fal is ByteDance's official partner API — avoid markup-reseller sites (laozhang, seedanceapi.org): credit games, no SLA, prompts routed through a third party.

## 30s+ (multi-part)
Seedance caps at 15s. Build two sheets (Part 1 / Part 2), render two clips, then `assemble.sh final.mp4 vo.mp3 part1.mp4 part2.mp4`. Structure the arc across parts (e.g. pain → payoff). Keep the same style block and references in both so they match.
