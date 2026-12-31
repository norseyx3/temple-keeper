--!nocheck
-- The rules of the arena, on a flat plane and with no pictures: movement, casting, damage, rounds.
-- What happens is also written to `events`, which screens turn into sights and sounds. Port of the Godot game's sim.gd.
local V = require("./V")
local Heroes = require("./Heroes")
local Body = require("./Body")
local Form = require("./Form")
local Map = require("./Map")
local Kits = require("./Kits")
local Rng = require("./Rng")
local SLOTS, BAD, HARD = Heroes.SLOTS, Body.BAD, Body.HARD

local Sim = {}
Sim.__index = Sim
Sim.DT = 1 / 60
Sim.TO_WIN = 3
Sim.RECOVER = 48 -- how much of a wound can still be healed
Sim.CLOSE_AT = 75 -- seconds until the ring closes
Sim.ORB_HP = 60
Sim.ALTAR_R = 1.7
Sim.ALTAR_TAKES = 2
Sim.ALTAR_GIVES = 25
Sim.ALTAR_FIRST = 4
Sim.ALTAR_BACK = 25
Sim.CALLED_OFF = 3
Sim.CONE = math.rad(150) -- eyes face the way you aim
Sim.NEAR = 3 -- and you notice whoever is right beside you
Sim.BLIND = 2.4

function Sim.new(arena, seed)
	local map = Map.new(arena)
	local s = setmetatable({
		map = map, bodies = {}, shots = {}, zones = {}, cups = {}, altars = {}, orb = { pos = map.orb, hp = 0, t = 10 }, ring = map.reach,
		state = "ready", clock = 3, round_n = 1, score = { 0, 0 }, last_win = 0, events = {}, next_id = 1, rng = Rng.new(seed), practice = false,
		use_boons = true, shared = false, cone = true, time = 0, marks = {}, time_round = 0,
	}, Sim)
	for _, p in map.cups do table.insert(s.cups, { pos = p, t = 0 }) end
	for _, p in map.altars do table.insert(s.altars, { pos = p, t = Sim.ALTAR_FIRST, by = 0, k = 0 }) end
	return s
end
function Sim:ev(e) table.insert(self.events, e) end
function Sim:snd(n, at, via) if not self.guessing then table.insert(self.events, { "snd", n, at, via }) end end

