--!nocheck
-- One match: choosing champions, the fight itself, the result. Several can run on one server, since nothing here stands in the world:
-- the rules run on bare numbers, and every player's own screen draws the arena.
local Shared = game.ReplicatedStorage.Shared
local V = require(Shared.V)
local Heroes = require(Shared.Heroes)
local Sim = require(Shared.Sim)
local Brain = require(Shared.Brain)
local Net = require(Shared.Net)
local Data = require(Shared.Data)
local Match = {}
Match.__index = Match
Match.PICK = 40
Match.SIDE = 3
local BOTS = { "Io", "Orpheus", "Dido", "Nestor", "Phaedra", "Talos", "Leda", "Ajax", "Circe", "Pyrrhus", "Selene", "Damon" }

-- A room (o.room, only on private servers) waits until its host starts it. The host picks whether bots fill the empty places; anybody can change sides.
-- say(player, what, ...) and snap(player, buffer) are how it talks; over(match) is called when everybody has left or it has ended
function Match.new(o)
	local m = setmetatable({ people = {}, stage = "pick", clock = Match.PICK, room = o.room, owner = o.owner, bots = true, came = 0, arena = o.arena, practice = o.practice, skill = o.skill or 2, say = o.say, snap = o.snap, profile = o.profile,
		debt = 0, ticks = 0, news = {}, rng = Random.new(), told = 0 }, Match)
	return m
end

function Match:join(player, hero)
	local n = { 0, 0 }
	for _, p in self.people do n[p.team] += 1 end
	local team = if self.practice or n[1] <= n[2] then 1 else 2
	self.came += 1
	local p = { player = player, team = team, came = self.came, hero = nil, locked = false, taps = {}, seq = 0, age = 0, fresh = nil }
	self.people[player] = p
	if hero and Heroes.DATA[hero] and not self:_taken(hero, team, player) then p.hero = hero end
	if self.practice then p.hero = p.hero or "hades"; p.locked = true; self:_begin() else self:_tell() end
	return p
end
function Match:count() local n = 0; for _ in self.people do n += 1 end return n end
function Match:open() return self.stage == "pick" and not self.practice and (self.room or self.clock > 12) and self:count() < Match.SIDE * 2 end
function Match:_taken(hero, team, but)
	for q, p in self.people do if q ~= but and p.team == team and p.hero == hero then return true end end
	return false
end
function Match:pick(player, hero)
	local p = self.people[player]
	if self.stage ~= "pick" or not p or p.locked or not Heroes.DATA[hero] or self:_taken(hero, p.team, player) then return end
	p.hero = hero
	self:_tell()
end
function Match:lock(player)
	local p = self.people[player]
	if self.stage ~= "pick" or not p or not p.hero then return end
	if self.room then p.locked = not p.locked; self:_tell(); return end -- the host starts it; until then you may think again
	p.locked = true
	for _, q in self.people do if not q.locked then self:_tell(); return end end
	self.clock = math.min(self.clock, 1.5)
	self:_tell()
end
function Match:host() -- whose private server it is, or else who has been here longest
	local first
	for q, p in self.people do
		if q.UserId == self.owner then return q end
		if not first or p.came < self.people[first].came then first = q end
	end
	return first
end
function Match:able() -- can it start? without bots both sides need somebody
	local n = { 0, 0 }
	for _, p in self.people do n[p.team] += 1 end
	return self.bots or n[1] > 0 and n[2] > 0
end
function Match:rule(player, what, x)
	local p = self.people[player]
	if not self.room or self.stage ~= "pick" or not p then return end
	if what == "side" then
		local n = 0
		for _, q in self.people do if q.team ~= p.team then n += 1 end end
		if n >= Match.SIDE then return end
		p.team, p.locked = 3 - p.team, false
		if p.hero and self:_taken(p.hero, p.team, player) then p.hero = nil end
	elseif self:host() ~= player then return
	elseif what == "bots" then self.bots = not self.bots
	elseif what == "skill" and (x == 1 or x == 2 or x == 3) then self.skill = x
	elseif what == "start" and self:able() then self:_begin(); return
	else return end
	self:_tell()
end
function Match:_tell() -- your own side's choices; the other side stays a secret
	local host, room = self.room and self:host(), nil
	for player, p in self.people do
		local l = {}
		if self.room then
			room = { host = host.DisplayName, mine = host == player, bots = self.bots, skill = self.skill, able = self:able(), foes = {} }
			for q, o in self.people do if o.team ~= p.team then table.insert(room.foes, q.DisplayName) end end
		end
		for q, o in self.people do if o.team == p.team then table.insert(l, { name = q.DisplayName, hero = o.hero, locked = o.locked, you = q == player }) end end
		self.say(player, "pick", { clock = self.clock, side = l, arena = self.arena, people = self:count(), room = room })
	end
