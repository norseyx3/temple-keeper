"""Runs the real bot against a small imitation of Discord's servers.

The imitation keeps one server's roles, channels, members and messages, sends
the same events Discord does, and refuses what Discord would refuse: a bot
handing out permissions it lacks, or acting on people above it.
"""
import asyncio
import itertools
import json
import time

import discord
import pytest
import yarl
from aiohttp import web

from doorkeeper.bot import Doorkeeper
from doorkeeper.build import BOT_NEEDS
from doorkeeper.store import Store

ids = itertools.count(5000)
G, OWNER, BOT, BOT_ROLE = 77, 1, 10, 78
EVERYONE = 0x1  # invites
EVERYONE |= discord.Permissions(view_channel=True, send_messages=True, read_message_history=True, mention_everyone=True, connect=True, speak=True,
                                attach_files=True, embed_links=True, add_reactions=True, create_public_threads=True, send_messages_in_threads=True).value


def flake(days: float) -> int:
    """An account id made this many days ago."""
    return discord.utils.time_snowflake(discord.utils.utcnow() - discord.utils.datetime.timedelta(days=days)) + next(ids)


def user(uid, name=None, bot=False, flags=0):
    return {"id": str(uid), "username": name or f"p{uid}", "discriminator": "0", "avatar": None, "global_name": None, "bot": bot, "public_flags": flags}


