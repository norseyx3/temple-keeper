"""Loads the card list from data/cards/*.csv.

One file per mythology, so a new one can be added by dropping in a new file.
"""
from __future__ import annotations

import csv
import unicodedata
from dataclasses import dataclass
from difflib import SequenceMatcher
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MINE = ROOT / "my-files"  # the token, the save and the owner's own art: everything to keep when updating
RARITIES = ("mortal", "blessed", "heroic", "divine", "primordial")
FINISHES = ("plain", "gilded", "starlit")
STATS = ("might", "guile", "grace")
PANTHEONS = {
    "greek": "Greek", "norse": "Norse", "egyptian": "Egyptian", "celtic": "Celtic",
    "mesopotamian": "Mesopotamian", "japanese": "Japanese", "slavic": "Slavic", "aztec": "Aztec",
    "chinese": "Chinese", "finnish": "Finnish", "persian": "Persian", "welsh": "Welsh",
    "korean": "Korean", "filipino": "Filipino", "basque": "Basque", "arthurian": "Arthurian",
}


@dataclass(frozen=True)
class Card:
    id: str
    name: str
    title: str
    pantheon: str
    rarity: str
    might: int
    guile: int
    grace: int
    lore: str

    @property
    def tier(self) -> int:
        return RARITIES.index(self.rarity)

    def stat(self, name: str) -> int:
        return getattr(self, name)

    @property
    def pantheon_name(self) -> str:
        return PANTHEONS.get(self.pantheon, self.pantheon.title())


def fold(text: str) -> str:
    """Lower-case with accents removed, so 'puca' finds 'Púca'."""
    text = unicodedata.normalize("NFKD", text.casefold())
    return "".join(c for c in text if not unicodedata.combining(c))


def name_words(card: Card) -> list[str]:
    """The words of a name that say who it is: 'scribe' in 'Temple Scribe'."""
    plain = {"great", "lady", "temple", "wandering", "white", "witch", "woman", "with", "door", "fairy", "knight", "black", "green", "princess", "beast", "mother", "pass"}
    return [w for w in fold(card.name).split() if len(w) > 3 and w not in plain and not w.endswith("'s")]


def blank_name(card: Card) -> str:
    """The lore with the card's own name taken out, for riddles."""
    words = {w.rstrip("s") for w in name_words(card)}
    return " ".join("_____" if any(w in fold(word) for w in words) else word for word in card.lore.split())


def sounds_like(guess: str, card: Card) -> bool:
    """Whether a guess names a card, forgiving small spelling slips and a missing 'the'."""
    def bare(text: str) -> str:
        return "".join(c for c in fold(text).removeprefix("the ") if c.isalnum())
    said, name = bare(guess), bare(card.name)
    if said and said in map(bare, name_words(card)):
        return True
    return said == name or (len(name) > 4 and SequenceMatcher(None, said, name).ratio() >= 0.84)


class CardSet:
    def __init__(self, folder: Path = ROOT / "data/cards"):
        self.by_id: dict[str, Card] = {}
        for path in sorted(folder.glob("*.csv")):
            with open(path, encoding="utf-8-sig", newline="") as fh:
                for line, row in enumerate(csv.DictReader(fh), start=2):
                    where = f"{path.name} line {line}"
                    if not row.get("id"):
                        continue
                    if row["id"] in self.by_id:
                        raise ValueError(f"{where}: the id {row['id']!r} is used twice")
                    if row["rarity"] not in RARITIES:
                        raise ValueError(f"{where}: {row['rarity']!r} is not a rarity ({', '.join(RARITIES)})")
                    self.by_id[row["id"]] = Card(
                        row["id"], row["name"], row["title"], path.stem, row["rarity"],
                        int(row["might"]), int(row["guile"]), int(row["grace"]), row["lore"],
                    )
        if not self.by_id:
            raise ValueError(f"no cards found in {folder}")
        self.all = list(self.by_id.values())
        self.by_rarity = {r: [c for c in self.all if c.rarity == r] for r in RARITIES}
        self.pantheons = sorted({c.pantheon for c in self.all})

    def __getitem__(self, card_id: str) -> Card:
        return self.by_id[card_id]

    def get(self, card_id: str) -> Card | None:
        return self.by_id.get(card_id)

    def pantheon(self, name: str) -> list[Card]:
        return [c for c in self.all if c.pantheon == name]

    def search(self, text: str, limit: int = 25) -> list[Card]:
        want = fold(text)
        hits = [c for c in self.all if want in fold(f"{c.name} {c.title} {c.pantheon_name} {c.id}")]
        hits.sort(key=lambda c: (not fold(c.name).startswith(want), fold(c.name)))
        return hits[:limit]

    def find(self, text: str) -> Card | None:
        """The card meant by an id or a typed name."""
        if text in self.by_id:
            return self.by_id[text]
        exact = [c for c in self.all if fold(c.name) == fold(text)]
        if exact:
            return exact[0]
        hits = self.search(text, 2)
        return hits[0] if len(hits) == 1 else None
