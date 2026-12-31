--!nocheck
-- Everything outside the fight: the front page, champions with their runes and dyes, the shop, your record, choosing before a match, the result after it.
local Shared = game.ReplicatedStorage.Shared
local Heroes = require(Shared.Heroes)
local Shop = require(Shared.Shop)
local Data = require(Shared.Data)
local Ui = require(script.Parent.Ui)
local Hud = require(script.Parent.Hud)
local Pics = require(script.Parent.Pics)
local Sounds = require(script.Parent.Sounds)
local make, text, button, panel = Ui.make, Ui.text, Ui.button, Ui.panel
local rgb = Color3.fromRGB
local Menus = {}
Menus.__index = Menus
local SKILL = { "Gentle", "Fair", "Fierce" }
local KEYNAME = { m1 = "Left mouse", m2 = "Right mouse", space = "Space", q = "Q", e = "E", r = "R", ex1 = "1", ex2 = "2", f = "F" }

function Menus.new(act, stage)
	local all, gui = Ui.screen("Menus", 5)
	return setmetatable({ all = all, gui = gui, act = act, stage = stage, me = nil, hero = "hades", skill = 2, page = nil, off = 0 }, Menus)
end
function Menus:visible(on) self.gui.Enabled = on end
function Menus:_new(page)
	Ui.clear(self.all)
	if page ~= "shop" and page ~= "season" and page ~= "loading" and page ~= self.page then self.looked = nil; self.stage():pose(nil) end
	self.page = page
	return self.all
end
function Menus:known(p) -- fresh news of what this player owns
	local first = self.me == nil
	self.me = p
	if first and Heroes.DATA[p.last] then self.hero = p.last end
	local x = self.page
	if x == "home" or x == nil or first then self:home() elseif x == "heroes" then self:heroes() elseif x == "shop" then self:shop() elseif x == "season" then self:season() elseif x == "record" then self:record() end
end
function Menus:_dye(hero) return self.me and self.me.worn[hero] or nil end
function Menus:_stage(hero, dye) self.stage():show(hero, if dye == nil then self:_dye(hero) else dye or nil) end
function Menus:_laurels(f)
	local p = panel({ Size = UDim2.fromOffset(200, 44), Position = UDim2.new(1, -224, 0, 20), Parent = f })
	text("🌿 " .. (self.me and self.me.laurels or 0) .. " laurels", 19, { Font = Ui.BOLD, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = p })
end
function Menus:_back(f, title)
	button("‹ Back", { Size = UDim2.fromOffset(110, 44), Position = UDim2.fromOffset(24, 20), Parent = f }, function() self:home() end)
	text(title, 34, { Font = Ui.TITLE, Position = UDim2.fromOffset(156, 20), Size = UDim2.fromOffset(600, 44), Parent = f })
	self:_laurels(f)
end

function Menus:home()
	local f = self:_new("home")
	self.off = -7
	self:_stage(self.hero)
	make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Size = UDim2.new(0, 480, 1, 0), Parent = f })
	text("HUBRIS", 92, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(70, 70), Size = UDim2.fromOffset(640, 104), TextStrokeTransparency = 0.6, Parent = f })
	text("Gods and heroes, three against three.", 22, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(76, 176), Size = UDim2.fromOffset(600, 30), Parent = f })
	local l = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(76, 240), Size = UDim2.fromOffset(330, 620), Parent = f }, { Ui.list("y", 10) })
	local room = game.ReplicatedStorage.Net:GetAttribute("Room")
	Ui.gold(button(if room then "Join the room" else "Play  3v3", { Size = UDim2.fromOffset(320, 74), TextSize = 30, LayoutOrder = 1, Parent = l }, function(b) b.Text = "Finding a match..."; self.act("play", self.skill) end))
	local s = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(320, 40), LayoutOrder = 2, Parent = l }, { Ui.list("x", 7) })
	for i, n in SKILL do
		local b = button(n, { Size = UDim2.fromOffset(102, 36), TextSize = 16, LayoutOrder = i, Parent = s }, function() self.skill = i; self:home() end)
		if i == self.skill then b.BackgroundColor3 = Ui.LINE end
	end
	text(if room then "A private server: its host starts each match." else "How hard the bots play. They fill every empty place.", 14, { TextColor3 = Ui.DIM, LayoutOrder = 3, Size = UDim2.fromOffset(320, 20), Parent = l })
	button("Practice", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 4, Parent = l }, function() self.act("practice", self.hero) end)
	button("Champions", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 5, Parent = l }, function() self:heroes() end)
	button("Shop", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 6, Parent = l }, function() self:shop() end)
	button("Season", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 7, Parent = l }, function() self.step = nil; self:season() end)
	button("Your record", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 8, Parent = l }, function() self:record() end)
	button("How to play", { Size = UDim2.fromOffset(320, 54), LayoutOrder = 9, Parent = l }, function() self:help() end)
	self:_laurels(f)
	button(if Sounds.volume > 0 then "Sound on" else "Sound off", { Size = UDim2.fromOffset(120, 44), TextSize = 16, Position = UDim2.new(1, -354, 0, 20), Parent = f }, function() Sounds.volume = if Sounds.volume > 0 then 0 else 0.6; self:home() end)
	local d = Heroes.DATA[self.hero]
	text(d.name .. ", " .. d.title, 24, { Font = Ui.TITLE, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0.5, 60, 1, -84), Size = UDim2.fromOffset(560, 34), TextStrokeTransparency = 0.5, Parent = f })
	if self.me and self.me.unsaved then text("Your progress can't be saved in this session.", 15, { TextColor3 = Ui.FOE, Position = UDim2.new(0, 76, 1, -34), Size = UDim2.fromOffset(500, 22), Parent = f }) end
