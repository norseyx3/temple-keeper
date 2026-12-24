"""Pixel art stand-ins for Temple Keeper: achievement medals, window icon and title background. python3 pixel_title.py OUT"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw
out = sys.argv[1]; os.makedirs(f"{out}/ui/icons", exist_ok=True)
P = {"w": "ebe6c8", "m": "b9b59b", "n": "918d71", "t": "716a53", "k": "3e3b31", "K": "25211f", "g": "cdb75f", "y": "f0dc8a", "o": "bb8b4c", "b": "7a5230", "r": "9c482e", "R": "65312b", "l": "4a9fb0", "L": "2c5f78",
     "c": "9fd8d6", "v": "5a8f3c", "V": "35602c", "e": "5a3b28", "f": "e8893a", "x": "14100f"}
rgb = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); C = {k: rgb(v) for k, v in P.items()}

class Pic:   # a 32 x 32 drawing; the dark outline is added at the end
    def __init__(s): s.a = Image.new("RGBA", (32, 32)); s.d = ImageDraw.Draw(s.a)
    def poly(s, c, *q): s.d.polygon(q, fill=C[c]); return s
    def disc(s, c, x, y, r, ry=None): ry = ry or r; s.d.ellipse((x - r, y - ry, x + r, y + ry), fill=C[c]); return s
    def box(s, c, x0, y0, x1, y1): s.d.rectangle((x0, y0, x1, y1), fill=C[c]); return s
    def line(s, c, *q, w=1): s.d.line(q, fill=C[c], width=w); return s
    def dots(s, c, *q): s.d.point(q, fill=C[c]); return s
    def rows(s, x0, y0, text):
        for y, r in enumerate(text.split()):
            for x, c in enumerate(r):
                if c != ".": s.a.putpixel((x0 + x, y0 + y), C[c] + (255,))
        return s
    def outlined(s):
        m = np.array(s.a)[..., 3] > 0; e = np.pad(m, 1); e = (e[:-2, 1:-1] | e[2:, 1:-1] | e[1:-1, :-2] | e[1:-1, 2:]) & ~m
        q = np.array(s.a); q[e] = C["x"] + (255,); return Image.fromarray(q)

def medal(back, gold):   # bronze for most, gold for the hard ones
    a = np.zeros((32, 32, 4), np.uint8); y, x = np.mgrid[:32, :32] - 15.5; r = np.hypot(x, y); up = -(x + y)
    hi, mid, lo = ("y", "g", "o") if gold else ("o", "b", "e")
    for lim, c in ((16.0, "x"), (15.0, mid), (13.0, "x"), (12.2, back)): a[r < lim] = C[c] + (255,)
    rim = (r < 15) & (r >= 13); a[rim & (up > 9)] = C[hi] + (255,); a[rim & (up < -9)] = C[lo] + (255,)
    q = (r < 12.2) & (r > 11.0) & (up > 0); a[q, :3] = (a[q, :3] * 0.6).astype(np.uint8)
    return Image.fromarray(a)

S = {}
S["first_win"] = "k", 0, Pic().poly("m", (7, 14), (15, 10), (24, 14), (16, 18)).poly("n", (7, 15), (16, 19), (16, 25), (7, 21)).poly("t", (17, 19), (24, 15), (24, 21), (17, 25)).line("w", 7, 14, 15, 10).line("w", 7, 14, 16, 18).rows(12, 4, "..y.. ..y.. yywyy .ygy. .g.g.")
S["tutorial"] = "L", 0, Pic().box("w", 10, 9, 21, 22).box("m", 20, 10, 21, 22).box("o", 7, 6, 24, 9).box("y", 8, 6, 23, 6).box("o", 7, 22, 24, 25).box("y", 8, 22, 23, 22).line("t", 12, 12, 18, 12).line("t", 12, 14, 17, 14).line("t", 12, 16, 18, 16).line("r", 12, 19, 15, 19)
S["level_6"] = "L", 0, Pic().box("e", 15, 5, 16, 19).poly("w", (8, 7), (23, 7), (24, 16), (7, 16)).box("r", 11, 7, 12, 16).box("r", 19, 7, 20, 16).line("m", 7, 16, 24, 16).poly("o", (5, 18), (27, 17), (23, 23), (9, 23)).line("y", 5, 18, 27, 17).box("w", 23, 19, 24, 20).line("l", 5, 24, 26, 24).line("c", 7, 23, 10, 23).line("c", 15, 23, 18, 23).line("c", 22, 23, 24, 23).line("l", 8, 25, 23, 25)
S["level_12"] = "L", 1, Pic().box("g", 15, 6, 16, 27).box("y", 15, 6, 15, 27).box("g", 9, 13, 22, 14).box("y", 9, 13, 22, 13).box("g", 9, 7, 10, 13).box("g", 21, 7, 22, 13).poly("y", (13, 7), (15, 3), (16, 3), (18, 7)).poly("y", (7, 8), (9, 4), (12, 8)).poly("y", (19, 8), (22, 4), (24, 8)).line("c", 6, 20, 9, 18, 12, 20, 14, 21).line("c", 17, 21, 19, 20, 22, 18, 25, 20).line("l", 7, 22, 10, 21, 13, 23).line("l", 18, 23, 21, 21, 24, 22)
S["wrathful"] = "R", 1, Pic().poly("r", (6, 25), (5, 17), (8, 11), (10, 15), (13, 6), (17, 12), (20, 7), (23, 14), (25, 12), (26, 19), (24, 25)).poly("f", (9, 25), (8, 18), (13, 12), (17, 16), (20, 13), (23, 19), (22, 25)).poly("y", (17, 4), (9, 16), (14, 16), (11, 27), (22, 13), (17, 13), (21, 4)).poly("w", (17, 6), (13, 13), (16, 11), (18, 6))
S["swift"] = "V", 0, Pic().poly("g", (14, 10), (19, 10), (19, 18), (26, 21), (26, 24), (13, 24)).line("y", 14, 10, 18, 10).line("y", 20, 19, 25, 21).box("b", 13, 24, 26, 25).line("b", 14, 13, 18, 15).line("b", 14, 17, 18, 19).poly("w", (13, 16), (4, 13), (4, 9), (12, 13)).poly("m", (13, 19), (6, 17), (5, 14), (13, 16)).line("w", 4, 8, 11, 12).line("t", 7, 14, 13, 17)
S["unbowed"] = "L", 1, Pic().poly("g", (6, 23), (5, 10), (10, 15), (15, 6), (16, 6), (21, 15), (26, 10), (25, 23)).poly("y", (7, 20), (6, 12), (10, 17), (15, 9), (15, 20)).box("o", 6, 21, 25, 24).box("y", 6, 21, 25, 21).disc("y", 5, 9, 1).disc("y", 26, 9, 1).box("y", 14, 4, 17, 6).box("l", 14, 22, 17, 24).box("c", 14, 22, 15, 22).box("r", 9, 22, 10, 23).box("r", 21, 22, 22, 23)
S["spotless"] = "R", 1, Pic().box("g", 10, 6, 21, 18).box("r", 12, 9, 19, 18).box("R", 12, 9, 12, 18).poly("y", (9, 6), (15, 2), (16, 2), (22, 6)).box("g", 7, 15, 9, 23).box("g", 22, 15, 24, 23).box("y", 6, 14, 10, 15).box("y", 21, 14, 25, 15).box("m", 10, 18, 21, 20).box("w", 10, 18, 21, 18).box("o", 10, 21, 21, 23).box("n", 6, 24, 25, 25).box("m", 6, 24, 25, 24).rows(14, 10, ".yy. yy.. .yy. .y..")
def head(p, x, y, cloth, hair): return p.poly(cloth, (x - 5, y + 11), (x - 4, y + 6), (x, y + 4), (x + 4, y + 6), (x + 5, y + 11)).disc(hair, x, y, 3).box("o", x - 2, y, x + 2, y + 3).dots("K", x - 1, y + 1, x + 1, y + 1)
S["crowd"] = "k", 0, head(head(head(Pic(), 9, 12, "l", "b"), 22, 12, "r", "e"), 15, 14, "w", "R")
S["veteran"] = "R", 1, Pic().poly("r", (6, 13), (8, 6), (15, 3), (23, 5), (26, 12), (26, 18), (23, 12), (15, 7)).disc("g", 15, 15, 8).box("g", 7, 15, 23, 22).poly("g", (7, 22), (13, 27), (13, 20)).poly("g", (23, 22), (17, 27), (17, 20)).box("K", 9, 15, 13, 17).box("K", 17, 15, 21, 17).box("K", 14, 19, 16, 27).box("y", 14, 8, 15, 18).line("y", 9, 11, 12, 8).line("o", 22, 18, 22, 23).box("y", 8, 13, 13, 13).box("y", 17, 13, 22, 13)
def heart(p, a, b, hi, x=15, y=12, k=1.0):
    q = [(x + dx * k, y + dy * k) for dx, dy in ((0, -1), (-2, -5), (-6, -6), (-9, -2), (-8, 3), (0, 12))]; p.poly(a, *q); p.poly(b, *[(2 * x + 1 - u, v) for u, v in q]); return p.line(hi, x - 6 * k, y - 3 * k, x - 7 * k, y + 1 * k)
S["convert"] = "k", 0, heart(Pic(), "l", "r", "c").line("y", 16, 11, 14, 14, 17, 17, 15, 22)
S["enslave"] = "k", 0, Pic().disc("m", 10, 19, 6).disc("k", 10, 19, 3).disc("n", 21, 19, 6).disc("k", 21, 19, 3).box("t", 8, 12, 12, 14).box("t", 19, 12, 23, 14).line("w", 6, 16, 8, 14).line("m", 10, 11, 12, 8, w=2).line("n", 13, 7, 18, 7, w=2).line("m", 19, 8, 21, 11, w=2)
S["petrify"] = "V", 0, Pic().box("n", 11, 14, 20, 26).poly("n", (6, 15), (9, 15), (12, 20), (12, 24)).box("m", 11, 6, 12, 15).box("m", 14, 4, 15, 15).box("m", 17, 5, 18, 15).box("m", 20, 8, 21, 17).box("w", 11, 6, 11, 14).box("w", 14, 4, 14, 14).box("w", 17, 5, 17, 14).dots("w", 20, 8, 20, 9, 20, 10).line("m", 12, 16, 12, 24).line("k", 15, 15, 17, 18, 15, 21, 18, 25).box("t", 19, 19, 20, 26).dots("k", 13, 10, 18, 11, 12, 13)
S["wyrm"] = "L", 1, Pic().line("v", 6, 24, 10, 21, 16, 24, 22, 23, 23, 18, 17, 16, 10, 16, 9, 10, 14, 7, w=4).line("g", 8, 24, 11, 22, 16, 25, 21, 24).poly("v", (12, 4), (18, 5), (23, 9), (22, 11), (13, 11)).poly("r", (13, 11), (22, 11), (14, 12)).dots("y", 16, 7, 17, 7).poly("V", (12, 5), (7, 3), (10, 8)).line("V", 11, 17, 20, 18).line("w", 25, 5, 15, 20, w=2).line("m", 26, 6, 16, 21).line("o", 11, 18, 18, 23, w=2).line("b", 13, 22, 11, 26, w=2)
def pile(p, x, y, n):
    for i in range(n): p.box("o", x, y - i * 2, x + 7, y - i * 2 + 1).box("y", x, y - i * 2, x + 6, y - i * 2)
    return p.box("g", x + 1, y - n * 2 + 1, x + 6, y - n * 2 + 1)
S["rich"] = "R", 1, pile(pile(pile(Pic(), 12, 20, 7), 5, 24, 5), 18, 24, 6)
S["storm"] = "L", 0, Pic().disc("g", 21, 9, 5).disc("y", 21, 9, 3).disc("m", 10, 14, 5).disc("m", 16, 11, 5).disc("m", 22, 15, 4).box("m", 9, 14, 23, 19).disc("w", 15, 10, 3).disc("w", 9, 13, 3).line("n", 7, 19, 24, 19).line("c", 9, 21, 8, 24).line("c", 13, 21, 12, 25).line("c", 22, 21, 21, 24).poly("y", (17, 19), (15, 23), (17, 23), (16, 28), (21, 22), (18, 22), (20, 19))
S["biomes"] = "V", 1, Pic().disc("o", 15, 16, 11).disc("w", 15, 16, 9).disc("m", 15, 16, 5).poly("L", (15, 7), (12, 16), (18, 16)).poly("r", (15, 25), (12, 16), (18, 16)).poly("l", (15, 7), (12, 16), (15, 16)).poly("R", (15, 25), (18, 16), (15, 16)).disc("y", 15, 16, 1).dots("k", 7, 16, 23, 16, 8, 11, 22, 11, 8, 21, 22, 21).box("y", 14, 3, 16, 5)
S["custom"] = "k", 0, Pic().poly("m", (5, 10), (15, 5), (16, 5), (26, 10)).box("w", 5, 10, 26, 11).box("n", 6, 23, 25, 25).box("m", 5, 25, 26, 26).box("m", 8, 12, 10, 22).box("w", 8, 12, 8, 22).box("m", 21, 12, 23, 22).box("w", 21, 12, 21, 22).line("b", 11, 25, 19, 14, w=2).poly("t", (14, 10), (17, 8), (25, 15), (22, 18)).line("m", 16, 9, 24, 15)
def pin(p, x, y): return p.disc("c", x, y, 2).box("l", x - 2, y + 3, x + 2, y + 9).box("L", x + 2, y + 3, x + 2, y + 9).box("c", x - 1, y + 3, x - 1, y + 7).dots("K", x - 1, y, x + 1, y)
S["strike"] = "R", 0, pin(pin(pin(Pic(), 15, 6), 9, 9), 22, 9).disc("t", 14, 22, 5).disc("n", 13, 21, 4).disc("m", 12, 20, 1).line("y", 21, 21, 24, 23).line("y", 21, 24, 23, 26).line("y", 7, 21, 5, 23)
S["far_flung"] = "V", 0, Pic().dots("w", 5, 24, 6, 22, 7, 19, 9, 16, 11, 13, 13, 11).disc("c", 24, 8, 3).dots("K", 23, 8, 25, 8).poly("l", (14, 10), (20, 8), (22, 13), (16, 15)).line("l", 20, 13, 24, 17, w=2).line("l", 15, 13, 12, 18, w=2).line("l", 17, 9, 16, 4, w=2).box("o", 4, 25, 26, 26)
def sword(p, f): X = lambda x: x if f else 31 - x; return p.line("w", X(7), 6, X(21), 20, w=3).line("m", X(8), 5, X(22), 19).line("o", X(18), 24, X(25), 17, w=2).line("b", X(22), 21, X(25), 25, w=2).box("y", min(X(25), X(26)), 25, max(X(25), X(26)), 26)
S["challenger"] = "R", 0, sword(sword(Pic(), 1), 0)
def wreath(p):
    for i in range(9):
        t = np.radians(108 + i * 17)
        for s in (-1, 1): x, y = 15.5 + s * abs(np.cos(t)) * 10 if i else 15.5 + s * 3, 15.5 + np.sin(t) * 10; p.disc("v" if i % 2 else "V", x, y, 2).dots("v", int(x), int(y) - 1)
    return p.box("r", 14, 25, 17, 27)
S["all_challenges"] = "L", 1, wreath(Pic()).rows(9, 9, "......yy...... ......yy...... .....yyyy..... .....ywyy..... yyyyywwyyyyyyy .yyywwwyyyygg. ...yywyyygg... ...yyyyyggg... ..yyyygggggg.. ..yygg..gggg.. ..gg......gg..")
def candle(p, x, y): return p.box("w", x - 1, y, x + 2, 23).box("m", x + 2, y, x + 2, 23).poly("f", (x, y - 7), (x - 1, y - 3), (x, y - 2), (x + 1, y - 2), (x + 2, y - 3)).box("y", x, y - 4, x + 1, y - 2)
S["wishes"] = "k", 0, candle(candle(candle(Pic(), 8, 15), 22, 15), 15, 11).box("o", 5, 23, 26, 25).box("y", 5, 23, 26, 23)
S["friends"] = "V", 0, heart(head(head(Pic(), 10, 14, "l", "b"), 21, 14, "w", "R"), "r", "r", "f", 15, 7, 0.45)
S["sacrifice"] = "R", 0, Pic().box("n", 8, 19, 23, 25).box("m", 6, 17, 25, 19).box("w", 6, 17, 25, 17).box("t", 7, 25, 24, 26).box("r", 14, 17, 17, 20).box("r", 15, 21, 15, 23).poly("w", (14, 9), (17, 9), (17, 13), (15, 16)).box("m", 17, 9, 17, 13).box("o", 11, 7, 20, 8).box("b", 14, 2, 17, 6).box("y", 14, 2, 17, 2)
for n, (back, gold, pic) in S.items(): m = medal(back, gold); m.alpha_composite(pic.outlined()); m.save(f"{out}/ui/icons/achievement_{n}.png")

# ---- window icon: the temple front with Zeus's bolt, drawn at 32 and doubled
i = Pic().poly("g", (1, 11), (15, 2), (16, 2), (30, 11)).poly("o", (6, 10), (15, 5), (16, 5), (25, 10)).line("y", 1, 11, 15, 2).box("y", 2, 11, 29, 12).box("o", 2, 13, 29, 13).box("L", 4, 14, 27, 25)
for x in (4, 24): i.box("w", x, 14, x + 3, 25).box("m", x + 2, 14, x + 3, 25)
i.box("w", 2, 26, 29, 27).box("n", 1, 28, 30, 30).box("m", 1, 28, 30, 28).poly("y", (17, 9), (9, 20), (15, 20), (12, 29), (23, 17), (17, 17), (21, 9)).poly("w", (17, 11), (13, 17), (16, 15), (19, 11))
i.outlined().resize((64, 64), 0).save(f"{out}/ui/icon.png")

# ---- title background, 480 x 270: torchlit temple on the left, the sea breaking in on the right, a calm dark middle
W, H = 480, 270; Y, X = np.mgrid[:H, :W].astype(float); g = np.random.default_rng(12)
def noise(sx, sy, seed):
    f = np.fft.rfft2(np.random.default_rng(seed).standard_normal((H, W))); v = np.fft.irfft2(f * np.exp(-((np.fft.fftfreq(H)[:, None] * sy) ** 2 + (np.fft.rfftfreq(W)[None] * sx) ** 2) * 8), s=(H, W)); return v / v.std()
col = np.zeros((H, W, 3)); lit = np.ones((H, W)); far = np.zeros((H, W))
def put(m, c, shade=1.0, depth=None):
    col[m] = np.array(rgb(P.get(c, c)), float) / 255; lit[m] = shade[m] if isinstance(shade, np.ndarray) else shade
    if depth is not None: far[m] = depth
FL = 212   # where the floor begins
blocks = noise(14, 9, 1); put(Y >= 0, "524a3d", 0.62 + 0.10 * np.round(blocks * 1.5) / 1.5, 1.0)
arch = ((X - 240) / 118) ** 2 + ((Y - 215) / 165) ** 2 < 1 + 0.03 * noise(7, 7, 2); put(arch, "2c3438", 0.45 + 0.05 * np.round(noise(22, 12, 3)), 1.6)
# far temple, small and dim in the arch
for x in range(196, 285, 14): put((abs(X - x) < 3) & (Y > 150) & (Y < FL - 6), "8f8a78", 0.55 - 0.08 * (X > x), 1.3)
put((Y > 143) & (Y <= 150) & (abs(X - 240) < 52), "8f8a78", 0.62, 1.3); put((Y <= 143) & (Y > 120) & (abs(X - 240) < (Y - 120) * 2.3), "8f8a78", 0.5, 1.3); put((Y > FL - 6) & (abs(X - 240) < 56), "8f8a78", 0.45, 1.3)
# floor: slabs running to the far temple
d = np.maximum(Y - FL + 7, 1); u = (X - 240) / d; row = np.floor(30 / d * 6); seam = (np.abs((u * 1.6 + row * 0.5) % 1 - 0.5) > 0.5 - 0.10) | (np.floor(30 / (d + 1) * 6) != row)
fl = Y >= FL; put(fl, "a5a186", 0.72 + 0.09 * np.round(noise(9, 4, 4)), 0.5); put(fl & seam & (d > 9), "716a53", 0.6, 0.5)
# stalactites and the rough roof
roof = 30 + 13 * noise(26, 1e-6, 5)[0] + 7 * noise(7, 1e-6, 6)[0] + 30 * np.abs(np.linspace(-1, 1, W)) ** 2
for _ in range(26): c = g.integers(0, W); l = g.uniform(8, 32); w = g.uniform(3, 8); roof = np.maximum(roof, roof[c] + l * (1 - np.abs(np.arange(W) - c) / w))
put(Y < roof[None], "4a4238", 0.55 + 0.09 * np.round(noise(6, 6, 7)), 0.3)
# big columns, both sides
def column(cx, r, top, bottom, broken=0):
    t = (X - cx) / r; m = (abs(t) < 1) & (Y > top) & (Y < bottom); fl_ = np.cos(np.arcsin(np.clip(t, -1, 1)) * 9)
    if broken: m &= Y > broken + 5 * np.sin(X * 0.9) + (X - cx) * 0.7
    put(m, "b9b59b", 0.80 * np.sqrt(1 - np.clip(t, -1, 1) ** 2 * 0.75) + 0.10 * (fl_ > 0) - 0.12 * (fl_ < -0.6), 0.0)
    for y0, y1, k in ((bottom - 6, bottom, 1.35), (bottom - 11, bottom - 6, 1.18)) + (() if broken else ((top, top + 7, 1.5), (top + 7, top + 13, 1.22))):
        q = (abs(X - cx) < r * k) & (Y >= y0) & (Y < y1); put(q, "b9b59b", 0.92 - 0.25 * (Y - y0) / (y1 - y0), 0.0)
put((X < 168) & (Y > 28) & (Y < 52), "b9b59b", 0.78 - 0.10 * (Y > 45), 0.0); put((X < 168) & (Y >= 45) & (Y < 47), "716a53", 0.7, 0.0)
key = (X < 164) & (Y > 32) & (Y < 43); a_, b_ = (X % 14).astype(int), (Y - 33).astype(int)
put(key & ((b_ == 0) | (b_ == 9) | ((a_ == 1) & (b_ > 1) & (b_ < 8)) | ((b_ == 2) & (a_ > 1) & (a_ < 10)) | ((a_ == 9) & (b_ > 2) & (b_ < 7)) | ((b_ == 6) & (a_ > 4) & (a_ < 10))), "cdb75f", 0.95, 0.0)
column(28, 17, 52, 238); column(128, 13, 52, 222); column(352, 13, 60, 222, 104); column(448, 17, 60, 240)
for cx, cy, r in ((330, 224, 9), (378, 231, 12), (398, 226, 6)): t = np.hypot((X - cx) / r, (Y - cy) / (r * 0.7)); put(t < 1, "b9b59b", 0.95 - 0.4 * np.clip((Y - cy) / r + 0.4, 0, 1), 0.0)   # fallen drums
# the sea: a fall from a crack in the wall and a pool
crack = np.hypot((X - 401) / 22, (Y - 66) / 11) + 0.10 * noise(4, 4, 13); put(crack < 1.35, "716a53", 0.75, 0.0); put(crack < 1, "14100f", 0.3, 0.0)
fall = (abs(X - 402 - 3 * np.sin(Y / 17)) < 11 + (Y - 70) * 0.05) & (Y > 64) & (Y < 236); st = noise(1.6, 26, 8); put(fall, "4a9fb0", 0.9 + 0.28 * np.round(st), 0.0); put(fall & (st > 1.1), "c8ece6", 1.0, 0.0)
pool = (Y > 232 + 2.0 * noise(12, 1e-6, 9)[0] + np.clip((350 - X) * 0.22, 0, 90)); rp = noise(16, 2.2, 10); put(pool, "2c5f78", 0.95 + 0.12 * np.round(rp), 0.0); put(pool & (rp > 1.5), "9fd8d6", 0.9, 0.0)
foam = np.hypot((X - 402) / 25, (Y - 237) / 6) + 0.22 * noise(3, 2, 11) < 1; put(foam, "d6eee6", 1.0, 0.0)
# braziers
fires = []
for x, y, s in ((78, 196, 1.0), (163, 203, 0.62)):
    put((abs(X - x) < 3 * s) & (Y > y) & (Y < y + 34 * s), "7a5230", 0.9 - 0.3 * (X > x), 0.0); put((abs(X - x) < 11 * s) & (Y >= y + 31 * s) & (Y < y + 35 * s), "7a5230", 0.8, 0.0)
    put((Y >= y - 7 * s) & (Y < y + 3 * s) & (abs(X - x) < 16 * s - (Y - y + 7 * s) * 0.7), "bb8b4c", 0.95 - 0.3 * (X > x + 4), 0.0); fires.append((x, y - 7 * s, s))
Lw = sum(s * 1.25 / (1 + (np.hypot(X - x, (Y - y + 12) * 1.0) / (62 * s + 14)) ** 2) for x, y, s in fires); Lc = 0.85 / (1 + (np.hypot(X - 408, (Y - 190) * 0.8) / 72) ** 2) + 0.10
Lf = 0.42 * np.exp(-((X - 240) / 50) ** 2 - ((Y - 178) / 32) ** 2)   # a glow from the far temple
light = Lw[..., None] * np.array([1.18, 0.80, 0.46]) + Lc[..., None] * np.array([0.42, 0.88, 1.05]) + Lf[..., None] * np.array([1.0, 0.82, 0.5]) + np.array([0.15, 0.14, 0.17])
img = col * (lit * (1 - 0.28 * far))[..., None] * light
img *= (1 - 0.35 * np.exp(-((X - 240) / 95) ** 2 - ((Y - 110) / 90) ** 2))[..., None]   # keep the menu's place calm
bay = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 - 0.47
img = np.clip(img, 0, 1) ** 0.88; base = Image.fromarray((img * 255).astype(np.uint8)).quantize(44, method=Image.Quantize.MEDIANCUT, kmeans=3)
dith = Image.fromarray((np.clip(img + np.tile(bay, (H // 4 + 1, W // 4))[:H, :W, None] * 0.045, 0, 1) * 255).astype(np.uint8)).quantize(palette=base, dither=Image.Dither.NONE)
img = np.array(dith.convert("RGB")) / 255
for x, y, s in fires:
    for k, c in ((1.0, "e8893a"), (0.66, "f0dc8a"), (0.34, "fff6d8")):
        v = (y - Y) / (30 * s * (0.45 + 0.55 * k)); m = (v > -0.05) & (v < 1) & (abs(X - x - 2.5 * s * np.sin(Y / 4.0)) < 12 * s * k * np.sqrt(np.clip(v + 0.15, 0, 1)) * (1 - v) * 1.9); img[m] = np.array(rgb(c)) / 255
    for _ in range(9): q = (int(y - g.uniform(28, 75) * s), int(x + g.normal(0, 13) * s)); img[q] = np.array(rgb("e8893a")) / 255
Image.fromarray((img * 255).round().astype(np.uint8)).save(f"{out}/ui/title_bg.png")
