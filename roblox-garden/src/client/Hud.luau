--!strict
-- What is always on screen: money, travel buttons, the seed bar, the sky and messages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crops = require(Shared.Crops)
local Format = require(Shared.Format)
local Gear = require(Shared.Gear)
local Mutations = require(Shared.Mutations)
local Rules = require(Shared.Rules)
local Skies = require(Shared.Skies)
local Kit = require(script.Parent.Kit)
local Pictures = require(script.Parent.Pictures)
local Sounds = require(script.Parent.Sounds)
local State = require(script.Parent.State)

local make, colors = Kit.make, Kit.colors
local Hud = {}

-- What is in your hand: { kind = "seed" | "gear" | "dig", id = ... } or nil.
Hud.held = nil :: { kind: string, id: string }?
Hud.openPanel = function(_: string) end
Hud.onAction = function(_: boolean) end

local gui: any = make("ScreenGui", {
	Name = "Garden",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
})
Hud.gui = gui
local scale = make("UIScale", { Parent = gui })
Hud.scale = scale

local function pill(name: string, color: Color3, order: number): any
	local frame = make("Frame", {
		Name = name,
		Size = UDim2.fromOffset(170, 38),
		BackgroundColor3 = colors.paper,
		LayoutOrder = order,
	}, { Kit.corner(19), Kit.stroke(colors.line) })
	make("Frame", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(8, 7),
		BackgroundColor3 = color,
		Parent = frame,
	}, { Kit.corner(12), Kit.stroke(color:Lerp(colors.ink, 0.35)) })
	return Kit.label("0", 22, {
		Name = "Value",
		Font = Kit.bold,
		Size = UDim2.new(1, -46, 1, 0),
		Position = UDim2.fromOffset(40, 0),
		Parent = frame,
	}),
		frame
end

local purse = make("Frame", {
	Name = "Purse",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 60),
	Size = UDim2.fromOffset(170, 130),
	Parent = gui,
}, { Kit.list(6) })
local coinsLabel, coinsPill = pill("Coins", colors.gold, 1)
local faithLabel, faithPill = pill("Faith", colors.faith, 2)
local bagLabel, bagPill = pill("Bag", colors.green, 3)
coinsPill.Parent, faithPill.Parent, bagPill.Parent = purse, purse, purse
Hud.purse = purse

-- Travel and menus, down the left side
local side = make("Frame", {
	Name = "Side",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 204),
	Size = UDim2.fromOffset(170, 300),
	Parent = gui,
}, {
	make("UIGridLayout", {
		CellSize = UDim2.fromOffset(82, 40),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})
local sideButtons = {
	{ "Seeds", "seeds", colors.green },
	{ "Garden", "home", colors.green },
	{ "Sell", "sell", colors.gold },
	{ "Altar", "altar", colors.gold },
	{ "Bag", "bag", colors.blue },
	{ "Beasts", "beasts", colors.blue },
	{ "Pilgrims", "orders", colors.blue },
	{ "Upgrades", "temple", colors.blue },
	{ "Codex", "codex", colors.blue },
	{ "Shop", "store", colors.faith },
}
local travels = { seeds = true, home = true, sell = true, altar = true }
for order, entry in sideButtons do
	local id = entry[2] :: string
	Kit.button(entry[1] :: string, entry[3] :: Color3, { Name = id, LayoutOrder = order, TextSize = 17, Parent = side }, function()
		if travels[id] then
			State.act("go", id)
		end
		if id ~= "home" then
			Hud.openPanel(id)
		else
			Hud.openPanel("")
		end
	end)
end
Kit.button("⚙", colors.soft, {
	Name = "Settings",
	Size = UDim2.fromOffset(38, 38),
	Position = UDim2.fromOffset(192, 60),
	Parent = gui,
}, function()
	Hud.openPanel("settings")
end)

-- The sky, top middle
local skyBox = make("Frame", {
	Name = "Sky",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(330, 36),
	BackgroundColor3 = colors.blue,
	Parent = gui,
}, { Kit.corner(18), Kit.stroke(colors.white) })
local skyLabel = Kit.label("", 18, {
	Font = Kit.bold,
	TextColor3 = colors.white,
	TextXAlignment = Enum.TextXAlignment.Center,
	Size = UDim2.fromScale(1, 1),
	Parent = skyBox,
})

-- The tutorial, under it
local guide = make("Frame", {
	Name = "Guide",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 54),
	Size = UDim2.fromOffset(440, 56),
	BackgroundColor3 = colors.paper,
	Visible = false,
	Parent = gui,
}, { Kit.corner(12), Kit.stroke(colors.gold, 3) })
local guideLabel = Kit.label("", 18, {
	Size = UDim2.new(1, -86, 1, 0),
	Position = UDim2.fromOffset(14, 0),
	Parent = guide,
})
Kit.button("Skip", colors.off, {
	Size = UDim2.fromOffset(56, 30),
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0),
	TextSize = 15,
	Parent = guide,
}, function()
	State.act("skipTutorial")
