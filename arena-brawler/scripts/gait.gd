class_name Gait
extends RefCounted
## How each champion carries themselves: laid over the walk and idle clips, so that a shape in the corner of your eye has a name.
## Only looks. Nobody is faster, taller or harder to hit for it.
const PLAIN := {
	"pace": 1.0,    # steps for the same ground: low is long and heavy, high is quick and small
	"legs": 1.0,    # how far the legs swing
	"hop": 0.03,    # how high each step carries them
	"roll": 2.0,    # side to side, in degrees
	"twist": 4.0,   # shoulders against hips
	"stoop": 0.0,   # leaning forward on the move
	"bend": 0.0,    # the same from the waist up
	"stand": 0.0,   # and standing still
	"thud": 0.0,    # the body sinks as the foot lands
	"hover": 0.0,   # never quite touching the floor
	"drift": 0.0,   # rocking on the spot, in degrees
	"beat": 1.2,    # how quickly they breathe, bob and rock
	"nod": 0.0,     # the head goes with each step, like a bird's
	"flap": 5.0, "beats": 1.0,   # wings: how far, how often
	"wag": 6.0,     # tails
	"both": false,  # both feet at once
	"skate": 0.0,   # long slides from side to side
}
const OF := {
	# the heavy ones
	"asag": {"pace": 0.62, "legs": 1.2, "roll": 8.0, "thud": 0.13, "twist": 7.0, "beat": 0.6},
	"polyphemus": {"pace": 0.7, "legs": 1.25, "roll": 6.0, "thud": 0.1, "stoop": 6.0, "stand": 3.0, "beat": 0.7},
	"geb": {"pace": 0.75, "legs": 1.0, "roll": 4.0, "thud": 0.07, "beat": 0.6, "nod": 5.0},
	"eitri": {"pace": 1.15, "legs": 1.1, "roll": 7.0, "thud": 0.06, "twist": 7.0},
	"fafnir": {"pace": 0.7, "legs": 1.3, "roll": 9.0, "thud": 0.08, "stoop": 10.0, "stand": 4.0, "nod": 8.0, "beat": 0.6},
	"raijin": {"pace": 0.9, "legs": 1.25, "hop": 0.12, "roll": 5.0, "thud": 0.08, "beat": 2.0},
	"thor": {"pace": 0.85, "legs": 1.2, "roll": 5.0, "thud": 0.06, "twist": 9.0},
	"hephaestus": {"pace": 0.9, "roll": 9.0, "thud": 0.05, "stoop": 5.0},
	"heimdall": {"pace": 0.85, "legs": 0.9, "roll": 1.5, "thud": 0.03, "stand": -2.0},
	"poseidon": {"pace": 0.85, "roll": 5.0, "drift": 2.0, "beat": 0.8},
	"hades": {"pace": 0.7, "legs": 0.6, "hop": 0.0, "roll": 1.0, "beat": 0.6},
	"xiuhtecuhtli": {"pace": 0.8, "roll": 4.0, "thud": 0.05, "stoop": 4.0, "stand": 3.0},
	# the soldiers
	"achilles": {"pace": 1.05, "legs": 1.2, "twist": 8.0, "stand": -3.0, "stoop": 6.0},
	"patroclus": {"pace": 1.1, "legs": 1.1, "stoop": 9.0, "stand": 3.0},
	"horus": {"pace": 0.9, "roll": 1.5, "stand": -3.0, "nod": 5.0, "flap": 4.0},
	"hou_yi": {"pace": 0.95, "twist": 5.0, "stand": -2.0},
	"uriel": {"legs": 0.25, "hop": 0.0, "hover": 0.14, "stoop": 6.0, "flap": 16.0, "beats": 1.7, "roll": 1.0},
	"itztlacoliuhqui": {"pace": 0.7, "legs": 0.8, "roll": 1.0, "nod": -4.0, "beat": 0.6},   # blindfolded: careful feet
	"dullahan": {"pace": 0.85, "legs": 1.35, "hop": 0.14, "stoop": 8.0, "roll": 2.0},   # a horse's gait
	"ek_chuah": {"pace": 1.05, "stoop": 10.0, "stand": 6.0, "roll": 5.0},   # a pack as big as he is
	# the quick ones
	"wukong": {"pace": 1.25, "legs": 1.2, "hop": 0.16, "roll": 6.0, "stoop": 8.0, "stand": 5.0, "beat": 2.2, "drift": 3.0, "wag": 22.0},
	"loki": {"pace": 1.0, "legs": 1.2, "hop": 0.18, "roll": 5.0, "twist": 9.0, "drift": 3.0},
	"ne_zha": {"pace": 1.4, "legs": 1.1, "hop": 0.06, "stoop": 14.0, "beat": 1.8},
	"atalanta": {"pace": 1.2, "legs": 1.35, "hop": 0.09, "stoop": 15.0, "stand": 5.0},
	"set": {"pace": 0.95, "legs": 1.1, "stoop": 12.0, "stand": 6.0, "wag": 14.0, "roll": 3.0},
	"camazotz": {"pace": 1.1, "stoop": 16.0, "stand": 9.0, "roll": 5.0, "flap": 12.0, "beats": 1.4, "hop": 0.08},
	"xochipilli": {"pace": 1.05, "hop": 0.13, "roll": 10.0, "twist": 12.0, "drift": 6.0, "beat": 2.0},   # never stops dancing
	"hun_batz": {"pace": 0.95, "legs": 1.2, "hop": 0.1, "roll": 9.0, "stoop": 14.0, "stand": 7.0, "wag": 18.0},
	"tuer_shen": {"both": true, "hop": 0.32, "legs": 1.0, "roll": 0.0, "stoop": 6.0, "pace": 0.95},
	"mephisto": {"pace": 0.85, "legs": 0.95, "roll": 3.0, "twist": 10.0, "stand": -4.0, "drift": 1.5},
	"barbatos": {"pace": 0.9, "legs": 1.25, "twist": 5.0, "stoop": 3.0, "hop": 0.05},
	"hyacinthus": {"pace": 1.15, "legs": 1.2, "hop": 0.1, "twist": 7.0},
	"skadi": {"skate": 0.22, "legs": 0.15, "hop": 0.0, "roll": 13.0, "twist": 14.0, "bend": 16.0, "pace": 0.5},
	# the proud ones
	"zeus": {"pace": 0.75, "roll": 2.0, "stand": -4.0, "twist": 8.0},
	"ra": {"pace": 0.7, "legs": 0.8, "roll": 1.0, "nod": 5.0, "stand": -3.0},
	"ishtar": {"pace": 0.9, "roll": 5.0, "twist": 11.0, "stand": -3.0, "flap": 3.0},
	"freya": {"pace": 1.0, "twist": 7.0, "hop": 0.05, "flap": 9.0},
	"calliope": {"pace": 0.9, "roll": 3.0, "twist": 6.0, "drift": 2.5, "beat": 1.0},
	"persephone": {"pace": 1.0, "legs": 0.8, "roll": 4.0, "twist": 7.0, "hop": 0.04},
	"thoth": {"pace": 0.9, "legs": 1.1, "nod": 12.0, "roll": 1.0},   # an ibis, wading
	"khepri": {"pace": 1.3, "legs": 0.8, "roll": 4.0, "flap": 7.0, "beats": 6.0, "nod": 4.0},
	"geshtinanna": {"pace": 0.95, "roll": 5.0, "twist": 5.0, "stoop": 3.0},
	"ah_puch": {"pace": 0.8, "legs": 1.2, "roll": 11.0, "twist": 3.0, "stoop": 7.0, "nod": 9.0, "drift": 3.0},   # nothing holds him together
	# those who do not walk
	"siren": {"legs": 0.3, "hop": 0.0, "hover": 0.08, "roll": 7.0, "drift": 5.0, "beat": 0.9},
	"medusa": {"hop": 0.0, "roll": 6.0, "twist": 14.0, "drift": 3.0, "beat": 0.9, "wag": 16.0},
	"tiamat": {"legs": 0.0, "hop": 0.0, "roll": 7.0, "twist": 12.0, "drift": 4.0, "beat": 0.7, "stoop": 5.0},
	"arachne": {"pace": 1.5, "legs": 0.7, "hop": 0.02, "roll": 3.0, "stoop": 6.0, "beat": 1.8},
	"charon": {"legs": 0.0, "hop": 0.0, "hover": 0.07, "roll": 5.0, "drift": 4.0, "beat": 0.8, "stoop": -4.0},
	"sequana": {"legs": 0.0, "hop": 0.0, "hover": 0.07, "roll": 4.0, "drift": 6.0, "beat": 1.1, "stoop": -7.0},
	"baba_yaga": {"legs": 0.0, "hop": 0.0, "hover": 0.16, "roll": 12.0, "drift": 5.0, "beat": 1.7, "stoop": 9.0},
	"pythia": {"legs": 0.0, "hop": 0.0, "hover": 0.12, "roll": 3.0, "drift": 5.0, "beat": 0.6, "nod": 0.0},
	"chang_e": {"legs": 0.25, "hop": 0.0, "hover": 0.16, "roll": 2.0, "drift": 3.0, "beat": 0.7, "stoop": 9.0},
	"hecate": {"legs": 0.3, "hop": 0.0, "hover": 0.1, "roll": 1.0, "drift": 2.0, "beat": 0.6, "stoop": 3.0},
	"khione": {"legs": 0.2, "hop": 0.0, "roll": 6.0, "twist": 9.0, "skate": 0.14, "pace": 0.45, "stoop": 4.0},
	"morana": {"legs": 0.4, "hop": 0.0, "roll": 5.0, "drift": 5.0, "beat": 0.6, "nod": -5.0, "pace": 0.7},
	"zurvan": {"legs": 0.0, "hop": 0.0, "hover": 0.1, "roll": 0.0, "twist": 0.0, "beat": 0.4},   # the floor goes by
	"quetzalcoatl": {"legs": 0.4, "hop": 0.0, "hover": 0.15, "roll": 7.0, "twist": 8.0, "flap": 14.0, "beats": 1.3, "wag": 16.0, "stoop": 10.0},
	"itzpapalotl": {"legs": 0.4, "hop": 0.05, "hover": 0.13, "roll": 4.0, "flap": 24.0, "beats": 2.4, "stoop": 8.0},
	"lilith": {"legs": 0.4, "hop": 0.0, "hover": 0.13, "roll": 2.0, "flap": 13.0, "beats": 0.9, "stoop": 12.0},
	"caer_ibormeith": {"legs": 0.2, "hop": 0.0, "hover": 0.1, "roll": 2.0, "drift": 3.0, "beat": 0.8, "flap": 15.0, "beats": 0.7, "stoop": 5.0},
	# Arthur's court, Bastet and Lakapati
	"arthur": {"pace": 0.85, "legs": 1.1, "roll": 2.5, "thud": 0.05, "twist": 6.0, "stand": -4.0, "beat": 0.9},   # a king does not hurry
	"galahad": {"pace": 0.95, "legs": 1.0, "roll": 1.5, "thud": 0.05, "stand": -3.0, "beat": 0.8},
	"lancelot": {"pace": 1.1, "legs": 1.25, "hop": 0.07, "twist": 8.0, "stoop": 8.0, "stand": -2.0},
	"mordred": {"pace": 1.0, "legs": 1.2, "roll": 5.0, "twist": 9.0, "stoop": 12.0, "stand": 7.0, "beat": 1.4},
	"gawain": {"pace": 0.85, "legs": 1.25, "roll": 6.0, "thud": 0.07, "twist": 9.0, "stoop": 5.0},
	"bastet": {"pace": 1.3, "legs": 1.15, "hop": 0.05, "roll": 4.0, "twist": 12.0, "stoop": 16.0, "stand": 8.0, "wag": 26.0, "beat": 1.0},
	"merlin": {"pace": 0.8, "legs": 0.8, "roll": 4.0, "drift": 2.0, "stoop": 8.0, "stand": 6.0, "nod": 5.0, "beat": 0.8},
	"morgan": {"legs": 0.35, "hop": 0.0, "hover": 0.09, "roll": 2.0, "drift": 3.0, "twist": 7.0, "beat": 0.7, "stoop": 4.0},
	"guinevere": {"pace": 0.95, "legs": 0.7, "roll": 2.0, "twist": 6.0, "stand": -3.0, "beat": 0.9},
	"lakapati": {"pace": 0.95, "legs": 1.0, "hop": 0.05, "roll": 5.0, "twist": 8.0, "drift": 2.0, "beat": 1.0},
	"cu_chulainn": {"pace": 1.2, "legs": 1.25, "hop": 0.09, "twist": 10.0, "stoop": 9.0, "stand": -2.0, "beat": 1.2},
	"riastrad": {"pace": 0.95, "legs": 1.35, "roll": 9.0, "thud": 0.09, "twist": 14.0, "stoop": 20.0, "stand": 13.0, "beat": 1.9},
	# seven Greeks, a Roman god, two friends from Sumer and a messenger
	"dionysus": {"pace": 0.9, "legs": 0.95, "hop": 0.05, "roll": 9.0, "drift": 5.0, "twist": 9.0, "stand": 2.0, "beat": 0.8},   # never quite sober
	"caeneus": {"pace": 0.85, "legs": 1.15, "roll": 3.0, "thud": 0.08, "twist": 6.0, "stoop": 3.0, "stand": -5.0, "beat": 0.8},
	"gilgamesh": {"pace": 0.85, "legs": 1.2, "roll": 4.0, "thud": 0.06, "twist": 9.0, "stand": -5.0, "beat": 0.8},
	"enkidu": {"pace": 1.05, "legs": 1.3, "roll": 7.0, "thud": 0.07, "twist": 13.0, "stoop": 16.0, "stand": 10.0, "beat": 1.1},   # ran with gazelles before he ran with men
	"zephyrus": {"legs": 0.3, "hop": 0.0, "hover": 0.16, "roll": 4.0, "drift": 5.0, "twist": 6.0, "beat": 0.9, "stoop": 12.0},
	"antinous": {"pace": 0.95, "legs": 0.95, "hop": 0.04, "roll": 3.0, "twist": 7.0, "stand": -1.0, "nod": 4.0, "beat": 0.8},
	"hermaphroditus": {"pace": 0.8, "legs": 0.75, "hop": 0.02, "roll": 3.0, "drift": 3.0, "twist": 6.0, "beat": 0.7},
	"ganymede": {"pace": 1.1, "legs": 1.05, "hop": 0.08, "roll": 4.0, "twist": 8.0, "beat": 1.1},
	"tiresias": {"pace": 0.75, "legs": 0.75, "roll": 3.0, "stoop": 7.0, "stand": 5.0, "nod": -4.0, "beat": 0.7},
	"asushunamir": {"pace": 1.05, "legs": 0.9, "hop": 0.05, "roll": 5.0, "drift": 3.0, "twist": 11.0, "stand": -3.0, "beat": 1.1},
}
const WAKE := {   # colour, and whether it lies there, falls, rises or spreads: small and soon gone, so that it never hides anything
	"asag": [Color(0.55, 0.54, 0.52), "lie"], "polyphemus": [Color(0.6, 0.52, 0.42), "lie"], "geb": [Color(0.42, 0.62, 0.3), "lie"], "fafnir": [Color(0.95, 0.76, 0.3), "lie"],
	"xiuhtecuhtli": [Color(1, 0.55, 0.2), "rise"], "raijin": [Color(0.6, 0.85, 1), "lie"], "thor": [Color(0.65, 0.8, 1), "lie"], "eitri": [Color(1, 0.6, 0.25), "rise"], "hephaestus": [Color(0.5, 0.46, 0.44), "rise"],
	"poseidon": [Color(0.4, 0.75, 0.95), "spread"], "hades": [Color(0.3, 0.75, 0.7), "rise"], "uriel": [Color(1, 0.7, 0.25), "rise"], "itztlacoliuhqui": [Color(0.8, 0.93, 1), "lie"], "dullahan": [Color(0.55, 1, 0.45), "rise"],
	"hyacinthus": [Color(0.62, 0.5, 0.95), "fall"], "persephone": [Color(0.98, 0.62, 0.75), "fall"], "ne_zha": [Color(1, 0.55, 0.3), "rise"], "set": [Color(0.88, 0.7, 0.42), "lie"], "xochipilli": [Color(0.98, 0.5, 0.45), "fall"],
	"skadi": [Color(0.92, 0.97, 1), "spread"], "khione": [Color(0.85, 0.95, 1), "fall"], "tiamat": [Color(0.3, 0.6, 0.95), "spread"], "sequana": [Color(0.5, 0.85, 0.9), "spread"], "charon": [Color(0.35, 0.6, 0.65), "spread"], "siren": [Color(0.45, 0.85, 0.9), "spread"],
	"caer_ibormeith": [Color(0.95, 0.97, 1), "fall"], "freya": [Color(1, 0.86, 0.6), "fall"], "morana": [Color(0.75, 0.85, 0.6), "fall"], "geshtinanna": [Color(0.5, 0.7, 0.35), "fall"], "ah_puch": [Color(0.85, 0.82, 0.7), "lie"],
	"mephisto": [Color(0.9, 0.2, 0.2), "rise"], "itzpapalotl": [Color(0.6, 0.45, 0.9), "fall"], "lilith": [Color(0.6, 0.42, 0.32), "fall"], "quetzalcoatl": [Color(0.3, 0.8, 0.6), "fall"], "ek_chuah": [Color(0.5, 0.33, 0.2), "lie"], "zurvan": [Color(1, 0.88, 0.5), "rise"], "hecate": [Color(0.75, 0.5, 1), "rise"],
	"chang_e": [Color(0.8, 0.88, 1), "fall"], "ra": [Color(1, 0.8, 0.35), "rise"], "baba_yaga": [Color(0.7, 0.62, 0.5), "spread"], "pythia": [Color(0.6, 0.85, 0.7), "rise"],
	"arthur": [Color(1, 0.82, 0.4), "rise"], "galahad": [Color(1, 0.95, 0.85), "rise"], "mordred": [Color(0.6, 0.12, 0.16), "fall"], "gawain": [Color(0.42, 0.7, 0.3), "fall"], "merlin": [Color(0.6, 0.7, 1), "fall"],
	"morgan": [Color(0.2, 0.3, 0.28), "fall"], "guinevere": [Color(1, 0.45, 0.5), "fall"], "lakapati": [Color(0.62, 0.85, 0.35), "spread"],
	"riastrad": [Color(0.95, 0.16, 0.2), "rise"],
	"dionysus": [Color(0.62, 0.3, 0.8), "fall"], "zephyrus": [Color(0.75, 1, 0.88), "spread"], "antinous": [Color(1, 0.5, 0.58), "fall"], "hermaphroditus": [Color(0.5, 0.8, 1), "spread"], "ganymede": [Color(1, 0.86, 0.45), "rise"],
	"tiresias": [Color(0.5, 0.85, 0.65), "fall"], "asushunamir": [Color(1, 0.6, 0.9), "rise"],
}
const MOST := 0.82               # a leg swings no further than this
var g: Dictionary; var hero := ""; var reach := 0.0   # from hip to floor
var soles: Array[PackedVector3Array] = []; var tall := 1.0; var floor_ := 0.0   # toe and heel of each foot, seen from the hip; how low they are when standing
var step := 0.0                  # where in the stride: half a turn a foot
var clock := randf() * 9.0; var flapped := randf() * TAU   # how far the wings are in their beat: added up, because the rate changes with every change of pace
var wings: Array[Node3D] = []; var tails: Array[Node3D] = []; var feet: Array[Node3D] = []
var up := 0.0; var side := 0.0; var tip := Vector3.ZERO    # what to lay over the whole body

