"""Ground and emblems for the two later arenas. python3 tools/grounds_more.py SHARED_TOOLS OUT [names] : SHARED_TOOLS is shared-textures/tools"""
import sys, os, zlib
sys.path.insert(0, sys.argv[1])
from grounds import *
from surfaces import SAND
ALL = {}
def ground(f): ALL[f.__name__] = f; return f
AMBER = hexes("2c2434", "57444a", "85695a", "ab8a68", "c9aa7e", "e8d0a2")
NILE = hexes("0f2438", "1c4256", "2f6a76", "55919a", "8dbdb8", "cfe6da")
SNOW = hexes("3a4660", "5f7090", "8b9cb6", "aebccc", "ccd6e0", "eef3f6")
PINE = hexes("1c1a26", "34303a", "524a4c", "746860", "988a7a", "c4b69c")

@ground
def ground_duat(rng):   # great slabs of a temple floor, with sand blown over their edges
    r = slabs8((0, 0, 4, 2), (4, 0, 2, 4), (6, 0, 2, 2), (0, 2, 2, 2), (2, 2, 2, 4), (6, 2, 2, 4), (0, 4, 2, 4), (4, 4, 2, 2), (2, 6, 4, 2), (6, 6, 2, 2))
    s = stone(rng, slabs(rng, N, N, r, 12, 3), AMBER, gap=3, bevel=8, deep=6, vary=0.06, facet=150, cut=0.5, base=0.52, ncrack=3, calm=70, wash=0.03)
    h = noise(rng, N, N, 230) + 0.35 * noise(rng, N, N, 90, (1.7, 0.6)); drift = smooth(0.35, 1.3, h); rip = np.sin((grid(N, N)[1] + 22 * noise(rng, N, N, 160)) / (N / 34) * 2 * np.pi)
    s.col = mix(s.col, ramp(AMBER, 0.66 + 0.02 * rip + noise(rng, N, N, 120) * 0.025), drift * 0.85); s.height = s.height * (1 - drift) + (5 + rip * 0.8) * drift; return s
@ground
def ground_snow(rng):   # trodden snow over old boards: soft hollows, blue where it is deep
    r = slabs8((0, 0, 8, 1), (0, 1, 8, 1), (0, 2, 8, 1), (0, 3, 8, 1), (0, 4, 8, 1), (0, 5, 8, 1), (0, 6, 8, 1), (0, 7, 8, 1))
    s = stone(rng, slabs(rng, N, N, r, 5, 3), PINE, gap=3, bevel=6, deep=5, vary=0.06, facet=140, cut=0.3, base=0.50, ncrack=0, calm=60)
    h = noise(rng, N, N, 260) + 0.4 * noise(rng, N, N, 100); on = 0.12 + 0.88 * smooth(-1.75, -0.75, h); high = noise(rng, N, N, 130) * 7 + noise(rng, N, N, 48) * 2.2
    c = ramp(SNOW, 0.60 + light(high, 0.5) * 0.34 + noise(rng, N, N, 210) * 0.05); edge = np.clip(blur(on, 7) - on, 0, 1)
    s.col = mix(s.col * (1 - 0.5 * edge)[..., None], c, on); s.height = s.height * (1 - on) + (high + 8) * on; return s
def eye(d, s):   # the eye of Horus, as one drawing
    p = lambda x, y: ((0.5 + x / 2) * N * s, (0.5 + y / 2) * N * s); w = int(0.022 * N * s)
    t = np.linspace(0, 1, 30); up = [p(-0.40 + 0.80 * k, 0.02 - 0.19 * np.sin(np.pi * k) ** 0.8) for k in t]; low = [p(-0.40 + 0.80 * k, 0.02 + 0.13 * np.sin(np.pi * k)) for k in t]
    d.line(up, fill=255, width=w, joint="curve"); d.line(low, fill=255, width=w, joint="curve"); d.line([p(0.38, 0.02), p(0.52, 0.05)], fill=255, width=w)
    d.line([p(-0.42 + 0.92 * k, -0.13 - 0.18 * np.sin(np.pi * (k * 0.92 + 0.04)) ** 0.9) for k in t], fill=255, width=int(w * 1.4), joint="curve")
    d.ellipse([*p(-0.13, -0.14), *p(0.13, 0.12)], fill=255); d.line([p(-0.10, 0.14), p(-0.13, 0.42)], fill=255, width=int(w * 1.3))
    q = [p(0.04 + 0.30 * k + 0.10 * np.sin(k * 3.0), 0.15 + 0.26 * k) for k in t]; d.line(q, fill=255, width=w, joint="curve")
    a = np.linspace(0, 5.0, 30); d.line([p(0.30 - 0.085 * (1 - i / 6.5) * np.cos(i) + 0.085, 0.41 - 0.085 * (1 - i / 6.5) * np.sin(i)) for i in a], fill=255, width=w, joint="curve")
