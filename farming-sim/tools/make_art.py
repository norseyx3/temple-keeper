"""Draws First Fruits' placeholder pixel art: ground tiles, crop strips and item icons.
Run from the project folder:  python3 tools/make_art.py [--force]
Existing pictures are kept unless --force is given, so Hya's own drawings are never overwritten.
Crop strips are 160x32: five 32x32 frames (seed, sprout, young, grown, ripe)."""
import math, os, random, sys
from PIL import Image, ImageDraw

FORCE = "--force" in sys.argv
S = 32

def hexc(h, a=255):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)

def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c[:3]) + (255,)

def new(w=S, h=S):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))

def px(im, x, y, c):
    x, y = int(round(x)), int(round(y))
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), c)

def line(im, x0, y0, x1, y1, c, w=1):
    ImageDraw.Draw(im).line([(round(x0), round(y0)), (round(x1), round(y1))], fill=c, width=w)

def blob(im, cx, cy, rx, ry, c, rng=None):
    """A shaded ball: light from the top left, a speckled edge between tones."""
    rng = rng or random.Random(int(cx * 31 + cy * 7))
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            dx, dy = (x - cx) / max(rx, .1), (y - cy) / max(ry, .1)
            if dx * dx + dy * dy <= 1.0:
                l = -(dx + dy * 1.3) * .5 + rng.uniform(-.12, .12)
                px(im, x, y, shade(c, 1.25 if l > .45 else 1.0 if l > -.2 else .78 if l > -.6 else .62))

def leaf(im, x, y, ang, ln, c, fat=1.6):
    """A pointed leaf from (x, y), pointing along ang (degrees, 90 = up)."""
    a = math.radians(ang)
    for i in range(int(ln * 2)):
        t = i / (ln * 2)
        wx, wy = x + math.cos(a) * ln * t, y - math.sin(a) * ln * t
        w = math.sin(math.pi * min(1, t * .9 + .08)) * fat
        for k in range(-int(w + .5), int(w + .5) + 1):
            px(im, wx - math.sin(a) * k, wy - math.cos(a) * k, shade(c, 1.18 if k < 0 else 1.0 if k == 0 else .8))

def outline(im, f=.38):
    """A dark edge in the plant's own colours, so it reads against soil and grass."""
    src = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            if src.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < im.width and 0 <= ny < im.height:
                    p = src.getpixel((nx, ny))
                    if p[3]:
                        im.putpixel((x, y), shade(p, f))
                        break
    return im

# ---------- plants: each draws one frame, g = growth 0..1, ripe = last frame ----------

GREEN = hexc("5d9a3c"); DEEP = hexc("3f7a3a"); SAGE = hexc("8aa66b"); STRAW = hexc("e0b84c")

def seedbed(im):
    for x, y in ((11, 27), (15, 28), (19, 27), (22, 28), (13, 29)):
        px(im, x, y, hexc("d9c48f")); px(im, x + 1, y, hexc("a98d58"))

def sprout(im, c):
    line(im, 16, 30, 16, 26, shade(c, .8))
    leaf(im, 16, 27, 35, 5, c, 1.2); leaf(im, 16, 27, 145, 5, c, 1.2)

def grain(im, g, ripe, c, head):
    col = head if ripe else c
    for i, x in enumerate((6, 10, 14, 18, 22, 26)):
        h = (12 + (i * 5 % 4)) * (.55 + g * .75)
        sway = (i % 3 - 1) * 1.5
        line(im, x, 30, x + sway, 30 - h, shade(col, .85))
        leaf(im, x, 27, 60 if i % 2 else 120, 6 * g + 2, col, .9)
        if g > .7:
            for k in range(6):
                px(im, x + sway + (k % 2) * 2 - 1, 30 - h - k, shade(head if ripe else SAGE, 1.15 if k % 2 else .9))
                px(im, x + sway, 30 - h - k, head if ripe else SAGE)
            line(im, x + sway, 30 - h - 6, x + sway + 1, 30 - h - 9, shade(head, 1.1))

def petals(im, x, y, c, core, r, n=6):
    for i in range(n):
        a = math.tau * i / n - math.pi / 2
        blob(im, x + math.cos(a) * r, y + math.sin(a) * r * .9, r * .62, r * .62, shade(c, 1.1 if i % 2 else .95))
    blob(im, x, y, r * .5, r * .5, core)

