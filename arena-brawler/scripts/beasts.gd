class_name Beasts
## Creatures and things that run or fly at people, built from blocks. Four-legged ones share a skeleton and differ in size, head and colours; their legs swing when Summon moves them.
const KNOWS := ["stoneling", "goose", "egg", "basin", "name", "coach", "star8", "lion", "brine", "viper", "sting", "mushussu", "scorp", "bullman", "stormcrow", "fishman", "bull", "sickle", "ropes"]
const RUNS := ["stoneling", "goose", "coach", "lion", "mushussu", "scorp", "bullman", "fishman", "bull", "viper", "stormcrow"]

static func bit(o: Node3D, size: Vector3, c: Color, at := Vector3.ZERO, lit := false, turn := Vector3.ZERO) -> Node3D:
	var b := Fx.block(size, c, at, lit); b.rotation = turn; o.add_child(b); return b
static func leg(o: Node3D, size: Vector3, c: Color, hip: Vector3, i: int) -> void:   # hangs from the hip, and swings there
	var h := Node3D.new(); h.name = "leg%d" % i; h.position = hip; h.set_meta("leg", i); o.add_child(h); bit(h, size, c, Vector3(0, -size.y * 0.5, 0))
static func four(o: Node3D, c: Color, dark: Color, long: float, high: float, wide: float) -> void:   # a body on four legs, feet on the floor
	bit(o, Vector3(wide, high * 0.5, long), c, Vector3(0, high * 0.78, 0)); var i := 0
	for z in [-0.38, 0.38]: for s in [-1, 1]: leg(o, Vector3(wide * 0.3, high * 0.62, wide * 0.32), dark, Vector3(wide * 0.36 * s, high * 0.62, long * z), i if z < 0 else 3 - i); i = (i + 1) % 2

