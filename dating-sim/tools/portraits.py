"""Draws every placeholder portrait in a Greek vase style.

  python3 tools/portraits.py            all portraits -> art/portraits/<who>_<mood>.png
  python3 tools/portraits.py manto      only one person
  python3 tools/portraits.py --sheet out.png    contact sheet for checking

These are stand-ins: any PNG drawn by hand with the same name replaces one.
"""
import json, math, pathlib, random, subprocess, sys, tempfile

OUT = pathlib.Path(__file__).resolve().parent.parent / "art" / "portraits"
W, H = 800, 1000
INK = "#1b100c"
CREAM = "#f3e3c3"
MOODS = ["neutral", "smile", "laugh", "sad", "angry", "shy", "surprised"]


def p(d, fill="none", stroke=INK, w=6, extra=""):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def c(x, y, r, fill, stroke="none", w=0):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{w}"/>'


def e(x, y, rx, ry, fill, stroke="none", w=0, rot=0, op=1):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" opacity="{op}" transform="rotate({rot} {x} {y})"/>'


def meander(x, y, n, s, col, w=5):
    """A running Greek key, n units long, s tall."""
    out = ""
    for i in range(n):
        a = x + i * s * 1.25
        out += p(f"M{a} {y+s} V{y} H{a+s} V{y+s*.72} H{a+s*.38} V{y+s*.4} H{a+s*.66} M{a} {y+s} M{a+s} {y+s*.72} M{a} {y+s} H{a+s*1.25}", "none", col, w)
    return out


# ---------------------------------------------------------------- bodies
def up(s, dy=70):
    return f'<g transform="translate(0 {-dy})">{s}</g>'


def shoulders(skin, cloth, trim, broad=0, neck=0, bare=False):
    """A frontal torso, as vase painters did under a profile head."""
    b, n = broad, neck
    s = p(f"M{338-n} 470 C{345-n} 560 {340-n} 610 {300-b} 640 C{210-b} 665 {140-b} 700 {112-b} 790 L{84-b} 1110 H{716+b} L{690+b} 790 C{662+b} 700 {590+b} 665 {505+b} 640 C{470+n} 612 {462+n} 560 {470+n} 440 Z", skin)
    s += p(f"M{318} 668 C350 690 380 694 400 688 M{492} 668 C465 690 440 694 420 688", w=4)
    if not bare:
        s += p(f"M{232-b} 662 C{262-b} 700 300 760 400 772 C500 760 {545+b} 700 {576+b} 662 C{640+b} 682 {676+b} 730 {694+b} 800 L{716+b} 1110 H{84-b} L{108-b} 800 C{126-b} 730 {170-b} 682 {232-b} 662 Z", cloth)
        for x0, x1 in ((250, 180), (300, 262), (350, 335), (400, 400), (450, 468), (500, 540), (552, 622)):
            y0 = 772 - abs(x0 - 400) * .42
            s += p(f"M{x0} {y0+14} C{(x0*2+x1)/3} 860 {x1} 920 {x1} 1110", w=4)
        s += p(f"M{232-b} 662 C{262-b} 700 300 760 400 772 C500 760 {545+b} 700 {576+b} 662", "none", trim, 16)
        s += p(f"M{232-b} 662 C{262-b} 700 300 760 400 772 C500 760 {545+b} 700 {576+b} 662", "none", INK, 3)
        s += c(238 - b, 668, 17, trim, INK, 5) + c(570 + b, 668, 17, trim, INK, 5)
    return s


def drape(col, trim, broad=0):
    """A himation over the far shoulder."""
    b = broad
    s = p(f"M{560+b} 640 C{650+b} 655 {706+b} 720 {722+b} 810 L{744+b} 1110 H330 C350 900 440 760 {560+b} 640 Z", col)
    for i in range(5):
        s += p(f"M{575+b+i*24} {664+i*20} C{500+i*46} {790+i*10} {430+i*62} 900 {400+i*70} 1110", w=4)
    s += p(f"M{560+b} 640 C440 760 350 900 330 1110", "none", trim, 14)
    s += p(f"M{560+b} 640 C440 760 350 900 330 1110", "none", INK, 3)
    return s


# ---------------------------------------------------------------- profile heads (facing left)
FACE = ("M352 172 C318 196 300 236 297 284 C290 300 270 340 250 366 C244 378 252 388 274 392 "
        "C270 400 262 406 262 414 C262 422 272 426 278 429 C270 433 264 440 268 449 C272 456 280 458 284 463 "
        "C276 474 272 490 282 504 C296 522 330 524 362 514 C408 500 452 470 470 424 L500 300 C500 220 440 150 352 172 Z")


def face_profile(skin, mood, lip, iris="#3a2417", lash=False, brow=INK, brow_w=9):
    s = p(FACE, skin)
    # nostril, ear
    s += p("M272 376 C280 372 286 378 282 386", w=5)
    s += p("M432 334 C462 318 478 346 466 372 C458 392 444 404 436 394", skin, w=5) + p("M444 348 C458 346 460 362 450 374", w=4)
    blush = {"shy": .8, "laugh": .4, "smile": .22}.get(mood, 0)
    if blush:
        s += e(346, 398, 38, 22, "#d2452e", rot=-8, op=blush * .75)
        if mood == "shy":
            for i in range(3):
                s += p(f"M{328+i*16} 408 L{338+i*16} 388", "none", "#a02c1c", 4)
    # eye
    if mood == "laugh":
        s += p("M306 330 C322 308 350 310 366 328", w=9)
    elif mood == "sad":
        s += p("M304 328 C322 312 352 314 372 336 C350 346 322 346 304 328 Z", CREAM, w=6) + e(324, 334, 11, 11, iris) + p("M300 326 C322 308 354 312 378 338", w=9)
    elif mood == "surprised":
        s += p("M300 326 C314 294 352 294 374 328 C352 356 316 354 300 326 Z", CREAM, w=6) + e(326, 326, 13, 16, iris) + c(321, 319, 4, CREAM)
    elif mood == "shy":
        s += p("M304 330 C322 306 352 306 374 332 C350 348 322 350 304 330 Z", CREAM, w=6) + e(334, 336, 13, 12, iris) + p("M300 330 C320 304 354 304 380 334", w=9)
    else:
        s += p("M302 328 C318 302 352 302 376 332 C350 350 320 350 302 328 Z", CREAM, w=6) + e(325, 328, 13, 15, iris) + c(320, 322, 4, CREAM)
        s += p("M298 328 C318 298 354 300 382 334", w=9 if mood != "angry" else 11)
    if lash:
        s += p("M376 330 L398 322 M372 322 L390 308", w=6)
    # brow
    b = {"neutral": "M302 284 C322 268 352 268 382 284", "smile": "M302 278 C322 260 352 260 382 280",
         "laugh": "M302 270 C324 250 354 252 382 274", "sad": "M306 266 C324 266 354 280 380 300",
         "angry": "M304 306 C322 288 350 274 382 268", "shy": "M304 268 C324 262 354 270 380 286",
         "surprised": "M302 262 C322 240 352 240 382 262"}[mood]
    s += p(b, "none", brow, brow_w)
    # mouth, starting at the lips on the outline
    m = {"neutral": "M276 429 C290 431 304 430 316 427", "smile": "M276 430 C294 436 314 430 326 414",
         "sad": "M276 430 C290 426 304 430 314 442", "angry": "M276 430 C290 424 304 426 316 436",
         "shy": "M276 430 C286 426 294 436 304 430 C310 426 314 424 320 420"}
    if mood == "laugh":
        s += p("M272 420 C292 424 318 416 332 404 C330 440 308 460 280 454 C284 444 280 432 272 420 Z", "#7c1f18", w=6) + p("M280 424 C296 426 314 420 326 412", "none", CREAM, 7)
    elif mood == "surprised":
        s += e(287, 434, 13, 17, "#7c1f18", INK, 5)
    else:
        s += p(f"M268 416 C274 412 286 414 296 420 C300 424 296 428 278 429 Z", lip, lip, 1) + p("M272 446 C282 450 294 444 300 434 L278 430 Z", lip, lip, 1)
        s += p(m[mood], w=6)
    return s


