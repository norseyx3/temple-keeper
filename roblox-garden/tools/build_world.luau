-- Builds the island and writes the finished place file.
--   lune run tools/build_world.luau <place made by rojo> <output.rbxl>
-- The island is made of ordinary parts, so it can be opened and changed in Studio.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Instance, CFrame, Vector3, Color3, Enum = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local UDim2, UDim = roblox.UDim2, roblox.UDim
local rgb = Color3.fromRGB
local rad = math.rad

local input, output = process.args[1], process.args[2]
local game = roblox.deserializePlace(fs.readFile(input))
local workspace = game:GetService("Workspace")

-- Load the shared modules the way Roblox would.
local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
local cache = {}
local function load(module)
	if cache[module] == nil then
		cache[module] = luau.load(module.Source, {
			debugName = module.Name,
			environment = {
				script = module, require = load, CFrame = CFrame, Vector3 = Vector3, Color3 = Color3, game = game,
			},
			injectGlobals = true,
		})()
	end
	return cache[module]
end
local Layout = load(shared:FindFirstChild("Layout"))
local Rules = load(shared:FindFirstChild("Rules"))

-- The same island every time.
local seed = 20261223
local function random(low, high)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return low + (high - low) * (seed / 2147483648)
end

local MARBLE = rgb(236, 230, 216)
local MARBLE_DARK = rgb(206, 198, 182)
local GOLD = rgb(226, 178, 74)
local GRASS = rgb(116, 164, 84)
local GRASS_DARK = rgb(96, 142, 74)
local SAND = rgb(232, 212, 164)
local SOIL = rgb(110, 78, 56)
local PATH = rgb(216, 200, 168)
local WOOD = rgb(134, 96, 66)

local function folder(name, parent)
	local made = Instance.new("Folder")
	made.Name = name
	made.Parent = parent
	return made
end

local function part(parent, name, size, frame, color, material, shape)
	local made = Instance.new("Part")
	made.Name = name
	made.Size = size
	made.CFrame = frame
	made.Color = color
	made.Material = Enum.Material[material or "SmoothPlastic"]
	made.Anchored = true
	made.TopSurface = Enum.SurfaceType.Smooth
	made.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		made.Shape = Enum.PartType[shape]
	end
	made.Parent = parent
	return made
end

local function decor(...)
	local made = part(...)
	made.CanCollide = false
	made.CanQuery = false
	made.CanTouch = false
	return made
end

-- A round slab or pillar standing upright. frame is its middle.
local function disc(parent, name, radius, height, frame, color, material)
	return part(parent, name, Vector3.new(height, radius * 2, radius * 2), frame * CFrame.Angles(0, 0, rad(90)), color, material, "Cylinder")
end

local function wedge(parent, name, size, frame, color, material)
	local made = Instance.new("WedgePart")
	made.Name = name
	made.Size = size
	made.CFrame = frame
	made.Color = color
	made.Material = Enum.Material[material or "SmoothPlastic"]
	made.Anchored = true
	made.Parent = parent
	return made
end

local function column(parent, frame, height, radius, broken)
	-- frame is the foot of the column
	part(parent, "Foot", Vector3.new(radius * 2.8, 0.6, radius * 2.8), frame * CFrame.new(0, 0.3, 0), MARBLE_DARK, "Marble")
	disc(parent, "Shaft", radius, height - 1.2, frame * CFrame.new(0, height / 2, 0), MARBLE, "Marble")
	if not broken then
		part(parent, "Capital", Vector3.new(radius * 3, 0.6, radius * 3), frame * CFrame.new(0, height - 0.3, 0), MARBLE_DARK, "Marble")
	end
end

local function pediment(parent, frame, width, height, depth, color)
	-- Two wedges back to back make the triangle of a temple front.
	local half = width / 2
	wedge(parent, "Roof", Vector3.new(depth, height, half), frame * CFrame.new(-half / 2, height / 2, 0) * CFrame.Angles(0, rad(-90), 0) * CFrame.Angles(0, rad(180), 0), color, "Marble")
	wedge(parent, "Roof", Vector3.new(depth, height, half), frame * CFrame.new(half / 2, height / 2, 0) * CFrame.Angles(0, rad(-90), 0), color, "Marble")
