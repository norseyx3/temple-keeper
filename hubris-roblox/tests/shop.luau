--!nocheck
-- lune run tests/shop.luau: saving and paying, against a pretend data store.
local Fake = require("./fake")
Fake.game:GetService("ReplicatedStorage")
local side = Fake.side()
local Shop = side("src/shared/Shop.luau")
Shop.TIERS.dye.product, Shop.SEASON.product = 111, 222
local P = side("src/server/Profile.luau", Fake.server:FindFirstChild("Profile"))
local bad = 0
local function check(what, ok) if not ok then bad += 1; print("WRONG: " .. what) end end
local me = Fake.me
local Decide = { "PurchaseGranted", "NotProcessedYet" }
local function pay(id, product) return P.receipt({ PlayerId = 1, PurchaseId = id, ProductId = product }).Name end
Fake.run(coroutine.create(function()
	check("nothing granted before the profile is there", pay("a", 111) == Decide[2])
	local p = P.load(me)
	check("loads", p and not p.unsaved)
	check("no buying without laurels", not P.buy(me, "dye.hades.1"))
	p.laurels = 1600
	check("buying with laurels", P.buy(me, "dye.hades.1") and p.laurels == 100 and p.worn.hades == "dye.hades.1")
	check("not twice", not P.buy(me, "dye.hades.1"))
	P.wear(me, "hades", "dye.zeus.1"); check("another champion's dye can't be worn", p.worn.hades == "dye.hades.1")
	P.wear(me, "zeus", "dye.zeus.1"); check("nor one that isn't owned", p.worn.zeus == nil)
	P.mean(me, "dye.zeus.1")
	check("paying in Robux", pay("b", 111) == Decide[1] and p.owned["dye.zeus.1"])
	check("the same receipt again gives nothing more", pay("b", 111) == Decide[1] and (p.tokens.dye or 0) == 0)
	check("paid but not said for what: a token", pay("c", 111) == Decide[1] and p.tokens.dye == 1)
	check("an unknown product is not granted", pay("d", 5) == Decide[2])
	check("the token is spent first", P.buy(me, "dye.ra.1") and p.laurels == 100 and p.tokens.dye == 0)
	local function match(won, dmg, left) return P.played(me, { won = won, hero = "ra", kills = 1, dmg = dmg, heal = 0 }, left) end
	local got, points = match(true, 500)
	check("first win of the day", got == 160 and points == 200 and p.season.points == 200)
	check("two steps up: the free title, not the paid one", p.owned["title.torchbearer"] and not p.owned["title.unbowed"] and p.laurels == 260)
	check("second win", match(true, 500) == 60)
	check("walking out earns nothing", match(false, 500, true) == 0 and p.season.points == 300)
	check("standing about earns nothing", match(false, 0) == 0 and p.season.points == 300 and p.losses == 2)
	check("season things can't be bought", not P.buy(me, "pose.torches") and not P.buy(me, "title.unbowed") and not P.buy(me, "dye.hades.s1"))
	check("paying for the track", pay("s", 222) == Decide[1] and p.season.paid and p.owned["title.unbowed"] and p.owned["dye.hades.s1"] and not p.owned["emote.flip"])
	check("the same receipt again", pay("s", 222) == Decide[1] and p.season.paid)
	P.wear(me, "title", "title.unbowed"); check("a title is worn", p.worn.title == "title.unbowed")
	P.wear(me, "pose", "title.unbowed"); check("not in the wrong place", p.worn.pose == nil)
	P.wear(me, "title", nil); check("and taken off", p.worn.title == nil)
	local before = p.laurels
	p.season.points = 3950
	match(true, 100)
	check("the end of the track", p.season.freeTo == 40 and p.season.paidTo == 40 and p.laurels == before + 60 + 1000)
	for _, r in Shop.SEASON.track do check("everything on it", r.laurels or p.owned[r.item]) end
	match(true, 100); check("nothing twice", p.laurels == before + 120 + 1000)
	p.laurels = 320
	P.leave(me)
	local other = Fake.side()("src/server/Profile.luau", Fake.server:FindFirstChild("Profile"))
	local q = other.load(me)
	check("everything is there on the next server", q.laurels == 320 and q.owned["dye.zeus.1"] and q.wins == 4 and q.season.paid and q.season.paidTo == 40)
	-- two servers at once: the first one's claim holds
	Fake.saved.p1.lock = { who = "somebody", t = 1767000000 + math.floor(Fake.now) }
	check("a server that lost its claim stops saving", other.save(me) == false and q.unsaved)
	Fake.noStore = true
	local r = P.load(me)
	check("no data store: play on, unsaved", r and r.unsaved and pay("e", 111) == Decide[2])
	print(if bad == 0 then "saving and paying: all right" else bad .. " wrong")
end))
for _ = 1, 3000 do Fake.step(1 / 20) end
for e in Fake.errors do print(e) end
