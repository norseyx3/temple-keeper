"""The two pictures in ART_GUIDE.md. Args: the art pack folder."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
P = sys.argv[1]
font = ImageFont.truetype(next(f"fonts/{f}" for f in sorted(os.listdir("fonts")) if "Inter" in f and f.endswith((".ttf", ".otf"))), 14)

def sheet(kind, cols, w, h, size):
    names = sorted(f[:-4] for f in os.listdir(f"{P}/{kind}") if f.endswith(".png"))
    out = Image.new("RGB", (cols * w, -(-len(names) // cols) * h), (30, 32, 48)); d = ImageDraw.Draw(out)
    for i, n in enumerate(names):
        x, y = i % cols * w, i // cols * h
        im = Image.open(f"{P}/{kind}/{n}.png").convert("RGBA").resize((size, size), Image.LANCZOS)
        out.paste(im, (x + (w - size) // 2, y + 4), im)
        d.text((x + w / 2, y + h - 14), n, font=font, fill=(240, 230, 200), anchor="mm")
    out.save(f"docs/art_{kind}.png")

sheet("icons", 9, 150, 100, 63); sheet("portraits", 7, 170, 200, 160)
