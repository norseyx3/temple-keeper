#!/usr/bin/env python3
"""Builds rooms/*.json. Every room sits on one world grid; rooms join wherever
their openings touch. Run from side-scroller/:  python3 tools/build_rooms.py

Tiles:  # ground   . air   - one-way plank   ^ thorns   X cracked floor (slam)
        % weak wall (strike)   ~ river water   | gate (shut during a boss)
"""
import json, math, os, sys

OUT = os.path.join(os.path.dirname(__file__), "..", "rooms")
ROOMS = []


class Room:
    def __init__(self, id, name, region, x, y, w, h):
        self.id, self.name, self.region = id, name, region
        self.x, self.y, self.w, self.h = x, y, w, h
        self.c = [["#"] * w for _ in range(h)]
        self.things = []
        ROOMS.append(self)

    def put(self, x, y, ch):
        self.c[y][x] = ch

    def box(self, x0, y0, x1, y1, ch="."):
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                self.c[y][x] = ch

    def fill(self, x0, y0, x1, y1):
        self.box(x0, y0, x1, y1, "#")

    def plank(self, x0, x1, y):
        self.box(x0, y, x1, y, "-")

    def pit(self, x0, x1, top, depth=3, ch="^"):
        """A gap in the floor with something nasty at the bottom."""
        self.box(x0, top, x1, top + depth - 1)
        self.box(x0, top + depth - 1, x1, top + depth - 1, ch)

    def roof(self, x0, x1, y, amp=2, seed=0):
        """Lets the ceiling hang down unevenly from row y."""
        for x in range(x0, x1 + 1):
            n = math.sin(x * 0.55 + seed) + math.sin(x * 0.23 + seed * 2.1)
            d = int(round((n + 2) / 4 * amp))
            for k in range(d):
                if self.c[y + k][x] == ".":
                    self.c[y + k][x] = "#"

    def add(self, kind, x, y, v="", **kw):
        self.things.append(dict(k=kind, x=x, y=y, v=v, **kw))

    def foe(self, v, *spots):
        for x, y in spots:
            self.add("foe", x, y, v)

    def save(self):
        d = dict(id=self.id, name=self.name, region=self.region, x=self.x, y=self.y,
                 w=self.w, h=self.h, rows=["".join(r) for r in self.c], things=self.things)
        with open(os.path.join(OUT, self.id + ".json"), "w") as f:
            json.dump(d, f, indent=1)
            f.write("\n")


# ---- The Asphodel Meadows ----------------------------------------------------

r = Room("wake", "Where You Woke", "asphodel", 0, 0, 44, 18)
r.box(3, 3, 42, 13)
r.roof(3, 42, 3, 3, 1)
r.fill(3, 3, 4, 9)
r.fill(21, 12, 27, 13)          # a step to jump
r.fill(24, 10, 27, 13)
r.box(38, 11, 43, 13)
r.add("bench", 9, 13)
r.add("tablet", 15, 13, "start")
r.add("tablet", 32, 13, "strike")
r.add("urn", 36, 13)
r.plank(33, 36, 7)               # for when you come back able to leap twice
r.add("charm", 34, 6, "reed")
r.box(16, 14, 19, 15, "X")        # and for when you can break a floor
r.box(16, 16, 19, 17)

r = Room("meadow", "The Pale Meadow", "asphodel", 44, -12, 60, 30)
r.box(0, 23, 59, 25)
r.box(3, 9, 56, 25)
r.roof(3, 56, 9, 3, 4)
r.fill(14, 24, 20, 25)
r.pit(25, 28, 26, 3)
r.fill(36, 23, 43, 25)
r.fill(38, 21, 41, 25)
r.pit(47, 50, 26, 3)
r.plank(48, 49, 23)
r.plank(29, 32, 22)
r.plank(22, 25, 19)
r.fill(3, 9, 9, 17)              # a shelf on the left, with something behind it
r.fill(3, 18, 12, 18)
r.box(3, 13, 7, 17)
r.box(8, 15, 9, 17, "%")
r.plank(15, 18, 18)
r.add("petal", 4, 17)
r.add("urn", 6, 17)
r.add("tablet", 32, 25, "heal")
r.add("tablet", 40, 20, "hyacinth")
r.box(44, 0, 47, 9)              # the way up to Lesbos, for a double jump
r.plank(42, 45, 17)
r.plank(47, 50, 13)
r.plank(44, 45, 9)
r.plank(46, 47, 5)
r.foe("mourner", (17, 23), (34, 25), (54, 25))
r.foe("crawler", (39, 20))
r.add("urn", 23, 18)

