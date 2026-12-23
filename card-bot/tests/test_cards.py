import collections

import pytest

from votive import render
from votive.boss import load as load_bosses
from votive.cards import FINISHES, RARITIES, ROOT, CardSet, blank_name, sounds_like
from votive.contest import BOONS

cards = CardSet()
bosses = load_bosses()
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


def test_every_mythology_has_a_boss():
    assert {b.pantheon for b in bosses.values()} == set(cards.pantheons)


@pytest.mark.parametrize("boss", bosses.values(), ids=lambda b: b.id)
def test_boss(boss):
    assert boss.weak in ("might", "guile", "grace")
    assert render.boss_image(boss.id, boss.name, boss.title, boss.lore, boss.weak, 5, 10).size == (960, 540)
    lines = render.wrap_even(boss.lore, render.font("text", 21), 370)
    assert len(lines) <= 5, "the text runs into the weak spot"


def test_names_are_found_without_accents():
    assert cards.find("puca").id == "puca"
    assert cards.find("cu chulainn").id == "cuchulainn"
    assert cards.find("nobody") is None


def test_riddles_do_not_give_the_name_away():
    assert "scribe" not in blank_name(cards["scribe"]) and "_____" in blank_name(cards["scribe"])
    assert blank_name(cards["zeus"]) == cards["zeus"].lore


def test_guesses():
    for guess, card in (("huitzilopotchli", "huitzilopochtli"), ("Morrigan", "morrigan"), ("great pike", "great-pike"), ("baba yaga", "baba-yaga"), ("scribe", "scribe"), ("archer", "pass-archer")):
        assert sounds_like(guess, cards[card]), guess
    for guess, card in (("", "ea"), ("ra", "ea"), ("zeus", "hades"), ("satyr", "sphinx")):
        assert not sounds_like(guess, cards[card]), guess
    for a in cards.all:
        assert not [b.id for b in cards.all if b != a and sounds_like(a.name, b) and a.id != "xolotl"], a.id  # Xolotl will do for his axolotl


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