end

function Match:_begin()
	self.stage = "play"
	self.short = not self.bots and self:count() < Match.SIDE * 2
	local sim = Sim.new(self.arena, self.rng:NextInteger(1, 1e9))
	self.sim, self.brains, self.body, self.cast = sim, {}, {}, {}
	sim.practice = self.practice
	sim.use_boons = not self.practice
	local names = table.clone(BOTS)
	self.rng:Shuffle(names)
	for team = 1, 2 do
		local used, roles, n = {}, {}, 0
		for player, p in self.people do
			if p.team ~= team then continue end
			if not p.hero then
				repeat p.hero = Heroes.ORDER[self.rng:NextInteger(1, #Heroes.ORDER)] until not self:_taken(p.hero, team, player)
			end
			local b = sim:add(p.hero, team, player.DisplayName)
			b.human = true
			local prof = self.profile.get(player)
			Heroes.wear(b, prof and prof.runes[p.hero])
			if prof then prof.last = p.hero end
			self.body[player] = b
			p.id = b.id
			self.cast[b.id] = { hero = p.hero, team = team, name = b.name, human = true, runes = b.runes, dye = prof and prof.worn[p.hero] or nil, title = prof and prof.worn.title or nil, fall = prof and prof.worn.fall or nil, pose = prof and prof.worn.pose or nil, patron = p.player:GetAttribute("Patron") == true or nil }
			used[p.hero] = true
			roles[Heroes.part(p.hero)] = true
			n += 1
		end
		local want = if self.practice then (if team == 1 then 1 else 3) elseif self.bots then Match.SIDE else 0
		while n < want do
			local pool = {}
			for _, h in Heroes.ORDER do if not used[h] and not roles[Heroes.part(h)] then table.insert(pool, h) end end
			if #pool == 0 then for _, h in Heroes.ORDER do if not used[h] then table.insert(pool, h) end end end
			local h = pool[self.rng:NextInteger(1, #pool)]
			local b = sim:add(h, team, table.remove(names))
			used[h], roles[Heroes.part(h)] = true, true
			n += 1
			self:_bot(b)
			self.cast[b.id] = { hero = h, team = team, name = b.name, human = false, runes = b.runes }
			if self.practice then self.brains[b.id].stay = true; b.name = "Straw " .. b.name; self.cast[b.id].name = b.name end
		end
	end
	sim:begin()
	if self.practice then
		local k = 0
		for _, b in sim.bodies do
			b.energy = 100
			if b.team == 2 then b.pos = sim.map:spot(sim.map.orb + V.of(V.TAU * k / 3) * 4, b.r); b.was = b.pos; b.face = V.new(0, 1); k += 1
			else b.pos = sim.map:spot(sim.map.orb + V.new(0, 7), b.r); b.was = b.pos end
		end
	end
	for player, p in self.people do
		self.say(player, "start", { arena = self.arena, cast = self.cast, you = p.id, practice = self.practice, boons = self:_boons() })
		self:_offer(player)
	end
end
function Match:_bot(b)
	b.human = false
	self.brains[b.id] = Brain.new(b, self.sim, self.skill)
end
function Match:_boons() local l = {}; for i, b in self.sim.bodies do l[i] = table.clone(b.boons) end return l end
function Match:_offer(player)
	local b = self.body[player]
	if b and b.offer then
		local l = {}
		for i, x in b.offer do l[i] = { name = x.name, text = x.text } end
		self.say(player, "offer", l)
	end
end

function Match:input(player, x)
	local p = self.people[player]
	if not p or self.stage ~= "play" then return end
	if p.last and not Net.later(x.seq, p.seq) then return end
	p.seq, p.age = x.seq, 0
	p.fresh = x
	if not p.last then p.last = x.taps end
end
function Match:boon(player, i)
	local b = self.body and self.body[player]
	if b and b.offer and type(i) == "number" and i == i then
		self.sim:choose(b, math.clamp(math.floor(i), 1, #b.offer))
		self.say(player, "offer", nil)
	end
end
function Match:emote(player, name)
	local b = self.body and self.body[player]
	if b and b.alive and not b.cast then self.sim:ev({ "emote", b.id, name }) end
end
function Match:leave(player)
	local p = self.people[player]
	if not p then return end
	self.people[player] = nil
	if self.stage == "play" and self.body[player] then -- a bot carries on
		local b = self.body[player]
		self.body[player] = nil
		b.cmd = { move = V.zero, aim = b.pos + b.face, press = {}, hold = {}, cancel = false }
		self:_bot(b)
		if not self.practice and self.sim.state ~= "done" then self.profile.played(player, self:_line(b, false), true) end -- leaving is losing, and earns nothing
	elseif self.stage == "pick" then self:_tell() end
end

local function whole(e) -- a hole in a list would cut it short on the way
	local n = 0
	for i in e do n = math.max(n, i) end
	for i = 1, n do if e[i] == nil then e[i] = false end end
	return e
end
function Match:_feed(p, b)
	local x = p.fresh
	p.age = math.min(255, p.age + 1)
	if p.age > 90 then b.cmd.move = V.zero; b.cmd.hold = {} end -- nothing heard for a while
	if not x then return end
	p.fresh = nil
	b.cmd.move, b.cmd.aim, b.cmd.hold = x.move, x.aim, x.hold
	for i, s in Net.TAPS do
		if x.taps[i] ~= p.last[i] then if s == "cancel" then b.cmd.cancel = true else b.cmd.press[s] = true end end
	end
	p.last = x.taps
end

function Match:step(dt) -- called every heartbeat; returns false when it is over and may be forgotten
	if self:count() == 0 then return false end
	if self.stage == "pick" then
		if self.room then return true end
		self.clock -= dt
		if self.clock <= 0 then self:_begin() end
		return true
	end
	if self.stage == "end" then self.clock -= dt; return self.clock > 0 end
	self.debt = math.min(self.debt + dt, Sim.DT * 6)
	while self.debt >= Sim.DT do
		self.debt -= Sim.DT
		self:_tick()
		if self.stage ~= "play" then break end
	end
	return true
end
function Match:_tick()
	local sim = self.sim
	for player, p in self.people do self:_feed(p, self.body[player]) end
	for _, x in self.brains do x:tick(Sim.DT) end
	local before, had = sim.state, {}
	if before == "boon" then for i, b in sim.bodies do had[i] = #b.boons end end
	sim:step()
	if self.practice then for _, b in sim.bodies do if b.human then sim:gain(b, 14 * Sim.DT) end end end
	if before == "boon" then
		for i, b in sim.bodies do if #b.boons ~= had[i] then sim:ev({ "boon", i, b.boons[#b.boons] }) end end
	end
	self.ticks += 1
	for _, e in sim.events do
		table.insert(self.news, { sim.time, whole(e) })
		if e[1] == "round" then for player in self.people do self:_offer(player) end end
	end
	table.clear(sim.events)
	if self.ticks % Net.RATE == 0 or sim.state == "done" then
		for player, p in self.people do
			local me, l = self.body[player], {}
			for _, x in self.news do if Net.tells(sim, me, x[2]) then table.insert(l, x) end end
			if #l > 0 then self.say(player, "news", l) end
			self.snap(player, Net.pack(sim, me, p.seq, p.age))
		end
		table.clear(self.news)
	end
	if sim.state == "done" then self:_finish() end
end
function Match:_line(b, won)
	local t = b.tally
	return { won = won, hero = b.hero, kills = t.kills, falls = t.falls, helps = t.helps, dmg = math.round(t.dmg), heal = math.round(t.heal), taken = math.round(t.taken), score = { self.sim.score[b.team], self.sim.score[3 - b.team] }, arena = self.arena }
end
function Match:lines()
	local l = {}
	for i, b in self.sim.bodies do
		local x = self:_line(b, false)
		x.name, x.team, x.id = b.name, b.team, i
		l[i] = x
	end
	return l
end
function Match:_finish()
	self.stage, self.clock = "end", 1
	local sim = self.sim
	local winner = if sim.score[1] > sim.score[2] then 1 else 2
	local lines, best, top = self:lines(), nil, -1
	for i, l in lines do
		l.won = l.team == winner
		local worth = l.dmg + l.heal * 1.2 + l.taken * 0.3 + l.kills * 60 + l.helps * 30 - l.falls * 30 + (if l.won then 150 else 0)
		if worth > top then top = worth; best = i end
	end
	for player in self.people do
		local b = self.body[player]
		local got, points = self.profile.played(player, self:_line(b, b.team == winner), self.short) -- a fight with empty places counts, but earns nothing
		self.say(player, "end", { winner = winner, lines = lines, best = best, laurels = got, points = points, you = b.id })
	end
end
function Match.arenaFor(rng) local l = {}; for k in Data.ARENAS do table.insert(l, k) end table.sort(l); return l[rng:NextInteger(1, #l)] end
return Match
