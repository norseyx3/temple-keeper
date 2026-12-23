--!strict
-- Beasts and Acolytes wandering round the gardens. Only for show, so each client moves its own.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Beasts = require(Shared.Beasts)
local Layout = require(Shared.Layout)
local Rules = require(Shared.Rules)
local PlantBuilder = require(script.Parent.PlantBuilder)
local State = require(script.Parent.State)

local Creatures = {}

type Creature = {
	parts: { BasePart },
	blobs: { PlantBuilder.Blob },
	folder: Folder,
	plot: number,
	scale: number,
	at: Vector3, -- in the garden's own space
	goal: Vector3,
	face: number,
	rest: number,
	speed: number,
	fly: number,
	worker: boolean,
	clock: number,
}

local v3, cf = Vector3.new, CFrame.new
local BLOCK, BALL = Enum.PartType.Block, Enum.PartType.Ball

local holder = Instance.new("Folder")
holder.Name = "Creatures"
holder.Parent = workspace

local function blob(list: { PlantBuilder.Blob }, size: Vector3, at: Vector3, color: Color3, shape: Enum.PartType?, neon: boolean?)
	table.insert(list, {
		size = size,
		at = cf(at),
		color = color,
		shape = shape or BLOCK,
		material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
		tint = false,
	})
end

local DARK = Color3.fromRGB(38, 32, 38)

-- Everything faces -Z and stands on 0.
local shapes: { [string]: (Color3, Color3) -> { PlantBuilder.Blob } } = {
	bug = function(main, accent)
		local list = {}
		blob(list, v3(1.1, 1, 1.5), v3(0, 0, 0), main)
		blob(list, v3(1.14, 1.04, 0.28), v3(0, 0, 0.1), accent)
		blob(list, v3(1.14, 1.04, 0.28), v3(0, 0, 0.6), accent)
		blob(list, v3(1.1, 0.08, 0.7), v3(-0.8, 0.7, 0), Color3.fromRGB(226, 240, 250))
		blob(list, v3(1.1, 0.08, 0.7), v3(0.8, 0.7, 0), Color3.fromRGB(226, 240, 250))
		blob(list, v3(0.2, 0.26, 0.08), v3(-0.28, 0.1, -0.77), DARK)
		blob(list, v3(0.2, 0.26, 0.08), v3(0.28, 0.1, -0.77), DARK)
		return list
	end,
	shell = function(main, accent)
		local list = {}
		blob(list, v3(2.2, 2.2, 2.2), v3(0, 0.75, 0.1), accent, BALL)
		blob(list, v3(1.9, 0.5, 2.2), v3(0, 0.45, 0), main)
		blob(list, v3(0.8, 0.8, 0.9), v3(0, 0.8, -1.4), main)
		blob(list, v3(0.14, 0.2, 0.08), v3(-0.22, 0.95, -1.87), DARK)
		blob(list, v3(0.14, 0.2, 0.08), v3(0.22, 0.95, -1.87), DARK)
		for _, x in { -0.8, 0.8 } do
			for _, z in { -0.8, 0.8 } do
				blob(list, v3(0.5, 0.5, 0.5), v3(x, 0.25, z), main)
			end
		end
		return list
	end,
	bird = function(main, accent)
		local list = {}
		blob(list, v3(1.2, 1.4, 1.2), v3(0, 0.9, 0), main)
		blob(list, v3(1.1, 1, 1), v3(0, 1.95, -0.1), main)
		blob(list, v3(0.3, 1.1, 1), v3(-0.72, 0.95, 0.1), main:Lerp(DARK, 0.2))
		blob(list, v3(0.3, 1.1, 1), v3(0.72, 0.95, 0.1), main:Lerp(DARK, 0.2))
		blob(list, v3(0.34, 0.34, 0.1), v3(-0.27, 2.05, -0.62), accent)
		blob(list, v3(0.34, 0.34, 0.1), v3(0.27, 2.05, -0.62), accent)
		blob(list, v3(0.16, 0.18, 0.12), v3(-0.27, 2.05, -0.65), DARK)
		blob(list, v3(0.16, 0.18, 0.12), v3(0.27, 2.05, -0.65), DARK)
		blob(list, v3(0.22, 0.22, 0.3), v3(0, 1.8, -0.7), Color3.fromRGB(240, 160, 60))
		blob(list, v3(0.8, 0.14, 0.8), v3(0, 0.4, 0.8), accent)
		return list
	end,
	horse = function(main, accent)
		local list = {}
		blob(list, v3(1.1, 1.1, 2.1), v3(0, 1.5, 0), main)
		blob(list, v3(0.7, 1.4, 0.7), v3(0, 2.3, -1), main)
		blob(list, v3(0.75, 0.75, 1.2), v3(0, 3, -1.3), main)
		blob(list, v3(0.25, 1.3, 0.8), v3(0, 2.7, -0.65), accent)
		blob(list, v3(0.3, 0.9, 0.3), v3(0, 1.6, 1.2), accent)
		blob(list, v3(0.12, 0.8, 0.12), v3(-0.25, 3.7, -1.1), accent)
		blob(list, v3(0.12, 0.8, 0.12), v3(0.25, 3.7, -1.1), accent)
		blob(list, v3(0.08, 0.2, 0.2), v3(-0.39, 3.1, -1.5), DARK)
		blob(list, v3(0.08, 0.2, 0.2), v3(0.39, 3.1, -1.5), DARK)
		for _, x in { -0.35, 0.35 } do
			for _, z in { -0.8, 0.8 } do
				blob(list, v3(0.32, 1, 0.32), v3(x, 0.5, z), main:Lerp(DARK, 0.12))
			end
		end
		return list
	end,
	hound = function(main, accent)
		local list = {}
		blob(list, v3(1.2, 1.1, 1.9), v3(0, 1.1, 0.1), main)
		blob(list, v3(1.1, 1.1, 1.1), v3(0, 1.8, -1), main)
		blob(list, v3(0.5, 0.4, 0.5), v3(0, 1.6, -1.7), main:Lerp(accent, 0.2))
		blob(list, v3(0.35, 0.6, 0.25), v3(-0.5, 2.5, -0.9), accent)
		blob(list, v3(0.35, 0.6, 0.25), v3(0.5, 2.5, -0.9), accent)
		blob(list, v3(0.3, 0.3, 0.9), v3(0, 1.5, 1.3), accent)
		blob(list, v3(0.18, 0.2, 0.08), v3(-0.28, 1.95, -1.57), DARK)
		blob(list, v3(0.18, 0.2, 0.08), v3(0.28, 1.95, -1.57), DARK)
		for _, x in { -0.4, 0.4 } do
			for _, z in { -0.6, 0.8 } do
				blob(list, v3(0.4, 0.7, 0.4), v3(x, 0.35, z), main:Lerp(DARK, 0.12))
			end
		end
		return list
	end,
}
shapes.winged = function(main, accent)
	local list = shapes.horse(main, accent)
	blob(list, v3(0.2, 1.1, 1.8), v3(-0.75, 2.2, 0.2), accent)
	blob(list, v3(0.2, 1.1, 1.8), v3(0.75, 2.2, 0.2), accent)
	return list
