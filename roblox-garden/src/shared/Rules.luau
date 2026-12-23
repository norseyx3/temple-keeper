--!strict
-- The maths of the game. Nothing here touches Roblox services, so it can be tested anywhere.
local Beasts = require(script.Parent.Beasts)
local Crops = require(script.Parent.Crops)
local Mutations = require(script.Parent.Mutations)
local Types = require(script.Parent.Types)

type Rng = () -> number -- returns 0 to 1

local Rules = {}

Rules.COLS = 6
Rules.MAX_ROWS = 8
Rules.START_ROWS = 2
Rules.START_COINS = 40
Rules.START_BAG = 60
Rules.RESTOCK = 300
Rules.MAX_ACOLYTES = 5
Rules.ACOLYTE_SECONDS = 9 -- one acolyte brings in a fruit this often
Rules.ORDERS = 3
Rules.ORDER_SECONDS = 900
Rules.MAX_OFFLINE_FRUIT = 1 -- fruit waits on the plant; it does not pile up

local rowCosts = { 0, 0, 400, 5000, 60000, 600000, 6000000, 50000000 }
local bagCosts = { 1500, 25000, 400000, 6000000 }
local acolyteCosts = { 2000, 30000, 400000, 5000000, 60000000 }

function Rules.rowCost(rows: number): number?
	return rowCosts[rows + 1]
end

