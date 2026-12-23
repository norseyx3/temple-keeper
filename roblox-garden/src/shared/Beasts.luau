--!strict
-- Sacred beasts and the eggs they hatch from. Eggs cost Faith, never real money.
--
-- perk    what it does; see server/Perks for how each one works
-- power   strength at level 1
-- grow    added for every level after that

export type Beast = {
	id: string,
	name: string,
	tier: number,
	perk: string,
	power: number,
	grow: number,
	text: string, -- %s is replaced with the current strength
	percent: boolean,
	color: Color3,
	accent: Color3,
	shape: string,
}

export type Egg = {
	id: string,
	name: string,
	faith: number,
	seconds: number,
	color: Color3,
	odds: { { any } }, -- { beast id, weight }
}

local rgb = Color3.fromRGB

local list: { Beast } = {
	{ id = "bee", name = "Bee of Aristaeus", tier = 1, perk = "growth", power = 0.08, grow = 0.01, percent = true, text = "Your garden grows %s faster.", color = rgb(246, 196, 72), accent = rgb(66, 50, 40), shape = "bug" },
	{ id = "tortoise", name = "Tortoise of Hermes", tier = 1, perk = "sell", power = 0.03, grow = 0.005, percent = true, text = "Crops sell for %s more.", color = rgb(122, 150, 88), accent = rgb(92, 76, 56), shape = "shell" },
	{ id = "owl", name = "Owl of Athena", tier = 1, perk = "faith", power = 0.1, grow = 0.015, percent = true, text = "Offerings give %s more Faith.", color = rgb(178, 152, 124), accent = rgb(250, 220, 130), shape = "bird" },
	{ id = "dove", name = "Dove of Aphrodite", tier = 2, perk = "love", power = 0.004, grow = 0.0006, percent = true, text = "%s chance every 10 seconds to make a fruit Lovestruck.", color = rgb(250, 240, 244), accent = rgb(255, 150, 176), shape = "bird" },
	{ id = "hippocamp", name = "Hippocamp Foal", tier = 2, perk = "tide", power = 0.003, grow = 0.0005, percent = true, text = "%s chance every 10 seconds to make a fruit Tidesung.", color = rgb(74, 178, 186), accent = rgb(180, 236, 226), shape = "horse" },
	{ id = "hind", name = "Ceryneian Hind", tier = 2, perk = "keep", power = 0.05, grow = 0.007, percent = true, text = "%s chance to get your seed back from single-harvest crops.", color = rgb(204, 150, 96), accent = rgb(255, 212, 92), shape = "horse" },
	{ id = "cerberus", name = "Cerberus Pup", tier = 3, perk = "shade", power = 0.004, grow = 0.0007, percent = true, text = "%s chance every 10 seconds to make a fruit Shadebound.", color = rgb(70, 60, 78), accent = rgb(232, 88, 66), shape = "hound" },
	{ id = "pegasus", name = "Pegasus Foal", tier = 3, perk = "speed", power = 4, grow = 0.5, percent = false, text = "You walk %s faster.", color = rgb(246, 246, 252), accent = rgb(170, 200, 250), shape = "winged" },
	{ id = "ram", name = "Golden Ram", tier = 4, perk = "gild", power = 0.5, grow = 0.08, percent = true, text = "Fruits are %s more likely to come up Gilded or Iris-touched.", color = rgb(255, 206, 82), accent = rgb(150, 110, 60), shape = "hound" },
	{ id = "phoenix", name = "Phoenix Chick", tier = 5, perk = "storm", power = 0.004, grow = 0.0008, percent = true, text = "%s chance every 10 seconds to make a fruit Stormcharged.", color = rgb(255, 122, 46), accent = rgb(255, 220, 90), shape = "bird" },
}

local eggs: { Egg } = {
	{ id = "clay", name = "Clay Egg", faith = 40, seconds = 120, color = rgb(196, 134, 98), odds = { { "bee", 38 }, { "tortoise", 30 }, { "owl", 24 }, { "dove", 8 } } },
	{ id = "marble", name = "Marble Egg", faith = 250, seconds = 600, color = rgb(232, 230, 238), odds = { { "owl", 25 }, { "dove", 27 }, { "hippocamp", 24 }, { "hind", 18 }, { "cerberus", 6 } } },
	{ id = "star", name = "Starry Egg", faith = 1500, seconds = 1800, color = rgb(80, 84, 170), odds = { { "hippocamp", 26 }, { "hind", 24 }, { "cerberus", 22 }, { "pegasus", 18 }, { "ram", 8 }, { "phoenix", 2 } } },
}

local byId: { [string]: Beast } = {}
for _, beast in list do
	byId[beast.id] = beast
end
local eggById: { [string]: Egg } = {}
for _, egg in eggs do
	eggById[egg.id] = egg
end

return {
	list = list,
	byId = byId,
	eggs = eggs,
	eggById = eggById,
	MAX_OUT = 3,
	MAX_OWNED = 30,
	MAX_EGGS = 3,
	MAX_LEVEL = 20,
	LEVEL_SECONDS = 300, -- level 2 takes this long in the garden, level 3 twice as long, ...
}
