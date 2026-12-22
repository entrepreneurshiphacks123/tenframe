# The tell that kills each format

Every AI creative format has one specific giveaway. Not "it looks AI," which is useless
feedback, but a single named defect the viewer feels and cannot articulate. Each one has a
cheap fix that costs nothing but a line in the prompt or a cut in the edit.

Run this **before anything goes live**. It takes about twenty minutes a batch and it is the
step everyone skips, because the ad already looks finished.

> Source: Marianne Larsen, "7 AI UGC Ad Formats That Work, And The Tell That Kills Each One"
> (LinkedIn, Aug 2026). Folded in here because the tells are a QC layer this skill did not have.
> Her framing, mapped onto our style presets.

| # | Format | Style preset | The tell | The fix |
|---|---|---|---|---|
| 1 | Talking head | 3 | The eyes never break. A generated face holds your gaze the whole way through | Script the look-away. Write "glances off" into the line before the strongest claim, and cut on a breath instead of at the end of a sentence |
| 2 | Podcast / two-hander | 13 | Nobody interrupts. Generated dialogue waits its turn every time, and both voices sit at identical mic distance in identical room tone | Write overlap in deliberately. Vary the two mic perspectives |
| 3 | Animated story | 9, 7 | Everything moves at the same speed. Constant velocity, so nothing has weight | Accelerate into each move, settle after it, and hold a beat after the key action |
| 4 | Claymation | 2 | It is too clean. Real clay carries thumbprints, dust and damage that change frame to frame | Ask for fingerprints and surface irregularity, then accept the small inter-frame flicker instead of correcting it. The flicker is the signature |
| 5 | Chalkboard explainer | 10 | The line is too perfect and too fast. Real chalk has pressure changes, dust, and a wobble where the wrist turns | Slow the draw to the pace of the voiceover, never faster. Vary the line. Let one letter come out badly and leave it |
| 6 | Brick-built toy | 11 | The grid. Real bricks lock to it so every seam aligns; generated ones drift half a stud off and the studs catch light too softly | Check alignment before anything else. If the seams line up, most other sins are forgiven |
| 7 | In-car | 12 | The light does not move, and the background slides past like wallpaper | Either commit to light moving across the face, or park the car. A stationary car beats a moving one with frozen light |
| 8 | Stickman line animation | 15 | Drift. Line weight thickens, proportions shift, and by clip 3 the figure has quietly grown a face — because every clip was generated with no memory of the last | Repeat the full character lock inside every prompt, never in a global block the prompts refer back to. Then put the first and last frame of every clip side by side before you assemble |
| 9 | Code-drawn | 16 | It moves like slides. Panels arrive at constant speed and the camera is locked off | Put everything in one 3D space, move the camera through it, and give every object a landing and a shadow |

## Why #3 matters most here

"Everything moves at the same speed" is the tell that kills **our** formats specifically,
because Tenframe's whole premise is mechanism explainers. A molecule crossing a cell wall at
exactly the pace of a character walking in the previous shot reads as a diagram sliding, not
a thing happening. Two completely different objects, identical motion.

So for styles 7 and 9, put motion dynamics in the prompt explicitly, per stage:
- what **accelerates** into the move
- what **settles** after it
- where the **held beat** is, right after the thing you want remembered

A held beat feels wrong in the edit and correct in the head. Build it into the timed shot
list rather than hoping the model invents it.

## The running order for a batch

1. **Talking head first**, to prove the angle before spending on anything else.
2. **Rebuild the winners** as podcast ads and animated stories.
3. **Run the animation styles against each other** on the same script.
4. **Add the in-car version** where the angle suits it.
5. **Check every survivor against its own tell** before it goes live.

Step 5 is the one that gets skipped. Do not skip it.
