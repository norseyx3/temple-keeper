"""Several players do thousands of random things, and the save must stay sound throughout."""
import random

import pytest

from votive import game as g
from votive.game import Game, GameError

PLAYERS = (1, 2, 3, 4)


def sound(game):
    one = lambda sql: game.db.execute(sql).fetchone()[0]  # noqa: E731
    assert one("SELECT COUNT(*) FROM users WHERE obols<0 OR packs<0") == 0
    assert one("SELECT COUNT(*) FROM team t LEFT JOIN copies c ON c.id=t.copy WHERE c.owner IS NOT t.user") == 0
    assert one("SELECT COUNT(*) FROM market m LEFT JOIN copies c ON c.id=m.copy WHERE c.owner IS NOT m.seller") == 0
    assert one("SELECT COUNT(*) FROM market m JOIN team t ON t.copy=m.copy") == 0
    assert one("SELECT COUNT(*) FROM copies c JOIN serials s ON s.card=c.card WHERE c.serial>s.last") == 0
    assert one("SELECT COUNT(*) FROM copies c LEFT JOIN seen s ON s.user=c.owner AND s.card=c.card WHERE s.card IS NULL") == 0


@pytest.mark.parametrize("seed", range(4))
def test_soak(clock, seed):
    rng = random.Random(seed)
    game = Game(rng=rng, clock=clock)
    for uid in PLAYERS:
        game.visit(uid, 5)
        game._earn(uid, 3000)
    worked = {}

    def some(uid, n=1):
        have = game.collection(uid)
        return [c.id for c in rng.sample(have, min(n, len(have)))]

    def draw(a, b):
        d = game.draw(a)
        game.claim(d, rng.randrange(3), a)
        clock.now += g.FIRST_PICK
        game.claim(d, rng.randrange(3), b)

    def buy(a, b):
        goods = game.market(5)
        if goods:
            copy, price = rng.choice(goods)
            game.buy(a, copy.id, price)

    acts = {
        "draw": draw, "buy": buy,
        "daily": lambda a, b: game.daily(a),
        "pack": lambda a, b: game.open_pack(a, rng.choice([None, "greek"])),
        "trade": lambda a, b: game.trade(a, some(a, 2), b, some(b, 2)),
        "gift": lambda a, b: game.give(a, b, some(a)[0]),
        "offer": lambda a, b: game.offer(a, some(a, 2)),
        "ascend": lambda a, b: game.ascend(a, some(a)[0]),
        "lock": lambda a, b: game.lock(a, some(a)[0]),
        "team": lambda a, b: game.set_team(a, some(a, 3)),
        "sell": lambda a, b: game.sell(a, some(a)[0], rng.randint(5, 700), 5),
        "unsell": lambda a, b: game.unsell(a, some(a)[0]),
        "strike": lambda a, b: game.strike(a, 5),
        "trial": lambda a, b: game.end_trial(a, game.begin_trial(a), rng.random() < 0.5),
        "duel": lambda a, b: game.end_duel(a, b),
        "rewards": lambda a, b: (game.reward_sets(a), game.reward_feats(a)),
    }
    for step in range(2500):
        name = rng.choice(list(acts))
        try:
            acts[name](*rng.sample(PLAYERS, 2))
            worked[name] = worked.get(name, 0) + 1
        except (GameError, IndexError):
            pass
        clock.now += rng.choice((1, 60, 900, 7200))
        if step % 25 == 0:
            sound(game)
    sound(game)
    assert set(worked) == set(acts), "something never succeeded"
