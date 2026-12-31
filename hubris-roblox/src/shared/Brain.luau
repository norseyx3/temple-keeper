--!nocheck
-- Plays one champion. It only fills in what a person would: where to walk, where to point, what to press. Port of brain.gd.
local V = require("./V")
local Heroes = require("./Heroes")
local Body = require("./Body")
local Form = require("./Form")
local Sim = require("./Sim")
local Brain = {}
Brain.__index = Brain
local REACT = { 0.42, 0.22, 0.11 } -- gentle, fair, fierce
local MISS = { 1.5, 0.65, 0.22 }
local DODGE = { 0.15, 0.5, 0.85 }
local LEAD = { 0.3, 0.7, 0.95 }

function Brain.new(b, sim, skill)
	return setmetatable({ b = b, sim = sim, skill = skill, think = sim.rng:float() * 0.2, target = nil, spotted = {}, mind = {}, trail = nil, roam = nil, walk = V.zero,
		hasty = false, side = 1, side_t = 0, err = V.zero, focus = nil, stay = false, aim_at = nil, saving = true }, Brain)
end

function Brain:tick(dt)
	local b, sim, rng = self.b, self.sim, self.sim.rng
	if self.stay or not b.alive or sim.state == "boon" or sim.state == "done" then b.cmd.move = V.zero; return end
	self.think -= dt
	self.side_t -= dt
	if self.side_t <= 0 then
		if rng:float() < 0.7 then self.side = -self.side end
		self.side_t = rng:range(0.9, 2.2)
	end
	if self.think <= 0 then
		self.think = REACT[self.skill] * rng:range(0.7, 1.3)
		self:_look()
		self:_pick()
		self:_walk()
		self.err = V.of(rng:float() * V.TAU) * (rng:float() * MISS[self.skill])
		if sim.state == "fight" then self:_act() end
	end
	local was, walk = b.cmd.move, self.walk
	if V.len(walk) < 0.1 or V.len(was) < 0.1 then b.cmd.move = walk
	else b.cmd.move = V.of(V.turnTo(V.angle(was), V.angle(walk), dt * (if self.hasty then 22 else 11))) * V.len(walk) end
	local target = self.target
	if target and target.alive then
		local slot = if b.cast then b.cast.slot else "m1"
		b.cmd.aim = if self.aim_at and slot ~= "m1" then self.aim_at else self:_lead(target, b.abil[slot])
	elseif sim.state == "ready" then b.cmd.aim = sim.map.orb
	elseif b.poke_t > 0 then b.cmd.aim = b.poke -- struck from out of sight: turn to it
	elseif b.cast or next(b.cmd.press) then
	elseif self.trail and V.dist(b.pos, self.trail) > 1 then b.cmd.aim = self.trail
	else b.cmd.aim = b.pos + V.turn(if walk ~= V.zero then walk else b.face, math.sin(sim.time * 2.3 + b.id * 1.7) * 1.1) * 6 end -- look about while walking
end

