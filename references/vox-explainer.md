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
| Seedance renders the finished spot | **Posters carry the type, Kling animates INTO them as end frames** | The single biggest change. No video model can spell, so nothing is asked to. See below |

### The product-photo disagreement

The source deliberately omits the product photo from the storyboard step, arguing it produces
"cleaner, more designerly output" and that product accuracy can come from the prompt.

**Do not do this when the product is on screen.** Tenframe Rule 4 exists because a described
product is an invented product: wrong cap, wrong label, wrong proportions, and it is invisible to
you until a client points at it. The source's own adaptation tips concede a product-grounded
variant is available.

The honest version of their point: a photoreal product cutout WILL drag a flat-graphic board
toward realism, exactly as it did on the supplement 2D build (see `style-presets.md` §9). The fix
is not to drop the reference. It is to state the style first and scope the reference narrowly:

```
THE REFERENCE IMAGE SUPPLIES THE PRODUCT ONLY. Take nothing else from it: not its
shading, not its lighting, not its realism. Redraw the product as a flat vector cut-out
in the style described above, keeping its exact silhouette, proportions and label layout.
```

If the product only appears as an end-card, generate the board without it and composite the real
cutout in post. That is cleaner than either option.

## The engine: posters first, then end-frame conditioning

**No video model can spell.** Not Seedance, not Veo, not Wan, not Kling. They warp letters into
squiggles, and switching models does not fix it, because it is not a model-quality problem.

The answer is not to abandon the video model. It is to **stop asking it to write.** Render each
beat as a finished still POSTER with `gen_sheet.sh` (gpt-image-2 spells correctly in a static
image), copy baked in, collage texture baked in. Then hand that poster to the video model as the
**end frame** and let it animate INTO the composition it was given.

That inverts the usual failure. A camera move over a finished poster is a slideshow, which is
exactly the note this build got and deserved. But conditioning on the END frame makes the model
assemble the picture: paper slides in, scraps drop, letters land word by word, the tick stamps
down the checklist row by row, the red circle draws itself around the answer. The motion is real,
the type is perfect, and nothing was asked to spell.

| Layer | Built with | Why |
|---|---|---|
| Each beat's finished composition, all copy, collage texture | **Poster still**, `gen_sheet.sh` (gpt-image-2) | It spells, and it holds a flat collage layout |
| The motion between beats | **Kling v2.5 turbo pro**, poster as `tail_image_url` | Assembles into the poster instead of panning across it |
| Optional photoreal b-roll | `render_seedance.sh` | The one thing stills cannot do |

**The collage DNA must live IN the poster.** Thin plates plus DOM overlays read as a slideshow no
matter what you do downstream. Torn edges, tape, paper grain, sticker shadows, cut-out letterforms:
all of it belongs in the generated still.

### Model routing at the gate

ByteDance rejects any drawn or rendered human character sheet as a likeness input: photoreal, 3D
cartoon and flat 2D cel all bounce. Products, objects and empty environments pass. **Kling accepts
faces where ByteDance rejects them**, which makes it the default for any board with a person in it.

Kling specifics that are easy to get wrong:
- `tail_image_url`, not `end_image_url`
- duration accepts **only "5" or "10"**, as strings
- no resolution parameter; it returns native 1080x1920
- `cfg_scale: 0.5` keeps the assembly readable without freezing the frame

### Tell it the ORDER

Left alone the model drops every element in at once, which reads as a dissolve. Number the events
and forbid simultaneity:

```
ORDER OF EVENTS, strictly in this sequence, one after another, never simultaneously:
1. FIRST the sheet of lined notebook paper slides in from the left and settles flat.
2. THEN torn coloured paper scraps drop in around it one at a time.
3. THEN the photograph drops in from above and two strips of tape press down over its corners.
4. THEN the cut-out headline letters land word by word: "SHE" first, then "TOUCHES", then "EVERYTHING".
5. LAST the product bottle slides in from the lower right and settles into place.
PRODUCT: the bottle must keep its exact real-world proportions, a SHORT, SQUAT dropper bottle.
```

The PRODUCT line is not optional. Without an explicit proportion lock the model stretches the
bottle tall and thin, and the anti-stretch negatives in `render_i2v_kling.sh` only catch part of it.

## THE SYNC LAW: time the voiceover to beat ENDS

This is the one that cost a full re-cut, so it gets its own heading.

**When a poster is the END frame, it is only fully on screen for the last second of its clip.**
Everything before that is assembly. So a voiceover written and placed against beat STARTS lands a
whole beat early, every time. On the supplement build the word "glutathione" was spoken at 11.98s
while the GLUTATHIONE poster did not appear until 24s. Thirteen seconds of drift that reads,
correctly, as "the VO is not synced."

Place each line so it **finishes as its poster settles.** Voice leads, picture confirms. Then
verify with `silencedetect` against the clip boundaries rather than trusting the plan:

