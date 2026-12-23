class_name Data
## Every number and line of text about crops, gods, items and seasons. No game logic here,
## so balance changes only touch this file.

const SEASONS := ["spring", "summer", "autumn", "winter"]
const SEASON_NAMES := ["Spring", "Summer", "Autumn", "Winter"]
const SEASON_DAYS := 8
const WAKE := 6 * 60          # minutes after midnight
const FAINT := 26 * 60        # 2 in the morning
const SECONDS_PER_MINUTE := 0.42
const MAX_ENERGY := 100
const SLOTS := 30
const HOTBAR := 10
const STACK := 99

## days: nights of watered growth. regrow: nights until it can be picked again (0 = once).
## where: "farm" or "under". seed: price of a seed. price: what Hermes pays.
const CROPS := {
	"barley": {"name": "Barley", "seasons": [0, 1, 2], "days": 3, "regrow": 0, "seed": 8, "price": 20, "where": "farm", "kind": "grain",
		"myth": "Demeter's own grain, drunk at her mysteries in Eleusis."},
	"hyacinth": {"name": "Hyacinth", "seasons": [0], "days": 4, "regrow": 0, "seed": 18, "price": 46, "where": "farm", "kind": "flower",
		"myth": "Grew where the prince Hyacinthus fell. Apollo loved him, and still does."},
	"narcissus": {"name": "Narcissus", "seasons": [0], "days": 5, "regrow": 0, "seed": 24, "price": 58, "where": "farm", "kind": "flower",
		"rule": "Better quality within 2 tiles of water, where it can see itself.",
		"myth": "Still looking."},
	"anemone": {"name": "Anemone", "seasons": [0, 1], "days": 3, "regrow": 0, "seed": 14, "price": 40, "where": "farm", "kind": "flower",
		"rule": "Falls to the wind if left ripe for 2 nights.",
		"myth": "Adonis's flower. The wind that opens it also takes it."},
	"moly": {"name": "Moly", "seasons": [0, 1, 2], "days": 6, "regrow": 0, "seed": 60, "price": 150, "where": "farm", "kind": "flower",
		"rule": "Mortals find it hard to pull up: harvesting costs 12 energy.",
		"myth": "Black root, milk-white flower. Hermes gave it to Odysseus against Circe."},
	"grapes": {"name": "Grapes", "seasons": [1, 2], "days": 5, "regrow": 2, "seed": 45, "price": 38, "where": "farm", "kind": "vine",
		"rule": "Will not grow beside a cabbage.",
		"myth": "Dionysus taught the vine to Icarius, and it went badly for Icarius."},
	"heliotrope": {"name": "Heliotrope", "seasons": [1], "days": 5, "regrow": 0, "seed": 30, "price": 80, "where": "farm", "kind": "flower",
		"rule": "Grows twice as fast on a day of heat.",
		"myth": "Clytie watched the sun cross the sky until she took root."},
	"gourd": {"name": "Hydra Gourd", "seasons": [1], "days": 4, "regrow": 2, "seed": 50, "price": 22, "where": "farm", "kind": "gourd",
		"rule": "Cut a head and more grow: each picking gives one more, up to 5.",
		"myth": "Heracles used fire. You only need a sickle and a big basket."},
	"cabbage": {"name": "Lycurgus Cabbage", "seasons": [2], "days": 4, "regrow": 0, "seed": 20, "price": 54, "where": "farm", "kind": "leaf",
		"rule": "Grapes beside it stop growing.",
		"myth": "Sprang from the tears of King Lycurgus, bound with vines by Dionysus."},
	"saffron": {"name": "Saffron Crocus", "seasons": [2], "days": 4, "regrow": 0, "seed": 32, "price": 82, "where": "farm", "kind": "flower",
		"myth": "Krokos was Hermes's friend, until a discus throw went wide."},
	"pomegranate": {"name": "Pomegranate", "seasons": [2], "days": 5, "regrow": 2, "seed": 70, "price": 60, "where": "farm", "kind": "fruit",
		"myth": "Six seeds, and half the year is winter."},
	"teeth": {"name": "Dragon's Teeth", "seasons": [0, 1, 2], "days": 4, "regrow": 0, "seed": 120, "price": 0, "where": "farm", "kind": "teeth",
		"rule": "Grows a Sown Man who waters 10 crops each morning for 6 days. Two of them may quarrel.",
		"myth": "Cadmus sowed them at Thebes and an army came up."},
	"asphodel": {"name": "Asphodel", "seasons": [0, 1, 2, 3], "days": 3, "regrow": 0, "seed": 12, "price": 34, "where": "under", "kind": "flower",
		"myth": "The meadows of the ordinary dead are full of it."},
	"mint": {"name": "Mint", "seasons": [0, 1, 2, 3], "days": 3, "regrow": 2, "seed": 25, "price": 18, "where": "under", "kind": "leaf",
		"rule": "Spreads by itself to empty tilled soil beside it.",
		"myth": "Minthe was a nymph of the Cocytus. Persephone stepped on her."},
	"poppy": {"name": "Lethe Poppy", "seasons": [0, 1, 2, 3], "days": 4, "regrow": 0, "seed": 34, "price": 88, "where": "under", "kind": "flower",
		"myth": "Grows by the cave of Hypnos. You were going to say something."},
	"nightshade": {"name": "Nightshade", "seasons": [0, 1, 2, 3], "days": 5, "regrow": 2, "seed": 55, "price": 56, "where": "under", "kind": "fruit",
		"rule": "Can only be picked after 18:00.",
		"myth": "Hecate gathers it after dark, so you must too."},
	"mandrake": {"name": "Mandrake", "seasons": [0, 1, 2, 3], "days": 6, "regrow": 0, "seed": 90, "price": 230, "where": "under", "kind": "root",
		"rule": "Screams when pulled: costs 20 energy.",
		"myth": "Circe's root. Wise people tie a dog to it. We don't do that here."},
}

