"""Texture pass for Hya's Penitentiary floor (v0.4.217): cobblestones with a 2 px dark frame.
The fill (used inside the room) drops the frame and carries the stones across the tile edges,
so cobbles line up from tile to tile; each stone gets its own slight shade, plus fine grit.
Run: python3 tools/prison_floor.py SRC.png"""
import sys, random
from PIL import Image
exec(open(__file__.replace("prison_floor.py", "make_marble.py")).read().split("W = 32")[0])
src = Image.open(sys.argv[1]).convert("RGBA")
sp = src.load()
FRAME = sp[0, 0]
STONE = (82, 74, 61, 255)
MORTAR = (62, 59, 49, 255)
OUT = "art/tiles/"

# Fill: stretch the inner 28x28 out to the edge by repeating its outer rows and columns.
fill = Image.new("RGBA", (32, 32))
fp = fill.load()
for y in range(32):
    for x in range(32):
        fp[x, y] = sp[min(29, max(2, x)), min(29, max(2, y))]
# Across a tile edge, stone meeting stone joins into one cobble; anything else becomes mortar,
# so no straight seam line shows. Shadow pixels aren't stretched into stripes.
SHADOW = (37, 33, 31, 255)
for i in range(32):
    for a, b, cells in (((31, i), (0, i), [(30, i), (31, i), (0, i), (1, i)]),
                        ((i, 31), (i, 0), [(i, 30), (i, 31), (i, 0), (i, 1)])):
        both = fp[a] == STONE and fp[b] == STONE
        for c in cells:
            if fp[c] == SHADOW or not both and fp[c] == STONE:
                fp[c] = MORTAR

# Each cobble (stone region, wrapping across edges) gets its own shade.
rnd = random.Random(53)
seen = set()
for y in range(32):
    for x in range(32):
        if (x, y) in seen or fp[x, y] != STONE:
            continue
        k = 1 + rnd.uniform(-0.09, 0.09)
        todo = [(x, y)]
        seen.add((x, y))
        cells = []
        while todo:
            cx, cy = todo.pop()
            cells.append((cx, cy))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = ((cx + dx) % 32, (cy + dy) % 32)
                if n not in seen and fp[n] == STONE:
                    seen.add(n)
                    todo.append(n)
        for c in cells:
            fp[c] = tuple(max(0, min(255, round(ch * k))) for ch in STONE[:3]) + (255,)

# Fine grit over everything, then a 1 px highlight on each stone's top-left for a rounded look.
n4, n2 = noise(32, 32, 55, 4), noise(32, 32, 56, 2)
stone = {c for c in seen}
for y in range(32):
    for x in range(32):
        c = fp[x, y][:3]
        v = n4[y][x] * 0.55 + n2[y][x] * 0.45
        k = 0.95 if v < 0.36 else (1.05 if v > 0.64 else 1.0)
        if (x, y) in stone and (((x - 1) % 32, y) not in stone or (x, (y - 1) % 32) not in stone):
            k *= 1.1
        fp[x, y] = tuple(max(0, min(255, round(ch * k))) for ch in c) + (255,)
fill.save(OUT + "room_prison_fill.png")

# Framed tile: the fill with Hya's 2 px frame on all four sides.
framed = fill.copy()
bp = framed.load()
for y in range(32):
    for x in range(32):
        if x < 2 or y < 2 or x > 29 or y > 29:
            bp[x, y] = FRAME
framed.save(OUT + "room_prison.png")