```bash
ffmpeg -i vo.wav -af "silencedetect=n=-40dB:d=0.5" -f null - 2>&1 | grep silence_
```

Two corollaries:

- **Write one audio file per line, not one continuous read.** Per-line files let you place each
  one independently with `adelay`. A single take can only be shifted as a block, which is what
  produced the drift in the first place.
- **The script order must match the POSTER order, not the argument you would write on paper.**
  Check every line against what is actually on that frame. A line about competitors playing over
  a poster of YOUR product is a mismatch no re-timing can fix, and viewers spot it instantly.

### Voiceover density

**Write it dense and fast.** Vox pacing is information-per-second, not a measured read. The first
supplement pass came back "more detailed and quicker" (client note, 2026-08-28): five short lines
over 31 seconds left the piece feeling thin against visuals that were doing a lot of work. Fill
the beat. More clauses, more specifics, more forward push, and let the picture keep up.

Two constraints that push back, and how to hold both:
- Kling clips are 5s or 10s only, so a beat's line has a hard ceiling. Put the long copy on the
  10s beat and keep 5s beats to a single tight sentence.
- Spelled abbreviations are expensive. "N. A. C." reads about three times longer than "NAC"
  looks on the page. Budget for it when you count words.

Direct the read on `gen_vo.sh` rather than hoping: *"Bright, intelligent, curious explainer voice.
Energetic and quick, like a smart science journalist who genuinely finds this interesting. Crisp
consonants. Lift on the surprising word. Never salesy, never soothing."*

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

**Step 4: Posters.** One finished still per beat via `gen_sheet.sh`, copy and collage baked in.
Plus a blank ground plate (`b0`) as the START frame for beat 1. **Then STOP, `open` the contact
sheet, and show it (Rule 1, Gate B).** Free renders do not lower the approval bar.

**Step 5: Style bake-off.** Before committing, render 3 to 5 competing treatments of ONE beat and
put them side by side. Cheap, and it settles the look in a single round instead of five.

**Step 6: Motion.** `render_i2v_kling.sh <prompt> <out> <start.png> <end.png> <5|10>`, chaining so
each beat's poster is the next clip's start frame. Ordered-events block in every prompt.

**Step 7: Voiceover.** One `gen_vo.sh` call per line. Then place per the SYNC LAW above.

**Step 8: Music and mix.** See the audio section below.

**Step 9: Delivery. NO CAPTIONS.** Style 14 is the standing exception to Rule 13. The copy is
already in the posters, full-frame and designed. A caption band double-prints it and fights the
layout. Steven's call, 2026-08-28. Do not reserve a caption band when composing the posters either.

## Audio for stop-motion collage

**Do not scatter punctual SFX over continuous motion.** This footage never stops moving, so there
are no discrete impacts to hit. Thirty-six placed cues over 31 seconds sounded, accurately, like
random noise. Measure first:

```bash
# frame-difference peaks = the only places a hit has something to land on
python3 scripts/motion_onsets.py cut.mp4        # prints only the moments a hit can land on
```

On the supplement cut that returned **7 real onsets in 31.5 seconds**, all of them page
transitions. Place hits there and nowhere else.

**Never build a texture bed by repeating one sample at a regular interval.** Laying a 0.3s
`paper.wav` down every ~0.11s comb-filters into an audible pitched tone. Measured: a **1307 Hz
peak sitting 72.7x above the noise floor**, which the client heard as "a weird guitar string every
few seconds." Band-shaped noise with a slow random envelope measured 4.8x on the same test and is
the correct way to build a rustle. Check any bed you build:

```python
X = np.abs(np.fft.rfft(seg * np.hanning(len(seg))))
print(X.max() / np.median(X))   # under ~30 = noise. Hundreds = you have made a note.
```

And having done all that: on the delivered cut the client asked for the SFX track to be dropped
entirely in favour of music. **Try the mix with music alone before building an SFX bed at all.**

**Duck the music with `scripts/duck_music.py`, not `sidechaincompress`,** which hung on this material. Envelope
follower on the VO, 80ms attack, 450ms release, -20dB under voice and -10dB in the gaps. Verify
the gaps are not silent by measuring RMS in them.

Target **-15 LUFS** for Meta.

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
- [ ] Every word on screen came from a poster still, not from a video model
- [ ] Each VO line FINISHES as its poster settles, verified with silencedetect (SYNC LAW)
- [ ] Script order matches POSTER order; every line describes what is on that frame
- [ ] Any texture bed measured under ~30x peak/median (no comb tone)
- [ ] Copy proofread on the posters, not on the board
- [ ] Every scene earns its seconds against the argument
- [ ] Tell #3 checked: motion accelerates and settles, nothing at constant velocity
      (`ai-tells.md`)
- [ ] NO burned-in captions (Style 14 exception to Rule 13) and no reserved caption band
