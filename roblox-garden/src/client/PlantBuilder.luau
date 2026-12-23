--!strict
-- Draws every crop out of simple parts. A shape is a list of blobs around a foot at 0,0,0.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Mutations = require(Shared.Mutations)

export type Blob = {
	size: Vector3,
	at: CFrame,
	color: Color3,
	shape: Enum.PartType,
	material: Enum.Material,
	tint: boolean, -- changes colour with mutations
}
export type Shape = { body: { Blob }, slots: { CFrame }, fruit: { Blob }, height: number }

local PlantBuilder = {}

local v3, cf, rad = Vector3.new, CFrame.new, math.rad
local BLOCK, BALL, ROD = Enum.PartType.Block, Enum.PartType.Ball, Enum.PartType.Cylinder

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(rad(x), rad(y), rad(z))
end

local function add(list: { Blob }, size: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?, material: Enum.Material?, tint: boolean?)
	table.insert(list, {
		size = size,
		at = at,
		color = color,
		shape = shape or BLOCK,
		material = material or Enum.Material.SmoothPlastic,
		tint = tint ~= false,
	})
end

-- A thin upright stem of the given height, starting at a point.
local function stem(list: { Blob }, foot: CFrame, height: number, width: number, color: Color3)
	add(list, v3(width, height, width), foot * cf(0, height / 2, 0), color, BLOCK, nil, false)
end

local function leaf(list: { Blob }, foot: CFrame, length: number, width: number, color: Color3)
	add(list, v3(width, length, 0.12), foot * cf(0, length / 2, 0), color, BLOCK, nil, false)
end

local function ball(list: { Blob }, at: CFrame, size: number, color: Color3, material: Enum.Material?, tint: boolean?)
	add(list, v3(size, size, size), at, color, BALL, material, tint)
end

-- A ring of petals, each a flat block that leans outwards.
local function petals(list: { Blob }, at: CFrame, count: number, length: number, width: number, lean: number, color: Color3, material: Enum.Material?)
	for i = 1, count do
		add(list, v3(width, length, 0.12), at * turn(0, i / count * 360, 0) * turn(lean, 0, 0) * cf(0, length / 2, 0), color, BLOCK, material)
	end
end