function Brain:_look()
	local b, sim, map = self.b, self.sim, self.sim.map
	table.clear(self.spotted)
	for _, o in sim:foes(b) do
		if sim:shown(b, o) and not (o.st.hide and V.dist(o.pos, b.pos) > 2.5) then
			table.insert(self.spotted, o)
			self.mind[o.id] = { o.pos + o.vel * 0.5, sim.time }
		end
	end
	local word = sim.marks[b.team]
	local fresh = word and word.by ~= b.id and sim.time - word.t < 5 -- a friend called something out
	if fresh and word.foe and not table.find(self.spotted, sim.bodies[word.foe]) then self.mind[word.foe] = { word.pos, word.t } end
	self.focus = if fresh then word.foe else nil
	self.trail = nil
	local best = 1e9
	for id, m in table.clone(self.mind) do
		local o = sim.bodies[id]
		if not o.alive or sim.time - m[2] > 6 or m[2] > sim.time or (not table.find(self.spotted, o) and sim:lit(b, m[1])) then self.mind[id] = nil
		elseif V.dist(m[1], b.pos) < best then best, self.trail = V.dist(m[1], b.pos), m[1] end
	end
	if fresh and sim.bodies[word.by].human and V.dist(word.pos, b.pos) > 2 then self.trail = word.pos end
	if not self.trail and b.poke_t > 0 then self.trail = b.poke end
	if not self.trail then -- go and help a friend who is in it
		for _, f in sim:friends(b) do if f ~= b and (f.cast or f.poke_t > 0) and V.dist(f.pos, b.pos) > 5 then self.trail = f.pos + f.face * 2.5 end end
	end
	if self.trail then self.roam = nil end
	self:_warn()
	if not self.roam or V.dist(b.pos, self.roam) < 2 then
		local l = { map.orb, map.spawns[3 - b.team][1], map.spawns[3 - b.team][#map.spawns[1]] }
		for _, p in map.cups do table.insert(l, p) end
		for _, p in map.altars do table.insert(l, p) end
		self.roam = l[sim.rng:int(1, #l)]
	end
end

function Brain:_warn() -- tell a person about a foe near them whom they can't see
	local b, sim = self.b, self.sim
	if sim.shared or sim.state ~= "fight" or b.mark_t > 0 then return end
	local last = sim.marks[b.team]
	for _, o in self.spotted do
		if not last or sim.time - last.t >= (if last.foe == o.id then 9 else 4) then
			for _, f in sim:friends(b) do
				if f.human and f ~= b and V.dist(f.pos, o.pos) < 9 and not sim:shown(f, o) then sim:mark(b, o.pos); return end
			end
		end
	end
end

function Brain:_lead(t, a)
	local b = self.b
	local v = a.speed or 0
	local wait = (if b.cast then b.cast.t else a.cast or 0) + (a.delay or 0)
	if a.kind == "shot" and v > 0 then wait += V.dist(b.pos, t.pos) / v end
	local at = t.pos + t.vel * (wait * LEAD[self.skill]) + self.err * math.min(1, V.dist(b.pos, t.pos) / 6)
	if a.shape == "ring" then at -= V.norm(t.pos - b.pos) * ((a.rad + a.hole) * 0.5) end
	return at
end

function Brain:_pick()
	local b, sim = self.b, self.sim
	local best, score = nil, 1e9
	for _, o in self.spotted do
		local s = V.dist(o.pos, b.pos) + o.hp * 0.025 + (if sim.map:clear(b.pos, o.pos) then 0 else 4) + (if o:untouchable() then 6 else 0) + (if o.st.counter then 3 else 0)
			- (if o == self.target then 1.5 else 0) - (if o.id == self.focus then 3 else 0) - (if o.d.role == "Support" then 1 else 0)
		if s < score then score, best = s, o end
	end
	self.target = best
end

local THINGS = { nest = true, jorm = true, turret = true, blade = true, scorpion = true }
function Brain:_danger() -- step out of marked ground and out of the way of shots
	local b, sim = self.b, self.sim
	local out = V.zero
	if sim.rng:float() > DODGE[self.skill] then return out end
	for _, z in sim.zones do
		if z.team ~= b.team and not z.a.trap and not z.a.wall and not THINGS[z.a.look or ""] then
			local v = b.pos - z.pos
			if Form.out(z.a, z.rad, z.side, v) < b.r + 0.3 then
				local way = Form.away(z.a, z.rad, z.side, v)
				out += (if way ~= V.zero then way else V.of(b.id)) * 2
			end
		end
	end
	for _, s in sim.shots do
		if s.team ~= b.team and (s.a.dmg or 0) > 0 then
			local v = b.pos - s.pos
			local ahead = V.dot(v, s.dir)
			if ahead >= 0 and ahead <= s.a.speed * 0.55 then
				local off = v - s.dir * ahead
				if V.len(off) < s.rad + b.r + 0.35 and sim:lit(b, s.pos, 0.4) then out += (if V.len(off) > 0.05 then V.norm(off) else V.side(s.dir) * self.side) * 1.6 end
			end
		end
	end
	return out
end

local function melee(b) return b.d.role == "Tank" or b.d.role == "Fighter" end
function Brain:_walk()
	local b, sim, map, target = self.b, self.sim, self.sim.map, self.target
	local go, out = V.zero, self:_danger()
	self.hasty = out ~= V.zero
	local late = sim.state == "fight" and sim.clock > Sim.CLOSE_AT - 6
	if late and V.dist(b.pos, map.orb) > math.max(2, sim.ring - 3) then go = map:toward(b.pos, map.orb)
	else
		local health = b.hp / b.max_hp
		local cup, altar
		if b.hp < b.cap - 10 then
			for _, c in sim.cups do
				local d = V.dist(c.pos, b.pos)
				if c.t <= 0 and d < (if health < 0.5 then 9 else 4) and (not cup or d < V.dist(cup, b.pos)) then cup = c.pos end
			end
		end
		if b.energy <= b:room() - 15 and self.skill > 1 then -- a side altar is worth a walk when nobody is near
			for _, a in sim.altars do
				local d = V.dist(b.pos, a.pos)
				local foe = if target then V.dist(target.pos, a.pos) else 99
				if a.t < 1.5 and d < (if target then 7 else 13) and foe > (if a.by == b.team and a.k > 0.5 then 3 else 8) and (sim.orb.hp <= 0 or V.dist(b.pos, sim.orb.pos) > d) and (not altar or d < V.dist(b.pos, altar)) then
					local rival = false
					for _, f in sim:friends(b) do if f ~= b and V.dist(f.pos, a.pos) < d then rival = true end end
					if not rival then altar = a.pos end
				end
			end
		end
		if cup then go = map:toward(b.pos, cup)
		elseif altar then go = if V.dist(b.pos, altar) > Sim.ALTAR_R * 0.45 then map:toward(b.pos, altar) else V.zero
		elseif target then
			local v = target.pos - b.pos
			local d, seen, near, across = V.len(v), map:clear(b.pos, target.pos), b.d.near, V.norm(V.side(v))
			if map:blocked(b.pos + across * (self.side * 0.9), b.r) then self.side = -self.side; self.side_t = math.max(self.side_t, 0.8) end
			if melee(b) then
				go = if d > near * 0.8 or not seen then map:toward(b.pos, target.pos) else across * (self.side * 0.8)
				if health < 0.3 and target.hp > b.hp and self.skill > 1 and d < 5 then go = self:_away(v) end
			elseif not seen then go = map:toward(b.pos, target.pos)
			elseif d > near + 1.5 then go = map:toward(b.pos, target.pos) + across * (self.side * 0.4)
			elseif d < near * 0.62 then go = self:_away(v) + across * (self.side * 0.5)
			else go = across * self.side end
			if target.st.styx and V.dot(target.face, -V.norm(v)) > -0.3 then -- nothing gets through from the front: round to the back
				go = map:toward(b.pos, map:spot(target.pos + V.turn(-target.face, self.side * 0.5) * math.clamp(near, 1.5, 4), b.r))
			end
			if sim.orb.hp > 0 and d > 4 and V.dist(b.pos, sim.orb.pos) < 7 and melee(b) and health > 0.4 then go = map:toward(b.pos, sim.orb.pos) end
			if b.d.role == "Support" then for _, f in sim:friends(b) do if f ~= b and V.dist(f.pos, b.pos) > 8 then go += V.norm(f.pos - b.pos) * 0.7 end end end
		elseif self.trail and health > 0.25 then go = map:toward(b.pos, self.trail)
		elseif sim.orb.hp > 0 then go = map:toward(b.pos, sim.orb.pos)
		elseif health < 0.4 and b.d.role ~= "Support" then go = V.zero
		else go = map:toward(b.pos, self.roam) end
	end
	local walk = V.limit(go + out, 1)
	if walk ~= V.zero then -- slide along what is in the way
		local way = V.norm(walk) * 0.7
		local function shut(p) return map:blocked(p, b.r * 0.8) or sim:bar(b, p) ~= nil end
		if shut(b.pos + way) then
			for _, a in { 0.6, -0.6, 1.2, -1.2, 1.9, -1.9 } do if not shut(b.pos + V.turn(way, a)) then walk = V.turn(walk, a); break end end
		end
	end
	self.walk = walk
end
function Brain:_away(v) -- backwards, but toward the middle rather than into a corner
	local b, orb = self.b, self.sim.map.orb
	return V.norm(-V.norm(v) + V.norm(orb - b.pos) * (if V.dist(b.pos, orb) > 9 then 0.7 else 0))
end

function Brain:_press(s, at)
	local b = self.b
	if b:cost(s) > 0 then self.saving = self.sim.rng:float() < 0.6 end
	b.cmd.press[s] = true
	self.aim_at = at
	if at then b.cmd.aim = at end
end

local ORDER = { "f", "ex1", "ex2", "r", "e", "m2", "q", "space" }
local LEAP = { kind = "", cast = 0.3 }
-- When to use what. Each says yes with a place to point at (or true for wherever the target is), or nothing.
local use = {}
function use.hit(me, c, a, s)
	if not c.safe then return nil end
	local far = if a.kind == "shot" then a.range * 0.92 else a.range + (a.rad or 0) * 0.5
	if c.d > far or (a.kind == "shot" and not c.seen) or (s == "f" and c.target.hp < 25) then return nil end
	return me:_lead(c.target, a)
end
function use.line(me, c, a) return if c.safe and c.seen and c.d < a.reach and c.d > 1 then me:_lead(c.target, a) else nil end
function use.engage_self(_, c) return c.target and c.d > 3 and c.d < 8 end
function use.near(_, c, a) return c.safe and c.d < (if a.kind == "shot" then a.range * 0.5 else (a.rad or a.reach or 3) * 0.8) end -- shots thrown all round have a thickness, not a width
function use.close(_, c, a) return if c.safe and c.seen and c.d < a.range + 0.8 then c.target.pos else nil end
function use.engage(me, c, a)
	local b = me.b
	if c.safe and c.d > 2.6 and c.d < a.range + 1.5 and (b.hp > b.max_hp * 0.3 or c.target.hp < 40) then return me:_lead(c.target, LEAP) end
	if c.target and c.hurt > b.max_hp * 0.7 and c.d < 3 then return b.pos + me:_away(c.target.pos - b.pos) * 7 end
	return nil
end
function use.escape(me, c)
	local b = me.b
	if c.close > 0 and (c.hurt > 40 or not melee(b)) and me.sim.rng:float() < 0.7 then
		local way = if c.target then me:_away(c.target.pos - b.pos) else V.new(0, -1)
		me.walk = way
		b.cmd.move = way
		return b.pos + way * 7
	end
	return nil
end
function use.peel(me, c, a)
	local b = me.b
	if melee(b) and (a.push or 0) >= 3 and b.hp > b.max_hp * 0.4 then return nil end -- no sense throwing away what you came for
	return if c.safe and c.d < (a.rad or a.reach or 3) then c.target.pos else nil
end
function use.guard(me, c) return (c.close > 0 or me:_incoming()) and c.hurt > 8 and me.sim.rng:float() < 0.6 end
use.counter = use.guard
function use.mend(me, c, a)
	local b, best, most = me.b, nil, 0
	for _, f in me.sim:friends(b) do
		if V.dist(f.pos, b.pos) <= a.range then
			local need = f.cap - f.hp
			if a.use == "guard_friend" then
				local bad = f.hp < f.max_hp * 0.6 or f.st.root ~= nil or f.st.burn ~= nil or f:helpless()
				need = if bad then f.max_hp - f.hp else 0
			end
			if need > (if a.use == "mend" then a.heal * 0.7 else 20) and (not best or need > most) then best, most = f, f.cap - f.hp end
		end
	end
	return best and best.pos
end
use.guard_friend = use.mend
function use.rescue(me, c, a)
	local b = me.b
	for _, f in me.sim:friends(b) do
		local d = V.dist(f.pos, b.pos)
		if f ~= b and f.hp < f.max_hp * 0.45 and d < a.range and d > 4 and c.close == 0 then return f.pos end
	end
	return nil
end
function use.mend_all(me, _, a, s)
	local b, need, at, n = me.b, 0, V.zero, 0
	local wide = math.max(a.range or 0, a.rad or 6) -- what lies round oneself has no range of its own
	if s == "f" and (a.dmg or 0) > 0 then for _, o in me.spotted do if V.dist(o.pos, b.pos) < (a.rad or 0) then need += 35 end end end -- it hurts them too
	for _, f in me.sim:friends(b) do
		if V.dist(f.pos, b.pos) < wide then
			need += if a.full == true then f.max_hp - f.hp else f.cap - f.hp
			at += f.pos
			n += 1
		end
	end
	if need > (if s == "f" then 110 else 26) or (s == "f" and b.hp < 60) then return if n > 0 then at / n else b.pos end
	return nil
end
Brain.USE = use

function Brain:_act()
	local b, sim, target, skill, rng = self.b, self.sim, self.target, self.skill, self.sim.rng
	if b:helpless() or b.move then return end
	if not b.cast then self.aim_at = nil end
	if b.cast and b.cast.slot ~= "m1" then return end
	if b.st.chance and target then -- a counter that worked: the second half of it
		local y = b.st.chance.slot
		if sim:can(b, y) then self:_press(y, if b:now(y).use == "escape" then b.pos + V.norm(b.pos - target.pos) * 6 else self:_lead(target, b:now(y))); return end
	end
	if target and target.st.counter and b.cast and skill > 1 and rng:float() < 0.5 then b.cmd.cancel = true; return end
	local c = { target = target, hurt = b.max_hp - b.hp, d = if target then V.dist(target.pos, b.pos) else 99, seen = target ~= nil and sim.map:clear(b.pos, target.pos), close = 0 }
	c.safe = target ~= nil and not target:untouchable() and not target.st.aegis and not target.st.block
	for _, o in self.spotted do if V.dist(o.pos, b.pos) < 3 then c.close += 1 end end
	local order = table.clone(ORDER)
	if skill > 1 then for _ = 1, rng:int(0, 2) do table.insert(order, 4, table.remove(order, 2)) end -- whichever of ex1, ex2 and r comes first gets the energy
	else
		for i = #order, 2, -1 do local j = rng:int(1, i); order[i], order[j] = order[j], order[i] end
	end
	for _, s in order do
		if not sim:can(b, s) then continue end
		if (s == "ex1" or s == "ex2" or s == "r") and skill > 1 and self.saving and b.hp > b.max_hp * 0.3 then continue end -- keeping it for the ultimate
		if skill == 1 and rng:float() < 0.5 then continue end
		local a = b.abil[s]
		local f = use[a.use or ""]
		local at = f and f(self, c, a, s)
		if at then self:_press(s, if at == true then nil else at); return end
	end
	local m = b.abil.m1
	local reach = m.reach or (m.range or 9) * 0.95
	local orb = sim.orb
	if orb.hp > 0 and V.dist(b.pos, orb.pos) < reach and (c.d > reach or not c.seen or (orb.hp < 30 and skill > 1)) and sim.map:clear(b.pos, orb.pos) then self:_press("m1", orb.pos)
	elseif c.safe and c.seen and c.d < reach + (if m.kind == "swing" then 0.7 else 0) then self:_press("m1") end
end
function Brain:_incoming()
	local b, sim = self.b, self.sim
	for _, s in sim.shots do
		if s.team ~= b.team and V.dist(s.pos, b.pos) < 4 and V.dot(V.norm(b.pos - s.pos), s.dir) > 0.9 and sim:lit(b, s.pos, 0.4) then return true end
	end
	return false
end
return Brain
