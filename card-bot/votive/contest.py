"""Contests: three rounds, three cards a side, one card a round.

Each round names one stat. Both sides choose a card in secret, then the higher
number wins the round. Each mythology brings its own boon, and a team can only
hold so much divinity, so common cards stay useful.
"""
from __future__ import annotations

from dataclasses import dataclass, field

from .cards import STATS, CardSet

TEAM_SIZE = 3
TEAM_WEIGHT = 7  # Mortal weighs 1, Blessed 2, Heroic 3, Divine 4, Primordial 5

BOONS = {
    "greek": ("Hubris", "+3 while you are ahead"),
    "norse": ("Defiance", "+2 while you are behind"),
    "egyptian": ("Weighing", "+2 against a rarer card"),
    "celtic": ("Otherworld", "wins ties"),
    "mesopotamian": ("First Cities", "+2 in the first round"),
    "japanese": ("Trickery", "the other card's boon does nothing"),
    "slavic": ("Long Winter", "the other card gets -1"),
    "aztec": ("Last Sun", "+2 in the last round"),
    "chinese": ("Harmony", "+1 while the score is level"),
    "finnish": ("Old Songs", "may use its best stat, less 3"),
    "persian": ("Royal Glory", "+2 against a more common card"),
    "welsh": ("Shapechange", "+2 in its weakest stat"),
    "korean": ("Long Patience", "+1 for each card you have already played"),
    "filipino": ("Kinship", "+1 for each Filipino card beside it"),
    "basque": ("Old Stones", "losing by 1 or 2 is a tie instead"),
    "arthurian": ("The Quest", "+2 in its best stat"),
}


def weight(copies) -> int:
    return sum(c.card.tier + 1 for c in copies)


def check_team(copies):
    from .game import GameError
    if len(copies) != TEAM_SIZE:
        raise GameError(f"A team is {TEAM_SIZE} cards.")
    if len({c.card.id for c in copies}) != TEAM_SIZE:
        raise GameError("A team needs three different cards.")
    if weight(copies) > TEAM_WEIGHT:
        raise GameError(f"That team weighs {weight(copies)} and the limit is {TEAM_WEIGHT}. "
                        "Mortal weighs 1, Blessed 2, Heroic 3, Divine 4 and Primordial 5.")


@dataclass
class Fighter:
    """A card in a contest. Copies and plain cards both work."""
    card: object
    stars: int = 0
    bonus: int = 0

    @classmethod
    def of(cls, copy):
        return cls(copy.card, copy.stars)

    def stat(self, name: str) -> int:
        order = sorted(STATS, key=lambda s: -self.card.stat(s))
        return self.card.stat(name) + (order.index(name) < self.stars) + self.bonus


@dataclass
class Round:
    stat: str
    cards: tuple[Fighter, Fighter]
    totals: tuple[int, int]
    boons: tuple[bool, bool]  # whose boon mattered
    winner: int | None


