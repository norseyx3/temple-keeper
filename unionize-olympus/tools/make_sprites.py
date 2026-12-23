#!/usr/bin/env python3
"""Draws the stand-in unit sprites (32x32, Zeus 48x48) into art/units/.

Any PNG you draw yourself can replace one of these: keep the file name and a transparent
background. Run:  python3 tools/make_sprites.py [name ...]   (no names = all of them)
"""
import os, sys
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "units")
OUTLINE = (28, 22, 30, 255)

SKIN = "#c98d62"; TAN = "#a86c46"; DARK = "#7b4c34"; PALE = "#dcb491"
FUR = "#6e452e"; FUR2 = "#8a5a34"; BRONZE = "#c08a3e"; GOLD = "#e6bf55"; IRON = "#8b8f98"
WOOD = "#7d5533"; LEAF = "#5b9a46"; LEAF2 = "#86bf57"; CLOTH = "#d9cfb4"; RED = "#a83a32"
TEAL = "#3f8f93"; BLUE = "#4a78b8"; PURPLE = "#7a5596"; SHADE = "#7fa6b4"; SHADE2 = "#5f8494"
STONE = "#8d877a"; WHITE = "#eeeae0"; BLACK = "#2a2430"


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def tone(c, f):
    if f >= 0:
        return tuple(int(v + (255 - v) * f) for v in c)
    return tuple(int(v * (1 + f)) for v in c)


class Canvas:
    """Each shape shades itself: lit from the top left, darker at the bottom right."""

    def __init__(self, size=32):
        self.n = size
        self.im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        self.p = self.im.load()

    def put(self, x, y, c):
        if 0 <= x < self.n and 0 <= y < self.n:
            self.p[x, y] = c + (255,)

    def shape(self, cells, color, flat=False):
        cells = set(cells)
        c = rgb(color)
        for (x, y) in cells:
            k = c
            if not flat:
                if (x, y - 1) not in cells or (x - 1, y) not in cells:
                    k = tone(c, 0.2)
                if (x, y + 1) not in cells or (x + 1, y) not in cells:
                    k = tone(c, -0.26)
            self.put(x, y, k)

    def rect(self, x, y, w, h, color, flat=False):
        self.shape([(i, j) for i in range(x, x + w) for j in range(y, y + h)], color, flat)

    def oval(self, x, y, w, h, color, flat=False):
        cx, cy = x + (w - 1) / 2, y + (h - 1) / 2
        self.shape([(i, j) for i in range(x, x + w) for j in range(y, y + h)
                    if ((i - cx) / (w / 2)) ** 2 + ((j - cy) / (h / 2)) ** 2 <= 1.02], color, flat)

    def taper(self, x, y, w0, w1, h, color):
        """A tunic: w0 wide at the top, w1 at the bottom, centred on x."""
        cells = []
        for j in range(h):
            w = w0 + (w1 - w0) * j / max(1, h - 1)
            for i in range(int(round(x - w / 2)), int(round(x + w / 2))):
                cells.append((i, y + j))
        self.shape(cells, color)

    def line(self, x0, y0, x1, y1, color, width=1):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        cells = []
        for k in range(n + 1):
            x, y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
            for w in range(width):
                cells.append((x + w, y))
        self.shape(cells, color, flat=width == 1)

    def dots(self, pts, color):
        for (x, y) in pts:
            self.put(x, y, rgb(color))

    def ghost(self, start=20):
        """Shades fade out towards the feet."""
        for y in range(start, self.n):
            for x in range(self.n):
                r, g, b, a = self.p[x, y]
                if a:
                    self.p[x, y] = (r, g, b, max(60, int(255 - (y - start) * 17)))

    def outline(self):
        src = self.im.copy().load()
        for y in range(self.n):
            for x in range(self.n):
                if src[x, y][3]:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    i, j = x + dx, y + dy
                    if 0 <= i < self.n and 0 <= j < self.n and src[i, j][3] > 90:
                        self.p[x, y] = OUTLINE[:3] + (src[i, j][3],)
                        break


# ---------- bodies ----------

def eyes(c, x=13, y=10, gap=4, color=BLACK):
    c.dots([(x, y), (x + gap, y)], color)


def human(c, skin, cloth, hair, trim=GOLD, arms=True):
    c.rect(12, 25, 3, 5, skin); c.rect(17, 25, 3, 5, skin)
    c.taper(16, 16, 8, 11, 10, cloth)
    c.rect(11, 25, 10, 1, trim, True)
    c.rect(12, 20, 8, 1, trim, True)
    if arms:
        c.rect(9, 17, 3, 7, skin); c.rect(20, 17, 3, 7, skin)
    c.oval(11, 5, 10, 11, skin)
    c.oval(11, 4, 10, 5, hair)
    eyes(c)


