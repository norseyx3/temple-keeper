"""Lift an emblem off a floor tile (Hya, v0.4.168): the emblem's pixels are drawn H px higher and
leave a dark shadow where they stood, so it looks raised. Works on 32x32 or 96x96 tiles.
Usage: python3 tools/raise_emblem.py FILE H "r,g,b;r,g,b;..." [x0,y0,x1,y1 [only]]
The box is left alone, or with "only", it is the one place that gets raised."""
import sys
from PIL import Image
path, h = sys.argv[1], int(sys.argv[2])
cols = {tuple(int(v) for v in c.split(",")) for c in sys.argv[3].split(";")}
skip = tuple(int(v) for v in sys.argv[4].split(",")) if len(sys.argv) > 4 else None
only = len(sys.argv) > 5 and sys.argv[5] == "only"
src = Image.open(path).convert("RGBA"); sp = src.load(); W, H = src.size
def skipped(x, y):
    inside = bool(skip) and skip[0] <= x < skip[2] and skip[1] <= y < skip[3]
    return (not inside) if only else inside
def shade(c, k):
    return tuple(max(0, min(255, round(v * k))) for v in c[:3]) + (255,)
em = {(x, y): sp[x, y] for y in range(H) for x in range(W) if sp[x, y][:3] in cols and not skipped(x, y)}
base = src.copy(); bp = base.load()
for (x, y) in em:   # the floor under the emblem: carried in from the left of each run
    k = x
    while (k % W, y) in em:
        k -= 1
    bp[x, y] = sp[k % W, y]
out = base.copy(); op = out.load()
for (x, y) in em:   # shadow where it stood
    op[x, y] = shade(bp[x, y], 0.6)
    if h >= 2:
        q = ((x + 1) % W, y)
        if q not in em and not skipped(*q):
            op[q] = shade(bp[q], 0.8)
for (x, y), c in em.items():   # the emblem, lifted
    op[x, (y - h) % H] = c
out.save(path)
