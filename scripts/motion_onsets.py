#!/usr/bin/env python3
"""Find the frames where something actually MOVES, so SFX has somewhere to land.

Usage: motion_onsets.py <cut.mp4> [--sensitivity 1.45]

WHY THIS EXISTS: on continuous stop-motion (paper collage, clay, cut-out) there are no discrete
impacts. Scattering punctual hits across it reads as random noise, which is exactly the note the
supplement Vox cut got with 36 hand-placed cues. This measures frame-difference peaks and returns
only the moments a hit can sync to. On that 31.5s cut it found 7, all page transitions.

Lower --sensitivity to catch softer events; raise it to keep only hard cuts.
"""
import subprocess, sys, numpy as np

W, H, FPS = 96, 171, 24

def onsets(src, sens=1.45, min_gap=0.28):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", src, "-vf", f"scale={W}:{H},format=gray",
         "-f", "rawvideo", "-"], capture_output=True).stdout
    f = np.frombuffer(raw, dtype=np.uint8).reshape(-1, H, W).astype(np.float32)
    d = np.abs(np.diff(f, axis=0)).mean(axis=(1, 2))
    d = np.convolve(d, np.ones(3) / 3, mode="same")          # smooth compression noise
    floor = np.convolve(d, np.ones(25) / 25, mode="same")     # local baseline
    out = []
    for i in range(2, len(d) - 2):
        if d[i] == max(d[i - 2:i + 3]) and d[i] > floor[i] * sens and d[i] > d.mean() * 0.75:
            t = i / FPS
            if not out or t - out[-1][0] > min_gap:
                out.append((t, float(d[i])))
    return out, d

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sens = float(sys.argv[sys.argv.index("--sensitivity") + 1]) if "--sensitivity" in sys.argv else 1.45
    o, d = onsets(sys.argv[1], sens)
    print(f"# {len(d)+1} frames, mean motion {d.mean():.2f}, {len(o)} onsets")
    for t, v in o:
        print(f"{t:6.2f}  {v:6.2f}")
    if len(o) < 12:
        print("\n# Few onsets = continuous motion. Do NOT add a punctual SFX bed; try music alone first.")
