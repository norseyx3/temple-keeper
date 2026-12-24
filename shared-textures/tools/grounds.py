"""Ground for games seen from above: larger shapes, fewer marks. python3 grounds.py OUT [names]
ground_* covers 8 x 8 metres and repeats. emblem_* is one round picture with a see-through edge, for the middle of an arena."""
import sys, os, zlib
import bands
from brush import *
from surfaces import MARBLE, SAND, DARK, VIOLET, EARTH, ROCK, GOLD, LEAF, N, blades
ALL = {}
def ground(f): ALL[f.__name__] = f; return f
PALE = hexes("2f3a52", "56647c", "8390a0", "aeb0ac", "d2c8b4", "f2e6cc")
CLAY = hexes("20202e", "3b3642", "595156", "776a63", "9c8b76", "d0bf9c")
DUSK = hexes("232842", "3d4662", "5c6880", "7f8b98", "a5adac", "ccccbd")
GRAVEL = hexes("33384a", "5d5f68", "88837f", "aca294", "cbbfa8", "eadfc4")
TEAL = hexes("12303a", "1f505a", "36757a", "5b9a98", "92c0b6", "cfe6da")
WINE = hexes("241426", "44203a", "6b3148", "934c56", "b87a70", "e0b49c")
INK = hexes("171a2c", "2a3048", "434b64", "667083", "959ca6", "c8c8c4")
BONE = hexes("4a4250", "7a6c70", "a69688", "c8b89e", "e2d4b8", "f8efd8")

def slabs8(*r): return [tuple(v * 128 for v in x) for x in r]
@ground
def ground_marble(rng):
    r = slabs8((0, 0, 3, 3), (3, 0, 2, 2), (5, 0, 3, 2), (3, 2, 3, 3), (6, 2, 2, 3), (0, 3, 3, 2), (0, 5, 2, 3), (2, 5, 3, 3), (5, 5, 3, 3))
    return stone(rng, slabs(rng, N, N, r, 16, 3), PALE, gap=3, bevel=9, deep=6, vary=0.075, facet=150, cut=0.5, base=0.55, ncrack=2, calm=60, wash=0.03)
@ground
def ground_temple(rng):
    r = slabs8((0, 0, 2, 2), (2, 0, 4, 2), (6, 0, 2, 4), (0, 2, 2, 4), (2, 2, 2, 2), (4, 2, 2, 2), (2, 4, 4, 2), (6, 4, 2, 2), (0, 6, 4, 2), (4, 6, 2, 2), (6, 6, 2, 2))
    lay = slabs(rng, N, N, r, 14, 3); s = stone(rng, lay, CLAY, gap=3, bevel=10, deep=7, vary=0.08, facet=120, cut=0.7, base=0.50, ncrack=3, calm=60)
    def glyph(d, k):   # one square slab in five carries a carved spiral
        for x, y in ((3, 3), (5, 7)):
            p = lambda a, b: ((x * 128 + a * 128 / 7) * k, (y * 128 + b * 128 / 7) * k)
            q = [p(-4.6, 4.4), p(4.4, 4.4), p(4.4, -4.4), p(-4.4, -4.4), p(-4.4, 1.8), p(1.8, 1.8), p(1.8, -1.6), p(-1.4, -1.6)]
            d.line(q, fill=255, width=int(20 * k), joint="curve")
    return carve(rng, s, drawn(N, N, glyph), CLAY, 4, 5, 0.40, rough=0.9, sink=True)
@ground
def ground_meadow(rng):   # soft tufts in broad drifts, blue-grey so it never looks like the player's green
    s = blades(rng, hexes("2b2b3e", "464759", "656776", "84878b", "a5a69f", "cbc9ba"), 2600, 74, 0.46); drift = smooth(-0.5, 0.9, noise(rng, N, N, 300))
    s.col = mix(s.col * np.array([0.86, 0.87, 0.94], np.float32), s.col * np.array([1.04, 1.03, 0.97], np.float32), drift)
    im = Image.new("L", (N * 2, N * 2)); d = ImageDraw.Draw(im); eye = Image.new("L", (N * 2, N * 2)); de = ImageDraw.Draw(eye)
    for _ in range(34):   # asphodels seen from above: six pale petals
        x, y = rng.uniform(0, 2 * N, 2)
        if drift[int(y / 2) % N, int(x / 2) % N] < 0.45: continue
        a0 = rng.uniform(0, 6.28); r = rng.uniform(17, 27)
        for ox in (-2 * N, 0, 2 * N):
            for oy in (-2 * N, 0, 2 * N):
                for k in range(6):
                    a = a0 + k * np.pi / 3; px, py = x + ox, y + oy; q = [(px, py), (px + np.cos(a - 0.36) * r * 0.62, py + np.sin(a - 0.36) * r * 0.62), (px + np.cos(a) * r, py + np.sin(a) * r), (px + np.cos(a + 0.36) * r * 0.62, py + np.sin(a + 0.36) * r * 0.62)]
                    d.polygon(q, fill=255)
                de.ellipse([x + ox - r * 0.2, y + oy - r * 0.2, x + ox + r * 0.2, y + oy + r * 0.2], fill=255)
    f = lambda i: np.asarray(i.resize((N, N), Image.LANCZOS), np.float32) / 255
    m, e = f(im), f(eye); sh = np.roll(blur(m, 3), (4, 2), (0, 1)); s.col = s.col * (1 - 0.4 * sh * (1 - m))[..., None]
    s.col = mix(s.col, ramp(hexes("6c6a94", "a9a5c4", "dcd6e4"), 0.55 + blur(m, 5) * 0.4), m * 0.9); s.col = mix(s.col, np.array([0.80, 0.66, 0.40], np.float32), e); return s
