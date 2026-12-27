"""Texture pass for Hya's Archery Range floor (v0.4.219): green turf, white lane lines with
yellow/orange distance markers, 3 px dark green frame. Claude's changes: the turf gets short
grass blades; lane lines are spaced evenly every 8 px (wider lanes, less stripy) and run the full tile height, so lanes carry
on from tile to tile (markers mid-tile act as distance marks); chalk lines get a little wear.
Fill (inside the room) is the same without the frame.
Run: python3 tools/range_floor.py SRC.png"""
import sys, random
from PIL import Image
exec(open(__file__.replace("range_floor.py", "make_marble.py")).read().split("W = 32")[0])
src = Image.open(sys.argv[1]).convert("RGBA")
sp = src.load()
TURF = (55, 94, 61)
CHALK = (213, 211, 193)
MARK_A, MARK_B = (209, 199, 132), (187, 139, 76)
OUT = "art/tiles/"
rnd = random.Random(71)
n4 = noise(32, 32, 73, 4)

fill = Image.new("RGBA", (32, 32))
fp = fill.load()
for y in range(32):
    for x in range(32):
        v = n4[y][x]
        k = 0.92 if v < 0.33 else (1.07 if v > 0.67 else 1.0)
        fp[x, y] = tuple(round(c * k) for c in TURF) + (255,)
# Grass blades: short 2 px vertical strokes, a bit darker or lighter.
for _ in range(70):
    x, y = rnd.randrange(32), rnd.randrange(32)
    k = rnd.choice([0.82, 0.86, 1.14, 1.2])
    for dy in (0, 1):
        c = fp[x, (y + dy) % 32][:3]
        fp[x, (y + dy) % 32] = tuple(min(255, round(ch * k)) for ch in c) + (255,)
# Lane lines every 4 px, full height, worn chalk; markers on rows 16-17.
for x in range(3, 32, 8):
    for y in range(32):
        if y == 16:
            c = MARK_A
        elif y == 17:
            c = MARK_B
        else:
            c = CHALK if rnd.random() > 0.12 else tuple((a + b) // 2 for a, b in zip(CHALK, TURF))
        fp[x, y] = c + (255,)
fill.save(OUT + "room_range_fill.png")

framed = fill.copy()
bp = framed.load()
for y in range(32):
    for x in range(32):
        d = min(x, y, 31 - x, 31 - y)
        if d < 3:
            bp[x, y] = sp[d, 16] if d < 3 else bp[x, y]
framed.save(OUT + "room_range.png")