end

function Menus:_tile(parent, h, fn, taken) -- a champion to press
	local d = Heroes.DATA[h]
	local c = d.color
	local b, line = button("", { Size = UDim2.fromOffset(112, 84), BackgroundColor3 = Color3.new(c[1] * 0.45 + 0.05, c[2] * 0.45 + 0.05, c[3] * 0.45 + 0.07), Parent = parent }, fn)
	local face = Pics.face(h, { Size = UDim2.fromScale(1, 1), Parent = b }, 0.75)
	if face then
		Ui.round(10).Parent = face
		if taken then face.ImageTransparency = 0.7 end
		make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.25, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -33), Size = UDim2.new(1, 0, 0, 33), Parent = b }, { Ui.round(10) })
	end
	text(d.name, if face then 14 else 15, { Font = Ui.BOLD, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -4, 0, if face then 18 else 34), Position = UDim2.fromOffset(2, if face then 51 else 22), TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 2, Parent = b })
	text(d.role, 11, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, if face then 68 else 63), ZIndex = 2, Parent = b })
	if taken then b.BackgroundTransparency = 0.7 end
	return b, line
end
function Menus:_kit(parent, h, size) -- what they can do
	local d = Heroes.DATA[h]
	local l = Ui.scroll({ Parent = parent, Size = size, Position = UDim2.fromOffset(16, 104) }, Ui.list("y", 7))
	if d.passive and Heroes.DATA[d.pair or h] then text("Passive:  " .. d.passive, 15, { TextColor3 = Ui.GOLD, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -12, 0, 0), Parent = l }) end
	for i, s in Heroes.SLOTS do
		local a = d[s]
		local r = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = l })
		if not Pics.tile(h, s, { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(-2, 2), Parent = r }) then text(Hud.glyph(a, s), 22, { Size = UDim2.fromOffset(32, 28), Parent = r }) end
		local cost = if a.cost then `   {a.cost} energy` elseif a.cd then `   {a.cd} s` else ""
		text(`<b>{a.name}</b>  <font color="#ACAEC8">{KEYNAME[s]}{cost}</font>`, 16, { RichText = true, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -38, 0, 20), Parent = r })
		text(a.text, 14, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(38, 21), Size = UDim2.new(1, -38, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = r })
	end
	return l
