--!nocheck
-- Puts it all together on a player's own machine: listens to the server, runs the menus and the fight, moves the camera.
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local remotes = game.ReplicatedStorage:WaitForChild("Net")
local Tell, Do, Snap, Input = remotes:WaitForChild("Tell"), remotes:WaitForChild("Do"), remotes:WaitForChild("Snap"), remotes:WaitForChild("Input")
local V = require(Shared.V)
local Heroes = require(Shared.Heroes)
local Sim = require(Shared.Sim)
local Data = require(Shared.Data)
local Shop = require(Shared.Shop)
local Client = script.Parent
local Sync = require(Client.Sync)
local Figure = require(Client.Figure)
local World = require(Client.World)
local Effects = require(Client.Effects)
local Controls = require(Client.Controls)
local Hud = require(Client.Hud)
local Menus = require(Client.Menus)
local Stage = require(Client.Stage)
local Ui = require(Client.Ui)
local S = Figure.S
for _, k in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu } do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, k, false) end

local stage, fight, menus
local function theStage() if not stage then stage = Stage.new() end return stage end
local function noStage() if stage then stage:Destroy(); stage = nil end end
local function act(what, ...) Do:FireServer(what, ...) end
menus = Menus.new(act, theStage)
menus:loading("Hubris")

local function endFight()
	if not fight then return end
	local f = fight
	fight = nil
	f.gone = true
	f.controls:Destroy(); f.hud:Destroy(); f.effects:Destroy()
	for _, x in f.figures do x:Destroy() end
	f.world:Destroy()
end
local zoom = 22.5
local early = {} -- pictures and news that came while things were still being built

local function start(s)
	endFight()
	noStage()
	menus:visible(true)
	local under = menus:loading(Data.ARENAS[s.arena].name)
	early = { snaps = {}, news = {}, offer = nil }
	local f = { figures = {}, start = s, debt = 0 }
	f.sync = Sync.new(s)
	local me = f.sync.me
	local n = 0
	for i, c in s.cast do
		n += 1
		under.Text = `{n} of {#s.cast}: {Heroes.DATA[c.hero].name}`
		Figure.prepare(c.hero, c.dye)
	end
	if early == nil or early.stop then return end
	f.world = World.new(f.sync.sim.map, me.team)
	f.effects = Effects.new(f.sync, f.figures, me)
	f.controls = Controls.new(f.sync)
	f.hud = Hud.new(f.sync, f.controls, act)
	for i, b in f.sync.sim.bodies do
		local x = Figure.new(b.hero, b.dye, workspace)
		x.glow.OutlineColor = f.effects:side(b.team, b.id)
		x.mark = World.disc(x.model, b.r * S * 1.25, 0.08, Vector3.new(0, -500, 0), Enum.Material.Neon, f.effects:side(b.team, b.id), 0.6)
		f.figures[b.id] = x
		f.hud:overhead(b, x)
	end
	f.focus = me.pos
	for _, b in early.snaps do f.sync:snap(b) end
	for _, l in early.news do f.sync:hear(l) end
	if early.offer then f.hud:choices(early.offer) end
	early = nil
	menus:visible(false)
	fight = f
end

local tells = {}
function tells.you(p) if p then menus:known(p) end end
function tells.home()
	if early then early.stop = true end
	endFight()
	menus:visible(true)
	menus:home()
end
function tells.pick(s) endFight(); menus:visible(true); menus:pick(s) end
function tells.start(s) task.spawn(start, s) end
function tells.offer(l) if fight then fight.hud:choices(l) elseif early then early.offer = l end end
function tells.news(l) if fight then fight.sync:hear(l) elseif early and early.news then table.insert(early.news, l) end end
function tells.score(l)
	if not fight or not fight.board then return end
	Ui.clear(fight.hud.board)
	Menus.lines(fight.hud.board, l, fight.sync.me.id, 12)
	fight.hud.board.Visible = true
end
tells["end"] = function(r)
	task.wait(0.8)
	local cast = if fight then fight.start.cast else {}
	if early then early.stop = true end
	endFight()
	menus:visible(true)
	for i in r.lines do cast[i] = cast[i] or {} end
	menus:result(r, cast)
end
Tell.OnClientEvent:Connect(function(what, ...) if tells[what] then tells[what](...) end end)
Snap.OnClientEvent:Connect(function(b)
	if fight then fight.sync:snap(b) elseif early and early.snaps then
		table.insert(early.snaps, b)
		if #early.snaps > 10 then table.remove(early.snaps, 1) end
	end
end)

