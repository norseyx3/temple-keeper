-- The same casts as trace.gd, for comparing with the Godot game line by line: lune run tests/trace.luau OUT
local process, fs = require("@lune/process"), require("@lune/fs")
local V, Heroes, Sim = require("../src/shared/V"), require("../src/shared/Heroes"), require("../src/shared/Sim")
local out = {}
for _, h in string.split(process.args[2], ",") do for _, s in Heroes.SLOTS do for _, far in { 1.7, 3.6, 6.0 } do for twice = 0, 1 do
	local sim = Sim.new("olympus", 1)
	sim.use_boons = false
	local me, foe, pal, foe2 = sim:add(h, 1), sim:add("zeus", 2), sim:add("achilles", 1), sim:add("thor", 2)
	sim:begin()
	sim.state, sim.clock, sim.orb.t = "fight", 0, 999
	for _, x in sim.altars do x.t = 999 end
	me.pos = V.new(-6, 0); foe.pos = me.pos + V.new(far, 0); pal.pos = me.pos + V.new(0, 2.5); foe2.pos = foe.pos + V.new(1.5, 1)
	for _, b in sim.bodies do b.energy = b:room(); b.hp = b.max_hp * 0.7; b.face = V.new(if b.team == 1 then 1 else -1, 0); b.was = b.pos end
	if twice == 1 then Heroes.wear(me, { 2, 1, 2, 2 }); me.energy = me:room(); me.hp = me.max_hp * 0.7 end
	for t = 0, 299 do
		local k = me.abil[s].kind
		me.cmd.aim = if k == "friend" or k == "fetch" then pal.pos else foe.pos
		foe.cmd.aim, pal.cmd.aim, foe2.cmd.aim = me.pos, foe.pos, me.pos
		if t == 0 or (twice == 1 and (t == 40 or t == 80 or t == 120)) then me.cmd.press = { [s] = true } end
		if t == 6 or t == 60 then foe.cmd.press = { m1 = true } end
		if t == 30 then foe2.cmd.move = V.new(-1, 0.2); foe2.cmd.press = { m1 = true } end
		sim:step()
		if t == 30 or t == 90 or t == 299 then
			local l = string.format("%s.%s far%.1f v%d t%d", h, s, far, twice, t)
			for _, b in sim.bodies do
				local n = {}
				for x in b.st do table.insert(n, x) end
				table.sort(n)
				l ..= string.format(" | %.2f %.2f %.2f %.2f %.1f %s", b.hp, b.cap, b.pos.x, b.pos.y, b.energy, table.concat(n, ","))
			end
			table.insert(out, l .. string.format(" | z%d s%d", #sim.zones, #sim.shots))
		end
	end
end end end end
fs.writeFile(process.args[1], table.concat(out, "\n"))