const TOOLS := {
	"hoe": {"name": "Hoe", "energy": 2, "text": "Tills grass into soil. Hold and drag to paint a field."},
	"jug": {"name": "Water Jug", "energy": 1, "text": "Waters soil. Fill it at the river or the well."},
	"sickle": {"name": "Sickle", "energy": 1, "text": "Cuts weeds and harvests ripe crops."},
	"axe": {"name": "Axe", "energy": 3, "text": "Fells trees for wood."},
	"pick": {"name": "Pick", "energy": 3, "text": "Breaks rocks. Turns tilled soil back to grass."},
}

const GOODS := {
	"wood": {"name": "Wood", "price": 4}, "stone": {"name": "Stone", "price": 4}, "fibre": {"name": "Fibre", "price": 2},
	"ash": {"name": "Altar Ash", "price": 6, "text": "Left by a burnt offering. Spread it on tilled soil: the next crop is far more likely to be fine or divine."},
	"olive": {"name": "Olives", "price": 14, "eat": 18, "text": "Fall from olive trees. Eat for 18 energy."},
	"bread": {"name": "Barley Bread", "price": 30, "buy": 45, "eat": 45, "text": "Eat for 45 energy."},
}

## Offering an item: its price, doubled if loved, tripled the first time that god ever gets it.
const GODS := {
	"demeter": {"name": "Demeter", "title": "of the harvest", "color": "e0b84c", "rival": "hades",
		"loves": ["barley", "bread", "gourd"], "hates": ["pomegranate", "asphodel"],
		"hello": "You keep good soil, little one. I notice such things.",
		"ranks": ["Crops are fine or divine more often", "One crop in eight grows an extra step each night", "One harvest in five gives double"]},
	"zeus": {"name": "Zeus", "title": "of the sky", "color": "ffe27a", "rival": "poseidon",
		"loves": ["bread", "saffron", "moly"], "hates": ["narcissus", "mint"],
		"hello": "An Acolyte who works! Put that one on the farm, I said. Good idea of mine.",
		"ranks": ["Rain comes twice as often", "Rain also makes crops grow an extra step", "Pray here to choose rain for tomorrow"]},
	"poseidon": {"name": "Poseidon", "title": "of the springs", "color": "4fb3bf", "rival": "zeus",
		"loves": ["narcissus", "olive", "cabbage"], "hates": ["heliotrope", "bread"],
		"hello": "The Tidecallers say you're one of his. The river says you're polite.",
		"ranks": ["Your jug holds twice as much", "Watered soil has a 1 in 3 chance to stay wet overnight", "Soil within 4 tiles of water never dries"]},
	"apollo": {"name": "Apollo", "title": "of the light", "color": "f5a742", "rival": "dionysus",
		"loves": ["hyacinth", "heliotrope", "anemone"], "hates": ["grapes", "nightshade"],
		"hello": "Do you grow hyacinths? You should. I'd come to see them.",
		"ranks": ["Hermes pays a fifth more for flowers", "You wake with 25 more energy", "Tools cost a third less energy before noon"]},
	"dionysus": {"name": "Dionysus", "title": "of the vine", "color": "a45ed0", "rival": "apollo",
		"loves": ["grapes", "poppy", "gourd"], "hates": ["cabbage", "heliotrope"],
		"hello": "Oh, you're far too tired for someone this young. Sit. Grow me a grape.",
		"ranks": ["Working past 20:00 costs half energy", "Vines, gourds and fruit give one more each picking", "You never faint: stay up as late as you like"]},
	"hades": {"name": "Hades and Persephone", "title": "of the deep fields", "color": "8f86c4", "rival": "demeter",
		"loves": ["pomegranate", "asphodel", "mandrake"], "hates": ["mint", "barley"],
		"hello": "She likes the garden. So I like the gardener.",
		"ranks": ["The Gate below stands open all year", "The deep fields grow at full speed all year", "Whatever withers above returns as Altar Ash"]},
}
const GOD_ORDER := ["demeter", "zeus", "poseidon", "apollo", "dionysus", "hades"]
const RANKS := [80, 260, 600]

