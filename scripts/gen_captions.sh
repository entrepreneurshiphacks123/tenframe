#!/usr/bin/env bash
# Burn word-aligned social captions onto a cut. Usage:
#   gen_captions.sh <in.mp4> <vo.mp3> <out.mp4> [script.txt] [max_words_per_chunk]
# Aligns the FINAL voice track with Whisper word timestamps, groups words into phrases that
# BREAK ON PUNCTUATION (never mid-clause), renders them at ONE size, and burns them in.
# Run this LAST (SKILL.md Rule 13): every timing moves if the VO changes.
# Never let the video model render text (Rule 3) — it garbles and cannot be timed.
#
# Burn path: libass if the ffmpeg build has it, else PIL-rendered PNGs + overlay. MANY builds
# ship without libass AND without libfreetype (homebrew arm64, 2026-08-26), so drawtext is
# gone too. The PIL path needs no ffmpeg text support at all.
# Requires OPENAI_API_KEY + ffmpeg. macOS bash 3.2 safe (no mapfile).
set -euo pipefail
[ $# -lt 3 ] && { echo "usage: gen_captions.sh <in.mp4> <vo.mp3> <out.mp4> [script.txt] [max_words]"; exit 1; }
: "${OPENAI_API_KEY:?export OPENAI_API_KEY first}"
IN="$1"; VO="$2"; OUT="$3"; SCRIPT="${4:-}"; MAXW="${5:-4}"
# Pass the SOURCE SCRIPT when you have it: phrase breaks then come from YOUR punctuation
# instead of being guessed off the transcript. This is alignment, not blind ASR (Rule 13).
WD="$(mktemp -d)"; trap 'rm -rf "$WD"' EXIT
W="$(ffprobe -v error -select_streams v:0 -show_entries stream=width  -of default=nw=1:nk=1 "$IN")"
H="$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of default=nw=1:nk=1 "$IN")"

echo "aligning words against $(basename "$VO") ..."
curl -sS https://api.openai.com/v1/audio/transcriptions \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -F file=@"$VO" -F model=whisper-1 -F response_format=verbose_json \
  -F "timestamp_granularities[]=word" > "$WD/words.json"

# group into phrase chunks -> chunks.json (single source of truth for both burn paths)
python3 - "$WD/words.json" "$WD/chunks.json" "$MAXW" "$SCRIPT" <<'PY'
import json,sys
import re
src,dst,maxw = sys.argv[1],sys.argv[2],int(sys.argv[3])
script = sys.argv[4] if len(sys.argv)>4 and sys.argv[4] else ""
words=json.load(open(src)).get("words") or []
if not words: sys.exit("no word timestamps returned")

# Never end a caption on one of these: it strands the reader mid-thought.
DANGLING={"the","a","an","and","or","but","of","to","in","on","at","for","with","from",
          "is","are","was","were","it","its","her","his","their","my","your","that","this",
          "so","what","does","do","all","every","can","cant","i"}
def split_phrase(grp,maxw):
    """Split one punctuation-delimited phrase into balanced chunks, avoiding breaks that
    leave a function word stranded at the end of a caption."""
    n=len(grp)
    if n<=maxw: return [grp]
    k=-(-n//maxw)                          # number of chunks, ceil
    base=n//k; extra=n%k
    cuts=[]; i=0
    for j in range(k-1):
        i+=base+(1 if j<extra else 0)
        cuts.append(i)
    for ci,c in enumerate(cuts):           # nudge a cut left/right off a dangling word
        lo=cuts[ci-1]+1 if ci else 1
        hi=cuts[ci+1]-1 if ci+1<len(cuts) else n-1
        if grp[c-1]["word"].strip().lower().strip(".,?!'’") in DANGLING:
            for d in (1,-1,2,-2):
                t=c+d
                if lo<=t<=hi and grp[t-1]["word"].strip().lower().strip(".,?!'’") not in DANGLING:
                    cuts[ci]=t; break
    out=[]; prev=0
    for c in cuts+[n]:
        if c>prev: out.append(grp[prev:c]); prev=c
    return out

def phrase_sizes_from_script(path,n):
    """Phrase lengths (in words) taken from the script's own punctuation."""
    txt=open(path).read()
    parts=[p for p in re.split(r'[.,?!;:\n]+',txt) if p.strip()]
    sizes=[len(p.split()) for p in parts]
    if sum(sizes)!=n:   # tokenisation drifted; don't trust it
        return None
    return sizes

sizes = phrase_sizes_from_script(script,len(words)) if script else None
groups=[]
if sizes:
    i=0
    for sz in sizes:                      # split long phrases, never merge across punctuation
        grp=words[i:i+sz]; i+=sz
        groups.extend(split_phrase(grp,maxw))
    src_note="script punctuation"
else:
    for k in range(0,len(words),maxw): groups.append(words[k:k+maxw])
    src_note="fixed width (no script given or token drift)"

out=[]
for j,grp in enumerate(groups):
    st=float(grp[0]["start"]); en=float(grp[-1]["end"])
    nxt=groups[j+1][0]["start"] if j+1<len(groups) else None
    if nxt is not None: en=min(float(nxt),en+0.30)
    if en<=st: en=st+0.25
    out.append({"text":" ".join(w["word"].strip() for w in grp).upper(),"start":st,"end":en})
json.dump(out,open(dst,"w"))
print(f"  {len(words)} words -> {len(out)} chunks (max {maxw}/chunk, breaks from {src_note})")
PY

if ffmpeg -hide_banner -filters 2>/dev/null | grep -qE ' ass '; then
  echo "burning via libass ..."
  python3 - "$WD/chunks.json" "$WD/cap.ass" "$W" "$H" <<'PY'
import json,sys
src,dst,W,H=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
ch=json.load(open(src))
def ts(t):
    cs=int(round(t*100)); h,cs=divmod(cs,360000); m,cs=divmod(cs,6000); s,cs=divmod(cs,100)
    return f"{h}:{m:02d}:{s:02d}.{cs:02d}"
fs=max(28,int(H*0.050)); mv=int(H*0.16); m=int(W*0.07)
L=[f"[Script Info]\nScriptType: v4.00+\nPlayResX: {W}\nPlayResY: {H}\nWrapStyle: 2\nScaledBorderAndShadow: yes\n\n[V4+ Styles]\nFormat: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding\nStyle: Cap,Arial,{fs},&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,{max(3,fs//10)},2,2,{m},{m},{mv},1\n\n[Events]\nFormat: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text"]
for c in ch: L.append(f"Dialogue: 0,{ts(c['start'])},{ts(c['end'])},Cap,,0,0,0,,{c['text']}")
open(dst,"w").write("\n".join(L)+"\n")
PY
  ffmpeg -y -loglevel error -i "$IN" -vf "ass=$WD/cap.ass" -c:a copy -c:v libx264 -pix_fmt yuv420p -crf 18 "$OUT"
else
  echo "no libass in this ffmpeg build; rendering captions with PIL ..."
  python3 - "$WD/chunks.json" "$WD" "$W" "$H" <<'PY'
import json,sys,os
from PIL import Image,ImageDraw,ImageFont
src,wd,W,H=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
ch=json.load(open(src))
FONTS=["/System/Library/Fonts/Supplemental/Arial Bold.ttf",
       "/System/Library/Fonts/Supplemental/Arial Black.ttf",
       "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]
fp=next((f for f in FONTS if os.path.exists(f)),None)
if not fp: sys.exit("no bold TTF found; add one to FONTS in gen_captions.sh")
maxw=int(W*0.88); probe=ImageDraw.Draw(Image.new("RGB",(8,8)))
# ONE size for the whole video. Keep it BIG and WRAP to two lines; only shrink if a single
# word still will not fit. Shrinking to fit the longest phrase makes captions unreadable.
def wrap(text,font):
    out=[]; line=""
    for w in text.split():
        t=(line+" "+w).strip()
        if probe.textlength(t,font=font)<=maxw or not line: line=t
        else: out.append(line); line=w
    if line: out.append(line)
    return out
fs=int(H*0.055)
while fs>26:
    f=ImageFont.truetype(fp,fs)
    if all(len(wrap(c["text"],f))<=2 and
           max(probe.textlength(l,font=f) for l in wrap(c["text"],f))<=maxw for c in ch):
        break
    fs-=1
font=ImageFont.truetype(fp,fs); stroke=max(3,fs//9)
lh=int(fs*1.15); baseline=int(H*0.80)
inputs=[]; fc=[]; cur="[0:v]"
for i,c in enumerate(ch):
    img=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(img)
    ls=wrap(c["text"],font); y=baseline-(len(ls)-1)*lh
    for li,ln in enumerate(ls):
        tw=d.textlength(ln,font=font)
        d.text(((W-tw)/2,y+li*lh),ln,font=font,fill=(255,255,255,255),
               stroke_width=stroke,stroke_fill=(0,0,0,255),anchor="lt")
    fn=os.path.join(wd,f"cap{i:03d}.png"); img.save(fn)
    inputs+=["-i",fn]
    fc.append(f"{cur}[{i+1}:v]overlay=0:0:enable='between(t,{c['start']:.3f},{c['end']:.3f})'[v{i}]")
    cur=f"[v{i}]"
open(os.path.join(wd,"inputs.txt"),"w").write("\n".join(inputs)+"\n")
open(os.path.join(wd,"fc.txt"),"w").write(";".join(fc))
open(os.path.join(wd,"last.txt"),"w").write(f"[v{len(ch)-1}]")
print(f"  {len(ch)} chunks rendered at a uniform {fs}px")
PY
  IN_ARGS=(); while IFS= read -r line || [ -n "$line" ]; do IN_ARGS+=("$line"); done < "$WD/inputs.txt"
  ffmpeg -y -loglevel error -i "$IN" "${IN_ARGS[@]}" -filter_complex "$(cat "$WD/fc.txt")" \
    -map "$(cat "$WD/last.txt")" -map 0:a -c:a copy -c:v libx264 -pix_fmt yuv420p -crf 18 "$OUT"
fi
echo "saved $OUT"