def satyr(c, skin, hair, belt=RED):
    # goat legs, bare chest, horns and ears
    c.rect(11, 21, 4, 6, FUR); c.rect(17, 21, 4, 6, FUR)
    c.rect(12, 26, 3, 3, FUR2); c.rect(17, 26, 3, 3, FUR2)
    c.rect(12, 29, 3, 1, BLACK, True); c.rect(17, 29, 3, 1, BLACK, True)
    c.taper(16, 15, 9, 8, 7, skin)
    c.rect(12, 21, 8, 2, belt)
    c.rect(9, 16, 3, 6, skin); c.rect(20, 16, 3, 6, skin)
    c.oval(11, 5, 10, 10, skin)
    c.oval(11, 4, 10, 5, hair)
    c.dots([(9, 9), (10, 9), (21, 9), (22, 9)], skin)
    c.line(12, 4, 10, 1, WHITE, 2); c.line(19, 4, 21, 1, WHITE, 2)
    c.rect(14, 13, 4, 3, hair)
    eyes(c)


def nymph(c, skin, dress, hair, trim=LEAF2):
    c.rect(13, 27, 2, 3, skin); c.rect(17, 27, 2, 3, skin)
    c.taper(16, 15, 6, 14, 13, dress)
    c.rect(13, 19, 6, 1, trim, True)
    c.rect(10, 16, 2, 7, skin); c.rect(20, 16, 2, 7, skin)
    c.rect(10, 6, 12, 11, hair)
    c.oval(12, 5, 8, 10, skin)
    c.oval(11, 3, 10, 5, hair)
    c.dots([(12, 4), (14, 3), (17, 3), (19, 4)], trim)
    eyes(c)


def cyclops(c, skin, apron, hair=None):
    c.rect(9, 24, 5, 6, skin); c.rect(18, 24, 5, 6, skin)
    c.taper(16, 13, 18, 15, 12, skin)
    c.taper(16, 16, 10, 13, 10, apron)
    c.rect(4, 14, 4, 10, skin); c.rect(24, 14, 4, 10, skin)
    c.oval(10, 2, 12, 12, skin)
    if hair:
        c.oval(10, 1, 12, 4, hair)
    c.oval(13, 5, 6, 5, WHITE, True)
    c.rect(15, 6, 2, 3, BLACK, True)
    c.rect(14, 11, 4, 1, BLACK, True)


def shade(c, cloth, hair):
    c.taper(16, 15, 8, 13, 15, cloth)
    c.rect(9, 17, 3, 7, SHADE); c.rect(20, 17, 3, 7, SHADE)
    c.oval(11, 5, 10, 11, SHADE)
    c.oval(11, 4, 10, 5, hair)
    c.dots([(13, 10), (17, 10)], WHITE)


# ---------- the followers ----------

def ampelos(c):
    satyr(c, TAN, "#4f7a35", PURPLE)
    c.dots([(11, 5), (13, 4), (16, 4), (19, 5), (20, 7)], LEAF2)
    c.line(24, 11, 24, 28, WOOD, 1); c.oval(22, 7, 5, 5, LEAF)          # thyrsus
    c.oval(6, 20, 5, 6, PURPLE); c.dots([(7, 21), (9, 22), (8, 24)], "#a884c4")   # grapes

def skirtos(c):
    satyr(c, SKIN, "#5a3420", RED)
    c.rect(4, 10, 9, 8, WOOD); c.rect(4, 13, 9, 1, BRONZE, True); c.rect(8, 10, 1, 8, BRONZE, True)  # crate
    c.rect(9, 17, 3, 5, SKIN)

def marsyas(c):
    satyr(c, SKIN, "#8a3b22", TEAL)
    c.line(15, 14, 11, 21, BRONZE, 2); c.line(17, 14, 21, 21, BRONZE, 2)     # double pipe
    c.rect(10, 18, 3, 3, SKIN); c.rect(20, 18, 3, 3, SKIN)

def melia(c):
    nymph(c, "#c2a07a", "#7fa65a", "#d5c08a")
    c.line(24, 8, 24, 29, WOOD, 1)                                   # ash staff
    c.oval(21, 4, 7, 6, LEAF); c.dots([(23, 5), (25, 7)], LEAF2)

