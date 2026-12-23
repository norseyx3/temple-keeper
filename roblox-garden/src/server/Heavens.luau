--!strict
-- The sky, day and night, and the altar that lets players call down blessings.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Skies = require(Shared.Skies)
local Gardens = require(script.Parent.Gardens)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Heavens = {}

Heavens.current = nil :: Skies.Sky?
Heavens.ends = 0
Heavens.night = false
local quietUntil = 0
local queue: { string } = {}
local favour: { [string]: number } = {}
local recent: { [string]: number } = {} -- how often a god was called lately; makes the next call dearer
local points = { 1, 2, 4, 7, 12, 20 } -- favour by crop tier

function Heavens.need(god: string): number
	return math.floor(Skies.FAVOUR * (1 + 0.5 * (recent[god] or 0)))
end

function Heavens.view(): { [string]: any }
	local gods = {}
	for _, sky in Skies.gods do
		gods[sky.id] = { math.floor(favour[sky.id] or 0), Heavens.need(sky.id) }
	end
	return {
		id = if Heavens.current then Heavens.current.id else nil,
		ends = Heavens.ends,
		night = Heavens.night,
		gods = gods,
		queue = table.clone(queue),
	}
end

local function announce()
	Net.tell:FireAllClients("sky", Heavens.view())
end

local function begin(id: string, now: number)
	local sky = Skies.byId[id]
	Heavens.current = sky
	Heavens.ends = now + sky.seconds
	Sessions.toastAll(sky.text, "sky")
	announce()
end

function Heavens.growth(): number
	return if Heavens.current then Heavens.current.growth else 0
end

-- Every second.
function Heavens.step(now: number)
	local clock = now % Skies.DAY
	local night = clock >= Skies.DAY - Skies.NIGHT
	-- Day runs from 6:00 to 18:00 and night from 18:00 to 6:00.
	local day = Skies.DAY - Skies.NIGHT
	Lighting.ClockTime = if night then (18 + 12 * (clock - day) / Skies.NIGHT) % 24 else 6 + 12 * clock / day
	if night ~= Heavens.night then
		Heavens.night = night
		if night then
			Sessions.toastAll("Night falls. Artemis may leave some crops Moonlit.", "sky")
		end
		announce()
	end

	if Heavens.current and now >= Heavens.ends then
		Heavens.current = nil
		quietUntil = now + Skies.GAP[1] + Sessions.rng() * (Skies.GAP[2] - Skies.GAP[1])
		announce()
	end
	if not Heavens.current then
		if #queue > 0 then
			begin(table.remove(queue, 1) :: string, now)
		elseif quietUntil == 0 then
			quietUntil = now + Skies.GAP[1] / 2
		elseif now >= quietUntil then
			local choices = {}
			for _, sky in Skies.list do
				if sky.weight > 0 then
					table.insert(choices, { sky.id, sky.weight } :: { any })
				end
			end
			begin(Rules.pickWeighted(choices, Sessions.rng), now)
		end
	end
end

-- Every Skies.PULSE seconds.
function Heavens.pulse()
	local sky = Heavens.current
	for _, session in Sessions.all() do
		if sky and sky.mutation then
			Gardens.mutate(session, sky.mutation, sky.chance)
		end
		if Heavens.night then
			Gardens.mutate(session, Skies.NIGHT_MUTATION, Skies.NIGHT_CHANCE)
		end
		for _, perk in { "love", "tide", "shade", "storm" } do
			Gardens.mutate(session, perk, Sessions.perk(session, perk))
		end
	end
end

-- Every ten minutes the gods forget one visit each.
function Heavens.forget()
	for god, times in recent do
		recent[god] = if times > 1 then times - 1 else nil
	end
	announce()
end

-- Put a blessing in the queue without any offerings.
function Heavens.summon(id: string)
	table.insert(queue, id)
	announce()
end

function Heavens.offer(session: Session, god: any, ids: any)
	local sky = type(god) == "string" and Skies.byId[god]
	if not sky or not sky.god or type(ids) ~= "table" then
		return
	end
	if not Sessions.near(session.player, Vector3.zero, 26) then
		Sessions.toast(session.player, "Offerings are made at the altar in the middle of the island.", "bad")
		return
	end
	local chosen = {}
	for _, id in ids do
		if type(id) == "number" then
			chosen[id] = true
		end
	end
	local keep, faith, gained, count = {}, 0, 0, 0
	for _, item in session.profile.bag do
		if chosen[item.id] and not item.fav then
			faith += Rules.faith(item.c, item.s, item.m)
			gained += points[Crops.byId[item.c].tier] + 2 * #item.m
			count += 1
		else
			table.insert(keep, item)
		end
	end
	if count == 0 then
		return
	end
	faith = math.floor(faith * (1 + Sessions.perk(session, "faith")) + 0.5)
	session.profile.bag = keep
	Sessions.touch(session, "bag")
	Sessions.addFaith(session, faith)
	Sessions.count(session, "offered", count)
	Sessions.advance(session, "offer")
	Net.tell:FireClient(session.player, "offered", count, faith, sky.id)

	favour[sky.id] = (favour[sky.id] or 0) + gained
	if favour[sky.id] >= Heavens.need(sky.id) then
		favour[sky.id] = 0
		recent[sky.id] = (recent[sky.id] or 0) + 1
		table.insert(queue, sky.id)
		Sessions.count(session, "blessings")
		Sessions.toastAll(`{session.player.DisplayName} has won the favour of {sky.god}!`, "sky")
	end
	announce()
end

return Heavens
