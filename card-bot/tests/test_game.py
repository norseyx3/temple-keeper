import time

import pytest

from votive import boss as bosses
from votive import game as g
from votive import quests
from votive.game import Game, GameError, Pull


def give(game, uid, card_id, finish="plain"):
    return game._mint(uid, Pull(game.cards[card_id], finish))


def test_draw_claim_and_waiting(game, clock):
    draw = game.draw(1)
    with pytest.raises(GameError, match="draw again"):
        game.draw(1)
    with pytest.raises(GameError, match="picks first"):
        game.claim(draw, 0, 2)
    copy = game.claim(draw, 0, 1)
    assert copy.owner == 1 and copy.serial == 1
    with pytest.raises(GameError, match="already took"):
        game.claim(draw, 1, 1)
    clock.now += g.FIRST_PICK
    with pytest.raises(GameError, match="already been taken"):
        game.claim(draw, 0, 2)
    game.claim(draw, 1, 2)
    clock.now += g.DRAW_OPEN
    with pytest.raises(GameError, match="Too late"):
        game.claim(draw, 2, 3)
    clock.now += g.DRAW_WAIT
    other = game.draw(3)
    clock.now += g.FIRST_PICK
    game.claim(other, 0, 2)  # the five minutes have passed


def test_serials_never_repeat(game):
    a, b = give(game, 1, "zeus"), give(game, 2, "zeus")
    game.offer(2, [b.id])
    assert [a.serial, b.serial, give(game, 1, "zeus").serial] == [1, 2, 3]


def test_daily_streak(game, clock):
    assert game.daily(1).streak == 1
    with pytest.raises(GameError):
        game.daily(1)
    clock.now += g.DAY
    assert game.daily(1).streak == 2
    clock.now += 2 * g.DAY
    assert game.daily(1).streak == 1
    assert game.user(1)["packs"] == 4


def test_packs_cost_and_promise(game):
    assert len(game.open_pack(1)) == 5  # the free starting pack
    with pytest.raises(GameError, match="costs 300"):
        game.open_pack(1)
    assert game.user(1)["obols"] < g.PACK_PRICE
    game._earn(1, 100_000)
    dry = 0
    for _ in range(200):
        copies = game.open_pack(1)
        assert any(c.card.tier >= 1 for c in copies)
        dry = 0 if any(c.card.tier >= 3 for c in copies) else dry + 1
        assert dry < g.PITY
    assert {c.card.pantheon for c in game.open_pack(1, "norse")} == {"norse"}


def test_festival(game, clock):
    seen = []
    for _ in range(len(game.cards.pantheons)):
        p, ends = game.festival()
        assert clock.now < ends <= clock.now + 7 * g.DAY
        assert time.gmtime(ends).tm_wday == 0 and time.gmtime(ends).tm_hour == 0
        seen.append(p)
        clock.now = ends
    assert len(set(seen)) >= len(seen) * 0.6
    guest = game.festival()[0]
    pulls = [game.roll().card.pantheon for _ in range(4000)]
    assert 0.17 < pulls.count(guest) / 4000 < 0.26
    assert game.pantheon_price(guest) == g.PACK_PRICE


def test_burning_packs_loses_obols(game):
    game._earn(1, 1_000_000)
    n = 1500
    worth = sum(c.offer_value for _ in range(n) for c in game.open_pack(1)) / n
    assert worth < g.PACK_PRICE * 0.85


def test_trade_is_all_or_nothing(game):
    mine, theirs = give(game, 1, "zeus"), give(game, 2, "loki")
    game.lock(2, theirs.id)
    with pytest.raises(GameError, match="locked"):
        game.trade(1, [mine.id], 2, [theirs.id])
    assert game.copy(mine.id).owner == 1
    game.lock(2, theirs.id)
    game.trade(1, [mine.id], 2, [theirs.id])
    assert game.copy(mine.id).owner == 2 and game.copy(theirs.id).owner == 1
    with pytest.raises(GameError, match="not yours"):
        game.trade(1, [mine.id], 2, [])


def test_offer_fails_whole(game):
    a, b = give(game, 1, "satyr"), give(game, 2, "satyr")
    with pytest.raises(GameError):
        game.offer(1, [a.id, b.id])
    assert game.copy(a.id).owner == 1
    assert game.offer(1, [a.id, a.id]) == g.OFFER_VALUE["mortal"]


def test_spares_keep_the_best_copy(game):
    first, foil, last = give(game, 1, "satyr"), give(game, 1, "satyr", "gilded"), give(game, 1, "satyr")
    give(game, 1, "zeus"), give(game, 1, "zeus")
    assert {c.id for c in game.spares(1)} == {first.id, last.id}
    assert foil.id not in {c.id for c in game.spares(1)}


