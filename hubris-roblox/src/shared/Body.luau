--!nocheck
-- One champion in the arena: numbers only.
local V = require("./V")
local Heroes = require("./Heroes")
local SLOTS = Heroes.SLOTS
local Body = {}
Body.__index = Body
Body.HARD = { stun = true, lift = true, sleep = true, charm = true, lure = true, fear = true } -- you lose control
Body.BAD = {}
for _, n in { "stun", "lift", "sleep", "charm", "lure", "fear", "root", "slow", "silence", "ink", "wither", "burn", "rot", "venom", "bleed", "brittle", "pact", "blind" } do Body.BAD[n] = true end

function Body.new(id, team, hero, name)
	local d = Heroes.DATA[hero]
	local b = setmetatable({
		id = id, team = team, hero = hero, name = name or d.name, d = d, r = d.wide or 0.45, abil = {}, boons = {}, runes = { 1, 1, 1, 1 }, offer = nil,
		human = false, pos = V.zero, was = V.zero, vel = V.zero, face = V.new(0, -1), energy = 0, second = false, max_hp = d.hp,
		dmg_mul = 1, heal_mul = 1, speed_mul = 1, drain = 0, watch = 0, let_go = {}, mark_t = 0,
		cmd = { move = V.zero, aim = V.zero, press = {}, hold = {}, cancel = false },
		tally = { dmg = 0, heal = 0, kills = 0, falls = 0, taken = 0, orbs = 0, helps = 0 },
	}, Body)
	for _, s in SLOTS do b.abil[s] = Heroes.copy(d[s]) end
	b.full = d.f.cost
	b:fresh()
	return b
end

function Body:fresh() -- the start of a round
	self.hp, self.cap, self.alive = self.max_hp, self.max_hp, true
	self.cast, self.move, self.stream, self.swipe, self.seed_at = nil, nil, nil, nil, nil
	self.st, self.sore, self.kept, self.cd = {}, {}, {}, {}
	self.rest, self.combo, self.combo_t, self.vel, self.want, self.want_t = 0, 0, 0, V.zero, nil, 0
	self.last_hit, self.last_via, self.hard_t, self.poke, self.poke_t = nil, "", 9, V.zero, 0
	for _, s in SLOTS do self.cd[s] = 0 end
end

function Body:amount(n) return if self.st[n] then self.st[n].p else 0 end
function Body:helpless()
	for n in self.st do if Body.HARD[n] then return true end end
	return false
end
function Body:aloft() return self.move ~= nil and (self.move.kind == "leap" or self.move.kind == "blink") end
function Body:leaping() return self.move ~= nil and self.move.kind == "leap" and not self.st.ghost and not self.move.safe end
function Body:untouchable() return self.st.ghost ~= nil or self:aloft() or (self.move ~= nil and self.move.safe == true) end
function Body:aim_dir()
	local v = self.cmd.aim - self.pos
	return if V.len(v) > 0.05 then V.norm(v) else self.face
end
function Body:speed()
	local st = self.st
	if st.root or st.stun or st.lift or st.sleep then return 0 end
	local s = self.d.speed * self.speed_mul * (1 + self:amount("haste")) * (1 - (if st.steady then 0 else self:amount("slow")))
	if st.fury then s *= 1.25 end
	if st.pair then s *= 1.1 end
	if self.stream and self.stream.a.puff then s *= 0.75 end
	if self.cast and not st.glide then s *= self.abil[self.cast.slot].move or 0.55 end
	return s
end
function Body:cost(s) return self.abil[s].cost or 0 end
function Body:room() return if self.second then self.full * (1 + Heroes.SECOND) else self.full end
function Body:brimming() return self.second and self.energy >= self:room() - 0.01 end
function Body:chance(s) return self.st.chance ~= nil and self.st.chance.slot == s end -- a counter that worked: the same key does something else for a moment
function Body:now(s) -- the ability a key stands for at this moment
	if self:chance(s) then return self.abil[s].riposte["then"] end
	return if s == "f" and self:brimming() then Heroes.mighty(self) else self.abil[s]
end
function Body:flag(s) return if self:chance(s) then 1 elseif s == "f" and self:brimming() then 2 else 0 end
function Body:ready(s)
	if self:chance(s) then return true end
	if self.abil[s].kind == "seed" and self.seed_at then return true end
	return self.cd[s] <= 0 and self.energy >= self:cost(s) - 0.01
end
function Body:cast_time(s)
	if self.abil[s].kind == "seed" and self.seed_at then return 0 end
	local t = (if self:chance(s) then self.abil[s].riposte["then"] else self.abil[s]).cast or 0
	if s == "m1" and self.st.hunt then t *= 0.42 end
	return t
end
return Body
