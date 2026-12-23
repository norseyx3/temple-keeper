"""The rules of the game and its save file. Knows nothing about Discord.

Every method that can fail for a reason the player should hear about raises
GameError with a sentence that can be shown as it is.
"""
from __future__ import annotations

import random
import sqlite3
import time
from contextlib import contextmanager
from dataclasses import dataclass, field
from pathlib import Path

from . import boss as bosses
from . import feats, quests
from .cards import RARITIES, Card, CardSet, sounds_like

MINUTE, HOUR, DAY = 60, 3600, 86400

ODDS = {"mortal": 600, "blessed": 275, "heroic": 102, "divine": 20, "primordial": 3}
FINISH_ODDS = {"plain": 940, "gilded": 50, "starlit": 10}
OFFER_VALUE = {"mortal": 5, "blessed": 12, "heroic": 35, "divine": 160, "primordial": 600}
FINISH_VALUE = {"plain": 1, "gilded": 2, "starlit": 5}

DRAW_WAIT = 15 * MINUTE
CLAIM_WAIT = 5 * MINUTE  # between cards taken from other people's draws
FIRST_PICK = 12  # seconds in which only the drawer may choose
DRAW_OPEN = 2 * MINUTE
PACK_SIZE = 5
PACK_PRICE = 300
PANTHEON_PACK_PRICE = 450
FESTIVAL_WEIGHT = 4  # how much likelier a card of the week's mythology is than another of its rarity
PITY = 10  # a Divine or better at least once in this many packs
WISH_SLOTS = 5
WISH_CHANCE = 0.06  # chance that a card in your own draw is swapped for a wish of the same rarity
TEAM_HELP = "A team may weigh 7: Mortal 1, Blessed 2, Heroic 3, Divine 4, Primordial 5."
STAR_COST = (1, 2, 3)  # extra copies needed for each star
SET_REWARD = 1000
START_OBOLS = 100
EVER = -1  # the "day" under which lifetime counts are kept
WANDER_GAP = (1.5 * HOUR, 4 * HOUR)  # from one wandering card being caught to the next
MARKET_SLOTS = 10
MARKET_FEE = 0.05  # taken from the seller
MARKET_TOP = 100_000

SCHEMA = """
CREATE TABLE IF NOT EXISTS users(
  id INTEGER PRIMARY KEY, obols INTEGER NOT NULL, packs INTEGER NOT NULL DEFAULT 0,
  next_draw REAL NOT NULL DEFAULT 0, next_claim REAL NOT NULL DEFAULT 0,
  daily_day INTEGER NOT NULL DEFAULT 0, streak INTEGER NOT NULL DEFAULT 0,
  pity INTEGER NOT NULL DEFAULT 0, trial INTEGER NOT NULL DEFAULT 0,
  trial_day INTEGER NOT NULL DEFAULT 0, trial_used INTEGER NOT NULL DEFAULT 0,
  wins INTEGER NOT NULL DEFAULT 0, losses INTEGER NOT NULL DEFAULT 0, joined REAL NOT NULL);
CREATE TABLE IF NOT EXISTS copies(
  id INTEGER PRIMARY KEY AUTOINCREMENT, card TEXT NOT NULL, serial INTEGER NOT NULL,
  finish TEXT NOT NULL, stars INTEGER NOT NULL DEFAULT 0, owner INTEGER NOT NULL,
  locked INTEGER NOT NULL DEFAULT 0, got_at REAL NOT NULL, UNIQUE(card, serial));
CREATE INDEX IF NOT EXISTS copies_owner ON copies(owner, card);
CREATE TABLE IF NOT EXISTS serials(card TEXT PRIMARY KEY, last INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS seen(user INTEGER, card TEXT, PRIMARY KEY(user, card));
CREATE TABLE IF NOT EXISTS wishes(user INTEGER, card TEXT, PRIMARY KEY(user, card));
CREATE TABLE IF NOT EXISTS sets_done(user INTEGER, pantheon TEXT, at REAL, PRIMARY KEY(user, pantheon));
CREATE TABLE IF NOT EXISTS places(user INTEGER, server INTEGER, PRIMARY KEY(user, server));
CREATE TABLE IF NOT EXISTS counts(user INTEGER, day INTEGER, key TEXT, n INTEGER NOT NULL, PRIMARY KEY(user, day, key));
CREATE TABLE IF NOT EXISTS quests_done(user INTEGER, day INTEGER, slot INTEGER, PRIMARY KEY(user, day, slot));
CREATE TABLE IF NOT EXISTS market(copy INTEGER PRIMARY KEY, seller INTEGER, server INTEGER, price INTEGER NOT NULL, at REAL NOT NULL);
CREATE TABLE IF NOT EXISTS feats(user INTEGER, feat TEXT, at REAL, PRIMARY KEY(user, feat));
CREATE TABLE IF NOT EXISTS wander(server INTEGER PRIMARY KEY, channel INTEGER, card TEXT, finish TEXT, next REAL NOT NULL, message INTEGER);
CREATE TABLE IF NOT EXISTS boss(server INTEGER PRIMARY KEY, boss TEXT, hp INTEGER, max_hp INTEGER, players INTEGER, fell_at REAL);
CREATE TABLE IF NOT EXISTS strikes(server INTEGER, user INTEGER, damage INTEGER NOT NULL, next REAL NOT NULL, PRIMARY KEY(server, user));
CREATE TABLE IF NOT EXISTS team(user INTEGER, slot INTEGER, copy INTEGER, PRIMARY KEY(user, slot));
"""