# ---------------------------------------------------------------- frontal faces
def face_front(skin):
    return p("M270 300 C262 190 320 150 400 150 C480 150 538 190 530 300 C528 390 500 440 462 480 C436 508 420 520 400 520 C380 520 364 508 338 480 C300 440 272 390 270 300 Z", skin)


def mouth_front(mood, lip, y=446, tusks=False):
    if mood == "laugh":
        s = p(f"M348 {y-14} C380 {y-4} 420 {y-4} 452 {y-14} C446 {y+34} 424 {y+44} 400 {y+44} C376 {y+44} 354 {y+34} 348 {y-14} Z", "#7c1f18") + p(f"M360 {y-4} C386 {y+4} 414 {y+4} 440 {y-4}", "none", CREAM, 8)
    elif mood == "surprised":
        s = e(400, y + 6, 17, 22, "#7c1f18", INK, 6)
    else:
        d = {"neutral": f"M356 {y} C384 {y+6} 416 {y+6} 444 {y}", "smile": f"M346 {y-10} C376 {y+16} 424 {y+16} 454 {y-10}",
             "sad": f"M356 {y+12} C380 {y-6} 420 {y-6} 444 {y+12}", "angry": f"M352 {y+8} C380 {y-4} 420 {y-4} 448 {y+8}",
             "shy": f"M362 {y+2} C378 {y-6} 390 {y+10} 402 {y+2} C414 {y-6} 426 {y+6} 440 {y-6}"}[mood]
        s = p(f"M372 {y+4} C384 {y-12} 394 {y-10} 400 {y-6} C406 {y-10} 416 {y-12} 428 {y+4} C416 {y+22} 384 {y+22} 372 {y+4} Z", lip, lip, 1) + p(d, w=7)
    if tusks:
        s += p(f"M362 {y+4} L368 {y-20} L378 {y+8} Z M438 {y+4} L432 {y-20} L422 {y+8} Z", CREAM, w=4)
    return s


def blush_front(mood, y=404):
    o = {"shy": .7, "laugh": .32, "smile": .18}.get(mood, 0)
    if not o:
        return ""
    s = e(316, y, 30, 18, "#d2452e", op=o) + e(484, y, 30, 18, "#d2452e", op=o)
    if mood == "shy":
        for x in (302, 318, 470, 486):
            s += p(f"M{x} {y+8} L{x+10} {y-10}", "none", "#a02c1c", 4)
    return s


# ---------------------------------------------------------------- the cast
def manto(m):
    skin, hair = "#8a4a2c", "#24120f"
    s = p("M356 140 C250 150 520 60 588 230 C640 380 610 560 650 760 L560 780 C480 700 470 600 470 480 Z", "#d9cbb0")  # veil behind
    locs = ""
    for i in range(7):
        x = 440 + i * 24
        locs += p(f"M{x-30} {230+i*6} C{x+34} {330} {x-14} {480} {x+10+i*4} {690-i*16}", "none", INK, 32) + p(f"M{x-30} {230+i*6} C{x+34} {330} {x-14} {480} {x+10+i*4} {690-i*16}", "none", hair, 24)
        locs += p(f"M{x+2} 470 l16 4 M{x} 590 l18 2", "none", "#c9922f", 7)
    s += locs + up(shoulders(skin, "#e9d9b8", "#6d3f8c"))
    s += face_profile(skin, m, "#6e2a20", "#6d3f8c", lash=True)
    s += p("M300 240 C310 150 400 110 480 160 C540 200 540 300 500 400 C486 350 480 320 440 316 C440 260 420 220 372 214 C340 212 316 220 300 240 Z", hair)
    s += p("M330 172 C390 96 560 90 612 280 C640 420 612 560 668 740 L600 772 C540 600 560 440 530 320 C510 220 440 150 330 172 Z", "#e9d9b8") + p("M352 176 C430 150 520 210 540 320 C566 440 548 600 606 768", "none", "#6d3f8c", 9)
    for i in range(7):  # laurel
        x, y = 304 + i * 25, 236 - i * 9 + (i > 3) * (i - 3) * 9
        s += e(x, y - 12, 9, 20, "#7d8f3c", INK, 4, rot=35) + e(x + 6, y + 10, 8, 17, "#96a84a", INK, 4, rot=115)
    s += c(452, 412, 11, "#c9922f", INK, 4) + p("M452 424 V452", "none", "#c9922f", 6)
    s += meander(262, 900, 9, 26, "#6d3f8c", 5)
    return s


def curls(points, col, r=30):
    s = "".join(c(x, y, r, col, INK, 6) for x, y in points)
    return s + "".join(p(f"M{x-r*.45} {y+r*.1} C{x-r*.5} {y-r*.6} {x+r*.6} {y-r*.5} {x+r*.35} {y+r*.2} C{x+r*.1} {y+r*.6} {x-r*.2} {y+r*.3} {x} {y}", "none", "#00000055", 4) for x, y in points)


