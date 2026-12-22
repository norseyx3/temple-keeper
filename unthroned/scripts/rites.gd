class_name Rites
extends RefCounted
## Consecrations: after each fight you turn the chamber into a room of your temple.

const INFO := {
	"barracks":  {"name": "Barracks", "text": "A Hoplite fights beside you. If he falls he is back in the next chamber.", "floor": "room_barracks_fill", "tint": Color.WHITE},
	"range":     {"name": "Archery Range", "text": "An Archer fights beside you. If they fall they are back in the next chamber.", "floor": "room_barracks_fill", "tint": Color(0.75, 0.95, 0.65)},
	"prison":    {"name": "Penitentiary", "text": "The first foe slain in each chamber rises again on your side.", "floor": "gate_floor", "tint": Color(0.6, 0.62, 0.8)},
	"forge":     {"name": "Forge", "text": "Your strikes hit 30% harder.", "floor": "room_barracks_fill", "tint": Color(1.0, 0.6, 0.4)},
	"shrine":    {"name": "Shrine", "text": "You hold one more thunderbolt, and they return 35% faster.", "floor": "room_shrine", "tint": Color.WHITE},
	"statue":    {"name": "Statue of Zeus", "text": "Dashing through foes shocks them for 18 damage.", "floor": "zeus_floor", "tint": Color(1.0, 0.95, 0.7)},
	"gorgon":    {"name": "Gorgon's Gallery", "text": "The third blow of your combo stuns for 1.2 seconds.", "floor": "gate_floor", "tint": Color(0.65, 0.95, 0.7)},
	"grove":     {"name": "Olive Grove", "text": "Heal 30 now, and 10 after every chamber.", "floor": "room_grove_fill", "tint": Color.WHITE},
	"dormitory": {"name": "Dormitory", "text": "+30 maximum health, and heal 30 now.", "floor": "room_dormitory", "tint": Color.WHITE},
	"treasury":  {"name": "Treasury", "text": "+15 maximum health, and every later choice offers four rooms instead of three.", "floor": "room_treasury", "tint": Color.WHITE},
}
## Two rooms that strengthen each other: [rooms on one side], [rooms on the other], id, what happens.
const LINKS := [
	[["barracks", "range", "prison"], ["forge"], "bronze", "Bronze Arms: your allies hit 60% harder."],
	[["shrine"], ["statue"], "arc", "Storm Circuit: thunderbolts leap to a second foe."],
	[["grove"], ["dormitory"], "rebirth", "Second Dawn: once, a deadly blow leaves you at 30 health instead."],
	[["gorgon"], ["barracks", "range"], "shatter", "Shatter: stunned foes take 40% more damage."],
]

static func link_with(id: String, owned: Array) -> Array:
	## The link this room would complete, or [] if none (or it's already made).
	for l in LINKS:
		for side in 2:
			if id in l[side]:
				var made := false
				for o in owned:
					if o in l[side]:
						made = true   # this side was already covered
				for o in owned:
					if o in l[1 - side] and not made:
						return l
	return []

static func has_link(id: String, owned: Array) -> bool:
	for l in LINKS:
		if l[2] == id:
			return owned.any(func(o): return o in l[0]) and owned.any(func(o): return o in l[1])
	return false
