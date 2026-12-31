--!nocheck
-- lune run tests/shop.luau: saving and paying, against a pretend data store.
local Fake = require("./fake")
Fake.game:GetService("ReplicatedStorage")
local side = Fake.side()
local Shop = side("src/shared/Shop.luau")
Shop.TIERS.dye.product = 111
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
	local got = P.played(me, { won = true, hero = "ra", kills = 3 })
	check("first win of the day", got == 160 and p.laurels == 260)
	check("second win", P.played(me, { won = true, hero = "ra", kills = 1 }) == 60)
	P.leave(me)
	local other = Fake.side()("src/server/Profile.luau", Fake.server:FindFirstChild("Profile"))
	local q = other.load(me)
	check("everything is there on the next server", q.laurels == 320 and q.owned["dye.zeus.1"] and q.wins == 2 and q.heroes.ra[1] == 2)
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