def hermes(m):
    skin, hair = "#c9793f", "#4a2414"
    s = shoulders(skin, "#f0dcae", "#b8391f")
    s += p("M300 610 C340 660 460 664 520 604 C560 640 570 690 520 712 C430 744 330 730 288 690 C268 660 280 630 300 610 Z", "#e0a02c") + p("M310 660 C370 700 460 696 530 650 M330 692 C390 716 450 714 506 694", w=4)
    s += p("M520 690 C580 760 600 860 580 960 L520 940 C530 860 510 780 480 716 Z", "#e0a02c") + p("M534 730 C560 800 566 880 552 944", w=4)
    s = up(s, 80)
    s += face_profile(skin, m, "#a04428", "#5b6e2c", brow=hair)
    s += curls([(340, 214), (372, 196), (482, 420), (494, 380), (500, 336), (468, 300), (498, 292), (474, 256), (440, 232), (408, 212), (496, 250)], hair, 27)
    # petasos with wings
    s += p("M236 214 C300 190 480 160 590 236 C560 252 500 236 420 226 C350 218 280 226 236 214 Z", "#8c5a2e")
    s += p("M318 200 C320 110 400 76 470 110 C520 136 530 190 520 216 C460 190 380 184 318 200 Z", "#a56d39") + p("M320 190 C380 172 470 180 524 206", "none", "#b8391f", 12)
    for k, (dx, dy) in enumerate(((0, 0), (14, 30), (26, 58))):
        s += p(f"M{448+dx*.5} {150+dy*.6} C{520+dx} {60+dy} {620+dx} {30+dy} {690-dx} {40+dy*1.3} C{650-dx} {100+dy} {560} {150+dy*.6} {448+dx*.5} {172+dy*.4} Z", CREAM)
    s += meander(262, 900, 9, 26, "#b8391f", 5)
    return s


def ligeia(m):
    skin, hair = "#e0a276", "#1f6f74"
    s = ""
    for i in range(6):
        s += p(f"M{430+i*20} {180+i*16} C{600+i*18} {300} {480+i*24} {520} {600+i*20} {820-i*26}", "none", INK, 44) + p(f"M{430+i*20} {180+i*16} C{600+i*18} {300} {480+i*24} {520} {600+i*20} {820-i*26}", "none", hair if i % 2 else "#2b8a8c", 35)
    hair_back, s = s, shoulders(skin, "#16474f", "#e6c260")
    for row in range(3):  # feather mantle
        for i in range(9 + row):
            x = 180 + i * (450 / (8 + row)); y = 688 + row * 44 + 70 * (1 - ((x - 405) / 240) ** 2)
            s += p(f"M{x-28} {y} C{x-30} {y+50} {x-8} {y+74} {x} {y+82} C{x+8} {y+74} {x+30} {y+50} {x+28} {y} Z", ["#2b8a8c", "#e9d9b8", "#1f6f74"][row], w=5) + p(f"M{x} {y+16} V{y+66}", w=3)
    s += p("M205 690 C280 790 530 790 604 690", "none", "#e6c260", 18) + p("M205 690 C280 790 530 790 604 690", w=3)
    s = hair_back + up(s, 80)
    s += face_profile(skin, m, "#b23a3a", "#1f6f74", lash=True, brow="#174e52")
    s += p("M296 262 C296 150 420 96 510 170 C570 230 560 330 540 430 C520 480 486 470 484 420 C492 350 470 290 420 252 C380 224 330 226 296 262 Z", hair)
    for d in ("M320 224 C380 170 470 190 510 300", "M340 196 C420 150 510 200 532 340", "M312 246 C380 204 450 240 494 390"):
        s += p(d, "none", "#5cbab2", 5)
    for i in range(8):
        s += c(306 + i * 27, 246 - 80 * (i / 7) ** .8 + (i > 5) * 10, 10, CREAM, INK, 4)
    s += p("M430 150 C420 100 450 70 470 60 C480 90 500 100 520 96 C510 130 480 160 430 150 Z", "#e6c260") + p("M462 80 L460 140", w=4)
    s += p("M452 398 C440 420 442 436 454 446 C466 436 466 420 452 398 Z", "#5cbab2", w=4)
    return s


def beard(col, hi, long=0):
    s = p(f"M300 440 C330 440 350 420 372 400 C400 380 430 370 446 330 L486 340 C500 430 480 520 430 {580+long} C390 {620+long} 330 {630+long} 296 {590+long} C262 {560+long*.6} 262 510 272 470 C276 458 286 456 300 462 Z", col)
    for i in range(6):
        s += p(f"M{300+i*28} {470-i*14} C{286+i*30} {510} {300+i*24} {540} {296+i*24} {590+long*.8-i*10}", "none", hi, 5)
    s += p("M262 410 C290 396 330 400 352 432 C326 428 300 424 282 428 Z", col, w=5)
    return s


def zeus(m):
    skin, hair = "#c47a45", "#e8dcc6"
    s = p("M420 170 C560 150 600 300 580 420 C600 520 560 620 520 660 L430 600 Z", hair) + shoulders(skin, "#efe0ba", "#c9922f", broad=34, neck=16) + drape("#29406e", "#e6b63c", 34)
    s += face_profile(skin, m if m != "shy" else "shy", "#8d3b25", "#29406e", brow="#cbbd9f", brow_w=14)
    s += beard(hair, "#a99a7c", 40)
    s += p("M300 250 C300 140 430 100 510 170 C570 230 570 340 540 440 C520 470 490 440 486 400 C480 330 450 290 420 262 C380 232 330 230 300 250 Z", hair)
    for d in ("M330 210 C400 170 480 210 510 320", "M316 236 C400 200 470 260 500 380", "M380 160 C460 160 530 230 540 360"):
        s += p(d, "none", "#a99a7c", 5)
    for i in range(8):
        x, y = 300 + i * 27, 226 - i * 8 + max(0, i - 4) * 14
        s += e(x, y - 12, 9, 22, "#e6b63c", INK, 4, rot=40) + e(x + 6, y + 10, 8, 18, "#c9922f", INK, 4, rot=115)
    return s


def poseidon(m):
    skin, hair = "#9c6a4c", "#1d5560"
    s = p("M420 170 C580 150 620 320 590 460 C630 560 580 680 540 720 L430 600 Z", hair) + shoulders(skin, "#20476a", "#4fb7b5", broad=34, neck=16) + drape("#143044", "#4fb7b5", 34)
    s += face_profile(skin, m, "#70352a", "#2b8a8c", brow="#123c44", brow_w=14)
    s += beard(hair, "#4fb7b5", 20)
    s += p("M300 250 C300 140 430 100 510 170 C570 230 580 340 556 470 C530 500 494 450 486 400 C480 330 450 290 420 262 C380 232 330 230 300 250 Z", hair)
    for d in ("M330 210 C400 170 480 210 510 320 C520 360 500 380 520 420", "M316 236 C400 200 470 260 500 380", "M380 160 C460 160 530 230 540 360"):
        s += p(d, "none", "#4fb7b5", 5)
    s += p("M296 236 L300 150 L336 196 L360 116 L396 180 L434 104 L456 178 L510 130 L504 226 C440 180 360 190 296 236 Z", "#d9774a", w=6)
    return s


