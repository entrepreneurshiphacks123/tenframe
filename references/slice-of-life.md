# Slice-of-Life Cinematic

15 seconds of intimate, non-verbal character story: one person, one setting, one emotional arc, product incidental. This format does a different job than direct response. It builds affinity with a customer archetype, so measure it on hold rate, view-through, and saves. CTR is secondary.

**Read this before boarding any "day in the life," morning ritual, routine, or quiet-moment ad.**

## How it changes the pipeline

Default tenframe renders one Seedance prompt per 15s clip. Slice-of-life renders **each beat as its own short clip (3-5s)** and hard-cuts them together. The continuity anchor is a **character identity sheet** passed as the reference image on every beat render.

Pick the render strategy by the motion: per-beat when the story is emotional beats needing precise expression control and re-render granularity; single-prompt when the shot is continuous motion through space (see `walk-and-talk.md`).

## Step A: the character identity sheet (synthetic casting)

For an **invented archetype** (not a real person). For a real recurring person, skip this and use their canonical sheet (`character-sheet.md`).

Why it matters: a 2-view sheet (face + full body) fails by beat 3. The model has never seen the angles and emotions the later beats ask for, so it guesses, and the face drifts. The sheet must already contain every angle and expression the beats will reference.

One gpt-image-2 generation via `scripts/gen_sheet.sh identity_prompt.txt character_sheet.png`. The prompt layout:

```
Character Identity Sheet for cinematic AI video production.
Grid layout on plain warm off-white background. Photorealistic.
Consistent character identity and soft neutral top-left lighting across every view.

Metadata label at top: Character archetype / Age / Gender / Height / Build

Section 1, full-body turnaround, 5 views: front / 3-4 left / side / 3-4 right / back.
  Neutral stance, arms slightly away from body.
  Outfit: [SPECIFIC fabric + color + fit. One outfit only.]
Section 2, head turnaround, 6 views: front / 3-4 left / left profile / 3-4 right /
  right profile / back of head. Same neutral expression in all.
Section 3, facial expressions, 7 front-on close-ups:
  neutral / happy / sad / curious / angry / surprised / determined.
Section 4, detail insets, 4 close-ups: hair texture + color / clothing fabric /
  shoes / accessories.

Character description: [face shape, hair, skin tone, eye color, brows, lips, nose,
distinctive features, build, height. SPECIFIC.]
```

The character description carries most of the lock. Vague = drift; specific = lock. Example of the right specificity: "Woman aged 27. Long dark brown hair in a low ponytail with center part. Fair skin, natural freckles across the bridge of the nose. Warm hazel-green eyes, slight arched brows, soft cupid's bow lips, straight nose. Slim athletic build, 168cm."

Regenerate until all four sections render clean. Verify the sheet before boarding anything. Save good sheets to `assets/characters/<archetype>/` (local-only) for reuse: archetypes are a library, not a one-off.

## Step B: the beat structure (3-5 beats, 15s total)

| Beats | Shape | Use for |
|---|---|---|
| 3 | Establish (0-5) / Interact (5-10) / Resolve (10-15) | Simple moments |
| 4 | Establish (0-4) / Rising interaction (4-8) / Emotional peak (8-12) / Resolve (12-15) | Most product rituals |
| 5 | Establish (0-3) / Approach (3-6) / Interact (6-9) / Reveal (9-12) / Resolve (12-15) | Richest arcs |

Write each beat with ALL of: duration; camera (one line); **body-angle reference from the sheet**; **face-expression reference from the sheet**; action (one sentence); setting detail; continuity anchor to the prior beat; emotional shift.

Directorial rules:
- One continuous emotional arc across all beats. Adjacent emotions only: neutral to curious to happy reads smooth; neutral to angry to happy reads jarring.
- Same setting all beats; only framing varies (wide to medium to close).
- Same outfit all beats. Wardrobe change requires its own transition beat.
- Lighting arc: keep the direction and color temperature established in beat 1.
- Product appears incidentally, never centered, never a pitch.
- No dialogue. The format works because it is non-verbal.
- Max 5s per beat. Drift risk rises beyond that; split long beats.

Creative direction still comes first (Hard Rule 1): co-write archetype + setting + emotional arc with the user before generating the sheet or the beats.

**STOP. Show the identity sheet and the beat board to the user and get an explicit yes before rendering any beat (SKILL.md Rule 1, Gate B). Script approval is not board approval.**

## Step C: render each beat

One `render_seedance.sh` call per beat, identity sheet as the reference image:

```
scripts/render_seedance.sh beat1.txt beat1.mp4 4 9:16 character_sheet.png [product.png]
```

Open every beat prompt with identity preservation lines:

```
Preserve character identity exactly from the attached identity sheet.
Body angle: [SPECIFIC ANGLE from sheet]
Facial expression: [SPECIFIC EMOTION from sheet]
Lighting: match the prior beat's direction and color temperature.
```

Render in narrative order so continuity breaks show up chronologically.

## Step D: the 5-point continuity audit (before assembly)

1. **Face identity.** First beat vs last beat: same eyes, nose, mouth?
2. **Body proportions** consistent across beats?
3. **Wardrobe** unchanged?
4. **Setting** the same space, framing the only variable?
5. **Lighting arc** smooth?

Any fail: re-render ONLY the failed beat with a clearer angle/expression callout (or regenerate the sheet if proportions are the problem). Never re-render the whole sequence.

## Step E: assemble (our scripts only, no third-party editors)

Hard cuts only. Transitions read amateur in this format.

- **Silent/ambient (the format's default):** keep Seedance's native ambient audio and straight-concat:
  ```
  printf "file '%s'\n" beat*.mp4 > list.txt
  ffmpeg -f concat -safe 0 -i list.txt -c copy final.mp4
  ```
- **With VO** (rare here): `scripts/assemble.sh final.mp4 vo.mp3 beat1.mp4 beat2.mp4 ...`
- Audio: ambient or light instrumental only. Never lyrics.
- If grading, one subtle uniform pass across all beats so they match. No per-beat grades.

## Ready-made DTC recipes

Worked example, skincare morning ritual (4 beats): archetype woman 25-32, modern bathroom, natural morning window light, hero serum incidental on the counter, arc sleepy-neutral to refreshed-calm. Beat 1 (0-4s) enters and sits at mirror, face neutral, body 3-4 left, slow push-in. Beat 2 (4-8s) picks up serum, face curious, body front, closer on hands + face. Beat 3 (8-12s) applies with gentle patting, face determined shifting happy, body 3-4 right, intimate close. Beat 4 (12-15s) subtle smile in mirror, face happy, body front, settle into medium close-up.

| Recipe | Archetype + setting | Arc | Beats |
|---|---|---|---|
| Supplement ritual | 30-45, modern kitchen, morning light, coffee brewing | focused neutral to calm satisfaction | 3 |
| Fitness recovery | athletic 22-35, home gym, warm afternoon | tired satisfaction to recharged determination | 4 |
| Fashion GRWM | style-aware 22-35, bedroom mirror, window light | curious to confident | 4 |
| Food/bev prep | 25-40 foodie, kitchen or cafe, warm morning | focused to delighted | 3 |
| Tech day-in-life | 28-45 operator, home office, warm desk lamp | focused work to satisfied progress | 4 |

## KPIs

View-through (full 15s) target above 35%. 10-second hold above 45%. Saves + shares 2-4% of views. CTR is a secondary metric. Judging slice-of-life on CTR is measuring the wrong thing.
