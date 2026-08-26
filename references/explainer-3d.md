# Style 7: Exaggerated 3D Explainer

The vertical "what actually happens when..." short. Oversized-head characters, hyperdetailed
slightly dreamlike environments, aggressive camera, one curiosity loop opened in the first 2
seconds and paid off at the end. 9:16, 20 to 60 seconds, narration-synced visual payoffs.

**Read `scriptcraft.md` first.** The 6 laws are the format. This file is the production spec.

**The golden rule: never ask one generation to solve the whole video.** The script controls the
story. The keyframes control what exists. Image-to-video controls how it moves. Every failure in
this format traces back to collapsing those three jobs into one prompt.

---

## The likeness gate applies to this style too. Probe it, then fall back

Do not assume a cartoon sheet is safe to pass as a reference. **Verified 2026-08-25:** a Seedream
Style 7 contact sheet, with an unmistakably cartoon character (oversized head, huge eyes,
exaggerated proportions), was **rejected** by Seedance with
`content_policy_violation / partner_validation_failed`. Stylized proportions are not a pass, and
Seedream provenance is not a pass either.

**The gate is unstable session to session.** It has flipped between provenance-based and
face-based more than once (see the dated log in `seedance-conversion.md`). So do not memorize a
verdict, run the ladder:

1. **Probe the sheet first.** Fire one 4s/480p render with the sheet as `[Image1]`. Input-side
   rejections happen before render and are **not billed**, so this costs nothing but a minute. If
   it passes, you get the strongest identity lock available and you are done.
2. **If it bounces, switch to the plate route.** This one has never failed:
   - Keep the contact sheet as **your** artifact: the shot plan and continuity spec. It just never
     enters `image_urls`.
   - Generate a **humanless location plate** with `gen_sheet_seedream.sh`. Say "no person, no
     character, no face, no hands anywhere in the image" explicitly, or the model adds one.
   - Put the **character entirely in TEXT**, one identity paragraph pasted verbatim into every
     render, and pin `seed` so it holds across renders. Reuse exact tokens: "teal hoodie" every
     time, never drifting to "green hoodie." Token drift is identity drift.
   - Scope the plate narrowly: `[Image1] controls only the environment, the lighting, and the
     color palette. There is no person in [Image1]; render the character described below into
     the scene.`

`render_seedance.sh` targets `reference-to-video`, which requires at least one reference, so the
humanless plate is what fills that slot. For a genuinely reference-free shot, the endpoint is
`bytedance/seedance-2.5/text-to-video` instead.

This is still the lowest-friction narrative style in the skill, because a synthetic cartoon
character needs no consent, no capture session, and no alternate renderer. Worst case it lives in
the prompt rather than in the reference.

## Idea filter (all five must be yes)

1. Can the idea be explained **visually**?
2. Does it create an **immediate question**?
3. Can the answer **escalate**?
4. Does the explanation produce a **visual payoff**?
5. Does it fit in **20 to 60 seconds**?

**Good:** what happens inside your stomach when you swallow gum. Why your phone gets hot while
charging. What your muscles are doing during a cramp. How noise-cancelling actually works.

**Bad:** anything purely conceptual with no visual form. Anything needing 3+ minutes. Anything
whose payoff is text on screen.

If the user brings an idea that fails the filter, say which of the five it fails and offer two
reframes that pass. Do not build a video on a failed filter and hope the render saves it.

## Script shape

`HOOK (0 to 2s) → SETUP → ESCALATION → EXPLANATION → VISUAL PAYOFF → CLOSE`

- Short sentences. Every sentence creates one obvious visual.
- One open loop, opened early, answered at the payoff.
- Write for the ear, not the page. Read it out loud.
- Leave room for reaction shots, impacts, reveals, camera changes.
- **30 to 45 seconds needs roughly 8 to 12 visual beats.** More than that and nothing lands.
- Word budget: roughly 28 to 32 words per 15 seconds of VO. Write the copy to fit the clip.

**As an ad:** the open loop is the belief gap and the payoff is the mechanism. See
`scriptcraft.md` § When the script is an ad. Keep the offer and CTA in the VO and in post overlay,
never in the render.