def doros(m):
    skin = "#dc9c68"
    s = p("M352 130 C480 80 620 180 610 380 C606 500 620 600 640 680 L400 700 Z", "#7a4a2a") + up(shoulders(skin, "#a8683a", "#e9d9b8"), 80)
    s += face_profile(skin, m, "#a8482c", "#3a2417", brow="#2e160d")
    s += p("M306 250 C300 170 380 140 430 170 C470 200 480 260 462 320 C440 300 440 270 420 250 C400 262 380 240 360 250 C340 236 324 256 306 250 Z", "#2e160d")
    s += p("M322 186 C380 90 560 110 590 300 C610 420 590 540 640 680 C560 720 480 700 440 640 C500 560 520 420 500 320 C486 220 420 160 322 186 Z", "#8f5a34") + p("M340 184 C430 170 500 240 512 340 C526 460 500 570 452 640", "none", "#e9d9b8", 7)
    s += meander(262, 900, 9, 26, "#e9d9b8", 5)
    return s


def snake(d, col, hx, hy, rot, m):
    s = p(d, "none", INK, 40) + p(d, "none", col, 29) + p(d, "none", "#e6c26077", 5, 'stroke-dasharray="3 20"')
    s += f'<g transform="translate({hx} {hy}) rotate({rot})">' + p("M-14 -17 C6 -28 40 -18 46 0 C40 18 6 28 -14 17 Z", col, w=5)
    s += (p("M10 -9 q7 6 14 0", w=4) if m in ("smile", "laugh", "shy") else c(17, -7, 5, INK)) + (p("M46 0 h16 l8 -6 m-8 6 l8 6", "none", "#b8391f", 4) if m in ("angry", "surprised", "laugh") else "") + "</g>"
    return s


def sthenno(m):
    skin, sn = "#8f9a5c", "#4c6135"
    s = ""
    back = [("M360 200 C250 150 200 200 150 130", 150, 130, 215), ("M440 200 C550 150 600 200 650 130", 650, 130, -35),
            ("M340 230 C230 230 210 310 120 290", 120, 290, 190), ("M460 230 C570 230 590 310 680 290", 680, 290, -10),
            ("M330 300 C220 330 250 430 160 460", 160, 460, 160), ("M470 300 C580 330 550 430 640 460", 640, 460, 20)]
    for d, x, y, r in back:
        s += snake(d, sn, x, y, r, m)
    snakes, s = s, shoulders(skin, "#e4cfa0", "#8c2f22")
    s += p("M150 700 C210 640 280 640 330 680 C300 760 220 800 130 800 Z", "#b9a06a") + "".join(p(f"M{170+i*30} {690-i*8} q20 34 -8 70", w=4) for i in range(4))
    s = snakes + up(s, 60)
    s += face_front(skin)
    s += p("M290 214 q18 14 36 0 M308 190 q18 14 36 0 M456 190 q18 14 36 0 M474 214 q18 14 36 0", "none", "#5f6d3a", 5)
    s += p("M392 330 C388 370 372 392 376 402 C388 412 412 412 424 402 C428 392 412 370 408 330", w=5) + blush_front(m)
    # a linen blindfold; the brows do the talking
    s += p("M268 296 C330 276 470 276 532 296 L528 352 C470 336 330 336 272 352 Z", CREAM) + p("M274 316 C330 298 400 296 440 300 M280 336 C340 320 470 318 520 332", w=3)
    for sx in (1, -1):
        X = lambda v: 400 + sx * (v - 400)
        b = {"neutral": (300, 262, 340, 246, 376, 262), "smile": (298, 254, 340, 234, 378, 254), "laugh": (298, 246, 340, 224, 378, 248), "sad": (298, 272, 340, 252, 378, 240),
             "angry": (298, 240, 340, 252, 380, 272), "shy": (298, 260, 340, 240, 378, 240), "surprised": (298, 236, 340, 214, 378, 236)}[m]
        s += p(f"M{X(b[0])} {b[1]} Q{X(b[2])} {b[3]} {X(b[4])} {b[5]}", "none", "#2f3b1e", 10)
    s += mouth_front(m, "#8c2f22", 452, tusks=True)
    for d, x, y, r in (("M330 200 C320 130 270 120 262 60", 262, 60, 255), ("M372 180 C360 110 390 90 360 34", 360, 34, 250), ("M428 180 C440 110 420 90 450 40", 450, 40, 290), ("M470 200 C480 130 530 120 540 66", 540, 66, 285), ("M300 240 C270 190 250 220 222 210", 222, 210, 190), ("M500 240 C530 190 550 220 578 210", 578, 210, -10)):
        s += snake(d, "#5f7a40", x, y, r, m)
    s += c(272, 424, 10, "#c9922f", INK, 4) + c(528, 424, 10, "#c9922f", INK, 4) + meander(262, 900, 9, 26, "#8c2f22", 5)
    return s


def arges(m):
    skin = "#b5683c"
    s = shoulders(skin, "#d8c39a", "#6b4a2b", broad=50, neck=26)
    s += p("M250 720 C300 740 500 740 550 720 L590 1010 H210 Z", "#6b3f22") + p("M262 724 C220 690 240 660 262 650 M538 724 C580 690 560 660 538 650", w=16) + p("M300 860 H500 V960 C460 980 340 980 300 960 Z", "#5a331b") + "".join(p(f"M{x} 846 V800", "none", col, 14) for x, col in ((340, "#c9922f"), (380, "#8b8f93"), (440, "#c9922f")))
    s += e(262, 330, 24, 38, skin, INK, 6) + e(538, 330, 24, 38, skin, INK, 6) + c(258, 370, 9, "#c9922f", INK, 4)
    s += face_front(skin)
    s += p("M286 470 C270 420 270 400 272 370 C300 430 330 420 352 414 C380 404 420 404 448 414 C470 420 500 430 528 370 C530 400 530 420 514 470 C490 530 440 560 400 560 C360 560 310 530 286 470 Z", "#3a1c10") + "".join(p(f"M{310+i*30} {478+(20 if 0<i<6 else 0)} q-6 24 6 42", "none", "#8a4a2c", 4) for i in range(7))
    s += p("M392 366 C384 388 374 396 380 404 C390 412 410 412 420 404 C426 396 416 388 408 366", w=5) + blush_front(m, 392)
    # one splendid eye
    y = 300
    if m == "laugh":
        s += p(f"M326 {y+10} C360 {y-36} 440 {y-36} 474 {y+10}", w=12)
    else:
        op = {"sad": 34, "angry": 34, "surprised": 66, "shy": 46}.get(m, 50)
        look = {"shy": (22, 10), "sad": (0, 12)}.get(m, (0, 0))
        s += p(f"M322 {y} C350 {y-op} 450 {y-op} 478 {y} C450 {y+op*.86} 350 {y+op*.86} 322 {y} Z", CREAM, w=8)
        r = min(29, op - 8) if m != "surprised" else 24
        s += c(400 + look[0], y + look[1], r, "#c47a1c", INK, 5) + c(400 + look[0], y + look[1], r * .5, INK) + c(391 + look[0], y - 9 + look[1], 6, CREAM)
        s += p(f"M318 {y+2} C350 {y-op-4} 450 {y-op-4} 482 {y+2}", w=11)
    b = {"neutral": "M320 226 C360 204 440 204 480 226", "smile": "M320 218 C360 192 440 192 480 218", "laugh": "M320 220 C360 190 440 190 480 220", "sad": "M320 246 C360 214 440 214 480 246",
         "angry": "M318 222 C360 236 384 252 400 256 C416 252 440 236 482 222", "shy": "M320 228 C350 214 440 200 480 214", "surprised": "M320 200 C360 172 440 172 480 200"}[m]
    s += p(b, "none", "#3a1c10", 17) + mouth_front(m, "#8d3b25", 452)
    s += p("M276 262 C250 150 330 104 400 104 C470 104 550 150 524 262 C516 210 480 172 440 178 C400 160 340 170 320 188 C296 206 284 230 276 262 Z", "#3a1c10")
    s += curls([(372, 92), (408, 78), (442, 96)], "#3a1c10", 30)
    s += p("M300 160 C330 126 470 126 500 160", "none", "#c9922f", 13) + p("M300 160 C330 126 470 126 500 160", w=3)
    s += p("M470 356 l26 -12 M478 370 l22 -8", "none", "#7d3a20", 7)
    return s


