--!nocheck
-- A champion you can see. The shapes are the Godot game's own models, thinned and with their paint baked into the corners.
-- Where Roblox lets a game build meshes ("Enable Mesh / Image APIs" in the Creator Dashboard) you get those; everywhere else a stand-in of plain blocks and balls.
local AssetService = game:GetService("AssetService")
local Shared = game.ReplicatedStorage.Shared
local Heroes = require(Shared.Heroes)
local Shop = require(Shared.Shop)
local Figure = {}
Figure.__index = Figure
Figure.S = 3 -- studs in a metre
Figure.BIG = 1.14 -- drawn a little larger than life
Figure.meshes = nil -- true or false once we know whether meshes can be built
local S = Figure.S

local CODE = table.create(256, 0)
for i = 1, 64 do CODE[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i) + 1] = i - 1 end
local function raw(text)
	local n = #text
	local pad = if string.sub(text, -2) == "==" then 2 elseif string.sub(text, -1) == "=" then 1 else 0
	local src, out = buffer.fromstring(text), buffer.create(n // 4 * 3)
	local at = 0
	for i = 0, n - 4, 4 do
		local x = CODE[buffer.readu8(src, i) + 1] * 262144 + CODE[buffer.readu8(src, i + 1) + 1] * 4096 + CODE[buffer.readu8(src, i + 2) + 1] * 64 + CODE[buffer.readu8(src, i + 3) + 1]
		buffer.writeu8(out, at, x // 65536)
		buffer.writeu8(out, at + 1, x // 256 % 256)
		buffer.writeu8(out, at + 2, x % 256)
		at += 3
	end
	return out, at - pad
end

Figure.raw = raw

local books = {} -- [hero] = what its module holds, movements unpacked
local function book(hero)
	if books[hero] then return books[hero] end
	local m = require(Shared.Models:FindFirstChild(hero))
	for _, c in m.clips do
		local b = raw(c.q)
		c.at = table.create(c.n * #c.joints * 4)
		for i = 0, c.n * #c.joints * 4 - 1 do c.at[i + 1] = buffer.readi8(b, i) / 127 end
		c.q = nil
		if c.move then
			local v = raw(c.move)
			c.moves = table.create(c.n)
			for i = 0, c.n - 1 do c.moves[i + 1] = Vector3.new(buffer.readi8(v, i * 3), buffer.readi8(v, i * 3 + 1), buffer.readi8(v, i * 3 + 2)) / 200 end
			c.move = nil
		end
	end
	local d = Heroes.DATA[hero]
	m.size = d.h * Figure.BIG / (d.top / 16) * S -- studs for one of the model's own units
	books[hero] = m
	return m
end
Figure.book = book

local function plain(part)
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, true
	part.Material = Enum.Material.SmoothPlastic
end

local function fit(x, off) -- a mesh without the pieces a skin takes off, back in the middle of its own box
	local v, f = raw(x.v), raw(x.f)
	local keep, new, n, tri = {}, {}, 0, {}
	for i = 0, x.faces - 1 do
		local gone = false
		for _, o in off do if i >= o[1] and i <= o[2] then gone = true; break end end
		if gone then continue end
		for k = 0, 2 do
			local p = buffer.readu16(f, (i * 3 + k) * 2)
			if not new[p] then n += 1; new[p] = n; keep[n] = p end
			table.insert(tri, new[p])
		end
	end
	local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in keep do local q = Vector3.new(buffer.readi16(v, p * 6), buffer.readi16(v, p * 6 + 2), buffer.readi16(v, p * 6 + 4)); lo, hi = lo:Min(q), hi:Max(q) end
	return keep, tri, if n > 0 then (lo + hi) / 2 else Vector3.zero
end
local function brushed(coats, i, y, r, g, b) -- a skin's paint keeps the light and dark of the old one
	for _, p in coats do
		if i >= p[1] and i <= p[2] then
			local k, u = math.max(r, g, b) / p[9], math.clamp((y - p[10]) / math.max(p[11] - p[10], 1e-4), 0, 1)
			k = 0.35 + 0.65 * k
			return math.min(1, (p[3] + (p[6] - p[3]) * u) * k), math.min(1, (p[4] + (p[7] - p[4]) * u) * k), math.min(1, (p[5] + (p[8] - p[5]) * u) * k)
		end
	end
	return r, g, b
end
local function knit(x, size, dye, off, coats) -- one mesh, from its numbers to a MeshPart; also how far its middle has moved
	local v, c, n, f = raw(x.v), raw(x.c), raw(x.n), raw(x.f)
	local em = AssetService:CreateEditableMesh()
	if not em then error("no memory for meshes") end
	local k = size / 8000
	local places, colours, normals, alphas, faces = table.create(x.verts), table.create(x.verts), table.create(x.verts), table.create(x.verts, 1), table.create(x.faces)
	local keep, tri, mid = nil, nil, Vector3.zero
	if off then keep, tri, mid = fit(x, off) end
	local count, many = if keep then #keep else x.verts, if tri then #tri // 3 else x.faces
	if many == 0 then em:Destroy(); return nil end
	for at = 0, count - 1 do
		local i = if keep then keep[at + 1] else at
		places[at + 1] = Vector3.new((buffer.readi16(v, i * 6) - mid.X) * k, (buffer.readi16(v, i * 6 + 2) - mid.Y) * k, (buffer.readi16(v, i * 6 + 4) - mid.Z) * k)
		normals[at + 1] = Vector3.new(buffer.readi8(n, i * 3), buffer.readi8(n, i * 3 + 1), buffer.readi8(n, i * 3 + 2)).Unit
		local r, g, b = buffer.readu8(c, i * 3) / 255, buffer.readu8(c, i * 3 + 1) / 255, buffer.readu8(c, i * 3 + 2) / 255
		if coats then r, g, b = brushed(coats, i, buffer.readi16(v, i * 6 + 2) / 8000 + x.mid[2], r, g, b) elseif dye and dye.turn then r, g, b = Shop.dyed(dye, r, g, b) end
		colours[at + 1] = Color3.new(r, g, b)
	end
	local function corner(i) return if tri then tri[i + 1] else buffer.readu16(f, i * 2) + 1 end
	local ok = pcall(function() -- all at once, where this Roblox has it
		local A = Enum.MeshAttribute
		local vi, ni, ci = em:BatchAdd(A.Vertex, places), em:BatchAdd(A.Normal, normals), em:BatchAdd(A.Color, colours, alphas)
		local nf, cf = table.create(many), table.create(many)
		for i = 0, many - 1 do
			local p, q, r = corner(i * 3), corner(i * 3 + 1), corner(i * 3 + 2)
			faces[i + 1], nf[i + 1], cf[i + 1] = { vi[p], vi[q], vi[r] }, { ni[p], ni[q], ni[r] }, { ci[p], ci[q], ci[r] }
		end
		local fi = em:BatchAdd(A.Face, faces)
		em:BatchSetFaceAttributes(fi, nf)
		em:BatchSetFaceAttributes(fi, cf)
	end)
	if not ok then
		em:Destroy()
		em = AssetService:CreateEditableMesh()
		if not em then error("no memory for meshes") end
		local vi, ni, ci = table.create(count), table.create(count), table.create(count)
		for i = 1, count do vi[i], ni[i], ci[i] = em:AddVertex(places[i]), em:AddNormal(normals[i]), em:AddColor(colours[i], 1) end
		for i = 0, many - 1 do
			local p, q, r = corner(i * 3), corner(i * 3 + 1), corner(i * 3 + 2)
			local t = em:AddTriangle(vi[p], vi[q], vi[r])
			em:SetFaceNormals(t, { ni[p], ni[q], ni[r] })
			em:SetFaceColors(t, { ci[p], ci[q], ci[r] })
			if i % 1500 == 1499 then task.wait() end
		end
	end
	local content, kept = Content.fromObject(em), true
	pcall(function() -- a finished copy takes far less memory than one that can still be changed
		local how, done = AssetService:CreateDataModelContentAsync(content)
		if how == Enum.CreateContentResult.Success then content = done; kept = false end
	end)
	local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
	if not kept then em:Destroy() end
	plain(part)
	part.Color = Color3.new(1, 1, 1)
	return part, if kept then em else nil, mid * k
end

local moulds, making = {}, {} -- [hero .. dye] = {{joint, part, offset}}
local held = {} -- editable meshes that must stay
local function mould(hero, dye)
	local m, out = book(hero), {}
	local skin = dye and dye.tier == "skin" and require(Shared.Skins:FindFirstChild(hero)) or nil
	local function take(x, off, coats)
		local part, em, moved = knit(x, m.size, dye, off, coats)
		if not part then return end
		if em then table.insert(held, em) end
		table.insert(out, { x.joint + 1, part, CFrame.new(Vector3.new(x.mid[1], x.mid[2], x.mid[3]) * m.size + moved) })
		task.wait()
	end
	for i, x in m.meshes do take(x, skin and skin.off[i], skin and (skin.paint[i] or {})) end
	if skin then for _, x in skin.meshes do take(x) end end
	return out
end
local SHAPE = { b = Enum.PartType.Block, s = Enum.PartType.Ball, c = Enum.PartType.Cylinder }
local function rough(hero, dye) -- the stand-in
	local m, out = book(hero), {}
	local k = m.size
	local shapes = m.shapes
	if dye and dye.tier == "skin" then shapes = table.clone(shapes); for _, x in require(Shared.Skins:FindFirstChild(hero)).shapes do table.insert(shapes, x) end end
	for i, x in shapes do
		local p = Instance.new("Part")
		plain(p)
		if x[2] == "s" then -- a ball part is always round, so an egg is a block wearing a ball's mesh
			local e = Instance.new("SpecialMesh")
			e.MeshType = Enum.MeshType.Sphere
			e.Parent = p
		else p.Shape = SHAPE[x[2]] end
		p.Size = Vector3.new(x[10] * k, x[11] * k, x[12] * k)
		local r, g, b = x[13] / 255, x[14] / 255, x[15] / 255
		if dye and dye.turn then r, g, b = Shop.dyed(dye, r, g, b) elseif dye and i <= #m.shapes and not (r > g and g > b and r < 0.95 and r - b > 0.1) then r, g, b = r + (dye.col[1] - r) * 0.45, g + (dye.col[2] - g) * 0.45, b + (dye.col[3] - b) * 0.45 end
		p.Color = Color3.new(r, g, b)
		p.CastShadow = false
		table.insert(out, { x[1] + 1, p, CFrame.new(x[3] * k, x[4] * k, x[5] * k, x[6], x[7], x[8], x[9]) })
	end
	return out
end

function Figure.prepare(hero, dyeId) -- yields until the champion is ready to be shown
	local id = hero .. (dyeId or "")
	while making[id] do task.wait() end
	if moulds[id] then return moulds[id] end
	making[id] = true
	local dye = dyeId and Shop.ITEMS[dyeId]
	local got
	if Figure.meshes ~= false then
		local ok, res = pcall(mould, hero, dye)
		if ok then got = res; Figure.meshes = true
		else
			if Figure.meshes == nil then Figure.meshes = false end
			warn("Hubris: meshes can't be built here, so champions are plain blocks. Turn on 'Enable Mesh / Image APIs' for this game. (" .. tostring(res) .. ")")
		end
	end
	moulds[id] = got or rough(hero, dye)
	making[id] = nil
	return moulds[id]
end

function Figure.new(hero, dyeId, parent) -- call from a thread that may wait
	local m = book(hero)
	local model = Instance.new("Model")
	model.Name = hero
	local f = setmetatable({ hero = hero, m = m, model = model, parts = {}, offs = {}, at = {}, frames = {}, clip = nil, t = 0, w = 0, phase = math.random() * 3, walk = 0, air = 0, spin = 0, dead = nil, push = 0, tilt = 0, hurt = 0, height = Heroes.DATA[hero].h * Figure.BIG * S, legs = {} }, Figure)
	for i, x in Figure.prepare(hero, dyeId) do
		local p = x[2]:Clone()
		p.Parent = model
		f.at[i], f.parts[i], f.offs[i] = x[1], p, x[3]
	end
	for i, j in m.joints do
		if string.sub(j[1], 1, 3) == "leg" then f.legs[i - 1] = true end
	end
	local glow = Instance.new("Highlight")
	glow.FillTransparency = 1
	glow.OutlineTransparency = 0.15
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Adornee = model
	glow.Parent = model
	f.glow = glow
	model.Parent = parent
	return f
end
function Figure:Destroy() self.model:Destroy() end
function Figure:hide(on)
	if self.hidden == on then return end
	self.hidden = on
	if on then for i, p in self.parts do p.CFrame = CFrame.new(0, -500, 0) end end
	self.glow.Enabled = not on
end
function Figure:fade(x) -- 0 solid, 1 gone
	if self.faded == x then return end
	self.faded = x
	for _, p in self.parts do p.Transparency = x end
end

function Figure:play(name, secs, hit) -- a movement; hit: seconds until the moment it is about (a blow landing, a spell let go)
	local c = self.m.clips[name]
	if not c then return end
	self.clip, self.t, self.w = c, 0, 0
	self.rate = if hit and c.hit then math.clamp(c.len * c.hit / math.max(hit, 0.05), 0.4, 6) elseif secs then c.len / secs else 1
	self.lunge = if string.sub(name, 1, 4) == "blow" then 1 else 0.5
end
function Figure:stop() if self.clip then self.t = math.max(self.t, self.clip.len - 0.18 * self.rate) end end

function Figure:emote(name) self.emoting, self.emote_t = name, 0 end
function Figure:_emote(dt) -- the whole figure cheers, twirls, bows or sways
	if not self.emoting then return 0 end
	self.emote_t += dt
	local t = self.emote_t
	if t > 2.4 or self.walk > 0.3 or self.clip then self.emoting = nil; self.spin, self.bend = 0, 0; return 0 end
	local ease = math.min(1, t * 5, (2.4 - t) * 4)
	if self.emoting == "twirl" then self.spin = t / 2.4 * math.pi * 4
	elseif self.emoting == "bow" then self.bend = -0.75 * math.sin(math.min(1, t / 2.4) * math.pi)
	elseif self.emoting == "sway" then self.spin = math.sin(t * 6) * 0.6 * ease
	elseif self.emoting == "nod" then self.bend = -0.22 * math.abs(math.sin(t * 5)) * ease
	elseif self.emoting == "flip" then
		local k = math.clamp((t - 0.4) / 0.9, 0, 1)
		self.bend = k * math.pi * 2
		return math.sin(k * math.pi) * 0.9 + (1 - math.cos(self.bend)) * self.height / S * 0.5
	elseif self.emoting == "float" then self.spin = t * 1.6 * ease; return (0.7 + math.sin(t * 4) * 0.12) * ease
	elseif self.emoting == "cheer" then return math.abs(math.sin(t * 6.5)) * 0.45 * ease end
	return 0
end

local function sample(c, t, i) -- joint number i of a clip's own list
	local n, k = c.n, #c.joints
	local x = math.clamp(t / c.len, 0, 1) * (n - 1)
	local a = math.min(math.floor(x), n - 2)
	local u = x - a
	local at, p, q = c.at, (a * k + i - 1) * 4, ((a + 1) * k + i - 1) * 4
	local x1, y1, z1, w1, x2, y2, z2, w2 = at[p + 1], at[p + 2], at[p + 3], at[p + 4], at[q + 1], at[q + 2], at[q + 3], at[q + 4]
	if x1 * x2 + y1 * y2 + z1 * z2 + w1 * w2 < 0 then x2, y2, z2, w2 = -x2, -y2, -z2, -w2 end
	return x1 + (x2 - x1) * u, y1 + (y2 - y1) * u, z1 + (z2 - z1) * u, w1 + (w2 - w1) * u
end
local function mix(x1, y1, z1, w1, x2, y2, z2, w2, u)
	if x1 * x2 + y1 * y2 + z1 * z2 + w1 * w2 < 0 then x2, y2, z2, w2 = -x2, -y2, -z2, -w2 end
	return x1 + (x2 - x1) * u, y1 + (y2 - y1) * u, z1 + (z2 - z1) * u, w1 + (w2 - w1) * u
end
local function moved(c, t)
	if not c.moves then return Vector3.zero end
	local x = math.clamp(t / c.len, 0, 1) * (c.n - 1)
	local a = math.min(math.floor(x), c.n - 2)
	return c.moves[a + 1]:Lerp(c.moves[a + 2], x - a)
end

-- where: a CFrame on the ground, looking the way they face. speed in metres a second. air: metres up.
function Figure:pose(where, dt, speed, air, parts, frames)
	if self.hidden then return end
	local m, clips = self.m, self.m.clips
	self.phase += dt
	self.walk += (math.clamp(speed / 3, 0, 1) - self.walk) * math.min(1, dt * 12)
	self.air += ((if air > 0.05 then 1 else 0) - self.air) * math.min(1, dt * 14)
	local walk, idle, jump = clips.walk, clips.idle, clips.jump
	self.stride = ((self.stride or 0) + dt * math.clamp(speed / 4.6, 0.5, 2.2)) % walk.len
	local act = self.clip
	if act then
		self.t += dt * self.rate
		local left = (act.len - self.t) / self.rate
		self.w = math.clamp(math.min(self.w + dt / 0.06, left / 0.18), 0, 1)
		if self.t >= act.len then self.clip = nil; act = nil end
	end
	air += self:_emote(dt)
	local size = m.size
	local up = Vector3.zero
	if self.dead then
		self.dead = math.min(self.dead + dt, clips.die.len)
		up = moved(clips.die, self.dead) * size
	else up = moved(idle, self.phase % idle.len):Lerp(moved(walk, self.stride), self.walk) * size end
	local lean = 0
	if act and act.hit then -- the whole body goes with it: back a little, then in
		local k = self.t / act.len
		lean = if k < act.hit then -0.16 * math.sin(k / act.hit * math.pi) else 0.42 * math.exp(-(k - act.hit) * 7)
		lean *= self.lunge
	end
	self.hurt *= math.exp(-dt * 9)
	local root = where * CFrame.new(0, air * S, -lean * S) * CFrame.Angles(self.hurt * 0.3 + (self.bend or 0), self.spin, 0) * CFrame.new(up)
	for j, x in m.joints do
		local qx, qy, qz, qw = 0, 0, 0, 1
		local function from(c, t, u)
			local i = table.find(c.joints, j - 1)
			if i then
				local a, b, d, e = sample(c, t, i)
				if u >= 1 then qx, qy, qz, qw = a, b, d, e else qx, qy, qz, qw = mix(qx, qy, qz, qw, a, b, d, e, u) end
			end
		end
		if self.dead then from(clips.die, self.dead, 1)
		else
			from(idle, self.phase % idle.len, 1)
			if self.walk > 0.02 then from(walk, self.stride, self.walk) end
			if self.air > 0.02 then from(jump, (self.phase * 1.5) % jump.len, self.air) end
			if act and not (self.legs[j - 1] and self.walk > 0.4) then from(act, self.t, self.w) end
		end
		local n = 1 / math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
		local here = CFrame.new(x[3] * size, x[4] * size, x[5] * size, qx * n, qy * n, qz * n, qw * n)
		self.frames[j] = (if x[2] < 0 then root else self.frames[x[2] + 1]) * here
	end
	for i, p in self.parts do
		table.insert(parts, p)
		table.insert(frames, self.frames[self.at[i]] * self.offs[i])
	end
end
return Figure
