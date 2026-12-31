--!nocheck
-- A pretend Roblox, good enough to run the whole game without Studio: real instance classes and property names (from lune's reflection data),
-- pretend services, remotes, mouse and clock. It finds crashes and wrong names; it can't tell how anything feels.
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Fake = { now = 100, errors = {}, stats = { snap = 0, snapBytes = 0, input = 0, mesh = 0 } }
local Instance = roblox.Instance

local Signal = {}
Signal.__index = Signal
function Signal.new() return setmetatable({ l = {} }, Signal) end
function Signal:Connect(fn) local c = { fn = fn }; self.l[c] = true; c.Disconnect = function() self.l[c] = nil end; return c end
function Signal:Wait() local t = coroutine.running(); local c; c = self:Connect(function(...) c.Disconnect(); Fake.run(t, ...) end); return coroutine.yield() end
function Signal:Fire(...) for c in table.clone(self.l) do Fake.run(coroutine.create(c.fn), ...) end end
Fake.Signal = Signal

-- ---------------------------------------------------------------- time
local queue = {}
function Fake.fail(why, t) local s = tostring(why) .. "\n" .. (if t then debug.traceback(t) else ""); Fake.errors[s] = (Fake.errors[s] or 0) + 1; if Fake.errors[s] == 1 then print("ERROR " .. s) end end
function Fake.run(t, ...)
	local ok, why = coroutine.resume(t, ...)
	if not ok then Fake.fail(why, t) end
end
local task = {}
function task.spawn(f, ...) local t = if type(f) == "thread" then f else coroutine.create(f); Fake.run(t, ...); return t end
task.defer = task.spawn
function task.delay(s, f, ...) local a = table.pack(...); table.insert(queue, { Fake.now + (s or 0), coroutine.create(function() f(table.unpack(a, 1, a.n)) end) }) end
function task.wait(s) table.insert(queue, { Fake.now + (s or 0), coroutine.running() }); coroutine.yield(); return s end
function Fake.step(dt)
	Fake.now += dt
	local l = queue
	queue = {}
	for _, x in l do if x[1] <= Fake.now then Fake.run(x[2], dt) else table.insert(queue, x) end end
end

-- ---------------------------------------------------------------- instances
local game = Instance.new("DataModel")
Fake.game = game
local store = setmetatable({}, { __mode = "k" })
local signals = {}
local function idOf(o) -- userdata wrappers come and go, so signals hang on an attribute
	local id = o:GetAttribute("_id")
	if not id then Fake.count = (Fake.count or 0) + 1; id = Fake.count; o:SetAttribute("_id", id) end
	return id
end
local function signal(o, n) local k = idOf(o) .. n; signals[k] = signals[k] or Signal.new(); return signals[k] end
Fake.signal = signal
local function prop(class, name, get, set) roblox.implementProperty(class, name, get, set) end
local function method(class, name, fn) roblox.implementMethod(class, name, fn) end
for class, l in { RunService = { "Heartbeat", "RenderStepped" }, UserInputService = { "InputBegan", "InputEnded", "InputChanged", "WindowFocusReleased", "TouchStarted", "TouchMoved", "TouchEnded" }, Players = { "PlayerAdded", "PlayerRemoving" },
	RemoteEvent = { "OnServerEvent", "OnClientEvent" }, UnreliableRemoteEvent = { "OnServerEvent", "OnClientEvent" }, GuiButton = { "Activated" }, GuiObject = { "InputBegan" }, MarketplaceService = { "PromptGamePassPurchaseFinished" } } do
	for _, n in l do prop(class, n, function(o) return signal(o, n) end) end
end
method("Instance", "GetPropertyChangedSignal", function(o, n) return signal(o, "changed" .. n) end)
method("Instance", "WaitForChild", function(o, n) for _ = 1, 600 do local x = o:FindFirstChild(n); if x then return x end task.wait(0.05) end error("no child " .. n) end)

local Players = game:GetService("Players")
local function person(id, name) local p = Instance.new("Player"); p.Name = name; p:SetAttribute("_id", "player" .. id); p.UserId = id; p.DisplayName = name; Instance.new("PlayerGui").Parent = p; return p end
Fake.me = person(1, "Cinthia")
Fake.me.Parent = Players
Players.LocalPlayer = Fake.me
method("Players", "GetPlayers", function() return Players:GetChildren() end)
method("Players", "GetPlayerByUserId", function(_, id) for _, p in Players:GetChildren() do if p.UserId == id then return p end end return nil end)

local function copy(x) -- what a remote does to a table: holes and odd keys don't survive, neither do metatables or functions
	if type(x) ~= "table" then if type(x) == "function" then return nil end return x end
	local n, any, text = 0, false, false
	for k in x do any = true; if type(k) == "string" then text = true elseif type(k) == "number" then n += 1 else Fake.fail("a remote can't carry a key of type " .. typeof(k)) end end
	if text and n > 0 then Fake.fail("a remote table mixes names and numbers") end
	if any and not text and #x ~= n then Fake.fail("a list with a hole goes through a remote") end
	local out = {}
	for k, v in x do out[k] = copy(v) end
	return out
end
local function send(...) local a = table.pack(...); for i = 1, a.n do a[i] = copy(a[i]) end return a end
local function lag(fn) task.delay(Fake.lag or 0.04, fn) end
Fake.lost = 0
for _, class in { "RemoteEvent", "UnreliableRemoteEvent" } do
	local loose = class == "UnreliableRemoteEvent"
	method(class, "FireServer", function(o, ...)
		local a = send(...)
		if loose then Fake.stats.input += 1; if math.random() < Fake.lost then return end end
		lag(function() signal(o, "OnServerEvent"):Fire(Fake.me, table.unpack(a, 1, a.n)) end)
	end)
	method(class, "FireClient", function(o, who, ...)
		local a = send(...)
		if loose then Fake.stats.snap += 1; Fake.stats.snapBytes += buffer.len(a[1]); if math.random() < Fake.lost then return end end
		if who.Name == Fake.me.Name then lag(function() signal(o, "OnClientEvent"):Fire(table.unpack(a, 1, a.n)) end) end
	end)
end

-- the machine it runs on
Fake.keys, Fake.mouse, Fake.touch = {}, { x = 960, y = 400 }, false
function Fake.thumbs(on) local u = game:GetService("UserInputService"); Fake.touch = on; u.TouchEnabled = on; u.MouseEnabled = not on end
Fake.thumbs(false)
method("UserInputService", "IsKeyDown", function(_, k) return Fake.keys[k.Name] == true end)
method("UserInputService", "GetMouseLocation", function() return roblox.Vector2.new(Fake.mouse.x, Fake.mouse.y) end)
method("StarterGui", "SetCoreGuiEnabled", function() end)
method("Sound", "Play", function(o) Fake.sounds = Fake.sounds or {}; Fake.sounds[o.SoundId] = (Fake.sounds[o.SoundId] or 0) + 1 end)
Fake.view = roblox.Vector2.new(1600, 900)
local camera = Instance.new("Camera")
camera.Parent = game.Workspace
prop("Workspace", "CurrentCamera", function() return camera end)
prop("Workspace", "Terrain", function(o) local t = o:FindFirstChild("Terrain"); if not t then t = Instance.new("Terrain"); t.Name = "Terrain"; t.Parent = o end return t end)
camera.ViewportSize = Fake.view
method("Camera", "ViewportPointToRay", function(o, x, y)
	local h = math.tan(math.rad(o.FieldOfView) / 2)
	local d = roblox.Vector3.new((x / Fake.view.X * 2 - 1) * h * Fake.view.X / Fake.view.Y, (1 - y / Fake.view.Y * 2) * h, -1)
	return { Origin = o.CFrame.Position, Direction = o.CFrame:VectorToWorldSpace(d).Unit }
end)
prop("BasePart", "Position", function(o) return o.CFrame.Position end)
method("Workspace", "BulkMoveTo", function(_, parts, frames)
	if #parts ~= #frames then Fake.fail("BulkMoveTo: " .. #parts .. " parts, " .. #frames .. " places") end
	for i, p in parts do p.CFrame = frames[i] end
end)

-- meshes
Fake.meshes, Fake.allow = {}, true
local EM = {}
EM.__index = EM
function EM:AddVertex(p) table.insert(self.v, p); return #self.v end
function EM:AddNormal(p) table.insert(self.n, p); return #self.n end
function EM:AddColor(p) table.insert(self.c, p); return #self.c end
function EM:AddTriangle(a, b, c) table.insert(self.f, { a, b, c }); return #self.f end
function EM:SetFaceNormals(f, l) self.fn[f] = l end
function EM:SetFaceColors(f, l) self.fc[f] = l end
function EM:SetPosition(i, p) self.v[i] = p end
function EM:Destroy() self.dead = true end
method("AssetService", "CreateEditableMesh", function()
	if not Fake.allow then error("Mesh / Image APIs are not enabled") end
	return setmetatable({ v = {}, n = {}, c = {}, f = {}, fn = {}, fc = {} }, EM)
end)
Fake.images = {}
local EI = {}
EI.__index = EI
function EI:WritePixelsBuffer(at, size, b) assert(buffer.len(b) == size.X * size.Y * 4, "wrong length"); self.w, self.h, self.b = size.X, size.Y, b end
method("AssetService", "CreateEditableImage", function(_, o)
	if not Fake.allow then error("Mesh / Image APIs are not enabled") end
	local x = setmetatable({ size = o.Size, id = #Fake.images + 1 }, EI)
	table.insert(Fake.images, x)
	return x
end)
method("AssetService", "CreateMeshPartAsync", function(_, em)
	Fake.stats.mesh += 1
	local lo, hi = Vector3 and nil, nil
	local x0, y0, z0, x1, y1, z1 = 1e9, 1e9, 1e9, -1e9, -1e9, -1e9
	for _, p in em.v do x0, y0, z0, x1, y1, z1 = math.min(x0, p.X), math.min(y0, p.Y), math.min(z0, p.Z), math.max(x1, p.X), math.max(y1, p.Y), math.max(z1, p.Z) end
	local p = Instance.new("MeshPart")
	p.Size = roblox.Vector3.new(x1 - x0, math.max(0.05, y1 - y0), z1 - z0)
	table.insert(Fake.meshes, em)
	p:SetAttribute("_mesh", #Fake.meshes)
	return p
end)

-- saving
Fake.saved = {}
local DS = {}
DS.__index = DS
function DS:UpdateAsync(k, fn)
	if Fake.noStore then error("Studio access to APIs is not allowed") end
	local new = fn(copy(Fake.saved[k]))
	if new ~= nil then Fake.saved[k] = copy(new) end
	return new
end
method("DataStoreService", "GetDataStore", function() return setmetatable({}, DS) end)
method("HttpService", "GenerateGUID", function() return "guid" end)
Fake.bought = {}
method("MarketplaceService", "PromptProductPurchase", function(_, p, id) table.insert(Fake.bought, id) end)
method("MarketplaceService", "PromptGamePassPurchase", function() end)
method("MarketplaceService", "UserOwnsGamePassAsync", function() return false end)
prop("MarketplaceService", "ProcessReceipt", function() return Fake.receipt end, function(_, f) Fake.receipt = f end)

local Random = {}
function Random.new(seed)
	local r = {}
	function r:NextInteger(a, b) return math.random(a, b) end
	function r:NextNumber(a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end
	function r:Shuffle(l) for i = #l, 2, -1 do local j = math.random(1, i); l[i], l[j] = l[j], l[i] end end
	return r
end

local world = setmetatable({ JobId = "", PrivateServerId = if process.env.ROOM then "x" else "", PrivateServerOwnerId = tonumber(process.env.ROOM) or 0, GetService = function(_, n) return game:GetService(n) end, BindToClose = function(_, f) Fake.close = f end }, { __index = function(_, k) return game:GetService(k) end })

-- ---------------------------------------------------------------- scripts
local sources = {}
local function place(folder, parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	for _, n in fs.readDir(folder) do
		if fs.isDir(folder .. "/" .. n) then place(folder .. "/" .. n, f, n)
		else
			local bare = string.match(n, "^([^.]+)")
			local m = Instance.new(if string.find(n, "%.client") then "LocalScript" elseif string.find(n, "%.server") then "Script" else "ModuleScript")
			m.Name = bare
			m.Parent = f
			m:SetAttribute("_path", folder .. "/" .. n)
			sources[folder .. "/" .. n] = fs.readFile(folder .. "/" .. n) -- now: reading later would hand control to lune
		end
	end
	return f
end
Fake.shared = place("src/shared", game:GetService("ReplicatedStorage"), "Shared")
Fake.server = place("src/server", game:GetService("ServerScriptService"), "Server")
Fake.client = place("src/client", game:GetService("ReplicatedStorage"), "Client") -- where it stands doesn't matter here
local Enum = setmetatable({}, { __index = function(_, k)
	if k == "MeshAttribute" then error("this Roblox has no batches") end
	if k == "CreateContentResult" then return { Success = 0 } end
	return roblox.Enum[k]
end })
local clock = setmetatable({ clock = function() return Fake.now end, time = function() return 1767000000 + math.floor(Fake.now) end }, { __index = os })
function Fake.side() -- one machine: its own copy of every module
	local cache = {}
	local load
	local function env(path, object)
		local e = { game = world, workspace = game.Workspace, script = object, task = task, os = clock, Random = Random, Enum = Enum, Instance = { new = function(c, p) local o = Instance.new(c); if p then o.Parent = p end return o end },
			Content = { fromObject = function(em) return em end }, warn = function(...) print("warn:", ...) end }
		for _, k in { "Vector3", "Vector2", "CFrame", "Color3", "UDim", "UDim2", "ColorSequence", "NumberSequence", "NumberRange", "Ray", "Rect" } do e[k] = roblox[k] end
		e.require = function(what)
			if type(what) == "string" then return load(string.match(path, "^(.*)/") .. "/" .. string.gsub(what, "^%./", "") .. ".luau", nil) end
			local p = what:GetAttribute("_path")
			return load(p, what)
		end
		return e
	end
	function load(path, object)
		if cache[path] then return cache[path] end
		local fn = luau.load((string.gsub(sources[path], "l%.ImageContent = Content%.fromObject%(img%)", 'l:SetAttribute("_img", img.id)')), { debugName = path, environment = env(path, object), injectGlobals = true, codegenEnabled = true })
		local got = fn()
		if got ~= nil then cache[path] = got end
		return got
	end
	return load
end
return Fake
