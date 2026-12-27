class_name Revel
## What champions 72 to 81 throw, raise and leave on the ground. Court asks here for any name it does not know.
const GOLD := Color(1, 0.8, 0.34)
const BRONZE := Color(0.86, 0.56, 0.3)
const VINE := Color(0.36, 0.62, 0.28)
const GRAPE := Color(0.55, 0.25, 0.78)
const WATER := Color(0.4, 0.78, 1.0)
const FOAM := Color(0.9, 0.98, 1.0)
const BARK := Color(0.46, 0.31, 0.22)
const PINE := Color(0.2, 0.46, 0.32)
const LAPIS := Color(0.2, 0.32, 0.8)
const BRICK := Color(0.82, 0.62, 0.4)
const MARBLE := Color(0.96, 0.93, 0.88)

static func beast(c: Color, dark: Color, size: float, how: String) -> Node3D:   # four legs at full gallop: a horse, a lion or a bull
	var o := Node3D.new(); var n := Node3D.new(); o.add_child(n); n.scale = Vector3.ONE * size; var neck := 0.62 if how == "horse" else 0.16
	n.add_child(Fx.limb([[0, 0.05, 0.85, 0.36, 0.4], [0, 0.1, 0.5, 0.56, 0.6], [0, 0.04, 0.0, 0.5, 0.52], [0, 0.12, -0.5, 0.62 if how != "bull" else 0.82, 0.68 if how != "bull" else 0.88], [0, 0.18, -0.8, 0.44, 0.5]], c, true))
	n.add_child(Fx.limb([[0, 0.24, -0.72, 0.4, 0.46], [0, 0.2 + neck * 0.6, -1.05, 0.32, 0.36], [0, 0.2 + neck, -1.3, 0.34, 0.34], [0, 0.08 + neck, -1.65, 0.24, 0.26], [0, 0.02 + neck, -1.86, 0.2, 0.2]], c.lightened(0.06), true))
	for s in [-1, 1]:
		n.add_child(Fx.limb([[0.2 * s, -0.05, -0.55, 0.2, 0.24], [0.21 * s, -0.3, -0.95 - 0.1 * s, 0.14, 0.15], [0.2 * s, -0.42, -1.3 - 0.12 * s, 0.13, 0.13]], c, true)); n.add_child(Fx.limb([[0.2 * s, -0.02, 0.6, 0.24, 0.3], [0.22 * s, -0.24, 1.0 + 0.1 * s, 0.14, 0.15], [0.2 * s, -0.46, 1.35 + 0.12 * s, 0.13, 0.13]], c, true))
		n.add_child(Fx.ball(Vector3(0.09, 0.1, 0.1), Color(1, 0.96, 0.7), Vector3(0.14 * s, 0.28 + neck, -1.42)))
		if how == "bull": n.add_child(Fx.limb([[0.12 * s, 0.42, -1.25, 0.15, 0.15], [0.52 * s, 0.5, -1.35, 0.14, 0.14], [0.72 * s, 0.72, -1.62, 0.1, 0.1], [0.66 * s, 0.86, -1.95, 0.02, 0.02]], GOLD, true))
		else: n.add_child(Fx.cone(Vector3(0.12, 0.22, 0.1), dark, Vector3(0.12 * s, 0.46 + neck, -1.24), true))
	match how:
		"horse":
			for i in 5: var p := Fx.cut("petal", Vector3(0.16, 0.07, 0.5), dark, Vector3(0, 0.95 - 0.13 * i, -1.12 + 0.17 * i)); p.rotation = Vector3(-0.5, PI, 0); n.add_child(p)
			for i in 3: var p := Fx.cut("petal", Vector3(0.2, 0.08, 0.8), dark, Vector3(0.1 * (i - 1), 0.2, 1.15)); p.rotation = Vector3(0.15, PI + 0.25 * (i - 1), 0); n.add_child(p)
		"lion":
			for i in 11: var a := TAU * i / 11.0; var h := Node3D.new(); h.position = Vector3(0, 0.34, -1.08); h.rotation.z = a; n.add_child(h); var p := Fx.cut("petal", Vector3(0.28, 0.16, 0.46), dark if i % 2 else dark.lightened(0.12), Vector3(0, 0.3, 0)); p.rotation.x = -PI / 2; h.add_child(p)
			n.add_child(Fx.limb([[0, 0.16, 0.9, 0.08, 0.08], [0.1, 0.4, 1.25, 0.07, 0.07], [0.16, 0.42, 1.55, 0.06, 0.06]], c, true)); n.add_child(Fx.ball(Vector3(0.18, 0.18, 0.24), dark, Vector3(0.17, 0.42, 1.64)))
		"bull": n.add_child(Fx.limb([[0, 0.2, 0.9, 0.07, 0.07], [0.12, 0.42, 1.2, 0.06, 0.06], [0.2, 0.3, 1.6, 0.05, 0.05]], c, true)); n.add_child(Fx.ball(Vector3(0.3, 0.3, 0.36), dark, Vector3(0, 0.44, -0.72)))
	return o
static func bird(c: Color, tip: Color, size: float, beak: Color) -> Node3D:
	var o := Node3D.new(); var n := Node3D.new(); o.add_child(n); n.scale = Vector3.ONE * size
	n.add_child(Fx.limb([[0, 0.04, -0.46, 0.2, 0.2], [0, 0, -0.12, 0.3, 0.26], [0, 0, 0.24, 0.2, 0.16], [0, 0, 0.6, 0.3, 0.05]], c, true)); var b := Fx.cone(Vector3(0.1, 0.22, 0.1), beak, Vector3(0, 0.02, -0.64), true); b.rotation.x = -PI / 2; n.add_child(b)
	for s in [-1, 1]:
		n.add_child(Fx.ball(Vector3.ONE * 0.06, Color(0.1, 0.08, 0.12), Vector3(0.09 * s, 0.1, -0.5))); var w := Node3D.new(); w.name = "wing_right" if s > 0 else "wing_left"; w.set_meta("side", s); w.position = Vector3(0.1 * s, 0.06, -0.12); o.add_child(w); w.scale = Vector3.ONE * size; w.position *= size
		for i in 5: var f := Fx.cut("feather", Vector3(0.22, 0.06, 0.8 - 0.08 * i), tip if i % 2 else c, Vector3((0.16 + 0.14 * i) * s, 0, 0.08 + 0.05 * i)); f.rotation.y = PI + s * (1.2 - 0.2 * i); w.add_child(f)
	return o
static func snake(c: Color, belly: Color, long: float, at := Vector3.ZERO) -> Node3D:
	var l := []; for i in 12: var k := i / 11.0; l.append([0.24 * sin(k * 9.0) * (0.3 + k), 0, (k - 0.25) * long, lerpf(0.24, 0.05, k), lerpf(0.2, 0.05, k)])
	var n := Node3D.new(); n.position = at; n.add_child(Fx.limb(l, c, true, true)); n.add_child(Fx.ball(Vector3(0.34, 0.22, 0.42), c.lightened(0.12), Vector3(l[0][0], 0.02, -0.25 * long - 0.1)))
	for s in [-1, 1]: n.add_child(Fx.ball(Vector3.ONE * 0.08, Color(1, 0.9, 0.3), Vector3(l[0][0] + 0.11 * s, 0.1, -0.25 * long - 0.18)))
	for i in 5: n.add_child(Fx.ball(Vector3(0.14, 0.1, 0.16), belly, Vector3(l[2 * i + 1][0], 0.1, l[2 * i + 1][2])))
	return n
