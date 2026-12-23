"""Runs every command against a stand-in for Discord that checks its limits."""
import itertools
import random
from types import SimpleNamespace

import discord
import pytest

from votive import game as g
from votive.boss import STRIKE_WAIT
from votive.bot import Votive, invite_link
from votive.contest import Climb
from votive.dueling import ContestView
from votive.game import Game, GameError, Pull

pytestmark = pytest.mark.asyncio
ids = itertools.count(1000)


class Person(SimpleNamespace):
    def __init__(self, uid, bot=False):
        super().__init__(id=uid, bot=bot, display_name=f"Player {uid}", mention=f"<@{uid}>",
                         display_avatar=SimpleNamespace(url="https://cdn.discordapp.com/x.png"))


def check(content=None, embed=None, view=None, file=None, attachments=(), **kw):
    assert content or embed or view is not None or file
    assert len(content or "") <= 2000
    if embed:
        assert len(embed) <= 6000 and len(embed.title or "") <= 256 and len(embed.description or "") <= 4096
        assert all(0 < len(f.value) <= 1024 and 0 < len(f.name) <= 256 for f in embed.fields)
    if view is not None and view is not discord.utils.MISSING:
        rows = view.to_components()
        assert len(rows) <= 5
        for row in rows:
            for item in row["components"]:
                if item["type"] == 3:
                    assert 1 <= len(item["options"]) <= 25
                    continue
                assert item.get("label") and len(item["label"]) <= 80
    for f in [file, *attachments]:
        if f:
            assert 1000 < len(f.fp.getvalue()) < 8_000_000


class Message:
    def __init__(self, **kw):
        self.edits = []
        self.sent = kw

    async def edit(self, **kw):
        check(**{"content": "same", **kw})
        self.edits.append(kw)


class Interaction:
    def __init__(self, bot, user, message=None):
        self.client, self.user, self.guild_id, self.guild = bot, user, 77, None
        self.sent, self.message, self.data = [], message, {}
        self.done = False
        outer = self

        class Response:
            def is_done(self):
                return outer.done

            async def defer(self, **kw):
                assert not outer.done
                outer.done = True

            async def send_message(self, content=None, **kw):
                await self.defer()
                outer.record(content, kw)

            async def edit_message(self, **kw):
                await self.defer()
                outer.record(kw.pop("content", "same"), kw)
        self.response = Response()
        self.followup = SimpleNamespace(send=self.follow)

    def record(self, content, kw):
        check(content, **kw)
        self.sent.append({"content": content, **kw})
        return Message(content=content, **kw)

    async def follow(self, content=None, **kw):
        assert self.done, "followup before a response"
        return self.record(content, kw)

    async def original_response(self):
        return Message()

    async def edit_original_response(self, content="same", **kw):
        return self.record(content, kw)

    @property
    def last(self):
        """The last answer that is not just quest news."""
        return [s for s in self.sent if not any(w in (s["content"] or "") for w in ("Quest done", "Achievement:"))][-1]


@pytest.fixture
async def bot(clock):
    bot = Votive(Game(rng=random.Random(5), clock=clock))
    await bot.add_cogs()
    yield bot
    await bot.close()


async def run(bot, command, user, **kw):
    cmd = bot.tree.get_command(command)
    ix = Interaction(bot, user)
    if cmd.binding:
        await cmd.callback(cmd.binding, ix, **kw)
    else:
        await cmd.callback(ix, **kw)
    return ix


async def press(bot, view, i, user):
    ix = Interaction(bot, user)
    if await view.interaction_check(ix):
        await view.children[i].callback(ix)
    return ix


def own(bot, uid, *names):
    return [bot.game._mint(uid, Pull(bot.game.cards[n], "plain")) for n in names]


async def test_commands_fit_discord(bot):
    for cmd in bot.tree.get_commands():
        data = cmd.to_dict(bot.tree)
        assert 1 <= len(data["description"]) <= 100, cmd.name
        for opt in data.get("options", []):
            assert 1 <= len(opt["description"]) <= 100
            assert len(opt.get("choices", [])) <= 25
    assert "permissions=" in invite_link(1)


async def test_draw(bot, clock):
    a, b = Person(1), Person(2)
    bot.game.visit(2, 77)
    for c in bot.game.cards.all[:5]:
        bot.game.wish(2, c)
    view = (await run(bot, "draw", a)).last["view"]
    with pytest.raises(GameError):
        await press(bot, view, 0, b)
    assert "takes" in (await press(bot, view, 0, a)).last["content"]
    clock.now += g.FIRST_PICK
    await press(bot, view, 1, b)
    assert len(bot.game.collection(1)) == len(bot.game.collection(2)) == 1


async def test_everyday_commands(bot):
    a, b = Person(1), Person(2)
    await run(bot, "help", a)
    await run(bot, "daily", a)
    await run(bot, "pack", a)
    bot.game._earn(1, 20_000)
    for _ in range(40):
        bot.game.open_pack(1)
    ix = await run(bot, "collection", a)
    view = ix.last["view"]
    await press(bot, view, 2, a)
    assert "someone else" in (await press(bot, view, 2, b)).last["content"]
    for name in ("festival", "sets", "wish", "profile", "top", "offer"):
        await run(bot, name, a)
    greek = discord.app_commands.Choice(name="Greek", value="greek")
    await run(bot, "sets", a, mythology=greek)
    await run(bot, "pack", a, mythology=greek)
    await run(bot, "card", a, name="Zeus")
    await run(bot, "card", b, name="Loki")
    await run(bot, "wish", a, name="Zeus")
    with pytest.raises(GameError):
        await run(bot, "card", a, name="Batman")


