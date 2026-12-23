--!strict
-- Eggs and sacred beasts.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Beasts = require(Shared.Beasts)
local Net = require(Shared.Net)
local Rules = require(Shared.Rules)
local Gardens = require(script.Parent.Gardens)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local Menagerie = {}

function Menagerie.applySpeed(session: Session)
	local character = session.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 20 + Sessions.perk(session, "speed") + Sessions.passBonus(session, "speed")
	end
end

function Menagerie.buyEgg(session: Session, id: any)
	local egg = type(id) == "string" and Beasts.eggById[id]
	local profile = session.profile
	if not egg then
		return
	end
	if #profile.eggs >= Beasts.MAX_EGGS then
		Sessions.toast(session.player, "Your nests are full. Wait for an egg to hatch.", "bad")
	elseif #profile.beasts + #profile.eggs >= Beasts.MAX_OWNED then
		Sessions.toast(session.player, "You have no room for more beasts. Let one go first.", "bad")
	elseif profile.faith < egg.faith then
		Sessions.toast(session.player, `You need {egg.faith} Faith. Offer crops at the altar to earn it.`, "bad")
	else
		Sessions.addFaith(session, -egg.faith)
		table.insert(profile.eggs, { id = Sessions.id(session), k = egg.id, r = Sessions.now() + egg.seconds })
		Sessions.touch(session, "eggs")
	end
end

function Menagerie.hatch(session: Session, id: any)
	local profile = session.profile
	for index, egg in profile.eggs do
		if egg.id == id and egg.r <= Sessions.now() + 1 then
			table.remove(profile.eggs, index)
			local kind = Rules.pickWeighted(Beasts.eggById[egg.k].odds, Sessions.rng)
			local out = 0
			for _, beast in profile.beasts do
				out += if beast.out then 1 else 0
			end
			table.insert(profile.beasts, { id = Sessions.id(session), k = kind, xp = 0, out = out < Beasts.MAX_OUT })
			Sessions.touch(session, "eggs", "beasts")
			Sessions.count(session, "hatched")
			Net.tell:FireClient(session.player, "hatched", kind)
			Menagerie.applySpeed(session)
			Gardens.sendAll(session)
			return
		end
	end
end

function Menagerie.toggle(session: Session, id: any)
	local out, target = 0, nil
	for _, beast in session.profile.beasts do
		out += if beast.out then 1 else 0
		if beast.id == id then
			target = beast
		end
	end
	if not target then
		return
	end
	if not target.out and out >= Beasts.MAX_OUT then
		Sessions.toast(session.player, `Only {Beasts.MAX_OUT} beasts can be out at once.`, "bad")
		return
	end
	target.out = not target.out
	Sessions.touch(session, "beasts")
	Menagerie.applySpeed(session)
	Gardens.sendAll(session)
end

function Menagerie.release(session: Session, id: any)
	for index, beast in session.profile.beasts do
		if beast.id == id then
			table.remove(session.profile.beasts, index)
			-- Half of what a Clay Egg costs, plus a little for each level.
			Sessions.addFaith(session, 10 * Beasts.byId[beast.k].tier + 5 * (Rules.level(beast.xp) - 1))
			Sessions.touch(session, "beasts")
			Menagerie.applySpeed(session)
			Gardens.sendAll(session)
			return
		end
	end
end

function Menagerie.age(session: Session, seconds: number)
	local levelled = false
	for _, beast in session.profile.beasts do
		if beast.out then
			local before = Rules.level(beast.xp)
			beast.xp += seconds
			local after = Rules.level(beast.xp)
			if after > before then
				levelled = true
				Sessions.toast(session.player, `Your {Beasts.byId[beast.k].name} reached level {after}.`, "good")
			end
		end
	end
	if levelled then
		Menagerie.applySpeed(session)
	end
	if #session.profile.beasts > 0 then
		Sessions.touch(session, "beasts")
	end
end

return Menagerie
