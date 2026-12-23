"""Draws finished cards: picture + frame + words + foil.

A picture saved in my-files/art/ under a built-in one's name replaces it: a card or
boss id (zeus.png), or a name from assets/ui (frame_divine.png, sym_greek.png, star.png).
"""
from __future__ import annotations

import io
import logging
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

from .cards import MINE, ROOT, STATS, Card, blank_name

log = logging.getLogger("votive")

W, H = 640, 900
INK = (246, 239, 224)
SOFT = (203, 192, 214)
STAT_TINT = {"might": (255, 157, 122), "guile": (142, 209, 255), "grace": (255, 224, 138)}


@lru_cache(maxsize=64)
def font(kind: str, size: int) -> ImageFont.FreeTypeFont:
    name, axis = {
        "title": ("CinzelDecorative-Bold", None),
        "caps": ("Cinzel", 600),
        "text": ("InterTight", 450),
        "bold": ("InterTight", 700),
    }[kind]
    # Basic layout keeps Cinzel Decorative from joining letters into hard-to-read pairs.
    f = ImageFont.truetype(str(ROOT / f"assets/fonts/{name}.ttf"), size, layout_engine=ImageFont.Layout.BASIC)
    if axis:
        f.set_variation_by_axes([axis])
    return f


def own_art(name: str) -> Image.Image | None:
    """The owner's replacement for a built-in picture, if there is a readable one."""
    for ext in ("png", "webp", "jpg", "jpeg"):
        path = MINE / f"art/{name}.{ext}"
        if path.exists():
            try:
                return Image.open(path).convert("RGBA")
            except OSError:
                log.warning("I can't read %s, so I'm using the built-in picture", path.name)
    return None


def scale(im: Image.Image, w: int, h: int) -> Image.Image:
    """Fill a size, cutting off what doesn't fit. Small pictures are pixel art and stay crisp."""
    how = Image.NEAREST if im.width <= w // 2 and im.height <= h // 2 else Image.LANCZOS
    return ImageOps.fit(im, (w, h), how, centering=(0.5, 0.4))


def solid(im: Image.Image) -> Image.Image:
    """Put see-through parts on the dark card colour."""
    out = Image.new("RGBA", im.size, (28, 22, 48, 255))
    out.alpha_composite(im)
    return out.convert("RGB")


@lru_cache(maxsize=32)
def ui(name: str) -> Image.Image:
    mine = own_art(name)
    if mine:
        return scale(mine, W, H)
    return Image.open(ROOT / f"assets/ui/{name}.png").convert("RGBA")


@lru_cache(maxsize=64)
def symbol(name: str, size: int, tint: tuple[int, int, int]) -> Image.Image:
    mine = own_art(f"sym_{name}")
    if mine:
        return scale(mine, size, size)  # in its own colours
    path = ROOT / f"assets/ui/sym_{name}.png"
    if not path.exists():
        return Image.new("RGBA", (size, size))
    alpha = Image.open(path).convert("RGBA").getchannel("A").resize((size, size), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), tint)
    out.putalpha(alpha)
    return out


def picture(card: Card) -> Image.Image:
    mine = own_art(card.id)
    if mine:
        return scale(solid(mine), W, H)
    path = ROOT / f"assets/art/{card.id}.webp"
    if path.exists():
        return Image.open(path).convert("RGB")
    return Image.new("RGB", (W, H), (58, 44, 92))  # a new card with no picture yet


def fit_font(kind: str, text: str, size: int, width: int, smallest: int = 14):
    while size > smallest and font(kind, size).getlength(text) > width:
        size -= 1
    return font(kind, size)


def wrap(text: str, f, width: int) -> list[str]:
    lines, line = [], ""
    for word in text.split():
        trial = f"{line} {word}".strip()
        if line and f.getlength(trial) > width:
            lines.append(line)
            line = word
        else:
            line = trial
    return lines + [line]


def wrap_even(text: str, f, width: int) -> list[str]:
    """Wrap without leaving one lonely word on the last line."""
    lines = wrap(text, f, width)
    while width > 200 and len(wrap(text, f, width - 10)) == len(lines):
        width -= 10
    return wrap(text, f, width)


