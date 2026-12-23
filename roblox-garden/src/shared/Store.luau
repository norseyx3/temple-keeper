--!strict
-- Things sold for Robux.
--
-- HOW TO SWITCH THESE ON: create each pass and developer product on the Creator
-- Dashboard, then paste its number into "asset" below. While asset is 0 the item stays
-- hidden in the live game. In Studio the shop shows everything, so you can see it.
--
-- House rules, from Roblox's paid random items policy: nothing here is random, and
-- drachmae, Faith, eggs, luck and shop restocks are not for sale. A paid restock would
-- count as a paid random item.

export type Item = {
	id: string,
	kind: string, -- "pass" is bought once and kept, "product" can be bought again and again
	asset: number,
	robux: number, -- suggested price; the real one is set on the dashboard
	name: string,
	text: string,
	color: Color3,
	once: boolean?, -- a product that each player can only buy one time
	-- what a pass gives
	bag: number?,
	acolytes: number?,
	speed: number?,
	sell: number?,
	anywhere: boolean?,
	gate: boolean?,
	-- what a product gives
	seeds: { [string]: number }?,
	gear: { [string]: number }?,
	sky: string?,
	hurry: number?,
}

local rgb = Color3.fromRGB

local list: { Item } = {
	{ id = "sandals", kind = "pass", asset = 0, robux = 149, name = "Sandals of Hermes", text = "Walk faster and sell your bag from anywhere on the island.", color = rgb(222, 168, 66), speed = 8, anywhere = true },
	{ id = "helpers", kind = "pass", asset = 0, robux = 249, name = "Two Extra Acolytes", text = "Two more Acolytes, on top of the ones you hire.", color = rgb(236, 232, 220), acolytes = 2 },
	{ id = "bigbag", kind = "pass", asset = 0, robux = 99, name = "Amalthea's Horn", text = "The horn of plenty. Your bag holds 100 more crops.", color = rgb(196, 134, 98), bag = 100 },
	{ id = "patron", kind = "pass", asset = 0, robux = 399, name = "Patron of the Temple", text = "Crops sell for 20% more, and your garden gets a golden gate.", color = rgb(255, 206, 82), sell = 0.2, gate = true },

	{ id = "starter", kind = "product", asset = 0, robux = 49, name = "Pilgrim's Basket", text = "8 Hyacinth, 3 Grapes, 1 Fig, 10 Amphorae and a Bronze Fountain. One per player.", color = rgb(120, 204, 128), once = true, seeds = { hyacinth = 8, grape = 3, fig = 1 }, gear = { amphora = 10, bronze = 1 } },
	{ id = "bounty", kind = "product", asset = 0, robux = 79, name = "Call Demeter", text = "Demeter's Bounty for the whole island: everything grows four times as fast for 3 minutes.", color = rgb(150, 206, 96), sky = "demeter" },
	{ id = "hour", kind = "product", asset = 0, robux = 59, name = "Chronos Nods Off", text = "Your garden skips ahead one hour.", color = rgb(150, 150, 220), hurry = 3600 },
	{ id = "seedpome", kind = "product", asset = 0, robux = 69, name = "3 Pomegranate Seeds", text = "Three seeds, whatever the stall has in stock.", color = rgb(204, 50, 62), seeds = { pomegranate = 3 } },
	{ id = "seedlotus", kind = "product", asset = 0, robux = 149, name = "2 Lotus Seeds", text = "Two seeds, whatever the stall has in stock.", color = rgb(250, 156, 196), seeds = { lotus = 2 } },
	{ id = "seedmoly", kind = "product", asset = 0, robux = 299, name = "1 Moly Seed", text = "One seed, whatever the stall has in stock.", color = rgb(180, 240, 255), seeds = { moly = 1 } },
	{ id = "seedapple", kind = "product", asset = 0, robux = 699, name = "1 Golden Apple Seed", text = "One seed, whatever the stall has in stock.", color = rgb(255, 206, 62), seeds = { goldenapple = 1 } },
}

local byId: { [string]: Item } = {}
local byAsset: { [number]: Item } = {}
for _, item in list do
	byId[item.id] = item
	if item.kind == "product" and item.asset ~= 0 then
		byAsset[item.asset] = item
	end
end

return { list = list, byId = byId, byAsset = byAsset }
