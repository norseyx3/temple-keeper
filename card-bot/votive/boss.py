"""A monster shared by everyone in a server. All its strikers are paid when it falls."""
from __future__ import annotations

import csv
from dataclasses import dataclass

from .cards import ROOT, STATS

HP_PER_PLAYER = 500
STRIKE_WAIT = 4 * 3600
REST = 12 * 3600  # between one boss and the next
OLD_ENEMY = 15  # for each card from the boss's own mythology
SHARE_POT = 400  # split by damage, for each expected player
FLAT = 150  # to everyone who struck at least once


@dataclass(frozen=True)
class Boss:
    id: str
    name: str
    title: str
    weak: str
    pantheon: str
    lore: str


def load() -> dict[str, Boss]:
    with open(ROOT / "data/bosses.csv", encoding="utf-8-sig", newline="") as fh:
        return {r["id"]: Boss(r["id"], r["name"], r["title"], r["weak"], r["pantheon"], r["lore"]) for r in csv.DictReader(fh)}


@dataclass
class Strike:
    damage: int
    lucky: int
    old_enemies: int
    hp: int
    fell: bool
    rewards: dict[int, int]  # obols by player, once it has fallen


def damage(team, boss: Boss, rng) -> tuple[int, int, int]:
    """Total, the lucky part, and how many cards were old enemies."""
    base = sum(c.stat(s) * (3 if s == boss.weak else 1) for c in team for s in STATS)
    enemies = sum(c.card.pantheon == boss.pantheon for c in team)
    lucky = rng.randint(0, 20)
    return base + enemies * OLD_ENEMY + lucky, lucky, enemies
