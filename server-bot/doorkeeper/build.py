"""Makes the roles, channels and permissions, and only what is missing."""
from __future__ import annotations

import re
import time

import discord
from discord import PermissionOverwrite as Rule
from discord import Permissions

from .door import DoorView
from .store import Game, Store

STAFF_CAN = Permissions(view_channel=True, kick_members=True, ban_members=True, moderate_members=True, manage_messages=True,
                        manage_threads=True, manage_nicknames=True, mention_everyone=True, pin_messages=True, bypass_slowmode=True)
# Discord lets a bot hand out only permissions it has itself, so this includes the moderators' ones.
BOT_NEEDS = STAFF_CAN | Permissions(manage_roles=True, manage_channels=True, manage_guild=True, send_messages=True, embed_links=True,
                                    attach_files=True, read_message_history=True, add_reactions=True, create_public_threads=True,
                                    create_private_threads=True, send_messages_in_threads=True, connect=True)
STARTING_GAMES = (("Hubris", "Top-down arena brawler with gods, heroes and monsters. Up to 3v3."),
                  ("Agon", "First-person 5v5 hero shooter with gods, heroes and monsters."))
MAX_GAMES = 25  # as many as one Discord menu holds
PLAYER, STAFF = "Playtester", "Moderator"
HUSH = dict(send_messages=False, create_public_threads=False, create_private_threads=False, send_messages_in_threads=False, add_reactions=False)
SPEAK = dict(view_channel=True, send_messages=True, embed_links=True, read_message_history=True, manage_messages=True)

WELCOME = """Thanks for helping test these games! They are early, so expect rough edges, and tell us about every one you find.

**Please know:** Claude, an AI, writes the code and made most of the art, following a human designer's direction.

**House rules**
1. Be kind. No harassment, slurs or hate, including about gender, sexuality, race or religion.
2. Criticise the game as hard as you like, not the people.
3. No adverts, invites to other servers, or selling.
4. Downloads are only ever posted in the download channels. Nobody here will message you a file, or ask for a password or a sign-in code.

Press the button to agree to the rules and choose which games you want to test. You can press it again any time to change your mind."""


def slug(name: str) -> str:
    return re.sub(r"[\W_]+", "-", name.lower()).strip("-") or "game"


def missing(guild: discord.Guild) -> list[str]:
    have = guild.me.guild_permissions
    return [n.replace("_", " ") for n, on in BOT_NEEDS if on and not getattr(have, n)]


