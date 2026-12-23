"""Makes the example pictures for docs/ART_GUIDE.md from the art and story files as they are now.

  python3 tools/art_guide.py   -> docs/art_guide/*.png
"""
import pathlib, re
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "art_guide"
F = lambda n: ImageFont.truetype(str(ROOT / "fonts" / "InterTight.ttf"), n)
BG, CREAM, RED, BLUE = "#7a5a48", "#f3e3c3", (226, 60, 40, 255), (40, 120, 220, 255)

people = {}
for f in sorted((ROOT / "story" / "people").glob("*.txt")):
    head = f.read_text().split("\n==")[0]
    people[f.stem] = dict(re.findall(r"^(\w+): (.*)$", head, re.M))


def portrait(who, mood="neutral"):
    return Image.open(ROOT / "art" / "portraits" / f"{who}_{mood}.png").convert("RGBA")


def zone(im, box, fill, text, at, size=26):
    layer = Image.new("RGBA", im.size)
    d = ImageDraw.Draw(layer)
    d.rectangle(box, fill=fill, outline=fill[:3] + (255,), width=4)
    d.text(at, text, font=F(size), fill="white", stroke_width=3, stroke_fill="black")
    return Image.alpha_composite(im, layer)


def sheet():
    cols, w, h = 8, 200, 250
    names = list(people)
    rows = -(-len(names) // cols)
    s = Image.new("RGB", (cols * w, rows * (h + 34)), BG)
    d = ImageDraw.Draw(s)
    for i, k in enumerate(names):
        x, y = i % cols * w, i // cols * (h + 34)
        im = portrait(k).resize((w, h))
        s.paste(im, (x, y), im)
        d.text((x + w / 2, y + h + 4), k, font=F(22), fill=CREAM, anchor="ma")
    s.save(OUT / "everyone.png")


def portrait_guides():
    im = Image.new("RGBA", (800, 1000), BG)
    im.alpha_composite(portrait("doros"))
    im = zone(im, (0, 685, 799, 999), (40, 120, 220, 90), "Hidden behind the text box while talking.\\nKeep going to the bottom edge anyway:\\nit shows when they stand in a room.".replace("\\n", "\n"), (30, 800))
    zone(im, (150, 60, 650, 560), (226, 60, 40, 40), "Keep the face in here", (164, 66)).save(OUT / "portrait_layout.png")
    t = Image.new("RGBA", (800, 1000), (0, 0, 0, 0))
    d = ImageDraw.Draw(t)
    d.rectangle((1, 1, 798, 998), outline=RED, width=3)
    d.rectangle((150, 60, 650, 560), outline=RED, width=3)
    d.line((0, 685, 800, 685), fill=BLUE, width=3)
    t.save(OUT / "portrait_template.png")
    moods = ["neutral", "smile", "laugh", "sad", "angry", "shy", "surprised"]
    s = Image.new("RGB", (7 * 220, 310), BG)
    for i, m in enumerate(moods):
        q = portrait("manto", m).resize((220, 275))
        s.paste(q, (i * 220, 0), q)
        ImageDraw.Draw(s).text((i * 220 + 110, 278), m, font=F(24), fill=CREAM, anchor="ma")
    s.save(OUT / "moods.png")


def places():
    names = sorted({p["place"] for p in people.values() if "place" in p})
    s = Image.new("RGB", (3 * 800, -(-len(names) // 3) * 490), "#201410")
    for i, k in enumerate(names):
        im = Image.open(ROOT / "art" / "places" / f"{k}.png").convert("RGBA")
        for who, p in people.items():
            if p.get("place") != k:
                continue
            x, y, w, h = map(int, p["spot"].split())
            if p["kind"] == "thing":
                im = zone(im, (x, y, x + w, y + h), (226, 60, 40, 50), who, (x + 6, y + 4), 34)
            else:
                im = zone(im, (x, y, x + w, y + h), (40, 120, 220, 50), who + " stands here", (x + 6, y + 4), 34)
        x, y = i % 3 * 800, i // 3 * 490
        s.paste(im.convert("RGB").resize((800, 450)), (x, y))
        ImageDraw.Draw(s).text((x + 12, y + 452), k + ".png", font=F(28), fill=CREAM)
    s.save(OUT / "places.png")
    t = Image.new("RGBA", (1600, 900), (0, 0, 0, 0))
    d = ImageDraw.Draw(t)
    d.line((0, 690, 1600, 690), fill=RED, width=3)
    d.rectangle((20, 734, 1580, 890), outline=BLUE, width=3)
    d.rectangle((520, 76, 1570, 190), outline=BLUE, width=3)
    d.rectangle((30, 76, 380, 220), outline=BLUE, width=3)
    t.save(OUT / "place_template.png")


def gifts():
    names = sorted(f.stem for f in (ROOT / "art" / "gifts").glob("*.png"))
    s = Image.new("RGB", (6 * 200, 2 * 230), BG)
    for i, k in enumerate(names):
        im = Image.open(ROOT / "art" / "gifts" / f"{k}.png").convert("RGBA")
        s.paste(im, (i % 6 * 200 + 4, i // 6 * 230), im)
        ImageDraw.Draw(s).text((i % 6 * 200 + 100, i // 6 * 230 + 196), k, font=F(24), fill=CREAM, anchor="ma")
    s.save(OUT / "gifts.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    sheet(), portrait_guides(), places(), gifts()