def test_swaps(game):
    a, b = give(game, 1, "satyr"), give(game, 1, "satyr")
    give(game, 1, "zeus"), give(game, 1, "loki"), give(game, 1, "loki"), give(game, 2, "loki")
    assert [c.id for c in game.swaps(1, 2)] == [b.id]
    game.lock(1, b.id)
    assert [c.id for c in game.swaps(1, 2)] == [a.id]
    assert game.swaps(2, 1) == []


def test_ascend(game):
    keep = give(game, 1, "crocodile")
    with pytest.raises(GameError, match="takes 1 spare copy"):
        game.ascend(1, keep.id)
    for _ in range(6):
        give(game, 1, "crocodile")
    for stars in (1, 2, 3):
        assert game.ascend(1, keep.id).stars == stars
    top = game.copy(keep.id)
    assert [top.stat(s) for s in ("might", "guile", "grace")] == [9, 4, 2]
    assert len(game.collection(1)) == 1
    with pytest.raises(GameError, match="every star"):
        game.ascend(1, keep.id)


def test_wishes(game):
    for c in game.cards.all[:g.WISH_SLOTS]:
        assert game.wish(1, c)
    with pytest.raises(GameError):
        game.wish(1, game.cards.all[g.WISH_SLOTS])
    assert game.wish(1, game.cards.all[0]) is False
    assert game.wishers(game.cards.all[1]) == [1]


def test_set_reward_is_paid_once_and_survives_trading(game):
    copies = [give(game, 1, c.id) for c in game.cards.pantheon("greek")]
    before = game.user(1)["obols"]
    assert game.reward_sets(1) == ["greek"]
    assert game.reward_sets(1) == []
    assert game.user(1)["obols"] == before + g.SET_REWARD
    game.give(1, 2, copies[0].id)
    assert game.progress(1)["greek"] == (len(copies), len(copies), True)


def test_team_rules(game):
    zeus, ra, satyr, dryad, draugr = (give(game, 1, c) for c in ("zeus", "ra", "satyr", "dryad", "draugr"))
    with pytest.raises(GameError, match="weighs 11"):
        game.set_team(1, [zeus.id, ra.id, satyr.id])
    game.set_team(1, [zeus.id, satyr.id, dryad.id])
    with pytest.raises(GameError, match="on your team"):
        game.offer(1, [zeus.id])
    game.set_team(1, [draugr.id, satyr.id, dryad.id])
    game.offer(1, [zeus.id])


def test_trials_a_day(game, clock):
    for _ in range(3):
        step = game.begin_trial(1)
        game.end_trial(1, step, True)
    assert game.user(1)["trial"] == 3
    with pytest.raises(GameError, match="today's 3"):
        game.begin_trial(1)
    clock.now += g.DAY
    assert game.begin_trial(1) == 4


def test_leaderboard_by_server(game):
    give(game, 1, "zeus"), give(game, 2, "zeus"), give(game, 2, "ra")
    game.visit(1, 99)
    assert game.top("cards found") == [(2, 2), (1, 1)]
    assert game.top("cards found", game.players(99)) == [(1, 1)]
    for board in Game.BOARDS:
        game.top(board)


def test_quests_pay_once(game, clock):
    for day in range(30):
        clock.now += g.DAY
        todays = game.quests(1)
        assert todays == game.quests(1) and not any(q[2] for q in todays)
        before = game.user(1)["obols"]
        for quest, _, _ in todays:
            game._did(1, quest.key, quest.goal)
        assert all(q[2] for q in game.quests(1))
        assert game.user(1)["obols"] == before + 3 * quests.QUEST_REWARD + quests.ALL_DONE_REWARD
        game._did(1, todays[0][0].key, 5)
        assert game.user(1)["obols"] == before + 3 * quests.QUEST_REWARD + quests.ALL_DONE_REWARD


def test_reminders_come_once_per_draw(game, clock):
    game.draw(1)
    assert game.toggle_remind(1) is True
    assert game.due_reminders() == []
    clock.now += g.DRAW_WAIT
    assert game.due_reminders() == [1]
    assert game.due_reminders() == []
    game.draw(1)
    clock.now += g.DRAW_WAIT
    assert game.due_reminders() == [1]
    assert game.toggle_remind(1) is False


