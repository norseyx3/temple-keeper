--!nocheck
-- The arena as it looks: floor, walls, water, stands, light, the cups, altars and the orb, and the dark where you can't see.
local Lighting = game:GetService("Lighting")
local AssetService = game:GetService("AssetService")
local Shared = game.ReplicatedStorage.Shared
local V = require(Shared.V)
local Map = require(Shared.Map)
local Figure = require(script.Parent.Figure)
local S = Figure.S
local T = Map.T * S
local World = {}
World.__index = World
local M = Enum.Material
local rgb = Color3.fromRGB
World.THEMES = {
	olympus = { floor = { M.Marble, rgb(158, 152, 146) }, home = { M.Marble, rgb(150, 156, 178) }, wall = { M.Marble, rgb(226, 220, 208) }, trim = rgb(214, 164, 78), top = rgb(120, 124, 158), land = { M.Grass, rgb(104, 122, 84) }, flag = rgb(66, 87, 158), sun = rgb(255, 242, 214), amb = rgb(112, 118, 146), sky = rgb(140, 170, 214), hour = 14, fire = rgb(255, 178, 74) },
	xibalba = { floor = { M.Slate, rgb(126, 122, 132) }, home = { M.Slate, rgb(88, 84, 100) }, wall = { M.Limestone, rgb(142, 136, 142) }, trim = rgb(84, 184, 168), top = rgb(92, 86, 108), land = { M.Ground, rgb(66, 58, 66) }, flag = rgb(128, 36, 33), sun = rgb(255, 196, 142), amb = rgb(104, 92, 126), sky = rgb(52, 46, 78), hour = 17.3, fire = rgb(96, 240, 200) },
	asphodel = { floor = { M.LeafyGrass, rgb(128, 134, 128) }, home = { M.Cobblestone, rgb(120, 116, 140) }, wall = { M.Slate, rgb(142, 130, 168) }, trim = rgb(184, 184, 216), top = rgb(92, 86, 118), land = { M.Ground, rgb(74, 74, 92) }, flag = rgb(92, 72, 133), sun = rgb(230, 240, 255), amb = rgb(122, 130, 158), sky = rgb(104, 116, 150), hour = 15.5, fire = rgb(150, 130, 255) },
	kunlun = { floor = { M.Pebble, rgb(168, 170, 160) }, home = { M.WoodPlanks, rgb(150, 112, 84) }, wall = { M.Marble, rgb(196, 214, 206) }, trim = rgb(216, 108, 92), top = rgb(92, 112, 128), land = { M.Grass, rgb(94, 126, 106) }, flag = rgb(158, 51, 43), sun = rgb(255, 238, 204), amb = rgb(114, 132, 134), sky = rgb(150, 190, 192), hour = 10, fire = rgb(255, 120, 90) },
	duat = { floor = { M.Sandstone, rgb(172, 156, 138) }, home = { M.Sandstone, rgb(110, 112, 136) }, wall = { M.Sandstone, rgb(214, 186, 144) }, trim = rgb(76, 172, 178), top = rgb(112, 92, 92), land = { M.Sand, rgb(132, 112, 98) }, flag = rgb(31, 102, 112), sun = rgb(255, 224, 174), amb = rgb(110, 104, 142), sky = rgb(70, 60, 112), hour = 17, fire = rgb(255, 160, 70) },
	yggdrasil = { floor = { M.Snow, rgb(146, 154, 172) }, home = { M.Cobblestone, rgb(120, 126, 146) }, wall = { M.Wood, rgb(134, 98, 72) }, trim = rgb(224, 174, 92), top = rgb(172, 184, 206), land = { M.Glacier, rgb(150, 164, 190) }, flag = rgb(51, 66, 112), sun = rgb(255, 242, 224), amb = rgb(118, 130, 158), sky = rgb(120, 146, 188), hour = 9, fire = rgb(110, 190, 255) },
}

function World.at(p, y) return Vector3.new(p.x * S, (y or 0) * S, p.y * S) end -- from the rules' flat metres to the world
function World.facing(p, dir, y) -- standing at p, looking along dir
	local a = World.at(p, y)
	return CFrame.lookAt(a, a + Vector3.new(dir.x, 0, dir.y))
