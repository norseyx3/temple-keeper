--!strict
-- Every crop in the game. Change numbers here to rebalance.
--
-- cost    price of one seed at Demeter's stall
-- value   what one ordinary harvest sells for
-- grow    seconds until the plant is grown
-- regrow  seconds for each new fruit. Leave it out for crops you pull up once.
-- fruits  how many fruits hang on the plant at once
-- stock   chance (0-1) that the stall has it after a restock
-- amount  how many the stall gets when it does
-- look    how the client draws it (see client/PlantBuilder)

export type Look = {
	kind: string,
	leaf: Color3,
	stem: Color3,
	fruit: Color3,
	accent: Color3?,
	height: number,
	glow: boolean?,
}

export type Crop = {
	id: string,
	name: string,
	tier: number,
	cost: number,
	value: number,
	grow: number,
	regrow: number?,
	fruits: number,
	stock: number,
	amount: { number },
	lore: string,
	look: Look,
}

local rgb = Color3.fromRGB

local list: { Crop } = {
	{
		id = "barley", name = "Barley", tier = 1, cost = 10, value = 16, grow = 15, fruits = 1,
		stock = 1, amount = { 12, 24 },
		lore = "Demeter's first gift to mortals.",
		look = { kind = "stalk", leaf = rgb(160, 176, 84), stem = rgb(186, 170, 92), fruit = rgb(232, 200, 104), height = 3 },
	},
	{
		id = "crocus", name = "Crocus", tier = 1, cost = 30, value = 50, grow = 40, fruits = 1,
		stock = 1, amount = { 8, 16 },
		lore = "Crocus was a friend of Hermes. The flower kept his name.",
		look = { kind = "flower", leaf = rgb(92, 150, 84), stem = rgb(104, 160, 92), fruit = rgb(150, 104, 214), accent = rgb(255, 170, 60), height = 2 },
	},
	{
		id = "olive", name = "Olive", tier = 1, cost = 90, value = 20, grow = 60, regrow = 45, fruits = 4,
		stock = 1, amount = { 3, 6 },
		lore = "Athena won a whole city with one of these trees.",
		look = { kind = "tree", leaf = rgb(134, 154, 104), stem = rgb(126, 104, 82), fruit = rgb(92, 116, 48), height = 5 },
	},
	{
		id = "hyacinth", name = "Hyacinth", tier = 2, cost = 220, value = 380, grow = 90, fruits = 1,
		stock = 0.9, amount = { 4, 9 },
		lore = "Apollo raised it in memory of Hyacinthus, whom he loved.",
		look = { kind = "spire", leaf = rgb(82, 146, 92), stem = rgb(96, 156, 96), fruit = rgb(112, 122, 236), accent = rgb(196, 150, 246), height = 3 },
	},
	{
		id = "grape", name = "Grapes", tier = 2, cost = 600, value = 78, grow = 120, regrow = 60, fruits = 5,
		stock = 0.8, amount = { 2, 5 },
		lore = "Dionysus will want to know what you plan to do with them.",
		look = { kind = "vine", leaf = rgb(104, 158, 74), stem = rgb(122, 92, 66), fruit = rgb(116, 54, 140), height = 4 },
	},
	{
		id = "narcissus", name = "Narcissus", tier = 2, cost = 900, value = 1600, grow = 150, fruits = 1,
		stock = 0.7, amount = { 3, 6 },
		lore = "Looks best next to water. It knows.",
		look = { kind = "flower", leaf = rgb(86, 152, 100), stem = rgb(98, 164, 104), fruit = rgb(255, 246, 214), accent = rgb(255, 184, 42), height = 2.6 },
	},
	{
		id = "fig", name = "Fig", tier = 3, cost = 3000, value = 330, grow = 210, regrow = 80, fruits = 5,
		stock = 0.55, amount = { 1, 4 },
		lore = "Demeter gave the first fig tree to a man who let her in for the night.",
		look = { kind = "tree", leaf = rgb(82, 136, 76), stem = rgb(142, 126, 110), fruit = rgb(108, 60, 98), height = 5.5 },
	},
	{
		id = "laurel", name = "Laurel", tier = 3, cost = 5500, value = 10200, grow = 260, fruits = 1,
		stock = 0.5, amount = { 2, 4 },
		lore = "Daphne chose this over Apollo. Handle it politely.",
		look = { kind = "wreath", leaf = rgb(70, 132, 72), stem = rgb(116, 96, 70), fruit = rgb(112, 170, 84), accent = rgb(242, 206, 108), height = 3.4 },
	},
	{
		id = "pomegranate", name = "Pomegranate", tier = 3, cost = 14000, value = 1450, grow = 330, regrow = 100, fruits = 5,
		stock = 0.38, amount = { 1, 3 },
		lore = "Eat six seeds and stay for the winter.",
		look = { kind = "tree", leaf = rgb(76, 128, 70), stem = rgb(128, 98, 76), fruit = rgb(204, 50, 62), accent = rgb(248, 190, 84), height = 5.5 },
	},
	{
		id = "asphodel", name = "Asphodel", tier = 4, cost = 32000, value = 62000, grow = 420, fruits = 1,
		stock = 0.28, amount = { 1, 3 },
		lore = "It covers the meadows where ordinary shades walk.",
		look = { kind = "spire", leaf = rgb(124, 150, 140), stem = rgb(142, 164, 152), fruit = rgb(238, 236, 248), accent = rgb(180, 190, 226), height = 4.2, glow = true },
	},
	{
		id = "lotus", name = "Lotus", tier = 4, cost = 85000, value = 8200, grow = 480, regrow = 120, fruits = 4,
		stock = 0.2, amount = { 1, 2 },
		lore = "One bite and you will forget you were ever going home.",
		look = { kind = "lotus", leaf = rgb(62, 140, 116), stem = rgb(70, 146, 120), fruit = rgb(250, 156, 196), accent = rgb(255, 224, 120), height = 2 },
	},
	{
		id = "mandrake", name = "Mandrake", tier = 4, cost = 190000, value = 385000, grow = 600, fruits = 1,
		stock = 0.15, amount = { 1, 2 },
		lore = "Circe's favourite root. Cover your ears.",
		look = { kind = "root", leaf = rgb(66, 118, 70), stem = rgb(172, 132, 94), fruit = rgb(196, 154, 110), accent = rgb(140, 92, 190), height = 2.6 },
	},
	{
		id = "moly", name = "Moly", tier = 5, cost = 480000, value = 41000, grow = 720, regrow = 140, fruits = 5,
		stock = 0.09, amount = { 1, 2 },
		lore = "Black root, milk-white flower. Hermes hands it out to heroes.",
		look = { kind = "bush", leaf = rgb(58, 96, 74), stem = rgb(40, 38, 48), fruit = rgb(250, 250, 255), accent = rgb(180, 240, 255), height = 3.4, glow = true },
	},
	{
		id = "dragonteeth", name = "Dragon's Teeth", tier = 5, cost = 1200000, value = 2600000, grow = 900, fruits = 1,
		stock = 0.06, amount = { 1, 1 },
		lore = "Cadmus sowed these and an army came up.",
		look = { kind = "teeth", leaf = rgb(108, 128, 88), stem = rgb(96, 82, 74), fruit = rgb(240, 230, 204), accent = rgb(200, 64, 48), height = 3 },
	},
	{
		id = "goldenapple", name = "Golden Apple", tier = 6, cost = 5000000, value = 390000, grow = 1200, regrow = 180, fruits = 6,
		stock = 0.03, amount = { 1, 1 },
		lore = "From Hera's garden in the far west. A dragon used to guard it.",
		look = { kind = "tree", leaf = rgb(98, 158, 92), stem = rgb(150, 122, 82), fruit = rgb(255, 206, 62), accent = rgb(255, 240, 160), height = 7, glow = true },
	},
	{
		id = "ambrosia", name = "Ambrosia", tier = 6, cost = 25000000, value = 1900000, grow = 1800, regrow = 240, fruits = 6,
		stock = 0.012, amount = { 1, 1 },
		lore = "What the gods eat. They will notice it is missing.",
		look = { kind = "bush", leaf = rgb(236, 214, 150), stem = rgb(214, 180, 108), fruit = rgb(255, 150, 190), accent = rgb(255, 250, 210), height = 4.6, glow = true },
	},
}

local byId: { [string]: Crop } = {}
for _, crop in list do
	byId[crop.id] = crop
end

local tierNames = { "Common", "Fine", "Rare", "Sacred", "Legendary", "Divine" }
local tierColors = {
	rgb(188, 196, 190), rgb(120, 204, 128), rgb(98, 168, 246),
	rgb(188, 126, 246), rgb(255, 168, 66), rgb(255, 118, 164),
}

return {
	list = list,
	byId = byId,
	tierNames = tierNames,
	tierColors = tierColors,
}