class FakeDiscord:
    def __init__(self):
        self.log, self.commands, self.messages, self.rules, self.dms, self.bans = [], [], {}, [], [], set()
        self.replies, self.origin, self.seq = {}, {}, 0
        self.ready = asyncio.Event()
        self.guild = {"id": str(G), "name": "Playtest", "owner_id": str(OWNER), "verification_level": 0, "explicit_content_filter": 0, "default_message_notifications": 0,
                      "features": [], "emojis": [], "stickers": [], "mfa_level": 0, "nsfw_level": 0, "premium_tier": 0, "preferred_locale": "en-US", "afk_timeout": 0,
                      "system_channel_flags": 0, "premium_progress_bar_enabled": False}
        self.roles = {G: self.role(G, "@everyone", EVERYONE, 0), BOT_ROLE: self.role(BOT_ROLE, "Doorkeeper", BOT_NEEDS.value, 1, managed=True)}
        self.channels = {80: {"id": "80", "type": 0, "name": "old-chat", "position": 0, "permission_overwrites": [], "parent_id": None}}
        self.members = {}
        self.member(OWNER)
        self.member(BOT, roles=[BOT_ROLE], bot=True)

    def role(self, rid, name, perms, position, **more):
        return {"id": str(rid), "name": name, "permissions": str(perms), "position": position, "color": 0, "colors": {"primary_color": 0, "secondary_color": None, "tertiary_color": None},
                "hoist": False, "managed": False, "mentionable": False, "flags": 0, **more}

    def member(self, uid, roles=(), joined_days=30.0, **u):
        at = discord.utils.utcnow() - discord.utils.datetime.timedelta(days=joined_days)
        self.members[uid] = {"user": user(uid, **u), "roles": [str(r) for r in roles], "joined_at": at.isoformat(), "deaf": False, "mute": False, "flags": 0}
        return self.members[uid]

    async def start(self):
        app = web.Application()
        app.router.add_get("/ws/", self.gateway)
        app.router.add_route("*", "/{path:.*}", self.http)
        self.runner = web.AppRunner(app)
        await self.runner.setup()
        site = web.TCPSite(self.runner, "127.0.0.1", 0)
        await site.start()
        self.port = site._server.sockets[0].getsockname()[1]

    def allowed(self, bits):
        return not int(bits or 0) & ~(BOT_NEEDS.value | EVERYONE)

    def keep(self, data, mid=None):
        mid = mid or str(flake(0))
        msg = {"id": mid, "channel_id": "80", "author": user(BOT, bot=True), "content": "", "timestamp": discord.utils.utcnow().isoformat(), "edited_timestamp": None, "tts": False,
               "mention_everyone": False, "mentions": [], "mention_roles": [], "attachments": [], "embeds": [], "components": [], "pinned": False, "type": 0, "flags": 0,
               **self.messages.get(mid, {})}
        for key in ("content", "embeds", "components", "flags", "channel_id", "allowed_mentions"):
            if key in data:
                msg[key] = data[key] or ([] if key in ("embeds", "components") else "" if key == "content" else 0)
        self.messages[mid] = msg
        return msg

    async def http(self, request):
        path = "/" + request.match_info["path"]
        data = await request.json() if request.can_read_body else {}
        if isinstance(data, dict) and "payload_json" in data:
            data = json.loads(data["payload_json"])
        self.log.append((request.method, path, data))
        status, answer = await self.answer(request.method, path.strip("/").split("/"), data, request.query)
        if status == 204:
            return web.Response(status=204)
        return web.Response(status=status, body=json.dumps(answer).encode(), headers={"Content-Type": "application/json"})

    async def answer(self, method, p, data, query):
        no = (403, {"code": 50013, "message": "Missing Permissions"})
        match [method, *p]:
            case ["GET", "users", "@me"]:
                return 200, user(BOT, "Doorkeeper", True)
            case ["GET", "oauth2", "applications", "@me"]:
                return 200, {"id": str(BOT), "name": "D", "icon": None, "description": "", "bot_public": True, "bot_require_code_grant": False, "verify_key": "x", "owner": user(1), "summary": "", "flags": 0, "team": None}
            case ["PUT", "applications", _, "commands"]:
                self.commands = [{"description": "", **c, "id": str(next(ids)), "application_id": str(BOT), "version": "1"} for c in data]
                return 200, self.commands
            case ["POST", "guilds", _, "roles"]:
                if not self.allowed(data["permissions"]):
                    return no
                rid = next(ids)
                for r in self.roles.values():
                    r["position"] += r["position"] > 0
                self.roles[rid] = self.role(rid, data["name"], data["permissions"], 1)
                await self.send("GUILD_ROLE_CREATE", {"guild_id": str(G), "role": self.roles[rid]})
                await self.send("GUILD_ROLE_UPDATE", {"guild_id": str(G), "role": self.roles[BOT_ROLE]})
                return 200, self.roles[rid]
            case ["PATCH", "guilds", _, "roles", rid]:
                role = self.roles[int(rid)]
                if "permissions" in data and not self.allowed(int(data["permissions"]) ^ int(role["permissions"])):
                    return no
                role.update({k: v for k, v in data.items() if k in role})
                await self.send("GUILD_ROLE_UPDATE", {"guild_id": str(G), "role": role})
                return 200, role
            case ["POST", "guilds", _, "channels"]:
                if not all(self.allowed(o["allow"]) and self.allowed(o["deny"]) for o in data.get("permission_overwrites", [])):
                    return no
                cid = next(ids)
                c = {"parent_id": None, "position": 0, "permission_overwrites": [], "topic": None, **data, "id": str(cid), "guild_id": str(G)}
                if c["type"] == 2:
                    c |= {"bitrate": 64000, "user_limit": 0}
                self.channels[cid] = c
                await self.send("CHANNEL_CREATE", c)
                return 201, c
            case ["PATCH", "channels", cid]:
                c = self.channels[int(cid)]
                c.update(data)
                await self.send("CHANNEL_UPDATE", c)
                return 200, c
            case ["PUT", "channels", cid, "permissions", target]:
                c = self.channels[int(cid)]
                c["permission_overwrites"] = [o for o in c["permission_overwrites"] if str(o["id"]) != target] + [{"id": target, **data}]
                await self.send("CHANNEL_UPDATE", c)
                return 204, None
            case ["GET", "channels", cid, "messages"]:
                return 200, [m for m in reversed(self.messages.values()) if m["channel_id"] == cid]
            case ["GET", "channels", cid, "messages", mid]:
                return 200, self.messages[mid]
            case ["POST", "channels", cid, "messages"]:
                if cid == "999":
                    self.dms.append(data["content"])
                return 200, self.keep({**data, "channel_id": cid})
            case ["PATCH", "channels", cid, "messages", mid]:
                return 200, self.keep(data, mid)
            case ["DELETE", "channels", cid, "messages", mid]:
                return (204, None) if self.messages.pop(mid, None) else (404, {"code": 10008, "message": "Unknown Message"})
            case ["POST", "users", "@me", "channels"]:
                return 200, {"id": "999", "type": 1, "recipients": [user(data["recipient_id"])]}
            case ["PATCH", "guilds", _]:
                self.guild.update(data)
                return 200, self.wire()
            case ["GET", "guilds", _, "auto-moderation", "rules"]:
                return 200, self.rules
            case ["POST", "guilds", _, "auto-moderation", "rules"]:
                self.rules.append({**data, "id": str(next(ids)), "guild_id": str(G), "creator_id": str(BOT), "trigger_metadata": data.get("trigger_metadata", {}),
                                   "exempt_roles": data.get("exempt_roles", []), "exempt_channels": data.get("exempt_channels", [])})
                return 200, self.rules[-1]
            case ["PUT" | "DELETE", "guilds", _, "members", uid, "roles", rid]:
                m, r = self.members[int(uid)], self.roles[int(rid)]
                if r["position"] >= self.roles[BOT_ROLE]["position"]:
                    return no
                m["roles"] = [x for x in m["roles"] if x != rid] + ([rid] if method == "PUT" else [])
                await self.update(int(uid))
                return 204, None
            case ["PATCH", "guilds", _, "members", uid]:
                self.members[int(uid)].update(data)
                await self.update(int(uid))
                return 200, self.members[int(uid)]
            case ["DELETE", "guilds", _, "members", uid]:
                await self.leave(int(uid))
                return 204, None
            case ["PUT", "guilds", _, "bans", uid]:
                self.bans.add(int(uid))
                if int(uid) in self.members:
                    await self.leave(int(uid))
                return 204, None
            case ["DELETE", "guilds", _, "bans", uid]:
                self.bans.discard(int(uid))
                return 204, None
            case ["POST", "interactions", iid, token, "callback"]:
                msg = None
                if data["type"] in (4, 7):
                    msg = self.keep(data["data"], self.origin.get(token) if data["type"] == 7 else None)
                    self.origin[token] = msg["id"]
                self.replies.setdefault(token, []).append(data)
                answer = {"interaction": {"id": iid, "type": 2, "response_message_loading": data["type"] == 5}}
                if msg:
                    answer["interaction"]["response_message_id"] = msg["id"]
                    answer["resource"] = {"type": data["type"], "message": msg}
                return 200, answer
            case ["POST" | "PATCH", "webhooks", _, token, *rest]:
                msg = self.keep(data, self.origin.get(token) if rest else None)
                self.replies.setdefault(token, []).append({"type": "later", "data": data})
                return 200, msg
        raise AssertionError(f"unexpected call {method} {p}")

    async def update(self, uid):
        await self.send("GUILD_MEMBER_UPDATE", {**self.members[uid], "guild_id": str(G)})

    async def leave(self, uid):
        gone = self.members.pop(uid)
        await self.send("GUILD_MEMBER_REMOVE", {"guild_id": str(G), "user": gone["user"]})

    def wire(self):
        return {**self.guild, "roles": list(self.roles.values()), "channels": list(self.channels.values()), "members": list(self.members.values()),
                "member_count": len(self.members), "large": False, "unavailable": False, "threads": [], "presences": [], "voice_states": [], "stage_instances": [],
                "guild_scheduled_events": [], "joined_at": "2026-01-01T00:00:00+00:00"}

    async def gateway(self, request):
        ws = self.ws = web.WebSocketResponse(max_msg_size=0)
        await ws.prepare(request)
        await ws.send_json({"op": 10, "d": {"heartbeat_interval": 40000}, "s": None, "t": None})
        async for m in ws:
            data = json.loads(m.data)
            if data["op"] == 2:
                self.intents = data["d"]["intents"]
                await self.send("READY", {"v": 10, "user": user(BOT, bot=True), "guilds": [{"id": str(G), "unavailable": True}], "session_id": "s",
                                          "resume_gateway_url": f"ws://127.0.0.1:{self.port}/ws/", "application": {"id": str(BOT), "flags": 0}})
                await self.send("GUILD_CREATE", self.wire())
                self.ready.set()
            elif data["op"] == 1:
                await ws.send_json({"op": 11, "d": None, "s": None, "t": None})
        return ws

    async def send(self, name, data):
        self.seq += 1
        await self.ws.send_json({"op": 0, "t": name, "s": self.seq, "d": data})

    # What people do

    async def join(self, uid, joined_days=0):
        m = self.member(uid, joined_days=joined_days)
        await self.send("GUILD_MEMBER_ADD", {**m, "guild_id": str(G)})
        await asyncio.sleep(0.02)

    async def say(self, uid, channel, text="", files=()):
        msg = self.keep({"content": text, "channel_id": str(self.id(channel))})
        msg.update(author=self.members[uid]["user"], attachments=[{"id": str(next(ids)), "filename": f, "size": 1, "url": "http://x/" + f, "proxy_url": "http://x/" + f} for f in files])
        await self.send("MESSAGE_CREATE", {**msg, "guild_id": str(G), "member": {k: v for k, v in self.members[uid].items() if k != "user"}})
        await asyncio.sleep(0.02)
        return msg

    def id(self, channel):
        return next(i for i, c in self.channels.items() if c["name"] == channel)

    def inside(self, channel):
        return [m for m in self.messages.values() if m["channel_id"] == str(self.id(channel))]

    async def interact(self, uid, kind, data, message=None):
        token = f"tok{next(ids)}"
        if message:
            self.origin[token] = message["id"]
        perms = str(self.bot.get_guild(G).get_member(uid).guild_permissions.value)
        d = {"id": str(next(ids)), "application_id": str(BOT), "type": kind, "token": token, "version": 1, "data": data, "guild_id": str(G), "guild": {"id": str(G), "features": [], "locale": "en-US"},
             "channel_id": "80", "channel": {"id": "80", "type": 0, "name": "x", "guild_id": str(G), "position": 0, "permissions": perms}, "member": {**self.members[uid], "permissions": perms},
             "locale": "en-US", "app_permissions": perms, "entitlements": [], "authorizing_integration_owners": {}, "context": 0, "attachment_size_limit": 8_000_000}
        if message:
            d["message"] = message
        await self.send("INTERACTION_CREATE", d)
        last = -1
        for _ in range(300):
            await asyncio.sleep(0.02)
            got = self.replies.get(token, [])
            done = got and (got[-1]["type"] in (4, 9, "later"))
            if done and len(self.log) == last:
                break
            last = len(self.log)
        assert got, f"no answer to {data}"
        return got[-1]["data"], self.messages.get(self.origin.get(token)) or list(self.messages.values())[-1]

    async def command(self, uid, name, sub=None, /, **options):
        cmd = next(c for c in self.commands if c["name"] == name)
        kinds = {bool: 5, int: 4, str: 3}
        opts, resolved = [], {}
        for k, v in options.items():
            if k == "member":
                opts.append({"name": k, "type": 6, "value": str(v)})
                m = self.members[v]
                resolved = {"users": {str(v): m["user"]}, "members": {str(v): {**{a: b for a, b in m.items() if a != "user"}, "permissions": "0"}}}
            else:
                opts.append({"name": k, "type": kinds[type(v)], "value": v})
        if sub:
            opts = [{"name": sub, "type": 1, "options": opts}]
        return await self.interact(uid, 2, {"id": cmd["id"], "name": name, "type": 1, "options": opts, "resolved": resolved})

    async def press(self, uid, message, label):
        b = next(b for row in message["components"] for b in row["components"] if b.get("label") == label)
        return await self.interact(uid, 3, {"component_type": 2, "custom_id": b["custom_id"]}, message)

    async def enter(self, uid, *games):
        """Presses the button in #welcome and picks games. Returns the bot's last words."""
        said, menu = await self.press(uid, self.inside("welcome")[-1], "Agree and pick games")
        if not menu["components"] or menu["components"][0]["components"][0]["type"] != 3:
            return said["content"]
        select = menu["components"][0]["components"][0]
        values = [o["value"] for o in select["options"] if o["label"] in games]
        said, _ = await self.interact(uid, 3, {"component_type": 3, "custom_id": select["custom_id"], "values": values}, menu)
        return said["content"]