const WEATHER_TEXT := {
	"clear": "Clear skies.", "rain": "Zeus sends rain. The fields are already watered.",
	"storm": "A storm. Zeus is in a mood.", "heat": "Helios drives low today. Heat makes heliotrope race.",
	"snow": "Snow. Demeter mourns, and nothing grows above.",
}

## Tasks from the temple, in order. test: what State.task_progress() looks up.
const TASKS := [
	{"text": "Till soil with the Hoe", "test": "tilled", "need": 6, "gift": {}, "coins": 0, "help": "Press 1 for the Hoe, then drag over the grass by the house. Your Acolyte works through every tile you paint."},
	{"text": "Plant barley", "test": "planted", "need": 6, "coins": 0, "help": "Pick the seed bag in your hotbar and drag over the tilled soil."},
	{"text": "Water your seeds", "test": "watered", "need": 6, "coins": 0, "help": "Press 2 for the Water Jug. When it's empty, click the river or the well."},
	{"text": "Sleep in your house", "test": "slept", "need": 1, "coins": 0, "help": "Right-click the house. Watered crops grow overnight."},
	{"text": "Harvest barley", "test": "got_barley", "need": 6, "coins": 60, "help": "Water every day. Ripe barley is gold: click it with anything in hand."},
	{"text": "Offer first fruits to a god", "test": "offered", "need": 1, "coins": 0, "gift": {"seed_hyacinth": 5}, "help": "The six altars are east of your house. The first time a god gets something, it counts three times over."},
	{"text": "Earn 500 drachmas", "test": "earned", "need": 500, "coins": 0, "gift": {"seed_moly": 1}, "help": "Put crops in Hermes's chest beside the house. He pays overnight."},
	{"text": "Gain a blessing", "test": "ranks", "need": 1, "coins": 100, "help": "80 favour earns a god's first blessing. Gods in a feud lose a little when you honour their rival."},
	{"text": "Go down through the Gate", "test": "went_under", "need": 1, "coins": 0, "gift": {"seed_asphodel": 8}, "help": "It opens on the last day of each season, all winter, and always once Hades favours you."},
	{"text": "Raise a Sown Man", "test": "sown", "need": 1, "coins": 200, "help": "Hermes sells Dragon's Teeth. Plant one and see."},
	{"text": "Earn a blessing from 4 gods", "test": "gods_ranked", "need": 4, "coins": 400, "help": "Each god takes one offering a day."},
	{"text": "Win every god's full favour", "test": "gods_full", "need": 6, "coins": 0, "help": "600 favour with all six. The feuds make this hard, on purpose."},
]


static func item_name(id: String) -> String:
	var b := base(id)
	var q := quality(id)
	var n := b
	if CROPS.has(b): n = CROPS[b].name
	elif TOOLS.has(b): n = TOOLS[b].name
	elif GOODS.has(b): n = GOODS[b].name
	elif b.begins_with("seed_"):
		n = "Dragon's Teeth" if b == "seed_teeth" else str(CROPS[b.substr(5)].name) + " Seeds"
	return ["", "Fine ", "Divine "][q] + n

## Quality is part of the item id: "barley", "barley:1" (fine), "barley:2" (divine).
static func base(id: String) -> String:
	return id.get_slice(":", 0)

static func quality(id: String) -> int:
	return int(id.get_slice(":", 1)) if id.contains(":") else 0

static func price(id: String) -> int:
	var b := base(id)
	var p := 0
	if CROPS.has(b): p = CROPS[b].price
	elif GOODS.has(b): p = GOODS[b].price
	elif b.begins_with("seed_"): p = int(CROPS[b.substr(5)].seed / 4.0)
	return int(round(p * [1.0, 1.3, 1.8][quality(id)]))

static func is_seed(id: String) -> bool:
	return id.begins_with("seed_")

static func eat_energy(id: String) -> int:
	var b := base(id)
	if GOODS.has(b): return GOODS[b].get("eat", 0)
	if CROPS.has(b) and CROPS[b].kind in ["fruit", "vine", "leaf", "gourd"] and b != "nightshade": return 12
	return 0

static func describe(id: String) -> String:
	var b := base(id)
	var out := PackedStringArray()
	if b.begins_with("seed_") or CROPS.has(b):
		var c: Dictionary = CROPS[b.substr(5) if b.begins_with("seed_") else b]
		if b.begins_with("seed_"):
			var ss := PackedStringArray()
			for s in c.seasons: ss.append(SEASON_NAMES[s])
			out.append("Grows in the deep fields" if c.where == "under" else ", ".join(ss))
			out.append("%d days%s" % [c.days, ", then every %d" % c.regrow if c.regrow else ""])
		if c.has("rule"): out.append(c.rule)
		out.append(c.myth)
	elif TOOLS.has(b): out.append(TOOLS[b].text)
	elif GOODS.has(b) and GOODS[b].has("text"): out.append(GOODS[b].text)
	if eat_energy(id) and not GOODS.has(b): out.append("Eat for %d energy." % eat_energy(id))
	if price(id) > 0: out.append("Hermes pays %d." % price(id))
	return "\n".join(out)
