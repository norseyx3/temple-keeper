class_name Powers
extends RefCounted
## Zeus's divine powers, paid for with Faith. Only Summon Acolyte works while Zeus is dead.

enum { LIGHTNING, SUMMON, FAVOR, THUNDERCLAP, CALL, POSSESS, SIGHT }

const INFO := {
	LIGHTNING:   {"label": "Lightning Bolt", "key": "6", "help": "Strike a tile, hurting enemies on it"},
	SUMMON:      {"label": "Summon Acolyte", "key": "7", "help": "New Acolyte on your floor. Works while Zeus is dead"},
	FAVOR:       {"label": "Divine Favor",   "key": "8", "help": "Heal a follower; faster and stronger for 30s"},
	THUNDERCLAP: {"label": "Thunderclap",    "key": "9", "help": "Stun all enemies nearby for 5s"},
	CALL:        {"label": "Call to Arms",   "key": "C", "help": "Every follower rushes to the spot and fights there for 30s"},
	POSSESS:     {"label": "Possess",        "key": "V", "help": "Take control of a follower: WASD walk, mouse turns, click strikes, Esc leaves. Free"},
	SIGHT:       {"label": "Eagle's Sight",  "key": "B", "help": "Zeus's eagle reveals the rock around any spot for good, even unseen"},
}
