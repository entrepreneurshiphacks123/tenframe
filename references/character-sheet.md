# Character Reference Sheet — Step 0 (consistent characters)

> ## ⚠️ READ FIRST — the Seedance likeness gate (verified 2026-08-05)
>
> Seedance rejects **photorealistic human faces** in reference images:
> `content_policy_violation` / `partner_validation_failed` (ByteDance's own ModelArk name:
> `InputImageSensitiveContentDetected.PrivacyInformation`). The gate is **upstream at ByteDance**,
> so it fires identically on fal, Replicate, OpenRouter, Higgsfield and Freepik. Origin: a Feb 2026
> incident where an uploaded face photo produced an unauthorised voice/likeness; ByteDance then
> suspended real-person reference input model-wide.
>
> **The gate is PROVENANCE-based, not photorealism-based.** Tested directly: an identical photoreal
> 12-face sheet was **BLOCKED** when made by gpt-image-2 and **PASSED** when made by **Seedream**,
> with the identity transferring cleanly into the render. ByteDance recognises its own output.
>
> **So, routing by character type:**
>
> | Character | Sheet generator | Renderer |
> |---|---|---|
> | **Synthetic / invented** (archetype, cast family, fictional spokesperson) | `gen_sheet_seedream.sh` ✅ | Seedance fine |
> | **Real person** (founder, the user, a hired actor) | this file's capture pipeline | **NOT Seedance.** Use Runway Gen-4 References / Kling / Veo / self-hosted Wan |
>
> Do **not** route a real person's face through Seedream to dodge the gate. The gate exists because of
> a genuine likeness-abuse incident; for a real person you need their consent and a renderer whose
> policy is impersonation-based (Runway) rather than blanket-blocking. Seedream-laundering a real face
> is a ToS problem and an ethics problem, not a clever workaround.
>
> Reported "bypass" tricks (scenery overlays, red-cross banners, crops) are contested in the wild and
> explicitly described by some sources as designed-to-fail. Do not build production on them.

Build a **photoreal likeness lock** for a recurring character (a founder, the user, a spokesperson) so the video model holds the same face/build across every shot. This is the upstream asset: build once, then pass it as a reference image into `gen_sheet.sh` and `render_seedance.sh` for every storyboard/render.

> A line of text ("a 35yo man with a beard") drifts. A model sheet — the same person from every angle + expression on one image — doesn't. Same lesson as Rule 4 (pass the real asset, don't describe it).

## What a character sheet is
One image: **turnaround** (front · 3/4 · profile · [back]) + **expression row** (neutral · confident · smile · laugh · intense · surprised) + optional **full-body turnaround**. Plus a name plate + spec line (height/build/wardrobe).

## Source: real person → real face
The best sheets use the person's REAL face, not an AI invention. Have them film a **30–45s seated clip**: look at camera, slowly turn head left/right (gives 3/4 + profile), then run expressions (neutral, smile, laugh, surprised, talking/intense). One sheet needs ~8–9 good frames.

## Pipeline (`scripts/character_sheet/`)
Run the scripts — they encode the sharp edges (gpt-image closing smiles, dark-pant anchoring, pupil tilt).

```bash
cd scripts/character_sheet
./setup.sh ~/proj/.csvenv                      # venv: rembg, mediapipe, scipy, pillow + landmarker model
./extract_frames.sh capture.mov ~/proj/frames  # 1fps stills — then VIEW and pick best per angle/expression
# retouch each chosen frame (identity-locked). Use mouth_lock for ANY teeth/smile frame:
export OPENAI_API_KEY=$(security find-generic-password -s OPENAI_API_KEY -w)
./retouch.sh ~/proj/frames/s05.jpg ~/proj/ret/s05.png prompts/face.txt
./retouch.sh ~/proj/frames/s09.jpg ~/proj/ret/s09.png prompts/mouth_lock.txt   # smile/laugh
# (optional) full-body turnaround from the front face:
./gen_fullbody.sh ~/proj/ret/s05.png ~/proj/fullbody "a tall man ~6'3 ~210lb, black tee, grey joggers, navy sneakers"
# cut out + LEVEL pupils (faces) and bodies:
~/proj/.csvenv/bin/python cutout_level.py --in ~/proj/ret --out ~/proj/lvl --model face_landmarker.task --profile s26
~/proj/.csvenv/bin/python cutout_body.py  --in ~/proj/fullbody --out ~/proj/body
# compose the master sheet from a config:
~/proj/.csvenv/bin/python compose.py --config ~/proj/sheet.json --out MASTER.png
```