end

local function cypress(parent, frame, size)
	disc(parent, "Trunk", 0.35 * size, 2 * size, frame * CFrame.new(0, size, 0), WOOD, "Wood")
	local green = rgb(60 + random(0, 16), 104 + random(0, 18), 62)
	for layer = 0, 3 do
		local width = (2.6 - layer * 0.55) * size
		decor(parent, "Leaves", Vector3.new(width, 3.4 * size, width), frame * CFrame.new(0, (3 + layer * 2.2) * size, 0) * CFrame.Angles(0, random(0, 6), 0), green:Lerp(rgb(130, 170, 90), layer * 0.1), "Grass", "Ball").Shape = Enum.PartType.Block
	end
end

local function oliveTree(parent, frame, size)
	part(parent, "Trunk", Vector3.new(0.9, 3.6, 0.9) * size, frame * CFrame.new(0, 1.7 * size, 0) * CFrame.Angles(rad(random(-8, 8)), 0, rad(random(-8, 8))), rgb(126, 106, 86), "Wood")
	for _ = 1, 4 do
		local wide = random(2.4, 3.8) * size
		decor(parent, "Leaves", Vector3.new(wide, wide, wide), frame * CFrame.new(random(-1.4, 1.4) * size, random(3.8, 5.4) * size, random(-1.4, 1.4) * size), rgb(132 + random(-8, 8), 156 + random(-8, 8), 104), "Grass", "Ball")
	end
end

local function rock(parent, frame, size)
	part(parent, "Rock", Vector3.new(random(1.4, 2.6), random(1, 1.8), random(1.4, 2.6)) * size, frame * CFrame.Angles(random(0, 0.5), random(0, 6), random(0, 0.5)), rgb(150, 144, 136), "Slate")
end

local function label(parent, text, height, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.new(12, 0, 2.4, 0)
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = 140
	gui.LightInfluence = 0
	gui.Parent = parent
	local words = Instance.new("TextLabel")
	words.Name = "Text"
	words.Size = UDim2.fromScale(1, 1)
	words.BackgroundTransparency = 1
	words.Text = text
	words.TextScaled = true
	words.TextColor3 = color or rgb(255, 250, 236)
	words.TextStrokeColor3 = rgb(60, 44, 40)
	words.TextStrokeTransparency = 0.2
	words.FontFace = roblox.Font.fromEnum(Enum.Font.FredokaOne)
	words.Parent = gui
	return gui
end

-- A small blocky person. frame is the ground they stand on, facing -Z.
local function figure(parent, name, frame, robe, trim, skin, hair, scale)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local function limb(limbName, size, offset, color, material, shape)
		return decor(model, limbName, size * scale, frame * CFrame.new(offset * scale), color, material, shape)
	end
	local torso = limb("Torso", Vector3.new(2, 2.2, 1.1), Vector3.new(0, 3, 0), robe, "Fabric")
	limb("Skirt", Vector3.new(2.3, 2, 1.5), Vector3.new(0, 1, 0), robe, "Fabric")
	limb("Belt", Vector3.new(2.1, 0.3, 1.2), Vector3.new(0, 2.1, 0), trim)
	limb("Sash", Vector3.new(0.6, 2.3, 1.2), Vector3.new(-0.6, 3, 0), trim, "Fabric")
	limb("ArmL", Vector3.new(0.75, 2, 0.8), Vector3.new(-1.4, 3, 0), skin)
	limb("ArmR", Vector3.new(0.75, 2, 0.8), Vector3.new(1.4, 3, 0), skin)
	limb("Head", Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 4.85, 0), skin)
	limb("Hair", Vector3.new(1.56, 0.6, 1.56), Vector3.new(0, 5.5, 0.05), hair)
	limb("HairBack", Vector3.new(1.56, 1.2, 0.4), Vector3.new(0, 4.9, 0.65), hair)
	limb("EyeL", Vector3.new(0.18, 0.28, 0.06), Vector3.new(-0.3, 4.9, -0.72), rgb(40, 34, 40))
	limb("EyeR", Vector3.new(0.18, 0.28, 0.06), Vector3.new(0.3, 4.9, -0.72), rgb(40, 34, 40))
	limb("Wreath", Vector3.new(1.64, 0.22, 1.64), Vector3.new(0, 5.3, 0), trim)
	model.PrimaryPart = torso
	return model