end
function World.part(parent, size, cf, material, colour, clear)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Size, p.CFrame, p.Material, p.Color = size, cf, material, colour
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if clear then p.Transparency = clear; p.CastShadow = false end
	p.Parent = parent
	return p
end
local part = World.part
local UP = CFrame.Angles(0, 0, math.pi / 2)
function World.disc(parent, r, high, at, material, colour, clear) -- a flat round thing; r in studs
	local p = part(parent, Vector3.new(high, r * 2, r * 2), CFrame.new(at) * UP, material, colour, clear)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local disc = World.disc
function World.ball(parent, r, at, material, colour, clear)
	local p = part(parent, Vector3.one * r * 2, CFrame.new(at), material, colour, clear)
	p.Shape = Enum.PartType.Ball
	return p
end
local ball = World.ball

local function rects(map, want) -- cells of one kind as few large boxes: {c, r, wide, deep}
	local used, out = {}, {}
	local function free(c, r) return c < map.cols and r < map.rows and want(c, r) and not used[r * map.cols + c] end
	for r = 0, map.rows - 1 do
		for c = 0, map.cols - 1 do
			if not free(c, r) then continue end
			local w, d = 1, 1
			while free(c + w, r) do w += 1 end
			while true do
				local all = true
				for x = c, c + w - 1 do if not free(x, r + d) then all = false; break end end
				if not all then break end
				d += 1
			end
			for y = r, r + d - 1 do for x = c, c + w - 1 do used[y * map.cols + x] = true end end
			table.insert(out, { c, r, w, d })
		end
	end
	return out
end

