"""Pixel art stand-ins for Temple Keeper, in the colours of Cinthia's own tiles. python3 pixel.py TILES_FOLDER OUT
Trap floors start from the plain stone of zeus_floor.png. Icons and frames are drawn below, letter by letter."""
import sys, os
import numpy as np
from PIL import Image
tiles, out = sys.argv[1:3]
for d in ("tiles", "ui/icons"): os.makedirs(f"{out}/{d}", exist_ok=True)
P = {"w": "ebe6c8", "m": "b9b59b", "n": "918d71", "t": "716a53", "k": "3e3b31", "K": "25211f", "g": "cdb75f", "y": "f0dc8a", "o": "bb8b4c", "b": "7a5230", "r": "9c482e", "R": "65312b", "l": "4a9fb0", "L": "2c5f78",
     "c": "9fd8d6", "v": "5a8f3c", "V": "35602c", "e": "5a3b28", "f": "e8893a", "x": "14100f"}
rgb = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); C = {k: rgb(v) for k, v in P.items()}
rng = np.random.default_rng(7)

# ---- trap floors
def floor():   # a stone slab with no emblem: her marble colours, her grout, one frame
    a = Image.new("RGB", (32, 32), C["t"]); p = a.load()
    for y0, x0 in ((2, 2), (2, 17), (17, 2), (17, 17)):
        for y in range(13):
            for x in range(13): p[x0 + x, y0 + y] = C["n"] if (y in (0, 12) or x in (0, 12)) else rgb("a5a186")
    for _ in range(26):
        x, y = rng.integers(3, 28, 2); 
        if p[int(x), int(y)] == rgb("a5a186"): p[int(x), int(y)] = C["n"]; p[int(x) + 1, int(y)] = C["n"] if p[int(x) + 1, int(y)] == rgb("a5a186") else p[int(x) + 1, int(y)]
    return a
def ring(p, r0, r1, c, cx=15.5, cy=15.5):
    for y in range(32):
        for x in range(32):
            if r0 <= np.hypot(x - cx, y - cy) < r1: p[x, y] = C[c]
def spikes():
    a = floor(); p = a.load()
    for y in range(5, 27):
        for x in range(5, 27):
            e = min(x - 5, y - 5, 26 - x, 26 - y); p[x, y] = C["b"] if e == 0 else C["o"] if e == 1 else C["b"] if e == 2 else (C["o"] if (x - 5) % 5 == 0 or (y - 5) % 5 == 0 else C["K"])
    for c in ((6, 6), (25, 6), (6, 25), (25, 25)): p[c] = C["y"]
    for y in range(8, 24):
        for x in range(8, 24):
            if (x - 5) % 5 == 2 and (y - 5) % 5 == 2: p[x, y] = C["m"]; p[x, y + 1] = C["t"]
    return a
def fire():
    a = floor(); p = a.load()
    for y in range(32):
        for x in range(32):
            r = np.hypot(x - 15.5, y - 15.5) + rng.uniform(-1.6, 1.6)
            if r < 14: q = p[x, y]; k = 0.42 if r < 10.5 else 0.70; p[x, y] = tuple(int(v * k) for v in q)
    ring(p, 5, 8, "b"); ring(p, 5.6, 7.2, "o"); ring(p, 0, 5, "K")
    for x in range(11, 21, 3):
        for y in range(11, 21):
            if np.hypot(x - 15.5, y - 15.5) < 5: p[x, y] = C["o"]; p[x + 1, y] = C["r"] if y % 3 else C["f"]
    for q in ((15, 9), (16, 9), (15, 22), (16, 22), (9, 15), (9, 16), (22, 15), (22, 16)): p[q] = C["y"]
    return a
