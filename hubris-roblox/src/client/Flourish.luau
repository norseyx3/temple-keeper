--!nocheck
-- Victory poses and takedowns: what a player may have around their champion when they are the best of a match, and over whoever they knock out.
-- Takedowns are small, over in a second and a half, and lie on the ground or rise: they never hide anybody.
local World = require(script.Parent.World)
local part, disc, ball = World.part, World.disc, World.ball
local M, rgb = Enum.Material, Color3.fromRGB
local TAU = math.pi * 2
local Flourish = { falls = {}, poses = {} }
local function rnd(a, b) return a + math.random() * (b - a) end
local function flat(p) p.CastShadow = false; return p end

-- ---------------------------------------------------------------- takedowns: fx is an Effects, p the ground under them, in studs
function Flourish.falls.obols(fx, p)
	local l, x = {}, {}
	for i = 1, 9 do
		l[i] = flat(disc(fx.root, 0.55, 0.14, p, M.Metal, rgb(236, 186, 74)))
		local a = i / 9 * TAU + rnd(-0.2, 0.2)
		x[i] = { Vector3.new(math.cos(a), 0, math.sin(a)) * rnd(2.5, 5.5), rnd(4, 7), rnd(0, 6) }
	end
	fx:add(1.5, l, function(k)
		for i, q in l do
			local u = math.min(1, k * 1.9)
			local y = math.abs(math.sin(u * math.pi * 1.5)) * x[i][2] * (1 - u) ^ 0.7 + 0.12
			q.CFrame = CFrame.new(p + x[i][1] * u + Vector3.new(0, y, 0)) * (if u < 1 then CFrame.Angles(u * 14 + x[i][3], u * 9, 0) else CFrame.identity) * CFrame.Angles(0, 0, math.pi / 2)
			q.Transparency = math.max(0, k * 4 - 3)
		end
	end)
end
function Flourish.falls.petals(fx, p) -- asphodel comes up where they fell
	local l, x = {}, {}
	for i = 1, 12 do
		local at = Vector3.new(math.cos(i * 2.4), 0, math.sin(i * 2.4)) * (math.sqrt(i / 12) * 4)
		local h = rnd(1.4, 2.6)
		l[i * 2 - 1] = flat(part(fx.root, Vector3.new(0.15, h, 0.15), CFrame.new(0, -600, 0), M.Grass, rgb(96, 168, 110)))
		l[i * 2] = flat(ball(fx.root, 0.42, Vector3.new(0, -600, 0), M.Neon, if i % 3 == 0 then rgb(255, 214, 240) else rgb(244, 244, 255)))
		x[i] = { at, h }
	end
	fx:add(1.7, l, function(k)
		for i, q in x do
			local u = math.clamp(k * 5 - i * 0.12, 0, 1)
			l[i * 2 - 1].CFrame = CFrame.new(p + q[1] + Vector3.new(0, q[2] * (u - 0.5), 0))
			l[i * 2].CFrame = CFrame.new(p + q[1] + Vector3.new(0, q[2] * u, 0))
			l[i * 2 - 1].Transparency, l[i * 2].Transparency = math.max(0, k * 4 - 3), math.max(0, k * 4 - 3)
		end
	end)
end
function Flourish.falls.doves(fx, p)
	local l, x = {}, {}
	for i = 1, 5 do
		for j, s in { Vector3.new(0.5, 0.5, 1.3), Vector3.new(1.4, 0.12, 0.7), Vector3.new(1.4, 0.12, 0.7) } do l[(i - 1) * 3 + j] = flat(part(fx.root, s, CFrame.new(p), M.SmoothPlastic, rgb(250, 250, 255))) end
		x[i] = { i / 5 * TAU + rnd(-0.3, 0.3), rnd(5, 8), rnd(0, 3) }
	end
	fx:add(1.6, l, function(k)
		for i, q in x do
			local d = Vector3.new(math.cos(q[1]), 0, math.sin(q[1]))
			local at = p + d * (1 + k * q[2]) + Vector3.new(0, 1 + k * 13, 0)
			local cf = CFrame.lookAt(at, at + d + Vector3.new(0, 0.8, 0))
			local flap = math.sin(k * 40 + q[3]) * 0.8
			local n = (i - 1) * 3
			l[n + 1].CFrame = cf
			l[n + 2].CFrame = cf * CFrame.Angles(0, 0, flap) * CFrame.new(0.8, 0, 0)
			l[n + 3].CFrame = cf * CFrame.Angles(0, 0, -flap) * CFrame.new(-0.8, 0, 0)
			for j = 1, 3 do l[n + j].Transparency = math.max(0, k * 3 - 2) end
		end
	end)
