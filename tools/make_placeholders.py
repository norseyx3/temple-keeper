# Placeholder art for Temple Keeper (v0.4.317), made by Claude. Hya to replace.
import random, math, os
from PIL import Image
R = random.Random(7)
OUT = '/home/claude/temple-keeper/art'
def stone(seed):
    r = random.Random(seed)
    im = Image.new('RGBA', (32, 32))
    base = (146, 140, 116)
    for y in range(32):
        for x in range(32):
            # 2x2 flagstones of 16px with dark joints
            j = (x % 16 in (0,)) or (y % 16 in (0,))
            n = r.randint(-9, 9)
            c = (base[0]+n, base[1]+n, base[2]+n-2)
            if j: c = (92, 86, 70)
            im.putpixel((x, y), c + (255,))
    return im
def px(im, x, y, c):
    if 0 <= x < 32 and 0 <= y < 32: im.putpixel((x, y), c + (255,))
BRONZE, DARK, HI = (150, 100, 48), (40, 30, 22), (205, 150, 80)
# spikes: bronze grate with holes
im = stone(1)
for y in range(7, 25):
    for x in range(7, 25):
        edge = x in (7, 24) or y in (7, 24)
        px(im, x, y, HI if edge and (x == 7 or y == 7) else BRONZE)
for y in range(10, 23, 4):
    for x in range(10, 23, 4):
        for d in ((0,0),(1,0),(0,1),(1,1)): px(im, x+d[0], y+d[1], DARK)
im.save(OUT + '/tiles/trap_spikes.png')
# fire: round nozzle grate and scorch
im = stone(2)
for y in range(32):
    for x in range(32):
        d = math.hypot(x-15.5, y-15.5)
        if d < 13 and R.random() < max(0, (13-d)/13) * 0.6:
            p = im.getpixel((x, y)); px(im, x, y, (int(p[0]*0.55), int(p[1]*0.5), int(p[2]*0.45)))
for y in range(32):
    for x in range(32):
        d = math.hypot(x-15.5, y-15.5)
        if 5.5 < d < 7.5: px(im, x, y, BRONZE)
        elif d <= 5.5: px(im, x, y, DARK if (x+y) % 3 else (220, 90, 30))
im.save(OUT + '/tiles/trap_fire.png')
# boulder: a worn groove across the tile with a lip
im = stone(3)
for y in range(32):
    for x in range(11, 21):
        p = im.getpixel((x, y)); k = 0.62 if 12 < x < 19 else 0.8
        px(im, x, y, (int(p[0]*k), int(p[1]*k), int(p[2]*k)))
    px(im, 10, y, (180, 172, 145)); px(im, 21, y, (180, 172, 145))
im.save(OUT + '/tiles/trap_boulder.png')
# gaze: carved snake ring
im = stone(4)
for t in range(0, 360, 4):
    a = math.radians(t)
    rr = 9 + math.sin(a * 6) * 1.2
    x, y = int(15.5 + math.cos(a) * rr), int(15.5 + math.sin(a) * rr)
    px(im, x, y, (70, 120, 70)); px(im, x+1, y, (95, 150, 90))
px(im, 25, 15, (220, 200, 60)); px(im, 25, 16, (220, 200, 60))
im.save(OUT + '/tiles/trap_gaze.png')
# effects
os.makedirs(OUT + '/effects', exist_ok=True)
im = Image.new('RGBA', (32, 256), (0, 0, 0, 0))
x = 16.0
for y in range(256):
    x += R.choice([-1, 0, 0, 1]) + (R.random() < 0.05) * R.choice([-4, 4])
    x = max(5, min(26, x))
    for dx in (-2, -1, 0, 1, 2):
        a = 255 if abs(dx) <= 1 else 120
        c = (255, 255, 230) if abs(dx) == 0 else (170, 210, 255)
        im.putpixel((int(x)+dx, y), c + (a,))
im.save(OUT + '/effects/lightning.png')
im = Image.new('RGBA', (32, 32))
for y in range(32):
    for x in range(32):
        n = R.randint(-14, 14) + int(6 * math.sin((x + y * 0.7) * 0.6))
        im.putpixel((x, y), (150 + n, 148 + n, 142 + n, 255))
im.save(OUT + '/effects/stone.png')
print('ok')