static func make(look: String) -> Node3D:
	var n := Node3D.new(); var o := Node3D.new(); n.add_child(o); o.position.y = -0.92; var c: Color = Fx.LOOK_COL.get(look, Color.WHITE)
	match look:
		"stoneling":   # small, square, in a hurry
			var k := Color(0.5, 0.48, 0.44); bit(o, Vector3(0.7, 0.62, 0.55), k, Vector3(0, 0.75, 0)); bit(o, Vector3(0.42, 0.34, 0.4), k.lightened(0.14), Vector3(0, 1.2, -0.06))
			for s in [-1, 1]: bit(o, Vector3(0.26, 0.6, 0.28), k.darkened(0.12), Vector3(0.5 * s, 0.72, -0.12), false, Vector3(0.6, 0, 0)); bit(o, Vector3(0.1, 0.1, 0.06), c, Vector3(0.1 * s, 1.22, -0.27), true); leg(o, Vector3(0.24, 0.42, 0.26), k.darkened(0.2), Vector3(0.2 * s, 0.44, 0), 0 if s < 0 else 1)
			bit(o, Vector3(0.5, 0.08, 0.57), c, Vector3(0, 0.7, 0), true)
		"goose":
			bit(o, Vector3(0.55, 0.5, 0.95), Color(0.96, 0.95, 0.9), Vector3(0, 0.75, 0.1)); bit(o, Vector3(0.2, 0.8, 0.2), Color(0.98, 0.97, 0.94), Vector3(0, 1.25, -0.5), false, Vector3(-0.4, 0, 0)); bit(o, Vector3(0.26, 0.26, 0.36), Color(0.98, 0.97, 0.94), Vector3(0, 1.62, -0.72)); bit(o, Vector3(0.18, 0.12, 0.34), Color(1, 0.55, 0.12), Vector3(0, 1.58, -1.04), true); bit(o, Vector3(0.34, 0.2, 0.3), Color(0.55, 0.45, 0.35), Vector3(0, 0.9, 0.68), false, Vector3(0.5, 0, 0))
			for s in [-1, 1]: bit(o, Vector3(0.9, 0.1, 0.6), Color(0.75, 0.68, 0.55), Vector3(0.68 * s, 1.05, 0.1), false, Vector3(0, 0, 0.5 * s)); bit(o, Vector3(0.06, 0.07, 0.07), Color(0.1, 0.08, 0.06), Vector3(0.14 * s, 1.68, -0.82)); leg(o, Vector3(0.1, 0.5, 0.2), Color(1, 0.55, 0.12), Vector3(0.16 * s, 0.52, 0.1), 0 if s < 0 else 1)
		"egg": bit(n, Vector3(0.4, 0.4, 0.54), c, Vector3.ZERO, true); bit(n, Vector3(0.5, 0.3, 0.38), c.lightened(0.2), Vector3.ZERO, true); bit(n, Vector3(0.28, 0.5, 0.36), c.lightened(0.35), Vector3.ZERO, true)
		"basin":
			bit(n, Vector3(0.9, 0.2, 0.9), Color(0.5, 0.46, 0.44), Vector3(0, -0.1, 0)); bit(n, Vector3(0.76, 0.14, 0.76), c, Vector3(0, 0.08, 0), true); for i in 4: bit(n, Vector3(0.14, 0.36, 0.14), c, Vector3(0.4 * sin(i * 1.9), 0.2, 0.4 * cos(i * 1.9)), true)
		"name":   # a word, in letters nobody else can read (ogham: strokes along an edge)
			bit(n, Vector3(0.09, 0.09, 1.7), c, Vector3.ZERO, true); for i in 9: bit(n, Vector3(0.42 if i % 3 else 0.62, 0.08, 0.08), c.lightened(0.4), Vector3([0.2, -0.2, 0.0][i / 3 % 3], 0.02, -0.7 + i * 0.17), true, Vector3(0, 0.0 if i < 6 else 0.6, 0))
		"coach":   # black, tall, silent, with a skull lamp on each side and two horses without heads
			var k := Color(0.13, 0.12, 0.17); bit(o, Vector3(1.5, 1.3, 1.7), k, Vector3(0, 1.35, 0.9)); bit(o, Vector3(1.7, 0.18, 1.9), k.lightened(0.18), Vector3(0, 2.08, 0.9)); bit(o, Vector3(1.54, 0.5, 0.7), c.darkened(0.35), Vector3(0, 1.55, 0.95), true)
			for s in [-1, 1]:
				bit(o, Vector3(0.28, 0.3, 0.28), Color(0.95, 0.92, 0.8), Vector3(0.85 * s, 1.6, 0.0)); bit(o, Vector3(0.3, 0.12, 0.3), c, Vector3(0.85 * s, 1.62, -0.02), true)
				for z in [0.35, 1.5]: bit(o, Vector3(0.12, 0.8, 0.34), Color(0.85, 0.82, 0.7), Vector3(0.82 * s, 0.42, z)); bit(o, Vector3(0.12, 0.34, 0.8), Color(0.85, 0.82, 0.7), Vector3(0.82 * s, 0.42, z))
				var h := Node3D.new(); h.position = Vector3(0.42 * s, 0, -1.0); o.add_child(h); four(h, k.lightened(0.07), k, 1.3, 1.25, 0.5); bit(h, Vector3(0.3, 0.6, 0.34), k.lightened(0.07), Vector3(0, 1.45, -0.6), false, Vector3(-0.5, 0, 0)); bit(h, Vector3(0.3, 0.14, 0.34), c, Vector3(0, 1.72, -0.74), true, Vector3(-0.5, 0, 0))
		"star8":
			for i in 4: bit(n, Vector3(0.14, 0.12, 1.0 if i % 2 == 0 else 0.76), c if i % 2 == 0 else c.lightened(0.35), Vector3.ZERO, true, Vector3(0, PI * i / 4.0, 0))
			bit(n, Vector3(0.32, 0.2, 0.32), Color(1, 1, 0.85), Vector3.ZERO, true)
		"lion", "mushussu":
			var snake := look == "mushussu"; var k := Color(0.95, 0.68, 0.3) if not snake else Color(0.25, 0.42, 0.85); four(o, k, k.darkened(0.15) if not snake else Color(0.95, 0.75, 0.3), 1.6, 1.15, 0.6)
			if snake:   # scales, a long neck, a horn, and a sting in the tail
				bit(o, Vector3(0.34, 1.0, 0.36), k.lightened(0.1), Vector3(0, 1.4, -0.85), false, Vector3(-0.35, 0, 0)); bit(o, Vector3(0.4, 0.34, 0.8), k.lightened(0.15), Vector3(0, 1.9, -1.2)); bit(o, Vector3(0.12, 0.5, 0.12), Color(1, 0.85, 0.45), Vector3(0, 2.25, -1.05), true, Vector3(0.3, 0, 0)); bit(o, Vector3(0.1, 0.06, 0.4), Color(1, 0.3, 0.25), Vector3(0, 1.8, -1.7), true)
				for i in 5: bit(o, Vector3(0.64, 0.1, 0.16), Color(0.95, 0.75, 0.3), Vector3(0, 1.0 + 0.18, -0.6 + i * 0.3), true)
				bit(o, Vector3(0.16, 0.16, 1.1), k, Vector3(0, 1.35, 1.1), false, Vector3(0.7, 0, 0)); bit(o, Vector3(0.2, 0.36, 0.2), Color(1, 0.3, 0.25), Vector3(0, 1.8, 1.5), true)
			else:
				bit(o, Vector3(1.0, 1.0, 0.6), Color(0.72, 0.32, 0.14), Vector3(0, 1.3, -0.75)); bit(o, Vector3(0.55, 0.5, 0.6), k.lightened(0.1), Vector3(0, 1.36, -1.1)); bit(o, Vector3(0.32, 0.22, 0.3), k.lightened(0.3), Vector3(0, 1.22, -1.45)); bit(o, Vector3(0.1, 0.1, 1.0), k, Vector3(0, 1.3, 1.2), false, Vector3(0.6, 0, 0)); bit(o, Vector3(0.24, 0.24, 0.3), Color(0.72, 0.32, 0.14), Vector3(0, 1.6, 1.62))
			for s in [-1, 1]: bit(o, Vector3(0.1, 0.1, 0.08), Color(1, 1, 0.6), Vector3(0.15 * s, 1.46 if not snake else 1.96, -1.4 if not snake else -1.55), true)
		"brine": for i in 3: bit(n, Vector3.ONE * (0.5 - 0.06 * i), c.lightened(0.18 * i), Vector3.ZERO, true, Vector3(0.6 * i, 0.8 * i, 0.4 * i)); bit(n, Vector3(0.24 - 0.05 * i, 0.2, 0.3), Color(0.95, 1, 1), Vector3(0.1 * (i - 1), 0.05, 0.4 + 0.22 * i), true)
		"viper": for i in 8: bit(o, Vector3(0.26 - 0.022 * i, 0.22 - 0.015 * i, 0.26), c if i % 2 else c.darkened(0.35), Vector3(0.2 * sin(i * 1.1), 0.62, -0.3 + i * 0.22), i % 2 == 1); if i == 7: bit(o, Vector3(0.38, 0.24, 0.42), c, Vector3(0, 0.78, -0.56), true); bit(o, Vector3(0.3, 0.05, 0.06), Color(1, 1, 0.5), Vector3(0, 0.86, -0.74), true); bit(o, Vector3(0.05, 0.04, 0.3), Color(1, 0.25, 0.3), Vector3(0, 0.72, -0.88), true)
		"sting": bit(n, Vector3(0.08, 0.08, 0.7), c, Vector3.ZERO, true); bit(n, Vector3(0.2, 0.14, 0.22), Color(1, 0.4, 0.2), Vector3(0, 0, -0.38), true)
		"scorp":   # a man to the waist, a scorpion below
			var k := Color(0.62, 0.28, 0.2); bit(o, Vector3(0.85, 0.36, 1.1), k, Vector3(0, 0.55, 0.2)); bit(o, Vector3(0.55, 0.75, 0.4), Color(0.75, 0.5, 0.34), Vector3(0, 1.1, -0.3)); bit(o, Vector3(0.36, 0.38, 0.36), Color(0.75, 0.5, 0.34), Vector3(0, 1.66, -0.32)); bit(o, Vector3(0.44, 0.24, 0.42), Color(0.2, 0.25, 0.5), Vector3(0, 1.9, -0.32)); bit(o, Vector3(0.36, 0.34, 0.16), Color(0.15, 0.1, 0.1), Vector3(0, 1.5, -0.5))
			for i in 5: bit(o, Vector3(0.3 - 0.03 * i, 0.3, 0.3), k.lightened(0.06 * i), Vector3(0, 0.7 + 0.42 * i, 0.85 + 0.35 * sin(i * 0.8)))
			bit(o, Vector3(0.14, 0.2, 0.5), c, Vector3(0, 2.6, 0.5), true)
			for s in [-1, 1]:
				bit(o, Vector3(0.22, 0.22, 0.6), k, Vector3(0.6 * s, 0.6, -0.5)); bit(o, Vector3(0.36, 0.26, 0.36), k.lightened(0.15), Vector3(0.6 * s, 0.6, -0.9)); for i in 3: leg(o, Vector3(0.5, 0.12, 0.12), k.darkened(0.2), Vector3(0.6 * s, 0.3, -0.1 + i * 0.3), i % 2)
		"bullman", "fishman":   # up on two legs
			var fish := look == "fishman"; var k := Color(0.5, 0.3, 0.2) if not fish else Color(0.3, 0.65, 0.65); bit(o, Vector3(0.7, 0.8, 0.45), k, Vector3(0, 1.1, 0)); bit(o, Vector3(0.44, 0.44, 0.5), k.lightened(0.12), Vector3(0, 1.72, -0.1))
			for s in [-1, 1]:
				leg(o, Vector3(0.24, 0.7, 0.28), k.darkened(0.2), Vector3(0.2 * s, 0.72, 0), 0 if s < 0 else 1); bit(o, Vector3(0.2, 0.2, 0.7), k.lightened(0.06), Vector3(0.46 * s, 1.3, -0.35)); bit(o, Vector3(0.08, 0.08, 0.06), Color(1, 1, 0.6), Vector3(0.12 * s, 1.78, -0.36), true)
				if not fish: bit(o, Vector3(0.12, 0.42, 0.12), c.lightened(0.5), Vector3(0.34 * s, 2.02, -0.1), true, Vector3(0, 0, -0.6 * s))
			if fish: bit(o, Vector3(0.5, 0.9, 0.14), c, Vector3(0, 1.75, 0.3), true, Vector3(0.4, 0, 0)); bit(o, Vector3(0.12, 0.7, 0.5), c, Vector3(0, 1.0, 0.42), true)
			else: bit(o, Vector3(0.74, 0.14, 0.5), c, Vector3(0, 0.78, 0), true)
		"stormcrow":   # weather with a face
			for i in 5: bit(o, Vector3(0.7 - 0.08 * i, 0.4, 0.6 - 0.06 * i), Color(0.22, 0.25, 0.38).lightened(0.05 * i), Vector3(0.12 * sin(i * 2.0), 1.0 + 0.26 * i, 0.1 * cos(i * 2.0)))
			for s in [-1, 1]: bit(o, Vector3(1.0, 0.16, 0.5), Color(0.3, 0.34, 0.5), Vector3(0.8 * s, 1.6, 0.1), false, Vector3(0, 0, 0.4 * s)); bit(o, Vector3(0.14, 0.12, 0.08), c, Vector3(0.15 * s, 1.9, -0.28), true); bit(o, Vector3(0.12, 0.6, 0.12), c, Vector3(0.3 * s, 0.6, 0), true, Vector3(0, 0, 0.4 * s))
		"bull":   # the size of a cottage, blue as lapis, with stars on its flank
			o.scale = Vector3.ONE * 1.7; var k := Color(0.2, 0.3, 0.72); four(o, k, k.darkened(0.25), 2.0, 1.3, 0.95); bit(o, Vector3(1.15, 0.9, 0.9), k.lightened(0.08), Vector3(0, 1.35, -0.7)); bit(o, Vector3(0.66, 0.66, 0.7), k.lightened(0.14), Vector3(0, 1.2, -1.4)); bit(o, Vector3(0.46, 0.3, 0.3), Color(0.95, 0.75, 0.3), Vector3(0, 1.0, -1.82), true); bit(o, Vector3(0.12, 0.9, 0.12), k.darkened(0.2), Vector3(0, 1.0, 1.1), false, Vector3(-0.4, 0, 0))
			for s in [-1, 1]:
				bit(o, Vector3(0.7, 0.2, 0.2), Color(1, 0.85, 0.4), Vector3(0.62 * s, 1.6, -1.4), true); bit(o, Vector3(0.18, 0.5, 0.18), Color(1, 0.95, 0.7), Vector3(0.95 * s, 1.85, -1.45), true); bit(o, Vector3(0.12, 0.12, 0.08), Color(1, 0.4, 0.2), Vector3(0.22 * s, 1.36, -1.77), true)
				for i in 4: bit(o, Vector3(0.05, 0.16, 0.16), Color(1, 0.95, 0.7), Vector3(0.5 * s, 0.95 + 0.25 * (i % 2), -0.5 + i * 0.36), true)
			bit(o, Vector3(0.36, 0.1, 0.36), Color(1, 0.95, 0.7), Vector3(0, 1.82, -0.5), true)
		"sickle": for i in 7: var a := -0.4 + i * 0.42; bit(n, Vector3(0.3, 0.08, 0.2 - 0.018 * i), c if i % 2 else c.lightened(0.2), Vector3(cos(a) * 0.46, 0, sin(a) * 0.46), true, Vector3(0, -a + PI / 2, 0)); if i == 0: bit(n, Vector3(0.14, 0.12, 0.5), Color(0.5, 0.34, 0.24), Vector3(0.5, 0, -0.5))
		"ropes": for i in 6: bit(n, Vector3(0.16, 0.14, 0.34), c if i % 2 else c.darkened(0.25), Vector3(0.12 * (1 if i % 2 else -1), 0, -0.5 + i * 0.22), true, Vector3(0, 0.5 if i % 2 else -0.5, 0)); if i == 0: bit(n, Vector3(0.5, 0.12, 0.12), Color(0.9, 0.25, 0.3), Vector3(0, 0.02, -0.55), true); bit(n, Vector3(0.12, 0.12, 0.5), Color(0.9, 0.25, 0.3), Vector3(0, 0.02, 0.75), true)
	return n
