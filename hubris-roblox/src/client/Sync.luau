--!nocheck
-- The arena on this screen: a copy of the rules' state, kept right by what the server sends.
-- Your own champion moves at once and is nudged back to where the server has it; everybody else is shown a tenth of a second late, smoothly.
local Shared = game.ReplicatedStorage.Shared
local V = require(Shared.V)
local Heroes = require(Shared.Heroes)
local Sim = require(Shared.Sim)
local Net = require(Shared.Net)
local Sync = {}
Sync.__index = Sync
Sync.LATE = 0.1
local SLOTS = Heroes.SLOTS
local FORCED = { shove = true, charm = true, fear = true, lure = true, lift = true, stun = true, sleep = true }

function Sync.new(start)
	local sim = Sim.new(start.arena, 1)
	sim.practice = start.practice
	for i, c in start.cast do
		local b = sim:add(c.hero, c.team, c.name)
		Heroes.wear(b, c.runes)
		b.dye, b.human, b.patron, b.title, b.fall = c.dye, c.human, c.patron, c.title, c.fall
		for _, n in start.boons[i] or {} do Sync.learn(b, n) end
		b.see = false
	end
	return setmetatable({ sim = sim, me = sim.bodies[start.you], snaps = {}, seq = 0, past = {}, sent = {}, taps = table.create(#Net.TAPS, 0), offset = nil, rtt = 0.08, tried = {}, debt = 0, news = {}, began = {},
		shots = {}, zones = {}, started = os.clock() }, Sync)
end
function Sync.learn(b, name)
	for _, l in { b.d.boons, Heroes.COMMON } do
		for _, x in l do if x[1] == name then Heroes.apply(b, x[3]); table.insert(b.boons, name); return x end end
	end
	return nil
end

function Sync:tap(slot) self.taps[table.find(Net.TAPS, slot)] += 1 end

function Sync:snap(buf)
	local sim, me = self.sim, self.me
	local ok, s = pcall(Net.read, buf, #sim.cups, #sim.altars, #sim.bodies, me)
	if not ok then return end
	local newest = self.snaps[#self.snaps]
	if newest and s.time <= newest.time then return end -- late: something newer has come already
	s.got = os.clock()
	local off = s.time - s.got
	if not self.offset or math.abs(off - self.offset) > 0.4 then self.offset = off else self.offset += (off - self.offset) * (if off > self.offset then 0.2 else 0.03) end
	table.insert(self.snaps, s)
	while #self.snaps > 40 do table.remove(self.snaps, 1) end
	local was = sim.state
	sim.state, sim.clock, sim.round_n, sim.score, sim.ring = s.state, s.clock, s.round_n, s.score, s.ring
	sim.orb.hp, sim.orb.t = s.orb, s.orb_t
	for i, c in sim.cups do c.t = s.cups[i] end
	for i, a in sim.altars do a.t, a.by, a.k = s.altars[i].t, s.altars[i].by, s.altars[i].k end
	for i, o in s.bodies do
		local b = sim.bodies[i]
		b.alive, b.offering, b.second = o.alive, o.offer, o.second
		if o.see then b.hp, b.cap = o.hp, o.cap; if b ~= me then b.energy, b.combo = o.energy, o.combo end end
	end
	sim.zones = {} -- walls stand in your way here too
	for _, z in s.zones do
		local by = sim.bodies[z.by]
		z.team = if by then by.team else 0
		z.side = V.of(z.angle) * (if z.a.wall then z.rad else 1)
		table.insert(sim.zones, z)
	end
	self:_own(s, was)
end

function Sync:_own(s, was)
	local sim, b = self.sim, self.me
	local o, own, now = s.bodies[b.id], s.own, os.clock()
	b.watch = own.watch
	if self.sent[s.ack] then
		self.rtt += (math.clamp(now - self.sent[s.ack] - s.age / 60, 0.01, 0.6) - self.rtt) * 0.1
	end
	local quiet = self.rtt + 0.15
	b.seed_at = nil
	if o.seed then for _, z in s.zones do if z.a.kind == "seed" and z.by == b.id then b.seed_at = z.pos end end end
	if not o.alive or (s.state ~= "fight" and s.state ~= "over") or was ~= s.state then
		b.pos, b.vel = own.pos, own.vel
		if was ~= s.state or not o.alive then b.was, b.cast, b.move, b.combo = own.pos, nil, nil, 0; table.clear(self.past) end
		b.st = if o.alive then o.st else {}
		b.words = b.st
		b.energy = own.energy
		for _, k in SLOTS do b.cd[k] = own.cd[k] end
		return
	end
	local forced = false
	for n in o.st do if FORCED[n] then forced = true end end
	b.words = o.st -- for the bar over your head
	b.st = table.clone(o.st)
	if o.st.charm or o.st.fear or o.st.lure or o.st.shove then -- where to is known to the server alone: stand, and be moved
		b.st.charm, b.st.fear, b.st.lure, b.st.shove = nil, nil, nil, nil
		b.st.stun = { t = 0.2, all = 0.2, p = 0, by = b.id }
	end
	if own.chance then b.st.chance = { t = 1, all = 2, p = 0, slot = own.chance, by = b.id } end
	local spent = false
	for _, k in SLOTS do
		if now - (self.tried[k] or 0) > quiet then b.cd[k] = math.max(0, own.cd[k] - self.rtt) elseif b.abil[k].cost then spent = true end
	end
	if not spent then b.energy = own.energy end
	if now - (self.tried.m1 or 0) > quiet then b.combo = o.combo end
	if o.cast and not b.cast and now - (self.tried[o.cast.slot] or 0) > quiet then b.cast = o.cast
	elseif b.cast and not o.cast and now - (self.tried[b.cast.slot] or 0) > quiet then b.cast = nil end
	-- where I was when the server had read as much from me as it has now
	local at = (s.ack + s.age) % 65536
	local mine = self.past[at] or self.past[(at - 1) % 65536]
	local off = own.pos - (mine or b.pos)
	if o.move and o.move.slot == "" then forced = true end
	local far = V.len(off)
	if far > 3.5 then
		b.pos += off
		b.was = b.pos
		if o.move == nil then b.move = nil end
		self:_shift(off)
	elseif far > 0.02 then
		local by = off * (if forced then 0.5 elseif far > 1 then 0.35 else 0.18)
		b.pos += by
		b.was += by
		self:_shift(by)
	end
end
function Sync:_shift(by) for k, p in self.past do self.past[k] = p + by end end

-- One tick of your own champion. cmd = {move, aim, hold, press}. Returns a packet for the server every second time.
function Sync:tick(cmd)
	local sim, b = self.sim, self.me
	self.seq = (self.seq + 1) % 65536
	b.cmd.move, b.cmd.aim, b.cmd.hold = cmd.move, cmd.aim, cmd.hold
	b.cmd.press = cmd.press or {}
	b.cmd.cancel = cmd.cancel or false
	b.was = b.pos
	for _, x in sim:guess(b, Sim.DT) do
		self.tried[x[2]] = os.clock()
		table.insert(self.began, x)
		if x[1] == "loose" and x[2] == "m1" then x.combo = b.combo; b.combo = (b.combo + 1) % Heroes.links(b.hero); b.combo_t = Heroes.WAIT end
	end
	if b.alive and not b:helpless() and not b.move and (sim.state == "fight" or sim.state == "over") then b.face = V.norm(V.slerp(b.face, b:aim_dir(), math.min(1, Sim.DT * 22)))
	elseif sim.state == "ready" then b.face = b:aim_dir() end
	self.past[self.seq] = b.pos
	self.past[(self.seq - 90) % 65536] = nil
	self.sent[self.seq] = os.clock()
	self.sent[(self.seq - 90) % 65536] = nil
	if self.seq % 2 == 0 then return Net.packInput(self.seq, b.cmd, self.taps) end
	return nil
end

local function height(m) -- how high a leap is just now, in metres
	if not m or m.kind == "dash" then return 0 end
	local k = if m.k then m.k else math.min(1, m.t / math.max(0.01, m.all))
	return if m.kind == "leap" then math.sin(k * math.pi) * 1.9 else 0
end

-- Everybody else, and what flies, at this very picture. alpha: how far we are between two ticks of our own.
function Sync:frame(alpha)
	local sim, me = self.sim, self.me
	local l = self.snaps
	me.at = V.lerp(me.was, me.pos, alpha)
	me.up = height(me.move)
	me.see = true
	if #l == 0 or not self.offset then return end
	local t = os.clock() + self.offset - Sync.LATE
	self.now = t
	local a, b = l[1], l[#l]
	for i = #l, 1, -1 do if l[i].time <= t then a = l[i]; b = l[i + 1] or l[i]; break end end
	while l[2] and l[2].time < t - 0.3 do table.remove(l, 1) end
	local k = if b.time > a.time then math.clamp((t - a.time) / (b.time - a.time), 0, 1) else 0
	local over = if b == a then math.clamp(t - a.time, 0, 0.12) else 0 -- nothing newer yet: carry on as they were going
	for i, o in sim.bodies do
		local x, y = a.bodies[i], b.bodies[i]
		if o == me then continue end
		o.see = x.see and x.alive
		if not x.see then continue end
		if y.see and V.dist(x.pos, y.pos) < 4 then
			o.at = V.lerp(x.pos, y.pos, k) + x.vel * over
			o.angle = x.face + V.wrap(y.face - x.face) * k
			o.vel = V.lerp(x.vel, y.vel, k)
			local u, v = height(x.move), height(y.move)
			o.up = u + (v - u) * k
		else o.at, o.angle, o.vel, o.up = x.pos, x.face, x.vel, height(x.move) end
		o.pos, o.face = o.at, V.of(o.angle)
		o.st, o.move, o.stream = x.st, x.move, x.stream and { slot = x.stream, a = o.abil[x.stream] }
		o.cast = x.cast
	end
	local mine = l[#l].bodies[me.id]
	me.stream = mine.stream and { slot = mine.stream, a = me.abil[mine.stream] } or nil
	me.angle = V.angle(me.face)
	-- shots: carried on along their way from the last picture they were in
	table.clear(self.shots)
	local later = {}
	for _, s in b.shots do later[s.id] = s end
	for _, s in a.shots do
		local n = later[s.id]
		s.at = if n and n ~= s then V.lerp(s.pos, n.pos, k) elseif b == a then s.pos + s.dir * ((s.a.speed or 0) * over) else nil
		if s.at then table.insert(self.shots, s) end
		later[s.id] = nil
	end
	-- marks on the ground as early as we know of them: that is what one has to step out of
	self.zones = l[#l].zones
	self.zones_age = os.clock() - l[#l].got
end

function Sync:hear(list) for _, x in list do table.insert(self.news, x) end end
function Sync:due() -- what has happened up to the moment shown
	local out = {}
	local t = self.now or math.huge
	while self.news[1] and self.news[1][1] <= t do table.insert(out, table.remove(self.news, 1)[2]) end
	if #self.news > 400 then table.clear(self.news) end
	return out
end
return Sync
