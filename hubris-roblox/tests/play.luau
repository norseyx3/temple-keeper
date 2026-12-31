--!nocheck
-- lune run tests/play.luau [hero] [seconds] [DUMP folder]: runs server and client together, clicks through the menus and plays a match with a simple hand.
local process = require("@lune/process")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Fake = require("./fake")
local hero, secs, dump = process.args[1] or "hades", tonumber(process.args[2]) or 40, process.args[3]
if process.args[4] == "plain" then Fake.allow = false end
if process.args[4] == "touch" then Fake.thumbs(true) end
Fake.lost = tonumber(process.env.LOST) or 0.05 -- LOST=0.2 LAG=0.15 for a bad connection
Fake.lag = tonumber(process.env.LAG)
local server, client = Fake.side(), Fake.side()
local RunService, UIS = Fake.game:GetService("RunService"), Fake.game:GetService("UserInputService")
local out = require("./dump")(Fake)
Fake.run(coroutine.create(function() server("src/server/Main.server.luau", Fake.server:FindFirstChild("Main")) end))
Fake.run(coroutine.create(function() client("src/client/Main.client.luau", Fake.client:FindFirstChild("Main")) end))
local cost = { server = 0, client = 0 }
local real = os.clock
local function tick(n)
	for _ = 1, n or 1 do
		Fake.step(1 / 60)
		local a = real()
		Fake.signal(RunService, "Heartbeat"):Fire(1 / 60)
		local b = real()
		Fake.signal(RunService, "RenderStepped"):Fire(1 / 60)
		cost.server += b - a; cost.client += real() - b
	end
end
local function gui() return Fake.me:FindFirstChild("PlayerGui") end
local function press(words, exact) -- a button whose words, or whose children's words, are these
	for _, o in gui():GetDescendants() do
		if o:IsA("GuiButton") then
			local all = o.Text
			for _, x in o:GetChildren() do if x:IsA("TextLabel") then all ..= "|" .. x.Text end end
			if (exact and o.Text == words) or (not exact and string.find(all, words, 1, true)) then Fake.signal(o, "Activated"):Fire(); return true end
		end
	end
	Fake.fail("no button: " .. words)
	return false
end
local function shot(name) if dump then out.gui(dump .. "/" .. name .. ".html", gui()); out.scene(dump .. "/" .. name .. ".json") end end
local Heroes = client("src/shared/Heroes.luau")
tick(60)
shot("1home")
for _, p in { "Champions", "Shop", "Season", "Your record", "How to play" } do
	press(p); tick(30); shot("2" .. string.gsub(p, " ", ""))
	if p == "Champions" then press(Heroes.DATA[hero].name); tick(20); press("›", true); tick(20); shot("2Champion") elseif p == "Shop" then press("The Unseen King"); tick(30); shot("2Skin"); press("Dyes"); tick(5); press("Winter Court"); tick(30); shot("2Dye"); press("Victory poses"); tick(5); press("Halo"); tick(60); shot("2Pose"); press("Takedowns"); tick(5); press("Asphodel"); tick(45); shot("2Fall") end
	press("‹ Back"); tick(5)
end
local Sync = client("src/client/Sync.luau")
local own, nudges, sum, worst, jumps = Sync._own, 0, 0, 0, 0
function Sync._own(self, s, was)
	local before = self.me.pos
	own(self, s, was)
	if s.state == "fight" and was == "fight" and self.me.alive then
		local d = math.sqrt((self.me.pos.x - before.x) ^ 2 + (self.me.pos.y - before.y) ^ 2)
		nudges += 1; sum += d; worst = math.max(worst, d); if d > 0.25 then jumps += 1 end
	end
end
local profile = server("src/server/Profile.luau", Fake.server:FindFirstChild("Profile"))
do -- dressed up, so that what is worn is seen too
	local p = profile.get(Fake.me)
	for id in server("src/shared/Shop.luau").ITEMS do p.owned[id] = true end
	p.worn[hero] = if p.owned["skin." .. hero] then "skin." .. hero else `dye.{hero}.s1`
	p.worn.title, p.worn.pose, p.worn.fall = "title.fates", "pose.torches", "fall.doves"
end
press("Practice"); tick(420)
Fake.keys.D = true
for _, k in { "Q", "E", "R", "F", "One", "Two", "Space" } do
	local i = { UserInputType = roblox.Enum.UserInputType.Keyboard, KeyCode = roblox.Enum.KeyCode[k], Position = roblox.Vector3.new() }
	Fake.signal(UIS, "InputBegan"):Fire(i, false); tick(3); Fake.signal(UIS, "InputEnded"):Fire(i, false); tick(50)
