--!nocheck
-- What each kind of ability does. The numbers are in Data.
local V = require("./V")
local Heroes = require("./Heroes")
local Form = require("./Form")
local SLOTS = Heroes.SLOTS
local rad = math.rad
local Kits = {}

function Kits.reach(b, far) return b.pos + V.limit(b.cmd.aim - b.pos, far) end

function Kits.friend(sim, b, far) -- the friend nearest the cursor; yourself when nobody is near it
	local best, d = b, V.dist(b.cmd.aim, b.pos)
	for _, o in sim:friends(b) do
		local x = V.dist(o.pos, b.cmd.aim)
		if x < d and V.dist(o.pos, b.pos) <= far then best = o; d = x end
	end
	return best
end

local function give(sim, t, list, by)
	for _, x in list or {} do sim:status(t, x[1], x[2], x[3] or 0, by) end
end

function Kits.setOff(sim, b, slot, a) -- leaps, blinks and dashes; a player's own screen does this before the server has answered
	if a.kind == "dash" then
		local way = if V.len(b.cmd.move) > 0.1 and not a.dmg then V.norm(b.cmd.move) else b:aim_dir()
		b.move = { kind = "dash", dir = way, left = a.range, a = a, hit = {}, safe = a.safe, slot = slot }
		b.face = way
	else
		b.move = { kind = a.kind, from = b.pos, to = sim.map:spot(Kits.reach(b, a.range), b.r), t = 0, all = a.time or (if a.kind == "leap" then 0.45 else 0.08), a = a, slot = slot }
	end
end

local go = {}
function Kits.go(sim, b, slot, a)
	if a.snd and (a.delay or 0) <= 0 then sim:snd(a.snd, b.pos, a.via) end
	give(sim, b, a.own, b)
	if a.leave and a.kind ~= "leap" and a.kind ~= "blink" then sim:zone(b, a.leave, b.pos) end
	if a.stream then b.stream = { a = a, left = a.stream[1], gap = a.stream[2], t = 0, slot = slot }; return end
	go[a.kind](sim, b, slot, a, b.face)
end

function go.swing(sim, b, slot, a, dir) Kits.swing(sim, b, slot, a, dir) end
function go.nova(sim, b, _, a, dir)
	local way = Form.turned(a, dir)
	sim:ev({ "nova", b.id, a.key, b.pos, a.rad, V.angle(way) })
	for _, t in sim.bodies do
		if t.alive and Form.out(a, a.rad, way, t.pos - b.pos) < t.r * 0.5 then sim:touch(b, t, a, V.norm(t.pos - b.pos)) end
	end
	if Form.out(a, a.rad, way, sim.orb.pos - b.pos) < 0 then sim:hitOrb(b, a.dmg or 0) end
end
function go.shot(sim, b, _, a, dir) Kits.fan(sim, b, a, dir) end
function go.lob(sim, b, _, a) sim:zone(b, a, Kits.reach(b, a.range)) end
function go.zone(sim, b, _, a, dir)
	sim:zone(b, a, if a.here then b.pos elseif a.wall then b.pos + dir * 1.6 else Kits.reach(b, a.range))
end
function go.friend(sim, b, _, a, dir)
	local t = Kits.friend(sim, b, a.range)
	if t == b or not a.speed then sim:touch(b, t, a, dir) else sim:shot(b, a, dir, nil, t.id) end
	if a.both and t ~= b then sim:touch(b, b, a, dir); sim:ev({ "beam", b.id, b.pos, t.pos, a.key }) end
end
function go.self(sim, b, _, a, dir) sim:touch(b, b, a, dir) end
function go.leap(sim, b, slot, a)
	if a.leave then Kits.go(sim, b, slot, a.leave) end
	Kits.setOff(sim, b, slot, a)
	sim:ev({ "dust", b.pos })
end
go.blink = go.leap
function go.dash(sim, b, slot, a)
	Kits.setOff(sim, b, slot, a)
	if not a.take then return end
	for _, o in sim:friends(b) do -- whoever is close enough comes along
		if o ~= b and V.dist(o.pos, b.pos) <= a.take and not o.move then
			o.cast = nil
			o.move = { kind = "dash", dir = b.move.dir, left = a.range, a = { speed = a.speed, rider = b.id, seat = V.limit(o.pos - b.pos, 1.1) }, hit = {}, safe = true, slot = "" }
			sim:ev({ "dust", o.pos })
		end
	end
end
function go.chain(sim, b, _, a)
	local at, seen, far, first = b.pos, {}, a.range, true
	for _ = 1, a.jumps do
		local best = nil
		for _, t in sim:foes(b) do
			if not seen[t.id] and not t.st.hide and V.dist(t.pos, at) <= far and sim.map:clear(at, t.pos)
				and not (first and math.abs(V.between(b.face, t.pos - b.pos)) > 0.5)
				and (not best or V.dist(t.pos, at) < V.dist(best.pos, at)) then best = t end
		end
		if not best then break end
		sim:ev({ "zap", b.id, at, best.pos, a.key })
		sim:touch(b, best, a, V.norm(best.pos - at))
		seen[best.id] = true
		at, far, first = best.pos, 5, false
	end
	if first then sim:ev({ "zap", b.id, b.pos, b.pos + b.face * a.range * 0.8, a.key }) end
