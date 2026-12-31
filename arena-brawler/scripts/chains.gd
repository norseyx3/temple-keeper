class_name Chains
## Melee attack chains: which blows each champion strings together, and how the body moves in each.
## The numbers of the last blow are the ability's "third" part in heroes.gd; a blow here may bend the shape of the ones before it.
const WAIT := 1.3                # seconds without a blow before the chain starts over
const OF := {
	"raijin": ["beat_right", "beat_left", "beat_both"],
	"xochipilli": ["back", "cut", "spin"],
	"wukong": ["cut", "back", "rise", "thrust"],
	"hades": ["thrust", "cut", "chop"],
	"poseidon": ["thrust", "rise", "cut"],
	"achilles": ["thrust", "low", "lunge"],
	"polyphemus": ["cut", "back", "slam"],
	"camazotz": ["claw_right", "claw_left", "rise", "claw_both"],
	"patroclus": ["thrust", "bash", "cut"],
	"hou_yi": ["cut", "back", "spin"],
	"ne_zha": ["thrust", "low", "kick", "lunge"],
	"set": ["cut", "rise", "chop"],
	"horus": ["low", "thrust", "bash"],
	"loki": ["stab_right", "stab_left", "cross", "spin"],
	"thor": ["cut", "back", "slam"],
	"heimdall": ["back", "chop", "spin"],
	"eitri": ["back", "cut", "slam"],
	"uriel": ["chop", "rise", "back", "spin"],
	"itztlacoliuhqui": ["back", "cut", "reap"],
	"asag": ["beat_right", "beat_left", "slam"], "geb": ["low", "rise", "chop"], "dullahan": ["lash", "lash_back", "crack"],
	"fafnir": ["claw_right", "claw_left", "slam"], "xiuhtecuhtli": ["thrust", "low", "spin"], "itzpapalotl": ["claw_left", "claw_right", "claw_both"], "lilith": ["claw_right", "claw_left", "kick"], "ek_chuah": ["thrust", "low", "sting"],
	# those who throw or shoot take turns between two ways of doing it; only the look changes
	"hyacinthus": ["hurl", "hurl_back"], "thoth": ["write_down", "write_across"], "zeus": ["bolt", "bolt_low"], "atalanta": ["draw"], "medusa": ["hiss_right", "hiss_left"], "hun_batz": ["toss_over", "toss_under"],
	"chang_e": ["crescent", "crescent_back"], "hephaestus": ["rivet", "rivet_side"], "ra": ["noon", "dawn"], "freya": ["feather", "feather_back"], "mephisto": ["flourish", "flourish_low"],
	"persephone": ["scatter", "flick"], "ah_puch": ["curse", "rattle"], "tuer_shen": ["needle", "stitch"], "pythia": ["omen", "omen_up"], "siren": ["strum_down", "strum_up"],
	"quetzalcoatl": ["wingbeat", "wingbeat_high"], "khepri": ["push_sun", "lift_sun"], "arachne": ["cast_line", "draw_line"], "charon": ["coin", "coin_high"], "hecate": ["torch_right", "torch_left"], "khione": ["snow_over", "snow_side"],
	"skadi": ["draw_high", "draw_low"], "baba_yaga": ["lob_skull", "swat"], "sequana": ["pour", "ripple"],
	"ishtar": ["star_up", "star_side"], "tiamat": ["surge", "coil"], "morana": ["reap_out", "reap_back"],
	"barbatos": ["shoulder"], "zurvan": ["turn_ring", "turn_back"], "calliope": ["scan"], "caer_ibormeith": ["link", "link_back"], "geshtinanna": ["press", "press_low"],
	"arthur": ["cut", "back", "chop"], "galahad": ["cut", "rise", "bash"], "lancelot": ["thrust", "low", "lunge"], "mordred": ["back", "chop", "thrust"], "gawain": ["cut", "back", "slam"], "bastet": ["claw_right", "claw_left", "cross", "claw_both"],
	"merlin": ["omen", "noon"], "morgan": ["flourish", "curse"], "guinevere": ["flick", "scatter"], "lakapati": ["snow_side", "toss_under"],
	"cu_chulainn": ["thrust", "low", "lunge"], "riastrad": ["claw_right", "claw_left", "slam"],
	"dionysus": ["cut", "back", "spin"], "caeneus": ["thrust", "low", "bash"], "gilgamesh": ["cut", "stab_left", "chop"], "enkidu": ["beat_right", "beat_left", "beat_both"],
	"zephyrus": ["wingbeat", "feather_back"], "antinous": ["toss_under", "hurl"], "hermaphroditus": ["pour", "ripple"], "ganymede": ["pour", "toss_over"], "tiresias": ["omen_up", "omen"], "asushunamir": ["flourish", "star_side"],
}
## Blows with a shape of their own: a stab is narrower and longer, a hammer falls in one place.
const SHAPE := {"thrust": [0.75, 0.15], "low": [0.75, 0.15], "chop": [0.75, 0.1], "bash": [1.0, -0.2], "kick": [1.4, -0.3], "stab_right": [0.8, 0.1], "stab_left": [0.8, 0.1]}   # how wide, and how much further
## Which way the sweep on the floor runs: 1 right to left, -1 left to right, 2 outward, 3 both ways from the middle
const WAY := {"cut": 1, "back": -1, "thrust": 2, "low": 2, "lunge": 2, "chop": 2, "slam": 2, "rise": 2, "bash": 2, "kick": 1, "spin": 1, "claw_right": 1, "claw_left": -1, "claw_both": 3, "stab_right": 2, "stab_left": 2, "cross": 3, "beat_right": 1, "beat_left": -1, "beat_both": 3, "reap": -1, "lash": 1, "lash_back": -1, "crack": 2, "sting": 2}
## What a swing leaves in the air: 0 steel, 1 claws, 2 fire, 3 water, 4 lightning, 5 stone, 6 light, 7 wind, 8 leaves, 9 shadow, 10 two blades, 11 ice
const EDGE := {"raijin": 4, "xochipilli": 8, "wukong": 7, "hades": 9, "poseidon": 3, "polyphemus": 5, "camazotz": 1, "hou_yi": 6, "ne_zha": 2, "set": 5, "horus": 6, "loki": 10, "thor": 4, "heimdall": 6, "eitri": 2, "uriel": 2, "itztlacoliuhqui": 11, "asag": 5, "geb": 8, "dullahan": 9, "fafnir": 1, "xiuhtecuhtli": 2,
	"itzpapalotl": 1, "lilith": 1, "arthur": 6, "galahad": 6, "mordred": 9, "gawain": 8, "riastrad": 1, "dionysus": 8, "caeneus": 3, "gilgamesh": 10, "enkidu": 5, "bastet": 10}
