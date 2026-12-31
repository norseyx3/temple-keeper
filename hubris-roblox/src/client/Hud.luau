--!nocheck
-- What you read while you fight: bars over heads, your abilities, the score, boons, who fell.
local Shared = game.ReplicatedStorage.Shared
local V = require(Shared.V)
local Heroes = require(Shared.Heroes)
local Sim = require(Shared.Sim)
local Shop = require(Shared.Shop)
local Ui = require(script.Parent.Ui)
local Sounds = require(script.Parent.Sounds)
local Pics = require(script.Parent.Pics)
local make, text = Ui.make, Ui.text
local rgb = Color3.fromRGB
local Hud = {}
Hud.__index = Hud
local ROW = { "m1", "m2", "space", "q", "e", "r", "ex1", "ex2", "f" }
local BAD = { stun = "STUNNED", lift = "IN THE AIR", sleep = "ASLEEP", charm = "DAZZLED", lure = "LURED", fear = "AFRAID", root = "ROOTED", silence = "SILENCED", blind = "BLINDED", wither = "NO HEALING", ink = "MARKED", slow = "SLOWED", venom = "POISONED", burn = "BURNING", bleed = "BLEEDING", brittle = "BRITTLE", pact = "MARKED" }
local GOOD = { counter = "COUNTER", block = "BLOCKING", aegis = "REFLECTING", styx = "GUARDED", ghost = "UNTOUCHABLE", steady = "STEADY", fury = "FURY", hide = "HIDDEN", reborn = "WILL RISE AGAIN" }
local FIRST = { "stun", "lift", "sleep", "charm", "fear", "root", "silence", "blind", "counter", "aegis", "block", "ghost", "styx", "hide", "wither", "ink", "slow", "venom", "bleed", "brittle", "burn", "fury", "steady", "reborn" }
Hud.GLYPH = { swing = "⚔️", shot = "🏹", lob = "🎯", zone = "🌀", nova = "💥", leap = "⏫", blink = "✨", dash = "💨", self = "🛡️", friend = "💚", chain = "⚡", seed = "🌱", fetch = "🤝" }
function Hud.glyph(a, slot)
	if slot == "f" then return "👑" end
	if a.use == "counter" then return "↩️" end
	if (a.heal or 0) > 0 and a.kind ~= "swing" then return "💚" end
	return Hud.GLYPH[a.kind] or "⭐"
end

function Hud.new(sync, controls, act)
	local all, gui = Ui.screen("Hud", 3)
	local h = setmetatable({ sync = sync, sim = sync.sim, me = sync.me, all = all, gui = gui, controls = controls, act = act, bars = {}, slots = {}, signs = {}, dimmed = {}, note_t = 0 }, Hud)
	h:_top()
	h:_bar()
	h.note = text("", 58, { Font = Ui.TITLE, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromScale(0, 0.1), TextStrokeTransparency = 0.4, Parent = all })
	h.under = text("", 24, { TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(0, 0, 0.1, 74), TextStrokeTransparency = 0.4, Parent = all })
	h.feed = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(420, 200), Position = UDim2.new(1, -440, 0, 84), Parent = all }, { Ui.list("y", 4, Enum.HorizontalAlignment.Right) })
	h.red = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = all }, { make("UIStroke", { Color = Ui.FOE, Thickness = 26, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	h.offer = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(1020, 330), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.3), Visible = false, Parent = all })
	h.board = Ui.panel({ Size = UDim2.fromOffset(960, 306), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Visible = false, Parent = all })
	Ui.button("Leave", { Size = UDim2.fromOffset(96, 36), TextSize = 16, Position = UDim2.new(1, -112, 0, 16), Parent = all }, function() act("leave") end)
	if sync.sim.practice then text("Practice: the straw champions don't fight back. Your energy refills by itself.", 17, { TextColor3 = Ui.CREAM, TextStrokeTransparency = 0.5, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 20), Parent = all }) end
	return h
end
function Hud:Destroy() self.gui:Destroy(); for _, b in self.bars do b.gui:Destroy() end end