end
function Menus:heroes()
	local f = self:_new("heroes")
	self:_back(f, "Champions")
	self.off = -0.2
	local h = self.hero
	local d = Heroes.DATA[h]
	self:_stage(h, self.trying)
	local grid = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 90), Size = UDim2.fromOffset(480, 400), Parent = f }, { make("UIGridLayout", { CellSize = UDim2.fromOffset(112, 84), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for i, x in Heroes.ORDER do
		local b, line = self:_tile(grid, x, function() self.hero, self.trying = x, nil; self:heroes() end)
		b.LayoutOrder = i
		if x == h then line.Color, line.Thickness = Ui.GOLD, 3 end
	end
	-- dyes
	local dyes = panel({ Position = UDim2.fromOffset(24, 474), Size = UDim2.fromOffset(472, 116), Parent = f })
	text("Looks", 18, { Font = Ui.BOLD, Position = UDim2.fromOffset(14, 8), Parent = dyes })
	local row = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 38), Size = UDim2.new(1, -24, 0, 66), Parent = dyes }, { Ui.list("x", 6) })
	local all = 1
	for _, x in Shop.LIST do if x.hero == h then all += 1 end end
	local worn = self:_dye(h)
	local function pick(name, id)
		local has = id == nil or self.me and self.me.owned[id]
		local on = worn == id
		local b = button(name .. (if on then "\nworn" elseif has then "\nwear" else "\nlook"), { Size = UDim2.fromOffset((448 - (all - 1) * 6) // all, 66), TextSize = if all > 4 then 12 else 14, Parent = row }, function()
			if has then self.trying = nil; self.act("wear", h, id); if id == nil then self:_stage(h, false) else self:_stage(h, id) end
			elseif Shop.ITEMS[id].season then for i, x in Shop.SEASON.track do if x.item == id then self:season(i) end end
			else self.trying = id; self:shop(id) end
		end)
		if on then b.BackgroundColor3 = Ui.LINE end
	end
	pick("In the myths", nil)
	for _, x in Shop.LIST do if x.hero == h then pick(x.name, x.id) end end
	-- runes
	local runes = panel({ Position = UDim2.fromOffset(24, 602), Size = UDim2.fromOffset(472, 288), Parent = f })
	text("Runes: small trades, free for everyone", 18, { Font = Ui.BOLD, Position = UDim2.fromOffset(14, 8), Parent = runes })
	local mine = Heroes.fair(self.me and self.me.runes[h])
	for i, r in Heroes.RUNES do
		local y = 36 + (i - 1) * 61
		local p = r.picks[mine[i]]
		text(r.name, 14, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(14, y + 16), Size = UDim2.fromOffset(74, 20), Parent = runes })
		button("‹", { Size = UDim2.fromOffset(34, 50), Position = UDim2.fromOffset(88, y), Parent = runes }, function() mine[i] = (mine[i] - 2) % #r.picks + 1; self.act("runes", h, mine) end)
		button("›", { Size = UDim2.fromOffset(34, 50), Position = UDim2.new(1, -46, 0, y), Parent = runes }, function() mine[i] = mine[i] % #r.picks + 1; self.act("runes", h, mine) end)
		text(p[1], 16, { Font = Ui.BOLD, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(126, y + 2), Size = UDim2.new(1, -176, 0, 20), Parent = runes })
		text(p[3], 12, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(124, y + 22), Size = UDim2.new(1, -172, 0, 42), Parent = runes })
	end
	-- the kit
	local kit = panel({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 84), Size = UDim2.new(0, 440, 1, -110), Parent = f })
	text(d.name, 30, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -30, 0, 36), Parent = kit })
	text(d.about, 14, { Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -30, 0, 52), Parent = kit })
	self:_kit(kit, h, UDim2.new(1, -24, 1, -170))
	Ui.gold(button("Try in practice", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -32, 0, 46), Parent = kit }, function() self.act("practice", h) end))
end

local TABS = { { "skin", "Skins" }, { "dye", "Dyes" }, { "emote", "Emotes" }, { "pose", "Victory poses" }, { "fall", "Takedowns" } }
local ABOUT = { emote = "Press B in a match to use your emotes", pose = "Around your champion when you are the best of a match", fall = "Over everybody you knock out, whoever you play", title = "Under your name between rounds and after a match" }
local SMALL = { emote = "Emote", pose = "Victory pose", fall = "Takedown", title = "Title" }
local function paint(it) -- a tile's colour
	local c = if it.col then it.col elseif it.hero then Heroes.DATA[it.hero].color else ({ emote = { 0.8, 0.7, 0.4 }, pose = { 0.6, 0.55, 0.95 }, fall = { 0.95, 0.5, 0.4 }, title = { 0.45, 0.75, 0.8 } })[it.tier]
	local r, g, b = c[1], c[2], c[3]
	if it.turn then r, g, b = Shop.turned(it, r, g, b) end
	return Color3.new(r * 0.5, g * 0.5, b * 0.5)
end
function Menus:_look(x) -- shows a thing on the pedestal
	local new = self.looked ~= x
	self.looked = x
	if x and x.hero then self:_stage(x.hero, x.id) else self:_stage(self.hero) end
	self.stage():pose(x and x.pose)
	if new and x and (x.emote or x.fall) then self.stage():play(x.tier, x.emote or x.fall) end
end
function Menus:_owned(side, x, y) -- the button under something you have
	local place = x.hero or x.tier
	if x.tier == "emote" then return end
	local on = self.me.worn[place] == x.id
	button(if on then "Take it off" else "Wear it", { Position = UDim2.fromOffset(18, y), Size = UDim2.new(1, -36, 0, 46), Parent = side }, function() self.act("wear", place, if on then nil else x.id) end)
end