end

for _, child in workspace:GetChildren() do
	child:Destroy()
end
local map = folder("Map", workspace)

-- Sea, beach and island ------------------------------------------------------
local land = folder("Land", map)
local sea = part(land, "Sea", Vector3.new(2048, 6, 2048), CFrame.new(0, -9, 0), rgb(58, 150, 178), "SmoothPlastic")
sea.Reflectance = 0.12
sea.CanCollide = false
disc(land, "Shallows", 172, 4, CFrame.new(0, -7.8, 0), rgb(104, 196, 200)).CanCollide = false
disc(land, "Beach", 150, 6, CFrame.new(0, -4.6, 0), SAND, "Sand")
disc(land, "Grass", 136, 4, CFrame.new(0, -2, 0), GRASS, "Grass")
for i = 0, 35 do
	local angle = i / 36 * math.pi * 2
	local frame = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -136)
	part(land, "Bank", Vector3.new(random(22, 30), random(3, 4.4), random(10, 16)), frame * CFrame.new(0, -2.3, random(-2, 2)) * CFrame.Angles(0, random(-0.3, 0.3), 0), GRASS_DARK, "Grass")
end
-- An invisible fence keeps everyone out of the water.
for i = 0, 35 do
	local frame = CFrame.Angles(0, i / 36 * math.pi * 2, 0) * CFrame.new(0, 12, -147)
	local fence = part(land, "Fence", Vector3.new(27, 40, 2), frame, SAND)
	fence.Transparency = 1
	fence.CanQuery = false
end

-- The agora ------------------------------------------------------------------
local agora = folder("Agora", map)
disc(agora, "Edge", Layout.AGORA_RADIUS, 0.5, CFrame.new(0, 0.15, 0), MARBLE_DARK, "Marble")
disc(agora, "Floor", Layout.AGORA_RADIUS - 2, 0.6, CFrame.new(0, 0.2, 0), MARBLE, "Marble")
disc(agora, "Ring", 21, 0.62, CFrame.new(0, 0.22, 0), rgb(198, 172, 122), "Marble")
disc(agora, "Inner", 19.5, 0.64, CFrame.new(0, 0.24, 0), MARBLE, "Marble")
for i = 0, 11 do
	-- a sun pattern on the floor
	decor(agora, "Ray", Vector3.new(1.6, 0.1, 17), CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 0.54, -33.5), i % 2 == 0 and rgb(222, 206, 172) or rgb(210, 190, 150), "Marble")
end

local altar = folder("Altar", agora)
disc(altar, "Step1", 11, 1, CFrame.new(0, 0.9, 0), MARBLE_DARK, "Marble")
disc(altar, "Step2", 9, 1, CFrame.new(0, 1.7, 0), MARBLE, "Marble")
disc(altar, "Step3", 7, 1, CFrame.new(0, 2.5, 0), MARBLE_DARK, "Marble")
part(altar, "Block", Vector3.new(6, 3, 6), CFrame.new(0, 4.5, 0), MARBLE, "Marble")
part(altar, "Trim", Vector3.new(6.8, 0.6, 6.8), CFrame.new(0, 6.2, 0), GOLD, "Metal")
disc(altar, "Bowl", 2.6, 1, CFrame.new(0, 7, 0), rgb(150, 104, 62), "Metal")
local ember = disc(altar, "Ember", 2.1, 0.3, CFrame.new(0, 7.5, 0), rgb(255, 150, 60), "Neon")
local fire = Instance.new("Fire")
fire.Size = 9
fire.Heat = 12
fire.Color = rgb(255, 176, 90)
fire.SecondaryColor = rgb(255, 110, 70)
fire.Parent = ember
local glow = Instance.new("PointLight")
glow.Range = 36
glow.Brightness = 1.6
glow.Color = rgb(255, 184, 110)
glow.Parent = ember
label(ember, "Altar of Olympus", 7, rgb(255, 226, 150))