def asterion(m):
    hide, dark = "#6b3a22", "#452214"
    s = p("M470 250 C600 230 640 420 610 560 C640 660 600 720 560 740 L430 640 Z", dark)
    s += shoulders(hide, "#dcc79c", "#3f6f5a", broad=70, neck=60) + drape("#3f6f5a", "#e6c260", 70)
    s += "".join(p(f"M{470+i*18} {330+i*46} q40 20 44 60", "none", "#7f4a2c", 6) for i in range(6))
    # far horn, ear, head
    s += p("M392 176 C360 120 300 110 270 40 C250 110 290 190 360 214 Z", "#cdbb92")
    s += p("M392 170 C330 190 316 250 300 310 C280 350 230 390 206 430 C186 462 194 506 226 520 C262 536 330 530 366 516 C430 520 500 470 520 400 C550 300 520 170 440 164 Z", hide)
    s += p("M214 424 C240 400 290 420 312 450 C324 490 300 520 262 526 C222 524 192 500 200 456 Z", "#d9a878") + p("M228 446 C240 436 254 446 246 460", INK, w=6)
    s += p("M218 474 C200 480 206 512 226 508 C240 504 238 480 226 474", "none", "#e6b63c", 8)
    s += {"smile": p("M226 498 C262 512 304 500 330 466", w=7), "laugh": p("M226 494 C262 504 304 494 336 456 C336 510 290 534 246 522 Z", "#7c1f18", w=6), "sad": p("M226 504 C256 490 290 494 312 512", w=7),
          "angry": p("M226 502 C256 490 290 490 316 502", w=7), "shy": p("M226 498 C246 490 262 508 284 496 C300 488 310 484 322 474", w=7), "surprised": e(256, 502, 20, 13, "#7c1f18", INK, 5)}.get(m, p("M226 500 C256 502 290 498 316 486", w=7))
    if m in ("shy", "laugh", "smile"):
        s += e(360, 400, 38, 22, "#e2583a", op={"shy": .75, "laugh": .35, "smile": .2}[m])
    # eye
    if m == "laugh":
        s += p("M322 322 C340 296 372 300 388 322", w=10)
    else:
        op = {"surprised": 38, "sad": 20, "angry": 20}.get(m, 28)
        s += p(f"M316 320 C334 {320-op} 370 {320-op} 392 326 C368 {330+op*.7} 336 {330+op*.7} 316 320 Z", CREAM, w=6) + e(346, 322, 16, min(17, op * .7), "#24120f") + c(340, 316, 5, CREAM) + p(f"M312 320 C334 {314-op} 372 {314-op} 400 330 M392 322 l20 -10", w=9)
    b = {"neutral": "M322 276 C346 262 376 264 398 282", "smile": "M322 268 C346 252 376 254 398 274", "laugh": "M322 262 C346 244 376 248 398 270", "sad": "M326 258 C348 262 376 276 396 298", "angry": "M322 300 C344 280 374 266 402 264",
         "shy": "M324 260 C346 256 376 266 396 284", "surprised": "M322 250 C346 230 376 232 398 252"}[m]
    s += p(b, "none", "#24120f", 11)
    # the star he is named for
    s += p("M366 196 l9 22 l24 2 l-18 15 l6 23 l-21 -13 l-20 13 l6 -23 l-19 -15 l24 -2 Z", CREAM, w=4)
    # forelock, near ear and horn
    s += curls([(396, 172), (424, 182), (452, 200), (474, 226), (492, 260), (506, 300), (516, 342), (516, 386)], dark, 27)
    s += p("M460 262 C510 230 590 240 620 280 C590 320 510 330 464 300 Z", hide) + p("M486 276 C520 260 566 262 590 280 C560 298 520 304 490 290 Z", "#d9a878", w=4)
    s += p("M430 200 C440 130 520 130 540 24 C590 110 560 220 480 244 C450 246 430 230 430 200 Z", "#ecdcb4") + p("M452 214 q22 14 44 4 M470 184 q24 16 48 6 M500 152 q20 12 42 4", "none", "#b79b63", 5)
    for k in range(5):  # a flower behind the ear
        s += e(500, 236, 9, 20, "#f0c8d0", INK, 4, rot=k * 72) if False else f'<g transform="translate(520 248) rotate({k*72})">' + e(0, -17, 10, 16, "#ead0e2", INK, 4) + "</g>"
    s += c(520, 248, 9, "#e6b63c", INK, 4)
    return s



