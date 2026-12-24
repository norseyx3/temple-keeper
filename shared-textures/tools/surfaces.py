"""Paints the shared surfaces. python3 surfaces.py OUT [names]   Each one repeats on both axes and covers 4 x 4 metres."""
import sys, os, zlib
from brush import *
N = 1024
ALL = {}
def surface(f): ALL[f.__name__] = f; return f

# ---- the shared colours, dark to light: shadows lean blue-violet, lights lean cream
MARBLE = hexes("33364a", "5c6074", "86878f", "a6a29b", "c9c2b4", "efe7d6")
SAND = hexes("3d3038", "6c574f", "967c63", "af977a", "cdb796", "f1e1c0")
DARK = hexes("16171f", "2a2d38", "434852", "5f656a", "838883", "b0b2a2")
VIOLET = hexes("191628", "2e2a42", "494560", "68647c", "8d8a9c", "bbb6c0")
EARTH = hexes("2c2229", "4f3f3c", "755f50", "917a63", "ae987a", "cfbd9b")
GRASS = hexes("1f2e33", "35493f", "526549", "71805a", "949c70", "bfc192")
ROCK = hexes("26262f", "45464f", "68686b", "86837d", "a7a295", "ccc6b4")
SNOW = hexes("5d6c8c", "8797b2", "aebace", "cdd5e0", "e4e8ec", "f8f8f4")
FROST = hexes("29303f", "465265", "6b7a8b", "8c9aa6", "b1bcc2", "dbe2e2")
WOOD = hexes("281c22", "4a3530", "6f5241", "8d6c52", "ab8a69", "cfb08a")
GOLD = hexes("4a2a2a", "8a5426", "c08a34", "dfb04a", "f3d274", "fff2bc")
BRONZE = hexes("2c2028", "573a30", "84593d", "a97a4c", "cda068", "f0d09a")
LACQUER = hexes("2c1420", "511e2a", "7b3034", "94463f", "b06450", "d89678")
ROOF = hexes("1e2a3c", "2f4358", "476277", "617f8e", "88a2a6", "bccac2")
CLOTH = hexes("372a3c", "5e4c5c", "86707a", "a48e90", "c2afa8", "e2d3c4")
LEAF = hexes("26382f", "465a3f", "6b7a4e", "8e9762")
GREY = hexes("2b2b2f", "555557", "7f7f7f", "a4a3a1", "c6c4c0", "ececea")

def big(*r): return [tuple(v * 128 for v in x) for x in r]
FLOOR_A = big((0, 0, 4, 4), (4, 0, 4, 2), (4, 2, 2, 2), (6, 2, 2, 4), (0, 4, 2, 2), (2, 4, 4, 4), (0, 6, 2, 2), (6, 6, 2, 2))
FLOOR_B = big((0, 0, 3, 3), (3, 0, 3, 2), (6, 0, 2, 4), (3, 2, 3, 3), (0, 3, 3, 2), (6, 4, 2, 2), (0, 5, 5, 3), (5, 5, 1, 3), (6, 6, 2, 2))

