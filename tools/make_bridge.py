import random
from PIL import Image
# Clean plank bridge tile from Hya's palette: four 8px planks running left-right, a dark gap
# between them, a light top edge and dark bottom edge per plank, soft grain, staggered joints, nails.
GAP = (52, 27, 24)
DARK = (78, 39, 35)
MID = (97, 61, 45)
LIGHT = (130, 76, 53)
HI = (152, 95, 64)
NAIL = (40, 36, 34)
rnd = random.Random(7)
im = Image.new("RGBA", (32, 32))
px = im.load()
for plank in range(4):
    y0 = plank * 8
    joint = [9, 25, 3, 18][plank]          # where this plank's boards butt together
    tone = MID
    streaks = {}   # long grain lines running along the board
    for i in range(6):
        row = rnd.choice([2, 3, 4, 5]) if i % 2 == 0 else rnd.choice([1, 2, 3])
        start = rnd.randrange(32)
        col = DARK if i % 2 == 0 else LIGHT
        for k in range(rnd.randint(5, 10)):
            streaks[((start + k) % 32, row)] = col
    for y in range(y0, y0 + 8):
        r = y - y0
        for x in range(32):
            if r == 7:
                c = GAP                    # the gap between planks
            elif r == 0:
                c = LIGHT                  # top edge catches the light
            elif r == 6:
                c = DARK                   # bottom edge in shade
            else:
                c = streaks.get((x, r), tone)
            if x == joint and r < 7:
                c = GAP                    # board joint
            elif x in (joint - 1, (joint + 1) % 32) and r < 7 and c == tone:
                c = DARK
            px[x, y] = c + (255,)
    # a nail at each board end, beside the joint
    px[(joint - 2) % 32, y0 + 3] = NAIL + (255,)
    px[(joint + 2) % 32, y0 + 3] = NAIL + (255,)
# Dithering (light touch): every other pixel just inside each plank's light top edge and
# dark bottom edge takes that edge's colour, and grain lines fade out with one dithered pixel.
for plank in range(4):
    y0 = plank * 8
    joint = [9, 25, 3, 18][plank]
    for x in range(32):
        if abs(x - joint) <= 1:
            continue
        if (x + plank) % 2 == 0 and px[x, y0 + 1][:3] == MID:
            px[x, y0 + 1] = LIGHT + (255,)
        if (x + plank) % 2 == 1 and px[x, y0 + 5][:3] == MID:
            px[x, y0 + 5] = DARK + (255,)
im.save("art/tiles/bridge.png")
im.resize((256, 256), Image.NEAREST).save("/tmp/bridge_zoom.png")