# ---------------------------------------------------------------- the things
def pyle(m):
    """The Gate: marble skin, a pediment for a crown, a face like an open door."""
    skin = "#d9cdb8"
    s = p("M300 200 L300 640 L500 640 L500 200 Z", "#2b1a18", w=4)
    s += up(shoulders(skin, "#cbb99a", "#6d4f7a", broad=30), 60)
    for x in (140, 640):  # epaulettes like capitals
        s += p(f"M{x-66} 640 h152 v26 h-152 Z M{x-52} 666 C{x-52} 700 {x-20} 700 {x-20} 680 M{x+72} 666 C{x+72} 700 {x+40} 700 {x+40} 680", CREAM)
    s += face_front(skin) + eyes_front(m, "#6d4f7a", "#8a7a66") + p("M392 316 C388 370 376 392 380 400 C390 408 410 408 420 400 C424 392 412 370 408 316", w=5) + blush_front(m) + mouth_front(m, "#a87a68", 452)
    s += p("M262 300 C250 200 300 150 400 146 C500 150 550 200 538 300 C520 250 500 226 400 224 C300 226 280 250 262 300 Z", CREAM) + "".join(p(f"M{x} 232 V176", w=4) for x in range(300, 510, 25))
    s += p("M226 160 L400 40 L574 160 Z", CREAM, w=7) + p("M276 146 L400 62 L524 146 Z", "#a4512c", w=4) + p("M216 160 h368 v26 h-368 Z", CREAM) + c(400, 118, 17, "#e6b63c", INK, 4)
    s += p("M462 470 l18 -34 l-8 -30 l14 -30", "none", "#6b5a48", 5)
    return s + meander(262, 900, 9, 26, "#6d4f7a", 5)


def eyes_front(m, iris, brow, y=300, lash=False, brow_w=10):
    s = ""
    for sx in (1, -1):
        X = lambda v: 400 + sx * (v - 400)
        if m == "laugh":
            s += p(f"M{X(300)} {y+6} Q{X(334)} {y-28} {X(368)} {y+6}", w=9)
        else:
            op = {"sad": 20, "angry": 20, "surprised": 38, "shy": 26}.get(m, 29)
            s += p(f"M{X(298)} {y} Q{X(334)} {y-op*1.5} {X(370)} {y+4} Q{X(334)} {y+op*1.1} {X(298)} {y} Z", CREAM, w=5)
            dx = 8 if m == "shy" else 0
            s += e(335 + dx if sx == 1 else 465 + dx, y - 2 + (6 if m in ("sad", "shy") else 0), 14, min(16, op * .62), iris) + e(335 + dx if sx == 1 else 465 + dx, y - 2 + (6 if m in ("sad", "shy") else 0), 6, 7, INK)
            s += p(f"M{X(294)} {y} Q{X(334)} {y-op*1.65} {X(374)} {y+4}", w=9)
        if lash:
            s += p(f"M{X(296)} {y} L{X(276)} {y-10} M{X(300)} {y-10} L{X(284)} {y-24}", w=6)
        b = {"neutral": (296, -46, 334, -66, 372, -48), "smile": (296, -52, 334, -76, 372, -54), "laugh": (296, -56, 334, -84, 372, -58), "sad": (296, -38, 340, -56, 374, -68),
             "angry": (296, -68, 334, -56, 376, -32), "shy": (296, -46, 338, -64, 374, -64), "surprised": (296, -66, 334, -94, 372, -68)}[m]
        s += p(f"M{X(b[0])} {y+b[1]} Q{X(b[2])} {y+b[3]} {X(b[4])} {y+b[5]}", "none", brow, brow_w)
    return s


NOSE = "M392 320 C388 368 376 388 380 397 C390 406 410 406 420 397 C424 388 412 368 408 320"


def elaia(m):
    skin, hair, bark = "#9a6238", "#d5d3bd", "#5a4028"
    s = p("M560 1000 C540 800 640 640 590 420 C560 260 640 160 600 40 L760 60 C720 240 760 420 740 620 C730 800 780 900 790 1000 Z", bark) + "".join(p(f"M{620+i*30} {120+i*40} C{600+i*34} {400} {660+i*24} {640} {620+i*36} 980", "none", "#3f2c1b", 6) for i in range(4))
    s += p("M440 150 C560 130 600 300 560 440 C590 560 560 700 600 800 L470 760 C440 660 450 560 450 480 Z", hair) + "".join(p(f"M{470+i*24} {300+i*20} C{520+i*16} 460 {480+i*22} 600 {500+i*24} 760", "none", "#a5a58c", 5) for i in range(4))
    s += up(shoulders(skin, "#6d7d38", "#e4d9a0"), 70) + face_profile(skin, m, "#8a4030", "#5b6e2c", brow="#b9b79f", brow_w=10)
    s += p("M372 340 l14 -6 M374 350 l16 2 M322 412 q10 12 4 26 M300 214 q26 -10 50 2 M306 228 q22 -8 42 2", "none", "#6f4224", 4)
    s += p("M300 250 C290 150 420 100 510 170 C570 230 560 350 530 440 C490 440 480 380 470 330 C450 280 420 250 380 232 C350 224 320 232 300 250 Z", hair) + p("M330 214 C400 176 480 210 510 330 M318 236 C400 200 460 250 496 390", "none", "#a5a58c", 5)
    r = random.Random(5)
    for i in range(30):
        a = -2.9 + i * .1
        x, y = 420 + math.cos(a) * 150 + r.uniform(-16, 16), 262 + math.sin(a) * 146 + r.uniform(-16, 16)
        s += e(round(x), round(y), 8, 25, r.choice(["#5e6e30", "#8c9a4a", "#a9b566"]), INK, 3, rot=round(math.degrees(a)) + r.randrange(40, 130))
    for x, y in ((330, 172), (420, 128), (500, 158), (548, 226)):
        s += e(x, y, 12, 16, "#3a2440", INK, 4) + c(x - 4, y - 6, 3, "#8a78a0")
    return s + meander(262, 900, 9, 26, "#e4d9a0", 5)


def mitos(m):
    skin, red = "#efc9a4", "#c5321f"
    r = random.Random(11)
    s = ""
    for i in range(13):
        x, y, a, b2 = 400 + r.uniform(-60, 60), 190, r.uniform(-330, 330), r.uniform(200, 760)
        d = f"M{x:.0f} {y} C{x+a:.0f} {y-r.uniform(20,170):.0f} {400+a*1.3:.0f} {y+b2*.5:.0f} {400+a*.7:.0f} {y+b2:.0f}"
        s += p(d, "none", INK, 19) + p(d, "none", red if i % 3 else "#e2583a", 11)
    s += up(shoulders(skin, "#8c2014", "#f3e3c3"), 60)
    s += "".join(p(f"M{180+i*20} {700+i*36} C300 {790+i*34} 480 {790+i*34} {620-i*8} {690+i*36}", "none", "#e2583a", 9) for i in range(7))
    s += face_front(skin) + eyes_front(m, "#2a1512", "#8c2014", brow_w=8) + p(NOSE, w=5) + blush_front(m) + mouth_front(m, "#c5321f", 450)
    for d in ("M280 250 C290 150 400 170 390 250", "M330 220 C340 130 480 140 470 236", "M410 240 C420 140 540 170 524 270", "M270 300 C240 220 300 170 350 176", "M530 300 C566 220 500 160 440 170", "M350 170 C340 80 470 80 450 170"):
        s += p(d, "none", INK, 30) + p(d, "none", red, 20) + p(d, "none", "#f08a6a", 4, 'stroke-dasharray="7 11"')
    s += p("M400 96 C340 30 300 90 392 100 C480 100 500 30 400 96 M396 100 L360 150 M404 100 L446 148", "none", INK, 18) + p("M400 96 C340 30 300 90 392 100 C480 100 500 30 400 96 M396 100 L360 150 M404 100 L446 148", "none", "#e2583a", 10)
    return s