async def test_offer_and_ascend(bot):
    a = Person(1)
    keep, *_ = own(bot, 1, "satyr", "satyr", "satyr", "satyr")
    await run(bot, "ascend", a, card=str(keep.id))
    view = (await run(bot, "offer", a)).last["view"]
    await press(bot, view, 0, a)
    assert [c.stars for c in bot.game.collection(1)] == [1]


async def test_gift_and_trade(bot):
    a, b = Person(1), Person(2)
    z, s = own(bot, 1, "zeus", "satyr")
    l, = own(bot, 2, "loki")
    await run(bot, "gift", a, member=b, card=str(s.id))
    await run(bot, "swaps", a, member=b)
    view = (await run(bot, "trade", a, member=b, give="zeus", want=str(l.id))).last["view"]
    with pytest.raises(GameError):
        await press(bot, view, 0, a)
    await press(bot, view, 0, b)
    assert bot.game.copy(z.id).owner == 2 and bot.game.copy(l.id).owner == 1
    with pytest.raises(GameError, match="Player 2 doesn't own"):
        await run(bot, "trade", a, member=b, give="loki", want="ra")


async def test_trial(bot):
    a = Person(1)
    with pytest.raises(GameError):
        await run(bot, "trial", a)
    await run(bot, "team", a, **dict(zip(("first", "second", "third"), [str(c.id) for c in own(bot, 1, "crocodile", "scarab", "zeus")])))
    await run(bot, "team", a)
    before = bot.game.user(1)["obols"]
    view: ContestView = (await run(bot, "trial", a)).last["view"]
    for _ in range(80):
        if not view.children:
            break
        ix = await press(bot, view, 0, a)  # plays a card, or takes the first gift
        view = ix.last["view"]
    assert not view.children and "holds the way" in view.result
    assert bot.game.user(1)["obols"] > before


async def test_stopping_a_climb(bot):
    bot.game.set_team(1, [c.id for c in own(bot, 1, "crocodile", "scarab", "zeus")])
    dueling = bot.get_cog("Dueling")
    view, _ = await dueling.trial_step(Climb(dueling.fighters(1), 1), Person(1))
    view.contest.score = [2, 0]
    view.contest.stats = view.contest.stats[:0]
    await view.end()
    assert len(view.children) == 4
    await press(bot, view, 3, Person(1))
    assert not view.children and bot.game.user(1)["trial"] == 1


async def test_album(bot):
    own(bot, 1, "zeus", "satyr", "satyr")
    ix = await run(bot, "album", Person(1))
    assert "2 of 12 found" in ix.last["embed"].footer.text
    view = ix.last["view"]
    view.pick._values = ["norse"]
    ix = Interaction(bot, Person(1))
    await view.turn(ix)
    assert "Norse" in ix.last["embed"].title


async def test_duel(bot):
    a, b = Person(1), Person(2)
    for uid in (1, 2):
        bot.game.set_team(uid, [c.id for c in own(bot, uid, "crocodile", "scarab", "zeus")])
    ask = (await run(bot, "duel", a, member=b)).last["view"]
    view: ContestView = (await press(bot, ask, 0, b)).last["view"]
    while not view.result:
        hands = [(await press(bot, view, 0, p)).last["view"] for p in (a, b)]
        await press(bot, hands[0], 0, a)
        with pytest.raises(GameError):
            await press(bot, hands[0], 0, a)
        await press(bot, hands[1], -1, b)
    assert view.message.edits
    assert "wins the duel" in view.result or "draw" in view.result


async def test_market_and_titles(bot):
    a, b = Person(1), Person(2)
    cards = own(bot, 1, "zeus", "satyr", "dryad", "harpy", "hoplite", "medusa", "athena")
    for c in cards:
        await run(bot, "sell", a, card=str(c.id), price=700)
    bot.game._earn(2, 1000)
    view = (await run(bot, "market", b)).last["view"]
    ask = (await press(bot, view, 4, b)).last["view"]
    await press(bot, ask, 0, b)
    assert len(bot.game.collection(2)) == 1
    with pytest.raises(GameError):
        await press(bot, ask, 0, b)
    await press(bot, view, 2, b)
    left = bot.game.market(77)[0][0]
    await run(bot, "unsell", a, card=str(left.id))
    await run(bot, "feats", a)
    bot.game.reward_feats(1)
    await run(bot, "title", a, title="primordial")
    assert "Witness" in (await run(bot, "profile", a)).last["embed"].description


async def test_boss_quests_and_reminders(bot, clock):
    a, b = Person(1), Person(2)
    await run(bot, "quests", a)
    assert "message you" in (await run(bot, "remind", a)).last["content"]
    bot.game.set_team(1, [c.id for c in own(bot, 1, "crocodile", "scarab", "zeus")])
    view = (await run(bot, "boss", a)).last["view"]
    assert "strikes" in (await press(bot, view, 0, a)).sent[0]["content"]
    with pytest.raises(GameError, match="resting"):
        await press(bot, view, 0, a)
    with pytest.raises(GameError, match="/team"):
        await press(bot, view, 0, b)
    bot.game.db.execute("UPDATE boss SET hp=1")
    clock.now += STRIKE_WAIT
    ix = await press(bot, view, 0, a)
    assert "has fallen" in ix.sent[0]["embed"].title
    assert ix.last["view"] is None
    await run(bot, "boss", a)


async def test_duel_timeout_favours_whoever_chose(bot):
    for uid in (1, 2):
        bot.game.set_team(uid, [c.id for c in own(bot, uid, "crocodile", "scarab", "zeus")])
    ask = (await run(bot, "duel", Person(1), member=Person(2))).last["view"]
    view = (await press(bot, ask, 0, Person(2))).last["view"]
    view.contest.pick(0, 0)
    await view.on_timeout()
    assert bot.game.user(1)["wins"] == 1 and bot.game.user(2)["losses"] == 1
