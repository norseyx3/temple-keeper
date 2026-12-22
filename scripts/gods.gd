class_name Gods
extends RefCounted
## Playable gods (v0.4.214). Each god names its powers, blessings, art and colours, so a second
## god (Athena is proposed in the design doc) is mostly a new entry here plus her own powers
## and art. Co-op waits for her (Hya, 2026-12-22). Only Zeus is playable for now.

const LIST := {
	"zeus": {
		"name": "Zeus", "title": "King of the Gods",
		"art": "zeus",                  # zeus_floor.png, zeus_throne.png, zeus_wall_top/side.png
		"tint": Color(0.85, 0.8, 0.65),
		"powers": [Powers.LIGHTNING, Powers.SUMMON, Powers.FAVOR, Powers.THUNDERCLAP, Powers.CALL, Powers.POSSESS, Powers.SIGHT],
		"blessings": [],                # empty = every blessing
		"home_biome": "mediterranean",
		"playable": true,
	},
}

static var current := "zeus"

static func info(god := "") -> Dictionary:
	return LIST.get(god if god != "" else current, LIST["zeus"])

static func display_name(god := "") -> String:
	return info(god)["name"]

static func has_power(p: int, god := "") -> bool:
	return (info(god)["powers"] as Array).has(p)

static func has_blessing(id: String, god := "") -> bool:
	var list: Array = info(god)["blessings"]
	return list.is_empty() or list.has(id)

static func playable() -> Array:
	return LIST.keys().filter(func(g): return LIST[g].get("playable", false))
