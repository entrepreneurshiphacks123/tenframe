#!/usr/bin/env python3
"""
Compose the master character sheet from leveled face cutouts (+ optional body cutouts).
Faces are placed by EYE-LINE so pupils sit at the same height in every panel.

  .csvenv/bin/python compose.py --config sheet.json --out MASTER.png

sheet.json:
{
  "title": "NAME",
  "subtitle": "6'3\" · 210 LB · WARDROBE · PHOTOREAL LIKENESS LOCK",
  "face_dir": "cutout_lvl",          # dir with leveled cutouts + level_meta.json
  "body_dir": "cutout_body",          # optional dir of full-body cutouts (already bbox-cropped)
  "body":        [["front","FRONT"],["tq","3/4 TURN"],["side","SIDE"],["back","BACK"]],
  "angles":      [["s05","FRONT"],["s21","3/4 TURN"],["s26","PROFILE"]],
  "expressions": [["s34","NEUTRAL"],["s38","CONFIDENT"],["s36","SMILE"],
                  ["s09","LAUGH"],["s15","INTENSE"],["s32","SURPRISED"]],
  "footer": "..."
}
Omit "body"/"body_dir" for a face-only sheet.
"""
import argparse, json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ARI  = "/System/Library/Fonts/Supplemental/Arial.ttf"
ARIB = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
BG=(214,215,219); PANEL=(226,227,231); INK=(34,36,42); SUB=(112,115,124); BORD=(198,200,207)

def F(p,s): return ImageFont.truetype(p,s)
def mask(w,h,r):
    m=Image.new("L",(w,h),0); ImageDraw.Draw(m).rounded_rectangle([0,0,w-1,h-1],radius=r,fill=255); return m

