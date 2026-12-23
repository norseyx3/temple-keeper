import collections

import pytest

from votive import render
from votive.cards import FINISHES, RARITIES, ROOT, CardSet
from votive.contest import BOONS

cards = CardSet()
BUDGET = {"mortal": 12, "blessed": 15, "heroic": 18, "divine": 22, "primordial": 26}


def test_every_mythology_is_built_the_same_way():
    for p in cards.pantheons:
        spread = collections.Counter(c.rarity for c in cards.pantheon(p))
        assert all(spread[r] for r in RARITIES), p
        assert spread["primordial"] == 1, p
        assert p in BOONS
        assert (ROOT / f"assets/ui/sym_{p}.png").exists()


@pytest.mark.parametrize("card", cards.all, ids=lambda c: c.id)
def test_card(card):
    assert card.might + card.guile + card.grace == BUDGET[card.rarity]
    assert all(1 <= card.stat(s) <= 10 for s in ("might", "guile", "grace"))
    assert (ROOT / f"assets/art/{card.id}.webp").exists()
    assert len(card.name) <= 40 and 20 <= len(card.lore) <= 125
    title = render.fit_font("title", card.name, 46, 540)
    assert title.getlength(card.name) <= 540
    assert title.size >= 24, "the name is too long to read"


def test_names_are_found_without_accents():
    assert cards.find("puca").id == "puca"
    assert cards.find("cu chulainn").id == "cuchulainn"
    assert cards.find("nobody") is None


def test_images():
    for finish in FINISHES:
        assert render.card_image(cards["zeus"], 12, finish, 3).size == (640, 900)
    sheet = render.row([render.card_image(c) for c in cards.all[:5]], 300, per_row=3)
    assert len(render.to_bytes(sheet).getvalue()) < 2_000_000


def test_own_art_replaces_the_built_in_picture(tmp_path, monkeypatch):
    from PIL import Image
    monkeypatch.setattr(render, "MINE", tmp_path)
    (tmp_path / "art").mkdir()
    Image.new("RGB", (300, 200), (255, 0, 0)).save(tmp_path / "art/zeus.png")
    im = render.picture(cards["zeus"])
    assert im.size == (640, 900) and im.getpixel((320, 450)) == (255, 0, 0)
