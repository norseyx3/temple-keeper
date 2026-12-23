"""Starts the bot and keeps it tidy."""
from __future__ import annotations

import asyncio
import logging
import socket
from datetime import datetime, timedelta, timezone
from pathlib import Path

import aiohttp
import discord
from discord import app_commands
from discord.ext import commands, tasks

from . import __version__
from .cards import MINE
from .collecting import Collecting
from .dueling import Dueling
from .game import DRAW_WAIT, PACK_PRICE, TEAM_HELP, Game
from .trading import Trading
from .ui import embed, say_error, share_news
from .wandering import Wandering

log = logging.getLogger("votive")

HELP = (
    ("Get cards", "**/draw** turns over three cards every {draw} minutes. You keep one.\n"
                  "**/daily** gives a free pack and obols. **/quests** pays for three small goals a day.\n**/pack** opens five cards. A pack costs {pack} obols when you have no free one.\n"
                  "**/festival** shows which mythology turns up more often this week."),
    ("Look at cards", "**/album**, **/collection**, **/card**, **/sets**, **/profile**, **/top**, **/feats**, **/title**"),
    ("Wandering cards", "Sometimes a card with no name turns up. Name it first and it is yours. "
                        "Someone who manages the server picks the channel with **/wander**."),
    ("Swap cards", "**/trade** and **/gift** between players, and **/swaps** to see what you could trade. **/market**, **/sell** and **/unsell** for obols. **/lock** keeps a card safe. **/wish** tells the deck what you want. **/remind** messages you when your draw is ready."),
    ("Use spares", "**/offer** burns cards for obols. **/ascend** turns extra copies into stars."),
    ("Fight", "Choose three cards with **/team**, then **/trial** to climb past guardians, taking a gift after each win, or **/duel** a friend. **/boss** is a monster the whole server fights together.\n" + TEAM_HELP),
)


class Tree(app_commands.CommandTree):
    async def interaction_check(self, interaction: discord.Interaction) -> bool:
        if interaction.guild_id:
            interaction.client.game.visit(interaction.user.id, interaction.guild_id)
        return True

    async def on_error(self, interaction: discord.Interaction, error: app_commands.AppCommandError):
        await say_error(interaction, getattr(error, "original", error))


class Votive(commands.Bot):
    def __init__(self, game: Game, backups: Path | None = None):
        super().__init__(command_prefix=commands.when_mentioned, intents=discord.Intents(guilds=True), tree_cls=Tree, help_command=None)
        self.game, self.backups = game, backups

    async def setup_hook(self):
        await self.add_cogs()
        synced = await self.tree.sync()
        log.info("%d commands ready", len(synced))
        self.reminders.start()
        self.get_cog("Wandering").start()
        if self.backups:
            self.save_copy.start()

    async def add_cogs(self):
        await self.add_cog(Collecting(self))
        await self.add_cog(Dueling(self))
        await self.add_cog(Trading(self))
        await self.add_cog(Wandering(self))

        @self.tree.command(name="help", description="How to play")
        async def help_command(interaction: discord.Interaction):
            e = embed("Votive", "Collect gods, heroes and monsters from the world's mythologies.")
            for name, text in HELP:
                e.add_field(name=name, value=text.format(draw=DRAW_WAIT // 60, pack=PACK_PRICE), inline=False)
            e.set_footer(text=f"Version {__version__}. Card shapes from game-icons.net, CC BY 3.0")
            await interaction.response.send_message(embed=e, ephemeral=True)

    async def on_interaction(self, interaction: discord.Interaction):
        """Answer buttons that nothing listens to any more, such as ones from before a restart."""
        if interaction.type is not discord.InteractionType.component:
            return
        await asyncio.sleep(1.5)
        if not interaction.response.is_done():
            try:
                await interaction.response.send_message("That button is too old. Please use the command again.", ephemeral=True)
            except discord.HTTPException:
                pass

    async def on_app_command_completion(self, interaction: discord.Interaction, command):
        try:
            await share_news(interaction)
        except discord.HTTPException:
            log.exception("Could not share news")

    @tasks.loop(seconds=30)
    async def reminders(self):
        for uid in self.game.due_reminders():
            try:
                user = self.get_user(uid) or await self.fetch_user(uid)
                await user.send("Your draw is ready. Use /draw in your server, or /remind to stop these messages.")
            except discord.Forbidden:  # they don't take private messages
                self.game.toggle_remind(uid)
            except discord.HTTPException:
                log.warning("Could not remind %s", uid)

    async def on_ready(self):
        log.info("Online as %s in %d server(s). Leave this window open.", self.user, len(self.guilds))
        if not self.guilds:
            log.info("Invite the bot to your server with this link:\n%s", invite_link(self.application_id))

    @tasks.loop(hours=6)
    async def save_copy(self):
        """Keep a week of save-file copies."""
        self.backups.mkdir(parents=True, exist_ok=True)
        now = datetime.now(timezone.utc)
        self.game.backup(self.backups / f"votive-{now:%Y-%m-%d-%H}.db")
        for old in self.backups.glob("votive-*.db"):
            if datetime.fromtimestamp(old.stat().st_mtime, timezone.utc) < now - timedelta(days=7):
                old.unlink()


def invite_link(app_id: int) -> str:
    # View channels, send messages, embed links, attach files.
    return discord.utils.oauth_url(app_id, permissions=discord.Permissions(view_channel=True, send_messages=True, embed_links=True, attach_files=True),
                                   scopes=("bot", "applications.commands"))


def read_token(path: Path = MINE / "token.txt") -> str:
    """The token from token.txt. Asks for it the first time."""
    if path.exists() and (token := path.read_text(encoding="utf-8-sig").strip()):
        return token
    print("\nVotive needs your bot's token once. SETUP.txt shows where to find it.")
    token = input("Paste the token here and press Enter: ").strip().strip('"')
    if token.count(".") != 2:
        raise SystemExit("That doesn't look like a bot token. It has three parts with dots between them.")
    path.write_text(token, encoding="utf-8")
    return token


def only_one() -> socket.socket:
    """Holds a port on this computer, so that a second copy of the bot refuses to start."""
    lock = socket.socket()
    try:
        lock.bind(("127.0.0.1", 47113))
    except OSError:
        raise SystemExit("Votive is already running in another window.")
    return lock


def main():
    lock = only_one()
    discord.utils.setup_logging(level=logging.INFO)
    logging.getLogger("discord").setLevel(logging.ERROR)  # only what the owner needs to see
    (MINE / "art").mkdir(parents=True, exist_ok=True)
    token = read_token()
    game = Game(MINE / "votive.db")
    bot = Votive(game, MINE / "backups")
    try:
        bot.run(token, log_handler=None)
    except discord.LoginFailure:
        (MINE / "token.txt").unlink(missing_ok=True)
        raise SystemExit("Discord did not accept that token. Start again and paste a fresh one.")
    except aiohttp.ClientConnectorError:
        raise SystemExit("I can't reach Discord. Check this computer's internet connection, then start again.")
    finally:
        lock.close()