r = Room("grove", "The Listening Grove", "asphodel", 104, 0, 40, 18)
r.box(0, 11, 39, 13)
r.box(3, 3, 36, 13)
r.roof(3, 36, 3, 3, 2)
r.fill(16, 13, 29, 13)
r.add("bench", 19, 12)
r.add("person", 26, 12, "tiresias")
r.add("tablet", 35, 13, "thamyris")
r.add("person", 31, 13, "thamyris", **{"if": "boss_monychus"})
r.box(8, 14, 11, 15, "X")
r.add("person", 14, 13, "hermaphroditus", **{"if": "boss_monychus"})
r.box(8, 16, 11, 17)

r = Room("stalks", "The Tall Stalks", "asphodel", 144, -6, 56, 40)
r.box(0, 17, 12, 19)
r.box(3, 5, 52, 35)
r.roof(3, 52, 5, 2, 7)
r.box(50, 7, 55, 9)             # up and right: the feather
r.box(50, 33, 55, 35)           # down and right: the pines
r.fill(0, 20, 12, 24)           # ledge you arrive on
r.fill(3, 25, 9, 27)
r.fill(18, 22, 24, 24)
r.fill(30, 19, 35, 21)
r.plank(38, 41, 16)
r.plank(43, 46, 13)
r.fill(47, 10, 55, 12)
r.plank(26, 28, 27)
r.plank(14, 16, 29)
r.plank(20, 23, 32)
r.fill(34, 33, 41, 35)
r.pit(44, 47, 36, 3)
r.plank(7, 9, 17)
r.plank(12, 16, 14)
r.plank(5, 9, 11)
r.add("charm", 6, 10, "myrtle")
r.add("power", 6, 35, "throw")
r.foe("ker", (27, 14), (40, 25), (12, 30))
r.foe("bulb", (38, 32), (22, 21))
r.foe("crawler", (32, 18), (36, 32))
r.foe("mourner", (26, 35))
r.add("urn", 49, 9)
r.add("urn", 11, 35)

r = Room("feather", "Where the North Wind Rests", "asphodel", 200, -6, 40, 18)
r.box(0, 7, 5, 9)
r.box(3, 3, 36, 9)
r.roof(3, 36, 3, 2, 3)
r.pit(9, 12, 10, 3)
r.fill(17, 8, 19, 9)
r.pit(20, 23, 10, 3)
r.fill(24, 8, 25, 9)
r.foe("ker", (15, 5), (27, 4))
r.plank(13, 15, 6)
r.add("petal", 14, 5)
r.add("power", 33, 9, "dash")
r.add("tablet", 28, 9, "wind")

# ---- The Lapith Pines ----------------------------------------------------------

r = Room("pines", "The Pine Road", "pines", 200, 12, 64, 24)
r.box(0, 15, 5, 17)
r.box(3, 5, 60, 17)
r.roof(3, 60, 5, 3, 5)
r.box(58, 15, 63, 17)
r.pit(13, 20, 18, 4)            # needs the dash
r.fill(27, 16, 33, 17)
r.pit(36, 43, 18, 4)
r.plank(25, 28, 13)
r.plank(31, 34, 10)
r.plank(45, 48, 13)
r.plank(38, 41, 9)
r.add("charm", 40, 8, "root")
r.foe("hoplite", (30, 15), (52, 17))
r.foe("ker", (17, 9), (44, 9))
r.foe("bulb", (24, 17))
r.add("urn", 33, 9)
r.add("urn", 47, 12)
r.plank(53, 56, 9)
r.add("charm", 55, 8, "bow")
r.box(52, 0, 55, 5)               # up to the Bear, for a double jump
r.plank(52, 53, 3)

