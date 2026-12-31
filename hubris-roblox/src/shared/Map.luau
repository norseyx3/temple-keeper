--!nocheck
-- Arenas drawn as text, one letter per T metres. See Data.ARENAS; the letters are explained in the Godot game's map_data.gd.
local V = require("./V")
local Data = require("./Data")
local Map = {}
Map.__index = Map
Map.T = 2.35
Map.COL_R = 0.85
local T, COL_R = Map.T, Map.COL_R
local FLOOR, WALL, WATER, COLUMN, OUTSIDE = 0, 1, 2, 3, 4
Map.WALL, Map.WATER, Map.COLUMN, Map.OUTSIDE = WALL, WATER, COLUMN, OUTSIDE
local LETTER = { ["#"] = WALL, ["~"] = WATER, ["o"] = COLUMN, [" "] = OUTSIDE }

function Map.new(which: string)
	local def = Data.ARENAS[which]
	local rows, cols = #def.map, #def.map[1]
	local m = setmetatable({ id = which, def = def, rows = rows, cols = cols, cell = table.create(rows * cols, FLOOR),
		orb = V.zero, spawns = { {}, {} }, cups = {}, altars = {}, columns = {}, walls = {} }, Map)
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local ch = string.sub(def.map[r + 1], c + 1, c + 1)
			local p = m:pos(c, r)
			m.cell[r * cols + c + 1] = LETTER[ch] or FLOOR
			if ch == "O" then m.orb = p
			elseif ch == "1" then table.insert(m.spawns[1], p)
			elseif ch == "2" then table.insert(m.spawns[2], p)
			elseif ch == "+" then table.insert(m.cups, p)
			elseif ch == "*" then table.insert(m.altars, p)
			elseif ch == "o" then table.insert(m.columns, p)
			elseif ch == "#" then table.insert(m.walls, p) end
		end
	end
	for k, s in m.spawns do -- the middle of the room first, then two corners of it
		local l = {}
		for _, i in { 4, 2, 6, 0, 8, 1, 3, 5, 7 } do table.insert(l, s[i + 1]) end
		m.spawns[k] = l
	end
	m.reach = math.sqrt(cols * cols + rows * rows) * T * 0.5
	m.wx, m.wy = math.ceil(cols * T * 0.5), math.ceil(rows * T * 0.5)
	m.wide = m.wx * 2 + 1
	m.shut = {}
	for y = -m.wy, m.wy do
		for x = -m.wx, m.wx do m.shut[(y + m.wy) * m.wide + x + m.wx + 1] = m:blocked(V.new(x, y), 0.5) end
	end
	return m
end

function Map:at(c, r)
	if r < 0 or c < 0 or r >= self.rows or c >= self.cols then return OUTSIDE end
	return self.cell[r * self.cols + c + 1]
end
function Map:pos(c, r) return V.new((c - (self.cols - 1) * 0.5) * T, (r - (self.rows - 1) * 0.5) * T) end

local function hits(m, p, r, water)
	local cx, cy = math.round(p.x / T + (m.cols - 1) * 0.5), math.round(p.y / T + (m.rows - 1) * 0.5)
	local h = T * 0.5
	for dx = -1, 1 do
		for dy = -1, 1 do
			local k = m:at(cx + dx, cy + dy)
			if k ~= FLOOR then
				local qx, qy = (cx + dx - (m.cols - 1) * 0.5) * T, (cy + dy - (m.rows - 1) * 0.5) * T
				if k == COLUMN then
					local ex, ey = p.x - qx, p.y - qy
					if ex * ex + ey * ey < (COL_R + r) ^ 2 then return true end
				elseif k ~= WATER or water then
					local ex = p.x - math.clamp(p.x, qx - h, qx + h)
					local ey = p.y - math.clamp(p.y, qy - h, qy + h)
					if (ex == 0 and ey == 0) or ex * ex + ey * ey < r * r then return true end
				end
			end
		end
	end
	return false
end
function Map:solid(p, r) return hits(self, p, r, false) end -- stops shots
function Map:blocked(p, r) return hits(self, p, r, true) end -- stops feet

function Map:slide(p, r) -- push a body out of whatever it is in
	for _ = 1, 3 do
		local cx, cy = math.round(p.x / T + (self.cols - 1) * 0.5), math.round(p.y / T + (self.rows - 1) * 0.5)
		local moved = false
		for dx = -1, 1 do
			for dy = -1, 1 do
				local k = self:at(cx + dx, cy + dy)
				if k ~= FLOOR then
					local q = self:pos(cx + dx, cy + dy)
					if k == COLUMN then
						local v = p - q
						local n = V.len(v)
						if n < COL_R + r then
							p = q + (if n > 0.001 then v / n else V.new(1, 0)) * (COL_R + r)
							moved = true
						end
					else
						local h = T * 0.5
						local n = V.new(math.clamp(p.x, q.x - h, q.x + h), math.clamp(p.y, q.y - h, q.y + h))
						local v = p - n
						if v == V.zero then -- inside: out by the nearest side
							local e = p - q
							if math.abs(e.x) > math.abs(e.y) then p = V.new(q.x + math.sign(e.x) * (h + r), p.y)
							else p = V.new(p.x, q.y + (if e.y ~= 0 then math.sign(e.y) else 1) * (h + r)) end
							moved = true
						elseif V.len(v) < r then
							p = n + V.norm(v) * r
							moved = true
						end
					end
				end
			end
		end
		if not moved then break end
	end
	return p
end

