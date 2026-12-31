--!nocheck
-- lune run tests/crowd.luau [SECONDS] [SEED]: eight people on one server who join, leave, press everything at the wrong time and send rubbish. No error may come of it.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Fake = require("./fake")
local secs, seed = tonumber(process.args[1]) or 400, tonumber(process.args[2]) or 1
math.randomseed(seed)
local server = Fake.side()
local Players, RunService, Remotes = Fake.game:GetService("Players"), Fake.game:GetService("RunService"), nil
Fake.lost = 0.2
Fake.run(coroutine.create(function() server("src/server/Main.server.luau", Fake.server:FindFirstChild("Main")) end))
local Net = Fake.game:GetService("ReplicatedStorage"):FindFirstChild("Net")
local Pack, Heroes, Shop, Match = server("src/shared/Net.luau"), server("src/shared/Heroes.luau"), server("src/shared/Shop.luau"), server("src/server/Match.luau")
local tally = {}
local function count(k) tally[k] = (tally[k] or 0) + 1 end
local begin = Match._begin
function Match._begin(m) count(if m.practice then "practice" else "matches of " .. m:count()); return begin(m) end
local finish = Match._finish
function Match._finish(m) count("finished"); return finish(m) end
local people, nextId = {}, 10
local function come()
	local p = roblox.Instance.new("Player")
	nextId += 1
	p.Name, p.DisplayName, p.UserId = "Guest" .. nextId, "Guest " .. nextId, nextId
	p:SetAttribute("_id", "player" .. nextId)
	p.Parent = Players
	table.insert(people, { p = p, seq = math.random(0, 65535), taps = {} })
	Fake.signal(Players, "PlayerAdded"):Fire(p)
	count("came")
end
local function go(i)
	local x = table.remove(people, i)
	Fake.signal(Players, "PlayerRemoving"):Fire(x.p)
	x.p.Parent = nil
	count("went")
end
local function any(l) return l[math.random(1, #l)] end
local JUNK = { 0 / 0, 1 / 0, -1, 0, 1.5, 1e300, "", "hades", "__index", true, false, {}, { 1, 2, 3 }, { a = 1 }, { { 9 } }, string.rep("x", 5000), buffer.create(3) }
local WHAT = { "play", "play", "play", "practice", "leave", "pick", "pick", "pick", "lock", "lock", "boon", "boon", "emote", "score", "runes", "buy", "robux", "patron", "season", "room", "room", "room", "room", "wear", "seen", "ready", "new", "", 7 }
local items = {}
for id in Shop.ITEMS do table.insert(items, id) end
local function press(x)
	local w = any(WHAT)
	if (w == "leave" or w == "practice") and math.random() < 0.85 then return end
	local a, b
	if w == "pick" or w == "practice" then a = any(Heroes.ORDER) elseif w == "boon" then a = math.random(1, 3) elseif w == "play" then a = math.random(1, 3)
	elseif w == "runes" then a, b = any(Heroes.ORDER), { math.random(1, 4), 1, 2, 1 } elseif w == "buy" or w == "robux" then a = any(items) elseif w == "wear" then a, b = any({ any(Heroes.ORDER), "title", "pose", "fall" }), any(items) end
	if w == "room" then a, b = any({ "side", "bots", "skill", "start", "start" }), math.random(1, 3) end
	if math.random() < 0.3 then a = any(JUNK) end
	if math.random() < 0.2 then b = any(JUNK) end
	Fake.signal(Net:FindFirstChild("Do"), "OnServerEvent"):Fire(x.p, w, a, b)
end
for _ = 1, 8 do come() end
local clock, worst, spent = os.clock, 0, 0
for f = 1, secs * 60 do
	Fake.step(1 / 60)
	for i = #people, 1, -1 do
		local x = people[i]
		if f % 2 == 0 and math.random() > 0.15 then
			x.seq = (x.seq + 1) % 65536
			local cmd = { move = vector.create(math.random() * 2 - 1, math.random() * 2 - 1), aim = vector.create(math.random() * 60 - 30, math.random() * 60 - 30), hold = {} }
			local b
			if math.random() < 0.02 then b = any(JUNK) -- rubbish, or bytes of the right length that mean nothing
			else
				for k = 1, 10 do if math.random() < 0.02 then x.taps[k] = ((x.taps[k] or 0) + 1) % 256 end end
				local ok, got = pcall(Pack.packInput, x.seq, cmd, x.taps)
				if not ok then error("this test packs inputs wrongly: " .. tostring(got)) end
				b = got
				if math.random() < 0.02 then for k = 0, buffer.len(b) - 1 do buffer.writeu8(b, k, math.random(0, 255)) end end
			end
			Fake.signal(Net:FindFirstChild("Input"), "OnServerEvent"):Fire(x.p, b)
		end
		if math.random() < 0.004 then press(x) end
		if math.random() < 0.0002 then go(i) end
	end
	if #people < 8 and math.random() < 0.01 then come() end
	local t = clock()
	Fake.signal(RunService, "Heartbeat"):Fire(1 / 60)
	t = clock() - t
	spent += t
	worst = math.max(worst, t)
end
while #people > 0 do go(1) end
for _ = 1, 120 do Fake.step(1 / 60); Fake.signal(RunService, "Heartbeat"):Fire(1 / 60) end
local l = {}
for k, n in tally do table.insert(l, `{k}: {n}`) end
table.sort(l)
print(table.concat(l, ", "))
print(string.format("%.2f ms a frame, %.1f ms at worst", spent / secs / 60 * 1000, worst * 1000))
local bad = 0
for e, n in Fake.errors do bad += n end
print(if bad == 0 then "no errors" else bad .. " errors")