function Hud:_top()
	if self.sim.practice then return end
	local top = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(700, 70), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Parent = self.all })
	make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Size = UDim2.fromOffset(312, 58), Position = UDim2.fromOffset(194, -3), Parent = top }, { Ui.round(12) })
	self.clock = text("0:00", 26, { Font = Ui.FUN, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(100, 34), Position = UDim2.fromOffset(300, 2), TextStrokeTransparency = 0.5, Parent = top })
	self.round = text("", 14, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(300, 34), Parent = top })
	self.pips, self.faces = { {}, {} }, {}
	for k = 1, 2 do
		for i = 1, Sim.TO_WIN do
			local x = if k == 1 then 292 - i * 24 else 392 + (i - 1) * 24
			self.pips[k][i] = make("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(x, 12), Rotation = 45, BackgroundColor3 = Ui.INK, Parent = top }, { Ui.line(if k == 1 then Ui.KIN else Ui.FOE, 2) })
		end
	end
	local n = { 0, 0 }
	for i, b in self.sim.bodies do
		local k = if b.team == self.me.team then 1 else 2
		local x = if k == 1 then 136 - n[k] * 58 else 514 + n[k] * 58
		n[k] += 1
		local c = b.d.color
		local f = make("Frame", { Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = Color3.new(c[1] * 0.6, c[2] * 0.6, c[3] * 0.6), Parent = top }, { Ui.round(10), Ui.line(if k == 1 then Ui.KIN else Ui.FOE, 2) })
		if not Pics.face(b.hero, { Size = UDim2.fromScale(1, 1), Parent = f }) then text(string.sub(b.d.name, 1, 2), 22, { Font = Ui.FUN, Size = UDim2.new(1, 0, 1, -6), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Parent = f })
		else Ui.round(10).Parent = f:FindFirstChildOfClass("ImageLabel") end
		local hp = make("Frame", { ZIndex = 2, Size = UDim2.new(1, -8, 0, 5), Position = UDim2.new(0, 4, 1, -9), BackgroundColor3 = if k == 1 then Ui.GOOD else Ui.FOE, BorderSizePixel = 0, Parent = f })
		self.faces[i] = { f, hp, k, f:FindFirstChildOfClass("ImageLabel") }
	end
end

function Hud:_bar()
	local bar = Ui.panel({ Size = UDim2.fromOffset(790, 118), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Parent = self.all })
	self.low = bar
	bar.Visible = not Ui.touch()
	for i, s in ROW do
		local a = self.me.abil[s]
		local big = s == "f"
		local x = 14 + (i - 1) * 82 + (if i > 6 then 14 else 0) + (if big then 6 else 0)
		local c = self.me.d.color
		local f = make("Frame", { Size = UDim2.fromOffset(74, 74), Position = UDim2.fromOffset(x, 12), BackgroundColor3 = Color3.new(c[1] * 0.42 + 0.05, c[2] * 0.42 + 0.05, c[3] * 0.42 + 0.08), ClipsDescendants = true, Parent = bar }, { Ui.round(12) })
		local line = Ui.line(if a.cost then Ui.GOLD else Ui.LINE, 2)
		line.Parent = f
		local tile = Pics.tile(self.me.hero, s, { Size = UDim2.fromScale(1, 1), Parent = f })
		if not tile then text(Hud.glyph(a, s), 32, { Size = UDim2.new(1, 0, 1, -14), Position = UDim2.fromOffset(0, 0), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Parent = f }) end
		local shade = make("Frame", { Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 3, Parent = f })
		local count = text("", 28, { Font = Ui.FUN, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 4, TextStrokeTransparency = 0.3, Parent = f })
		local key = text(self.controls:name(s), 13, { Font = Ui.BOLD, Size = UDim2.new(1, -4, 0, 16), Position = UDim2.new(0, 2, 1, -17), TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, ZIndex = 5, Parent = f })
		local word = if tile and s ~= "m1" then Pics.word(self.me.hero, s) else nil -- what it does helps more in a fight than what it is called
		text(word or a.name, if word then 13 else 11, { Font = if word then Ui.BOLD else Ui.TEXT, TextColor3 = if word then Ui.CREAM else Ui.DIM, Size = UDim2.fromOffset(82, 26), Position = UDim2.fromOffset(x - 4, 88), TextXAlignment = Enum.TextXAlignment.Center, Parent = bar })
		self.slots[s] = { f = f, shade = shade, count = count, key = key, line = line, gold = a.cost ~= nil }
	end
	-- health and energy above it
	local hold = make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.2, BorderSizePixel = 0, Size = UDim2.new(if Ui.touch() then 0 else 1, if Ui.touch() then 420 else -28, 0, 22), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if Ui.touch() then -48 else -166), Parent = self.all }, { Ui.round(8), Ui.line() })
	if not Ui.touch() then hold.Size = UDim2.fromOffset(762, 24) end
	self.capBar = make("Frame", { BackgroundColor3 = rgb(80, 120, 86), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = hold }, { Ui.round(8) })
	self.hpBar = make("Frame", { BackgroundColor3 = Ui.GOOD, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = hold }, { Ui.round(8) })
	self.wardBar = make("Frame", { BackgroundColor3 = rgb(200, 220, 255), BorderSizePixel = 0, Size = UDim2.fromScale(0, 0.4), ZIndex = 2, Parent = hold }, { Ui.round(4) })
	self.hpText = text("", 16, { Font = Ui.BOLD, ZIndex = 3, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextStrokeTransparency = 0.5, Parent = hold })
	local en = make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, 5), Parent = hold }, { Ui.round(6), Ui.line() })
	self.enBar = make("Frame", { BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = en }, { Ui.round(6) })
	for i = 1, 3 do make("Frame", { BackgroundColor3 = Ui.INK, BorderSizePixel = 0, Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromScale(i * 25 / self.me.full, 0), Visible = i * 25 < self.me.full, ZIndex = 2, Parent = en }) end
