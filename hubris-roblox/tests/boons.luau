-- Every boon and rune changes something, and every key leads back to its ability: lune run tests/boons.luau
local Heroes, Body = require("../src/shared/Heroes"), require("../src/shared/Body")
local function flat(x, l, p) for k, v in x do if type(v) == "table" then flat(v, l, p .. "." .. tostring(k)) else l[p .. "." .. tostring(k)] = tostring(v) end end return l end
local function state(b) return flat({ abil = b.abil, hp = b.max_hp, s = b.speed_mul, d = b.dmg_mul, h = b.heal_mul, r = b.drain, e = b.energy, two = b.second }, {}, "") end
local n, bad = 0, 0
for _, h in Heroes.ORDER do
	local l = table.clone(Heroes.DATA[h].boons)
	for _, x in Heroes.COMMON do table.insert(l, x) end
	for _, row in Heroes.RUNES do for _, x in row.picks do if #x[4] > 0 then table.insert(l, { x[1], x[3], x[4] }) end end end
	for _, x in l do
		local b = Body.new(1, 1, h)
		local was, changed = state(b), 0
		Heroes.apply(b, x[3])
		for k, v in state(b) do if was[k] ~= v then changed += 1 end end
		n += 1
		if changed == 0 then bad += 1; print("changes nothing:", h, x[1], table.concat(x[3], " ")) end
	end
	local function walk(a)
		if a.key and Heroes.find(a.key) ~= a then bad += 1; print("lost key", a.key) end
		for _, v in a do if type(v) == "table" then walk(v) end end
	end
	for _, s in Heroes.SLOTS do walk(Heroes.DATA[h][s]) end
end
print(n .. " boons and runes tried, " .. bad .. " bad")