@pytest.fixture
async def world(monkeypatch):
    fake = FakeDiscord()
    await fake.start()
    monkeypatch.setattr(discord.http.Route, "BASE", f"http://127.0.0.1:{fake.port}")
    monkeypatch.setattr(discord.gateway.DiscordWebSocket, "DEFAULT_GATEWAY", yarl.URL(f"ws://127.0.0.1:{fake.port}/ws/"))
    fake.bot = bot = Doorkeeper(Store())
    errors = []
    monkeypatch.setattr("doorkeeper.door.log.error", lambda *a, **k: errors.append((a, k)))
    monkeypatch.setattr("doorkeeper.bot.log.exception", lambda *a, **k: errors.append((a, k)))
    task = asyncio.create_task(bot.start("a.b.c"))
    await asyncio.wait_for(fake.ready.wait(), 4)
    await asyncio.wait_for(bot.wait_until_ready(), 8)
    yield fake
    await bot.close()
    await asyncio.gather(task, return_exceptions=True)
    await fake.runner.cleanup()
    assert not errors


@pytest.fixture
async def server(world):
    _, plan = await world.command(OWNER, "setup")
    said, _ = await world.press(OWNER, plan, "Set it up")
    assert "Your server is ready" in said["content"] and "⚠️" not in said["content"], said["content"]
    return world


