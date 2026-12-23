--!strict
-- Buying, selling and improving the garden.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Format = require(Shared.Format)
local Gear = require(Shared.Gear)
local Layout = require(Shared.Layout)
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Types = require(Shared.Types)
local Gardens = require(script.Parent.Gardens)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Market = {}

Market.slot = 0
Market.seeds = {} :: { [string]: number }
Market.gear = {} :: { [string]: number }

-- Every server rolls the same stock for the same five minutes, so friends on
-- different servers see the same stall and hopping servers gains nothing.
function Market.restock(now: number): boolean
	local slot = math.floor(now / Rules.RESTOCK)
	if slot == Market.slot then
		return false
	end
	Market.slot = slot
	local random = Random.new(slot)
	local function rng(): number
		return random:NextNumber()
	end
	Market.seeds = Rules.rollStock(Crops.list, rng)
	Market.gear = Rules.rollStock(Gear.list, rng)
	Net.tell:FireAllClients("stock", Market.view())
	return true
end

function Market.view(): { [string]: any }
	return { slot = Market.slot, seeds = Market.seeds, gear = Market.gear, next = (Market.slot + 1) * Rules.RESTOCK }
end

local function bought(session: Session): Types.Bought
	local mine = session.profile.bought
	if mine.slot ~= Market.slot then
		mine = { slot = Market.slot, seeds = {}, gear = {} }
		session.profile.bought = mine
		Sessions.touch(session, "bought")
	end
	return mine
end

local function buy(session: Session, shelf: string, entry: any, stock: { [string]: number }, count: any): number
	local mine = (bought(session) :: any)[shelf]
	if type(count) ~= "number" or count ~= count or count < 1 then
		return 0
	end
	local left = (stock[entry.id] or 0) - (mine[entry.id] or 0)
	count = math.min(math.floor(count), left, math.floor(session.profile.coins / entry.cost))
	if left < 1 then
		Sessions.toast(session.player, `{entry.name} is sold out. Wait for the next delivery.`, "bad")
		return 0
	elseif count < 1 then
		Sessions.toast(session.player, `You need {Format.number(entry.cost)} drachmae for that.`, "bad")
		return 0
	end
	mine[entry.id] = (mine[entry.id] or 0) + count
	Sessions.addCoins(session, -count * entry.cost)
	Sessions.touch(session, "bought")
	return count
end

function Market.buySeed(session: Session, id: any, count: any)
	local crop = type(id) == "string" and Crops.byId[id]
	if not crop then
		return
	end
	local got = buy(session, "seeds", crop, Market.seeds, count)
	if got > 0 then
		local seeds = session.profile.seeds
		seeds[crop.id] = (seeds[crop.id] or 0) + got
		Sessions.touch(session, "seeds")
		Sessions.advance(session, "buy")
	end
end

function Market.buyGear(session: Session, id: any, count: any)
	local gear = type(id) == "string" and Gear.byId[id]
	if not gear then
		return
	end
	local got = buy(session, "gear", gear, Market.gear, count)
	if got > 0 then
		local owned = session.profile.gear
		owned[gear.id] = (owned[gear.id] or 0) + got
		Sessions.touch(session, "gear")
	end
end

local function atStall(session: Session, id: string): boolean
	for index, stall in Layout.stalls do
		if stall.id == id then
			return Sessions.near(session.player, Layout.stall(index).Position, 24)
		end
	end
	return false
end

-- which is nil for everything, or a list of item ids. Favourites are never sold in bulk.
function Market.sell(session: Session, which: any)
	if not session.passes.sandals and not atStall(session, "sell") then
		Sessions.toast(session.player, "Take your crops to Hermes's Market to sell them.", "bad")
		return
	end
	local chosen: { [number]: boolean }? = nil
	if type(which) == "table" then
		chosen = {}
		for _, id in which do
			if type(id) == "number" then
				(chosen :: any)[id] = true
			end
		end
	end
	local profile = session.profile
	local bonus = Sessions.perk(session, "sell") + Sessions.passBonus(session, "sell")
	local keep, total, count = {}, 0, 0
	for _, item in profile.bag do
		if not item.fav and (not chosen or chosen[item.id]) then
			total += Rules.sellBonus(Rules.value(item.c, item.s, item.m), bonus)
			count += 1
		else
			table.insert(keep, item)
		end
	end
	if count == 0 then
		Sessions.toast(session.player, "You have nothing to sell yet.", "bad")
		return
	end
	profile.bag = keep
	Sessions.addCoins(session, total)
	Sessions.count(session, "sold", count)
	Sessions.touch(session, "bag")
	Sessions.advance(session, "sell")
	Net.tell:FireClient(session.player, "sold", count, total)
end

function Market.favourite(session: Session, id: any)
	for _, item in session.profile.bag do
		if item.id == id then
			item.fav = if item.fav then nil else true
			Sessions.touch(session, "bag")
			return
		end
	end
end

function Market.upgrade(session: Session, what: any)
	local profile = session.profile
	local cost: number?
	if what == "rows" then
		cost = Rules.rowCost(profile.rows)
	elseif what == "bag" then
		cost = Rules.bagCost(profile.bagSize)
	elseif what == "acolyte" then
		cost = Rules.acolyteCost(profile.acolytes)
	end
	if not cost then
		return
	end
	if profile.coins < cost then
		Sessions.toast(session.player, `You need {Format.number(cost)} drachmae for that.`, "bad")
		return
	end
	Sessions.addCoins(session, -cost)
	if what == "rows" then
		profile.rows += 1
		Sessions.touch(session, "rows")
		Sessions.toast(session.player, "Six new beds are ready to plant.", "good")
	elseif what == "bag" then
		profile.bagSize += 40
		Sessions.touch(session, "bagSize")
		Sessions.toast(session.player, `Your bag now holds {Sessions.bagSize(session)} crops.`, "good")
	else
		profile.acolytes += 1
		Sessions.touch(session, "acolytes")
		Sessions.toast(session.player, "An Acolyte has joined your garden.", "good")
	end
	Gardens.sendAll(session)
end

return Market
