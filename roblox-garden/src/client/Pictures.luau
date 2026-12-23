--!strict
-- Little 3D pictures of crops and beasts for buttons and lists.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Beasts = require(Shared.Beasts)
local Creatures = require(script.Parent.Creatures)
local Kit = require(script.Parent.Kit)
local PlantBuilder = require(script.Parent.PlantBuilder)

local Pictures = {}

local function frameUp(view: any, parts: { BasePart }, blobs: { PlantBuilder.Blob }, from: Vector3)
	PlantBuilder.pose(parts, blobs, CFrame.new(), 1)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, blob in blobs do
		local half = Vector3.one * blob.size.Magnitude * 0.3
		low = low:Min(blob.at.Position - half)
		high = high:Max(blob.at.Position + half)
	end
	local middle = (low + high) / 2
	local reach = math.max(high.X - low.X, high.Y - low.Y, high.Z - low.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(middle + from.Unit * reach * 2.1, middle)
	camera.Parent = view
	view.CurrentCamera = camera
end

local function viewport(props: { [string]: any }): any
	local view = Kit.make("ViewportFrame", {
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(190, 186, 196),
		LightColor = Color3.fromRGB(255, 246, 226),
		LightDirection = Vector3.new(-1, -1.4, -1),
		Size = UDim2.fromScale(1, 1),
	})
	for key, value in props do
		view[key] = value
	end
	return view
end

-- What you pick from the plant, in the colours of its mutations.
function Pictures.crop(cropId: string, mutations: { string }?, props: { [string]: any }): any
	local view = viewport(props)
	local blobs = PlantBuilder.shape(cropId).fruit
	frameUp(view, PlantBuilder.make(blobs, view, mutations), blobs, Vector3.new(0.5, 0.45, 1))
	view:SetAttribute("Crop", cropId)
	return view
end

function Pictures.beast(kind: string, props: { [string]: any }): any
	local view = viewport(props)
	local blobs = Creatures.beastBlobs(kind)
	frameUp(view, PlantBuilder.make(blobs, view), blobs, Vector3.new(-0.7, 0.4, -1))
	view:SetAttribute("Beast", kind)
	return view
end

function Pictures.egg(kind: string, props: { [string]: any }): any
	local view = viewport(props)
	local color = Beasts.eggById[kind].color
	local blobs: { PlantBuilder.Blob } = {}
	for _, spot in { { 2, 0 }, { 1.75, 0.45 }, { 1.3, 0.85 } } do
		table.insert(blobs, {
			size = Vector3.one * spot[1],
			at = CFrame.new(0, spot[2], 0),
			color = color,
			shape = Enum.PartType.Ball,
			material = Enum.Material.SmoothPlastic,
			tint = false,
		})
	end
	frameUp(view, PlantBuilder.make(blobs, view), blobs, Vector3.new(0.3, 0.3, 1))
	return view
end

return Pictures
