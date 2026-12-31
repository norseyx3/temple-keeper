--!nocheck
-- Looking things up in Data, and boons, runes and the doubled ultimate.
local Data = require("./Data")
local Heroes = { DATA = Data.DATA, ORDER = Data.ORDER, COMMON = Data.COMMON, RUNES = Data.RUNES, CHAIN = Data.CHAIN }
Heroes.SLOTS = { "m1", "m2", "space", "q", "e", "r", "ex1", "ex2", "f" }
Heroes.INDEX = {}
for i, s in Heroes.SLOTS do Heroes.INDEX[s] = i end
Heroes.SECOND = 0.75 -- how much of the first energy bar the second one holds
Heroes.ROLES = { "Tank", "Fighter", "Ranged", "Support" }
-- Words Roblox's ratings make us change.
Heroes.WORDS = table.clone(Data.WORDS)
Heroes.WORDS.charm = "dazzle"
local SWAP = { { "Blood on Old Bones", "Breath on Old Bones" }, { "charms", "dazzles" }, { "charm", "dazzle" }, { "Charm", "Dazzle" } }
local function clean(t)
	for _, x in SWAP do t = string.gsub(t, x[1], x[2]) end
	return t
end
for _, d in Heroes.DATA do
	for _, s in Heroes.SLOTS do d[s].name, d[s].text = clean(d[s].name), clean(d[s].text) end
	for _, x in d.boons do x[1], x[2] = clean(x[1]), clean(x[2]) end
end

function Heroes.copy(x)
	if type(x) ~= "table" then return x end
	local out = {}
	for k, v in x do out[k] = Heroes.copy(v) end
	return out
end

-- Every part of an ability knows which ability it is (via) and where in it it sits (key), so a screen can look it up.
local function stamp(a, via, key)
	a.via = via
	a.key = key
	for k, v in a do
		if type(v) == "table" and #v == 0 and next(v) ~= nil then stamp(v, via, key .. "/" .. k) end
	end
end
for h, d in Heroes.DATA do
	for _, s in Heroes.SLOTS do stamp(d[s], h .. "." .. s, h .. "." .. s) end
	if d.on_fall then stamp(d.on_fall, h .. ".fall", h .. ".fall") end
end
local found = {}
function Heroes.find(key: string) -- the ability, or the part of one, behind a key
	if found[key] then return found[key] end
	local path = string.split(key, "/")
	local at = string.split(path[1], ".")
	local a = Heroes.DATA[at[1]] and Heroes.DATA[at[1]][if at[2] == "fall" then "on_fall" else at[2]]
	for i = 2, #path do a = a and a[path[i]] end
	found[key] = a
	return a
end

function Heroes.part(h)
	local r = Heroes.DATA[h].role
	return if r == "Tank" or r == "Fighter" then "Melee" else r
end