r = Room("den", "Under the Bear", "pines", 240, -8, 28, 20)
r.box(3, 4, 24, 14)
r.roof(3, 24, 4, 3, 11)
r.box(12, 15, 15, 19)
r.plank(14, 15, 18)
r.plank(12, 13, 16)
r.fill(3, 13, 7, 14)
r.add("person", 19, 14, "callisto")
r.add("tablet", 23, 14, "arktos")
r.add("charm", 5, 12, "stars")

r = Room("rest", "The Last Clearing", "pines", 264, 16, 32, 20)
r.box(0, 11, 31, 13)
r.box(3, 4, 28, 13)
r.roof(3, 28, 4, 3, 9)
r.add("bench", 11, 13)
r.add("tablet", 19, 13, "pines")
r.add("urn", 25, 13)

r = Room("arena", "The Pile", "pines", 296, 12, 38, 24)
r.box(0, 15, 35, 17)
r.box(2, 4, 35, 17)
r.box(1, 15, 1, 17, "|")
r.add("boss", 26, 17, "monychus", ax=2, ay=4, aw=34, ah=18)
r.add("pile", 31, 17, unless="boss_monychus")
r.add("person", 30, 17, "caeneus", **{"if": "boss_monychus"})

# ---- The Rabbit's Court --------------------------------------------------------

r = Room("well", "The Petition Well", "moon", 104, 18, 40, 34)
r.box(8, 0, 11, 3)
r.box(4, 3, 35, 29)
r.fill(4, 3, 6, 12)
r.fill(24, 3, 35, 9)
r.box(33, 27, 39, 29)
r.plank(8, 11, 4)
r.plank(13, 16, 7)
r.plank(7, 11, 10)
r.plank(14, 18, 13)
r.fill(20, 15, 27, 16)
r.plank(12, 15, 18)
r.fill(4, 20, 9, 21)
r.plank(13, 16, 23)
r.plank(19, 23, 26)
r.fill(4, 28, 8, 29)
r.add("tablet", 24, 14, "leveret")
r.add("urn", 5, 19)
r.add("urn", 6, 27)
r.foe("lantern", (19, 8), (29, 19))
r.foe("hopper", (28, 29))
r.box(33, 13, 35, 15)            # a high nook for later
r.fill(31, 16, 35, 17)
r.add("charm", 34, 15, "fruit")

r = Room("lanterns", "Lantern Walk", "moon", 144, 34, 56, 24)
r.box(0, 11, 55, 13)
r.box(3, 4, 52, 13)
r.roof(3, 34, 4, 2, 6)
r.roof(40, 52, 4, 2, 6)
r.pit(9, 13, 14, 3, "~")
r.fill(18, 12, 23, 13)
r.pit(27, 34, 14, 3, "~")
r.plank(30, 31, 11)
r.fill(40, 11, 44, 13)
r.plank(36, 38, 7)
r.add("charm", 37, 6, "sleeve")
r.add("urn", 47, 13)
r.foe("lantern", (22, 6), (36, 7))
r.foe("hopper", (21, 11), (49, 13))
r.foe("runner", (43, 10))

r = Room("archive", "The Office of Affairs of the Heart", "moon", 200, 36, 44, 30)
r.box(0, 9, 5, 11)
r.box(3, 3, 40, 11)
r.fill(30, 6, 40, 11)            # needs the second leap
r.box(38, 3, 43, 5)
r.box(4, 12, 9, 25)              # down to the stacks
r.box(4, 20, 38, 25)
r.fill(4, 12, 5, 19)
r.plank(6, 9, 15)
r.plank(6, 9, 18)
r.plank(6, 9, 12)
r.plank(6, 9, 22)
r.add("bench", 15, 11)
r.add("tablet", 11, 11, "drop")
r.add("person", 22, 11, "tuershen")
r.add("tablet", 27, 11, "shrine")
r.fill(18, 24, 22, 25)
r.pit(27, 32, 26, 3, "~")
r.foe("hopper", (14, 25))
r.foe("runner", (24, 25))
r.foe("lantern", (30, 21))
r.add("petal", 36, 25)
r.add("urn", 12, 25)

