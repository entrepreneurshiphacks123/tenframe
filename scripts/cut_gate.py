"""Cut gate: checks a finished film for the picture mistakes viewers notice. Needs numpy and opencv-python. Exit 1 if anything is flagged.
usage: python3 scripts/cut_gate.py film.mp4 [--json out.json]
SHORT   a shot under 1.2 s
RESIZE  the next shot is the same picture at another size
BOUNCE  picture A, a short insert, back to A
REPEAT  a picture that already ran earlier in the film
READ    a text or number card up for under 3 s, paper under 3.5 s
Built for films made of separate shots. A one-take shot with fast camera moves gets false flags, because a fast move looks like a cut.
Look at every flag. If one is on purpose, list its span in <film>.allow.json as [[t0, t1, "why"], ...]."""
import sys, os, json, subprocess, numpy as np, cv2
cv2.setNumThreads(2); W, H, FPS = 384, 216, 10
def frames(p):
    q = subprocess.Popen(['ffmpeg', '-v', 'error', '-threads', '3', '-i', p, '-an', '-vf', f'fps={FPS},scale={W}:{H}', '-f', 'rawvideo', '-pix_fmt', 'gray', '-'], stdout=subprocess.PIPE); n = W * H
    while True:
        b = q.stdout.read(n)
        if len(b) < n: break
        yield np.frombuffer(b, np.uint8).reshape(H, W)
def main(p):
    F = np.stack(list(frames(p))); N = len(F); small = np.stack([cv2.resize(f, (64, 36), interpolation=cv2.INTER_AREA) for f in F]).astype(np.float32)
    def corr(a, b):
        a = a - a.mean(); b = b - b.mean(); d = np.sqrt((a * a).sum() * (b * b).sum()); return 1.0 if d < 400 else float((a * b).sum() / d)
    cut = [0]
    for i in range(1, N):
        a, b = small[i - 1], small[i]; d = np.abs(a - b).mean()
        if d > 2.2 and corr(a, b) < .72 and i - cut[-1] >= 2: cut.append(i)
    cut.append(N); S = [(a, b) for a, b in zip(cut, cut[1:])]
    clahe = cv2.createCLAHE(4.0, (8, 6)); sift = cv2.SIFT_create(500, contrastThreshold=.02); bf = cv2.BFMatcher()
    def key(f): return sift.detectAndCompute(clahe.apply(f), None)
    rep = [min(b - 1, a + max(1, int((b - a) * .7))) for a, b in S]; K = [key(F[r]) for r in rep]; E = [key(F[max(a, b - 2)]) for a, b in S]; B = [key(F[min(b - 1, a + 2)]) for a, b in S]
    def same(k1, k2, need=16):
        (p1, d1), (p2, d2) = k1, k2
        if d1 is None or d2 is None or len(p1) < need or len(p2) < need: return None
        g = [m[0] for m in bf.knnMatch(d1, d2, k=2) if len(m) == 2 and m[0].distance < .72 * m[1].distance]
        if len(g) < need: return None
        M, inl = cv2.estimateAffinePartial2D(np.float32([p1[m.queryIdx].pt for m in g]), np.float32([p2[m.trainIdx].pt for m in g]), ransacReprojThreshold=3)
        if M is None or inl.sum() < need or inl.mean() < .5: return None
        q = np.float32([p2[m.trainIdx].pt for m in g])[inl.ravel() > 0]; lo, hi = np.percentile(q, 5, axis=0), np.percentile(q, 95, axis=0)
        if (hi[0] - lo[0]) * (hi[1] - lo[1]) < .2 * W * H: return None   # one shared object or label in two pictures is not the same picture
        r = float(np.hypot(M[0, 0], M[1, 0])); return r if .25 < r < 4 else None   # a scale outside this is a bad match
    def card(i):  # type on a flat ground, or cream paper on dark
        a = F[rep[i]][28:188]; edge = cv2.Canny(a, 60, 160).mean() / 255; paper = (a > 190).mean()
        m = cv2.dilate(((a < 120) if paper > .06 else (a > 70)).astype(np.uint8), np.ones((9, 9))) == 0
        res = np.abs(a.astype(np.float32) - cv2.GaussianBlur(a.astype(np.float32), (0, 0), 4))[m].mean() if m.mean() > .1 else 9
        if .06 < paper < .6 and (np.abs(a.astype(int) - int(np.median(a))) < 22).mean() > .4: return 'paper'
        return 'type' if res < 2 and edge > .002 else ''
    out = []; T = lambda k: round(k / FPS, 1)
    for i, (a, b) in enumerate(S):
        L = (b - a) / FPS; blank = F[rep[i]].std() < 4
        if L < 1.2 and i + 1 < len(S) and not blank: out.append((T(a), 'SHORT', f'{L:.1f} s on screen'))
        c = card(i)
        if c and 1.2 <= L < (3.5 if c == 'paper' else 3.0) and i + 1 < len(S): out.append((T(a), 'READ', f'{c} card up {L:.1f} s'))
        if i:
            r = same(E[i - 1], B[i])
            if r and not .94 < r < 1.06: out.append((T(a), 'RESIZE', f'same picture, x{r:.2f}'))
        if i > 1 and (S[i - 1][1] - S[i - 1][0]) / FPS < 4 and same(E[i - 2], B[i]): out.append((T(S[i - 1][0]), 'BOUNCE', 'cuts away and back to the same picture'))
        for j in range(i - 2):
            if (a - S[j][1]) / FPS > 4 and not card(i) and not blank and same(K[j], K[i], 24): out.append((T(a), 'REPEAT', f'first seen at {int(T(S[j][0])//60)}:{T(S[j][0])%60:04.1f}')); break
    q = os.path.splitext(p)[0] + '.allow.json'; al = json.load(open(q)) if os.path.exists(q) else []
    return [o for o in sorted(out) if not any(x[0] <= o[0] <= x[1] for x in al)], len(S), N / FPS
if __name__ == '__main__':
    p = sys.argv[1]; o, n, d = main(p); cnt = {}
    for t, k, w in o: cnt[k] = cnt.get(k, 0) + 1
    print(os.path.basename(p), f'{d:.0f}s', n, 'shots', 'FAIL' if o else 'PASS', cnt)
    if '--json' in sys.argv: json.dump(o, open(sys.argv[sys.argv.index('--json') + 1], 'w'))
    else: [print(f'  {int(t//60)}:{t%60:04.1f} {k:7} {w}') for t, k, w in o]
    sys.exit(1 if o else 0)
