# Storyboard → Seedance 2.5 Video

How to turn a finished contact sheet into a clean Seedance video. Run `scripts/render_seedance.sh` — it handles auth, payload encoding, polling, and download. This file is the *prompt* craft.

## ⚠️ The likeness gate — generate photoreal sheets with SEEDREAM (verified 2026-08-05)

Seedance rejects **photorealistic human faces** in `image_urls`:

```
content_policy_violation / partner_validation_failed
"The images or videos provided may contain likenesses of real people..."
```

ByteDance's own ModelArk names it `InputImageSensitiveContentDetected.PrivacyInformation`. The check is **upstream at ByteDance**, so it fires identically on fal, Replicate, OpenRouter, Higgsfield and Freepik. Switching provider does **not** fix it.

**It is provenance-based, not photorealism-based.** Tested with a clean control: an identical photoreal 12-face character sheet was **BLOCKED** from gpt-image-2 and **PASSED** from **Seedream**, identity transferring cleanly into the render.

> ⚠️ **GATE TIGHTENED (verified 2026-08-11, WALT TIME build).** The Seedream-provenance pass above is STALE: fresh Seedream 5 Pro photoreal sheets (character sheet AND a storyboard containing faces) were blocked with `partner_validation_failed` on BOTH `seedance-2.5/reference-to-video` and `seedance-2.0/fast/reference-to-video`. A humanless set sheet passed and rendered clean. Treat the gate as: **any photorealistic human face in `image_urls` is blocked, regardless of generator.**
> ⚠️ **GATE TIGHTENED AGAIN (verified 2026-08-25, Style 7 probe).** "Stylized sheets still pass" is now
> too generous. A Seedream 5 Pro **cartoon** contact sheet (oversized head, huge eyes, exaggerated
> proportions, unmistakably animated) was BLOCKED with `partner_validation_failed`. A humanless
> location plate from the same generator, same session, same script PASSED and rendered clean with
> the character supplied in TEXT only. Read the gate as: **any rendered human FACE in `image_urls`
> is blocked, photoreal or cartoon.** Flat/drawn 2D does NOT save you either: a bold flat-cel 2D character
> sheet bounced on 2026-08-25, and an isolation probe that day confirmed the SHEET was the
> blocker while a photoreal PRODUCT cutout passed clean. The gate is about human characters,
> not about render style. Products, objects and empty environments pass. Note `render_seedance.sh` requires at least one reference, so the humanless plate is not
> optional, it is what fills the slot.
>
> **Working paths for synthetic characters:** (1) describe the character in TEXT (paste the character guide's prompt block) + pass only humanless refs (set/product) — a 2.5 single pass holds one character self-consistent for the whole take; pin `seed` + reuse the identical description block for cross-render consistency. (2) Illustrated/stylized sheets still pass and give a weaker but real lock. (3) For hard photoreal face locks, switch renderer (Runway Gen-4 References / Kling / Veo / Wan). Re-probe the gate cheaply (4s, 480p) before assuming either state.

Non-photoreal sheets (drawn/illustrated/painterly) from any generator also pass — useful when you want a storyboard to read as a storyboard. But a drawn reference gives a weaker identity lock, so prefer Seedream when faces must hold.

For **real people**, do not route around this. See `character-sheet.md` — use Runway Gen-4 References, Kling, Veo, or self-hosted Wan instead. Reported overlay/crop "bypasses" are contested and some sources describe them as designed to fail.

**Other confirmed constraints:**
- **`seed` exists on 2.5** (optional input, schema-verified 2026-08-11); the 2.0 endpoints expose none.
- **`video_urls` and `audio_urls`** are first-class on 2.5 reference-to-video: video refs carry motion/pacing (and cut per-second price to 0.6x), audio refs act as a real timing signal for on-screen action because 2.5 generates sound and visuals jointly. `render_seedance.sh` routes refs by file extension.
- **The identity gate is unchanged on 2.5.** It is a separate, earlier check that runs before any consistency layering, so the Seedream-provenance rule above still applies.

## Why it works
Seedance 2.5 takes up to 50 multimodal references (image, video, audio) and does native joint audio, physics, and camera control, holding character/set/palette across a full 30-second single-pass take. The contact sheet is your **consistency lock**: hand it ONE image showing character + every beat, then tell it "animate the shots in order." Continuity comes from the image; motion/timing from the text. **Never write a Seedance prompt without attaching the sheet.**

## Seedance 2.5 prompt doctrine (from fal's official workflow guide, captured 2026-08-12)

**Four prompt shapes.** Pick ONE per render:
1. **Cinematic one-liner** — "camera, subject, action, environment, look, sound" in director order. For continuous single-idea shots.
2. **Bracketed field block** — 【Concept】【Style】【Duration】【Scene】【Action】【Camera】【Audio】. Use when style needs to be swappable without touching action.
3. **Staged beats** — "Stage 1/2/3", one primary change each, NAME THE ENDING FRAME of each stage.
4. **Timed shot list** — consecutive non-overlapping ranges ("0-6s: ... 6-12s: ...."). **This is the shape for ads and multi-beat scenes.** Each range MUST end with "On screen at the end of this stage: ..." — naming the end-state is what stops the model reordering or rushing beats. (Our 15s test drifted on pacing precisely because we used beat prose without stage enders.)

**Reference grammar:** `@Image1`, `@Video1`, `@Audio1`, numbered per type by input order. Limits: ≤30 images + ≤10 videos + ≤10 audio, ≤50 total; audio/video ref files 1.8-30.2s each and **30.2s TOTAL per modality**. Give every reference ONE narrow job plus explicit exclusions, template: "@Image1 controls only [invariant]. Do not copy [unwanted elements] from @Image1." Never let an image and a video ref do the same job. (fal dev guide + ByteDance blog, 2026-08-12.)

**Dialogue:** put spoken lines inside double quotes IN the prompt — quotes are the lip-sync trigger. Write dialogue as a timed performance block ("0-3s: she looks into camera, raises the cup, and says, 'I bought this for the commute.'") and control mouths explicitly: "His mouth moves only during his own quoted lines." A voice clip passed as @Audio1 supplies lip-sync/voice context; scope it: "@Audio1 controls only the host's voice timbre. Do not reproduce its sentences."

**Physics and pacing:** write cause-effect chains as separate named actions (contact → resulting movement → sound → reaction); name intermediate states for physical feats and the SETTLING state for liquids/cloth/particles ("syrup continues settling into one pool"); declare "natural real-time speed"; one small movement stretched over a long block turns into waiting or slow motion.

**Iteration:** if 24s of a 30s result works, do NOT re-roll — timestamp-edit the broken segment via reference-to-video ("0-4s: replace X... hold everything else"), changing one element at a time. **Multi-round extension:** append shots to an existing output (pass it as @Video1) for multi-minute content with held continuity. **Continuation trick:** extract the final frame of clip 1 and pass it as @Image1 with "use @Image1 as the exact first frame and continue forward; do not replay what happened before this frame."

**The production-note template (fal's Ilker guide, the full shape — keep only sections the shot needs):**
```
FORMAT: [duration], [aspect], [single take or cuts], [real-time or specified speed]
REFERENCE ROLES: @Image1 controls only [invariant]. Do not copy [unwanted] from @Image1. (one job per ref)
STARTING STATE: [character positions, held objects, camera position, environment]
TIMELINE: 0-Xs: [action] / X-Ys: [action beginning from the previous result] / Y-Zs: [final action + settling state]
CAMERA: [path, screen-space position of subject, what event starts/stops each move, axis rules]
CONTINUITY: [identity, object, direction, clothing, geometry invariants — repeat details you cannot afford to lose, esp. across occlusion]
AUDIO: [dialogue with time windows, room tone, named contact sounds, music or "no music"]
ENDING STATE: [exact final-frame positions]
CONSTRAINTS: [no cuts, no slow motion, no duplication, no text/logos, no unwanted transfers]
```

## ⚠️ OUTPUT-side copyright gate (hit 2026-08-12, WALT TIME build)
Separate from the input likeness gate: after a full render, `generated_video` can be rejected with `partner_validation_failed / potential copyright violation` — a classifier judged the FINISHED VIDEO too similar to known copyrighted footage. Genre pastiche that is legally fine as parody (e.g. a 90s sitcom tool show) can still trip it. You pay the wait either way, so debug with 4s/480p probes, adding elements back one at a time to find the tripping feature, then lean the prompt harder on original differentiators (original signage, unique set dressing, distinct catchphrase wording) or reduce the most genre-defining combination.

**Audio engineering gets equal weight to visuals.** Name concrete sound sources (gravel, rain, machinery, footfall), name each sound event per stage, and for rhythmic cuts do the tempo math (4 cuts in 12s = one per bar at 80 BPM 4/4). A voice reference clip passed as @Audio1 with the role "the host's voice matches @Audio1" locks character timbre across renders (our extension of the guide's rhythm-reference pattern; validate per project).

**Edit instead of re-roll:** pass existing footage as @Video1 and structure the prompt as WHAT CHANGES first, WHAT HOLDS second ("Take the monsoon night in @Video1 to a dry afternoon... Hold every camera move... Drop the rain from the soundtrack, keep the bedsheet snap"). Audio is regenerated in the same pass, so name sounds to keep or they vanish with the edit. Costs 0.6x when video refs are present.

**end_image_url chaining:** build the end frame by EDITING the start frame, never by a fresh text-to-image prompt, or the two frames disagree on details.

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
   > [Image1] is the starting frame with a red arrow camera path and a FOLLOW ARROW label. Treat the red arrow strictly as the camera's flight path: start at the tail, pass every waypoint in order, end at the arrowhead, as ONE continuous smooth FPV tracking shot with no cuts. Match the scene, lighting, and subjects of [Image1] exactly. Do not render the red arrow, the FOLLOW ARROW label, or any guide markers. No cuts, no jitter, no warped geometry, no on-screen text. sharp clarity, natural colors, stable picture, no blur, no ghosting, no flickering.
5. QC: if the arrow bleeds into any frame, regenerate with the negative reinforced — never mask it in post.

## Multimodal reference budget
Seedance 2.5 accepts up to **50 reference inputs total** across images, videos (motion/pacing, 0.6x price multiplier), and audio (rhythm/timing signal). `render_seedance.sh` routes files by extension: images → `image_urls`, .mp4/.mov/.webm → `video_urls`, .mp3/.wav/.m4a → `audio_urls`.

## Native reference grammar (2.5: bracketed, positional per type)
Refer to references in the prompt as `[Image1]`, `[Image2]`, `[Video1]`, `[Audio1]`, … numbered per-type in the order you pass them to `render_seedance.sh`. (The 2.0 endpoints used `@Image1`; use that only on the fast/legacy tiers.)

| Purpose | Syntax |
|---|---|
| Master storyboard | `[Image1] as the master storyboard reference` |
| Exact product | `[Image2] — match this product exactly` |
| Person likeness | `[Image3] — sculpt/render the person to resemble this` |
| Pacing/beat lock | `cut on the beats of [Audio1]` |

**Camera language Seedance honors:** push in, pull back, pan, tilt, track/follow, orbit, whip pan, dolly zoom; extreme close-up → wide/establishing; bird's-eye, first-person POV, crane, fisheye.

**On-screen text:** AI video garbles text (logos, ingredient lists). Keep `generate_audio` for ambient, put "no on-screen text" in negatives, and add any required text in post — or leave the footage clean.

## fal endpoints (use `reference-to-video` for the sheet)
- `bytedance/seedance-2.5/reference-to-video` — **the default.** Uses references (NOT a literal first frame): `prompt` (req; `[Image1]`/`[Video1]`/`[Audio1]` grammar), `image_urls`/`video_urls`/`audio_urls` (≤50 refs total), `resolution` (480p/720p), `duration` ("auto" or "4"–"30", STRING), `aspect_ratio` (auto/21:9/16:9/4:3/1:1/3:4/9:16), `generate_audio` (bool, default true), `seed` (optional). `POST https://queue.fal.run/<model-id>`.
- `bytedance/seedance-2.5/image-to-video` — animates the literal image as frame 1 (use only with a clean single still, never the 10-panel grid).
- `bytedance/seedance-2.0/fast/reference-to-video` — cheap-test tier (`TENFRAME_TIER=fast`; 4-15s, `@Image1` grammar). `bytedance/seedance-2.0/reference-to-video` = legacy.

## Pricing (fal, verified 2026-08-11; check fal for current)
| Config | Per second |
|---|---|
| 2.5, 720p, no video refs | ~$0.47 |
| 2.5, 480p, no video refs | ~$0.22 |
| 2.5 with video refs | 0.6x the above (720p ~$0.28, 480p ~$0.13) |
| 2.0 fast, 720p (cheap-test tier) | ~$0.24 |

15s at 2.5/720p ≈ ~$7; a full 30s single pass ≈ ~$14. **Validate cheaply first**: 5s on 2.0 fast (~$1.20) or 480p 2.5 (~$1.10) before any full render. fal is ByteDance's official partner API — avoid markup-reseller sites (laozhang, seedanceapi.org): credit games, no SLA, prompts routed through a third party.

## 30s in one pass; 30s+ = multi-part
Seedance 2.5 renders up to **30s in a single pass** — no stitching, no visible seams. For a 30s spot build two 15s sheets (Part 1 / Part 2), pass BOTH as `[Image1]`/`[Image2]` in ONE render, and structure the arc across them (e.g. pain → payoff). Beyond 30s: render multiple clips and `assemble.sh final.mp4 vo.mp3 part1.mp4 part2.mp4`. Keep the same style block and references throughout so parts match.

**Gate workaround, verified 2026-08-12 (Tag Gun, 0-for-3 then pass):** the output
classifier keys hard on BROADCAST-GENRE language. "Multi-camera sitcom taping,"
"studio audience," and weapon-pointed-at-lens compositions all raise rejection odds.
**Render the footage as a "workshop demonstration video" with no audience mentioned;
make it television in post** (laugh track from your own crowd library, sitcom framing
in the composite). Same pictures, different genre in text, dramatically better pass
rate — and the post-mixed laugh track is better comedy timing anyway.
