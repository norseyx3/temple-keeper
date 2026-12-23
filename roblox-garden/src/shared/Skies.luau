--!strict
-- What the sky can do. "Blessings" are called down by offering crops at the altar.
-- The others just happen.

export type Sky = {
	id: string,
	name: string,
	god: string?, -- set for blessings
	seconds: number,
	mutation: string?,
	chance: number, -- chance per fruit, every Skies.PULSE seconds, to gain the mutation
	growth: number, -- extra growing speed, 1 = twice as fast
	weight: number, -- how often it turns up by itself
	text: string,
	color: Color3,
}

local rgb = Color3.fromRGB

local list: { Sky } = {
	{ id = "rain", name = "Rain", seconds = 120, mutation = "dew", chance = 0.10, growth = 0.5, weight = 6, text = "Rain. Crops grow faster and some come up Dewkissed.", color = rgb(130, 170, 210) },
	{ id = "frost", name = "Boreas's Breath", seconds = 100, mutation = "frost", chance = 0.07, growth = 0, weight = 3, text = "The north wind is here. Crops may turn Frostbitten.", color = rgb(196, 230, 250) },
	{ id = "zeus", name = "Storm of Zeus", god = "Zeus", seconds = 150, mutation = "storm", chance = 0.035, growth = 0.5, weight = 0, text = "Zeus is pleased. Lightning is looking for your crops.", color = rgb(110, 160, 250) },
	{ id = "poseidon", name = "Tide of Poseidon", god = "Poseidon", seconds = 150, mutation = "tide", chance = 0.06, growth = 0.5, weight = 0, text = "Poseidon sends sea mist over the gardens.", color = rgb(54, 176, 190) },
	{ id = "demeter", name = "Bounty of Demeter", god = "Demeter", seconds = 180, chance = 0, growth = 3, weight = 0, text = "Demeter smiles. Everything grows four times as fast.", color = rgb(150, 206, 96) },
	{ id = "apollo", name = "Apollo's Noon", god = "Apollo", seconds = 150, mutation = "sun", chance = 0.055, growth = 0.25, weight = 0, text = "Apollo holds the sun still. Crops soak it up.", color = rgb(255, 190, 80) },
	{ id = "hades", name = "Dusk of Hades", god = "Hades", seconds = 150, mutation = "shade", chance = 0.05, growth = 0, weight = 0, text = "The light goes thin. Hades is taking an interest.", color = rgb(130, 96, 180) },
	{ id = "aphrodite", name = "Aphrodite's Hour", god = "Aphrodite", seconds = 150, mutation = "love", chance = 0.08, growth = 0.25, weight = 0, text = "Rose petals are falling. Nobody planted roses.", color = rgb(255, 150, 180) },
}

local byId: { [string]: Sky } = {}
local gods: { Sky } = {}
for _, sky in list do
	byId[sky.id] = sky
	if sky.god then
		table.insert(gods, sky)
	end
end

return {
	list = list,
	byId = byId,
	gods = gods,
	PULSE = 10, -- seconds between mutation rolls
	DAY = 480, -- seconds in a full day and night
	NIGHT = 150, -- how many of those are night
	NIGHT_MUTATION = "moon",
	NIGHT_CHANCE = 0.02,
	GAP = { 240, 420 }, -- quiet time between natural weathers
	FAVOUR = 100, -- offerings needed to call a blessing
}
