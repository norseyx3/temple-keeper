#!/usr/bin/env python3
"""tools/sheet.py out.jpg a b c ...   shots/*.png side by side"""
import sys
from PIL import Image
n = sys.argv[2:]; w, h = 960, 540
o = Image.new("RGB", (w * 2, h * ((len(n) + 1) // 2)))
for i, f in enumerate(n):
    o.paste(Image.open(f"shots/{f}.png").convert("RGB").resize((w, h)), (i % 2 * w, i // 2 * h))
o.save(sys.argv[1])
