--!strict
-- The windows: seeds, forge, bag, altar, beasts, pilgrims, upgrades, codex, shop, settings.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Beasts = require(Shared.Beasts)
local Crops = require(Shared.Crops)
local Format = require(Shared.Format)
local Gear = require(Shared.Gear)
local Mutations = require(Shared.Mutations)
local Rules = require(Shared.Rules)
local Skies = require(Shared.Skies)
local Store = require(Shared.Store)
local Types = require(Shared.Types)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Pictures = require(script.Parent.Pictures)
local State = require(script.Parent.State)

local make, colors, label, button = Kit.make, Kit.colors, Kit.label, Kit.button
local Panels = {}

local window: any = make("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 60, 0.5, -10),
	Size = UDim2.fromOffset(620, 440),
	BackgroundColor3 = colors.paper,
	Visible = false,
	Active = true,
	ZIndex = 5,
	Parent = Hud.gui,
}, { Kit.corner(18), Kit.stroke(colors.gold, 4) })
local heading = label("", 32, {
	Font = Kit.title,
	Size = UDim2.new(1, -80, 0, 44),
	Position = UDim2.fromOffset(22, 8),
	Parent = window,
})
local note = label("", 17, {
	TextColor3 = colors.soft,
	Size = UDim2.new(1, -44, 0, 22),
	Position = UDim2.fromOffset(22, 50),
	Parent = window,
})
local body = Kit.scroll({ Size = UDim2.new(1, -32, 1, -92), Position = UDim2.fromOffset(16, 80), Parent = window })
Kit.list(8).Parent = body
Kit.pad(4, 4).Parent = body

local current = ""
local ticking: { () -> () } = {} -- things on the open page that count down

local function card(order: number, height: number): any
	return make("Frame", {
		Size = UDim2.new(1, -8, 0, height),
		BackgroundColor3 = colors.card,
		LayoutOrder = order,
		Parent = body,
	}, { Kit.corner(12), Kit.stroke(colors.line) })
end

local function text(parent: any, words: string, size: number, x: number, y: number, width: number, height: number, props: { [string]: any }?): any
	local all: { [string]: any } = { Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -width, 0, height), Parent = parent }
	for key, value in props or {} do
		all[key] = value
	end
	return label(words, size, all)
end

local function empty(words: string)
	label(words, 20, { Size = UDim2.new(1, -8, 0, 120), TextColor3 = colors.soft, TextXAlignment = Enum.TextXAlignment.Center, Parent = body })
end

local pages: { [string]: { title: string, note: () -> string, draw: () -> (), fields: { string } } } = {}

local function restockNote(): string
	return `New stock in {Format.time((State.stock.next or 0) - State.now())}. You have {Format.number(State.profile.coins)} drachmae.`
end

pages.seeds = {
	title = "Demeter's Seeds",
	note = restockNote,
	fields = { "coins", "bought" },
	draw = function()
		for order, crop in Crops.list do
			local left = State.left("seeds", crop.id)
			local afford = State.profile.coins >= crop.cost
			local row = card(order, 82)
			Pictures.crop(crop.id, nil, { Size = UDim2.fromOffset(74, 74), Position = UDim2.fromOffset(6, 4), Parent = row })
			text(row, crop.name, 21, 90, 6, 330, 24, { Font = Kit.bold })
			text(row, Crops.tierNames[crop.tier], 15, 90, 6, 330, 24, { TextXAlignment = Enum.TextXAlignment.Right, Font = Kit.bold, TextColor3 = Crops.tierColors[crop.tier]:Lerp(colors.ink, 0.3) })
			text(row, `Ripe in {Format.time(crop.grow)}. {if crop.regrow then `Keeps giving, {crop.fruits} at a time, {Format.number(crop.value)} each.` else `One harvest, about {Format.number(crop.value)}.`}`, 15, 90, 30, 310, 36, { TextColor3 = colors.soft, TextYAlignment = Enum.TextYAlignment.Top })
			text(row, if left > 0 then `{left} in stock` else "Sold out", 14, 90, 63, 310, 16, { TextColor3 = if left > 0 then colors.green else colors.off })
			button(Format.number(crop.cost), if left > 0 and afford then colors.green else colors.off, { Position = UDim2.new(1, -202, 0.5, -20), Size = UDim2.fromOffset(100, 40), Parent = row }, function()
				State.act("buySeed", crop.id, 1)
			end)
			button("Buy all", if left > 0 and afford then colors.gold else colors.off, { Position = UDim2.new(1, -94, 0.5, -20), Size = UDim2.fromOffset(82, 40), Parent = row }, function()
				State.act("buySeed", crop.id, 99)
			end)
		end
	end,
}

