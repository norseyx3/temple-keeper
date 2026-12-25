class_name Beasts
## Creatures and things that run or fly at people, built from round pieces. Four-legged ones share a skeleton and differ in size, head and colours; their legs swing when Summon moves them.
const KNOWS := ["hound", "wolf", "ghosthound", "rider_night", "rider_sun", "poodle", "boar", "cat", "stoneling", "goose", "egg", "basin", "name", "coach", "star8", "lion", "brine", "viper", "sting", "mushussu", "scorp", "bullman", "stormcrow", "fishman", "bull", "sickle", "ropes", "goldring", "xiuhcoatl", "glassknife", "doe", "nightowl", "nightwind", "imp", "cacao", "ball", "pointer", "stag", "trumpeter", "moment", "twins", "dust", "syllable", "scroll", "ships", "magpie", "silver", "swanpair", "dreamer", "wedge", "grapes", "tablet"]
const RUNS := ["hound", "wolf", "ghosthound", "rider_night", "rider_sun", "poodle", "boar", "cat", "stoneling", "goose", "coach", "lion", "mushussu", "scorp", "bullman", "fishman", "bull", "viper", "stormcrow", "xiuhcoatl", "doe", "nightowl", "imp", "pointer", "stag", "trumpeter", "magpie", "swanpair"]

static func bit(o: Node3D, size: Vector3, c: Color, at := Vector3.ZERO, lit := false, turn := Vector3.ZERO) -> Node3D:
	var b := Fx.block(size, c, at, lit); b.rotation = turn; o.add_child(b); return b
static func flesh(o: Node3D, line: Array, c: Color, lit := false) -> Node3D: var b := Fx.limb(line, c, lit); o.add_child(b); return b
static func orb(o: Node3D, size: float, c: Color, at: Vector3, lit := true) -> void: o.add_child(Fx.ball(Vector3.ONE * size, c, at, lit))
static var hoofed := false   # what the next legs stand on: hoofs, or paws
const HOOFS := ["rider_night", "rider_sun", "coach", "bull", "bullman", "doe", "stag", "boar"]
static func leg(o: Node3D, size: Vector3, c: Color, hip: Vector3, i: int, lit := false) -> void:   # hangs from the hip, and swings there: thigh, shin, and a foot turned forward
	var h := Node3D.new(); h.name = "leg%d" % i; h.position = hip; h.set_meta("leg", i); o.add_child(h); var x := size.x; var y := size.y; var z := size.z
	if y < x: bit(h, size, c, Vector3(0, -y * 0.5, 0), lit); return
	if hip.z > 0.2: flesh(h, [[0, 0.12 * y, 0, x * 1.3, z * 1.9], [0, -0.28 * y, -0.12 * y, x * 1.02, z * 1.2], [0, -0.56 * y, 0.12 * y, x * 0.62, z * 0.68], [0, -0.88 * y, 0.02 * y, x * 0.54, z * 0.56]], c, lit)   # a hind leg: haunch, knee forward, hock back
	else: flesh(h, [[0, 0.12 * y, 0, x * 1.2, z * 1.55], [0, -0.38 * y, 0.06 * y, x * 0.84, z * 0.92], [0, -0.6 * y, -0.02 * y, x * 0.64, z * 0.66], [0, -0.88 * y, 0, x * 0.54, z * 0.56]], c, lit)
	if hoofed: h.add_child(Fx.cone(Vector3(x * 1.05, y * 0.26, z * 1.15), c.darkened(0.45), Vector3(0, -y * 0.9, -z * 0.08), lit))
	else:
		flesh(h, [[0, -0.94 * y, 0.3 * z, x * 0.6, y * 0.1], [0, -0.92 * y, -0.15 * z, x * 0.95, y * 0.17], [0, -0.95 * y, -0.55 * z, x * 0.9, y * 0.1]], c.darkened(0.12), lit)
		for t in 3: h.add_child(Fx.ball(Vector3(x * 0.36, y * 0.1, z * 0.42), c.darkened(0.22), Vector3((t - 1) * x * 0.32, -0.95 * y, -z * (0.78 - 0.1 * absf(t - 1))), lit))
static func four(o: Node3D, c: Color, dark: Color, long: float, high: float, wide: float, lit := false) -> void:   # a body on four legs, feet on the floor: a deep chest, a narrower waist
	flesh(o, [[0, high * 0.82, long * 0.52, wide * 0.6, high * 0.32], [0, high * 0.85, long * 0.34, wide, high * 0.5], [0, high * 0.84, 0, wide * 0.88, high * 0.43], [0, high * 0.82, -long * 0.32, wide * 1.06, high * 0.56], [0, high * 0.92, -long * 0.52, wide * 0.68, high * 0.4]], c, lit); var i := 0
	for z in [-0.38, 0.38]: for s in [-1, 1]: leg(o, Vector3(wide * 0.34, high * 0.7, wide * 0.36), dark, Vector3(wide * 0.36 * s, high * 0.7, long * z), i if z < 0 else 3 - i, lit); i = (i + 1) % 2
static func snout(o: Node3D, k: Color, eye: Color, lit := false, ears := 1.0) -> void:   # a dog's or wolf's neck and head, from the shoulders up
	flesh(o, [[0, 0, 0.15, 0.48, 0.6], [0, 0.26, -0.18, 0.4, 0.48], [0, 0.44, -0.36, 0.36, 0.4]], k, lit)
	flesh(o, [[0, 0.5, -0.24, 0.34, 0.34], [0, 0.52, -0.46, 0.46, 0.42], [0, 0.45, -0.7, 0.27, 0.25], [0, 0.41, -0.98, 0.19, 0.16]], k.lightened(0.1), lit); flesh(o, [[0, 0.33, -0.6, 0.22, 0.08], [0, 0.25, -0.88, 0.14, 0.07]], Color(0.75, 0.2, 0.2), lit); orb(o, 0.12, Color(0.08, 0.06, 0.08), Vector3(0, 0.45, -1.06), false)
	for s in [-1, 1]: var e := Fx.cone(Vector3(0.18, 0.36 * ears, 0.12), k.darkened(0.12), Vector3(0.15 * s, 0.72 + 0.12 * ears, -0.36), lit); e.rotation = Vector3(0.15, 0, -0.18 * s); o.add_child(e); orb(o, 0.1, eye, Vector3(0.16 * s, 0.58, -0.62))
static func dog(o: Node3D, k: Color, eye: Color, fat := 1.0, lit := false, ears := 1.0) -> void:
	four(o, k, k.darkened(0.15), 1.7, 1.35, 0.6 * fat, lit); var h := Node3D.new(); h.position = Vector3(0, 1.22, -0.78); o.add_child(h); snout(h, k, eye, lit, ears)
	flesh(o, [[0, 1.16, 0.8, 0.16, 0.16], [0, 1.2, 1.1, 0.24 * fat, 0.26 * fat], [0, 1.4, 1.42, 0.2 * fat, 0.22 * fat], [0, 1.62, 1.56, 0.05, 0.05]], k.lightened(0.08), lit)
static func horse(o: Node3D, k: Color, mane: Color, eye: Color, head := true) -> void:
	four(o, k, k.darkened(0.2), 1.5, 1.5, 0.56); flesh(o, [[0, 1.4, 0.72, 0.12, 0.12], [0, 1.4, 1.05, 0.2, 0.22], [0, 1.05, 1.35, 0.14, 0.16], [0, 0.8, 1.42, 0.04, 0.05]], mane, true)
	if not head: flesh(o, [[0, 1.35, -0.55, 0.38, 0.56], [0, 1.72, -0.86, 0.3, 0.42]], k); orb(o, 0.34, mane, Vector3(0, 1.86, -0.94)); return
	flesh(o, [[0, 1.35, -0.55, 0.38, 0.58], [0, 1.78, -0.9, 0.27, 0.42], [0, 2.06, -1.08, 0.23, 0.3]], k); flesh(o, [[0, 2.12, -1.02, 0.22, 0.24], [0, 2.08, -1.22, 0.27, 0.3], [0, 1.9, -1.48, 0.18, 0.19], [0, 1.8, -1.62, 0.19, 0.17]], k.lightened(0.1)); flesh(o, [[0, 2.3, -1.06, 0.08, 0.16], [0, 2.08, -0.76, 0.1, 0.3], [0, 1.65, -0.42, 0.08, 0.24]], mane, true)
	for s in [-1, 1]: orb(o, 0.09, eye, Vector3(0.12 * s, 2.13, -1.27)); o.add_child(Fx.cone(Vector3(0.09, 0.2, 0.08), k, Vector3(0.09 * s, 2.34, -1.08)))