end

local function beastBlobs(kind: string): { PlantBuilder.Blob }
	local beast = Beasts.byId[kind]
	local list = shapes[beast.shape](beast.color, beast.accent)
	if kind == "cerberus" then
		-- two more heads
		for _, x in { -0.95, 0.95 } do
			blob(list, v3(0.8, 0.8, 0.8), v3(x, 1.7, -0.75), beast.color)
			blob(list, v3(0.5, 0.14, 0.08), v3(x, 1.8, -1.17), beast.accent, BLOCK, true)
		end
	elseif kind == "phoenix" then
		blob(list, v3(0.4, 0.7, 0.4), v3(0, 2.7, 0), beast.accent, BLOCK, true)
		blob(list, v3(0.5, 0.2, 1.2), v3(0, 0.6, 1.3), beast.accent, BLOCK, true)
	elseif kind == "ram" then
		blob(list, v3(0.4, 0.8, 0.8), v3(-0.8, 1.9, -0.9), beast.accent)
		blob(list, v3(0.4, 0.8, 0.8), v3(0.8, 1.9, -0.9), beast.accent)
	end
	return list
end
Creatures.beastBlobs = beastBlobs

local function acolyteBlobs(): { PlantBuilder.Blob }
	local list = {}
	local robe, trim = Color3.fromRGB(240, 234, 220), Color3.fromRGB(86, 120, 190)
	local skin, hair = Color3.fromRGB(214, 164, 128), Color3.fromRGB(86, 58, 42)
	blob(list, v3(1.5, 1.5, 0.9), v3(0, 2.1, 0), robe)
	blob(list, v3(1.7, 1.4, 1.2), v3(0, 0.7, 0), robe)
	blob(list, v3(1.55, 0.25, 0.95), v3(0, 1.4, 0), trim)
	blob(list, v3(0.5, 1.4, 0.6), v3(-1, 2.1, 0), skin)
	blob(list, v3(0.5, 1.4, 0.6), v3(1, 2.1, 0), skin)
	blob(list, v3(1.1, 1.1, 1.1), v3(0, 3.4, 0), skin)
	blob(list, v3(1.2, 0.5, 1.2), v3(0, 3.95, 0.04), hair)
	blob(list, v3(0.14, 0.22, 0.06), v3(-0.24, 3.45, -0.57), DARK)
	blob(list, v3(0.14, 0.22, 0.06), v3(0.24, 3.45, -0.57), DARK)
	blob(list, v3(1.3, 0.8, 0.9), v3(0, 1.6, -0.85), Color3.fromRGB(176, 132, 82))
	return list