def ash(d, s):   # the tree that holds everything up: three roots below, boughs above
    p = lambda x, y: ((0.5 + x / 2) * N * s, (0.5 + y / 2) * N * s)
    def limb(q, w0, w1):
        t = np.linspace(0, 1, 40); a, b, c = map(np.array, q); r = [(1 - k) ** 2 * a + 2 * k * (1 - k) * b + k * k * c for k in t]
        for i, z in enumerate(r): w = (w0 + (w1 - w0) * t[i]) * N * s / 2; x, y = p(*z); d.ellipse([x - w, y - w, x + w, y + w], fill=255)
    limb([(0, 0.22), (0.0, 0.0), (0, -0.16)], 0.062, 0.05)
    def leaf(x, y, a, r):
        t = np.linspace(0, 1, 14); w = np.sin(np.pi * t ** 0.8) * r * 0.36; q = [(k * r, e) for k, e in zip(t, w)] + [(k * r, -e) for k, e in zip(t[::-1], w[::-1])]
        d.polygon([p(x + u * np.cos(a) - v * np.sin(a), y + u * np.sin(a) + v * np.cos(a)) for u, v in q], fill=255)
    for m in (-1, 1):
        limb([(0, 0.18), (0.05 * m, 0.40), (0.42 * m, 0.40)], 0.05, 0.012); limb([(0.06 * m, 0.32), (0.12 * m, 0.46), (0.27 * m, 0.52)], 0.03, 0.01)
        for q, w in (([(0.0, -0.10), (0.06 * m, -0.32), (0.36 * m, -0.33)], 0.044), ([(0, 0.0), (0.10 * m, -0.14), (0.44 * m, -0.08)], 0.034), ([(0.0, -0.14), (0.02 * m, -0.38), (0.17 * m, -0.46)], 0.036)):
            limb(q, w, 0.012); q = np.array(q)
            for k in (0.45, 0.6, 0.75, 0.9, 1.0):
                z = (1 - k) ** 2 * q[0] + 2 * k * (1 - k) * q[1] + k * k * q[2]; v = 2 * (1 - k) * (q[1] - q[0]) + 2 * k * (q[2] - q[1]); a = np.arctan2(v[1], v[0])
                for e in ((-0.9, 0.9) if k < 1 else (-0.5, 0.0, 0.5)): leaf(*z, a + e, 0.115 if k < 1 else 0.14)
    limb([(0, -0.14), (0, -0.3), (0, -0.46)], 0.04, 0.012)
    for k, e in ((-0.34, 0.8), (-0.42, 0.8), (-0.46, 0.35)): leaf(0, k, -np.pi / 2 - e, 0.12); leaf(0, k, -np.pi / 2 + e, 0.12)
    limb([(0, 0.2), (0.02, 0.36), (-0.03, 0.55)], 0.05, 0.012)
def runes(n, r0, r1):   # invented staves with one or two twigs, all the way round; kept clear of the few that hate groups have taken
    kinds = [((0.0, 0.35, 1), (0.3, 0.6, 1)), ((0.15, 0.5, 1), (0.85, 0.5, 1)), ((0.0, 0.25, 1), (0.5, 0.75, 1)), ((0.35, 0.05, 1), (0.6, 0.3, 1)), ((0.35, 0.65, 1),), ((0.2, 0.45, -1), (0.45, 0.7, -1)), ((0.5, 0.2, 1), (0.5, 0.8, 1))]
    def f(d, s):
        for k in range(n):
            a = k * 2 * np.pi / n - np.pi / 2; c, z = np.cos(a), np.sin(a)
            def p(u, v): r = r1 - (r1 - r0) * u; return ((0.5 + (r * c - v * z) / 2) * N * s, (0.5 + (r * z + v * c) / 2) * N * s)
            w = int(0.017 * N * s); d.line([p(0, 0), p(1, 0)], fill=255, width=w)
            for t0, t1, m in kinds[(k * 5) % 7]: d.line([p(t0, 0), p(t1, 0.055 * m)], fill=255, width=w)
    return drawn(N, N, f)
@ground
def emblem_duat(rng): return emblem(rng, AMBER, [(disc_(0.93, 0.985), AMBER, 0.80), (disc_(0.70, 0.93), NILE, 0.36), (bent("band_lotus", 0.715, 0.915, 5), AMBER, 0.82), (disc_(0.655, 0.70), GOLD, 0.52), (petals(24, 0.50, 0.65, 0.035, 0.5), WINE, 0.52), (disc_(-1, 0.60), NILE, 0.30), (disc_(0.575, 0.60), GOLD, 0.52), (drawn(N, N, eye), GOLD, 0.60)])
@ground
def emblem_yggdrasil(rng): return emblem(rng, SNOW, [(disc_(0.93, 0.985), PINE, 0.62), (disc_(0.71, 0.93), PINE, 0.34), (runes(24, 0.755, 0.885), GOLD, 0.56), (disc_(0.67, 0.71), PINE, 0.66), (disc_(-1, 0.67), INK, 0.50), (drawn(N, N, ash), BONE, 0.66)])

if __name__ == "__main__":
    os.makedirs(sys.argv[2], exist_ok=True)
    for n in sys.argv[3:] or ALL:
        s = ALL[n](np.random.default_rng(zlib.crc32(n.encode()))); s.save(sys.argv[2], n)
        if hasattr(s, "alpha"): Image.fromarray((np.clip(np.dstack([s.col, s.alpha]), 0, 1) * 255 + 0.5).astype(np.uint8)).save(f"{sys.argv[2]}/{n}.png")
