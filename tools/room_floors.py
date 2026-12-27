"""Texture pass for Hya's room floors (v0.4.176) and the plain fills the game uses inside framed
rooms (grove, barracks), so their borders only run round the room's outline.
Run: python3 tools/room_floors.py SRC_DIR  (expects treasury/grove/shrine/barracks.png there)"""
import sys, random
from PIL import Image
exec(open(__file__.replace("room_floors.py", "make_marble.py")).read().split("W = 32")[0])
D = sys.argv[1]
OUT = "art/tiles/"

def grit(im, seed, amount, keep=()):
    px = im.load(); W, H = im.size
    n4, n2 = noise(W, H, seed, 4), noise(W, H, seed + 7, 2)
    for y in range(H):
        for x in range(W):
            c = px[x, y][:3]
            if c in keep:
                continue
            v = n4[y][x] * 0.55 + n2[y][x] * 0.45
            k = 1 - amount if v < 0.36 else (1 + amount if v > 0.64 else 1.0)
            px[x, y] = tuple(max(0, min(255, round(ch * k))) for ch in c) + (255,)
    return im

# Treasury: checks keep their shapes; a little wear, and the dark checks get a faint warm sheen.
t = Image.open(D + "/treasury.png").convert("RGBA")
tp = t.load()
for y in range(32):
    for x in range(32):
        if tp[x, y][:3] == (37, 40, 45) and (x + 2 * y) % 7 == 0:
            tp[x, y] = (48, 47, 46, 255)
grit(t, 31, 0.07).save(OUT + "room_treasury.png")

# Shrine: mosaic, subtle grain only (keep the thin blue lines crisp).
s = Image.open(D + "/shrine.png").convert("RGBA")
grit(s, 33, 0.05, keep={(83, 151, 153)}).save(OUT + "room_shrine.png")

# Grove: grass border, dirt with a tree pit. Fill = same dirt and pit, grass painted out.
g = grit(Image.open(D + "/grove.png").convert("RGBA"), 35, 0.08, keep={(97, 61, 45)})
g.save(OUT + "room_grove.png")
gp = g.load(); fill = g.copy(); fp = fill.load()
n4 = noise(32, 32, 37, 4)
DIRT = [(129, 90, 60), (143, 100, 67), (156, 110, 74)]
for y in range(32):
    for x in range(32):
        r, gg, b = gp[x, y][:3]
        if gg > r:   # grass
            v = n4[y][x]
            fp[x, y] = DIRT[0 if v < 0.36 else (2 if v > 0.64 else 1)] + (255,)
fill.save(OUT + "room_grove_fill.png")

# Barracks: a 3 px frame round packed sand. Fill = the sand with speckles everywhere.
b = grit(Image.open(D + "/barracks.png").convert("RGBA"), 39, 0.05, keep={(130, 76, 53), (187, 139, 76), (205, 183, 95)})
b.save(OUT + "room_barracks.png")
bp = b.load(); bf = b.copy(); bfp = bf.load()
rnd = random.Random(41)
for y in range(32):
    for x in range(32):
        if x < 3 or y < 3 or x > 28 or y > 28:
            sx, sy = rnd.randint(4, 27), rnd.randint(4, 27)
            bfp[x, y] = bp[sx, sy]
bf.save(OUT + "room_barracks_fill.png")
