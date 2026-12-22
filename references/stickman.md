# Style 15: Stickman Kinetic Explainer

A stick figure with no face, on a flat canvas, moving through a mechanism. It is the cheapest
format in the skill and the one with the fewest ways to fail, because there is no skin, no
lighting, no lens, no wardrobe and no face for a model to get wrong. What is left is line
weight, proportion and pace, and those three things are exactly what drifts.

Use it when the idea is a **mechanism** or a **feeling** that a literal shot would make worse.
Overwhelm, a process, a before-and-after that happens inside someone's head, a number that
needs a metaphor. A live-action mother looking tired is a stock photo. A stick figure with
six arrows converging on her is the actual feeling.

> Adapted from `kaomei/stickman-video-director` (MIT), a Codex skill targeting Gemini Omni
> Flash. Its production contract is better than anything we had for line animation, so the
> traps and the lock discipline are taken nearly whole. What changed is the engine — see below.

## The setup gate: ASK, never pick

Before boarding, you must have all three. Ask for whatever is missing in **one** message and
stop:

- **source material** — copy, notes, an article, or a topic
- **aspect ratio** — `9:16`, `16:9` or `1:1`
- **theme polarity** — **light** (flat pure-white canvas, black line art) or **dark** (flat
  pure-black canvas, white line art)

Never select ratio or theme silently, and never fold them into an assumption block the way
Rule 2 lets you elsewhere. Theme is not a finish, it is the whole composition: the accent
colors that read as urgent on white go muddy on black, and the negative space inverts. There
is no "normal" setting to pick. Urgency, cost and "just use defaults" do not waive this.

A theme change or a ratio change **invalidates any approval you already had** and sends you
back to a fresh Gate A. It is a recomposition, not a re-render.

## What changed from the source, and why

| Source (Omni Flash) | Here | Why |
|---|---|---|
| Model speaks the narration natively | **VO always external**, via `gen_vo.sh`, mixed in `assemble.sh` | The source itself concedes voice drifts between independent generations and recommends one continuous external track as the max-consistency route. We just always do that. It also restores word-level control over timing. |
| 6 clips × ~10s = 60s | **15s sheets**, 10 frames × 1.5s (Rule 5) | Tenframe's unit. A 30s ad = 2 sheets in ONE Seedance pass. A 60s explainer = 4 sheets across 2 passes, joined by `assemble.sh`. |
| 130–150 VO words for 60s | **~2.4 words per second**, so ~36 words per 15s sheet, ~72 for a 30s ad | Same speaking rate, scaled to whatever length you actually agreed. |
| Three beats per 10s clip | **Three beats per 15s sheet** — `0–5s` establish, `5–10s` transform, `10–15s` climax and hand off | Same recipe, our grid. |
| Model renders optional overlay text | Never. Post only (Rule 3) | Unchanged, and the source agrees. |

**Length reality check.** The source targets 60-second YouTube Shorts explainers. A DTC paid-social
ad is 15–30s. Do not inherit 60 by default. Confirm the length with the ratio and the theme.

## The character lock

This block goes in **every prompt, verbatim**. Not in a global header that the prompts refer
back to — inside each one. Each clip is generated independently and has no memory of the last:

> hollow circular head, no face, no facial features, no hair, no clothing; single-stroke limbs
> and torso, no fill, no shading; uniform medium line weight throughout with no tapering;
> identical character proportions in every shot

Drift is the named tell for this style and it enters through omission. The moment a prompt
describes a scene without re-stating the lock, the model helpfully adds two dots for eyes, or
thickens the stroke to "read better," or gives the torso a slight fill. You will not notice on
one clip. You will notice immediately when clip 3 cuts against clip 2.

## Five traps that will cost you a render

### 1. Never put technical color notation in a prompt

No hex, no RGB, no HSL, no Pantone. Anywhere. Not in the palette line, not in a comment, not in
a negative constraint. Video and image models reproduce prominent notation **literally, as
visible text in the frame** — you asked for a color and got the string `#E8452C` floating over
the canvas. Name colors in ordinary language only: vivid red, electric blue, warm gold, deep
teal. Three saturated accents maximum across the whole video, each carrying one fixed meaning
(danger, energy, discovery, relief). Semantic consistency is what makes the palette read as
design instead of decoration.