def sees(fake, uid):
    guild = fake.bot.get_guild(G)
    return {c.name for c in guild.channels if not isinstance(c, discord.CategoryChannel) and c.permissions_for(guild.get_member(uid)).view_channel}


def writes(fake, uid):
    guild = fake.bot.get_guild(G)
    return {c.name for c in guild.text_channels if c.permissions_for(guild.get_member(uid)).view_channel and c.permissions_for(guild.get_member(uid)).send_messages}


HUBRIS = {"hubris-downloads", "hubris-bugs", "hubris-balance", "hubris-find-a-match", "Hubris match"}
TOWN = {"welcome", "announcements", "general", "clips-and-art", "Hangout", "old-chat", "do-not-post-here"}


async def test_permissions(server):
    new, tester, mod = flake(400), flake(400), flake(900)
    for uid in (new, tester, mod):
        await server.join(uid)
    assert sees(server, new) == {"welcome", "do-not-post-here"}
    assert writes(server, new) == {"do-not-post-here"}

    assert "You're in" in await server.enter(tester, "Hubris")
    assert sees(server, tester) == TOWN | HUBRIS
    assert writes(server, tester) == {"general", "clips-and-art", "old-chat", "do-not-post-here", "hubris-bugs", "hubris-balance", "hubris-find-a-match"}
    p = server.bot.get_guild(G).get_member(tester).guild_permissions
    assert not (p.mention_everyone or p.manage_messages or p.kick_members)

    staff = next(i for i, r in server.roles.items() if r["name"] == "Moderator")
    server.members[mod]["roles"] = [str(staff)]
    await server.update(mod)
    await asyncio.sleep(0.05)
    assert sees(server, mod) == {c["name"] for c in server.channels.values() if c["type"] != 4}
    assert {"announcements", "hubris-downloads", "review"} <= writes(server, mod)
    assert sees(server, BOT) == sees(server, mod)
    assert len(server.rules) == 4 and server.guild["verification_level"] == 2


