"""Paints the trim bands, one per culture, in greys to tint. python3 bands.py OUT   Each covers 4 metres across and 1 up, and repeats across only."""
import sys, os, zlib
from brush import *
from surfaces import GREY
W, H = 1024, 256; ALL = {}
def band(f): ALL[f.__name__] = f; return f
def line(d, s, pts, wide):   # a thick line that also shows at the far side
    for o in (-W, 0, W):
        q = [((x + o) * s, y * s) for x, y in pts]; d.line(q, fill=255, width=int(wide * s), joint="curve")
        for x, y in (q[0], q[-1]): d.rectangle([x - wide * s / 2, y - wide * s / 2, x + wide * s / 2, y + wide * s / 2], fill=255) if wide < 0 else d.ellipse([x - wide * s / 2, y - wide * s / 2, x + wide * s / 2, y + wide * s / 2], fill=255)
def shape(d, s, pts, fill=255):
    for o in (-W, 0, W): d.polygon([((x + o) * s, y * s) for x, y in pts], fill=fill)
def disc(d, s, x, y, r, fill=255):
    for o in (-W, 0, W): d.ellipse([(x + o - r) * s, (y - r) * s, (x + o + r) * s, (y + r) * s], fill=fill)
@band
def band_greek(d, s):
    n = 4; c = W / n; u = c / 9
    for k in range(n):
        x = k * c; p = lambda a, b: (x + a * u, 128 + (b - 2.5) * u)
        line(d, s, [p(-0.0, 5), p(0.5, 5), p(0.5, 0), p(7.5, 0), p(7.5, 5), p(2.7, 5), p(2.7, 2.2), p(5.2, 2.2)], 0.95 * u)
        line(d, s, [p(7.5, 5), p(9, 5)], 0.95 * u)
@band
def band_maya(d, s):   # the stepped fret
    n = 4; c = W / n; u = c / 8
    for k in range(n):
        x = k * c; b = 128 + 2.6 * u; q = []
        for i in range(5): q += [(x + i * u * 0.82, b - i * u * 1.04), (x + i * u * 0.82, b - (i + 1) * u * 1.04)]
        shape(d, s, q + [(x + 4.4 * u, b - 5.2 * u), (x + 4.4 * u, b)])
        p = lambda a, e: (x + a * u, 128 + e * u)
        line(d, s, [p(4.0, 2.15), p(7.4, 2.15), p(7.4, -2.15), p(5.35, -2.15), p(5.35, 0.45), p(6.2, 0.45)], 0.8 * u)
@band
def band_norse(d, s):   # two ribbons plaited, over and under
    n = 6; c = W / n; t = np.linspace(0, 1, 40)
    f = lambda k, sg: [((k + a) * c, 128 + sg * 62 * np.cos(np.pi * a)) for a in t]
    for k in range(n):
        for sg in ((1, -1) if k % 2 else (-1, 1)):
            pts = f(k, sg)
            if sg == (-1 if k % 2 else 1):
                mid = pts[9:31]
                for o in (-W, 0, W): d.line([((x + o) * s, y * s) for x, y in mid], fill=0, width=int(58 * s), joint="curve")
            line(d, s, pts, 34)
    for k in range(n): disc(d, s, k * c, 128, 13); 
@band
def band_lotus(d, s):   # open flowers and buds on a wavy stem
    n = 4; c = W / n
    for k in range(n):
        x = (k + 0.5) * c; y = 205
        for a, l, w in [(-62, 108, 24), (62, 108, 24), (-32, 128, 27), (32, 128, 27), (0, 138, 30)]:
            r = np.radians(a); dx, dy = np.sin(r), -np.cos(r); nx, ny = -dy, dx
            pts = [(x + dx * l * t + nx * w * np.sin(np.pi * t ** 0.8) * e, y + dy * l * t + ny * w * np.sin(np.pi * t ** 0.8) * e) for e, ts in ((1, np.linspace(0, 1, 16)), (-1, np.linspace(1, 0, 16))) for t in ts]
            big_ = [(x + (px - x) * 1.10, y + (py - y) * 1.07 + 3) for px, py in pts]
            shape(d, s, big_, 0); shape(d, s, pts)
        b = k * c; line(d, s, [(b, 205), (b, 130)], 10); shape(d, s, [(b - 25, 120), (b, 58), (b + 25, 120), (b + 13, 150), (b - 13, 150)])
        line(d, s, [(b + c * t, 212 + 10 * np.sin(np.pi * t * 2)) for t in np.linspace(0, 1, 30)], 13)
@band
def band_cloud(d, s):   # curling clouds with long tails
    n = 3; c = W / n
    for k in range(n):
        x = (k + 0.42) * c
        for sg, cx, cy, r in [(1, x + 52, 116, 58), (-1, x - 52, 128, 46)]:
            t = np.linspace(0, 1, 60); a = np.pi / 2 - sg * t * np.pi * 2.9; q = r * (1 - 0.72 * t)
            line(d, s, list(zip(cx + sg * 0 + np.cos(a) * q, cy + np.sin(a) * q)), 19)
        line(d, s, [(x - 60, 174), (x + 62, 174)], 19)
        line(d, s, [(x + 40, 174), (x + c * 0.62, 174 + 0), (x + c * 0.66, 160)], 15); line(d, s, [(x + 120, 118), (x + c * 0.68, 118)], 13); line(d, s, [(x + 126, 80), (x + c * 0.5, 80)], 11); line(d, s, [(x - 90, 200), (x + 10, 200)], 11)
@band
def band_wave(d, s):   # running waves
    n = 5; c = W / n
    for k in range(n):
        x = k * c; t = np.linspace(0, 1, 70); cx, cy = x + c * 0.56, 116; a = np.pi * 0.9 + t * np.pi * 2.6; q = 62 * (1 - 0.74 * t)
        line(d, s, [(x - c * 0.35, 196), (x + 10, 186), (cx - 62, 140)] + list(zip(cx + np.cos(a) * q, cy + np.sin(a) * q)), 21)
    line(d, s, [(0, 203), (W, 203)], 16)
def paint(rng, f):
    m = drawn(H, W, f); y = np.mgrid[0:H, 0:W][0].astype(np.float32)
    edge = np.maximum(smooth(20, 25, y) * 0 + (y < 22), (y > H - 23)).astype(np.float32); edge = blur(edge, 0.6, "nearest"); m = np.clip(m * (1 - edge), 0, 1)
    ground = Sheet(ramp(GREY, 0.27 + noise(rng, H, W, 90) * 0.015 + planes(rng, H, W, 60) * 0.008), np.zeros((H, W), np.float32), wrap_y=False, relief=0.45)
    carve(rng, ground, edge, GREY, 9, 7, 0.52, rough=0.75); return carve(rng, ground, m, GREY, 7, 6, 0.60, rough=0.7)
if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for n in sys.argv[2:] or ALL: paint(np.random.default_rng(zlib.crc32(n.encode())), ALL[n]).save(sys.argv[1], n)