def echo(c):
    nymph(c, PALE, "#8d7bb5", "#3e3350", "#cdbde8")
    for r, col in ((25, "#cdbde8"), (28, "#a895cf")):                      # sound rings
        c.dots([(r, 9), (r + 1, 10), (r + 1, 11), (r + 1, 12), (r, 13)], col)

def ida(c):
    nymph(c, DARK, "#b5673a", "#2f2028", BRONZE)
    c.taper(16, 20, 6, 8, 7, "#5c4030")
    c.line(23, 12, 23, 23, WOOD, 1); c.rect(20, 9, 7, 4, IRON)              # hammer

def arges(c):
    cyclops(c, "#b57a52", "#6b5a48")
    c.rect(1, 18, 9, 9, STONE); c.dots([(3, 20), (6, 22), (4, 24)], "#6c665b")   # stone block
    c.rect(5, 20, 4, 3, "#b57a52")

def steropes(c):
    cyclops(c, "#a0603f", "#4b3a34", "#3a2420")
    c.line(27, 6, 27, 27, WOOD, 1); c.rect(22, 3, 9, 6, IRON)                # sledge
    c.dots([(12, 20), (18, 18), (15, 22)], "#e8883a")

def brontes(c):
    cyclops(c, "#8f6a86", "#3d4f7a", "#e8e2d0")
    c.oval(9, 18, 14, 10, RED); c.oval(10, 18, 12, 4, CLOTH)                    # thunder drum
    c.line(6, 14, 12, 19, WOOD, 2); c.line(24, 14, 19, 19, WOOD, 2)

def salmoneus(c):
    shade(c, "#8f7340", "#3d5560")
    c.rect(12, 3, 8, 2, BRONZE, True); c.dots([(12, 2), (15, 2), (16, 2), (19, 2)], GOLD)   # bronze crown
    c.oval(22, 14, 8, 8, BRONZE); c.dots([(26, 16), (25, 17), (26, 18), (25, 19)], WHITE)     # bronze gong
    c.ghost(22)

def ascalaphus(c):
    shade(c, "#4b6650", "#2f4a45")
    c.oval(4, 17, 7, 7, RED); c.dots([(7, 16), (6, 19), (8, 21)], "#e07860")        # pomegranate
    c.line(24, 10, 24, 28, WOOD, 1); c.rect(21, 7, 7, 2, IRON); c.dots([(21, 9), (24, 9), (27, 9)], IRON)  # rake
    c.ghost(22)

def sisyphus(c):
    c.oval(15, 6, 17, 18, STONE)
    c.dots([(20, 10), (24, 13), (21, 17), (27, 17), (26, 9)], "#6c665b")
    c.taper(10, 14, 7, 9, 12, "#6a5a7a")
    c.oval(5, 5, 9, 10, SHADE); c.oval(5, 4, 9, 4, "#dfe8ea"); c.rect(8, 12, 5, 4, "#dfe8ea")
    c.dots([(10, 9)], WHITE)
    c.rect(11, 15, 7, 3, SHADE)
    c.rect(6, 25, 3, 5, SHADE); c.rect(11, 25, 3, 5, SHADE)
    c.ghost(24)


# ---------- the god's side ----------

def guard(c):
    human(c, SKIN, "#b8b09a", BRONZE)
    c.oval(10, 3, 12, 9, BRONZE); c.rect(13, 9, 6, 4, SKIN); eyes(c)
    c.rect(14, 0, 4, 4, BLUE)
    c.line(25, 4, 25, 29, WOOD, 1); c.rect(24, 1, 3, 4, IRON)
    c.oval(3, 14, 10, 12, BLUE); c.dots([(8, 17), (7, 19), (8, 20), (7, 22)], GOLD)

def overseer(c):
    human(c, PALE, "#4a5c8a", "#4b4038")
    c.rect(20, 16, 6, 8, CLOTH); c.rect(21, 18, 4, 1, BLACK, True); c.rect(21, 20, 4, 1, BLACK, True)   # ledger
    c.line(8, 18, 3, 12, WOOD, 1); c.line(3, 12, 6, 7, TAN, 1)                   # whip
    c.rect(12, 7, 8, 1, GOLD, True)