end)
local guideText = {
	"Welcome! Press Seeds and buy some Barley from Demeter.",
	"Press Garden, pick Barley from the bar below and tap an empty bed.",
	"Barley takes 15 seconds. Tap it when it is ripe to pick it.",
	"Press Sell to take your crops to Hermes.",
	"Grow a little more, then press Altar and offer a crop to a god.",
}

-- Messages
local toasts = make("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 118),
	Size = UDim2.fromOffset(460, 160),
	BackgroundTransparency = 1,
	Parent = gui,
}, { Kit.list(6, false, Enum.HorizontalAlignment.Center) })
local toastColors = { info = colors.blue, good = colors.green, bad = colors.red, sky = colors.faith }
local toastOrder = 0
function Hud.toast(text: string, kind: string?)
	toastOrder += 1
	local shown = {}
	for _, child in toasts:GetChildren() do
		if child:IsA("TextLabel") then
			if child.Text == text then
				child:Destroy()
			else
				table.insert(shown, child)
			end
		end
	end
	if #shown >= 3 then
		shown[1]:Destroy()
	end
	local label = Kit.label(text, 18, {
		Name = "Toast",
		Font = Kit.bold,
		LayoutOrder = toastOrder,
		BackgroundTransparency = 0.08,
		BackgroundColor3 = toastColors[kind or "info"] or colors.blue,
		TextColor3 = colors.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(450, 34),
		Parent = toasts,
	})
	Kit.corner(10).Parent = label
	Kit.pad(12, 6).Parent = label
	if kind == "bad" then
		Sounds.play("bad")
	elseif kind == "good" or kind == "sky" then
		Sounds.play("good")
	end
	task.delay(if kind == "sky" then 6 else 3.5, function()
		if label.Parent then
			local fade = TweenService:Create(label, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 })
			fade:Play()
			task.wait(0.4)
			label:Destroy()
		end
	end)
end

-- The bar at the bottom: seeds first, then tools
local bar = make("ScrollingFrame", {
	Name = "Bar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(560, 84),
	BackgroundColor3 = colors.paper,
	BackgroundTransparency = 0.12,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 4,
	Parent = gui,
}, { Kit.corner(14), Kit.stroke(colors.line), Kit.list(6, true), Kit.pad(8, 6) })
local barHint = Kit.label("Your seeds will be here. Press Seeds to buy some.", 18, {
	Name = "Hint",
	Size = UDim2.fromOffset(530, 60),
	TextXAlignment = Enum.TextXAlignment.Center,
	TextColor3 = colors.soft,
	Parent = bar,
})

local slots: { [string]: any } = {}
local shortNames = { amphora = "Water", nectar = "Nectar", bronze = "Bronze F.", silver = "Silver F.", gold = "Golden F." }