@ground
def ground_path(rng):   # trodden earth with a few flat stones
    lay = pebbles(rng, N, N, 6, 6, 0.42, 12); on = lay.each(rng, 0, 1) > 0.66; up = smooth(12, 26, lay.d) * on
    height = noise(rng, N, N, 220) * 4 + noise(rng, N, N, 60, (1.6, 0.6)) * 1.0; h2 = height + up * 9; lit = light(h2, 0.5)
    c = ramp(CLAY, 0.50 + light(height, 0.5) * 0.5 + noise(rng, N, N, 150) * 0.03 - np.clip(blur(up, 9) - up, 0, 1) * 0.3); return Sheet(mix(c, ramp(ROCK, 0.60 + lit * 0.5 + lay.each(rng) * 0.05), up), h2, relief=0.35)
@ground
def ground_gravel(rng):   # raked like a garden, in long slow curves round a few stones
    x, y = grid(N, N); f = y + 34 * np.sin(x / N * 2 * np.pi) + 16 * np.sin(x / N * 4 * np.pi + 1.1)
    for cx, cy, r in ((300, 300, 128), (780, 760, 96)):
        d = np.hypot(wrapd(x - cx, N), wrapd(y - cy, N)); k = 1 - smooth(r, r * 1.25, d); f = f * (1 - k) + d * k
    w = np.sin(f / (N / 26) * 2 * np.pi); height = w * 1.5 + noise(rng, N, N, 260) * 3; v = 0.56 + light(blur(height, 1.5), 0.55) * 0.42 + w * 0.012 + noise(rng, N, N, 200) * 0.03
    s = Sheet(ramp(GRAVEL, v), height, relief=0.35); ids = np.zeros((N, N), np.float32)
    for cx, cy, r in ((292, 306, 54), (352, 268, 28), (780, 760, 40)):
        a = np.arctan2(wrapd(y - cy, N), wrapd(x - cx, N)); d = r * (1 + 0.10 * np.sin(a * 3 + cx) + 0.05 * np.sin(a * 5)) - np.hypot(wrapd(x - cx, N), wrapd(y - cy, N)); ids = np.maximum(ids, smooth(0, 2, d)); height = np.maximum(height, np.sqrt(np.clip(d, 0, None) * r) * 0.5)
    s.col = s.col * (1 - 0.45 * np.clip(blur(np.roll(ids, (7, 4), (0, 1)), 6) - ids, 0, 1))[..., None]; s.col = mix(s.col, ramp(INK, 0.60 + light(blur(height, 2), 0.3) * 0.5), ids); s.height = height; return s

# ---- emblems: rings and rays, drawn once each
def ringed(mask, r0, r1, turns, size=N):
    """Bends a band round a circle between two radii (0 to 1)."""
    x, y = grid(size, size); x = (x - size / 2 + 0.5) / (size / 2); y = (y - size / 2 + 0.5) / (size / 2); r = np.hypot(x, y); a = np.arctan2(x, -y) / (2 * np.pi) % 1
    h, w = mask.shape; u = a * turns * w; v = (r1 - r) / (r1 - r0) * (h - 1); return nd.map_coordinates(mask, [np.clip(v, 0, h - 1), u % (w - 1)], order=1) * (r >= r0) * (r <= r1)
def disc_(r0, r1, soft=0.004):
    x, y = grid(N, N); r = np.hypot(x - N / 2 + 0.5, y - N / 2 + 0.5) / (N / 2); return np.clip((r - r0) / soft, 0, 1) * np.clip((r1 - r) / soft, 0, 1)
def petals(n, r0, r1, wide, turn=0.0, point=1.0):
    def f(d, s):
        for k in range(n):
            a = (k + turn) * 2 * np.pi / n - np.pi / 2; t = np.linspace(0, 1, 24); w = np.sin(np.pi * t ** point) * wide; l = r0 + (r1 - r0) * t
            q = [(l[i], w[i]) for i in range(24)] + [(l[i], -w[i]) for i in range(23, -1, -1)]; d.polygon([((0.5 + (u * np.cos(a) - v * np.sin(a)) / 2) * N * s, (0.5 + (u * np.sin(a) + v * np.cos(a)) / 2) * N * s) for u, v in q], fill=255)
    return drawn(N, N, f)