pages.gear = {
	title = "Hephaestus's Forge",
	note = restockNote,
	fields = { "coins", "bought", "gear" },
	draw = function()
		for order, gear in Gear.list do
			local left = State.left("gear", gear.id)
			local afford = State.profile.coins >= gear.cost
			local row = card(order, 76)
			text(row, gear.name, 21, 18, 6, 160, 24, { Font = Kit.bold })
			text(row, gear.text, 15, 18, 30, 160, 20, { TextColor3 = colors.soft })
			text(row, `{if left > 0 then `{left} in stock` else "Sold out"}, you have {State.profile.gear[gear.id] or 0}`, 14, 18, 54, 160, 16, { TextColor3 = if left > 0 then colors.green else colors.off })
			button(Format.number(gear.cost), if left > 0 and afford then colors.green else colors.off, { Position = UDim2.new(1, -122, 0.5, -20), Parent = row }, function()
				State.act("buyGear", gear.id, 1)
			end)
		end
	end,
}

-- The bag, shared by three pages. onTap gets the item that was pressed.
local function bagGrid(order: number, chosen: { [number]: boolean }?, onTap: (Types.Item) -> ())
	local bag = table.clone(State.profile.bag)
	table.sort(bag, function(a, b)
		return Rules.value(a.c, a.s, a.m) > Rules.value(b.c, b.s, b.m)
	end)
	local grid = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = body,
	}, { make("UIGridLayout", { CellSize = UDim2.fromOffset(106, 104), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for index, item in bag do
		if index > 80 then
			break -- the rest turn up as these are used
		end
		local on = chosen and chosen[item.id]
		local cell = make("TextButton", {
			Text = "",
			LayoutOrder = index,
			BackgroundColor3 = if on then colors.gold:Lerp(colors.white, 0.5) else colors.card,
			Parent = grid,
		}, { Kit.corner(10), Kit.stroke(if on then colors.gold elseif item.fav then colors.red else colors.line, if on or item.fav then 3 else 2) })
		Pictures.crop(item.c, item.m, { Size = UDim2.new(1, 0, 0, 54), Position = UDim2.fromOffset(0, 2), Parent = cell })
		local best: Mutations.Mutation? = nil
		for _, id in item.m do
			if not best or Mutations.byId[id].mult > best.mult then
				best = Mutations.byId[id]
			end
		end
		local extra = if #item.m > 1 then ` +{#item.m - 1}` else ""
		label(if best then best.name .. extra else Format.weight(item.s), 13, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 55), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextColor3 = if best then best.color:Lerp(colors.ink, 0.45) else colors.soft, Font = if best then Kit.bold else Kit.text, Parent = cell })
		label(Crops.byId[item.c].name, 14, { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 69), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, Parent = cell })
		label(Format.number(Rules.sellBonus(Rules.value(item.c, item.s, item.m), State.sellBonus())), 15, { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 85), TextXAlignment = Enum.TextXAlignment.Center, Font = Kit.bold, TextColor3 = colors.gold:Lerp(colors.ink, 0.3), Parent = cell })
		cell.Activated:Connect(function()
			onTap(item)
		end)
	end
end

local function bagWorth(): number
	local total = 0
	for _, item in State.profile.bag do
		if not item.fav then
			total += Rules.sellBonus(Rules.value(item.c, item.s, item.m), State.sellBonus())
		end
	end
	return total
end

pages.sell = {
	title = "Hermes's Market",
	note = function()
		return "Tap a crop to sell just that one. Favourites are kept."
	end,
	fields = { "bag" },
	draw = function()
		if #State.profile.bag == 0 then
			empty("Your bag is empty. Bring something ripe!")
			return
		end
		button(`Sell everything for {Format.number(bagWorth())}`, colors.gold, { Size = UDim2.new(1, -8, 0, 48), TextSize = 21, LayoutOrder = 0, Parent = body }, function()
			State.act("sell")
		end)
		bagGrid(1, nil, function(item)
			State.act("sell", { item.id })
		end)
	end,
}

