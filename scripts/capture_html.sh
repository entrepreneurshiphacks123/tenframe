#!/usr/bin/env bash
# Render an HTML animation to MP4, frame-perfect, via headless Chrome + CDP. No AI spend.
# Usage: capture_html.sh <animatic.html> <out.mp4> [WxH] [fps]
#   default 1080x1920 (9:16) at 30fps. Use 1920x1080 for 16:9.
#
# THE HTML CONTRACT (your page must satisfy these or capture is not deterministic):
#   1. Expose `window.seek(tMs)` that renders the frame at that time as a PURE function of t.
#   2. Expose `window.LOOP` = total duration in ms.
#   3. No Math.random() per frame. Seed from t (an LCG works) so frame N is always identical.
#   4. seek() must also scrub CSS animations, which run on their own clock:
#        document.getAnimations().forEach(a => { a.pause(); a.currentTime = t; });
#
# WHY THIS EXISTS: AI video models cannot render legible text, UI, logos or counters. They
# warp letters into squiggles. Anything typographic is built natively and captured here.
# Never run finished graphics back through a video model to "enhance" them; it destroys the
# sharpness that makes them read as premium.
set -euo pipefail
[ $# -lt 2 ] && { echo "usage: capture_html.sh <animatic.html> <out.mp4> [WxH] [fps]"; exit 1; }
HTML="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; OUT="$2"
DIMS="${3:-1080x1920}"; FPS="${4:-30}"
W="${DIMS%x*}"; H="${DIMS#*x}"
# libx264 rejects odd dimensions
[ $((W % 2)) -eq 0 ] && [ $((H % 2)) -eq 0 ] || { echo "dims must be even, got ${W}x${H}"; exit 1; }
PORT="${CDP_PORT:-9333}"
FRAMES="$(mktemp -d)"; PROFILE="$(mktemp -d)"
CHROME="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[ -x "$CHROME" ] || { echo "Chrome not found at: $CHROME (set CHROME_BIN)"; exit 1; }
cleanup(){
  if [ -n "${CHROME_PID:-}" ]; then kill "$CHROME_PID" 2>/dev/null || true; wait "$CHROME_PID" 2>/dev/null || true; fi
  rm -rf "$FRAMES" "$PROFILE" 2>/dev/null || true   # Chrome may still hold the profile dir
}
trap cleanup EXIT

"$CHROME" --headless=new --remote-debugging-port="$PORT" --user-data-dir="$PROFILE" \
  --hide-scrollbars --force-device-scale-factor=1 "file://$HTML?capture" >/dev/null 2>&1 &
CHROME_PID=$!

FRAMES="$FRAMES" W="$W" H="$H" FPS="$FPS" PORT="$PORT" node -e '
const fs=require("fs");
const {FRAMES,W,H,FPS,PORT}=process.env;
const w=+W,h=+H,fps=+FPS;
(async()=>{
  let list;
  for(let k=0;k<40;k++){ try{ list=await (await fetch(`http://127.0.0.1:${PORT}/json`)).json(); break; }
    catch(e){ await new Promise(r=>setTimeout(r,300)); } }
  if(!list) throw new Error("CDP endpoint never came up");
  const tgt=list.find(t=>t.type==="page");
  if(!tgt) throw new Error("no page target");
  const ws=new WebSocket(tgt.webSocketDebuggerUrl);
  let id=0; const waiters=new Map();
  ws.addEventListener("message",ev=>{const m=JSON.parse(ev.data); if(m.id&&waiters.has(m.id)){waiters.get(m.id)(m); waiters.delete(m.id);}});
  const send=(method,params)=>new Promise(res=>{const i=++id; waiters.set(i,res); ws.send(JSON.stringify({id:i,method,params:params||{}}));});
  await new Promise(r=>ws.addEventListener("open",r));
  await send("Page.enable"); await send("Runtime.enable");
  // headless window size != layout viewport; force exact dims or frames come back short
  await send("Emulation.setDeviceMetricsOverride",{width:w,height:h,deviceScaleFactor:1,mobile:false});
  await send("Runtime.evaluate",{expression:`window.dispatchEvent(new Event("resize"))`});
  await new Promise(r=>setTimeout(r,900));   // fonts, logo, reflow
  const probe=await send("Runtime.evaluate",{expression:"typeof window.seek+\",\"+(window.LOOP||0)",returnByValue:true});
  const [kind,loopStr]=String(probe.result.result.value).split(",");
  if(kind!=="function") throw new Error("page does not expose window.seek(tMs); see the HTML contract in capture_html.sh");
  const LOOP=+loopStr; if(!LOOP) throw new Error("page does not expose window.LOOP (ms)");
  const N=Math.round(LOOP/1000*fps);
  for(let i=0;i<N;i++){
    await send("Runtime.evaluate",{expression:`window.seek(${i*1000/fps})`});
    const shot=await send("Page.captureScreenshot",{format:"png"});
    if(!shot.result||!shot.result.data) throw new Error("no screenshot @ frame "+i);
    fs.writeFileSync(`${FRAMES}/f${String(i).padStart(5,"0")}.png`,Buffer.from(shot.result.data,"base64"));
    if(i%60===0) console.log("  frame",i,"/",N);
  }
  ws.close(); console.log(`  captured ${N} frames @ ${fps}fps (LOOP=${LOOP}ms)`);
})().catch(e=>{console.error("ERR",e.message);process.exit(1);});
'
ffmpeg -y -loglevel error -framerate "$FPS" -i "$FRAMES/f%05d.png" \
  -c:v libx264 -pix_fmt yuv420p -crf 17 -movflags +faststart "$OUT"
echo "saved $OUT ($(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT")s, ${W}x${H})"