func _init(who: String, root: Node3D) -> void:
	hero = who
	g = PLAIN.duplicate(); g.merge(OF.get(hero, {}), true)
	for n in ["wing_right", "wing_left"]: var w := root.find_child(n, true, false); if w: wings.append(w)
	for n in ["tail", "tail_mid", "tail_tip"]: var w := root.find_child(n, true, false); if w: tails.append(w)
	for n in ["leg_right", "leg_left"]: var w := root.find_child(n, true, false); if w: feet.append(w)

func plant(walk: Animation, root: Node3D, size: float) -> void:   # strides long and quick enough that a standing foot stays about where it was put, instead of sliding along
	if g.both or g.skate > 0.0 or g.legs < 0.6 or feet.is_empty() or not Heroes.DATA.has(hero): return
	var wide := 0.0
	for i in walk.get_track_count():
		if walk.track_get_type(i) == Animation.TYPE_ROTATION_3D and String(walk.track_get_path(i)).contains("leg_right"):
			for k in walk.track_get_key_count(i): wide = maxf(wide, absf((walk.track_get_key_value(i, k) as Quaternion).get_euler().x))
	if wide < 0.05: return
	var speed: float = Heroes.DATA[hero].speed; reach = feet[0].position.y * size; var y := feet[0].get_parent(); while y != null and y != root: reach += (y as Node3D).position.y * size; y = y.get_parent()
	var goes := 4.0 * reach * sin(minf(wide * float(g.legs), MOST)) / walk.length * speed / 4.2 * float(g.pace)   # what one foot covers in a second
	var more := clampf(speed * 0.62 / maxf(goes, 0.1), 1.0, 2.8); var was: float = g.legs
	tall = size
	for l in feet:
		var box := AABB(); var some := false
		for m: MeshInstance3D in l.find_children("*", "MeshInstance3D", true, false):
			var x := Transform3D.IDENTITY; var n: Node = m
			while n != l: x = (n as Node3D).transform * x; n = n.get_parent()
			var b := x * m.get_aabb(); box = b if not some else box.merge(b); some = true
		if some: var q := box.position; var e := box.end; soles.append(PackedVector3Array([Vector3(0, q.y, q.z), Vector3(0, q.y, e.z)])); floor_ = minf(floor_, q.y)
	g.legs = maxf(was, minf(was * pow(more, 0.6), MOST / wide)); more = clampf(more * was / float(g.legs), 1.0, 1.75); g.pace = float(g.pace) * more

