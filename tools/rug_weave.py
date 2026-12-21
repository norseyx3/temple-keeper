"""Woven-rug texture for a flat room tile (Hya's dormitory, v0.4.169): the field gets a
tight weave (alternating light and dark threads), soft clumps of wear, and the gold key
pattern a little thread grain. Seamless. Usage: python3 tools/rug_weave.py IN OUT SEED"""
import sys
from PIL import Image
exec(open(__file__.replace("rug_weave.py", "make_marble.py")).read().split("W = 32")[0])
src, dst, seed = sys.argv[1], sys.argv[2], int(sys.argv[3])
im = Image.open(src).convert("RGBA"); px = im.load(); W, H = im.size
FIELD = (143, 100, 67)
GOLD = (205, 183, 95)
n4, n2 = noise(W, H, seed, 4), noise(W, H, seed + 5, 2)
def tint(c, k):
    return tuple(max(0, min(255, round(v * k))) for v in c[:3]) + (255,)
for y in range(H):
    for x in range(W):
        c = px[x, y][:3]
        wear = n4[y][x] * 0.6 + n2[y][x] * 0.4
        if c == FIELD:
            k = 1.0
            if (x + y) % 2 == 0: k += 0.06          # over/under threads
            if y % 4 == 0: k -= 0.07                # weft rows
            if wear < 0.35: k -= 0.08               # worn, darker patches
            elif wear > 0.66: k += 0.06
            px[x, y] = tint(FIELD, k)
        elif c == GOLD:
            k = 1.0 - (0.07 if (x + y) % 2 else 0.0) - (0.06 if wear < 0.35 else 0.0)
            px[x, y] = tint(GOLD, k)
im.save(dst)
