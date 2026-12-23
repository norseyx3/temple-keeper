--!strict
-- Tools from Hephaestus's forge.

export type Gear = {
	id: string,
	name: string,
	cost: number,
	stock: number,
	amount: { number },
	text: string,
	skip: number?, -- amphora: seconds of growth skipped
	reach: number?, -- fountain: how many beds away it still waters
	speed: number?, -- fountain: extra growing speed
	size: number?, -- fountain: extra size for fruit that starts growing near it
	seconds: number?, -- fountain: how long it runs
}

local list: { Gear } = {
	{ id = "amphora", name = "Amphora of Water", cost = 150, stock = 1, amount = { 4, 10 }, skip = 60, text = "Pour it on one bed to skip a minute of growing." },
	{ id = "nectar", name = "Jar of Nectar", cost = 12000, stock = 0.5, amount = { 1, 4 }, skip = 600, text = "Pour it on one bed to skip ten minutes of growing." },
	{ id = "bronze", name = "Bronze Fountain", cost = 2500, stock = 0.8, amount = { 1, 3 }, reach = 1, speed = 0.75, size = 0.1, seconds = 300, text = "Runs for 5 minutes. Beds next to it grow faster and bigger." },
	{ id = "silver", name = "Silver Fountain", cost = 60000, stock = 0.4, amount = { 1, 2 }, reach = 2, speed = 1, size = 0.2, seconds = 420, text = "Runs for 7 minutes and reaches two beds away." },
	{ id = "gold", name = "Golden Fountain", cost = 1500000, stock = 0.12, amount = { 1, 1 }, reach = 3, speed = 1.5, size = 0.35, seconds = 600, text = "Runs for 10 minutes and reaches three beds away." },
}

local byId: { [string]: Gear } = {}
for _, gear in list do
	byId[gear.id] = gear
end

return { list = list, byId = byId }
