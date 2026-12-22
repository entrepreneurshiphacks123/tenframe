#!/usr/bin/env bash
# Render one clip on fal with MiniMax H3 (reference-to-video). SECOND RENDERER for tenframe.
#
# WHY THIS EXISTS (added 2026-09-02):
#   1. Seedance is a single point of failure. Its OUTPUT-side copyright classifier can reject a
#      finished 30s render after full compute (you pay, you get nothing) — hit on the supplement
#      stickman build. That gate is ByteDance's; H3 is MiniMax weights on fal's own stack, so it
#      is a different classifier entirely.
#   2. Price and resolution. H3 is $0.05/s at 480P, $0.06/s at 768P, $0.13/s at 2K, $0.16/s at 4K.
#      Seedance 2.5 is ~$0.47/s and caps at 720p. A 30s spot is ~$4.60 at 2K here vs ~$14 at 720p
#      there. Line art in particular wants the resolution.
#
# TRADE-OFFS vs render_seedance.sh:
#   - MAX 15s per render (Seedance does 30s single-pass). A 30s spot = two renders + assemble.sh.
#   - MAX 9 reference images (Seedance takes 30). First 5 free, each extra costs $0.08.
#   - Reference grammar is PLAIN "Image 1", "Image 2" — NOT Seedance's bracketed "[Image1]".
#     Prompts are NOT portable between the two renderers; convert the grammar.
#
# Usage: render_h3.sh <prompt.txt> <out.mp4> <duration 5-15> <aspect> <ref ...>
#   aspect: 9:16 | 16:9 | 4:3 | 3:4 | 1:1 | 21:9 | adaptive
#   refs:   images (.png .jpg .jpeg .webp) -> reference_image_urls  (max 9)
#           video  (.mp4 .mov .webm)       -> reference_video_urls  (max 3, 2-15s each)
#           audio  (.mp3 .wav .m4a)        -> reference_audio_urls  (max 3, 2-15s each)
#           12 files total maximum; audio must be paired with an image or video.
# Env: TENFRAME_RES=480P|768P|2K|4K   (default 2K)
#      TENFRAME_EXPAND=fast|balanced|quality (default fast — our prompts are already explicit and
#        long; heavier expansion rewrites them and dilutes the locks)
#      TENFRAME_SEED=<int> to pin a seed
# Requires FAL_API_KEY.
set -euo pipefail
[ $# -lt 5 ] && { echo "usage: render_h3.sh <prompt.txt> <out.mp4> <duration 5-15> <aspect> <ref ...>"; exit 1; }
: "${FAL_API_KEY:?export FAL_API_KEY first}"
PROMPT="$1"; OUT="$2"; DUR="$3"; AR="$4"; shift 4
RES="${TENFRAME_RES:-2K}"; EXP="${TENFRAME_EXPAND:-fast}"
MODEL="minimax/h3/reference-to-video"
BODY="$(mktemp).json"; SUB="$(mktemp).json"

python3 - "$PROMPT" "$BODY" "$RES" "$DUR" "$AR" "$EXP" "$@" <<'PY'
import json,base64,sys,os
prompt=open(sys.argv[1]).read()
body,res,dur,ar,exp = sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5],sys.argv[6]
paths=sys.argv[7:]
MIME={".png":"image/png",".jpg":"image/jpeg",".jpeg":"image/jpeg",".webp":"image/webp",
      ".mp4":"video/mp4",".mov":"video/quicktime",".webm":"video/webm",
      ".mp3":"audio/mpeg",".wav":"audio/wav",".m4a":"audio/mp4"}
IMG={".png",".jpg",".jpeg",".webp"}; VID={".mp4",".mov",".webm"}; AUD={".mp3",".wav",".m4a"}
imgs=[];vids=[];auds=[]
for p in paths:
    e=os.path.splitext(p)[1].lower()
    uri=f"data:{MIME.get(e,'application/octet-stream')};base64,"+base64.b64encode(open(p,'rb').read()).decode()
    (imgs if e in IMG else vids if e in VID else auds if e in AUD else imgs).append(uri)
assert len(imgs)<=9, f"H3 takes max 9 reference images, got {len(imgs)}"
assert len(vids)<=3 and len(auds)<=3, "H3 takes max 3 video and 3 audio references"
assert len(imgs)+len(vids)+len(auds)<=12, "H3 takes max 12 reference files total"
payload={"prompt":prompt,"duration":int(dur),"resolution":res,"aspect_ratio":ar,
         "prompt_expansion_mode":exp}
if imgs: payload["reference_image_urls"]=imgs
if vids: payload["reference_video_urls"]=vids
if auds: payload["reference_audio_urls"]=auds
s=os.environ.get("TENFRAME_SEED","").strip()
if s: payload["seed"]=int(s)
open(body,"w").write(json.dumps(payload))
n_extra=max(0,len(imgs)-5)
per={"480P":0.05,"768P":0.06,"2K":0.13,"4K":0.16}.get(res,0.13)
print(f"  {len(imgs)} image refs ({n_extra} billable), {res}, {dur}s, {ar}, expand={exp}")
print(f"  est cost: ${int(dur)*per:.2f} video + ${n_extra*0.08:.2f} refs = ${int(dur)*per + n_extra*0.08:.2f}")
PY

echo "submitting ($MODEL)..."
curl -s -X POST "https://queue.fal.run/$MODEL" -H "Authorization: Key $FAL_API_KEY" \
  -H "Content-Type: application/json" --data-binary @"$BODY" > "$SUB"
SU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("status_url",""))' "$SUB")"
RU="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("response_url",""))' "$SUB")"
[ -z "$SU" ] && { echo "submit failed:"; cat "$SUB"; exit 1; }
while true; do
  S="$(curl -s "$SU" -H "Authorization: Key $FAL_API_KEY" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("status",""))')"
  echo "  $S"
  [ "$S" = COMPLETED ] && break
  case "$S" in ""|FAILED|ERROR) echo "job failed"; curl -s "$SU" -H "Authorization: Key $FAL_API_KEY"; exit 1;; esac
  sleep 5
done
RESP="$(curl -s "$RU" -H "Authorization: Key $FAL_API_KEY")"
URL="$(printf '%s' "$RESP" | python3 -c 'import json,sys
try:
  d=json.load(sys.stdin); v=d.get("video") or {}
  print(v.get("url","") if isinstance(v,dict) else "")
except Exception: print("")')"
[ -z "$URL" ] && { echo "no video url — raw response:"; printf '%s' "$RESP" | head -c 800; exit 1; }
curl -s -L "$URL" -o "$OUT"
echo "saved $OUT ($(wc -c < "$OUT") bytes)"
