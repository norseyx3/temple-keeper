--!strict
-- Draws all six gardens: beds, plants, fruit, fountains and gates.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Format = require(Shared.Format)
local Gear = require(Shared.Gear)
local Layout = require(Shared.Layout)
local Mutations = require(Shared.Mutations)
local Rules = require(Shared.Rules)
local Types = require(Shared.Types)
local PlantBuilder = require(script.Parent.PlantBuilder)
local State = require(script.Parent.State)

type FruitView = { parts: { BasePart }, model: Model, key: string, scale: number, sparkle: ParticleEmitter? }
type PlantView = {
	crop: string,
	model: Model,
	parts: { BasePart },
	fruits: { [number]: FruitView },
	scale: number,
	foot: CFrame,
}

local GardenView = {}

local map = workspace:WaitForChild("Map")
local gardens = map:WaitForChild("Gardens")
local holder = Instance.new("Folder")
holder.Name = "Plants"
holder.Parent = workspace

local views: { [number]: { [number]: PlantView } } = {}
local fountains: { [number]: Folder } = {}
for plot = 1, Layout.PLOTS do
	views[plot] = {}
end

local SOIL = Color3.fromRGB(110, 78, 56)
local WILD = Color3.fromRGB(104, 148, 78)
local MARBLE = Color3.fromRGB(236, 230, 216)
local GOLD = Color3.fromRGB(240, 192, 84)

local function footOf(plot: number, cell: number): CFrame
	-- Turn each plant a little so a row does not look stamped.
	return Layout.plot(plot) * CFrame.new(Layout.cellOffset(cell)) * CFrame.Angles(0, (cell * 2.399) % 6.283, 0)
end

local function dropFruit(view: PlantView, index: number)
	local fruit = view.fruits[index]
	if fruit then
		fruit.model:Destroy()
		view.fruits[index] = nil
	end
end

local function dropPlant(plot: number, cell: number)
	local view = views[plot][cell]
	if view then
		view.model:Destroy()
		views[plot][cell] = nil
	end
end

local function bodyScale(plant: Types.Plant, now: number): number
	-- 12 steps are enough to look smooth and keep the work small.
	local grown = math.floor(Rules.progress(plant.b, plant.r, now) * 12) / 12
	return 0.18 + 0.82 * grown
end

local function fruitScale(fruit: Types.Fruit, now: number): number
	local grown = math.floor(Rules.progress(fruit.b, fruit.r, now) * 8) / 8
	return (0.2 + 0.8 * grown) * math.sqrt(fruit.s) * (if grown >= 1 then 1.12 else 1)
end

local function sparkle(fruit: Types.Fruit, part: BasePart): ParticleEmitter?
	local best = nil
	for _, id in fruit.m do
		local mutation = Mutations.byId[id]
		if mutation and (not best or mutation.mult > best.mult) then
			best = mutation
		end
	end
	if not best then
		return nil
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(best.color)
	emitter.Size = NumberSequence.new(0.35)
	emitter.Rate = math.min(12, 2 + best.mult / 3)
	emitter.Lifetime = NumberRange.new(0.6, 1.2)
	emitter.Speed = NumberRange.new(0.5, 1.5)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.LightEmission = 0.8
	emitter.Parent = part
	return emitter
end