static func jar(c: Color, band: Color, tall: float) -> Node3D:   # an amphora standing on its foot
	var o := Node3D.new(); var t := tall; o.add_child(Fx.limb([[0, 0, 0, 0.2 * t, 0.2 * t], [0, 0.2 * t, 0, 0.42 * t, 0.42 * t], [0, 0.52 * t, 0, 0.62 * t, 0.62 * t], [0, 0.76 * t, 0, 0.3 * t, 0.3 * t], [0, 0.94 * t, 0, 0.24 * t, 0.24 * t], [0, 1.0 * t, 0, 0.36 * t, 0.36 * t]], c))
	o.add_child(Fx.hoop(0.3 * t, 0.07 * t, band, Vector3(0, 0.52 * t, 0), false)); for s in [-1, 1]: o.add_child(Fx.limb([[0.13 * t * s, 0.92 * t, 0, 0.07 * t, 0.07 * t], [0.32 * t * s, 0.86 * t, 0, 0.07 * t, 0.07 * t], [0.28 * t * s, 0.62 * t, 0, 0.07 * t, 0.07 * t]], c.darkened(0.15)))
	return o
static func tree(tall: float, c: Color) -> Node3D:
	var o := Node3D.new(); o.add_child(Fx.rod(Vector3(0.34, tall, 0.34), BARK, Vector3(0, tall * 0.5, 0))); for i in 4: o.add_child(Fx.cone(Vector3(1.0 - 0.19 * i, 0.62, 1.0 - 0.19 * i) * tall * 0.42, c.lightened(0.07 * i), Vector3(0, tall * (0.42 + 0.19 * i), 0)))
	return o
static func lotus(c: Color, r: float) -> Node3D:
	var o := Node3D.new()
	for ring in 2: for i in 7: var a := TAU * (i + 0.5 * ring) / 7.0; var p := Fx.cut("petal", Vector3(0.42, 0.14, 0.8 - 0.22 * ring) * r, c.lightened(0.22 * ring), Vector3(cos(a), 0.12 + 0.22 * ring, sin(a)) * r * (0.42 - 0.12 * ring)); p.rotation = Vector3(-0.35 - 0.5 * ring, -a - PI / 2, 0); o.add_child(p)
	o.add_child(Fx.ball(Vector3(0.34, 0.28, 0.34) * r, GOLD, Vector3(0, 0.24 * r, 0))); return o
static func nymph(c: Color, tall: float, way := 1) -> Node3D:   # a figure all of water, arms out
	var o := Node3D.new(); var t := tall; o.add_child(Fx.limb([[0, 0, 0.1 * t, 0.62 * t, 0.5 * t], [0.05 * t * way, 0.24 * t, 0, 0.36 * t, 0.3 * t], [0, 0.44 * t, 0, 0.22 * t, 0.2 * t], [0, 0.62 * t, 0, 0.3 * t, 0.22 * t], [0, 0.74 * t, 0, 0.12 * t, 0.12 * t]], c, true))
	o.add_child(Fx.ball(Vector3(0.22, 0.25, 0.22) * t, c.lightened(0.15), Vector3(0, 0.86 * t, 0))); o.add_child(Fx.limb([[0, 0.98 * t, 0, 0.12 * t, 0.12 * t], [0, 0.92 * t, 0.12 * t, 0.2 * t, 0.12 * t], [0, 0.66 * t, 0.2 * t, 0.16 * t, 0.08 * t], [0, 0.44 * t, 0.26 * t, 0.03 * t, 0.03 * t]], c.darkened(0.1), true))
	for s in [-1, 1]: o.add_child(Fx.limb([[0.14 * t * s, 0.66 * t, 0, 0.09 * t, 0.09 * t], [0.3 * t * s, 0.7 * t, -0.14 * t, 0.07 * t, 0.07 * t], [0.34 * t * s, 0.86 * t, -0.3 * t, 0.05 * t, 0.05 * t]], c, true))
	return o