func lay(m: FighterModel, dt: float, go: float, air: float) -> void:   # go: 0 standing, 1 on the move; air: off the ground
	clock += dt; go = clampf(go, 0, 1) * (1.0 - air); step = fposmod(step + dt * absf(m.pace) * TAU / 0.8 * signf(m.pace), TAU)
	var still := 1.0 - go; var s := sin(step); var lift := absf(cos(step)); var t := clock * float(g.beat) * 2.0
	if g.both:   # up, with the legs coming forward, and then the floor goes by under them until the next one
		var k := fposmod(step, PI) / PI; var fly := clampf(k / 0.66, 0.0, 1.0); lift = sin(fly * PI); var way := smoothstep(0.0, 1.0, fly) if k < 0.66 else 1.0 - (k - 0.66) / 0.34
		for l in feet: l.quaternion = l.quaternion.slerp(Quaternion(Vector3.RIGHT, deg_to_rad(lerpf(-40, 40, way)) * float(g.legs)), go)
	elif g.legs != 1.0: for l in feet: l.quaternion = l.quaternion.slerp(Quaternion(l.quaternion.get_axis().normalized(), l.quaternion.get_angle() * float(g.legs)) if absf(l.quaternion.w) < 0.99999 else l.quaternion, go)
	up = float(g.hop) * lift * go - float(g.thud) * (1.0 if soles.is_empty() else 0.2) * (1.0 - lift) * go + float(g.hover) * (1.0 + 0.3 * sin(t)) * (1.0 - air)
	if soles.size() == feet.size() and air < 0.99:   # the lowest toe or heel stands on the floor, never in it
		var low := INF
		for i in feet.size(): for q in soles[i]: low = minf(low, (feet[i].quaternion * q).y)
		up += clampf(floor_ - low, -0.12, 0.4) * tall * (1.0 - air)
	side = float(g.skate) * s * go
	tip = Vector3(-deg_to_rad(float(g.stoop) * go * (-0.5 if m.backwards else 1.0) + float(g.stand) * still), 0.0, deg_to_rad(float(g.roll) * s * go + float(g.drift) * sin(t * 0.8) * still))
	if m.busy_blow <= 0.0: FighterModel._turn(m.chest, Vector3(-deg_to_rad(float(g.bend)) * go, deg_to_rad(float(g.twist)) * s * go, 0))
	if g.nod != 0.0: FighterModel._turn(m.head, Vector3(deg_to_rad(float(g.nod)) * cos(step * 2.0) * go, 0, 0))
	flapped = fposmod(flapped + dt * TAU * float(g.beats) * (1.0 + 0.5 * go + 0.8 * air), TAU); var beat := sin(flapped); var wide := deg_to_rad(float(g.flap)) * (1.0 + 0.5 * go + air)
	for i in wings.size(): FighterModel._turn(wings[i], Vector3(0, (beat * wide + deg_to_rad(12.0) * go) * (1.0 if i == 0 else -1.0), 0))
	for i in tails.size(): FighterModel._turn(tails[i], Vector3(0, deg_to_rad(float(g.wag)) * sin(clock * 3.0 + step * 0.0 - i * 0.9) * (0.5 + 0.5 * go), 0))

