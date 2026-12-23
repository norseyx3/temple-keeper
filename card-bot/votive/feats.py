"""Lasting achievements. Each pays once and gives a title to show on /profile."""
from __future__ import annotations

from dataclasses import dataclass
from typing import Callable


@dataclass(frozen=True)
class Feat:
    id: str
    title: str
    text: str
    goal: int
    reward: int
    have: Callable  # (game, uid) -> how far along


def _ever(key: str):
    return lambda game, uid: game.ever(uid, key)


def _user(column: str):
    return lambda game, uid: game.user(uid)[column]


def _own(where: str):
    return lambda game, uid: game.db.execute(f"SELECT COUNT(*) FROM copies WHERE owner=? AND {where}", (uid,)).fetchone()[0]


def _found(game, uid):
    return sum(p[0] for p in game.progress(uid).values())


def _found_tier(tier: int):
    return lambda game, uid: sum(game.cards[c].tier == tier for c in game.found(uid) if c in game.cards.by_id)


FEATS = (
    Feat("found-10", "Pilgrim", "Find 10 different cards", 10, 50, _found),
    Feat("found-50", "Acolyte", "Find 50 different cards", 50, 200, _found),
    Feat("found-100", "Keeper of the Archive", "Find 100 different cards", 100, 500, _found),
    Feat("divine", "Touched by the Divine", "Find a Divine card", 1, 100, _found_tier(3)),
    Feat("primordial", "Witness to the Beginning", "Find a Primordial card", 1, 300, _found_tier(4)),
    Feat("primordial-6", "Friend of the First Ones", "Find six Primordial cards", 6, 1000, _found_tier(4)),
    Feat("starlit", "Stargazer", "Own a starlit card", 1, 150, _own("finish='starlit'")),
    Feat("first-print", "First in Line", "Own a card numbered #1", 1, 50, _own("serial=1")),
    Feat("three-stars", "Ascendant", "Give a card all three stars", 1, 200, _own("stars=3")),
    Feat("set-1", "Mythographer", "Complete a mythology", 1, 300, lambda g, u: sum(p[2] for p in g.progress(u).values())),
    Feat("set-4", "Voice of Four Winds", "Complete four mythologies", 4, 1000, lambda g, u: sum(p[2] for p in g.progress(u).values())),
    Feat("trial-10", "Climber", "Pass step 10 of the trials", 10, 150, _user("trial")),
    Feat("trial-30", "Unbowed", "Pass step 30 of the trials", 30, 600, _user("trial")),
    Feat("duel-1", "Challenger", "Win a duel", 1, 50, _user("wins")),
    Feat("duel-25", "Champion", "Win 25 duels", 25, 500, _user("wins")),
    Feat("boss-1", "Monster Slayer", "Help bring down a server boss", 1, 100, _ever("felled")),
    Feat("boss-10", "Bane of Titans", "Help bring down ten server bosses", 10, 800, _ever("felled")),
    Feat("guess-5", "Name-Knower", "Name five wandering cards", 5, 100, _ever("guess")),
    Feat("guess-50", "Walking Library", "Name fifty wandering cards", 50, 700, _ever("guess")),
    Feat("streak-7", "Devoted", "Collect the daily gift seven days in a row", 7, 100, _user("streak")),
    Feat("streak-30", "Faithful", "Collect the daily gift thirty days in a row", 30, 700, _user("streak")),
    Feat("quests-30", "Errand Runner", "Finish 30 quests", 30, 300, _ever("quest")),
    Feat("offer-100", "Tender of the Fire", "Offer 100 cards", 100, 200, _ever("offer")),
    Feat("trade-5", "Friend to Strangers", "Make five trades", 5, 100, _ever("trade")),
    Feat("sale-5", "Merchant", "Sell five cards on the market", 5, 100, _ever("sale")),
)
BY_ID = {f.id: f for f in FEATS}