function Menus:shop(focus)
	local f = self:_new("shop")
	self:_back(f, "Shop")
	self.off = -4.2
	local me = self.me or { owned = {}, laurels = 0, tokens = {}, worn = {} }
	if focus then self.focus = focus; self.tab = Shop.ITEMS[focus].tier end
	self.tab = self.tab or "skin"
	local x = self.focus and Shop.ITEMS[self.focus]
	if x and x.tier ~= self.tab then x = nil end
	self:_look(x)
	text("Looks only. Every champion is free, nothing here makes you stronger, and nothing is a gamble.", 17, { TextColor3 = Ui.DIM, TextStrokeTransparency = 0.6, Position = UDim2.fromOffset(28, 74), Size = UDim2.fromOffset(820, 26), Parent = f })
	local tabs = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 108), Size = UDim2.fromOffset(860, 44), Parent = f }, { Ui.list("x", 8) })
	for i, t in TABS do
		local b = button(t[2], { Size = UDim2.fromOffset(162, 40), TextSize = 16, LayoutOrder = i, Parent = tabs }, function() self.tab, self.focus = t[1], nil; self:shop() end)
		if t[1] == self.tab then b.BackgroundColor3 = Ui.LINE end
	end
	local grid = Ui.scroll({ Parent = f, Position = UDim2.fromOffset(24, 162), Size = UDim2.new(0, 860, 1, -186) }, make("UIGridLayout", { CellSize = UDim2.fromOffset(202, 96), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }))
	for i, it in Shop.LIST do
		if it.tier ~= self.tab or it.season then continue end
		local t, line = button("", { BackgroundColor3 = paint(it), LayoutOrder = i, Parent = grid }, function() self:shop(it.id) end)
		text(it.name, 17, { Font = Ui.BOLD, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -20, 0, 22), Parent = t })
		text(if it.hero then Heroes.DATA[it.hero].name else SMALL[it.tier], 13, { TextColor3 = Ui.CREAM, Position = UDim2.fromOffset(12, 34), Size = UDim2.new(1, -20, 0, 18), Parent = t })
		text(if me.owned[it.id] then "Yours" else `🌿 {Shop.TIERS[it.tier].laurels}`, 14, { TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(12, 66), Size = UDim2.new(1, -20, 0, 18), Parent = t })
		if x == it then line.Color, line.Thickness = Ui.GOLD, 3 end
	end
	local side = panel({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(400, 290), Parent = f })
	if x then
		local tier = Shop.TIERS[x.tier]
		text(x.name, 26, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(18, 12), Size = UDim2.new(1, -30, 0, 34), Parent = side })
		text(if x.text then `{Heroes.DATA[x.hero].name}. {x.text}` elseif x.hero then "New colors for " .. Heroes.DATA[x.hero].name else ABOUT[x.tier], 15, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 42), Parent = side })
		if me.owned[x.id] then
			text("You own this.", 18, { Position = UDim2.fromOffset(18, 100), Parent = side })
			self:_owned(side, x, 136)
		else
			local free = (me.tokens[x.tier] or 0) > 0
			local can = free or me.laurels >= tier.laurels
			local b = button(if free then "Take it (already paid)" else `Buy for {tier.laurels} laurels`, { Position = UDim2.fromOffset(18, 100), Size = UDim2.new(1, -36, 0, 50), Parent = side }, function() if can then Sounds.ui("buy"); self.act("buy", x.id) end end)
			if can then Ui.gold(b) else b.TextColor3 = Ui.DIM end
			local r = button(if tier.product ~= 0 then `Buy for {tier.robux} Robux` else `{tier.robux} Robux: soon`, { Position = UDim2.fromOffset(18, 160), Size = UDim2.new(1, -36, 0, 50), Parent = side }, function() if tier.product ~= 0 then self.act("robux", x.id) end end)
			if tier.product == 0 then r.TextColor3 = Ui.DIM end
		end
	else
		text("Pick something to see it on the pedestal.", 18, { Position = UDim2.fromOffset(18, 18), Size = UDim2.new(1, -36, 0, 60), Parent = side })
	end
	local s = Shop.SUPPORTER
	button(if s.pass ~= 0 then `{s.name}: {s.robux} Robux` else `{s.name}: soon`, { Position = UDim2.new(0, 18, 1, -62), Size = UDim2.new(1, -36, 0, 30), TextSize = 15, Parent = side }, function() self.act("patron") end)
	text(s.text, 12, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 10, 1, -26), Size = UDim2.new(1, -20, 0, 18), Parent = side })
end

