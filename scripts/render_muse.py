"""Image to video on fal with Muse Video 2. Best for one physical action (slides, drops, pours, shuts). 720p, billed per second on fal.
usage: python3 scripts/render_muse.py jobs.json OUT_DIR
jobs.json = {"<id>": {"image": "path.png", "prompt": "...", "duration": 5, "aspect_ratio": "9:16"}}. Skips files that already exist.
New in this release and not yet test-run in this form: try one 5 second clip before a batch.
Needs FAL_API_KEY. Its audio is usually not worth keeping."""
import base64, json, os, ssl, sys, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
CTX = ssl.create_default_context(cafile="/etc/ssl/cert.pem" if os.path.exists("/etc/ssl/cert.pem") else None)
MODEL = "meta/muse-video-2/image-to-video"
KEY = os.environ.get("FAL_API_KEY") or sys.exit("export FAL_API_KEY first")
H = {"Authorization": f"Key {KEY}", "Content-Type": "application/json"}
def call(url, data=None):
    r = urllib.request.Request(url, data=json.dumps(data).encode() if data else None, headers=H)
    return json.load(urllib.request.urlopen(r, context=CTX, timeout=120))
def run(item):
    jid, j = item; dst = os.path.join(OUT, jid + ".mp4")
    if os.path.exists(dst): return f"{jid} exists"
    uri = "data:image/png;base64," + base64.b64encode(open(j["image"], "rb").read()).decode()
    q = call(f"https://queue.fal.run/{MODEL}", {"prompt": j["prompt"], "image_url": uri, "duration": int(j.get("duration", 5)),
             "resolution": "720p", "aspect_ratio": j.get("aspect_ratio", "9:16")})
    t0 = time.time()
    while True:
        s = call(q["status_url"])
        if s["status"] == "COMPLETED": break
        if time.time() - t0 > 900: return f"{jid} TIMEOUT"
        time.sleep(8)
    res = call(q["response_url"])
    if "video" not in res: return f"{jid} FAILED {json.dumps(res)[:300]}"
    open(dst, "wb").write(urllib.request.urlopen(res["video"]["url"], context=CTX).read())
    return f"{jid} ok {int(time.time()-t0)}s"
OUT = sys.argv[2]; os.makedirs(OUT, exist_ok=True)
with ThreadPoolExecutor(3) as ex:
    for m in ex.map(run, json.load(open(sys.argv[1])).items()): print(m, flush=True)
