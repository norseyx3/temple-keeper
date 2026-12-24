"""Starts the bot, listens to the server and carries out decisions."""
from __future__ import annotations

import asyncio
import logging
import socket
import time
from collections import defaultdict
from datetime import timedelta
from pathlib import Path

import aiohttp
import discord
from discord import app_commands, ui
from discord.ext import commands

from . import __version__
from .build import BOT_NEEDS
from .commands import add_commands
from .door import DoorView, PickView, SafeView, explain, give_games
from .guard import Post, Watch, judge_text
from .store import Store

log = logging.getLogger("doorkeeper")
MINE = Path(__file__).resolve().parent.parent / "my-files"
HOLD = timedelta(days=27)  # Discord allows 28 at most


class Tree(app_commands.CommandTree):
    async def on_error(self, interaction: discord.Interaction, error: app_commands.AppCommandError):
        await explain(interaction, getattr(error, "original", error))


class Doorkeeper(commands.Bot):
    def __init__(self, store: Store):
        intents = discord.Intents(guilds=True, members=True, guild_messages=True, message_content=True)
        super().__init__(command_prefix=commands.when_mentioned, intents=intents, tree_cls=Tree, help_command=None,
                         allowed_mentions=discord.AllowedMentions.none())
        self.store, self.watch = store, Watch()
        self.removing: set[tuple[int, int]] = set()
        self.building: dict[int, asyncio.Lock] = defaultdict(asyncio.Lock)

    async def setup_hook(self):
        add_commands(self)
        self.add_view(DoorView())
        self.add_view(PickView())
        self.add_dynamic_items(Decide)
        log.info("%d commands ready", len(await self.tree.sync()))

    async def on_ready(self):
        log.info("Online as %s in %d server(s). Leave this window open.", self.user, len(self.guilds))
        if not self.guilds:
            log.info("Invite the bot to your server with this link:\n%s", invite_link(self.application_id))
        for guild in self.guilds:
            if not self.store.get(guild.id, "setup_at"):
                log.info("%s is not set up yet. Type /setup there.", guild.name)
            # Catch whoever fell in the trap while the bot was off.
            elif trap := guild.get_channel(self.store.thing(guild.id, "trap")):
                try:
                    async for message in trap.history(limit=50):
                        await self.on_message(message)
                except discord.HTTPException:
                    log.warning("Could not check the trap channel in %s", guild.name)

    async def on_command_error(self, *_):  # mentioning the bot is not a command
        pass

    # Watching

    def is_staff(self, member: discord.Member) -> bool:
        p = member.guild_permissions
        return p.administrator or p.manage_messages or p.manage_guild or member.id == member.guild.owner_id

    async def on_message(self, message: discord.Message):
        guild = message.guild
        if not guild or message.author.bot or message.webhook_id or message.is_system():
            return
        store, trap = self.store, self.store.thing(guild.id, "trap")
        if not store.get(guild.id, "setup_at"):
            return
        member = guild.get_member(message.author.id)
        in_trap = message.channel.id == trap
        if not member:
            if in_trap:
                await quietly(message.delete())
            return
        if self.is_staff(member):
            return
        text, files = contents(message)
        if in_trap:
            await quietly(message.delete())
            return await self.punish(member, "remove", "Posted in the trap channel", text)
        if store.person(guild.id, member.id)["state"] == "held":  # their time-out ran out before anyone looked
            await quietly(message.delete())
            return await quietly(member.timeout(HOLD, reason="Still waiting for a moderator"))
        post = Post(message.created_at.timestamp(), message.channel.id, text, files, message)
        if v := self.watch.look(guild.id, member.id, post, member.joined_at.timestamp() if member.joined_at else 0):
            if v.action == "delete":
                await quietly(message.delete())
                await quietly(message.channel.send(f"{member.mention}, programs and zip files can't be shared here, to keep everyone safe. "
                                                   "Pictures, videos and text files are fine.", delete_after=20))
                return await self.record(guild, member, "Deleted a file", v.reason, ", ".join(files))
            await self.punish(member, v.action, v.reason, text or f"[{len(files)} files]")

    async def on_message_edit(self, before: discord.Message, after: discord.Message):
        """Some scams post something harmless and change it later."""
        if before.content == after.content or not after.guild or after.author.bot or not self.store.get(after.guild.id, "setup_at"):
            return
        member = after.guild.get_member(after.author.id)
        if member and not self.is_staff(member) and (v := judge_text(after.content)):
            await quietly(after.delete())
            await self.punish(member, v.action, v.reason + ", by editing an old message", after.content)

    async def on_member_join(self, member: discord.Member):
        if not self.store.get(member.guild.id, "setup_at"):
            return
        if member.bot:
            return await self.record(member.guild, member, "A bot was added", "Only people who can manage the server can add bots. If nobody meant to, remove it.")
        if self.watch.joined(member.guild.id, time.time()):
            await self.record(member.guild, None, "Many people are joining at once", "For the next 30 minutes everyone new waits in #review. "
                              "Use /lockdown to keep it that way for longer.", where="review", ping=True)

    # Acting

    async def punish(self, member: discord.Member, action: str, why: str, evidence: str = ""):
        guild = member.guild
        if action == "remove" and not self.store.get(guild.id, "auto_remove"):
            action = "hold"
        if action == "hold":
            return await self.hold(member, why, evidence)
        posts = self.watch.recent(guild.id, member.id)
        if action == "remove":
            if (guild.id, member.id) not in self.removing:  # several posts can arrive before the first is dealt with
                self.removing.add((guild.id, member.id))
                try:
                    await self.remove(member, why, evidence)
                finally:
                    self.removing.discard((guild.id, member.id))
        else:
            await asyncio.gather(*(quietly(p.message.delete()) for p in posts))
            await quietly(member.timeout(timedelta(minutes=10), reason=why))
            await self.record(guild, member, "Quiet for 10 minutes", why, evidence)

    async def hold(self, member: discord.Member, why: str, evidence: str = "", picks=(), at_door=False, by=None):
        """Stops someone from posting until a moderator decides."""
        guild, posts = member.guild, self.watch.recent(member.guild.id, member.id)
        if self.store.person(guild.id, member.id)["state"] == "held":
            return await asyncio.gather(*(quietly(p.message.delete()) for p in posts))
        self.store.set_person(guild.id, member.id, state="held", reason=why, picks=",".join(map(str, picks)), card=0)
        stopped = True
        if not at_door:  # at the door they can't post anywhere yet
            stopped = await quietly(member.timeout(HOLD, reason=why[:400]))
            await asyncio.gather(*(quietly(p.message.delete()) for p in posts))
        note = "" if stopped else "\n**I could not stop them from posting.** Please act on this yourself."
        card = await self.record(guild, member, "Waiting at the door" if at_door else "Held for a check", why + note, evidence,
                                 view=decisions(member.id, held=True), where="review", ping=True, by=by)
        if card:
            self.store.set_person(guild.id, member.id, card=card.id)

    async def remove(self, member: discord.Member, why: str, evidence: str = "", by=None):
        """Kicks someone and clears their last hour of messages. They may come back, but then wait for a check."""
        guild = member.guild
        await quietly(member.send(f"You were removed from **{guild.name}**: {why.lower()}.\nIf that wasn't you, someone may be using your account. "
                                  "Change your Discord password, which signs everyone else out. You're welcome to join again after that."))
        try:
            await guild.ban(member, delete_message_seconds=3600, reason=f"Doorkeeper: {why}"[:500])
            await guild.unban(member, reason="Doorkeeper: may come back after a check")
        except discord.HTTPException:
            if by:
                raise
            return await self.hold(member, f"{why}. I could not remove them", evidence)
        self.store.set_person(guild.id, member.id, state="removed", reason=why)
        await self.record(guild, member, "Removed", why, evidence, by=by)

    async def decide(self, guild: discord.Guild, uid: int, act: str, by: discord.Member) -> str:
        """Carries out a moderator's button. Returns what happened."""
        member, person = guild.get_member(uid), self.store.person(guild.id, uid)
        if member and self.is_staff(member):
            return "That person is a moderator, so I leave them alone."
        why = person["reason"] or "A moderator's decision"
        if act == "ban":
            await guild.ban(member or discord.Object(uid), delete_message_seconds=86400, reason=f"{by}: {why}"[:500])
            self.store.set_person(guild.id, uid, state="removed")
            await self.record(guild, member or uid, "Banned", why, by=by)
            done = "Banned"
        elif not member:
            return "They have already left the server. You can still ban them, so they can't come back."
        elif act == "hold":
            if person["state"] == "held":
                return "They are already being held."
            await self.hold(member, "Held by a moderator", by=by)
            return "Held. They can't post until someone decides in #review."
        elif act == "remove":
            await self.remove(member, why, by=by)
            done = "Removed"
        else:
            if member.is_timed_out():
                await member.timeout(None, reason=f"Let in by {by}")
            if not member.get_role(self.store.thing(guild.id, "player")):
                await give_games(self, member, [int(x) for x in person["picks"].split(",") if x])
                await quietly(member.send(f"You're in! A moderator let you into **{guild.name}**."))
            self.store.set_person(guild.id, uid, state="cleared")
            await self.record(guild, member, "Let in", why, by=by)
            done = "Let in"
        await self.close_card(guild, person["card"], f"{done} by {by.display_name}")
        return done + "."

    async def close_card(self, guild: discord.Guild, card: int, words: str):
        channel = guild.get_channel(self.store.thing(guild.id, "review"))
        if not card or not channel:
            return
        try:
            message = await channel.fetch_message(card)
            e = message.embeds[0].set_footer(text=words)
            e.colour = discord.Colour.light_grey()
            await message.edit(content=None, embed=e, view=None)
        except (discord.HTTPException, IndexError):
            pass

    async def record(self, guild, who, what, why, evidence="", *, view=None, where="log", ping=False, by=None):
        """Writes to the log, or to #review when someone has to decide."""
        self.store.note(guild.id, getattr(who, "id", who) or 0, what, why)
        channel = guild.get_channel(self.store.thing(guild.id, where)) or guild.get_channel(self.store.thing(guild.id, "log"))
        if not channel:
            log.warning("%s: %s (%s). The channel for this is missing; /setup makes it again.", what, who, why)
            return None
        e = describe(who, what, why, evidence)
        if by:
            e.set_footer(text=f"By {by.display_name}")
        role = discord.Object(self.store.thing(guild.id, "staff"))
        more = {"view": view} if view else {}
        try:
            return await channel.send(f"<@&{role.id}>" if ping else None, embed=e, allowed_mentions=discord.AllowedMentions(roles=[role]) if ping else None, **more)
        except discord.HTTPException:
            log.exception("Could not write to #%s", channel.name)
            return None

    async def on_interaction(self, interaction: discord.Interaction):
        """Answers buttons that nothing listens to any more."""
        if interaction.type is discord.InteractionType.component:
            await asyncio.sleep(2)
            if not interaction.response.is_done():
                await quietly(interaction.response.send_message("That button is too old. Please use the command again.", ephemeral=True))