r = Room("tribunal", "The Second Hearing", "moon", 244, 36, 40, 24)
r.box(2, 3, 37, 15)
r.box(0, 3, 4, 5)
r.fill(2, 6, 4, 8)
r.box(1, 3, 1, 5, "|")
r.plank(6, 11, 11)
r.plank(28, 33, 11)
r.add("boss", 26, 15, "inspector", ax=2, ay=2, aw=36, ah=18)
r.add("person", 30, 15, "inspector", **{"if": "boss_inspector"})
r.add("notch", 20, 15, "", **{"if": "boss_inspector"})
r.add("charm", 35, 15, "peach", **{"if": "boss_inspector"})

# ---- Lesbos ----------------------------------------------------------------------

r = Room("stair", "The Singing Stair", "lesbos", 76, -46, 28, 34)
r.box(12, 28, 15, 33)
r.box(3, 3, 24, 29)
r.box(20, 4, 27, 6)
r.fill(20, 7, 24, 9)
r.plank(5, 9, 25)
r.plank(15, 18, 21)
r.plank(6, 10, 17)
r.plank(16, 19, 13)
r.plank(8, 12, 9)
r.fill(3, 22, 4, 23)
r.add("urn", 4, 21)
r.foe("page", (18, 18), (10, 12))
r.add("tablet", 22, 6, "remember")

r = Room("shore", "The Violet Shore", "lesbos", 104, -52, 60, 24)
r.box(0, 10, 59, 12)
r.box(3, 3, 56, 12)
r.roof(3, 56, 3, 2, 8)
r.fill(8, 11, 13, 12)
r.pit(17, 24, 13, 3, "~")
r.plank(20, 21, 10)
r.box(28, 13, 31, 23)            # the cave
r.plank(28, 29, 16)
r.plank(28, 31, 20)
r.box(24, 17, 27, 19)            # a hollow behind the rock
r.box(27, 17, 27, 19, "%")
r.add("charm", 25, 19, "shell")
r.plank(28, 31, 13)
r.fill(36, 10, 40, 12)
r.pit(43, 51, 13, 3, "~")
r.plank(46, 48, 10)
r.plank(38, 41, 6)
r.add("fragment", 40, 5, "frag1")
r.add("urn", 34, 12)
r.add("tablet", 26, 12, "drop")
r.foe("inkling", (12, 10), (38, 9))
r.foe("page", (22, 6), (26, 5), (47, 5))
r.foe("quill", (54, 5))

r = Room("antissa", "The Cave at Antissa", "lesbos", 120, -28, 36, 16)
r.box(12, 0, 15, 4)
r.box(3, 4, 32, 12)
r.roof(17, 32, 4, 2, 2)
r.plank(12, 14, 3)
r.plank(16, 18, 8)
r.pit(20, 24, 13, 2, "~")
r.add("person", 7, 12, "orpheus")
r.add("tablet", 12, 12, "head")
r.add("fragment", 29, 12, "frag2")
r.add("urn", 31, 12)
r.foe("inkling", (27, 12))

r = Room("house", "The House of the Muses", "lesbos", 164, -52, 40, 22)
r.box(0, 10, 39, 12)
r.box(3, 4, 36, 12)
r.roof(3, 36, 4, 1, 3)
r.add("bench", 10, 12)
r.add("person", 18, 12, "sappho")
r.add("person", 27, 12, "anactoria")
r.add("person", 21, 12, "atthis", **{"if": "sappho_whole"})
r.add("tablet", 33, 12, "best")

