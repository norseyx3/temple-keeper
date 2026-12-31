--!nocheck
-- What abilities look like: marks on the ground, things that fly, blows, bursts, numbers.
local Shared = game.ReplicatedStorage.Shared
local V = require(Shared.V)
local Heroes = require(Shared.Heroes)
local Form = require(Shared.Form)
local Shop = require(Shared.Shop)
local Flourish = require(script.Parent.Flourish)
local Figure = require(script.Parent.Figure)
local World = require(script.Parent.World)
local Sounds = require(script.Parent.Sounds)
local S = Figure.S
local M = Enum.Material
local part, disc, ball, at = World.part, World.disc, World.ball, World.at
local FAR = CFrame.new(0, -600, 0)
local Effects = {}
Effects.__index = Effects
local rgb = Color3.fromRGB
local function c(r, g, b) return Color3.new(r, g, b) end
Effects.FOE, Effects.KIN, Effects.MINE = rgb(255, 72, 60), rgb(84, 170, 255), rgb(120, 255, 190)
local LOOK = { swordlight = c(1, 0.86, 0.45), mau = c(0.25, 0.85, 0.8), wisp = c(0.5, 0.65, 1), redwyrm = c(1, 0.35, 0.2), adder = c(0.45, 0.8, 0.75), plume = c(0.3, 0.9, 0.6), serpent = c(0.3, 0.9, 0.7), ray = c(1, 0.88, 0.45),
	hammer = c(0.65, 0.8, 1), knife = c(0.7, 1, 0.55), wolf = c(0.7, 0.85, 1), web = c(0.92, 0.88, 1), spider = c(0.8, 0.5, 1), brand = c(0.85, 0.45, 1), ghosthound = c(0.75, 0.7, 1), king = c(1, 0.8, 0.35), hound = c(0.6, 0.4, 0.9),
	eagle = c(1, 0.85, 0.5), bolt = c(0.65, 0.85, 1), water = c(0.45, 0.85, 0.9), wave = c(0.45, 0.85, 0.9), morningstar = c(0.75, 1, 0.92), spear = c(1, 0.8, 0.5), venom = c(0.7, 0.95, 0.35), chain = c(0.7, 0.65, 0.85), thorn = c(1, 0.55, 0.75),
	flowers = c(1, 0.6, 0.8), garland = c(1, 0.65, 0.8), henge = c(0.65, 0.75, 1), jorm = c(0.35, 0.8, 0.7), maelstrom = c(0.3, 0.7, 1), nest = c(0.6, 0.95, 0.35), noonday = c(1, 0.85, 0.4), roads = c(0.8, 0.45, 1), roundtable = c(1, 0.85, 0.5),
	storm = c(0.6, 0.8, 1), swordstone = c(1, 0.9, 0.6), tartarus = c(0.5, 0.3, 0.85), thunderhead = c(0.6, 0.75, 1), triple = c(0.85, 0.5, 1), wall = c(0.4, 0.8, 1), webbing = c(0.92, 0.9, 1), wind = c(0.7, 1, 0.9) }
function Effects.plain(a) -- an ability's own colour
	if a.look and LOOK[a.look] then return LOOK[a.look] end
	local d = Heroes.DATA[string.split(a.via or "", ".")[1]]
	return if d then c(d.color[1], d.color[2], d.color[3]) else c(1, 1, 1)
end

function Effects:colour(a, b) -- in the colour of whose skin it is; b: who did it, where that is known
	local col = Effects.plain(a)
	if not b then
		local hero = string.split(a.via or "", ".")[1]
		for _, x in self.sim.bodies do
			if x.hero ~= hero then continue end
			if b and b.dye ~= x.dye then return col end -- two of them, dressed differently: nobody could tell
			b = x
		end
	end
	local look = b and b.dye and Shop.ITEMS[b.dye]
	return if look and look.col then c(look.col[1], look.col[2], look.col[3]):Lerp(col, 0.15) else col
end

function Effects.new(sync, men, me)
	local root = Instance.new("Folder")
	root.Name = "Effects"
	root.Parent = workspace
	return setmetatable({ sync = sync, sim = sync.sim, me = me, men = men, root = root, live = {}, shots = {}, zones = {}, shake = 0, texts = {} }, Effects)
end
function Effects:Destroy() self.root:Destroy() end
function Effects:side(team, by) return if by == self.me.id then Effects.MINE elseif team == self.me.team then Effects.KIN else Effects.FOE end

function Effects:add(secs, things, fn) -- fn(k) with k from 0 to 1, then the things go
	if #self.live > 160 then self:_end(table.remove(self.live, 1)) end
	table.insert(self.live, { t = 0, secs = secs, things = things, fn = fn })
	fn(0)
end
function Effects:_end(x) for _, p in x.things do p:Destroy() end end

-- ---------------------------------------------------------------- small pieces
function Effects:burstOf(p, colour, n, speed, y, size) -- sparks flying out
	local l, ways = {}, {}
	for i = 1, n do
		local s = (size or 0.5) * (0.6 + math.random() * 0.8)
		l[i] = part(self.root, Vector3.one * s, CFrame.new(at(p, y or 0.8)), M.Neon, colour:Lerp(Color3.new(1, 1, 1), math.random() * 0.5))
		l[i].CastShadow = false
		local d = V.of(math.random() * V.TAU)
		ways[i] = Vector3.new(d.x, 0.3 + math.random() * 0.9, d.y) * (speed * (0.5 + math.random() * 0.6))
	end
	local from = at(p, y or 0.8)
	self:add(0.45, l, function(k)
		local t = k * 0.45
		for i, x in l do
			x.CFrame = CFrame.new(from + ways[i] * t - Vector3.new(0, 26 * t * t, 0)) * CFrame.Angles(t * 9 + i, t * 7, 0)
			x.Transparency = k * k
		end
	end)
