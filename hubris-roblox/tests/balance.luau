-- Bot matches without pictures: lune run tests/balance.luau MATCHES SEED [SKILL]
local process = require("@lune/process")
local Heroes = require("../src/shared/Heroes")
local Sim = require("../src/shared/Sim")
local Brain = require("../src/shared/Brain")
local Data = require("../src/shared/Data")
local Rng = require("../src/shared/Rng")
local n, seed, skill = tonumber(process.args[1]) or 10, tonumber(process.args[2]) or 1, tonumber(process.args[3]) or 3
local rng = Rng.new(seed * 7919)
local arenas = { "olympus", "xibalba", "asphodel", "kunlun", "duat", "yggdrasil" }
local t, used, secs, rounds, start, stuck = {}, {}, 0, 0, os.clock(), 0
for _, h in Heroes.ORDER do t[h] = { n = 0, won = 0, dmg = 0, heal = 0, kills = 0, falls = 0 } end
for k = 1, n do
	local sim = Sim.new(arenas[(k - 1) % 6 + 1], seed * 1000 + k)
	local brains = {}
	for team = 1, 2 do
		for _, role in { "Melee", "Ranged", "Support" } do
			local l = {}
			for _, h in Heroes.ORDER do if Heroes.part(h) == role then table.insert(l, h) end end
			table.insert(brains, Brain.new(sim:add(l[rng:int(1, #l)], team), sim, skill))
		end
	end
	sim:begin()
	local guard = 0
	while sim.state ~= "done" and guard < 60 * 60 * 12 do
		for _, b in brains do b:tick(Sim.DT) end
		sim:step()
		guard += 1
		for _, e in sim.events do
			if e[1] == "won" then rounds += 1; secs += sim.time_round
			elseif e[1] == "loose" then local key = sim.bodies[e[2]].hero .. "." .. e[3]; used[key] = (used[key] or 0) + 1 end
		end
		table.clear(sim.events)
	end
	if sim.state ~= "done" then stuck += 1 end
	local win = if sim.score[1] > sim.score[2] then 1 else 2
	for _, b in sim.bodies do
		local x = t[b.hero]
		x.n += 1
		if b.team == win then x.won += 1 end
		for _, q in { "dmg", "heal", "kills", "falls" } do x[q] += b.tally[q] end
	end
end
print(string.format("%d matches, %d rounds, %.0f s a round, %d unfinished, %.1f s to run", n, rounds, secs / math.max(1, rounds), stuck, os.clock() - start))
for _, h in Heroes.ORDER do
	local x = t[h]
	local c = math.max(1, x.n)
	local u = {}
	for _, s in Heroes.SLOTS do table.insert(u, string.format("%s:%.1f", s, (used[h .. "." .. s] or 0) / c)) end
	print(string.format("%-12s n %3d  won %3d%%  dmg %5d  heal %5d  kills %4.1f  falls %4.1f | uses %s", h, x.n, 100 * x.won / c, x.dmg / c, x.heal / c, x.kills / c, x.falls / c, table.concat(u, " ")))
end