local function drawPlant(plot: number, cell: number, plant: Types.Plant, now: number)
	local shape = PlantBuilder.shape(plant.c)
	local view = views[plot][cell]
	if view and view.crop ~= plant.c then
		dropPlant(plot, cell)
		view = nil :: any
	end
	if not view then
		local model = Instance.new("Model")
		model.Name = `{plot}_{cell}`
		view = {
			crop = plant.c,
			model = model,
			parts = PlantBuilder.make(shape.body, model),
			fruits = {},
			scale = 0,
			foot = footOf(plot, cell),
		}
		model.Parent = holder
		views[plot][cell] = view
	end
	local scale = bodyScale(plant, now)
	local moved = scale ~= view.scale
	if moved then
		view.scale = scale
		PlantBuilder.pose(view.parts, shape.body, view.foot, scale)
	end
	for index, fruit in plant.f do
		if fruit.b > now then
			dropFruit(view, index)
			continue
		end
		local key = table.concat(fruit.m, ",")
		local shown = view.fruits[index]
		if shown and shown.key ~= key then
			dropFruit(view, index)
			shown = nil :: any
		end
		if not shown then
			local model = Instance.new("Model")
			model.Name = `Fruit{index}`
			shown = { model = model, parts = PlantBuilder.make(shape.fruit, model, fruit.m), key = key, scale = 0 }
			shown.sparkle = sparkle(fruit, shown.parts[1])
			model.Parent = view.model
			view.fruits[index] = shown
		end
		local size = fruitScale(fruit, now)
		if size ~= shown.scale or moved then
			shown.scale = size
			local slot = shape.slots[(index - 1) % #shape.slots + 1]
			local at = view.foot * (slot.Rotation + slot.Position * scale)
			PlantBuilder.pose(shown.parts, shape.fruit, at, size)
		end
	end
end

local function drawBeds(plot: number)
	local garden = State.gardens[plot]
	local folder = gardens:FindFirstChild(tostring(plot))
	if not folder then
		return
	end
	local rows = if garden then garden.rows else 0
	local beds = folder:WaitForChild("Beds")
	for _, bed in beds:GetChildren() do
		if bed:IsA("BasePart") then
			local cell = tonumber(bed.Name) or 0
			local _, row = Rules.colRow(cell)
			local open = row <= rows
			bed.Color = if open then SOIL else WILD
			bed.Material = if open then Enum.Material.Ground else Enum.Material.Grass
			bed.Transparency = if open or not garden then 0 else 0.45
		end
	end
	local gate = folder:WaitForChild("Gate")
	for _, part in gate:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Sun" and part.Name ~= "Foot" and part.Name ~= "Capital" then
			part.Color = if garden and garden.golden then GOLD else MARBLE
		end
	end
	local lintel = gate:FindFirstChild("Lintel")
	local owner = lintel and lintel:FindFirstChild("Owner")
	local text = owner and owner:FindFirstChild("Text")
	if text and text:IsA("TextLabel") then
		text.Text = if garden then `{garden.name}'s garden` else "Empty garden"
	end
end

local function drawFountains(plot: number)
	if fountains[plot] then
		fountains[plot]:Destroy()
		fountains[plot] = nil :: any
	end
	local garden = State.gardens[plot]
	if not garden or #garden.fountains == 0 then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = `Fountains{plot}`
	fountains[plot] = folder
	local colors = {
		bronze = Color3.fromRGB(196, 126, 70),
		silver = Color3.fromRGB(204, 212, 224),
		gold = Color3.fromRGB(255, 204, 80),
	}
	for _, fountain in garden.fountains do
		local gear = Gear.byId[fountain.k]
		local foot = Layout.plot(plot) * CFrame.new(Layout.cellOffset(fountain.cell) + Vector3.new(1.9, -0.1, 2))
		local color = (colors :: any)[fountain.k]
		local function piece(size: Vector3, at: CFrame, tint: Color3, material: Enum.Material): BasePart
			local part = Instance.new("Part")
			part.Shape = Enum.PartType.Cylinder
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.Size = size
			part.CFrame = foot * at * CFrame.Angles(0, 0, math.rad(90))
			part.Color = tint
			part.Material = material
			part.Parent = folder
			return part
		end
		piece(Vector3.new(0.5, 1.5, 1.5), CFrame.new(0, 0.25, 0), color, Enum.Material.Metal)
		piece(Vector3.new(1.4, 0.5, 0.5), CFrame.new(0, 1, 0), color, Enum.Material.Metal)
		local bowl = piece(Vector3.new(0.3, 1.1, 1.1), CFrame.new(0, 1.7, 0), color, Enum.Material.Metal)
		local reach = (gear.reach or 1) * (Layout.CELL + 1) + 1
		local spray = Instance.new("ParticleEmitter")
		spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		spray.Color = ColorSequence.new(Color3.fromRGB(150, 214, 255))
		spray.Size = NumberSequence.new(0.3)
		spray.Rate = 26
		spray.Lifetime = NumberRange.new(0.8, 1.1)
		spray.Speed = NumberRange.new(reach, reach * 1.4)
		spray.SpreadAngle = Vector2.new(35, 35)
		spray.Acceleration = Vector3.new(0, -22, 0)
		spray.EmissionDirection = Enum.NormalId.Right
		spray.Parent = bowl
	end
	folder.Parent = holder
end

local function drawGarden(plot: number)
	local garden = State.gardens[plot]
	for cell in views[plot] do
		if not garden or not garden.plants[tostring(cell)] then
			dropPlant(plot, cell)
		end
	end
	drawBeds(plot)
	drawFountains(plot)
end

-- The words that float over the plant you are looking at.
function GardenView.describe(plant: Types.Plant, now: number): string
	local crop = Crops.byId[plant.c]
	local ripe, best, soonest = 0, 0, math.huge
	local names = {}
	for _, fruit in plant.f do
		if fruit.r <= now then
			ripe += 1
		else
			soonest = math.min(soonest, fruit.r - now)
		end
		if fruit.b <= now then
			best = math.max(best, Rules.value(plant.c, fruit.s, fruit.m))
			for _, id in fruit.m do
				names[Mutations.byId[id].name] = true
			end
		end
	end
	local text = crop.name
	for name in names do
		text = `{name} {text}`
	end
	if ripe > 0 then
		text ..= if crop.regrow then `\n{ripe} ripe, best {Format.number(best)}` else `\nRipe, worth {Format.number(best)}`
	elseif soonest < math.huge then
		text ..= `\n{Format.time(soonest)}`
	end
	return text
end

function GardenView.start()
	State.on("garden", drawGarden)
	State.on("fountains", drawFountains)
	State.on("plant", function(plot, cell, plant)
		if not plant then
			dropPlant(plot, cell)
		elseif State.gardens[plot] then
			drawPlant(plot, cell, plant, State.now())
		end
	end)
	for plot = 1, Layout.PLOTS do
		drawBeds(plot)
	end

	-- Growth. Far gardens are redrawn less often.
	task.spawn(function()
		local tick = 0
		while true do
			task.wait(0.25)
			tick += 1
			local now = State.now()
			local character = Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			for plot, garden in State.gardens do
				local far = not root or (root.Position - Layout.plot(plot).Position).Magnitude > 70
				if not far or tick % 8 == plot % 8 then
					for key, plant in garden.plants do
						drawPlant(plot, tonumber(key) :: number, plant, now)
					end
				end
			end
		end
	end)
end

return GardenView