function Menus:season(focus) -- forty steps, everything on them in plain sight
	local f = self:_new("season")
	local S = Shop.SEASON
	self:_back(f, S.name)
	self.off = -4.2
	local mine = self.me and self.me.season or { points = 0, paid = false }
	local at = Shop.step(mine.points)
	self.step = focus or self.step or math.clamp(at + 1, 1, #S.track)
	local x = S.track[self.step]
	local item = x.item and Shop.ITEMS[x.item]
	self:_look(item)
	text(if at < #S.track then `Step {at} of {#S.track}. {S.step - mine.points % S.step} sparks to the next. A win brings {S.win}, a loss {S.loss}, the first win of a day {S.first} more.` else "You have reached every step.", 16, { TextColor3 = Ui.DIM, TextStrokeTransparency = 0.6, Position = UDim2.fromOffset(28, 72), Size = UDim2.fromOffset(860, 24), Parent = f })
	local bar = make("Frame", { BackgroundColor3 = Ui.INK, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 102), Size = UDim2.fromOffset(846, 12), Parent = f }, { Ui.round(6) })
	make("Frame", { BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0, Size = UDim2.fromScale(math.clamp(mine.points / (#S.track * S.step), 0, 1), 1), Parent = bar }, { Ui.round(6) })
	local grid = Ui.scroll({ Parent = f, Position = UDim2.fromOffset(24, 126), Size = UDim2.new(0, 860, 1, -150) }, make("UIGridLayout", { CellSize = UDim2.fromOffset(160, 88), CellPadding = UDim2.fromOffset(9, 9), SortOrder = Enum.SortOrder.LayoutOrder }))
	for i, r in S.track do
		local it = r.item and Shop.ITEMS[r.item]
		local has = i <= at and (r.free or mine.paid)
		local c = if it then paint(it) else Color3.new(0.2, 0.42, 0.22)
		local t, line = button("", { BackgroundColor3 = if i <= at then c else c:Lerp(Ui.INK, 0.45), LayoutOrder = i, Parent = grid }, function() self:season(i) end)
		text(`{i}`, 14, { Font = Ui.FUN, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(40, 18), Parent = t })
		text(if has then "✓ Yours" elseif r.free then "Free" else "Paid", 13, { Font = Ui.BOLD, TextColor3 = if has or r.free then Ui.GOOD else Ui.DIM, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(50, 7), Size = UDim2.new(1, -60, 0, 18), Parent = t })
		text(if it then it.name else `{r.laurels} laurels`, 15, { Font = Ui.BOLD, Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -16, 0, 36), Parent = t })
		text(if not it then "🌿" elseif it.hero then Heroes.DATA[it.hero].name else SMALL[it.tier], 12, { TextColor3 = Ui.CREAM, Position = UDim2.fromOffset(10, 66), Size = UDim2.new(1, -16, 0, 16), Parent = t })
		if i == self.step then line.Color, line.Thickness = Ui.GOLD, 3 elseif i <= at then line.Color = Ui.GOOD end
	end
	local side = panel({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(400, 290), Parent = f })
	text(if item then item.name else `{x.laurels} laurels`, 26, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(18, 12), Size = UDim2.new(1, -30, 0, 34), Parent = side })
	text(if not item then "To spend in the shop" elseif item.hero then "New colors for " .. Heroes.DATA[item.hero].name else ABOUT[item.tier], 15, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 42), Parent = side })
	if item and self.me and self.me.owned[item.id] then self:_owned(side, item, 98)
	else text(if self.step > at then `Step {self.step}: {self.step * S.step - mine.points} sparks to go` elseif x.free or mine.paid then "Yours" else "You have reached it: it comes with the paid track", 16, { Position = UDim2.fromOffset(18, 104), Size = UDim2.new(1, -36, 0, 44), Parent = side }) end
	if mine.paid then text("You have the paid track. Thank you.", 16, { TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(18, 190), Size = UDim2.new(1, -36, 0, 24), Parent = side })
	else
		local b = button(if S.product ~= 0 then `Get the paid track: {S.robux} Robux` else `Paid track, {S.robux} Robux: soon`, { Position = UDim2.fromOffset(18, 172), Size = UDim2.new(1, -36, 0, 50), TextSize = 18, Parent = side }, function() self.act("season") end)
		if S.product ~= 0 then Ui.gold(b) else b.TextColor3 = Ui.DIM end
	end
	text("You get every paid reward up to your step at once, and the rest as you reach them. Play is the only way up: steps are not for sale.", 13, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(18, 232), Size = UDim2.new(1, -36, 0, 48), Parent = side })
end

function Menus:record()
	local f = self:_new("record")
	self:_back(f, "Your record")
	self.off = -4.6
	self:_stage(self.hero)
	local me = self.me
	if not me then return end
	local all = me.wins + me.losses
	local titles = {}
	for _, x in Shop.LIST do if x.tier == "title" and me.owned[x.id] then table.insert(titles, x.id) end end
	local on = table.find(titles, me.worn.title) or 0
	button(if #titles == 0 then "No titles yet: see the season" else `Title: {if on > 0 then Shop.ITEMS[titles[on]].name else "none"}  ›`, { Position = UDim2.fromOffset(484, 200), Size = UDim2.fromOffset(300, 36), TextSize = 15, Parent = f }, function() if #titles > 0 then self.act("wear", "title", titles[on + 1]) end end)
	local top = panel({ Position = UDim2.fromOffset(24, 90), Size = UDim2.fromOffset(760, 96), Parent = f }, { Ui.list("x", 0) })
	for i, x in { { "Matches", all }, { "Won", me.wins }, { "Win rate", if all > 0 then math.round(me.wins / all * 100) .. "%" else "-" }, { "Knockouts", me.kills } } do
		local b = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.25, 1), LayoutOrder = i, Parent = top })
		text(tostring(x[2]), 34, { Font = Ui.FUN, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 40), Parent = b })
		text(x[1], 15, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 60), Parent = b })
	end
	text("Last matches", 22, { Font = Ui.TITLE, Position = UDim2.fromOffset(28, 204), Size = UDim2.fromOffset(400, 30), Parent = f })
	local l = Ui.scroll({ Parent = f, Position = UDim2.fromOffset(24, 242), Size = UDim2.new(0, 760, 1, -266) }, Ui.list("y", 6))
	if #me.history == 0 then text("None yet. Your first match will be here.", 17, { TextColor3 = Ui.DIM, TextStrokeTransparency = 0.6, Parent = l }) end
	for i, m in me.history do
		local r = panel({ Size = UDim2.new(1, -14, 0, 50), LayoutOrder = i, Parent = l })
		text(if m.won then "Won" else "Lost", 19, { Font = Ui.BOLD, TextColor3 = if m.won then Ui.GOOD else Ui.FOE, Position = UDim2.fromOffset(16, 12), Size = UDim2.fromOffset(70, 26), Parent = r })
		text(`{m.score[1]} : {m.score[2]}`, 19, { Font = Ui.BOLD, Position = UDim2.fromOffset(84, 12), Size = UDim2.fromOffset(70, 26), Parent = r })
		text(Heroes.DATA[m.hero] and Heroes.DATA[m.hero].name or m.hero, 18, { Position = UDim2.fromOffset(166, 12), Size = UDim2.fromOffset(180, 26), Parent = r })
		text(`{m.kills} knockouts, {m.falls} falls, {m.dmg} damage`, 15, { TextColor3 = Ui.DIM, Position = UDim2.fromOffset(350, 14), Size = UDim2.fromOffset(380, 24), Parent = r })
	end
