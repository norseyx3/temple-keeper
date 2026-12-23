"""Three small goals a day for every player."""
from __future__ import annotations

import random
from dataclasses import dataclass

QUEST_REWARD = 40
ALL_DONE_REWARD = 60


@dataclass(frozen=True)
class Quest:
    key: str  # what is counted
    goal: int
    text: str


# One is chosen from each row, so every day has something quick and something longer.
# None of them needs a second player, so a quiet server can still finish them.
TABLE = (
    (Quest("draw", 2, "Draw twice"), Quest("draw", 3, "Draw three times"), Quest("found", 1, "Find a card you have never had")),
    (Quest("pack", 1, "Open a pack"), Quest("offer", 3, "Offer three cards"), Quest("rare", 1, "Get a Heroic card or better")),
    (Quest("trial", 1, "Pass a trial step"), Quest("trial", 2, "Pass two trial steps"), Quest("fight", 3, "Fight three contests, win or lose"),
     Quest("strike", 1, "Strike the server's boss")),
)


def todays(uid: int, day: int) -> list[Quest]:
    """The same three all day for one player, and different ones for another."""
    rng = random.Random(f"{uid}/{day}")
    return [rng.choice(row) for row in TABLE]