class Builder:
    def __init__(self, guild: discord.Guild, store: Store):
        self.guild, self.store, self.made, self.trouble = guild, store, [], []
        self.staff = guild.get_role(store.thing(guild.id, "staff"))

    async def role(self, key: str, name: str, known: int = 0, **looks) -> discord.Role:
        role = self.guild.get_role(known or self.store.thing(self.guild.id, key))
        if not role:
            # Take over a role of the same name, unless it could hand out power by accident.
            harmless = [r for r in self.guild.roles if r.name == name and not r.managed and r < self.guild.me.top_role
                        and not r.permissions.value & (STAFF_CAN.value & ~Permissions(view_channel=True).value | Permissions(administrator=True).value | Permissions.elevated().value)]
            if key == "staff":
                harmless = [r for r in self.guild.roles if r.name == name and r.permissions == STAFF_CAN]
            role = harmless[0] if harmless else None
            if role and looks.get("permissions"):
                await role.edit(permissions=role.permissions | looks["permissions"])
        if not role:
            role = await self.guild.create_role(name=name, reason="Doorkeeper setup", **looks)
            self.made.append(f"role {name}")
        self.store.set_thing(self.guild.id, key, role.id)
        return role

    async def channel(self, key: str, name: str, rules: dict, parent=None, kind="text", topic=""):
        found = self.guild.get_channel(self.store.thing(self.guild.id, key))
        if not found:
            pool = {"category": self.guild.categories, "voice": self.guild.voice_channels, "text": self.guild.text_channels}[kind]
            found = next((c for c in pool if c.name == name and (kind == "category" or c.category_id == parent.id)), None)
            if found:
                await found.edit(overwrites=rules)
        if not found:
            make = getattr(self.guild, {"category": "create_category", "voice": "create_voice_channel", "text": "create_text_channel"}[kind])
            extra = {} if kind == "category" else {"category": parent}
            if topic:
                extra["topic"] = topic
            found = await make(name, overwrites=rules, reason="Doorkeeper setup", **extra)
            self.made.append(name if kind == "category" else f"#{name}")
        self.store.set_thing(self.guild.id, key, found.id)
        return found

    async def everything(self):
        g, all_ = self.guild, self.guild.default_role
        if not self.store.games(g.id, False):
            for name, blurb in STARTING_GAMES:
                self.store.add_game(g.id, name, blurb)
        staff = self.staff = await self.role("staff", STAFF, permissions=STAFF_CAN, colour=discord.Colour(0xC9A227), hoist=True)
        await self.role("player", PLAYER, permissions=Permissions(view_channel=True), colour=discord.Colour(0x7FB7A3))

        private = {all_: Rule(view_channel=False), staff: Rule(view_channel=True), g.me: Rule(**SPEAK)}
        room = await self.channel("staff-room", "Staff", private, kind="category")
        await self.channel("review", "review", private, room, topic="Accounts waiting for a decision. Use the buttons.")
        await self.channel("log", "mod-log", private, room, topic="Everything Doorkeeper does.")
        await self.channel("staff-chat", "staff-chat", private, room)

        read = {all_: Rule(**HUSH), staff: Rule(send_messages=True), g.me: Rule(**SPEAK)}
        door = {**read, all_: Rule(view_channel=True, read_message_history=True, **HUSH)}
        start = await self.channel("start", "Start here", {}, kind="category")
        welcome = await self.channel("welcome", "welcome", door, start, topic="Rules, and which games you want to test.")
        await self.channel("news", "announcements", read, start)

        town = await self.channel("town", "Community", {}, kind="category")
        await self.channel("general", "general", {}, town)
        await self.channel("clips", "clips-and-art", {}, town)
        await self.channel("hangout", "Hangout", {}, town, kind="voice")

        for game in self.store.games(g.id):
            await self.game(game)

        trap = {all_: Rule(view_channel=True, send_messages=True, read_message_history=True, create_public_threads=False, create_private_threads=False),
                g.me: Rule(**SPEAK)}
        corner = await self.channel("corner", "Do not use", {}, kind="category")
        trapped = await self.channel("trap", "do-not-post-here", trap, corner, topic="A trap for spam bots. Posting here removes you from the server.")
        await publish(trapped, embed=discord.Embed(title="Do not post here", colour=0xB3392F, description=(
            "This channel is a trap for spam bots and hacked accounts, which post in every channel they find.\n"
            "**Anyone who posts here is removed from the server automatically.** There is nothing else in here.")))

        await self.welcome(welcome)
        # Last, once the way in works: people see only the open channels until they have the Playtester role.
        now = all_.permissions
        closed = Permissions(now.value)
        closed.update(view_channel=False, mention_everyone=False)
        if closed != now:
            await all_.edit(permissions=closed, reason="Doorkeeper setup: new people start at #welcome")
            self.made.append("the locked front door")
        await self.shields(staff)
        if not self.store.get(g.id, "setup_at"):
            self.store.set(g.id, "setup_at", int(time.time()))

    async def game(self, game: Game):
        g, all_ = self.guild, self.guild.default_role
        tag = f"game{game.id}"
        role = await self.role(tag, game.name, game.role, colour=discord.Colour.from_hsv(game.id * 0.381 % 1, 0.45, 0.85))
        rules = {all_: Rule(view_channel=False), role: Rule(view_channel=True), g.me: Rule(**SPEAK)}
        quiet = {**rules, all_: Rule(view_channel=False, **HUSH)}
        if self.staff:
            rules[self.staff], quiet[self.staff] = Rule(view_channel=True), Rule(view_channel=True, send_messages=True)
        room = await self.channel(tag, game.name, rules, kind="category")
        s = slug(game.name)
        await self.channel(tag + "-downloads", f"{s}-downloads", quiet, room, topic="The newest build. Only moderators can post here.")
        await self.channel(tag + "-bugs", f"{s}-bugs", rules, room, topic="What happened, how to make it happen again, and which version. Pictures help.")
        await self.channel(tag + "-balance", f"{s}-balance", rules, room, topic="What feels too strong, too weak, or just not fun?")
        await self.channel(tag + "-matches", f"{s}-find-a-match", rules, room, topic="Say when you can play, and your time zone.")
        await self.channel(tag + "-voice", f"{game.name} match", rules, room, kind="voice")
        game.role, game.category, game.open = role.id, room.id, True
        self.store.save_game(game)

    def rooms(self, game: Game):
        for end in ("-downloads", "-bugs", "-balance", "-matches", "-voice"):
            if c := self.guild.get_channel(self.store.thing(self.guild.id, f"game{game.id}{end}")):
                yield end, c

    async def set_open(self, game: Game, on: bool):
        """A closed game leaves the menu. Its channels stay, for reading only."""
        role = self.guild.get_role(game.role)
        for _, c in self.rooms(game):
            if role:
                await c.set_permissions(role, view_channel=True, send_messages=None if on else False,
                                        send_messages_in_threads=None if on else False, connect=None if on else False)
        game.open = on
        self.store.save_game(game)

    async def rename(self, game: Game, name: str):
        game.name = name
        if role := self.guild.get_role(game.role):
            await role.edit(name=name)
        if room := self.guild.get_channel(game.category):
            await room.edit(name=name)
        for end, c in self.rooms(game):
            await c.edit(name=f"{name} match" if end == "-voice" else slug(name) + {"-matches": "-find-a-match"}.get(end, end))
        self.store.save_game(game)

    async def welcome(self, channel=None):
        channel = channel or self.guild.get_channel(self.store.thing(self.guild.id, "welcome"))
        if not channel:
            return
        e = discord.Embed(title=f"Welcome to {self.guild.name}"[:256], colour=0xC9A227, description=self.store.get(self.guild.id, "welcome") or WELCOME)
        games = self.store.games(self.guild.id)
        if games:
            full, short = "\n".join(f"**{x.name}**: {x.blurb}" for x in games), ", ".join(x.name for x in games)
            e.add_field(name="Games to test", value=full if len(full) <= 1024 else short[:1024])
        await publish(channel, embed=e, view=DoorView())

    async def shields(self, staff: discord.Role):
        """Discord's own filters. They work even while the bot is off."""
        g, log = self.guild, self.store.thing(self.guild.id, "log")
        strict = {}
        if g.verification_level < discord.VerificationLevel.medium:
            strict["verification_level"] = discord.VerificationLevel.medium
        if g.explicit_content_filter != discord.ContentFilter.all_members:
            strict["explicit_content_filter"] = discord.ContentFilter.all_members
        if g.default_notifications != discord.NotificationLevel.only_mentions:
            strict["default_notifications"] = discord.NotificationLevel.only_mentions
        try:
            if strict:
                await g.edit(**strict)
            there = {r.name for r in await g.fetch_automod_rules()}
        except discord.HTTPException as err:
            self.trouble.append(f"Discord refused the safety settings: {err.text or err}")
            return
        T, kinds = discord.AutoModTrigger, discord.AutoModRuleTriggerType
        wanted = {
            "Doorkeeper: invites": (T(type=kinds.keyword, keyword_filter=["*discord.gg/*", "*discord.com/invite/*", "*discordapp.com/invite/*"]),
                                    "Please don't post invites to other servers."),
            "Doorkeeper: spam": (T(type=kinds.spam), None),
            "Doorkeeper: slurs": (T(type=kinds.keyword_preset, presets=discord.AutoModPresets(slurs=True), allow_list=["queer", "queers"]), None),
            "Doorkeeper: mass pings": (T(type=kinds.mention_spam, mention_limit=6), None),
        }
        for name, (trigger, words) in wanted.items():
            if name in there:
                continue
            block = discord.AutoModRuleAction(custom_message=words) if words else discord.AutoModRuleAction()
            try:
                await g.create_automod_rule(name=name, event_type=discord.AutoModRuleEventType.message_send, trigger=trigger, enabled=True,
                                            actions=[block, discord.AutoModRuleAction(channel_id=log)], exempt_roles=[staff],
                                            exempt_channels=[discord.Object(self.store.thing(g.id, "trap"))], reason="Doorkeeper setup")
                self.made.append(f"filter for {name.split(': ')[1]}")
            except discord.HTTPException as err:
                self.trouble.append(f"Could not add the filter for {name.split(': ')[1]}: {err.text or err}")


async def publish(channel: discord.TextChannel, **content):
    """Posts the bot's one message in a channel, or updates it if it is already there."""
    async for old in channel.history(limit=20):
        if old.author.id == channel.guild.me.id:
            return await old.edit(**content)
    return await channel.send(**content)