end
function go.seed(sim, b, slot, a, dir)
	if b.seed_at then
		b.move = { kind = "blink", from = b.pos, to = b.seed_at, t = 0, all = 0.12, a = { land = { kind = "self", heal = a.heal, via = a.via, key = a.key } }, slot = slot }
		b.seed_at = nil
	else
		b.seed_at = b.pos
		sim:zone(b, { kind = "zone", life = a.life, rad = 0.6, seed = true, every = 9, via = a.via, key = a.key }, b.pos)
		local way = if V.len(b.cmd.move) > 0.1 then V.norm(b.cmd.move) else dir
		b.move = { kind = "dash", dir = way, left = a.range, a = { speed = 17 }, hit = {}, safe = true, slot = slot }
	end
end
function go.fetch(sim, b, _, a, dir) -- bring a friend to your side
	local t = Kits.friend(sim, b, a.range)
	if t ~= b then t.move = { kind = "blink", from = t.pos, to = sim.map:spot(b.pos - dir * 1.2, t.r), t = 0, all = 0.15, a = {}, slot = "" } end
	sim:touch(b, t, a, dir)
end

Kits.LINGER = 0.2 -- how long a blow stays live after it lands: whoever steps into it in that time is hit too, and once only
local function inCone(b, dir, p, r, a)
	local v = p - b.pos
	local d = V.len(v)
	if d > a.reach + r then return false end
	return d < 0.8 or math.abs(V.between(dir, v)) <= rad(a.cone * 0.5) + math.asin(math.clamp(r / d, 0, 1))
end
local function strike(sim, b, a, hit, dir, done)
	for _, t in sim.bodies do
		if t ~= b and not done[t.id] and t.alive and (t.team ~= b.team or a.heal) and inCone(b, dir, t.pos, t.r, hit) and sim.map:clear(b.pos, t.pos) then
			done[t.id] = true
			sim:touch(b, t, hit, dir, 1, true)
		end
	end
end
function Kits.swing(sim, b, slot, a, dir)
	local hit, step = a, -1
	if slot == "m1" and Heroes.fights(b.hero) then -- one blow of a chain; the last is the heavy one
		step = b.combo
		hit = Heroes.blow(b.hero, step, a)
		b.combo = (step + 1) % Heroes.links(b.hero)
		b.combo_t = Heroes.WAIT
	end
	local last = step >= 0 and b.combo == 0
	sim:ev({ "swing", b.id, a.key, hit.reach, hit.cone, last, step, V.angle(dir), hit.thick })
	local done = {}
	strike(sim, b, a, hit, dir, done)
	if not a.stream and not hit.beam and not hit.puff then b.swipe = { a = a, hit = hit, t = Kits.LINGER, done = done } end
	if inCone(b, dir, sim.orb.pos, 0.7, hit) then sim:hitOrb(b, hit.dmg or 0) end
end
function Kits.linger(sim, b, dt)
	b.swipe.t -= dt
	if b.swipe.t <= 0 then b.swipe = nil; return end
	strike(sim, b, b.swipe.a, b.swipe.hit, b.face, b.swipe.done)
end

function Kits.fan(sim, b, a, dir)
	local n = a.count or 1
	for i = 0, n - 1 do sim:shot(b, a, V.turn(dir, rad((a.spread or 0) * (i - (n - 1) * 0.5)))) end
end