## Character Bible

Lock the character once, protect it across every shot. Save as `character-bible.md` in the project
folder and paste the identity block verbatim into every prompt.

```
CHARACTER BIBLE
Name:                [name]
Age range:           [age]
Type:                [stylized human / creature]
Proportions:         [head-to-body ratio, e.g. 1:3 exaggerated, 1:5 semi-realistic]
Face shape:          [round / oval / angular / square]
Eyes:                [size, color, shape, spacing]
Hair:                [style, color, length, texture]
Skin / material:     [color, texture, matte or glossy]
Wardrobe:            [exact items, colors, patterns]
Footwear:            [type, color]
Accessories:         [or "none"]
Color palette:       [3 to 5 exact colors]
Personality:         [2 to 3 traits that drive expression and posture]
Posture:             [upright / slouched / energetic]
Recurring faces:     [default, reaction, thinking]
Voice direction:     [one canonical string, reused in every gen_vo.sh call]

NEGATIVE CONSTRAINTS (append to every generation):
Do not change face shape, hair, wardrobe, proportions, or color palette between shots.
Do not add accessories not listed above.

APPROVED REFERENCES:
[master portrait] [full body] [expression sheet]
```

Build the references with `gen_sheet_seedream.sh`: one master portrait, one full-body, and one
sheet of 3 to 4 expressions (neutral, surprised, excited, confused). The **voice direction string
is part of the bible** so the narrator does not drift between clips.

### Character drift: problem, cause, fix

| Problem | Cause | Fix |
|---|---|---|
| Face changes between shots | No reference attached, or the prompts differ | Attach the same master portrait to every generation and copy the identity block verbatim |
| Proportions shift (head shrinks, body stretches) | Model defaulting toward realistic proportions | State the exact head-to-body ratio in every prompt; add "maintain exaggerated proportions" to negatives |
| Wardrobe changes randomly | Wardrobe under-specified | List exact items, colors, and patterns in every prompt, not just the first |
| Character is unrecognizable | Text-only description, no reference image | Always approve a reference image first. Text descriptions drift hard |
| Accessories appear or vanish | Not covered by negatives | Add "do not add accessories not in the character bible" |
| Character drifts across separate renders | Different seeds | Pin `seed` on Seedance 2.5 and reuse the identical description block |

## Shot vocabulary

Every beat gets a camera intent. One primary camera move per shot, never five conflicting ones.

| Shot | Job |
|---|---|
| Establishing | Show the world, set context |
| Medium | Character explains or interacts |
| Close-up | Reaction, emotion, important detail |
| Extreme close-up | Tiny detail, body part, object reveal |
| Low angle | Comedy, scale, vulnerability |
| High angle | Power, overview, smallness |
| Push-in | Build curiosity or tension |
| Pull-out | Release, or reveal scale |
| Orbit | Show 3D form, or reveal information |
| Tracking | Follow the character through space |
| Whip pan | Pattern interrupt, comedic punch |
| Object macro | Move into or through an object to reveal the next idea |

## Shot list schema

For every shot record: number, start and end time, the exact narration line it supports, visual
description, character action, camera movement, environment motion, key prop, SFX opportunity, and
whether a new keyframe is required. Reuse a keyframe wherever the beat allows. Reuse is what keeps
this affordable.

---

## Production route

**Default: one contact sheet, one Seedance pass.** This is the tenframe way and it is both cheaper
and more consistent than N separate image-to-video calls.

1. **Character bible + references**: `gen_sheet_seedream.sh`, per the bible above.
2. **Contact sheet (planning artifact, not a render reference)**: build per `storyboard-anatomy.md` with the Style 7 block from
   `style-presets.md`. 10 panels, 2x5 grid, one beat per panel. The sheet image stays 16:9 for
   legibility; the video aspect is set at render.
   **STOP. Show the sheet to the user and get an explicit yes before any render, plate or prompt work (SKILL.md Rule 1, Gate B). Script approval is not board approval.**

3. **VO**: `gen_vo.sh vo.txt vo.mp3 <voice> "<bible voice direction>"`. Same voice string every time.
4. **Seedance prompt**: use the **timed shot list** shape from `seedance-conversion.md`.
   Consecutive non-overlapping ranges, and every range ends with "On screen at the end of this
   stage: ...". Skipping the stage-enders is why beats get reordered or rushed.
