"""Shows your own art on finished cards without starting the bot.

Looks through my-files/art, says what each picture replaces, and saves how it
will look in my-files/preview.
"""
from difflib import get_close_matches
from pathlib import Path

from PIL import Image

from votive import boss, render
from votive.cards import FINISHES, MINE, PANTHEONS, RARITIES, STATS, CardSet

KINDS = (".png", ".webp", ".jpg", ".jpeg")


def previews() -> dict:
    """What each file name replaces: (words for people, shape, how to draw it)."""
    cards, bosses = CardSet(), boss.load()
    out = {}
    for c in cards.all:
        out[c.id] = (f"the card {c.name}", (render.W, render.H), lambda c=c: render.card_image(c, 12))
    for b in bosses.values():
        out[b.id] = (f"the boss {b.name}", (1, 1), lambda b=b: render.boss_image(b.id, b.name, b.title, b.lore, b.weak, 700, 1000))
    for r in RARITIES:
        out[f"frame_{r}"] = (f"the {r.title()} frame", (render.W, render.H), lambda c=cards.by_rarity[r][0]: render.card_image(c, 12))
    for f in FINISHES[1:]:
        out[f"finish_{f}"] = (f"the {f} shine", (render.W, render.H), lambda f=f: render.card_image(cards["zeus"], 12, f))
    for p in PANTHEONS:
        out[f"sym_{p}"] = (f"the {PANTHEONS[p]} symbol", (1, 1), lambda p=p: render.card_image(cards.pantheon(p)[0], 12))
    for s in STATS:
        out[f"sym_{s}"] = (f"the {s.title()} symbol", (1, 1), lambda: render.card_image(cards["zeus"], 12))
    out["star"] = ("the star", (1, 1), lambda: render.card_image(cards["zeus"], 12, "plain", 3))
    out["mask"] = ("the outline of every card", (render.W, render.H), lambda: render.card_image(cards["zeus"], 12))
    return out


def check(folder: Path, save: Path) -> list[str]:
    """One line about each picture."""
    known, lines = previews(), []
    for path in sorted(p for p in folder.glob("*") if p.suffix.lower() in KINDS):
        name = path.stem
        if name not in known:
            near = get_close_matches(name.lower().replace(" ", "-"), known, 1)
            lines.append(f"?  {path.name}: nothing has this name." + (f" Did you mean {near[0]}.png?" if near else ""))
            continue
        what, shape, draw = known[name]
        try:
            with Image.open(path) as im:
                im.load()
                w, h = im.size
        except OSError:
            lines.append(f"!  {path.name}: this file can't be read. Export it as PNG again.")
            continue
        save.mkdir(parents=True, exist_ok=True)
        draw().save(save / f"{name}.png")
        note = "" if abs(w / h - shape[0] / shape[1]) < 0.01 else " Its shape is different, so the edges are cut off."
        lines.append(f"OK {path.name} ({w}x{h}): {what}.{note}")
    return lines


if __name__ == "__main__":
    (MINE / "art").mkdir(parents=True, exist_ok=True)
    found = check(MINE / "art", MINE / "preview")
    print("\n".join(found) or "There are no pictures in my-files/art yet.")
    if found:
        print("\nOpen the my-files/preview folder to see how they look.")
