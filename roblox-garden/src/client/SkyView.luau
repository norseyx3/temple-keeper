--!strict
-- Weather you can see: light, rain, petals and lightning. The numbers live in shared/Skies.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared.Layout)
local Sounds = require(script.Parent.Sounds)
local State = require(script.Parent.State)

local SkyView = {}

type Mood = {
	tint: Color3,
	density: number,
	bright: number,
	fall: { color: Color3, size: number, rate: number, speed: number, life: number, glow: number }?,
}

local rgb = Color3.fromRGB
local calm: Mood = { tint = rgb(255, 255, 255), density = 0.28, bright = 2.6 }
local moods: { [string]: Mood } = {
	rain = { tint = rgb(220, 232, 246), density = 0.4, bright = 1.8, fall = { color = rgb(170, 205, 240), size = 0.22, rate = 420, speed = 60, life = 0.8, glow = 0.2 } },
	frost = { tint = rgb(224, 240, 255), density = 0.46, bright = 2.2, fall = { color = rgb(255, 255, 255), size = 0.35, rate = 200, speed = 12, life = 3.5, glow = 0.4 } },
	zeus = { tint = rgb(196, 208, 246), density = 0.5, bright = 1.2, fall = { color = rgb(150, 180, 230), size = 0.24, rate = 460, speed = 70, life = 0.7, glow = 0.2 } },
	poseidon = { tint = rgb(196, 240, 240), density = 0.52, bright = 2, fall = { color = rgb(120, 220, 220), size = 0.4, rate = 130, speed = 8, life = 4, glow = 0.7 } },
	demeter = { tint = rgb(244, 255, 224), density = 0.3, bright = 3, fall = { color = rgb(236, 214, 110), size = 0.3, rate = 90, speed = 6, life = 5, glow = 0.6 } },
	apollo = { tint = rgb(255, 238, 200), density = 0.26, bright = 4, fall = { color = rgb(255, 210, 110), size = 0.28, rate = 70, speed = 4, life = 5, glow = 1 } },
	hades = { tint = rgb(210, 190, 236), density = 0.56, bright = 1, fall = { color = rgb(150, 110, 210), size = 0.45, rate = 90, speed = 5, life = 5, glow = 0.8 } },
	aphrodite = { tint = rgb(255, 226, 236), density = 0.34, bright = 2.6, fall = { color = rgb(255, 150, 184), size = 0.42, rate = 110, speed = 7, life = 5, glow = 0.3 } },
}

local cloud = Instance.new("Part")
cloud.Name = "Weather"
cloud.Anchored = true
cloud.CanCollide = false
cloud.CanQuery = false
cloud.CanTouch = false
cloud.Transparency = 1
cloud.Size = Vector3.new(110, 1, 110)
cloud.Parent = workspace

local fall = Instance.new("ParticleEmitter")
fall.Texture = "rbxasset://textures/particles/sparkles_main.dds"
fall.EmissionDirection = Enum.NormalId.Bottom
fall.Enabled = false
fall.Parent = cloud

local function apply()
	local mood = moods[State.sky.id or ""] or calm
	local tint = Lighting:FindFirstChild("Tint")
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local info = TweenInfo.new(3)
	if tint then
		TweenService:Create(tint, info, { TintColor = mood.tint }):Play()
	end
	if atmosphere then
		TweenService:Create(atmosphere, info, { Density = mood.density }):Play()
	end
	TweenService:Create(Lighting, info, { Brightness = if State.sky.night then mood.bright * 0.6 else mood.bright }):Play()
	local drops = mood.fall
	local wanted = not State.profile or State.profile.settings.effects ~= false
	fall.Enabled = drops ~= nil and wanted
	if drops then
		fall.Color = ColorSequence.new(drops.color)
		fall.Size = NumberSequence.new(drops.size)
		fall.Rate = drops.rate
		fall.Speed = NumberRange.new(drops.speed * 0.8, drops.speed * 1.2)
		fall.Lifetime = NumberRange.new(drops.life, drops.life * 1.2)
		fall.LightEmission = drops.glow
		fall.SpreadAngle = if drops.speed < 20 then Vector2.new(25, 25) else Vector2.new(3, 3)
	end
end

-- A jagged bolt from the clouds to one bed.
function SkyView.bolt(target: Vector3)
	local folder = Instance.new("Folder")
	folder.Name = "Bolt"
	local from = target + Vector3.new(math.random(-14, 14), 90, math.random(-14, 14))
	local steps = 8
	local last = from
	for i = 1, steps do
		local point = from:Lerp(target, i / steps)
		if i < steps then
			point += Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
		end
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Material = Enum.Material.Neon
		part.Color = rgb(196, 224, 255)
		part.Size = Vector3.new(0.5, 0.5, (point - last).Magnitude)
		part.CFrame = CFrame.lookAt(last:Lerp(point, 0.5), point)
		part.Parent = folder
		last = point
	end
	folder.Parent = workspace
	Sounds.play("thunder")
	task.delay(0.22, function()
		folder:Destroy()
	end)
end

function SkyView.start()
	State.on("sky", apply)
	State.on("changed:settings", apply)
	State.on("mutated", function(plot, cell, id)
		if id == "storm" then
			SkyView.bolt(Layout.cellPosition(plot, cell))
		end
	end)
	RunService.Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if camera then
			local spot = camera.CFrame.Position + camera.CFrame.LookVector * 30
			cloud.CFrame = CFrame.new(spot.X, camera.CFrame.Position.Y + 32, spot.Z)
		end
	end)
	apply()
end

return SkyView