end

function Hud:overhead(b, figure) -- the bar above a champion
	local kin, mine = b.team == self.me.team, b == self.me
	local anchor = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2, CFrame = CFrame.new(0, -500, 0), Parent = figure.model })
	local gui = make("BillboardGui", { Size = UDim2.fromOffset(130, 58), AlwaysOnTop = true, LightInfluence = 0, Adornee = anchor, StudsOffset = Vector3.new(0, 2.8, 0), Parent = anchor })
	local name = text(b.name, 13, { Font = Ui.BOLD, TextColor3 = if b.patron then Ui.GOLD elseif mine then rgb(150, 255, 200) elseif kin then Ui.KIN else Ui.FOE, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 16), TextStrokeTransparency = 0.4, Parent = gui })
	local state = text("", 15, { Font = Ui.FUN, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 17), TextStrokeTransparency = 0.2, Parent = gui })
	local back = make("Frame", { BackgroundColor3 = Ui.INK, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 11), Position = UDim2.fromOffset(0, 33), Parent = gui }, { Ui.line(Ui.INK, 1.5) })
	local cap = make("Frame", { BackgroundColor3 = rgb(90, 90, 100), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = back })
	local ghost = make("Frame", { BackgroundColor3 = Ui.CREAM, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = back })
	local hp = make("Frame", { BackgroundColor3 = if mine then rgb(110, 240, 150) elseif kin then Ui.KIN else Ui.FOE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = back })
	local ward = make("Frame", { BackgroundColor3 = rgb(215, 228, 255), BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = back })
	for i = 1, math.floor(b.max_hp / 50) do make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.45, BorderSizePixel = 0, Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromScale(i * 50 / b.max_hp, 0), Parent = back }) end
	local cast = make("Frame", { BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0, Size = UDim2.new(0, 0, 0, 4), Position = UDim2.fromOffset(0, 47), Parent = gui })
	self.bars[b.id] = { gui = gui, anchor = anchor, hp = hp, cap = cap, ghost = ghost, ward = ward, cast = cast, state = state, name = name, was = 1, high = figure.height }
end

function Hud:say(words, under, secs, colour)
	self.note.Text, self.under.Text = words, under or ""
	self.note.TextColor3 = colour or Ui.CREAM
	self.note_t = secs or 1.4
end
function Hud:fell(b, by, via)
	local c = by and (if by.team == self.me.team then "#54AAFF" else "#FF5448") or "#FFFFFF"
	local d = if b.team == self.me.team then "#54AAFF" else "#FF5448"
	local a = via and via ~= "" and Heroes.DATA[string.split(via, ".")[1]]
	a = a and a[string.split(via, ".")[2]]
	local l = Ui.text(`<font color="{c}">{if by then by.d.name else "The ring"}</font>  {if a then a.name else "✕"}  <font color="{d}">{b.d.name}</font>`, 18, { RichText = true, Font = Ui.BOLD, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.5, Size = UDim2.new(1, 0, 0, 24), Parent = self.feed })
	task.delay(6, l.Destroy, l)
