"""Grit for a floor PNG (v0.4.163): every pixel darker than the glow shifts 10% lighter or darker
in small clumps, so flat colours read as worn stone. Noise wraps, so tiles stay seamless.
Usage: python3 tools/floor_grit.py art/tiles/gate_floor.png SEED"""
import sys
from PIL import Image
src = open(__file__.replace("floor_grit.py", "make_marble.py")).read().split("W = 32")[0]
exec(src)
path, seed = sys.argv[1], int(sys.argv[2])
im = Image.open(path).convert("RGBA"); px = im.load(); W, H = im.size
n1, n2 = noise(W, H, seed, 4), noise(W, H, seed + 12, 2)
for y in range(H):
    for x in range(W):
        r, g, b, a = px[x, y]
        if 0.3 * r + 0.59 * g + 0.11 * b > 185:
            continue   # keep the glowing centre clean
        v = n1[y][x] * 0.55 + n2[y][x] * 0.45
        k = 0.9 if v < 0.38 else (1.1 if v > 0.64 else 1.0)
        px[x, y] = tuple(max(0, min(255, round(c * k))) for c in (r, g, b)) + (a,)
im.save(path)