This applies to the storyboard sheet prompt too, not just the video prompt.

### 2. Light mode is not "white background"

Ask for a background that is merely white and you will get warm off-white with a soft vignette,
a paper texture, a gradient falling off at the corners, and an ambient shadow under the figure.
It looks fine alone and reads as four different backgrounds when the clips are cut together.

Say it fully, every time:

> a completely flat, uniform, digitally pure-white canvas — no gray or off-white tint, no paper
> or canvas texture, no grain, no gradient, no vignette, no shadows, no ambient occlusion, no
> lighting falloff, no bloom, no fog, no color grading, no three-dimensional background depth

Do **not** express the white as a color code (see trap 1). Dark mode inverts it: flat, uniform,
pure black, same list of forbidden treatments.

## The product problem

Rule 4 says pass the real product image so the model cannot invent it. In a line-art world that
rule collides with itself: a photoreal bottle dropped into flat linework looks pasted, and a
model asked to *draw* your product will invent a label, then garble the words on it (Rule 3).

So split it. In the render, the product is an **unlabeled line-art container** — the correct
silhouette, blank face, no text, no logo. Then composite the real cutout in post over the final
beat, where it holds still long enough to read. You get fidelity where fidelity matters and a
coherent world everywhere else.

Never pass the product photo as a reference image on a stickman render. It drags the whole
frame toward dimensional rendering and the flat canvas goes with it.

## Two traps the FIRST production run found (supplement, 2026-09-02)

These cost a full 30s render each. Both are the same mistake in different clothes.

### 3. Affirm the canvas in every stage, not once at the top

A single "flat pure-white canvas" line in the style block is not enough for a multi-stage
render. On the supplement spot the background held white for 12 seconds, then flooded dark red
and stayed dark for the rest of the take, white figures on black — the exact theme polarity the
user had rejected at the setup gate.

The trigger was one phrase in the shot list: "a dense red swarm **filling the frame**." The model
read "filling the frame" as filling the background. Once it went dark it never came back, because
nothing in the later stages told it to return.

So: write `Background: pure white.` as its own line inside EVERY timed stage, name the polarity
again in the stage where the drama peaks, and state the invariant across the clock —
"white at 0 seconds, white at 10 seconds, white at 20 seconds, white at 30 seconds." Then audit
your own shot list for words that invite a flood: *filling the frame, engulfs, consumes,
overwhelms, drowns, floods, takes over*. Say **"drawn ON the white background"** and
**"the white stays visible between every red element"** instead.

Also forbid the ending explicitly. The same render faded to black, which destroyed the reserved
corner for the product composite: `no fade to black, no black frames, the final frame is not black`.

### 4. You cannot negate a strong prior. Remove it from the shot design

"No realistic hands" failed three times in a row across two models — on the board, on the 5s
probe, and on the full render, getting a stronger negative each time and losing anyway. A dropper
being *held* summons a hand; the prior is stronger than the prohibition.

The fix is not a fourth negative. It is to design the shot so the thing cannot occur: **nothing
is held.** The bottle floats and tilts on its own, the droplet falls and hovers, arms simply end.
In a flat diagram world a floating object is completely legible, and the failure mode is gone
rather than argued with.

Generalise it: when a negative constraint loses twice, stop strengthening it and change the
staging instead. Two other places this bites in this style — a "solid" or "filled" reading of the
body (say `the torso is a single thin straight line, never a filled shape`) and glow creeping
onto the accents (say `flat solid color, no glow, no neon, no bloom, no light emission`, because
a gold ring drawn as "energy" comes back as neon every time).

### 5. The sheet is 16:9. Your video is not. Say so.

The contact sheet is a landscape planning document (Rule 5 keeps it that way, because a 2x5 grid
has to stay readable). Hand it to the renderer while saying it controls "the composition of each
shot" and the model composes LANDSCAPE, then boxes that strip into your vertical frame. On the
supplement spot the output measured 720x1280 with a picture band only 432px tall — black bars
above and below, unusable for paid social, and not fixable in post without a 3x upscale.

