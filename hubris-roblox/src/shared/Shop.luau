--!nocheck
-- Everything for sale. Looks only: nothing here changes a single number in a fight, and nothing is a gamble.
-- To take real Robux, make a developer product for each tier in the Creator Dashboard and put its number in `product`.
-- While a number is 0 the Robux button says "soon" and only laurels work.
local Data = require("./Data")
local Shop = {}
Shop.TIERS = {
	dye = { name = "Dye", robux = 150, laurels = 1500, product = 0 },
	skin = { name = "Skin", robux = 450, laurels = 4500, product = 0 },
	emote = { name = "Emote", robux = 80, laurels = 800, product = 0 },
	pose = { name = "Victory pose", robux = 120, laurels = 1200, product = 0 },
	fall = { name = "Takedown", robux = 250, laurels = 2500, product = 0 },
	title = { name = "Title" }, -- never sold, only earned on a season's track
}
Shop.SUPPORTER = { pass = 0, robux = 299, name = "Patron of the Arts", text = "A golden name in every match. Nothing else, and thank you." } -- the number of a game pass
-- Laurels are earned by playing. They are never sold.
Shop.EARN = { win = 60, loss = 30, first = 100 } -- first: the first win of the day, on top

-- A dye turns the colours of a champion's clothes: `turn` is how far round the colour wheel, in degrees; skin, wood and gold stay as they are.
local DYES = {
	hades = { { "Ashes and Embers", 110 }, { "Winter Court", -45, 0.5, 1.35 } },
	achilles = { { "Myrmidon Black", 215, 0.35, 0.6 }, { "Sea Nymph's Son", 175 } },
	poseidon = { { "Red Tide", 165 }, { "Deep Trench", 60 } },
	arthur = { { "Green Chapel", 260 }, { "Avalon", 60 } },
	wukong = { { "Jade Court", 150 }, { "Water Curtain", 215 } },
	thor = { { "Forge Light", 170 }, { "Bifrost", 80 } },
	loki = { { "Sly Violet", 130 }, { "Frost Kin", 75 } },
	bastet = { { "Rose of Bubastis", 130 }, { "Night Prowler", 60 } },
	zeus = { { "Black Cloud", 200, 0.7, 0.75 }, { "Dawn Storm", 110 } },
	medusa = { { "Coral Snake", 230 }, { "Blue Racer", 90 } },
	ra = { { "Night Barque", 200 }, { "Lapis Noon", 215, 0.8 } },
	merlin = { { "Autumn Druid", 165 }, { "Mistletoe", 270 } },
	persephone = { { "Pomegranate", 40, 1.15, 0.85 }, { "Bluebell", -80 } },
	quetzalcoatl = { { "Fire Plumes", 215 }, { "Violet Dawn", 110 } },
	hecate = { { "Green Flame", 215 }, { "Blood Moon", 90 } },
	arachne = { { "Golden Orb", 130 }, { "Silver Loom", 0, 0.12, 1.2 } },
}
-- A skin changes the outfit itself (src/shared/Skins, made by tools/gear.py) and the colour of the abilities.
Shop.SKINS = {
	hades = { "The Unseen King", { 1, 0.7, 0.3 }, "Forged by the Cyclopes: the helm that hides whoever wears it." },
	achilles = { "Lion of Phthia", { 1, 0.76, 0.4 }, "Homer calls Achilles a lion more than any other hero." },
	zeus = { "The White Bull", { 1, 0.9, 0.62 }, "How Europa met him: a white bull with flowers on its horns." },
	medusa = { "Pearl Gorgon", { 1, 0.62, 0.62 }, "Daughter of the sea gods Phorcys and Ceto." },
	wukong = { "Equal to Heaven", { 0.45, 0.7, 1 }, "The title he gave himself, on banners large enough for Heaven to read." },
	thor = { "The Goat Driver", { 0.55, 0.95, 0.7 }, "His chariot is drawn by the goats Tanngrisnir and Tanngnjostr." },
	persephone = { "Dread Queen", { 0.78, 0.42, 1 }, "What the Odyssey calls her, below." },
	quetzalcoatl = { "Morning Star", { 1, 0.94, 0.72 }, "He burned on the shore, and his heart rose as the morning star." },
	poseidon = { "Father of Horses", { 0.6, 0.96, 0.9 }, "Poseidon Hippios, who made the first horse and still drives them as waves." },
	arthur = { "Pendragon", { 1, 0.4, 0.34 }, "Geoffrey of Monmouth gives him a golden helmet carved with a dragon." },
	loki = { "Borrowed Feathers", { 1, 0.86, 0.55 }, "Freyja's falcon coat. He has promised to bring it back." },
	bastet = { "First Lioness", { 1, 0.72, 0.32 }, "Before she was a cat she was a lioness, and the Eye of the Sun." },
	ra = { "Dawn Scarab", { 0.35, 0.92, 0.95 }, "At sunrise he is Khepri, the beetle who rolls the sun up into the sky." },
	merlin = { "Man of the Woods", { 0.66, 1, 0.46 }, "The older Merlin, who left the court and lived among the deer." },
	hecate = { "Saffron Robe", { 0.45, 0.95, 0.9 }, "Hymns call her saffron-robed, holder of the keys of the whole world." },
	arachne = { "Weaver of Colophon", { 1, 0.5, 0.78 }, "Her father dyed wool purple. She wove it better than anyone alive." },
}
-- the last field: only to be had on a season's track
Shop.EMOTES = { { "cheer", "Cheer" }, { "twirl", "Twirl" }, { "bow", "Deep Bow" }, { "sway", "Sway" }, { "nod", "Nod", true }, { "flip", "Somersault", true }, { "float", "Float", true } }
Shop.POSES = { { "laurels", "Rain of Laurels" }, { "halo", "Halo" }, { "torches", "Ring of Torches", true }, { "thunder", "Thunderhead", true }, { "stars", "Among the Stars", true } }
Shop.FALLS = { { "obols", "Obols" }, { "petals", "Asphodel" }, { "doves", "Doves", true }, { "embers", "Embers", true }, { "stars", "Set in the Sky", true } }
Shop.TITLES = { { "torchbearer", "Torchbearer" }, { "contender", "Contender" }, { "mythmaker", "Mythmaker" }, { "unbowed", "Unbowed" }, { "oathbound", "Oathbound" }, { "storm", "Storm-touched" }, { "flame", "Keeper of the Flame" }, { "fates", "Favorite of the Fates" }, { "olympian", "Thirteenth Olympian" }, { "hubris", "Hubris Itself" } }
Shop.ITEMS, Shop.LIST = {}, {}
local function put(x) Shop.ITEMS[x.id] = x; table.insert(Shop.LIST, x) end
for _, h in Data.ORDER do
	local s = Shop.SKINS[h]
	if s then put({ id = "skin." .. h, tier = "skin", hero = h, name = s[1], col = s[2], text = s[3] }) end
	for i, d in DYES[h] do put({ id = `dye.{h}.{i}`, tier = "dye", hero = h, name = d[1], turn = d[2], sat = d[3] or 1, val = d[4] or 1 }) end
