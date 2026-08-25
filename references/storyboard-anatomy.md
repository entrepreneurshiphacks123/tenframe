# Storyboard Anatomy

Exact spec of a Tenframe sheet + the prompt template.

## Format
- 16:9 landscape, warm cream/neutral background, rounded card elements
- Grid: 2 rows × 5 columns = 10 frames; 15s total (1.5s × 10)

## The five zones
**1 — Header:** top-left circular hero thumbnail (final outcome/product); centered ALL-CAPS title; subtitle "TOTAL VIDEO TIME: 15 SECONDS"; top-right legend box.
**2 — Legend box:** rounded rectangle, exactly 4 icons in a 2×2 grid, captions under each. Icons invented per topic (one is usually a clock = TIME).
**3 — Divider:** one black full-width banner, white text `PART 1 — [LABEL] (15 SECONDS)`.
**4 — 10-frame grid:** each card = number circle (1–10), ALL-CAPS label, "1.5s" tag (top-right), 1–2 legend icons, central illustration, 3–6 word caption. Mix ~7–8 action shots + 2–3 product/detail close-ups.
  - **Motion notation (required on any movement shot):** draw a **subject motion arrow** (figure mid-stride, direction of travel), a **camera-move label** (`DOLLY BACK` / `TRACK WITH` / `PUSH IN` / `WHIP`), and **action/speed lines** on moving elements. The subject's **position must progress** across panels (not centered in every frame). For walk-and-talks this is mandatory — see `references/walk-and-talk.md`. A board without motion notation is a row of portraits, not a storyboard.
**5 — Footer:** 4 columns — 🎬 VIDEO FLOW · 📷 CAMERA TIPS · ☀️ LIGHT & STYLE · [EXPERT NOTES renamed per topic].

## Prompt template
```
Create a single landscape (16:9) storyboard reference sheet for a 15-second video
titled "[TITLE IN ALL CAPS]" with the subtitle "TOTAL VIDEO TIME: 15 SECONDS"
centered at the top. Warm cream background, clean modern design, rounded white cards.

OVERALL LAYOUT
- Top-left: small circular hero thumbnail showing [FINAL OUTCOME / HERO]
- Top-right: legend box with 4 icons in 2x2 grid:
    [ICON 1]=[CATEGORY 1]  [ICON 2]=[CATEGORY 2]  [ICON 3]=[usually clock=TIME]  [ICON 4]=[CATEGORY 4]

SECTION DIVIDER: black banner "PART 1 — [LABEL] (15 SECONDS)"

10-FRAME GRID (2 rows x 5 columns) — each card: number circle, ALL-CAPS label,
"1.5s" tag, 1-2 legend icons, central illustration, short caption.
CHARACTER: [one line — identical across all 10 frames]
SETTING: [one line — consistent across all 10 frames]
FRAMES:
1. [LABEL] — [icons] — "[caption]"  ([illustration])
... through 10.
Mix character action shots ([#s]) with product/detail close-ups ([#s]).

FOOTER (4 columns):
VIDEO FLOW: "[how cuts flow]"  CAMERA TIPS: "[angles/variety]"
LIGHT & STYLE: "[lighting + mood]"  [EXPERT NOTES]: "[topic tips]"

VISUAL STYLE: [PASTE STYLE BLOCK]
- consistent subject across all 10 frames, cohesive palette,
- bold sans-serif titles, lighter captions, rounded cards w/ soft shadows,
- professional storyboard reference aesthetic.
```

> If a real product/person appears, pass its image as a reference to the generator
> (see `gen_sheet.sh`) — describe it briefly in words; the reference image guarantees fidelity.

## The 180-degree line (added 2026-08-12, caught by Steven on the Shelf board)
Generated storyboard panels LOVE to mirror geometry between panels. Before writing
any sheet prompt, DECLARE THE AXIS in one sentence and repeat it per panel: which
side of frame the key set piece lives on, which way the subject faces, and that no
camera ever crosses the line ("the wall is frame-LEFT, the host on its RIGHT facing
LEFT, in every panel; never mirror"). When regenerating individual panels, anchor to
reference panels that are ON the correct side of the line — anchoring to a flipped
panel propagates the flip. Human review of the assembled board specifically checks
screen direction before any video renders.
