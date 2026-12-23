"""Builds the web gallery into dist/gallery: every finished card plus a practice pack opener."""
import base64
import io
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
from votive import render  # noqa: E402
from votive.cards import CardSet  # noqa: E402

out = ROOT / "dist/gallery"
shutil.rmtree(out, ignore_errors=True)
out.mkdir(parents=True)
cards = sorted(CardSet().all, key=lambda c: (c.pantheon_name, c.tier))
data = [{"id": c.id, "name": c.name, "title": c.title, "myth": c.pantheon_name, "rarity": c.rarity} for c in cards]
(out / "cards.js").write_text("const CARDS=" + json.dumps(data, ensure_ascii=False, indent=0), encoding="utf-8")

# The pictures go into a few script files, one line each, because an upload has a file limit.
pictures = [("back", render.back_image())] + [(c.id, render.card_image(c)) for c in cards]
tags = []
for n, start in enumerate(range(0, len(pictures), 40), 1):
    with open(out / f"art{n}.js", "w") as fh:
        for name, im in pictures[start : start + 40]:
            buf = io.BytesIO()
            im.resize((480, 675), render.Image.LANCZOS).save(buf, "WEBP", quality=84)
            fh.write(f'ART["{name}"]="data:image/webp;base64,{base64.b64encode(buf.getvalue()).decode()}"\n')
    tags.append(f'<script src="art{n}.js"></script>')
page = (ROOT / "tools/gallery/index.html").read_text(encoding="utf-8")
(out / "index.html").write_text(page.replace("<!--art-->", "\n".join(tags)), encoding="utf-8")