@surface
def marble_floor(rng): return veins(rng, stone(rng, slabs(rng, N, N, FLOOR_A), MARBLE, facet=120, cut=0.45, vary=0.045, base=0.60, ncrack=2, deep=7), 0.045)
@surface
def marble_wall(rng): return veins(rng, stone(rng, slabs(rng, N, N, courses(rng, N, 0, [256, 256, 256, 256], [2, 3, 2, 3], 0.15)), MARBLE, bevel=15, facet=110, cut=0.6, vary=0.05, base=0.58, ncrack=1), 0.03)
@surface
def marble_plain(rng): return veins(rng, plain(rng, MARBLE, 0.62, 170, 0.35), 0.06)
@surface
def flagstone(rng): return stone(rng, pebbles(rng, N, N, 3, 3, 0.33), ROCK, ncrack=2, base=0.57, bevel=15, facet=100, cut=0.7, vary=0.05, deep=7)
@surface
def flagstone_mossy(rng): return stone(rng, pebbles(rng, N, N, 3, 3, 0.33), ROCK, ncrack=1, base=0.55, moss=LEAF, bevel=15, facet=100, cut=0.7, vary=0.05)
@surface
def sandstone_floor(rng): return stone(rng, slabs(rng, N, N, FLOOR_B), SAND, facet=100, cut=0.6, vary=0.05, base=0.55, ncrack=2, deep=7)
@surface
def sandstone_wall(rng): return stone(rng, slabs(rng, N, N, courses(rng, N, 0, [341, 341, 342], [2, 3, 2], 0.2)), SAND, bevel=14, facet=90, cut=0.9, vary=0.05, base=0.53, ncrack=2)
@surface
def sandstone_plain(rng): return strata(rng, plain(rng, SAND, 0.57, 120, 0.6), 0.03)
@surface
def dark_floor(rng): return stone(rng, slabs(rng, N, N, FLOOR_B), DARK, facet=90, cut=0.8, vary=0.06, base=0.60, ncrack=3)
@surface
def dark_wall(rng): return stone(rng, slabs(rng, N, N, courses(rng, N, 0, [205, 205, 204, 205, 205], [3, 4, 3, 4, 3], 0.3)), DARK, bevel=16, facet=80, cut=1.1, vary=0.07, base=0.54, ncrack=3, deep=11)
@surface
def violet_floor(rng): return stone(rng, pebbles(rng, N, N, 3, 4, 0.3), VIOLET, facet=90, cut=0.8, vary=0.06, base=0.62, ncrack=2, bevel=13)
@surface
def violet_wall(rng): return stone(rng, slabs(rng, N, N, courses(rng, N, 0, [256, 256, 256, 256], [3, 2, 3, 2], 0.3)), VIOLET, bevel=16, facet=90, cut=1.1, vary=0.06, base=0.55, ncrack=2, deep=11)
@surface
def frost_floor(rng): return snowy(rng, stone(rng, pebbles(rng, N, N, 4, 4, 0.3), FROST, facet=80, cut=0.8, base=0.58, ncrack=2, bevel=13), 0.9)
@surface
def frost_wall(rng): return stone(rng, slabs(rng, N, N, courses(rng, N, 0, [205, 205, 204, 205, 205], [3, 3, 4, 3, 4], 0.4)), FROST, facet=70, cut=1.3, vary=0.07, base=0.52, ncrack=2, bevel=17, deep=11)
@surface
def rock(rng):
    a = planes(rng, N, N, 230, 4); b = planes(rng, N, N, 95, 2.4)
    height = a * 7 + b * 3; lit = light(blur(height, 1.2), 0.5); hollow = blur(height, 22) - height
    v = 0.53 + lit * 0.5 - np.clip(hollow, -9, 9) * 0.013 + noise(rng, N, N, 200) * 0.03
    return Sheet(ramp(ROCK, v), height, relief=0.42)
@surface
def earth(rng):
    height = noise(rng, N, N, 210) * 5 + noise(rng, N, N, 70) * 1.6
    lay = pebbles(rng, N, N, 7, 7, 0.45); keep = lay.each(rng, 0, 1) > 0.86
    peb = smooth(18, 34, lay.d) * keep; height = height + peb * 7
    lit = light(height, 0.5)
    v = 0.52 + lit * 0.5 + noise(rng, N, N, 120) * 0.035 + noise(rng, N, N, 40, (1.4, 0.6)) * 0.014 + peb * 0.10 - np.clip(blur(peb, 7) - peb, 0, 1) * 0.25
    return Sheet(ramp(EARTH, v), height, np.full((N, N), 0.95, np.float32), relief=0.4)
@surface
def grass(rng): return blades(rng, GRASS, 5200, 46, 0.50)
@surface
def snow(rng):
    height = noise(rng, N, N, 260) * 8 + noise(rng, N, N, 100, (2.2, 0.7)) * 2.6
    lit = light(height, 0.6)
    return Sheet(ramp(SNOW, 0.46 + lit * 0.6 + noise(rng, N, N, 180) * 0.03), height, np.full((N, N), 0.8, np.float32), relief=0.4)
@surface
def planks(rng):
    r = []
    for k in range(6):
        y = k * N / 6; x = rng.uniform(0, N); a = N * rng.uniform(0.4, 0.6)
        r += [(x, y, a, N / 6), (x + a, y, N - a, N / 6)]
    return timber(rng, slabs(rng, N, N, r, 8, 1.5), WOOD, 0.52)