def main():
    ap=argparse.ArgumentParser(); ap.add_argument("--config",required=True); ap.add_argument("--out",required=True)
    a=ap.parse_args(); cfg=json.load(open(a.config))
    meta=json.load(open(os.path.join(cfg["face_dir"],"level_meta.json")))
    has_body = bool(cfg.get("body"))

    MARGIN=46; GAP=30; FCELL=540
    sheet_w=MARGIN*2+3*FCELL+2*GAP
    HEADER=190; LABEL_H=52; SEC_H=48
    FFIG=470; EYE_FRAC=0.40
    med_h=np.median([meta[k]["h"] for k in meta]); FSC=(1.62*FFIG)/med_h
    row_block=FFIG+LABEL_H

    BCOLS=len(cfg.get("body",[])) or 1; BGAP=26
    BCELL=(sheet_w-MARGIN*2-(BCOLS-1)*BGAP)//BCOLS if has_body else 0
    BFIG=int(BCELL*1.62) if has_body else 0

    y=HEADER
    blocks=[]
    if has_body: blocks.append(("body",y)); y+=SEC_H+BFIG+LABEL_H+30
    blocks.append(("angles",y)); y+=SEC_H+FFIG+LABEL_H+26
    blocks.append(("expr",y))
    n_exp_rows=(len(cfg["expressions"])+2)//3
    sheet_h=y+SEC_H+n_exp_rows*row_block+ (n_exp_rows-1)*16 +MARGIN

    sheet=Image.new("RGB",(sheet_w,sheet_h),BG); d=ImageDraw.Draw(sheet)
    for yy in range(sheet_h):
        t=yy/sheet_h; d.line([(0,yy),(sheet_w,yy)],fill=tuple(int(BG[i]*(1-0.05*t)) for i in range(3)))
    f_title,f_sub,f_sec,f_lbl,f_meta=F(ARIB,78),F(ARI,27),F(ARIB,29),F(ARIB,27),F(ARI,22)
    d.text((MARGIN,40),cfg["title"],font=f_title,fill=INK)
    d.text((MARGIN+4,126),cfg.get("subtitle",""),font=f_sub,fill=SUB)
    d.line([(MARGIN,162),(sheet_w-MARGIN,162)],fill=(172,174,182),width=3)

    def face_panel(cx,y0,k,lbl):
        pw,ph=FCELL,FFIG; tile=Image.new("RGBA",(pw,ph),PANEL+(255,))
        im=Image.open(os.path.join(cfg["face_dir"],f"{k}.png")).convert("RGBA")
        nw,nh=int(im.width*FSC),int(im.height*FSC); im=im.resize((nw,nh),Image.LANCZOS)
        ex=meta[k]["eyeX"]*FSC; ey=meta[k]["eyeY"]*FSC
        px=int(pw/2-ex); py=int(EYE_FRAC*ph-ey)
        sh=Image.new("RGBA",(pw,ph),(0,0,0,0)); sm=im.split()[3].point(lambda v:int(v*0.26))
        s2=Image.new("RGBA",(nw,nh),(0,0,0,255)); s2.putalpha(sm); sh.paste(s2,(px+6,py+9),s2)
        tile.alpha_composite(sh.filter(ImageFilter.GaussianBlur(11))); tile.alpha_composite(im,(px,py))
        tile.putalpha(mask(pw,ph,20)); sheet.paste(tile,(cx,y0),tile)
        d.rounded_rectangle([cx,y0,cx+pw,y0+ph],radius=20,outline=BORD,width=2)
        lw=d.textlength(lbl,font=f_lbl); d.text((cx+(pw-lw)//2,y0+ph+12),lbl,font=f_lbl,fill=INK)

    def body_panel(cx,y0,k,lbl):
        pw,ph=BCELL,BFIG; tile=Image.new("RGBA",(pw,ph),PANEL+(255,))
        im=Image.open(os.path.join(cfg["body_dir"],f"{k}.png")).convert("RGBA")
        sc=min((pw-40)/im.width,(ph-28)/im.height); nw,nh=int(im.width*sc),int(im.height*sc)
        im=im.resize((nw,nh),Image.LANCZOS); px=(pw-nw)//2; py=ph-nh-12
        sh=Image.new("RGBA",(pw,ph),(0,0,0,0)); sm=im.split()[3].point(lambda v:int(v*0.22))
        s2=Image.new("RGBA",(nw,nh),(0,0,0,255)); s2.putalpha(sm); sh.paste(s2,(px+5,py+8),s2)
        tile.alpha_composite(sh.filter(ImageFilter.GaussianBlur(10))); tile.alpha_composite(im,(px,py))
        tile.putalpha(mask(pw,ph,18)); sheet.paste(tile,(cx,y0),tile)
        d.rounded_rectangle([cx,y0,cx+pw,y0+ph],radius=18,outline=BORD,width=2)
        lw=d.textlength(lbl,font=f_lbl); d.text((cx+(pw-lw)//2,y0+ph+11),lbl,font=f_lbl,fill=INK)

    pos=dict(blocks)
    if has_body:
        d.text((MARGIN,pos["body"]+6),"FULL-BODY TURNAROUND",font=f_sec,fill=SUB)
        for i,(k,lbl) in enumerate(cfg["body"]): body_panel(MARGIN+i*(BCELL+BGAP),pos["body"]+SEC_H,k,lbl)
    d.text((MARGIN,pos["angles"]+6),"FACE — ANGLES",font=f_sec,fill=SUB)
    for i,(k,lbl) in enumerate(cfg["angles"]): face_panel(MARGIN+i*(FCELL+GAP),pos["angles"]+SEC_H,k,lbl)
    d.text((MARGIN,pos["expr"]+6),"FACE — EXPRESSIONS",font=f_sec,fill=SUB)
    for idx,(k,lbl) in enumerate(cfg["expressions"]):
        r,c=divmod(idx,3); face_panel(MARGIN+c*(FCELL+GAP),pos["expr"]+SEC_H+r*(row_block+16),k,lbl)
    if cfg.get("footer"):
        d.text((MARGIN,sheet_h-MARGIN+6),cfg["footer"],font=f_meta,fill=SUB)
    sheet.save(a.out); print("saved",a.out,sheet.size)

if __name__=="__main__":
    main()