const HIT := 0.45                # the part of a clip at which the blow lands

static func fights(hero: String) -> bool: return OF.has(hero) and POSES.has(OF[hero][0])   # a chain of blows, not of throws
static func size(hero: String) -> int: return OF[hero].size() if OF.has(hero) else 1
static func blow(hero: String, step: int) -> String: return OF[hero][step % OF[hero].size()] if OF.has(hero) else ""

static func shape(hero: String, step: int, a: Dictionary) -> Dictionary:   # the ability as this blow of the chain does it
	var out := a.duplicate(); var last := step % size(hero) == size(hero) - 1
	if last: out.merge(a.get("third", {}), true)
	elif SHAPE.has(blow(hero, step)): var x: Array = SHAPE[blow(hero, step)]; out.cone = a.cone * x[0]; out.reach = a.reach + x[1]
	return out

# ------------------------------------------------------------------ how they move
## Each pose: [when, body (forward, turn left, lean left), weapon arm (raise, swing left, out), weapon tip (0 up, -90 forward), other arm, head turn]
## Written for the right hand; a left-handed champion gets the mirror image.
const REST := [[0, 0, 0], [4, 0, 2], 0, [4, 0, 2]]
const POSES := {
	"cut": [[0.0, REST], [0.24, [[4, -38, 0], [78, -62, 0], -70, [20, -20, 10]]], [0.40, [[-8, -6, 0], [86, -14, 0], -92, [-16, 0, 14]]], [0.52, [[-12, 34, 4], [82, 56, 0], -96, [-34, 0, 22]]], [0.72, [[-8, 26, 3], [62, 48, 0], -80, [-20, 0, 14]]], [1.0, REST]],
	"back": [[0.0, REST], [0.24, [[2, 40, 0], [80, 68, 0], -80, [-10, 0, 12]]], [0.40, [[-8, 8, 0], [88, 16, 0], -92, [20, 0, 18]]], [0.52, [[-10, -34, -4], [84, -52, 0], -96, [42, 0, 24]]], [0.72, [[-6, -24, -3], [60, -40, 0], -76, [24, 0, 14]]], [1.0, REST]],
	"thrust": [[0.0, REST], [0.26, [[6, -34, 0], [18, -10, 14], -88, [52, 18, 0]]], [0.42, [[-18, 26, 0], [88, 4, 0], -92, [-34, 0, 16]]], [0.56, [[-20, 28, 0], [90, 4, 0], -92, [-38, 0, 18]]], [0.74, [[-8, 10, 0], [46, 0, 6], -60, [-10, 0, 8]]], [1.0, REST]],
	"low": [[0.0, REST], [0.26, [[-6, -30, 0], [30, -20, 20], -96, [40, 10, 0]]], [0.42, [[-30, 22, 0], [64, 6, 0], -112, [-46, 0, 26]]], [0.56, [[-32, 24, 0], [66, 6, 0], -112, [-50, 0, 28]]], [0.74, [[-14, 10, 0], [40, 0, 6], -70, [-14, 0, 10]]], [1.0, REST]],
	"lunge": [[0.0, REST], [0.28, [[14, -52, 0], [34, -40, 24], -84, [84, 20, 0]]], [0.43, [[-34, 40, 0], [98, 8, 0], -94, [-74, 0, 20]]], [0.62, [[-36, 42, 0], [100, 8, 0], -94, [-78, 0, 22]]], [0.8, [[-14, 16, 0], [54, 0, 6], -62, [-24, 0, 10]]], [1.0, REST]],
	"lash": [[0.0, REST], [0.26, [[10, -48, 0], [150, -70, 20], 30, [30, 0, 10]]], [0.42, [[-14, 18, 0], [92, 20, 0], -120, [-20, 0, 16]]], [0.55, [[-16, 42, 0], [70, 62, 0], -130, [-30, 0, 20]]], [0.76, [[-8, 24, 0], [40, 40, 0], -80, [-10, 0, 10]]], [1.0, REST]],
	"lash_back": [[0.0, REST], [0.26, [[8, 50, 0], [120, 84, 0], 10, [-20, 0, 20]]], [0.42, [[-12, -8, 0], [90, -20, 0], -118, [20, 0, 16]]], [0.55, [[-14, -38, 0], [66, -62, 10], -128, [30, 0, 20]]], [0.76, [[-6, -18, 0], [40, -40, 6], -76, [10, 0, 10]]], [1.0, REST]],
	"crack": [[0.0, REST], [0.3, [[24, -20, 0], [186, -20, 10], 70, [70, 0, 10]]], [0.43, [[-30, 12, 0], [84, 4, 0], -100, [-30, 0, 20]]], [0.5, [[-34, 14, 0], [70, 4, 0], -84, [-34, 0, 22]]], [0.7, [[6, 6, 0], [110, 0, 10], -60, [-10, 0, 10]]], [1.0, REST]],
	"sting": [[0.0, REST], [0.28, [[16, 0, 0], [40, -20, 20], -70, [60, 0, 30]]], [0.43, [[-46, 0, 0], [20, -10, 24], -60, [30, 0, 40]]], [0.58, [[-48, 0, 0], [16, -10, 24], -60, [30, 0, 40]]], [0.78, [[-18, 0, 0], [20, 0, 12], -60, [12, 0, 16]]], [1.0, REST]],
	"reap": [[0.0, REST], [0.28, [[-10, 66, 0], [96, 84, 10], -96, [70, 60, 0]]], [0.42, [[-24, 6, -8], [74, 8, 0], -106, [66, 12, 0]]], [0.55, [[-20, -62, -10], [80, -74, 0], -98, [70, -30, 0]]], [0.76, [[-8, -40, -4], [50, -44, 6], -70, [30, -10, 6]]], [1.0, REST]],
	"chop": [[0.0, REST], [0.28, [[14, -10, 0], [168, 0, 0], 40, [60, 0, 10]]], [0.43, [[-24, 6, 0], [70, 4, 0], -104, [-24, 0, 14]]], [0.58, [[-28, 8, 0], [58, 4, 0], -112, [-30, 0, 16]]], [0.76, [[-10, 4, 0], [40, 0, 4], -62, [-10, 0, 8]]], [1.0, REST]],
	"slam": [[0.0, REST], [0.30, [[22, 0, 0], [176, 12, 0], 62, [172, -12, 0]]], [0.44, [[-40, 0, 0], [70, 16, 0], -116, [70, -16, 0]]], [0.64, [[-44, 0, 0], [62, 16, 0], -122, [62, -16, 0]]], [0.82, [[-16, 0, 0], [40, 6, 0], -66, [30, 0, 6]]], [1.0, REST]],
	"rise": [[0.0, REST], [0.26, [[-20, -26, 0], [-24, -10, 16], -140, [30, 0, 8]]], [0.42, [[4, 14, 0], [92, 6, 0], -76, [-20, 0, 18]]], [0.55, [[14, 20, 0], [150, 10, 0], -14, [-34, 0, 26]]], [0.74, [[6, 8, 0], [80, 4, 4], -20, [-12, 0, 12]]], [1.0, REST]],
	"bash": [[0.0, REST], [0.26, [[6, 44, 0], [-10, 0, 14], 10, [40, -30, 10]]], [0.42, [[-20, -36, 0], [-34, 0, 18], 0, [92, 24, 0]]], [0.57, [[-20, -38, 0], [-36, 0, 18], 0, [90, 28, 0]]], [0.75, [[-8, -14, 0], [-10, 0, 8], 0, [44, 10, 4]]], [1.0, REST]],
	"kick": [[0.0, REST], [0.26, [[10, -40, 0], [40, 0, 40], -20, [40, 0, 40]]], [0.42, [[22, 30, -10], [20, 0, 66], -10, [-10, 0, 66]]], [0.56, [[22, 44, -10], [20, 0, 70], -10, [-16, 0, 70]]], [0.76, [[6, 14, -2], [10, 0, 24], 0, [0, 0, 24]]], [1.0, REST]],
	"spin": [[0.0, REST], [0.2, [[2, -50, 0], [84, -30, 0], -88, [60, 0, 40]]], [0.33, [[-6, 50, 0], [88, 0, 0], -92, [-10, 0, 76]]], [0.45, [[-8, 160, 0], [88, 10, 0], -92, [-20, 0, 80]]], [0.57, [[-8, 270, 0], [88, 10, 0], -92, [-20, 0, 80]]], [0.72, [[-6, 340, 0], [70, 10, 4], -80, [-10, 0, 40]]], [1.0, [[0, 360, 0], [4, 0, 2], 0, [4, 0, 2]]]],
	"claw_right": [[0.0, REST], [0.24, [[8, -34, 0], [120, -40, 20], 20, [10, 0, 16]]], [0.42, [[-20, 16, 0], [82, 26, 0], -40, [-26, 0, 22]]], [0.55, [[-22, 34, 0], [48, 50, 0], -50, [-34, 0, 26]]], [0.76, [[-8, 12, 0], [24, 14, 4], -10, [-8, 0, 10]]], [1.0, REST]],
	"claw_left": [[0.0, REST], [0.24, [[8, 34, 0], [10, 0, 16], 0, [120, -40, 20]]], [0.42, [[-20, -16, 0], [-26, 0, 22], 0, [82, 26, 0]]], [0.55, [[-22, -34, 0], [-34, 0, 26], 0, [48, 50, 0]]], [0.76, [[-8, -12, 0], [-8, 0, 10], 0, [24, 14, 4]]], [1.0, REST]],
	"claw_both": [[0.0, REST], [0.28, [[18, 0, 0], [140, -56, 20], 30, [140, -56, 20]]], [0.43, [[-30, 0, 0], [84, 24, 0], -40, [84, 24, 0]]], [0.6, [[-32, 0, 0], [56, 48, 0], -50, [56, 48, 0]]], [0.78, [[-10, 0, 0], [24, 10, 4], -10, [24, 10, 4]]], [1.0, REST]],
	"stab_right": [[0.0, REST], [0.24, [[4, -30, 0], [-6, 0, 20], -60, [50, 10, 0]]], [0.42, [[-18, 30, 0], [92, 8, 0], -92, [-24, 0, 18]]], [0.55, [[-18, 32, 0], [92, 8, 0], -92, [-26, 0, 20]]], [0.75, [[-6, 10, 0], [36, 0, 8], -40, [0, 0, 8]]], [1.0, REST]],
	"stab_left": [[0.0, REST], [0.24, [[4, 30, 0], [50, 10, 0], -60, [-6, 0, 20]]], [0.42, [[-18, -30, 0], [-24, 0, 18], -40, [92, 8, 0]]], [0.55, [[-18, -32, 0], [-26, 0, 20], -40, [92, 8, 0]]], [0.75, [[-6, -10, 0], [0, 0, 8], -20, [36, 0, 8]]], [1.0, REST]],
	"cross": [[0.0, REST], [0.26, [[10, 0, 0], [84, -66, 0], -80, [84, -66, 0]]], [0.42, [[-20, 0, 0], [88, 20, 0], -92, [88, 20, 0]]], [0.55, [[-24, 0, 0], [80, 54, 0], -96, [80, 54, 0]]], [0.75, [[-8, 0, 0], [40, 20, 4], -50, [40, 20, 4]]], [1.0, REST]],
	"beat_right": [[0.0, REST], [0.24, [[8, -20, 0], [156, -14, 0], 30, [40, 0, 10]]], [0.42, [[-14, 14, 0], [66, 8, 0], -70, [70, 0, 10]]], [0.55, [[-16, 16, 0], [54, 8, 0], -76, [90, 0, 10]]], [0.76, [[-6, 6, 0], [40, 0, 4], -30, [50, 0, 6]]], [1.0, REST]],
	"beat_left": [[0.0, REST], [0.24, [[8, 20, 0], [40, 0, 10], 0, [156, -14, 0]]], [0.42, [[-14, -14, 0], [70, 0, 10], 0, [66, 8, 0]]], [0.55, [[-16, -16, 0], [90, 0, 10], 10, [54, 8, 0]]], [0.76, [[-6, -6, 0], [50, 0, 6], 0, [40, 0, 4]]], [1.0, REST]],
	"beat_both": [[0.0, REST], [0.3, [[22, 0, 0], [172, -10, 0], 40, [172, -10, 0]]], [0.44, [[-34, 0, 0], [62, 6, 0], -80, [62, 6, 0]]], [0.62, [[-36, 0, 0], [52, 6, 0], -86, [52, 6, 0]]], [0.8, [[-12, 0, 0], [36, 0, 4], -30, [36, 0, 4]]], [1.0, REST]]}
