--!nocheck
-- Keyboard and mouse, controller, or thumbs: whichever was used last. All of them end up as the same few wishes.
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local V = require(game.ReplicatedStorage.Shared.V)
local Heroes = require(game.ReplicatedStorage.Shared.Heroes)
local Figure = require(script.Parent.Figure)
local Ui = require(script.Parent.Ui)
local S = Figure.S
local K, P = Enum.KeyCode, Enum.UserInputType
local Controls = {}
Controls.__index = Controls
Controls.KEYS = { m1 = P.MouseButton1, m2 = P.MouseButton2, space = K.Space, q = K.Q, e = K.E, r = K.R, ex1 = K.One, ex2 = K.Two, f = K.F, mark = K.G, cancel = K.C }
Controls.PAD = { m1 = K.ButtonR2, m2 = K.ButtonL2, space = K.ButtonA, q = K.ButtonL1, e = K.ButtonR1, r = K.ButtonX, f = K.ButtonY, ex1 = K.DPadLeft, ex2 = K.DPadRight, mark = K.DPadUp, cancel = K.ButtonB }
local NAMES = { m1 = "LMB", m2 = "RMB", space = "Space", q = "Q", e = "E", r = "R", ex1 = "1", ex2 = "2", f = "F" }
local PADNAMES = { m1 = "RT", m2 = "LT", space = "A", q = "LB", e = "RB", r = "X", ex1 = "◀", ex2 = "▶", f = "Y" }

function Controls.new(sync, zoom)
	local c = setmetatable({ sync = sync, hold = {}, press = {}, cancel = false, stick = V.zero, look = V.zero, way = nil, how = if Ui.touch() then "touch" else "keys", aim = V.zero, on = true, links = {}, drag = {}, zoom = 0 }, Controls)
	local function link(signal, fn) table.insert(c.links, signal:Connect(fn)) end
	local function find(set, x) for s, k in set do if k == x then return s end end return nil end
	link(UserInputService.InputBegan, function(i, taken)
		if i.UserInputType == P.Gamepad1 then c.how = "pad" elseif i.UserInputType == P.Keyboard or i.UserInputType == P.MouseButton1 then c.how = "keys" end
		if taken and i.UserInputType ~= P.Gamepad1 then return end
		local s = if c.how == "pad" then find(Controls.PAD, i.KeyCode) else find(Controls.KEYS, i.KeyCode) or find(Controls.KEYS, i.UserInputType)
		if s then c:down(s) end
	end)
	link(UserInputService.InputEnded, function(i)
		local s = find(Controls.PAD, i.KeyCode) or find(Controls.KEYS, i.KeyCode) or find(Controls.KEYS, i.UserInputType)
		if s then c.hold[s] = nil end
	end)
	link(UserInputService.InputChanged, function(i, taken)
		if i.UserInputType == P.MouseWheel and not taken then c.zoom += i.Position.Z
		elseif i.KeyCode == K.Thumbstick1 then c.stick = c:_dead(i.Position)
		elseif i.KeyCode == K.Thumbstick2 then c.look = c:_dead(i.Position); if c.look ~= V.zero then c.how = "pad" end end
	end)
	link(UserInputService.WindowFocusReleased, function() table.clear(c.hold) end)
	if Ui.touch() then c:_thumbs() end
	return c
end
function Controls:_dead(p)
	local v = V.new(p.X, -p.Y)
	return if V.len(v) < 0.2 then V.zero else V.limit(v, 1)
end
function Controls:down(s)
	if not self.on then return end
	if s == "cancel" then self.cancel = true; self.sync:tap("cancel"); return end
	self.press[s] = true
	self.hold[s] = true
	self.sync:tap(s)
end
function Controls:name(slot) return if self.how == "pad" then PADNAMES[slot] elseif self.how == "touch" then "" else NAMES[slot] end

function Controls:ground(x, y) -- the spot of the arena under a point of the screen
	local ray = workspace.CurrentCamera:ViewportPointToRay(x, y)
	if ray.Direction.Y > -0.01 then return nil end
	local p = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
	return V.new(p.X / S, p.Z / S)
end
function Controls:_near(far) -- the foe a thumb most likely means
	local me, best = self.sync.me, nil
	for _, o in self.sync.sim.bodies do
		if o.team ~= me.team and o.alive and o.see and o.at then
			local d = V.dist(o.at, me.pos)
			if d < far and (not best or d < V.dist(best.at, me.pos)) then best = o end
		end
	end
	return best