end
function Effects:ringOut(p, r, colour, secs) -- a wave along the ground
	local n = 20
	local l = {}
	for i = 1, n do l[i] = part(self.root, Vector3.one, FAR, M.Neon, colour, 0.2) end
	self:add(secs or 0.35, l, function(k)
		local q = r * (0.25 + 0.75 * (1 - (1 - k) ^ 3))
		for i, x in l do
			local d = V.of(i / n * V.TAU)
			x.Size = Vector3.new(0.7 * (1 - k * 0.7), 0.6 * (1 - k), V.TAU * q * S / n + 0.2)
			x.CFrame = World.facing(p + d * q, V.side(d), 0.1)
			x.Transparency = 0.15 + k * 0.85
		end
	end)
end
function Effects:flash(p, colour, r, y)
	local b = ball(self.root, 1, at(p, y or 0.8), M.Neon, colour, 0.3)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = colour, r * S * 2.4, 4
	lamp.Parent = b
	self:add(0.22, { b }, function(k)
		b.Size = Vector3.one * (r * S * (0.5 + k))
		b.Transparency = 0.35 + k * 0.65
		lamp.Brightness = 4 * (1 - k)
	end)
end
function Effects:spikes(p, r, colour, n, high, material) -- out of the ground and back
	local l, x = {}, {}
	for i = 1, n do
		local d, far = V.of(i * 2.4), math.sqrt(i / n) * r * 0.92
		local h = high * (0.6 + math.random() * 0.6)
		l[i] = part(self.root, Vector3.new(0.7, h, 0.7), FAR, material or M.SmoothPlastic, colour:Lerp(Color3.new(), math.random() * 0.3))
		x[i] = { at(p + d * far), h, CFrame.Angles((math.random() - 0.5) * 0.7, math.random() * 6, (math.random() - 0.5) * 0.7) }
	end
	self:add(0.75, l, function(k)
		local up = if k < 0.18 then k / 0.18 elseif k > 0.65 then 1 - (k - 0.65) / 0.35 else 1
		for i, q in l do q.CFrame = CFrame.new(x[i][1] + Vector3.new(0, x[i][2] * (up - 0.5) - 0.1, 0)) * x[i][3] end
	end)
end
function Effects:lightning(from, to, colour, thick) -- both in studs
	local n = math.max(3, math.floor((to - from).Magnitude / 4))
	local l, last = {}, from
	for i = 1, n do
		local q = from:Lerp(to, i / n)
		if i < n then q += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2.6 end
		l[i] = part(self.root, Vector3.new(thick, thick, (q - last).Magnitude + 0.1), CFrame.lookAt((q + last) / 2, q), M.Neon, colour:Lerp(Color3.new(1, 1, 1), 0.4))
		l[i].CastShadow = false
		last = q
	end
	self:add(0.22, l, function(k) for _, x in l do x.Transparency = k end end)
end
function Effects:text(p, words, colour, size, y)
	local a = Instance.new("Part")
	a.Anchored, a.CanCollide, a.CanQuery, a.Transparency, a.Size = true, false, false, 1, Vector3.one * 0.2
	a.CFrame = CFrame.new(at(p, y or 2.4) + Vector3.new((math.random() - 0.5) * 2, 0, (math.random() - 0.5) * 1.5))
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.LightInfluence = UDim2.fromOffset(160, 40), true, 0
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency, t.Size, t.Text, t.TextColor3 = 1, UDim2.fromScale(1, 1), words, colour
	t.TextSize, t.Font, t.TextStrokeTransparency = size, Enum.Font.FredokaOne, 0.35
	t.Parent = g
	g.Parent = a
	a.Parent = self.root
	local from = a.CFrame.Position
	self:add(0.85, { a }, function(k)
		a.CFrame = CFrame.new(from + Vector3.new(0, 3.2 * (1 - (1 - k) ^ 2), 0))
		t.TextTransparency = math.max(0, k * 2.5 - 1.5)
		t.TextStrokeTransparency = 0.35 + 0.65 * math.max(0, k * 2.5 - 1.5)
	end)
end