end

function Menus:help()
	local f = self:_new("help")
	self:_back(f, "How to play")
	self.off = -4.8
	local p = panel({ Position = UDim2.fromOffset(24, 90), Size = UDim2.fromOffset(780, 700), Parent = f })
	local l = Ui.scroll({ Parent = p, Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -30, 1, -28) }, Ui.list("y", 10))
	for i, x in {
		{ "The goal", "Knock out all three enemies to win a round. The first side to three rounds wins. Before each round you pick a boon." },
		{ "Move and aim", "WASD to walk, the mouse to aim. You only see what is in front of you and not behind walls. On a controller: left stick, right stick. On a phone: left thumb to walk; press a button and drag to aim, let go to cast." },
		{ "Abilities", "Left mouse attacks, right mouse is usually a defence, Space gets you away or in. Q, E and R are the rest. 1 and 2 are stronger versions that cost 25 energy. F is your ultimate." },
		{ "Energy", "You get it by hitting enemies and helping friends. Hold on to it for the ultimate, or spend it early on 1 and 2." },
		{ "Counters", "A counter waits for a blow and turns it on whoever struck. If somebody glows and stands still, don't hit them." },
		{ "Take it back", "C cancels a cast or a channel. It is ready again soon." },
		{ "The orb", "Break the golden orb in the middle for health and energy for your whole side." },
		{ "Altars and cups", "Stand at an altar for two seconds for 25 energy. Green cups heal a little." },
		{ "Wounds", "Only part of a wound can be healed: the grey part of your bar. The rest stays until the next round." },
		{ "Calls", "G points something out to your side. Tab shows the score." },
	} do
		text(x[1], 20, { Font = Ui.BOLD, TextColor3 = Ui.GOLD, LayoutOrder = i * 2, Parent = l })
		text(x[2], 17, { LayoutOrder = i * 2 + 1, Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = l })
	end