def describe(who, what: str, why: str, evidence: str = "") -> discord.Embed:
    e = discord.Embed(title=what, description=why, colour=0xB3392F if evidence else 0xC9A227, timestamp=discord.utils.utcnow())
    if isinstance(who, (discord.Member, discord.User)):
        e.add_field(name="Who", value=f"{who.mention} ({discord.utils.escape_markdown(str(who))})\nID {who.id}", inline=False)
        e.add_field(name="Account made", value=discord.utils.format_dt(who.created_at, "R"))
        if getattr(who, "joined_at", None):
            e.add_field(name="Joined", value=discord.utils.format_dt(who.joined_at, "R"))
        e.set_thumbnail(url=who.display_avatar.url)
    elif who:
        e.add_field(name="Who", value=f"<@{who}>\nID {who}")
    if evidence:  # shown as plain text, so nobody clicks a scam link in here
        e.add_field(name="What they posted", value="```\n" + evidence.replace("`", "'")[:900] + "\n```", inline=False)
    return e


def contents(message: discord.Message) -> tuple[str, tuple[str, ...]]:
    """Words and file names, including those inside a forwarded message."""
    parts = [message, *message.message_snapshots]
    return "\n".join(p.content for p in parts if p.content), tuple(a.filename for p in parts for a in p.attachments)


