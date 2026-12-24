"""Effect pictures: flat cartoon shapes in white and grey on nothing, to be tinted. python3 effects.py OUT
fx_flame and fx_smoke are 4 x 4 frames that loop; the rest are single pictures. Grey is the deeper tone of whatever colour you tint them."""
import sys, os
from brush import *
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
def save(n, v, a): Image.fromarray((np.clip(np.dstack([v, v, v, a]), 0, 1) * 255 + 0.5).astype(np.uint8)).save(f"{OUT}/{n}.png")
def field(s): y, x = np.mgrid[0:s, 0:s].astype(np.float32); return (x + .5) / s * 2 - 1, (y + .5) / s * 2 - 1
def tones(d, cuts, soft=0.02):   # flat steps of brightness, crisp but not jagged: cuts are (edge, brightness)
    v = np.full_like(d, cuts[0][1])
    for e, b in cuts[1:]: v = v + (b - v) * smooth(e - soft, e + soft, d)
    return v, smooth(cuts[0][0] - soft, cuts[0][0] + soft, d)
def cells(f, s=256):   # 16 frames on one sheet, drawn at twice the size
    V = np.zeros((s * 4, s * 4), np.float32); A = V.copy()
    for k in range(16):
        v, a = f(k / 16, s * 2); r = lambda q: np.asarray(Image.fromarray((np.clip(q, 0, 1) * 255).astype(np.uint8)).resize((s, s), Image.LANCZOS), np.float32) / 255
        y, x = k // 4 * s, k % 4 * s; V[y:y + s, x:x + s] = r(v * a) / np.maximum(r(a), 0.02); A[y:y + s, x:x + s] = r(a)
    return V, A
rng = np.random.default_rng(11); tur = noise(rng, 512, 512, 120) + noise(rng, 512, 512, 60) * 0.35
def flame(t, s):
    x, y = field(s); up = (1 - y) / 2                       # 0 at the foot, 1 at the tip
    iy = ((y + 1) * 128 + t * 512).astype(int) % 512; ix = ((x + 1) * 128).astype(int) % 512
    n = tur[iy, ix]; xx = x + n * 0.13 * up ** 0.8
    wide = 0.62 * np.clip(1 - np.clip(up - 0.25, 0, 1) / 0.70, 0, 1) ** 0.75; d = (wide - np.abs(xx)) + n * 0.09 * up - 0.02
    foot = 0.62 - np.hypot(xx, (up - 0.36) * 1.9); d = np.where(up < 0.36, np.minimum(d, foot), d) - 2.2 * np.clip(up - 0.82, 0, 1); return tones(d, [(0.0, 0.42), (0.10, 0.72), (0.22, 1.0)], 0.012)
save("fx_flame", *cells(flame))
puffs = [(rng.uniform(-0.34, 0.34), rng.uniform(-0.28, 0.30), rng.uniform(0.24, 0.40)) for _ in range(9)]
def smoke(t, s):   # swells, then is eaten away from below
    x, y = field(s); x = x * 0.72; y = y * 0.72; g = 0.55 + 0.45 * np.sqrt(t); d = np.full_like(x, -9.0); l = np.zeros_like(x); ws = l + 1e-9
    for px, py, r in puffs:
        q = r * g; e = q - np.hypot(x - px * g * 1.25, y - py * g * 1.25 + 0.05 * t); d = np.maximum(d, e); k = np.exp(e / q * 7); ws = ws + k; l = l + k * (-(y - py * g * 1.25) - (x - px * g * 1.25) * 0.5) / q
    l = l / ws
    if t > 0.45:
        for px, py, r in puffs: d = np.minimum(d, np.hypot(x - px * 1.7 - 0.05, y - py * 1.7 - 0.12) - r * 1.35 * (t - 0.45) / 0.55)
    v = 0.60 + 0.22 * smooth(-0.15, -0.05, l) + 0.18 * smooth(0.45, 0.53, l); return v, smooth(-0.01, 0.012, d)