-- Six little god pillars round the altar, one for each blessing.
local pillars = folder("Pillars", agora)
local gods = load(shared:FindFirstChild("Skies")).gods
for i, sky in gods do
	local frame = CFrame.Angles(0, (i - 1) / #gods * math.pi * 2, 0) * CFrame.new(0, 0.5, -16)
	local holder = folder(sky.id, pillars)
	column(holder, frame, 5, 0.8)
	local gem = decor(holder, "Gem", Vector3.new(1.5, 1.5, 1.5), frame * CFrame.new(0, 6.4, 0) * CFrame.Angles(rad(45), 0, rad(45)), sky.color, "Neon")
	local light = Instance.new("PointLight")
	light.Range = 8
	light.Color = sky.color
	light.Parent = gem
end

-- Stalls ---------------------------------------------------------------------
local stalls = folder("Stalls", agora)
local looks = {
	seeds = { rgb(92, 150, 78), rgb(240, 214, 120), rgb(238, 200, 164), rgb(196, 140, 70) },
	sell = { rgb(236, 196, 92), rgb(252, 246, 226), rgb(214, 164, 124), rgb(92, 62, 44) },
	gear = { rgb(122, 74, 58), rgb(230, 140, 66), rgb(150, 104, 78), rgb(48, 40, 40) },
	beasts = { rgb(120, 144, 204), rgb(224, 230, 246), rgb(242, 208, 180), rgb(84, 58, 92) },
	orders = { rgb(166, 120, 164), rgb(240, 222, 190), rgb(178, 128, 96), rgb(150, 150, 154) },
	temple = { rgb(244, 240, 230), rgb(226, 178, 74), rgb(226, 178, 142), rgb(120, 80, 52) },
}
for index, stall in Layout.stalls do
	-- In a stall's own space +Z faces the altar.
	local frame = Layout.stall(index) * CFrame.new(0, 0.5, 0)
	local holder = folder(stall.id, stalls)
	part(holder, "Base", Vector3.new(16, 0.6, 11), frame * CFrame.new(0, 0.3, -1), MARBLE_DARK, "Marble")
	local counter = part(holder, "Counter", Vector3.new(12, 2.8, 2), frame * CFrame.new(0, 2, 2.4), WOOD, "Wood")
	part(holder, "Top", Vector3.new(13, 0.4, 2.8), frame * CFrame.new(0, 3.6, 2.4), MARBLE, "Marble")
	for _, x in { -7, 7 } do
		for _, z in { -5, 3 } do
			column(holder, frame * CFrame.new(x, 0.6, z), 9, 0.55)
		end
	end
	for stripe = 0, 7 do
		local color = if stripe % 2 == 0 then stall.color else rgb(250, 244, 230)
		local x = -7.4 + stripe * 2.114
		part(holder, "Awning", Vector3.new(2.13, 0.4, 11.5), frame * CFrame.new(x, 10.5, 0) * CFrame.Angles(rad(14), 0, 0), color, "Fabric")
		decor(holder, "Fringe", Vector3.new(2.13, 1.1, 0.3), frame * CFrame.new(x, 8.7, 5.5), color, "Fabric")
	end
	local look = looks[stall.id]
	figure(holder, stall.keeper, frame * CFrame.new(0, 0.6, -0.8) * CFrame.Angles(0, math.pi, 0), look[1], look[2], look[3], look[4], 1.15)
	label(counter, stall.name, 11.6)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = stall.id
	prompt.ActionText = stall.action
	prompt.ObjectText = stall.keeper
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.Parent = counter

	-- What is on the counter
	for i = 1, 5 do
		local x = -5.4 + i * 1.8
		local spot = frame * CFrame.new(x, 3.8, 2.4)
		if stall.id == "seeds" then
			decor(holder, "Sack", Vector3.new(1.2, 1.2, 1.2), spot * CFrame.new(0, 0.5, 0), rgb(206, 178, 128), "Fabric", "Ball")
			decor(holder, "Sprout", Vector3.new(0.3, 0.9, 0.3), spot * CFrame.new(0, 1.3, 0), GRASS)
		elseif stall.id == "sell" then
			decor(holder, "Coins", Vector3.new(0.3 + i * 0.2, 0.9, 0.9), spot * CFrame.new(0, 0.15 + i * 0.1, 0) * CFrame.Angles(0, 0, rad(90)), GOLD, "Metal", "Cylinder")
		elseif stall.id == "gear" then
			disc(holder, "Pot", 0.5, 1.2, spot * CFrame.new(0, 0.6, 0), i % 2 == 0 and rgb(186, 110, 66) or rgb(170, 170, 178), "Metal")
		elseif stall.id == "beasts" then
			local egg = ({ rgb(196, 134, 98), rgb(232, 230, 238), rgb(80, 84, 170), rgb(232, 230, 238), rgb(196, 134, 98) })[i]
			decor(holder, "Egg", Vector3.new(1.2, 1.2, 1.2), spot * CFrame.new(0, 0.6, 0), egg, "SmoothPlastic", "Ball")
		elseif stall.id == "orders" then
			decor(holder, "Scroll", Vector3.new(1.3, 0.5, 0.5), spot * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, random(0, 1), 0), rgb(244, 230, 196), "Fabric", "Cylinder")
		else
			decor(holder, "Candle", Vector3.new(0.4, 1.2, 0.4), spot * CFrame.new(0, 0.6, 0), rgb(250, 246, 232))
			decor(holder, "Flame", Vector3.new(0.3, 0.4, 0.3), spot * CFrame.new(0, 1.4, 0), rgb(255, 190, 90), "Neon", "Ball")
		end
	end