end
function Hud:event(e)
	local n, sim, me = e[1], self.sim, self.me
	if n == "round" and not sim.practice then self:say(if e[2] == 1 then "First to three" else "Round " .. e[2], sim.map.def.name, 2.2)
	elseif n == "count" then
		if e[2] == 0 then self:say("Fight!", nil, 0.9, Ui.GOLD); Sounds.ui("go") else self:say(tostring(e[2]), nil, 0.9); Sounds.ui("count") end
	elseif n == "won" then
		if e[2] == 0 then self:say("Nobody stands", nil, 3) else self:say(if e[2] == me.team then "Round won" else "Round lost", nil, 3, if e[2] == me.team then Ui.GOOD else Ui.FOE); if e[2] == me.team then Sounds.ui("won") end end
	elseif n == "closing" then self:say("The ring closes", "Fight your way to the middle", 2.4, Ui.FOE)
	elseif n == "orb" then
		if e[2] == 0 then self:say("", "The orb is back: break it for health and energy", 2)
		else self:say("", if e[2] == me.team then "Your side took the orb" else "They took the orb", 2, Ui.GOLD) end
	elseif n == "altar" then
		local b = e[3] and sim.bodies[e[3]]
		if b and b.team == me.team then self:say("", b.d.name .. " took an altar: 25 energy", 1.6) end
	elseif n == "fall" then self:fell(sim.bodies[e[2]], e[3] and sim.bodies[e[3]], e[4])
	elseif n == "num" and e[2] == me.id and (e[4] == "hit") then self.sting = math.min(1, (self.sting or 0) + e[3] / 25) end
end

function Hud:choices(l) -- three boons to pick from
	Ui.clear(self.offer)
	self.offer.Visible = l ~= nil
	if not l then return end
	text("Choose a boon", 30, { Font = Ui.TITLE, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 40), TextStrokeTransparency = 0.5, Parent = self.offer })
	for i, x in l do
		local b = Ui.button("", { Size = UDim2.fromOffset(320, 210), Position = UDim2.fromOffset((i - 1) * 345 + 5, 56), BackgroundColor3 = if i == 3 then rgb(56, 48, 40) else Ui.PANEL, Parent = self.offer }, function() self.act("boon", i); self:choices(nil) end)
		text(x.name, 24, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Size = UDim2.new(1, -30, 0, 60), Position = UDim2.fromOffset(15, 14), Parent = b })
		text(x.text, 18, { Size = UDim2.new(1, -30, 0, 90), Position = UDim2.fromOffset(15, 78), Parent = b })
		text(if Ui.touch() then "Tap" else "Press " .. i, 14, { TextColor3 = Ui.DIM, Position = UDim2.new(0, 15, 1, -30), Size = UDim2.new(1, -30, 0, 20), Parent = b })
	end
	self.offered = #l
end
function Hud:key(i) if self.offer.Visible and i <= (self.offered or 0) then self.act("boon", i); self:choices(nil); return true end return false end

