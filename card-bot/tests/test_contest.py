import random

from votive.cards import CardSet
from votive.contest import GIFTS, Climb, Contest, Fighter, choose, guardian

cards = CardSet()


def contest(a, b, stats):
    return Contest(([Fighter(cards[c]) for c in a], [Fighter(cards[c]) for c in b]), list(stats))


def play(c, a, b):
    assert c.pick(0, a) is None
    return c.pick(1, b)


def test_boons():
    c = contest(["hoplite", "minotaur", "satyr"], ["draugr", "fenrir", "huldra"], ["might", "might", "guile"])
    r = play(c, 0, 0)
    assert r.totals == (6, 7) and r.winner == 1
    r = play(c, 1, 1)  # neither: the Greek side is behind, the Norse side ahead
    assert r.totals == (9, 10)
    assert c.over and c.winner == 1


def test_defiance_and_trickery():
    c = contest(["draugr", "shieldmaiden", "huldra"], ["kappa", "tanuki", "kasa-obake"], ["guile", "might", "might"])
    play(c, 0, 0)
    assert c.score == [0, 1]
    assert play(c, 1, 1).totals == (6, 3)  # Trickery stops Defiance


def test_celtic_wins_ties_and_winter_bites():
    c = contest(["bard", "selkie", "puca"], ["satyr", "harpy", "dryad"], ["grace", "might", "guile"])
    assert play(c, 0, 0).winner == 0
    c = contest(["domovoi", "rusalka", "bannik"], ["hoplite", "satyr", "dryad"], ["grace", "might", "guile"])
    assert play(c, 0, 0).totals == (6, 3)


def test_newer_boons():
    c = contest(["jiangshi", "nian", "door-god"], ["hoplite", "satyr", "dryad"], ["might", "might", "guile"])
    assert play(c, 0, 0).totals == (7, 6)
    c = contest(["tonttu", "great-pike", "iku-turso"], ["hoplite", "satyr", "dryad"], ["guile", "might", "guile"])
    assert play(c, 1, 0).totals == (4, 2)  # seven Might less 3 beats three Guile
    c = contest(["rostam", "div", "peri"], ["hoplite", "satyr", "dryad"], ["guile", "might", "guile"])
    assert play(c, 0, 0).totals == (8, 2)
    c = contest(["afanc", "corgi", "coblynau"], ["hoplite", "satyr", "dryad"], ["grace", "might", "guile"])
    assert play(c, 0, 0).totals == (4, 4)


def test_newest_boons():
    c = contest(["dokkaebi", "haetae", "bulgae"], ["hoplite", "satyr", "dryad"], ["guile", "might", "grace"])
    assert play(c, 0, 0).totals == (5, 2)
    assert play(c, 1, 1).totals == (6, 3)
    c = contest(["tiyanak", "nuno", "satyr"], ["hoplite", "draugr", "dryad"], ["guile", "might", "grace"])
    assert play(c, 0, 0).totals == (8, 2)
    c = contest(["gaueko", "lamia", "olentzero"], ["draugr", "hoplite", "dryad"], ["might", "might", "grace"])
    assert play(c, 0, 0).winner is None
    assert play(c, 1, 1).winner == 1
    c = contest(["squire", "black-knight", "ford-damsel"], ["hoplite", "satyr", "kappa"], ["might", "might", "guile"])
    assert play(c, 1, 0).totals == (9, 6)


def test_gifts_and_champions():
    rng = random.Random(1)
    climb = Climb([Fighter(cards[c]) for c in ("zeus", "satyr", "dryad")], 9)
    by_id = {g.id: g for g in GIFTS}
    climb.take(by_id["might"])
    assert climb.step == 10 and climb.team[1].stat("might") == cards["satyr"].might + 1
    climb.take(by_id["least"])
    assert climb.team[1].stat("might") == cards["satyr"].might + 2
    climb.take(by_id["silence"])
    climb.take(by_id["foresight"])
    _, c = climb.next_contest(cards, rng)
    assert c.silenced == {1} and c.foreseen
    assert climb.next_contest(cards, rng)[1].silenced == set()
    assert len({g.id for g in climb.offers(rng)}) == 3
    for step in (10, 20, 50):
        name, team = guardian(cards, step, rng)
        assert name.startswith("Champion") and len({f.card.pantheon for f in team}) == 1


def test_silence_beats_every_boon():
    c = contest(["hoplite", "minotaur", "satyr"], ["domovoi", "bard", "kappa"], ["might", "might", "guile"])
    c.silenced.add(1)
    assert play(c, 0, 0).totals == (6, 3)


def test_whole_contests_and_guardians():
    rng = random.Random(3)
    for step in range(1, 120):
        _, a = guardian(cards, step, rng)
        _, b = guardian(cards, step, rng)
        c = Contest.start(a, b, rng)
        while not c.over:
            c.pick(0, choose(c, 0, rng))
            c.pick(1, choose(c, 1, rng))
        assert 1 <= len(c.rounds) <= 3