async def test_setup_again_changes_nothing_and_repairs(server):
    before = json.dumps([server.roles, server.channels], sort_keys=True)
    _, plan = await server.command(OWNER, "setup")
    said, _ = await server.press(OWNER, plan, "Set it up")
    assert "Nothing was missing" in said["content"]
    assert json.dumps([server.roles, server.channels], sort_keys=True) == before
    assert len(server.inside("welcome")) == 1 and len(server.rules) == 4

    server.bot.store.db.execute("DELETE FROM things")  # the my-files folder was lost
    server.bot.store.db.execute("DELETE FROM games")
    _, plan = await server.command(OWNER, "setup")
    await server.press(OWNER, plan, "Set it up")
    names = [c["name"] for c in server.channels.values()]
    assert len(names) == len(set(names)) and len(server.roles) == 6


async def test_changing_games(server):
    tester = flake(400)
    await server.join(tester)
    await server.enter(tester, "Hubris")
    await server.enter(tester, "Agon")
    assert "agon-bugs" in sees(server, tester) and "hubris-bugs" not in sees(server, tester)

    said, _ = await server.command(OWNER, "game", "add", name="Votive Hearts", description="A dating sim")
    assert "on the list" in said["content"]
    assert "Votive Hearts" in json.dumps(server.inside("welcome")[-1]["embeds"])
    await server.enter(tester, "Agon", "Votive Hearts")
    assert {"agon-bugs", "votive-hearts-bugs"} <= writes(server, tester)

    await server.command(OWNER, "game", "close", name="Agon")
    assert "Agon" not in json.dumps(server.inside("welcome")[-1]["embeds"])
    assert "agon-bugs" in sees(server, tester) and "agon-bugs" not in writes(server, tester)
    await server.command(OWNER, "game", "add", name="agon", description="Back again")
    assert "agon-bugs" in writes(server, tester) and "agon-downloads" not in writes(server, tester)

    await server.command(OWNER, "game", "rename", name="Hubris", new_name="Hubris Arena")
    assert "hubris-arena-find-a-match" in {c["name"] for c in server.channels.values()}
    said, _ = await server.command(OWNER, "game", "rename", name="Agon", new_name="Hubris Arena")
    assert "taken" in said["content"]