pages.bag = {
	title = "Your bag",
	note = function()
		return `{#State.profile.bag} of {State.bagSize()}. Tap a crop to mark it as a favourite, so it is never sold or offered.`
	end,
	fields = { "bag" },
	draw = function()
		if #State.profile.bag == 0 then
			empty("Nothing here yet.")
			return
		end
		bagGrid(1, nil, function(item)
			State.act("favourite", item.id)
		end)
	end,
}

local chosenGod = "demeter"
local chosenItems: { [number]: boolean } = {}
pages.altar = {
	title = "Altar of Olympus",
	note = function()
		return "Offer crops for Faith. Fill a god's bar and the whole island gets their blessing."
	end,
	fields = { "bag" },
	draw = function()
		local gods = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 116), LayoutOrder = 0, Parent = body }, {
			make("UIGridLayout", { CellSize = UDim2.fromOffset(184, 54), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		for order, sky in Skies.gods do
			local bar = State.sky.gods[sky.id] or { 0, Skies.FAVOUR }
			local on = chosenGod == sky.id
			local cell = make("TextButton", { Text = "", LayoutOrder = order, BackgroundColor3 = colors.card, Parent = gods }, { Kit.corner(10), Kit.stroke(if on then colors.gold else colors.line, if on then 4 else 2) })
			label(sky.god :: string, 19, { Font = Kit.bold, Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(12, 3), Parent = cell })
			label(`{bar[1]} / {bar[2]}`, 14, { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(8, 3), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = colors.soft, Parent = cell })
			local track = make("Frame", { Size = UDim2.new(1, -20, 0, 12), Position = UDim2.fromOffset(10, 33), BackgroundColor3 = colors.line, Parent = cell }, { Kit.corner(6) })
			make("Frame", { Size = UDim2.fromScale(math.clamp(bar[1] / bar[2], 0, 1), 1), BackgroundColor3 = sky.color, Parent = track }, { Kit.corner(6) })
			cell.Activated:Connect(function()
				chosenGod = sky.id
				Panels.redraw()
			end)
		end
		local sky = Skies.byId[chosenGod]
		local mutation = sky.mutation and Mutations.byId[sky.mutation]
		label(if mutation then `{sky.god}'s blessing makes crops {mutation.name}, worth x{mutation.mult}.` else `{sky.god}'s blessing makes everything grow four times as fast.`, 17, { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 22), Font = Kit.bold, TextColor3 = sky.color:Lerp(colors.ink, 0.45), Parent = body })
		if #State.profile.bag == 0 then
			empty("Your bag is empty. The gods can wait, but not forever.")
			return
		end
		local faith, count, plain = 0, 0, {}
		for _, item in State.profile.bag do
			if chosenItems[item.id] and not item.fav then
				faith += Rules.faith(item.c, item.s, item.m)
				count += 1
			end
			if not item.fav and #item.m == 0 then
				table.insert(plain, item.id)
			end
		end
		faith = math.floor(faith * (1 + Rules.perk(State.profile, "faith")) + 0.5)
		local buttons = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 46), LayoutOrder = 2, Parent = body })
		button(if count > 0 then `Offer {count} for {faith} Faith` else "Tap crops to choose them", if count > 0 then colors.faith else colors.off, { Size = UDim2.new(0.6, -4, 1, 0), Parent = buttons }, function()
			local ids = {}
			for id in chosenItems do
				table.insert(ids, id)
			end
			if #ids > 0 then
				chosenItems = {}
				State.act("offer", chosenGod, ids)
			end
		end)
		button("Choose all plain", colors.blue, { Size = UDim2.new(0.4, -4, 1, 0), Position = UDim2.new(0.6, 4, 0, 0), Parent = buttons }, function()
			for _, id in plain do
				chosenItems[id] = true
			end
			Panels.redraw()
		end)
		bagGrid(3, chosenItems, function(item)
			if not item.fav then
				chosenItems[item.id] = if chosenItems[item.id] then nil else true
				Panels.redraw()
			end
		end)
	end,
}