end

function Menus:pick(s) -- before a match; s: {clock, side, arena, people}
	local f = self:_new("pick")
	self.off = -0.2
	self.ends = if s.room then nil else os.clock() + s.clock
	local mine, taken = nil, {}
	for _, x in s.side do if x.you then mine = x elseif x.hero then taken[x.hero] = true end end
	if mine.hero then self.hero = mine.hero end
	self:_stage(self.hero)
	text("Choose your champion", 34, { Font = Ui.TITLE, Position = UDim2.fromOffset(28, 20), Size = UDim2.fromOffset(600, 44), Parent = f })
	self.left = text("", 34, { Font = Ui.FUN, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0.5, -60, 0, 20), Size = UDim2.fromOffset(120, 44), Parent = f })
	text(Data.ARENAS[s.arena].name, 18, { TextColor3 = Ui.CREAM, Position = UDim2.fromOffset(30, 66), Size = UDim2.fromOffset(700, 24), Parent = f })
	local grid = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 110), Size = UDim2.fromOffset(480, 380), Parent = f }, { make("UIGridLayout", { CellSize = UDim2.fromOffset(112, 84), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for i, h in Heroes.ORDER do
		local b, line = self:_tile(grid, h, function() if not mine.locked and not taken[h] then self.act("pick", h) end end, taken[h] or mine.locked and h ~= mine.hero)
		b.LayoutOrder = i
		if h == mine.hero then line.Color, line.Thickness = Ui.GOLD, 3 end
	end
	local side = panel({ Position = UDim2.fromOffset(24, 500), Size = UDim2.fromOffset(472, 170), Parent = f }, { Ui.pad(14, 10), Ui.list("y", 6) })
	for i = 1, 3 do
		local x = s.side[i]
		text(if x then `{x.name}:  {if x.hero then Heroes.DATA[x.hero].name else "choosing"}{if x.locked then "  ✓" else ""}` elseif s.room and not s.room.bots then "Empty" else "A bot joins your side", 19, { TextColor3 = if not x then Ui.DIM elseif x.you then Ui.GOLD else Ui.CREAM, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 40), TextYAlignment = Enum.TextYAlignment.Center, Parent = side })
	end
	local go = button(if mine.locked then (if s.room then "Ready. Press to choose again" else "Ready. Waiting for the others") else "Ready", { Position = UDim2.fromOffset(24, 684), Size = UDim2.fromOffset(472, 66), TextSize = 26, Parent = f }, function() self.act("lock") end)
	if mine.hero and not mine.locked then Ui.gold(go) end
	button("Leave", { Position = UDim2.fromOffset(24, 762), Size = UDim2.fromOffset(140, 42), TextSize = 16, Parent = f }, function() self.act("leave") end)
	if s.room then
		local r = s.room
		local p = panel({ Position = UDim2.fromOffset(512, 500), Size = UDim2.fromOffset(330, 304), Parent = f }, { Ui.pad(14, 10), Ui.list("y", 6) })
		text("The other side", 17, { TextColor3 = Ui.DIM, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 22), Parent = p })
		for i = 1, 3 do
			local n = r.foes[i]
			text(n or (if r.bots then "A bot" else "Empty"), 17, { TextColor3 = if n then Ui.CREAM else Ui.DIM, LayoutOrder = 1 + i, Size = UDim2.new(1, 0, 0, 22), Parent = p })
		end
		if #r.foes < 3 then button("Go to the other side", { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 36), TextSize = 16, Parent = p }, function() self.act("room", "side") end) end
		if r.mine then
			button(if r.bots then "Bots fill empty places" else "No bots. Earns laurels only with six", { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 36), TextSize = 15, Parent = p }, function() self.act("room", "bots") end)
			if r.bots then
				local row = make("Frame", { BackgroundTransparency = 1, LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 32), Parent = p }, { Ui.list("x", 7) })
				for i, n in SKILL do
					local b = button(n, { Size = UDim2.new(1 / 3, -5, 1, 0), TextSize = 15, LayoutOrder = i, Parent = row }, function() self.act("room", "skill", i) end)
					if i == r.skill then b.BackgroundColor3 = Ui.LINE end
				end
			end
			local b = button(if r.able then "Start the match" else "Both sides need somebody", { LayoutOrder = 8, Size = UDim2.new(1, 0, 0, 48), TextSize = 19, Parent = p }, function() self.act("room", "start") end)
			if r.able then Ui.gold(b) end
		else text(`Waiting for {r.host} to start`, 17, { TextColor3 = Ui.GOLD, LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 26), Parent = p }) end
	end
	if mine.hero then
		local d = Heroes.DATA[mine.hero]
		local kit = panel({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24), Size = UDim2.new(0, 440, 1, -48), Parent = f })
		text(d.name, 30, { Font = Ui.TITLE, TextColor3 = Ui.GOLD, Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -30, 0, 36), Parent = kit })
		text(d.about, 14, { Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -30, 0, 52), Parent = kit })
		self:_kit(kit, mine.hero, UDim2.new(1, -24, 1, -116))
	end