def test_market(game):
    z = give(game, 1, "zeus")
    game._earn(2, 1000)
    with pytest.raises(GameError, match="at least 600"):
        game.sell(1, z.id, 10, 5)
    game.sell(1, z.id, 700, 5)
    for blocked in (lambda: game.offer(1, [z.id]), lambda: game.give(1, 2, z.id), lambda: game.sell(1, z.id, 700, 5)):
        with pytest.raises(GameError, match="on the market"):
            blocked()
    assert game.market(6) == [] and len(game.market(5)) == 1
    with pytest.raises(GameError, match="your own"):
        game.buy(1, z.id, 700)
    with pytest.raises(GameError, match="no longer"):
        game.buy(2, z.id, 699)
    with pytest.raises(GameError, match="costs 700"):
        game.buy(3, z.id, 700)
    before = game.user(1)["obols"]
    assert game.buy(2, z.id, 700)[1] == 665
    assert game.copy(z.id).owner == 2 and game.user(1)["obols"] == before + 665
    assert game.user(2)["obols"] == g.START_OBOLS + 300
    with pytest.raises(GameError, match="no longer"):
        game.buy(3, z.id, 700)


def test_market_cards_are_not_used_as_spares(game):
    keep, extra = give(game, 1, "satyr"), give(game, 1, "satyr")
    game.sell(1, extra.id, 50, 5)
    assert extra.id not in {c.id for c in game.spares(1)}
    with pytest.raises(GameError, match="takes 1 spare"):
        game.ascend(1, keep.id)
    game.unsell(1, extra.id)
    assert game.ascend(1, keep.id).stars == 1


def test_feats_and_titles(game):
    assert game.reward_feats(1) == []
    give(game, 1, "zeus")
    assert {f.id for f in game.reward_feats(1)} == {"primordial", "first-print"}
    assert game.reward_feats(1) == []
    with pytest.raises(GameError, match="not earned"):
        game.set_title(1, "duel-25")
    assert game.set_title(1, "primordial") == "Witness to the Beginning"
    assert game.set_title(1, None) == ""
    game.offer(1, [game.collection(1)[0].id])
    assert next(done for f, _, done in game.feats(1) if f.id == "first-print"), "a feat stays once it is reached"


def test_wandering_cards(game, clock):
    game.set_wander(5, 88)
    (server, channel, pull), = game.wanderers_due()
    assert (server, channel) == (5, 88) and game.wanderers_due() == []
    game.wander_posted(5, 123)
    assert game.guess(1, 5, 123, "not a name at all") is None
    copy = game.guess(1, 5, 123, pull.card.name)
    assert copy.owner == 1 and copy.card == pull.card
    with pytest.raises(GameError, match="moved on"):
        game.guess(2, 5, 123, pull.card.name)
    assert game.wanderers_due() == []
    clock.now += g.WANDER_GAP[1]
    assert len(game.wanderers_due()) == 1
    game.wander_posted(5, None)
    clock.now += g.HOUR
    assert len(game.wanderers_due()) == 1
    game.set_wander(5, None)
    clock.now += g.DAY
    assert game.wanderers_due() == []


def test_boss(game, clock):
    for uid in (1, 2):
        game.visit(uid, 5)
        game.set_team(uid, [give(game, uid, c).id for c in ("crocodile", "scarab", "zeus")])
    first = game.boss(5)
    assert first["hp"] == 2 * bosses.HP_PER_PLAYER
    strikes = 0
    while True:
        hits = [game.strike(uid, 5) for uid in (1, 2) if game.boss(5)["fell_at"] is None]
        strikes += len(hits)
        if hits[-1].fell:
            break
        with pytest.raises(GameError, match="resting"):
            game.strike(1, 5)
        clock.now += bosses.STRIKE_WAIT
    assert 6 <= strikes <= 24
    assert set(hits[-1].rewards) == {1, 2}
    assert sum(d for _, d in game.strikers(5)) == first["max_hp"]
    with pytest.raises(GameError, match="has fallen"):
        game.strike(1, 5)
    clock.now += bosses.REST
    assert game.boss(5)["boss"] != first["boss"] and game.strikers(5) == []


def test_a_save_from_the_first_release_still_opens(tmp_path):
    a = Game(tmp_path / "a.db")
    give(a, 1, "zeus")
    for table, columns in Game.NEW_COLUMNS.items():
        for name in columns:
            a.db.execute(f"ALTER TABLE {table} DROP COLUMN {name}")
    a.db.close()
    b = Game(tmp_path / "a.db")
    b.visit(1, 5)
    assert b.toggle_remind(1) and len(b.collection(1)) == 1


def test_save_file_and_backup(tmp_path):
    a = Game(tmp_path / "a.db")
    give(a, 1, "zeus")
    a.backup(tmp_path / "copy.db")
    a.db.close()
    assert Game(tmp_path / "copy.db").collection(1)[0].card.id == "zeus"