@lru_cache(maxsize=24)  # about 2 MB each
def _face(card: Card, finish: str, hidden: bool = False) -> Image.Image:
    """Everything that is the same on every copy of a card."""
    im = picture(card).convert("RGBA")
    im.alpha_composite(ui(f"frame_{card.rarity}"))
    d = ImageDraw.Draw(im)
    name, title = ("Who is this?", "") if hidden else (card.name, card.title.upper())
    d.text((W / 2, 640), name, font=fit_font("title", name, 46, 540), fill=INK, anchor="mm",
           stroke_width=2, stroke_fill=(16, 11, 28))
    d.text((W / 2, 680), title, font=fit_font("caps", title, 19, 520), fill=SOFT, anchor="mm")
    lore = blank_name(card) if hidden else card.lore
    for size in range(22, 14, -1):
        f = font("text", size)
        lines = wrap_even(lore, f, 500)
        step = int(size * 1.32)
        if len(lines) * step <= 82:
            break
    y = 760 - (len(lines) - 1) * step / 2
    for line in lines:
        d.text((W / 2, y), line, font=f, fill=INK, anchor="mm")
        y += step
    for x, stat in zip((130, 320, 510), STATS):
        tint = STAT_TINT[stat]
        im.alpha_composite(symbol(stat, 34, tint), (x - 66, 815))
        d.text((x - 29, 832), stat.upper(), font=font("bold", 15), fill=SOFT, anchor="lm")
        d.text((x + 62, 832), str(card.stat(stat)), font=font("bold", 30), fill=tint, anchor="rm")
    im.alpha_composite(symbol(card.pantheon, 44, INK), (44, 44))
    if finish != "plain":
        im.alpha_composite(ui(f"finish_{finish}"))
    im.putalpha(ImageChops.multiply(im.getchannel("A"), ui("mask").getchannel("A")))
    return im


def card_image(card: Card, serial: int | None = None, finish: str = "plain", stars: int = 0) -> Image.Image:
    im = _face(card, finish).copy()
    d = ImageDraw.Draw(im)
    if serial is not None:
        text = f"#{serial}"
        f = font("bold", 26)
        w = f.getlength(text) + 28
        d.rounded_rectangle((604 - w, 40, 604, 80), 20, fill=(21, 16, 31, 235), outline=(255, 224, 138), width=2)
        d.text((604 - w / 2, 60), text, font=f, fill=INK, anchor="mm")
    mine = own_art("star") if stars else None
    for i in range(stars):
        if mine:
            im.alpha_composite(scale(mine, 24, 24), (578 - i * 28, 92))
        else:
            _star(d, 590 - i * 28, 104)
    return im