## Throws and shots, shorter to write: drawn back, then let go. The rest of the movement follows from those two.
const THROWS := {
	"hurl": [[[8, -72, 0], [58, -88, 10], -30, [40, 30, 10]], [[-14, 46, 0], [82, 40, 0], -80, [-30, 0, 30]]],
	"hurl_back": [[[4, 62, 0], [72, 74, 0], -60, [-10, 0, 20]], [[-10, -40, 0], [86, -46, 0], -88, [30, 0, 34]]],
	"write_down": [[[4, -8, 0], [150, 4, 0], -20, [78, 10, 0]], [[-10, 8, 0], [70, 14, 0], -104, [82, 6, 0]]],
	"write_across": [[[2, 24, 0], [96, 44, 0], -70, [78, 10, 0]], [[-6, -18, 0], [92, -34, 0], -84, [80, -4, 0]]],
	"bolt": [[[20, -46, 0], [178, -20, 14], -80, [96, 16, 0]], [[-32, 40, 0], [74, 14, 0], -100, [-50, 0, 24]]],
	"bolt_low": [[[4, -70, 0], [-40, -20, 34], -96, [84, 0, 0]], [[-20, 44, 0], [88, 16, 0], -92, [-44, 0, 30]]],
	"draw": [[[0, 62, 0], [90, 0, 0], 0, [88, 34, 0]], [[-2, 56, 0], [92, 0, 0], 0, [60, -60, 34]]],
	"hiss_right": [[[22, -30, 0], [-20, 0, 30], 0, [-20, 0, 30]], [[-38, 18, 0], [-50, 0, 34], 0, [-46, 0, 34]]],
	"hiss_left": [[[22, 30, 0], [-20, 0, 30], 0, [-20, 0, 30]], [[-38, -18, 0], [-46, 0, 34], 0, [-50, 0, 34]]],
	"toss_over": [[[12, -28, 0], [170, -10, 10], -20, [30, 0, 40]], [[-18, 22, 0], [64, 10, 0], -96, [100, 0, 30]]],
	"toss_under": [[[-10, 26, 0], [20, 0, 10], -60, [-46, 0, 16]], [[8, -20, 0], [60, 0, 14], -40, [112, 8, 0]]],
	"crescent": [[[4, -64, 8], [92, -84, 0], 0, [100, 40, 0]], [[-6, 38, -6], [96, 52, 0], -30, [-20, 0, 70]]],
	"crescent_back": [[[4, 64, -8], [92, 84, 0], 0, [-10, 0, 70]], [[-6, -34, 6], [100, -50, 0], -30, [104, 30, 0]]],
	"rivet": [[[16, -12, 0], [160, -10, 0], 50, [84, 14, 0]], [[-22, 10, 0], [72, 14, 0], -84, [70, 20, 0]]],
	"rivet_side": [[[4, -56, 0], [84, -80, 0], -60, [80, 10, 0]], [[-12, 24, 0], [82, 24, 0], -90, [76, 16, 0]]],
	"noon": [[[6, 0, 0], [96, 0, 0], 8, [20, 0, 60]], [[-10, 0, 0], [164, 0, 0], -64, [30, 0, 78]]],
	"dawn": [[[-8, -24, 0], [40, -10, 20], -10, [70, 0, 30]], [[2, 14, 0], [104, 6, 0], -72, [120, 0, 30]]],
	"feather": [[[6, 40, 0], [30, 0, 10], 0, [118, 84, 0]], [[-10, -26, 0], [10, 0, 24], 0, [92, -40, 0]]],
	"feather_back": [[[10, -20, 0], [30, 0, 10], 0, [176, 10, 0]], [[-16, 16, 0], [6, 0, 24], 0, [74, 6, 0]]],
	"flourish": [[[10, -34, -6], [148, -40, 20], 30, [-10, 0, 40]], [[-16, 30, 8], [86, 30, 0], -86, [-40, 0, 56]]],
	"flourish_low": [[[-14, 38, 6], [30, 60, 0], -90, [20, 0, 50]], [[8, -28, -8], [104, -40, 0], -70, [-30, 0, 64]]],
	"torch_right": [[[8, -40, 0], [120, -60, 20], -10, [60, 20, 10]], [[-14, 34, 0], [80, 36, 0], -84, [20, 0, 40]]],
	"torch_left": [[[8, 40, 0], [60, 20, 10], -20, [120, -60, 20]], [[-14, -34, 0], [20, 0, 40], -10, [80, 36, 0]]],
	"snow_over": [[[16, 30, 0], [20, 0, 14], 0, [184, 0, 10]], [[-22, -24, 0], [10, 0, 26], 0, [66, 10, 0]]],
	"snow_side": [[[2, 58, 0], [30, 0, 14], -10, [66, -84, 0]], [[-8, -30, 0], [16, 0, 26], 0, [84, 40, 0]]],
	"draw_high": [[[14, 58, 0], [104, 0, 0], 8, [100, 40, 0]], [[8, 52, 0], [100, 0, 0], 4, [70, -70, 40]]],
	"draw_low": [[[-20, 66, 6], [84, 0, 0], -10, [80, 36, 0]], [[-24, 60, 6], [86, 0, 0], -8, [40, -50, 44]]],
	"lob_skull": [[[14, -20, 6], [150, -20, 10], 30, [-20, 0, 20]], [[-22, 18, -4], [76, 10, 0], -70, [-40, 0, 34]]],
	"swat": [[[4, -56, 0], [70, -80, 0], -80, [30, 0, 20]], [[-10, 42, 6], [82, 58, 0], -94, [-20, 0, 40]]],
	"pour": [[[10, 14, 0], [40, 0, 12], 0, [120, 0, 10]], [[-20, -16, 0], [30, 0, 16], 0, [58, 0, 0]]],
	"ripple": [[[-8, -34, 0], [30, 0, 12], 0, [40, -60, 10]], [[-4, 34, 0], [24, 0, 20], 0, [70, 66, 0]]],
	"shoulder": [[[2, -22, 0], [86, 14, 0], -88, [70, 40, 0]], [[14, -26, 0], [98, 14, 0], -80, [78, 40, 0]]],
	"turn_ring": [[[4, -40, 0], [90, -40, 30], 0, [60, 0, 60]], [[-10, 30, 0], [94, 40, 0], 60, [-20, 0, 70]]],
	"turn_back": [[[4, 40, 0], [90, 50, 0], 60, [-20, 0, 70]], [[-10, -30, 0], [94, -30, 30], 0, [60, 0, 60]]],
	"scan": [[[4, 14, 0], [66, 30, 0], -30, [62, 20, 0]], [[-10, -8, 0], [104, -16, 10], -84, [58, 14, 0]]],
	"link": [[[6, -44, 0], [120, -50, 20], 0, [20, 0, 30]], [[-12, 30, 0], [84, 30, 0], -90, [-30, 0, 50]]],
	"link_back": [[[4, 44, 0], [70, 70, 0], -40, [-20, 0, 40]], [[-10, -30, 0], [88, -40, 0], -90, [40, 0, 40]]],
	"press": [[[8, -16, 0], [140, 0, 0], 40, [70, 30, 0]], [[-24, 10, 0], [72, 14, 0], -104, [76, 26, 0]]],
	"press_low": [[[-10, -30, 0], [10, -20, 16], -110, [70, 30, 0]], [[6, 22, 0], [96, 6, 0], -80, [76, 26, 0]]],
	"star_up": [[[-12, 10, 0], [30, 0, 12], -20, [20, 0, 20]], [[14, -10, 0], [168, -10, 10], -40, [-30, 0, 50]]],
	"star_side": [[[6, -50, 0], [80, -80, 0], -30, [20, 0, 40]], [[-10, 36, 0], [90, 50, 0], -80, [-20, 0, 60]]],
	"surge": [[[26, 0, 0], [40, 0, 50], 0, [40, 0, 50]], [[-34, 0, 0], [96, 10, 0], -40, [96, 10, 0]]],
	"coil": [[[6, 56, 10], [90, 60, 0], -10, [10, 0, 40]], [[-18, -40, -10], [84, -30, 0], -60, [60, 40, 0]]],
	"reap_out": [[[4, -52, 0], [64, -84, 0], -70, [30, 0, 16]], [[-12, 40, 0], [88, 40, 0], -90, [-20, 0, 34]]],
	"reap_back": [[[10, 44, 0], [100, 76, 0], -60, [-10, 0, 20]], [[-10, -34, 0], [84, -44, 0], -92, [30, 0, 30]]],
	"scatter": [[[-6, -40, 0], [16, -40, 10], -10, [40, 0, 16]], [[-2, 30, 0], [84, 34, 0], -70, [10, 0, 44]]],
	"flick": [[[-10, 16, 0], [36, 40, 0], -100, [20, 0, 30]], [[6, -14, 0], [112, -12, 0], -44, [6, 0, 50]]],
	"curse": [[[14, 0, 0], [60, 0, 10], 14, [150, 0, 24]], [[-26, 0, 0], [66, 0, 10], -34, [84, 14, 0]]],
	"rattle": [[[4, 20, 10], [96, 20, 0], 24, [-10, 0, 20]], [[-18, -14, -8], [84, 0, 0], -52, [-30, 0, 30]]],
	"needle": [[[4, 24, 0], [30, 0, 10], 0, [130, 50, 0]], [[-8, -30, 0], [16, 0, 16], 0, [88, 0, 0]]],
	"stitch": [[[-6, -30, 0], [24, 0, 10], 0, [40, -40, 20]], [[2, 26, 0], [16, 0, 16], 0, [96, 44, 0]]],
	"omen": [[[8, 18, 0], [44, 0, 14], 0, [60, 0, 10]], [[-12, -22, 0], [48, 0, 18], -8, [92, 0, 0]]],
	"omen_up": [[[-10, 8, 0], [44, 0, 14], 0, [30, 20, 0]], [[10, -8, 0], [50, 0, 18], 6, [140, 0, 14]]],
	"strum_down": [[[4, 10, 6], [74, 22, 0], -74, [104, 46, 0]], [[-4, -8, -6], [70, 22, 0], -70, [50, 40, 0]]],
	"strum_up": [[[-4, -8, -6], [70, 22, 0], -70, [44, 44, 0]], [[6, 12, 8], [78, 22, 0], -78, [118, 10, 16]]],
	"wingbeat": [[[14, 0, 0], [110, -40, 60], 0, [110, -40, 60]], [[-22, 0, 0], [70, 26, 0], -40, [70, 26, 0]]],
	"wingbeat_high": [[[-14, 0, 0], [-20, 0, 70], 0, [-20, 0, 70]], [[10, 0, 0], [140, 0, 20], -30, [140, 0, 20]]],
	"push_sun": [[[14, 0, 0], [56, 20, 0], 0, [56, 20, 0]], [[-26, 0, 0], [92, 8, 0], -14, [92, 8, 0]]],
	"lift_sun": [[[-22, 0, 0], [30, 14, 0], 0, [30, 14, 0]], [[8, 0, 0], [138, 8, 0], -20, [138, 8, 0]]],
	"cast_line": [[[8, 34, 0], [66, 30, 0], 0, [104, 70, 0]], [[-10, -34, 0], [58, 20, 0], 0, [88, -20, 0]]],
	"draw_line": [[[-4, -20, 0], [80, 40, 0], -10, [80, 40, 0]], [[-4, 16, 0], [84, -36, 0], -20, [84, -36, 0]]],
	"coin": [[[-6, 26, 0], [40, 0, 10], 0, [30, 0, 0]], [[-10, -26, 0], [40, 0, 12], 0, [82, 0, 0]]],
	"coin_high": [[[6, 10, 0], [40, 0, 10], 0, [110, 30, 0]], [[-4, -20, 0], [40, 0, 12], 0, [126, -20, 10]]]}
