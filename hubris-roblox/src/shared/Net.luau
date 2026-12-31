--!nocheck
-- What goes over the wire. Small packets that may get lost (what a player presses, how the arena looks right now) are packed here by hand;
-- everything that must arrive goes through ordinary remotes as tables.
local V = require("./V")
local Heroes = require("./Heroes")
local Net = {}
Net.RATE = 2 -- a picture of the arena every second tick: 30 a second
Net.MOST = 980 -- bytes; Roblox drops an unreliable packet above 1000

-- every ability, and every part of one, by number
Net.KEYS, Net.KEY = {}, {}
local function list(a)
	table.insert(Net.KEYS, a.key)
	local names = {}
	for k, v in a do if type(v) == "table" and v.key then table.insert(names, k) end end
	table.sort(names)
	for _, k in names do list(a[k]) end
end
for _, h in Heroes.ORDER do
	for _, s in Heroes.SLOTS do list(Heroes.DATA[h][s]) end
	if Heroes.DATA[h].on_fall then list(Heroes.DATA[h].on_fall) end
end
for i, k in Net.KEYS do Net.KEY[k] = i end
Net.STATUS = { "aegis", "ambush", "bleed", "blind", "block", "brittle", "burn", "chance", "charm", "counter", "fear", "fury", "ghost", "glide", "haste", "hide", "hunt", "ink", "lift",
	"lure", "pact", "pair", "prophecy", "reborn", "regen", "root", "rot", "shield", "shove", "silence", "sleep", "slow", "stun", "steady", "styx", "venom", "watch", "wither", "immortal", "invuln" }
Net.STATE = { "boon", "ready", "fight", "over", "done" }
Net.MOVE = { "dash", "leap", "blink" }
local function index(l) local t = {}; for i, x in l do t[x] = i end; return t end
local STATUS_N, STATE_N, MOVE_N = index(Net.STATUS), index(Net.STATE), index(Net.MOVE)
local SLOTS, SLOT_N = Heroes.SLOTS, Heroes.INDEX

-- ---------------------------------------------------------------- a cursor over a buffer
local W = {}
W.__index = W
local function writer(n) return setmetatable({ b = buffer.create(n), at = 0, n = n }, W) end
local function reader(b) return setmetatable({ b = b, at = 0, n = buffer.len(b) }, W) end
function W:u8(x) buffer.writeu8(self.b, self.at, math.clamp(math.round(x), 0, 255)); self.at += 1 end
function W:i8(x) buffer.writei8(self.b, self.at, math.clamp(math.round(x), -127, 127)); self.at += 1 end
function W:u16(x) buffer.writeu16(self.b, self.at, math.clamp(math.round(x), 0, 65535)); self.at += 2 end
function W:i16(x) buffer.writei16(self.b, self.at, math.clamp(math.round(x), -32767, 32767)); self.at += 2 end
function W:f32(x) buffer.writef32(self.b, self.at, x); self.at += 4 end
function W:f64(x) buffer.writef64(self.b, self.at, x); self.at += 8 end
function W:cm(p) self:i16(p.x * 100); self:i16(p.y * 100) end -- a place, to the centimetre
function W:done() local out = buffer.create(self.at); buffer.copy(out, 0, self.b, 0, self.at); return out end
function W:ru8() local x = buffer.readu8(self.b, self.at); self.at += 1; return x end
function W:ri8() local x = buffer.readi8(self.b, self.at); self.at += 1; return x end
function W:ru16() local x = buffer.readu16(self.b, self.at); self.at += 2; return x end
function W:ri16() local x = buffer.readi16(self.b, self.at); self.at += 2; return x end
function W:rf32() local x = buffer.readf32(self.b, self.at); self.at += 4; return x end
function W:rf64() local x = buffer.readf64(self.b, self.at); self.at += 8; return x end
function W:rcm() local x = self:ri16(); return V.new(x / 100, self:ri16() / 100) end
local function turnOut(a) return (a % V.TAU) / V.TAU * 256 % 256 // 1 end
local function turnIn(n) return V.wrap(n / 256 * V.TAU) end

-- ---------------------------------------------------------------- what a player does
Net.TAPS = table.clone(SLOTS)
table.insert(Net.TAPS, "mark")
table.insert(Net.TAPS, "cancel")
-- taps are counted, never sent once: if a packet is lost the next one still tells of the press
function Net.packInput(seq, cmd, taps)
	local w = writer(32)
	w:u16(seq % 65536)
	w:i8(cmd.move.x * 100); w:i8(cmd.move.y * 100)
	w:cm(cmd.aim)
	local hold = 0
	for i, s in SLOTS do if cmd.hold[s] then hold += 2 ^ (i - 1) end end
	w:u16(hold)
	for i in Net.TAPS do w:u8((taps[i] or 0) % 256) end
	return w:done()
