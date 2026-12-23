--!strict
-- Starts the server: loads players, listens to what they ask for and keeps time.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared.Layout)
local Net = require(Shared.Net)
local Skies = require(Shared.Skies)
local Gardens = require(script.Parent.Gardens)
local Heavens = require(script.Parent.Heavens)
local Market = require(script.Parent.Market)
local Menagerie = require(script.Parent.Menagerie)
local Patronage = require(script.Parent.Patronage)
local Pilgrims = require(script.Parent.Pilgrims)
local Profiles = require(script.Parent.Profiles)
local Sessions = require(script.Parent.Sessions)

type Session = Sessions.Session

local AUTOSAVE = 60
local settingNames = { music = true, sound = true, effects = true }

local function place(session: Session, spot: CFrame)
	local character = session.player.Character
	if character then
		character:PivotTo(spot)
	end
end

local actions: { [string]: (Session, ...any) -> () } = {
	plant = function(session, cell, crop)
		Gardens.plant(session, cell, crop)
	end,
	harvest = Gardens.harvest,
	dig = Gardens.dig,
	use = Gardens.useGear,
	buySeed = Market.buySeed,
	buyGear = Market.buyGear,
	sell = Market.sell,
	favourite = Market.favourite,
	upgrade = Market.upgrade,
	offer = Heavens.offer,
	buyEgg = Menagerie.buyEgg,
	hatch = Menagerie.hatch,
	toggleBeast = Menagerie.toggle,
	releaseBeast = Menagerie.release,
	give = Pilgrims.give,
	go = function(session, where)
		if where == "home" then
			place(session, Layout.spawn(session.plot))
		elseif where == "altar" then
			place(session, CFrame.lookAt(Vector3.new(0, 4, 15), Vector3.new(0, 4, 0)))
		else
			for index, stall in Layout.stalls do
				if stall.id == where then
					-- Stand on the side that faces the altar, looking at the stall.
					place(session, Layout.stall(index) * CFrame.new(0, 4, 9))
				end
			end
		end
	end,
	setting = function(session, name, on)
		if type(name) == "string" and settingNames[name] and type(on) == "boolean" then
			session.profile.settings[name] = on
			Sessions.touch(session, "settings")
		end
	end,
	skipTutorial = function(session)
		session.profile.step = #Sessions.steps + 1
		Sessions.touch(session, "step")
	end,
}

local function onCharacter(session: Session, character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if root then
		task.wait() -- let the engine finish placing the character first
		character:PivotTo(Layout.spawn(session.plot))
		Menagerie.applySpeed(session)
	end
end

local function sendWorld(player: Player)
	Net.tell:FireClient(player, "stock", Market.view())
	Net.tell:FireClient(player, "sky", Heavens.view())
	for _, other in Sessions.all() do
		Net.tell:FireClient(player, "garden", other.plot, Gardens.view(other))
	end
end

local joining: { [Player]: boolean } = {}

local function onJoin(player: Player)
	if joining[player] or Sessions.byPlayer[player] then
		return
	end
	joining[player] = true
	local profile, problem = Profiles.load(player.UserId)
	joining[player] = nil
	if not profile then
		player:Kick(problem)
		return
	end
	local plot = Sessions.freePlot()
	if player.Parent ~= Players or not plot then
		Profiles.save(player.UserId, profile, true)
		if player.Parent == Players then
			player:Kick("Every garden on this island is taken. Please try another server.")
		end
		return
	end

	local session: Session = {
		player = player,
		profile = profile,
		plot = plot,
		dirty = {},
		tokens = 40,
		acolyteClock = 0,
		loaded = false,
		passes = {},
	}
	Sessions.byPlayer[player] = session
	Sessions.byPlot[plot] = session

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Drachmae"
	coins.Value = math.floor(profile.coins)
	coins.Parent = stats
	stats.Parent = player
	player:SetAttribute("Plot", plot)

	Pilgrims.refresh(session, Sessions.now())
	session.dirty = {}
	session.loaded = true
	Net.tell:FireClient(player, "welcome", plot, profile)
	sendWorld(player)
	Gardens.sendAll(session)
	task.spawn(Patronage.check, session)

	player.CharacterAdded:Connect(function(character)
		onCharacter(session, character)
	end)
	if player.Character then
		task.spawn(onCharacter, session, player.Character)
	end
end

local function onLeave(player: Player)
	local session = Sessions.byPlayer[player]
	if not session then
		return
	end
	Sessions.byPlayer[player] = nil
	Sessions.byPlot[session.plot] = nil
	Net.tell:FireAllClients("garden", session.plot, nil)
	Profiles.save(player.UserId, session.profile, true)
end

Net.act.OnServerEvent:Connect(function(player: Player, name: any, ...: any)
	local session = Sessions.byPlayer[player]
	if not session or not session.loaded or type(name) ~= "string" then
		return
	end
	if session.tokens < 1 then
		return
	end
	session.tokens -= 1
	local action = actions[name]
	if action then
		action(session, ...)
	end
end)

Patronage.start()
Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end

game:BindToClose(function()
	local left = 0
	for player, session in Sessions.byPlayer do
		left += 1
		task.spawn(function()
			Profiles.save(player.UserId, session.profile, true)
			left -= 1
		end)
	end
	while left > 0 do
		task.wait(0.1)
	end
end)

Market.restock(Sessions.now())

-- Send changes ten times a second.
task.spawn(function()
	while true do
		task.wait(0.1)
		for _, session in Sessions.byPlayer do
			session.tokens = math.min(40, session.tokens + 2.5)
		end
		Sessions.flush()
	end
end)

-- The slow clock.
task.spawn(function()
	local ticks = 0
	while true do
		task.wait(1)
		ticks += 1
		local now = Sessions.now()
		Heavens.step(now)
		if Market.restock(now) then
			Sessions.toastAll("Demeter and Hephaestus have new stock.", "info")
		end
		for _, session in Sessions.all() do
			Gardens.acolytes(session, 1)
			Pilgrims.refresh(session, now)
			if ticks % 30 == 0 then
				Menagerie.age(session, 30)
			end
		end
		if ticks % 5 == 0 then
			Gardens.grow(5, Heavens.growth())
		end
		if ticks % Skies.PULSE == 0 then
			Heavens.pulse()
		end
		if ticks % 600 == 0 then
			Heavens.forget()
		end
		if ticks % AUTOSAVE == 0 then
			for _, session in Sessions.all() do
				task.spawn(Profiles.save, session.player.UserId, session.profile, false)
				Sessions.count(session, "minutes", AUTOSAVE / 60)
			end
		end
	end
end)