r = Room("stacks", "The Library of Scraps", "lesbos", 204, -62, 44, 40)
r.box(0, 20, 5, 22)
r.box(3, 4, 40, 35)
r.roof(3, 34, 4, 2, 1)
r.box(38, 5, 43, 7)
r.fill(3, 23, 10, 25)
r.fill(16, 25, 21, 27)
r.fill(27, 21, 32, 23)
r.fill(36, 8, 40, 10)
r.plank(34, 37, 17)
r.plank(25, 28, 13)
r.plank(30, 33, 10)
r.plank(15, 19, 17)
r.plank(6, 10, 14)
r.plank(22, 24, 31)
r.plank(12, 14, 30)
r.pit(26, 31, 36, 3, "^")
r.add("fragment", 38, 35, "frag3")
r.add("petal", 7, 13)
r.add("urn", 5, 35)
r.foe("quill", (14, 10), (24, 26), (33, 14))
r.foe("inkling", (19, 24), (20, 35), (30, 20))
r.foe("page", (24, 17), (9, 30), (35, 28))

r = Room("margins", "The Margins", "lesbos", 248, -64, 40, 24)
r.box(0, 7, 4, 9)
r.box(2, 3, 37, 15)
r.fill(2, 10, 4, 12)
r.box(1, 7, 1, 9, "|")
r.box(36, 13, 39, 15)
r.box(38, 13, 38, 15, "|")
r.plank(9, 13, 11)
r.plank(26, 30, 11)
r.add("boss", 28, 15, "scholiast", ax=2, ay=2, aw=36, ah=18)
r.add("notch", 20, 15, "", **{"if": "boss_scholiast"})
r.add("charm", 34, 15, "javelin", **{"if": "boss_scholiast"})

# ---- Tamoanchan --------------------------------------------------------------------

r = Room("terrace", "The Tobacco Terraces", "flower", 288, -60, 48, 22)
r.box(0, 9, 47, 17)
r.box(3, 3, 44, 17)
r.fill(0, 12, 11, 21)
r.fill(12, 14, 20, 21)
r.fill(21, 16, 27, 21)
r.fill(31, 15, 36, 21)
r.fill(41, 3, 47, 14)
r.box(40, 15, 47, 17)
r.roof(3, 40, 3, 3, 4)
r.plank(24, 27, 11)
r.plank(32, 35, 7)
r.add("tablet", 7, 11, "flowersong")
r.add("drum", 29, 17)
r.add("urn", 33, 6)
r.add("urn", 34, 14)
r.foe("cempa", (17, 13), (25, 15))
r.foe("monarch", (22, 7), (34, 10))

r = Room("song", "The House of Song", "flower", 336, -56, 40, 18)
r.box(0, 11, 39, 13)
r.box(3, 3, 36, 13)
r.roof(3, 36, 3, 2, 6)
r.add("bench", 9, 13)
r.add("tablet", 14, 13, "statue")
r.add("person", 20, 13, "xochipilli")
r.add("person", 27, 13, "coyote")
r.add("tablet", 33, 13, "modern")

r = Room("vines", "The Wall of Morning Glories", "flower", 376, -88, 28, 48)
r.box(0, 43, 5, 45)
r.box(3, 3, 24, 45)
r.fill(10, 20, 13, 39)
r.fill(3, 12, 15, 14)
r.fill(18, 7, 27, 9)
r.box(23, 4, 27, 6)
r.fill(21, 26, 24, 40)
r.plank(6, 8, 37)
r.plank(14, 15, 33)
r.add("petal", 23, 25)
r.add("urn", 5, 11)
r.add("urn", 22, 45)
r.add("drum", 18, 45)
r.foe("cempa", (11, 19), (8, 11))
r.foe("hummer", (18, 22), (7, 29))
r.foe("monarch", (19, 31))

