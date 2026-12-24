import pytest

from doorkeeper.guard import RAID_JOINS, Post, Watch, judge_arrival, judge_text


@pytest.mark.parametrize("text", [
    "free nitro for everyone https://some-site.xyz/a",
    "[steamcommunity.com/gift/50](https://evil.example/x) grab it",
    "check this https://dlscord.com/gift",
    "https://steamcommunlty.com/trade/1",
    "https://discord-nitro.gift-free.ru/x",
    "https://discord.gifts/abc",
    "@everyone look https://x.example",
    "make $5000 a week, message me on t.me/richguy",
])
def test_scams_are_held(text):
    assert judge_text(text).action == "hold"


@pytest.mark.parametrize("text", [
    "I clipped Thoth's ult here https://www.youtube.com/watch?v=abc",
    "rejoin with https://discord.com/channels/1/2",
    "https://cdn.discordapp.com/attachments/1/2/a.png",
    "https://store.steampowered.com/app/504370/Battlerite/",
    "https://steamdb.info/app/504370",
    "https://discordpy.readthedocs.io/en/stable/",
    "the free gift from the boon felt too strong, steam came out of my ears",
    "is there an airdrop mode?",
    "[my bug report](https://pastebin.com/abc)",
    "https://norse.itch.io/hubris version 0.22",
    "@everyone who wants to play?",
])
def test_normal_talk_is_fine(text):
    assert judge_text(text) is None


def feed(watch, posts, joined=0.0):
    return [watch.look(1, 2, p, joined) for p in posts]


def test_hacked_account_posting_everywhere():
    pics = ("1.png", "2.png", "3.png", "4.png")
    got = feed(Watch(), [Post(100_000 + i, i, "Bro", pics) for i in range(3)])
    assert got[:2] == [None, None] and got[2].action == "hold"


def test_same_thing_right_after_joining_is_removed():
    got = feed(Watch(), [Post(100_000 + i, i, "Bro", ("a.png",)) for i in range(3)], joined=99_000)
    assert got[2].action == "remove"


def test_newcomer_with_three_different_bug_pictures_is_not_removed():
    got = feed(Watch(), [Post(100_000 + 10 * i, i, f"bug {i}", ("a.png",)) for i in range(3)], joined=99_000)
    assert got[2].action == "hold"
    slow = feed(Watch(), [Post(100_000 + 40 * i, i, f"bug {i}", ("a.png",)) for i in range(5)], joined=99_000)
    assert slow == [None] * 5


def test_chatting_in_many_channels_is_fine():
    assert feed(Watch(), [Post(100_000 + 3 * i, i, "hi") for i in range(6)]) == [None] * 6


def test_flood_and_files():
    assert feed(Watch(), [Post(100 + i / 2, 1, "a") for i in range(10)])[-1].action == "quiet"
    assert feed(Watch(), [Post(1, 1, "my game!", ("setup.EXE",))])[0].action == "delete"
    assert feed(Watch(), [Post(1, 1, "log", ("log.txt",))]) == [None]


def test_raid_starts_once_and_ends():
    w = Watch()
    alarms = [w.joined(1, 1000 + i) for i in range(RAID_JOINS + 5)]
    assert alarms.count(True) == 1 and w.raid(1, 1100) and not w.raid(1, 9000)
    slow = Watch()
    assert not any(slow.joined(1, 60 * i) for i in range(50))


def test_arrivals():
    usual = dict(name="hya", account_days=400, min_days=7, spammer=False, state="", closed=False)
    assert judge_arrival(**usual) == ""
    for change in (dict(account_days=2), dict(spammer=True), dict(state="removed"), dict(closed=True), dict(name="Free Nitro bot"), dict(name="Discord Support")):
        assert judge_arrival(**usual | change)
        assert not judge_arrival(**usual | change | dict(state="cleared")) 