local fruits: { [string]: (Crops.Look, { Blob }) -> () } = {
	olive = function(look, out)
		ball(out, cf(0, -0.3, 0), 0.6, look.fruit)
	end,
	grape = function(look, out)
		for i, spot in { v3(-0.25, -0.2, 0), v3(0.25, -0.2, 0.05), v3(0, -0.2, 0.28), v3(-0.13, -0.58, 0.08), v3(0.15, -0.6, 0.05), v3(0, -0.94, 0.06) } do
			ball(out, cf(spot), 0.48, look.fruit:Lerp(Color3.new(1, 1, 1), i % 2 * 0.08))
		end
	end,
	fig = function(look, out)
		ball(out, cf(0, -0.5, 0), 0.8, look.fruit)
		add(out, v3(0.26, 0.4, 0.26), cf(0, -0.1, 0), look.fruit:Lerp(look.leaf, 0.4))
	end,
	pomegranate = function(look, out)
		ball(out, cf(0, -0.55, 0), 1.05, look.fruit)
		petals(out, cf(0, -1.02, 0) * turn(180, 0, 0), 4, 0.28, 0.2, 20, look.accent or look.fruit)
	end,
	goldenapple = function(look, out)
		ball(out, cf(0, -0.6, 0), 1.1, look.fruit, Enum.Material.Metal)
		add(out, v3(0.1, 0.3, 0.1), cf(0, 0, 0), look.stem, BLOCK, nil, false)
		add(out, v3(0.45, 0.08, 0.25), cf(0.25, 0.02, 0) * turn(0, 0, 20), look.leaf, BLOCK, nil, false)
	end,
	moly = function(look, out)
		petals(out, cf(0, 0, 0), 5, 0.55, 0.34, 65, look.fruit, Enum.Material.Neon)
		ball(out, cf(0, 0.12, 0), 0.32, look.accent or look.fruit, Enum.Material.Neon)
	end,
	ambrosia = function(look, out)
		ball(out, cf(0, 0, 0), 0.95, look.fruit, Enum.Material.Neon)
		petals(out, cf(0, 0.35, 0), 4, 0.42, 0.28, 60, look.accent or look.fruit)
	end,
	lotus = function(look, out)
		petals(out, cf(0, 0, 0), 8, 1.05, 0.52, 62, look.fruit)
		petals(out, cf(0, 0.05, 0), 6, 0.9, 0.46, 30, look.fruit:Lerp(Color3.new(1, 1, 1), 0.35))
		ball(out, cf(0, 0.3, 0), 0.42, look.accent or look.fruit)
	end,
	barley = function(look, out)
		for i = 0, 4 do
			local foot = turn(0, i * 72, 0) * cf(0.55, 0, 0) * turn(0, 0, -9)
			add(out, v3(0.32, 1, 0.32), foot * cf(0, 0.4, 0), look.fruit)
			add(out, v3(0.07, 0.7, 0.07), foot * cf(0, 1.1, 0), look.fruit:Lerp(Color3.new(1, 1, 1), 0.25))
		end
	end,
	crocus = function(look, out)
		for i = 0, 2 do
			local foot = turn(0, i * 120, 0) * cf(0.55, i * 0.16, 0) * turn(0, 0, -12)
			petals(out, foot, 5, 0.9, 0.42, 16, look.fruit)
			add(out, v3(0.14, 0.8, 0.14), foot * cf(0, 0.45, 0), look.accent or look.fruit, BLOCK, nil, false)
		end
	end,
	narcissus = function(look, out)
		for i = 0, 1 do
			local foot = turn(0, i * 180 + 20, 0) * cf(0.5, i * 0.4, 0) * turn(0, 0, -30)
			petals(out, foot, 6, 0.72, 0.42, 78, look.fruit)
			add(out, v3(0.45, 0.5, 0.5), foot * cf(0, 0.25, 0) * turn(0, 0, 90), look.accent or look.fruit, ROD)
		end
	end,
	hyacinth = function(look, out)
		for level = 0, 5 do
			local wide = 0.62 - level * 0.07
			for i = 0, 3 do
				local at = turn(0, i * 90 + level * 45, 0) * cf(wide * 0.7, level * 0.34, 0)
				ball(out, at, 0.5 - level * 0.03, look.fruit:Lerp(look.accent or look.fruit, level / 6))
			end
		end
	end,
	asphodel = function(look, out)
		for level = 0, 5 do
			petals(out, cf(0, level * 0.4, 0) * turn(0, level * 30, 0), 5, 0.72 - level * 0.08, 0.24, 66, look.fruit, if level % 2 == 0 then Enum.Material.Neon else nil)
		end
		ball(out, cf(0, 2.35, 0), 0.3, look.accent or look.fruit)
	end,
	laurel = function(look, out)
		for i = 0, 15 do
			local at = turn(0, 0, i / 16 * 360) * cf(0, 1.35, 0) * turn(0, i % 2 * 50 - 25, 68)
			add(out, v3(0.34, 0.95, 0.12), at, look.fruit:Lerp(look.leaf, i % 3 / 3))
		end
		ball(out, cf(0, -1.35, 0), 0.4, look.accent or look.fruit, Enum.Material.Metal)
	end,
	mandrake = function(look, out)
		add(out, v3(1.3, 1.5, 1.2), cf(0, 0.2, 0), look.fruit)
		ball(out, cf(0, 0.95, 0), 1.25, look.fruit)
		add(out, v3(0.4, 1, 0.4), cf(-0.8, 0.1, 0) * turn(0, 0, -35), look.fruit)
		add(out, v3(0.4, 1, 0.4), cf(0.8, 0.1, 0) * turn(0, 0, 35), look.fruit)
		local dark = Color3.fromRGB(58, 40, 38)
		add(out, v3(0.16, 0.24, 0.1), cf(-0.26, 1, 0.6), dark, BLOCK, nil, false)
		add(out, v3(0.16, 0.24, 0.1), cf(0.26, 1, 0.6), dark, BLOCK, nil, false)
		add(out, v3(0.34, 0.2, 0.1), cf(0, 0.66, 0.62), dark, BLOCK, nil, false)
		petals(out, cf(0, 1.5, 0), 5, 1.1, 0.42, 38, look.leaf)
		ball(out, cf(0, 1.8, 0), 0.4, look.accent or look.fruit)
	end,
	dragonteeth = function(look, out)
		for i = 0, 4 do
			local foot = turn(0, i * 72, 0) * cf(0.8, 0, 0) * turn(0, 0, 14)
			add(out, v3(0.55, 1.1, 0.55), foot * cf(0, 0.4, 0), look.fruit)
			add(out, v3(0.36, 0.7, 0.36), foot * cf(0.05, 1.2, 0) * turn(0, 0, 8), look.fruit)
			add(out, v3(0.17, 0.45, 0.17), foot * cf(0.12, 1.7, 0) * turn(0, 0, 14), look.fruit)
		end
		-- the helmet of whoever is coming up
		ball(out, cf(0, 0.75, 0), 1, Color3.fromRGB(180, 130, 70), Enum.Material.Metal)
		add(out, v3(0.18, 0.6, 1.2), cf(0, 1.35, 0), look.accent or look.fruit)
	end,
}

