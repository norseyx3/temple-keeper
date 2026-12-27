class_name Blessings
extends RefCounted
## One-time, permanent upgrades bought with Faith (Powers tab). A use for Faith that piles up.

const INFO := {
	"walls":    {"label": "Blessed Walls",     "cost": 300, "help": "Raiders take twice as long to dig through fortified walls"},
	"groves":   {"label": "Bountiful Groves",  "cost": 250, "help": "Olive trees drop olives 50% faster"},
	"bronze":   {"label": "Sharper Bronze",    "cost": 400, "help": "Your followers deal 15% more damage"},
	"pilgrims": {"label": "Swift Pilgrims",    "cost": 300, "help": "Followers arrive at the gate every 12s instead of 20s"},
	"hearth":   {"label": "Hearth of Olympus", "cost": 350, "help": "Sleeping in a Dormitory heals and rests 50% faster"},
	"anvil":    {"label": "Tireless Anvil",    "cost": 350, "help": "Cyclopes forge Bronze Arms 50% faster"},
	"aegis":    {"label": "Aegis",             "cost": 1200, "help": "Zeus and the Throne of Olympus take 25% less damage"},
	"thunder":  {"label": "Thunder Lord",      "cost": 1500, "help": "Lightning Bolt strikes a 3x3 area"},
}

static var active := {}   # id -> true for the current game

static func has(id: String) -> bool:
	return active.has(id)
