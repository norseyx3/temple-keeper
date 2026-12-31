--!nocheck
-- lune run tests/dyes.luau OUT.json [skins]: every champion in both dyes and the season's, in rows, for tests/look.gd
local process = require("@lune/process")
local Fake = require("./fake")
local client = Fake.side()
local Figure = client("src/client/Figure.luau")
local Shop = client("src/shared/Shop.luau")
local Heroes = client("src/shared/Heroes.luau")
local r = require("@lune/roblox")
Fake.run(coroutine.create(function()
	if process.args[2] == "skins" then
		local i = 0
		for _, h in Heroes.ORDER do
			if not Shop.SKINS[h] then continue end
			for k, id in { false, "skin." .. h, "skin." .. h } do
				local f = Figure.new(h, id or nil, Fake.game.Workspace)
				local parts, frames = {}, {}
				f:pose(r.CFrame.new((i % 4) * 25 + (k - 1) * 8 - 45, 9.5 - 12 * (i // 4), 0) * r.CFrame.Angles(0, if k == 3 then 0.5 else math.pi + 0.3, 0), 0.1, 0, 0, parts, frames)
				for n, p in parts do p.CFrame = frames[n] end
			end
			i += 1
		end
	else for i, h in Heroes.ORDER do
		for k, id in { `dye.{h}.1`, `dye.{h}.2`, `dye.{h}.s1` } do
			local f = Figure.new(h, id or nil, Fake.game.Workspace)
			local parts, frames = {}, {}
			local x, y = ((i - 1) % 8) * 13 + (k - 1) * 4, if i > 8 then 0 else 10
			f:pose(r.CFrame.new(x - 50, y, 0) * r.CFrame.Angles(0, math.pi, 0), 0.1, 0, 0, parts, frames)
			for n, p in parts do p.CFrame = frames[n] end
		end
	end end
	Fake.game:GetService("Lighting").Ambient = r.Color3.new(0.45, 0.45, 0.5)
	local cam = Fake.game.Workspace.CurrentCamera
	local near = tonumber(process.args[3]) -- an eighth of the skins (0 to 7), from close by
	cam.FieldOfView = if near then 9.5 elseif process.args[2] then 10.6 else 20
	cam.CFrame = r.CFrame.new(if near then -24 + (near % 2) * 50 else -0.5, if near then 11 - 12.2 * (near // 2) else -4, if near then 165 else 300)
	require("./dump")(Fake).scene(process.args[1])
end))
for _ = 1, 600 do Fake.step(1 / 60) end