const PIECE := {"lie": "fx_smoke", "fall": "fx_petal", "spread": "fx_drop", "rise": "fx_glow"}   # the shared picture for each way of moving
static func wake(hero: String) -> CPUParticles3D:
	if Fx.off or not WAKE.has(hero): return null
	var w: Array = WAKE[hero]; var p := Effect._many(PIECE.get(w[1], "fx_glow"), 0.3, 7, 0.8, 0.5); p.color = Color(w[0], 0.8)
	p.local_coords = false; p.emitting = false; p.amount = 7; p.lifetime = 0.8; p.gravity = Vector3.ZERO; p.direction = Vector3.UP; p.spread = 25.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.3, 0.0, 0.3); p.angle_max = 180.0; p.scale_amount_min = 0.7; p.scale_amount_max = 1.3
	match w[1]:
		"rise": p.initial_velocity_min = 0.4; p.initial_velocity_max = 0.9
		"fall": p.emission_box_extents = Vector3(0.45, 0.35, 0.45); p.initial_velocity_max = 0.5; p.gravity = Vector3(0, -0.9, 0)
		"spread": p.spread = 90.0; p.flatness = 0.9; p.direction = Vector3.RIGHT; p.spread = 180.0; p.initial_velocity_min = 0.4; p.initial_velocity_max = 0.7
	var c := Curve.new(); c.add_point(Vector2(0, 1)); c.add_point(Vector2(1, 0)); p.scale_amount_curve = c; return p

