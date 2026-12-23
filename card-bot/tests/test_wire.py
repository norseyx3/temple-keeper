"""Runs the real bot against a small imitation of Discord's servers.

Covers what the other tests skip: signing in, registering commands, and the
messages exactly as they go over the network.
"""
import asyncio
import itertools
import json
import random

import discord
import pytest
import yarl
from aiohttp import web

from votive.bot import Votive
from votive.game import Game, Pull

ids = itertools.count(5000)
ME = {"id": "10", "username": "Votive", "discriminator": "0", "avatar": None, "global_name": None, "bot": True}


def answer_json(data):
    # discord.py wants exactly this content type, without a charset
    return web.Response(body=json.dumps(data).encode(), headers={"Content-Type": "application/json"})


def person(uid):
    return {"id": str(uid), "username": f"p{uid}", "discriminator": "0", "avatar": None, "global_name": f"Player {uid}"}


class FakeDiscord:
    def __init__(self):
        self.log = []
        self.commands = []
        self.ws = None
        self.ready = asyncio.Event()
        self.messages = {}

    async def start(self):
        app = web.Application(client_max_size=30_000_000)
        app.router.add_get("/ws/", self.gateway)
        app.router.add_route("*", "/{path:.*}", self.http)
        self.runner = web.AppRunner(app)
        await self.runner.setup()
        site = web.TCPSite(self.runner, "127.0.0.1", 0)
        await site.start()
        self.port = site._server.sockets[0].getsockname()[1]

    async def body(self, request):
        if request.content_type != "multipart/form-data":
            return (await request.json() if request.can_read_body else {}), []
        data, files = {}, []
        async for part in await request.multipart():
            raw = await part.read()
            if part.name == "payload_json":
                data = json.loads(raw)
            else:
                files.append((part.filename, len(raw)))
        return data, files

    def message(self, data, files, mid=None):
        mid = mid or str(next(ids))
        old = self.messages.get(mid, {})
        msg = {"id": mid, "channel_id": "88", "author": ME, "content": "", "timestamp": "2026-01-01T00:00:00+00:00",
               "edited_timestamp": None, "tts": False, "mention_everyone": False, "mentions": [], "mention_roles": [],
               "attachments": [], "embeds": [], "components": [], "pinned": False, "type": 0, "flags": 0, **old}
        if files:
            msg["attachments"] = [{"id": str(next(ids)), "filename": f, "size": n, "url": "http://x/" + f, "proxy_url": "http://x/" + f} for f, n in files]
        for key in ("content", "embeds", "components", "flags"):
            if data.get(key) is not None or key in data:
                msg[key] = data[key] or ([] if key in ("embeds", "components") else "" if key == "content" else 0)
        for e in msg["embeds"]:
            url = e.get("image", {}).get("url", "")
            if url.startswith("attachment://"):
                assert url[13:] in [a["filename"] for a in msg["attachments"]], "picture is not attached"
        self.messages[mid] = msg
        return msg

    async def http(self, request):
        path = "/" + request.match_info["path"]
        data, files = await self.body(request)
        self.log.append((request.method, path, data, files))
        if path == "/users/@me":
            return answer_json(ME)
        if path == "/oauth2/applications/@me":
            return answer_json({"id": "10", "name": "Votive", "icon": None, "description": "", "bot_public": True, "bot_require_code_grant": False,
                                      "verify_key": "x", "owner": person(1), "summary": "", "flags": 0, "team": None})
        if path == "/applications/10/commands":
            self.commands = [{**c, "id": str(next(ids)), "application_id": "10", "version": "1", "default_member_permissions": None} for c in data]
            return answer_json(self.commands)
        if path.startswith("/interactions/"):
            token = path.split("/")[3]
            kind = data["type"]
            msg = None
            if kind == 4:
                msg = self.message(data["data"], files)
            elif kind == 7:
                msg = self.message(data["data"], files, self.origin.get(token))
            elif kind == 6:
                msg = self.messages[self.origin[token]]
            if msg:
                self.origin[token] = msg["id"]
            self.replies.setdefault(token, []).append((data, files))
            answer = {"interaction": {"id": path.split("/")[2], "type": 2, "response_message_loading": kind == 5}}
            if msg:
                answer["interaction"]["response_message_id"] = msg["id"]
                answer["resource"] = {"type": kind, "message": msg}
            return answer_json(answer)
        if path.startswith("/webhooks/10/"):
            parts = path.split("/")
            token = parts[3]
            mid = None
            if len(parts) > 5:
                mid = self.origin[token] if parts[5] == "@original" else parts[5]
            if request.method != "GET":
                msg = self.message(data, files, mid)
                self.replies.setdefault(token, []).append((data, files))
                return answer_json(msg)
            return answer_json(self.messages[mid])
        if path == "/channels/88/messages":
            return answer_json(self.message(data, files))
        raise AssertionError(f"unexpected call {request.method} {path}")

    origin: dict = {}
    replies: dict = {}

    async def gateway(self, request):
        ws = self.ws = web.WebSocketResponse()
        await ws.prepare(request)
        await ws.send_json({"op": 10, "d": {"heartbeat_interval": 40000}, "s": None, "t": None})
        async for m in ws:
            data = json.loads(m.data)
            if data["op"] == 2:
                self.intents = data["d"]["intents"]
                await self.send("READY", {"v": 10, "user": ME, "guilds": [], "session_id": "s", "resume_gateway_url": f"ws://127.0.0.1:{self.port}/ws/", "application": {"id": "10", "flags": 0}})
                self.ready.set()
            elif data["op"] == 1:
                await ws.send_json({"op": 11, "d": None, "s": None, "t": None})
        return ws

    seq = 0

    async def send(self, name, data):
        self.seq += 1
        await self.ws.send_json({"op": 0, "t": name, "s": self.seq, "d": data})

    async def interact(self, uid, kind, data, message=None, wait=0.0):
        token = f"tok{next(ids)}"
        if message:
            self.origin[token] = message["id"]
        d = {"id": str(next(ids)), "application_id": "10", "type": kind, "token": token, "version": 1, "data": data, "guild_id": "77",
             "guild": {"id": "77", "features": [], "locale": "en-US"}, "channel_id": "88",
             "channel": {"id": "88", "type": 0, "name": "cards", "guild_id": "77", "position": 0, "permissions": "2147483647"},
             "member": {"user": person(uid), "roles": [], "joined_at": "2026-01-01T00:00:00+00:00", "deaf": False, "mute": False, "flags": 0, "permissions": "2147483647"},
             "locale": "en-US", "app_permissions": "2147483647", "entitlements": [], "authorizing_integration_owners": {}, "context": 0, "attachment_size_limit": 8_000_000}
        if message:
            d["message"] = message
        await self.send("INTERACTION_CREATE", d)
        need = 1
        for _ in range(400):
            await asyncio.sleep(0.01)
            got = self.replies.get(token, [])
            if got and got[0][0].get("type") in (5, 6):
                need = 2
            if len(got) >= need:
                break
        assert len(self.replies.get(token, [])) >= need, f"no answer to {data}"
        await asyncio.sleep(0.05)
        return self.replies[token], self.messages.get(self.origin.get(token))

    async def command(self, uid, command, member=None, **options):
        cmd = next(c for c in self.commands if c["name"] == command)
        data = {"id": cmd["id"], "name": command, "type": 1, "options": [{"name": k, "type": 3, "value": v} for k, v in options.items()]}
        if member:
            data["options"].insert(0, {"name": "member", "type": 6, "value": str(member)})
            data["resolved"] = {"users": {str(member): person(member)}, "members": {str(member): {"roles": [], "joined_at": None, "flags": 0, "permissions": "0"}}}
        return await self.interact(uid, 2, data)

    async def press(self, uid, message, label):
        for row in message["components"]:
            for b in row["components"]:
                if b["label"].startswith(label) and not b.get("disabled"):
                    return await self.interact(uid, 3, {"component_type": 2, "custom_id": b["custom_id"]}, message)
        raise AssertionError(f"no button {label} in {message['components']}")