end
function Flourish.falls.embers(fx, p)
	local l, x = {}, {}
	for i = 1, 16 do
		l[i] = flat(part(fx.root, Vector3.one * rnd(0.25, 0.6), CFrame.new(p), M.Neon, rgb(255, 170, 70):Lerp(rgb(255, 226, 150), math.random())))
		x[i] = { rnd(0, TAU), rnd(0.5, 3), rnd(5, 12) }
	end
	fx:add(1.6, l, function(k)
		for i, q in x do
			local a = q[1] + k * 3
			l[i].CFrame = CFrame.new(p + Vector3.new(math.cos(a) * q[2], 0.3 + k * q[3], math.sin(a) * q[2])) * CFrame.Angles(k * 6, a, 0)
			l[i].Transparency = k * k
		end
	end)
end
function Flourish.falls.stars(fx, p) -- they are set in the sky: points of light, joined up
	local at = { Vector3.new(-3, 4, 0), Vector3.new(-1.6, 6.2, 1), Vector3.new(0.2, 5.4, -0.6), Vector3.new(1.6, 7.6, 0.4), Vector3.new(3.4, 7, -0.4), Vector3.new(2.4, 4.6, 0.6) }
	local l = {}
	for i = 1, 6 do l[i] = flat(ball(fx.root, 0.42, p, M.Neon, rgb(255, 250, 220))) end
	for i = 1, 5 do l[6 + i] = flat(part(fx.root, Vector3.one * 0.1, CFrame.new(p), M.Neon, rgb(170, 200, 255))) end
	fx:add(1.6, l, function(k)
		local up = 1 - (1 - math.min(1, k * 3)) ^ 3
		local q = {}
		for i, v in at do q[i] = p + Vector3.new(v.X * up, v.Y * up, v.Z * up); l[i].CFrame = CFrame.new(q[i]); l[i].Transparency = math.max(0, k * 3 - 2) end
		for i = 1, 5 do
			local a, b = q[i], q[i + 1]
			l[6 + i].Size = Vector3.new(0.12, 0.12, math.max(0.05, (b - a).Magnitude))
			if (b - a).Magnitude > 0.01 then l[6 + i].CFrame = CFrame.lookAt((a + b) / 2, b) end
			l[6 + i].Transparency = math.clamp(math.max(1.4 - k * 4, k * 3 - 2), 0, 1)
		end
	end)
end

-- ---------------------------------------------------------------- victory poses: each builds its things in root and returns {parts, fn(t, frames)}; the pedestal is about 14 studs wide, its top at 0
local function each(n, make) local l = {}; for i = 1, n do l[i] = make(i) end return l end
function Flourish.poses.laurels(root)
	local l = each(46, function(i) return flat(part(root, Vector3.new(0.5, 0.06, 1.1), CFrame.new(0, -90, 0), M.SmoothPlastic, if i % 4 == 0 then rgb(255, 214, 110) else rgb(110, 176, 88):Lerp(rgb(70, 130, 70), math.random()))) end)
	return l, function(t, frames)
		for i = 1, #l do
			local k = (t * 0.16 + i * 0.618) % 1
			local a, r = i * 2.4, 1.5 + (i * 0.37 % 1) * 6.5
			frames[i] = CFrame.new(math.cos(a) * r + math.sin(t + i) * 0.5, 13 - k * 13.5, math.sin(a) * r) * CFrame.Angles(math.sin(t * 2 + i) * 0.9, a + t, math.cos(t * 1.7 + i) * 0.7)
		end
	end
end
function Flourish.poses.halo(root)
	local l = each(24, function(i) return flat(part(root, Vector3.new(0.5, if i % 3 == 0 then 3 else 1.5, 0.25), CFrame.new(0, -90, 0), M.Neon, if i % 3 == 0 then rgb(255, 240, 190) else rgb(255, 204, 96))) end)
	return l, function(t, frames)
		for i = 1, #l do
			local a = i / #l * TAU + t * 0.3
			frames[i] = CFrame.new(0, 4.6, 3 * -1) * CFrame.Angles(0, 0, a) * CFrame.new(0, 5.4 + (if i % 3 == 0 then 0.7 else 0) + math.sin(t * 2 + i) * 0.12, 0)
		end
	end
