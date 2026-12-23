--!strict
-- Turns taps, clicks and keys into garden work.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Layout = require(Shared.Layout)
local Rules = require(Shared.Rules)
local Types = require(Shared.Types)
local GardenView = require(script.Parent.GardenView)
local Hud = require(script.Parent.Hud)
local Sounds = require(script.Parent.Sounds)
local State = require(script.Parent.State)

local Hands = {}

local REACH = 45 -- must match the server
local NEAR = 13 -- how far the Pick button reaches
local PACE = 0.09 -- seconds between two actions while holding

local busy: { [string]: number } = {} -- things asked for and not answered yet
local lastAct = 0
local keyDown, mouseDown = false, false

local function free(key: string, now: number): boolean
	return (busy[key] or 0) < now
end

local function root(): BasePart?
	local character = Players.LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function atHome(): boolean
	local me = root()
	return me ~= nil and State.plot > 0 and (me.Position - Layout.plot(State.plot).Position).Magnitude < REACH - 3
end

local function ripeFruit(cell: number, plant: Types.Plant, now: number): number?
	for index, fruit in plant.f do
		if fruit.r <= now and free(`{cell}/{index}`, now) then
			return index
		end
	end
	return nil
end

local function pick(cell: number, now: number): boolean
	local garden = State.mine()
	local plant = garden and garden.plants[tostring(cell)]
	local index = plant and ripeFruit(cell, plant, now)
	if not index then
		return false
	end
	if #State.profile.bag >= State.bagSize() then
		if free("full", now) then
			busy.full = now + 3
			Hud.toast("Your bag is full. Sell or offer something first.", "bad")
		end
		return false
	end
	busy[`{cell}/{index}`] = now + 0.8
	State.act("harvest", cell, index)
	return true
end

local function plantSeed(cell: number, cropId: string, now: number): boolean
	local garden = State.mine()
	if not garden or garden.plants[tostring(cell)] or not free(`{cell}`, now) or (State.profile.seeds[cropId] or 0) < 1 then
		return false
	end
	busy[`{cell}`] = now + 0.8
	Sounds.play("plant")
	State.act("plant", cell, cropId)
	return true
end

-- Work one bed. first is true for a fresh tap and false while dragging over beds.
function Hands.work(cell: number, first: boolean): boolean
	local garden = State.mine()
	if not garden then
		return false
	end
	local now = State.now()
	if cell > garden.rows * Rules.COLS then
		if first then
			Hud.toast("These beds are still wild. Open them under Upgrades.", "info")
		end
		return false
	end
	local held = Hud.held
	if held and held.kind == "dig" then
		if first and garden.plants[tostring(cell)] then
			State.act("dig", cell)
			return true
		end
		return false
	end
	if held and held.kind == "gear" then
		if first then
			State.act("use", held.id, cell)
			return true
		end
		return false
	end
	if pick(cell, now) then
		return true
	end
	if held and held.kind == "seed" then
		return plantSeed(cell, held.id, now)
	end
	if first and not garden.plants[tostring(cell)] then
		Hud.toast("Choose a seed from the bar first.", "info")
	end
	return false
end

-- The bed under a point on the screen. Walks down the line of sight, so tapping the top
-- of a tree picks the tree and not the bed behind it.
function Hands.cellAt(ray: Ray): number?
	local garden = State.mine()
	if not garden then
		return nil
	end
	local base = Layout.plot(State.plot)
	local from = base:PointToObjectSpace(ray.Origin)
	local way = base:VectorToObjectSpace(ray.Direction.Unit)
	if way.Y > -0.02 then
		return nil
	end
	local height = 8
	while height >= 0 do
		local along = (height + Layout.BED_TOP - from.Y) / way.Y
		if along > 0 then
			local point = from + way * along
			for cell = 1, Rules.MAX_ROWS * Rules.COLS do
				local gap = point - Layout.cellOffset(cell)
				if math.abs(gap.X) <= 2.5 and math.abs(gap.Z) <= 2.8 then
					local plant = garden.plants[tostring(cell)]
					if height < 0.25 or (plant and Crops.byId[plant.c].look.height * 1.05 >= height) then
						return cell
					end
				end
			end
		end
		height -= 0.5
	end
	return nil
end

