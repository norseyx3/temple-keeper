-- lune run tests/net.luau: packs a bot match for every player, reads it back and compares. Also prints how big packets get.
local Sim = require("../src/shared/Sim")
local Brain = require("../src/shared/Brain")
local Heroes = require("../src/shared/Heroes")
local Net = require("../src/shared/Net")
local V = require("../src/shared/V")
_G.typeof = type
local most, sum, n, bad, cut = 0, 0, 0, 0, 0
local function near(a, b, by, what) if math.abs(a - b) > by then bad += 1; if bad < 12 then print("differs", what, a, b) end end end
for g = 1, 6 do
	local sim = Sim.new("olympus", g)
	for i = 1, 6 do local b = sim:add(Heroes.ORDER[(g * 6 + i) % 16 + 1], if i < 4 then 1 else 2) end
	local brains = {}
	for _, b in sim.bodies do table.insert(brains, Brain.new(b, sim, 3)) end
	sim:begin()
	for t = 1, 60 * 60 do
		for _, x in brains do x:tick(Sim.DT) end
		sim:step()
		table.clear(sim.events)
		if t % 7 == 0 then
			for _, me in sim.bodies do
				local b = Net.pack(sim, me, 77, 3)
				local len = buffer.len(b)
				most = math.max(most, len); sum += len; n += 1
				if len > 1000 then cut += 1 end
				local s = Net.read(b, #sim.cups, #sim.altars, #sim.bodies, me)
				if s.state ~= sim.state or s.ack ~= 77 then bad += 1 end
				near(s.time, sim.time, 1e-9, "time")
				for i, o in sim.bodies do
					local x = s.bodies[i]
					if x.alive ~= o.alive then bad += 1 end
					if x.see then
						near(V.dist(x.pos, o.pos), 0, 0.02, "pos"); near(x.hp, o.hp, 0.06, "hp"); near(math.abs(V.between(V.of(x.face), o.face)), 0, 0.03, "face")
						if (x.cast ~= nil) ~= (o.cast ~= nil) then bad += 1 end
						for k in o.st do if table.find(Net.STATUS, k) == nil then bad += 1; print("status unknown", k) elseif not x.st[k] then bad += 1 end end
					end
				end
				near(s.own.pos.x, me.pos.x, 1e-3, "own")
				for _, z in s.zones do if not z.a then bad += 1 end end
				for _, z in s.shots do if not z.a then bad += 1 end end
			end
		end
	end
end
print(`{n} packets, {sum // n} bytes on average, {most} at most, {cut} too big, {bad} wrong`)