def gaze():
    a = floor(); p = a.load(); body = {}
    for i in range(420):   # one snake, biting its tail
        t = i / 420 * 2 * np.pi - 1.1; r = 11 + 0.9 * np.sin(t * 8); x, y = 15.5 + np.cos(t) * r, 15.5 + np.sin(t) * r
        if t > 4.75: continue
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1): body.setdefault((round(x + ox), round(y + oy)), "V")
        body[(round(x), round(y))] = "v" if int(i / 9) % 3 else "g"
    for q in body:
        for o in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            z = (q[0] + o[0], q[1] + o[1])
            if z not in body and 1 <= z[0] < 31 and 1 <= z[1] < 31: p[z] = C["t"]
    for q, c in body.items(): p[q] = C[c]
    h = (15 + round(np.cos(-1.1) * 11), 15 + round(np.sin(-1.1) * 11))
    for ox in range(-2, 3):
        for oy in range(-2, 3):
            if abs(ox) + abs(oy) < 4: p[h[0] + ox, h[1] + oy] = C["v"]
    p[h[0] - 1, h[1] - 1] = C["y"]; p[h[0] + 1, h[1]] = C["y"]
    ring(p, 0, 6, "t"); ring(p, 0, 5, "n"); ring(p, 3.4, 4.2, "t"); return a
def boulder():
    a = floor(); p = a.load()
    for x in range(32):
        for y in range(8, 24):
            e = min(y - 8, 23 - y); p[x, y] = C["m"] if e == 0 and y > 16 else C["t"] if e == 0 else C["t"] if e == 1 else C["k"] if e < 4 else rgb("524a3d")
    for x in range(32):
        for y in range(12, 20):
            if (x * 7 + y * 5) % 13 == 0: p[x, y] = C["k"]
    for k in (2, 13, 24):   # worn arrows show which way it rolls
        for i in range(4): p[k + i, 12 + i] = C["o"]; p[k + i, 19 - i] = C["o"]; p[k + i + 1, 12 + i] = C["b"]; p[k + i + 1, 19 - i] = C["b"]
    return a
for n, f in (("trap_spikes", spikes), ("trap_fire", fire), ("trap_gaze", gaze), ("trap_boulder", boulder)): f().save(f"{out}/tiles/{n}.png")

# ---- effects: the bolt (32 x 256, see-through) and statue stone (32 x 32, repeats)
os.makedirs(f"{out}/effects", exist_ok=True)
def bolt():
    a = Image.new("RGBA", (32, 256)); p = a.load(); g = np.random.default_rng(4); x = 16.0; cells = {}
    def run(x, y, end, wide, slope):
        while y < end:
            n = int(g.integers(7, 17)); s = slope * g.uniform(0.35, 1.0); slope = -slope
            if not 5 < x + s * n < 26: s = -s
            for _ in range(n):
                if y >= end: break
                for k in range(-wide, wide + 1): cells[(int(round(x)) + k, y)] = max(cells.get((int(round(x)) + k, y), 0), 3 if k == 0 else 2)
                x += s; y += 1
            if wide and g.random() < 0.55 and y < end - 30: run(x, y, y + int(g.integers(12, 26)), 0, g.choice([-1, 1]) * 0.9)
    run(x, 0, 256, 1, 0.7)
    for (cx, cy), v in list(cells.items()):
        for ox in (-1, 0, 1):
            q = (cx + ox, cy)
            if q not in cells: cells[q] = 1
    for (cx, cy), v in cells.items():
        if 0 <= cx < 32 and 0 <= cy < 256: p[cx, cy] = {1: C["c"] + (150,), 2: C["y"] + (255,), 3: (255, 252, 236, 255)}[v]
    return a
def stone_():
    a = Image.new("RGB", (32, 32)); p = a.load(); g = np.random.default_rng(9); f = np.fft.rfft2(g.standard_normal((32, 32))); k = np.fft.fftfreq(32)[:, None] ** 2 + np.fft.rfftfreq(32)[None] ** 2
    v = np.fft.irfft2(f * np.exp(-k * 90), s=(32, 32)); v = (v - v.mean()) / v.std()
    for y in range(32):
        for x in range(32): p[x, y] = rgb("918d71") if v[y, x] < -1.1 else rgb("a5a186") if v[y, x] < 0.1 else C["m"] if v[y, x] < 1.5 else rgb("c6c2a9")
    return a