def steps(n, r0, r1, wide):   # stepped rays
    def f(d, s):
        for k in range(n):
            a = k * 2 * np.pi / n - np.pi / 2; q = []
            for i in range(4): w = wide * (1 - i / 4); q += [(r0 + (r1 - r0) * i / 4, w), (r0 + (r1 - r0) * (i + 1) / 4, w)]
            q += [(u, -v) for u, v in reversed(q)]; d.polygon([((0.5 + (u * np.cos(a) - v * np.sin(a)) / 2) * N * s, (0.5 + (u * np.sin(a) + v * np.cos(a)) / 2) * N * s) for u, v in q], fill=255)
    return drawn(N, N, f)
def emblem(rng, floor_, layers):
    s = Sheet(ramp(floor_, 0.52 + planes(rng, N, N, 120) * 0.012 + noise(rng, N, N, 200) * 0.03), np.zeros((N, N), np.float32), relief=0.4)
    for m, cols, base in layers: carve(rng, s, np.clip(m, 0, 1), cols, 4, 5, base, rough=0.75)
    dust = smooth(0.5, 1.8, noise(rng, N, N, 130)) * 0.35; s.col = mix(s.col, ramp(floor_, np.full((N, N), 0.62, np.float32)), dust); s.alpha = disc_(-1, 0.985); return s
def bent(name, r0, r1, turns): return ringed(drawn(256, 1024, bands.ALL[name])[34:222], r0, r1, turns)
@ground
def emblem_olympus(rng): return emblem(rng, PALE, [(disc_(0.93, 0.985), PALE, 0.66), (disc_(0.70, 0.93), INK, 0.52), (bent("band_greek", 0.72, 0.91, 5), PALE, 0.72), (disc_(0.66, 0.70), GOLD, 0.50), (petals(16, 0.20, 0.62, 0.055, 0.5), TEAL, 0.44), (petals(8, 0.14, 0.64, 0.10), PALE, 0.74), (petals(8, 0.16, 0.44, 0.045), GOLD, 0.50), (disc_(-1, 0.17), INK, 0.50), (disc_(-1, 0.13), GOLD, 0.55)])
@ground
def emblem_xibalba(rng): return emblem(rng, CLAY, [(disc_(0.93, 0.985), BONE, 0.45), (disc_(0.70, 0.93), INK, 0.36), (bent("band_maya", 0.715, 0.915, 5), BONE, 0.52), (disc_(0.66, 0.70), WINE, 0.55), (steps(16, 0.30, 0.64, 0.05), WINE, 0.48), (steps(8, 0.22, 0.64, 0.12), BONE, 0.50), (steps(8, 0.22, 0.50, 0.06), TEAL, 0.48), (disc_(-1, 0.25), INK, 0.36), (petals(4, 0.0, 0.22, 0.06, 0.5), BONE, 0.55), (disc_(-1, 0.07), WINE, 0.6)])
@ground
def emblem_asphodel(rng): return emblem(rng, DUSK, [(disc_(0.93, 0.985), DUSK, 0.70), (disc_(0.72, 0.93), VIOLET, 0.40), (bent("band_wave", 0.74, 0.92, 5), DUSK, 0.74), (disc_(0.68, 0.72), DUSK, 0.72), (petals(12, 0.10, 0.66, 0.075, 0.5, 1.4), VIOLET, 0.52), (petals(6, 0.05, 0.66, 0.15, 0, 1.3), BONE, 0.62), (petals(6, 0.08, 0.52, 0.03), VIOLET, 0.55), (disc_(-1, 0.12), GOLD, 0.48)])
@ground
def emblem_kunlun(rng): return emblem(rng, GRAVEL, [(disc_(0.93, 0.985), GRAVEL, 0.74), (disc_(0.68, 0.93), TEAL, 0.32), (bent("band_cloud", 0.70, 0.915, 4), GRAVEL, 0.76), (disc_(0.64, 0.68), GOLD, 0.48), (petals(10, 0.24, 0.63, 0.13, 0.5, 1.5), WINE, 0.62), (petals(10, 0.20, 0.56, 0.11, 0, 1.4), GRAVEL, 0.80), (petals(10, 0.22, 0.42, 0.04), WINE, 0.66), (disc_(-1, 0.24), TEAL, 0.44), (disc_(-1, 0.18), GRAVEL, 0.74), (petals(5, 0.0, 0.16, 0.04), TEAL, 0.42)])

if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for n in sys.argv[2:] or ALL:
        s = ALL[n](np.random.default_rng(zlib.crc32(n.encode()))); s.save(sys.argv[1], n)
        if hasattr(s, "alpha"): Image.fromarray((np.clip(np.dstack([s.col, s.alpha]), 0, 1) * 255 + 0.5).astype(np.uint8)).save(f"{sys.argv[1]}/{n}.png")
