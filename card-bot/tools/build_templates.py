"""Makes the art guide's templates.  python tools/build_templates.py OUT_FOLDER"""
import shutil
import sys
import zipfile
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from votive import render  # noqa: E402
from votive.cards import RARITIES, ROOT, CardSet  # noqa: E402

W, H = render.W, render.H
ZONES = (  # box, colour, label: what sits on top of a card picture
    ((24, 600, 616, 876), (214, 72, 72), "Dark panel: name, title, story, stats"),
    ((24, 24, 112, 112), (90, 150, 255), "Symbol"),
    ((490, 34, 610, 122), (240, 190, 60), "Number, stars"),
)


def overlay(w: int, h: int, words: bool = False) -> Image.Image:
    k = w / W
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    line = max(1, round(6 * k))
    d.rectangle((0, 0, w - 1, h - 1), outline=(214, 72, 72, 255), width=max(1, round(22 * k)))
    for box, colour, label in ZONES:
        x0, y0, x1, y1 = (round(v * k) for v in box)
        d.rectangle((x0, y0, x1, y1), fill=(*colour, 130), outline=(*colour, 255), width=line)
        if words:
            d.text(((x0 + x1) / 2, (y0 + y1) / 2), label, font=render.fit_font("bold", label, 30, x1 - x0 - 8, 10),
                   fill="white", anchor="mm", stroke_width=2, stroke_fill="black")
    if words:
        d.text((W / 2, 350), "Safe for faces\nand details", font=render.font("bold", 44), fill="white", anchor="mm", align="center",
               stroke_width=4, stroke_fill="black")
    return im


def main(out: Path):
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)
    for name, w, h in (("card_template_640x900", 640, 900), ("card_template_160x225_pixel", 160, 225)):
        overlay(w, h).save(out / f"{name}.png")
    now = out / "current pieces"
    now.mkdir()
    for f in (ROOT / "assets/ui").glob("*.png"):
        if "back" not in f.name:
            shutil.copy(f, now)
    zeus = CardSet()["zeus"]
    left = render.picture(zeus).convert("RGBA")
    left.alpha_composite(overlay(W, H, True))
    sheet = Image.new("RGB", (2 * W + 60, H), (28, 22, 48))
    sheet.paste(left, (0, 0))
    done = render.card_image(zeus, 12, "plain", 2)
    sheet.paste(done, (W + 60, 0), done)
    sheet.save(out / "card_layout.png")
    cards = CardSet()
    render.row([render.card_image(cards.by_rarity[r][0]) for r in RARITIES], 420).save(out / "frames.png")
    with zipfile.ZipFile(out / "templates.zip", "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(out.rglob("*.png")):
            z.write(f, f.relative_to(out))


if __name__ == "__main__":
    main(Path(sys.argv[1]))