async def quietly(doing) -> bool:
    try:
        await doing
        return True
    except (discord.HTTPException, discord.ClientException) as err:
        log.debug("Discord said no: %s", err)
        return False


NEEDS = {"letin": "moderate_members", "hold": "moderate_members", "remove": "kick_members", "ban": "ban_members"}


class Decide(ui.DynamicItem[ui.Button], template=r"door:(?P<act>letin|hold|remove|ban):(?P<uid>\d+)"):
    """Moderator buttons. The person's id is inside the button, so they work after a restart."""
    LOOKS = {"letin": ("Let in", discord.ButtonStyle.success), "hold": ("Hold", discord.ButtonStyle.secondary),
             "remove": ("Remove", discord.ButtonStyle.primary), "ban": ("Ban", discord.ButtonStyle.danger)}

    def __init__(self, act: str, uid: int):
        self.act, self.uid = act, uid
        label, style = self.LOOKS[act]
        super().__init__(ui.Button(label=label, style=style, custom_id=f"door:{act}:{uid}"))

    @classmethod
    async def from_custom_id(cls, interaction, item, match):
        return cls(match["act"], int(match["uid"]))

    async def callback(self, interaction: discord.Interaction):
        if not getattr(interaction.permissions, NEEDS[self.act]):
            return await interaction.response.send_message("Only moderators can decide this.", ephemeral=True)
        await interaction.response.defer(ephemeral=True, thinking=True)
        try:
            await interaction.followup.send(await interaction.client.decide(interaction.guild, self.uid, self.act, interaction.user), ephemeral=True)
        except discord.HTTPException as err:
            await explain(interaction, err)