static func shot(look: String, c: Color) -> Node3D:
	var n := Node3D.new()
	match look:
		"dolphin":
			n.add_child(Fx.limb([[0, -0.1, -0.85, 0.08, 0.07], [0, -0.05, -0.65, 0.14, 0.13], [0, 0.06, -0.45, 0.32, 0.34], [0, 0.14, -0.05, 0.4, 0.44], [0, 0.06, 0.4, 0.24, 0.28], [0, -0.12, 0.75, 0.1, 0.12]], c, true)); n.add_child(Fx.limb([[0, -0.08, -0.5, 0.22, 0.14], [0, -0.04, 0.0, 0.28, 0.18], [0, -0.08, 0.35, 0.14, 0.12]], FOAM, true))
			var f := Fx.cone(Vector3(0.1, 0.34, 0.26), c.darkened(0.12), Vector3(0, 0.44, 0.06), true); f.rotation.x = 0.6; n.add_child(f)
			for s in [-1, 1]: var p := Fx.cut("petal", Vector3(0.2, 0.06, 0.42), c.darkened(0.12), Vector3(0.14 * s, -0.16, 0.86)); p.rotation.y = PI + 0.8 * s; n.add_child(p); var q := Fx.cut("petal", Vector3(0.16, 0.06, 0.4), c.darkened(0.12), Vector3(0.24 * s, 0, -0.12)); q.rotation.y = PI - 0.9 * s; n.add_child(q); n.add_child(Fx.ball(Vector3.ONE * 0.07, Color(0.1, 0.1, 0.2), Vector3(0.15 * s, 0.12, -0.5)))
		"brokenspear":
			n.add_child(Fx.cut("leaf", Vector3(0.34, 0.14, 0.9), Color(0.92, 0.96, 1), Vector3(0, 0, -0.45))); n.get_child(-1).rotation.y = PI; n.add_child(Fx.limb([[0, 0, -0.05, 0.12, 0.12], [0, 0, 0.55, 0.1, 0.1]], BARK, true)); for i in 3: n.add_child(Fx.limb([[0.04 * (i - 1), 0, 0.5, 0.05, 0.05], [0.13 * (i - 1), 0.05 * (i % 2), 0.78, 0.015, 0.015]], BARK.lightened(0.3), true))
			n.add_child(Fx.hoop(0.08, 0.05, GOLD, Vector3(0, 0, 0.02))); n.get_child(-1).rotation.x = PI / 2
		"pinetrunk":   # crosswise, so that nobody gets round it easily
			n.add_child(Fx.limb([[-0.95, 0, 0, 0.42, 0.42], [-0.3, 0, 0, 0.36, 0.36], [0.4, 0, 0, 0.28, 0.28], [0.7, 0, 0, 0.2, 0.2]], BARK, true)); n.add_child(Fx.ball(Vector3(0.05, 0.4, 0.4), Color(0.9, 0.72, 0.46), Vector3(-0.97, 0, 0)))
			for i in 8: var p := Fx.cut("leaf", Vector3(0.3, 0.12, 0.72), PINE.lightened(0.08 * (i % 3)), Vector3(0.3 + 0.1 * i, 0.08 * (i % 2), 0.12 * (i % 3 - 1))); p.rotation = Vector3(0.2 * (i % 2), -PI / 2 + 0.7 * (i % 3 - 1), 0); n.add_child(p)
			for i in 3: n.add_child(Fx.drip(Vector3(0.18, 0.18, 0.8), c, Vector3(0.6 * (i - 1), 0, 0.55)))
		"bulltail":   # a knotted rope with a noose
			n.add_child(Fx.hoop(0.42, 0.11, c, Vector3(0, 0, -0.2))); n.add_child(Fx.hoop(0.42, 0.05, c.lightened(0.35), Vector3(0, 0.06, -0.2))); n.add_child(Fx.ball(Vector3.ONE * 0.26, c.darkened(0.15), Vector3(0, 0, 0.26))); for i in 4: n.add_child(Fx.limb([[0, 0, 0.3, 0.06, 0.06], [0.14 * (i - 1.5), 0.02, 0.75, 0.02, 0.02]], c.darkened(0.3), true))
		"bullleg":
			n.add_child(Fx.limb([[0, 0, 0.6, 0.5, 0.5], [0, 0.04, 0.25, 0.66, 0.6], [0, 0, -0.15, 0.4, 0.38], [0.04, -0.03, -0.5, 0.2, 0.2], [0, 0, -0.85, 0.22, 0.2]], Color(0.56, 0.32, 0.24), true)); n.add_child(Fx.ball(Vector3(0.44, 0.44, 0.16), Color(0.95, 0.5, 0.45), Vector3(0, 0, 0.72))); n.add_child(Fx.ball(Vector3(0.18, 0.18, 0.1), Color(1, 0.95, 0.85), Vector3(0, 0, 0.8)))
			for s in [-1, 1]: n.add_child(Fx.limb([[0.07 * s, 0, -0.85, 0.12, 0.18], [0.08 * s, 0, -1.08, 0.1, 0.13]], Color(0.2, 0.16, 0.18), true))
		"heavenbull":
			var b := beast(Color(0.34, 0.42, 0.95), Color(0.16, 0.2, 0.56), 1.55, "bull"); n.add_child(b); for i in 13: var a := i * 2.4; n.add_child(Fx.ball(Vector3.ONE * (0.09 + 0.05 * (i % 3)), Color(1, 0.95, 0.65), Vector3(0.5 * sin(a), 0.72 + 0.16 * cos(a * 1.3), -0.9 + 0.17 * i)))   # a body of night sky
			for i in 4: n.add_child(Fx.drip(Vector3(0.5, 0.4, 2.0), Color(0.5, 0.6, 1.0) if i % 2 else GOLD, Vector3(0.55 * (i - 1.5), -0.3, 2.2)))
			for s in [-1, 1]: n.add_child(Fx.limb([[0.14 * s, 0.1, -2.95, 0.2, 0.2], [0.4 * s, 0.05, -3.2, 0.12, 0.12], [0.5 * s, 0.2, -3.5, 0.02, 0.02]], Color(1, 0.7, 0.4), true))
		"breeze":
			for i in 3:
				var arc := []; for j in 8: var a := (j - 3.5) * 0.3; arc.append([sin(a) * (0.42 - 0.1 * i), 0.05 * i, 0.3 * i - 0.1 - cos(a) * (0.42 - 0.1 * i), 0.02 + 0.14 * cos(a * 1.4), 0.07])
				n.add_child(Fx.limb(arc, FOAM if i == 0 else c.lightened(0.15 * i), true, true))
			n.add_child(Fx.cut("leaf", Vector3(0.14, 0.06, 0.32), Color(0.5, 0.85, 0.4), Vector3(0.1, 0.12, 0.25)))
		"windcoil":   # a roll of wind, broad side on
			for k in 3:
				var l := []; for i in 17: var a := i * 0.75 + k * 2.1; l.append([-0.72 + i * 0.09, cos(a) * 0.34, sin(a) * 0.34, 0.1, 0.1])
				n.add_child(Fx.limb(l, [FOAM, c, c.lightened(0.3)][k], true, true))
			for i in 5: var p := Fx.cut("petal", Vector3(0.18, 0.08, 0.26), Color(1, 0.7, 0.85) if i % 2 else Color(1, 1, 0.85), Vector3(0.32 * (i - 2), 0.3 * sin(i * 2.0), 0.4 + 0.1 * (i % 2))); p.rotation.y = i; n.add_child(p)
		"windhorse":
			n.add_child(beast(FOAM.lerp(c, 0.35), c.lightened(0.35), 0.95, "horse")); for i in 4: n.add_child(Fx.drip(Vector3(0.24, 0.2, 1.5), c, Vector3(0.3 * (i - 1.5), -0.1, 1.4)))
		"turneddisc":
			var o := Node3D.new(); n.add_child(o); o.add_child(Fx.disc_of(0.42, 0.14, GOLD)); o.add_child(Fx.disc_of(0.24, 0.19, BRONZE)); o.add_child(Fx.hoop(0.42, 0.06, Color(1, 0.95, 0.7))); n.add_child(Fx.hoop(0.62, 0.05, c, Vector3(0, 0.02, 0.1))); n.add_child(Fx.drip(Vector3(0.6, 0.2, 1.3), c, Vector3(0, -0.03, 0.6)))
		"redlotus": var o := lotus(c, 0.62); o.rotation.x = -PI / 2.4; n.add_child(o); n.add_child(Fx.limb([[0, 0, 0.1, 0.07, 0.07], [0.08, -0.03, 0.5, 0.06, 0.06], [0, 0, 0.95, 0.03, 0.03]], VINE, true))
		"huntspear":
			n.add_child(Fx.limb([[0, 0, -0.7, 0.1, 0.1], [0, 0, 1.3, 0.08, 0.08]], BARK, true)); var t := Fx.cut("leaf", Vector3(0.36, 0.13, 0.95), Color(0.95, 0.97, 1), Vector3(0, 0, -1.05)); t.rotation.y = PI; n.add_child(t); for s in [-1, 1]: n.add_child(Fx.limb([[0, 0, -0.55, 0.09, 0.09], [0.28 * s, 0, -0.68, 0.03, 0.03]], GOLD, true)); var f := Fx.cut("petal", Vector3(0.16, 0.05, 0.6), c, Vector3(0.14 * s, 0, 0.05)); f.rotation.y = PI + 0.35 * s; n.add_child(f)
		"waterlamp":
			n.add_child(lotus(Color(1, 0.6, 0.7), 0.42)); n.add_child(Fx.drip(Vector3(0.22, 0.22, 0.46), Color(1, 0.8, 0.3), Vector3(0, 0.34, 0))); n.get_child(-1).rotation.x = PI / 2; n.add_child(Fx.hoop(0.34, 0.04, WATER, Vector3(0, -0.06, 0)))
		"huntlion": n.add_child(beast(Color(0.95, 0.72, 0.36), Color(0.68, 0.34, 0.16), 0.95, "lion"))
		"twindrop": n.add_child(Fx.drip(Vector3(0.3, 0.3, 0.72), c, Vector3.ZERO)); n.add_child(Fx.ball(Vector3(0.12, 0.12, 0.14), Color.WHITE, Vector3(-0.05, 0.12, -0.12))); n.add_child(Fx.hoop(0.2, 0.035, FOAM, Vector3(0, 0, 0.2))); n.get_child(-1).rotation.x = PI / 2
		"lilyarm":   # two arms of water reaching, a lily on the wrist
			for s in [-1, 1]:
				n.add_child(Fx.limb([[0.1 * s, 0, 0.7, 0.16, 0.16], [0.34 * s, 0.05, 0.15, 0.17, 0.17], [0.3 * s, 0.06, -0.3, 0.13, 0.13], [0.1 * s, 0.03, -0.62, 0.15, 0.1]], c, true)); for i in 3: n.add_child(Fx.limb([[0.1 * s, 0.03, -0.6, 0.06, 0.06], [(0.02 + 0.07 * i) * s, 0.02, -0.84 + 0.04 * i, 0.03, 0.03]], c.lightened(0.25), true))
			var o := lotus(Color(1, 0.97, 1), 0.3); o.position = Vector3(0, 0.12, 0.45); n.add_child(o)
		"dovepair": n = bird(Color(1, 0.98, 1), c.lightened(0.55), 0.72, Color(1, 0.6, 0.5)); var h := Gifts.piece("heart", Color(1, 0.5, 0.7), Color.WHITE); h.scale = Vector3.ONE * 0.6; h.position = Vector3(0, 0.12, 0.55); n.add_child(h)
		"nectar":
			n.add_child(Fx.drip(Vector3(0.4, 0.36, 1.0), c, Vector3(0, 0, 0.1))); n.add_child(Fx.ball(Vector3(0.2, 0.16, 0.22), Color(1, 1, 0.85), Vector3(-0.04, 0.12, -0.12))); for i in 3: n.add_child(Fx.ball(Vector3.ONE * (0.16 - 0.03 * i), Color(1, 0.66, 0.25), Vector3(0.17 * (i % 2 * 2 - 1), 0.08, 0.3 + 0.24 * i)))
		"zeuseagle": n = bird(Color(0.55, 0.34, 0.2), GOLD, 1.35, GOLD); n.add_child(Fx.ball(Vector3(0.32, 0.3, 0.36), Color(1, 0.97, 0.9), Vector3(0, 0.08, -0.66)))
		"omenbird": n = bird(Color(0.36, 0.62, 0.56), Color(0.9, 1, 0.75), 0.82, GOLD)
		"twinsnake": n.add_child(snake(c, Color(1, 0.95, 0.6), 1.5))
		"brightdisc":   # a hand mirror's flash
			n.add_child(Fx.disc_of(0.27, 0.07, Color(1, 0.95, 0.98))); n.get_child(-1).rotation.x = 0.3; n.add_child(Fx.hoop(0.28, 0.06, GOLD)); n.get_child(-1).rotation.x = 0.3; for i in 6: var a := TAU * i / 6.0; var y := Fx.cut("blade", Vector3(0.1, 0.05, 0.4), c if i % 2 else Color(1, 0.92, 0.6), Vector3(cos(a), 0, sin(a)) * 0.45); y.rotation.y = -a - PI / 2; n.add_child(y)
			n.add_child(Fx.drip(Vector3(0.36, 0.16, 0.9), c, Vector3(0, -0.04, 0.5)))
		"cursebowl":
			n.add_child(Fx.limb([[0, -0.2, 0, 0.3, 0.3], [0, 0, 0, 0.66, 0.66], [0, 0.14, 0, 0.8, 0.8]], Color(0.42, 0.28, 0.26))); n.add_child(Fx.disc_of(0.34, 0.06, Color(0.45, 1, 0.4), Vector3(0, 0.16, 0))); for i in 4: n.add_child(Fx.drip(Vector3(0.24, 0.24, 0.8 - 0.1 * i), Color(0.4, 0.9, 0.4) if i % 2 else Color(0.35, 0.15, 0.45), Vector3(0.2 * (i - 1.5), 0.18, 0.4 + 0.1 * i)))
	return n