@pytest.fixture
async def world(monkeypatch):
    fake = FakeDiscord()
    fake.origin, fake.replies = {}, {}
    await fake.start()
    base = f"http://127.0.0.1:{fake.port}"
    monkeypatch.setattr(discord.http.Route, "BASE", base)
    monkeypatch.setattr(discord.gateway.DiscordWebSocket, "DEFAULT_GATEWAY", yarl.URL(f"ws://127.0.0.1:{fake.port}/ws/"))
    game = Game(rng=random.Random(4))
    bot = Votive(game)
    task = asyncio.create_task(bot.start("a.b.c"))
    await asyncio.wait_for(fake.ready.wait(), 4)
    await asyncio.sleep(0.1)
    fake.bot = bot
    yield fake, game
    await bot.close()
    await asyncio.gather(task, return_exceptions=True)
    await fake.runner.cleanup()


def game_bot(world):
    return world[0].bot


def newest(fake):
    """The last message that is more than a line of quest news."""
    return [m for m in fake.messages.values() if not any(w in m["content"] for w in ("uest", "Achievement:"))][-1]


def give(game, uid, *names):
    return [game._mint(uid, Pull(game.cards[n], "plain")) for n in names]


async def test_a_session(world):
    fake, game = world
    assert {"draw", "pack", "trade", "duel", "trial", "help"} <= {c["name"] for c in fake.commands}
    assert fake.intents == discord.Intents(guilds=True).value, "needs no privileged intents"

    await fake.command(1, "help")
    await fake.command(1, "draw")
    drawn = newest(fake)
    assert drawn["attachments"] and len(drawn["components"][0]["components"]) == 3
    first = drawn["components"][0]["components"][0]["label"]
    replies, _ = await fake.press(1, drawn, first)
    await asyncio.sleep(0.1)
    assert len(game.collection(1)) == 1
    replies, _ = await fake.command(1, "draw")
    assert "draw again" in replies[0][0]["data"]["content"] and replies[0][0]["data"]["flags"] == 64

    await fake.command(1, "daily")
    replies, _ = await fake.command(1, "pack")
    assert "image" in newest(fake)["embeds"][0]
    for name in ("collection", "sets", "profile", "top", "wish", "quests", "remind", "boss", "feats"):
        await fake.command(1, name)
    replies, _ = await fake.command(1, "card", name="Baba Yaga")

    data = {"id": "1", "name": "card", "type": 1, "options": [{"name": "name", "type": 3, "value": "morr", "focused": True}]}
    replies, _ = await fake.interact(1, 4, data)
    assert replies[0][0]["data"]["choices"][0]["value"] == "morrigan"