function World.new(map, side)
	local th = World.THEMES[map.def.theme]
	local root = Instance.new("Folder")
	root.Name = "Arena"
	local w = setmetatable({ map = map, th = th, root = root, walls = {}, cups = {}, altars = {}, t = 0 }, World)
	local function letter(c, r) return if c < 0 or r < 0 or c >= map.cols or r >= map.rows then " " else string.sub(map.def.map[r + 1], c + 1, c + 1) end
	local function box(q) -- the middle and size of a run of cells, in studs
		local a, b = map:pos(q[1], q[2]), map:pos(q[1] + q[3] - 1, q[2] + q[4] - 1)
		return World.at((a + b) * 0.5), q[3] * T, q[4] * T
	end
	-- the floor
	for _, q in rects(map, function(c, r) local l = letter(c, r); return l ~= " " and l ~= "~" and l ~= "1" and l ~= "2" end) do
		local at, x, z = box(q)
		part(root, Vector3.new(x, 2, z), CFrame.new(at.X, -1, at.Z), th.floor[1], th.floor[2])
	end
	for k, l in { "1", "2" } do
		for _, q in rects(map, function(c, r) return letter(c, r) == l end) do
			local at, x, z = box(q)
			part(root, Vector3.new(x, 2, z), CFrame.new(at.X, -1, at.Z), th.home[1], th.home[2])
			part(root, Vector3.new(x - 2, 0.1, z - 2), CFrame.new(at.X, 0.03, at.Z), M.SmoothPlastic, if k == side then rgb(80, 150, 230) else rgb(220, 80, 70), 0.75)
		end
	end
	-- water, a step below the floor
	for _, q in rects(map, function(c, r) return letter(c, r) == "~" end) do
		local at, x, z = box(q)
		part(root, Vector3.new(x, 1, z), CFrame.new(at.X, -2.2, at.Z), M.Pebble, rgb(60, 84, 96))
		part(root, Vector3.new(x, 1.2, z), CFrame.new(at.X, -1.1, at.Z), M.Glass, rgb(70, 160, 190), 0.35)
	end
	-- a kerb along every edge
	local function edge(c, r, dc, dr)
		local p = World.at(map:pos(c, r))
		local long = Vector3.new(if dc ~= 0 then 0.7 else T + 0.7, 0.9, if dr ~= 0 then 0.7 else T + 0.7)
		part(root, long, CFrame.new(p.X + dc * (T / 2 + 0.2), 0.15, p.Z + dr * (T / 2 + 0.2)), M.Marble, th.trim)
	end
	for r = 0, map.rows - 1 do
		for c = 0, map.cols - 1 do
			local l = letter(c, r)
			if l == " " then continue end
			for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local n = letter(c + d[1], r + d[2])
				if n == " " then edge(c, r, d[1], d[2]) end
				if l ~= "~" and n == "~" then
					local p = World.at(map:pos(c, r))
					part(root, Vector3.new(if d[1] ~= 0 then 0.6 else T, 0.5, if d[2] ~= 0 then 0.6 else T), CFrame.new(p.X + d[1] * T / 2, 0.1, p.Z + d[2] * T / 2), M.Slate, th.top)
				end
			end
		end
	end
	-- walls
	local high = 3 * S
	for _, q in rects(map, function(c, r) return letter(c, r) == "#" end) do
		local at, x, z = box(q)
		local l = {
			part(root, Vector3.new(x, high, z), CFrame.new(at.X, high / 2, at.Z), th.wall[1], th.wall[2]),
			part(root, Vector3.new(x + 0.7, 1.3, z + 0.7), CFrame.new(at.X, 0.65, at.Z), th.wall[1], th.wall[2]:Lerp(Color3.new(), 0.25)),
			part(root, Vector3.new(x + 0.3, 0.8, z + 0.3), CFrame.new(at.X, high - 1.7, at.Z), M.SmoothPlastic, th.trim),
			part(root, Vector3.new(x + 0.9, 1, z + 0.9), CFrame.new(at.X, high - 0.2, at.Z), th.wall[1], th.top),
		}
		table.insert(w.walls, { lo = Vector3.new(at.X - x / 2, 0, at.Z - z / 2), hi = Vector3.new(at.X + x / 2, high + 0.5, at.Z + z / 2), parts = l, a = 0 })
	end
	for _, p in map.columns do
		local at, r = World.at(p), Map.COL_R * S
		local l = { disc(root, r, high, at + Vector3.new(0, high / 2, 0), th.wall[1], th.wall[2]), disc(root, r * 1.25, 1, at + Vector3.new(0, 0.5, 0), th.wall[1], th.top),
			disc(root, r * 1.18, 0.6, at + Vector3.new(0, high - 1.2, 0), M.SmoothPlastic, th.trim), disc(root, r * 1.35, 1, at + Vector3.new(0, high - 0.2, 0), th.wall[1], th.top) }
		table.insert(w.walls, { lo = at - Vector3.new(r, 0, r), hi = at + Vector3.new(r, high + 0.5, r), parts = l, a = 0 })
	end
	w:_things()
	w:_around()
	w:_light()
	w:_dark()
	root.Parent = workspace
	return w
end

function World:_things()
	local root, map, th = self.root, self.map, self.th
	for _, p in map.cups do
		local at = World.at(p)
		disc(root, 1.5, 0.5, at + Vector3.new(0, 0.25, 0), M.Marble, th.top)
		local cup = ball(root, 0.85, at + Vector3.new(0, 1.7, 0), M.Neon, rgb(110, 255, 140))
		local ring = disc(root, 2, 0.12, at + Vector3.new(0, 0.12, 0), M.Neon, rgb(110, 255, 140), 0.6)
		table.insert(self.cups, { cup, ring, at })
	end
	for _, p in map.altars do
		local at = World.at(p)
		disc(root, 1.7 * S, 0.3, at + Vector3.new(0, 0.1, 0), M.Slate, th.top)
		local sweep = disc(root, 0.1, 0.12, at + Vector3.new(0, 0.32, 0), M.Neon, th.fire, 0.4)
		disc(root, 1.3, 2.2, at + Vector3.new(0, 1.1, 0), M.Marble, th.wall[2])
		local bowl = disc(root, 1.7, 0.6, at + Vector3.new(0, 2.4, 0), M.Metal, th.trim)
		local fire = Instance.new("Fire")
		fire.Color, fire.SecondaryColor, fire.Size, fire.Heat = th.fire, th.fire:Lerp(Color3.new(1, 1, 1), 0.5), 5, 8
		fire.Parent = bowl
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = th.fire, 18, 1.5
		lamp.Parent = bowl
		table.insert(self.altars, { fire, lamp, sweep, at })
	end
	local at = World.at(map.orb)
	disc(root, 0.75 * S, 0.3, at + Vector3.new(0, 0.12, 0), M.Marble, th.trim)
	self.orb = ball(root, 0.62 * S, at + Vector3.new(0, 3.3, 0), M.Neon, rgb(255, 214, 102))
	self.orbGlass = ball(root, 0.78 * S, at + Vector3.new(0, 3.3, 0), M.ForceField, rgb(255, 230, 150), 0)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = rgb(255, 214, 102), 22, 2
	lamp.Parent = self.orb
	self.ring = {}