function Sim:add(hero, team, name)
	local b = Body.new(#self.bodies + 1, team, hero, name)
	table.insert(self.bodies, b)
	return b
end
function Sim:begin()
	self.round_n, self.score = 1, { 0, 0 }
	for _, b in self.bodies do b.energy = 0 end
	self:_boons()
end
function Sim:_boons()
	self:_place()
	if self.use_boons then
		self.state, self.clock = "boon", 15
		for _, b in self.bodies do b.offer = Heroes.offer(b, self.rng) end
	else self.state, self.clock = "ready", 3 end
	self:ev({ "round", self.round_n })
end
function Sim:_place()
	self.marks, self.ring = {}, self.map.reach
	self.orb.hp, self.orb.t = 0, 10
	table.clear(self.shots)
	table.clear(self.zones)
	for _, c in self.cups do c.t = 0 end
	for _, a in self.altars do a.t, a.by, a.k = Sim.ALTAR_FIRST, 0, 0 end
	local n = { 0, 0 }
	for _, b in self.bodies do
		b:fresh()
		local l = self.map.spawns[b.team]
		b.pos = l[n[b.team] % #l + 1]
		b.was = b.pos
		n[b.team] += 1
		b.face = V.norm(self.map.orb - b.pos)
		b.cmd.aim, b.cmd.move, b.cmd.press = b.pos + b.face * 4, V.zero, {}
	end
end
function Sim:choose(b, i)
	if self.state ~= "boon" or not b.offer then return end
	local x = b.offer[math.clamp(i, 1, #b.offer)]
	table.insert(b.boons, x.name)
	b.offer = nil
	Heroes.apply(b, x["do"])
	b.hp, b.cap = b.max_hp, b.max_hp
end

function Sim:foes(b)
	local l = {}
	for _, o in self.bodies do if o.team ~= b.team and o.alive then table.insert(l, o) end end
	return l
end
function Sim:friends(b)
	local l = {}
	for _, o in self.bodies do if o.team == b.team and o.alive then table.insert(l, o) end end
	return l
end

-- ---------------------------------------------------------------- who sees whom
function Sim:watched(b) -- the friend whose eyes a fallen champion borrows; nil when nobody is left
	local l = self:friends(b)
	for _, o in l do if o.id == b.watch then return o end end
	return l[1]
end
function Sim:eyes(b)
	local l = self:friends(b)
	if self.shared or #l == 0 then return l end
	return { if b.alive then b else self:watched(b) }
end
function Sim:_sees(e, p, r, more)
	local v = p - e.pos
	local d = V.len(v)
	if e.st.blind and d > Sim.BLIND + r then return false end
	if self.cone and d > Sim.NEAR + r + more * 5 and math.abs(V.between(e.face, v)) > Sim.CONE * 0.5 + more + math.asin(math.min(1, r / d)) then return false end
	if self.map:sight(e.pos, p) then return true end
	local o = V.norm(V.side(v)) * r
	if r > 0 and (self.map:sight(e.pos, p + o) or self.map:sight(e.pos, p - o)) then return true end
	local ahead = e.pos + e.vel * 0.25
	return more > 0 and (self.map:sight(ahead, p + o) or self.map:sight(ahead, p - o))
end
function Sim:lit(b, p, r, more)
	for _, e in self:eyes(b) do if self:_sees(e, p, r or 0, more or 0) then return true end end
	return false
end
function Sim:shown(b, o, more) return o.team == b.team or b.st.watch ~= nil or self:lit(b, o.pos, o.r * 0.8, more) end
function Sim:mark(b, at) -- a call-out: a spot, or the foe standing there
	local foe
	for _, o in self:foes(b) do
		if V.dist(o.pos, at) < 1.6 and self:shown(b, o) and not o.st.hide and (not foe or V.dist(o.pos, at) < V.dist(foe.pos, at)) then foe = o end
	end
	b.mark_t = 1.2
	self.marks[b.team] = { by = b.id, foe = foe and foe.id, pos = if foe then foe.pos else at, t = self.time }
	self:ev({ "mark", b.id, foe and foe.id, self.marks[b.team].pos })
end

-- ---------------------------------------------------------------- one tick
function Sim:step()
	local dt = Sim.DT
	self.time += dt
	for _, b in self.bodies do b.was = b.pos end
	for _, s in self.shots do s.was = s.pos end
	local state = self.state
	if state == "boon" then
		self.clock -= dt
		local waiting = false
		for _, b in self.bodies do
			if b.offer and ((not b.human and self.clock < 13.5) or self.clock <= 0) then self:choose(b, self.rng:int(1, #b.offer)) end
			if b.offer then waiting = true end
		end
		if self.clock <= 0 or not waiting then self.state, self.clock = "ready", 3 end
	elseif state == "ready" then
		if self.clock >= 3 then self:ev({ "count", 3 }) end
		local before = math.ceil(self.clock)
		self.clock -= dt
		for _, b in self.bodies do b.face = b:aim_dir(); b.cmd.press = {}; b.cmd.cancel = false end
		if math.ceil(self.clock) ~= before and self.clock > 0 then self:ev({ "count", math.ceil(self.clock) }) end
		if self.clock <= 0 then
			self.state, self.clock = "fight", 0
			self:ev({ "count", 0 })
			for _, b in self.bodies do self:status(b, "haste", 2, 0.25, b) end
		end
	elseif state == "fight" then
		self.clock += dt
		self:_live(dt)
		self:_ring(dt)
		self:_orb(dt)
		self:_altars(dt)
		self:_judge()
	elseif state == "over" then
		self.clock -= dt
		self:_live(dt)
		if self.clock <= 0 then
			if math.max(self.score[1], self.score[2]) >= Sim.TO_WIN then
				self.state, self.clock = "done", 0
				self:ev({ "done", if self.score[1] > self.score[2] then 1 else 2 })
			else
				self.round_n += 1
				self:_boons()
			end
		end
	end
end

function Sim:_live(dt)
	for _, b in self.bodies do
		if b.alive then self:_body(b, dt)
		elseif next(b.cmd.press) then -- fallen: any key looks through the next friend's eyes
			b.cmd.press = {}
			local l, now = self:friends(b), self:watched(b)
			if now then b.watch = l[table.find(l, now) % #l + 1].id end
		end
	end
	for _, b in self.bodies do -- two who belong together
		if b.alive and b.d.pair then
			for _, o in self.bodies do
				if o.alive and o.team == b.team and o.hero == b.d.pair and V.dist(o.pos, b.pos) < 6.5 then self:status(b, "pair", 0.25, 0, o) end
			end
		end
	end
	self:_apart()
	local i = 1
	while i <= #self.shots do
		local s = self.shots[i]
		if self:_fly(s, dt) then i += 1
		else self:ev({ "pop", s.id, s.pos }); table.remove(self.shots, i) end
	end
	i = 1
	while i <= #self.zones do
		local z = self.zones[i]
		if self:_zone(z, dt) then i += 1
		else self:ev({ "gone", z.id }); table.remove(self.zones, i) end
	end
end

function Sim:_judge()
	if self.practice then
		for _, b in self.bodies do
			if not b.alive then
				b.rest -= Sim.DT
				if b.rest <= 0 then b:fresh(); b.pos = self.map:spot(b.pos, b.r); b.was = b.pos; self:ev({ "rise", b.id }) end
			end
		end
		return
	end
	local up = { 0, 0 }
	for _, b in self.bodies do if b.alive then up[b.team] += 1 end end
	if up[1] > 0 and up[2] > 0 then return end
	self.last_win = if up[1] == up[2] then 0 elseif up[1] > 0 then 1 else 2
	if self.last_win > 0 then self.score[self.last_win] += 1 end
	self.time_round = self.clock
	self.state, self.clock = "over", 3.5
	self:ev({ "won", self.last_win })
end

function Sim:_ring(dt) -- late in a round there is ever less ground
	if self.practice or self.clock < Sim.CLOSE_AT then return end
	if self.clock - dt < Sim.CLOSE_AT then self:ev({ "closing" }) end
	local late = self.clock - Sim.CLOSE_AT
	self.ring = math.max(2.5, self.map.reach + (2.5 - self.map.reach) * late / 25)
	for _, b in self.bodies do
		if b.alive and V.dist(b.pos, self.map.orb) > self.ring then b.last_via = "ring"; self:hurt(b, dt * (12 + late * 0.6), nil, "ring") end
	end
end

function Sim:_orb(dt)
	local orb = self.orb
	if orb.hp <= 0 then
		orb.t -= dt
		if orb.t <= 0 then orb.hp = Sim.ORB_HP; self:ev({ "orb", 0 }) end
	end
	for _, c in self.cups do
		c.t = math.max(0, c.t - dt)
		if c.t <= 0 then
			for _, b in self.bodies do
				if b.alive and b.hp < b.cap - 0.5 and not b:aloft() and V.dist(b.pos, c.pos) < 0.9 then
					c.t = 18
					self:heal(b, 12, b)
					self:gain(b, 5)
					self:snd("heal", c.pos)
					break
				end
			end
		end
	end
end

function Sim:_altars(dt)
	for i, a in self.altars do
		if a.t > 0 then
			a.t -= dt
			if a.t <= 0 then a.t = 0; self:ev({ "altar", i }) end
			continue
		end
		local near = {}
		for _, b in self.bodies do
			local d = V.dist(b.pos, a.pos)
			if b.alive and not b:aloft() and d < Sim.ALTAR_R and (not near[b.team] or d < V.dist(near[b.team].pos, a.pos)) then near[b.team] = b end
		end
		if near[1] and near[2] then continue end -- both sides want it: nobody gets any further
		local b = near[1] or near[2]
		if not b or b.team ~= a.by then
			a.k = math.max(0, a.k - dt / Sim.ALTAR_TAKES * (if b then 2 else 1))
			if a.k <= 0 then a.by = if b then b.team else 0 end
			continue
		end
		a.k += dt / Sim.ALTAR_TAKES
		if a.k >= 1 then
			a.k, a.by, a.t = 0, 0, Sim.ALTAR_BACK
			self:gain(b, Sim.ALTAR_GIVES)
			self:ev({ "altar", i, b.id })
		end
	end
end

function Sim:hitOrb(by, dmg)
	local orb = self.orb
	if orb.hp <= 0 or dmg <= 0 then return end
	orb.hp -= dmg
	self:ev({ "orbhit", orb.pos })
	if orb.hp > 0 then return end
	orb.hp, orb.t = 0, 20
	by.tally.orbs += 1
	self:ev({ "orb", by.team })
	local l = self:friends(by)
	for _, b in l do
		b.cap = math.min(b.max_hp, b.cap + 10)
		self:heal(b, 20, b)
		self:gain(b, if #l == 1 and #self.bodies > 2 then 50 else 25)
	end
end

-- ---------------------------------------------------------------- a champion's tick
local DOT = { burn = true, rot = true, venom = true, bleed = true }
function Sim:_body(b, dt)
	b.hard_t += dt
	b.poke_t -= dt
	b.combo_t -= dt
	if b.combo_t <= 0 and b.combo > 0 and not (b.cast and b.cast.slot == "m1") then b.combo = 0 end
	for _, s in SLOTS do b.cd[s] = math.max(0, b.cd[s] - dt) end
	for n, x in table.clone(b.st) do
		if b.st[n] ~= x then continue end
		x.t -= dt
		if DOT[n] then
			b.last_via = x.via or ""
			self:hurt(b, x.p * dt, self.bodies[x.by], n)
		elseif n == "regen" then self:heal(b, x.p * dt, self.bodies[x.by]) end
		if not b.alive then return end
		if x.t <= 0 and b.st[n] == x then b.st[n] = nil end
	end
	b.rest = math.max(0, b.rest - dt)
	local helpless = b:helpless()
	if not helpless and not (b.move and not b:aloft()) then b.face = V.norm(V.slerp(b.face, b:aim_dir(), math.min(1, dt * 22))) end
	if b.cmd.press.mark and b.mark_t <= dt then self:mark(b, b.cmd.aim) end
	b.mark_t -= dt
	self:wish(b, dt)
	if helpless then b.cast, b.swipe, b.stream = nil, nil, nil
	elseif b.cast then
		if b.cast.slot == "m1" and b.want and b.want ~= "m1" and self:can(b, b.want) then b.cast = nil; self:_start(b)
		else
			b.cast.t -= dt
			if b.cast.t <= 0 then self:_loose(b, b.cast.slot) end
		end
	elseif b.want and b.rest <= 0 and not b.move and self:can(b, b.want) then self:_start(b) end
	if not b.alive then return end
	if b.stream then Kits.stream(self, b, dt) end
	if b.swipe then Kits.linger(self, b, dt) end
	if b.move then Kits.carry(self, b, dt) else self:_walk(b, dt) end
end

function Sim:wish(b, dt) -- a press is remembered for a moment, so nothing is lost while another cast ends
	for _, s in SLOTS do if b.cmd.press[s] then b.want, b.want_t = s, 0.3 end end
	b.cmd.press = {}
	b.want_t -= dt * (if b.cast or b.rest > 0 or b.move then 0.25 else 1)
	if b.want_t <= 0 then b.want = nil end
	if not b.want then
		for _, s in { "m2", "m1" } do if b.cmd.hold[s] and not b.let_go[s] and b:ready(s) then b.want, b.want_t = s, 0.02 end end
	end
	for s in b.let_go do if not b.cmd.hold[s] then b.let_go[s] = nil end end
	if b.cmd.cancel then self:callOff(b) end
	b.cmd.cancel = false
end

-- Taking back what is under way: a cast costs no energy, a channel, dash or leap ends there and then, and something that has yet to come down does not.
function Sim:callOff(b)
	local s, what
	if b.cast then s, what = b.cast.slot, "cast"; b.cast = nil
	elseif b.stream then
		s, what = b.stream.slot, "stream"
		for _, x in b.stream.a.own or {} do if b.st[x[1]] and b.st[x[1]].by == b.id then b.st[x[1]] = nil end end
		b.stream = nil
	elseif b.move and b.move.slot ~= "" and (b.move.kind == "dash" or b.move.kind == "leap") then
		s, what = b.move.slot, b.move.kind
		b.move = nil
		b.pos = self.map:spot(b.pos, b.r)
	end
	if (not what or what == "stream") and not self.guessing then
		local via = s and b.hero .. "." .. s
		for i = #self.zones, 1, -1 do
			local z = self.zones[i]
			if z.by == b.id and z.delay > 0 and (not s or z.a.via == via) then
				if not s then via = z.a.via; s = string.split(via, ".")[2]; what = "coming" end
				self:ev({ "gone", z.id })
				table.remove(self.zones, i)
			end
		end
	end
	if s then
		if not self.guessing then self:ev({ "cancel", b.id, s, what }) end
		b.rest, b.swipe = 0.1, nil
		if s ~= "m1" and b.cd[s] then b.cd[s] = math.max(b.cd[s], Sim.CALLED_OFF) end
	end
	if s or b.want then b.let_go = table.clone(b.cmd.hold) end
	b.want = nil
end

function Sim:_walk(b, dt)
	local st = b.st
	local v = V.limit(b.cmd.move, 1) * b:speed()
	if st.charm or st.fear then
		local to = self.bodies[(st.charm or st.fear).by].pos - b.pos
		v = if st.charm and V.len(to) < 1.3 then V.zero else V.norm(to) * (b.d.speed * (if st.charm then 0.6 else -0.8))
		if v ~= V.zero then b.face = V.norm(v) end
	elseif st.lure then
		local to = st.lure.at - b.pos
		v = if V.len(to) > 0.3 then V.norm(to) * (b.d.speed * 0.7) else V.zero
		if v ~= V.zero then b.face = V.norm(v) end
	end
	if st.shove then
		v = st.shove.at * (st.shove.t / st.shove.all * 2)
		b.vel = v
	else b.vel = V.lerp(b.vel, v + self:_elbows(b), math.min(1, dt * 18)) end
	b.pos = self.map:slide(self:_barred(b, b.pos, b.pos + b.vel * dt), b.r)
end

-- Walls raised by the other side stop feet as well as shots; whoever raised them and their friends pass.
function Sim:bar(b, at)
	for _, z in self.zones do
		if z.team ~= b.team and z.a.wall and z.delay <= 0 and V.nearSegment(at, z.pos - z.side, z.pos + z.side) < b.r + 0.3 then return z end
	end
	return nil
end
function Sim:_barred(b, from, to)
	if b.st.ghost or b:aloft() then return to end
	local z = self:bar(b, to)
	if not z then return to end
	local on = V.onSegment(to, z.pos - z.side, z.pos + z.side)
	local out = from - on
	local way = if V.len(out) > 0.02 then V.norm(out) else -b.face
	return V.toward(to, on + way * (b.r + 0.3), 0.5)
end
function Sim:_elbows(b) -- whoever stands almost on top of somebody else drifts aside, so that a scuffle stays readable
	local out = V.zero
	if b:speed() <= 0 or b:untouchable() then return out end
	for _, o in self.bodies do
		if o ~= b and o.alive and not o:untouchable() then
			local v = b.pos - o.pos
			local far = V.len(v)
			if far < 1.5 then out += (if far > 0.01 then v / far else V.of((b.id - 1) * 2.4)) * (math.min(1, (1.5 - far) / 0.6) * 2.4) end
		end
	end
	return V.limit(out, 2.6)
end

function Sim:can(b, s)
	if not b:ready(s) then return false end
	if s ~= "m1" and b.st.silence then return false end
	if s == "m1" and b.stream and b.stream.a.puff then return false end
	if b.st.root then
		local k = b:now(s).kind
		if k == "leap" or k == "dash" or k == "blink" then return false end
	end
	return self.state == "fight" or self.state == "over"
end
function Sim:_start(b)
	local s = b.want
	b.want = nil
	local t, a = b:cast_time(s), b:now(s)
	if s ~= "space" and s ~= "ex2" and b.st.hide and a.kind ~= "self" then b.st.hide = nil end
	if b.stream and b.stream.a.puff then b.stream = nil end
	self:ev({ "cast", b.id, s, t, b.combo, b:flag(s) })
	if t <= 0 then self:_loose(b, s) else b.cast = { slot = s, t = t, all = t } end
end
function Sim:_loose(b, s)
	local a, how = b:now(s), b:flag(s)
	b.cast = nil
	b.rest = a.rest or 0.15
	b.face = b:aim_dir()
	local again = b.seed_at and b.abil[s].kind == "seed"
	if how == 1 then b.st.chance = nil
	elseif not again then
		b.energy -= a.cost or 0
		b.cd[s] = a.cd or 0
	end
	if how == 2 then for _, k in SLOTS do if k ~= "f" then b.cd[k] = 0 end end end -- with both bars behind it, everything else is ready again too
	self:ev({ "loose", b.id, s, how })
	Kits.go(self, b, s, a)
	if s == "m1" and Heroes.CHAIN[b.hero] and not Heroes.fights(b.hero) then
		b.combo = (b.combo + 1) % Heroes.links(b.hero)
		b.combo_t = Heroes.WAIT
	end
end

function Sim:_apart()
	local l = self.bodies
	for i, a in l do
		if not a.alive or a:untouchable() then continue end
		for j = i + 1, #l do
			local b = l[j]
			if b.alive and not b:untouchable() then
				local v = b.pos - a.pos
				local far = V.len(v)
				local gap = a.r + b.r - far
				if gap > 0 then
					local by = (if far > 0.01 then v / far else V.new(1, 0)) * math.min(gap * 0.5, 0.11)
					a.pos = self.map:slide(a.pos - by, a.r)
					b.pos = self.map:slide(b.pos + by, b.r)
				end
			end
		end
		if self.orb.hp > 0 and not a.move and V.dist(a.pos, self.orb.pos) < a.r + 0.7 then
			a.pos = self.map:slide(self.orb.pos + V.norm(a.pos - self.orb.pos) * (a.r + 0.7), a.r)
		end
	end
end

-- A player's own champion moves at once on their screen, without waiting for the server: the same walking, but nothing is hurt.
-- So do its own casts, leaps and dashes, by the same wishes as on the server. Returns what began: {"cast"|"loose", slot, flag}.
function Sim:guess(b, dt)
	local began = {}
	self.guessing = true
	for _, s in SLOTS do b.cd[s] = math.max(0, b.cd[s] - dt) end
	for n, x in table.clone(b.st) do
		x.t -= dt
		if x.t <= 0 then b.st[n] = nil end
	end
	if not b.alive or (self.state ~= "fight" and self.state ~= "over") then
		b.cast, b.cmd.press = nil, {}
		self.guessing = false
		return began
	end
	local function loose(s)
		local a, how = b:now(s), b:flag(s)
		local again = b.seed_at and a.kind == "seed"
		b.cast, b.rest = nil, a.rest or 0.15
		table.insert(began, { "loose", s, how })
		if how == 1 then b.st.chance = nil
		elseif not again then b.energy = math.max(0, b.energy - (a.cost or 0)); b.cd[s] = a.cd or 0 end
		if a.kind == "leap" or a.kind == "blink" or a.kind == "dash" then Kits.setOff(self, b, s, a) end
	end
	b.rest = math.max(0, b.rest - dt)
	self:wish(b, dt)
	if b:helpless() then b.cast = nil
	elseif b.cast and not (b.cast.slot == "m1" and b.want and b.want ~= "m1" and self:can(b, b.want)) then
		b.cast.t -= dt
		if b.cast.t <= 0 then loose(b.cast.slot) end
	elseif b.want and (b.cast or (b.rest <= 0 and not b.move)) and self:can(b, b.want) then
		local s = b.want
		b.want = nil
		local secs = b:cast_time(s)
		table.insert(began, { "cast", s, b:flag(s), secs })
		if secs <= 0 then loose(s) else b.cast = { slot = s, t = secs, all = secs } end
	end
	local m = b.move
	if not m then self:_walk(b, dt)
	elseif m.kind == "dash" then
		local v = m.a.speed or 16
		local to = b.pos + m.dir * (v * dt)
		b.vel = m.dir * (v * 0.5)
		m.left -= v * dt
		if self.map:solid(to, b.r * 0.8) or self:bar(b, to) then m.left = 0 else b.pos = to end
		if m.left <= 0 then b.move = nil; b.pos = self.map:spot(b.pos, b.r) end
	else
		m.t += dt
		b.pos = V.lerp(m.from, m.to, math.min(1, m.t / m.all))
		b.vel = V.zero
		if m.t >= m.all then b.pos = m.to; b.move = nil end
	end
	self.guessing = false
	return began
end

-- ---------------------------------------------------------------- hurting and healing
local STAYS = { burn = true, rot = true, venom = true, bleed = true, ink = true, wither = true, brittle = true, pact = true } -- even on someone who can't be stopped
function Sim:status(b, n, secs, p, by, at)
	p = p or 0
	if not b.alive or secs <= 0 then return end
	if BAD[n] then
		if b:untouchable() then return end
		if b.st.steady and not STAYS[n] then return end
	end
	if HARD[n] then
		if b.hard_t < 2 then secs *= 0.5 end -- a second one soon after is shorter
		b.hard_t = -secs
		b.move = nil
		self:snd("hard_" .. n, b.pos)
	end
	local o = b.st[n]
	if o and n ~= "shield" then
		o.t = math.max(o.t, secs)
		o.all = math.max(o.all, o.t)
		o.p = math.max(o.p, p)
		o.at = at or V.zero
		if by then o.by = by.id end
		return
	end
	if o then p += o.p end
	b.st[n] = { t = secs, p = p, by = if by then by.id else b.id, all = secs, at = at or V.zero }
	if n == "ghost" then self:cleanse(b) end
end
function Sim:cleanse(b) for n in BAD do b.st[n] = nil end end

function Sim:hurt(t, dmg, src, kind, from, tall)
	if not t.alive or dmg <= 0 or (self.state == "over" and kind == "ring") then return 0 end
	if kind ~= "ring" then
		if t:untouchable() and not (tall and t:leaping()) then return 0 end
		if src and src ~= t then dmg *= src.dmg_mul * (if src.st.fury then 1.3 else 1) end
		if t.st.ink then dmg *= 1.25 end
		if t.st.fury then dmg *= 0.8 end
		if t.st.styx and from and from ~= V.zero and V.dot(from, t.face) < 0.35 then -- only a blow from behind finds the heel
			self:ev({ "num", t.id, 0, "block" })
			return 0
		end
	end
	local shield = t.st.shield
	if shield then
		local eat = math.min(dmg, shield.p)
		shield.p -= eat
		dmg -= eat
		if shield.p <= 0.01 then t.st.shield = nil end
		if eat >= 1 then self:ev({ "num", t.id, eat, "ward", src and src.id }) end
		if dmg <= 0 then return eat end
	end
	t.hp -= dmg
	if t.st.prophecy and t.hp < 1 then t.hp = 1 end
	t.cap = math.clamp(math.min(t.cap, t.hp + Sim.RECOVER), 0, t.max_hp)
	t.tally.taken += dmg
	if not kind then t.st.sleep = nil end
	if src and src ~= t then
		src.tally.dmg += dmg
		t.last_hit = src.id
		t.sore[src.id] = self.time + 6
	end
	if src and src.team ~= t.team and not kind then
		t.poke = if from and from ~= V.zero then t.pos - V.norm(from) * 6 else src.pos
		t.poke_t = 1.2
	end
	if src and not kind and src.drain > 0 then self:heal(src, dmg * src.drain, src) end
	self:ev({ "num", t.id, dmg, kind or "hit", src and src.id })
	if t.hp <= 0 then self:_fall(t) end
	return dmg
end

function Sim:heal(t, amt, by)
	if not t.alive or t.st.wither then return 0 end
	if by then amt *= by.heal_mul end
	local got = math.min(amt, t.cap - t.hp)
	if got <= 0 then return 0 end
	t.hp += got
	if by then
		by.tally.heal += got
		if by ~= t then t.kept[by.id] = self.time + 5 end
	end
	self:ev({ "num", t.id, got, "heal", by and by.id })
	return got
end

function Sim:_fall(t)
	t.alive, t.hp, t.vel, t.st = false, 0, V.zero, {}
	t.cast, t.move, t.stream, t.swipe = nil, nil, nil, nil
	t.tally.falls += 1
	if self.practice then t.rest = 2 end
	local killer = self.bodies[t.last_hit]
	if killer then
		killer.tally.kills += 1
		for i, till in t.sore do if till > self.time and i ~= killer.id and self.bodies[i].team ~= t.team then self.bodies[i].tally.helps += 1 end end
		for _, o in self.bodies do -- whoever kept the winner of that fight on their feet
			if o.team ~= t.team and o ~= killer and (t.sore[o.id] or 0) <= self.time and (killer.kept[o.id] or 0) > self.time then o.tally.helps += 1 end
		end
	end
	self:ev({ "fall", t.id, t.last_hit, t.last_via })
	for _, o in self.bodies do
		if o.alive and o.team == t.team and o.d.pair == t.hero then for _, x in o.d.pair_fall or {} do self:status(o, x[1], x[2], x[3], o) end end
	end
	if t.d.on_fall then Kits.go(self, t, "", t.d.on_fall) end
end

-- Everything one champion does to another passes through here. Returns false when it was avoided.
function Sim:touch(src, t, a, dir, mul, melee)
	mul = mul or 1
	if not t.alive then return false end
	if t.team == src.team then
		local did = false
		if a.full == true then t.cap = math.min(t.max_hp, t.cap + a.heal) end
		if (a.heal or 0) > 0 then self:heal(t, a.heal, src); did = true end
		if a.cleanse then self:cleanse(t); did = true end
		for _, x in a.gift or {} do self:status(t, x[1], x[2], x[3], src); did = true end
		if did then
			if not a.quiet then self:ev({ "mend", t.id, src.id, a.key }) end
			self:gain(src, a.gain or 4)
		end
		return did
	end
	local tall = a.tall and t:leaping() -- storms reach up to whoever jumps over them
	if t:untouchable() and not tall then return false end
	if t.st.counter and not a.quiet then
		local x = t.st.counter
		t.st.counter = nil
		self:ev({ "num", t.id, 0, "counter" })
		Kits.riposte(self, t, src, self.bodies[x.by] or t, (a.dmg or 0) * mul)
		return false
	end
	if t.st.block and V.dot(dir, t.face) < -0.3 then
		self:ev({ "num", t.id, 0, "block" })
		self:gain(t, 6)
		return false
	end
	local dmg = (a.dmg or 0) * mul
	if melee and src.st.ambush then dmg += src.st.ambush.p; src.st.ambush = nil end
	if type(a.back) == "number" and V.dot(dir, t.face) > 0.35 then dmg += a.back end
	if dmg > 0 then t.last_via = a.via or "" end
	local did = self:hurt(t, dmg, src, nil, dir, tall)
	if dmg > 0 and did <= 0 then return false end
	if not a.quiet then self:ev({ "hit", t.id, t.pos, V.angle(dir), dmg, a.via }) end
	for _, x in a.fx or {} do
		self:status(t, x[1], x[2], x[3], src, t.pos)
		if t.st[x[1]] then t.st[x[1]].via = a.via end
	end
	if t.alive and not t.st.steady and not tall then
		if (a.push or 0) > 0 then self:shove(t, dir * a.push) end
		if (a.pull or 0) > 0 then
			local v = src.pos - t.pos
			self:shove(t, V.norm(v) * math.min(a.pull, math.max(0, V.len(v) - 1.3)))
		end
	end
	if (a.drain or 0) > 0 then self:heal(src, a.drain, src) end
	self:gain(src, a.gain or 6)
	return true
end
function Sim:gain(b, n) b.energy = math.clamp(b.energy + n, 0, b:room()) end
function Sim:shove(t, by) -- carry someone this far in a third of a second
	t.move = nil
	t.st.shove = { t = 0.32, all = 0.32, p = 0, by = t.id, at = by / 0.32 }
end

-- ---------------------------------------------------------------- shots
function Sim:shot(b, a, dir, from, target)
	local pos = from or b.pos + dir * 0.5
	local s = { id = self.next_id, team = b.team, by = b.id, pos = pos, was = pos, dir = dir, a = a, rad = a.rad or 0.3, left = a.range or 9, mul = 1, hit = {},
		bounce = a.bounce or 0, home = false, hops = a.hops or 0, target = target, orb = false, look = a.look or "orb" }
	self.next_id += 1
	table.insert(self.shots, s)
	return s
end

function Sim:_fly(s, dt)
	local a, src = s.a, self.bodies[s.by]
	local v = a.speed * dt
	if s.home then -- coming back to the hand
		local to = src.pos - s.pos
		if not src.alive or V.len(to) < 0.6 then return false end
		s.dir = V.norm(to)
	elseif s.target then
		local t = self.bodies[s.target]
		if not t.alive then return false end
		s.dir = V.norm(t.pos - s.pos)
		if V.dist(s.pos, t.pos) < t.r + 0.3 then self:touch(src, t, a, s.dir); return false end
	elseif a.homing then
		local best, far = nil, 6
		for _, o in self.bodies do
			if o.alive and o.team ~= s.team and not o.st.hide and not s.hit[o.id] and V.dist(s.pos, o.pos) < far then best, far = o, V.dist(s.pos, o.pos) end
		end
		if best then s.dir = V.norm(V.slerp(s.dir, V.norm(best.pos - s.pos), math.min(1, dt * a.homing))) end
	end
	local to = s.pos + s.dir * v
	if not a.ghostly and not s.home and not s.target then
		if self.map:solid(to, math.min(s.rad, 0.25)) then
			if a.back_again then s.home = true; s.hit = {}; return true end
			self:_burst(s, src)
			return false
		end
		for _, z in self.zones do -- raised walls stop enemy shots
			if z.a.wall and z.team ~= s.team and z.delay <= 0 and V.nearSegment(to, z.pos - z.side, z.pos + z.side) < 0.35 + s.rad * 0.5 then return false end
		end
	end
	s.pos = to
	s.left -= v
	if self.orb.hp > 0 and not s.orb and (a.dmg or 0) > 0 and V.dist(s.pos, self.orb.pos) < 0.75 + s.rad then
		s.orb = true
		self:hitOrb(src, a.dmg * s.mul)
		if not a.pierce then self:_burst(s, src); return false end
	end
	for _, t in self.bodies do
		if not t.alive or t.id == s.by or s.hit[t.id] or s.target then continue end
		local kin = t.team == s.team
		if kin and not ((a.heal or 0) > 0 or a.gift) then continue end
		if V.dist(s.pos, t.pos) > t.r + s.rad or t:untouchable() then continue end
		if not kin and (t.st.aegis or (t.st.block and V.dot(s.dir, t.face) < -0.3)) then -- thrown back at them
			s.team, s.by, s.dir, s.left, s.hit, s.home = t.team, t.id, -s.dir, a.range or 9, {}, false
			self:gain(t, 6)
			self:ev({ "num", t.id, 0, "block" })
			return true
		end
		s.hit[t.id] = true
		self:touch(src, t, a, s.dir, s.mul)
		if not kin and not a.pierce then self:_burst(s, src, t); return false end
	end
	if s.left <= 0 then
		if a.back_again and not s.home then s.home, s.hit, s.left = true, {}, 99; return true end
		self:_burst(s, src)
		return false
	end
	return true
end
function Sim:_burst(s, src, but) -- some shots go off when they stop
	local a = s.a
	if not a.splash then return end
	self:ev({ "burst", src.id, a.key, s.pos, a.splash })
	for _, t in self.bodies do
		if t ~= but and t.team ~= s.team and t.alive and V.dist(t.pos, s.pos) < a.splash + t.r then self:touch(src, t, a, V.norm(t.pos - s.pos), s.mul * (a.splash_mul or 0.6)) end
	end
end

-- ---------------------------------------------------------------- marks on the ground
function Sim:zone(b, a, at)
	local z = { id = self.next_id, team = b.team, by = b.id, pos = at, a = a, rad = a.rad or 1.5, delay = a.delay or 0, wait = math.max(a.delay or 0, 0.01), life = a.life or 0, tick = 0, side = V.zero }
	if a.shape then z.side = Form.turned(a, b.face) end
	if a.wall then z.side = V.side(b.face) * z.rad end
	self.next_id += 1
	table.insert(self.zones, z)
	return z
end
function Sim:_zone(z, dt)
	local a, src = z.a, self.bodies[z.by]
	if a.follow then
		if not src.alive then return false end
		z.pos = src.pos
	end
	if z.delay > 0 then
		z.delay -= dt
		if z.delay > 0 then return true end
		if a.snd then self:snd(a.snd, z.pos, a.via) end
		if z.life <= 0 then
			self:ev({ "boom", src.id, a.key, z.pos, z.rad, V.angle(z.side) })
			self:_ground(z, src, a)
			if a.after then self:zone(src, a.after, z.pos) end
			return false
		end
	end
	z.life -= dt
	if a.seed then
		if z.life <= 0 then src.seed_at = nil end
		return src.alive and src.seed_at ~= nil
	end
	if z.life <= 0 then return false end
	if a.trap then
		for _, t in self.bodies do
			if t.alive and t.team ~= z.team and not t:untouchable() and V.dist(t.pos, z.pos) < z.rad then
				self:ev({ "boom", src.id, a.key, z.pos, z.rad, 0 })
				self:touch(src, t, a, V.norm(t.pos - z.pos))
				return false
			end
		end
		return true
	end
	if a.suck then
		for _, t in self.bodies do
			if t.alive and t.team ~= z.team and not t:untouchable() and not t.st.steady and V.dist(t.pos, z.pos) < z.rad then
				t.pos = self.map:slide(t.pos + V.limit(z.pos - t.pos, 1) * (a.suck * dt), t.r)
			end
		end
	end
	z.tick -= dt
	if z.tick > 0 then return true end
	z.tick += a.every or 0.5
	if a.spit then -- a nest: it picks a foe in reach
		local best, far = nil, z.rad
		for _, t in self.bodies do
			local d = V.dist(t.pos, z.pos)
			if t.alive and t.team ~= z.team and not t.st.hide and d < far and self.map:clear(z.pos, t.pos) then best, far = t, d end
		end
		if best then self:shot(src, a.spit, V.norm(best.pos - z.pos), z.pos) end
	end
	if (not a.spit or a.both) and not a.wall then self:_ground(z, src, a) end
	return true
end
function Sim:_ground(z, src, a)
	for _, t in self.bodies do
		if t.alive and Form.out(a, z.rad, z.side, t.pos - z.pos) < t.r * 0.5 then
			if t.team == z.team then self:touch(src, t, a, V.zero)
			else
				self:touch(src, t, a, V.norm(t.pos - z.pos))
				if a.gather and t.alive and not t:untouchable() and not t.st.steady then self:shove(t, (z.pos - t.pos) * 0.85) end
			end
		end
	end
	if (a.dmg or 0) >= 4 and self.orb.hp > 0 and Form.out(a, z.rad, z.side, self.orb.pos - z.pos) < 0.6 then self:hitOrb(src, a.dmg) end
end
return Sim
