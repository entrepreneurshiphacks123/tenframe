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

## The 5-layer prompt stack (order matters)
**Subject → Action → Camera → Style → Constraints.** Subject first pins identity; action gives the kinetic anchor; camera locks framing; style flavors without hijacking motion; constraints close as guardrails.
- **Separate subject movement from camera movement.** "spinning camera around a dancing person" confuses the model; "the dancer spins slowly, camera holds fixed framing" is two clean directives.
- **One subject is safest.** Two work if spatially separated; three or more is unreliable.
- **Speed modifiers:** imperceptible / slow / gentle (safest default) → smooth / controlled → dynamic / swift (caution). **"fast" is the most dangerous word in Seedance** — fast camera + fast subject + busy scene = jitter. Make only ONE element fast.
- **Compound camera moves: sequence, don't stack.** "start: slow dolly-in, then: gentle pan right for the final 2 seconds."

## Style layer: lighting is the biggest lever
Lighting has the single largest quality impact of any prompt element. If a prompt is weak, add lighting first.
- **Lighting:** golden hour (best quality-per-word), rim light against dark background, soft key from 45 degrees (talking heads), overcast diffused light (kills flicker), motivated lighting from practical source, volumetric fog, chiaroscuro.
- **Grade:** teal and orange, bleach bypass, warm/amber, crushed blacks, pastel.
- **Film anchors:** "cinematic film tone, 35mm" (most reliable), 16mm handheld, anamorphic lens flare, documentary-style handheld.
- ⚠️ "Cinematic" alone is unpredictable — always pair with texture, lighting, or a film reference.
- ⚠️ "glow / glimmer / glints" invite specular flicker — use "steady intensity" or "diffuse" instead.

## Quality constraint suffix (append to every generation)
Character prompts always carry: avoid jitter, avoid bent limbs, avoid identity drift, avoid temporal flicker, no distortion, maintain face consistency. Then the universal suffix: `sharp clarity, natural colors, stable picture, no blur, no ghosting, no flickering`.

## Arrow-path camera direction (FPV one-shots)
For multi-waypoint continuous camera flights (fly over the roof → in the window → through the interior), text direction fails: Seedance honors 2-3 beats and renders the rest as cuts. Encode the path VISUALLY instead:
1. Generate the starting frame (gpt-image-2 or a real photo). It must show every space the path passes through, in the deploy aspect ratio.
2. Draw a **red arrow** tracing the exact flight path (Figma/Photoshop/iPad): tail = camera start, waypoints in order, arrowhead = end. Straight push, orbit, multi-waypoint architectural reveal, or spiral all work.
3. Add a **FOLLOW ARROW** label top-right: yellow or white bold sans-serif, 20-30pt. Without the label the arrow gets treated as scene content.
4. Render via `reference-to-video` (NOT image-to-video — the annotated frame must be a reference, not literal frame 1) with a prompt like:
   > @Image1 is the starting frame with a red arrow camera path and a FOLLOW ARROW label. Treat the red arrow strictly as the camera's flight path: start at the tail, pass every waypoint in order, end at the arrowhead, as ONE continuous smooth FPV tracking shot with no cuts. Match the scene, lighting, and subjects of @Image1 exactly. Do not render the red arrow, the FOLLOW ARROW label, or any guide markers. No cuts, no jitter, no warped geometry, no on-screen text. sharp clarity, natural colors, stable picture, no blur, no ghosting, no flickering.
5. QC: if the arrow bleeds into any frame, regenerate with the negative reinforced — never mask it in post.

## Multimodal reference budget
Seedance 2.0 accepts up to **9 reference images + 3 video clips (camera-motion/pacing reference) + 3 audio tracks** in one generation. Our pipeline currently passes images only; verify fal's schema for video/audio reference params before relying on them.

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