# ---- how a marked spot goes off
static func build(what: String, r: float) -> Node3D:
	var o := Node3D.new()
	match what:
		"winejar":   # it bursts: shards, a crown of wine, grapes rolling
			for i in 9: var a := TAU * i / 9.0; var p := Fx.limb([[cos(a) * r * 0.35, 0, sin(a) * r * 0.35, 0.5, 0.5], [cos(a) * r * 0.6, 0.9, sin(a) * r * 0.6, 0.34, 0.34], [cos(a) * r * 0.86, 1.25, sin(a) * r * 0.86, 0.2, 0.2], [cos(a) * r * 1.0, 1.0, sin(a) * r * 1.0, 0.04, 0.04]], Color(0.62, 0.1, 0.32) if i % 2 else Color(0.78, 0.16, 0.42), true); o.add_child(p)
			for i in 6: var a := i * 2.4; o.add_child(Fx.chip(Vector3(0.5, 0.16, 0.42), Color(0.85, 0.48, 0.3), Vector3(cos(a) * r * 0.6, 0.12, sin(a) * r * 0.6), i))
			for i in 10: var a := i * 2.4 + 1.0; o.add_child(Fx.ball(Vector3.ONE * 0.26, GRAPE.lightened(0.1 * (i % 3)), Vector3(cos(a) * r * 0.85, 0.12, sin(a) * r * 0.85)))
		"pinefall":
			for i in 3: var h := Node3D.new(); var a := i * 2.1; h.position = Vector3(cos(a) * r * 0.35, 0.3, sin(a) * r * 0.35); h.rotation = Vector3(PI / 2 - 0.12 * i, a, 0); o.add_child(h); var q := tree(r * 1.5, PINE); q.position.y = -r * 0.75; h.add_child(q)
			for i in 6: var a := i * 1.05; o.add_child(Fx.chip(Vector3(0.6, 0.4, 0.5), Color(0.5, 0.4, 0.32), Vector3(cos(a) * r * 0.85, 0.12, sin(a) * r * 0.85), i))
		"cedarfall":
			var q := tree(r * 2.3, Color(0.24, 0.52, 0.34)); q.rotation.z = PI / 2 - 0.08; q.position = Vector3(r * 1.1, 0.35, 0); o.add_child(q); for i in 9: var a := i * 2.4; var l := Fx.cut("leaf", Vector3(0.2, 0.07, 0.5), Color(0.4, 0.75, 0.4), Vector3(cos(a) * r * 0.8, 0.5 + 0.3 * (i % 3), sin(a) * r * 0.8)); l.rotation = Vector3(0.6, -a, 0); o.add_child(l)
		"newstar":   # an eight-pointed star, a lotus opening under it
			var l := lotus(Color(1, 0.42, 0.52), r * 1.0); o.add_child(l); var s := Gifts.piece("star", Color(1, 0.9, 0.55), Color.WHITE); s.scale = Vector3.ONE * r * 1.7; s.position.y = 1.5; s.rotation.x = -0.9; o.add_child(s); var u := Gifts.piece("star", Color(1, 0.62, 0.7), Color.WHITE); u.scale = Vector3.ONE * r * 1.2; u.position.y = 1.45; u.rotation = Vector3(-0.9, 0.62, 0); o.add_child(u)
		"embrace":   # arms of water round whoever stands there
			for i in 6: var a := TAU * i / 6.0; var d := Vector3(cos(a), 0, sin(a)); var e := Vector3(cos(a + 0.9), 0, sin(a + 0.9)); o.add_child(Fx.limb([[d.x * r, -0.1, d.z * r, 0.44, 0.44], [d.x * r * 0.98, 0.8, d.z * r * 0.98, 0.36, 0.36], [e.x * r * 0.75, 1.5, e.z * r * 0.75, 0.28, 0.28], [e.x * r * 0.3, 1.7, e.z * r * 0.3, 0.2, 0.2], [0, 1.45, 0, 0.1, 0.1]], WATER if i % 2 else Color(0.25, 0.58, 0.95), true))
			for i in 5: var a := TAU * i / 5.0; var q := lotus(Color(1, 0.96, 1), 0.5); q.position = Vector3(cos(a) * r * 0.6, 0.06, sin(a) * r * 0.6); o.add_child(q)
		"fountain":
			o.add_child(Fx.limb([[0, 0, 0, r * 0.8, r * 0.8], [0, 1.2, 0, r * 0.42, r * 0.42], [0, 2.4, 0, r * 0.34, r * 0.34], [0, 3.2, 0, r * 0.6, r * 0.6], [0, 3.5, 0, r * 0.2, r * 0.2]], WATER, true)); for i in 10: var a := TAU * i / 10.0; var d := Vector3(cos(a), 0, sin(a)) * r; o.add_child(Fx.limb([[d.x * 0.1, 3.2, d.z * 0.1, 0.24, 0.24], [d.x * 0.6, 3.1, d.z * 0.6, 0.2, 0.2], [d.x * 0.95, 1.8, d.z * 0.95, 0.16, 0.16], [d.x * 1.05, 0.1, d.z * 1.05, 0.06, 0.06]], FOAM if i % 2 else WATER, true))
			for i in 8: var a := TAU * i / 8.0; o.add_child(Fx.chip(Vector3(0.7, 0.4, 0.42), MARBLE, Vector3(cos(a) * r * 0.98, 0.14, sin(a) * r * 0.98), i)); o.get_child(-1).rotation.y = -a - PI / 2
		"sevenyears":   # seven rings, turning over from one colour to the other
			for i in 7: var q := Fx.hoop(r * (0.28 + 0.12 * i), 0.13, Color(0.35, 0.9, 0.65) if i % 2 else Color(0.8, 0.55, 1), Vector3(0, 0.2 + 0.24 * i, 0)); q.rotation = Vector3(0.12 * sin(i * 2.0), 0, 0.12 * cos(i * 2.0)); o.add_child(q)
			for s in [-1, 1]: var q := snake(Color(0.3, 0.8, 0.5) if s > 0 else Color(0.7, 0.45, 0.95), Color(1, 1, 0.8), r * 1.3, Vector3(0.5 * s, 0.15, 0)); q.rotation.y = PI * 0.5 * (s + 1); o.add_child(q)
		"dazzle":
			for i in 10: var a := TAU * i / 10.0; var y := Fx.cut("blade", Vector3(0.3, 0.12, r * (0.95 if i % 2 else 0.7)), Color(1, 0.5, 0.85) if i % 2 else Color(1, 0.92, 0.55), Vector3(cos(a), 0, sin(a)) * r * 0.55 + Vector3.UP * 0.8); y.rotation = Vector3(0.35, -a - PI / 2, 0); o.add_child(y)
			o.add_child(Fx.ball(Vector3.ONE * r * 0.55, Color(1, 0.97, 0.92), Vector3(0, 1.0, 0))); for i in 5: var a := TAU * i / 5.0; var h := Gifts.piece("heart", Color(1, 0.45, 0.75), Color.WHITE); h.position = Vector3(cos(a) * r * 0.8, 1.6, sin(a) * r * 0.8); h.rotation.x = -0.9; h.scale = Vector3.ONE * 1.3; o.add_child(h)
	return o

