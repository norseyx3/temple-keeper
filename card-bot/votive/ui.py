"""Shared pieces for the Discord side: colours, wording, buttons, pages."""
from __future__ import annotations

import asyncio
import io
import logging
from concurrent.futures import ThreadPoolExecutor
from typing import Callable

import discord

from . import render
from .cards import STATS, Card
from .game import Copy, GameError

log = logging.getLogger("votive")

COLOURS = {"mortal": 0xA9764F, "blessed": 0x93B9C6, "heroic": 0xE0A83A, "divine": 0xC07DF0, "primordial": 0x7FF0DC}
GEMS = {"mortal": "🟤", "blessed": "🔵", "heroic": "🟡", "divine": "🟣", "primordial": "🌈"}
FOIL = {"plain": "", "gilded": "✨", "starlit": "🌌"}
STAT_ICON = {"might": "✊", "guile": "👁️", "grace": "🌟"}
MAIN = 0x5A3A8C

_painter = ThreadPoolExecutor(max_workers=1, thread_name_prefix="paint")


async def paint(work: Callable, name: str = "cards.webp") -> discord.File:
    """Make a picture off the main thread, so the bot keeps answering others."""
    def run() -> io.BytesIO:
        return render.to_bytes(work())
    return discord.File(await asyncio.get_running_loop().run_in_executor(_painter, run), name)


def copy_line(c: Copy) -> str:
    stars = " " + "★" * c.stars if c.stars else ""
    lock = " 🔒" if c.locked else ""
    return f"{GEMS[c.card.rarity]} **{c.card.name}** `#{c.serial}`{FOIL[c.finish]}{stars}{lock}"


def card_line(c: Card) -> str:
    return f"{GEMS[c.rarity]} **{c.name}**, {c.pantheon_name} {c.rarity.title()}"


def stats_line(thing) -> str:
    return "  ".join(f"{STAT_ICON[s]} {thing.stat(s)}" for s in STATS)


def embed(title: str | None = None, text: str | None = None, colour: int = MAIN) -> discord.Embed:
    return discord.Embed(title=title, description=text, colour=colour)


async def say_error(interaction: discord.Interaction, error: Exception):
    if isinstance(error, GameError):
        text = str(error)
    else:
        log.error("Something broke in %s", interaction.data, exc_info=error)
        text = "Something went wrong on my side. Nothing was lost. Please try again."
    try:
        if interaction.response.is_done():
            await interaction.followup.send(text, ephemeral=True)
        else:
            await interaction.response.send_message(text, ephemeral=True)
    except discord.HTTPException as problem:  # Discord has already given up on this click
        log.warning("Could not answer %s: %s", interaction.user, problem)


async def share_news(interaction: discord.Interaction, *others: int):
    """Tell a player about quests they just finished, and everyone about finished sets."""
    from .cards import PANTHEONS
    from .game import SET_REWARD
    game = interaction.client.game
    if not interaction.response.is_done():
        return
    me = interaction.user.id
    for uid in (me, *others):
        for p in game.reward_sets(uid):
            name = PANTHEONS.get(p, p.title())
            await interaction.followup.send(embed=embed(
                f"{name} set complete!", f"<@{uid}> has found every {name} card and earns **{SET_REWARD} obols**.", COLOURS["primordial"]))
    earned = [f"Achievement: **{f.title}**. {f.text}. You earn {f.reward} obols and the title." for f in game.reward_feats(me)]
    told = game.news.pop(me, []) + earned
    if told:
        await interaction.followup.send("\n".join(told), ephemeral=True)


class View(discord.ui.View):
    """A view that reports errors to the player and tidies up when it expires."""
    message: discord.Message | discord.InteractionMessage | None = None

    def __init__(self, *, timeout: float = 300, only: set[int] | None = None):
        super().__init__(timeout=timeout)
        self.only = only

    async def interaction_check(self, interaction: discord.Interaction) -> bool:
        if self.only is None or interaction.user.id in self.only:
            return True
        await interaction.response.send_message("These buttons belong to someone else.", ephemeral=True)
        return False

    async def on_error(self, interaction, error, item):
        await say_error(interaction, error)

    def freeze(self):
        for item in self.children:
            item.disabled = True
        self.stop()

    async def on_timeout(self):
        self.freeze()
        if self.message:
            try:
                await self.message.edit(view=self)
            except discord.HTTPException:
                pass  # the message was deleted, or is too old to change


class Button(discord.ui.Button):
    """A button that runs the function it is given."""
    def __init__(self, label: str | None, run, style=discord.ButtonStyle.secondary, **kw):
        super().__init__(label=label, style=style, **kw)
        self.run = run

    async def callback(self, interaction: discord.Interaction):
        await self.run(interaction)
        await share_news(interaction)


class Pages(View):
    """Pages through anything that can be split into page-sized embeds."""
    def __init__(self, count: int, make: Callable[[int], discord.Embed], owner: int):
        super().__init__(only={owner})
        self.count, self.make, self.at = max(1, count), make, 0
        self.back = Button("Back", self.go_back)
        self.where = Button("1 / 1", self.go_back, disabled=True)
        self.next = Button("Next", self.go_next)
        if self.count > 1:
            for b in (self.back, self.where, self.next):
                self.add_item(b)
        self.refresh()

    def refresh(self):
        self.back.disabled = self.at == 0
        self.next.disabled = self.at == self.count - 1
        self.where.label = f"{self.at + 1} / {self.count}"

    async def turn(self, interaction, step: int):
        self.at = min(max(self.at + step, 0), self.count - 1)
        self.refresh()
        await interaction.response.edit_message(embed=self.make(self.at), view=self)

    async def go_back(self, interaction):
        await self.turn(interaction, -1)

    async def go_next(self, interaction):
        await self.turn(interaction, 1)