def flower(im, g, ripe, c, core, heads=((16, 9), (8, 15), (24, 14)), r=3.6, n=6, lc=GREEN):
    for i, (x, y) in enumerate(heads):
        top = 30 - (30 - y) * (.45 + .55 * g)
        line(im, 16 + (x - 16) * .3, 30, x, top, shade(lc, .85))
        leaf(im, 16 + (x - 16) * .4, 28, 90 + (16 - x) * 5 + (18 if i % 2 else -18), 8 * g + 3, lc, 1.5)
        if ripe:
            petals(im, x, top, c, core, r, n)
        elif g > .7:
            blob(im, x, top, 2, 2.6, shade(c, .85))

def spike(im, g, ripe, c, lc=GREEN):
    """Hyacinth-like: a fat spike of small bells."""
    for i, x in enumerate((9, 16, 23)):
        base, top = 30, 30 - (19 if i == 1 else 14) * (.4 + .6 * g)
        leaf(im, x, 30, 115, 9 * g + 3, lc, 1.5); leaf(im, x, 30, 65, 9 * g + 3, lc, 1.5)
        line(im, x, base, x, top, shade(lc, .85))
        if g > .7:
            for k in range(0, 10 if ripe else 7, 2):
                for d in (-2, 0, 2):
                    blob(im, x + d + (k // 2 % 2), top + k - 2, 1.2, 1.2, shade(c if ripe else SAGE, 1.2 - abs(d) * .12 - (k % 4) * .05))

def bush(im, g, ripe, c, fruit, fr=2.4, spots=((10, 18), (21, 16), (16, 23), (24, 23), (8, 24))):
    line(im, 16, 30, 16, 22, hexc("6b4a2c"), 2)
    r = 4 + 9 * g
    blob(im, 16, 30 - r, r, r * .85, c, random.Random(4))
    rng = random.Random(9)
    for _ in range(int(26 * g)):
        a, d = rng.uniform(0, math.tau), rng.uniform(0, r * .85)
        px(im, 16 + math.cos(a) * d, 30 - r + math.sin(a) * d * .8, shade(c, rng.choice((.7, 1.3))))
    if g > .7:
        for x, y in spots:
            blob(im, x, y, fr if ripe else 1.3, fr if ripe else 1.3, fruit if ripe else SAGE)

def vine(im, g, ripe, c, fruit):
    wood = hexc("8a6238")
    for x in (5, 26):
        line(im, x, 31, x, 5, wood, 2)
    line(im, 4, 8, 28, 8, shade(wood, 1.15), 1); line(im, 4, 18, 28, 18, shade(wood, .9), 1)
    pts = [(16 + math.sin(t * 1.1) * 7, 30 - t * 2.1) for t in range(int(3 + 9 * g))]
    for a, b in zip(pts, pts[1:]):
        line(im, *a, *b, shade(c, .7))
    for i, (x, y) in enumerate(pts[1:]):
        blob(im, x + (3 if i % 2 else -3), y, 2.6 + g, 2.2 + g * .6, shade(c, 1.1 if i % 2 else .92))
    if g > .7:
        for x, y in ((9, 13), (21, 12), (16, 21)):
            for k, w in enumerate((3, 3, 2, 1)):
                for d in range(w):
                    blob(im, x + d * 2 - w + 1, y + k * 2, 1.1, 1.1, shade(fruit if ripe else SAGE, 1.15 - .08 * k))

def cabbage(im, g, ripe, c):
    r = 4 + 8 * g
    for a in (200, 160, 20, -20, 130, 50):
        leaf(im, 16, 29 - r * .5, a, r * 1.15, shade(c, .85), 2 + 2 * g)
    if g > .6:
        blob(im, 16, 29 - r * .6, r * .72, r * .62, shade(c, 1.2 if ripe else 1.0))
        for a in (60, 90, 120):
            e = math.radians(a)
            line(im, 16, 30 - r * .3, 16 + math.cos(e) * r * .6, 29 - r * .6 - math.sin(e) * r * .5, shade(c, 1.45))

def gourd(im, g, ripe, c, fruit):
    """Hydra gourd: necks with small gourd heads."""
    for a in (165, 15, 140, 40):
        leaf(im, 16, 29, a, 8 * g + 3, c, 2.4)
    heads = ((8, 13), (16, 8), (24, 12)) if g > .7 else ((16, 18),)
    for i, (x, y) in enumerate(heads):
        prev = (16, 29)
        for t in range(1, 9):
            k = t / 8
            q = (16 + (x - 16) * k + math.sin(k * 5 + i) * 2, 29 + (y - 29) * k * (.5 + .5 * g))
            line(im, *prev, *q, shade(c, 1.0), 2); prev = q
        if g > .7:
            col = fruit if ripe else SAGE
            blob(im, prev[0], prev[1], 3.8, 3, col)
            px(im, prev[0] - 1, prev[1], hexc("fff2b0")); px(im, prev[0] + 2, prev[1], hexc("fff2b0"))

def teeth(im, g, ripe, c):
    """Dragon's teeth: spear tips, then a helmet, pushing out of the soil."""
    bronze = hexc("c98b3a"); bone = hexc("e9dfc4")
    if g < .5:
        for x in (10, 16, 22):
            for k in range(6):
                line(im, x - (5 - k) // 2, 30 - k, x + (5 - k) // 2, 30 - k, shade(bone, 1.05 - k * .02))
        return
    h = 6 + 12 * g
    line(im, 24, 31, 24, 31 - h - 8, hexc("7b5530")); leaf(im, 24, 31 - h - 6, 90, 6, hexc("cfd6dc"), 1.2)
    blob(im, 14, 32 - h * .55, 6.5, h * .5, bronze)
    line(im, 11, 32 - h * .5, 17, 32 - h * .5, hexc("2b1b12"), 2)
    line(im, 14, 32 - h * .5, 14, 30 - h * .1, hexc("2b1b12"), 1)
    if ripe:
        for k in range(9):
            line(im, 8 + k, 30 - h * 1.05 + abs(k - 4) * .5, 8 + k + 1, 27 - h * 1.05 + abs(k - 4) * .4, hexc("b8322c"), 2)
        px(im, 12, 32 - h * .5, hexc("ffd25e")); px(im, 16, 32 - h * .5, hexc("ffd25e"))

def mandrake(im, g, ripe, c):
    root = hexc("b98a58")
    for a in (150, 120, 90, 60, 30):
        leaf(im, 16, 22 if ripe else 28, a, 7 + 7 * g, c, 2)
    if ripe:
        blob(im, 16, 25, 6, 5.5, root)
        for x in (13, 18):
            px(im, x, 24, hexc("2b1b12")); px(im, x, 25, hexc("2b1b12"))
        blob(im, 16, 28, 1.3, 1.4, hexc("4a2a1a"))

def herb(im, g, ripe, c, tip=None):
    for i, x in enumerate((8, 13, 18, 23)):
        h = (13 + i * 3 % 5) * (.35 + .65 * g)
        line(im, x, 30, x, 30 - h, shade(c, .7))
        for k in range(0, int(h), 3):
            leaf(im, x, 30 - k, 25, 4, c, 1.2); leaf(im, x, 30 - k, 155, 4, shade(c, .92), 1.2)
        if ripe and tip:
            blob(im, x, 29 - h, 1.8, 2.4, tip)

def poppy(im, g, ripe):
    flower(im, g, ripe, hexc("8f6fd1"), hexc("231a33"), ((16, 8), (8, 14), (24, 13)), 3.4, 4, hexc("6f8f86"))

PLANTS = {
    "barley": (GREEN, lambda i, g, r: grain(i, g, r, GREEN, STRAW)),
    "hyacinth": (GREEN, lambda i, g, r: spike(i, g, r, hexc("7a62d9"))),
    "narcissus": (GREEN, lambda i, g, r: flower(i, g, r, hexc("fbf6e3"), hexc("f2a93b"))),
    "anemone": (GREEN, lambda i, g, r: flower(i, g, r, hexc("d8324a"), hexc("2a1622"), r=3.8, n=5)),
    "moly": (SAGE, lambda i, g, r: flower(i, g, r, hexc("ffffff"), hexc("d8f0ff"), ((16, 7), (10, 13), (22, 12), (16, 17)), 2.8, 5, hexc("4c6a55"))),
    "grapes": (DEEP, lambda i, g, r: vine(i, g, r, DEEP, hexc("7b3f9e"))),
    "heliotrope": (GREEN, lambda i, g, r: flower(i, g, r, hexc("f5b52e"), hexc("6b3d1d"), ((16, 9),), 6.4, 10)),
    "gourd": (DEEP, lambda i, g, r: gourd(i, g, r, DEEP, hexc("4fae7b"))),
    "cabbage": (SAGE, lambda i, g, r: cabbage(i, g, r, hexc("86b071"))),
    "saffron": (GREEN, lambda i, g, r: flower(i, g, r, hexc("a45ed0"), hexc("f0672a"), ((9, 19), (16, 15), (23, 19)), 3.4, 6)),
    "pomegranate": (DEEP, lambda i, g, r: bush(i, g, r, DEEP, hexc("cf2f3c"))),
    "teeth": (hexc("e9dfc4"), lambda i, g, r: teeth(i, g, r, None)),
    "asphodel": (SAGE, lambda i, g, r: spike(i, g, r, hexc("dfe6f2"), hexc("7d9c8f"))),
    "mint": (hexc("57b48c"), lambda i, g, r: herb(i, g, r, hexc("57b48c"), hexc("cdb8f0"))),
    "poppy": (hexc("6f8f86"), poppy),
    "nightshade": (hexc("4c5f7d"), lambda i, g, r: bush(i, g, r, hexc("4a5c80"), hexc("1f1433"), 2.2)),
    "mandrake": (hexc("5a8a5a"), lambda i, g, r: mandrake(i, g, r, hexc("5a8a5a"))),
}

def weed(under):
    im = new(); rng = random.Random(3 if under else 2); c = hexc("6d7fa0" if under else "6fa14a")
    for i in range(9):
        leaf(im, 16 + rng.uniform(-6, 6), 31, rng.uniform(50, 130), rng.uniform(7, 14), shade(c, rng.uniform(.75, 1.15)), 1.0)
    for x, y in ((10, 20), (21, 18)): blob(im, x, y, 1.4, 1.4, hexc("b9a7f0" if under else "f3e7a0"))
    return outline(im)

def crop_strip(name):
    col, fn = PLANTS[name]
    strip = new(S * 5, S)
    for f in range(5):
        im = new()
        if f == 0:
            seedbed(im)
        elif f == 1 and name not in ("teeth", "grapes"):
            sprout(im, col)
        else:
            fn(im, (0, .3, .55, .85, 1.0)[f], f == 4)
        strip.paste(outline(im) if f else im, (f * S, 0))
    return strip

# ---------- icons ----------

def icon_flower(c, core, n=6, r=6.5):
    im = new(); line(im, 16, 30, 16, 14, GREEN, 2); leaf(im, 16, 26, 30, 8, GREEN, 2)
    petals(im, 16, 12, hexc(c), hexc(core), r, n); return im

def icon_plant(name, crop=None):
    return crop_strip(name).crop((S * 4, 0, S * 5, S))

def icon_ball(c, stem=True, rx=10, ry=9.5, crown=None):
    im = new(); blob(im, 16, 18, rx, ry, hexc(c))
    if stem: line(im, 16, 9, 18, 4, hexc("6b4a2c"), 2); leaf(im, 18, 6, 10, 7, GREEN, 1.8)
    if crown:
        for d in (-4, 0, 4): leaf(im, 16 + d * .4, 10, 90 - d * 9, 6, hexc(crown), 1.4)
    return im

def icon_grapes():
    im = new()
    for k, w in enumerate((5, 4, 3, 2, 1)):
        for d in range(w): blob(im, 16 + d * 5 - (w - 1) * 2.5, 10 + k * 4.3, 2.9, 2.9, shade(hexc("7b3f9e"), 1.15 - k * .06))
    line(im, 16, 8, 16, 3, hexc("6b4a2c"), 2); leaf(im, 16, 6, 20, 9, DEEP, 2.6); return im

def tool_icon(kind):
    im = new(); wood = hexc("9a6a3c"); br = hexc("d39a44"); st = hexc("b9c4cc")
    if kind != "jug": line(im, 7, 27, 23, 9, wood, 3)
    d = ImageDraw.Draw(im)
    if kind == "hoe": d.polygon([(19, 5), (27, 10), (21, 19), (18, 15), (21, 11)], fill=br); line(im, 20, 6, 26, 10, shade(br, 1.3))
    if kind == "axe": d.polygon([(17, 6), (24, 3), (29, 9), (27, 17), (21, 14)], fill=br); line(im, 29, 9, 27, 17, shade(br, 1.35), 2)
    if kind == "pick": d.line([(11, 7), (18, 6), (24, 10), (27, 16), (27, 21)], fill=br, width=4); line(im, 11, 6, 18, 5, shade(br, 1.3))
    if kind == "sickle":
        im = new(); line(im, 8, 28, 13, 21, wood, 4); d = ImageDraw.Draw(im)
        d.arc([7, 3, 28, 24], 150, 390, fill=st, width=4); d.arc([7, 3, 28, 24], 170, 330, fill=shade(st, 1.25), width=2)
    if kind == "rod":
        im = new(); line(im, 5, 29, 23, 4, wood, 2); line(im, 23, 4, 27, 20, hexc("e8e8e8")); d = ImageDraw.Draw(im); d.arc([22, 18, 28, 25], 0, 200, fill=br, width=2)
    if kind == "jug":
        c = hexc("c4693a"); blob(im, 16, 19, 8.5, 9.5, c); d.rectangle([13, 5, 19, 11], fill=shade(c, .9)); d.rectangle([11, 3, 21, 5], fill=shade(c, 1.2))
        d.arc([5, 6, 14, 18], 90, 290, fill=shade(c, .75), width=2); d.arc([18, 6, 27, 18], 250, 90, fill=shade(c, .75), width=2)
        for x in range(9, 24, 3): d.rectangle([x, 17, x + 1, 19], fill=hexc("2b1b12"))
        line(im, 8, 21, 24, 21, hexc("2b1b12"))
    return im

def amphora(c, band):
    im = tool_icon("jug"); q = new(); d = ImageDraw.Draw(q)
    c = hexc(c); blob(q, 16, 19, 7.5, 10, c); d.rectangle([13, 5, 19, 11], fill=shade(c, .9)); d.rectangle([12, 3, 20, 5], fill=shade(c, 1.25))
    d.rectangle([9, 17, 23, 21], fill=hexc(band)); d.arc([7, 5, 14, 15], 90, 290, fill=shade(c, .7), width=2); d.arc([18, 5, 25, 15], 250, 90, fill=shade(c, .7), width=2)
    return q

def pile(c, n=3, r=5):
    im = new()
    for x, y in ((10, 23), (22, 23), (16, 16))[:n]: blob(im, x, y, r, r, hexc(c))
    return im

def fish(c, fin):
    im = new(); blob(im, 14, 16, 10, 6, hexc(c)); d = ImageDraw.Draw(im)
    d.polygon([(22, 16), (30, 9), (28, 16), (30, 23)], fill=hexc(fin)); d.polygon([(11, 11), (18, 6), (19, 11)], fill=hexc(fin))
    px(im, 8, 14, hexc("101018")); px(im, 8, 15, hexc("101018")); return im

def logs():
    im = new(); d = ImageDraw.Draw(im)
    for x, y in ((3, 18), (9, 9)):
        d.rectangle([x, y, x + 18, y + 8], fill=hexc("8a5a33")); line(im, x, y + 2, x + 18, y + 2, hexc("a87446")); line(im, x, y + 7, x + 18, y + 7, hexc("643f22"))
        blob(im, x + 19, y + 4, 3.4, 4.4, hexc("d9b27a"))
    return im

def fibre():
    im = new()
    for i, a in enumerate((60, 75, 90, 105, 120)): leaf(im, 16, 28, a, 22, shade(hexc("8fae54"), .85 + .08 * i), 1.8)
    line(im, 12, 21, 20, 21, hexc("c9a55c"), 3); return im

def seedbag(name):
    im = new(); c = hexc("cbb083"); blob(im, 16, 20, 11, 10.5, c); d = ImageDraw.Draw(im)
    d.polygon([(9, 5), (23, 5), (20, 11), (12, 11)], fill=shade(c, 1.12)); line(im, 11, 11, 21, 11, hexc("8a3f2c"), 2)
    im = outline(im); p = icon_for(name, False).resize((16, 16), Image.NEAREST); im.paste(p, (8, 13), p); return im

ICON = {
    "barley": lambda: icon_plant("barley"), "hyacinth": lambda: icon_plant("hyacinth"),
    "narcissus": lambda: icon_flower("fbf6e3", "f2a93b"), "anemone": lambda: icon_flower("d8324a", "2a1622", 5, 7),
    "moly": lambda: icon_flower("ffffff", "bfe3f5", 5, 5.5), "grapes": icon_grapes,
    "heliotrope": lambda: icon_flower("f5b52e", "6b3d1d", 10, 7.5), "gourd": lambda: icon_ball("4fae7b", crown="3f7a3a", stem=False),
    "cabbage": lambda: icon_plant("cabbage"), "saffron": lambda: icon_flower("a45ed0", "f0672a", 6, 6),
    "pomegranate": lambda: icon_ball("cf2f3c", False, crown="a02530"), "teeth": lambda: icon_plant_frame("teeth", 1),
    "asphodel": lambda: icon_plant("asphodel"), "mint": lambda: icon_plant("mint"), "poppy": lambda: icon_flower("8f6fd1", "231a33", 4, 7),
    "nightshade": lambda: pile("3a2560"), "mandrake": lambda: icon_plant("mandrake"),
    "hoe": lambda: tool_icon("hoe"), "axe": lambda: tool_icon("axe"), "pick": lambda: tool_icon("pick"), "sickle": lambda: tool_icon("sickle"),
    "jug": lambda: tool_icon("jug"), "rod": lambda: tool_icon("rod"),
    "wood": logs, "stone": lambda: pile("8d8a83"), "fibre": fibre, "olive": lambda: pile("6f8a35", 3, 4.5),
    "wine": lambda: amphora("6d2a4a", "e0b84c"), "oil": lambda: amphora("8a9a3a", "f3ecd2"), "bread": lambda: icon_ball("c98b46", False, 12, 7),
    "honey": lambda: amphora("e0a02e", "fff2b0"), "perfume": lambda: amphora("d58ac0", "fbf6e3"), "ale": lambda: amphora("c98b3a", "6b3d1d"),
    "sardine": lambda: fish("8fb3c9", "5d86a3"), "bream": lambda: fish("d7a24a", "a8742c"), "eel": lambda: fish("4d5b46", "2f3a2c"), "shadefish": lambda: fish("8f86c4", "544a86"),
    "ash": lambda: pile("77706c"), "obol": lambda: icon_ball("b9a26a", False, 8, 8),
}

def icon_plant_frame(n, f):
    return crop_strip(n).crop((S * f, 0, S * (f + 1), S))

def icon_for(name, out=True):
    im = ICON[name]()
    return outline(im) if out else im

# ---------- ground ----------

def ground(cols, weights, seed, tufts=None, clump=4):
    """Seamless clumpy noise in a few tones, in the same spirit as Hya's rock and dirt."""
    rng = random.Random(seed); n = S // clump
    lat = [[rng.random() for _ in range(n)] for _ in range(n)]
    im = new()
    for y in range(S):
        for x in range(S):
            fx, fy = x / clump, y / clump; ix, iy = int(fx), int(fy); u, v = fx - ix, fy - iy
            a = lat[iy % n][ix % n] * (1 - u) + lat[iy % n][(ix + 1) % n] * u
            b = lat[(iy + 1) % n][ix % n] * (1 - u) + lat[(iy + 1) % n][(ix + 1) % n] * u
            t = (a * (1 - v) + b * v) * .7 + rng.random() * .3
            acc = 0
            for c, w in zip(cols, weights):
                acc += w
                if t <= acc or c == cols[-1]:
                    im.putpixel((x, y), hexc(c)); break
    for _ in range(tufts[1] if tufts else 0):
        x, y = rng.randrange(S), rng.randrange(S)
        for k in range(rng.choice((2, 3))): im.putpixel((x, (y - k) % S), hexc(tufts[0]))
        im.putpixel(((x + 1) % S, (y - 1) % S), hexc(tufts[0]))
    return im

def soil(wet):
    base = Image.open("art/tiles/dirt.png").convert("RGBA"); im = new()
    for y in range(S):
        row = (1.32, 1.18, 1.0, .82, .66, .74, .95, 1.15)[y % 8]
        for x in range(S):
            r, g, b, _ = base.getpixel((x, y)); m = (r + g + b) / 3
            c = (r * .45 + 50 + m * .2, g * .45 + 29 + m * .16, b * .45 + 16 + m * .12)
            if wet: c = (c[0] * .58, c[1] * .60, c[2] * .78)
            im.putpixel((x, y), tuple(int(max(0, min(255, v * row))) for v in c) + (255,))
    return im

def leaves(c, seed):
    rng = random.Random(seed); im = Image.new("RGBA", (S, S), shade(hexc(c), .62))
    for _ in range(95):
        x, y, f = rng.randrange(S), rng.randrange(S), rng.choice((.8, 1, 1, 1.18, 1.35))
        for dx, dy in ((0, 0), (1, 0), (0, 1), (-1, 0), (0, -1), (1, 1)): im.putpixel(((x + dx) % S, (y + dy) % S), shade(hexc(c), f * (1 if dy <= 0 else .85)))
    return im

def planks(c):
    im = new()
    for y in range(S):
        for x in range(S):
            f = .6 if y % 8 == 7 else 1.1 if y % 8 == 0 else 1 - ((x * 7 + (y // 8) * 13) % 11) * .012
            if (x + (y // 8) * 11) % 32 == 0: f = .6
            im.putpixel((x, y), shade(hexc(c), f))
    return im

def rooftiles():
    im = new()
    for y in range(S):
        for x in range(S):
            k = (x + (4 if (y // 8) % 2 else 0)) % 8; f = (.7, .92, 1.1, 1.22, 1.1, 1.0, .88, .72)[k] * (.6 if y % 8 == 7 else 1)
            im.putpixel((x, y), shade(hexc("b9573a"), f))
    return im

TILES = {
    "grass_spring": lambda: ground(["4f8a3c", "5f9c45", "72ad4f", "86bd5b"], [.36, .22, .2, .22], 3, ("9ccc6c", 9)),
    "grass_summer": lambda: ground(["6d8a37", "839c41", "99ad4c", "b0bb5a"], [.36, .22, .2, .22], 3, ("c9cb71", 9)),
    "grass_autumn": lambda: ground(["8a6a30", "a07c38", "b48c40", "c29a4c"], [.36, .22, .2, .22], 3, ("c96a35", 9)),
    "grass_winter": lambda: ground(["b9c6d3", "ccd7e0", "dde5ea", "eff4f5"], [.3, .2, .25, .25], 3, ("9fb0c0", 5)),
    "under_ground": lambda: ground(["2c2a3d", "37344b", "433f59", "504b67"], [.36, .22, .2, .22], 8, ("6f86a0", 5)),
    "path": lambda: ground(["a08a62", "b39c70", "c4ae80", "d2be91"], [.36, .22, .2, .22], 12),
    "soil": lambda: soil(False), "soil_wet": lambda: soil(True),
    "leaves_olive": lambda: leaves("74905a", 1), "leaves_cypress": lambda: leaves("3d6b45", 2), "leaves_oak": lambda: leaves("5d9440", 3),
    "leaves_autumn": lambda: leaves("c9712f", 4), "leaves_winter": lambda: leaves("d5dfe6", 5), "leaves_under": lambda: leaves("6a6f9c", 6),
    "bark": lambda: ground(["5a3d25", "6d4b2e", "7f5938", "936a45"], [.35, .22, .2, .23], 21, clump=2), "planks": lambda: planks("9a6a3c"), "roof": rooftiles,
}

def save(path, fn):
    if FORCE or not os.path.exists(path):
        fn().save(path); print("drew", path)

if __name__ == "__main__":
    for n, f in TILES.items(): save("art/tiles/%s.png" % n, f)
    save("art/crops/weed.png", lambda: weed(False)); save("art/crops/weed_under.png", lambda: weed(True))
    for n in PLANTS: save("art/crops/%s.png" % n, lambda n=n: crop_strip(n)); save("art/icons/seed_%s.png" % n, lambda n=n: seedbag(n))
    for n in ICON: save("art/icons/%s.png" % n, lambda n=n: icon_for(n))