r = Room("canopy", "Over the Flowering Tree", "flower", 404, -92, 56, 24)
r.box(0, 8, 8, 10)
r.box(3, 3, 52, 20)
r.fill(0, 11, 8, 23)
r.box(9, 19, 46, 20, "~")
r.fill(14, 12, 16, 23)
r.fill(23, 8, 25, 23)
r.fill(29, 3, 31, 11)
r.fill(34, 13, 37, 23)
r.box(47, 15, 55, 17)
r.fill(47, 18, 55, 23)
r.fill(50, 3, 55, 14)
r.plank(41, 43, 14)
r.add("tablet", 5, 10, "fast")
r.add("urn", 24, 7)
r.foe("hummer", (19, 8), (43, 10))
r.foe("monarch", (28, 14), (40, 9))
r.foe("cempa", (36, 12))

r = Room("dance", "Five Flower's Dancing Floor", "flower", 460, -90, 40, 24)
r.box(2, 3, 37, 15)
r.box(0, 13, 3, 15)
r.box(1, 13, 1, 15, "|")
r.box(36, 13, 39, 15)
r.box(38, 13, 38, 15, "|")
r.add("boss", 27, 15, "macuil", ax=2, ay=2, aw=36, ah=18)
r.add("person", 28, 15, "macuil", **{"if": "boss_macuil"})
r.add("notch", 18, 15, "", **{"if": "boss_macuil"})
r.add("charm", 34, 15, "anklet", **{"if": "boss_macuil"})

# ---- Leuke, the White Isle ------------------------------------------------------------

r = Room("landing", "The Landing", "leuke", 500, -90, 44, 26)
r.box(0, 13, 10, 15)
r.box(3, 3, 40, 22)
r.fill(0, 16, 10, 25)
r.fill(22, 10, 43, 25)
r.box(38, 7, 43, 9)
r.fill(41, 3, 43, 6)
r.roof(3, 38, 3, 2, 2)
r.box(17, 7, 19, 22, "w")
r.plank(24, 27, 7)
r.add("person", 13, 22, "kalais")
r.add("tablet", 7, 15, "wind")
r.add("urn", 21, 22)
r.add("urn", 25, 6)
r.plank(32, 35, 6)
r.add("petal", 34, 5)
r.foe("gull", (13, 6), (31, 5))
r.foe("whirl", (30, 9))

r = Room("isle", "The House on the White Isle", "leuke", 544, -94, 44, 20)
r.box(0, 11, 43, 13)
r.box(3, 3, 40, 13)
r.roof(3, 40, 3, 2, 5)
r.add("tablet", 5, 13, "leuke")
r.add("bench", 10, 13)
r.add("person", 16, 13, "achilles")
r.add("person", 19, 13, "patroclus")
r.add("tablet", 24, 13, "myrmidons")
r.add("person", 30, 13, "iphis")
r.add("person", 33, 13, "ianthe")
r.add("tablet", 38, 13, "isis")

r = Room("gale", "The Long Gust", "leuke", 588, -110, 60, 40)
r.box(0, 27, 8, 29)
r.box(3, 3, 56, 36)
r.fill(0, 30, 9, 39)
r.fill(0, 3, 6, 26)
r.box(10, 36, 46, 36, "^")
r.box(12, 13, 14, 35, "w")
r.fill(18, 18, 22, 21)
r.box(25, 9, 27, 35, "w")
r.fill(30, 3, 32, 17)
r.fill(35, 24, 39, 27)
r.box(42, 7, 44, 35, "w")
r.fill(47, 8, 59, 39)
r.box(50, 5, 59, 7)
r.fill(57, 3, 59, 4)
r.plank(17, 20, 9)
r.plank(35, 38, 14)
r.add("petal", 18, 8)
r.add("urn", 36, 13)
r.add("urn", 21, 17)
r.foe("gull", (18, 5), (37, 9), (29, 24))
r.foe("thrower", (37, 23), (52, 7))
r.foe("whirl", (20, 17))