Scope the reference and affirm the frame, both:

> [Image1] controls the character design, the line weight and the STAGING of the figures. It does
> NOT control the frame shape. Its panels are small landscape rectangles because it is a printed
> planning document. Ignore their shape completely.
>
> OUTPUT FRAMING: this video is TALL. Every shot fills the entire vertical 9:16 frame, edge to
> edge and top to bottom, full bleed. The white background reaches all four edges. Restage each
> panel vertically, stacking the action into vertical depth rather than spreading it across a
> horizontal strip. No black bars, no letterboxing, no pillarboxing, no borders.

Then treat the board's own annotations as addressed to the model, not as scene content — the red
`PUSH IN` / `DOLLY BACK` labels came through as garbled red lettering ("PEERIH NO") even with a
do-not-copy line, because the model reads printed words as things that exist:

> The red words PUSH IN, DOLLY BACK, WIDEN and SHAKE printed inside the reference panels are
> camera instructions addressed to you. They are not objects, signs or props. Execute them as
> camera moves and never draw them.

### The rule all three traps share

Traps 3, 4 and 5 are one mistake wearing three coats: **a negative alone does not beat a model
prior — you have to affirm the thing you want, in the place the model is deciding.** White per
stage, not "not dark" once. Nothing held, not "no hands." Full-bleed vertical, not "no
letterboxing." Write the positive, then keep the negative as a backstop.

### And probe every prompt change before you pay for it

Framing, polarity and letterboxing are all visible in the FIRST SECOND. A 5s/480p probe costs
about a dollar against roughly fourteen for a 30s/720p pass. On the supplement build two full
passes were spent validating changes a probe would have caught — one fixed nothing, one fixed
four defects and silently broke the frame shape. **Every prompt change gets a probe first.**

## Slice the board. Do not pass the grid.

The single most useful thing to come out of the first build. **Passing the whole 2x5 contact
sheet as one reference is why the video does not match the storyboard.**

Each panel inside a 1536x864 sheet is roughly 260x180 pixels, and the video model's vision
encoder downsamples that again. What survives is the STYLE — line weight, empty heads, palette,
two-figure staging, all of which transferred perfectly on the supplement spot. What does not
survive is the BLOCKING: specific poses, who is in frame, which props are present. The model
reads the look clearly and the staging vaguely, then improvises the gaps using props it already
saw somewhere in the grid. That is exactly how a shopping cart from beat 2 ended up in the
closing shot.

There is no shot-level correspondence in `reference-to-video`. "Animate the panels in order" is
a request, not a constraint. Nothing binds panel 7 to seconds 9 through 10.5.

**The fix, and it keeps the single 30s pass:** slice the sheet into individual panels with
`scripts/slice_sheet.py`, pass each as its own reference (2.5 takes up to 30 images), and have
the timed shot list address them positionally.

```
0.0-2.5s   [Image1]. <action>. On screen at the end: <state>.
2.5-5.0s   [Image2]. ...
```

Each panel now arrives full-resolution in its own slot, and correspondence is addressed rather
than hoped for. Same endpoint, same duration, same price — reference images do not change cost.

**Three things that make it work:**

1. **Mask the board's own annotations first.** The ALL-CAPS labels and captions are cropped out
   by the slicer, but the red `PUSH IN` / `DOLLY BACK` words sit INSIDE the panel art, and a
   reference containing text gets that text rendered (Rule 3 — it came back as "PEERIH NO").
   Detect them as clusters of glyph-sized red components in a thin horizontal band and paint
   them white. Cap the mask box (height under about 30px) or a field of red dots gets
   misclassified as a word and a hole gets punched in your panel.
2. **Drop the panels showing something you cannot render.** This is the strongest version of
   trap 4. Four escalating negatives failed to stop a realistic hand appearing on the dropper.
   The fix that worked was simply not passing the two panels that contained a hand. The model
   cannot draw what it never sees.
3. **Fewer, longer beats.** Twenty panels at 1.5s gives no beat room to land. Twelve at 2 to
   3.5s lets the emotional pivot hold. Merge weak panels, spend the time on the turn.