end

function World:_around() -- the land it stands on, and the stands with those who came to watch
	local root, map, th = self.root, self.map, self.th
	local far = math.max(map.cols, map.rows) * T
	part(root, Vector3.new(far * 3, 4, far * 3), CFrame.new(0, -4.8, 0), th.land[1], th.land[2])
	local rng = Random.new(7)
	local x, z = map.cols * T / 2 + 6, map.rows * T / 2 + 6
	local people = {}
	for step = 0, 3 do
		local y, out = step * 2.6 - 1.5, step * 5
		part(root, Vector3.new(x * 2 + out * 2 + 10, 3, 5), CFrame.new(0, y, -z - out - 2.5), th.wall[1], th.wall[2]:Lerp(Color3.new(), 0.18 + step * 0.05))
		for _, s in { -1, 1 } do part(root, Vector3.new(5, 3, z * 2 + out * 2), CFrame.new(s * (x + out + 2.5), y, 0), th.wall[1], th.wall[2]:Lerp(Color3.new(), 0.18 + step * 0.05)) end
		for _ = 1, 26 do
			local side = rng:NextInteger(1, 3)
			local at = if side == 1 then Vector3.new(rng:NextNumber(-x, x), y + 1.5, -z - out - 2) else Vector3.new((if side == 2 then -1 else 1) * (x + out + 2), y + 1.5, rng:NextNumber(-z, z))
			local cloth = ({ th.flag, th.trim, th.wall[2], th.flag:Lerp(th.trim, 0.5) })[rng:NextInteger(1, 4)]
			local body = part(root, Vector3.new(1.5, 2.2, 1.2), CFrame.new(at + Vector3.new(0, 1.1, 0)), M.SmoothPlastic, cloth)
			local head = ball(root, 0.65, at + Vector3.new(0, 2.75, 0), M.SmoothPlastic, Color3.fromHSV(0.06, rng:NextNumber(0.35, 0.6), rng:NextNumber(0.3, 0.95)))
			body.CastShadow, head.CastShadow = false, false
			table.insert(people, { body, head, at, rng:NextNumber(0, 6), rng:NextNumber(0.6, 1.4) })
		end
	end
	self.people, self.cheer = people, 0
	for i = -2, 2 do -- banners
		local at = Vector3.new(i * x / 2.4, 9, -z - 23)
		part(root, Vector3.new(0.6, 22, 0.6), CFrame.new(at), M.Wood, th.top)
		part(root, Vector3.new(4.5, 11, 0.25), CFrame.new(at + Vector3.new(0, 4, 0.6)), M.Fabric, if i % 2 == 0 then th.flag else th.trim)
	end
end

function World:_light()
	local th = self.th
	Lighting.Ambient, Lighting.OutdoorAmbient = th.amb, th.amb
	Lighting.ColorShift_Top = th.sun
	Lighting.ClockTime = th.hour
	Lighting.Brightness = 2.2
	Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = th.sky, 160, 420
	for _, n in { "Bloom", "Colour" } do local o = Lighting:FindFirstChild(n); if o then o:Destroy() end end
	local bloom = Instance.new("BloomEffect")
	bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "Bloom", 0.5, 20, 1.6
	bloom.Parent = Lighting
	local c = Instance.new("ColorCorrectionEffect")
	c.Name, c.Contrast, c.Saturation = "Colour", 0.06, 0.12
	c.Parent = Lighting
	self.colour = c
end