static func swan() -> Node3D:   # in flight, neck out
	var h := Node3D.new(); var w0 := Color(0.82, 0.88, 0.98); flesh(h, [[0, 1.16, -0.5, 0.2, 0.2], [0, 1.1, -0.15, 0.44, 0.4], [0, 1.1, 0.25, 0.38, 0.32], [0, 1.16, 0.66, 0.3, 0.06]], w0)
	flesh(h, [[0, 1.16, -0.42, 0.2, 0.2], [0, 1.2, -0.75, 0.13, 0.13], [0, 1.3, -1.05, 0.12, 0.12], [0, 1.33, -1.24, 0.19, 0.18], [0, 1.3, -1.38, 0.1, 0.09]], w0); flesh(h, [[0, 1.3, -1.38, 0.11, 0.08], [0, 1.27, -1.58, 0.05, 0.03]], Color(1, 0.6, 0.2), true); for s in [-1, 1]: orb(h, 0.045, Color(0.08, 0.08, 0.12), Vector3(0.085 * s, 1.37, -1.28), false)
	for s in [-1, 1]: var w := Node3D.new(); w.position = Vector3(0.2 * s, 1.2, 0); w.set_meta("side", s); w.name = "wing%d" % s; h.add_child(w); w.add_child(Fx.cut("birdwing", Vector3(1.3, 0.12, 0.85), w0, Vector3(0.62 * s, 0, 0.05), false, s)); w.add_child(Fx.cut("birdwing", Vector3(0.8, 0.17, 0.46), Color(0.62, 0.75, 0.96), Vector3(0.5 * s, 0, -0.02), false, s))
	return h