-- ---------------------------------------------------------------- things that fly
local FLY = {}
local function long(root, len, thick, colour, material) return part(root, Vector3.new(thick, thick, len), FAR, material or M.SmoothPlastic, colour) end
function FLY.spear(root, col) return { { long(root, 6, 0.25, rgb(130, 92, 58), M.Wood), CFrame.new() }, { long(root, 1.4, 0.6, col, M.Neon), CFrame.new(0, 0, -3.4) } } end
function FLY.hammer(root, col) return { { long(root, 3, 0.45, rgb(110, 74, 48), M.Wood), CFrame.new(0, 0, 0.8) }, { part(root, Vector3.new(2.8, 1.7, 1.7), FAR, M.Metal, rgb(170, 190, 220)), CFrame.new(0, 0, -1) }, { part(root, Vector3.new(3.1, 0.5, 1.9), FAR, M.Neon, col), CFrame.new(0, 0, -1) } }, 18 end
function FLY.knife(root, col) return { { part(root, Vector3.new(0.5, 0.15, 2.6), FAR, M.Neon, col), CFrame.new(0, 0, -0.6) }, { long(root, 1, 0.35, rgb(60, 50, 60)), CFrame.new(0, 0, 1.1) } }, 16 end
function FLY.swordlight(root, col) return { { part(root, Vector3.new(4.6, 0.25, 1.1), FAR, M.Neon, col), CFrame.new() }, { part(root, Vector3.new(2.6, 0.3, 1.1), FAR, M.Neon, c(1, 1, 1)), CFrame.new(0, 0, -0.9) } } end
function FLY.thorn(root, col) return { { long(root, 2.2, 0.35, col, M.Neon), CFrame.new() }, { ball(root, 0.45, Vector3.zero, M.Neon, rgb(255, 225, 240)), CFrame.new(0, 0, -1) } } end
function FLY.plume(root, col) return { { part(root, Vector3.new(0.9, 0.15, 3), FAR, M.Neon, col), CFrame.new() }, { long(root, 3.8, 0.18, rgb(255, 240, 200)), CFrame.new(0, 0, 0.3) } } end
function FLY.wave(root, col) return { { part(root, Vector3.new(7.5, 3.2, 1.6), FAR, M.Glass, col, 0.25), CFrame.new(0, -1, 0) }, { part(root, Vector3.new(7.5, 0.7, 2.2), FAR, M.Neon, rgb(230, 250, 255)), CFrame.new(0, 0.7, -0.5) } } end
function FLY.chain(root, col)
	local l = { { part(root, Vector3.new(1.4, 0.4, 0.4), FAR, M.Metal, rgb(150, 150, 170)), CFrame.new(0, 0, -0.9) } }
	for i = 0, 5 do table.insert(l, { part(root, Vector3.new(if i % 2 == 0 then 0.7 else 0.25, if i % 2 == 0 then 0.25 else 0.7, 1), FAR, M.Metal, col), CFrame.new(0, 0, i * 0.85) }) end
	return l
end
local function beast(col, dark, heads) -- something on four legs
	return function(root)
		local l = { { part(root, Vector3.new(1.5, 1.5, 3.4), FAR, M.SmoothPlastic, dark), CFrame.new(0, 0.3, 0.3) }, { part(root, Vector3.new(0.35, 0.35, 1.8), FAR, M.Neon, col), CFrame.new(0, 0.9, 2.6) * CFrame.Angles(0.5, 0, 0) } }
		for k = 1, heads do
			local x = (k - (heads + 1) / 2) * 1.25
			table.insert(l, { part(root, Vector3.new(1.1, 1.1, 1.7), FAR, M.SmoothPlastic, dark), CFrame.new(x, 1.1, -1.9) * CFrame.Angles(0, -x * 0.25, 0) })
			for _, s in { -1, 1 } do
				table.insert(l, { part(root, Vector3.new(0.22, 0.22, 0.2), FAR, M.Neon, col), CFrame.new(x + s * 0.3, 1.4, -2.75) })
				table.insert(l, { part(root, Vector3.new(0.3, 0.7, 0.3), FAR, M.SmoothPlastic, col), CFrame.new(x + s * 0.38, 1.9, -1.4) })
			end
		end
		for _, s in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do table.insert(l, { part(root, Vector3.new(0.5, 1.5, 0.5), FAR, M.SmoothPlastic, dark), CFrame.new(s[1] * 0.5, -0.9, s[2] * 1.2), s[1] * s[2] }) end
		return l, 0, true
	end
