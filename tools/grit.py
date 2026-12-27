import sys, random
from PIL import Image
# Dirt-style grit for the grey stone: each grey pixel moves one shade up or down its own
# family (dark grout or light stone) in small clumps. Noise wraps, so tiles stay seamless.
FAMILIES = [
    [(31, 28, 26), (37, 33, 31), (45, 40, 36), (52, 47, 42)],          # grout
    [(55, 52, 44), (62, 59, 49), (72, 66, 55), (82, 74, 61), (92, 84, 69)],  # stone
    [(26, 21, 21), (31, 25, 25), (37, 33, 31), (42, 38, 35)],           # bedrock
]
def noise(w, h, seed, cell):
    rnd = random.Random(seed)
    gw, gh = max(1, w // cell), max(1, h // cell)
    g = [[rnd.random() for _ in range(gw)] for _ in range(gh)]
    out = [[0.0] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            fx, fy = x / cell, y / cell
            x0, y0 = int(fx) % gw, int(fy) % gh
            x1, y1 = (x0 + 1) % gw, (y0 + 1) % gh
            tx, ty = fx - int(fx), fy - int(fy)
            a = g[y0][x0] * (1 - tx) + g[y0][x1] * tx
            b = g[y1][x0] * (1 - tx) + g[y1][x1] * tx
            out[y][x] = a * (1 - ty) + b * ty
    return out
path, seed, bedrock = sys.argv[1], int(sys.argv[2]), sys.argv[3] == "1"
im = Image.open(path).convert("RGBA")
w, h = im.size
px = im.load()
n1, n2 = noise(w, h, seed, 4), noise(w, h, seed + 11, 2)
fams = [FAMILIES[2]] if bedrock else FAMILIES[:2]
for y in range(h):
    for x in range(w):
        c = px[x, y][:3]
        for fam in fams:
            if c in fam:
                i = fam.index(c)
                v = n1[y][x] * 0.55 + n2[y][x] * 0.45
                step = -1 if v < 0.40 else (1 if v > 0.62 else 0)
                px[x, y] = fam[max(0, min(len(fam) - 1, i + step))] + (255,)
                break
im.save(path)