async def test_old_buttons_get_an_answer(world):
    fake, _ = world
    old = fake.message({"content": "old"}, [])
    replies, _ = await fake.interact(1, 3, {"component_type": 2, "custom_id": "gone"}, old)
    assert "too old" in replies[0][0]["data"]["content"]


async def test_a_wandering_card(world):
    fake, game = world
    game.set_wander(77, 88)
    await game_bot(world).get_cog("Wandering").walk()
    riddle = newest(fake)
    assert riddle["components"][0]["components"][0]["custom_id"] == "votive:name-it"
    replies, _ = await fake.press(1, riddle, "Name it")
    form = replies[0][0]
    assert form["type"] == 9
    box = form["data"]["components"][0]
    box = box.get("component") or box["components"][0]

    async def answer(text):
        row = {"type": 1, "components": [{"type": 4, "custom_id": box["custom_id"], "value": text}]}
        return await fake.interact(1, 5, {"custom_id": form["data"]["custom_id"], "components": [row]}, riddle)
    replies, _ = await answer("nobody")
    assert "isn't it" in replies[0][0]["data"]["content"]
    name = game.cards[game.db.execute("SELECT card FROM wander").fetchone()[0]].name
    await fake.press(1, riddle, "Name it")
    form = fake.replies[list(fake.replies)[-1]][0][0]
    box = form["data"]["components"][0]
    box = box.get("component") or box["components"][0]
    await answer(name)
    assert fake.messages[riddle["id"]]["embeds"][0]["title"] == f"It was {name}"
    assert game.collection(1)[0].card.name == name


async def test_trade_and_duel(world):
    fake, game = world
    z, *a = give(game, 1, "zeus", "crocodile", "scarab")
    l, *b = give(game, 2, "loki", "crocodile", "scarab", "satyr")
    await fake.command(1, "trade", member=2, give=str(z.id), want=str(l.id))
    await fake.press(2, newest(fake), "Accept")
    assert game.copy(z.id).owner == 2

    replies, _ = await fake.command(1, "duel", member=2)
    assert "/team" in replies[0][0]["data"]["content"]
    await fake.command(1, "team", first=str(l.id), second=str(a[0].id), third=str(a[1].id))
    await fake.command(2, "team", first=str(z.id), second=str(b[0].id), third=str(b[1].id))
    await fake.command(1, "duel", member=2)
    ask = newest(fake)
    await fake.press(2, ask, "Accept")
    for _ in range(3):
        board = fake.messages[ask["id"]]
        if not board["components"]:
            break
        for uid in (1, 2):
            await fake.press(uid, fake.messages[ask["id"]], "Choose")
            hand = newest(fake)
            await fake.press(uid, hand, hand["components"][0]["components"][0]["label"])
            await asyncio.sleep(0.05)
    assert not fake.messages[ask["id"]]["components"]
    text = fake.messages[ask["id"]]["embeds"][0]["description"]
    assert "wins the duel" in text or "draw" in text

    await fake.command(1, "boss")
    replies, _ = await fake.press(1, newest(fake), "Strike")
    assert "strikes" in replies[1][0]["content"]

    await fake.command(1, "trial")
    trial = newest(fake)
    while fake.messages[trial["id"]]["components"]:
        t = fake.messages[trial["id"]]
        await fake.press(1, t, t["components"][0]["components"][0]["label"])
    assert "step 1" in fake.messages[trial["id"]]["embeds"][0]["description"] or "holds the way" in fake.messages[trial["id"]]["embeds"][0]["description"]