class GameError(Exception):
    """Something the player did that cannot be done, worded for the player."""


class Wait(GameError):
    def __init__(self, what: str, until: float):
        self.until = until
        super().__init__(f"{what} <t:{int(until) + 1}:R>.")


@dataclass(frozen=True)
class Copy:
    id: int
    card: Card
    serial: int
    finish: str
    stars: int
    owner: int
    locked: bool
    got_at: float

    @property
    def label(self) -> str:
        extra = "" if self.finish == "plain" else f" {self.finish}"
        return f"{self.card.name} #{self.serial}{extra}{' ' + '★' * self.stars if self.stars else ''}"

    def stat(self, name: str) -> int:
        """A star adds 1 to the best stat, then the second best, then the last."""
        from .cards import STATS
        order = sorted(STATS, key=lambda s: -self.card.stat(s))
        return self.card.stat(name) + (1 if order.index(name) < self.stars else 0)

    @property
    def offer_value(self) -> int:
        return OFFER_VALUE[self.card.rarity] * FINISH_VALUE[self.finish]


@dataclass
class Pull:
    card: Card
    finish: str
    wished: bool = False
    taken_by: int | None = None


@dataclass
class Draw:
    owner: int
    pulls: list[Pull]
    made_at: float
    takers: set[int] = field(default_factory=set)


@dataclass
class Daily:
    obols: int
    streak: int


