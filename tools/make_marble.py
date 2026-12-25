"""Pixel marble for the Pilgrim Gate building (v0.4.163).
gate_marble.png: 32x32 seamless warm marble with soft veins and grit, matched to gate_floor.
gate_column.png: 32x32 fluted column skin (vertical grooves), same palette."""
import random, math
from PIL import Image
# Colours taken from Hya's zeus_wall_side.png so the Gate matches the temple walls.
PAL = [(62, 59, 49), (82, 74, 61), (113, 106, 83), (145, 141, 113), (165, 161, 134), (185, 181, 155)]
def noise(w, h, seed, cell):
    rnd = random.Random(seed)
    gw, gh = w // cell, h // cell
    g = [[rnd.random() for _ in range(gw)] for _ in range(gh)]
    out = [[0.0] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            fx, fy = x / cell, y / cell
            x0, y0 = int(fx) % gw, int(fy) % gh
            x1, y1 = (x0 + 1) % gw, (y0 + 1) % gh
            tx, ty = fx - int(fx), fy - int(fy)
            tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
            a = g[y0][x0] * (1 - tx) + g[y0][x1] * tx
            b = g[y1][x0] * (1 - tx) + g[y1][x1] * tx
            out[y][x] = a * (1 - ty) + b * ty
    return out
W = 32
n8, n4, n2 = noise(W, W, 3, 8), noise(W, W, 7, 4), noise(W, W, 9, 2)
def shade(x, y):
    v = n8[y][x] * 0.5 + n4[y][x] * 0.3 + n2[y][x] * 0.2
    return v
marble = Image.new("RGB", (W, W)); mp = marble.load()
for y in range(W):
    for x in range(W):
        v = shade(x, y)
        i = 4 + (1 if v > 0.66 else 0) - (1 if v < 0.42 else 0) - (1 if v < 0.3 else 0)
        # a diagonal vein that wraps (seamless): distance to a wavy line
        t = (x + y + 4 * math.sin(2 * math.pi * x / W)) % 32
        if t < 0.9 and n4[y][x] > 0.35:
            i = 2
        elif t < 1.8 and n4[y][x] > 0.5:
            i = min(i, 3)
        mp[x, y] = PAL[max(0, min(5, i))]
marble.save("art/tiles/gate_marble.png")
col = Image.new("RGB", (W, W)); cp = col.load()
for y in range(W):
    for x in range(W):
        f = x % 8                     # four flutes across the tile
        base = [0, 2, 3, 5, 5, 4, 3, 1][f]   # like the wall's columns: dark groove, lit ridge   # groove dark at one edge, lit ridge, falling off
        v = shade(x, y)
        i = base + (1 if v > 0.7 and base < 5 else 0) - (1 if v < 0.3 and base > 0 else 0)
        cp[x, y] = PAL[max(0, min(5, i))]
col.save("art/tiles/gate_column.png")
# prop_grit.png: a light grey pixel grit. Plain-coloured props multiply their colour by it,
# so beds, trees, targets and thrones get the same worn pixel texture as the tiles.
GRIT = [(196, 196, 196), (216, 216, 216), (234, 234, 234), (250, 250, 250)]
g = Image.new("RGB", (W, W)); gp = g.load()
m4, m2 = noise(W, W, 41, 4), noise(W, W, 43, 2)
for y in range(W):
    for x in range(W):
        v = m4[y][x] * 0.55 + m2[y][x] * 0.45
        gp[x, y] = GRIT[0 if v < 0.3 else (1 if v < 0.45 else (2 if v < 0.65 else 3))]
g.save("art/tiles/prop_grit.png")