@surface
def gold(rng): return beaten(rng, GOLD, 0.60, 0.42)
@surface
def bronze(rng): return beaten(rng, BRONZE, 0.56, 0.5)
@surface
def lacquer_red(rng):
    s = plain(rng, LACQUER, 0.48, 260, 0.2); g = noise(rng, N, N, 90, (0.12, 3.0))
    s.col = s.col * (1 + g * 0.018)[..., None]; s.rough[:] = 0.42; return s
@surface
def roof_tile(rng):
    """Rows of round-ended tiles, each lapping over the one below."""
    x, y = grid(N, N); nx, ny = 8, 6; cw, ch = N / nx, N / ny
    best = np.full((N, N), -1, np.float32); v = np.zeros((N, N), np.float32); height = v.copy(); tone = rng.uniform(-1, 1, (ny, nx + 1))
    for row in range(-1, ny + 1):   # lower rows first, upper ones on top of them
        r = ny - 1 - row; off = 0.5 * (r % 2)
        u = (x / cw - off) % nx; i = np.floor(u).astype(int); fx = (u - i - 0.5) * 2; top = r * ch
        yy = y - top; long = ch * 1.32; end = long - (1 - np.sqrt(np.clip(1 - (fx * 0.98) ** 2, 0, 1))) * cw * 0.42
        ins = np.minimum(end - yy, (1 - np.abs(fx)) * cw / 2); m = (yy >= 0) & (ins > 0)
        t = yy / long; e = smooth(0, 9, ins)
        hh = 14 * t + 7 * np.sqrt(np.clip(1 - fx * fx, 0, 1)) + 5 * e
        vv = 0.52 + tone[r % ny][i % nx] * 0.06 - (1 - e) * 0.2 + (t - 0.6) * 0.18 - np.abs(fx) ** 3 * 0.12 + smooth(5, 11, ins) * (1 - smooth(11, 24, end - yy)) * 0.13 - (1 - smooth(0, 0.24, t)) * 0.3
        v[m] = vv[m]; height[m] = hh[m]
    v += noise(rng, N, N, 120) * 0.02
    return Sheet(ramp(ROOF, v), height, np.full((N, N), 0.6, np.float32), relief=0.35)
@surface
def cloth(rng): return folds(rng, CLOTH, 0.55)

@surface
def water_lines(rng):   # grey: bright where ripples cross. water.gdshader slides two of these over each other
    lay = pebbles(rng, N, N, 6, 6, 0.46, 14); d = np.maximum(lay.d, 0); v = 0.75 * np.exp(-d / 9) + 0.25 * np.exp(-d / 30); v *= 0.55 + 0.45 * smooth(-1, 1, noise(rng, N, N, 200))
    return Sheet(ramp(hexes("000000", "ffffff"), v), noise(rng, N, N, 150) * 9 + noise(rng, N, N, 70) * 2, np.full((N, N), 0.15, np.float32), relief=0.3)

# ---- greys to tint: multiply any colour with these. 0.5 grey leaves room for light and dark
@surface
def paint_cloth(rng): return folds(rng, GREY, 0.42)
@surface
def paint_leather(rng):
    lay = pebbles(rng, N, N, 26, 26, 0.42, 5); s = plain(rng, GREY, 0.42, 200, 0.5)
    e = smooth(0, 7, lay.d); lit = light(e * 3 + noise(rng, N, N, 160) * 2, 0.4)
    v = 0.42 + lit * 0.20 - (1 - e) * 0.05 + noise(rng, N, N, 140) * 0.035
    return Sheet(ramp(GREY, v), e * 2.4, np.full((N, N), 0.7, np.float32), relief=0.3)
