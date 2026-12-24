"""The brawler's own sparkle and flash, in the shared effects' greys (white middle, grey edge). python3 tools/sparks.py"""
import os
import numpy as np
from PIL import Image
OUT = os.path.join(os.path.dirname(__file__), "..", "art", "effects"); S = 1024

def star(tips, near, power):   # tips: [(angle, length)]; sides drawn in, fat in the middle
    y, x = np.mgrid[0:S, 0:S]; x = (x + 0.5) / S * 2 - 1; y = (y + 0.5) / S * 2 - 1
    r = np.hypot(x, y); a = np.arctan2(y, x); inside = np.zeros((S, S)) - 9.0
    for t, l in tips:
        d = np.abs((a - t + np.pi) % (2 * np.pi) - np.pi); u = np.clip(r / l, 0, 1)
        inside = np.maximum(inside, near * (1 - u) ** power - r * np.sin(np.minimum(d, np.pi / 2)) - np.where(d > np.pi / 2, 9, 0) - np.where(r > l, 9, 0))
    return np.maximum(inside, near * 0.95 - r)

def save(name, f, rim, dark=0.0):
    v = np.where(f > rim, 1.0, 0.72); 
    if dark: v = np.where(f > dark, v, 0.45)
    im = Image.fromarray(np.stack([v * 255] * 3 + [(f > 0) * 255.0], -1).astype("uint8")).convert("RGBa").resize((256, 256), Image.LANCZOS).convert("RGBA"); im.save(os.path.join(OUT, name + ".png"))

q = np.pi / 2
save("fx_star", star([(k * q, 0.95 if k % 2 else 0.72) for k in range(4)], 0.27, 2.0), 0.055)
save("fx_flash", star([(k * 2 * np.pi / 7 + 0.2 * np.sin(k * 2.3), [0.95, 0.66, 0.84, 0.6, 0.9, 0.7, 0.78][k]) for k in range(7)], 0.36, 1.7), 0.08, 0.03)