save("fx_smoke", *cells(smoke))
S = 512; x, y = field(S); r = np.hypot(x, y); a = np.arctan2(y, x)
def half(n, v, al): f = lambda q: np.asarray(Image.fromarray((np.clip(q, 0, 1) * 255).astype(np.uint8)).resize((256, 256), Image.LANCZOS), np.float32) / 255; save(n, f(v), f(al))
half("fx_glow", np.ones((S, S)), np.clip(1 - r, 0, 1) ** 2.2)
def star(n, deep, k=1.0): return deep + (1 - deep) * np.abs(np.cos(a * n / 2)) ** (9 * k)
half("fx_spark", *tones(star(4, 0.14, 1.4) * 0.96 - r, [(0, 0.7), (0.09, 1.0)]))
half("fx_hit", *tones(star(7, 0.42, 0.7) * (0.86 + 0.12 * np.cos(a * 3 + 1)) - r, [(0, 0.45), (0.11, 0.75), (0.24, 1.0)]))
half("fx_ring", *tones(0.11 * (0.75 + 0.25 * np.cos(a * 3 + 0.6)) - np.abs(r - 0.82), [(0, 0.6), (0.045, 1.0)]))
sw = (a + np.pi) / (2 * np.pi); arc = np.clip((sw - 0.12) / 0.70, 0, 1); half("fx_slash", *tones(np.where((sw > 0.12) & (sw < 0.82), 0.25 * np.sin(np.pi * arc ** 1.7) * arc ** 0.3, 0) - np.abs(r - 0.86 + 0.25 * np.sin(np.pi * arc ** 1.7) * arc ** 0.3 * 0.5) * 2 - 0.004, [(0, 0.55), (0.07, 1.0)]))
half("fx_petal", *tones(0.36 * np.sin(np.pi * np.clip((y + 0.9) / 1.8, 0, 1) ** 0.8) - np.abs(x) - 0.12 * np.clip(-y - 0.6, 0, 1) * (np.abs(x) < 0.12) - 0.015, [(0, 0.72), (0.13, 1.0)]))
half("fx_leaf", *tones(np.minimum(0.40 * np.sin(np.pi * np.clip((y + 0.95) / 1.9, 0, 1)) - np.abs(x), 1) - 0.015, [(0, 0.62), (0.05, 0.85)]))
half("fx_drop", *tones(np.where(y < 0.25, 0.55 * np.clip((y + 0.95) / 1.2, 0, 1) ** 1.25 - np.abs(x) - 0.015 * (y < -0.8), 0.55 - np.hypot(x, y - 0.25)), [(0, 0.55), (0.08, 0.82), (0.30, 1.0)]))
half("fx_bubble", 0.8 + 0.2 * smooth(0.82, 0.9, r), np.clip(smooth(0.30, 0.94, r) * 0.55 + (np.abs(r - 0.92) < 0.03) * 0.4 + (np.hypot(x + 0.38, y + 0.42) < 0.13) * 0.9, 0, 1) * (r < 0.95))
def cloud(seed):
    g = np.random.default_rng(seed); W, H = 1024, 512; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); d = np.full((H, W), -999, np.float32); l = np.zeros((H, W), np.float32); ws = l + 1e-9
    for i in range(15):
        u = g.uniform(-1, 1); q = (120 - 62 * abs(u)) * g.uniform(0.75, 1.1); cx, cy = 512 + u * 360, 330 - q * 0.62 - g.uniform(0, 40) * (1 - abs(u)); e = q - np.hypot(xx - cx, yy - cy); d = np.maximum(d, e); k = np.exp(np.clip(e / q, -3, 1) * 7); ws = ws + k; l = l + k * (cy - yy + (cx - xx) * 0.4) / q
    l = l / ws
    base = np.minimum(d, 352 + 9 * np.sin(xx / 53) - yy); v = 0.66 + 0.20 * smooth(-0.2, 0.0, l) + 0.14 * smooth(0.38, 0.50, l); v -= 0.10 * smooth(290, 360, yy)
    r_ = lambda q: np.asarray(Image.fromarray((np.clip(q, 0, 1) * 255).astype(np.uint8)).resize((512, 256), Image.LANCZOS), np.float32) / 255
    return r_(v), r_(smooth(-1.5, 2.5, base))
for k in range(3): save(f"fx_cloud_{k + 1}", *cloud(30 + k))
def bolt(d, s):
    g = np.random.default_rng(5); X = 128
    def run(x, y0, y1, w, top):
        pts = [(x, y0)]; yy = y0
        while yy < y1: yy += g.uniform(38, 80); x = np.clip(x + g.uniform(-44, 44), 40, 216); pts.append((x, min(yy, y1)))
        if top: pts[0] = pts[-1] = (X, pts[-1][1]); pts[0] = (X, y0)
        for p, q in zip(pts, pts[1:]): d.line([p[0] * s, p[1] * s, q[0] * s, q[1] * s], fill=255, width=int(w * s)); d.ellipse([(q[0] - w / 2) * s, (q[1] - w / 2) * s, (q[0] + w / 2) * s, (q[1] + w / 2) * s], fill=255)
        return pts
    m = run(X, 0, 1024, 20, True)
    for p in m[2:-3:3]: run(p[0], p[1], p[1] + 150, 8, False)
m = drawn(1024, 256, bolt); g = np.clip(blur(m, 14, "constant") * 1.6, 0, 1); save("fx_bolt", 0.55 + 0.45 * m, np.clip(m + g * 0.55, 0, 1))