function Hud:frame(dt)
	local sim, me = self.sim, self.me
	self.note_t -= dt
	local gone = math.clamp(1 - self.note_t * 3, 0, 1)
	self.note.TextTransparency, self.under.TextTransparency = gone, gone
	self.note.TextStrokeTransparency, self.under.TextStrokeTransparency = 0.4 + gone * 0.6, 0.4 + gone * 0.6
	self.sting = math.max(0, (self.sting or 0) - dt * 2.5)
	local low = if me.alive and me.hp < me.max_hp * 0.25 then 0.3 + 0.15 * math.sin(os.clock() * 6) else 0
	self.red.UIStroke.Transparency = 1 - math.max(self.sting * 0.7, low)
	if self.clock then
		local s = math.max(0, if sim.state == "fight" then sim.clock else math.ceil(sim.clock))
		self.clock.Text = string.format("%d:%02d", s // 60, s % 60)
		self.round.Text = if sim.state == "boon" then "Choose" else "Round " .. sim.round_n
		for k = 1, 2 do for i, p in self.pips[k] do p.BackgroundColor3 = if i <= sim.score[if k == 1 then me.team else 3 - me.team] then (if k == 1 then Ui.KIN else Ui.FOE) else Ui.INK end end
		for i, f in self.faces do
			local b = sim.bodies[i]
			f[1].BackgroundTransparency = if b.alive then 0 else 0.7
			if f[4] then f[4].ImageTransparency, f[4].ImageColor3 = if b.alive then 0 else 0.5, if b.alive then Color3.new(1, 1, 1) else rgb(110, 110, 130) end
			f[2].Visible = b.alive and f[3] == 1
			f[2].Size = UDim2.new(b.hp / b.max_hp, -8, 0, 5)
		end
	end
	self.hpBar.Size, self.capBar.Size = UDim2.fromScale(math.clamp(me.hp / me.max_hp, 0, 1), 1), UDim2.fromScale(math.clamp(me.cap / me.max_hp, 0, 1), 1)
	local ward = me.st.shield and me.st.shield.p or 0
	self.wardBar.Size = UDim2.fromScale(math.min(1, ward / me.max_hp), 0.4)
	self.hpText.Text = math.ceil(me.hp) .. " / " .. me.max_hp .. (if ward > 1 then "  +" .. math.ceil(ward) else "")
	self.enBar.Size = UDim2.fromScale(math.clamp(me.energy / me:room(), 0, 1), 1)
	self.enBar.BackgroundColor3 = if me.energy >= me:cost("f") - 0.01 then rgb(255, 236, 150) else Ui.GOLD
	for s, x in self.slots do
		local a, cd = me.abil[s], me.cd[s]
		local off = me.energy < me:cost(s) - 0.01 and not me:chance(s)
		local all = math.max(a.cd or 1, 0.1)
		x.shade.Size = UDim2.fromScale(1, if off then 1 else math.clamp(cd / all, 0, 1))
		x.count.Text = if cd > 0.95 then tostring(math.ceil(cd)) else ""
		x.key.Text = self.controls:name(s)
		x.line.Color = if me:chance(s) then Ui.GOOD elseif me.cast and me.cast.slot == s then Ui.CREAM elseif x.gold then (if off then Ui.LINE else Ui.GOLD) else Ui.LINE
	end
	if self.controls.buttons then
		for s, b in self.controls.buttons do
			local a, cd = me.abil[s], me.cd[s]
			if self.signs[s] == nil then self.signs[s] = Pics.tile(me.hero, s, { Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), Parent = b }, true) or false end
			local sign, off = self.signs[s], cd > 0 or me.energy < me:cost(s) - 0.01
			if sign then sign.Visible = cd <= 0.95 end
			if sign and off ~= self.dimmed[s] then
				self.dimmed[s] = off
				for _, q in sign:GetChildren() do if q:IsA("ImageLabel") then q.ImageTransparency = if off then 0.6 else 0 else q.BackgroundTransparency = if off then 0.6 else 0 end end
			end
			b.Text = if cd > 0.95 then tostring(math.ceil(cd)) elseif sign then "" else Hud.glyph(a, s)
			b.TextSize = 30
			b.TextColor3 = Ui.CREAM
			b.BackgroundTransparency = if cd > 0 or me.energy < me:cost(s) - 0.01 then 0.65 else 0.15
		end
	end
	for _, b in sim.bodies do
		local x = self.bars[b.id]
		if not x then continue end
		x.gui.Enabled = b.see and b.alive
		if not x.gui.Enabled or not b.at then continue end
		x.anchor.CFrame = CFrame.new(b.at.x * 3, x.high + (b.up or 0) * 3, b.at.y * 3)
		local k = math.clamp(b.hp / b.max_hp, 0, 1)
		x.was = if k > x.was then k else math.max(k, x.was - dt * 0.6)
		x.hp.Size, x.ghost.Size, x.cap.Size = UDim2.fromScale(k, 1), UDim2.fromScale(x.was, 1), UDim2.fromScale(math.clamp(b.cap / b.max_hp, 0, 1), 1)
		local w = b.st.shield and b.st.shield.p or 0
		x.ward.Size = UDim2.fromScale(math.min(1, w / b.max_hp), 1)
		x.ward.Position = UDim2.fromScale(math.min(k, 1 - math.min(1, w / b.max_hp)), 0)
		local c = b.cast
		x.cast.Size = UDim2.new(if c and c.all > 0.15 then math.clamp(1 - c.t / c.all, 0, 1) else 0, 0, 0, 4)
		local word, bad = "", false
		for _, n in FIRST do if (b.words or b.st)[n] then word = BAD[n] or GOOD[n]; bad = BAD[n] ~= nil; break end end
		local title = word == "" and sim.state == "boon" and b.title and Shop.ITEMS[b.title]
		if title then word = title.name end
		x.state.Text, x.state.TextSize = word, if title then 11 else 15
		x.state.TextColor3 = if bad then rgb(255, 170, 120) else rgb(150, 235, 255)
	end
end
return Hud