# ---- what stays: see Court.scene
static func scene(s: Spectacle, men: Array) -> bool:
	var rad := s.rad
	match s.kind:
		"ivybed":
			s.paint(rad, "float n = sin(q.x * 9.0 + sin(q.y * 7.0) * 1.5) * sin(q.y * 8.0 + sin(q.x * 6.0) * 1.5); c = mix(a.rgb, b.rgb, step(0.2, n)); k = step(d, 0.97 + 0.04 * sin(w * 9.0)) * 0.8;", Color(0.16, 0.34, 0.2), Color(0.28, 0.52, 0.26))
			for i in 16:
				var h := s.hub(s.about(i * 5, 16, rad * (0.3 + 0.62 * fmod(i * 0.618, 1.0)))); h.rotation.y = i * 1.3; for q in 3: s.own(Fx.cut("leaf", Vector3(0.36, 0.1, 0.5), VINE.lightened(0.1 * q), Vector3(0.24 * (q - 1), 0.12 + 0.06 * q, 0.1 * q)), h).rotation = Vector3(-0.5, 0.8 * (q - 1), 0)
				if i % 3 == 0: for g in 6: s.own(Fx.ball(Vector3.ONE * 0.19, GRAPE.lightened(0.08 * (g % 3)), Vector3(0.12 * (g % 3 - 1), 0.42 - 0.13 * (g / 3), 0.05 * (g % 2))), h)
				s.put(h, i)
		"bacchanal":   # a ring of dancers, torches between them, vines and wine on the floor
			s.paint(rad, "float v = sin(w * 5.0 + 3.0 * sin(d * 6.0 - t * 1.2)); float r1 = fract(d * 2.0 - t * 0.55); c = mix(a.rgb, b.rgb, step(0.3, v)); c = mix(c, vec3(1.0, 0.8, 0.4), 0.7 * step(0.88, r1)); k = step(d, 0.97) * (0.5 + 0.2 * step(0.3, v));", Color(0.36, 0.1, 0.4), Color(0.7, 0.2, 0.48))
			for i in 7:
				var h := s.hub(); var c: Color = [Color(1, 0.6, 0.35), Color(0.85, 0.4, 0.95), Color(1, 0.85, 0.4)][i % 3]; s.own(Fx.limb([[0, 0, 0, 0.95, 0.95], [0, 0.55, 0, 0.6, 0.6], [0, 0.95, 0, 0.34, 0.3], [0, 1.3, 0, 0.44, 0.34], [0, 1.5, 0, 0.18, 0.18]], c, true), h); s.own(Fx.ball(Vector3(0.38, 0.42, 0.38), Color(0.98, 0.82, 0.68), Vector3(0, 1.75, 0)), h); s.own(Fx.hoop(0.21, 0.09, VINE, Vector3(0, 1.88, 0)), h)
				for z in [-1, 1]: s.own(Fx.limb([[0.2 * z, 1.4, 0, 0.13, 0.13], [0.48 * z, 1.75, 0, 0.11, 0.11], [0.42 * z, 2.2, 0, 0.09, 0.09]], Color(0.98, 0.82, 0.68), true), h)
				s.own(Fx.hoop(0.26, 0.09, GOLD, Vector3(0.42, 2.4, 0)), h).rotation.x = PI / 2; s.own(Fx.limb([[0, 1.95, 0.1, 0.24, 0.2], [0, 1.6, 0.35, 0.24, 0.16], [0, 1.2, 0.5, 0.05, 0.05]], Color(0.4, 0.2, 0.16), true), h); s.put(h, i)
			for i in 14: s.put(s.own(Fx.ball(Vector3.ONE * 0.2, GRAPE.lightened(0.2)) if i % 2 else Fx.cut("leaf", Vector3(0.24, 0.08, 0.4), Color(0.55, 0.85, 0.35))), 20 + i)
			var j := jar(Color(0.85, 0.48, 0.3), Color(0.2, 0.12, 0.14), 1.7); s.add_child(j)
		"uruk":   # burnt brick in steps, blue tiles along the top, a gate
			s.paint(rad, "vec2 u = vec2(w * 7.0, d * 11.0); float row = floor(u.y); vec2 f = fract(vec2(u.x + 0.5 * mod(row, 2.0), u.y)); float gap = max(step(f.x, 0.06), step(f.y, 0.1)); c = mix(mix(a.rgb, b.rgb, fract(sin(row * 12.9 + floor(u.x + 0.5 * mod(row, 2.0)) * 78.2) * 43758.5)), a.rgb * 0.5, gap); float star = step(d, 0.24 + 0.1 * cos(w * 8.0)); c = mix(c, vec3(1.0, 0.82, 0.38), star); k = step(d, 0.96) * 0.78;", Color(0.62, 0.42, 0.26), Color(0.86, 0.64, 0.42))
			for i in 12:
				var h := s.hub(s.about(i, 12, rad * 0.98)); h.rotation.y = -TAU * i / 12.0 - PI / 2; var wide := rad * 0.44; s.own(Fx.made(Vector3(wide, 1.5, 0.6), BRICK.darkened(0.06 * (i % 2)), Vector3(0, 0.65, 0)), h); s.own(Fx.block(Vector3(wide, 0.24, 0.66), LAPIS, Vector3(0, 1.2, 0), true), h)
				for z in 3: s.own(Fx.made(Vector3(wide * 0.24, 0.42, 0.6), BRICK.lightened(0.08), Vector3((z - 1) * wide * 0.34, 1.6, 0)), h)
				if i % 3 == 0: s.own(Fx.made(Vector3(0.95, 2.5, 0.95), BRICK, Vector3(wide * 0.5, 1.1, 0)), h); s.own(Fx.block(Vector3(1.0, 0.26, 1.0), LAPIS, Vector3(wide * 0.5, 2.0, 0), true), h); s.own(Fx.made(Vector3(0.5, 0.4, 0.5), BRICK.lightened(0.1), Vector3(wide * 0.5, 2.5, 0)), h)
				s.put(h, i)
			for i in 10: s.put(s.own(Fx.drip(Vector3(0.16, 0.16, 0.55), GOLD)), 20 + i)
		"springdraft":
			s.paint(rad, "float sp = sin(w * 2.0 + d * 9.0 - t * 5.0); float ln = smoothstep(0.75, 0.95, sp); c = mix(a.rgb, vec3(1.0), ln); k = step(d, 0.97) * (0.22 + 0.55 * ln);", Color(0.45, 0.88, 0.62), Color(0.95, 1, 0.9))
			for i in 9:
				var h := s.hub(s.about(i * 4, 9, rad * (0.35 + 0.5 * fmod(i * 0.618, 1.0)))); s.own(Fx.rod(Vector3(0.06, 0.6, 0.06), VINE, Vector3(0, 0.25, 0)), h); for q in 5: var p := Fx.cut("petal", Vector3(0.22, 0.09, 0.32), [Color(1, 0.7, 0.86), Color(1, 0.96, 0.7), Color(0.8, 0.75, 1)][i % 3], Vector3(cos(TAU * q / 5.0) * 0.17, 0.6, sin(TAU * q / 5.0) * 0.17)); p.rotation.y = -TAU * q / 5.0 - PI / 2; s.own(p, h)
				s.own(Fx.ball(Vector3.ONE * 0.16, GOLD, Vector3(0, 0.63, 0)), h); s.put(h, i)
			for i in 10: s.put(s.own(Fx.cut("petal", Vector3(0.2, 0.07, 0.28), Color(1, 0.75, 0.88) if i % 2 else FOAM)), 20 + i)
		"flowerstorm":   # a funnel, whole trees' worth of blossom going round in it
			s.paint(rad, "float sp = sin(w * 3.0 + log(d + 0.06) * 8.0 + t * 5.5); c = mix(a.rgb, b.rgb, smoothstep(0.0, 0.8, sp)); k = step(d, 0.97) * (0.42 + 0.35 * smoothstep(0.4, 1.0, sp));", Color(0.3, 0.7, 0.55), Color(1, 0.8, 0.9))
			for i in 4:
				var l := []; var r0 := 0.5 + 0.75 * i; for j in 15: var a := j * 0.36; l.append([cos(a) * r0, 0.12 * j / 14.0, sin(a) * r0, 0.05 + 0.34 * sin(PI * j / 14.0), 0.14])
				var h := s.hub(Vector3(0, 0.4 + 1.15 * i, 0)); s.own(Fx.limb(l, [FOAM, Color(0.6, 0.95, 0.78), FOAM, Color(1, 0.78, 0.9)][i], true, true), h); s.put(h, i)
			for i in 34: s.put(s.own(Fx.cut("petal" if i % 4 else "leaf", Vector3(0.3, 0.1, 0.42), [Color(1, 0.55, 0.75), Color(1, 0.95, 0.6), Color(0.75, 0.65, 1), Color(0.5, 0.85, 0.45), Color.WHITE][i % 5])), 20 + i)
		"antinoopolis":   # colonnades along two crossing streets, an obelisk, his star over it
			s.paint(rad, "float x = min(abs(q.x), abs(q.y)); float road = step(x, 0.17); vec2 f = abs(fract(q * 6.0) - 0.5); c = mix(a.rgb, b.rgb, road) * (1.0 - 0.14 * step(0.44, max(f.x, f.y))); float rim = step(0.9, d); c = mix(c, vec3(1.0, 0.45, 0.55), rim); k = step(d, 0.97) * 0.72;", Color(0.86, 0.62, 0.52), Color(1, 0.93, 0.84))
			for i in 16:
				var arm := i / 4; var side := 1 if i % 2 else -1; var far := rad * (0.45 if i % 4 < 2 else 0.84); var a := PI / 2 * arm; var at := Vector3(cos(a), 0, sin(a)) * far + Vector3(-sin(a), 0, cos(a)) * rad * 0.24 * side; var h := s.hub(at)
				s.own(Fx.rod(Vector3(0.4, 2.0, 0.4), MARBLE, Vector3(0, 0.95, 0)), h); s.own(Fx.made(Vector3(0.62, 0.22, 0.62), MARBLE.darkened(0.06), Vector3(0, 0.08, 0)), h); s.own(Fx.made(Vector3(0.66, 0.26, 0.66), Color(1, 0.62, 0.62), Vector3(0, 2.02, 0)), h); s.put(h, i)
			var ob := s.hub(); s.own(Fx.made(Vector3(1.1, 0.5, 1.1), MARBLE, Vector3(0, 0.22, 0)), ob); s.own(Fx.limb([[0, 0.4, 0, 0.72, 0.72], [0, 3.6, 0, 0.46, 0.46]], Color(0.95, 0.58, 0.5)), ob); s.own(Fx.cone(Vector3(0.5, 0.55, 0.5), GOLD, Vector3(0, 3.85, 0), true), ob); s.put(ob, 17)
			var st := Gifts.piece("star", Color(1, 0.88, 0.5), Color.WHITE); st.scale = Vector3.ONE * 2.6; s.put(st, 18)
			for i in 9: var l := lotus(Color(1, 0.42, 0.52), 0.6); s.put(l, 20 + i)
		"salmacis":
			s.paint(rad, "float r1 = fract(d * 2.6 - t * 0.35 + 0.05 * sin(w * 5.0)); float wv = step(0.86, r1); float g = step(0.72, sin(q.x * 14.0 + t) * sin(q.y * 11.0 - t * 0.8)); c = mix(mix(b.rgb, a.rgb, d), vec3(0.92, 0.99, 1.0), max(wv * 0.7, g * 0.5)); k = step(d, 0.97 + 0.02 * sin(w * 6.0 + t)) * 0.8;", Color(0.45, 0.86, 0.95), Color(0.12, 0.42, 0.78))
			for i in 7:
				var h := s.hub(s.about(i * 3, 7, rad * (0.45 + 0.4 * (i % 2)))); s.own(Fx.disc_of(0.38, 0.05, VINE.lightened(0.05 * i), Vector3(0, 0.05, 0), false), h); if i % 2: var l := lotus(Color(1, 0.94, 1), 0.5); h.add_child(l); l.position.y = 0.08
				s.put(h, i)
			for i in 10: var h := s.hub(s.about(i, 10, rad * 0.97)); for q in 3: s.own(Fx.cut("leaf", Vector3(0.1, 0.05, 0.9 + 0.15 * q), VINE.lightened(0.1 * q), Vector3(0.12 * (q - 1), 0.42, 0)), h).rotation = Vector3(PI / 2, 0, 0.25 * (q - 1)); s.put(h, 10 + i)
		"onebody":   # two of water turning round one another, closer and closer
			s.paint(rad, "float two = step(0.0, sin(w + log(d + 0.05) * 3.2 + t * 3.0)); float ln = step(0.9, sin(w * 6.0 + log(d + 0.05) * 12.0 + t * 5.0)); c = mix(mix(a.rgb, b.rgb, two), vec3(0.95, 1.0, 1.0), ln * 0.6); k = step(d, 0.97) * 0.72;", Color(0.2, 0.5, 0.95), Color(0.95, 0.55, 0.85))
			s.put(s.own(nymph(Color(0.4, 0.72, 1), 3.2, 1)), 0); s.put(s.own(nymph(Color(1, 0.62, 0.9), 3.2, -1)), 1)
			for i in 12: var a := TAU * i / 12.0; var h := s.hub(); s.own(Fx.limb([[0, -0.1, 0, 0.5, 0.4], [0.1, 0.5, 0, 0.36, 0.3], [0.45, 0.85, 0, 0.2, 0.2], [0.85, 0.7, 0, 0.05, 0.05]], WATER if i % 2 else Color(1, 0.72, 0.92), true), h); s.put(h, 10 + i)
			for i in 14: s.put(s.own(Fx.drip(Vector3(0.18, 0.18, 0.5), FOAM)), 30 + i)
		"nectarpool":
			s.paint(rad, "float edge = 0.88 + 0.07 * sin(w * 5.0 + 1.0) + 0.04 * sin(w * 9.0); float g = step(0.6, sin(q.x * 8.0 + t * 0.8 + sin(q.y * 5.0)) * sin(q.y * 7.0 - t * 0.6)); c = mix(mix(b.rgb, a.rgb, d), vec3(1.0, 1.0, 0.85), g * 0.7); c = mix(c, vec3(0.95, 0.5, 0.12), step(edge - 0.07, d)); k = step(d, edge) * 0.82;", Color(1, 0.72, 0.25), Color(1, 0.88, 0.45))
			var h := s.hub(Vector3(-rad * 0.3, 0.3, -rad * 0.2)); var g := jar(GOLD, Color(0.95, 0.4, 0.3), 1.3); g.rotation = Vector3(0, 0.5, -1.45); h.add_child(g); s.put(h, -1); for i in 9: s.put(s.own(Fx.ball(Vector3.ONE * 0.2, Color(1, 0.92, 0.6))), i)
		"aquarius":   # a jar of stars overhead, and what it pours
			s.paint(rad, "vec2 u = q * 6.0; vec2 iu = floor(u); vec2 o = fract(sin(vec2(dot(iu, vec2(127.1, 311.7)), dot(iu, vec2(269.5, 183.3)))) * 43758.5); float l = length(fract(u) - 0.2 - 0.6 * o); float st = smoothstep(0.13, 0.05, l) * (0.6 + 0.4 * sin(t * 4.0 + o.x * 30.0)); float r1 = fract(d * 1.8 - t * 0.5); c = mix(mix(a.rgb, b.rgb, d), vec3(1.0, 0.95, 0.7), max(st, step(0.92, r1) * 0.8)); k = step(d, 0.97) * 0.72;", Color(0.36, 0.5, 0.95), Color(0.14, 0.16, 0.5))
			var h := s.hub(Vector3(0, 4.6, 0)); var g := jar(GOLD, LAPIS, 2.1); g.rotation.z = 2.0; g.position = Vector3(-0.8, 0.9, 0); h.add_child(g); s.put(h, -1)
			for i in 22: s.put(s.own(Fx.drip(Vector3(0.2, 0.2, 0.7), Color(1, 0.9, 0.55) if i % 2 else Color(0.7, 0.88, 1))), i)
			var pts := []; for i in 10: pts.append(s.about(i, 10, rad * (0.92 if i % 2 else 0.7), 2.6 + 0.5 * sin(i * 2.0)))
			for i in 10: var z := s.hub(pts[i]); var y := Gifts.piece("star", Color(1, 0.95, 0.7), Color.WHITE); y.scale = Vector3.ONE * 1.1; y.rotation.x = -0.9; z.add_child(y); s.put(z, 30 + i); var b: Vector3 = pts[(i + 1) % 10]; s.own(Fx.limb([[pts[i].x, pts[i].y, pts[i].z, 0.05, 0.05], [b.x, b.y, b.z, 0.05, 0.05]], Color(0.65, 0.8, 1), true))
		"seerstaff":   # the staff, the two snakes, birds going round, an open eye on the floor
			s.paint(rad, "float e = length(q * vec2(1.0, 1.75)); float iris = length(q); float lash = step(0.7, sin(w * 16.0)) * step(0.8, e) * step(e, 0.98); c = mix(a.rgb, b.rgb, step(0.34, iris)); c = mix(c, vec3(0.06, 0.12, 0.12), step(iris, 0.14)); c = mix(c, vec3(1.0, 0.9, 0.55), max(lash, step(abs(e - 0.78), 0.03))); k = step(d, 0.97) * (0.25 + 0.5 * step(e, 0.8) + 0.3 * lash);", Color(0.35, 0.85, 0.6), Color(0.92, 1, 0.92))
			s.own(Fx.rod(Vector3(0.24, 5.0, 0.24), BARK.lightened(0.1), Vector3(0, 2.4, 0))); s.own(Fx.ball(Vector3.ONE * 0.5, GOLD, Vector3(0, 5.0, 0))); var tw := s.hub()
			for z in 2:
				var l := []; for i in 26: var a := i * 0.55 + z * PI; var wd := 0.62 - 0.012 * i; l.append([cos(a) * wd, 0.15 + i * 0.165, sin(a) * wd, 0.32 if i > 2 else 0.12 * i + 0.05, 0.3])
				var end: Array = l[-1]; var c: Color = [Color(0.3, 0.8, 0.5), Color(0.72, 0.5, 0.95)][z]; s.own(Fx.limb(l, c, true, true), tw); s.own(Fx.ball(Vector3(0.5, 0.36, 0.6), c.lightened(0.12), Vector3(end[0] * 1.25, end[1] + 0.2, end[2] * 1.25)), tw)
				for y in [-1, 1]: s.own(Fx.ball(Vector3.ONE * 0.12, Color(1, 0.9, 0.3), Vector3(end[0] * 1.6, end[1] + 0.3, end[2] * 1.6 + 0.15 * y)), tw)
			s.put(tw, -1); for i in 6: var b := bird(Color(0.36, 0.62, 0.56), Color(0.9, 1, 0.75), 1.0, GOLD); s.put(b, i)
		"sevengates":   # seven doorways of blue brick, the light of the living in each
			s.paint(rad, "float seg = 0.8976; float a1 = mod(w + seg * 0.5, seg) - seg * 0.5; float beam = step(abs(a1) * d, 0.12) * step(0.12, d); float r1 = fract(d * 2.4 + t * 0.4); c = mix(a.rgb, b.rgb, beam); c = mix(c, vec3(1.0, 0.85, 0.5), 0.6 * step(0.93, r1)); k = step(d, 0.97) * (0.5 + 0.3 * beam);", Color(0.2, 0.12, 0.42), Color(1, 0.6, 0.88))
			for i in 7:
				var h := s.hub(s.about(i, 7, rad * 0.95)); h.rotation.y = -TAU * i / 7.0 - PI / 2; for z in [-1, 1]: s.own(Fx.made(Vector3(0.6, 2.8, 0.7), LAPIS.darkened(0.1), Vector3(0.95 * z, 1.3, 0)), h); s.own(Fx.block(Vector3(0.64, 0.2, 0.74), GOLD, Vector3(0.95 * z, 2.0, 0), true), h); s.own(Fx.block(Vector3(0.64, 0.2, 0.74), GOLD, Vector3(0.95 * z, 0.7, 0), true), h)
				s.own(Fx.made(Vector3(2.7, 0.6, 0.76), LAPIS, Vector3(0, 2.95, 0)), h); for q in 4: s.own(Fx.made(Vector3(0.42, 0.34, 0.6), LAPIS.lightened(0.1), Vector3(-0.95 + 0.63 * q, 3.4, 0)), h); var y := Gifts.piece("star", GOLD, Color.WHITE); y.position = Vector3(0, 2.95, 0.45); y.rotation.x = -PI / 2; h.add_child(y)
				var glow := s.own(Fx.block(Vector3(1.3, 2.5, 0.08), Color(1, 0.72, 0.92), Vector3(0, 1.25, 0), true), h); glow.name = "Light"; s.put(h, i)
			for i in 14: s.put(s.own(Fx.drip(Vector3(0.17, 0.17, 0.55), Color(0.6, 0.95, 1) if i % 2 else Color(1, 0.9, 0.6))), 20 + i)
		"caeneus":   # he stands: blows of light glance off him, needles rain
			for i in 12: s.put(s.own(Fx.cut("blade", Vector3(0.2, 0.1, 1.1), Color(0.8, 0.95, 1) if i % 2 else BRONZE.lightened(0.2))), i)
			for i in 12: s.put(s.own(Fx.cut("leaf", Vector3(0.16, 0.07, 0.6), PINE.lightened(0.15 * (i % 3)))), 20 + i)
			s.paint(2.4, "vec2 u = q * 5.0; u.x += 0.5 * mod(floor(u.y), 2.0); vec2 f = fract(u) - 0.5; float sc = step(length(f + vec2(0.0, 0.2)), 0.6); c = mix(b.rgb, a.rgb, sc); k = step(d, min(0.97, t * 4.0)) * 0.6;", Color(0.25, 0.75, 0.8), Color(0.8, 1, 1))
		"enkidu":   # the sky opens over him where the bull comes from
			for i in 16: s.put(Gifts.piece("star", Color(1, 0.93, 0.6), Color.WHITE), i)
			s.paint(3.4, "vec2 u = q * 7.0; vec2 iu = floor(u); float o = fract(sin(dot(iu, vec2(127.1, 311.7))) * 43758.5); float st = step(0.8, o) * smoothstep(0.3, 0.1, length(fract(u) - 0.5)); c = mix(a.rgb, vec3(1.0, 0.95, 0.7), st); float r1 = min(1.0, t * 3.0); c = mix(c, b.rgb, step(0.9, d / r1)); k = step(d, r1 * 0.97) * 0.72;", Color(0.12, 0.16, 0.48), Color(0.5, 0.65, 1))
		_: return false
	return true