end

local living: { [number]: { Creature } } = {}

local function wander(creature: Creature)
	local random = math.random
	-- Keep to the path and the edges so nobody stands on the crops.
	local lane = random(1, 3)
	local x = if lane == 1 then random(-16, 16) / 10 elseif lane == 2 then -20.5 else 20.5
	creature.goal = v3(x, 0, random(-24, 25))
end

local function add(plot: number, blobs: { PlantBuilder.Blob }, fly: number, scale: number, worker: boolean)
	local folder = Instance.new("Folder")
	local creature: Creature = {
		parts = PlantBuilder.make(blobs, folder),
		blobs = blobs,
		folder = folder,
		plot = plot,
		scale = scale,
		at = v3(math.random(-15, 15) / 10, 0, math.random(-20, 20)),
		goal = v3(0, 0, 0),
		face = 0,
		rest = math.random() * 3,
		speed = if worker then 7 else 4.5,
		fly = fly,
		worker = worker,
		clock = math.random() * 10,
	}
	wander(creature)
	PlantBuilder.pose(creature.parts, blobs, Layout.plot(plot) * cf(creature.at), scale)
	folder.Parent = holder
	table.insert(living[plot], creature)
end

local signatures: { [number]: string } = {}

local function refresh(plot: number)
	local garden = State.gardens[plot]
	local names = {}
	if garden then
		for _, beast in garden.beasts do
			if beast.out then
				table.insert(names, beast.k .. Rules.level(beast.xp) // 5)
			end
		end
		table.insert(names, `a{garden.acolytes}`)
	end
	local signature = table.concat(names, " ")
	if signatures[plot] == signature then
		return
	end
	signatures[plot] = signature
	for _, creature in living[plot] or {} do
		creature.folder:Destroy()
	end
	living[plot] = {}
	if not garden then
		return
	end
	for _, beast in garden.beasts do
		if beast.out then
			local shape = Beasts.byId[beast.k].shape
			local fly = if shape == "bug" then 3 elseif shape == "bird" then 1.6 else 0
			add(plot, beastBlobs(beast.k), fly, 0.9 + Rules.level(beast.xp) * 0.03, false)
		end
	end
	for _ = 1, garden.acolytes do
		add(plot, acolyteBlobs(), 0, 1, true)
	end
end

local function step(seconds: number)
	local camera = workspace.CurrentCamera
	for plot, creatures in living do
		if #creatures == 0 then
			continue
		end
		local base = Layout.plot(plot)
		if camera and (camera.CFrame.Position - base.Position).Magnitude > 150 then
			continue
		end
		for _, creature in creatures do
			creature.clock += seconds
			local gap = creature.goal - creature.at
			local far = gap.Magnitude
			local walking = false
			if creature.rest > 0 then
				creature.rest -= seconds
			elseif far < 0.4 then
				creature.rest = 1 + math.random() * 4
				wander(creature)
			else
				walking = true
				creature.at += gap.Unit * math.min(far, creature.speed * seconds)
				creature.face = math.atan2(-gap.X, -gap.Z)
			end
			local bob = if creature.fly > 0
				then creature.fly + math.sin(creature.clock * 3) * 0.35
				elseif walking then math.abs(math.sin(creature.clock * 9)) * 0.25
				else 0
			local foot = base * cf(creature.at + v3(0, 0.45 + bob, 0)) * CFrame.Angles(0, creature.face, 0)
			PlantBuilder.pose(creature.parts, creature.blobs, foot, creature.scale)
		end
	end
end

function Creatures.start()
	for plot = 1, Layout.PLOTS do
		living[plot] = {}
	end
	State.on("garden", refresh)
	State.on("picked", function(plot, cell, _, byAcolyte)
		if not byAcolyte then
			return
		end
		-- Send the nearest Acolyte over to where the fruit was.
		local offset = Layout.cellOffset(cell)
		local best: Creature? = nil
		for _, creature in living[plot] do
			if creature.worker and (not best or (creature.at - offset).Magnitude < (best.at - offset).Magnitude) then
				best = creature
			end
		end
		if best then
			best.goal = v3(offset.X, 0, offset.Z)
			best.rest = 0
		end
	end)
	RunService.Heartbeat:Connect(step)
end

return Creatures
