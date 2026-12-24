"""Contact sheet and colour check. python3 sheet.py FOLDER OUT.jpg [names]"""
import sys, glob, os, colorsys
import numpy as np
from PIL import Image, ImageDraw
d, out = sys.argv[1:3]; ns = sys.argv[3:] or sorted(os.path.basename(f)[:-4] for f in glob.glob(d + "/*.png") if not f[:-4].endswith(("_n", "_orm")))
S = 380; C = 5; im = Image.new("RGB", (C * S, -(-len(ns) // C) * (S + 18)), "white"); dr = ImageDraw.Draw(im)
for i, n in enumerate(ns):
    a = Image.open(f"{d}/{n}.png").convert("RGB"); x, y = i % C * S, i // C * (S + 18)
    m = np.asarray(a, float).mean((0, 1)) / 255; v = max(m); s = (v - min(m)) / v; seam = np.asarray(a, float); e = lambda p, q, r: np.abs(p - q).mean() / (np.abs(q - r).mean() + 0.5)
    w = e(seam[:, 0], seam[:, -1], seam[:, -2]); h = e(seam[0], seam[-1], seam[-2])
    a = a.resize((S - 4, (S - 4) * a.height // a.width)); im.paste(a, (x, y + 16)); dr.text((x + 3, y + 2), f"{n}  v{v:.2f} s{s:.2f}  seam {w:.1f} {h:.1f}", fill="black")
im.save(out, quality=88)