static func step(s: Spectacle, n: Node3D, k: int, out: float, up: float) -> void:
	var t := s.t; var rad := s.rad
	match s.kind:
		"ivybed": n.scale = Vector3.ONE * clampf(t * 5.0 - k * 0.16, 0.01, 1.0); n.rotation.z = 0.1 * sin(t * 2.4 + k)
		"bacchanal":
			if k < 20: var a := TAU * k / 7.0 + t * 0.95; var hop := absf(sin(t * 5.5 + k)); n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.74 + Vector3.UP * 0.35 * hop; n.rotation = Vector3(0.14 * sin(t * 5.5 + k), -a + 0.6 * sin(t * 2.7 + k), 0.2 * sin(t * 2.75 + k)); n.scale = Vector3.ONE * maxf(0.01, up * 1.05)
			else: var q := fmod(k * 0.137 + t * 0.6, 1.0); var a := k * 2.4 + t; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.15 + 0.6 * q) + Vector3.UP * (1.7 + 2.2 * sin(q * PI) * 0.7 - 1.5 * q); n.rotation = Vector3(t * 4.0, k, t * 3.0); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * 1.3)
		"uruk":
			if k < 20: n.position.y = -2.9 * (1.0 - minf(1.0, maxf(0.0, t * 3.4 - k * 0.09)))
			else: var q := fmod(k * 0.137 + t * 0.5, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.7 * sqrt(fmod(k * 0.31, 1.0)) + Vector3.UP * (0.2 + 2.0 * q); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"springdraft":
			if k < 20: n.scale = Vector3.ONE * clampf(t * 5.0 - k * 0.2, 0.01, 1.0); n.rotation = Vector3(0.2 * sin(t * 4.0 + k), 0, 0.25 + 0.1 * sin(t * 5.0 + k))
			else: var a := TAU * k / 10.0 + t * 2.6; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.45 + 0.4 * fmod(k * 0.31, 1.0)) + Vector3.UP * (0.6 + 0.4 * sin(t * 2.0 + k)); n.rotation = Vector3(t * 3.0, -a, 0.4); n.scale = Vector3.ONE * up
		"flowerstorm":
			if k < 20: n.rotation.y = -t * (7.0 - 0.8 * k); n.position.x = 0.25 * sin(t * 2.0 + k * 0.8) * (0.3 + 0.3 * k); n.scale = Vector3.ONE * maxf(0.01, up * out)
			else: var q := fmod(k * 0.083 + t * 0.42, 1.0); var r := lerpf(0.5, 3.0, q) + (0.8 if k % 3 == 0 else 0.0); var a := k * 2.4 - t * (6.5 - 3.0 * q); n.position = Vector3(cos(a) * r, 0.3 + 4.6 * q, sin(a) * r); n.rotation = Vector3(t * 5.0 + k, -a, k); n.scale = Vector3.ONE * maxf(0.01, minf(1.0, sin(q * PI) * 2.2) * 1.15)
		"antinoopolis":
			if k < 17: n.position.y = -2.5 * (1.0 - minf(1.0, maxf(0.0, t * 3.6 - k * 0.09)))
			elif k == 17: n.position.y = -4.4 * (1.0 - minf(1.0, t * 1.9))
			elif k == 18: n.position = Vector3(0, 5.2 + 0.12 * sin(t * 2.5), 0); n.rotation = Vector3(-0.95, 0, t * 0.6); n.scale = Vector3.ONE * maxf(0.01, 2.6 * minf(1.0, maxf(0.0, t * 2.0 - 0.6)) * out)
			else: var a := TAU * k / 9.0 + t * 0.25; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.93 + Vector3.UP * 0.12; n.scale = Vector3.ONE * maxf(0.01, up)
		"salmacis":
			if k < 10: n.scale = Vector3.ONE * maxf(0.01, up); n.position.y = 0.03 * sin(t * 2.0 + k); n.rotation.y = 0.3 * sin(t * 0.7 + k)
			else: n.scale = Vector3.ONE * clampf(t * 5.0 - (k - 10) * 0.1, 0.01, 1.0); n.rotation.z = 0.12 * sin(t * 1.8 + k)
		"onebody":
			if k < 2: var q := clampf(t / 3.4, 0.0, 1.0); var a := k * PI + t * (2.2 + 2.0 * q); var r := lerpf(rad * 0.62, 0.16, q * q * (3.0 - 2.0 * q)); n.position = Vector3(cos(a) * r, 0, sin(a) * r); n.rotation.y = -a + PI / 2; n.scale = Vector3.ONE * maxf(0.01, up * out * (1.0 + 0.3 * q))
			elif k < 30: var a := TAU * k / 12.0 - t * 1.3; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.92; n.rotation.y = -a - PI / 2; n.scale = Vector3(1, 1, 1) * maxf(0.01, up * (0.85 + 0.2 * sin(t * 5.0 + k)))
			else: var q := fmod(k * 0.137 + t * 0.7, 1.0); var a := k * 2.4 + t * 3.0; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.85 * (1.0 - q) + Vector3.UP * (0.3 + 2.8 * q * q); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"nectarpool":
			if k < 0: n.scale = Vector3.ONE * maxf(0.01, up)
			else: var q := fmod(k * 0.137 + t * 0.8, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.7 * sqrt(fmod(k * 0.31, 1.0)) + Vector3.UP * (0.05 + 0.5 * q); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * 1.2)
		"aquarius":
			if k < 0: n.scale = Vector3.ONE * maxf(0.01, up * out); n.rotation.z = 0.08 * sin(t * 2.0); n.rotation.y = 0.3 * sin(t * 0.8)
			elif k < 30: var q := fmod(k * 0.0455 + t * 0.9, 1.0); var a := k * 2.4; var r := rad * 0.85 * sqrt(fmod(k * 0.31, 1.0)) * minf(1.0, q * 2.0); n.position = Vector3(cos(a) * r + 0.5 * (1.0 - q), 4.8 * (1.0 - q * q), sin(a) * r); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, minf(1.0, sin(q * PI) * 2.0))
			else: n.scale = Vector3.ONE * maxf(0.01, up * out * (0.85 + 0.25 * sin(t * 4.0 + k * 2)))
		"seerstaff":
			if k < 0: n.rotation.y = t * 0.8; n.scale = Vector3(maxf(0.01, out), minf(1.0, maxf(0.01, t * 1.7)), maxf(0.01, out))
			else: var a := TAU * k / 6.0 - t * 1.3; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.66 + Vector3.UP * (2.2 + 0.5 * (k % 2) + 0.2 * sin(t * 3.0 + k)); n.rotation = Vector3(0, -a, 0.3); n.scale = Vector3.ONE * maxf(0.01, up * out); Court.flap(n, t * 10.0 + k)
		"sevengates":
			if k < 20: var q := clampf(t * 4.0 - k * 0.55, 0.0, 1.0); n.position.y = -3.8 * (1.0 - q); (n.get_node("Light") as Node3D).scale = Vector3(clampf(t * 4.0 - k * 0.55 - 1.0, 0.01, 1.0), 1, 1)
			else: var q := fmod(k * 0.137 + t * 0.55, 1.0); var a := TAU * (k % 7) / 7.0; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.9 * (1.0 - q) + Vector3.UP * (0.9 + 0.5 * sin(q * PI)); n.rotation.y = -a + PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * 1.2)
		"caeneus":
			if k < 20: var a := TAU * k / 12.0; var q := fmod(t * 1.6 + k * 0.37, 1.0); var far := 0.9 + 1.7 * q; n.position = Vector3(cos(a), 0, sin(a)) * far + Vector3.UP * (1.3 + 0.7 * sin(k * 2.0) + 0.5 * q); n.rotation = Vector3(0.4, -a - PI / 2, t * 9.0); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * out)
			else: var q := fmod(k * 0.137 + t * 0.7, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * 1.9 + Vector3.UP * (4.0 * (1.0 - q)); n.rotation = Vector3(1.2, a, t * 2.0); n.scale = Vector3.ONE * maxf(0.01, out)
		"enkidu": var a := TAU * k / 16.0 + t * 0.6; var g := minf(1.0, t * 2.5); n.position = Vector3(cos(a), 0, sin(a)) * (0.8 + 2.0 * g) + Vector3.UP * (1.0 + 1.8 * g + 0.3 * sin(t * 3.0 + k)); n.rotation.x = -0.9; n.scale = Vector3.ONE * maxf(0.01, out * 1.1)
