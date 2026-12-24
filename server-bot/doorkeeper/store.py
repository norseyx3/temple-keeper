"""What the bot remembers, in one SQLite file."""
from __future__ import annotations

import sqlite3
import time
from dataclasses import dataclass

DEFAULTS = {"min_account_days": 7, "auto_remove": 1, "lockdown": 0, "setup_at": 0, "welcome": ""}


@dataclass
class Game:
    id: int
    name: str
    blurb: str
    open: bool
    role: int
    category: int


class Store:
    def __init__(self, path=":memory:"):
        self.db = sqlite3.connect(path, isolation_level=None)
        self.db.executescript("""
            CREATE TABLE IF NOT EXISTS things (guild INT, key TEXT, id INT, PRIMARY KEY (guild, key));
            CREATE TABLE IF NOT EXISTS settings (guild INT, key TEXT, value, PRIMARY KEY (guild, key));
            CREATE TABLE IF NOT EXISTS games (id INTEGER PRIMARY KEY, guild INT, name TEXT, blurb TEXT,
                                              open INT DEFAULT 1, role INT DEFAULT 0, category INT DEFAULT 0);
            CREATE TABLE IF NOT EXISTS people (guild INT, user INT, state TEXT, reason TEXT, picks TEXT DEFAULT '',
                                               card INT DEFAULT 0, PRIMARY KEY (guild, user));
            CREATE TABLE IF NOT EXISTS log (guild INT, at INT, user INT, what TEXT, why TEXT);
        """)

    # Roles and channels the bot made, by a fixed key such as "review"
    def thing(self, guild: int, key: str) -> int:
        row = self.db.execute("SELECT id FROM things WHERE guild=? AND key=?", (guild, key)).fetchone()
        return row[0] if row else 0

    def set_thing(self, guild: int, key: str, id: int):
        self.db.execute("REPLACE INTO things VALUES (?,?,?)", (guild, key, id))

    def get(self, guild: int, key: str):
        row = self.db.execute("SELECT value FROM settings WHERE guild=? AND key=?", (guild, key)).fetchone()
        return row[0] if row else DEFAULTS[key]

    def set(self, guild: int, key: str, value):
        self.db.execute("REPLACE INTO settings VALUES (?,?,?)", (guild, key, value))

    def games(self, guild: int, only_open=True) -> list[Game]:
        rows = self.db.execute("SELECT id, name, blurb, open, role, category FROM games WHERE guild=? ORDER BY id", (guild,))
        return [g for g in (Game(r[0], r[1], r[2], bool(r[3]), r[4], r[5]) for r in rows) if g.open or not only_open]

    def find_game(self, guild: int, name: str) -> Game | None:
        return next((g for g in self.games(guild, False) if g.name.casefold() == name.strip().casefold()), None)

    def add_game(self, guild: int, name: str, blurb: str) -> Game:
        self.db.execute("INSERT INTO games (guild, name, blurb) VALUES (?,?,?)", (guild, name, blurb))
        return self.find_game(guild, name)

    def save_game(self, g: Game):
        self.db.execute("UPDATE games SET name=?, blurb=?, open=?, role=?, category=? WHERE id=?",
                        (g.name, g.blurb, int(g.open), g.role, g.category, g.id))

    # People: state is "held", "cleared" (a moderator said yes) or "removed"
    def person(self, guild: int, user: int) -> dict:
        row = self.db.execute("SELECT state, reason, picks, card FROM people WHERE guild=? AND user=?", (guild, user)).fetchone()
        return dict(zip(("state", "reason", "picks", "card"), row or ("", "", "", 0)))

    def set_person(self, guild: int, user: int, **changes):
        p = self.person(guild, user) | changes
        self.db.execute("REPLACE INTO people VALUES (?,?,?,?,?,?)", (guild, user, p["state"], p["reason"], p["picks"], p["card"]))

    def note(self, guild: int, user: int, what: str, why: str):
        self.db.execute("INSERT INTO log VALUES (?,?,?,?,?)", (guild, int(time.time()), user, what, why))

    def notes(self, guild: int, user: int) -> list[tuple]:
        return self.db.execute("SELECT at, what, why FROM log WHERE guild=? AND user=? ORDER BY at DESC LIMIT 5", (guild, user)).fetchall()