@surface
def paint_metal(rng): s = beaten(rng, GREY, 0.46, 0.45); return s
@surface
def paint_hair(rng): return strands(rng, GREY, 0.42)
@surface
def paint_stone(rng): return plain(rng, GREY, 0.42, 90, 1.0)
@surface
def paint_wood(rng): return timber(rng, None, GREY, 0.42)
@surface
def paint_scales(rng):
    x, y = grid(N, N); nx, ny = 12, 16; cw, ch = N / nx, N / ny; v = np.zeros((N, N), np.float32); height = v.copy()
    for row in range(-1, ny + 1):
        r = ny - 1 - row; u = (x / cw - 0.5 * (r % 2)) % nx; i = np.floor(u); fx = (u - i - 0.5) * 2; yy = y - r * ch
        end = ch * 1.75 - (1 - np.sqrt(np.clip(1 - fx * fx, 0, 1))) * ch * 0.9; ins = np.minimum(end - yy, (1 - np.abs(fx)) * cw / 2); m = (yy >= 0) & (ins > 0)
        t = yy / (ch * 1.75); e = smooth(0, 6, ins); vv = 0.30 + t * 0.22 - (1 - e) * 0.14 + smooth(4, 8, ins) * (1 - smooth(8, 18, end - yy)) * 0.12
        v[m] = vv[m]; height[m] = (8 * t + 4 * e)[m]
    return Sheet(ramp(GREY, v), height, np.full((N, N), 0.55, np.float32), relief=0.4)
@surface
def paint_feathers(rng):
    x, y = grid(N, N); nx, ny = 8, 8; cw, ch = N / nx, N / ny; v = np.zeros((N, N), np.float32); height = v.copy()
    for row in range(-2, ny + 1):
        r = ny - 1 - row; u = (x / cw - 0.5 * (r % 2)) % nx; i = np.floor(u); fx = (u - i - 0.5) * 2; yy = y - r * ch
        end = ch * 2.0 - np.abs(fx) ** 2.2 * ch * 0.9; ins = np.minimum(end - yy, (1 - np.abs(fx)) * cw / 2); m = (yy >= 0) & (ins > 0)
        t = yy / (ch * 2); e = smooth(0, 8, ins); barb = np.sin((yy + np.abs(fx) * -46) / ch * 2 * np.pi * 9) * smooth(0.05, 0.2, np.abs(fx))
        vv = 0.30 + t * 0.20 - (1 - e) * 0.12 + barb * 0.012 + (1 - smooth(0.02, 0.07, np.abs(fx))) * 0.10
        v[m] = vv[m]; height[m] = (8 * t + 3 * e + (1 - smooth(0.02, 0.09, np.abs(fx))) * 2)[m]
    return Sheet(ramp(GREY, v), height, relief=0.35)

# ---- ways of painting that aren't cut stone
def plain(rng, cols, base, facet, cut):
    pl = planes(rng, N, N, facet, 3) * cut; height = pl * 2 + noise(rng, N, N, 220) * 1.5; lit = light(blur(height, 1.2), 0.5)
    v = base + lit * 0.4 + noise(rng, N, N, 210) * 0.028 + noise(rng, N, N, 50, (0.6, 1.5)) * 0.008
    return Sheet(ramp(cols, v), height, relief=0.4)
def veins(rng, s, k):   # a few long soft veins, all running roughly the same way
    x, y = grid(N, N); v = np.zeros((N, N), np.float32); bend = noise(rng, N, N, 300) * 46 + noise(rng, N, N, 110) * 13
    for i in range(4):
        d = np.abs(wrapd(x + y * (1 if i < 3 else -1) + bend * (1 + 0.25 * i) + rng.uniform(0, N), N)) * 0.7; wide = rng.uniform(5, 11)
        v = np.maximum(v, (1 - smooth(0, wide, d)) * smooth(-0.5, 1.0, noise(rng, N, N, 200)) + 0.35 * (1 - smooth(0, wide * 6, d)) * smooth(-0.2, 1.4, noise(rng, N, N, 260)))
    s.col = mix(s.col, s.col * np.array([0.78, 0.81, 0.90], np.float32), np.clip(v, 0, 1) * k * 14); return s
def strata(rng, s, k):
    s.col = s.col * (1 + noise(rng, N, N, 120, (0.35, 5.0)) * k)[..., None]; return s
def snowy(rng, s, k):
    m = smooth(0.2, 1.0, noise(rng, N, N, 220) + noise(rng, N, N, 60) * 0.25 + np.clip(blur(s.height, 12) - s.height, 0, 6) * 0.22) * k
    height = s.height + m * 7; lit = light(blur(height, 2), 0.5); s.col = mix(s.col, ramp(SNOW, 0.42 + lit * 0.5), m); s.height = height; return s
