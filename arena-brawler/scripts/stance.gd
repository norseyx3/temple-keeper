class_name Stance
extends RefCounted
## How each champion waits for the next blow: feet apart, weapon ready, weight on the move. Laid over the idle clip and,
## more lightly, over the walk; it lets go for as long as a blow or a gesture has the body.
## Angles in degrees. An arm: forward, turned, out to its own side. "tilt" is how the weapon leans forward once the arm is up.
const WAYS := {
	"spear": {"legs": [-15, 17, 8], "chest": [-4, -16, 0], "right": [40, 0, 16], "left": [46, 0, 4], "tilt": 20},    # shield side first
	"pole": {"legs": [13, -12, 8], "chest": [-3, 12, 0], "right": [46, 0, 14], "left": [20, 0, 24], "tilt": 8},      # a staff planted ahead
	"sword": {"legs": [18, -15, 8], "chest": [-4, 18, 0], "right": [58, 0, 6], "left": [12, 0, 34], "tilt": 30},
	"heavy": {"legs": [-12, 15, 12], "chest": [-7, -10, 0], "right": [38, 0, 24], "left": [44, 0, 16], "tilt": -14},   # the weight rests by the shoulder
	"knives": {"legs": [16, -16, 10], "chest": [-12, 10, 0], "right": [52, 0, 22], "left": [44, 0, 26], "tilt": 38},
	"bow": {"legs": [-12, 15, 8], "chest": [-2, -28, 0], "right": [34, 0, 6], "left": [52, 0, 6], "tilt": 6},
	"gun": {"legs": [-12, 15, 8], "chest": [-3, -20, 0], "right": [44, 0, 4], "left": [56, 0, -12], "tilt": 44},
	"claws": {"legs": [15, -15, 13], "chest": [-10, 6, 0], "right": [40, 0, 40], "left": [32, 0, 40], "tilt": 20},
	"fists": {"legs": [-10, 13, 11], "chest": [-7, -8, 0], "right": [44, 0, 20], "left": [54, 0, 14], "tilt": 0},
	"hands": {"legs": [-9, 11, 5], "chest": [-1, -8, 0], "right": [34, 0, 28], "left": [44, 0, 20], "tilt": 0},      # palms open, ready to work
	"grace": {"legs": [-8, 9, 3], "chest": [2, -10, 3], "right": [20, 0, 34], "left": [38, 0, 18], "tilt": 14},
	"proud": {"legs": [10, -8, 6], "chest": [3, 10, 0], "right": [36, 0, 20], "left": [6, 0, 26], "tilt": 6},
	# the same weapons, held by somebody in particular
	"lance": {"legs": [-17, 19, 9], "chest": [-9, -22, 0], "right": [30, 0, 22], "left": [50, 0, 2], "tilt": 72},     # couched, point first
	"low": {"legs": [-16, 18, 10], "chest": [-12, -14, 0], "right": [34, 0, 24], "left": [54, 0, 0], "tilt": 58},     # crouched behind the shield
	"over": {"legs": [-17, 18, 9], "chest": [2, -24, 0], "right": [96, 0, 26], "left": [52, 0, 4], "tilt": 44},      # lifted beside the ear, ready to throw
	"upright": {"legs": [9, -8, 7], "chest": [3, 6, 0], "right": [66, 0, 2], "left": [30, 0, 8], "tilt": -4},         # the blade before the face
	"point": {"legs": [19, -16, 9], "chest": [-10, 22, 0], "right": [42, 0, 14], "left": [16, 0, 40], "tilt": 70},    # aimed at the belly
	"roof": {"legs": [18, -15, 9], "chest": [-3, 16, 0], "right": [104, 0, 14], "left": [28, 0, 30], "tilt": -22},    # drawn back above the shoulder
	"rest": {"legs": [11, -9, 9], "chest": [3, 9, 0], "right": [58, 0, 14], "left": [8, 0, 38], "tilt": -48},         # laid across the shoulder, in no hurry
	"across": {"legs": [15, -14, 10], "chest": [-7, 14, 0], "right": [50, 0, 10], "left": [46, 0, 16], "tilt": 52},   # a staff held across the way
}
const OF := {
	"achilles": "spear", "patroclus": "low", "horus": "spear", "ek_chuah": "low", "xiuhtecuhtli": "spear",
	"poseidon": "pole", "hades": "pole", "ne_zha": "across", "set": "across", "xochipilli": "pole", "wukong": "rest", "ah_puch": "pole", "itztlacoliuhqui": "pole", "sequana": "pole", "charon": "pole", "geb": "pole", "arachne": "pole",
	"uriel": "roof", "heimdall": "sword", "mephisto": "sword", "raijin": "fists", "asag": "fists", "zeus": "proud",
	"thor": "heavy", "eitri": "heavy", "hephaestus": "heavy", "tuer_shen": "heavy", "polyphemus": "heavy", "baba_yaga": "heavy",
	"loki": "knives", "hun_batz": "knives", "hou_yi": "bow", "atalanta": "bow", "skadi": "bow", "barbatos": "gun",
	"camazotz": "claws", "lilith": "claws", "itzpapalotl": "claws", "fafnir": "claws", "tiamat": "claws",
	"ra": "proud", "ishtar": "proud", "zurvan": "proud", "thoth": "proud", "calliope": "proud", "geshtinanna": "proud",
	"siren": "grace", "freya": "grace", "caer_ibormeith": "grace", "chang_e": "grace", "persephone": "grace",
	"arthur": "upright", "galahad": "sword", "mordred": "point", "lancelot": "lance", "gawain": "heavy", "bastet": "claws", "merlin": "pole", "morgan": "grace", "guinevere": "pole", "lakapati": "pole",
	"cu_chulainn": "over", "riastrad": "claws",
	"dionysus": "pole", "caeneus": "spear", "gilgamesh": "rest", "enkidu": "fists", "zephyrus": "grace", "antinous": "proud", "hermaphroditus": "grace", "ganymede": "proud", "tiresias": "pole", "asushunamir": "grace",
}
var w: Dictionary; const ROOTED := ["arachne", "skadi", "dullahan", "sequana", "charon", "baba_yaga", "pythia", "tiamat"]   # what they stand on is no pair of legs
var legs := true; var low := 0.0; var high := 0.0; var clock := randf() * 9.0; var beat := 1.2; var lefty := false
func _init(hero: String, pace: float, left: bool) -> void: w = WAYS[OF.get(hero, "hands")]; beat = pace; lefty = left; legs = not hero in ROOTED
static func _deg(a: Array, k: float) -> Vector3: return Vector3(deg_to_rad(a[0]), deg_to_rad(a[1]), deg_to_rad(a[2])) * k
## still: 1 standing, 0 on the move. free: 1 while nothing else has the arms; feet: the same for the legs, which keep some of it under a blow.
func lay(m: FighterModel, dt: float, still: float, free: float, feet: float) -> void:
	clock += dt; low = lerpf(low, still * feet, 1.0 - exp(-dt * (20.0 if feet < 0.5 else 9.0))); high = lerpf(high, free * lerpf(0.55, 1.0, still), 1.0 - exp(-dt * (24.0 if free < 0.5 else 7.0)))
	if maxf(high, low) < 0.01: return
	var sway := sin(clock * beat * 2.0); var breath := sin(clock * beat * 2.0 - 0.9)
	var by: Array = w.legs; var give := 1.0 + 0.12 * sway
	if legs and m.gait.feet.size() == 2:
		FighterModel._turn(m.gait.feet[0], Vector3(deg_to_rad(by[0]) * give, 0, deg_to_rad(by[2])) * low)
		FighterModel._turn(m.gait.feet[1], Vector3(deg_to_rad(by[1]) * give, 0, -deg_to_rad(by[2])) * low)
	var c := _deg(w.chest, high); FighterModel._turn(m.chest, c + Vector3(0.025 * breath, 0.03 * sway, 0) * high); FighterModel._turn(m.head, Vector3(-c.x * 0.8, -c.y * 0.9, -c.z))
	var r: Array = w.right; var l: Array = w.left; var arm := 4.0 * breath
	FighterModel._turn(m.arm_r, _deg([r[0] + arm, r[1], r[2]], high)); FighterModel._turn(m.arm_l, _deg([l[0] - arm, -l[1], -l[2]], high))
	if m.held: FighterModel._turn(m.held, Vector3(-deg_to_rad((l[0] if lefty else r[0]) + w.tilt), 0, 0) * high)
