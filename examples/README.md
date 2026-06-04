# Example — Founder-origin spot (30s, 9:16, claymation)

A worked example of the full pipeline: a kids' supplement brand, founder-narrated origin story.

## The story (co-written first, before any pixels)
A mom takes NAC + quercetin daily, knows it would protect her toddler too — but the child is too young to swallow pills, and nothing on the shelves is made for kids. So she makes it herself. **Pain → solution**, told in two 15s parts.

## Pipeline used
1. **Creative direction** — agreed the founder-led + voiceover angle, 9:16, 30s.
2. **Two storyboard sheets** (Part 1 pain / Part 2 solution) via `gen_sheet.sh`, each passing the **real product photo + the founder's photo** as references so the clay product and clay founder matched reality.
3. **Voiceover** — two segments via `gen_vo.sh` (one per 15s half, ~30 words each).
4. **Two Seedance clips** via `render_seedance.sh ... 15 9:16 sheet.png product.png founder.png` (Fast 720p).
5. **Assembly** — `assemble.sh final.mp4 "vo1.mp3,vo2.mp3" part1.mp4 part2.mp4` (per-half VO alignment, mixed over ducked ambient).

## Sample voiceover script (~30 words per 15s half)
**Part 1 — pain:**
> "Every day, I take NAC and quercetin. I knew it would protect my daughter too. But she was too young for pills. I'd hide them in her food, and she'd just cry and spit them out. Nothing was made for toddlers."

**Part 2 — solution:**
> "So I made it myself. One drop. No pills, no fight. NAC, quercetin, vitamin C, zinc, and elderberry. Everything I trust, finally made for her. Small but mighty."

## Lessons this example bakes into the skill
- **Co-write the script first** — the founder-origin angle was far stronger than the generic "sick day" arc the model would have invented.
- **Pass real reference images** — the product and founder must be references, never described-and-hoped.
- **Confirm aspect + duration** — 9:16 and 30s were explicit choices, not assumptions.
- **VO per half** — one continuous VO stretched to 30s drifts; two segments fit to their halves align cleanly.
- **Leave AI text alone** — the model garbles on-screen text; the clean footage + voiceover carry the message.

> Generated media isn't committed (see `.gitignore`) — run the pipeline with your own brand to produce your own.