end
function Menus:loading(words)
	local f = self:_new("loading")
	make("Frame", { BackgroundColor3 = Ui.INK, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = f })
	text(words, 34, { Font = Ui.TITLE, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromScale(0, 0.44), Size = UDim2.new(1, 0, 0, 44), Parent = f })
	return text("", 18, { TextColor3 = Ui.DIM, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 0, 0.44, 54), Parent = f })
end

function Menus.lines(parent, lines, you, y) -- everybody's numbers, as a table
	local function row(i, cells, colour, bold)
		local r = make("Frame", { BackgroundColor3 = Ui.INK, BackgroundTransparency = if i % 2 == 0 then 0.5 else 1, BorderSizePixel = 0, Position = UDim2.fromOffset(14, y + i * 40), Size = UDim2.new(1, -28, 0, 38), Parent = parent })
		for k, c in cells do text(tostring(c), 16, { Font = if bold then Ui.BOLD else Ui.TEXT, TextColor3 = colour, Position = UDim2.new(({ 0.01, 0.23, 0.42, 0.53, 0.62, 0.72, 0.82, 0.92 })[k], 0, 0, 0), Size = UDim2.new(0.2, 0, 1, 0), TextYAlignment = Enum.TextYAlignment.Center, Parent = r }) end
	end
	row(0, { "Name", "Champion", "Knockouts", "Falls", "Helps", "Damage", "Healing", "Taken" }, Ui.DIM, true)
	table.sort(lines, function(a, b) if a.team ~= b.team then return a.team < b.team end return a.dmg > b.dmg end)
	for i, l in lines do row(i, { l.name, Heroes.DATA[l.hero].name, l.kills, l.falls, l.helps, l.dmg, l.heal, l.taken }, if l.id == you then Ui.GOLD elseif l.team == 1 then rgb(150, 205, 255) else rgb(255, 160, 150), l.id == you) end
end
function Menus:result(r, cast)
	local f = self:_new("result")
	self.off = -7.4
	local me
	for _, l in r.lines do if l.id == r.you then me = l end end
	local won = me.team == r.winner
	for _, l in r.lines do if l.id == r.best then 
		local c = cast[l.id]
		local pose, title = c.pose and Shop.ITEMS[c.pose], c.title and Shop.ITEMS[c.title]
		self.stage():show(l.hero, c.dye)
		self.stage():pose(pose and pose.pose)
		text(`Best of the match: {l.name}{if title then ", " .. title.name else ""}, as {Heroes.DATA[l.hero].name}`, 20, { Font = Ui.BOLD, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -640, 1, -60), Size = UDim2.fromOffset(610, 30), TextStrokeTransparency = 0.5, Parent = f }) end end
	text(if won then "Victory" else "Defeat", 74, { Font = Ui.TITLE, TextColor3 = if won then Ui.GOLD else Ui.FOE, Position = UDim2.fromOffset(40, 24), Size = UDim2.fromOffset(600, 84), Parent = f })
	text(`{me.score[1]} : {me.score[2]}      🌿 {r.laurels} laurels      🔥 {r.points or 0} sparks for the season`, 24, { Position = UDim2.fromOffset(46, 112), Size = UDim2.fromOffset(700, 34), Parent = f })
	local p = panel({ Position = UDim2.fromOffset(40, 164), Size = UDim2.fromOffset(960, 306), Parent = f })
	Menus.lines(p, r.lines, r.you, 12)
	Ui.gold(button("Play again", { Position = UDim2.fromOffset(40, 496), Size = UDim2.fromOffset(280, 64), TextSize = 26, Parent = f }, function(b) b.Text = "Finding a match..."; self.act("play", self.skill) end))
	button("Front page", { Position = UDim2.fromOffset(336, 496), Size = UDim2.fromOffset(200, 64), Parent = f }, function() self.act("leave") end)
	Sounds.ui(if won then "won" else "soul")
end
function Menus:frame() if self.page == "pick" and self.left and self.ends then self.left.Text = tostring(math.max(0, math.ceil(self.ends - os.clock()))) end end
return Menus
