class_name Stance
extends Node
## How a fighter stands when nothing is happening: in the menus and at the end of a match. Laid over the idle clip, so they still breathe.
## Degrees around x (forward and up), y (turn left), z (out to the fighter's right)
const OF := {
	"hades": {"body": [-3, 14, 0], "head": [-4, -16, 0], "arm_right": [10, 0, 20], "weapon": [-10, 0, -20], "arm_left": [-14, 0, -20], "leg_right": [-2, 0, 3], "leg_left": [2, 8, -3]},
	"achilles": {"body": [-4, -20, 0], "head": [0, 22, 0], "arm_right": [-6, 0, 22], "weapon": [6, 0, -20], "arm_left": [48, 0, -14], "leg_right": [-14, -8, 9], "leg_left": [20, 8, -8], "shin_left": [-22, 0, 0], "shin_right": [-4, 0, 0]},
	"hou_yi": {"body": [-4, 22, 0], "head": [-4, -26, 0], "arm_right": [16, 0, 12], "arm_left": [-12, 0, -24], "leg_right": [8, -6, 12], "leg_left": [-6, 14, -12], "shin_right": [-8, 0, 0]},
	"horus": {"body": [-5, -12, 0], "head": [-5, 16, 0], "arm_right": [12, 0, 26], "weapon": [-12, 0, -26], "arm_left": [26, 0, -20], "leg_right": [-1, -6, 3], "leg_left": [2, 8, -3], "shin_left": [-3, 0, 0]},
	"hyacinthus": {"body": [-2, -16, 5], "head": [-2, 20, -9], "arm_right": [-16, 0, 16], "arm_left": [14, 0, -20], "leg_right": [-3, -4, 3], "leg_left": [16, 14, -10], "shin_left": [-26, 0, 0]},
	"hun_batz": {"body": [7, 16, -4], "head": [-9, -14, 11], "arm_right": [28, 0, 24], "weapon": [10, 0, -10], "arm_left": [18, 0, -34], "leg_right": [16, -12, 14], "leg_left": [4, 16, -14], "shin_right": [-26, 0, 0], "shin_left": [-14, 0, 0]},
	"atalanta": {"body": [-2, 20, -4], "head": [-2, -24, 5], "arm_right": [-14, 0, 14], "arm_left": [16, 0, -16], "leg_right": [16, -10, 7], "leg_left": [-6, 10, -7], "shin_right": [-24, 0, 0]},
	"zeus": {"body": [-6, -14, 0], "head": [-4, 16, 0], "arm_right": [62, 0, 4], "weapon": [-20, 0, -20], "arm_left": [-10, 0, -26], "leg_right": [-3, -6, 8], "leg_left": [8, 8, -8], "shin_left": [-8, 0, 0]},
	"hephaestus": {"body": [3, 12, 0], "head": [-5, -14, 0], "arm_right": [24, 0, 18], "weapon": [6, 0, -14], "arm_left": [-6, 0, -26], "leg_right": [-3, -8, 12], "leg_left": [6, 10, -12], "shin_left": [-6, 0, 0]},
	"loki": {"body": [2, -22, 7], "head": [3, 26, -14], "arm_right": [36, 0, 24], "arm_left": [-12, 0, -30], "leg_right": [-4, -6, 3], "leg_left": [20, 18, -11], "shin_left": [-32, 0, 0]},
	"chang_e": {"body": [-3, 18, 4], "head": [5, -14, -9], "arm_right": [18, 0, 20], "weapon": [-14, 0, -16], "arm_left": [30, 0, -26]},
	"persephone": {"body": [-1, -14, 5], "head": [3, 16, -10], "arm_right": [14, 0, 14], "weapon": [-14, 0, -14], "arm_left": [-6, 0, -26], "leg_left": [10, 10, -3], "shin_left": [-18, 0, 0]},
	"ah_puch": {"body": [8, 14, -5], "head": [-4, -16, 14], "arm_right": [22, 0, 16], "weapon": [-22, 0, -14], "arm_left": [34, 0, -30], "leg_right": [8, -10, 10], "leg_left": [-4, 14, -8], "shin_right": [-20, 0, 0], "shin_left": [-6, 0, 0]},
	"charon": {"body": [9, 10, 0], "head": [2, -14, 6], "arm_right": [26, 0, 14], "weapon": [-32, 0, -14], "arm_left": [6, 0, -12]},
	"xochipilli": {"body": [-6, -18, 7], "head": [-7, 20, -12], "arm_right": [40, 0, 34], "weapon": [-20, 0, -20], "arm_left": [64, 0, -58], "leg_right": [-3, -8, 5], "leg_left": [24, 20, -10], "shin_left": [-40, 0, 0]},
	"poseidon": {"body": [-5, -16, 0], "head": [-3, 20, 0], "arm_right": [16, 0, 30], "weapon": [-16, 0, -30], "arm_left": [-14, 0, -26], "leg_right": [-3, -6, 8], "leg_left": [9, 10, -8], "shin_left": [-10, 0, 0]},
	"polyphemus": {"body": [7, 14, 4], "head": [-10, -16, -8], "arm_right": [-8, 0, 16], "weapon": [52, 0, -10], "arm_left": [14, 0, -26], "leg_right": [4, -10, 9], "leg_left": [-3, 12, -9], "shin_right": [-10, 0, 0]},
	"heimdall": {"body": [-4, 16, 0], "head": [-2, -26, 0], "arm_right": [24, 0, 14], "weapon": [-24, 0, -14], "arm_left": [34, 0, -12], "leg_right": [-3, -8, 9], "leg_left": [8, 12, -9], "shin_left": [-9, 0, 0]},
	"medusa": {"body": [-4, -16, 7], "head": [2, 22, -12], "arm_right": [36, 0, 34], "arm_left": [8, 0, -34]},
	"camazotz": {"body": [14, -14, 0], "head": [-16, 18, 8], "arm_right": [24, 0, 30], "arm_left": [30, 0, -34], "leg_right": [18, -12, 10], "leg_left": [2, 16, -10], "shin_right": [-34, 0, 0], "shin_left": [-16, 0, 0]},
	"patroclus": {"body": [-3, 18, 3], "head": [-2, -20, -6], "arm_right": [-8, 0, 18], "weapon": [8, 0, -16], "arm_left": [34, 0, -12], "leg_right": [12, -10, 7], "leg_left": [-5, 12, -7], "shin_right": [-18, 0, 0]},
	"ne_zha": {"body": [-4, -20, 6], "head": [2, 24, -12], "arm_right": [18, 0, 30], "weapon": [-18, 0, -44], "arm_left": [-16, 0, -34], "leg_right": [-3, -6, 5], "leg_left": [30, 18, -10], "shin_left": [-52, 0, 0]},
	"set": {"body": [-6, -14, 0], "head": [6, 18, 0], "arm_right": [20, 0, 26], "weapon": [-20, 0, -26], "arm_left": [-12, 0, -26], "leg_right": [-3, -8, 9], "leg_left": [12, 12, -9], "shin_left": [-14, 0, 0]},
	"ra": {"body": [-5, 12, 0], "head": [-3, -14, 0], "arm_right": [22, 0, 20], "weapon": [-22, 0, -20], "arm_left": [56, 0, -26], "leg_right": [-2, -4, 3], "leg_left": [3, 6, -3]},
	"freya": {"body": [-3, 18, -4], "head": [-2, -22, 7], "arm_right": [18, 0, 22], "weapon": [-18, 0, -28], "arm_left": [-12, 0, -30], "leg_right": [-3, -6, 4], "leg_left": [14, 12, -7], "shin_left": [-20, 0, 0]},
	"thor": {"body": [-5, -16, 0], "head": [-3, 18, -5], "arm_right": [-6, 0, 24], "arm_left": [-12, 0, -32], "leg_right": [-4, -8, 13], "leg_left": [9, 12, -13], "shin_left": [-10, 0, 0]},
	"sun_wukong": {"body": [4, 20, -8], "head": [-7, -18, 16], "arm_right": [22, 0, 34], "weapon": [-10, 0, -52], "arm_left": [66, 0, -30], "leg_right": [-3, -8, 8], "leg_left": [34, 20, -10], "shin_left": [-58, 0, 0]},
	"pythia": {"body": [-3, 14, 3], "head": [5, -14, -9], "arm_right": [24, 0, 18], "weapon": [-24, 0, -18], "arm_left": [54, 0, -30]},
	"siren": {"body": [-3, -16, 7], "head": [-5, 20, -13], "arm_right": [44, 0, -4], "arm_left": [14, 0, -12]},
	"arachne": {"body": [-3, 16, -4], "head": [5, -18, 9], "arm_right": [36, 0, 26], "weapon": [-26, 0, -20], "arm_left": [50, 0, -34]},
	"quetzalcoatl": {"body": [-6, -14, 0], "head": [-3, 18, 5], "arm_right": [20, 0, 26], "weapon": [-20, 0, -26], "arm_left": [58, 0, -46], "leg_right": [-3, -6, 6], "leg_left": [8, 10, -6], "shin_left": [-10, 0, 0]},
	"xiuhtecuhtli": {"body": [-5, 16, 0], "head": [-3, -20, 0], "arm_right": [18, 0, 22], "weapon": [-18, 0, -22], "arm_left": [-10, 0, -28], "leg_right": [-3, -8, 9], "leg_left": [10, 12, -10], "shin_left": [-12, 0, 0]},
	"khepri": {"body": [-3, 14, 0], "head": [-4, -16, 6], "arm_right": [14, 0, 20], "weapon": [-14, 0, -20], "arm_left": [38, 0, -30], "leg_right": [-3, -8, 7], "leg_left": [9, 12, -7], "shin_left": [-14, 0, 0]}}