end
function Flourish.poses.torches(root)
	local l = {}
	for i = 1, 8 do
		table.insert(l, part(root, Vector3.new(0.4, 4.4, 0.4), CFrame.new(0, -90, 0), M.Wood, rgb(116, 78, 50)))
		table.insert(l, disc(root, 0.65, 0.5, Vector3.new(0, -90, 0), M.Metal, rgb(222, 170, 80)))
		for k = 1, 3 do table.insert(l, flat(part(root, Vector3.one * (1.15 - k * 0.28), CFrame.new(0, -90, 0), M.Neon, ({ rgb(255, 130, 50), rgb(255, 180, 70), rgb(255, 236, 160) })[k]))) end
		if i % 2 == 0 then local lamp = Instance.new("PointLight"); lamp.Color, lamp.Range, lamp.Brightness = rgb(255, 170, 90), 14, 1.6; lamp.Parent = l[#l] end
	end
	return l, function(t, frames)
		for i = 0, 7 do
			local at = CFrame.Angles(0, math.rad(70 + i * 220 / 7), 0) -- none in front of them
				 * CFrame.new(0, 0, 6.1)
			local n = i * 5
			frames[n + 1], frames[n + 2] = at * CFrame.new(0, 2, 0), at * CFrame.new(0, 4.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for k = 1, 3 do frames[n + 2 + k] = at * CFrame.new(math.sin(t * 7 + i + k) * 0.12, 4.5 + k * 0.42 + math.sin(t * 9 + i * 2 + k) * 0.1, 0) * CFrame.Angles(t * 2 + k, t * 3 + i, 0.6) end
		end
	end
end
function Flourish.poses.thunder(root)
	local l = each(22, function(i) return flat(ball(root, 1.3 + (i * 0.37 % 1) * 1.1, Vector3.new(0, -90, 0), M.SmoothPlastic, rgb(72, 76, 112):Lerp(rgb(150, 156, 196), i * 0.618 % 1))) end)
	for _ = 1, 10 do table.insert(l, flat(part(root, Vector3.new(0.28, 1, 0.28), CFrame.new(0, -90, 0), M.Neon, rgb(200, 226, 255)))) end
	return l, function(t, frames)
		for i = 1, 22 do local a = i * 2.4 + t * 0.12; frames[i] = CFrame.new(math.cos(a) * math.sqrt(i / 22) * 7, 12.4 + math.sin(t + i) * 0.25, math.sin(a) * math.sqrt(i / 22) * 5 - 1) end
		for b = 0, 1 do -- two bolts, each there for a moment
			local beat = (t * 0.8 + b * 0.5)
			local on, seed = beat % 1 < 0.22, math.floor(beat) * 7 + b * 3
			local last = Vector3.new(math.sin(seed) * 5, 11.6, -2.5)
			for k = 1, 5 do
				local q = Vector3.new(math.sin(seed) * 5 + math.sin(seed * 3 + k * 5) * 1.3, 11.6 - k * 2.4, -2.5 + math.cos(seed + k * 3) * 0.8)
				local p = l[22 + b * 5 + k]
				p.Size = Vector3.new(0.28, 0.28, (q - last).Magnitude + 0.15)
				frames[22 + b * 5 + k] = if on then CFrame.lookAt((q + last) / 2, q) else CFrame.new(0, -90, 0)
				last = q
			end
		end
	end
end
function Flourish.poses.stars(root)
	local l = each(40, function(i) return flat(ball(root, 0.1 + (i * 0.37 % 1) * 0.16, Vector3.new(0, -90, 0), M.Neon, if i % 5 == 0 then rgb(255, 224, 160) else rgb(220, 232, 255))) end)
	return l, function(t, frames)
		for i = 1, #l do
			local a, r = i * 2.4 + t * (0.25 + (i * 0.21 % 1) * 0.25), 3.6 + (i * 0.618 % 1) * 4
			frames[i] = CFrame.new(math.cos(a) * r, 0.6 + (i * 0.383 % 1) * 11 + math.sin(t + i) * 0.2, math.sin(a) * r)
		end
	end
end
return Flourish
