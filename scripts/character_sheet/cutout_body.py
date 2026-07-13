#!/usr/bin/env python3
"""
Cut out full-body shots on transparent and bbox-crop them for compose.py.
  .csvenv/bin/python cutout_body.py --in fullbody --out cutout_body
Input PNGs (front.png, tq.png, side.png, back.png) -> same names in --out.
"""
import argparse, os, glob
import numpy as np
from PIL import Image
from rembg import remove, new_session
from scipy import ndimage

ap=argparse.ArgumentParser(); ap.add_argument("--in",dest="inp",required=True); ap.add_argument("--out",required=True)
a=ap.parse_args(); os.makedirs(a.out,exist_ok=True)
sess=new_session("u2net_human_seg")
for p in sorted(glob.glob(os.path.join(a.inp,"*.png"))):
    k=os.path.splitext(os.path.basename(p))[0]
    out=remove(Image.open(p),session=sess,post_process_mask=True,alpha_matting=True,
               alpha_matting_foreground_threshold=240,alpha_matting_background_threshold=15,
               alpha_matting_erode_size=8).convert("RGBA")
    arr=np.array(out); al=arr[:,:,3]>50; al=ndimage.binary_fill_holes(al)
    lbl,n=ndimage.label(al)
    if n>1: sz=ndimage.sum(al,lbl,range(1,n+1)); al=lbl==(np.argmax(sz)+1)
    al=ndimage.binary_closing(al,iterations=2); arr[:,:,3]=np.where(al,arr[:,:,3],0)
    ys,xs=np.where(arr[:,:,3]>40)
    Image.fromarray(arr).crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1)).save(os.path.join(a.out,f"{k}.png"))
    print("body",k)
print("done")