bolt().save(f"{out}/effects/lightning.png"); stone_().save(f"{out}/effects/stone.png")

# ---- icons: up to 14 x 14, the dark outline is added round them
ICONS = {}
for block in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "icons.txt")).read().split("\n\n"):
    l = block.strip("\n").split("\n"); ICONS[l[0].strip()] = l[1:]
for n, rows in ICONS.items():
    a = Image.new("RGBA", (16, 16)); p = a.load(); w = max(map(len, rows)); x0 = (16 - w) // 2; y0 = (16 - len(rows)) // 2
    assert w <= 14 and len(rows) <= 14, (n, w, len(rows))
    on = {(x0 + x, y0 + y): C[c] for y, r in enumerate(rows) for x, c in enumerate(r) if c != "."}
    for (x, y) in on:
        for o in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            if (x + o[0], y + o[1]) not in on: p[x + o[0], y + o[1]] = C["x"] + (255,)
    for q, c in on.items(): p[q] = c + (255,)
    a.save(f"{out}/ui/icons/{n}.png")

# ---- frames: the outer 6 pixels stay as drawn, the middle stretches
def frame(w, h, mid, edge="obK", stud="y", light=None, b=6):
    a = Image.new("RGBA", (w, h), rgb(mid) + (255,)); p = a.load()
    for y in range(h):
        for x in range(w):
            e = min(x, y, w - 1 - x, h - 1 - y)
            if e == 0: p[x, y] = C["x"] + (255,)
            elif e == 1: p[x, y] = C[edge[0]] + (255,)
            elif e == 2: p[x, y] = C[edge[1]] + (255,)
            elif e == 3: p[x, y] = C[edge[2]] + (255,)
    if stud:
        for x in (2, w - 3):
            for y in (2, h - 3):
                for ox in (-1, 0, 1):
                    for oy in (-1, 0, 1): p[x + ox, y + oy] = C["o" if ox or oy else stud] + (255,)
    if light:
        for x in range(4, w - 4): p[x, 4] = rgb(light) + (255,)
    for q in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)): p[q] = (0, 0, 0, 0)
    return a
UI = {"panel": frame(24, 24, "1c1a18"), "tooltip": frame(24, 24, "1c1a18", "nkK", None), "frame": frame(24, 24, "1c1a18"),
      "button": frame(24, 16, "3a332a", "obK", None, "4a4234"), "button_hover": frame(24, 16, "4d4433", "yoK", None, "645940"), "button_pressed": frame(24, 16, "2c5f78", "ygK", None, "24506a"), "button_disabled": frame(24, 16, "25221f", "tkK", None),
      "tab": frame(24, 16, "4d4433", "gbK", None, "645940"), "tab_off": frame(24, 16, "25221f", "tkK", None), "tab_hover": frame(24, 16, "3a332a", "obK", None)}
for n, a in UI.items(): a.save(f"{out}/ui/{n}.png")
for n, on in (("check_off", 0), ("check_on", 1)):
    a = frame(16, 16, "25221f", "obK", None); p = a.load()
    if on:
        for x, y in ((4, 8), (5, 9), (6, 10), (7, 9), (8, 8), (9, 7), (10, 6), (11, 5)): p[x, y] = C["y"] + (255,); p[x, y - 1] = C["g"] + (255,)
    a.save(f"{out}/ui/{n}.png")
def bar(a_, b_, c_):
    a = Image.new("RGBA", (16, 8), rgb(b_) + (255,)); p = a.load()
    for x in range(16): p[x, 0] = p[x, 7] = C["x"] + (255,); p[x, 1] = rgb(a_) + (255,); p[x, 6] = rgb(c_) + (255,)
    for y in range(8): p[0, y] = p[15, y] = C["x"] + (255,)
    return a
bar("14100f", "25211f", "3e3b31").save(f"{out}/ui/bar.png"); bar("f0dc8a", "cdb75f", "bb8b4c").save(f"{out}/ui/bar_fill.png")