@dataclass
class Contest:
    teams: tuple[list[Fighter], list[Fighter]]
    stats: list[str]
    rounds: list[Round] = field(default_factory=list)
    score: list[int] = field(default_factory=lambda: [0, 0])
    picks: list[int | None] = field(default_factory=lambda: [None, None])
    used: tuple[set[int], set[int]] = field(default_factory=lambda: (set(), set()))

    @classmethod
    def start(cls, a: list[Fighter], b: list[Fighter], rng) -> "Contest":
        return cls((a, b), [rng.choice(STATS) for _ in range(TEAM_SIZE)])

    @property
    def number(self) -> int:
        return len(self.rounds)

    @property
    def stat(self) -> str:
        return self.stats[self.number]

    @property
    def over(self) -> bool:
        left = TEAM_SIZE - self.number
        return left == 0 or abs(self.score[0] - self.score[1]) > left

    @property
    def winner(self) -> int | None:
        if self.score[0] == self.score[1]:
            return None
        return 0 if self.score[0] > self.score[1] else 1

    def left(self, side: int) -> list[int]:
        return [i for i in range(TEAM_SIZE) if i not in self.used[side]]

    def pick(self, side: int, index: int) -> Round | None:
        """Choose a card. Gives back the round once both sides have chosen."""
        if index in self.used[side]:
            raise ValueError("card already used")
        self.picks[side] = index
        return self._resolve() if None not in self.picks else None

    def value(self, side: int, mine: Fighter, theirs: Fighter) -> tuple[int, bool]:
        """What a card is worth this round, and whether its boon added to it."""
        base = mine.stat(self.stat)
        if theirs.card.pantheon == "japanese":
            return base, False
        if mine.card.pantheon == "finnish":
            song = max(mine.stat(s) for s in STATS) - 3
            return max(base, song), song > base
        if mine.card.pantheon == "korean":
            return base + self.number, self.number > 0
        if mine.card.pantheon == "filipino":
            kin = sum(f.card.pantheon == "filipino" for f in self.teams[side]) - 1
            return base + kin, kin > 0
        lead = self.score[side] - self.score[1 - side]
        works = {
            "greek": lead > 0,
            "norse": lead < 0,
            "egyptian": theirs.card.tier > mine.card.tier,
            "mesopotamian": self.number == 0,
            "aztec": self.number == TEAM_SIZE - 1,
            "chinese": lead == 0,
            "persian": theirs.card.tier < mine.card.tier,
            "arthurian": base == max(mine.stat(s) for s in STATS),
            "welsh": base == min(mine.stat(s) for s in STATS),
        }.get(mine.card.pantheon, False)
        bonus = {"chinese": 1, "greek": 3}.get(mine.card.pantheon, 2)
        return base + (bonus if works else 0), works

    def compare(self, a: Fighter, b: Fighter) -> tuple[tuple[int, int], tuple[bool, bool], int | None]:
        cards = (a, b)
        totals, boons = [0, 0], [False, False]
        for s in (0, 1):
            totals[s], boons[s] = self.value(s, cards[s], cards[1 - s])
        for s in (0, 1):
            foe = cards[1 - s].card.pantheon
            if cards[s].card.pantheon == "slavic" and foe != "japanese":
                totals[1 - s] -= 1
                boons[s] = True
        if totals[0] != totals[1]:
            winner = 0 if totals[0] > totals[1] else 1
            loser = 1 - winner
            if (cards[loser].card.pantheon == "basque" and cards[winner].card.pantheon != "japanese"
                    and totals[winner] - totals[loser] <= 2):
                winner, boons[loser] = None, True
        else:
            celtic = [cards[s].card.pantheon == "celtic" and cards[1 - s].card.pantheon != "japanese" for s in (0, 1)]
            winner = None
            if celtic[0] != celtic[1]:
                winner = 0 if celtic[0] else 1
                boons[winner] = True
        return tuple(totals), tuple(boons), winner

    def _resolve(self) -> Round:
        cards = tuple(self.teams[s][self.picks[s]] for s in (0, 1))
        totals, boons, winner = self.compare(*cards)
        result = Round(self.stat, cards, totals, boons, winner)
        for s in (0, 1):
            self.used[s].add(self.picks[s])
        if winner is not None:
            self.score[winner] += 1
        self.picks = [None, None]
        self.rounds.append(result)
        return result


def choose(contest: Contest, side: int, rng, skill: float = 0.7) -> int:
    """The computer's pick: usually its best card for the round, sometimes a bluff."""
    left = contest.left(side)
    if rng.random() > skill:
        return rng.choice(left)
    foes = [contest.teams[1 - side][i] for i in contest.left(1 - side)]

    def worth(i):
        me = contest.teams[side][i]
        won = 0
        for foe in foes:
            pair = (me, foe) if side == 0 else (foe, me)
            won += contest.compare(*pair)[2] == side
        # Among equal chances, keep the stronger card for later.
        return won, -sum(me.stat(s) for s in STATS)
    return max(left, key=worth)


GUARDIANS = ("Gatekeeper", "Riddler", "Ferryman", "Doorwarden", "Oracle", "Storm-Caller", "Bone-Counter", "Star-Reader", "Oathkeeper")


def guardian(cards: CardSet, step: int, rng) -> tuple[str, list[Fighter]]:
    """The opponent on one step of the trials. Harder as the steps go up."""
    limit = min(3 + (step + 1) // 3, TEAM_WEIGHT)
    if step % 10 == 0:
        limit = min(limit + 2, TEAM_WEIGHT + 1)
    while True:
        team = rng.sample(cards.all, TEAM_SIZE)
        if limit - 1 <= sum(c.tier + 1 for c in team) <= limit:
            break
    bonus = max(0, (step - 12) // 10)
    name = rng.choice(GUARDIANS)
    return name, [Fighter(c, bonus=bonus) for c in team]