5. **Render**: `render_seedance.sh prompt.txt clip.mp4 <dur> 9:16 <sheet.png or plate.png>`. Which reference you pass depends on the gate probe. See the likeness-gate section above.
   Iterate at `TENFRAME_RES=480p` until the setup works, then re-fire the locked prompt at 720p.
6. **Assemble**: `assemble.sh final.mp4 vo.mp3 clip.mp4`.

**Fallback: per-shot keyframe then image-to-video.** Use only when a specific beat must be
pixel-exact (a product reveal, a diagram) or when the single pass keeps drifting on one shot.
Generate the still with `gen_sheet_seedream.sh`, confirm the still is correct before asking it to
move, then animate it with `bytedance/seedance-2.5/image-to-video`. Per-shot costs more and risks
seam mismatch, so do not make it the default.

**Regenerating one bad shot:** do not re-roll the whole video. Timestamp-edit the broken segment
via reference-to-video ("0 to 4s: replace X, hold everything else"), changing one element at a
time. See `seedance-conversion.md` § Iteration.

## Duration and cost

Seedance 2.5 renders up to 30 seconds in a single pass.

| Target | Route | 720p cost (approx) |
|---|---|---|
| 20 to 30s | ONE pass, one or two sheets passed together | $9 to $14 |
| 45 to 60s | Two passes, then `assemble.sh` | $21 to $28 |

Iterate every setup at 480p first (roughly $0.22/s, so a 30s validation is about $6.60). Never
open with a 720p render. Put the number in front of the user before committing.

## Audio

Generated audio stays on for ambient and foley. The narration comes from `gen_vo.sh` and is mixed
over ducked ambient by `assemble.sh`, so keep "no background music, no dialogue, no voiceover" in
the render negatives. Name concrete sound sources in the prompt (whoosh on camera moves, impact on
sudden events, room tone). Use silence deliberately in the beat before a payoff.

## QC gate: every item must pass before delivery

**Character:** same face across all shots. Same proportions. Same wardrobe. No extra limbs,
fingers, or objects.

**Story:** every visual matches the narration line it supports. Clear escalation from setup to
payoff. The payoff actually answers the hook question.

**Motion:** camera movement intentional in every shot. Physics believable for the style. No
unwanted background movement or artifacts.

**Platform:** 9:16, 1080x1920 export. Captions readable at scroll size on a 375px-wide phone. No
dead air in the first half second. AI disclosure where the platform requires it.

**Ads only:** no unapproved claim rendered on screen. Offer and price appear only in post overlay
or VO. Run the brand's compliance gate before upload.

**Look at the output before calling it done.** Extract a filmstrip and view it:
`ffmpeg -i clip.mp4 -vf "fps=1,scale=320:-1,tile=4x3" -frames:v 1 strip.jpg`

## Scaling

Add complexity only after the basic pipeline works. Never automate the creative judgment that makes
the video good. Automate the repetitive execution around it.

| Stage | What you add | When |
|---|---|---|
| First video | The pipeline above, one character, one idea | Now |
| Repeatable | Character vault, reusable prompt blocks, scene templates, idea bank | After 3 to 5 videos |
| Scale | Batch scripts, batch sheets, batch renders, winner replication from ad performance | After 10+ videos at consistent quality |
| Advanced | LoRA or identity training, programmatic editing | Only when volume justifies the setup time |

## Common mistakes

- Building the sheet before the script is signed off. Rework every time.
- Treating the likeness gate as settled. Probe it each session at 4s/480p. Input bounces are free.
- Assuming 16:9. This format is 9:16. Confirm aspect and duration before generating.
- Asking one prompt to do story, existence, and motion at once. Split the three jobs.
- Stacking camera moves ("orbit while pushing in while panning"). Sequence them instead.
- Rendering on-screen text. The model garbles it. Overlay in post or let the VO carry it.
- Re-rolling a whole 30s render to fix 4 seconds. Timestamp-edit instead.
- Opening at 720p. Validate at 480p first.
