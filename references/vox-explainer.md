# Style 14: Vox-Style Motion Explainer

Flat editorial motion graphics that explain something. Kinetic typography, paper-cut collage,
animated arrows and highlights, data drawn in the same flat language as everything else. The
format that made explainer journalism watchable, pointed at a brand claim.

**Use it when the thing you are selling needs an ARGUMENT, not a mood.** A comparison, a
mechanism, a number that reframes the category, a myth correction. If the ad is pure vibe, use
Style 6. If it needs a character, use 7 or 9. This one is for when the viewer has to *understand*
something before they will buy.

> Adapted from Pletor.ai's "Vox-style animations to boost your brand storytelling" by Raphael
> Guilhem. Their pipeline is Gemini analyzers plus a hosted platform. This runs on Claude doing
> the reasoning inline, gpt-image-2 for the board, and Seedance 2.5 for the render. Their
> published version is genuinely good and worth reading.

## What changed from the source, and why

| Source | Here | Why |
|---|---|---|
| 3 Gemini API analyzers run with asyncio | Claude does all three inline | You are already talking to the model that can read a URL, a product photo and a style reference. An API round-trip per analysis buys nothing and adds two keys |
| `fal-ai/seedance/v2`, 15s cap | `render_seedance.sh`, Seedance 2.5, 30s single pass | 2.5 doubles the length and takes real reference images. See `seedance-conversion.md` |
| Storyboard generated WITHOUT the product photo | Product cutout passed as a reference | This is a real disagreement. See below |
| 3 video variants fired in parallel at full res | Variants at 480p, winner re-fired at 720p | Three full-res renders to learn one thing is 3x the money for the same answer. Rule 10 |
| Storyboard 9:16, video 16:9 | Board 16:9 landscape, video aspect chosen at brief time | Tenframe Rule 5. The board is a reference sheet you read, not a frame |
| Seedance renders the finished spot | **HTML/CSS/JS renders the finished spot**, Seedance only for optional photoreal b-roll | The single biggest change. No video model can spell, and this style is made of type. See below |

### The product-photo disagreement

The source deliberately omits the product photo from the storyboard step, arguing it produces
"cleaner, more designerly output" and that product accuracy can come from the prompt.

**Do not do this when the product is on screen.** Tenframe Rule 4 exists because a described
product is an invented product: wrong cap, wrong label, wrong proportions, and it is invisible to
you until a client points at it. The source's own adaptation tips concede a product-grounded
variant is available.

The honest version of their point: a photoreal product cutout WILL drag a flat-graphic board
toward realism, exactly as it did on the TinyShield 2D build (see `style-presets.md` §9). The fix
is not to drop the reference. It is to state the style first and scope the reference narrowly:

```
THE REFERENCE IMAGE SUPPLIES THE PRODUCT ONLY. Take nothing else from it: not its
shading, not its lighting, not its realism. Redraw the product as a flat vector cut-out
in the style described above, keeping its exact silhouette, proportions and label layout.
```

If the product only appears as an end-card, generate the board without it and composite the real
cutout in post. That is cleaner than either option.

## The engine: HTML, not a video model

**No video model can spell.** Not Seedance, not Veo, not Wan, not Kling. They warp letters into
squiggles, and switching models does not fix it, because it is not a model-quality problem. Wan's
advantage is that it has no likeness gate, not that it renders type.

This style is MADE of typography. So the graphics core is built natively in **HTML/CSS/JS and
captured frame-perfect** with `scripts/capture_html.sh`. That gives you real kinetic typography:
text that scales, slides, gets underlined, counters that count, logos that stay sharp, all in your
brand font, spelled correctly, at whatever resolution you ask for. It costs nothing to render and
nothing to re-render when a word changes.

This is not a workaround. It is how motion graphics actually gets made: you do not ask a renderer
to bake your type.

| Layer | Built with | Why |
|---|---|---|
| Typography, counters, UI, logos, arrows, charts | **HTML/CSS/JS** + `capture_html.sh` | The only way to get crisp, correctly spelled, brand-font type |
| Flat graphic shapes, transitions, colour blocking | **HTML/CSS/JS** | Same file, and CSS does hard cuts and whip-pans natively |
| Optional photoreal b-roll beat (a hook, a hand, a real face) | Seedance via `render_seedance.sh` | The one thing HTML cannot do. Composite it around the graphics core |
| Static illustration or texture plates | `gen_sheet.sh` (gpt-image-2) | Drop in as `<img>` layers |