r = Room("summit", "The West Wind's Door", "leuke", 648, -118, 44, 24)
r.box(2, 3, 41, 15)
r.box(40, 13, 43, 15)
r.box(42, 13, 42, 15, "|")
r.box(0, 13, 3, 15)
r.box(1, 13, 1, 15, "|")
r.add("boss", 30, 15, "zephyrus", ax=2, ay=2, aw=40, ah=18)
r.add("person", 30, 15, "zephyrus", **{"if": "boss_zephyrus"})
r.add("notch", 21, 15, "", **{"if": "boss_zephyrus"})

# ---- Lethe -------------------------------------------------------------------------------

r = Room("fall", "The Long Way Down", "lethe", 692, -108, 24, 80)
r.box(0, 3, 20, 5)
r.box(3, 3, 20, 77)
r.fill(3, 6, 6, 9)
r.fill(12, 13, 20, 15)
r.fill(3, 23, 12, 25)
r.fill(16, 33, 20, 36)
r.fill(3, 42, 8, 45)
r.fill(12, 52, 20, 54)
r.fill(3, 62, 10, 64)
r.plank(8, 11, 19)
r.plank(13, 15, 29)
r.plank(8, 11, 38)
r.plank(12, 15, 47)
r.plank(5, 8, 57)
r.plank(12, 16, 68)
r.box(20, 75, 23, 77)
r.add("urn", 19, 12)
r.add("urn", 4, 41)
r.add("tablet", 5, 77, "daughter")
r.add("petal", 19, 51)
r.foe("wisp", (14, 22), (6, 35), (15, 60))
r.foe("nameless", (7, 22), (6, 61), (15, 77))

r = Room("bank", "The Near Bank", "lethe", 716, -44, 60, 22)
r.box(0, 11, 59, 13)
r.box(3, 3, 56, 13)
r.roof(3, 56, 3, 2, 4)
r.add("bench", 9, 13)
r.add("tablet", 14, 13, "narcissus")
r.add("person", 19, 13, "narcissus")
r.pit(22, 27, 14, 3, "~")
r.plank(24, 25, 11)
r.add("person", 32, 13, "karpos")
r.add("person", 35, 13, "kalamos")
r.pit(39, 47, 14, 3, "~")
r.plank(42, 44, 11)
r.add("tablet", 52, 13, "two")
r.add("tablet", 37, 13, "lethe")

r = Room("under", "Where the Names Go", "lethe", 776, -50, 52, 34)
r.box(0, 17, 8, 19)
r.box(3, 4, 48, 29)
r.roof(3, 48, 4, 3, 1)
r.fill(0, 20, 8, 33)
r.box(9, 29, 42, 30, "~")
r.fill(13, 22, 16, 33)
r.fill(21, 17, 24, 33)
r.fill(26, 4, 28, 13)
r.fill(31, 12, 34, 33)
r.fill(39, 20, 41, 33)
r.box(43, 27, 51, 29)
r.fill(43, 30, 51, 33)
r.fill(49, 4, 51, 26)
r.plank(5, 9, 11)
r.plank(15, 18, 9)
r.add("urn", 6, 10)
r.add("petal", 16, 8)
r.add("urn", 32, 11)
r.foe("wisp", (12, 15), (29, 18), (37, 13))
r.foe("nameless", (22, 16), (33, 11), (46, 29))

r = Room("mouth", "The Mouth of the River", "lethe", 828, -36, 44, 24)
r.box(2, 3, 41, 15)
r.box(0, 13, 3, 15)
r.box(1, 13, 1, 15, "|")
r.box(40, 13, 43, 15)
r.box(42, 13, 42, 15, "|")
r.add("boss", 29, 15, "lethe", ax=2, ay=2, aw=40, ah=18)

r = Room("thin", "Where the Water Ends", "thread", 872, -36, 40, 24)
r.box(0, 13, 36, 15)
r.box(3, 3, 36, 15)
r.roof(3, 36, 3, 1, 3)
r.add("bench", 9, 15)
r.add("tablet", 15, 15, "heaven")
r.add("person", 27, 15, "apollo")

# ---- Kurnugi, the Land of No Return ------------------------------------------------------