end
for _, k in { { "emote", Shop.EMOTES }, { "pose", Shop.POSES }, { "fall", Shop.FALLS } } do
	local kind = k[1]
	for _, e in k[2] do put({ id = `{kind}.{e[1]}`, tier = kind, [kind] = e[1], name = e[2], season = e[3] }) end
end
for _, e in Shop.TITLES do put({ id = "title." .. e[1], tier = "title", name = e[2], season = true }) end

-- A season's track: forty steps, one known reward on each, reached by playing. Whoever buys the track gets the paid rewards of every step they have already reached.
-- It stays open until the next one is put here (change `id`), and nothing on it is random. The free side holds all the laurels, so that laurels are never sold.
Shop.SEASON = { id = 1, name = "The First Torch", robux = 500, product = 0, step = 100, win = 100, loss = 60, first = 100, track = {} }
do
	local NIGHT = { achilles = true, arthur = true, wukong = true, ra = true, loki = true, zeus = true, persephone = true, quetzalcoatl = true }
	local dyes = {}
	for _, h in Data.ORDER do
		local x = if NIGHT[h] then { name = "Night Race", hue = 262, sat = 0.95, val = 0.8 } else { name = "Torch Race", hue = 18, sat = 1.1, val = 1.1 }
		x.id, x.tier, x.hero, x.turn, x.season = "dye." .. h .. ".s1", "dye", h, 0, true
		put(x)
		table.insert(dyes, { item = x.id })
	end
	local free = { { item = "title.torchbearer" }, { laurels = 200 }, { item = "emote.nod" }, { laurels = 200 }, { item = "title.contender" }, { laurels = 200 }, { item = "fall.doves" }, { laurels = 200 }, { laurels = 200 }, { item = "title.mythmaker" } }
	local big = { "title.unbowed", "emote.flip", "title.oathbound", "pose.torches", "title.storm", "fall.embers", "title.flame", "emote.float", "title.fates", "pose.thunder", "title.olympian", "fall.stars", "pose.stars", "title.hubris" }
	for i = 1, 40 do
		if i % 4 == 1 then Shop.SEASON.track[i] = table.remove(free, 1); Shop.SEASON.track[i].free = true
		elseif #big > 0 and (i % 2 == 0 and #big > (40 - i) * 0.35 or #dyes == 0) then Shop.SEASON.track[i] = { item = table.remove(big, 1) }
		else Shop.SEASON.track[i] = table.remove(dyes, 1) or { item = table.remove(big, 1) } end
	end
end
function Shop.step(points) return math.min(#Shop.SEASON.track, points // Shop.SEASON.step) end

local function hue(r, g, b)
	local hi, c = math.max(r, g, b), math.max(r, g, b) - math.min(r, g, b)
	if c < 0.04 then return nil, 0, hi end
	return (if hi == r then ((g - b) / c) % 6 elseif hi == g then (b - r) / c + 2 else (r - g) / c + 4) * 60, c / hi, hi
end
function Shop.turned(item, r, g, b) -- any colour (0 to 1 each), moved along the wheel as this dye does
	local h, s, hi = hue(r, g, b)
	if not h then return r, g, b end
	h = if item.hue then (item.hue + ((h + 180) % 360 - 180) * 0.1) % 360 / 60 else (h + item.turn) % 360 / 60
	s = math.min(1, s * item.sat)
	hi = math.min(1, hi * item.val)
	local c = hi * s
	local x = c * (1 - math.abs(h % 2 - 1))
	local m = hi - c
	local k = h // 1
	local R, G, B = c, 0, x
	if k == 0 then R, G, B = c, x, 0 elseif k == 1 then R, G, B = x, c, 0 elseif k == 2 then R, G, B = 0, c, x elseif k == 3 then R, G, B = 0, x, c elseif k == 4 then R, G, B = x, 0, c end
	return R + m, G + m, B + m
end
function Shop.dyed(item, r, g, b) -- a champion's paint in this dye: skin, hair, wood and gold keep theirs
	local h, s = hue(r, g, b)
	if not h or h > 8 and h < 42 and s < 0.72 and s > 0.15 or h >= 30 and h < 58 and s >= 0.55 then return r, g, b end
	return Shop.turned(item, r, g, b)
end
return Shop