end
function Controls:read() -- one tick's worth of wishes
	local me = self.sync.me
	local move = V.zero
	if self.on then
		if self.how == "keys" then
			local function key(k) return if UserInputService:IsKeyDown(k) then 1 else 0 end
			move = V.new(key(K.D) - key(K.A) + key(K.Right) - key(K.Left), key(K.S) - key(K.W) + key(K.Down) - key(K.Up))
			local m = UserInputService:GetMouseLocation()
			self.aim = self:ground(m.X, m.Y) or self.aim
		else
			move = self.stick
			local far = 7
			if self.look ~= V.zero then self.way = V.norm(self.look); far = 2 + 7 * V.len(self.look)
			elseif self.how == "touch" or not self.way then
				local o = self:_near(11)
				if o then self.way = V.norm(o.at - me.pos); far = V.dist(o.at, me.pos)
				elseif move ~= V.zero then self.way = V.norm(move) end
			end
			self.aim = me.pos + (self.way or me.face) * far
		end
	end
	local out = { move = V.limit(move, 1), aim = V.new(math.clamp(self.aim.x, -300, 300), math.clamp(self.aim.y, -300, 300)), hold = if self.on then self.hold else {}, press = self.press, cancel = self.cancel }
	self.press, self.cancel = {}, false
	return out
end

-- ---------------------------------------------------------------- thumbs
local PLACES = { m1 = { -150, -150, 118 }, m2 = { -290, -120, 84 }, space = { -265, -225, 84 }, q = { -170, -290, 78 }, e = { -70, -270, 78 }, r = { -350, -215, 70 }, f = { -50, -370, 86 }, ex1 = { -265, -320, 60 }, ex2 = { -385, -120, 60 } }
function Controls:_thumbs()
	local all, gui = Ui.screen("Thumbs", 2)
	self.gui = gui
	self.buttons = {}
	local base = Ui.make("Frame", { Size = UDim2.fromOffset(170, 170), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 190, 1, -190), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.6, Parent = all }, { Ui.round(85), Ui.line(Ui.CREAM, 2) })
	local knob = Ui.make("Frame", { Size = UDim2.fromOffset(74, 74), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Ui.CREAM, BackgroundTransparency = 0.35, Parent = base }, { Ui.round(37) })
	local finger, from
	table.insert(self.links, UserInputService.TouchStarted:Connect(function(i, taken)
		if taken or finger or i.Position.X > workspace.CurrentCamera.ViewportSize.X * 0.42 then return end
		finger, from = i, i.Position
		self.how = "touch"
	end))
	table.insert(self.links, UserInputService.TouchMoved:Connect(function(i)
		if i == finger then
			local v = V.limit(V.new(i.Position.X - from.X, i.Position.Y - from.Y) / 60, 1)
			self.stick = if V.len(v) < 0.15 then V.zero else v
			knob.Position = UDim2.fromScale(0.5 + v.x * 0.4, 0.5 + v.y * 0.4)
		elseif self.drag[i] then
			local d = self.drag[i]
			local v = V.new(i.Position.X - d.from.X, i.Position.Y - d.from.Y) / 70
			d.moved = V.len(v) > 0.25
			self.look = if d.moved then V.limit(v, 1) else V.zero
		end
	end))
	table.insert(self.links, UserInputService.TouchEnded:Connect(function(i)
		if i == finger then finger = nil; self.stick = V.zero; knob.Position = UDim2.fromScale(0.5, 0.5)
		elseif self.drag[i] then
			local d = self.drag[i]
			self.drag[i] = nil
			if d.slot == "m1" then self.hold.m1 = nil else self:down(d.slot); task.delay(0.05, function() self.hold[d.slot] = nil end) end
			task.delay(0.12, function() if not next(self.drag) then self.look = V.zero end end)
		end
	end))
	for s, p in PLACES do
		local b = Ui.make("TextButton", { Text = "", Size = UDim2.fromOffset(p[3], p[3]), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, p[1], 1, p[2]), BackgroundColor3 = Ui.PANEL, BackgroundTransparency = 0.2, AutoButtonColor = false, Parent = all }, { Ui.round(p[3] // 2), Ui.line(Ui.CREAM, 2) })
		b.InputBegan:Connect(function(i)
			if i.UserInputType ~= P.Touch then return end
			self.how = "touch"
			self.drag[i] = { slot = s, from = i.Position, moved = false } -- let go to cast, drag first to aim
			if s == "m1" then self:down("m1") end
		end)
		self.buttons[s] = b
	end
	local x = Ui.button("Cancel", { Size = UDim2.fromOffset(100, 40), Position = UDim2.new(1, -520, 1, -70), Parent = all }, function() self:down("cancel") end)
	x.BackgroundTransparency = 0.3
end
function Controls:Destroy()
	for _, l in self.links do l:Disconnect() end
	if self.gui then self.gui:Destroy() end
end
return Controls