pages.beasts = {
	title = "Artemis's Beasts",
	note = function()
		return `Eggs cost Faith. You have {Format.number(State.profile.faith)}. Up to {Beasts.MAX_OUT} beasts can be out at once.`
	end,
	fields = { "eggs", "beasts", "faith" },
	draw = function()
		local profile = State.profile
		for order, egg in profile.eggs :: { Types.Egg } do
			local kind = Beasts.eggById[egg.k]
			local row = card(order, 64)
			Pictures.egg(egg.k, { Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(6, 4), Parent = row })
			text(row, kind.name, 20, 74, 8, 230, 24, { Font = Kit.bold })
			local left = text(row, "", 16, 74, 33, 230, 20, { TextColor3 = colors.soft })
			local hatch = button("Hatch", colors.green, { Position = UDim2.new(1, -122, 0.5, -20), Parent = row }, function()
				State.act("hatch", egg.id)
			end)
			table.insert(ticking, function()
				local wait = egg.r - State.now()
				left.Text = if wait > 0 then `Hatches in {Format.time(wait)}` else "Something is tapping on the shell!"
				hatch.BackgroundColor3 = if wait > 0 then colors.off else colors.green
			end)
		end
		for order, owned in profile.beasts :: { Types.Beast } do
			local beast = Beasts.byId[owned.k]
			local level = Rules.level(owned.xp)
			local power = Rules.beastPower(owned.k, owned.xp)
			local row = card(10 + order, 78)
			Pictures.beast(owned.k, { Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(4, 3), Parent = row })
			text(row, `{beast.name}, level {level}`, 19, 84, 8, 290, 24, { Font = Kit.bold })
			text(row, string.format((beast.text:gsub("%% ", "%%%% ")), if beast.percent then Format.percent(power) else string.format("%.1f", power)), 15, 84, 32, 290, 38, { TextColor3 = colors.soft, TextYAlignment = Enum.TextYAlignment.Top })
			button(if owned.out then "Rest" else "Bring out", if owned.out then colors.soft else colors.green, { Position = UDim2.new(1, -196, 0.5, -20), Size = UDim2.fromOffset(98, 40), Parent = row }, function()
				State.act("toggleBeast", owned.id)
			end)
			local sure = false
			local free
			free = button("Let go", colors.red, { Position = UDim2.new(1, -92, 0.5, -20), Size = UDim2.fromOffset(80, 40), Parent = row }, function()
				if sure then
					State.act("releaseBeast", owned.id)
				else
					sure = true
					free.Text = "Sure?"
				end
			end)
		end
		for order, egg in Beasts.eggs do
			local row = card(100 + order, 98)
			Pictures.egg(egg.id, { Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(6, 12), Parent = row })
			text(row, egg.name, 20, 86, 6, 230, 24, { Font = Kit.bold })
			text(row, `Hatches in {Format.time(egg.seconds)}`, 15, 86, 30, 230, 18, { TextColor3 = colors.soft })
			local odds = {}
			for _, chance in egg.odds do
				table.insert(odds, `{Beasts.byId[chance[1]].name} {chance[2]}%`)
			end
			text(row, table.concat(odds, ", "), 13, 86, 49, 220, 44, { TextColor3 = colors.soft, TextYAlignment = Enum.TextYAlignment.Top })
			button(`{Format.number(egg.faith)} Faith`, if profile.faith >= egg.faith then colors.faith else colors.off, { Position = UDim2.new(1, -122, 0.5, -20), Parent = row }, function()
				State.act("buyEgg", egg.id)
			end)
		end
	end,
}

pages.orders = {
	title = "Pilgrims' Rest",
	note = function()
		return `They pay better than the market. New pilgrims in {Format.time(State.profile.ordersAt - State.now())}.`
	end,
	fields = { "orders", "bag" },
	draw = function()
		local orders = State.profile.orders :: { Types.Order }
		if #orders == 0 then
			empty("Every pilgrim has been fed. More are on the road.")
			return
		end
		local plain: { [string]: number } = {}
		for _, item in State.profile.bag do
			if #item.m == 0 and not item.fav then
				plain[item.c] = (plain[item.c] or 0) + 1
			end
		end
		for order, wish in orders do
			local row = card(order, 100)
			text(row, `{wish.who} would like`, 18, 16, 6, 150, 24, { Font = Kit.bold })
			for index, line in wish.lines do
				local x = 16 + (index - 1) * 190
				Pictures.crop(line.c, nil, { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(x, 30), Parent = row })
				label(`{Crops.byId[line.c].name} {line.have}/{line.n}\n{plain[line.c] or 0} in your bag`, 15, { Size = UDim2.fromOffset(140, 40), Position = UDim2.fromOffset(x + 48, 32), Parent = row })
			end
			text(row, `Pays {Format.number(wish.coins)} drachmae and {wish.faith} Faith`, 15, 16, 76, 150, 18, { TextColor3 = colors.gold:Lerp(colors.ink, 0.35), Font = Kit.bold })
			local ready = false
			for _, line in wish.lines do
				ready = ready or (line.have < line.n and (plain[line.c] or 0) > 0)
			end
			button("Give", if ready then colors.green else colors.off, { Position = UDim2.new(1, -122, 0.5, -20), Parent = row }, function()
				State.act("give", wish.id)
			end)
		end
	end,
}