local function build(crop: Crops.Crop): Shape
	local look = crop.look
	local body: { Blob } = {}
	local slots: { CFrame } = {}
	local kind = look.kind
	local tall = look.height
	local light = look.leaf:Lerp(Color3.new(1, 1, 1), 0.12)

	if kind == "tree" then
		local trunk = tall * 0.5
		stem(body, cf(0, 0, 0) * turn(0, 0, 4), trunk, 0.6, look.stem)
		stem(body, cf(0, trunk * 0.7, 0) * turn(0, 40, 38), trunk * 0.5, 0.35, look.stem)
		stem(body, cf(0, trunk * 0.75, 0) * turn(0, 200, 36), trunk * 0.5, 0.35, look.stem)
		local crown = tall * 0.68
		for i, spot in { v3(0, 0.6, 0), v3(1, 0, 0.4), v3(-0.9, 0.1, 0.5), v3(0.1, -0.1, -1), v3(-0.4, 0.3, 0.9) } do
			ball(body, cf(spot * (tall * 0.17) + v3(0, crown, 0)), tall * (0.42 - i * 0.02), if i % 2 == 0 then light else look.leaf, Enum.Material.Grass, false)
		end
		for i = 1, crop.fruits do
			local angle = i / crop.fruits * math.pi * 2 + 0.5
			local out = tall * 0.31
			table.insert(slots, cf(math.cos(angle) * out, crown - tall * (0.06 + i % 2 * 0.1), math.sin(angle) * out))
		end
	elseif kind == "vine" then
		-- a wooden frame with leaves along the top
		stem(body, cf(-1.6, 0, 0), tall * 0.85, 0.25, look.stem)
		stem(body, cf(1.6, 0, 0), tall * 0.85, 0.25, look.stem)
		add(body, v3(3.8, 0.25, 0.25), cf(0, tall * 0.85, 0), look.stem, BLOCK, nil, false)
		stem(body, cf(0, 0, 0) * turn(0, 0, 10), tall * 0.85, 0.3, look.stem:Lerp(look.leaf, 0.3))
		for i = -3, 3 do
			local at = cf(i * 0.56, tall * 0.88 + i % 2 * 0.25, (i % 3 - 1) * 0.35)
			add(body, v3(0.95, 0.5, 1), at * turn(i * 12, i * 35, i * 9), if i % 2 == 0 then look.leaf else light, BLOCK, Enum.Material.Grass, false)
		end
		for i = 1, crop.fruits do
			table.insert(slots, cf(-1.6 + (i - 0.5) * 3.2 / crop.fruits, tall * 0.76, if i % 2 == 0 then 0.4 else -0.3))
		end
	elseif kind == "bush" then
		for i, spot in { v3(0, 1, 0), v3(0.9, 0.7, 0.3), v3(-0.8, 0.7, 0.5), v3(0.2, 0.7, -0.9) } do
			ball(body, cf(spot * (tall * 0.32)), tall * 0.55, if i % 2 == 0 then light else look.leaf, Enum.Material.Grass, false)
		end
		stem(body, cf(0, -0.1, 0), tall * 0.3, 0.5, look.stem)
		for i = 1, crop.fruits do
			local angle = i / crop.fruits * math.pi * 2
			local out = tall * (0.36 + i % 2 * 0.04)
			table.insert(slots, cf(math.cos(angle) * out, tall * (0.38 + i % 2 * 0.17), math.sin(angle) * out))
		end
	elseif kind == "lotus" then
		add(body, v3(0.2, 4.4, 4.4), cf(0, 0.12, 0) * turn(0, 0, 90), Color3.fromRGB(84, 176, 196), ROD, nil, false)
		for i = 0, 4 do
			local at = turn(0, i * 72 + 20, 0) * cf(1.35, 0.26, 0)
			add(body, v3(0.1, 1.3, 1.3), at * turn(0, 0, 90), if i % 2 == 0 then look.leaf else light, ROD, nil, false)
		end
		for i, spot in { v3(0.4, 0.4, 0.5), v3(-1, 0.35, 0.8), v3(1.1, 0.35, -0.9), v3(-0.8, 0.35, -0.9) } do
			if i <= crop.fruits then
				table.insert(slots, cf(spot))
			end
		end
	elseif kind == "stalk" then
		for i = 0, 4 do
			stem(body, turn(0, i * 72, 0) * cf(0.55, 0, 0) * turn(0, 0, -5), tall * 0.62, 0.14, look.stem)
			leaf(body, turn(0, i * 72 + 30, 0) * cf(0.4, 0.2, 0) * turn(0, 0, -32), tall * 0.35, 0.2, look.leaf)
		end
		table.insert(slots, cf(0, tall * 0.6, 0))
	elseif kind == "wreath" then
		stem(body, cf(0, 0, 0), tall * 0.4, 0.35, look.stem)
		petals(body, cf(0, 0.1, 0), 5, 0.9, 0.4, 62, look.leaf)
		table.insert(slots, cf(0, tall * 0.4 + 1.35, 0))
	elseif kind == "root" then
		for i = 0, 4 do
			ball(body, turn(0, i * 72, 0) * cf(1, 0.1, 0), 0.9, Color3.fromRGB(122, 88, 64), Enum.Material.Ground, false)
		end
		table.insert(slots, cf(0, 0.4, 0))
	elseif kind == "teeth" then
		for i = 0, 5 do
			ball(body, turn(0, i * 60, 0) * cf(1.35, 0.1, 0), 0.8, look.stem, Enum.Material.Slate, false)
		end
		petals(body, cf(0, 0, 0), 6, 1.5, 0.4, 70, look.leaf)
		table.insert(slots, cf(0, 0.2, 0))
	else
		-- flower and spire: leaves round the foot and a stem
		petals(body, cf(0, 0, 0), 5, tall * 0.55, 0.34, 34, look.leaf)
		stem(body, cf(0, 0, 0), tall * 0.55, 0.22, look.stem)
		table.insert(slots, cf(0, tall * 0.52, 0))
	end
	if #body > 0 and kind ~= "tree" then
		for _, blob in body do
			blob.tint = false
		end
	end

	local fruit: { Blob } = {}
	fruits[crop.id](look, fruit)
	return { body = body, slots = slots, fruit = fruit, height = tall }
