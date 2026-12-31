--!nocheck
-- What a player keeps: laurels, dyes and emotes, runes, wins and the last matches. One server at a time may hold a profile.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Heroes = require(game.ReplicatedStorage.Shared.Heroes)
local Shop = require(game.ReplicatedStorage.Shared.Shop)
local Profile = {}
local HOLD = 180 -- seconds after which another server's claim on a profile is taken to be dead
local WHO = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)
local store
do
	local ok, got = pcall(function() return DataStoreService:GetDataStore("Hubris1") end)
	store = if ok then got else nil
end
local all = {} -- [player] = profile

local function fill(p)
	local new = { v = 1, laurels = 0, owned = {}, worn = {}, runes = {}, wins = 0, losses = 0, kills = 0, heroes = {}, history = {}, receipts = {}, tokens = {}, last = "hades", day = 0, seen = {}, season = {} }
	for k, v in new do if type(p[k]) ~= type(v) then p[k] = v end end
	if p.season.id ~= Shop.SEASON.id then p.season = { id = Shop.SEASON.id, points = 0, paid = false, freeTo = 0, paidTo = 0 } end
	return p
end
local function climb(p) -- hands over what the track holds up to where they are
	local s, to = p.season, Shop.step(p.season.points)
	local function give(x)
		if x.laurels then p.laurels += x.laurels elseif x.item and Shop.ITEMS[x.item] then p.owned[x.item] = true end
	end
	for i = s.freeTo + 1, to do if Shop.SEASON.track[i].free then give(Shop.SEASON.track[i]) end end
	s.freeTo = math.max(s.freeTo, to)
	if s.paid then
		for i = s.paidTo + 1, to do if not Shop.SEASON.track[i].free then give(Shop.SEASON.track[i]) end end
		s.paidTo = math.max(s.paidTo, to)
	end
end
local function key(player) return "p" .. player.UserId end
local function put(player, p, letGo)
	if p.unsaved or not store then return false end
	local lost = false
	local ok = pcall(function()
		store:UpdateAsync(key(player), function(old)
			if old and old.lock and old.lock.who ~= WHO and os.time() - old.lock.t < HOLD then lost = true; return nil end -- somebody else has it now
			local out = table.clone(p)
			out.unsaved = nil
			out.lock = if letGo then nil else { who = WHO, t = os.time() }
			return out
		end)
	end)
	if lost then p.unsaved = true end
	return ok and not lost
end

function Profile.get(player) return all[player] end
function Profile.load(player)
	local got, busy
	for try = 1, 6 do
		if not store then break end
		busy = false
		local ok, err = pcall(function()
			store:UpdateAsync(key(player), function(old)
				old = old or {}
				if old.lock and old.lock.who ~= WHO and os.time() - old.lock.t < HOLD and try < 6 then busy = true; return nil end
				old.lock = { who = WHO, t = os.time() }
				got = old
				return old
			end)
		end)
		if ok and got and not busy then break end
		got = nil
		if not ok then warn("Hubris: no saving here: " .. tostring(err)); if string.find(tostring(err), "Studio") or string.find(tostring(err), "publish") then break end end
		if player.Parent == nil then return nil end
		task.wait(2 + try)
	end
	local p = fill(got or {})
	if not got then p.unsaved = true end
	p.lock = nil
	if player.Parent == nil then put(player, p, true); return nil end
	all[player] = p
	return p
end
function Profile.save(player) local p = all[player]; return p ~= nil and put(player, p, false) end
function Profile.leave(player)
	local p = all[player]
	all[player] = nil
	if p then put(player, p, true) end
end
function Profile.everyone() return all end

function Profile.view(player) -- what their own screen may know
	local p = all[player]
	if not p then return nil end
	return { laurels = p.laurels, owned = p.owned, worn = p.worn, runes = p.runes, wins = p.wins, losses = p.losses, kills = p.kills, heroes = p.heroes, history = p.history, tokens = p.tokens, last = p.last, seen = p.seen, season = p.season, unsaved = p.unsaved }
end

function Profile.played(player, m, left) -- m: won, hero, kills, falls, dmg, heal, score, arena; left: walked out. Returns the laurels and season points they earned.
	local p = all[player]
	if not p then return 0, 0 end
	local idle = left or m.dmg + m.heal < 60 -- standing about earns nothing
	local got, points = if m.won then Shop.EARN.win else Shop.EARN.loss, if m.won then Shop.SEASON.win else Shop.SEASON.loss
	local day = os.time() // 86400
	if idle then got, points = 0, 0
	elseif m.won and p.day ~= day then p.day = day; got += Shop.EARN.first; points += Shop.SEASON.first end
	p.laurels += got
	p.season.points += points
	climb(p)
	p.wins += if m.won then 1 else 0
	p.losses += if m.won then 0 else 1
	p.kills += m.kills
	local h = p.heroes[m.hero] or { 0, 0 }
	h[if m.won then 1 else 2] += 1
	p.heroes[m.hero] = h
	m.at = os.time()
	table.insert(p.history, 1, m)
	while #p.history > 20 do table.remove(p.history) end
	return got, points
end

function Profile.buy(player, id) -- with laurels, or with something already paid for
	local p, x = all[player], Shop.ITEMS[id]
	if not p or not x or x.season or p.owned[id] or not Shop.TIERS[x.tier].laurels then return false end
	local price = Shop.TIERS[x.tier].laurels
	if (p.tokens[x.tier] or 0) > 0 then p.tokens[x.tier] -= 1
	elseif p.laurels >= price then p.laurels -= price
	else return false end
	p.owned[id] = true
	Profile.wear(player, x.hero or x.tier, id)
	return true
end
Profile.KINDS = { pose = true, fall = true, title = true } -- one of each at a time, whoever you play
function Profile.wear(player, hero, id) -- hero: a champion, or one of those kinds
	local p, x = all[player], id and Shop.ITEMS[id]
	if not p or not (Heroes.DATA[hero] or Profile.KINDS[hero]) then return end
	if not id then p.worn[hero] = nil elseif x and (x.hero or x.tier) == hero and p.owned[id] then p.worn[hero] = id end
end

-- A purchase in Robux is for a tier; which dye or emote it was meant for is remembered here. Should that be lost, it becomes a token for any one of the tier.
local meant = {}
function Profile.mean(player, id) meant[player] = id end
function Profile.receipt(info)
	local player = game:GetService("Players"):GetPlayerByUserId(info.PlayerId)
	local p = player and all[player]
	if not p or p.unsaved then return Enum.ProductPurchaseDecision.NotProcessedYet end
	for _, r in p.receipts do if r == info.PurchaseId then return if Profile.save(player) then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet end end
	local tier
	for n, t in Shop.TIERS do if t.product == info.ProductId and t.product ~= 0 then tier = n end end
	local season = Shop.SEASON.product ~= 0 and info.ProductId == Shop.SEASON.product
	if not tier and not season then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if season then p.season.paid = true; climb(p) else p.tokens[tier] = (p.tokens[tier] or 0) + 1 end
	table.insert(p.receipts, info.PurchaseId)
	while #p.receipts > 60 do table.remove(p.receipts, 1) end
	local x = Shop.ITEMS[meant[player] or ""]
	if x and tier and x.tier == tier then Profile.buy(player, x.id) end
	meant[player] = nil
	return if Profile.save(player) then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
end
return Profile
