--!strict
-- Planting, growing, harvesting and mutations.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Gear = require(Shared.Gear)
local Layout = require(Shared.Layout)
local Mutations = require(Shared.Mutations)
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Types = require(Shared.Types)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Gardens = {}

local REACH = 45 -- how far from the middle of the garden you may stand and still work in it
local GRACE = 1.5 -- seconds of forgiveness for lag when picking

local function inGarden(session: Session): boolean
	return Sessions.near(session.player, Layout.plot(session.plot).Position, REACH)
end

local function validCell(session: Session, cell: any): boolean
	return type(cell) == "number" and cell % 1 == 0 and cell >= 1 and cell <= session.profile.rows * Rules.COLS
end

function Gardens.view(session: Session): { [string]: any }
	return {
		owner = session.player.UserId,
		name = session.player.DisplayName,
		rows = session.profile.rows,
		plants = session.profile.plants,
		fountains = session.profile.fountains,
		beasts = session.profile.beasts,
		acolytes = Sessions.acolytes(session),
		golden = session.passes.patron == true,
	}
end

function Gardens.sendAll(session: Session)
	Net.tell:FireAllClients("garden", session.plot, Gardens.view(session))
end

local function sendPlant(session: Session, cell: number)
	Net.tell:FireAllClients("plant", session.plot, cell, session.profile.plants[tostring(cell)])
end

local function sizeBonus(session: Session, cell: number): number
	local bonus = 0
	local col, row = Rules.colRow(cell)
	for _, fountain in session.profile.fountains do
		local gear = Gear.byId[fountain.k]
		local otherCol, otherRow = Rules.colRow(fountain.cell)
		if gear and math.max(math.abs(col - otherCol), math.abs(row - otherRow)) <= (gear.reach or 0) then
			bonus = math.max(bonus, gear.size or 0)
		end
	end
	return bonus
end

function Gardens.plant(session: Session, cell: any, cropId: any): boolean
	local profile = session.profile
	if not validCell(session, cell) or type(cropId) ~= "string" or not Crops.byId[cropId] then
		return false
	end
	if (profile.seeds[cropId] or 0) < 1 or profile.plants[tostring(cell)] or not inGarden(session) then
		return false
	end
	local left = profile.seeds[cropId] - 1
	profile.seeds[cropId] = if left > 0 then left else nil
	profile.plants[tostring(cell)] =
		Rules.newPlant(cropId, Sessions.now(), Sessions.rng, sizeBonus(session, cell), Sessions.perk(session, "gild"))
	Sessions.touch(session, "seeds")
	Sessions.count(session, "planted")
	Sessions.advance(session, "plant")
	sendPlant(session, cell)
	return true
end

function Gardens.dig(session: Session, cell: any)
	if not validCell(session, cell) or not inGarden(session) then
		return
	end
	local key = tostring(cell)
	if session.profile.plants[key] then
		session.profile.plants[key] = nil
		sendPlant(session, cell)
	end
end

local function pick(session: Session, cell: number, index: number, byAcolyte: boolean): Types.Item?
	local profile = session.profile
	local key = tostring(cell)
	local plant = profile.plants[key]
	local fruit = plant and plant.f[index]
	local now = Sessions.now()
	if not fruit or fruit.r > now + GRACE or #profile.bag >= Sessions.bagSize(session) then
		return nil
	end
	local crop = Crops.byId[plant.c]
	local item: Types.Item = { id = Sessions.id(session), c = plant.c, s = fruit.s, m = fruit.m }
	table.insert(profile.bag, item)
	if crop.regrow then
		plant.f[index] = Rules.newFruit(plant.c, now, Sessions.rng, sizeBonus(session, cell), Sessions.perk(session, "gild"))
	else
		profile.plants[key] = nil
		if Sessions.rng() < Sessions.perk(session, "keep") then
			profile.seeds[plant.c] = (profile.seeds[plant.c] or 0) + 1
			Sessions.touch(session, "seeds")
		end
	end

	local value = Rules.value(item.c, item.s, item.m)
	if not profile.found[item.c] then
		Sessions.toast(session.player, `New in your codex: {crop.name}`, "good")
	end
	if value > (profile.found[item.c] or 0) then
		profile.found[item.c] = value
		Sessions.touch(session, "found")
	end
	for _, id in item.m do
		if not profile.foundMut[id] then
			profile.foundMut[id] = true
			Sessions.touch(session, "foundMut")
			Sessions.toast(session.player, `New mutation: {Mutations.byId[id].name}`, "good")
		end
	end
	Sessions.touch(session, "bag")
	Sessions.count(session, "harvested")
	Sessions.advance(session, "harvest")
	sendPlant(session, cell)
	Net.tell:FireClient(session.player, "picked", session.plot, cell, item, byAcolyte)
	return item
end

function Gardens.harvest(session: Session, cell: any, index: any)
	if not validCell(session, cell) or type(index) ~= "number" or not inGarden(session) then
		return
	end
	if #session.profile.bag >= Sessions.bagSize(session) then
		Sessions.toast(session.player, "Your bag is full. Sell or offer something first.", "bad")
		return
	end
	pick(session, cell, index, false)
