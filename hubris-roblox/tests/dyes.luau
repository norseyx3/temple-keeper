--!nocheck
-- lune run tests/dyes.luau OUT.json: every champion as they are and in both dyes, in rows, for tests/look.gd
local process = require("@lune/process")
local Fake = require("./fake")
local client = Fake.side()
local Figure = client("src/client/Figure.luau")
local Shop = client("src/shared/Shop.luau")
local Heroes = client("src/shared/Heroes.luau")
local r = require("@lune/roblox")
Fake.run(coroutine.create(function()
	for i, h in Heroes.ORDER do
		for k, id in { false, `dye.{h}.1`, `dye.{h}.2` } do
			local f = Figure.new(h, id or nil, Fake.game.Workspace)
			local parts, frames = {}, {}
			local x, y = ((i - 1) % 8) * 13 + (k - 1) * 4, if i > 8 then 0 else 10
			f:pose(r.CFrame.new(x - 50, y, 0) * r.CFrame.Angles(0, math.pi, 0), 0.1, 0, 0, parts, frames)
			for n, p in parts do p.CFrame = frames[n] end
		end
	end
	Fake.game:GetService("Lighting").Ambient = r.Color3.new(0.45, 0.45, 0.5)
	local cam = Fake.game.Workspace.CurrentCamera
	cam.FieldOfView = 20
	cam.CFrame = r.CFrame.new(-0.5, 9, 165)
	require("./dump")(Fake).scene(process.args[1])
end))
for _ = 1, 600 do Fake.step(1 / 60) end