UserInputService.InputBegan:Connect(function(i, taken)
	if taken or not fight then return end
	local n = ({ [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.ButtonX] = 1, [Enum.KeyCode.ButtonA] = 2, [Enum.KeyCode.ButtonB] = 3 })[i.KeyCode]
	if n then fight.hud:key(n) end
	if i.KeyCode == Enum.KeyCode.Tab then fight.board = true; act("score")
	elseif i.KeyCode == Enum.KeyCode.B then -- the next emote you own
		local own = {}
		for _, e in Shop.EMOTES do if menus.me and menus.me.owned["emote." .. e[1]] then table.insert(own, e[1]) end end
		if #own > 0 then fight.emote = (fight.emote or 0) % #own + 1; act("emote", own[fight.emote]) end
	end
end)
UserInputService.InputEnded:Connect(function(i) if fight and i.KeyCode == Enum.KeyCode.Tab then fight.hud.board.Visible = false; fight.board = false end end)

local function fighting(f, dt)
	local sync, sim, me = f.sync, f.sync.sim, f.sync.me
	-- your own champion, in even steps
	f.debt = math.min(f.debt + dt, 0.1)
	f.controls.on = not f.hud.offer.Visible
	while f.debt >= Sim.DT do
		f.debt -= Sim.DT
		local packet = sync:tick(f.controls:read())
		if packet then Input:FireServer(packet) end
	end
	for _, x in sync.began do
		local fig = f.figures[me.id]
		if x[1] == "cast" then fig:play(if x[2] == "m1" then "blow" .. me.combo else x[2], nil, math.max(x[4], 0.09)) end
	end
	table.clear(sync.began)
	sync:frame(f.debt / Sim.DT)
	for _, e in sync:due() do
		if e[1] == "boon" then if sim.bodies[e[2]] and not sim.practice then Sync.learn(sim.bodies[e[2]], e[3]) end end
		if e[1] == "round" then for _, x in f.figures do x.dead = nil; x.clip = nil end end
		f.effects:event(e, f.figures)
		f.hud:event(e)
		if e[1] == "fall" or e[1] == "won" then f.world.cheer = 1 end
	end
	-- bodies
	local parts, frames, men = {}, {}, {}
	for _, b in sim.bodies do
		local x = f.figures[b.id]
		local on = b.at ~= nil and b.see and (b.alive or x.dead ~= nil and x.dead < 2.4)
		if b.alive and x.dead then x.dead = nil elseif not b.alive and not x.dead and b.see then x.dead = 0 end
		if x.dead then on = b.at ~= nil and x.dead < 2.4; x.late = (x.late or 0) + dt; if x.late > 2.4 then on = false end else x.late = 0 end
		x:hide(not on)
		table.insert(parts, x.mark)
		if not on then table.insert(frames, CFrame.new(0, -500, 0)); continue end
		table.insert(frames, CFrame.new(World.at(b.at, 0.03)) * CFrame.Angles(0, 0, math.pi / 2))
		x:fade(if b.st.hide then 0.65 elseif b.st.ghost then 0.45 else 0)
		local dir = V.of(b.angle or 0)
		x:pose(World.facing(b.at, dir), dt, if b.move and b.move.kind == "dash" then 0 else V.len(b.vel), b.up or 0, parts, frames)
		if b.alive and (b == me or b.team ~= me.team) then table.insert(men, World.at(b.at)) end
	end
	f.effects:frame(dt, parts, frames)
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	-- the camera: over you, a little ahead of where you point; over a friend once you have fallen
	local eyes = if me.alive then me else sim:watched(me)
	local to = if eyes and eyes.at then eyes.at else sim.map.orb
	if me.alive and f.controls.how == "keys" then to += V.limit(f.controls.aim - to, 9) * 0.25 end
	f.focus = V.lerp(f.focus, to, 1 - math.exp(-dt * 7))
	if f.controls.zoom ~= 0 then zoom = math.clamp(zoom * (if f.controls.zoom > 0 then 0.92 else 1.087), 14, 32); f.controls.zoom = 0 end
	f.dist = (f.dist or zoom * 1.4) + (zoom - (f.dist or zoom * 1.4)) * (1 - math.exp(-dt * 5))
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.FieldOfView = Enum.CameraType.Scriptable, 38
	local shake = f.effects.shake ^ 2 * 2
	local tilt = math.rad(56)
	local at = World.at(f.focus) + Vector3.new(0, math.sin(tilt), math.cos(tilt)) * (f.dist * S) + Vector3.new(math.noise(os.clock() * 20, 0) * shake, math.noise(0, os.clock() * 20) * shake, 0)
	cam.CFrame = CFrame.new(at) * CFrame.Angles(-tilt, 0, 0) * CFrame.new(0, -f.dist * S * 0.035, 0)
	local live = sim.state == "fight" or sim.state == "over" or sim.state == "ready"
	f.world:look(if live and eyes and eyes.at and not me.st.watch then eyes else nil, Sim.CONE, Sim.NEAR, if me.st.blind then Sim.BLIND else nil)
	f.world:frame(sim, dt, cam.CFrame.Position, men)
	f.world.colour.Saturation = if me.alive then 0.12 else -0.6
	f.hud:frame(dt)
end
RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.1)
	if fight then fighting(fight, dt)
	elseif stage then stage:frame(dt, menus.off); menus:frame() end
end)
act("ready")