async def test_young_account_waits_then_is_let_in(server):
    young, tester = flake(1), flake(400)
    await server.join(young)
    await server.join(tester)
    assert "moderator needs to check" in await server.enter(young, "Agon")
    assert sees(server, young) == {"welcome", "do-not-post-here"}
    card = server.inside("review")[-1]
    assert "days old" in card["embeds"][0]["description"] and card["content"].startswith("<@&")
    said, _ = await server.press(tester, card, "Let in")
    assert "Only moderators" in said["content"]
    await server.press(OWNER, card, "Let in")
    assert "agon-bugs" in sees(server, young)
    assert not server.messages[card["id"]]["components"]
    assert "You're in" in await server.enter(young, "Hubris")


async def test_hacked_account_is_held_and_cleaned(server):
    uid = flake(900)
    await server.join(uid, joined_days=60)
    await server.enter(uid, "Hubris")
    for where in ("general", "clips-and-art", "hubris-bugs", "hubris-balance"):
        await server.say(uid, where, "Bro", ["1.png", "2.png"])
    await asyncio.sleep(0.3)
    assert server.members[uid]["communication_disabled_until"]
    assert not any(m["author"]["id"] == str(uid) for m in server.messages.values())
    assert len(server.inside("review")) == 1
    await server.press(OWNER, server.inside("review")[-1], "Let in")
    assert not server.members[uid]["communication_disabled_until"]