const LEGS := {"kick": [[0.0, 0, 0], [0.26, 30, -10], [0.42, 96, -14], [0.56, 92, -14], [0.76, 30, -4], [1.0, 0, 0]], "lunge": [[0.0, 0, 0], [0.28, 14, -14], [0.43, -34, 44], [0.62, -34, 44], [0.8, -12, 16], [1.0, 0, 0]], "slam": [[0.0, 0, 0], [0.3, -8, 10], [0.44, 26, -20], [0.64, 26, -20], [1.0, 0, 0]]}   # when, right leg, left leg: only for blows that need them

static func _q(pitch: float, yaw: float, out: float, side: float) -> Quaternion:   # side 1: a right arm, -1: a left one
	return Quaternion(Vector3.UP, deg_to_rad(yaw * side)) * Quaternion(Vector3.BACK, deg_to_rad(out * side)) * Quaternion(Vector3.RIGHT, deg_to_rad(minf(pitch, 158.0)))   # an arm lifted past its highest would come round from behind

static func poses(name_: String) -> Array:
	if POSES.has(name_): return POSES[name_]
	var back: Array = THROWS[name_][0]; var go: Array = THROWS[name_][1]
	return [[0.0, REST], [0.21, back], [0.3, _mix(back, go, 0.12)], [HIT, go], [0.6, _mix(back, go, 1.12)], [0.8, _mix(REST, go, 0.45)], [1.0, REST]]
