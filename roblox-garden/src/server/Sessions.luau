--!strict
-- One session per player in this server: their profile, their garden and what still
-- has to be sent to them.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared.Layout)
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Store = require(Shared.Store)
local Types = require(Shared.Types)

export type Session = {
	player: Player,
	profile: Types.Profile,
	plot: number,
	dirty: { [string]: boolean },
	tokens: number,
	acolyteClock: number,
	loaded: boolean,
	passes: { [string]: boolean },
}

local Sessions = {}

Sessions.byPlayer = {} :: { [Player]: Session }
Sessions.byPlot = {} :: { [number]: Session }

local generator = Random.new()
function Sessions.rng(): number
	return generator:NextNumber()
end

function Sessions.now(): number
	return workspace:GetServerTimeNow()
end

function Sessions.freePlot(): number?
	for index = 1, Layout.PLOTS do
		if not Sessions.byPlot[index] then
			return index
		end
	end
	return nil
end

-- Mark parts of the profile that changed. They are sent together a moment later.
function Sessions.touch(session: Session, ...: string)
	for _, field in { ... } do
		session.dirty[field] = true
	end
end

function Sessions.flush()
	for player, session in Sessions.byPlayer do
		if session.loaded and next(session.dirty) then
			local changes = {}
			for field in session.dirty do
				changes[field] = (session.profile :: any)[field]
			end
			session.dirty = {}
			Net.tell:FireClient(player, "profile", changes)
			local stats = player:FindFirstChild("leaderstats")
			local coins = stats and stats:FindFirstChild("Drachmae")
			if coins and coins:IsA("IntValue") then
				coins.Value = math.floor(session.profile.coins)
			end
		end
	end
end

function Sessions.toast(player: Player, text: string, kind: string?)
	Net.tell:FireClient(player, "toast", text, kind or "info")
end

function Sessions.toastAll(text: string, kind: string?)
	Net.tell:FireAllClients("toast", text, kind or "info")
end

function Sessions.addCoins(session: Session, amount: number)
	session.profile.coins += amount
	if amount > 0 then
		Sessions.count(session, "earned", amount)
	end
	Sessions.touch(session, "coins")
end

function Sessions.addFaith(session: Session, amount: number)
	session.profile.faith += amount
	Sessions.touch(session, "faith")
end

function Sessions.count(session: Session, stat: string, amount: number?)
	local stats = session.profile.stats
	stats[stat] = (stats[stat] or 0) + (amount or 1)
end

function Sessions.id(session: Session): number
	local id = session.profile.nextId
	session.profile.nextId = id + 1
	return id
end

-- The tutorial only ever moves forward, one step at a time.
Sessions.steps = { "buy", "plant", "harvest", "sell", "offer" }
function Sessions.advance(session: Session, action: string)
	if Sessions.steps[session.profile.step] == action then
		session.profile.step += 1
		Sessions.touch(session, "step")
	end
end

function Sessions.root(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function Sessions.near(player: Player, spot: Vector3, distance: number): boolean
	local root = Sessions.root(player)
	if not root then
		return false
	end
	local gap = root.Position - spot
	return Vector3.new(gap.X, 0, gap.Z).Magnitude <= distance
end

function Sessions.perk(session: Session, perk: string): number
	return Rules.perk(session.profile, perk)
end

-- Adds up one benefit, such as "bag" or "speed", over every pass the player has.
function Sessions.passBonus(session: Session, benefit: string): number
	local total = 0
	for id in session.passes do
		total += (Store.byId[id] :: any)[benefit] or 0
	end
	return total
end

function Sessions.bagSize(session: Session): number
	return session.profile.bagSize + Sessions.passBonus(session, "bag")
end

function Sessions.acolytes(session: Session): number
	return session.profile.acolytes + Sessions.passBonus(session, "acolytes")
end

function Sessions.all(): { Session }
	local list = {}
	for _, player in Players:GetPlayers() do
		local session = Sessions.byPlayer[player]
		if session and session.loaded then
			table.insert(list, session)
		end
	end
	return list
end

return Sessions