def beaten(rng, cols, base, rough):
    pl = planes(rng, N, N, 90, 9); height = pl * 0.8 + noise(rng, N, N, 150) * 3; lit = light(height, 0.8)
    v = base + lit * 0.55 + noise(rng, N, N, 240) * 0.05 + noise(rng, N, N, 60, (0.3, 2.4)) * 0.02
    return Sheet(ramp(cols, v), height, np.clip(rough + noise(rng, N, N, 90) * 0.04, 0, 1), np.ones((N, N), np.float32), relief=0.25)
def folds(rng, cols, base):
    f = noise(rng, N, N, 170, (3.2, 0.62)); height = f * 9 + noise(rng, N, N, 70, (3.0, 0.8)) * 1.4; lit = light(height, 0.45, True, (-0.75, 0.25))
    x, y = grid(N, N); weave = np.sin(x * 2 * np.pi / 8) * np.sin(y * 2 * np.pi / 8)
    v = base + f * 0.055 + lit * 0.34 + weave * 0.008
    return Sheet(ramp(cols, v), height, np.full((N, N), 0.95, np.float32), relief=0.3)
def strands(rng, cols, base):
    f = noise(rng, N, N, 46, (6.0, 0.7)) + noise(rng, N, N, 130, (4.0, 0.8)) * 1.3; height = f * 3; lit = light(height, 0.5, True, (-0.8, 0.1))
    return Sheet(ramp(cols, base + f * 0.045 + lit * 0.3), height, np.full((N, N), 0.6, np.float32), relief=0.35)
def timber(rng, lay, cols, base):
    warp = noise(rng, N, N, 210, (1.0, 2.0)); g = noise(rng, N, N, 44, (0.42, 5.0)) + noise(rng, N, N, 110, (0.35, 4.0)) * 1.1
    if lay is None: d = np.full((N, N), 99, np.float32); tone = 0; ly = 0
    else: d = lay.d; tone = lay.each(rng) * 0.07; ly = lay.ly
    up = smooth(1, 12, d + noise(rng, N, N, 40, (1, 3)) * 1.0); height = up * 9 + g * 0.8 * up; lit = light(blur(height, 0.8), 0.55)
    v = base + tone + g * 0.03 + warp * 0.02 + lit * 0.42 - ly * 0.03; v *= 0.45 + 0.55 * smooth(0, 5, d)
    return Sheet(ramp(cols, v), height, np.full((N, N), 0.82, np.float32), relief=0.4)
def blades(rng, cols, n, long, base):
    """Leaf-shaped strokes laid over each other from the bottom of the pile up."""
    big_ = noise(rng, N, N, 230); s = 1; im = Image.fromarray((np.full((N, N), base * 0.72) * 255).astype(np.uint8)); hi = Image.new("L", (N, N)); dr = ImageDraw.Draw(im); dh = ImageDraw.Draw(hi)
    for k in range(n):
        x, y = rng.uniform(0, N, 2); a = rng.normal(-np.pi / 2, 0.55); l = long * rng.uniform(0.7, 1.3); b = l * 0.17; f = k / n
        t = (x + np.cos(a) * l, y + np.sin(a) * l); m = (x + np.cos(a) * l * 0.45, y + np.sin(a) * l * 0.45); p = (-np.sin(a) * b, np.cos(a) * b)
        tone = base * (0.80 + 0.26 * f) + rng.uniform(-0.03, 0.03) + big_[int(y) % N, int(x) % N] * 0.03
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if not (-l < x + ox < N + l and -l < y + oy < N + l): continue
                q = lambda c, e=0: (c[0] + ox + p[0] * e, c[1] + oy + p[1] * e)
                dr.polygon([q((x, y)), q(m, 1), q(t), q(m, 0)], fill=int(tone * 255)); dr.polygon([q((x, y)), q(m, -1), q(t), q(m, 0)], fill=int((tone + 0.06) * 255))
                dh.polygon([q((x, y)), q(m, 1), q(t), q(m, -1)], fill=int(60 + 190 * f))
    v = blur(np.asarray(im, np.float32) / 255, 0.7); return Sheet(ramp(cols, v), blur(np.asarray(hi, np.float32) / 255, 1.2) * 8, np.full((N, N), 0.95, np.float32), relief=0.25)

if __name__ == "__main__":
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    for n in sys.argv[2:] or ALL:
        ALL[n](np.random.default_rng(zlib.crc32(n.encode()))).save(out, n)
