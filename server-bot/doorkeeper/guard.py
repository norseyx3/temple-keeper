"""Decides what looks like a scam. No Discord calls here, only judgement.

Anything a real player might do by accident is held for a person to look at.
Only two things together, a brand new arrival and the same post in several
channels, count as clear enough to remove without asking.
"""
from __future__ import annotations

import re
from collections import defaultdict, deque
from dataclasses import dataclass
from difflib import SequenceMatcher
from urllib.parse import urlsplit

SPREAD_CHANNELS, SPREAD_SECONDS = 3, 45
FLOOD_POSTS, FLOOD_SECONDS = 10, 10
RAID_JOINS, RAID_SECONDS, RAID_LASTS = 10, 60, 1800
NEWCOMER_SECONDS = 3600

URL = re.compile(r"https?://[^\s<>)\]]+|\b(?:t\.me|wa\.me|bit\.ly|tinyurl\.com)/\S+", re.I)
MASKED = re.compile(r"\[([^\]]+)\]\(<?(https?://[^)>\s]+)")
DOMAIN = re.compile(r"\b((?:[a-z0-9-]+\.)+[a-z]{2,})\b", re.I)
RISKY_FILES = (".exe", ".scr", ".bat", ".cmd", ".com", ".msi", ".vbs", ".js", ".jar", ".ps1", ".lnk", ".pif", ".apk",
               ".dmg", ".iso", ".zip", ".rar", ".7z")
SCAM_WORDS = [re.compile(p, re.I) for p in (
    r"free\s+(discord\s+)?nitro", r"nitro\s+(for\s+)?(free|gift|giveaway)", r"steam\s+gift", r"gift\s*card.{0,20}\$\s?\d+", r"\$\s?\d+\s+gift",
    r"crypto\s*casino", r"\bairdrop\b", r"claim\s+your\s+(prize|reward|gift|bonus|nitro)", r"(earn|make)\s+\$\s?\d+",
    r"(nudes?|onlyfans|18\+)\s.{0,30}(free|leak|server|link)", r"free\s+(nudes?|onlyfans)", r"(whatsapp|telegram).{0,40}(profit|invest|earn)")]
SCAM_NAMES = re.compile(r"discord\.gg|https?:|free\s*nitro|t\.me/|airdrop|discord\s*(support|staff|system)", re.I)
OFFICIAL = {"discord.com", "discord.gg", "discord.gift", "discord.new", "discord.media", "discord.dev", "discord.co", "discordapp.com",
            "discordapp.net", "discordstatus.com", "discords.com", "steamcommunity.com", "steampowered.com"}
BRANDS = ("discord", "discordapp", "steamcommunity", "steampowered")


@dataclass
class Verdict:
    action: str  # "delete", "quiet", "hold" or "remove"
    reason: str


@dataclass
class Post:
    at: float
    channel: int
    text: str
    files: tuple[str, ...] = ()
    message: object = None

    @property
    def carries(self) -> bool:
        """Has something a scam needs: a link, a picture or a ping."""
        return bool(self.files or URL.search(self.text) or "@everyone" in self.text or "@here" in self.text)


def base(host: str) -> str:
    return ".".join(host.lower().rstrip(".").split(".")[-2:])


def fake_link(text: str) -> str:
    """Why a link is a trick, or nothing."""
    for shown, target in MASKED.findall(text):
        said = DOMAIN.search(shown)
        real = host_of(target)
        if said and real and base(said[1]) != base(real):
            return f"a link that says {said[1]} but goes to {real}"
    for url in URL.findall(text):
        host = host_of(url)
        site = base(host)
        if not host or site in OFFICIAL:
            continue
        label = site.split(".")[0]
        if any(SequenceMatcher(None, label, b).ratio() >= 0.85 for b in BRANDS) or (
                re.search("discord|steam", host) and re.search("nitro|gift|free|promo|drop", host)):
            return f"a link made to look like Discord or Steam ({host})"
    return ""


def host_of(url: str) -> str:
    try:
        return urlsplit(url if "://" in url else "https://" + url).hostname or ""
    except ValueError:
        return ""


def judge_text(text: str) -> Verdict | None:
    if trick := fake_link(text):
        return Verdict("hold", f"Posted {trick}")
    if URL.search(text):
        if any(p.search(text) for p in SCAM_WORDS):
            return Verdict("hold", "Posted a link with common scam wording")
        if "@everyone" in text or "@here" in text:
            return Verdict("hold", "Tried to ping everyone with a link")
    return None


class Watch:
    """Remembers the last few posts and arrivals."""

    def __init__(self):
        self.posts: dict[tuple, deque[Post]] = defaultdict(lambda: deque(maxlen=20))
        self.joins: dict[int, deque[float]] = defaultdict(lambda: deque(maxlen=RAID_JOINS))
        self.raid_until: dict[int, float] = {}

    def look(self, guild: int, user: int, post: Post, joined: float = 0) -> Verdict | None:
        if len(self.posts) > 2000:
            self.posts = defaultdict(self.posts.default_factory, {k: v for k, v in self.posts.items() if post.at - v[-1].at < 120})
        mine = self.posts[guild, user]
        mine.append(post)
        spread = {p.channel for p in mine if p.carries and post.at - p.at <= SPREAD_SECONDS}
        if post.carries and len(spread) >= SPREAD_CHANNELS:
            why = f"Posted links or pictures in {len(spread)} channels within {SPREAD_SECONDS} seconds"
            same = {p.channel for p in mine if post.at - p.at <= SPREAD_SECONDS and (p.text.strip(), len(p.files)) == (post.text.strip(), len(post.files))}
            if len(same) >= SPREAD_CHANNELS and post.at - joined < NEWCOMER_SECONDS:
                return Verdict("remove", f"Posted the same thing in {len(same)} channels right after joining")
            return Verdict("hold", why)
        if found := judge_text(post.text):
            return found
        if any(f.lower().endswith(RISKY_FILES) for f in post.files):
            return Verdict("delete", "Shared a program or zip file")
        if sum(post.at - p.at <= FLOOD_SECONDS for p in mine) >= FLOOD_POSTS:
            return Verdict("quiet", f"Sent {FLOOD_POSTS} messages in {FLOOD_SECONDS} seconds")
        return None

    def recent(self, guild: int, user: int) -> list[Post]:
        """Takes the remembered posts, so they are cleaned up once."""
        return list(self.posts.pop((guild, user), ()))

    def joined(self, guild: int, at: float) -> bool:
        """True when this arrival is the one that starts a raid alarm."""
        joins = self.joins[guild]
        joins.append(at)
        if len(joins) == RAID_JOINS and at - joins[0] <= RAID_SECONDS:
            fresh = not self.raid(guild, at)
            self.raid_until[guild] = at + RAID_LASTS
            return fresh
        return False

    def raid(self, guild: int, at: float) -> bool:
        return at < self.raid_until.get(guild, 0)


def judge_arrival(*, name: str, account_days: float, min_days: int, spammer: bool, state: str, closed: bool) -> str:
    """Why someone at the door has to wait for a moderator, or nothing."""
    if state == "cleared":
        return ""
    if state == "removed":
        return "Was removed from this server before"
    if spammer:
        return "Discord itself marks this account as a likely spammer"
    if SCAM_NAMES.search(name):
        return "The name looks like a scam account"
    if account_days < min_days:
        return f"The account is only {max(0, int(account_days))} days old"
    if closed:
        return "Everyone new is being checked right now"
    return ""
