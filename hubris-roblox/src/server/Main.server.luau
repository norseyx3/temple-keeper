--!nocheck
-- The server: who is here, which match they are in, what they keep. It trusts nothing a player's machine says.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Market = game:GetService("MarketplaceService")
local Shared = game.ReplicatedStorage.Shared
local Heroes = require(Shared.Heroes)
local Net = require(Shared.Net)
local Shop = require(Shared.Shop)
local Profile = require(script.Parent.Profile)
local Match = require(script.Parent.Match)
Players.CharacterAutoLoads = false -- champions are drawn by each player's own screen

local remotes = Instance.new("Folder")
remotes.Name = "Net"
local ROOM = game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0 -- somebody's private server: matches wait for their host
remotes:SetAttribute("Room", ROOM)
local function remote(kind, name) local r = Instance.new(kind); r.Name = name; r.Parent = remotes; return r end
local Tell, Do = remote("RemoteEvent", "Tell"), remote("RemoteEvent", "Do")
local Snap, Input = remote("UnreliableRemoteEvent", "Snap"), remote("UnreliableRemoteEvent", "Input")
remotes.Parent = game.ReplicatedStorage

local matches, where, asks = {}, {}, {}
local rng = Random.new()
local function say(player, ...) if player.Parent then Tell:FireClient(player, ...) end end
local function snap(player, b) if player.Parent then Snap:FireClient(player, b) end end
local function show(player) say(player, "you", Profile.view(player)) end
local function out(player)
	local m = where[player]
	where[player] = nil
	if m then m:leave(player) end
end
local function enter(player, o)
	out(player)
	o.say, o.snap, o.profile = say, snap, Profile
	local m = Match.new(o)
	table.insert(matches, m)
	where[player] = m
	return m
end

local does = {}
function does.ready(player) show(player) end
function does.play(player, skill)
	if where[player] and where[player].stage ~= "end" then return end
	out(player)
	local m
	for _, x in matches do if x:open() then m = x; break end end
	if not m then m = enter(player, { arena = Match.arenaFor(rng), room = ROOM, owner = if ROOM then game.PrivateServerOwnerId else nil, skill = if skill == 1 or skill == 3 then skill else 2 }) end
	where[player] = m
	local p = Profile.get(player)
	m:join(player, p and p.last)
end
function does.practice(player, hero, arena)
	if type(hero) ~= "string" or not Heroes.DATA[hero] then hero = "hades" end
	local m = enter(player, { arena = "olympus", practice = true, skill = 1 })
	m:join(player, hero)
end
function does.leave(player) out(player); say(player, "home"); show(player) end
function does.pick(player, hero) if where[player] and type(hero) == "string" then where[player]:pick(player, hero) end end
function does.lock(player) if where[player] then where[player]:lock(player) end end
function does.room(player, what, x) if where[player] then where[player]:rule(player, what, x) end end
function does.boon(player, i) if where[player] and where[player].stage == "play" then where[player]:boon(player, i) end end
function does.emote(player, name)
	local p = Profile.get(player)
	if type(name) == "string" and p and p.owned["emote." .. name] and where[player] and where[player].stage == "play" then where[player]:emote(player, name) end
end
function does.score(player) if where[player] and where[player].stage == "play" then say(player, "score", where[player]:lines()) end end
function does.runes(player, hero, l)
	local p = Profile.get(player)
	if p and type(hero) == "string" and Heroes.DATA[hero] then p.runes[hero] = Heroes.fair(l); show(player) end
end
function does.buy(player, id)
	if type(id) == "string" and Profile.buy(player, id) then task.spawn(Profile.save, player) end
	show(player)
end
function does.robux(player, id)
	local x = type(id) == "string" and Shop.ITEMS[id]
	local p = Profile.get(player)
	if not x or not p or p.owned[id] or p.unsaved or x.season then return end
	local product = Shop.TIERS[x.tier].product
	if not product or product == 0 then return end
	Profile.mean(player, id)
	Market:PromptProductPurchase(player, product)
end
function does.season(player)
	local p = Profile.get(player)
	if p and not p.season.paid and not p.unsaved and Shop.SEASON.product ~= 0 then Market:PromptProductPurchase(player, Shop.SEASON.product) end
end
function does.patron(player) if Shop.SUPPORTER.pass ~= 0 then Market:PromptGamePassPurchase(player, Shop.SUPPORTER.pass) end end
function does.wear(player, hero, id) if type(hero) == "string" and (id == nil or type(id) == "string") then Profile.wear(player, hero, id); show(player) end end
function does.seen(player, what) local p = Profile.get(player); if p and what == "lessons" then p.seen.lessons = true end end

Do.OnServerEvent:Connect(function(player, what, ...)
	local n = (asks[player] or 0) + 1
	asks[player] = n
	if n > 40 then return end -- a flood; forgotten again every second
	if type(what) == "string" and does[what] and (Profile.get(player) or what == "ready") then does[what](player, ...) end
end)
Input.OnServerEvent:Connect(function(player, b)
	local m = where[player]
	local x = m and Net.readInput(b)
	if x then m:input(player, x) end
end)
Market.ProcessReceipt = function(info)
	local verdict = Profile.receipt(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if player then show(player) end
	return verdict
end
Market.PromptGamePassPurchaseFinished:Connect(function(player, id, bought) if bought and id == Shop.SUPPORTER.pass then player:SetAttribute("Patron", true) end end)

local function joined(player)
	Profile.load(player)
	if Shop.SUPPORTER.pass ~= 0 then
		local ok, has = pcall(Market.UserOwnsGamePassAsync, Market, player.UserId, Shop.SUPPORTER.pass)
		if ok and has then player:SetAttribute("Patron", true) end
	end
	show(player)
end
Players.PlayerAdded:Connect(joined)
for _, p in Players:GetPlayers() do task.spawn(joined, p) end
Players.PlayerRemoving:Connect(function(player)
	out(player)
	asks[player] = nil
	Profile.leave(player)
end)

local saved, second = 0, 0
RunService.Heartbeat:Connect(function(dt)
	for i = #matches, 1, -1 do
		local m = matches[i]
		local ok, on = xpcall(m.step, function(e) return debug.traceback(tostring(e)) end, m, dt)
		if not ok then -- one broken match must not take the others down
			warn(on)
			for player in m.people do if where[player] == m then where[player] = nil end say(player, "home") end
		end
		if not ok or not on then
			for player in m.people do if where[player] == m then where[player] = nil end end
			table.remove(matches, i)
		end
	end
	second += dt
	if second > 1 then second = 0; table.clear(asks) end
	saved += dt
	if saved > 60 then
		saved = 0
		for player in Profile.everyone() do task.spawn(Profile.save, player) end
	end
end)
game:BindToClose(function()
	local left = 0
	for player in table.clone(Profile.everyone()) do
		left += 1
		task.spawn(function() Profile.leave(player); left -= 1 end)
	end
	local t = os.clock()
	while left > 0 and os.clock() - t < 25 do task.wait(0.1) end
end)
