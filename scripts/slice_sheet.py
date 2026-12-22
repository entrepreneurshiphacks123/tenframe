#!/usr/bin/env python3
"""Slice a Tenframe contact sheet into individual panel images.

WHY: passing the whole 2x5 grid as ONE reference makes each panel ~260x180px, which the
video model's vision encoder downsamples again. It reads the STYLE clearly and the BLOCKING
vaguely, so shot correspondence drifts (supplement stickman, 2026-09-02). Sliced panels arrive
full-resolution in their own reference slots, and the prompt can address them as
[Image1]..[ImageN] with one narrow job each. Seedance 2.5 takes up to 30 images.

Crops the ILLUSTRATION area inside each card, excluding the label/caption bands, so the
board's own text never enters the reference (Rule 3: the model renders any text it sees).

Usage: slice_sheet.py <sheet.png> <outdir> [--rows 2] [--cols 5]
                      [--top 0.30] [--bot 0.90] [--pad 0.012] [--label-frac 0.13]
  --top/--bot  fraction of sheet height where the GRID band lives (below header, above footer)
  --label-frac fraction of each cell trimmed off the top (the ALL-CAPS panel label)
  --caption-frac fraction trimmed off the bottom (the caption line)
"""
import sys, os, argparse
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument("sheet"); ap.add_argument("outdir")
ap.add_argument("--rows", type=int, default=2); ap.add_argument("--cols", type=int, default=5)
ap.add_argument("--top", type=float, default=0.30); ap.add_argument("--bot", type=float, default=0.90)
ap.add_argument("--pad", type=float, default=0.012)
ap.add_argument("--label-frac", type=float, default=0.13)
ap.add_argument("--caption-frac", type=float, default=0.16)
ap.add_argument("--prefix", default="p")
ap.add_argument("--min-side", type=int, default=320,
    help="upscale each panel so its shortest side is at least this. MiniMax H3 REJECTS reference "
         "images under 256x256 (image_too_small); a 2x5 sheet at 1536x864 yields ~299x179 panels, "
         "so the default upscales. Adds no information but clears the validator.")
a = ap.parse_args()

im = Image.open(a.sheet).convert("RGB"); W, H = im.size
os.makedirs(a.outdir, exist_ok=True)
gy0, gy1 = int(H * a.top), int(H * a.bot)
cw, ch = W / a.cols, (gy1 - gy0) / a.rows
padx, pady = cw * a.pad, ch * a.pad
n = 0
for r in range(a.rows):
    for c in range(a.cols):
        n += 1
        x0 = c * cw + padx; x1 = (c + 1) * cw - padx
        y0 = gy0 + r * ch + pady; y1 = gy0 + (r + 1) * ch - pady
        h = y1 - y0
        y0 += h * a.label_frac          # drop the ALL-CAPS label band
        y1 -= h * a.caption_frac        # drop the caption line
        out = os.path.join(a.outdir, f"{a.prefix}{n:02d}.png")
        panel = im.crop((int(x0), int(y0), int(x1), int(y1)))
        pw, ph = panel.size
        if min(pw, ph) < a.min_side:
            k = a.min_side / min(pw, ph)
            panel = panel.resize((int(pw * k), int(ph * k)), Image.LANCZOS)
        panel.save(out)
        print(f"  {out}  {panel.size[0]}x{panel.size[1]}")
print(f"{n} panels -> {a.outdir}")
