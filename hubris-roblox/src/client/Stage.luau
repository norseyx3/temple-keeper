--!nocheck
-- The pedestal behind the menus, with one champion standing on it.
local Lighting = game:GetService("Lighting")
local Figure = require(script.Parent.Figure)
local World = require(script.Parent.World)
local Effects = require(script.Parent.Effects)
local Flourish = require(script.Parent.Flourish)
local Stage = {}
Stage.__index = Stage
local M, rgb = Enum.Material, Color3.fromRGB

function Stage.new()
	local root = Instance.new("Folder")
	root.Name = "Stage"
	local s = setmetatable({ root = root, turn = 0, want = nil, fx = setmetatable({ root = root, live = {}, shake = 0 }, Effects) }, Stage)
	local part, disc = World.part, World.disc
	part(root, Vector3.new(160, 2, 120), CFrame.new(0, -3, -20), M.Marble, rgb(58, 60, 92))
	disc(root, 7, 1, Vector3.new(0, -1.5, 0), M.Marble, rgb(196, 190, 210))
	disc(root, 5.6, 1, Vector3.new(0, -0.6, 0), M.Marble, rgb(232, 226, 236))
	disc(root, 5.75, 0.25, Vector3.new(0, -0.35, 0), M.Neon, rgb(255, 202, 92), 0.2)
	for i = -3, 3 do
		if i == 0 then continue end
		local at = Vector3.new(i * 11, 9, -26 + math.abs(i) * 3)
		disc(root, 1.9, 22, at, M.Marble, rgb(84, 82, 118))
		disc(root, 2.6, 1.2, at + Vector3.new(0, 11, 0), M.Marble, rgb(214, 164, 78))
		disc(root, 2.6, 1.2, at - Vector3.new(0, 10.6, 0), M.Marble, rgb(120, 118, 150))
	end
	part(root, Vector3.new(160, 60, 2), CFrame.new(0, 20, -44), M.SmoothPlastic, rgb(40, 40, 72))
	local function lamp(x, y, z, colour, power)
		local p = part(root, Vector3.one, CFrame.new(x, y, z), M.SmoothPlastic, colour, 1)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = colour, 40, power
		l.Parent = p
	end
	lamp(-10, 12, 12, rgb(255, 220, 170), 2.4)
	lamp(12, 8, 8, rgb(130, 160, 255), 1.6)
	lamp(0, 14, -12, rgb(255, 170, 90), 2)
	root.Parent = workspace
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ClockTime, Lighting.Brightness = rgb(96, 98, 130), rgb(96, 98, 130), 15, 1.6
	Lighting.FogEnd = 1000
	return s
end
function Stage:pose(name) -- what is around them
	if self.posing == name then return end
	self.posing = name
	if self.things then for _, p in self.things do p:Destroy() end end
	self.things, self.move = nil, nil
	if name and Flourish.poses[name] then self.things, self.move = Flourish.poses[name](self.root) end
end
function Stage:play(kind, name) -- an emote or a takedown, to look at
	if kind == "emote" and self.figure then self.figure:emote(name) elseif kind == "fall" then Flourish.falls[name](self.fx, Vector3.new(0, 0, 3)) end
end
function Stage:show(hero, dye)
	local id = hero .. (dye or "")
	if self.want == id then return end
	self.want = id
	task.spawn(function()
		local f = Figure.new(hero, dye, self.root)
		if self.want ~= id or self.gone then f:Destroy(); return end
		if self.figure then self.figure:Destroy() end
		self.figure = f
		f.glow.OutlineTransparency = 1
		f:play("f", 1.6)
	end)
end
function Stage:frame(dt, off)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 32
	local side = CFrame.new(0, 4.4, 27) * CFrame.Angles(-0.05, 0, 0) * CFrame.new(off or 0, 0, 0)
	cam.CFrame = side
	self.fx:lives(dt)
	if self.figure then
		self.turn += dt
		local parts, frames = {}, {}
		self.figure:pose(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi + 0.2 + math.sin(self.turn * 0.5) * 0.45, 0), dt, 0, 0, parts, frames)
		if self.move then
			local l = {}
			self.move(self.turn, l)
			for i, p in self.things do table.insert(parts, p); table.insert(frames, l[i]) end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end
function Stage:Destroy() self.gone = true; self.root:Destroy() end
return Stage