def album_page(slots: list[tuple[Card, tuple[int, str, int] | None]]) -> Image.Image:
    """Every card of one mythology: found ones in colour, the rest in shadow.

    Each slot is a card with the (serial, finish, stars) to show, or None.
    """
    w, h = 200, 281
    out = []
    for card, best in slots:
        if best:
            out.append(card_image(card, *best).resize((w, h), Image.LANCZOS))
            continue
        im = _face(card, "plain", True).resize((w, h), Image.LANCZOS)
        alpha = im.getchannel("A")
        dark = Image.blend(ImageOps.grayscale(im).convert("RGB"), Image.new("RGB", (w, h), (24, 19, 38)), 0.78)
        ImageDraw.Draw(dark).rectangle((14, 184, w - 14, h - 14), fill=(24, 19, 38))
        ImageDraw.Draw(dark).text((w / 2, 224), "?", font=font("title", 44), fill=(120, 108, 150), anchor="mm")
        dark = dark.convert("RGBA")
        dark.putalpha(alpha)
        out.append(dark)
    sheet = Image.new("RGBA", (6 * w + 5 * 10, -(-len(out) // 6) * (h + 10) - 10))
    for i, im in enumerate(out):
        sheet.paste(im, (i % 6 * (w + 10), i // 6 * (h + 10)))
    return sheet


def riddle_image(card: Card, finish: str) -> Image.Image:
    """The card with its name and title left out."""
    return _face(card, finish, True).copy()


def _star(d: ImageDraw.ImageDraw, x: float, y: float, r: float = 12):
    from math import cos, pi, sin
    pts = [(x + cos(-pi / 2 + i * pi / 5) * (r if i % 2 == 0 else r * 0.45),
            y + sin(-pi / 2 + i * pi / 5) * (r if i % 2 == 0 else r * 0.45)) for i in range(10)]
    d.polygon(pts, fill=(255, 214, 94), outline=(70, 38, 10))


def boss_image(boss_id: str, name: str, title: str, lore: str, weak: str, hp: int, max_hp: int) -> Image.Image:
    """A wide picture of a server's boss with its health."""
    w, h = 960, 540
    mine = own_art(boss_id)
    if mine:
        side = scale(solid(mine), h, h)
        wall = side.resize((w, w), Image.LANCZOS).crop((0, (w - h) // 2, w, (w + h) // 2))
    else:
        art = Image.open(ROOT / f"assets/art/{boss_id}.webp").convert("RGB")
        side = art.crop((40, 45, 600, 605)).resize((h, h), Image.LANCZOS)
        wall = art.resize((w, round(H * w / W)), Image.LANCZOS).crop((0, 640, w, 640 + h))
    im = wall.filter(ImageFilter.GaussianBlur(16)).convert("RGBA")
    im.alpha_composite(Image.new("RGBA", (w, h), (13, 10, 24, 120)))
    fade = Image.linear_gradient("L").rotate(90).resize((h, h)).point(lambda v: min(255, v * 4))
    im.paste(side, (0, 0), ImageOps.mirror(fade))
    d = ImageDraw.Draw(im)
    x, room = 560, 370
    f = fit_font("title", name, 46, room)
    d.text((x, 110), name, font=f, fill=INK, anchor="lm", stroke_width=2, stroke_fill=(16, 11, 28))
    d.text((x, 154), title.upper(), font=fit_font("caps", title.upper(), 20, room), fill=SOFT, anchor="lm")
    y = 206
    for line in wrap_even(lore, font("text", 21), room):
        d.text((x, y), line, font=font("text", 21), fill=INK, anchor="lm")
        y += 29
    im.alpha_composite(symbol(weak, 34, STAT_TINT[weak]), (x, 378))
    d.text((x + 46, 395), f"Weak to {weak.title()}", font=font("bold", 22), fill=STAT_TINT[weak], anchor="lm")
    d.rounded_rectangle((x, 440, x + room, 476), 18, fill=(28, 22, 48), outline=INK, width=2)
    if hp:
        d.rounded_rectangle((x + 4, 444, x + 4 + max(28, (room - 8) * hp / max_hp), 472), 14, fill=(214, 72, 72))
    d.text((x + room / 2, 458), f"{hp} / {max_hp}" if hp else "Fallen", font=font("bold", 20), fill=INK, anchor="mm",
           stroke_width=2, stroke_fill=(16, 11, 28))
    return im


def back_image() -> Image.Image:
    return ui("back").copy()


def row(images: list[Image.Image], height: int = 450, gap: int = 18, per_row: int = 5) -> Image.Image:
    """Lay cards out side by side on a see-through sheet."""
    w = round(W * height / H)
    cols = min(per_row, len(images))
    rows = -(-len(images) // per_row)
    sheet = Image.new("RGBA", (cols * w + (cols - 1) * gap, rows * height + (rows - 1) * gap))
    for i, im in enumerate(images):
        r = i // per_row
        in_row = min(per_row, len(images) - r * per_row)
        left = (sheet.width - (in_row * w + (in_row - 1) * gap)) // 2
        sheet.paste(im.resize((w, height), Image.LANCZOS), (left + (i % per_row) * (w + gap), r * (height + gap)))
    return sheet


def to_bytes(im: Image.Image) -> io.BytesIO:
    buf = io.BytesIO()
    im.save(buf, "WEBP", quality=88, method=2)
    buf.seek(0)
    return buf