r = Room("gates", "The Seven Gates", "kur", 0, 18, 44, 44)
r.box(3, 1, 40, 39)
r.box(16, 0, 19, 0)
r.roof(3, 9, 1, 1, 2)
for k in range(7):                # seven floors, with the way down at alternate ends
    y = 5 + 5 * k
    left = k % 2 == 1
    r.fill(9 if left else 3, y, 40 if left else 34, y)
    r.plank(4 if left else 36, 7 if left else 39, y + 2)
    r.add("arch", 27 if left else 14, y - 1, str(k + 1))
r.plank(16, 19, 2)
r.add("tablet", 24, 4, "kurnugi")
r.foe("plumed", (24, 14), (18, 24), (24, 34))
r.foe("ker", (30, 17), (12, 27))
r.add("urn", 33, 14)
r.add("urn", 4, 24)
r.box(38, 37, 43, 39)
r.add("person", 20, 39, "gilgamesh", unless="reunited")

r = Room("dust", "The House of Dust", "kur", 44, 44, 44, 26)
r.box(3, 3, 40, 21)
r.box(0, 11, 3, 13)
r.roof(3, 40, 3, 2, 6)
r.fill(0, 14, 12, 25)
r.add("bench", 5, 13)
r.add("person", 10, 13, "asushunamir")
r.plank(13, 15, 19)
r.plank(13, 15, 16)
r.add("tablet", 18, 21, "assinnu")
r.fill(25, 8, 28, 25)             # only a climber gets over
r.add("urn", 26, 7)
r.add("urn", 21, 21)
r.foe("plumed", (22, 21), (32, 21))
r.add("person", 36, 21, "enkidu")
r.add("person", 38, 21, "gilgamesh", **{"if": "reunited"})
r.add("tablet", 30, 21, "friend")
r.foe("wisp", (20, 8))
r.box(41, 19, 43, 21)

r = Room("irkalla", "Where the Queen Sits", "kur", 88, 52, 38, 20)
r.box(2, 2, 35, 13)
r.box(0, 11, 3, 13)
r.box(1, 11, 1, 13, "|")
r.add("boss", 26, 13, "namtar", ax=2, ay=2, aw=34, ah=16)
r.add("notch", 31, 13, **{"if": "boss_namtar"})


# ---- Checks ----------------------------------------------------------------------

def check():
    bad = 0
    at = {}
    for r in ROOMS:
        for y in range(r.h):
            for x in range(r.w):
                k = (r.x + x, r.y + y)
                if k in at:
                    print("overlap", r.id, at[k][0].id, k); bad += 1; break
                at[k] = (r, r.c[y][x])
    for r in ROOMS:
        links = set()
        for y in range(r.h):
            for x in range(r.w):
                if r.c[y][x] in "#X%":
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < r.w and 0 <= ny < r.h:
                        continue
                    o = at.get((r.x + nx, r.y + ny))
                    if not o or o[1] in "#":
                        print("open edge leads nowhere:", r.id, x, y); bad += 1
                    else:
                        links.add(o[0].id)
        for t in r.things:
            x, y = t["x"], t["y"]
            if r.c[y][x] in "#^X%~":
                print("thing buried:", r.id, t); bad += 1
            elif t["k"] != "foe" or t["v"] not in ("ker", "lantern", "page", "quill", "hummer", "monarch", "gull", "wisp"):
                if y + 1 < r.h and r.c[y + 1][x] not in "#-X":
                    print("thing floats:", r.id, t); bad += 1
        print(f"{r.id:10} {r.w}x{r.h}  ->", ", ".join(sorted(links)))
    return bad


if __name__ == "__main__":
    if "-v" in sys.argv:
        for r in ROOMS:
            print(r.id)
            print("\n".join("".join(q) for q in r.c))
    bad = check()
    if bad:
        sys.exit("%d problems" % bad)
    for f in os.listdir(OUT):
        if f.endswith(".json"):
            os.remove(os.path.join(OUT, f))
    for r in ROOMS:
        r.save()
    print(len(ROOMS), "rooms saved")