function Map:spot(p, r) -- the nearest place to stand
	if not self:blocked(p, r * 0.95) then return p end
	local best, bd = self.orb + V.new(0, 2), 1e9
	for ring = 1, 13 do
		for k = 0, 15 do
			local q = p + V.of(V.TAU * k / 16) * (ring * 0.4)
			local d = V.dist(q, p)
			if d < bd and not self:blocked(q, r) then best = q; bd = d end
		end
		if bd < 1e9 then return best end
	end
	return best
end

function Map:clear(a, b) -- nothing solid between
	local n = math.ceil(V.dist(a, b) / 0.4)
	for i = 1, n - 1 do
		if hits(self, V.lerp(a, b, i / n), 0.05, false) then return false end
	end
	return true
end

local function enter(a, way, q) -- how far along `way` it runs into the wall at q; huge if it never does
	local lo, hi, h = 0, 1e9, T * 0.5
	for k = 1, 2 do
		local s, w, c = if k == 1 then a.x else a.y, if k == 1 then way.x else way.y, if k == 1 then q.x else q.y
		if math.abs(w) < 1e-6 then
			if s <= c - h or s >= c + h then return math.huge end
		else
			local x, y = (c - h - s) / w, (c + h - s) / w
			lo = math.max(lo, math.min(x, y))
			hi = math.min(hi, math.max(x, y))
		end
	end
	return if lo < hi then lo else math.huge
end
function Map:sight(a, b) -- can an eye at a see b? water hides nothing
	for _, c in self.columns do if V.nearSegment(c, a, b) < COL_R - 0.05 then return false end end
	local way = b - a
	for _, w in self.walls do if enter(a, way, w) < 1 then return false end end
	return true
end

function Map:walkable(a, b, r)
	local n = math.ceil(V.dist(a, b) / 0.4)
	for i = 1, n do if hits(self, V.lerp(a, b, i / n), r, true) then return false end end
	return true
end

function Map:_open(p)
	local cx = math.clamp(math.round(p.x), -self.wx, self.wx)
	local cy = math.clamp(math.round(p.y), -self.wy, self.wy)
	local function free(x, y) return math.abs(x) <= self.wx and math.abs(y) <= self.wy and not self.shut[(y + self.wy) * self.wide + x + self.wx + 1] end
	if free(cx, cy) then return cx, cy end
	for r = 1, 5 do
		for x = -r, r do for y = -r, r do if free(cx + x, cy + y) then return cx + x, cy + y end end end
	end
	return cx, cy
end

-- Every way to one place, worked out once: a flood from the goal over one point a metre. Bots share it.
local STEPS = { { 1, 0, 1 }, { -1, 0, 1 }, { 0, 1, 1 }, { 0, -1, 1 }, { 1, 1, 1.4142 }, { 1, -1, 1.4142 }, { -1, 1, 1.4142 }, { -1, -1, 1.4142 } }
function Map:_flood(gx, gy)
	self.floods = self.floods or {}
	local key = (gy + self.wy) * self.wide + gx + self.wx + 1
	local had = self.floods[key]
	if had then return had end
	local wide, shut, wx, wy = self.wide, self.shut, self.wx, self.wy
	local dist = { [key] = 0 }
	local buckets = { [0] = { { gx, gy } } }
	local at, last = 0, 0
	while at <= last do
		local l = buckets[at]
		if l then
			local i = 1
			while i <= #l do
				local x, y = l[i][1], l[i][2]
				i += 1
				local d = dist[(y + wy) * wide + x + wx + 1]
				if math.floor(d) == at then
					for _, s in STEPS do
						local nx, ny = x + s[1], y + s[2]
						if math.abs(nx) <= wx and math.abs(ny) <= wy then
							local n = (ny + wy) * wide + nx + wx + 1
							local free = not shut[n] and (s[3] == 1 or (not shut[(y + wy) * wide + nx + wx + 1] and not shut[(ny + wy) * wide + x + wx + 1]))
							if free and (dist[n] == nil or dist[n] > d + s[3] + 1e-6) then
								dist[n] = d + s[3]
								local b = math.floor(d + s[3])
								buckets[b] = buckets[b] or {}
								table.insert(buckets[b], { nx, ny })
								last = math.max(last, b)
							end
						end
					end
				end
			end
			buckets[at] = nil
		end
		at += 1
	end
	self.floods[key] = dist
	return dist
end

function Map:toward(a, b) -- which way to walk from a to get to b
	if V.dist(a, b) < 0.3 then return V.zero end
	if self:walkable(a, b, 0.48) then return V.norm(b - a) end
	local fx, fy = self:_open(a)
	local tx, ty = self:_open(b)
	local dist = self:_flood(tx, ty)
	local x, y = fx, fy
	local path = {}
	for _ = 1, 8 do
		local best, bx, by = dist[(y + self.wy) * self.wide + x + self.wx + 1] or 1e9, nil, nil
		for _, s in STEPS do
			local nx, ny = x + s[1], y + s[2]
			if math.abs(nx) <= self.wx and math.abs(ny) <= self.wy then
				local d = dist[(ny + self.wy) * self.wide + nx + self.wx + 1]
				local free = s[3] == 1 or (not self.shut[(y + self.wy) * self.wide + nx + self.wx + 1] and not self.shut[(ny + self.wy) * self.wide + x + self.wx + 1])
				if d and free and d < best then best = d; bx = nx; by = ny end
			end
		end
		if not bx then break end
		x, y = bx, by
		table.insert(path, V.new(x, y))
	end
	if #path == 0 then return V.norm(b - a) end
	local nxt = path[1]
	for i = #path, 1, -1 do if self:walkable(a, path[i], 0.46) then nxt = path[i]; break end end
	return V.norm(nxt - a)
end
return Map
