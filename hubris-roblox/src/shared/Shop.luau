--!nocheck
-- Everything for sale. Looks only: nothing here changes a single number in a fight, and nothing is a gamble.
-- To take real Robux, make a developer product for each tier in the Creator Dashboard and put its number in `product`.
-- While a number is 0 the Robux button says "soon" and only laurels work.
local Data = require("./Data")
local Shop = {}
Shop.TIERS = {
	dye = { name = "Dye", robux = 150, laurels = 1500, product = 0 },
	emote = { name = "Emote", robux = 80, laurels = 800, product = 0 },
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
Shop.EMOTES = { { "cheer", "Cheer" }, { "twirl", "Twirl" }, { "bow", "Deep Bow" }, { "sway", "Sway" } }
Shop.ITEMS, Shop.LIST = {}, {}
local function put(x) Shop.ITEMS[x.id] = x; table.insert(Shop.LIST, x) end
for _, h in Data.ORDER do
	for i, d in DYES[h] do put({ id = `dye.{h}.{i}`, tier = "dye", hero = h, name = d[1], turn = d[2], sat = d[3] or 1, val = d[4] or 1 }) end
end
for _, e in Shop.EMOTES do put({ id = "emote." .. e[1], tier = "emote", emote = e[1], name = e[2] }) end

local function hue(r, g, b)
	local hi, c = math.max(r, g, b), math.max(r, g, b) - math.min(r, g, b)
	if c < 0.04 then return nil, 0, hi end
	return (if hi == r then ((g - b) / c) % 6 elseif hi == g then (b - r) / c + 2 else (r - g) / c + 4) * 60, c / hi, hi
end
function Shop.turned(item, r, g, b) -- any colour (0 to 1 each), moved along the wheel as this dye does
	local h, s, hi = hue(r, g, b)
	if not h then return r, g, b end
	h = (h + item.turn) % 360 / 60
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