-- What the Pick button and the E key would do right now.
local function nearby(): (string?, number?)
	local garden, me = State.mine(), root()
	if not garden or not me or not atHome() then
		return nil, nil
	end
	local now = State.now()
	local spot = Layout.plot(State.plot):PointToObjectSpace(me.Position)
	local held = Hud.held
	local bestPick, pickGap, bestPlant, plantGap = nil, NEAR, nil, NEAR
	for cell = 1, garden.rows * Rules.COLS do
		local offset = Layout.cellOffset(cell) - spot
		local gap = Vector3.new(offset.X, 0, offset.Z).Magnitude
		local plant = garden.plants[tostring(cell)]
		if plant then
			if gap < pickGap and ripeFruit(cell, plant, now) then
				bestPick, pickGap = cell, gap
			end
		elseif gap < plantGap and free(`{cell}`, now) then
			bestPlant, plantGap = cell, gap
		end
	end
	if bestPick then
		return "Pick", bestPick
	elseif held and held.kind == "seed" and bestPlant then
		return "Plant", bestPlant
	end
	return nil, nil
end

local marker = Instance.new("Part")
marker.Name = "Marker"
marker.Anchored = true
marker.CanCollide = false
marker.CanQuery = false
marker.CanTouch = false
marker.Size = Vector3.new(4.8, 0.15, 5.2)
marker.Color = Color3.fromRGB(255, 226, 130)
marker.Material = Enum.Material.Neon
marker.Transparency = 1
marker.Parent = workspace

local tag = Instance.new("BillboardGui")
tag.Size = UDim2.fromOffset(240, 60)
tag.AlwaysOnTop = true
tag.LightInfluence = 0
tag.Enabled = false
tag.Adornee = marker
tag.Parent = marker
local words = Instance.new("TextLabel")
words.Size = UDim2.fromScale(1, 1)
words.BackgroundTransparency = 1
words.Font = Enum.Font.BuilderSansBold
words.TextSize = 18
words.TextColor3 = Color3.new(1, 1, 1)
words.TextStrokeTransparency = 0.3
words.Text = ""
words.Parent = tag

local function look(cell: number?)
	local garden = State.mine()
	local plant = cell and garden and garden.plants[tostring(cell)]
	marker.Transparency = if cell then 0.55 else 1
	tag.Enabled = plant ~= nil
	if cell then
		marker.CFrame = Layout.plot(State.plot) * CFrame.new(Layout.cellOffset(cell) + Vector3.new(0, 0.1, 0))
	end
	if plant then
		tag.StudsOffset = Vector3.new(0, Crops.byId[plant.c].look.height + 2.4, 0)
		words.Text = GardenView.describe(plant, State.now())
	end
end

local function pointerRay(position: Vector2): Ray?
	local camera = workspace.CurrentCamera
	return camera and camera:ViewportPointToRay(position.X, position.Y)
end

local hovered: number? = nil
local lookUntil = 0

function Hands.start()
	Hud.onAction = function(down)
		keyDown = down
	end
	State.on("plant", function(plot, cell)
		if plot == State.plot then
			-- The answer is here, so this bed can be used again.
			busy[`{cell}`] = nil
			for index = 1, 8 do
				busy[`{cell}/{index}`] = nil
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input, taken)
		if taken then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			mouseDown = true
			if hovered and atHome() then
				Hands.work(hovered, true)
				lastAct = State.now()
			end
		elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX then
			keyDown = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			mouseDown = false
		elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX then
			keyDown = false
		end
	end)
	UserInputService.TouchTapInWorld:Connect(function(position, taken)
		if taken or not atHome() then
			return
		end
		local ray = pointerRay(position)
		local cell = ray and Hands.cellAt(ray)
		if cell then
			hovered = cell
			lookUntil = State.now() + 2.5
			Hands.work(cell, true)
		end
	end)

	RunService.Heartbeat:Connect(function()
		if not State.ready then
			return
		end
		local now = State.now()
		local home = atHome()
		if UserInputService.MouseEnabled and home then
			local ray = pointerRay(UserInputService:GetMouseLocation())
			hovered = ray and Hands.cellAt(ray)
		elseif now > lookUntil or not home then
			hovered = nil
		end
		look(hovered)

		local what, cell = nearby()
		Hud.setAction(what)
		if now - lastAct < PACE then
			return
		end
		if keyDown and cell then
			lastAct = now
			if what == "Pick" then
				pick(cell, now)
			elseif Hud.held then
				plantSeed(cell, Hud.held.id, now)
			end
		elseif mouseDown and hovered then
			if Hands.work(hovered, false) then
				lastAct = now
			end
		end
	end)
end

return Hands
