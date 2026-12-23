--!strict
-- Mutations multiply what a crop is worth. They add up: a x2 and a x8 together make x9.

export type Mutation = {
	id: string,
	name: string,
	mult: number,
	color: Color3,
	from: string, -- shown in the codex
	quality: boolean?, -- rolled when the fruit starts growing; a fruit has at most one
	chance: number?, -- chance for quality mutations
}

local rgb = Color3.fromRGB

local list: { Mutation } = {
	{ id = "gilded", name = "Gilded", mult = 10, color = rgb(255, 204, 72), from = "Luck, 1 in 100 fruits", quality = true, chance = 0.01 },
	{ id = "iris", name = "Iris-touched", mult = 40, color = rgb(255, 128, 220), from = "Luck, 1 in 1,000 fruits", quality = true, chance = 0.001 },
	{ id = "dew", name = "Dewkissed", mult = 2, color = rgb(130, 196, 240), from = "Rain" },
	{ id = "moon", name = "Moonlit", mult = 2.5, color = rgb(206, 214, 255), from = "Night, by Artemis" },
	{ id = "frost", name = "Frostbitten", mult = 4, color = rgb(190, 236, 255), from = "Boreas's cold snap" },
	{ id = "love", name = "Lovestruck", mult = 6, color = rgb(255, 132, 168), from = "Aphrodite's blessing" },
	{ id = "tide", name = "Tidesung", mult = 8, color = rgb(54, 176, 190), from = "Poseidon's blessing" },
	{ id = "sun", name = "Sunblessed", mult = 9, color = rgb(255, 176, 56), from = "Apollo's blessing" },
	{ id = "shade", name = "Shadebound", mult = 10, color = rgb(120, 84, 176), from = "Hades's blessing" },
	{ id = "storm", name = "Stormcharged", mult = 14, color = rgb(120, 190, 255), from = "Struck by Zeus's lightning" },
}

local byId: { [string]: Mutation } = {}
for _, mutation in list do
	byId[mutation.id] = mutation
end

return { list = list, byId = byId }