end
function Net.readInput(b)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 10 + #Net.TAPS then return nil end
	local r = reader(b)
	local x = { seq = r:ru16() }
	x.move = V.limit(V.new(r:ri8() / 100, r:ri8() / 100), 1)
	x.aim = r:rcm()
	x.hold = {}
	local hold = r:ru16()
	for i, s in SLOTS do if bit32.btest(hold, 2 ^ (i - 1)) then x.hold[s] = true end end
	x.taps = {}
	for i in Net.TAPS do x.taps[i] = r:ru8() end
	return x
end
function Net.later(a, b) return (a - b) % 65536 < 32768 and a ~= b end -- counters go round

-- ---------------------------------------------------------------- the arena as one player may see it
function Net.seen(sim, me, o) -- a foe out of sight or hidden is simply not sent
	if o.team == me.team then return true end
	if o.st.hide then return false end
	return sim:shown(me, o, 0.1)
end

function Net.pack(sim, me, ack, age)
	local w = writer(2048)
	w:f64(sim.time)
	w:u8(STATE_N[sim.state])
	w:u16(sim.clock * 100)
	w:u8(sim.round_n); w:u8(sim.score[1]); w:u8(sim.score[2])
	w:u16(sim.ring * 100)
	w:u8(math.max(0, sim.orb.hp)); w:u8(math.max(0, sim.orb.t) * 10)
	for _, c in sim.cups do w:u8(math.max(0, c.t) * 10) end
	for _, a in sim.altars do w:u8(math.max(0, a.t) * 10); w:u8(a.by); w:u8(a.k * 200) end
	w:u16(ack); w:u8(age)
	for _, b in sim.bodies do
		local see = Net.seen(sim, me, b)
		local st = 0
		for n in b.st do if STATUS_N[n] then st += 1 end end
		w:u8((if see then 1 else 0) + (if b.alive then 2 else 0) + (if b.offer then 4 else 0) + (if see and b.cast then 8 else 0) + (if see and b.move then 16 else 0) + (if see and b.stream then 32 else 0) + (if b.seed_at then 64 else 0) + (if b.second then 128 else 0))
		if not see then continue end
		w:cm(b.pos); w:u8(turnOut(V.angle(b.face)))
		w:i8(b.vel.x * 5); w:i8(b.vel.y * 5)
		w:u16(b.hp * 10); w:u16(b.cap * 10); w:u8(b.energy); w:u8(b.combo)
		if b.cast then w:u8(SLOT_N[b.cast.slot]); w:u8(b.cast.t * 100); w:u8(b.cast.all * 100) end
		if b.move then
			local m = b.move
			w:u8(MOVE_N[m.kind] + (SLOT_N[m.slot] or 0) * 8)
			w:u8(if m.kind == "dash" then m.left * 10 else math.min(1, m.t / m.all) * 200)
			w:u8(if m.kind == "dash" then 0 else m.all * 100)
			w:cm(if m.kind == "dash" then m.dir * 100 else m.to)
			if m.kind ~= "dash" then w:cm(m.from) end
		end
		if b.stream then w:u8(SLOT_N[b.stream.slot] or 0) end
		w:u8(st)
		for n, x in b.st do
			if not STATUS_N[n] then continue end
			w:u8(STATUS_N[n]); w:u8(math.min(25.5, x.t) * 10); w:u8(math.min(25.5, x.all or x.t) * 10); w:u8(if n == "shield" then x.p else math.abs(x.p or 0) * 100)
		end
	end
	-- what only you know about yourself
	w:f32(me.pos.x); w:f32(me.pos.y); w:f32(me.vel.x); w:f32(me.vel.y)
	w:f32(me.energy); w:u8(me.rest * 100)
	for _, s in SLOTS do w:u16(me.cd[s] * 100) end
	w:u8(if me.st.chance then SLOT_N[me.st.chance.slot] else 0)
	w:u8(me.watch)
	-- marks on the ground first: they are what hurts next
	local at = w.at
	w:u8(0)
	local n = 0
	for _, z in sim.zones do
		local key = Net.KEY[z.a.key]
		if not key or w.at > Net.MOST - 20 or n >= 40 then continue end
		if z.a.trap and z.team ~= me.team and V.dist(z.pos, me.pos) > 3.5 then continue end -- a foe's trap shows only up close
		if z.team ~= me.team and not sim:lit(me, z.pos, z.rad, 0.1) then continue end
		n += 1
		w:u16(z.id % 65536); w:u16(key); w:u8(z.by + (if z.a.mighty then 128 else 0)); w:cm(z.pos); w:u8(z.rad * 20)
		w:u8(math.max(0, z.delay) * 100); w:u8(z.wait * 100); w:u8(math.clamp(z.life, 0, 25) * 10); w:u8(turnOut(V.angle(z.side)))
	end
	buffer.writeu8(w.b, at, n)
	at = w.at
	w:u8(0)
	n = 0
	for _, s in sim.shots do
		local key = Net.KEY[s.a.key]
		if not key or w.at > Net.MOST - 12 or n >= 60 then continue end
		if s.team ~= me.team and not sim:lit(me, s.pos, s.rad, 0.1) then continue end
		n += 1
		w:u16(s.id % 65536); w:u16(key); w:u8(s.by + (if s.team == 2 then 128 else 0)); w:cm(s.pos); w:u8(turnOut(V.angle(s.dir))); w:u8(s.rad * 40)
	end
	buffer.writeu8(w.b, at, n)
	return w:done()