static func make(look: String) -> Node3D:
	var n := Node3D.new(); var o := Node3D.new(); n.add_child(o); o.position.y = -0.92; var c: Color = Fx.LOOK_COL.get(look, Color.WHITE); hoofed = look in HOOFS
	match look:
		"hound":   # Cerberus: one body, three heads that each look for themselves
			o.scale = Vector3.ONE * 1.12; var k := Color(0.26, 0.21, 0.33); four(o, k, k.darkened(0.15), 1.9, 1.45, 0.95); flesh(o, [[0, 1.25, 0.9, 0.18, 0.18], [0, 1.4, 1.25, 0.16, 0.16], [0, 1.8, 1.5, 0.05, 0.05]], k)
			for i in 3: var h := Node3D.new(); h.position = Vector3((i - 1) * 0.42, 1.3 + (0.22 if i == 1 else 0.0), -0.8); h.rotation.y = -(i - 1) * 0.5; o.add_child(h); snout(h, k.lightened(0.05), Color(1, 0.5, 0.2)); h.add_child(Fx.hoop(0.27, 0.09, Color(0.95, 0.7, 0.3), Vector3(0, 0.16, -0.06), false)); h.get_child(-1).rotation.x = 0.9
		"wolf": o.scale = Vector3.ONE * 1.3; var k := Color(0.42, 0.46, 0.56); dog(o, k, c, 1.2); flesh(o, [[0, 1.3, -0.3, 0.7, 0.66], [0, 1.36, -0.72, 0.84, 0.86], [0, 1.52, -1.0, 0.56, 0.6]], k.lightened(0.16))   # a winter ruff
		"ghosthound": dog(o, c.lightened(0.25), Color(0.7, 0.1, 0.9), 0.62, true, 1.3)   # lean, pale, all legs
		"cat":
			o.scale = Vector3.ONE * 0.62; o.position.y = -0.95; var k := Color(0.66, 0.6, 0.58); four(o, k, k.darkened(0.12), 1.25, 0.95, 0.5); o.add_child(Fx.ball(Vector3(0.68, 0.6, 0.58), k.lightened(0.16), Vector3(0, 1.25, -0.8), false)); orb(o, 0.09, Color(0.95, 0.55, 0.55), Vector3(0, 1.2, -1.09)); flesh(o, [[0, 0.95, 0.6, 0.13, 0.13], [0, 1.1, 0.95, 0.13, 0.13], [0, 1.6, 1.0, 0.13, 0.13], [0, 1.9, 0.82, 0.06, 0.06]], k.lightened(0.08))
			for s in [-1, 1]: o.add_child(Fx.cone(Vector3(0.22, 0.28, 0.14), k, Vector3(0.21 * s, 1.58, -0.76))); orb(o, 0.13, Color(0.6, 1, 0.5), Vector3(0.16 * s, 1.31, -1.04))
		"rider_night", "rider_sun":   # horse and rider, all of one colour, as she sends them
			var k := Color(0.16, 0.13, 0.26) if look == "rider_night" else Color(0.85, 0.2, 0.14); horse(o, k, c, Color(1, 1, 0.8)); var up := k.lightened(0.18)
			flesh(o, [[0, 1.6, 0.12, 0.42, 0.34], [0, 1.95, 0.06, 0.52, 0.36], [0, 2.2, 0.02, 0.34, 0.26]], up); o.add_child(Fx.ball(Vector3(0.38, 0.4, 0.38), Color(0.95, 0.85, 0.75) if look == "rider_sun" else Color(0.5, 0.48, 0.62), Vector3(0, 2.46, -0.02), false)); o.add_child(Fx.cone(Vector3(0.46, 0.42, 0.46), c, Vector3(0, 2.76, 0.0), true))
			var cape := Fx.cut("leaf", Vector3(0.9, 0.12, 1.35), c.darkened(0.12), Vector3(0, 1.98, 0.72), true); cape.rotation = Vector3(0.3, PI, 0); o.add_child(cape)
			for s in [-1, 1]: flesh(o, [[0.16 * s, 1.62, 0.05, 0.22, 0.26], [0.34 * s, 1.4, -0.16, 0.17, 0.2], [0.34 * s, 1.0, 0.0, 0.14, 0.16]], up.darkened(0.12)); flesh(o, [[0.26 * s, 2.08, 0.0, 0.15, 0.15], [0.3 * s, 1.85, -0.25, 0.12, 0.12], [0.12 * s, 1.84, -0.5, 0.11, 0.11]], up)
		"poodle":   # black, clipped, and burning behind the eyes
			var k := Color(0.13, 0.11, 0.16); var wool := k.lightened(0.1); four(o, k, k, 1.2, 0.95, 0.4); o.add_child(Fx.ball(Vector3(0.95, 0.95, 0.95), wool, Vector3(0, 0.92, -0.3), false)); o.add_child(Fx.ball(Vector3(0.66, 0.66, 0.62), wool, Vector3(0, 1.72, -0.72), false)); flesh(o, [[0, 1.2, -0.55, 0.3, 0.34], [0, 1.5, -0.76, 0.3, 0.32], [0, 1.47, -1.0, 0.22, 0.22], [0, 1.42, -1.28, 0.15, 0.14]], k.lightened(0.16)); orb(o, 0.1, Color(0.02, 0.02, 0.03), Vector3(0, 1.45, -1.36), false)
			flesh(o, [[0, 0.95, 0.6, 0.1, 0.1], [0, 1.4, 0.85, 0.08, 0.08]], k); o.add_child(Fx.ball(Vector3.ONE * 0.36, wool, Vector3(0, 1.58, 0.9), false)); var band := Fx.hoop(0.25, 0.1, Color(1, 0.2, 0.2), Vector3(0, 1.32, -0.62)); band.rotation.x = 0.5; o.add_child(band)
			for s in [-1, 1]:
				o.add_child(Fx.ball(Vector3(0.28, 0.6, 0.4), wool.lightened(0.05), Vector3(0.36 * s, 1.52, -0.66), false)); orb(o, 0.11, Color(1, 0.45, 0.15), Vector3(0.13 * s, 1.58, -1.02)); for z in [-0.46, 0.46]: o.add_child(Fx.ball(Vector3.ONE * 0.26, wool, Vector3(0.15 * s, 0.24, z), false))
		"boar":   # Gullinbursti: gold all over, with bristles that light the dark
			var g := Color(1, 0.74, 0.2); flesh(o, [[0, 1.05, 1.15, 0.6, 0.7], [0, 1.15, 0.75, 1.1, 1.05], [0, 1.2, 0.1, 1.2, 1.1], [0, 1.32, -0.5, 1.35, 1.3], [0, 1.2, -1.0, 0.95, 1.0]], g, true); flesh(o, [[0, 1.2, -0.95, 0.85, 0.9], [0, 1.12, -1.4, 0.68, 0.68], [0, 0.98, -1.8, 0.44, 0.42]], g.lightened(0.1), true); flesh(o, [[0, 0.97, -1.86, 0.46, 0.4], [0, 0.97, -1.96, 0.46, 0.4]], Color(0.85, 0.5, 0.25))
			for i in 9: var h := Fx.cone(Vector3(0.24, 0.8 - 0.05 * absf(i - 2), 0.3), Color(1, 0.95, 0.65), Vector3(0, 2.02 - 0.035 * (i - 1) * (i - 1) * 0.5, -0.85 + i * 0.22), true); h.rotation.x = 0.55; o.add_child(h)
			for s in [-1, 1]:
				flesh(o, [[0.24 * s, 0.85, -1.7, 0.15, 0.15], [0.42 * s, 0.95, -1.88, 0.14, 0.14], [0.46 * s, 1.3, -1.95, 0.04, 0.04]], Color(1, 0.98, 0.9), true); orb(o, 0.14, Color(1, 0.3, 0.15), Vector3(0.28 * s, 1.36, -1.52)); var e := Fx.cone(Vector3(0.26, 0.42, 0.16), g.darkened(0.2), Vector3(0.38 * s, 1.72, -1.05)); e.rotation.z = -0.5 * s; o.add_child(e)
				for z in [-0.55, 0.85]: leg(o, Vector3(0.34, 0.8, 0.36), Color(0.7, 0.42, 0.18), Vector3(0.42 * s, 0.8, z), (0 if s < 0 else 1) if z < 0.0 else (3 if s < 0 else 2))
		"stoneling":   # small, square, in a hurry
			var k := Color(0.5, 0.48, 0.44); o.add_child(Fx.ball(Vector3(0.82, 0.76, 0.66), k, Vector3(0, 0.78, 0), false)); bit(o, Vector3(0.46, 0.38, 0.42), k.lightened(0.14), Vector3(0, 1.22, -0.06))
			for s in [-1, 1]: flesh(o, [[0.34 * s, 0.98, 0, 0.3, 0.3], [0.52 * s, 0.76, -0.1, 0.24, 0.24], [0.5 * s, 0.5, -0.26, 0.32, 0.3]], k.darkened(0.12)); orb(o, 0.12, c, Vector3(0.1 * s, 1.24, -0.27)); leg(o, Vector3(0.24, 0.46, 0.26), k.darkened(0.2), Vector3(0.2 * s, 0.46, 0), 0 if s < 0 else 1)
			var band := Fx.hoop(0.38, 0.09, c, Vector3(0, 0.74, 0)); band.scale.z = 0.82; o.add_child(band)
		"goose":
			var w := Color(0.97, 0.96, 0.92); flesh(o, [[0, 1.0, 0.95, 0.12, 0.1], [0, 0.86, 0.6, 0.4, 0.34], [0, 0.78, 0.1, 0.62, 0.56], [0, 0.86, -0.35, 0.44, 0.46], [0, 1.2, -0.6, 0.2, 0.22], [0, 1.52, -0.66, 0.18, 0.19]], w); o.add_child(Fx.ball(Vector3(0.28, 0.28, 0.36), w, Vector3(0, 1.64, -0.74), false)); flesh(o, [[0, 1.62, -0.86, 0.17, 0.14], [0, 1.58, -1.18, 0.12, 0.06]], Color(1, 0.55, 0.12), true)
			for s in [-1, 1]:
				var v := Node3D.new(); v.position = Vector3(0.24 * s, 1.0, -0.05); v.set_meta("side", s); v.name = "wing%d" % s; o.add_child(v); v.add_child(Fx.cut("birdwing", Vector3(1.05, 0.12, 0.75), w, Vector3(0.5 * s, 0, 0.05), false, s)); v.add_child(Fx.cut("birdwing", Vector3(0.62, 0.16, 0.4), Color(0.72, 0.64, 0.52), Vector3(0.44 * s, 0, 0), false, s))
				orb(o, 0.07, Color(0.1, 0.08, 0.06), Vector3(0.12 * s, 1.7, -0.84), false); leg(o, Vector3(0.12, 0.55, 0.16), Color(1, 0.55, 0.12), Vector3(0.16 * s, 0.55, 0.1), 0 if s < 0 else 1)
		"egg": bit(n, Vector3(0.4, 0.4, 0.54), c, Vector3.ZERO, true); bit(n, Vector3(0.5, 0.3, 0.38), c.lightened(0.2), Vector3.ZERO, true); bit(n, Vector3(0.28, 0.5, 0.36), c.lightened(0.35), Vector3.ZERO, true)
		"basin":
			n.add_child(Fx.disc_of(0.5, 0.26, Color(0.5, 0.46, 0.44), Vector3(0, -0.08, 0), false)); n.add_child(Fx.hoop(0.44, 0.14, Color(0.6, 0.56, 0.53), Vector3(0, 0.06, 0), false)); n.add_child(Fx.disc_of(0.4, 0.1, c, Vector3(0, 0.06, 0))); for i in 5: var d := Fx.drip(Vector3(0.17, 0.17, 0.4), c, Vector3(0.38 * sin(i * 1.3), 0.26 + 0.06 * (i % 2), 0.38 * cos(i * 1.3))); d.rotation.x = -PI / 2; n.add_child(d)
		"name":   # a word, in letters nobody else can read (ogham: strokes along an edge)
			bit(n, Vector3(0.09, 0.09, 1.7), c, Vector3.ZERO, true); for i in 9: bit(n, Vector3(0.42 if i % 3 else 0.62, 0.08, 0.08), c.lightened(0.4), Vector3([0.2, -0.2, 0.0][i / 3 % 3], 0.02, -0.7 + i * 0.17), true, Vector3(0, 0.0 if i < 6 else 0.6, 0))
		"coach":   # black, tall, silent, with a skull lamp on each side and two horses without heads
			var k := Color(0.15, 0.13, 0.21); var ivory := Color(0.92, 0.88, 0.74); bit(o, Vector3(1.24, 1.0, 1.7), k, Vector3(0, 1.2, 0.9)); bit(o, Vector3(1.28, 0.34, 0.8), c.darkened(0.2), Vector3(0, 1.35, 0.95), true)
			flesh(o, [[0, 1.72, -0.15, 0.6, 0.3], [0, 1.78, 0.1, 1.3, 0.72], [0, 1.8, 0.9, 1.42, 0.84], [0, 1.78, 1.7, 1.3, 0.72], [0, 1.72, 1.95, 0.6, 0.3]], Color(0.24, 0.19, 0.36))   # a vaulted roof with ribs over it, so that from above it is a hearse and not a box
			for z in [0.3, 0.9, 1.5]: flesh(o, [[-0.72, 1.68, z, 0.1, 0.1], [-0.5, 2.08, z, 0.12, 0.12], [0, 2.26, z, 0.13, 0.13], [0.5, 2.08, z, 0.12, 0.12], [0.72, 1.68, z, 0.1, 0.1]], ivory)
			flesh(o, [[0, 2.26, 0.1, 0.09, 0.09], [0, 2.29, 0.9, 0.12, 0.12], [0, 2.26, 1.7, 0.09, 0.09]], ivory)
			o.add_child(Fx.ball(Vector3(0.62, 0.56, 0.62), ivory, Vector3(0, 2.2, -0.12), false)); bit(o, Vector3(0.36, 0.26, 0.3), ivory, Vector3(0, 1.98, -0.36))
			for s in [-1, 1]: o.add_child(Fx.ball(Vector3(0.18, 0.2, 0.14), c, Vector3(0.14 * s, 2.24, -0.4), true))
			for s in [-1, 1]:
				bit(o, Vector3(0.28, 0.3, 0.28), Color(0.95, 0.92, 0.8), Vector3(0.85 * s, 1.6, 0.0)); bit(o, Vector3(0.3, 0.12, 0.3), c, Vector3(0.85 * s, 1.62, -0.02), true)
				for z in [0.35, 1.5]:
					var wh := Node3D.new(); wh.position = Vector3(0.84 * s, 0.44, z); wh.rotation.z = PI / 2; o.add_child(wh); var bone := Color(0.85, 0.82, 0.7); wh.add_child(Fx.hoop(0.4, 0.1, bone, Vector3.ZERO, false)); wh.add_child(Fx.ball(Vector3(0.2, 0.2, 0.2), bone, Vector3.ZERO, false)); for i in 4: bit(wh, Vector3(0.07, 0.07, 0.76), bone, Vector3.ZERO, false, Vector3(0, PI * i / 4.0, 0))
				var h := Node3D.new(); h.position = Vector3(0.42 * s, 0, -1.0); o.add_child(h); horse(h, k.lightened(0.07), c, c, false)
		"star8": for i in 2: var q := Fx.cut("star", Vector3(1.15, 0.2, 1.15) * (1.0 - 0.25 * i), c.lightened(0.3 * i), Vector3(0, 0.05 * i, 0)); q.rotation.y = PI * 0.2 * i; n.add_child(q); if i == 1: orb(n, 0.3, Color(1, 1, 0.85), Vector3.ZERO)
		"lion", "mushussu":
			var snake := look == "mushussu"; var k := Color(0.95, 0.68, 0.3) if not snake else Color(0.25, 0.42, 0.85); four(o, k, k.darkened(0.15) if not snake else Color(0.95, 0.75, 0.3), 1.6, 1.15, 0.6)
			if snake:   # scales, a long neck, a horn, and a sting in the tail
				flesh(o, [[0, 1.05, -0.65, 0.44, 0.5], [0, 1.5, -0.95, 0.3, 0.36], [0, 1.9, -0.95, 0.28, 0.32]], k.lightened(0.1)); flesh(o, [[0, 1.95, -0.85, 0.3, 0.28], [0, 1.95, -1.1, 0.42, 0.34], [0, 1.88, -1.55, 0.24, 0.18]], k.lightened(0.15)); flesh(o, [[0, 2.1, -1.05, 0.13, 0.13], [0, 2.4, -1.0, 0.1, 0.1], [0, 2.6, -0.85, 0.03, 0.03]], Color(1, 0.85, 0.45), true); flesh(o, [[0, 1.82, -1.55, 0.08, 0.05], [0, 1.78, -1.9, 0.05, 0.03]], Color(1, 0.3, 0.25), true)
				for i in 5: bit(o, Vector3(0.64, 0.1, 0.16), Color(0.95, 0.75, 0.3), Vector3(0, 1.2, -0.5 + i * 0.25), true)
				flesh(o, [[0, 0.98, 0.75, 0.3, 0.3], [0, 1.15, 1.2, 0.2, 0.2], [0, 1.65, 1.45, 0.14, 0.14], [0, 1.95, 1.25, 0.1, 0.1]], k); o.add_child(Fx.drip(Vector3(0.2, 0.2, 0.42), Color(1, 0.3, 0.25), Vector3(0, 1.98, 1.02)))
			else:
				var mane := Color(0.72, 0.32, 0.14); o.add_child(Fx.ball(Vector3(1.0, 1.05, 0.85), mane, Vector3(0, 1.28, -0.72), false))
				for i in 9: var a := TAU * i / 9.0; o.add_child(Fx.ball(Vector3(0.42, 0.42, 0.4), mane.lightened(0.06 * (i % 2)), Vector3(cos(a) * 0.44, 1.32 + sin(a) * 0.46, -0.86), false))
				flesh(o, [[0, 1.4, -0.95, 0.5, 0.5], [0, 1.38, -1.2, 0.52, 0.48], [0, 1.26, -1.48, 0.34, 0.27]], k.lightened(0.12)); orb(o, 0.13, Color(0.3, 0.12, 0.1), Vector3(0, 1.36, -1.6), false); flesh(o, [[0, 1.05, 0.8, 0.13, 0.13], [0, 1.2, 1.25, 0.1, 0.1], [0, 1.6, 1.55, 0.09, 0.09]], k); orb(o, 0.26, mane, Vector3(0, 1.7, 1.6), false)
			for s in [-1, 1]: bit(o, Vector3(0.1, 0.1, 0.08), Color(1, 1, 0.6), Vector3(0.17 * s, 1.5 if not snake else 2.02, -1.38 if not snake else -1.27), true)
		"brine": for i in 3: bit(n, Vector3.ONE * (0.5 - 0.06 * i), c.lightened(0.18 * i), Vector3.ZERO, true, Vector3(0.6 * i, 0.8 * i, 0.4 * i)); bit(n, Vector3(0.24 - 0.05 * i, 0.2, 0.3), Color(0.95, 1, 1), Vector3(0.1 * (i - 1), 0.05, 0.4 + 0.22 * i), true)
		"viper":
			var l := []; for i in 9: l.append([0.2 * sin(i * 1.1), 0.62, -0.4 + i * 0.24, 0.27 - 0.026 * i, 0.22 - 0.022 * i])
			flesh(o, l, c); for i in range(1, 8): o.add_child(Fx.ball(Vector3(0.22 - 0.02 * i, 0.08, 0.13), c.darkened(0.4), Vector3(l[i][0], 0.62 + l[i][4] * 0.45, l[i][2]), false))
			flesh(o, [[l[0][0], 0.66, -0.4, 0.24, 0.2], [0.05, 0.78, -0.62, 0.4, 0.2], [0.0, 0.76, -0.88, 0.2, 0.13]], c.lightened(0.12), true); flesh(o, [[0, 0.74, -0.92, 0.05, 0.03], [0, 0.72, -1.2, 0.04, 0.02]], Color(1, 0.25, 0.3), true); for s in [-1, 1]: orb(o, 0.08, Color(1, 1, 0.5), Vector3(0.14 * s, 0.86, -0.7))
		"sting": flesh(n, [[0, 0, -0.55, 0.02, 0.02], [0, 0, -0.32, 0.17, 0.15], [0, 0, 0.0, 0.1, 0.1], [0, 0, 0.45, 0.03, 0.03]], c, true); orb(n, 0.12, Color(1, 0.4, 0.2), Vector3(0, 0, -0.52))
		"scorp":   # a man to the waist, a scorpion below
			var k := Color(0.62, 0.28, 0.2); var skin := Color(0.75, 0.5, 0.34); flesh(o, [[0, 0.62, 0.95, 0.4, 0.3], [0, 0.58, 0.55, 0.8, 0.42], [0, 0.56, 0.1, 0.9, 0.44], [0, 0.6, -0.35, 0.6, 0.4]], k); flesh(o, [[0, 0.7, -0.28, 0.44, 0.4], [0, 1.05, -0.3, 0.46, 0.34], [0, 1.4, -0.3, 0.62, 0.38], [0, 1.6, -0.32, 0.24, 0.22]], skin); o.add_child(Fx.ball(Vector3(0.38, 0.42, 0.4), skin, Vector3(0, 1.8, -0.34), false)); o.add_child(Fx.disc_of(0.24, 0.24, Color(0.2, 0.25, 0.5), Vector3(0, 2.02, -0.33), false)); o.add_child(Fx.ball(Vector3(0.3, 0.4, 0.2), Color(0.15, 0.1, 0.1), Vector3(0, 1.62, -0.5), false))
			var tail := []; for i in 12: var a := i * 0.26; var w := (0.44 if i % 2 == 0 else 0.3) - 0.017 * i; tail.append([0, 1.55 - 0.85 * cos(a), 1.0 + 0.55 * sin(a), w, w])   # it curls over in hard joints
			flesh(o, tail, k.lightened(0.08))
			var st := Fx.drip(Vector3(0.24, 0.24, 0.6), c, Vector3(0, 2.38, 0.72)); st.rotation = Vector3(0.5, PI, 0); o.add_child(st)
			for s in [-1, 1]:
				orb(o, 0.07, Color(1, 1, 0.6), Vector3(0.1 * s, 1.84, -0.52)); flesh(o, [[0.3 * s, 1.44, -0.3, 0.18, 0.18], [0.52 * s, 1.15, -0.4, 0.14, 0.14], [0.46 * s, 1.05, -0.72, 0.13, 0.13]], skin); flesh(o, [[0.36 * s, 0.55, -0.4, 0.2, 0.18], [0.68 * s, 0.6, -0.62, 0.17, 0.16], [0.6 * s, 0.6, -0.95, 0.32, 0.22]], k)
				for z in [-1, 1]: var cl := Fx.cut("moon", Vector3(0.34, 0.14, 0.34), k.lightened(0.15), Vector3((0.6 + 0.08 * z) * s, 0.6, -1.12), false); cl.rotation.y = -PI / 2 + 0.3 * z; o.add_child(cl)
				for i in 3: var h := Node3D.new(); h.name = "leg%d" % (i % 2); h.set_meta("leg", i % 2); h.position = Vector3(0.38 * s, 0.55, -0.05 + i * 0.32); o.add_child(h); flesh(h, [[0, 0, 0, 0.13, 0.13], [0.34 * s, 0.14, 0.02, 0.1, 0.1], [0.6 * s, -0.5, 0.06, 0.05, 0.05]], k.darkened(0.2))
		"bullman", "fishman":   # up on two legs
			var fish := look == "fishman"; var k := Color(0.5, 0.3, 0.2) if not fish else Color(0.3, 0.65, 0.65); flesh(o, [[0, 0.72, 0.02, 0.5, 0.42], [0, 1.0, 0.0, 0.52, 0.42], [0, 1.35, -0.02, 0.86 if not fish else 0.66, 0.52], [0, 1.58, -0.04, 0.42, 0.36]], k)
			if fish: flesh(o, [[0, 1.66, 0.12, 0.4, 0.44], [0, 1.74, -0.14, 0.5, 0.48], [0, 1.68, -0.42, 0.34, 0.24]], k.lightened(0.12))
			else: flesh(o, [[0, 1.78, 0.02, 0.42, 0.42], [0, 1.76, -0.2, 0.46, 0.42], [0, 1.62, -0.48, 0.32, 0.28]], k.lightened(0.12)); o.add_child(Fx.hoop(0.08, 0.04, Color(1, 0.85, 0.4), Vector3(0, 1.53, -0.62)))
			for s in [-1, 1]:
				leg(o, Vector3(0.26, 0.76, 0.3), k.darkened(0.2), Vector3(0.2 * s, 0.76, 0), 0 if s < 0 else 1); flesh(o, [[0.4 * s, 1.42, 0, 0.26, 0.26], [0.56 * s, 1.16, -0.16, 0.2, 0.2], [0.46 * s, 1.2, -0.58, 0.2, 0.2]], k.lightened(0.06)); orb(o, 0.1, Color(1, 1, 0.6), Vector3(0.17 * s, 1.84, -0.32))
				if not fish: flesh(o, [[0.16 * s, 1.92, -0.05, 0.15, 0.15], [0.42 * s, 1.98, -0.08, 0.13, 0.13], [0.54 * s, 2.25, -0.16, 0.04, 0.04]], c.lightened(0.5), true)
			if fish: for q in [[1.72, 0.3, 0.75], [1.15, 0.36, 0.6]]: var f := Fx.cut("leaf", Vector3(0.62, 0.1, q[2]), c, Vector3(0, q[0], q[1])); f.rotation = Vector3(0.9, PI, PI / 2); o.add_child(f)
			else: o.add_child(Fx.hoop(0.27, 0.12, c, Vector3(0, 0.82, 0)))
		"stormcrow":   # weather with a face
			for i in 6: var a := i * 1.9; o.add_child(Fx.ball(Vector3(0.62, 0.5, 0.56) * (1.0 - 0.05 * i), Color(0.22, 0.25, 0.38).lightened(0.05 * i), Vector3(0.18 * sin(a), 0.95 + 0.17 * i, 0.16 * cos(a)), false))
			o.add_child(Fx.ball(Vector3(0.5, 0.46, 0.5), Color(0.34, 0.38, 0.54), Vector3(0, 1.98, -0.12), false)); flesh(o, [[0, 1.96, -0.32, 0.2, 0.2], [0, 1.9, -0.56, 0.12, 0.12], [0, 1.82, -0.68, 0.03, 0.03]], Color(1, 0.8, 0.35), true)
			for s in [-1, 1]:
				var w := Node3D.new(); w.position = Vector3(0.22 * s, 1.55, 0.05); w.set_meta("side", s); w.name = "wing%d" % s; o.add_child(w); w.add_child(Fx.cut("birdwing", Vector3(1.25, 0.14, 0.8), Color(0.3, 0.34, 0.5), Vector3(0.58 * s, 0, 0.04), false, s)); w.add_child(Fx.cut("birdwing", Vector3(0.75, 0.18, 0.42), c, Vector3(0.52 * s, 0, -0.02), true, s))
				orb(o, 0.12, c, Vector3(0.14 * s, 2.06, -0.32)); flesh(o, [[0.2 * s, 0.85, 0, 0.1, 0.1], [0.34 * s, 0.62, 0.05, 0.08, 0.08], [0.2 * s, 0.5, -0.02, 0.08, 0.08], [0.32 * s, 0.2, 0.0, 0.02, 0.02]], c, true)
		"bull":   # the size of a cottage, blue as lapis, with stars on its flank
			o.scale = Vector3.ONE * 1.7; var k := Color(0.2, 0.3, 0.72); four(o, k, k.darkened(0.25), 2.0, 1.3, 0.95); flesh(o, [[0, 1.3, 0.1, 0.8, 0.6], [0, 1.45, -0.55, 1.05, 0.95], [0, 1.35, -1.0, 0.75, 0.8]], k.lightened(0.08)); flesh(o, [[0, 1.35, -1.05, 0.6, 0.66], [0, 1.28, -1.4, 0.62, 0.62], [0, 1.06, -1.78, 0.42, 0.38]], k.lightened(0.14)); o.add_child(Fx.ball(Vector3(0.48, 0.32, 0.3), Color(0.95, 0.75, 0.3), Vector3(0, 1.02, -1.88))); flesh(o, [[0, 1.25, 1.02, 0.12, 0.12], [0, 1.1, 1.3, 0.1, 0.1], [0, 0.65, 1.35, 0.1, 0.1]], k.darkened(0.2)); orb(o, 0.24, Color(1, 0.85, 0.4), Vector3(0, 0.55, 1.35))
			for s in [-1, 1]:
				flesh(o, [[0.2 * s, 1.55, -1.3, 0.22, 0.22], [0.62 * s, 1.6, -1.32, 0.19, 0.19], [0.92 * s, 1.85, -1.42, 0.12, 0.12], [0.94 * s, 2.15, -1.52, 0.03, 0.03]], Color(1, 0.85, 0.4), true); bit(o, Vector3(0.12, 0.12, 0.08), Color(1, 0.4, 0.2), Vector3(0.24 * s, 1.4, -1.62), true)
				for i in 4: bit(o, Vector3(0.05, 0.16, 0.16), Color(1, 0.95, 0.7), Vector3(0.5 * s, 0.95 + 0.25 * (i % 2), -0.5 + i * 0.36), true)
			bit(o, Vector3(0.36, 0.1, 0.36), Color(1, 0.95, 0.7), Vector3(0, 1.82, -0.5), true)
		"sickle": var q := Fx.cut("moon", Vector3(1.05, 0.12, 1.05), c.lightened(0.15), Vector3(-0.05, 0, 0)); n.add_child(q); flesh(n, [[0.32, 0, 0.1, 0.12, 0.12], [0.4, 0, 0.42, 0.14, 0.14], [0.38, 0, 0.75, 0.12, 0.12]], Color(0.5, 0.34, 0.24))
		"goldring": n.add_child(Fx.hoop(0.42, 0.2, c)); for i in 8: var a := TAU * i / 8.0; orb(n, 0.17, c.lightened(0.45), Vector3(cos(a) * 0.42, 0.07, sin(a) * 0.42))
		"xiuhcoatl":   # a serpent of turquoise tiles, its nose curled back, flame down its spine
			var l := []; for i in 10: l.append([0.24 * sin(i * 1.0), 0.8, -0.5 + i * 0.27, 0.5 - 0.043 * i, 0.44 - 0.036 * i])
			flesh(o, l, Color(0.15, 0.72, 0.7)); for i in range(1, 9): var r := Fx.hoop(l[i][3] * 0.5, 0.07, Color(0.95, 0.9, 0.7), Vector3(l[i][0], 0.8, l[i][2]), false); r.rotation.x = PI / 2; r.scale.z = l[i][4] / l[i][3]; o.add_child(r); var fl := Fx.drip(Vector3(0.2, 0.2, 0.46), Color(1, 0.45, 0.12), Vector3(l[i][0], 1.1 - 0.012 * i, l[i][2] + 0.14)); fl.rotation.x = -0.9; o.add_child(fl)
			flesh(o, [[0.0, 0.84, -0.45, 0.46, 0.42], [0, 0.98, -0.78, 0.62, 0.52], [0, 0.94, -1.15, 0.42, 0.34]], Color(0.12, 0.78, 0.74)); flesh(o, [[0, 1.0, -1.2, 0.24, 0.2], [0, 1.25, -1.36, 0.17, 0.17], [0, 1.5, -1.22, 0.12, 0.12], [0, 1.48, -1.04, 0.07, 0.07]], Color(1, 0.85, 0.35), true); for s in [-1, 1]: orb(o, 0.15, Color(1, 0.3, 0.1), Vector3(0.26 * s, 1.12, -0.92))
		"glassknife": n.add_child(Fx.cut("blade", Vector3(0.28, 0.1, 0.85), Color(0.12, 0.1, 0.18), Vector3(0, 0, -0.16), false)); n.add_child(Fx.cut("blade", Vector3(0.17, 0.13, 0.66), c, Vector3(0, 0, -0.16))); flesh(n, [[0, 0, 0.26, 0.1, 0.1], [0, 0, 0.56, 0.12, 0.12]], Color(0.7, 0.3, 0.25))
		"doe", "stag":
			var k := Color(0.68, 0.44, 0.24); var st := look == "stag"; if st: o.scale = Vector3.ONE * 1.45; o.position.y = -0.92
			four(o, k, k.darkened(0.3), 1.35, 1.35, 0.46); var hs := [0.0] if st else [-0.24, 0.24]
			for x: float in hs:   # the doe has two heads; it is that deer
				flesh(o, [[x * 0.4, 1.15, -0.5, 0.32, 0.46], [x, 1.5, -0.74, 0.22, 0.3], [x * 1.7, 1.84, -0.84, 0.19, 0.24]], k); flesh(o, [[x * 1.7, 1.9, -0.78, 0.22, 0.24], [x * 1.7, 1.9, -0.95, 0.27, 0.28], [x * 1.7, 1.8, -1.24, 0.14, 0.13]], k.lightened(0.1)); orb(o, 0.09, Color(0.15, 0.1, 0.1), Vector3(x * 1.7, 1.82, -1.31), false)
				for s in [-1, 1]: o.add_child(Fx.cut("leaf", Vector3(0.16, 0.06, 0.32), k, Vector3(x * 1.7 + 0.2 * s, 2.02, -0.8), false)); o.get_child(-1).rotation = Vector3(0.5, -1.0 * s, 0)
				for s in [-1, 1]:
					bit(o, Vector3(0.05, 0.08, 0.08), c if not st else Color(1, 1, 0.6), Vector3(x * 1.7 + 0.12 * s, 1.95, -1.03), true)
					if st: for q in [[[0.08, 2.0, -0.85, 0.11], [0.26, 2.4, -0.7, 0.1], [0.62, 2.7, -0.72, 0.08], [0.72, 3.1, -0.9, 0.03]], [[0.2, 2.3, -0.72, 0.08], [0.18, 2.55, -0.95, 0.06], [0.2, 2.72, -1.05, 0.03]], [[0.45, 2.58, -0.7, 0.08], [0.42, 2.85, -0.8, 0.06], [0.44, 3.05, -0.9, 0.03]]]: flesh(o, q.map(func(e): return [e[0] * s, e[1], e[2], e[3], e[3]]), Color(0.95, 0.88, 0.7), true)
			bit(o, Vector3(0.2, 0.26, 0.12), Color(0.98, 0.95, 0.88), Vector3(0, 1.2, 0.72), true)
			for i in 6: bit(o, Vector3(0.1, 0.03, 0.1), Color(1, 0.92, 0.75), Vector3(0.13 * (1 if i % 2 else -1), 1.41, -0.4 + i * 0.16), true)
		"nightowl", "magpie":
			var owl := look == "nightowl"; var k := Color(0.3, 0.18, 0.26) if owl else Color(0.1, 0.1, 0.16); var pale := c if owl else Color(0.96, 0.97, 1)
			flesh(o, [[0, 0.98, 0.42, 0.22, 0.2], [0, 0.94, 0.1, 0.44, 0.42], [0, 0.98, -0.2, 0.46, 0.46], [0, 1.12, -0.4, 0.32, 0.32]], k); o.add_child(Fx.ball(Vector3(0.36, 0.3, 0.52), pale, Vector3(0, 0.84, -0.06), not owl)); o.add_child(Fx.ball(Vector3(0.54, 0.46, 0.42) if owl else Vector3(0.34, 0.32, 0.36), k.lightened(0.1), Vector3(0, 1.22, -0.42), false))
			flesh(o, [[0, 1.18, -0.58, 0.14, 0.12], [0, 1.12, -0.82, 0.03, 0.03]], Color(1, 0.75, 0.3) if owl else Color(0.22, 0.22, 0.25), owl); o.add_child(Fx.cut("feather", Vector3(0.4, 0.1, 0.6 if owl else 1.1), k if owl else Color(0.15, 0.4, 0.55), Vector3(0, 0.96, 0.7 if owl else 0.9), false))
			for s in [-1, 1]:
				if owl: var face := Fx.disc_of(0.13, 0.05, pale, Vector3(0.13 * s, 1.26, -0.58)); face.rotation.x = -PI / 2; o.add_child(face); o.add_child(Fx.cone(Vector3(0.14, 0.26, 0.1), k, Vector3(0.18 * s, 1.5, -0.4)))
				orb(o, 0.13 if owl else 0.08, Color(1, 0.85, 0.3) if owl else Color(1, 1, 1), Vector3(0.13 * s, 1.27, -0.6 if owl else -0.55)); var w := Node3D.new(); w.position = Vector3(0.2 * s, 1.05, 0); w.set_meta("side", s); w.name = "wing%d" % s; o.add_child(w); w.add_child(Fx.cut("birdwing", Vector3(1.0, 0.1, 0.66), k.lightened(0.06), Vector3(0.48 * s, 0, 0.03), false, s)); w.add_child(Fx.cut("birdwing", Vector3(0.6, 0.14, 0.36), pale, Vector3(0.44 * s, 0, -0.01), not owl, s))
		"nightwind": for i in 9: var a := TAU * i / 9.0; var r := 0.75 - 0.04 * i; bit(n, Vector3(0.5, 0.12, 0.14), Color(0.22, 0.14, 0.32) if i % 2 else c, Vector3(cos(a) * r, 0.3 * sin(i * 2.0), sin(a) * r * 0.7), i % 2 == 0, Vector3(0, -a + PI / 2, 0.3)); if i == 0: for s in [-1, 1]: bit(n, Vector3(0.14, 0.1, 0.08), Color(1, 0.4, 0.5), Vector3(0.2 * s, 0.1, -0.5), true)
		"imp":
			var k := Color(0.5, 0.16, 0.28); flesh(o, [[0, 0.62, 0.02, 0.2, 0.18], [0, 0.78, 0, 0.32, 0.28], [0, 0.94, 0, 0.22, 0.2]], k.darkened(0.3)); o.add_child(Fx.ball(Vector3(0.38, 0.34, 0.34), k, Vector3(0, 1.12, -0.05), false)); flesh(o, [[0, 0.7, 0.12, 0.06, 0.06], [0, 0.6, 0.34, 0.05, 0.05], [0, 0.78, 0.5, 0.05, 0.05], [0, 0.88, 0.44, 0.1, 0.1]], c, true)
			for s in [-1, 1]:
				orb(o, 0.1, Color(1, 0.85, 0.4), Vector3(0.09 * s, 1.14, -0.21)); flesh(o, [[0.1 * s, 1.26, -0.02, 0.09, 0.09], [0.17 * s, 1.4, 0.0, 0.06, 0.06], [0.14 * s, 1.52, -0.05, 0.02, 0.02]], c, true); flesh(o, [[0.13 * s, 0.88, -0.02, 0.08, 0.08], [0.22 * s, 0.76, -0.14, 0.07, 0.07], [0.16 * s, 0.8, -0.28, 0.08, 0.08]], k)
				var w := Node3D.new(); w.position = Vector3(0.1 * s, 0.95, 0.08); w.set_meta("side", s); w.name = "wing%d" % s; o.add_child(w); w.add_child(Fx.cut("batwing", Vector3(0.62, 0.06, 0.52), c, Vector3(0.3 * s, 0, 0), true, s))
		"cacao": bit(n, Vector3(0.24, 0.2, 0.36), c); bit(n, Vector3(0.14, 0.22, 0.28), c.lightened(0.35), Vector3.ZERO, true)
		"ball": bit(n, Vector3(0.18, 0.18, 0.18), Color(0.25, 0.25, 0.28)); bit(n, Vector3(0.12, 0.12, 1.1), c, Vector3(0, 0, 0.6), true)
		"pointer":   # a white hunting dog with brown ears, nose down
			var w := Color(0.95, 0.92, 0.85); var br := Color(0.55, 0.3, 0.16); four(o, w, w.darkened(0.08), 1.15, 0.95, 0.38); flesh(o, [[0, 0.86, -0.5, 0.28, 0.36], [0, 0.98, -0.72, 0.24, 0.26]], w); flesh(o, [[0, 1.05, -0.64, 0.26, 0.26], [0, 1.02, -0.82, 0.32, 0.3], [0, 0.92, -1.12, 0.17, 0.15]], br); orb(o, 0.09, Color(0.15, 0.1, 0.1), Vector3(0, 0.94, -1.2), false); o.add_child(Fx.ball(Vector3(0.42, 0.3, 0.42), br, Vector3(0, 0.88, 0.12), false))
			flesh(o, [[0, 0.86, 0.55, 0.09, 0.09], [0, 0.95, 0.85, 0.07, 0.07], [0, 1.05, 1.1, 0.03, 0.03]], w)
			for s in [-1, 1]: flesh(o, [[0.13 * s, 1.1, -0.72, 0.08, 0.14], [0.2 * s, 0.98, -0.7, 0.07, 0.2], [0.2 * s, 0.8, -0.72, 0.05, 0.14]], br.darkened(0.25)); orb(o, 0.07, Color(0.1, 0.07, 0.05), Vector3(0.12 * s, 1.08, -0.92), false)
		"trumpeter":   # a king on foot, crowned, blowing a horn as long as he is
			o.scale = Vector3.ONE * 1.25; var robe := Color(0.45, 0.16, 0.2); var skin := Color(0.72, 0.5, 0.4); flesh(o, [[0, 0.5, 0.02, 0.85, 0.66], [0, 0.85, 0.0, 0.66, 0.5], [0, 1.25, -0.02, 0.78, 0.5], [0, 1.48, -0.02, 0.36, 0.32]], robe); o.add_child(Fx.ball(Vector3(0.44, 0.48, 0.46), skin, Vector3(0, 1.72, -0.02), false)); o.add_child(Fx.ball(Vector3(0.36, 0.42, 0.26), Color(0.85, 0.82, 0.76), Vector3(0, 1.52, -0.17), false))
			var cape := Fx.cut("leaf", Vector3(1.1, 0.14, 1.5), Color(0.3, 0.42, 0.2), Vector3(0, 0.88, 0.36), false); cape.rotation.x = -PI / 2 + 0.2; o.add_child(cape); o.add_child(Fx.hoop(0.22, 0.09, c, Vector3(0, 1.92, 0)))
			for i in 5: var a := TAU * i / 5.0 - PI / 2; o.add_child(Fx.cone(Vector3(0.13, 0.28, 0.1), c, Vector3(cos(a) * 0.22, 2.06, sin(a) * 0.22), true))
			flesh(o, [[0, 1.66, -0.26, 0.09, 0.09], [0, 1.62, -0.8, 0.12, 0.12], [0, 1.68, -1.2, 0.22, 0.22], [0, 1.78, -1.4, 0.46, 0.46]], c.lightened(0.2), true); o.add_child(Fx.ball(Vector3(0.34, 0.34, 0.12), c.darkened(0.45), Vector3(0, 1.82, -1.58), false))
			for s in [-1, 1]: leg(o, Vector3(0.24, 0.55, 0.28), Color(0.25, 0.2, 0.2), Vector3(0.2 * s, 0.56, 0), 0 if s < 0 else 1); flesh(o, [[0.34 * s, 1.36, 0, 0.24, 0.24], [0.44 * s, 1.18, -0.28, 0.2, 0.2], [0.1 * s, 1.52, -0.62, 0.15, 0.15]], robe.lightened(0.06)); orb(o, 0.06, Color(0.12, 0.08, 0.08), Vector3(0.09 * s, 1.76, -0.23), false)
		"moment": n.add_child(Fx.hoop(0.38, 0.1, c)); for i in 12: var a := TAU * i / 12.0; orb(n, 0.12 if i % 3 == 0 else 0.07, c.lightened(0.5), Vector3(cos(a), 0, sin(a)) * 0.38); if i == 0: flesh(n, [[0, 0.04, 0.06, 0.1, 0.1], [0, 0.04, -0.32, 0.03, 0.05]], Color(1, 0.6, 0.25), true); flesh(n, [[-0.02, 0.04, 0.03, 0.09, 0.09], [0.22, 0.04, 0.1, 0.03, 0.05]], Color(1, 0.6, 0.25), true)
		"twins":   # one bright, one dark, round the same middle
			for s in [-1, 1]: var k := Color(1, 0.97, 0.85) if s > 0 else Color(0.18, 0.12, 0.28); n.add_child(Fx.ball(Vector3.ONE * 0.46, k, Vector3(0.36 * s, 0, 0), s > 0)); flesh(n, [[0.44 * s, 0, 0.02 * s, 0.34, 0.34], [0.36 * s, 0, 0.34 * s, 0.24, 0.24], [0.08 * s, 0, 0.5 * s, 0.13, 0.13], [-0.2 * s, 0, 0.46 * s, 0.03, 0.03]], k if s > 0 else Color(0.5, 0.3, 0.75), true)
		"dust": for i in 12: var a := i * 2.4; bit(n, Vector3.ONE * (0.26 - 0.014 * i), c.darkened(0.06 * (i % 4)), Vector3(cos(a) * 0.36, 0.2 * sin(i), sin(a) * 0.36 + i * 0.07), i % 3 == 0)
		"syllable": bit(n, Vector3(0.3, 0.1, 0.3), c, Vector3.ZERO, true, Vector3(0, PI / 4, 0)); bit(n, Vector3(0.1, 0.12, 0.5), c.lightened(0.4), Vector3(0, 0, 0.3), true)
		"scroll": bit(n, Vector3(0.7, 0.05, 0.8), c, Vector3.ZERO, true); for s in [-1, 1]: bit(n, Vector3(0.9, 0.18, 0.18), Color(0.72, 0.5, 0.25), Vector3(0, 0.04, 0.42 * s)); for i in 3: bit(n, Vector3(0.5 - 0.1 * i, 0.07, 0.06), Color(0.35, 0.22, 0.15), Vector3(-0.04 * i, 0.02, -0.2 + 0.2 * i))
		"ships":   # five black hulls abreast
			for i in 5:
				var h := Node3D.new(); h.position = Vector3((i - 2) * 0.64, -0.5, absf(i - 2) * 0.4); n.add_child(h); var tar := Color(0.17, 0.13, 0.15)
				flesh(h, [[0, 0.42, -0.86, 0.06, 0.12], [0, 0.12, -0.66, 0.16, 0.26], [0, 0, -0.3, 0.38, 0.32], [0, 0, 0.3, 0.38, 0.32], [0, 0.14, 0.62, 0.18, 0.26], [0, 0.5, 0.78, 0.06, 0.1]], tar); flesh(h, [[0, 0.17, -0.5, 0.16, 0.05], [0, 0.17, 0, 0.3, 0.06], [0, 0.17, 0.5, 0.16, 0.05]], Color(0.66, 0.46, 0.3)); for s in [-1, 1]: orb(h, 0.1, Color.WHITE, Vector3(0.13 * s, 0.14, -0.56))
				h.add_child(Fx.rod(Vector3(0.07, 1.1, 0.07), Color(0.6, 0.42, 0.28), Vector3(0, 0.66, 0))); flesh(h, [[-0.34, 1.12, -0.04, 0.06, 0.06], [0.34, 1.12, -0.04, 0.06, 0.06]], Color(0.6, 0.42, 0.28)); var sail := Fx.made(Vector3(0.58, 0.56, 0.06), Color(0.97, 0.92, 0.8), Vector3(0, 0.82, -0.08), true); sail.rotation.x = -0.18; h.add_child(sail); var band := Fx.made(Vector3(0.6, 0.13, 0.1), c, Vector3(0, 0.82, -0.085), true); band.rotation.x = -0.18; h.add_child(band)
		"silver": for i in 3: bit(n, Vector3(0.34, 0.09, 0.1), c, Vector3(0, 0, -0.3 + i * 0.3 - 0.1), true); bit(n, Vector3(0.34, 0.09, 0.1), c, Vector3(0, 0, -0.3 + i * 0.3 + 0.1), true); for s in [-1, 1]: bit(n, Vector3(0.09, 0.1, 0.24), c.darkened(0.15), Vector3(0.15 * s, 0, -0.3 + i * 0.3), true)
		"swanpair":
			for s in [-1, 1]: var h := swan(); h.position = Vector3(0.85 * s, 0, 0); o.add_child(h)
			for i in 7: bit(o, Vector3(0.16, 0.08, 0.12), Color(0.85, 0.92, 1), Vector3(-0.6 + i * 0.2, 1.25 - 0.3 * (1.0 - absf(i - 3) / 3.0), -0.3), true)
		"dreamer":   # a cloud with its eyes shut, and the breath it leaves
			for x in [[0.0, 0.0, 0.62], [-0.3, 0.12, 0.42], [0.3, 0.12, 0.42], [-0.14, 0.3, 0.4], [0.16, 0.3, 0.38]]: n.add_child(Fx.ball(Vector3(x[2], x[2] * 0.7, x[2]), c.lightened(0.15 if x[0] else 0.35), Vector3(x[0], 0, x[1])))
			for s in [-1, 1]: flesh(n, [[0.05 * s, 0.22, -0.08, 0.035, 0.035], [0.13 * s, 0.22, -0.03, 0.045, 0.045], [0.21 * s, 0.2, -0.09, 0.035, 0.035]], Color(0.2, 0.18, 0.42))
			for i in 3: n.add_child(Fx.ball(Vector3.ONE * (0.2 - 0.05 * i), c.lightened(0.3), Vector3(0.12 * (1 if i % 2 else -1), 0, 0.66 + 0.22 * i)))
		"wedge": bit(n, Vector3(0.44, 0.2, 0.2), c, Vector3(0, 0, -0.28), true); bit(n, Vector3(0.26, 0.18, 0.2), c.lightened(0.15), Vector3(0, 0, -0.1), true); bit(n, Vector3(0.12, 0.16, 0.6), c.lightened(0.3), Vector3(0, 0, 0.26), true)
		"grapes": for i in 9: bit(n, Vector3.ONE * 0.26, c if i % 2 else c.lightened(0.2), Vector3([-0.2, 0.0, 0.2][i % 3] * (1.0 if i < 6 else 0.5), 0.14 * (1 if i % 2 else -1), -0.2 + 0.2 * (i / 3)), i % 2 == 0); if i == 8: bit(n, Vector3(0.36, 0.06, 0.3), Color(0.4, 0.75, 0.3), Vector3(0, 0.12, -0.4), true)
		"tablet": bit(n, Vector3(0.9, 0.26, 1.1), c.darkened(0.15)); bit(n, Vector3(0.8, 0.3, 1.0), c, Vector3.ZERO); for i in 5: for j in 3: bit(n, Vector3(0.14, 0.05, 0.08), Color(1, 0.75, 0.5), Vector3(-0.24 + 0.24 * j + 0.05 * (i % 2), 0.15, -0.36 + 0.18 * i), true, Vector3(0, 0.6 * ((i + j) % 2), 0))
		"ropes":
			for s in [-1, 1]: flesh(n, [[0.14 * s, 0, -0.55, 0.13, 0.13], [-0.13 * s, 0.04 * s, -0.2, 0.13, 0.13], [0.13 * s, 0, 0.15, 0.13, 0.13], [-0.13 * s, 0.04 * s, 0.5, 0.13, 0.13], [0.12 * s, 0, 0.85, 0.1, 0.1]], c if s > 0 else c.darkened(0.25), true); n.add_child(Fx.ball(Vector3(0.16, 0.16, 0.3), Color(0.9, 0.25, 0.3), Vector3(0.14 * s, 0, -0.66)))
	return n