**Never run finished graphics back through a video model to "enhance" them.** It destroys the
sharpness that makes them read as premium. Verified on the Voiceloop kinetic ad, 2026-07-18.

## Pipeline

**Step 1: Inputs.** Brand URL, product photo, 3 to 6 style reference screenshots, duration,
aspect ratio. Ask for all five before anything else.

**Step 2: Three analyses, inline.** Three passes in one turn, not three API calls:
- **Brand.** Read the site. Primary and secondary hex codes, typographic personality, logo and
  iconography, tone, any distinctive graphic device. Specific enough to brief a director.
- **Product.** From the photo: what it is, its hero claim, market position, who buys it and why,
  and the single most compelling visual truth about it.
- **Style.** From the reference frames: core aesthetic, palette and contrast, type treatment,
  graphic devices, layout rules, and the motion language the stills imply.

**Step 3: The brief.** One page, and it needs sign-off (Rule 1, Gate A): concept in one sentence,
music direction, **the single marketing truth the ad communicates**, then a beat-by-beat table with
timing, visual, and the exact on-screen words.

The marketing-truth line is the one that matters. A Vox-style spot that does not land one clear
claim is just typography moving around.

Write the exact copy here, at brief time. In this style the words ARE the visual, so approving a
board without approving the words approves nothing.

**Step 4: Board.** `storyboard-anatomy.md` with the Style 14 block, `gen_sheet.sh` (gpt-image-2
holds flat layouts and legible type better than Seedream). The board is a LAYOUT reference: expect
its type to be garbled, because you are reading composition, not copy. **Then STOP and show it
(Rule 1, Gate B).**

**Step 5: Build the animatic.** One HTML file per aspect ratio, sharing an identical timeline and
JS, differing only in CSS layout (9:16 stacks vertically, 16:9 splits type-left / visual-right).
Satisfy the four-point contract at the top of `capture_html.sh`: pure `render(t)`, `window.seek`,
`window.LOOP`, no per-frame randomness, and scrub CSS animations inside seek.

Native polish that reads as motion design and costs nothing: drifting aurora blobs (blurred radial
gradients, `mix-blend-mode:screen`), a seeded particle canvas, SVG `feTurbulence` grain, a radial
vignette, bloom on accent words, blur-in on beat enter.

**Step 6: Capture.** `scripts/capture_html.sh animatic.html out.mp4 1080x1920 30`. Free,
deterministic, re-runnable after any copy change.

**Step 7: Audio.** `gen_music.sh` for a bed, or build one procedurally. Apply the crescendo as a
GLOBAL envelope across the whole mix rather than ramping one element, and verify it by RMS per
segment, not by looking at a waveform: smooth pad swells do not spike, and one sharp SFX will
dominate a peak view and mislead you.

**Step 8: Captions and delivery.** Rule 13. Note that in this style much of the copy is already
burned into the animation, so captions are for the VO only. Do not double up.

## When you DO need a video model here

Only for a photoreal beat the browser cannot produce: a real hand, a face, a texture, a hook shot.
Generate it text-free with `render_seedance.sh`, then composite it as a layer, either as a
`<video>` element inside the animatic or with ffmpeg after capture.

Rules when you do:
- The render prompt gets `no on-screen text`. Every word comes from the HTML layer.
- It must clear the realism bar or it drags the whole spot down. Probe cheap at 480p first.
- If a human face appears, that clip cannot later be used as a Seedance reference. See
  `seedance-conversion.md`.

## QC gate

- [ ] The brief states ONE marketing truth, in one sentence
- [ ] Palette matches the brand hex codes, not a generic flat palette
- [ ] Product silhouette and label are the real ones
- [ ] Every word on screen came from the HTML layer, not from a video model
- [ ] Copy proofread in the animatic, not in the board
- [ ] Every scene earns its seconds against the argument
- [ ] Tell #3 checked: motion accelerates and settles, nothing at constant velocity
      (`ai-tells.md`)
- [ ] Captions aligned against the final VO
