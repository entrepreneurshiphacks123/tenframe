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

## Pipeline

**Step 1, Inputs.** Brand URL, product photo, 3 to 6 style reference screenshots, duration,
aspect ratio. Ask for all five before anything else.

**Step 2, Three analyses, inline.** Do these as three passes in one turn, not three API calls:
- **Brand.** Read the site. Extract the primary and secondary hex codes, typographic personality,
  logo and iconography, tone, and any distinctive graphic device. Be specific enough to brief a
  director.
- **Product.** From the photo: what it is, its hero claim, market position, who buys it and why,
  and the single most compelling visual truth about it.
- **Style.** From the reference frames: core aesthetic, palette and contrast, type treatment,
  graphic devices, layout rules, and the motion language implied by the stills.

**Step 3, The brief.** One page, and it is the deliverable that needs sign-off (Rule 1, Gate A):
concept in one sentence, music direction, **the single marketing truth the ad communicates**, then
a scene-by-scene table with timing, visual, and on-screen graphics.

The marketing-truth line is the one that matters. A Vox-style spot that does not land one clear
claim is just typography moving around.

**Step 4, Board.** Fill `storyboard-anatomy.md` with the Style 14 block. 10 panels, 16:9,
`gen_sheet.sh` (gpt-image-2 holds flat graphic layouts and legible type better than Seedream) with
the product cutout scoped as above. **Then STOP and show it (Rule 1, Gate B).**

**Step 5, Variants at 480p.** The source's best idea, kept, but made cheap. Fire three 480p renders:
- **A, prompt only.** No image reference. Most creative, least faithful.
- **B, board only.** Tests whether the motion language survives without text direction.
- **C, board plus timed shot list.** Usually the most scene-faithful. Start here if you only run one.

Pick the winner, then re-fire that prompt at 720p. Three 480p probes plus one 720p final costs
less than three 720p renders and tells you strictly more.

**Step 6, Audio.** Ambient from the model, VO from `gen_vo.sh`, music bed from `gen_music.sh`
sidechain-ducked in `assemble.sh`. Vox-style leans on a music bed harder than the other styles,
because there is no diegetic sound in flat graphics.

**Step 7, Captions, then deliver.** Rule 13. `gen_captions.sh` after the VO is locked.

## On-screen text: the one real trap

This style is *made of* typography, and the video model cannot spell. Rule 3 still governs.

- **The board may show placeholder type.** It is a layout reference. Expect it to be garbled.
- **The render must not be asked to produce final copy.** Put `no on-screen text` in the render
  prompt and add every word in post.
- **Type that must be exact goes in the caption/overlay pass**, where you control the font, the
  timing and the spelling.

Asking Seedance for a kinetic-typography ad and accepting what it spells is the single fastest way
to ship an ad with a misspelled brand name.

## QC gate

- [ ] The brief states ONE marketing truth, in one sentence
- [ ] Palette matches the brand hex codes, not a generic flat palette
- [ ] Product silhouette and label are the real ones
- [ ] No model-rendered text survived into the delivered cut
- [ ] Every scene earns its seconds against the argument
- [ ] Tell #3 checked: motion accelerates and settles, nothing at constant velocity
      (`ai-tells.md`)
- [ ] Captions aligned against the final VO