function Rules.bagCost(size: number): number?
	return bagCosts[(size - Rules.START_BAG) // 40 + 1]
end

function Rules.acolyteCost(owned: number): number?
	return acolyteCosts[owned + 1]
end

function Rules.mutationMult(mutations: { string }): number
	local total = 1
	for _, id in mutations do
		local mutation = Mutations.byId[id]
		if mutation then
			total += mutation.mult - 1
		end
	end
	return total
end

function Rules.value(cropId: string, size: number, mutations: { string }): number
	local crop = Crops.byId[cropId]
	if not crop then
		return 0
	end
	return math.max(1, math.floor(crop.value * size * size * Rules.mutationMult(mutations) + 0.5))
end

-- Faith is worth more for rarer crops but grows far slower than money does,
-- so a strange Barley is still a decent gift.
function Rules.faith(cropId: string, size: number, mutations: { string }): number
	local crop = Crops.byId[cropId]
	if not crop then
		return 0
	end
	local base = crop.tier * crop.tier
	return math.max(1, math.floor(base * size * math.sqrt(Rules.mutationMult(mutations)) + 0.5))
end

function Rules.rollSize(rng: Rng, bonus: number?): number
	local size = 0.8 + 0.2 * (rng() + rng())
	local luck = rng()
	if luck < 0.004 then
		size *= 2.5 + rng()
	elseif luck < 0.04 then
		size *= 1.4 + rng() * 0.4
	end
	size *= 1 + (bonus or 0)
	return math.floor(size * 100 + 0.5) / 100
end

function Rules.rollQuality(rng: Rng, bonus: number?): string?
	local more = 1 + (bonus or 0)
	local roll = rng()
	for i = #Mutations.list, 1, -1 do
		local mutation = Mutations.list[i]
		if mutation.quality then
			local chance = (mutation.chance or 0) * more
			if roll < chance then
				return mutation.id
			end
			roll -= chance
		end
	end
	return nil
end

function Rules.newFruit(cropId: string, now: number, rng: Rng, sizeBonus: number?, luckBonus: number?, first: number?): Types.Fruit
	local crop = Crops.byId[cropId]
	local wait = crop.grow
	if crop.regrow then
		wait = crop.regrow * (0.75 + rng() * 0.5)
	end
	local mutations = {}
	local quality = Rules.rollQuality(rng, luckBonus)
	if quality then
		table.insert(mutations, quality)
	end
	local start = now + (first or 0)
	return { b = start, r = start + wait, s = Rules.rollSize(rng, sizeBonus), m = mutations }
end

function Rules.newPlant(cropId: string, now: number, rng: Rng, sizeBonus: number?, luckBonus: number?): Types.Plant
	local crop = Crops.byId[cropId]
	local plant: Types.Plant = { c = cropId, b = now, r = now + crop.grow, f = {} }
	for i = 1, crop.fruits do
		plant.f[i] = Rules.newFruit(cropId, now, rng, sizeBonus, luckBonus, if crop.regrow then crop.grow else 0)
	end
	return plant
end

function Rules.progress(from: number, to: number, now: number): number
	if to <= from then
		return 1
	end
	return math.clamp((now - from) / (to - from), 0, 1)
end

-- Move everything on a plant that is still growing closer to ripe.
function Rules.hurry(plant: Types.Plant, seconds: number, now: number)
	if plant.r > now then
		local step = math.min(seconds, plant.r - now)
		plant.b -= step
		plant.r -= step
	end
	for _, fruit in plant.f do
		if fruit.r > now then
			local step = math.min(seconds, fruit.r - now)
			fruit.b -= step
			fruit.r -= step
		end
	end
end

function Rules.addMutation(fruit: Types.Fruit, id: string): boolean
	if table.find(fruit.m, id) then
		return false
	end
	table.insert(fruit.m, id)
	return true
end

function Rules.sellBonus(value: number, bonus: number): number
	return math.floor(value * (1 + bonus) + 0.5)
end

function Rules.level(xp: number): number
	local level = 1
	local need = Beasts.LEVEL_SECONDS
	while xp >= need and level < Beasts.MAX_LEVEL do
		xp -= need
		level += 1
		need += Beasts.LEVEL_SECONDS
	end
	return level
end

function Rules.beastPower(kind: string, xp: number): number
	local beast = Beasts.byId[kind]
	if not beast then
		return 0
	end
	return beast.power + beast.grow * (Rules.level(xp) - 1)
end

function Rules.perk(profile: Types.Profile, perk: string): number
	local total = 0
	for _, owned in profile.beasts do
		local beast = Beasts.byId[owned.k]
		if owned.out and beast and beast.perk == perk then
			total += Rules.beastPower(owned.k, owned.xp)
		end
	end
	return total
end

function Rules.pickWeighted(choices: { { any } }, rng: Rng): string
	local total = 0
	for _, choice in choices do
		total += choice[2]
	end
	local roll = rng() * total
	for _, choice in choices do
		roll -= choice[2]
		if roll < 0 then
			return choice[1]
		end
	end
	return choices[#choices][1]
end

-- What a stall has after a restock: id -> how many.
function Rules.rollStock(list: { any }, rng: Rng): { [string]: number }
	local stock = {}
	for _, entry in list do
		if rng() < entry.stock then
			local low = entry.amount[1]
			local high = entry.amount[2] or low
			stock[entry.id] = low + math.floor(rng() * (high - low + 1))
		else
			stock[entry.id] = 0
		end
	end
	return stock
end

function Rules.cell(col: number, row: number): number
	return (row - 1) * Rules.COLS + col
end

function Rules.colRow(cell: number): (number, number)
	return (cell - 1) % Rules.COLS + 1, (cell - 1) // Rules.COLS + 1
end

local pilgrims = {
	"A pilgrim from Delphi", "A widow from Argos", "A sailor from Rhodes", "Two brothers from Thebes",
	"A potter from Corinth", "A runner from Marathon", "A shepherd from Arcadia", "A poet from Lesbos",
	"A baker from Athens", "A lost Hoplite", "An off-duty Oracle", "A satyr with a list",
}

-- A pilgrim asks for crops the player can already grow, and pays better than the market.
function Rules.newOrder(profile: Types.Profile, id: number, rng: Rng): Types.Order
	local known = {}
	for _, crop in Crops.list do
		if profile.found[crop.id] then
			table.insert(known, crop)
		end
	end
	if #known == 0 then
		table.insert(known, Crops.list[1])
	end
	-- Lean towards the newest crops.
	local from = math.max(1, #known - 4)
	local kinds = if #known >= 3 and rng() < 0.5 then 2 else 1
	local lines = {}
	local worth, tiers = 0, 0
	local used = {}
	for _ = 1, kinds do
		local crop = known[from + math.floor(rng() * (#known - from + 1))]
		if not used[crop.id] then
			used[crop.id] = true
			local count = if crop.regrow then 3 + math.floor(rng() * 5) else 1 + math.floor(rng() * 4)
			table.insert(lines, { c = crop.id, n = count, have = 0 })
			worth += crop.value * count
			tiers += crop.tier * count
		end
	end
	return {
		id = id,
		who = pilgrims[1 + math.floor(rng() * #pilgrims)],
		lines = lines,
		coins = math.floor(worth * (1.8 + rng() * 0.8) + 10),
		faith = 2 + tiers,
	}
end

return Rules