local function has(l, x) return table.find(l, x) ~= nil end
function Heroes.offer(b, rng) -- three boons: two of their own, one for anyone
	local mine, any = {}, {}
	for _, x in b.d.boons do if not has(b.boons, x[1]) then table.insert(mine, x) end end
	for _, x in Heroes.COMMON do if not has(b.boons, x[1]) and (x[1] ~= "Kind Hands" or b.d.role == "Support") then table.insert(any, x) end end
	local out = {}
	for _, l in { mine, mine, any } do
		if #l == 0 then l = any end
		if #l > 0 then
			local x = table.remove(l, rng:int(1, #l))
			table.insert(out, { name = x[1], text = x[2], ["do"] = x[3] })
		end
	end
	return out
end

local function value(text)
	local list = string.match(text, "^%[(.*)%]$")
	if list then
		local l = {}
		for x in string.gmatch(list, "[^,]+") do table.insert(l, tonumber(x)) end
		return l
	end
	local map = string.match(text, "^{(.*)}$")
	if map then
		local t = {}
		for k, v in string.gmatch(map, '"([%w_]+)":([^,]+)') do t[k] = if v == "true" then true else tonumber(v) end
		return t
	end
	if text == "true" then return true elseif text == "false" then return false end
	return tonumber(text) or text
end
-- "m2.cd-2", "m1.dmg*1.1", "q.count=5", "m1.fx:slow,1,0.2" (adds a status), "hp+25"
function Heroes.apply(b, rules)
	for _, rule in rules do
		local slot, key, op, val = string.match(rule, "^([a-z0-9_]+)%.([a-z_]+)([-+*=:])(.+)$")
		if not slot then
			slot, op, val = string.match(rule, "^([a-z0-9_]+)([-+*=:])(.+)$")
			local v = tonumber(val)
			if slot == "hp" then b.max_hp += if op == "-" then -v else v
			elseif slot == "speed" then b.speed_mul *= v
			elseif slot == "dmg" then b.dmg_mul *= v
			elseif slot == "heal" then b.heal_mul *= v
			elseif slot == "drain" then b.drain += v
			elseif slot == "energy" then b.energy = math.min(b:room(), b.energy + v)
			elseif slot == "second" then b.second = true end
		else
			local a = b.abil[slot]
			if op == ":" then
				local p = string.split(val, ",")
				local l = Heroes.copy(a[key] or {})
				local new = { p[1], tonumber(p[2]), p[3] and tonumber(p[3]) }
				local there = false
				for i, x in l do
					if x[1] == p[1] then
						if p[1] == "shield" then x[3] += new[3] elseif p[1] == "counter" then x[2] += new[2] else l[i] = new end
						there = true
					end
				end
				if not there then table.insert(l, new) end
				a[key] = l
			elseif op == "=" then a[key] = value(val)
			else
				local v, old = tonumber(val), a[key] or 0
				a[key] = if op == "+" then old + v elseif op == "-" then old - v else old * v
			end
		end
	end
	b.full = b:cost("f")
	b._mighty = nil
end

function Heroes.fair(l) -- one whole number for each row of runes, whatever was sent
	local out = {}
	for i, row in Heroes.RUNES do
		local x = type(l) == "table" and l[i]
		out[i] = if type(x) == "number" and x == x then math.clamp(math.floor(x), 1, #row.picks) else 1
	end
	return out
end
function Heroes.wear(b, l) -- right after they are set up, before the first round
	b.runes = Heroes.fair(l)
	for i, row in Heroes.RUNES do Heroes.apply(b, row.picks[b.runes[i]][4]) end
	b.hp = b.max_hp
	b.cap = b.max_hp
end

-- An ultimate with the second bar behind it: about three quarters more of whatever it does.
local PARTS = { "land", "spit", "strike", "after", "with", "crash", "leave" }
local function more(a, by)
	local m = Heroes.copy(a)
	for _, k in { "dmg", "heal", "drain", "splash" } do if m[k] then m[k] *= by end end
	for _, k in { "rad", "reach", "thin" } do if m[k] then m[k] *= 1.2 end end
	if m.cone then m.cone = math.min(360, m.cone * 1.15) end
	if m.life then m.life *= 1.35 end
	if m.stream then m.stream[1] = math.ceil(m.stream[1] * 1.35) end
	if m.count then m.count = math.ceil(m.count * 1.35) end
	for _, l in { "fx", "gift", "own" } do
		for _, x in m[l] or {} do
			x[2] *= 1.35
			if x[1] == "shield" or x[1] == "regen" or x[1] == "ambush" or x[1] == "reborn" then x[3] *= 1.35 end
		end
	end
	for _, k in PARTS do if type(m[k]) == "table" then m[k] = more(m[k], by) end end
	return m
end
function Heroes.mighty(b)
	if not b._mighty then
		local a = b.abil.f
		local m = more(a, if a.stream or a.life then 1.3 else 1.5)
		m.cost = a.cost * (1 + Heroes.SECOND)
		m.mighty = true
		b._mighty = m
	end
	return b._mighty
end

-- Chains of blows.
Heroes.WAIT = 1.3 -- seconds without a blow before the chain starts over
function Heroes.fights(h) return Heroes.CHAIN[h] ~= nil and Heroes.CHAIN[h].fights end
function Heroes.links(h) return if Heroes.CHAIN[h] then #Heroes.CHAIN[h].blows else 1 end
function Heroes.blow(h, step, a) -- the main attack as this blow (0 is the first) of the chain does it
	local out = table.clone(a)
	if step % Heroes.links(h) == Heroes.links(h) - 1 then
		for k, v in a.third or {} do out[k] = v end
	else
		local x = Heroes.CHAIN[h].shape[step + 1]
		out.cone = a.cone * x[1]
		out.reach = a.reach + x[2]
	end
	return out
end
return Heroes