static func _mix(a: Array, b: Array, k: float) -> Array:
	var out := []
	for i in a.size(): out.append(lerpf(a[i], b[i], k) if not a[i] is Array else _mix(a[i], b[i], k))
	return out

## An animation of one second: `where` names the path of each limb, `left` a champion whose weapon is in the left hand.
static func clip(name_: String, where: Dictionary, left := false) -> Animation:
	var an := Animation.new(); an.length = 1.0; var hand := -1.0 if left else 1.0; var tr := {}
	for limb in ["body", "head", "arm_right", "arm_left", "weapon"] + (["leg_right", "leg_left"] if LEGS.has(name_) else []):
		if where.has(limb): tr[limb] = an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(tr[limb], where[limb]); an.track_set_interpolation_type(tr[limb], Animation.INTERPOLATION_CUBIC)
	var put := func(limb: String, t: float, q: Quaternion): if tr.has(limb): an.rotation_track_insert_key(tr[limb], t, q)
	var mine := "arm_left" if left else "arm_right"; var other := "arm_right" if left else "arm_left"
	var bow := 0.45 if where.has("robe") else 1.0   # bend far in a long robe and the shins come through the front of it
	for p in poses(name_):
		var t: float = p[0]; var b: Array = p[1][0]; var arm: Array = p[1][1]; var tip: float = p[1][2]; var off: Array = p[1][3]
		put.call("body", t, Quaternion.from_euler(Vector3(deg_to_rad(b[0] * bow), deg_to_rad(b[1] * hand), deg_to_rad(b[2] * hand)))); put.call("head", t, Quaternion.from_euler(Vector3(deg_to_rad(b[0] * (0.4 - bow)), deg_to_rad(clampf(-b[1] * hand * 0.7, -40, 40) if name_ != "spin" else 0.0), 0)))
		put.call(mine, t, _q(arm[0], arm[1], arm[2], hand)); put.call(other, t, _q(off[0], off[1], off[2], -hand)); put.call("weapon", t, Quaternion(Vector3.RIGHT, deg_to_rad(tip - arm[0])))
	for p in (LEGS.get(name_, []) if bow == 1.0 else []): put.call("leg_right", p[0], Quaternion(Vector3.RIGHT, deg_to_rad(p[1]))); put.call("leg_left", p[0], Quaternion(Vector3.RIGHT, deg_to_rad(p[2])))
	return an
