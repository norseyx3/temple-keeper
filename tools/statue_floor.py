"""Texture pass for Hya's marble Statue floor (v0.4.219): white marble with grey veins and a
green inlay line with corner squares. Fill (inside the room) = the same marble with the inlay
painted out, veins carried through, so the inlay only runs round the room's outline.
Run: python3 tools/statue_floor.py SRC.png"""
import sys
from PIL import Image
exec(open(__file__.replace("statue_floor.py", "make_marble.py")).read().split("W = 32")[0])
src = Image.open(sys.argv[1]).convert("RGBA")
MARBLE, VEIN = (213, 211, 193), (185, 181, 155)
INLAY = {(161, 185, 167), (111, 183, 171)}
OUT = "art/tiles/"

# Soft clouding in the marble only; veins and inlay stay crisp.
n4, n2 = noise(32, 32, 61, 4), noise(32, 32, 62, 2)
sp = src.load()
for y in range(32):
    for x in range(32):
        c = sp[x, y][:3]
        if c != MARBLE:
            continue
        v = n4[y][x] * 0.6 + n2[y][x] * 0.4
        k = 0.97 if v < 0.36 else (1.02 if v > 0.66 else 1.0)
        sp[x, y] = tuple(min(255, round(ch * k)) for ch in c) + (255,)
src.save(OUT + "room_statue.png")

fill = src.copy()
fp = fill.load()
for y in range(32):
    for x in range(32):
        if sp[x, y][:3] not in INLAY:
            continue
        # A vein crossing the inlay carries on through it; elsewhere plain marble.
        near = [sp[(x + dx) % 32, (y + dy) % 32][:3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
        veins = sum(1 for n in near if n == VEIN)
        fp[x, y] = (VEIN if veins >= 2 else MARBLE) + (255,)
fill.save(OUT + "room_statue_fill.png")