end
FLY.hound = beast(rgb(190, 110, 255), rgb(52, 40, 74), 3)
FLY.ghosthound = beast(rgb(220, 210, 255), rgb(130, 120, 190), 1)
FLY.wolf = beast(rgb(190, 225, 255), rgb(110, 126, 160), 1)
FLY.mau = beast(rgb(70, 235, 220), rgb(36, 32, 46), 1)
FLY.spider = function(root, col)
	local l = { { ball(root, 1, Vector3.zero, M.SmoothPlastic, rgb(66, 44, 84)), CFrame.new(0, -0.4, 0.8) }, { ball(root, 0.65, Vector3.zero, M.SmoothPlastic, rgb(96, 62, 120)), CFrame.new(0, -0.4, -0.6) } }
	for i = 0, 7 do local s = if i % 2 == 0 then 1 else -1; table.insert(l, { part(root, Vector3.new(2, 0.2, 0.2), FAR, M.SmoothPlastic, col), CFrame.new(s * 1.3, -0.6, (i // 2) * 0.6 - 0.9) * CFrame.Angles(0, 0, -s * 0.5), s }) end
	return l, 0, true
end
local function snake(col, n, size)
	return function(root)
		local l = {}
		for i = 0, n - 1 do table.insert(l, { ball(root, size * (1 - i / n * 0.7), Vector3.zero, if i % 3 == 0 then M.Neon else M.SmoothPlastic, col:Lerp(Color3.new(), if i % 2 == 0 then 0 else 0.25)), CFrame.new(0, 0, i * size * 0.95), i }) end
		return l, 0, false, true
	end
end
FLY.adder = snake(LOOK.adder, 6, 0.55)
FLY.serpent = snake(LOOK.serpent, 11, 1.5)
FLY.redwyrm = snake(LOOK.redwyrm, 11, 1.5)
FLY.eagle = function(root, col)
	return { { part(root, Vector3.new(1, 0.9, 2.4), FAR, M.SmoothPlastic, rgb(122, 84, 52)), CFrame.new() }, { ball(root, 0.55, Vector3.zero, M.SmoothPlastic, rgb(255, 245, 225)), CFrame.new(0, 0.3, -1.4) }, { part(root, Vector3.new(2.8, 0.2, 1.4), FAR, M.SmoothPlastic, rgb(150, 104, 62)), CFrame.new(1.8, 0.3, 0), "wing" }, { part(root, Vector3.new(2.8, 0.2, 1.4), FAR, M.SmoothPlastic, rgb(150, 104, 62)), CFrame.new(-1.8, 0.3, 0), "wing" }, { part(root, Vector3.new(1.4, 0.15, 1.2), FAR, M.Neon, col), CFrame.new(0, 0, 1.6) } }
end
local function star(root, col, r) return { { ball(root, r, Vector3.zero, M.Neon, col:Lerp(Color3.new(1, 1, 1), 0.45)), CFrame.new() }, { ball(root, r * 1.7, Vector3.zero, M.ForceField, col, 0), CFrame.new() } } end

function Effects:_shot(s)
	local a = s.a
	local col = self:colour(a, self.sim.bodies[s.by])
	local folder = Instance.new("Folder")
	folder.Parent = self.root
	local make = FLY[a.look]
	local l, spin, runs, winds
	if make then l, spin, runs, winds = make(folder, col) else l = star(folder, col, math.clamp(s.rad * S * 0.75, 0.45, 2.4)) end
	-- a glow under it in the colour of its side, as wide as it really is
	local mark = disc(folder, s.rad * S, 0.1, Vector3.new(0, -500, 0), M.Neon, self:side(s.team, s.by), 0.55)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, 0.35, 0), Vector3.new(0, -0.35, 0)
	a0.Parent, a1.Parent = l[1][1], l[1][1]
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.LightEmission, trail.FaceCamera = a0, a1, 0.22, 0.8, true
	trail.Color = ColorSequence.new(col)
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.WidthScale = NumberSequence.new(1.6, 0)
	trail.Parent = l[1][1]
	return { folder = folder, l = l, spin = spin or 0, runs = runs, winds = winds, mark = mark, t = 0 }
end
function Effects:_fly(dt, parts, frames)
	local now = {}
	for _, s in self.sync.shots do
		now[s.id] = true
		local f = self.shots[s.id]
		if not f then f = self:_shot(s); self.shots[s.id] = f end
		f.t += dt
		local cf = World.facing(s.at, s.dir, if f.runs then 0.75 else 1.05)
		table.insert(parts, f.mark); table.insert(frames, CFrame.new(at(s.at, 0.05)) * CFrame.Angles(0, 0, math.pi / 2))
		if f.spin ~= 0 then cf *= CFrame.Angles(0, f.t * f.spin, 0) end
		for _, x in f.l do
			local g = x[2]
			if f.runs and x[3] then g = g * CFrame.Angles(math.sin(f.t * 22) * 0.7 * x[3], 0, 0)
			elseif f.winds then g = g * CFrame.new(math.sin(f.t * 14 - x[3] * 0.8) * 0.7, 0, 0)
			elseif x[3] == "wing" then g = CFrame.Angles(0, 0, math.sin(f.t * 16) * 0.6 * math.sign(g.X)) * g end
			table.insert(parts, x[1]); table.insert(frames, cf * g)
		end
	end
	for id, f in self.shots do if not now[id] then f.folder:Destroy(); self.shots[id] = nil end end
end

-- ---------------------------------------------------------------- marks on the ground
local function flat(folder, a, rad, side, colour, clear, y, material) -- the shape itself, as pieces; each is {part, offset, whole size}
	local l = {}
	local r = rad * S
	local function box(x, z, off, turn) table.insert(l, { part(folder, Vector3.new(x, 0.1, z), FAR, material, colour, clear), CFrame.Angles(0, turn or 0, 0) * CFrame.new(off or 0, y, 0), Vector3.new(x, 0.1, z) }) end
	local shape = a.shape
	if shape == "ring" then
		local hole = a.hole * S
		local n = 30
		for i = 1, n do
			local ang = i / n * V.TAU
			table.insert(l, { part(folder, Vector3.new(r - hole, 0.1, V.TAU * (r + hole) / 2 / n + 0.3), FAR, material, colour, clear), CFrame.Angles(0, ang, 0) * CFrame.new((r + hole) / 2, y, 0) })
		end
	elseif shape == "lane" then box(r * 2, a.thin * S * 2)
	elseif shape == "square" then box(r * 2, r * 2)
	elseif shape == "cross" then box(r * 2, a.thin * S * 2); box(a.thin * S * 2, r * 2)
	elseif shape == "roads" then for k = 0, 2 do box(r, a.thin * S * 2, r / 2, V.TAU * k / 3) end
	else
		local p = disc(folder, r, 0.1, Vector3.new(0, -600, 0), material, colour, clear)
		table.insert(l, { p, CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.1, r * 2, r * 2), true })
	end
	return l
end
local PROPS = {}
function PROPS.flowers(f, r, col)
	for i = 1, 16 do
		local d = V.of(i * 2.4) * (math.sqrt(i / 16) * r * 0.9)
		f(part, Vector3.new(0.2, 1.4, 0.2), CFrame.new(d.x, 0.7, d.y), M.Grass, rgb(90, 170, 90))
		f(ball, 0.5, CFrame.new(d.x, 1.6, d.y), M.SmoothPlastic, if i % 3 == 0 then rgb(255, 240, 250) else col)
	end
end
PROPS.garland = PROPS.flowers
function PROPS.henge(f, r)
	for i = 0, 7 do
		local cf = CFrame.Angles(0, i / 8 * V.TAU, 0) * CFrame.new(r, 0, 0)
		f(part, Vector3.new(1.2, 5, 1.9), cf * CFrame.new(0, 2.5, 0), M.Slate, rgb(150, 158, 180))
		if i % 2 == 0 then f(part, Vector3.new(1.3, 0.9, 4), cf * CFrame.new(0, 5.3, 0), M.Slate, rgb(170, 178, 200)) end
	end
end
function PROPS.roundtable(f, r)
	for i = 0, 11 do f(part, Vector3.new(0.35, 3.4, 0.9), CFrame.Angles(0, i / 12 * V.TAU, 0) * CFrame.new(r * 0.94, 1.7, 0), M.Neon, rgb(255, 224, 140)) end
	f(disc, r * 0.4, CFrame.new(0, 0.5, 0), M.Wood, rgb(140, 98, 62))
end
function PROPS.nest(f, r, col) for i = 0, 6 do f(ball, 0.75 - i * 0.05, CFrame.Angles(0, i * 0.9, 0) * CFrame.new(1.1 - i * 0.12, 0.6 + i * 0.35, 0), M.SmoothPlastic, if i % 2 == 0 then col else rgb(70, 130, 60)) end end
function PROPS.swordstone(f)
	f(part, Vector3.new(3, 2, 2.6), CFrame.new(0, 1, 0) * CFrame.Angles(0, 0.4, 0), M.Slate, rgb(150, 150, 160))
	f(part, Vector3.new(0.6, 4, 0.2), CFrame.new(0, 3.6, 0), M.Neon, rgb(230, 240, 255))
	f(part, Vector3.new(2.2, 0.35, 0.4), CFrame.new(0, 5.4, 0), M.Metal, rgb(230, 180, 70))
end
function PROPS.webbing(f, r) for i = 0, 5 do f(part, Vector3.new(r * 2, 0.08, 0.16), CFrame.Angles(0, i / 6 * math.pi, 0) * CFrame.new(0, 0.3, 0), M.SmoothPlastic, rgb(240, 236, 255)) end end
PROPS.web = PROPS.webbing
function PROPS.triple(f, _, col) for i = 0, 2 do local cf = CFrame.Angles(0, i / 3 * V.TAU, 0) * CFrame.new(1.2, 0, 0); f(part, Vector3.new(0.35, 5, 0.35), cf * CFrame.new(0, 2.5, 0), M.Wood, rgb(110, 76, 54)); f(ball, 0.7, cf * CFrame.new(0, 5.4, 0), M.Neon, col) end end
local SWIRL = { maelstrom = true, tartarus = true, wind = true, storm = true, noonday = true, thunderhead = true }

function Effects:_zone(z)
	local a = z.a
	local folder = Instance.new("Folder")
	folder.Parent = self.root
	local by = self.sim.bodies[z.by]
	local kin = by and by.team == self.me.team
	local rim, col = self:side(by and by.team, z.by), self:colour(a, by)
	local y = 0.1 + (z.id % 12) * 0.012
	local g = { folder = folder, t = 0, wait = z.wait, base = {}, fill = {}, props = {}, col = col, live = false, side = z.side, pos = z.pos, swirl = {} }
	if a.wall then
		local len = z.rad * 2 * S
		for i = 0, 7 do table.insert(g.props, { part(folder, Vector3.new(1.2, 5 + (i % 2), len / 8 + 0.1), FAR, M.Glass, col, 0.25), CFrame.new(0, 2.6, len * ((i + 0.5) / 8 - 0.5)), i }) end
		table.insert(g.props, { part(folder, Vector3.new(1.6, 0.4, len + 0.4), FAR, M.Neon, rim), CFrame.new(0, 0.2, 0) })
		g.wall = true
		return g
	end
	if a.kind == "seed" then
		g.base = { { ball(folder, 0.7, Vector3.new(0, -600, 0), M.Neon, col), CFrame.new(0, 1, 0) }, { disc(folder, 1.8, 0.1, Vector3.new(0, -600, 0), M.Neon, rim, 0.5), CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2) } }
		return g
	end
	g.base = flat(folder, a, z.rad, z.side, rim, 0.72, y, M.Neon)
	if z.wait > 0.12 and a.shape ~= "ring" then g.fill = flat(folder, a, z.rad, z.side, rim, 0.45, y + 0.1, M.Neon) end
	if not a.shape or a.shape == "" then -- a sharp edge, so there is no doubt where it ends
		local n = 24
		for i = 1, n do table.insert(g.base, { part(folder, Vector3.new(0.25, 0.14, V.TAU * z.rad * S / n + 0.1), FAR, M.Neon, rim), CFrame.Angles(0, i / n * V.TAU, 0) * CFrame.new(z.rad * S - 0.12, y + 0.05, 0) }) end
	end
	return g
end
function Effects:_bloom(g, z) -- it is in force now: what stands there for as long as it lasts
	g.live = true
	local a, r = z.a, z.rad * S
	for _, x in g.fill do x[1]:Destroy() end
	g.fill = {}
	if a.look == "decoy" and self.sim.bodies[z.by] then
		task.spawn(function()
			local b = self.sim.bodies[z.by]
			local f = Figure.new(b.hero, b.dye, g.folder)
			f.glow.OutlineColor = self:side(b.team, 0)
			g.figure = f
		end)
		return
	end
	local function f(make, size, cf, material, colour)
		local p
		if make == part then p = part(g.folder, size, FAR, material, colour)
		elseif make == disc then p = disc(g.folder, size, 0.5, Vector3.new(0, -600, 0), material, colour); cf *= CFrame.Angles(0, 0, math.pi / 2)
		else p = ball(g.folder, size, Vector3.new(0, -600, 0), material, colour) end
		table.insert(g.props, { p, cf })
	end
	if PROPS[a.look] then PROPS[a.look](f, r, g.col) end
	if SWIRL[a.look] or a.suck then
		for i = 0, 17 do table.insert(g.swirl, { part(g.folder, Vector3.new(0.4, 0.2, 2), FAR, M.Neon, g.col, 0.25), i / 18 * V.TAU, 0.25 + 0.7 * ((i * 0.618) % 1) }) end
	end
end
function Effects:_ground(dt, parts, frames)
	local now, age = {}, self.sync.zones_age or 0
	for _, z in self.sync.zones do
		now[z.id] = true
		local g = self.zones[z.id]
		if not g then g = self:_zone(z); self.zones[z.id] = g end
		g.t += dt
		local by = self.sim.bodies[z.by]
		local p = if z.a.follow and by and by.see and by.at then by.at else z.pos
		local yaw = if V.len(z.side) > 0.1 then -V.angle(z.side) else 0
		local here = CFrame.new(at(p)) * CFrame.Angles(0, yaw, 0)
		local left = z.delay - age
		if left <= 0 and not g.live and z.life > 0 and not g.wall then self:_bloom(g, z) end
		for _, x in g.base do table.insert(parts, x[1]); table.insert(frames, here * x[2]) end
		local k = math.clamp(1 - left / math.max(0.05, g.wait), 0.02, 1)
		for _, x in g.fill do
			if x[4] then x[1].Size = Vector3.new(0.1, x[3].Y * k, x[3].Z * k) elseif x[3] then x[1].Size = Vector3.new(x[3].X * (if z.a.shape == "roads" then 1 else k), 0.1, x[3].Z * k) end
			table.insert(parts, x[1]); table.insert(frames, here * x[2])
		end
		local up = math.min(1, g.t * 5)
		if g.wall then here = CFrame.new(at(p)) * CFrame.Angles(0, yaw + math.pi / 2, 0) end
		for i, x in g.props do
			table.insert(parts, x[1])
			table.insert(frames, here * CFrame.new(0, (up - 1) * 5 + (if g.wall and x[3] then math.sin(g.t * 5 + x[3]) * 0.4 else 0), 0) * x[2])
		end
		for _, x in g.swirl do
			local ang = x[2] + g.t * (3.2 - x[3])
			local far = x[3] * z.rad * S * (1 - (g.t * 0.35 + x[2]) % 1 * 0.4)
			table.insert(parts, x[1]); table.insert(frames, here * CFrame.Angles(0, -ang, 0) * CFrame.new(far, 0.5 + x[3], 0))
		end
		if g.figure then g.figure:pose(World.facing(p, if by then by.face else V.new(0, 1)), dt, 0, 0, parts, frames) end
		if g.live and (z.a.look == "storm" or z.a.look == "thunderhead") and math.random() < dt * 5 then
			local d = p + V.of(math.random() * 6.3) * (math.random() * z.rad)
			self:lightning(at(d, 9), at(d, 0), g.col, 0.4)
		end
	end
	for id, g in self.zones do if not now[id] then g.folder:Destroy(); self.zones[id] = nil end end
end

-- ---------------------------------------------------------------- what happens
function Effects:slash(b, key, reach, cone, last, angle, foe)
	local a = Heroes.find(key)
	local col = if foe then Effects.FOE:Lerp(Color3.new(1, 1, 1), 0.25) else self:colour(a, b):Lerp(Color3.new(1, 1, 1), 0.3)
	local wide = math.rad(cone)
	local l = {}
	if cone < 45 then -- a thrust
		l[1] = part(self.root, Vector3.new(if last then 1.1 else 0.7, 0.2, reach * S), FAR, M.Neon, col, 0.2)
		self:add(0.2, l, function(k)
			local d = V.of(b.angle or angle)
			local p = l[1]
			p.Size = Vector3.new((if last then 1.4 else 0.8) * (1 - k), 0.25, reach * S * math.min(1, 0.4 + k * 2))
			p.CFrame = World.facing(b.at or b.pos, d, 1) * CFrame.new(0, 0, -p.Size.Z / 2)
			p.Transparency = 0.1 + k * 0.9
		end)
		return
	end
	local n = math.max(5, math.ceil(wide * reach * 1.6))
	local dir = if (b.combo or 0) % 2 == 0 then 1 else -1
	for i = 1, n do l[i] = part(self.root, Vector3.new(0.3, 0.2, 1), FAR, M.Neon, col, 0.2) end
	local thick = if last then 1.5 else 0.95
	self:add(if last then 0.28 else 0.22, l, function(k)
		local mid = b.angle or angle
		local p = b.at or b.pos
		for i, x in l do
			local u = (i - 0.5) / n
			local born = if dir > 0 then u else 1 - u
			local d = V.of(mid + (u - 0.5) * wide)
			local age = k * 1.6 - born * 0.6
			x.Transparency = if age < 0 then 1 else math.clamp(0.1 + age * 1.1, 0, 1)
			local w = math.max(0.05, thick * math.sin(math.pi * (0.12 + 0.76 * born)) * (1 - math.clamp(age, 0, 1) * 0.6))
			x.Size = Vector3.new(w * 1.4, 0.18, wide * reach * S / n + 0.15)
			x.CFrame = World.facing(p + d * (reach - 0.25), V.side(d), 1)
		end
	end)
end
function Effects:boom(key, p, r, angle, big)
	local a = Heroes.find(key)
	if not a then return end
	local col = self:colour(a)
	local kind = a.boom or a.look
	if a.shape == "lane" or a.shape == "cross" or a.shape == "roads" then
		local folder = Instance.new("Folder")
		folder.Parent = self.root
		local l = flat(folder, a, r, nil, col, 0.1, 0.4, M.Neon)
		local here = CFrame.new(at(p)) * CFrame.Angles(0, -(angle or 0), 0)
		self:add(0.4, { folder }, function(k) for _, x in l do x[1].CFrame = here * x[2]; x[1].Transparency = 0.1 + k * 0.9; if x[3] then x[1].Size = Vector3.new(x[3].X, 0.2 + 3 * (1 - k), x[3].Z * (1 - k * 0.5)) end end end)
	else self:ringOut(p, r, col, 0.4) end
	if kind == "hands" then self:spikes(p, r, rgb(150, 130, 190), 14, 4.5)
	elseif kind == "roots" or kind == "hawthorn" then self:spikes(p, r, rgb(96, 150, 84), 16, 4, M.Wood)
	elseif kind == "winter" or kind == "shards" then self:spikes(p, r, rgb(190, 230, 255), 16, 5, M.Glass)
	elseif kind == "strike" or kind == "bolt" then for _ = 1, 3 do self:lightning(at(p, 14), at(p + V.of(math.random() * 6) * (r * 0.4 * math.random()), 0), col, 0.8) end; self:flash(p, col, r)
	elseif kind == "pillar" or kind == "stonefall" or kind == "whetstone" then
		local x = disc(self.root, r * S * 0.55, 12, at(p, 6), M.Slate, if kind == "pillar" then rgb(224, 172, 70) else rgb(150, 150, 165))
		self:add(0.55, { x }, function(k) x.CFrame = CFrame.new(at(p, 0) + Vector3.new(0, 6 - k * k * 14, 0)) * CFrame.Angles(0, 0, math.pi / 2) end)
		self:burstOf(p, rgb(190, 180, 170), 10, 16, 0.3, 0.8)
	elseif kind == "starfallen" or kind == "heat" or kind == "noonday" then self:flash(p, col, r * 1.3); self:burstOf(p, col, 14, 18, 0.3, 0.7)
	else self:flash(p, col, math.min(r, 3)); self:burstOf(p, col, 9, 14, 0.4) end
	if big or r > 2.6 then self.shake = math.max(self.shake, 0.35) end
end

local WORDS = { block = "BLOCK", counter = "COUNTER!", dull = "DULLED" }
function Effects:event(e, figures)
	local sim, n = self.sim, e[1]
	local b = type(e[2]) == "number" and sim.bodies[e[2]] or nil
	local f = b and figures[b.id]
	if n == "cast" then
		if f and b ~= self.me then f:play(if e[3] == "m1" then "blow" .. (e[5] or 0) else e[3], nil, math.max(e[4], 0.09)) end
	elseif n == "loose" then
		if e[3] ~= "m1" and b then self:burstOf(b.at or b.pos, self:colour(b:now(e[3]), b), 5, 9, 0.9, 0.35) end
		if b and e[3] == "f" then self:ringOut(b.at or b.pos, 3, self:colour(b.abil.f, b), 0.6); self:flash(b.at or b.pos, self:colour(b.abil.f, b), 2.4); self.shake = math.max(self.shake, 0.3) end
		if b and b ~= self.me and b.abil[e[3]].kind == "leap" then Sounds.at("jump", b.pos) end
	elseif n == "swing" then
		if b then self:slash(b, e[3], e[4], e[5], e[6], e[8], b.team ~= self.me.team); Sounds.at(if e[6] then "swing_big" else "swing", b.pos) end
	elseif n == "nova" then self:boom(e[3], e[4], e[5], e[6])
	elseif n == "boom" then self:boom(e[3], e[4], e[5], e[6], true)
	elseif n == "burst" then self:boom(e[3], e[4], e[5])
	elseif n == "zap" then self:lightning(at(e[3], 1), at(e[4], 1), self:colour(Heroes.find(e[5])), 0.55); Sounds.at("zap", e[4])
	elseif n == "beam" then
		local col = self:colour(Heroes.find(e[5]))
		local p, q = at(e[3], 1), at(e[4], 1)
		if (q - p).Magnitude > 0.5 then
			local x = part(self.root, Vector3.new(0.6, 0.6, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q), M.Neon, col)
			x.CastShadow = false
			self:add(0.25, { x }, function(k) x.Size = Vector3.new(0.6 * (1 - k), 0.6 * (1 - k), x.Size.Z); x.Transparency = k end)
		end
	elseif n == "dust" then self:burstOf(e[2], rgb(200, 190, 175), 7, 8, 0.2, 0.8)
	elseif n == "hit" then
		if f then f.hurt = 1 end
		self:burstOf(e[3], if b and b.team == self.me.team then Effects.FOE else rgb(255, 240, 200), math.clamp(math.floor(e[5] / 3), 3, 9), 13, 1)
		Sounds.at(if e[5] > 18 then "hit_big" else "hit", e[3])
		if b == self.me and e[5] > 14 then self.shake = math.max(self.shake, 0.4) end
	elseif n == "num" then self:number(b, e[3], e[4], e[5])
	elseif n == "mend" then if b then self:burstOf(b.at or b.pos, rgb(120, 255, 150), 6, 6, 0.6, 0.4) end
	elseif n == "riposte" then if b then self:ringOut(b.at or b.pos, 1.8, rgb(255, 230, 120), 0.35); self:flash(b.at or b.pos, rgb(255, 230, 120), 1.6); Sounds.at("clang", b.pos) end
	elseif n == "fall" then
		if f then f.dead = 0 end
		local by = sim.bodies[e[3]]
		local look = b and by and by.fall and Shop.ITEMS[by.fall]
		if look and Flourish.falls[look.fall] then Flourish.falls[look.fall](self, at(b.at or b.pos, 0)) end
		if b then self:burstOf(b.at or b.pos, self:colour(b.abil.f, b), 16, 15, 1, 0.7) end
		self.shake = math.max(self.shake, 0.4)
	elseif n == "rise" then if f then f.dead = nil end
	elseif n == "pop" then self:burstOf(e[3], rgb(255, 255, 255), 4, 8, 1, 0.3)
	elseif n == "cancel" then if f and b ~= self.me then f:stop() end
	elseif n == "snd" then Sounds.at(e[2], e[3])
	elseif n == "mark" then self:call(e[4], b)
	elseif n == "orbhit" then self:burstOf(e[2], rgb(255, 214, 102), 5, 10, 1.1); Sounds.at("clang", e[2])
	elseif n == "orb" then if e[2] > 0 then self:flash(sim.map.orb, rgb(255, 214, 102), 3); self:burstOf(sim.map.orb, rgb(255, 214, 102), 18, 18, 1.1, 0.7) end
	elseif n == "emote" then if f then f:emote(e[3]) end end
end
function Effects:number(b, n, kind, src)
	if not b or not (b.at or b.pos) then return end
	local p = b.at or b.pos
	if WORDS[kind] then self:text(p, WORDS[kind], rgb(255, 226, 130), 22); return end
	-- small ticks are added up, so that a burn is one number and not twenty
	local key = b.id .. kind .. tostring(src)
	local x = self.texts[key]
	if x then x.n += n else self.texts[key] = { n = n, t = 0, b = b, kind = kind, mine = src == self.me.id or b == self.me } end
end
function Effects:_numbers(dt)
	for k, x in self.texts do
		x.t += dt
		if x.t > (if x.kind == "hit" or x.kind == "heal" then 0.03 else 0.45) then
			self.texts[k] = nil
			local n = math.round(x.n)
			if n >= 1 and x.b.see then
				local col = if x.kind == "heal" then rgb(120, 255, 140) elseif x.kind == "ward" then rgb(190, 210, 255) elseif x.b == self.me then rgb(255, 100, 90) else rgb(255, 245, 220)
				self:text(x.b.at or x.b.pos, (if x.kind == "heal" then "+" else "") .. n, col, (if x.mine then 20 else 14) + math.min(14, n * 0.4))
			end
		end
	end
end
function Effects:call(p, b) -- a call-out
	local l = { disc(self.root, 2.2, 0.1, at(p, 0.1), M.Neon, rgb(255, 224, 90), 0.4), part(self.root, Vector3.new(0.5, 8, 0.5), CFrame.new(at(p, 1.6)), M.Neon, rgb(255, 224, 90), 0.4) }
	self:add(2.5, l, function(k) for _, x in l do x.Transparency = 0.3 + k * 0.7 end end)
	Sounds.at("chime", p)
	if b then self:text(p, b.name .. ": here", rgb(255, 224, 90), 18) end
end

function Effects:lives(dt)
	for i = #self.live, 1, -1 do
		local x = self.live[i]
		x.t += dt
		if x.t >= x.secs then self:_end(x); table.remove(self.live, i) else x.fn(x.t / x.secs) end
	end
end
function Effects:frame(dt, parts, frames)
	self:lives(dt)
	self.shake = math.max(0, self.shake - dt * 1.6)
	self:_fly(dt, parts, frames)
	self:_ground(dt, parts, frames)
	self:_numbers(dt)
end
return Effects