async def test_trap_and_coming_back(server):
    uid = flake(900)
    await server.join(uid)
    await asyncio.gather(server.say(uid, "do-not-post-here", "hi"), server.say(uid, "do-not-post-here", "hi"))
    await asyncio.sleep(0.3)
    assert uid not in server.members and not server.bans
    assert len(server.dms) == 1 and "trap" in server.dms[0]
    assert len(server.inside("do-not-post-here")) == 1
    await server.join(uid)
    assert "moderator needs to check" in await server.enter(uid, "Hubris")
    await server.press(OWNER, server.inside("review")[-1], "Ban")
    assert uid in server.bans

    other = flake(900)
    await server.join(other)
    await server.command(OWNER, "settings", remove_automatically=False)
    await server.say(other, "do-not-post-here", "hi")
    await asyncio.sleep(0.2)
    assert other in server.members and server.members[other]["communication_disabled_until"]
    await server.say(OWNER, "do-not-post-here", "staff may")
    assert OWNER in server.members


async def test_scam_link_file_and_edit(server):
    a, b, c = flake(900), flake(900), flake(900)
    for uid in (a, b, c):
        await server.join(uid)
        await server.enter(uid, "Hubris")
    await server.say(a, "general", "free nitro https://dlscord.com/x")
    await server.say(b, "general", "try my game", ["game.exe"])
    m = await server.say(c, "general", "hello")
    await server.send("MESSAGE_UPDATE", {**m, "content": "free nitro https://dlscord.com/x", "guild_id": str(G)})
    await asyncio.sleep(0.3)
    held = {u for u in (a, b, c) if server.members[u].get("communication_disabled_until")}
    assert held == {a, c}
    assert not [m for m in server.inside("general") if m["author"]["id"] in map(str, (a, b, c))]


async def test_sweep_check_lockdown_report(server):
    server.bot.store.set(G, "setup_at", int(time.time()) - 20 * 86400)
    idle, tester = flake(900), flake(900)
    await server.join(idle)
    await server.join(tester)
    await server.enter(tester, "Hubris")
    said, _ = await server.command(OWNER, "sweep")
    assert "Nobody" in said["content"]
    for uid in (idle, tester):
        server.members[uid]["joined_at"] = "2026-01-01T00:00:00+00:00"
        await server.send("GUILD_MEMBER_REMOVE", {"guild_id": str(G), "user": server.members[uid]["user"]})
        await server.send("GUILD_MEMBER_ADD", {**server.members[uid], "guild_id": str(G)})
    said, listed = await server.command(OWNER, "sweep")
    assert "1 accounts" in said["content"]
    await server.press(OWNER, listed, "Remove them all")
    assert idle not in server.members and tester in server.members

    _, card = await server.command(OWNER, "check", member=tester)
    await server.press(OWNER, card, "Hold")
    assert server.members[tester]["communication_disabled_until"]
    _, card = await server.command(OWNER, "check", member=BOT)
    assert not card["components"]

    await server.command(OWNER, "lockdown", on=True)
    late = flake(900)
    await server.join(late)
    assert "moderator needs to check" in await server.enter(late, "Hubris")

    m = await server.say(OWNER, "general", "hm")
    cmd = next(c for c in server.commands if c["type"] == 3)
    data = {"id": cmd["id"], "name": cmd["name"], "type": 3, "target_id": m["id"], "resolved": {"messages": {m["id"]: m}}}
    await server.interact(tester, 2, data)
    assert server.inside("review")[-1]["embeds"][0]["title"] == "Reported message"


async def test_welcome_text_can_change(server):
    form, _ = await server.command(OWNER, "welcome")
    box = form["components"][0]["component"]
    assert "House rules" in box["value"]
    rows = [{"type": 18, "id": 1, "component": {"type": 4, "id": 2, "custom_id": box["custom_id"], "value": "Be nice."}}]
    await server.interact(OWNER, 5, {"custom_id": form["custom_id"], "components": rows})
    assert server.inside("welcome")[-1]["embeds"][0]["description"] == "Be nice."