end
shot("8practice")
Fake.keys.D = false
press("Leave"); tick(60)
local room = process.env.ROOM -- a private server owned by player ROOM
press(if room then "Join the room" else "Play  3v3"); tick(60)
press(Heroes.DATA[hero].name); tick(60)
shot("3pick")
press("Ready", true); tick(200)
if room then press("Go to the other side"); tick(20); press("Bots fill"); tick(20); shot("3nobots"); press("No bots"); tick(20); press("Fierce"); tick(20); press("Start the match"); tick(60) end
local rng = math.random
local slots = { "MouseButton2", "Space", "Q", "E", "R", "One", "Two", "F" }
local function input(name, on)
	local mouse = string.find(name, "Mouse") ~= nil
	Fake.signal(UIS, if on then "InputBegan" else "InputEnded"):Fire({ UserInputType = roblox.Enum.UserInputType[if mouse then name else "Keyboard"], KeyCode = if mouse then roblox.Enum.KeyCode.Menu else roblox.Enum.KeyCode[name], Position = roblox.Vector3.new() }, false)
end
local boonShot, fightShots, over = false, 0, false
local V = client("src/shared/V.luau")
local frames = math.floor(secs * 60)
for i = 1, frames do
	if i % 45 == 0 then
		for _, k in { "W", "A", "S", "D" } do Fake.keys[k] = false end
		Fake.keys[({ "W", "D", "W", "D", "S", "A" })[rng(1, 6)]] = true
		Fake.keys[({ "W", "D", "W", "D", "S", "A" })[rng(1, 6)]] = true
	end
	if i % 20 == 0 then Fake.mouse = { x = rng(500, 1100), y = rng(200, 600) } end
	if i % 50 == 10 then input("MouseButton1", true) elseif i % 50 == 40 then input("MouseButton1", false) end
	if i % 60 == 5 then local k = slots[rng(1, #slots)]; input(k, true); tick(2); input(k, false) end
	if i % 400 == 0 then input("C", true); input("C", false); input("G", true); input("G", false) end
	tick()
	if not boonShot and i == 60 then boonShot = true; shot("4boon"); input("One", true); input("One", false) end
	if i == 500 then input("Tab", true); tick(20); shot("5score"); input("Tab", false) end
	if i % 300 == 0 and fightShots < (tonumber(process.args[5]) or 6) then fightShots += 1; shot("5fight" .. fightShots) end
	if not over then for _, o in gui():GetDescendants() do if o:IsA("TextButton") and o.Text == "Play again" then over = true; break end end if over then tick(60); shot("6result"); break end end
end
local s = Fake.stats
print(`over {over}; {s.snap} pictures of {s.snapBytes // math.max(1, s.snap)} bytes; {s.input} inputs; {s.mesh} meshes; server {math.round(cost.server / (frames + 400) * 1e5) / 100} ms and client {math.round(cost.client / (frames + 400) * 1e5) / 100} ms a frame (lune)`)
print(`your own champion was nudged {math.round(sum / math.max(1, nudges) * 1000) / 10} cm a picture on average, {jumps} of {nudges} times more than 25 cm, {math.round(worst * 100) / 100} m at worst`)
press(if over then "Front page" else "Leave"); tick(60)
shot("7home")
if dump then -- the result page, without playing a whole match
	local lines = {}
	for i = 1, 6 do lines[i] = { id = i, team = if i < 4 then 1 else 2, name = "Player " .. i, hero = if i == 1 then hero else Heroes.ORDER[i + 3], kills = i, falls = 2, helps = 3, dmg = 900 - i * 90, heal = 40, taken = 700, score = { 3, 1 }, won = i < 4 } end
	local Tell = Fake.game:GetService("ReplicatedStorage"):FindFirstChild("Net"):FindFirstChild("Tell")
	local Main = client("src/client/Menus.luau")
	local old = Main.result
	function Main.result(self, r, cast) cast[1] = { dye = "skin." .. hero, title = "title.fates", pose = "pose.torches" }; Main.result = old; return old(self, r, cast) end
	Fake.signal(Tell, "OnClientEvent"):Fire("end", { winner = 1, lines = lines, best = 1, laurels = 160, points = 200, you = 1 })
	tick(150); shot("9result")
end
local p = profile.get(Fake.me)
print("laurels", p.laurels, "wins", p.wins, "losses", p.losses, "last", p.last)
local n = 0
for e, k in Fake.errors do n += 1 end
print(n == 0 and "no errors" or n .. " different errors")
