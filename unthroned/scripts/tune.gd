class_name Tune
extends RefCounted
## Every number worth tweaking, in one place. Change one, save, press Play.

# Zeus
const HP := 100.0
const SPEED := 5.6
const STRIKE_DAMAGE := [12.0, 12.0, 24.0]   # the three blows of a combo
const STRIKE_TIME := [0.30, 0.30, 0.44]     # seconds each blow takes
const STRIKE_RANGE := 2.3
const STRIKE_ARC := 130.0                   # degrees in front of him
const COMBO_RESET := 0.7                    # pause this long and the combo starts over
const BOLT_DAMAGE := 26.0
const BOLT_SPEED := 17.0
const BOLT_CHARGES := 2
const BOLT_RECHARGE := 2.6
const DASH_DISTANCE := 4.0
const DASH_TIME := 0.16
const DASH_SAFE := 0.26                     # seconds nothing can hurt him
const DASH_COOLDOWN := 0.75
const HURT_SAFE := 0.55                     # breathing room after being hit
const WRATH_PER_DAMAGE := 0.22              # Wrath is full at 100
const WRATH_DAMAGE := 60.0

# Foes: health, speed, damage, seconds of warning before a blow, rest after it
const FOES := {
	"raider":    {"name": "Tide Raider",  "hp": 60.0,  "speed": 3.3, "damage": 10.0, "warn": 0.55, "rest": 0.9, "reach": 1.5, "color": Color(0.15, 0.55, 0.55), "size": [0.26, 1.05]},
	"harpooner": {"name": "Harpooner",    "hp": 42.0,  "speed": 2.8, "damage": 10.0, "warn": 0.80, "rest": 1.6, "reach": 8.0, "color": Color(0.20, 0.45, 0.70), "size": [0.24, 1.0]},
	"breaker":   {"name": "Wall Breaker", "hp": 165.0, "speed": 2.1, "damage": 22.0, "warn": 1.00, "rest": 1.4, "reach": 2.0, "color": Color(0.55, 0.42, 0.38), "size": [0.38, 1.3]},
	"siren":     {"name": "Siren",        "hp": 48.0,  "speed": 2.6, "damage": 7.0,  "warn": 1.20, "rest": 3.0, "reach": 6.0, "color": Color(0.70, 0.60, 0.85), "size": [0.22, 1.0]},
	"minotaur":  {"name": "The Minotaur", "hp": 1700.0, "speed": 3.0, "damage": 24.0, "warn": 0.85, "rest": 1.1, "reach": 3.0, "color": Color(0.42, 0.27, 0.18), "size": [0.6, 2.0]},
}
const FOE_HP_PER_CHAMBER := 0.09
const FOE_DAMAGE_PER_CHAMBER := 0.05
const MAX_ATTACKERS := 2      # how many foes may wind up a blow at the same moment
const SIREN_SLOW := 1.6       # seconds
const CHARGE_LENGTH := 11.0
const CHARGE_SPEED := 17.0
const CHARGE_STUN := 2.0      # the Minotaur reels this long after hitting a wall or pillar

# Allies: health, speed, damage, seconds between blows, reach
const ALLIES := {
	"hoplite": {"name": "Hoplite", "stats": [80.0, 3.9, 9.0, 0.9, 1.5], "color": Color(0.72, 0.36, 0.22)},
	"archer":  {"name": "Archer",  "stats": [45.0, 3.4, 8.0, 1.3, 7.0], "color": Color(0.36, 0.52, 0.30)},
	"captive": {"name": "Convert", "stats": [45.0, 3.6, 8.0, 0.9, 1.5], "color": Color(0.80, 0.72, 0.40)},
}

# Chambers: each has versions; each version is a list of waves. The last chamber is the boss.
const CHAMBERS := [
	[[["raider", "raider"], ["raider", "raider", "raider"]]],
	[[["raider", "harpooner"], ["raider", "raider", "harpooner"], ["raider", "raider", "harpooner", "harpooner"]],
	 [["harpooner", "harpooner"], ["raider", "raider", "raider"], ["raider", "raider", "harpooner", "harpooner"]]],
	[[["raider", "raider", "raider"], ["breaker", "harpooner"], ["breaker", "raider", "raider", "harpooner"]],
	 [["breaker"], ["raider", "raider", "harpooner", "harpooner"], ["breaker", "breaker"]]],
	[[["siren", "raider", "raider"], ["breaker", "raider", "harpooner"], ["siren", "breaker", "raider", "harpooner"]],
	 [["siren", "harpooner", "harpooner"], ["raider", "raider", "raider", "raider"], ["siren", "breaker", "raider", "raider"]]],
	[[["raider", "raider", "raider", "raider"], ["siren", "siren", "harpooner"], ["breaker", "breaker", "raider", "harpooner"]],
	 [["harpooner", "harpooner", "harpooner"], ["breaker", "siren", "raider"], ["breaker", "raider", "raider", "raider", "harpooner"]]],
	[[["breaker", "breaker", "harpooner"], ["siren", "raider", "raider", "raider", "harpooner"], ["breaker", "breaker", "siren", "harpooner", "harpooner"]],
	 [["raider", "raider", "raider", "harpooner", "harpooner"], ["breaker", "breaker", "breaker"], ["siren", "siren", "raider", "raider", "raider"]]],
	[[["minotaur"]]],
]