end

-- Gardens --------------------------------------------------------------------
local gardens = folder("Gardens", map)
for index = 1, Layout.PLOTS do
	local holder = folder(tostring(index), gardens)
	local frame = Layout.plot(index)
	local w, d = Layout.PLOT_WIDTH, Layout.PLOT_DEPTH
	local floor = part(holder, "Floor", Vector3.new(w, 1, d), frame * CFrame.new(0, -0.3, 0), GRASS_DARK, "Grass")
	holder:SetAttribute("Index", index)
	part(holder, "Aisle", Vector3.new(Layout.AISLE - 0.6, 0.3, d - 2), frame * CFrame.new(0, 0.25, 1), PATH, "Cobblestone")
	-- The way to the agora
	local gap = Layout.PLOT_RADIUS - d / 2 - Layout.AGORA_RADIUS + 3
	part(holder, "Path", Vector3.new(9, 0.4, gap), frame * CFrame.new(0, 0, d / 2 + gap / 2), PATH, "Cobblestone")

	-- Low walls, with a gap for the gate
	local function wall(size, offset)
		part(holder, "Wall", size, frame * CFrame.new(offset), MARBLE, "Marble")
		part(holder, "WallTop", Vector3.new(size.X + 0.5, 0.4, size.Z + 0.5), frame * CFrame.new(offset + Vector3.new(0, size.Y / 2 + 0.2, 0)), MARBLE_DARK, "Marble")
	end
	wall(Vector3.new(1.4, 2.4, d), Vector3.new(-w / 2, 1.2, 0))
	wall(Vector3.new(1.4, 2.4, d), Vector3.new(w / 2, 1.2, 0))
	wall(Vector3.new(w, 2.4, 1.4), Vector3.new(0, 1.2, -d / 2))
	local side = (w - 12) / 2
	wall(Vector3.new(side, 2.4, 1.4), Vector3.new(-(6 + side / 2), 1.2, d / 2))
	wall(Vector3.new(side, 2.4, 1.4), Vector3.new(6 + side / 2, 1.2, d / 2))

	-- Gate, like a small temple front
	local gate = folder("Gate", holder)
	column(gate, frame * CFrame.new(-6.5, 0.2, d / 2), 11, 0.95)
	column(gate, frame * CFrame.new(6.5, 0.2, d / 2), 11, 0.95)
	local lintel = part(gate, "Lintel", Vector3.new(17, 1.4, 3), frame * CFrame.new(0, 11.9, d / 2), MARBLE, "Marble")
	pediment(gate, frame * CFrame.new(0, 12.6, d / 2), 17, 3.4, 3, MARBLE_DARK)
	decor(gate, "Sun", Vector3.new(0.3, 1.8, 1.8), frame * CFrame.new(0, 14, d / 2 + 1.55) * CFrame.Angles(0, rad(90), 0), GOLD, "Metal", "Cylinder")
	label(lintel, "Empty garden", 5.4).Name = "Owner"

	-- Beds
	local beds = folder("Beds", holder)
	for cell = 1, Rules.MAX_ROWS * Rules.COLS do
		local offset = Layout.cellOffset(cell)
		local bed = part(beds, tostring(cell), Vector3.new(4.6, 0.8, 5), frame * CFrame.new(offset.X, Layout.BED_TOP - 0.4, offset.Z), SOIL, "Ground")
		bed.CanCollide = false
	end

	-- A shrine at the far end, for looks
	local shrine = frame * CFrame.new(0, 0.2, -d / 2 + 3.4)
	part(holder, "Plinth", Vector3.new(5, 1.4, 3), shrine * CFrame.new(0, 0.7, 0), MARBLE_DARK, "Marble")
	disc(holder, "Urn", 1, 2.2, shrine * CFrame.new(0, 2.5, 0), rgb(188, 112, 74), "SmoothPlastic")
	disc(holder, "UrnBand", 1.05, 0.4, shrine * CFrame.new(0, 2.7, 0), rgb(52, 40, 38))
	for _, x in { -w / 2 + 3, w / 2 - 3 } do
		cypress(holder, frame * CFrame.new(x, 0, -d / 2 - 5), random(1.1, 1.5))
	end
	floor:SetAttribute("Plot", index)