`sheet.json` keys: `title`, `subtitle`, `face_dir`, `body_dir`, `body`, `angles`, `expressions`, `footer`
(see header of `compose.py`). Omit `body`/`body_dir` for a face-only sheet.

## Hard-won rules (do not skip)
1. **Pass the real face as the reference — never let the model invent it.** This is the whole point.
2. **1 → approval → scale.** Retouch ONE frame, confirm "still them," then batch the rest.
3. **Mouth-lock smiles.** gpt-image neutralizes/garbles teeth — use `prompts/mouth_lock.txt` for any teeth-showing frame, and pick a frame whose smile is unambiguous (subtle smiles get closed).
4. **Level the pupils.** Phone-cam frames are tilted 2–9°. `cutout_level.py` rotates each face so the inter-pupil line is horizontal (mediapipe iris landmarks), then `compose.py` places every face at the same eye-line height (also fixes "head sits too high"). Profiles have one eye → level by torso axis (`--profile`), or pass `--profile-angle N` to set it by eye.
5. **Retouch dial (default):** hair styled/dried · teeth + eye whites brightened · jaw + under-chin tightened · neckline cleaned. Keep it subtle — over-smoothing turns them into a stranger.
6. **Full-body wardrobe traps:** gpt-image copies the reference SHIRT color onto the pants (everything goes dark), and resists color requests. Generate, then do a **targeted recolor pass** ("recolor ONLY the trousers to light grey, keep everything else identical"). Same trick for shoes.
7. **Save the result as the character's canonical sheet** and register it in memory so future work auto-uses it (e.g. `~/Documents/tenframe/assets/characters/<name>/`).

## Reference build
A finished sheet lives at `assets/characters/<name>/` (local-only, gitignored): master sheet + 4 body shots + 9 face stills + cutouts, with a `README.md` describing the person's locked look.

---

## Synthetic characters — the fast path (no capture needed)

For an **invented** character (cast family, archetype, fictional spokesperson) skip the whole capture/retouch pipeline. One Seedream call produces a usable identity sheet:

```bash
export FAL_API_KEY=$(security find-generic-password -s FAL_API_KEY -w)
scripts/gen_sheet_seedream.sh identity_prompt.txt character_sheet.png
# then pass it straight into the render
scripts/render_seedance.sh beat1.txt beat1.mp4 5 9:16 character_sheet.png
```

Sheet prompt layout: full-body turnaround (front / 3-4 / profile / back) + head turnaround + expression row + a **specific** character description. Specificity carries the lock — "Warm hazel eyes, faint freckles across the bridge of the nose, 168cm" beats "pretty brunette."

**Reuse verbatim description tokens** in every downstream prompt. "Emerald eyes" every single time, never drifting to "green eyes." Token drift is identity drift.

## Scale path — LoRA (when a reference sheet stops holding)

A reference sheet starts drifting past roughly **10-20 separate generations**. For a campaign that needs one character across dozens of clips, train the identity into weights instead of re-inferring it every render:

1. Generate 12-25 stills of the character with Seedream (varied angle, expression, lighting, framing).
2. Train a character LoRA on **Flux.1 Dev** (stills) and/or **Wan 2.2+** (video). Roughly **$5-20 and under an hour** on a cloud trainer; ~$4-5 per 1000 steps on fal.
3. Generate unlimited on-model stills, or render video directly from the Wan LoRA.

**Wan 2.2+ is the gate-free lane:** Apache 2.0 open weights, self-hostable, **no likeness classifier at all**, ~$0.10/s flat on fal. For the specific failure where a face holds on frame 1 then drifts as the character turns or smiles, the practitioner fix is the **"Stand-In" preprocessor workflow** (ComfyUI/Civitai) which trains identity-under-change rather than identity-at-one-pose.

Practitioner consensus stack, in order of volume:

| Volume | Approach | Why |
|---|---|---|
| One spot | Seedream sheet → Seedance | Cheapest, fastest, no training |
| A campaign | Seedream sheet → Runway Gen-4 References / Kling Elements / Vidu Q2 | Real reference features, no ByteDance gate |
| High volume | Flux/Wan character LoRA → Wan 2.2+ self-hosted | Trained identity, zero drift, no per-second billing |