end

function Gardens.useGear(session: Session, gearId: any, cell: any)
	local profile = session.profile
	local gear = type(gearId) == "string" and Gear.byId[gearId]
	if not gear or (profile.gear[gearId] or 0) < 1 or not validCell(session, cell) or not inGarden(session) then
		return
	end
	local now = Sessions.now()
	if gear.skip then
		local plant = profile.plants[tostring(cell)]
		if not plant then
			Sessions.toast(session.player, "Nothing is planted there.", "bad")
			return
		end
		local growing = plant.r > now
		for _, fruit in plant.f do
			growing = growing or fruit.r > now
		end
		if not growing then
			Sessions.toast(session.player, "That one is already ripe.", "bad")
			return
		end
		Rules.hurry(plant, gear.skip, now)
		sendPlant(session, cell)
		Net.tell:FireAllClients("splash", session.plot, cell)
	else
		for _, fountain in profile.fountains do
			if fountain.cell == cell then
				Sessions.toast(session.player, "A fountain is already running there.", "bad")
				return
			end
		end
		table.insert(profile.fountains, { k = gear.id, cell = cell, ends = now + (gear.seconds or 0) })
		Net.tell:FireAllClients("fountains", session.plot, profile.fountains)
	end
	local left = profile.gear[gearId] - 1
	profile.gear[gearId] = if left > 0 then left else nil
	Sessions.touch(session, "gear")
end

-- Move a whole garden forward in time.
function Gardens.skip(session: Session, seconds: number)
	local moved = {}
	for key, plant in session.profile.plants do
		Rules.hurry(plant, seconds, Sessions.now())
		table.insert(moved, { tonumber(key) :: number, seconds })
	end
	if #moved > 0 then
		Net.tell:FireAllClients("hurry", session.plot, moved)
	end
end

-- Called every few seconds. growth is the extra speed the sky gives everyone.
function Gardens.grow(seconds: number, growth: number)
	local now = Sessions.now()
	for _, session in Sessions.all() do
		local profile = session.profile
		local running = {}
		for _, fountain in profile.fountains do
			if fountain.ends > now then
				table.insert(running, fountain)
			end
		end
		if #running ~= #profile.fountains then
			profile.fountains = running
			Net.tell:FireAllClients("fountains", session.plot, running)
		end

		local everywhere = growth + Sessions.perk(session, "growth")
		local moved = {}
		for key, plant in profile.plants do
			local cell = tonumber(key) :: number
			local col, row = Rules.colRow(cell)
			local speed = everywhere
			local best = 0
			for _, fountain in running do
				local gear = Gear.byId[fountain.k]
				local otherCol, otherRow = Rules.colRow(fountain.cell)
				if gear and math.max(math.abs(col - otherCol), math.abs(row - otherRow)) <= (gear.reach or 0) then
					best = math.max(best, gear.speed or 0)
				end
			end
			speed += best
			if speed > 0 then
				local skip = math.floor(speed * seconds * 100 + 0.5) / 100
				Rules.hurry(plant, skip, now)
				table.insert(moved, { cell, skip })
			end
		end
		if #moved > 0 then
			Net.tell:FireAllClients("hurry", session.plot, moved)
		end
	end
end

-- Give one mutation a chance to land on every fruit in a garden.
function Gardens.mutate(session: Session, id: string, chance: number)
	if chance <= 0 then
		return
	end
	local now = Sessions.now()
	for key, plant in session.profile.plants do
		local changed = false
		for _, fruit in plant.f do
			-- Only fruit you can already see.
			if fruit.b <= now and Rules.progress(fruit.b, fruit.r, now) >= 0.25 and Sessions.rng() < chance then
				changed = Rules.addMutation(fruit, id) or changed
			end
		end
		if changed then
			local cell = tonumber(key) :: number
			sendPlant(session, cell)
			Net.tell:FireAllClients("mutated", session.plot, cell, id)
		end
	end
end

-- Acolytes pick ripe fruit for their keeper.
function Gardens.acolytes(session: Session, seconds: number)
	local profile = session.profile
	local acolytes = Sessions.acolytes(session)
	if acolytes < 1 then
		return
	end
	session.acolyteClock += seconds * acolytes
	if session.acolyteClock < Rules.ACOLYTE_SECONDS then
		return
	end
	session.acolyteClock = 0
	if #profile.bag >= Sessions.bagSize(session) then
		return
	end
	local now = Sessions.now()
	local oldest, bestCell, bestIndex = math.huge, nil, nil
	for key, plant in profile.plants do
		-- They leave single-harvest crops alone, because those need replanting.
		if Crops.byId[plant.c] and Crops.byId[plant.c].regrow then
			for index, fruit in plant.f do
				if fruit.r <= now and fruit.r < oldest then
					oldest, bestCell, bestIndex = fruit.r, tonumber(key), index
				end
			end
		end
	end
	if bestCell and bestIndex then
		pick(session, bestCell, bestIndex, true)
	end
end

return Gardens
