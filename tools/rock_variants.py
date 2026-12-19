import sys
from PIL import Image
# Rebuilds rock variants on a new base: keeps only each old variant's oddity pixels
# (moss, roots, cracks: anything not in the grey stone families) on top of the new base.
GREY = {(31, 28, 26), (37, 33, 31), (45, 40, 36), (52, 47, 42), (55, 52, 44), (62, 59, 49), (72, 66, 55), (82, 74, 61), (92, 84, 69)}
base, old, out = sys.argv[1:4]
b = Image.open(base).convert("RGBA")
o = Image.open(old).convert("RGBA")
bp, op = b.load(), o.load()
for y in range(b.height):
    for x in range(b.width):
        if op[x, y][:3] not in GREY:
            bp[x, y] = op[x, y]
b.save(out)