-- ---------------------------------------------------------------- what you can't see
local RAYS = 96
local FAR = 60 -- metres: past every edge
local function reach(map, from, way) -- how far one can see that way
	local best = FAR
	local h = Map.T * 0.5
	for _, q in map.walls do
		local lo, hi = 0, best
		local ok = true
		for k = 1, 2 do
			local s, w, c = if k == 1 then from.x else from.y, if k == 1 then way.x else way.y, if k == 1 then q.x else q.y
			if math.abs(w) < 1e-6 then
				if s <= c - h or s >= c + h then ok = false; break end
			else
				local x, y = (c - h - s) / w, (c + h - s) / w
				lo = math.max(lo, math.min(x, y))
				hi = math.min(hi, math.max(x, y))
			end
		end
		if ok and lo < hi and lo < best then best = lo end
	end
	for _, q in map.columns do
		local v = q - from
		local along = V.dot(v, way)
		if along > 0 then
			local off = V.dot(v, v) - along * along
			local r2 = (Map.COL_R - 0.05) ^ 2
			if off < r2 then best = math.min(best, along - math.sqrt(r2 - off)) end
		end
	end
	return math.max(0, best)
end
World.reach = reach

function World:_dark()
	local ok, err = pcall(function()
		local em = AssetService:CreateEditableMesh()
		local size = FAR * S
		self.inner, self.outer = {}, {}
		for _, c in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do em:AddVertex(Vector3.new(c[1] * size * 1.5, 0, c[2] * size * 1.5)) end -- keeps the size of the whole from ever changing
		for i = 1, RAYS do
			local d = V.of(i / RAYS * V.TAU)
			self.inner[i] = em:AddVertex(Vector3.new(d.x * 3, 0, d.y * 3))
			self.outer[i] = em:AddVertex(Vector3.new(d.x * size, 0, d.y * size))
		end
		local up = em:AddNormal(Vector3.yAxis)
		for i = 1, RAYS do
			local j = i % RAYS + 1
			for _, f in { { self.inner[i], self.outer[j], self.outer[i] }, { self.inner[i], self.inner[j], self.outer[j] } } do em:SetFaceNormals(em:AddTriangle(f[1], f[2], f[3]), { up, up, up }) end
		end
		local p = AssetService:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color, p.Transparency = M.SmoothPlastic, rgb(10, 10, 26), 0.5
		pcall(function() p.DoubleSided = true end)
		p.Parent = self.root
		self.dark, self.darkMesh = p, em
	end)
	if not ok then -- two lines show how far round you can look
		self.dark = nil
		self.lines = {}
		for i = 1, 2 do self.lines[i] = part(self.root, Vector3.new(0.15, 0.1, 30), CFrame.new(0, -50, 0), M.Neon, rgb(190, 200, 255), 0.75) end
	end
end
function World:look(eyes, cone, near, blind) -- eyes: {place, facing}; nil lights everything
	if not eyes then
		if self.dark then self.dark.Transparency = 1 end
		for _, l in self.lines or {} do l.CFrame = CFrame.new(0, -50, 0) end
		return
	end
	local p, a = eyes.at, eyes.angle or V.angle(eyes.face)
	if self.lines then
		for i, l in self.lines do
			local d = V.of(a + (if i == 1 then 1 else -1) * cone / 2)
			l.CFrame = World.facing(p + d * 6.5, d, 0.05)
		end
		return
	end
	self.dark.Transparency = 0.5
	self.dark.CFrame = CFrame.new(p.x * S, 0.35, p.y * S)
	local places = table.create(RAYS)
	for i = 1, RAYS do
		-- the rays gather at the edges of the cone, so that its two sides stay sharp
		local k = i / RAYS
		local half = cone / 2
		local angle, open
		if k <= 0.75 then angle = a - half + (k - 1 / RAYS) / (0.75 - 1 / RAYS) * half * 2; open = true
		else angle = a + half + 0.004 + (k - 0.75 - 1 / RAYS) / (0.25 - 1 / RAYS) * (V.TAU - half * 2 - 0.008); open = false end
		local d = V.of(angle)
		local far = reach(self.map, p, d)
		if not open then far = math.min(far, near) end
		if blind then far = math.min(far, blind) end
		places[i] = { self.inner[i], Vector3.new(d.x * far * S, 0, d.y * far * S), self.outer[i], Vector3.new(d.x * FAR * S, 0, d.y * FAR * S) }
	end
	for _, x in places do self.darkMesh:SetPosition(x[1], x[2]); self.darkMesh:SetPosition(x[3], x[4]) end
