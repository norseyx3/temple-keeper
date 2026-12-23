"""Draws the placeholder places, like scenes painted on a vase.

  python3 tools/places.py [name ...]   -> art/places/<name>.png (1600x900)
"""
import math, pathlib, random, sys
from portraits import enoptra, masks, p, c, e, meander, raster, INK, CREAM

OUT = pathlib.Path(__file__).resolve().parent.parent / "art" / "places"
W, H = 1600, 900
BLACK, CLAY = "#201410", "#c26b38"


def rect(x, y, w, h, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" {extra}/>'


def ground(top, bottom, floor, key):
    s = f'<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient></defs>'
    s += rect(0, 0, W, H, "url(#g)")
    return s, rect(0, 690, W, 210, floor) + rect(0, 686, W, 8, INK) + rect(0, 0, W, 62, BLACK) + meander(12, 16, 42, 30, key, 5) + rect(0, 62, W, 5, key)


def column(x, y0, y1, w=64, col=CREAM, ink=INK):
    s = p(f"M{x-w*.5} {y1} L{x-w*.4} {y0+40} H{x+w*.4} L{x+w*.5} {y1} Z", col, ink, 5)
    for i in (-.24, -.08, .08, .24):
        s += p(f"M{x+w*i*1.2} {y1-6} L{x+w*i} {y0+44}", "none", ink, 3)
    s += p(f"M{x-w*.4} {y0+40} C{x-w*.5} {y0+22} {x-w*.7} {y0+22} {x-w*.72} {y0+18} H{x+w*.72} C{x+w*.7} {y0+22} {x+w*.5} {y0+22} {x+w*.4} {y0+40} Z", col, ink, 5)
    return s + p(f"M{x-w*.8} {y0} h{w*1.6} v18 h{-w*1.6} Z M{x-w*.75} {y1-16} h{w*1.5} v16 h{-w*1.5} Z", col, ink, 5)


def tree(x, y, s, leaf, seed=1, fruit=None):
    r = random.Random(seed)
    o = p(f"M{x-16*s} {y} C{x-4*s} {y-90*s} {x-34*s} {y-130*s} {x-70*s} {y-190*s} M{x+14*s} {y} C{x+6*s} {y-100*s} {x+30*s} {y-150*s} {x+76*s} {y-200*s} M{x} {y} C{x+4*s} {y-100*s} {x-10*s} {y-170*s} {x+4*s} {y-250*s}", "none", BLACK, 20 * s)
    for _ in range(int(120)):
        a, d = r.random() * 6.28, math.sqrt(r.random())
        px, py = x + math.cos(a) * d * 160 * s, y - 230 * s + math.sin(a) * d * 95 * s
        o += e(round(px), round(py), 7 * s, 22 * s, r.choice(leaf), rot=round(r.random() * 180))
        if fruit and r.random() < .16:
            o += c(round(px + 10), round(py + 8), 7 * s, fruit)
    return o


def vase(x, y, s, body=CLAY, band=BLACK):
    return p(f"M{x-20*s} {y} L{x-26*s} {y-8*s} C{x-70*s} {y-60*s} {x-62*s} {y-120*s} {x-24*s} {y-140*s} L{x-20*s} {y-176*s} L{x-34*s} {y-188*s} H{x+34*s} L{x+20*s} {y-176*s} L{x+24*s} {y-140*s} C{x+62*s} {y-120*s} {x+70*s} {y-60*s} {x+26*s} {y-8*s} L{x+20*s} {y} Z", body, INK, 5) + p(f"M{x-56*s} {y-72*s} H{x+56*s}", "none", band, 14 * s) + p(f"M{x-22*s} {y-168*s} C{x-70*s} {y-170*s} {x-66*s} {y-120*s} {x-46*s} {y-116*s} M{x+22*s} {y-168*s} C{x+70*s} {y-170*s} {x+66*s} {y-120*s} {x+46*s} {y-116*s}", "none", INK, 7 * s)


def brazier(x, y, s=1):
    f = p(f"M{x-34*s} {y-150*s} C{x-50*s} {y-210*s} {x-6*s} {y-220*s} {x-8*s} {y-270*s} C{x+34*s} {y-240*s} {x+50*s} {y-190*s} {x+32*s} {y-150*s} Z", "#e8892b", INK, 4) + p(f"M{x-14*s} {y-150*s} C{x-22*s} {y-186*s} {x+4*s} {y-196*s} {x+2*s} {y-220*s} C{x+24*s} {y-196*s} {x+22*s} {y-170*s} {x+12*s} {y-150*s} Z", "#f7d774")
    return c(x, y - 200 * s, 150 * s, "#f7b45422") + c(x, y - 200 * s, 95 * s, "#f7b45430") + f + p(f"M{x-52*s} {y-150*s} H{x+52*s} C{x+44*s} {y-112*s} {x-44*s} {y-112*s} {x-52*s} {y-150*s} Z M{x} {y-118*s} L{x-40*s} {y} M{x} {y-118*s} L{x+40*s} {y} M{x} {y-118*s} V{y}", "#5a4030", INK, 8 * s)


def waves(y, col, n=26, s=62, ink=5):
    """The running dog, the vase painter's sea."""
    d = ""
    for i in range(n):
        x = i * s
        d += f"M{x} {y+20} C{x+s*.1} {y-34} {x+s*.8} {y-34} {x+s*.74} {y-4} C{x+s*.7} {y+10} {x+s*.42} {y+6} {x+s*.46} {y-8} M{x+s*.74} {y-4} C{x+s*.7} {y+14} {x+s*.9} {y+20} {x+s} {y+20} "
    return p(d, "none", col, ink)


def star(x, y, r, col=CREAM):
    pts = " L".join(f"{x+math.sin(k*math.pi/4)*(r if k%2==0 else r*.3):.1f} {y-math.cos(k*math.pi/4)*(r if k%2==0 else r*.3):.1f}" for k in range(8))
    return f'<path d="M{pts} Z" fill="{col}"/>'


def pediment(x, y, w, h, col=CREAM):
    s = p(f"M{x} {y} L{x+w/2} {y-h} L{x+w} {y} Z", col, INK, 7) + p(f"M{x+60} {y-14} L{x+w/2} {y-h+30} L{x+w-60} {y-14} Z", "#a4512c", INK, 4)
    return s + rect(x - 10, y, w + 20, 40, col, f'stroke="{INK}" stroke-width="6"')


def gate():
    s, f = ground("#e0a25e", "#b9602f", "#8a4a2a", "#e0a25e")
    s += c(1240, 230, 92, "#f3d9a0") + "".join(p(f"M{1240+math.cos(a/8*math.pi)*112} {230+math.sin(a/8*math.pi)*112} l{math.cos(a/8*math.pi)*44} {math.sin(a/8*math.pi)*44}", "none", "#f3d9a0", 7) for a in range(16))
    s += p("M0 690 L0 520 L160 420 L300 520 L420 470 L600 690 Z M1000 690 L1180 500 L1320 560 L1460 430 L1600 540 V690 Z", BLACK, BLACK, 1)
    s += pediment(440, 270, 720, 170) + c(800, 200, 34, "#e6b63c", INK, 5) + star(800, 200, 30, INK)
    s += rect(520, 310, 560, 380, "#2b1a18") + "".join(e(800, 640 - i * 40, 250 - i * 30, 34, f"#6d4f7a", op=.12 + i * .03) for i in range(7))
    s += "".join(column(x, 310, 690, 78) for x in (490, 670, 930, 1110)) + tree(180, 700, 1.1, ["#4b5a28", "#6d7d38"], 3) + vase(1330, 706, .8)
    return s + f


def dorm():
    s, f = ground("#8a4a30", "#6b3626", "#4a2a20", "#d08b52")
    s += p("M1050 150 h330 v300 h-330 Z", "#26304e", INK, 10) + "".join(star(1080 + (i * 97) % 280, 180 + (i * 61) % 230, 7 + i % 4 * 3) for i in range(12)) + p("M1215 150 v300 M1050 300 h330", w=10)
    for x, col in ((90, "#a8433a"), (560, "#2f6f6d")):
        s += p(f"M{x} 690 V560 H{x+380} V690 M{x} 560 V500 C{x} 470 {x+60} 470 {x+60} 500 V560", "none", BLACK, 18) + p(f"M{x+8} 556 C{x+100} 524 {x+300} 524 {x+374} 556 L{x+382} 640 H{x+4} Z", col, INK, 6) + meander(x + 20, 600, 11, 24, CREAM, 4) + p(f"M{x+16} 548 C{x+20} 500 {x+110} 500 {x+118} 546 Z", CREAM, INK, 6)
    s += p("M80 300 H520 M640 300 H980", "none", BLACK, 14) + "".join(vase(x, 294, .5, k) for x, k in ((130, CLAY), (220, "#d9b27a"), (330, CLAY), (700, "#d9b27a"), (900, CLAY)))
    s += '<g transform="translate(1444 296) scale(.18)">' + enoptra("neutral") + "</g>"
    return s + p("M1180 690 V560 H1500 V690 M1150 560 H1530", "none", BLACK, 16) + brazier(1450, 552, .5) + p("M1220 552 l60 -30 l70 22 l-20 14 Z M1330 548 l40 -26 l34 26 Z", CLAY, INK, 4) + f


def grove():
    s, f = ground("#d8b66f", "#8f8a45", "#54592c", "#d8b66f")
    s += p("M0 690 C200 560 400 600 620 640 C900 560 1200 540 1600 640 V690 Z", "#6f7437", INK, 1)
    for x, k, i in ((150, 1.5, 1), (480, 1.15, 5), (1110, 1.2, 8), (1440, 1.6, 4)):
        s += tree(x, 700, k, ["#3f4d24", "#5e6e30", "#8c9a4a"], i, "#2a1a2a")
    s += p("M640 700 C660 640 950 640 970 700 Z", "#58b0ae", INK, 6) + waves(676, CREAM, 5, 58, 4).replace("<path", '<path transform="translate(664 0)"', 1) + vase(1010, 704, .6)
    return s + f


def shrine():
    s, f = ground("#6a4170", "#a6563a", "#3d2430", "#d9b27a")
    s += c(800, 330, 236, "#2b1b30", "#d9b27a", 8) + c(800, 330, 196, "none", "#d9b27a", 4)
    s += "".join(star(800 + math.cos(i * 2.4) * (30 + i * 9), 330 + math.sin(i * 2.4) * (30 + i * 9), 6 + i % 5 * 3) for i in range(18)) + p("M690 250 L760 300 L830 270 L900 340 L870 430 M760 300 L740 400", "none", "#d9b27a", 3)
    s += "".join(column(x, 110, 690, 80, "#d9b89a") for x in (130, 400, 1200, 1470)) + rect(60, 90, 1480, 24, "#d9b89a")
    s += p("M730 690 L760 560 M870 690 L840 560 M800 690 V560 M700 560 C720 610 880 610 900 560 Z", "#c9922f", INK, 12) + "".join(p(f"M{800+d} 540 C{760+d} 470 {860+d} 430 {810+d} 350", "none", "#e9d9c566", 16) for d in (-40, 0, 36))
    return s + brazier(270, 700, .8) + brazier(1335, 700, .8) + f


def forge():
    s, f = ground("#7a2f1c", "#c65a22", "#33201a", "#e8892b")
    s += p("M560 690 V330 C560 200 1040 200 1040 330 V690 Z", "#3a2620", INK, 10) + p("M650 690 V420 C650 330 950 330 950 420 V690 Z", "#f0a03a", INK, 8) + p("M690 690 C660 560 760 560 750 460 C830 500 810 560 850 540 C920 600 900 640 910 690 Z", "#f7dc7c", INK, 4) + c(800, 520, 330, "#f7b45422")
    for i in range(6):
        s += p(f"M{570+ (i%2)*20} {380+i*52} h58 M{972+(i%2)*10} {380+i*52} h58", w=5)
    s += p("M90 230 H480 M1120 230 H1510", "none", BLACK, 14)
    for i, x in enumerate((130, 200, 270, 340, 420, 1160, 1240, 1320, 1400, 1470)):
        s += p(f"M{x} 236 V{330+i%3*30}", "none", BLACK, 9) + (p(f"M{x-28} {330+i%3*30} h56 v34 h-56 Z", "#8b8f93", INK, 5) if i % 2 else p(f"M{x} {330+i%3*30} c-26 20 -26 50 0 64 c26 -14 26 -44 0 -64", "none", "#c9922f", 9))
    s += p("M1140 690 L1170 610 H1130 C1130 580 1100 570 1080 556 H1360 V600 L1290 612 L1320 690 Z", "#54504f", INK, 7) + c(330, 560, 108, "#c9922f", INK, 9) + c(330, 560, 70, "none", INK, 5) + star(330, 560, 62, INK)
    return s + f


def gallery():
    s, f = ground("#cfae84", "#a46a46", "#6e4a3a", "#8c2f22")
    s += rect(60, 100, 1480, 26, CREAM, f'stroke="{INK}" stroke-width="5"')
    for x in (120, 620, 980, 1480):
        s += column(x, 126, 690, 74)
    M = "#ddd2bd"
    def statue(x, d):
        return p(f"M{x-80} 690 v-80 h160 v80 Z", "#b9a88c", INK, 6) + p(d, M, INK, 6)
    s += statue(300, "M250 610 L262 440 C240 420 236 370 262 350 L282 338 C262 300 270 262 300 262 C332 262 338 300 320 338 L344 350 C372 340 400 300 412 260 L432 270 C424 330 396 380 352 400 L342 440 L356 610 Z")
    s += statue(800, "M740 610 C742 540 720 500 742 450 C730 420 740 380 772 368 C756 326 774 290 802 290 C832 290 846 326 828 368 C862 380 870 420 858 450 C882 500 858 540 862 610 Z") + p("M772 450 C790 480 812 480 830 450 M770 520 C780 560 770 590 772 606 M826 520 C818 560 830 590 826 606", w=4)
    s += statue(1230, "M1176 610 L1186 470 L1150 400 L1168 390 L1206 420 C1196 390 1206 370 1220 362 C1202 320 1214 284 1240 284 C1270 284 1280 322 1260 362 L1290 380 L1296 480 L1280 540 L1290 610 Z")
    return s + p("M1390 690 l-20 -60 l60 -20 l40 44 l-14 36 Z M1330 690 l14 -24 l30 24 Z", M, INK, 5) + f


def labyrinth():
    s, f = ground("#50614b", "#8a6a44", "#33342a", "#8c9a4a")
    for i, (w, col) in enumerate(((1500, "#7d7a5a"), (1080, "#69694e"), (700, "#575a45"), (400, "#454a3a"))):
        x, t = 800 - w / 2, 130 + i * 70
        s += p(f"M{x} 690 V{t} H{x+w} V690 H{x+w-110+i*14} V{t+90} H{x+110-i*14} V690 Z", col, INK, 6)
        for k in range(9):
            s += p(f"M{x+12} {t+110+k*54} h{80-i*12} M{x+w-90+i*12} {t+110+k*54} h{78-i*12}", w=3)
    s += rect(658, 430, 284, 260, "#1c1a18") + brazier(800, 690, .5)
    r = random.Random(4)
    for side in (60, 1540):  # ivy
        for _ in range(110):
            s += e(round(side + r.gauss(0, 52)), round(130 + r.random() ** 1.4 * 480), 9, 15, r.choice(["#4b5a28", "#6d7d38", "#8c9a4a"]), rot=r.randrange(180))
    # Asterion's red thread
    return s + f + p("M0 800 C260 730 420 850 640 760 C740 716 760 700 800 690", "none", "#c23b2b", 6)


def cove():
    s, f = ground("#e6b98a", "#5a8f98", "#c69a62", "#e6c260")
    s += c(420, 330, 80, "#f3d9a0") + rect(0, 420, W, 270, "#2f7f88") + "".join(waves(450 + i * 44, ["#9ad0c8", "#5cbab2", "#bfe0d2"][i % 3], 26, 62, 5 + i % 2) for i in range(6))
    s += p("M1600 200 L1470 240 L1420 340 L1330 380 L1280 520 L1160 600 L1120 700 H1600 Z", BLACK, INK, 6) + p("M1470 250 l-20 70 M1400 370 l-20 90 M1500 330 l-30 120 M1560 260 l-14 90", "none", "#6b4a3a", 6)
    s += p("M560 440 C600 500 840 500 900 430 C880 430 860 440 850 446 L590 448 C580 430 560 420 540 426 Z", "#5a331b", INK, 6) + p("M720 446 V250 M640 270 H800", w=9) + p("M650 274 C630 340 640 390 660 410 H784 C800 380 806 330 792 274 Z", CREAM, INK, 6) + p("M720 300 v80 M694 306 q0 34 26 34 q26 0 26 -34", "none", "#2f7f88", 9)
    return s + f + e(1040, 760, 26, 16, CREAM, INK, 4) + p("M200 780 q20 -30 44 0 q-22 14 -44 0 Z", "#e8a08a", INK, 4)


def hall():
    s, f = ground("#a3422a", "#c97a3e", "#5a2a20", "#e6b63c")
    s += "".join(column(x, 90, 690, 76) for x in (80, 420, 1180, 1520))
    s += p("M0 90 C200 190 330 190 420 96 C560 230 1040 230 1180 96 C1270 190 1400 190 1600 90", "none", "#6d7d38", 20) + "".join(c(x, y, 11, "#8c2f5a") for x, y in ((210, 170), (300, 160), (600, 180), (720, 196), (880, 196), (1000, 180), (1300, 160), (1390, 170)))
    s += c(800, 370, 104, "#e6b63c", INK, 8) + p("M800 290 L770 370 H804 L782 450 L846 350 H812 L836 290 Z", CREAM, INK, 5)
    for x in (190, 1000):
        s += p(f"M{x} 690 V590 H{x+400} V690", "none", BLACK, 16) + p(f"M{x-30} 560 H{x+430} V592 H{x-30} Z", "#8a5a34", INK, 6) + vase(x + 60, 556, .5) + vase(x + 340, 556, .42, "#d9b27a") + p(f"M{x+140} 556 C{x+150} 590 {x+270} 590 {x+280} 556 Z", CLAY, INK, 5) + "".join(c(x + 165 + i * 22, 546 - (i % 2) * 12, 14, k, INK, 3) for i, k in enumerate(("#8c2f5a", "#6d7d38", "#8c2f5a", "#c9922f", "#6d7d38")))
    s += '<g transform="translate(196 296) scale(.25)">' + masks("neutral") + "</g>"
    return s + brazier(800, 700, .9) + f


def market():
    s, f = ground("#e8c07c", "#cf8248", "#9c6238", "#b8391f")
    s += p("M0 690 V430 H120 V370 H260 V450 H420 V400 H560 V690 Z M1040 690 V420 H1190 V360 H1330 V440 H1480 V390 H1600 V690 Z", "#a85f38", INK, 5)
    for x, a in ((120, "#b8391f"), (620, "#2f6f6d"), (1110, "#c9922f")):
        s += p(f"M{x} 690 V380 M{x+380} 690 V380", "none", BLACK, 14) + p(f"M{x-10} 560 H{x+390} V690 H{x-10} Z", "#8a5a34", INK, 6)
        for i in range(6):
            s += p(f"M{x-30+i*73.4} 380 L{x+10+i*60} 290 H{x+70+i*60} L{x+43.4+i*73.4} 380 C{x+43+i*73} 420 {x-30+i*73.4} 420 {x-30+i*73.4} 380 Z", a if i % 2 else CREAM, INK, 5)
        s += vase(x + 60, 560, .5) + vase(x + 330, 560, .55, "#d9b27a") + "".join(c(x + 130 + i * 30, 546 - (i % 2) * 14, 17, ["#c23b2b", "#6d7d38", "#e0a02c"][(i + x) % 3], INK, 4) for i in range(5))
    return s + f


def throne():
    s, f = ground("#2c3a62", "#7f5a58", "#2b2438", "#e6b63c")
    s += "".join(column(x, 90, 690, 92, "#cfc3b4") for x in (120, 380, 1220, 1480))
    s += p("M500 690 v-40 h600 v40 Z M560 650 v-40 h480 v40 Z", "#b9a88c", INK, 6)
    s += p("M640 610 V260 C700 190 900 190 960 260 V610 Z", "#c9922f", INK, 9) + p("M690 480 V290 C740 250 860 250 910 290 V480 Z", "#29406e", INK, 7) + p("M620 610 V440 H690 V520 H910 V440 H980 V610 Z", "#c9922f", INK, 9) + p("M812 300 L776 380 H806 L786 460 L848 356 H816 L836 300 Z", "#f7d774", INK, 5)
    return s + brazier(500, 640, .7) + brazier(1100, 640, .7) + f


def rooftop():
    s, f = ground("#141a38", "#4a3560", "#2a1f2e", "#8f9ad0")
    r = random.Random(9)
    s += "".join(star(r.randrange(W), r.randrange(80, 520), r.choice((5, 7, 9, 14))) for _ in range(90)) + c(1220, 220, 74, CREAM) + c(1190, 206, 66, "#1d2142")
    s += p("M430 170 L520 220 L600 190 L690 250 L660 340 L560 330 L520 220", "none", "#8f9ad0", 3) + "".join(star(x, y, 17, "#f7d774") for x, y in ((430, 170), (520, 220), (600, 190), (690, 250), (660, 340), (560, 330)))
    s += p("M0 690 V600 L200 520 L420 610 V690 Z M1000 690 L1220 560 L1440 690 Z M1440 690 V600 H1600 V690 Z", "#120d16", "#120d16", 1)
    return s + p("M0 640 H1600 M0 690 H1600", "none", "#6b5470", 12) + "".join(p(f"M{x} 640 V690", "none", "#6b5470", 14) for x in range(40, 1600, 90)) + f


PLACES = dict(gate=gate, dorm=dorm, grove=grove, shrine=shrine, forge=forge, gallery=gallery, labyrinth=labyrinth, cove=cove, hall=hall, market=market, throne=throne, rooftop=rooftop)

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    raster([dict(svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">{PLACES[k]()}</svg>', out=str(OUT / f"{k}.png"), w=W, h=H) for k in sys.argv[1:] or PLACES])