static func farewell(m: Node3D, at: Vector3, b: Body) -> void:   # a champion falls: stone goes to rubble, petals blow away, water spreads, fire climbs
	if Fx.off: return
	Fx.burst(m, at + Vector3.UP, b.d.color, 18, 6.0, 0.16); scatter(m, at, b, 30, 1.3)

static func scatter(m: Node3D, at: Vector3, b: Body, n: int, secs: float) -> void:   # a little of what they are made of; also where they vanish, land and arrive
	if Fx.off: return
	var w: Array = WAKE.get(b.hero, [b.d.color, ""])
	if w[1] == "": Fx.burst(m, at + Vector3.UP, b.d.color.lightened(0.3), int(n * 0.6), 6.0, 0.14); return
	var p := Effect._many(PIECE[w[1]], 0.62 if w[1] == "lie" else 0.5, n, secs, 0.5); p.color = w[0]
	if w[1] == "lie": var chunk := Fx.pebble(Vector3(0.3, 0.26, 0.3)).duplicate() as Mesh; chunk.surface_set_material(0, Fx.plain(w[0])); p.mesh = chunk   # what is heavy falls in lumps
	p.one_shot = true; p.explosiveness = 0.95; p.amount = n; p.lifetime = secs; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.4, 0.7, 0.4); p.angle_max = 360.0; p.angular_velocity_max = 220.0; p.scale_amount_min = 0.5; p.scale_amount_max = 1.2
	match w[1]:
		"lie": p.direction = Vector3.UP; p.spread = 60.0; p.initial_velocity_min = 2.0; p.initial_velocity_max = 4.5; p.gravity = Vector3(0, -12, 0)
		"fall": p.direction = Vector3(0.4, 1, 0); p.spread = 70.0; p.initial_velocity_min = 1.5; p.initial_velocity_max = 4.0; p.gravity = Vector3(1.2, -1.6, 0); p.damping_max = 2.0
		"spread": p.direction = Vector3.RIGHT; p.spread = 180.0; p.flatness = 1.0; p.emission_box_extents = Vector3(0.3, 0.05, 0.3); p.initial_velocity_min = 2.0; p.initial_velocity_max = 5.0; p.gravity = Vector3.ZERO; p.damping_min = 3.0; p.damping_max = 5.0
		"rise": p.direction = Vector3.UP; p.spread = 14.0; p.initial_velocity_min = 2.0; p.initial_velocity_max = 6.0; p.gravity = Vector3(0, 0.5, 0)
	var c := Curve.new(); c.add_point(Vector2(0, 1)); c.add_point(Vector2(0.6, 0.9)); c.add_point(Vector2(1, 0)); p.scale_amount_curve = c
	p.emitting = false; m.add_child(p); p.global_position = at + Vector3.UP * (0.8 if w[1] != "spread" else 0.1); p.restart(); p.finished.connect(p.queue_free)
	if w[1] == "spread": Fx.ring(m, at + Vector3.UP * 0.1, 0.8 + n * 0.04, w[0])

static func entrance(hero: String) -> String:   # how they come into the arena when a round begins
	var g: Dictionary = OF.get(hero, {}); var w: String = WAKE.get(hero, [0, ""])[1]
	if hero in ["asag", "geb", "persephone", "ah_puch", "geshtinanna", "morana", "hades", "hyacinthus"]: return "rise"
	if hero in ["zeus", "thor", "raijin", "loki", "thoth", "zurvan", "hecate", "mephisto", "ishtar", "medusa"]: return "flash"
	if g.get("flap", 0.0) > 0.0 or hero in ["wukong", "tuer_shen", "chang_e", "camazotz", "polyphemus", "arachne", "baba_yaga", "hou_yi", "hephaestus", "freya", "heimdall"]: return "drop"
	if w == "spread": return "glide"
	return "run"