end

-- Scenery between and behind the gardens --------------------------------------
local scenery = folder("Scenery", map)
for index = 1, Layout.PLOTS do
	local between = CFrame.Angles(0, (index - 0.5) / Layout.PLOTS * math.pi * 2, 0)
	oliveTree(scenery, between * CFrame.new(random(-6, -2), 0, -66), random(1.2, 1.6))
	oliveTree(scenery, between * CFrame.new(random(8, 14), 0, -98), random(1.2, 1.7))
	cypress(scenery, between * CFrame.new(-12, 0, -108), random(1.3, 1.9))
	cypress(scenery, between * CFrame.new(2, 0, -118), random(1.3, 2))
	column(scenery, between * CFrame.new(5, 0, -78) * CFrame.Angles(0, random(0, 3), 0), random(4, 8), 1.1, true)
	-- one that fell over
	disc(scenery, "Fallen", 1.1, 7, between * CFrame.new(-6, 1, -86) * CFrame.Angles(rad(90), 0, random(-0.6, 0.6)), MARBLE, "Marble")
	for _ = 1, 4 do
		rock(scenery, between * CFrame.new(random(-16, 16), 0.2, random(-128, -74)), random(0.8, 1.7))
	end
	for _ = 1, 9 do
		local spot = between * CFrame.new(random(-15, 15), 0.45, random(-126, -60))
		local petal = ({ rgb(250, 240, 246), rgb(246, 200, 92), rgb(214, 130, 170), rgb(150, 130, 220) })[math.floor(random(1, 4.99))]
		decor(scenery, "Bloom", Vector3.new(0.7, 0.7, 0.7), spot, petal, "SmoothPlastic", "Ball")
	end