var parts := []                        # each: [joint, what is added, where the clip has it, where it was last left]
var amount := 1.0
var hero := ""; var elbows: Array[Elbow] = []
const BEND := {"zeus": [1.0, 0.7], "loki": [0.9, 1.0], "xochipilli": [0.9, 1.1], "achilles": [0.5, 0.3], "hou_yi": [0.8, 0.4], "horus": [0.6, 0.3], "thor": [0.7, 1.3], "sun_wukong": [0.8, 1.9], "medusa": [1.3, 1.2], "pythia": [0.6, 1.2], "arachne": [1.0, 1.3], "quetzalcoatl": [0.5, 1.0], "ra": [0.5, 1.2], "siren": [1.5, 1.2], "camazotz": [1.0, 1.1], "heimdall": [0.7, 0.5], "patroclus": [0.4, 0.4], "ne_zha": [0.8, 0.9]}   # how far each arm is folded, right and left

static func take(x: Node3D, hero_: String) -> void:
	if not OF.has(hero_): return
	var s := Stance.new(); s.hero = hero_; s.process_priority = 50   # after the clip has moved everything
	for k: String in OF[hero_]:
		var j := x.find_child(k, true, false) as Node3D
		if j: var d: Array = OF[hero_][k]; s.parts.append([j, Quaternion.from_euler(Vector3(deg_to_rad(d[0]), deg_to_rad(d[1]), deg_to_rad(d[2]))), j.quaternion, j.quaternion])
	s.elbows = Elbow.on(x); x.add_child(s)

func _process(dt: float) -> void:
	var ap: AnimationPlayer = get_parent().find_child("AnimationPlayer", true, false)
	var show_ := ap != null and not "idle" in ap.current_animation   # a gesture speaks for itself
	amount = move_toward(amount, 0.35 if show_ else 1.0, dt * 2.5)
	for e in elbows: e.undo()
	for p in parts:
		var j: Node3D = p[0]
		if not j.quaternion.is_equal_approx(p[3]): p[2] = j.quaternion   # the clip has written here since. If not, it leaves this joint alone
		j.quaternion = (p[2] as Quaternion) * Quaternion.IDENTITY.slerp(p[1], amount); p[3] = j.quaternion
	for e in elbows: e.pose(lerpf(0.5, BEND.get(hero, [0.6, 0.6])[0 if e.arm.name == "arm_right" else 1], amount), 0.4)