end

function Net.read(b, cups, altars, bodies, me) -- how many of each there are comes with the set-up
	local r = reader(b)
	local s = { time = r:rf64(), state = Net.STATE[r:ru8()], clock = r:ru16() / 100, round_n = r:ru8(), score = { r:ru8(), r:ru8() }, ring = r:ru16() / 100, orb = r:ru8(), orb_t = r:ru8() / 10, cups = {}, altars = {}, bodies = {}, zones = {}, shots = {} }
	for i = 1, cups do s.cups[i] = r:ru8() / 10 end
	for i = 1, altars do s.altars[i] = { t = r:ru8() / 10, by = r:ru8(), k = r:ru8() / 200 } end
	s.ack = r:ru16(); s.age = r:ru8()
	for i = 1, bodies do
		local f = r:ru8()
		local has = function(n) return bit32.btest(f, n) end
		local o = { see = has(1), alive = has(2), offer = has(4), seed = has(64), second = has(128) }
		s.bodies[i] = o
		if not o.see then continue end
		o.pos = r:rcm(); o.face = turnIn(r:ru8())
		o.vel = V.new(r:ri8() / 5, r:ri8() / 5)
		o.hp = r:ru16() / 10; o.cap = r:ru16() / 10; o.energy = r:ru8(); o.combo = r:ru8()
		if has(8) then o.cast = { slot = SLOTS[r:ru8()], t = r:ru8() / 100, all = r:ru8() / 100 } end
		if has(16) then
			local k = r:ru8()
			local m = { kind = Net.MOVE[k % 8], slot = SLOTS[k // 8] or "", a = {} }
			local x, all, p = r:ru8(), r:ru8() / 100, r:rcm()
			if m.kind == "dash" then m.left = x / 10; m.dir = p else m.k = x / 200; m.all = all; m.t = m.k * all; m.to = p; m.from = r:rcm() end
			o.move = m
		end
		if has(32) then o.stream = SLOTS[r:ru8()] end
		o.st = {}
		for _ = 1, r:ru8() do
			local n = Net.STATUS[r:ru8()]
			local x = { t = r:ru8() / 10, all = r:ru8() / 10, p = r:ru8() / 100, by = i }
			if n == "shield" then x.p *= 100 end
			o.st[n] = x
		end
	end
	local own = { pos = V.new(r:rf32(), r:rf32()), vel = V.new(r:rf32(), r:rf32()), energy = r:rf32(), rest = r:ru8() / 100, cd = {} }
	for _, k in SLOTS do own.cd[k] = r:ru16() / 100 end
	own.chance = SLOTS[r:ru8()]
	own.watch = r:ru8()
	s.own = own
	for _ = 1, r:ru8() do
		local z = { id = r:ru16() }
		local a = Heroes.find(Net.KEYS[r:ru16()])
		local by = r:ru8()
		z.a = a; z.mighty = by >= 128; z.by = by % 128
		z.pos = r:rcm(); z.rad = r:ru8() / 20; z.delay = r:ru8() / 100; z.wait = r:ru8() / 100; z.life = r:ru8() / 10
		z.angle = turnIn(r:ru8())
		table.insert(s.zones, z)
	end
	for _ = 1, r:ru8() do
		local x = { id = r:ru16() }
		x.a = Heroes.find(Net.KEYS[r:ru16()])
		local by = r:ru8()
		x.team = if by >= 128 then 2 else 1
		x.by = by % 128
		x.pos = r:rcm(); x.dir = V.of(turnIn(r:ru8())); x.rad = r:ru8() / 40
		table.insert(s.shots, x)
	end
	return s
end

-- Which of what happened may this player know about? A foe out of sight must not give themselves away.
local MINE = { mark = true }
local ALWAYS = { count = true, round = true, won = true, done = true, closing = true, orb = true, altar = true, fall = true, rise = true, orbhit = true, boon = true }
local NEVER = { gone = true }
local AT = { boom = 4, burst = 4, dust = 2, pop = 3, snd = 3 }
function Net.tells(sim, me, e)
	local n = e[1]
	if NEVER[n] then return false end
	if ALWAYS[n] then return true end
	if MINE[n] then return sim.bodies[e[2]].team == me.team end
	if AT[n] then return sim:lit(me, e[AT[n]], 1, 0.1) end
	local b = sim.bodies[e[2]]
	return b ~= nil and Net.seen(sim, me, b)
end
return Net