end

local shapes: { [string]: Shape } = {}
function PlantBuilder.shape(cropId: string): Shape
	if not shapes[cropId] then
		shapes[cropId] = build(Crops.byId[cropId])
	end
	return shapes[cropId]
end

function PlantBuilder.make(blobs: { Blob }, parent: Instance, mutations: { string }?): { BasePart }
	-- The strongest mutation decides the colour.
	local best: Mutations.Mutation? = nil
	for _, id in mutations or {} do
		local mutation = Mutations.byId[id]
		if mutation and (not best or mutation.mult > best.mult) then
			best = mutation
		end
	end
	local parts = {}
	for index, blob in blobs do
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = index <= 4
		part.Shape = blob.shape
		part.Color = blob.color
		part.Material = blob.material
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		if best and blob.tint then
			part.Color = blob.color:Lerp(best.color, 0.72)
			if best.mult >= 8 then
				part.Material = Enum.Material.Neon
			end
		end
		part.Parent = parent
		parts[index] = part
	end
	return parts
end

-- Put the parts in place at a given scale. Offsets are small, so a tiny minimum size is kept.
function PlantBuilder.pose(parts: { BasePart }, blobs: { Blob }, foot: CFrame, scale: number)
	for index, part in parts do
		local blob = blobs[index]
		part.Size = blob.size * scale
		part.CFrame = foot * (blob.at.Rotation + blob.at.Position * scale)
	end
end

return PlantBuilder