-- A counter that worked. Besides what it does to whoever struck, each has something of its own.
-- `from` put the guard up: yourself, or a friend on you.
function Kits.riposte(sim, b, by, from, blow)
	local who = from or b
	for _, s in SLOTS do
		local a = who.abil[s]
		local x = a.riposte
		if x then
			local near = V.dist(by.pos, b.pos) < 12
			sim:ev({ "riposte", b.id, by.id, x.key })
			if x.jump and near then
				sim:ev({ "dust", b.pos })
				b.pos = sim.map:spot(by.pos - by.face * 1.1, b.r)
				b.was = b.pos
				b.face = V.norm(by.pos - b.pos)
				sim:ev({ "dust", b.pos })
			end
			if x.blast then
				local n = table.clone(x.blast)
				n.kind = "nova"; n.gain = 0
				Kits.go(sim, b, s, n)
			else
				local n = table.clone(x)
				n.kind = "riposte"
				if x.owe then n.dmg = (x.dmg or 0) + blow * x.owe end
				sim:touch(b, by, n, V.norm(by.pos - b.pos))
				sim:ev({ "beam", b.id, b.pos, by.pos, x.key })
				if x.throw and by.alive and not by:untouchable() and not by.st.steady then
					sim:shove(by, if b.human then V.limit(b.cmd.aim - by.pos, x.throw) else V.norm(by.pos - b.pos) * x.throw)
				end
			end
			if x.drink then sim:heal(b, blow * x.drink, who) end
			if x.bank then sim:status(b, "ambush", 5, math.min(30, x.bank + blow), b) end
			if x.sap then
				local n = math.min(by.energy, x.sap)
				sim:gain(by, -n)
				sim:gain(b, n)
			end
			if x.energy then sim:gain(b, x.energy) end
			if x.hold_up then for _, k in SLOTS do if k ~= "m1" and by.cd[k] > 0 then by.cd[k] += x.hold_up end end end
			if x.dull then by.cd.m1 = math.max(by.cd.m1, x.dull); by.cast = nil; sim:ev({ "num", by.id, 0, "dull" }) end
			if x.rush then for _, k in SLOTS do if k ~= s then b.cd[k] = math.max(0, b.cd[k] - x.rush) end end end
			for _, k in x.ready or {} do b.cd[k] = 0 end
			if x.ring then for _, o in sim:friends(b) do if V.dist(o.pos, b.pos) < 6 then give(sim, o, x.ring, b) end end end
			if x.spray then
				local n, way, one = x.spray.n or 8, V.norm(by.pos - b.pos), table.clone(x.spray)
				one.gain = 0
				for i = 0, n - 1 do sim:shot(b, one, V.turn(way, if x.spray.ahead then rad(x.spray.ahead) * (i - (n - 1) * 0.5) else V.TAU * i / n)) end
			end
			if x.leave then sim:zone(b, x.leave, b.pos) end
			if x.trade and near and by.alive and not by.st.steady then
				local mine = b.pos
				b.pos = sim.map:spot(by.pos, b.r)
				by.pos = sim.map:spot(mine, by.r)
				by.was = by.pos
				b.was = b.pos
			end
			if x.back then
				sim:ev({ "dust", b.pos })
				b.move = { kind = "blink", from = b.pos, to = sim.map:spot(b.pos + V.norm(b.pos - by.pos) * x.back, b.r), t = 0, all = 0.12, a = {}, slot = "" }
			end
			give(sim, b, x.own, b)
			if x["then"] and who == b then
				local w = x["then"].wait or 2
				b.st.chance = { t = w, all = w, p = 0, slot = s, by = b.id }
			end
			return
		end
	end
end

function Kits.stream(sim, b, dt)
	local s = b.stream
	s.t -= dt
	if s.t > 0 then return end
	s.t += s.gap
	s.left -= 1
	local a = s.a
	if a.snd then sim:snd(a.snd, b.pos, a.via) end
	if a.kind == "swing" then Kits.swing(sim, b, s.slot, a, b:aim_dir())
	elseif a.kind == "lob" then sim:zone(b, a, Kits.reach(b, a.range))
	elseif a.kind == "shot" then
		local one = a
		if a.looks then -- each one is somebody else
			one = table.clone(a)
			one.look = a.looks[(s.left + 1) % #a.looks + 1]
		end
		sim:shot(b, one, V.turn(b:aim_dir(), sim.rng:range(-1, 1) * rad(a.spread or 0)))
	elseif a.kind == "nova" then
		sim:ev({ "nova", b.id, a.key, b.pos, a.rad, V.angle(b.face) })
		for _, t in sim.bodies do if t ~= b and t.alive and V.dist(t.pos, b.pos) < a.rad then sim:touch(b, t, a, V.norm(t.pos - b.pos)) end end
	elseif a.kind == "self" then sim:touch(b, b, a, b.face) end
	if s.left <= 0 and b.stream == s then b.stream = nil end
end

local function land(sim, b, m) if m.a.land then Kits.go(sim, b, m.slot, m.a.land) end end
function Kits.carry(sim, b, dt) -- leaps, blinks and dashes under way
	local m = b.move
	local a = m.a
	if m.kind == "dash" then
		local v = (a.speed or 16) * dt
		local to = b.pos + m.dir * v
		b.vel = m.dir * ((a.speed or 16) * 0.5)
		if a.rider then -- passengers crowd round whoever leads, and get off when they stop
			local lead = sim.bodies[a.rider]
			b.pos = V.lerp(b.pos, lead.pos + a.seat, 0.35)
			m.left = if lead.move and lead.move.kind == "dash" then m.left - v else 0
		elseif sim.map:solid(to, b.r * 0.8) or sim:bar(b, to) then
			m.left = 0
			if a.crash then Kits.go(sim, b, m.slot, a.crash) end
		else
			b.pos = to
			m.left -= v
		end
		if a.dmg or a.fx then
			for _, t in sim:foes(b) do
				if not m.hit[t.id] and V.dist(t.pos, b.pos) <= t.r + b.r + 0.25 then
					m.hit[t.id] = true
					if not t:untouchable() then
						sim:touch(b, t, a, m.dir, 1, true)
						if a.stop then m.left = 0 end
					end
				end
			end
		end
		if m.left <= 0 then
			b.move = nil
			b.pos = sim.map:spot(b.pos, b.r)
			land(sim, b, m)
		end
		return
	end
	m.t += dt
	b.pos = V.lerp(m.from, m.to, math.min(1, m.t / m.all))
	b.vel = V.zero
	if m.t >= m.all then
		b.pos = m.to
		b.move = nil
		land(sim, b, m)
	end
end
return Kits
