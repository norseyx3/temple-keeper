--!strict
-- What this client knows about the game, kept up to date by the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Store = require(Shared.Store)
local Types = require(Shared.Types)

export type Garden = {
	owner: number,
	name: string,
	rows: number,
	plants: { [string]: Types.Plant },
	fountains: { Types.Fountain },
	beasts: { Types.Beast },
	acolytes: number,
	golden: boolean,
}

local State = {}

State.ready = false
State.plot = 0
State.profile = nil :: any -- Types.Profile once ready
State.gardens = {} :: { [number]: Garden }
State.stock = { slot = 0, seeds = {}, gear = {}, next = 0 } :: any
State.sky = { ends = 0, night = false, gods = {}, queue = {} } :: any
State.passes = {} :: { [string]: boolean }

local listeners: { [string]: { (...any) -> () } } = {}

-- Topics are the message names below, plus "changed:<field>" for profile fields.
function State.on(topic: string, callback: (...any) -> ())
	local list = listeners[topic] or {}
	listeners[topic] = list
	table.insert(list, callback)
end

function State.emit(topic: string, ...: any)
	for _, callback in listeners[topic] or {} do
		task.spawn(callback, ...)
	end
end

function State.now(): number
	return workspace:GetServerTimeNow()
end

function State.act(name: string, ...: any)
	Net.act:FireServer(name, ...)
end

function State.mine(): Garden?
	return State.gardens[State.plot]
end

function State.passBonus(benefit: string): number
	local total = 0
	for id in State.passes do
		total += (Store.byId[id] :: any)[benefit] or 0
	end
	return total
end

function State.bagSize(): number
	return State.profile.bagSize + State.passBonus("bag")
end

function State.sellBonus(): number
	return Rules.perk(State.profile, "sell") + State.passBonus("sell")
end

-- What is left on a shelf for this player.
function State.left(shelf: string, id: string): number
	local bought = State.profile.bought
	local used = if bought.slot == State.stock.slot then bought[shelf][id] or 0 else 0
	return math.max(0, (State.stock[shelf][id] or 0) - used)
end

local handlers: { [string]: (...any) -> () } = {
	welcome = function(plot, profile)
		State.plot = plot
		State.profile = profile
		State.ready = true
	end,
	profile = function(changes)
		if not State.profile then
			return
		end
		for field, value in changes do
			State.profile[field] = value
		end
		for field in changes do
			State.emit("changed:" .. field)
		end
	end,
	stock = function(stock)
		State.stock = stock
	end,
	sky = function(sky)
		State.sky = sky
	end,
	passes = function(passes)
		State.passes = passes
	end,
	garden = function(plot, garden)
		State.gardens[plot] = garden
	end,
	plant = function(plot, cell, plant)
		local garden = State.gardens[plot]
		if garden then
			garden.plants[tostring(cell)] = plant
		end
	end,
	fountains = function(plot, fountains)
		local garden = State.gardens[plot]
		if garden then
			garden.fountains = fountains
		end
	end,
	hurry = function(plot, moved)
		local garden = State.gardens[plot]
		if garden then
			for _, move in moved do
				local plant = garden.plants[tostring(move[1])]
				if plant then
					Rules.hurry(plant, move[2], State.now())
				end
			end
		end
	end,
}

function State.start()
	Net.tell.OnClientEvent:Connect(function(name: string, ...: any)
		local handler = handlers[name]
		if handler then
			handler(...)
		end
		State.emit(name, ...)
	end)
end

return State