local function paintSlots()
	for key, slot in slots do
		local held = Hud.held
		local on = held ~= nil and key == held.kind .. held.id
		slot.BackgroundColor3 = if on then colors.gold:Lerp(colors.white, 0.45) else colors.card
		slot.UIStroke.Color = if on then colors.gold else colors.line
		slot.UIStroke.Thickness = if on then 3 else 2
	end
end

function Hud.hold(kind: string?, id: string?)
	Hud.held = if kind then { kind = kind, id = id or "" } else nil
	paintSlots()
	State.emit("held")
end

local function slotFor(kind: string, id: string, order: number, name: string, count: string)
	local key = kind .. id
	local slot = slots[key]
	if not slot then
		slot = make("TextButton", {
			Name = key,
			Text = "",
			Size = UDim2.fromOffset(70, 70),
			LayoutOrder = order,
			BackgroundColor3 = colors.card,
			AutoButtonColor = true,
			Parent = bar,
		}, { Kit.corner(10), Kit.stroke(colors.line) })
		if kind == "seed" then
			Pictures.crop(id, nil, { Size = UDim2.new(1, 0, 1, -16), Parent = slot })
		else
			local tint = if kind == "dig" then colors.red elseif Gear.byId[id].skip then Color3.fromRGB(110, 176, 226) else colors.gold
			make("Frame", { Size = UDim2.fromOffset(30, 30), Position = UDim2.new(0.5, -15, 0, 12), BackgroundColor3 = tint, Parent = slot }, { Kit.corner(if kind == "dig" then 4 else 15) })
		end
		Kit.label(name, 13, { Size = UDim2.new(1, -2, 0, 16), Position = UDim2.new(0, 1, 1, -17), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Parent = slot })
		Kit.label("", 15, { Name = "Count", Font = Kit.bold, Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(4, 2), TextXAlignment = Enum.TextXAlignment.Right, Parent = slot })
		slot.Activated:Connect(function()
			Sounds.play("click")
			local held = Hud.held
			if held and held.kind == kind and held.id == id then
				Hud.hold(nil)
			else
				Hud.hold(kind, id)
			end
		end)
		slots[key] = slot
	end
	slot.Count.Text = count
	return key
end

local function drawBar()
	local profile = State.profile
	local keep = {}
	local any = false
	for order, crop in Crops.list do
		local count = profile.seeds[crop.id] or 0
		if count > 0 then
			keep[slotFor("seed", crop.id, order, crop.name, tostring(count))] = true
			any = true
		end
	end
	for order, gear in Gear.list do
		local count = profile.gear[gear.id] or 0
		if count > 0 then
			keep[slotFor("gear", gear.id, 100 + order, shortNames[gear.id], tostring(count))] = true
			any = true
		end
	end
	if any or profile.step > 3 then
		keep[slotFor("dig", "", 200, "Dig up", "")] = true
	end
	for key, slot in slots do
		if not keep[key] then
			slot:Destroy()
			slots[key] = nil
		end
	end
	barHint.Visible = not any and profile.step <= 3
	local held = Hud.held
	if held and not keep[held.kind .. held.id] then
		Hud.hold(nil)
	end
	paintSlots()
end

-- The big button for thumbs. It gathers what is ripe nearby, or plants what you hold.
local action = Kit.button("Pick", colors.green, {
	Name = "Action",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -150, 1, -110),
	Size = UDim2.fromOffset(96, 96),
	TextSize = 22,
	Visible = false,
	Parent = gui,
})
action.UICorner.CornerRadius = UDim.new(0.5, 0)
Kit.stroke(colors.white, 3).Parent = action
action.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		Hud.onAction(true)
	end
end)
action.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		Hud.onAction(false)
	end
end)
function Hud.setAction(text: string?)
	action.Visible = text ~= nil
	action.Text = text or ""
end