**The tension to know about:** a board optimised for a human reader carries labels, captions and
camera annotations. A board optimised as a model reference carries none of them. They are two
different artifacts cut from the same file, which is why the slicer crops and masks rather than
just splitting.

## One phrase that saves the character

Ask for density with **`rapid scene changes`**. Never `rapid style changes` — the model reads
"style" as permission to change the drawing style, the line weight and the character design
between beats, which is the exact failure you are trying to prevent.

The full working phrase:

> rapid scene changes, kinetic motion-graphic transformations, and frequent visual events,
> while preserving an identical stick-figure design, constant line weight, and strict temporal
> consistency

## The density law

A stick figure standing centred while props animate around it is a slideshow. Every 15s sheet
needs a **perceptible visual change every two to three seconds** — roughly one new visual event
per two frames on the contact sheet — and at least **four** of these devices, all of them
earning their place against the line being spoken:

- expressive full-body stick action (a real pose change, not a gesture)
- environmental transformation (the ground tilts, the walls close, the space empties)
- a concrete visual metaphor for the abstract thing
- an icon-only diagram, arrow or symbol that draws itself
- particles, energy, fluid, light or an impact
- a camera push, pull, pan, orbit, shake or tracking move
- a foreground wipe or object crossing the lens
- a match cut, shape morph or motion-matched transition
- interaction with a second figure or an oversized object

Spectacle that does not clarify the spoken line gets cut. This is Rule 9 (boards show motion)
with a stricter clock.

**Lead with the figure doing something.** Upstream (read 2026-10-04) now reports that abstract
morphs, its example being stairs melting into a clock, flicker and stutter on Omni Flash, and
it has moved to concrete character actions: leaping, touching a panel, drawing a line, pushing
a door open. Unverified on Seedance. If a morph or fluid beat flickers on the probe, restage it
as an action (trap 4) and keep the prompt otherwise unchanged.

## Continuity: name both sides of every cut

Every sheet ends in a state the next sheet **inherits**, and you name it on both sides in the
proposal: a held pose, an object still travelling, a filled frame, a direction of movement, a
shape mid-morph, a camera move still running. "Clip 2 ends with the red arrow exiting frame
right; clip 3 opens on the red arrow entering frame left." Without this the cut is a hard
reset and the video reads as six unrelated animations sharing a drawing style.

## Aspect-ratio recomposition

Changing the ratio means new staging, new camera paths and new transition geometry. It is not
a label swap:

- **`16:9`** — stage across left, centre and right; lateral tracking; horizontal match cuts;
  deliberate negative space held clear for optional post overlays.
- **`9:16`** — foreground/background depth, vertical reveals, stacked motion, objects passing
  through the foreground; keep the action out of the bottom fifth where the caption band and
  the platform UI live.
- **`1:1`** — compact centre-weighted action, short travel paths, nothing critical at the
  extreme edges.

## Variant: the beanie figure (upstream Style 2, UNPROVEN here)

Upstream added a second character after the 9/2 adaptation: the same stick body in a red beanie
and yellow t-shirt, staged in one of two worlds. It was tuned on Gemini Omni Flash and has never
been rendered through this pipeline, so its first build starts with a 5s probe. The faceless
figure stays the default and the only proven path. Use the beanie figure when the user asks for
a recurring character with a look, or for a colour world.

**Character anchor, verbatim in every prompt** (upstream shortens it after clip 1; we repeat it
whole, for the reason given under the character lock):

> A minimalist 2D animated stick figure wearing a bright red beanie (smooth rounded knit, no
> pom-pom) and a yellow t-shirt, with simple black stick limbs and shorts. Simple black lines,
> vibrant colors, smooth 2D animation style.

Always name both the beanie and the shirt: drop the shirt and the body comes back bare, drop the
beanie and you get the faceless figure. The head stays hollow or takes minimal dot eyes. Pupils,
irises and facial contours come back as bug eyes.

The theme-polarity question becomes a world question. Ask it at the setup gate the same way:

| World | Environment block | Negatives to append |
|---|---|---|
| **2A Studio Tech** (tool breakdowns, methods) | `in a modern bright white studio space with subtle light-gray perspective grid lines on the floor plane. High-key studio lighting, clean white negative space, sleek glowing cyan and electric blue glass holographic UI elements.` | `strictly minimalist studio aesthetic, no circuit board textures, no sci-fi wall panels, no spaceship corridors, no cracked concrete, no grunge textures, no photorealistic human skin, no speech bubbles, no dialogue text boxes` |
| **2B Cinematic Story** (emotional, narrative) | `in a rich full-color cinematic environment [the setting]. Cinematic volumetric lighting, soft depth of field, atmospheric narrative mood.` The figure stays flat 2D linework inside it. | `no photorealistic human skin or faces, no 3D humanoid CGI uncanny valley models, no chaotic line glitches, no speech bubbles, no dialogue text boxes` |

What changes: the pure-canvas block and the three-accent cap belong to the faceless figure and
do not apply. In 2A, affirm the white studio in every timed stage the way trap 3 affirms the
canvas. What holds: the anchor in every prompt, plain-language colors (trap 1), no rendered
text, nothing held (trap 4), the sliced board, external VO, the density law, captions, and a
probe before every paid pass.

## Pipeline

1. **Setup gate.** Source + ratio + theme. Ask once, stop.
2. **Gate A — the proposal.** Beat arc, VO at ~2.4 words/sec for the agreed length, the three
   accent colors and what each means, the narrative pattern (pain → consequence → reveal →
   mechanism → proof → benefit for an ad; hook → setup → mechanism → consequence → meaning →
   takeaway for an explainer; hook → what everyone believes → why it is wrong → the real mechanism
   → punchline plus a question for the comments, upstream's arc, for an organic short), and the named continuity handoff between every pair. Stop and
   get a yes. Approval of the topic is not approval of the proposal.
3. **Board.** `gen_sheet_seedream.sh <prompt.txt> <sheet.png> 1536 864` per 15s block. Put the
   character lock, the canvas block and the palette in the sheet prompt too — a drifting board
   produces a drifting render.
4. **Gate B — show the sheet.** `open` it and wait (Rule 1). Cheap board, expensive render.
5. **VO.** `gen_vo.sh <vo.txt> <vo.mp3>`. Write it for a single continuous read across the
   whole piece, not per clip: this is the file that guarantees one voice.
6. **Render.** `render_seedance.sh <prompt.txt> <clip.mp4> 30 9:16 <sheetA.png> <sheetB.png>`
   for a 30s ad in one pass. **No likeness probe needed** — no faces, so the gate that forces
   the 4s/480p test on styles 6, 7 and 9 does not apply here. This is the cheapest style in
   the skill to get to a finished cut.
7. **Assemble.** `assemble.sh <final.mp4> <vo.mp3> <clip1.mp4> [clip2.mp4 ...]`. Optional
   instrumental bed via `gen_music.sh`, ducked with `duck_music.py`.
8. **Caption.** `gen_captions.sh` against the FINAL VO (Rule 13). Stickman ships with burned-in
   captions — the Style 14 exemption does not extend here, because nothing in the frame carries
   the words.

## QC gate

Pull the first and last frame of every clip and put them side by side before you assemble.

- [ ] **Line weight identical** across all clips. This is the tell. Check it first.
- [ ] **No face.** No eyes, no mouth, no eyebrows, nothing inside the head circle.
- [ ] **Proportions constant** — head-to-body ratio, limb length, stroke thickness.
- [ ] **Canvas flat and uniform** in every clip. No vignette, no gradient, no drift toward gray
      or off-black between clips.
- [ ] **No visible text anywhere.** No words, letters, numbers, interface copy, palette labels,
      watermarks. Icon-only cards, clocks, meters and notifications.
- [ ] **No color notation rendered into frame** (the hex-string failure from trap 1).
- [ ] **Three accents maximum**, each still meaning what it meant in clip 1.
- [ ] **Every cut inherits** the named ending state of the clip before it.
- [ ] **A visual change every 2–3 seconds**, and nothing moving at constant velocity — Rule 12,
      tell #3: accelerate in, settle out, hold a beat after the thing you want remembered.
- [ ] **VO matches the approved script exactly**, and the model added no spoken words of its own.
