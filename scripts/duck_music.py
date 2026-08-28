#!/usr/bin/env python3
"""Duck a music bed under a voiceover. Usage: duck_music.py <vo.wav> <music.wav> <out.wav> [secs]

WHY NOT ffmpeg: `sidechaincompress` hung on this material (2026-08-28, TinyShield Vox). An
envelope follower here is deterministic, fast, and lets you set attack/release independently so
the bed dips before a line and recovers into the gaps instead of pumping on every syllable.

Defaults: -20dB under voice, -10dB in the gaps, 80ms attack, 450ms release, 1.2s tail fade.
After running, confirm the gaps are not silent (measure RMS in them) - a bed you cannot hear
between lines is a bed you did not need.
"""
import wave, sys, numpy as np

SR = 48000
UNDER, OPEN = 0.10, 0.32          # linear gain while speaking / in the gaps
ATK_S, REL_S = 0.08, 0.45

def rd(p):
    w = wave.open(p)
    x = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32) / 32768.0
    return x.reshape(-1, 2) if w.getnchannels() == 2 else np.stack([x, x], 1)

def fit(x, n):
    return x[:n] if len(x) >= n else np.pad(x, ((0, n - len(x)), (0, 0)))

def main(vo_p, mu_p, out_p, secs):
    n = int(secs * SR)
    vo, music = fit(rd(vo_p), n), fit(rd(mu_p), n)
    e = np.abs(vo).max(axis=1)
    w = int(0.03 * SR)
    e = np.convolve(e, np.ones(w) / w, mode="same")
    target = np.where(e > 0.02, UNDER, OPEN)
    atk, rel = 1 - np.exp(-1 / (ATK_S * SR)), 1 - np.exp(-1 / (REL_S * SR))
    g = np.empty_like(target); cur = target[0]
    for i, t in enumerate(target):
        cur += (t - cur) * (atk if t < cur else rel)
        g[i] = cur
    fade = int(1.2 * SR)
    g[-fade:] *= np.linspace(1, 0, fade)
    music *= g[:, None]
    music[:int(0.4 * SR)] *= np.linspace(0, 1, int(0.4 * SR))[:, None]
    w_ = wave.open(out_p, "w"); w_.setnchannels(2); w_.setsampwidth(2); w_.setframerate(SR)
    w_.writeframes((np.clip(music, -1, 1) * 32767).astype(np.int16).tobytes()); w_.close()
    print(f"saved {out_p}  {len(music)/SR:.2f}s  speech {(e>0.02).mean()*100:.0f}% of runtime")

if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]) if len(sys.argv) > 4 else 30.0)