-- Numbers that float up when something good happens.
function Hud.pop(text: string, color: Color3, spot: UDim2)
	local label = Kit.label(text, 26, {
		Font = Kit.bold,
		TextColor3 = color,
		TextStrokeTransparency = 0.3,
		TextStrokeColor3 = colors.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(300, 34),
		Position = spot,
		Parent = gui,
	})
	TweenService:Create(label, TweenInfo.new(1.1), { Position = spot - UDim2.fromOffset(0, 70), TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.1, function()
		label:Destroy()
	end)
end

local function drawPurse()
	local profile = State.profile
	coinsLabel.Text = Format.number(profile.coins)
	faithLabel.Text = Format.number(profile.faith)
	bagLabel.Text = `{#profile.bag} / {State.bagSize()}`
	bagLabel.TextColor3 = if #profile.bag >= State.bagSize() then colors.red else colors.ink
end

local function drawGuide()
	local text = guideText[State.profile.step]
	guide.Visible = text ~= nil
	guideLabel.Text = text or ""
end

local function drawSky()
	local sky = State.sky
	local now = State.now()
	local current = sky.id and Skies.byId[sky.id]
	if current then
		skyBox.BackgroundColor3 = current.color:Lerp(colors.ink, 0.25)
		skyLabel.Text = `{current.name}  {Format.time(sky.ends - now)}`
	elseif sky.night then
		skyBox.BackgroundColor3 = Color3.fromRGB(52, 52, 96)
		skyLabel.Text = `Night  {Format.time(Skies.DAY - now % Skies.DAY)}`
	else
		skyBox.BackgroundColor3 = colors.blue
		skyLabel.Text = `Clear day, new stock in {Format.time((State.stock.next or 0) - now)}`
	end
end

local function resize()
	local camera = workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(view.X / 1180, view.Y / 680), 0.55, 1.4)
	-- Leave room for the thumbstick and jump button on small screens.
	bar.Size = UDim2.fromOffset(math.min(560, view.X / scale.Scale - 520), 84)
end

function Hud.start()
	resize()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end
	State.on("toast", Hud.toast)
	State.on("welcome", function()
		drawPurse()
		drawGuide()
		drawBar()
	end)
	for _, field in { "coins", "faith", "bag", "bagSize" } do
		State.on("changed:" .. field, drawPurse)
	end
	State.on("passes", drawPurse)
	State.on("changed:step", function()
		drawGuide()
		drawBar()
	end)
	State.on("changed:seeds", drawBar)
	State.on("changed:gear", drawBar)
	State.on("sky", drawSky)
	State.on("sold", function(count, total)
		Sounds.play("coins")
		Hud.pop(`+{Format.number(total)}`, colors.gold, UDim2.new(0.5, 0, 0.45, 0))
		Hud.toast(`Sold {count} {if count == 1 then "crop" else "crops"} for {Format.number(total)} drachmae.`, "good")
	end)
	State.on("offered", function(count, faith)
		Sounds.play("good")
		Hud.pop(`+{faith} Faith`, colors.faith, UDim2.new(0.5, 0, 0.45, 0))
	end)
	State.on("ordered", function(who, coins, faith)
		Sounds.play("coins")
		Hud.toast(`{who} paid {Format.number(coins)} drachmae and {faith} Faith.`, "good")
	end)
	State.on("picked", function(_, _, item, byAcolyte)
		if byAcolyte then
			return
		end
		Sounds.play("pick")
		if #item.m > 0 then
			local best = Mutations.byId[item.m[1]]
			for _, id in item.m do
				if Mutations.byId[id].mult > best.mult then
					best = Mutations.byId[id]
				end
			end
			Hud.pop(`{best.name} {Crops.byId[item.c].name}! {Format.number(Rules.value(item.c, item.s, item.m))}`, best.color:Lerp(colors.ink, 0.25), UDim2.new(0.5, 0, 0.6, 0))
		end
	end)
	State.on("splash", function(plot)
		if plot == State.plot then
			Sounds.play("water")
		end
	end)
	task.spawn(function()
		while true do
			drawSky()
			task.wait(0.5)
		end
	end)
end

return Hud