pages.temple = {
	title = "Acolytes' Hall",
	note = function()
		return `Make your garden bigger and better. You have {Format.number(State.profile.coins)} drachmae.`
	end,
	fields = { "coins", "rows", "bagSize", "acolytes" },
	draw = function()
		local profile = State.profile
		local function row(order: number, name: string, words: string, cost: number?, what: string)
			local box = card(order, 80)
			text(box, name, 21, 18, 10, 170, 24, { Font = Kit.bold })
			text(box, words, 15, 18, 36, 170, 36, { TextColor3 = colors.soft, TextYAlignment = Enum.TextYAlignment.Top })
			button(if cost then Format.number(cost) else "Done", if cost and profile.coins >= cost then colors.green else colors.off, { Position = UDim2.new(1, -132, 0.5, -20), Size = UDim2.fromOffset(120, 40), Parent = box }, function()
				if cost then
					State.act("upgrade", what)
				end
			end)
		end
		row(1, "New row of beds", `Six more beds. You have {profile.rows * Rules.COLS} of {Rules.MAX_ROWS * Rules.COLS}.`, Rules.rowCost(profile.rows), "rows")
		row(2, "Hire an Acolyte", `Acolytes pick ripe fruit from trees, vines and bushes, even while you shop. You have {profile.acolytes} of {Rules.MAX_ACOLYTES}.`, Rules.acolyteCost(profile.acolytes), "acolyte")
		row(3, "Bigger bag", `Room for 40 more crops. Yours holds {State.bagSize()}.`, Rules.bagCost(profile.bagSize), "bag")
	end,
}

pages.codex = {
	title = "Codex",
	note = function()
		local found = 0
		for _ in State.profile.found do
			found += 1
		end
		return `{found} of {#Crops.list} crops grown.`
	end,
	fields = { "found", "foundMut" },
	draw = function()
		local profile = State.profile
		for order, crop in Crops.list do
			local best = profile.found[crop.id]
			local row = card(order, 66)
			if best then
				Pictures.crop(crop.id, nil, { Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(6, 4), Parent = row })
			end
			text(row, if best then crop.name else "???", 19, 74, 8, 230, 24, { Font = Kit.bold })
			text(row, if best then crop.lore else `A {Crops.tierNames[crop.tier]:lower()} crop you have not grown yet.`, 15, 74, 32, 230, 20, { TextColor3 = colors.soft })
			if best then
				text(row, `Best {Format.number(best)}`, 16, 74, 20, 88, 24, { TextXAlignment = Enum.TextXAlignment.Right, Font = Kit.bold, TextColor3 = colors.gold:Lerp(colors.ink, 0.3) })
			end
		end
		for order, mutation in Mutations.list do
			local row = card(100 + order, 48)
			local known = profile.foundMut[mutation.id]
			make("Frame", { Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(16, 12), BackgroundColor3 = if known then mutation.color else colors.off, Parent = row }, { Kit.corner(12) })
			text(row, mutation.name, 18, 54, 4, 200, 40, { Font = Kit.bold })
			text(row, `x{mutation.mult}  {mutation.from}`, 15, 54, 4, 70, 40, { TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = colors.soft })
		end
	end,
}

local prices: { [number]: string } = {}
local function priceOf(item: Store.Item, target: any)
	if item.asset == 0 then
		return
	end
	if prices[item.asset] then
		target.Text = prices[item.asset]
		return
	end
	-- The client asks, so every player sees their own regional price.
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(item.asset, if item.kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		if ok and info and info.PriceInRobux then
			prices[item.asset] = `R$ {info.PriceInRobux}`
			if target.Parent then
				target.Text = prices[item.asset]
			end
		end
	end)
end