end

-- Mount Olympus on the horizon -------------------------------------------------
local olympus = folder("Olympus", map)
local peak = CFrame.new(0, -10, -760)
for layer = 0, 7 do
	local width = 420 - layer * 50
	local color = rgb(116, 128, 158):Lerp(rgb(244, 246, 252), math.clamp((layer - 3) / 3, 0, 1))
	for turn = 0, 1 do
		decor(olympus, "Rock", Vector3.new(width, 46, width * 0.8), peak * CFrame.new(random(-12, 12), 20 + layer * 38, 0) * CFrame.Angles(0, rad(turn * 45 + random(-9, 9)), 0), color, "Slate")
	end
end
local hall = peak * CFrame.new(0, 316, 0)
decor(olympus, "HallBase", Vector3.new(90, 8, 60), hall, MARBLE, "Marble")
for i = -4, 4 do
	decor(olympus, "HallColumn", Vector3.new(6, 34, 6), hall * CFrame.new(i * 10, 20, 26), MARBLE, "Marble")
end
decor(olympus, "HallWall", Vector3.new(74, 34, 40), hall * CFrame.new(0, 20, 0), rgb(255, 226, 160), "Neon")
decor(olympus, "HallTop", Vector3.new(92, 6, 62), hall * CFrame.new(0, 40, 0), GOLD, "Metal")
pediment(olympus, hall * CFrame.new(0, 43, 0), 92, 18, 62, MARBLE)
for _ = 1, 16 do
	local cloud = decor(map, "Cloud", Vector3.new(random(40, 90), random(8, 14), random(26, 50)), CFrame.new(random(-520, 520), random(150, 240), random(-600, 420)), rgb(255, 255, 255), "SmoothPlastic", "Block")
	cloud.Transparency = 0.25
	cloud.CastShadow = false
end

-- Spawn, camera and light -----------------------------------------------------
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Spawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.CFrame = CFrame.new(0, 0.2, 38)
spawn.Anchored = true
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Neutral = true
spawn.Parent = map

local lighting = game:GetService("Lighting")
lighting.Ambient = rgb(118, 112, 126)
lighting.OutdoorAmbient = rgb(140, 138, 150)
lighting.Brightness = 2.6
lighting.ClockTime = 10
lighting.GeographicLatitude = 32
lighting.ColorShift_Top = rgb(255, 238, 206)
lighting.EnvironmentDiffuseScale = 0.5
lighting.EnvironmentSpecularScale = 0.3
lighting.GlobalShadows = true
local function effect(className, properties)
	local made = Instance.new(className)
	for key, value in properties do
		made[key] = value
	end
	made.Parent = lighting
end
effect("Atmosphere", { Density = 0.28, Offset = 0.1, Color = rgb(214, 224, 240), Decay = rgb(240, 214, 190), Glare = 0.1, Haze = 1.2 })
effect("BloomEffect", { Intensity = 0.5, Size = 20, Threshold = 1.4 })
effect("ColorCorrectionEffect", { Name = "Tint", Saturation = 0.1, Contrast = 0.04 })
effect("SunRaysEffect", { Intensity = 0.06, Spread = 0.6 })

local starter = game:GetService("StarterPlayer")
starter.CharacterWalkSpeed = 20
starter.CameraMaxZoomDistance = 60
game:GetService("Players").RespawnTime = 2

local parts = 0
for _, thing in workspace:GetDescendants() do
	if thing:IsA("BasePart") then
		parts += 1
	end
end
fs.writeFile(output, roblox.serializePlace(game, false))
print(`wrote {output} with {parts} parts`)
