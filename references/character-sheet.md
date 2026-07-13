# Character Reference Sheet — Step 0 (consistent characters)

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
