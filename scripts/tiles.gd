class_name Tiles
extends RefCounted
## Tile types and their rules. Art files are looked up in res://art/tiles/ by the names below.

enum { ROCK, BEDROCK, GOLD, DIRT, CLAIMED, WATER, THRONE, FORTIFIED, GATE, RIVAL_FLOOR, RIVAL_THRONE, ORICHALCUM, BRIDGE }

const INFO := {
	ROCK:    {"name": "rock",    "block": true,  "diggable": true,  "walkable": false, "color": Color(0.36, 0.31, 0.27)},
	BEDROCK: {"name": "bedrock", "block": true,  "diggable": false, "walkable": false, "color": Color(0.16, 0.15, 0.17)},
	GOLD:    {"name": "gold",    "block": true,  "diggable": true,  "walkable": false, "color": Color(0.80, 0.64, 0.20)},
	DIRT:    {"name": "dirt",    "block": false, "diggable": false, "walkable": true,  "color": Color(0.40, 0.30, 0.20)},
	CLAIMED: {"name": "claimed", "block": false, "diggable": false, "walkable": true,  "color": Color(0.58, 0.56, 0.50)},
	WATER:   {"name": "water",   "block": false, "diggable": false, "walkable": false, "color": Color(0.15, 0.35, 0.55)},
	FORTIFIED: {"name": "fortified", "block": true, "diggable": true, "walkable": false, "color": Color(0.55, 0.52, 0.48)},
	GATE:    {"name": "gate_floor", "block": false, "diggable": false, "walkable": true, "color": Color(0.70, 0.68, 0.62)},
	RIVAL_FLOOR:  {"name": "rival_floor", "block": false, "diggable": false, "walkable": true, "color": Color(0.14, 0.30, 0.32)},
	RIVAL_THRONE: {"name": "rival_throne_floor", "block": false, "diggable": false, "walkable": true, "color": Color(0.10, 0.22, 0.32)},
	ORICHALCUM: {"name": "orichalcum", "block": true, "diggable": true, "walkable": false, "color": Color(0.88, 0.48, 0.22)},
	BRIDGE:  {"name": "bridge", "block": false, "diggable": false, "walkable": true, "color": Color(0.52, 0.38, 0.24)},   # planks over water (v0.4.121)
	THRONE:  {"name": "throne_floor", "block": false, "diggable": false, "walkable": true, "color": Color(0.36, 0.42, 0.58)},
}

static func is_block(t: int) -> bool:
	return INFO[t]["block"]

static func is_diggable(t: int) -> bool:
	return INFO[t]["diggable"]

static func is_walkable(t: int) -> bool:
	if t == WATER and Biomes.frozen():   # snow: the lake is ice anyone can cross (v0.4.186)
		return true
	return INFO[t]["walkable"]

static func is_owned_floor(t: int) -> bool:
	return t == CLAIMED or t == THRONE or t == BRIDGE