class Game:
    def __init__(self, path: str | Path = ":memory:", cards: CardSet | None = None, rng=None, clock=time.time):
        self.cards = cards or CardSet()
        self.rng = rng or random.SystemRandom()
        self.clock = clock
        self.db = sqlite3.connect(path, isolation_level=None)
        self.db.row_factory = sqlite3.Row
        self.db.execute("PRAGMA journal_mode=WAL")
        self.db.executescript(SCHEMA)
        self._add_columns()
        self.bosses = bosses.load()
        self.news: dict[int, list[str]] = {}  # finished quests a player has not been told about yet

    # Added after the first release, so that older saves keep working.
    NEW_COLUMNS = {"users": {"remind": "INTEGER NOT NULL DEFAULT 0", "reminded": "INTEGER NOT NULL DEFAULT 1",
                             "title": "TEXT NOT NULL DEFAULT ''"},
                   "places": {"last": "REAL NOT NULL DEFAULT 0"}}

    def _add_columns(self):
        for table, columns in self.NEW_COLUMNS.items():
            there = {r["name"] for r in self.db.execute(f"PRAGMA table_info({table})")}
            for name, kind in columns.items():
                if name not in there:
                    self.db.execute(f"ALTER TABLE {table} ADD COLUMN {name} {kind}")

    @contextmanager
    def write(self):
        """All of it happens or none of it does."""
        self.db.execute("BEGIN IMMEDIATE")
        try:
            yield self.db
        except BaseException:
            self.db.execute("ROLLBACK")
            raise
        self.db.execute("COMMIT")

    # --- people -----------------------------------------------------------
    def user(self, uid: int) -> sqlite3.Row:
        row = self.db.execute("SELECT * FROM users WHERE id=?", (uid,)).fetchone()
        if row is None:
            self.db.execute("INSERT INTO users(id, obols, packs, joined) VALUES(?,?,1,?)", (uid, START_OBOLS, self.clock()))
            row = self.db.execute("SELECT * FROM users WHERE id=?", (uid,)).fetchone()
        return row

    def visit(self, uid: int, server: int):
        """Remember that someone plays in a server, for its leaderboard and wish pings."""
        self.db.execute("INSERT INTO places(user, server, last) VALUES(?,?,?) ON CONFLICT DO UPDATE SET last=excluded.last",
                        (uid, server, self.clock()))

    def players(self, server: int) -> set[int]:
        return {r[0] for r in self.db.execute("SELECT user FROM places WHERE server=?", (server,))}

    # --- quests -----------------------------------------------------------
    @property
    def today(self) -> int:
        return int(self.clock() // DAY)

    def _did(self, uid: int, key: str, n: int = 1):
        """Count something towards today's quests and pay for any it finishes."""
        day = self.today
        for when in (day, EVER):
            self.db.execute("INSERT INTO counts VALUES(?,?,?,?) ON CONFLICT DO UPDATE SET n=n+excluded.n", (uid, when, key, n))
        for slot, (quest, have, done) in enumerate(self.quests(uid)):
            if quest.key != key or done or have < quest.goal:
                continue
            self.db.execute("INSERT INTO quests_done VALUES(?,?,?)", (uid, day, slot))
            self._earn(uid, quests.QUEST_REWARD)
            self._did(uid, "quest")
            self._tell(uid, f"Quest done: {quest.text.lower()}. You earn {quests.QUEST_REWARD} obols.")
            if all(q[2] for q in self.quests(uid)):
                self._earn(uid, quests.ALL_DONE_REWARD)
                self._tell(uid, f"That was the last of today's quests. {quests.ALL_DONE_REWARD} obols more!")

    def ever(self, uid: int, key: str) -> int:
        row = self.db.execute("SELECT n FROM counts WHERE user=? AND day=? AND key=?", (uid, EVER, key)).fetchone()
        return row[0] if row else 0

    # --- achievements -----------------------------------------------------
    def feats(self, uid: int) -> list[tuple[feats.Feat, int, bool]]:
        done = {r[0] for r in self.db.execute("SELECT feat FROM feats WHERE user=?", (uid,))}
        return [(f, f.goal if f.id in done else min(f.goal, f.have(self, uid)), f.id in done) for f in feats.FEATS]

    def reward_feats(self, uid: int) -> list[feats.Feat]:
        """Pay out for every newly reached achievement."""
        new = [f for f, have, done in self.feats(uid) if not done and have >= f.goal]
        if new:
            with self.write():
                for f in new:
                    self.db.execute("INSERT INTO feats VALUES(?,?,?)", (uid, f.id, self.clock()))
                    self._earn(uid, f.reward)
        return new

    def set_title(self, uid: int, feat_id: str | None) -> str:
        if feat_id and feat_id not in {f.id for f, _, done in self.feats(uid) if done}:
            raise GameError("You have not earned that title yet. See /feats.")
        self.user(uid)
        title = feats.BY_ID[feat_id].title if feat_id else ""
        self.db.execute("UPDATE users SET title=? WHERE id=?", (title, uid))
        return title

    def _tell(self, uid: int, text: str):
        self.news.setdefault(uid, []).append(text)

    def quests(self, uid: int) -> list[tuple[quests.Quest, int, bool]]:
        """Today's quests with how far along each is."""
        day = self.today
        counts = dict(self.db.execute("SELECT key, n FROM counts WHERE user=? AND day=?", (uid, day)).fetchall())
        done = {r[0] for r in self.db.execute("SELECT slot FROM quests_done WHERE user=? AND day=?", (uid, day))}
        return [(q, min(counts.get(q.key, 0), q.goal), i in done) for i, q in enumerate(quests.todays(uid, day))]

    # --- reminders --------------------------------------------------------
    def toggle_remind(self, uid: int) -> bool:
        now_on = not self.user(uid)["remind"]
        waiting = self.user(uid)["next_draw"] > self.clock()
        self.db.execute("UPDATE users SET remind=?, reminded=? WHERE id=?", (now_on, not waiting, uid))
        return now_on

    def due_reminders(self) -> list[int]:
        """Players whose draw has just come back. Each is returned once per draw."""
        rows = self.db.execute("SELECT id FROM users WHERE remind=1 AND reminded=0 AND next_draw<=?", (self.clock(),)).fetchall()
        self.db.executemany("UPDATE users SET reminded=1 WHERE id=?", [(r[0],) for r in rows])
        return [r[0] for r in rows]

    def _pay(self, uid: int, amount: int):
        have = self.user(uid)["obols"]
        if have < amount:
            raise GameError(f"That costs {amount} obols and you have {have}.")
        self.db.execute("UPDATE users SET obols=obols-? WHERE id=?", (amount, uid))

    def _earn(self, uid: int, amount: int):
        self.user(uid)
        self.db.execute("UPDATE users SET obols=obols+? WHERE id=?", (amount, uid))

    # --- making cards -----------------------------------------------------
    def _pick(self, table: dict[str, int]) -> str:
        return self.rng.choices(list(table), weights=list(table.values()))[0]

    def roll(self, at_least: str = "mortal", pantheon: str | None = None) -> Pull:
        floor = RARITIES.index(at_least)
        pool = [c for c in self.cards.all if c.tier >= floor and (pantheon is None or c.pantheon == pantheon)]
        there = {c.rarity for c in pool}
        rarity = self._pick({r: w for r, w in ODDS.items() if r in there})
        same = [c for c in pool if c.rarity == rarity]
        guest = self.festival()[0]
        weights = [FESTIVAL_WEIGHT if c.pantheon == guest else 1 for c in same]
        return Pull(self.rng.choices(same, weights)[0], self._pick(FINISH_ODDS))

    def festival(self) -> tuple[str, float]:
        """The mythology celebrated this week, and when the week ends (Monday, 00:00 UTC)."""
        week = int((self.clock() + 3 * DAY) // (7 * DAY))  # the clock started on a Thursday
        names = self.cards.pantheons
        # Every mythology has its turn before any comes back, in a new order each time round.
        turn, place = divmod(week, len(names))
        order = random.Random(turn).sample(names, len(names))
        return order[place], (week + 1) * 7 * DAY - 3 * DAY

    def _mint(self, uid: int, pull: Pull) -> Copy:
        self.user(uid)
        self.db.execute("INSERT INTO serials VALUES(?,1) ON CONFLICT(card) DO UPDATE SET last=last+1", (pull.card.id,))
        serial = self.db.execute("SELECT last FROM serials WHERE card=?", (pull.card.id,)).fetchone()[0]
        cur = self.db.execute("INSERT INTO copies(card, serial, finish, owner, got_at) VALUES(?,?,?,?,?)",
                              (pull.card.id, serial, pull.finish, uid, self.clock()))
        if self._saw(uid, pull.card.id):
            self._did(uid, "found")
        if pull.card.tier >= 2:
            self._did(uid, "rare")
        return self.copy(cur.lastrowid)

    def _saw(self, uid: int, card_id: str) -> bool:
        return self.db.execute("INSERT OR IGNORE INTO seen VALUES(?,?)", (uid, card_id)).rowcount > 0

    # --- draws ------------------------------------------------------------
    def draw(self, uid: int) -> Draw:
        now = self.clock()
        user = self.user(uid)
        if user["next_draw"] > now:
            raise Wait("You can draw again", user["next_draw"])
        pulls = [self.roll() for _ in range(3)]
        wishes = self.wishes(uid)
        for pull in pulls:
            same = [c for c in wishes if c.rarity == pull.card.rarity]
            if same and self.rng.random() < WISH_CHANCE:
                pull.card = self.rng.choice(same)
            pull.wished = pull.card in wishes
        with self.write():
            self.db.execute("UPDATE users SET next_draw=?, reminded=0 WHERE id=?", (now + DRAW_WAIT, uid))
            self._did(uid, "draw")
        return Draw(uid, pulls, now)

    def claim(self, draw: Draw, index: int, uid: int) -> Copy:
        now = self.clock()
        pull = draw.pulls[index]
        if now > draw.made_at + DRAW_OPEN:
            raise GameError("Too late, these cards have gone back to the deck.")
        if pull.taken_by is not None:
            raise GameError(f"{pull.card.name} has already been taken.")
        if uid in draw.takers:
            raise GameError("You already took a card from this draw.")
        if uid != draw.owner:
            if now < draw.made_at + FIRST_PICK:
                raise Wait("The person who drew picks first. You can choose", draw.made_at + FIRST_PICK)
            user = self.user(uid)
            if user["next_claim"] > now:
                raise Wait("You can take a card from someone else's draw again", user["next_claim"])
        with self.write():
            copy = self._mint(uid, pull)
            if uid != draw.owner:
                self.db.execute("UPDATE users SET next_claim=? WHERE id=?", (now + CLAIM_WAIT, uid))
        pull.taken_by = uid
        draw.takers.add(uid)
        return copy

    # --- daily and packs --------------------------------------------------
    def daily(self, uid: int) -> Daily:
        today = self.today
        with self.write():
            user = self.user(uid)
            if user["daily_day"] == today:
                raise Wait("You have had today's gift. The next one comes", (today + 1) * DAY)
            streak = user["streak"] + 1 if user["daily_day"] == today - 1 else 1
            obols = 60 + 10 * min(streak, 7)
            self.db.execute("UPDATE users SET daily_day=?, streak=?, obols=obols+?, packs=packs+1 WHERE id=?",
                            (today, streak, obols, uid))
        return Daily(obols, streak)

    def pantheon_price(self, pantheon: str) -> int:
        return PACK_PRICE if pantheon == self.festival()[0] else PANTHEON_PACK_PRICE

    def open_pack(self, uid: int, pantheon: str | None = None) -> list[Copy]:
        if pantheon is not None and pantheon not in self.cards.pantheons:
            raise GameError("I don't know that mythology.")
        with self.write():
            user = self.user(uid)
            if pantheon:
                self._pay(uid, self.pantheon_price(pantheon))
            elif user["packs"]:
                self.db.execute("UPDATE users SET packs=packs-1 WHERE id=?", (uid,))
            else:
                self._pay(uid, PACK_PRICE)
            last = "divine" if user["pity"] + 1 >= PITY else "blessed"
            pulls = [self.roll(pantheon=pantheon) for _ in range(PACK_SIZE - 1)]
            if last == "divine" and any(p.card.tier >= 3 for p in pulls):
                last = "blessed"
            pulls.append(self.roll(last, pantheon))
            pity = 0 if any(p.card.tier >= 3 for p in pulls) else user["pity"] + 1
            self.db.execute("UPDATE users SET pity=? WHERE id=?", (pity, uid))
            self._did(uid, "pack")
            return [self._mint(uid, p) for p in pulls]

    # --- the collection ---------------------------------------------------
    def _copy(self, row: sqlite3.Row) -> Copy:
        return Copy(row["id"], self.cards[row["card"]], row["serial"], row["finish"], row["stars"],
                    row["owner"], bool(row["locked"]), row["got_at"])

    def copy(self, copy_id: int) -> Copy:
        row = self.db.execute("SELECT * FROM copies WHERE id=?", (copy_id,)).fetchone()
        if row is None:
            raise GameError("That card is no longer in anyone's collection.")
        return self._copy(row)

    def own(self, uid: int, copy_id: int) -> Copy:
        copy = self.copy(copy_id)
        if copy.owner != uid:
            raise GameError(f"{copy.label} is not yours.")
        return copy

    def collection(self, uid: int, pantheon: str | None = None, rarity: str | None = None, sort: str = "rarity") -> list[Copy]:
        rows = self.db.execute("SELECT * FROM copies WHERE owner=?", (uid,)).fetchall()
        # A card taken out of the data files stays in the save but is not shown.
        copies = [self._copy(r) for r in rows if r["card"] in self.cards.by_id]
        copies = [c for c in copies if pantheon in (None, c.card.pantheon) and rarity in (None, c.card.rarity)]
        keys = {
            "rarity": lambda c: (-c.card.tier, c.card.name, c.serial),
            "newest": lambda c: (-c.got_at, -c.id),
            "name": lambda c: (c.card.name, c.serial),
            "serial": lambda c: (c.serial, -c.card.tier, c.card.name),
        }
        return sorted(copies, key=keys[sort])

    def lock(self, uid: int, copy_id: int) -> Copy:
        copy = self.own(uid, copy_id)
        self.db.execute("UPDATE copies SET locked=1-locked WHERE id=?", (copy_id,))
        return self.copy(copy.id)

    def _spare(self, copy: Copy, verb: str):
        if copy.locked:
            raise GameError(f"{copy.label} is locked. Unlock it with /lock before you {verb} it.")
        if self.db.execute("SELECT 1 FROM team WHERE copy=?", (copy.id,)).fetchone():
            raise GameError(f"{copy.label} is on your team. Change your /team before you {verb} it.")
        if self.db.execute("SELECT 1 FROM market WHERE copy=?", (copy.id,)).fetchone():
            raise GameError(f"{copy.label} is on the market. Take it back with /unsell before you {verb} it.")

    def busy(self, uid: int) -> set[int]:
        """Copies that are on the team or on the market."""
        return {r[0] for r in self.db.execute("SELECT copy FROM team WHERE user=? UNION SELECT copy FROM market WHERE seller=?", (uid, uid))}

    # --- the market -------------------------------------------------------
    def sell(self, uid: int, copy_id: int, price: int, server: int):
        copy = self.own(uid, copy_id)
        self._spare(copy, "sell")
        if not copy.offer_value <= price <= MARKET_TOP:
            raise GameError(f"Ask for at least {copy.offer_value} obols, which is what /offer pays for it, and at most {MARKET_TOP}.")
        if self.db.execute("SELECT COUNT(*) FROM market WHERE seller=?", (uid,)).fetchone()[0] >= MARKET_SLOTS:
            raise GameError(f"You can have {MARKET_SLOTS} cards on the market at a time. Take one back with /unsell.")
        self.db.execute("INSERT INTO market VALUES(?,?,?,?,?)", (copy_id, uid, server, price, self.clock()))
        return copy

    def unsell(self, uid: int, copy_id: int) -> Copy:
        copy = self.own(uid, copy_id)
        if not self.db.execute("DELETE FROM market WHERE copy=? AND seller=?", (copy_id, uid)).rowcount:
            raise GameError(f"{copy.label} is not on the market.")
        return copy

    def market(self, server: int, pantheon: str | None = None, rarity: str | None = None, seller: int | None = None) -> list[tuple[Copy, int]]:
        rows = self.db.execute("SELECT c.*, m.price FROM market m JOIN copies c ON c.id=m.copy WHERE m.server=? ORDER BY m.price", (server,))
        out = [(self._copy(r), r["price"]) for r in rows if r["card"] in self.cards.by_id]
        return [(c, p) for c, p in out if pantheon in (None, c.card.pantheon) and rarity in (None, c.card.rarity) and seller in (None, c.owner)]

    def buy(self, uid: int, copy_id: int, price: int) -> tuple[Copy, int]:
        """Buy at the price the buyer saw. Returns the copy and what the seller got."""
        with self.write():
            row = self.db.execute("SELECT * FROM market WHERE copy=?", (copy_id,)).fetchone()
            if row is None or row["price"] != price:
                raise GameError("That card is no longer for sale at that price.")
            if row["seller"] == uid:
                raise GameError("That is your own card. Take it back with /unsell.")
            self._pay(uid, price)
            got = price - max(1, round(price * MARKET_FEE))
            self._earn(row["seller"], got)
            self.db.execute("DELETE FROM market WHERE copy=?", (copy_id,))
            self.db.execute("UPDATE copies SET owner=?, got_at=? WHERE id=?", (uid, self.clock(), copy_id))
            self._saw(uid, self.copy(copy_id).card.id)
            self._did(row["seller"], "sale")
            self._tell(row["seller"], f"{self.copy(copy_id).label} was sold for {price} obols. You receive {got}.")
        return self.copy(copy_id), got
    def give(self, uid: int, to: int, copy_id: int) -> Copy:
        if uid == to:
            raise GameError("You already own it.")
        return self.trade(uid, [copy_id], to, [])[1][0]

    def trade(self, a: int, from_a: list[int], b: int, from_b: list[int]) -> tuple[list[Copy], list[Copy]]:
        """Swap cards. Returns what a and b received."""
        if a == b:
            raise GameError("You can't trade with yourself.")
        if not from_a and not from_b:
            raise GameError("There is nothing in this trade.")
        with self.write():
            for uid, ids, to in ((a, from_a, b), (b, from_b, a)):
                for cid in ids:
                    self._spare(self.own(uid, cid), "trade")
                self.user(to)
            for ids, to in ((from_a, b), (from_b, a)):
                for cid in ids:
                    self.db.execute("UPDATE copies SET owner=?, got_at=? WHERE id=?", (to, self.clock(), cid))
                    self._saw(to, self.copy(cid).card.id)
            if from_a and from_b:
                self._did(a, "trade")
                self._did(b, "trade")
        return [self.copy(c) for c in from_b], [self.copy(c) for c in from_a]

    def offer(self, uid: int, copy_ids: list[int]) -> int:
        """Burn cards for obols."""
        with self.write():
            copies = [self.own(uid, c) for c in dict.fromkeys(copy_ids)]
            for copy in copies:
                self._spare(copy, "offer")
                self.db.execute("DELETE FROM copies WHERE id=?", (copy.id,))
            total = sum(c.offer_value for c in copies)
            self._earn(uid, total)
            self._did(uid, "offer", len(copies))
        return total

    def spares(self, uid: int, up_to: str = "blessed") -> list[Copy]:
        """Plain, unstarred, unlocked extras, keeping the best copy of every card."""
        busy = self.busy(uid)
        groups: dict[str, list[Copy]] = {}
        for c in self.collection(uid):
            if c.card.tier <= RARITIES.index(up_to):
                groups.setdefault(c.card.id, []).append(c)
        out = []
        for group in groups.values():
            group.sort(key=lambda c: (-c.locked, -(c.id in busy), -c.stars, -FINISH_VALUE[c.finish], c.serial))
            out += [c for c in group[1:] if not (c.locked or c.stars or c.id in busy) and c.finish == "plain"]
        return out

    def swaps(self, giver: int, taker: int) -> list[Copy]:
        """Extra copies one player could give that the other has none of, wished-for ones first."""
        has = {c.card.id for c in self.collection(taker)}
        wished = {c.id for c in self.wishes(taker)}
        busy = self.busy(giver)
        groups: dict[str, list[Copy]] = {}
        for c in self.collection(giver):
            groups.setdefault(c.card.id, []).append(c)
        out = []
        for card_id, group in groups.items():
            free = [c for c in group if not c.locked and not c.stars and c.id not in busy]
            if card_id not in has and len(group) > 1 and free:
                out.append(max(free, key=lambda c: (-FINISH_VALUE[c.finish], c.serial)))
        return sorted(out, key=lambda c: (c.card.id not in wished, -c.card.tier, c.card.name))

    def ascend(self, uid: int, copy_id: int) -> Copy:
        """Feed extra copies to one copy to give it a star."""
        with self.write():
            copy = self.own(uid, copy_id)
            if copy.stars >= len(STAR_COST):
                raise GameError(f"{copy.label} already has every star.")
            need = STAR_COST[copy.stars]
            if self.db.execute("SELECT 1 FROM market WHERE copy=?", (copy_id,)).fetchone():
                raise GameError(f"{copy.label} is on the market. Take it back with /unsell first.")
            extras = self.spares_of(uid, copy)
            if len(extras) < need:
                raise GameError(f"The next star for {copy.card.name} takes {need} spare "
                                f"{'copy' if need == 1 else 'copies'} and you have {len(extras)}. "
                                "Copies that are locked, starred, foil, on your team or on the market are not used.")
            for extra in extras[:need]:
                self.db.execute("DELETE FROM copies WHERE id=?", (extra.id,))
            self.db.execute("UPDATE copies SET stars=stars+1 WHERE id=?", (copy_id,))
        return self.copy(copy_id)

    def spares_of(self, uid: int, keep: Copy) -> list[Copy]:
        busy = self.busy(uid)
        out = [c for c in self.collection(uid) if c.card == keep.card and c.id != keep.id
               and not c.locked and not c.stars and c.finish == "plain" and c.id not in busy]
        return sorted(out, key=lambda c: -c.serial)

    # --- wishes and sets --------------------------------------------------
    def wishes(self, uid: int) -> list[Card]:
        rows = self.db.execute("SELECT card FROM wishes WHERE user=? ORDER BY rowid", (uid,))
        return [self.cards[r[0]] for r in rows if r[0] in self.cards.by_id]

    def wish(self, uid: int, card: Card) -> bool:
        """Add or remove a wish. True if it is now on the list."""
        self.user(uid)
        if self.db.execute("DELETE FROM wishes WHERE user=? AND card=?", (uid, card.id)).rowcount:
            return False
        if len(self.wishes(uid)) >= WISH_SLOTS:
            raise GameError(f"You can wish for {WISH_SLOTS} cards at a time. Remove one first.")
        self.db.execute("INSERT INTO wishes VALUES(?,?)", (uid, card.id))
        return True

    def wishers(self, card: Card) -> list[int]:
        return [r[0] for r in self.db.execute("SELECT user FROM wishes WHERE card=?", (card.id,))]

    def progress(self, uid: int) -> dict[str, tuple[int, int, bool]]:
        """For each mythology: cards ever found, cards there are, reward taken."""
        seen = {r[0] for r in self.db.execute("SELECT card FROM seen WHERE user=?", (uid,))}
        done = {r[0] for r in self.db.execute("SELECT pantheon FROM sets_done WHERE user=?", (uid,))}
        return {p: (sum(c.id in seen for c in self.cards.pantheon(p)), len(self.cards.pantheon(p)), p in done)
                for p in self.cards.pantheons}

    def found(self, uid: int) -> set[str]:
        return {r[0] for r in self.db.execute("SELECT card FROM seen WHERE user=?", (uid,))}

    def reward_sets(self, uid: int) -> list[str]:
        """Pay out for every newly finished mythology."""
        new = [p for p, (have, total, done) in self.progress(uid).items() if have >= total and not done]
        with self.write():
            for p in new:
                self.db.execute("INSERT INTO sets_done VALUES(?,?,?)", (uid, p, self.clock()))
                self._earn(uid, SET_REWARD)
        return new

    # --- teams and trials -------------------------------------------------
    def team(self, uid: int) -> list[Copy]:
        rows = self.db.execute("SELECT c.* FROM team t JOIN copies c ON c.id=t.copy WHERE t.user=? AND c.owner=? ORDER BY slot", (uid, uid))
        return [self._copy(r) for r in rows if r["card"] in self.cards.by_id]

    def set_team(self, uid: int, copy_ids: list[int]) -> list[Copy]:
        from .contest import check_team
        copies = [self.own(uid, c) for c in copy_ids]
        check_team(copies)
        for copy in copies:
            if self.db.execute("SELECT 1 FROM market WHERE copy=?", (copy.id,)).fetchone():
                raise GameError(f"{copy.label} is on the market. Take it back with /unsell first.")
        with self.write():
            self.db.execute("DELETE FROM team WHERE user=?", (uid,))
            for slot, copy in enumerate(copies):
                self.db.execute("INSERT INTO team VALUES(?,?,?)", (uid, slot, copy.id))
        return copies

    TRIALS_A_DAY = 3

    def begin_trial(self, uid: int) -> int:
        """Use one of today's climbs. Returns the step being climbed, from 1."""
        today = self.today
        user = self.user(uid)
        used = user["trial_used"] if user["trial_day"] == today else 0
        if used >= self.TRIALS_A_DAY:
            raise Wait(f"You have used today's {self.TRIALS_A_DAY} climbs. More come", (today + 1) * DAY)
        self.db.execute("UPDATE users SET trial_day=?, trial_used=? WHERE id=?", (today, used + 1, uid))
        return user["trial"] + 1

    def end_trial(self, uid: int, step: int, won: bool) -> int:
        """Pay for a trial. Returns the obols earned."""
        if not won:
            with self.write():
                self._earn(uid, 5)
                self._did(uid, "fight")
            return 5
        reward = 20 + 4 * min(step, 20) + (100 if step % 10 == 0 else 0)
        with self.write():
            self.db.execute("UPDATE users SET trial=MAX(trial, ?) WHERE id=?", (step, uid))
            self._earn(uid, reward)
            self._did(uid, "fight")
            self._did(uid, "trial")
        return reward

    def end_duel(self, winner: int, loser: int):
        with self.write():
            for uid, column in ((winner, "wins"), (loser, "losses")):
                self.user(uid)
                self.db.execute(f"UPDATE users SET {column}={column}+1 WHERE id=?", (uid,))
                self._did(uid, "fight")

    # --- wandering cards --------------------------------------------------
    def set_wander(self, server: int, channel: int | None):
        """Choose where wandering cards appear, or None to stop them."""
        self.db.execute("DELETE FROM wander WHERE server=?", (server,))
        if channel:
            self.db.execute("INSERT INTO wander(server, channel, next) VALUES(?,?,?)", (server, channel, self.clock()))

    def wanderers_due(self) -> list[tuple[int, int, Pull]]:
        """(server, channel, card) for every server where a new one should appear."""
        out = []
        for row in self.db.execute("SELECT * FROM wander WHERE card IS NULL AND next<=?", (self.clock(),)).fetchall():
            pull = self.roll()
            self.db.execute("UPDATE wander SET card=?, finish=?, message=NULL WHERE server=?", (pull.card.id, pull.finish, row["server"]))
            out.append((row["server"], row["channel"], pull))
        return out

    def wander_posted(self, server: int, message: int | None):
        """Remember the message, or try again later if it could not be posted."""
        if message:
            self.db.execute("UPDATE wander SET message=? WHERE server=?", (message, server))
        else:
            self.db.execute("UPDATE wander SET card=NULL, next=? WHERE server=?", (self.clock() + HOUR, server))

    def guess(self, uid: int, server: int, message: int, text: str) -> Copy | None:
        """The card, if the guess is right."""
        row = self.db.execute("SELECT * FROM wander WHERE server=? AND message=?", (server, message)).fetchone()
        if row is None or row["card"] not in self.cards.by_id:
            raise GameError("This one has already moved on.")
        card = self.cards[row["card"]]
        if not sounds_like(text, card):
            return None
        with self.write():
            self.db.execute("UPDATE wander SET card=NULL, message=NULL, next=? WHERE server=?",
                            (self.clock() + self.rng.uniform(*WANDER_GAP), server))
            self._did(uid, "guess")
            return self._mint(uid, Pull(card, row["finish"]))

    # --- the server's boss ------------------------------------------------
    def boss(self, server: int) -> sqlite3.Row:
        """The boss standing in a server, or the fallen one while the next is on its way."""
        row = self.db.execute("SELECT * FROM boss WHERE server=?", (server,)).fetchone()
        if row and (row["fell_at"] is None or self.clock() < row["fell_at"] + bosses.REST):
            return row
        last = row["boss"] if row else None
        name = self.rng.choice([b for b in self.bosses if b != last])
        week_ago = self.clock() - 7 * DAY
        players = max(1, self.db.execute("SELECT COUNT(*) FROM places WHERE server=? AND last>?", (server, week_ago)).fetchone()[0])
        hp = bosses.HP_PER_PLAYER * players
        with self.write():
            self.db.execute("DELETE FROM strikes WHERE server=?", (server,))
            self.db.execute("INSERT OR REPLACE INTO boss VALUES(?,?,?,?,?,NULL)", (server, name, hp, hp, players))
        return self.db.execute("SELECT * FROM boss WHERE server=?", (server,)).fetchone()

    def strikers(self, server: int) -> list[tuple[int, int]]:
        rows = self.db.execute("SELECT user, damage FROM strikes WHERE server=? ORDER BY damage DESC", (server,))
        return [(r[0], r[1]) for r in rows]

    def strike(self, uid: int, server: int) -> bosses.Strike:
        now = self.clock()
        state = self.boss(server)
        boss = self.bosses[state["boss"]]
        if state["fell_at"] is not None:
            raise Wait(f"{boss.name} has fallen. Something else will come", state["fell_at"] + bosses.REST)
        team = self.team(uid)
        if len(team) < 3:
            raise GameError("Choose three cards with /team first.")
        mine = self.db.execute("SELECT * FROM strikes WHERE server=? AND user=?", (server, uid)).fetchone()
        if mine and mine["next"] > now:
            raise Wait("Your team is resting. You can strike again", mine["next"])
        hit, lucky, enemies = bosses.damage(team, boss, self.rng)
        hit = min(hit, state["hp"])
        hp = state["hp"] - hit
        rewards: dict[int, int] = {}
        with self.write():
            self.db.execute("INSERT INTO strikes VALUES(?,?,?,?) ON CONFLICT DO UPDATE SET damage=damage+excluded.damage, next=excluded.next",
                            (server, uid, hit, now + bosses.STRIKE_WAIT))
            self.db.execute("UPDATE boss SET hp=?, fell_at=? WHERE server=?", (hp, None if hp else now, server))
            self._did(uid, "strike")
            self._did(uid, "fight")
            if not hp:
                for who, dealt in self.strikers(server):
                    rewards[who] = bosses.FLAT + round(bosses.SHARE_POT * state["players"] * dealt / state["max_hp"])
                    self._earn(who, rewards[who])
                    self.db.execute("UPDATE users SET packs=packs+1 WHERE id=?", (who,))
                    self._did(who, "felled")
        return bosses.Strike(hit, lucky, enemies, hp, not hp, rewards)

    # --- leaderboards -----------------------------------------------------
    BOARDS = {
        "cards found": "SELECT user, COUNT(*) n FROM seen GROUP BY user",
        "collection size": "SELECT owner, COUNT(*) n FROM copies GROUP BY owner",
        "duel wins": "SELECT id, wins n FROM users WHERE wins>0",
        "trial steps": "SELECT id, trial n FROM users WHERE trial>0",
        "obols": "SELECT id, obols n FROM users",
    }

    def top(self, board: str, among: set[int] | None = None, limit: int = 10) -> list[tuple[int, int]]:
        rows = self.db.execute(self.BOARDS[board] + " ORDER BY n DESC, 1").fetchall()
        return [(r[0], r[1]) for r in rows if among is None or r[0] in among][:limit]

    def copies_of(self, card: Card) -> int:
        row = self.db.execute("SELECT last FROM serials WHERE card=?", (card.id,)).fetchone()
        return row[0] if row else 0

    def backup(self, path: str | Path):
        out = sqlite3.connect(path)
        with out:
            self.db.backup(out)
        out.close()
