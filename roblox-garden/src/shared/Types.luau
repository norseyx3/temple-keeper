--!strict
-- Shapes of the data that both sides pass around. No code runs here.

export type Fruit = {
	b: number, -- when it started growing (server time, seconds)
	r: number, -- when it is ripe
	s: number, -- size, 1 = ordinary
	m: { string }, -- mutation ids
}

export type Plant = {
	c: string, -- crop id
	b: number, -- when it was planted
	r: number, -- when the plant itself is fully grown
	f: { Fruit },
}

export type Item = {
	id: number,
	c: string,
	s: number,
	m: { string },
	fav: boolean?,
}

export type Beast = {
	id: number,
	k: string, -- beast kind
	xp: number, -- seconds spent out in the garden
	out: boolean,
}

export type Egg = {
	id: number,
	k: string, -- egg kind
	r: number, -- when it hatches
}

export type OrderLine = { c: string, n: number, have: number }

export type Order = {
	id: number,
	who: string,
	lines: { OrderLine },
	coins: number,
	faith: number,
	mut: string?, -- every crop must carry this mutation
}

-- What the player has already bought since the last restock.
export type Bought = { slot: number, seeds: { [string]: number }, gear: { [string]: number } }

export type Fountain = { k: string, cell: number, ends: number }

export type Profile = {
	version: number,
	coins: number,
	faith: number,
	seeds: { [string]: number },
	gear: { [string]: number },
	bag: { Item },
	plants: { [string]: Plant }, -- key is the bed number as text
	rows: number,
	bagSize: number,
	acolytes: number,
	beasts: { Beast },
	eggs: { Egg },
	orders: { Order },
	ordersAt: number,
	nextId: number,
	found: { [string]: number }, -- codex: crop id -> best value ever harvested
	foundMut: { [string]: boolean },
	stats: { [string]: number },
	step: number, -- tutorial step
	bought: Bought,
	fountains: { Fountain },
	receipts: { string }, -- Robux purchases already handed over
	once: { [string]: boolean }, -- one-time offers already used
	settings: { [string]: boolean },
}

return nil