def decisions(uid: int, held: bool) -> ui.View:
    view = SafeView(timeout=None)
    for act in ("letin" if held else "hold", "remove", "ban"):
        view.add_item(Decide(act, uid))
    return view


def invite_link(app_id: int) -> str:
    return discord.utils.oauth_url(app_id, permissions=BOT_NEEDS, scopes=("bot", "applications.commands"))


def read_token(path: Path) -> str:
    """The token from token.txt. Asks for it the first time."""
    if path.exists() and (token := path.read_text(encoding="utf-8-sig").strip()):
        return token
    print("\nDoorkeeper needs your bot's token once. SETUP.txt shows where to find it.")
    token = input("Paste the token here and press Enter: ").strip().strip('"')
    if token.count(".") != 2:
        raise SystemExit("That doesn't look like a bot token. It has three parts with dots between them.")
    path.write_text(token, encoding="utf-8")
    return token


def only_one() -> socket.socket:
    """Holds a port on this computer, so that a second copy refuses to start."""
    lock = socket.socket()
    try:
        lock.bind(("127.0.0.1", 47114))
    except OSError:
        raise SystemExit("Doorkeeper is already running in another window.")
    return lock


def main():
    lock = only_one()
    discord.utils.setup_logging(level=logging.INFO)
    logging.getLogger("discord").setLevel(logging.ERROR)
    log.info("Doorkeeper %s", __version__)
    MINE.mkdir(exist_ok=True)
    token = read_token(MINE / "token.txt")
    try:
        Doorkeeper(Store(MINE / "doorkeeper.db")).run(token, log_handler=None)
    except discord.LoginFailure:
        (MINE / "token.txt").unlink(missing_ok=True)
        raise SystemExit("Discord did not accept that token. Start again and paste a fresh one.")
    except discord.PrivilegedIntentsRequired:
        raise SystemExit("Two switches are still off. On discord.com/developers/applications, open your bot, then Bot on the left.\n"
                         "Turn on SERVER MEMBERS INTENT and MESSAGE CONTENT INTENT, press Save Changes, and start again.")
    except aiohttp.ClientConnectorError:
        raise SystemExit("I can't reach Discord. Check this computer's internet connection, then start again.")
    finally:
        lock.close()