def keramis(m):
    skin = "#c0713f"
    s = p("M236 640 C120 640 100 780 190 800 M572 640 C690 640 700 780 612 800", "none", INK, 44) + p("M236 640 C120 640 100 780 190 800 M572 640 C690 640 700 780 612 800", "none", "#8a4a26", 30)
    s += up(shoulders(skin, "#201410", "#d98a55", broad=26, neck=20), 40)
    s += p("M250 850 C290 790 380 790 420 840 C450 800 500 800 520 780 C520 830 500 870 460 880 C400 910 300 900 250 850 Z", "#d98a55", INK, 4) + c(310, 846, 6, INK) + p("M372 806 L396 764 L416 826", "#d98a55", INK, 4)
    s += e(268, 330, 22, 34, skin, INK, 6) + e(532, 330, 22, 34, skin, INK, 6) + face_front(skin) + eyes_front(m, "#4a2414", "#2e160d", brow_w=14) + p(NOSE, w=5) + blush_front(m) + mouth_front(m, "#8d3b25", 450)
    s += "".join(p(f"M{x} {y} v9", "none", "#6b351b", 4) for x, y in ((330, 470), (346, 486), (366, 498), (388, 504), (412, 504), (434, 498), (454, 486), (470, 470), (376, 484), (400, 488), (424, 484)))
    s += p("M268 280 C256 190 300 150 400 146 C500 150 544 190 532 280 C520 240 500 220 470 214 C420 232 340 226 316 214 C290 226 276 250 268 280 Z", "#2e160d") + p("M300 176 h200 l-14 -56 c30 -6 30 -26 20 -30 h-212 c-10 4 -10 24 20 30 Z", "#d98a55") + p("M318 150 h164", "none", "#201410", 12)
    crack = "M500 356 L486 392 L502 420 L478 462 L486 500 L462 540 L474 590 L452 640"
    return s + p(crack, "none", INK, 13) + p(crack, "none", "#f2c84b", 7) + p("M502 420 l22 12 M478 462 l-20 6", "none", "#f2c84b", 5) + meander(262, 926, 9, 24, "#d98a55", 5)


def thronos(m):
    skin = "#c9905a"
    s = p("M150 1000 V330 C150 60 650 60 650 330 V1000 Z", "#c9922f", w=9) + p("M200 1000 V340 C200 130 600 130 600 340 V1000 Z", "#29406e", w=7)
    s += "".join(p(f"M{x} {y} l-14 30 h12 l-8 28 l24 -40 h-12 l12 -18 Z", "#e6b63c", w=3) for x, y in ((250, 300), (560, 300), (300, 200), (510, 200)))
    s += c(150, 330, 32, "#e6b63c", INK, 7) + c(650, 330, 32, "#e6b63c", INK, 7)
    s += shoulders(skin, "#efe0ba", "#c9922f", broad=52, neck=30) + drape("#8c2f3a", "#e6b63c", 52)
    s += p("M270 300 C262 190 320 150 400 150 C480 150 538 190 530 300 C540 400 520 470 480 510 C440 540 360 540 320 510 C280 470 260 400 270 300 Z", skin)
    s += eyes_front(m, "#29406e", "#4a2a18", brow_w=15) + p("M306 330 q28 18 58 6 M436 336 q30 12 58 -6 M314 344 q22 10 42 4 M444 348 q20 6 42 -4", "none", "#93623a", 5) + p(NOSE, w=5) + blush_front(m)
    s += mouth_front(m, "#8d3b25", 462)
    s += p("M400 424 C380 408 330 414 300 446 C330 440 370 446 400 440 C430 446 470 440 500 446 C470 414 420 408 400 424 Z", "#4a2a18", w=5)
    s += p("M340 508 C360 530 440 530 460 508 L440 580 L400 610 L360 580 Z", "#4a2a18", w=5)
    s += p("M264 290 C250 190 300 140 400 138 C500 140 550 190 536 290 C520 236 480 206 400 204 C320 206 280 236 264 290 Z", "#4a2a18")
    s += p("M276 196 L264 90 L330 146 L362 60 L400 136 L438 60 L470 146 L536 90 L524 196 C480 170 320 170 276 196 Z", "#e6b63c") + "".join(c(x, y, 11, "#8c2f3a", INK, 4) for x, y in ((400, 158), (330, 170), (470, 170)))
    return s


def kline(m):
    skin = "#eab58c"
    s = p("M110 1000 C70 700 150 330 300 200 C420 100 640 160 690 420 C730 640 740 800 730 1000 Z", "#a8433a", w=8)
    s += p("M150 940 C130 700 200 400 320 260", "none", CREAM, 9) + "".join(p(f"M{640+i*22} {420+i*70} q-30 90 10 170", "none", "#7c2c26", 6) for i in range(3))
    s += p("M210 250 C200 130 330 90 400 110 C480 84 610 130 596 256 C640 330 620 440 560 470 C480 520 320 520 240 470 C180 440 170 330 210 250 Z", CREAM, w=7) + p("M236 270 q20 -40 50 -50 M566 280 q-14 -44 -46 -56 M230 420 q20 30 50 36 M570 410 q-16 32 -46 44", w=4)
    s += up(shoulders(skin, "#f0dcae", "#a8433a"), 50)
    s += p("M264 310 C262 200 320 160 400 160 C480 160 538 200 536 310 C540 420 500 500 400 504 C300 500 260 420 264 310 Z", skin)
    s += eyes_front(m, "#7c4a2a", "#7c4a2a") + p("M308 326 q26 12 52 2 M440 328 q26 10 52 -2", "none", "#c98a62", 5) + p("M390 350 C384 380 384 392 400 394 C416 392 416 380 410 350", w=5) + blush_front(m) + mouth_front(m, "#b5523f", 440)
    for x, y, q in ((290, 210, 1), (330, 176, 1), (376, 160, 1), (424, 158, -1), (470, 172, -1), (512, 204, -1)):
        s += p(f"M{x} {y-34} C{x-46*q} {y+4} {x-20*q} {y+56} {x+16*q} {y+44} C{x+40*q} {y+20} {x+26*q} {y-20} {x} {y-34} Z", "#8a5630")
    s += p("M400 130 C396 80 440 60 460 84", "none", "#8a5630", 12)
    s += p("M120 1000 C150 820 260 760 330 800 C300 860 300 940 310 1000 Z M680 1000 C660 820 560 760 480 800 C510 860 510 940 500 1000 Z", "#a8433a", w=7) + meander(140, 930, 4, 26, CREAM, 5) + meander(530, 930, 4, 26, CREAM, 5)
    return s


