# Style 16: Code-Drawn Film

You write the shot. No image model, no video model, no API bill. The scene is a web page with real
depth and a moving camera, and `scripts/capture_html.sh` photographs it one frame at a time.

**Best on Claude Opus.** This style is only as good as the code, and the strongest model writes
visibly better camera moves.

## When to use it

| Good fit | Wrong fit |
|---|---|
| Words, quotes, questions and answers | A person talking |
| Cards, papers, notes, labels on a desk | Food, water, skin, fabric |
| Charts, counters, timelines, maps | A real place |
| A comparison, or a list that builds | Anything that must look filmed |
| Your own real photos, placed in the scene | A product doing something physical |

Mix it. A strong 30 seconds is often two code-drawn shots around one filmed clip. Code carries the
facts, footage carries the feeling.

## Cost
Rendering is free. It uses Claude tokens to write and about five minutes of computer time for
20 seconds of video. Changing a word means editing one line and capturing again.

## Start from the template

`templates/code-drawn/case-board.html` is a finished shot. A torn strip types the hook, cards deal onto
a dark desk, the camera drops in on each one, it flips to its answer, and the camera lands on a closing
card with a real photo. Edit the `SCENE` block at the top and leave the rest alone.

```bash
open templates/code-drawn/case-board.html          # preview, plays on a loop
scripts/capture_html.sh my-scene.html out.mp4 1080x1920 30
```

Add `?t=6.5` to the address to freeze on one moment. Check four or five moments before you capture.

## Writing a new scene from scratch

The page must do three things or the capture will not match the preview:
1. `window.seek(ms)` draws the frame for that moment, using nothing but the time it is given.
2. `window.LOOP` is the full length in milliseconds.
3. No `Math.random()` and no running clock. Use the seeded `rng()` in the template.

Then hold these rules. They are the difference between a film and a slide deck.

- **One world, one camera.** Every object lives in the same 3D space. Move the camera to the next thing
  instead of swapping the screen.
- **Tilt it.** 12 to 25 degrees of tilt and a few degrees of roll. A flat straight-on view reads as a page.
- **Nothing moves at one speed.** Accelerate in, settle, hold still. The template's `io()` and `out()` do it.
- **Everything casts a shadow** that slides away as the object lifts and tightens as it lands.
- **Real materials.** Paper grain, torn edges, wood. Draw them with seeded noise on a canvas.
- **One accent color.** Everything else stays the color of paper and desk.
- **Big type.** On a 1080 wide phone video nothing the viewer has to read goes under 44px.
- **Hold long enough to read.** Letters divided by 15, plus 1.5 seconds, after the text finishes arriving.
- **Keep text inside the middle 84%** of the frame, clear of the app's buttons on the right and bottom.
- **Real photos only for real people.** Never draw or generate a named person's face.

## Scenes worth asking for
- **Case board:** questions on cards, each one flips to its answer.
- **Side by side:** two stacks of paper build at the same pace until one runs out.
- **Counter:** a number climbs while the thing it counts piles up on the desk.
- **Timeline:** the camera flies along a strip of dates and stops on three of them.
- **Map:** the camera drops from a country to a town, and a pin lands.
- **Receipt:** line items print one at a time and the total lands last.
- **Review wall:** real customer reviews pinned up, the camera finds one and pushes in.

## Checks before you deliver
- [ ] The words, the claims and every photo are approved by the brand owner
- [ ] Frozen at five moments: nothing cut off, nothing overlapping by accident
- [ ] Every line reads at arm's length on a phone, with the sound off
- [ ] The first second already has something moving and something to read
- [ ] The last card holds 3 seconds or more
- [ ] Skip `cut_gate.py` on a single one-take shot. It reads fast camera moves as cuts. Use it on the finished edit
- [ ] Voice or music added with `assemble.sh` only after the picture is locked
