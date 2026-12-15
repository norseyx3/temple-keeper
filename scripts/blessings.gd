class_name Blessings
extends RefCounted
## One-time, permanent upgrades bought with Faith (Powers tab). A use for Faith that piles up.

const INFO := {
	"walls":    {"label": "Blessed Walls",     "cost": 300, "help": "Raiders take twice as long to dig through fortified walls"},
	"groves":   {"label": "Bountiful Groves",  "cost": 250, "help": "Olive trees drop olives 50% faster"},
	"bronze":   {"label": "Sharper Bronze",    "cost": 400, "help": "Hoplites and Oracles deal 15% more damage"},
	"pilgrims": {"label": "Swift Pilgrims",    "cost": 300, "help": "Followers arrive at the gate every 12s instead of 20s"},
}

static var active := {}   # id -> true for the current game

static func has(id: String) -> bool:
	return active.has(id)
