#!/usr/bin/env python3
"""
Cut out faces on transparent, then LEVEL pupils so the inter-pupil line is horizontal.
Writes leveled cutouts to <out_dir>/ and a level_meta.json (per-frame: size + eye position).

Run with the character-sheet venv python:
  .csvenv/bin/python cutout_level.py --in retouched --out cutout_lvl --model face_landmarker.task \
      [--profile s26 ...]   # frames with only one visible eye -> leveled by torso axis instead

Input filenames become keys (without extension). Pass the retouched stills (one per angle/expression).
"""
import argparse, json, math, os, glob
import numpy as np
from PIL import Image
from rembg import remove, new_session
from scipy import ndimage
import mediapipe as mp
from mediapipe.tasks import python as mpp
from mediapipe.tasks.python import vision

def detect_eyes(pil, lmk):
    img = pil.convert("RGB"); w, h = img.size
    r = lmk.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=np.array(img)))
    if not r.face_landmarks: return None
    L = r.face_landmarks[0]
    R  = np.mean([(L[i].x*w, L[i].y*h) for i in range(468, 473)], axis=0)  # right iris
    Le = np.mean([(L[i].x*w, L[i].y*h) for i in range(473, 478)], axis=0)  # left iris
    ang = math.degrees(math.atan2(Le[1]-R[1], Le[0]-R[0]))
    return R, Le, ang

def torso_angle(im):
    a = np.array(im); al = a[:, :, 3] > 40; ys, xs = np.where(al)
    y0, y1 = ys.min(), ys.max(); h = y1-y0; cy, cx = [], []
    for r in range(int(y0+0.55*h), int(y0+0.90*h)):
        c = np.where(al[r])[0]
        if len(c) > 20: cy.append(r); cx.append(c.mean())
    if len(cy) > 5:
        m = np.polyfit(np.array(cy), np.array(cx), 1)[0]
        return max(-9, min(9, math.degrees(math.atan(m))))
    return 0.0

def clean_cut(rgb, sess):
    out = remove(rgb, session=sess, post_process_mask=True, alpha_matting=True,
                 alpha_matting_foreground_threshold=240, alpha_matting_background_threshold=15,
                 alpha_matting_erode_size=8).convert("RGBA")
    a = np.array(out); al = a[:, :, 3] > 50; al = ndimage.binary_fill_holes(al)
    lbl, n = ndimage.label(al)
    if n > 1:
        sz = ndimage.sum(al, lbl, range(1, n+1)); al = lbl == (np.argmax(sz)+1)
    al = ndimage.binary_closing(al, iterations=3)
    a[:, :, 3] = np.where(al, a[:, :, 3], 0)
    return Image.fromarray(a)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", required=True)
    ap.add_argument("--out", dest="out", required=True)
    ap.add_argument("--model", default="face_landmarker.task")
    ap.add_argument("--profile", nargs="*", default=[])
    ap.add_argument("--profile-angle", type=float, default=None,
                    help="manual rotation (deg) for profile frames if torso auto-level looks off")
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)
    lmk = vision.FaceLandmarker.create_from_options(
        vision.FaceLandmarkerOptions(base_options=mpp.BaseOptions(model_asset_path=args.model), num_faces=1))
    sess = new_session("u2net_human_seg")
    meta = {}
    for path in sorted(glob.glob(os.path.join(args.inp, "*.png")) + glob.glob(os.path.join(args.inp, "*.jpg"))):
        k = os.path.splitext(os.path.basename(path))[0]
        rgb = Image.open(path).convert("RGB")
        is_prof = k in args.profile
        if is_prof:
            corr = args.profile_angle if args.profile_angle is not None else torso_angle(clean_cut(rgb, sess))
        else:
            d = detect_eyes(rgb, lmk); corr = d[2] if d else 0.0
        rgb_r = rgb.rotate(corr, resample=Image.BICUBIC, expand=True, fillcolor=(255, 255, 255))
        cut = clean_cut(rgb_r, sess)
        a = np.array(cut); al = a[:, :, 3] > 40; ys, xs = np.where(al)
        x0, y0, x1, y1 = xs.min(), ys.min(), xs.max(), ys.max()
        cut_c = cut.crop((x0, y0, x1+1, y1+1)); cut_c.save(os.path.join(args.out, f"{k}.png"))
        d2 = detect_eyes(rgb_r, lmk)
        if d2:
            R, Le, _ = d2; eyeX = (R[0]+Le[0])/2 - x0; eyeY = (R[1]+Le[1])/2 - y0
        else:
            eyeX = (x1-x0)*0.45; eyeY = (y1-y0)*0.28
        meta[k] = {"w": cut_c.width, "h": cut_c.height, "eyeX": float(eyeX), "eyeY": float(eyeY),
                   "corr": float(corr), "profile": is_prof}
        print(f"{k}: corr={corr:+.2f}  eye=({eyeX:.0f},{eyeY:.0f})")
    json.dump(meta, open(os.path.join(args.out, "level_meta.json"), "w"), indent=2)
    print("wrote", os.path.join(args.out, "level_meta.json"))

if __name__ == "__main__":
    main()
