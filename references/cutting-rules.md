# Cutting rules

These came from finished films where the same notes kept coming back. They apply to every style.

## Five rules for the picture
1. **A shot runs at least 1.2 seconds.** Nothing new lands in the last second before a cut.
2. **The next shot is a different picture.** To get closer, push in during the shot. Never cut to the same
   picture at another size.
3. **A picture runs once per film.** The one exception is ending on the picture you opened with.
4. **Text holds.** A headline stays 3.5 seconds or more, a number or card 3 seconds or more after it lands.
5. **An AI clip ends before its last frame.** If the line runs longer, cut to a new picture. Never slow a
   clip down to fill time, and never let it freeze.

Run `python3 scripts/cut_gate.py final.mp4` to catch most of these. Then look at each flag yourself.

## Rhythm
- First 30 seconds: a new picture about every 2 to 4 seconds. After that, average 4 or under.
- One picture for one idea. Speed comes from more pictures, not from cropping the same one again.
- Give each section one fast stretch and one breath.
- Reveal a thing just before the voice says it, by about a quarter of a second. Late feels like a mistake.
- When the voice names a thing, show that exact thing.

## Which engine for which shot

| The shot | Use | Why |
|---|---|---|
| Words, cards, charts, maps, numbers | Style 16, code-drawn | Free, and it can spell |
| Slow push in on one detailed object | `render_i2v_kling.sh` | Holds detail well |
| One physical action: slides, drops, pours, shuts | `render_muse.py` | Kling tends to bend these |
| Character story from a storyboard | `render_seedance.sh` | Reads the whole sheet, up to 30s |
| Seedance refused it, or you want 2K | `render_h3.sh` | Different filter, more resolution |
| Moving through a space | `render_i2v_travel.sh` | Free camera, so check the middle frames |
| A real person | Film them | Nothing beats it |

## Sound
- Use an effect only when the viewer sees something physical happen. A card appearing gets none.
- Keep background sound well under the voice.
- Never let the track drop to pure digital silence. Leave a little room tone.
- Listen for hiss and high whines in generated sound. They are common and people notice.