def flame(x, y, s, cols, lean=0):
    d = lambda k: f"M{x-60*s*k} {y} C{x-110*s*k} {y-110*s*k} {x+lean-30*s*k} {y-150*s*k} {x+lean} {y-280*s*k} C{x+40*s*k+lean} {y-190*s*k} {x+100*s*k} {y-120*s*k} {x+60*s*k} {y} Z"
    return p(d(1), cols[0], w=6) + p(d(.6), cols[1], w=0, stroke="none")


def aithe(m):
    skin = "#d9753a"
    s = c(400, 330, 330, "#f7b45422") + c(400, 330, 250, "#f7b45430")
    big = {"angry": 1.35, "surprised": 1.3, "laugh": 1.2, "sad": .7, "shy": 1.1}.get(m, 1)
    for x, y, k, l in ((290, 330, .9, -40), (510, 330, .9, 40), (340, 260, 1, -20), (460, 260, 1, 20), (400, 230, .8, 0)):
        s += flame(x, y, k * big, ("#c5421c", "#f09a3a"), l)
    s += up(shoulders(skin, "#5a2a20", "#f2c84b", broad=40, neck=22), 40)
    s += p("M110 800 C90 700 150 640 214 640 L250 720 C200 740 190 800 190 830 Z M688 800 C710 700 650 640 586 640 L550 720 C600 740 610 800 610 830 Z", "#5a2a20") + p("M112 806 L190 836 M688 806 L610 836", "none", "#f2c84b", 12)
    s += face_front(skin) + eyes_front(m, "#8c2014", "#7c2414", brow_w=15) + p(NOSE, w=5) + blush_front(m) + mouth_front(m, "#a02c1c", 450)
    s += p("M264 300 C240 200 280 150 320 130 C330 160 350 150 370 110 C390 150 410 150 424 104 C440 150 460 160 484 130 C530 160 560 210 536 300 C526 250 500 226 470 236 C440 210 410 240 390 222 C360 244 330 216 306 240 C284 250 272 270 264 300 Z", "#f09a3a") + p("M320 190 q14 -20 12 -40 M390 184 q16 -26 10 -50 M460 190 q18 -20 14 -40", "none", "#f7dc7c", 8)
    s += "".join(c(x, y, r2, "#f7dc7c") for x, y, r2 in ((180, 300, 6), (628, 260, 7), (150, 440, 5), (660, 420, 5), (230, 150, 5), (580, 120, 6)))
    return s + p("M150 1000 C170 900 630 900 650 1000 Z", "#5a4030", w=9) + p("M176 950 H624", "none", "#c9922f", 9)


def mene(m):
    skin = "#dfe3f2"
    s = c(420, 340, 318, "#cfd6f222") + c(420, 340, 285, "#eef0fa", INK, 7)
    s += "".join(e(x, y, a, b2, "#c3c9e2") for x, y, a, b2 in ((620, 240, 34, 26), (650, 390, 22, 30), (560, 520, 40, 24), (230, 180, 26, 20), (580, 140, 18, 14)))
    s += p("M420 55 A285 285 0 0 1 420 625 C560 560 560 120 420 55 Z", "#8f9ad0", w=0, stroke="none") + c(420, 340, 285, "none", INK, 7)
    s += up(shoulders(skin, "#2f3566", "#cfd6f2"), 60)
    r = random.Random(3)
    for _ in range(26):
        x, y, q = r.randrange(130, 680), r.randrange(730, 990), r.choice((5, 8, 11))
        s += f'<path d="M{x} {y-q} L{x+q*.3} {y-q*.3} L{x+q} {y} L{x+q*.3} {y+q*.3} L{x} {y+q} L{x-q*.3} {y+q*.3} L{x-q} {y} L{x-q*.3} {y-q*.3} Z" fill="#f3e3c3"/>'
    s += p("M430 150 C590 170 580 420 560 560 C600 660 560 780 620 860 L500 820 C470 700 480 560 470 440 Z", "#4a528f") + "".join(p(f"M{490+i*22} {260+i*40} C{530+i*12} 480 {500+i*18} 640 {530+i*20} 830", "none", "#8f9ad0", 5) for i in range(4))
    s += face_profile(skin, m, "#7a78a8", "#4a528f", lash=True, brow="#4a528f")
    s += p("M300 250 C300 150 420 110 500 180 C560 240 550 360 520 450 C486 430 480 380 470 330 C450 280 420 246 372 228 C340 222 316 232 300 250 Z", "#4a528f") + p("M330 212 C400 176 470 220 500 330 M320 234 C390 204 450 260 486 380", "none", "#8f9ad0", 5)
    return s + p("M322 178 C300 110 340 60 390 50 C360 90 372 130 420 142 C390 170 350 186 322 178 Z", "#f3e3c3")


CAST = dict(manto=manto, hermes=hermes, ligeia=ligeia, sthenno=sthenno, arges=arges, asterion=asterion, zeus=zeus, poseidon=poseidon, doros=doros,
            pyle=pyle, elaia=elaia, mitos=mitos, keramis=keramis, thronos=thronos, kline=kline, aithe=aithe, mene=mene)


def svg(who, mood):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{CAST[who](mood)}</svg>'


def main():
    args = sys.argv[1:]
    if args[:1] == ["--sheet"]:
        who = args[2:] or list(CAST)
        cells = "".join(f'<svg x="{j*230}" y="{i*230}" width="226" height="226" viewBox="0 0 800 800"><rect width="800" height="800" fill="#7a5a48"/>{CAST[k](m)}</svg>' for i, k in enumerate(who) for j, m in enumerate(MOODS))
        w, h = 1610, 230 * len(who)
        jobs = [dict(svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">{cells}</svg>', out=args[1], w=w, h=h)]
    else:
        OUT.mkdir(parents=True, exist_ok=True)
        jobs = [dict(svg=svg(k, m), out=str(OUT / f"{k}_{m}.png"), w=W, h=H) for k in args or CAST for m in MOODS]
    raster(jobs)


def raster(jobs):
    with tempfile.NamedTemporaryFile("w", suffix=".json") as f:
        json.dump(jobs, f)
        f.flush()
        subprocess.run(["node", str(pathlib.Path(__file__).with_name("raster.js")), f.name], check=True)


if __name__ == "__main__":
    main()