end

local SPOTS = { Vector3.new(0, 0.5, 0), Vector3.new(0, 5, 0), Vector3.new(1.3, 3, 0), Vector3.new(-1.3, 3, 0) }
function World:frame(sim, dt, eye, men, zones)
	self.t += dt
	local t = self.t
	for i, c in self.cups do
		local on = sim.cups[i].t <= 0
		c[1].Transparency, c[2].Transparency = if on then 0 else 1, if on then 0.6 else 0.92
		c[1].CFrame = CFrame.new(c[3] + Vector3.new(0, 1.7 + math.sin(t * 2.2 + i) * 0.25, 0))
	end
	for i, a in self.altars do
		local x = sim.altars[i]
		local on = x.t <= 0
		a[1].Enabled, a[2].Enabled = on, on
		local r = math.max(0.05, 1.7 * S * x.k)
		a[3].Size = Vector3.new(0.12, r * 2, r * 2)
	end
	local up = sim.orb.hp > 0
	self.orb.Transparency = if up then 0 else 1
	self.orbGlass.Transparency = if up then 0 else 1
	self.orb.PointLight.Enabled = up
	if up then
		local r = (0.35 + 0.27 * sim.orb.hp / 60) * S * 2
		self.orb.Size = Vector3.one * r
		self.orb.CFrame = CFrame.new(World.at(sim.map.orb, 1.1 + math.sin(t * 1.7) * 0.08))
		self.orbGlass.CFrame = self.orb.CFrame
	end
	-- the ring that closes late in a round
	local closing = sim.ring < sim.map.reach - 0.01
	if closing and #self.ring == 0 then for i = 1, 40 do self.ring[i] = part(self.root, Vector3.one, CFrame.new(0, -50, 0), M.Neon, rgb(255, 90, 60), 0.45) end end
	for i, p in self.ring do
		if not closing then p.CFrame = CFrame.new(0, -50, 0); continue end
		local d = V.of(i / #self.ring * V.TAU)
		p.Size = Vector3.new(0.5, 3 + math.sin(t * 5 + i * 1.3), V.TAU * sim.ring * S / #self.ring)
		p.CFrame = World.facing(sim.map.orb + d * sim.ring, V.side(d), 0.3)
	end
	-- a wall that hides somebody turns see-through
	for _, w in self.walls do
		local hides = false
		for _, m in men do
			for _, q in SPOTS do
				local from = m + q
				local way = eye - from
				local lo, hi = 0, 1
				for _, k in { "X", "Y", "Z" } do
					local a, b = (w.lo[k] - from[k]) / way[k], (w.hi[k] - from[k]) / way[k]
					lo, hi = math.max(lo, math.min(a, b)), math.min(hi, math.max(a, b))
				end
				if lo < hi then hides = true end
			end
		end
		local to = if hides then 0.6 else 0
		if w.a ~= to then
			w.a = if to > w.a then math.min(to, w.a + dt * 4) else math.max(to, w.a - dt * 4)
			for _, p in w.parts do p.Transparency = w.a end
		end
	end
	-- the stands
	self.cheer = math.max(0, self.cheer - dt * 0.35)
	self.turn = ((self.turn or 0) + 1) % 3
	local parts, frames = {}, {}
	for i, p in self.people do
		if i % 3 ~= self.turn then continue end
		local h = math.abs(math.sin(t * (2 + p[5] * 3) + p[4])) * (0.1 + self.cheer * 1.6 * p[5])
		table.insert(parts, p[1]); table.insert(frames, CFrame.new(p[3] + Vector3.new(0, 1.1 + h, 0)))
		table.insert(parts, p[2]); table.insert(frames, CFrame.new(p[3] + Vector3.new(0, 2.75 + h * 1.1, 0)))
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end
function World:Destroy()
	self.root:Destroy()
	if self.darkMesh then self.darkMesh:Destroy() end
end
return World