def eagle(c):
    c.shape([(x, y) for x in range(1, 13) for y in range(8 + (12 - x) // 3, 20 - (12 - x) // 2)], "#7a5636")
    c.shape([(x, y) for x in range(19, 31) for y in range(8 + (x - 19) // 3, 20 - (x - 19) // 2)], "#7a5636")
    c.oval(11, 10, 10, 14, "#5f4029")
    c.oval(12, 4, 8, 9, WHITE)
    c.rect(15, 9, 3, 3, GOLD); c.dots([(14, 7), (18, 7)], BLACK)
    c.taper(16, 23, 6, 9, 4, WHITE)
    c.rect(13, 25, 2, 3, GOLD); c.rect(17, 25, 2, 3, GOLD)

def gale(c):
    c.taper(16, 15, 12, 3, 14, "#a9c6dc")
    c.rect(9, 19, 13, 1, WHITE, True); c.rect(12, 23, 8, 1, WHITE, True)
    c.oval(9, 4, 14, 13, "#c5dcea")
    c.oval(8, 2, 9, 6, WHITE); c.oval(16, 3, 8, 6, WHITE)
    eyes(c, 13, 10); c.rect(14, 13, 4, 2, BLUE, True)

def automaton(c):
    c.rect(10, 24, 4, 6, BRONZE); c.rect(18, 24, 4, 6, BRONZE)
    c.rect(8, 13, 16, 12, BRONZE); c.rect(12, 16, 8, 6, "#8a5f2a"); c.dots([(15, 18), (16, 19), (15, 20)], "#8fe0ff")
    c.rect(4, 14, 4, 11, BRONZE); c.rect(24, 14, 4, 11, BRONZE)
    c.rect(11, 4, 10, 9, BRONZE); c.rect(12, 7, 8, 3, BLACK, True); c.dots([(14, 8), (18, 8)], "#8fe0ff")
    c.dots([(9, 14), (22, 14), (9, 23), (22, 23)], GOLD)

def kratos(c):
    c.rect(10, 24, 5, 6, IRON); c.rect(17, 24, 5, 6, IRON)
    c.taper(16, 13, 17, 13, 12, "#5a6680"); c.rect(9, 21, 14, 2, GOLD)
    c.rect(4, 14, 5, 10, TAN); c.rect(23, 14, 5, 10, TAN)
    c.oval(10, 2, 12, 12, IRON); c.rect(13, 7, 6, 5, TAN); eyes(c, 14, 9, 3)
    c.rect(14, 0, 4, 3, RED)
    c.line(28, 4, 28, 28, WOOD, 1); c.rect(24, 2, 7, 6, IRON)

def bia(c):
    human(c, TAN, "#7a2f3a", "#241c26")
    c.rect(10, 6, 12, 9, "#241c26"); c.oval(12, 6, 8, 9, TAN); eyes(c, 14, 10, 3)
    c.rect(12, 7, 8, 1, GOLD, True)
    for i in range(6):                                                    # chain
        c.dots([(23 + i, 20 - i * 2), (24 + i, 19 - i * 2)], IRON)
        c.dots([(7 - i // 2, 22 + i)], IRON)

def zeus(c):
    # 48x48, robed and frowning, bolt in hand
    c.rect(18, 40, 5, 6, SKIN); c.rect(26, 40, 5, 6, SKIN)
    c.taper(24, 21, 18, 23, 21, WHITE)
    c.line(16, 22, 31, 38, BLUE, 4)
    c.rect(14, 31, 20, 2, GOLD)
    c.rect(10, 22, 5, 11, SKIN); c.rect(34, 13, 5, 11, SKIN)
    c.oval(16, 5, 17, 17, SKIN)
    c.oval(14, 2, 21, 9, "#e4e0d6")
    c.rect(14, 8, 3, 8, "#e4e0d6"); c.rect(32, 8, 3, 8, "#e4e0d6")
    c.taper(24, 15, 15, 7, 12, "#e4e0d6")
    c.rect(21, 17, 7, 1, "#8a4a3c", True)
    c.rect(18, 10, 5, 1, "#b9b4a6", True); c.rect(26, 10, 5, 1, "#b9b4a6", True)
    c.dots([(20, 12), (21, 12), (27, 12), (28, 12)], BLUE)
    for x in range(16, 33, 3):                                                # laurel
        c.dots([(x, 4), (x + 1, 3)], GOLD)
    bolt = [(38, 2), (37, 4), (36, 6), (35, 8), (38, 8), (37, 10), (36, 12), (35, 14), (34, 16)]
    for (x, y) in bolt:
        c.rect(x, y, 4, 2, "#ffe066", True)


ALL = ["ampelos", "skirtos", "marsyas", "melia", "echo", "ida", "arges", "steropes", "brontes",
       "salmoneus", "ascalaphus", "sisyphus", "guard", "overseer", "eagle", "gale", "automaton",
       "kratos", "bia", "zeus"]

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name in (sys.argv[1:] or ALL):
        c = Canvas(48 if name == "zeus" else 32)
        globals()[name](c)
        c.outline()
        c.im.save(os.path.join(OUT, name + ".png"))