pages.store = {
	title = "Patrons of the Temple",
	note = function()
		return "Passes are yours to keep. Nothing here is random, and everything else can be earned by playing."
	end,
	fields = { "once" },
	draw = function()
		local shown = 0
		for order, item in Store.list do
			-- Items without a dashboard number only show up in Studio.
			local hidden = item.asset == 0 and not RunService:IsStudio()
			local used = item.once and State.profile.once[item.id]
			if hidden or used then
				continue
			end
			shown += 1
			local owned = State.passes[item.id]
			local row = card(order, 78)
			make("Frame", { Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(14, 16), BackgroundColor3 = item.color, Parent = row }, { Kit.corner(if item.kind == "pass" then 23 else 10), Kit.stroke(item.color:Lerp(colors.ink, 0.3)) })
			text(row, item.name, 20, 76, 8, 230, 24, { Font = Kit.bold })
			text(row, item.text, 15, 76, 32, 230, 40, { TextColor3 = colors.soft, TextYAlignment = Enum.TextYAlignment.Top })
			local buy = button(if owned then "Yours" else `R$ {item.robux}`, if owned then colors.off else colors.green, { Position = UDim2.new(1, -132, 0.5, -20), Size = UDim2.fromOffset(120, 40), Parent = row }, function()
				if owned then
					return
				elseif item.asset == 0 then
					Hud.toast("This one needs its number from the Creator Dashboard first. See shared/Store.", "bad")
				elseif item.kind == "pass" then
					MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, item.asset)
				else
					MarketplaceService:PromptProductPurchase(Players.LocalPlayer, item.asset)
				end
			end)
			if not owned then
				priceOf(item, buy)
			end
		end
		if shown == 0 then
			empty("Nothing for sale yet.")
		end
	end,
}

pages.settings = {
	title = "Settings",
	note = function()
		return "Hold E to pick or plant near you. Hold the left mouse button and drag to work many beds."
	end,
	fields = { "settings" },
	draw = function()
		for order, entry in { { "music", "Music" }, { "sound", "Sounds" }, { "effects", "Weather effects" } } do
			local on = State.profile.settings[entry[1]] ~= false
			local row = card(order, 56)
			text(row, entry[2], 20, 18, 8, 160, 40, { Font = Kit.bold })
			button(if on then "On" else "Off", if on then colors.green else colors.off, { Position = UDim2.new(1, -122, 0.5, -20), Parent = row }, function()
				State.act("setting", entry[1], not on)
			end)
		end
	end,
}

local queued = false
function Panels.redraw()
	local page = pages[current]
	if not page or not State.ready then
		return
	end
	ticking = {}
	Kit.clear(body)
	page.draw()
	note.Text = page.note()
	for _, update in ticking do
		update()
	end
end

-- Several changes often arrive together, so draw once for all of them.
local function later()
	if queued then
		return
	end
	queued = true
	task.defer(function()
		queued = false
		Panels.redraw()
	end)
end

function Panels.open(id: string)
	if id == current or not pages[id] then
		Panels.close()
		return
	end
	current = id
	chosenItems = {}
	heading.Text = pages[id].title
	window.Visible = true
	body.CanvasPosition = Vector2.zero
	Panels.redraw()
end

function Panels.close()
	current = ""
	window.Visible = false
	Kit.clear(body)
	ticking = {}
end

function Panels.isOpen(): boolean
	return current ~= ""
end

button("X", colors.red, { Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -52, 0, 10), Parent = window }, Panels.close)

function Panels.start()
	Hud.openPanel = Panels.open
	local watched: { [string]: { string } } = {}
	for id, page in pages do
		for _, field in page.fields do
			watched[field] = watched[field] or {}
			table.insert(watched[field], id)
		end
	end
	for field, ids in watched do
		State.on("changed:" .. field, function()
			if table.find(ids, current) then
				later()
			end
		end)
	end
	State.on("stock", function()
		if current == "seeds" or current == "gear" then
			later()
		end
	end)
	State.on("sky", function()
		if current == "altar" then
			later()
		end
	end)
	State.on("passes", function()
		if current == "store" or current == "temple" then
			later()
		end
	end)
	State.on("hatched", function(kind)
		Hud.toast(`A {Beasts.byId[kind].name} hatched!`, "good")
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			local page = pages[current]
			if page then
				note.Text = page.note()
				for _, update in ticking do
					update()
				end
			end
		end
	end)
end

return Panels
