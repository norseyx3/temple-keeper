class_name Court
## What Arthur's court, Bastet, Lakapati and Cú Chulainn throw, raise and leave on the ground. Fx, Holds and Spectacle ask here for any name they do not know.
const SHOTS := ["swordlight", "graillight", "lance", "oath", "greenaxe", "mau", "wisp", "redwyrm", "whitewyrm", "raven", "mantle", "courtrose", "ricegrain", "fishnet", "sliotar", "scythes", "gaebolg", "dolphin", "brokenspear", "pinetrunk", "bulltail", "bullleg", "heavenbull", "breeze", "windcoil", "windhorse", "turneddisc", "redlotus", "huntspear", "waterlamp", "huntlion", "twindrop", "lilyarm", "dovepair", "nectar", "zeuseagle", "omenbird", "twinsnake", "brightdisc", "cursebowl"]
const GROUND := ["swordstone", "roundtable", "grail", "camlann", "avalonmist", "valley", "courtbanner", "camelot", "paddy", "fieldrain", "terraces", "ford", "vats", "ivybed", "bacchanal", "uruk", "springdraft", "flowerstorm", "antinoopolis", "salmacis", "onebody", "nectarpool", "aquarius", "seerstaff", "sevengates"]
const LANDS := {"winejar": 0.8, "pinefall": 0.7, "cedarfall": 1.0, "newstar": 0.9, "embrace": 1.3, "fountain": 0.8, "sevenyears": 1.1, "dazzle": 0.8, "stonefall": 0.9, "siege": 0.8, "greenchapel": 1.0, "starfallen": 0.45, "hawthorn": 1.2, "glamour": 0.7, "mantlefire": 0.7, "gauntlet": 1.0}   # seconds each one stays
const FALLS := ["stonefall", "siege", "starfallen", "gauntlet", "winejar", "pinefall", "cedarfall", "newstar"]
const TINT := {"winejar": Color(0.85, 0.2, 0.5), "pinefall": Color(0.45, 0.85, 0.55), "cedarfall": Color(1, 0.75, 0.35), "newstar": Color(1, 0.6, 0.65), "embrace": Color(0.4, 0.75, 1), "fountain": Color(0.6, 0.88, 1), "sevenyears": Color(0.6, 0.9, 0.75), "dazzle": Color(1, 0.6, 0.88), "stonefall": Color(1, 0.86, 0.45), "siege": Color(1, 0.96, 0.85), "greenchapel": Color(0.45, 0.85, 0.35), "starfallen": Color(0.6, 0.75, 1), "hawthorn": Color(0.95, 0.95, 0.9), "glamour": Color(1, 0.55, 0.8), "mantlefire": Color(1, 0.5, 0.2), "gauntlet": Color(1, 0.4, 0.4)}
const STEEL := Color(0.78, 0.84, 0.94)
const GOLD := Color(1, 0.8, 0.34)
const STONE := Color(0.62, 0.64, 0.66)
const WOOD := Color(0.5, 0.34, 0.22)

static func sword(long: float, blade: Color, grip: Color, lit := true) -> Node3D:   # point down, its middle at the guard
	var o := Node3D.new(); var b := Fx.cut("blade", Vector3(long * 0.13, long * 0.045, long), blade, Vector3(0, -long * 0.5, 0), lit); b.rotation.x = -PI / 2; o.add_child(b)
	var f := Fx.cut("blade", Vector3(long * 0.045, long * 0.06, long * 0.82), blade.lightened(0.5), Vector3(0, -long * 0.45, 0), true); f.rotation.x = -PI / 2; o.add_child(f)
	o.add_child(Fx.limb([[-long * 0.17, long * 0.02, 0, long * 0.04, long * 0.05], [0, 0, 0, long * 0.07, long * 0.07], [long * 0.17, long * 0.02, 0, long * 0.04, long * 0.05]], GOLD, lit))
	o.add_child(Fx.rod(Vector3(long * 0.05, long * 0.2, long * 0.05), grip, Vector3(0, long * 0.11, 0))); o.add_child(Fx.ball(Vector3.ONE * long * 0.09, GOLD, Vector3(0, long * 0.23, 0), lit)); return o

static func crown() -> Node3D:
	var h := Node3D.new(); h.add_child(Fx.hoop(0.24, 0.1, GOLD))
	for i in 5: var a := TAU * i / 5.0; h.add_child(Fx.cone(Vector3(0.12, 0.26, 0.12), GOLD, Vector3(cos(a) * 0.24, 0.15, sin(a) * 0.24), true))
	return h
static func shoot(s: Spectacle, at: Vector3, c: Color, tall: float, ear := false) -> Node3D:   # rice, three blades of it
	var h := s.hub(at)
	for q in 3: s.own(Fx.cut("leaf", Vector3(0.12, 0.05, tall), c.lightened(0.1 * q), Vector3(0.1 * (q - 1), tall * 0.46, 0)), h).rotation = Vector3(PI / 2 - 0.17, 0, 0.38 * (q - 1))
	if ear: s.own(Fx.ball(Vector3(0.13, 0.2, 0.13), Color(1, 0.84, 0.35), Vector3(0.12, tall * 0.95, 0.05)), h)
	return h

static func wyrm(c: Color, belly: Color) -> Node3D:   # in flight: long neck, two wings, a tail that winds
	var n := Node3D.new(); n.add_child(Fx.limb([[0, 0.1, -1.5, 0.3, 0.3], [0, 0.3, -1.1, 0.34, 0.34], [0, 0.1, -0.6, 0.46, 0.46], [0, 0, 0, 0.78, 0.7], [0, 0, 0.6, 0.6, 0.52], [0.18, 0, 1.2, 0.36, 0.32], [-0.16, 0, 1.8, 0.24, 0.22], [0.12, 0, 2.4, 0.13, 0.13], [0, 0, 2.8, 0.03, 0.03]], c, true))
	n.add_child(Fx.limb([[0, 0.12, -1.55, 0.48, 0.38], [0, 0.08, -1.85, 0.38, 0.26], [0, 0.02, -2.2, 0.24, 0.16]], c.lightened(0.12), true)); n.add_child(Fx.limb([[0, -0.1, -1.6, 0.3, 0.12], [0, -0.16, -2.05, 0.2, 0.09]], belly, true))
	for i in 6: var p := Fx.cone(Vector3(0.1, 0.3, 0.2), belly, Vector3(0, 0.44 - 0.03 * i, -0.8 + 0.42 * i), true); p.rotation.x = 0.4; n.add_child(p)
	for s in [-1, 1]:
		var w := Node3D.new(); w.name = "wing_right" if s > 0 else "wing_left"; w.set_meta("side", s); w.position = Vector3(0.3 * s, 0.25, -0.25); n.add_child(w)
		w.add_child(Fx.limb([[0, 0, 0, 0.16, 0.16], [0.75 * s, 0.3, -0.35, 0.13, 0.13], [1.7 * s, 0.25, 0.05, 0.06, 0.06]], c.darkened(0.15), true))
		for k in 3: var f := Fx.cut("petal", Vector3(0.62, 0.07, 1.25 - 0.18 * k), belly if k == 1 else belly.darkened(0.12), Vector3((0.4 + 0.44 * k) * s, 0.14, 0.42 - 0.04 * k)); f.rotation = Vector3(0, PI + 0.32 * s * k, 0.12 * s); w.add_child(f)
		var h := Fx.cone(Vector3(0.1, 0.5, 0.1), belly, Vector3(0.17 * s, 0.36, -1.35), true); h.rotation = Vector3(0.9, 0, -0.2 * s); n.add_child(h); n.add_child(Fx.ball(Vector3.ONE * 0.13, Color(1, 0.95, 0.5), Vector3(0.2 * s, 0.24, -1.68)))
	return n

static func shot(look: String, c: Color) -> Node3D:
	var n := Node3D.new()
	match look:
		"sliotar":   # a hurling ball: leather, two seams, and how fast it goes
			var o := Node3D.new(); n.add_child(o); o.add_child(Fx.ball(Vector3.ONE * 0.52, Color(1, 0.95, 0.86), Vector3.ZERO, true)); for i in 2: var h := Fx.hoop(0.25, 0.045, Color(0.62, 0.2, 0.16), Vector3((i - 0.5) * 0.16, 0, 0)); h.rotation = Vector3(0, 0, PI / 2 + (i - 0.5) * 0.7); o.add_child(h)
			n.add_child(Fx.drip(Vector3(0.44, 0.34, 1.3), c, Vector3(0, -0.02, 0.5))); for i in 2: n.add_child(Fx.drip(Vector3(0.12, 0.12, 0.9), Color.WHITE, Vector3(0.24 * (i * 2 - 1), 0.05, 0.62)))
		"scythes":   # the war chariot: a horse's rush in front, wheels with blades on the hubs
			n.add_child(Fx.limb([[0, 0.35, -1.5, 0.2, 0.26], [0, 0.55, -1.2, 0.26, 0.3], [0, 0.3, -0.8, 0.5, 0.52], [0, 0.26, -0.1, 0.46, 0.46], [0, 0.2, 0.3, 0.3, 0.3]], Color(0.42, 0.36, 0.42), true)); for i in 5: n.add_child(Fx.cone(Vector3(0.12, 0.34, 0.14), c, Vector3(0, 0.76 - 0.09 * i, -1.2 + 0.18 * i), true))
			n.add_child(Fx.made(Vector3(0.9, 0.5, 0.7), Color(0.55, 0.2, 0.18), Vector3(0, 0.3, 0.75), true)); n.add_child(Fx.limb([[0, 0.1, -0.1, 0.08, 0.08], [0, 0.12, 0.6, 0.08, 0.08]], WOOD, true))
			for s in [-1, 1]:
				var w := Fx.hoop(0.42, 0.1, GOLD, Vector3(0.62 * s, 0.05, 0.75)); w.rotation.z = PI / 2; n.add_child(w); for k in 2: var p := Fx.made(Vector3(0.07, 0.78, 0.07), WOOD, Vector3(0.62 * s, 0.05, 0.75), true); p.rotation.x = k * PI / 2; n.add_child(p)
				var b := Fx.cut("feather", Vector3(0.3, 0.07, 1.05), STEEL, Vector3(1.12 * s, 0.05, 0.75)); b.rotation.y = -s * (PI / 2 - 0.35); n.add_child(b); n.add_child(Fx.limb([[0.28 * s, 0.1, -1.0, 0.1, 0.12], [0.3 * s, -0.25, -1.35, 0.07, 0.07]], Color(0.36, 0.3, 0.36), true))
			n.add_child(Fx.drip(Vector3(0.9, 0.3, 1.4), c, Vector3(0, -0.15, 1.5)))
		"gaebolg":   # one point, and thirty barbs folding out of it
			n.add_child(Fx.limb([[0, 0, -1.6, 0.02, 0.02], [0, 0, -1.2, 0.2, 0.14], [0, 0, -0.7, 0.14, 0.12], [0, 0, 1.5, 0.08, 0.08]], Color(1, 0.93, 0.82), true)); n.add_child(Fx.drip(Vector3(0.7, 0.5, 2.0), c, Vector3(0, -0.05, 0.6)))
			for i in 12: var s := 1 if i % 2 else -1; var z := -1.05 + 0.18 * (i / 2); var b := Fx.cut("blade", Vector3(0.13, 0.08, 0.62 - 0.03 * (i / 2)), c if i % 4 < 2 else Color(1, 0.62, 0.3), Vector3(0.24 * s, 0.03, z)); b.rotation.y = -s * 2.45; n.add_child(b)
			for i in 3: var h := Fx.hoop(0.09, 0.05, GOLD, Vector3(0, 0, 0.3 + 0.35 * i)); h.rotation.x = PI / 2; n.add_child(h)
		"swordlight":   # a sword's edge without the sword
			var arc := []; for i in 11: var a := (i - 5) * 0.27; arc.append([sin(a) * 0.95, 0, 0.75 - cos(a) * 0.95, 0.06 + 0.36 * cos(a * 1.15), 0.12 + 0.1 * cos(a)])
			n.add_child(Fx.limb(arc, c, true, true)); var in_ := []; for i in 9: var a := (i - 4) * 0.26; in_.append([sin(a) * 0.95, 0.06, 0.72 - cos(a) * 0.95, 0.03 + 0.16 * cos(a * 1.3), 0.12]); 
			n.add_child(Fx.limb(in_, Color(1, 1, 0.9), true, true)); for i in 3: n.add_child(Fx.drip(Vector3(0.14, 0.14, 0.8 - 0.2 * absf(i - 1)), c, Vector3(0.4 * (i - 1), 0, 0.45)))
		"graillight":   # a small gold cup, shining forward
			n.add_child(Fx.drip(Vector3(0.6, 0.4, 1.3), c, Vector3(0, 0, 0.1))); n.add_child(Fx.drip(Vector3(0.3, 0.42, 0.8), Color.WHITE, Vector3(0, 0.03, -0.05))); for i in 4: var a := TAU * i / 4.0 + 0.4; var y := Fx.cut("leaf", Vector3(0.12, 0.08, 0.7), GOLD, Vector3(cos(a) * 0.36, sin(a) * 0.2, 0.05)); y.rotation.y = PI; n.add_child(y)
		"lance":
			n.add_child(Fx.limb([[0, 0, -1.25, 0.03, 0.03], [0, 0, -0.9, 0.11, 0.11], [0, 0, 0.5, 0.19, 0.19], [0, 0, 0.62, 0.1, 0.1], [0, 0, 1.0, 0.13, 0.13]], Color(0.94, 0.95, 1), true)); n.add_child(Fx.cone(Vector3(0.46, 0.34, 0.46), GOLD, Vector3(0, 0, 0.42), true)); n.get_child(-1).rotation.x = -PI / 2
			for i in 5: var h := Fx.hoop(0.075 + 0.012 * i, 0.05, Color(0.3, 0.55, 1), Vector3(0, 0, -0.7 + 0.26 * i)); h.rotation = Vector3(PI / 2 - 0.5, 0, 0); n.add_child(h)
		"oath":   # a torn sheet, the seal split in two
			for s in [-1, 1]:
				var h := Node3D.new(); h.position = Vector3(0.24 * s, 0, 0.1 * s); h.rotation = Vector3(0, 0.22 * s, 0.3 * s); n.add_child(h); h.add_child(Fx.block(Vector3(0.38, 0.05, 0.92), Color(0.93, 0.86, 0.68), Vector3.ZERO, true))
				for i in 4: h.add_child(Fx.block(Vector3(0.24, 0.03, 0.05), Color(0.28, 0.12, 0.15), Vector3(0.02 * s, 0.035, -0.3 + 0.16 * i)))
				h.add_child(Fx.ball(Vector3(0.24, 0.12, 0.26), c, Vector3(-0.17 * s, 0.05, 0.26)))
			n.add_child(Fx.drip(Vector3(0.3, 0.2, 0.9), c, Vector3(0, -0.06, 0.5)))
		"greenaxe":
			var o := Node3D.new(); n.add_child(o); o.add_child(Fx.limb([[0, 0, -0.62, 0.11, 0.11], [0.03, 0, 0.1, 0.09, 0.09], [0, 0, 0.8, 0.1, 0.1]], WOOD)); o.add_child(Fx.cut("axe", Vector3(0.8, 0.09, 1.06), Color(0.93, 1, 0.84), Vector3(0.48, 0, -0.42))); o.add_child(Fx.cut("axe", Vector3(0.74, 0.15, 0.94), c, Vector3(0.4, 0, -0.42)))
			o.add_child(Fx.cut("axe", Vector3(0.42, 0.13, 0.5), c.darkened(0.15), Vector3(-0.24, 0, -0.42), true, -1)); o.add_child(Fx.ball(Vector3(0.24, 0.22, 0.3), GOLD, Vector3(0, 0, -0.42)))
			for z in [-0.2, 0.42]: o.add_child(Fx.hoop(0.07, 0.05, GOLD, Vector3(0, 0, z))); o.get_child(-1).rotation.x = PI / 2
		"mau":   # a cat made of light, at full stretch
			n.add_child(Fx.limb([[0, 0, -0.42, 0.24, 0.24], [0, 0.02, -0.1, 0.27, 0.27], [0, 0.03, 0.3, 0.22, 0.24], [0, 0.1, 0.55, 0.08, 0.08], [0, 0.3, 0.82, 0.07, 0.07], [0, 0.34, 1.05, 0.04, 0.04]], c, true)); n.add_child(Fx.ball(Vector3(0.3, 0.27, 0.3), c.lightened(0.2), Vector3(0, 0.1, -0.56)))
			for s in [-1, 1]:
				n.add_child(Fx.cone(Vector3(0.11, 0.2, 0.09), c.lightened(0.2), Vector3(0.09 * s, 0.28, -0.54), true)); n.add_child(Fx.ball(Vector3(0.07, 0.07, 0.05), GOLD, Vector3(0.07 * s, 0.13, -0.7)))
				n.add_child(Fx.limb([[0.09 * s, -0.05, -0.3, 0.09, 0.1], [0.1 * s, -0.16, -0.72, 0.07, 0.06]], c, true)); n.add_child(Fx.limb([[0.09 * s, -0.02, 0.3, 0.1, 0.12], [0.1 * s, -0.16, 0.7, 0.06, 0.06]], c, true))
			n.add_child(Fx.hoop(0.12, 0.05, GOLD, Vector3(0, 0.03, -0.38))); n.get_child(-1).rotation.x = PI / 2
		"wisp":
			n.add_child(Fx.drip(Vector3(0.42, 0.4, 0.9), c, Vector3(0, 0, 0.16))); n.add_child(Fx.ball(Vector3.ONE * 0.26, Color(0.95, 0.98, 1), Vector3(0, 0.05, -0.06))); for i in 3: var a := TAU * i / 3.0; var p := Gifts.piece("star", Color(1, 0.94, 0.6), Color.WHITE); p.scale = Vector3.ONE * (0.42 - 0.08 * i); p.position = Vector3(cos(a) * 0.3, 0.05, 0.25 + 0.28 * i); n.add_child(p)
		"redwyrm": n.add_child(wyrm(Color(0.9, 0.16, 0.14), Color(1, 0.62, 0.25)))
		"whitewyrm": n.add_child(wyrm(Color(0.92, 0.95, 1), Color(0.6, 0.78, 1)))
		"raven":
			var k := Color(0.16, 0.18, 0.24); n.add_child(Fx.limb([[0, 0, -0.42, 0.2, 0.2], [0, 0, -0.1, 0.28, 0.24], [0, 0, 0.22, 0.2, 0.16], [0, 0, 0.56, 0.24, 0.05]], k, true)); var b := Fx.cone(Vector3(0.1, 0.26, 0.1), Color(0.5, 0.52, 0.5), Vector3(0, 0, -0.6), true); b.rotation.x = -PI / 2; n.add_child(b)
			for s in [-1, 1]:
				n.add_child(Fx.ball(Vector3.ONE * 0.07, c.lightened(0.3), Vector3(0.08 * s, 0.08, -0.46))); var w := Node3D.new(); w.name = "wing_right" if s > 0 else "wing_left"; w.set_meta("side", s); w.position = Vector3(0.1 * s, 0.05, -0.12); n.add_child(w)
				for i in 4: var f := Fx.cut("feather", Vector3(0.2, 0.06, 0.72 - 0.09 * i), k if i % 2 else k.lerp(c, 0.4), Vector3((0.18 + 0.13 * i) * s, 0, 0.08 + 0.06 * i)); f.rotation.y = PI + s * (1.15 - 0.22 * i); w.add_child(f)
		"mantle":   # a cloak that flies by itself, burning from the hem
			var cl := Color(0.3, 0.12, 0.38); n.add_child(Fx.limb([[-0.62, 0.06, 0.4, 0.05, 0.5], [-0.34, 0.16, 0.06, 0.08, 0.85], [0, 0.2, -0.12, 0.1, 1.0], [0.34, 0.16, 0.06, 0.08, 0.85], [0.62, 0.06, 0.4, 0.05, 0.5]], cl, true, true)); n.add_child(Fx.ball(Vector3.ONE * 0.2, GOLD, Vector3(0, 0.26, -0.5)))
			for i in 5: var x := (i - 2) * 0.27; n.add_child(Fx.drip(Vector3(0.26, 0.26, 0.75 - 0.08 * absf(i - 2)), c if i % 2 else Color(1, 0.78, 0.3), Vector3(x, 0.12, 0.72 + 0.2 * absf(x))))
		"courtrose":
			for i in 5: var a := TAU * i / 5.0; var p := Fx.cut("petal", Vector3(0.24, 0.14, 0.3), c if i % 2 else c.lightened(0.16), Vector3(cos(a) * 0.12, sin(a) * 0.1, -0.12)); p.rotation = Vector3(0, -a - PI / 2, 0); n.add_child(p)
			n.add_child(Fx.ball(Vector3(0.2, 0.2, 0.22), c.darkened(0.15), Vector3(0, 0.04, -0.14))); n.add_child(Fx.limb([[0, 0, 0, 0.05, 0.05], [0.04, 0, 0.4, 0.05, 0.05], [0, 0, 0.8, 0.03, 0.03]], Color(0.3, 0.6, 0.28), true)); for s in [-1, 1]: var l := Fx.cut("leaf", Vector3(0.14, 0.05, 0.3), Color(0.4, 0.72, 0.34), Vector3(0.12 * s, 0, 0.36)); l.rotation.y = 2.4 * s; n.add_child(l)
		"ricegrain":
			n.add_child(Fx.limb([[0, 0, -0.24, 0.05, 0.05], [0, 0, -0.08, 0.17, 0.15], [0, 0, 0.12, 0.15, 0.14], [0, 0, 0.26, 0.04, 0.04]], c, true)); n.add_child(Fx.drip(Vector3(0.07, 0.07, 0.4), GOLD, Vector3(0, 0, 0.3)))
		"fishnet":   # spread wide, stones along the edge
			for i in 7: for way in 2:
				var x := (i - 3) * 0.2; var w := sqrt(maxf(0.02, 0.5 - x * x)); var r := Fx.limb([[x, -0.06, -w, 0.04, 0.04], [x, 0.24 - absf(x) * 0.3, 0, 0.04, 0.04], [x, -0.06, w, 0.04, 0.04]], c, true); r.rotation.y = PI / 4 + PI / 2 * way; n.add_child(r)
			n.add_child(Fx.hoop(0.7, 0.07, c.darkened(0.25), Vector3(0, -0.06, 0))); for i in 10: var a := TAU * i / 10.0; n.add_child(Fx.ball(Vector3.ONE * 0.15, Color(0.45, 0.4, 0.36), Vector3(cos(a) * 0.7, -0.1, sin(a) * 0.7), false))
		_: n.free(); return Revel.shot(look, c)
	return n

static func henge(half: float) -> Node3D:   # standing stones, every other pair with a lintel
	var o := Node3D.new(); var n := maxi(4, int(half * 1.9)); var gap := (half * 2.0 - 0.9) / (n - 1)
	for i in n: var h := 2.2 + 0.16 * sin(i * 2.1); var x := -half + 0.45 + i * gap; var b := Fx.chip(Vector3(0.86, h, 0.7), STONE.darkened(0.05 * (i % 3)), Vector3(x, h * 0.5 - 0.1, 0.06 * sin(i * 1.7)), i); b.rotation.y = 0.12 * sin(i * 2.6); o.add_child(b); o.add_child(Fx.ball(Vector3(0.4, 0.16, 0.36), Color(0.42, 0.58, 0.32), Vector3(x + 0.2, 0.05, 0.34), false))
	for i in range(0, n - 1, 2): var l := Fx.chip(Vector3(gap + 0.8, 0.44, 0.76), STONE.lightened(0.1), Vector3(-half + 0.45 + (i + 0.5) * gap, 2.3, 0), i + 2); o.add_child(l)
	for i in n: o.add_child(Fx.block(Vector3(0.07, 0.6, 0.05), Color(0.6, 0.78, 1), Vector3(-half + 0.45 + i * gap, 1.1, 0.4), true))
	return o

# ---- how a marked spot goes off
static func build(what: String, r: float) -> Node3D:
	var o := Node3D.new()
	match what:
		"stonefall":
			for i in 5: var a := i * 2.4; var z := r * (0.95 if i == 0 else 0.42); o.add_child(Fx.chip(Vector3(z * 1.2, z * 0.75, z), STONE.darkened(0.06 * i), Vector3(cos(a) * r * (0.0 if i == 0 else 0.62), z * 0.28, sin(a) * r * (0.0 if i == 0 else 0.62)), i))
		"siege":   # an empty chair, carved, with a pall of light
			var w := Color(0.95, 0.92, 0.84); o.add_child(Fx.made(Vector3(1.5, 0.3, 1.3), w, Vector3(0, 0.85, 0))); o.add_child(Fx.made(Vector3(1.5, 2.3, 0.26), w, Vector3(0, 1.9, -0.6))); o.add_child(Fx.cone(Vector3(1.5, 0.8, 0.3), w.darkened(0.06), Vector3(0, 3.35, -0.6)))
			for s in [-1, 1]: o.add_child(Fx.rod(Vector3(0.24, 1.7, 0.24), GOLD, Vector3(0.75 * s, 0.75, 0.55))); o.add_child(Fx.rod(Vector3(0.2, 0.9, 0.2), w, Vector3(0.75 * s, 0.4, -0.5))); o.add_child(Fx.limb([[0.75 * s, 1.5, -0.55, 0.2, 0.2], [0.75 * s, 1.55, 0.55, 0.22, 0.22]], w)); o.add_child(Fx.ball(Vector3.ONE * 0.32, GOLD, Vector3(0.75 * s, 3.0, -0.6)))
			o.add_child(Fx.block(Vector3(0.24, 1.3, 0.1), Color(0.9, 0.15, 0.18), Vector3(0, 2.1, -0.44), true)); o.add_child(Fx.block(Vector3(0.85, 0.24, 0.1), Color(0.9, 0.15, 0.18), Vector3(0, 2.35, -0.44), true))
		"greenchapel":   # a hollow mound: turf round a dark door
			for i in 9: var a := TAU * i / 9.0; o.add_child(Fx.ball(Vector3(1.0, 1.1 + 0.3 * (i % 2), 0.95) * r * 0.42, Color(0.34, 0.56, 0.24).darkened(0.09 * (i % 3)), Vector3(cos(a) * r * 0.72, 0.18, sin(a) * r * 0.72), false))
			o.add_child(Fx.limb([[-r * 0.32, 0, r * 0.7, 0.34, 0.34], [-r * 0.3, 0.9, r * 0.7, 0.34, 0.34], [0, 1.35, r * 0.7, 0.36, 0.36], [r * 0.3, 0.9, r * 0.7, 0.34, 0.34], [r * 0.32, 0, r * 0.7, 0.34, 0.34]], STONE.darkened(0.15))); o.add_child(Fx.ball(Vector3(r * 0.5, 1.7, 0.2), Color(0.06, 0.12, 0.07), Vector3(0, 0.25, r * 0.66), false))
			for i in 7: var a := i * 2.4; var l := Fx.cut("leaf", Vector3(0.24, 0.08, 0.6), Color(0.55, 0.85, 0.35), Vector3(cos(a) * r * 0.9, 0.6, sin(a) * r * 0.9)); l.rotation = Vector3(0.7, -a, 0); o.add_child(l)
		"starfallen":
			var s := Gifts.piece("star", Color(0.7, 0.84, 1), Color.WHITE); s.scale = Vector3.ONE * r * 1.7; s.rotation = Vector3(0.7, 0.3, 0); s.position.y = 0.6; o.add_child(s); for i in 9: var a := TAU * i / 9.0; var b := Fx.cut("blade", Vector3(0.2, 0.12, 1.0), Color(0.6, 0.78, 1), Vector3(cos(a) * r * 0.75, 0.35, sin(a) * r * 0.75)); b.rotation = Vector3(0.6, -a - PI / 2, 0); o.add_child(b)
		"hawthorn":   # bare crooked stems, white flowers, thorns
			for i in 7:
				var a := TAU * i / 7.0; var h := Node3D.new(); h.position = Vector3(cos(a) * r * 0.78, 0, sin(a) * r * 0.78); h.rotation.y = -a; o.add_child(h)
				h.add_child(Fx.limb([[0, -0.2, 0, 0.24, 0.24], [0.16, 0.6, 0.1, 0.2, 0.2], [-0.1, 1.2, -0.08, 0.15, 0.15], [-0.6, 1.8, 0.05, 0.1, 0.1], [-1.0, 1.95, 0, 0.04, 0.04]], Color(0.36, 0.27, 0.22))); h.add_child(Fx.limb([[0.1, 0.8, 0, 0.12, 0.12], [0.4, 1.3, 0.2, 0.08, 0.08], [0.45, 1.65, 0.15, 0.04, 0.04]], Color(0.36, 0.27, 0.22)))
				for k in 5: var at: Vector3 = [Vector3(-0.1, 1.3, 0), Vector3(-0.6, 1.9, 0.1), Vector3(-0.95, 2.0, 0), Vector3(0.42, 1.65, 0.15), Vector3(0.25, 1.05, 0.1)][k]; h.add_child(Fx.ball(Vector3(0.34, 0.26, 0.34), Color(1, 0.98, 0.95) if k % 2 else Color(1, 0.84, 0.88), at)); h.add_child(Fx.ball(Vector3.ONE * 0.16, Color(0.4, 0.66, 0.32), at + Vector3(0.14, -0.1, 0.1), false))
		"glamour":   # a mirror's rim of small lights and hearts
			for i in 9: var a := TAU * i / 9.0; var h := Gifts.piece("heart" if i % 3 == 0 else "star", Color(1, 0.5, 0.78) if i % 3 == 0 else Color(0.6, 1, 0.75), Color(1, 0.95, 1)); h.scale = Vector3.ONE * (1.5 if i % 3 == 0 else 1.0); h.position = Vector3(cos(a) * r * 0.8, 0.8 + 0.35 * (i % 3), sin(a) * r * 0.8); h.rotation = Vector3(-0.9, 0, 0); o.add_child(h)
			for k in 2: o.add_child(Fx.hoop(r * (0.5 + 0.4 * k), 0.1, Color(0.5, 1, 0.7) if k else Color(1, 0.6, 0.85), Vector3(0, 0.25 + 0.3 * k, 0)))
		"mantlefire":
			for i in 11: var a := i * 2.4; var q := sqrt((i + 0.5) / 11.0); var z := 1.7 - 0.7 * q; for k in 2: var f := Fx.drip(Vector3(0.62, 0.62, 1.5) * z * (1.0 - 0.4 * k), Color(1, 0.75, 0.3) if k else [Color(1, 0.42, 0.14), Color(0.62, 0.2, 0.7)][i % 2], Vector3(cos(a) * r * q * 0.85, 0.5 * z, sin(a) * r * q * 0.85 + 0.12 * k)); f.rotation.x = PI / 2; o.add_child(f)
		"gauntlet":   # a steel glove, palm down, as large as a man
			o.add_child(Fx.limb([[0, 1.0, 1.0, 1.0, 0.8], [0, 0.95, 0.5, 0.7, 0.6], [0, 0.6, 0.0, 1.1, 0.55]], STEEL)); o.add_child(Fx.hoop(0.5, 0.16, GOLD, Vector3(0, 1.0, 1.05), false)); o.get_child(-1).rotation.x = PI / 2
			for i in 4: var x := (i - 1.5) * 0.3; o.add_child(Fx.limb([[x, 0.6, -0.3, 0.3, 0.32], [x * 1.1, 0.62, -0.75, 0.27, 0.28], [x * 1.15, 0.2, -1.12 + 0.07 * absf(i - 1.5), 0.2, 0.2]], STEEL.darkened(0.07 * (i % 2)))); o.add_child(Fx.ball(Vector3.ONE * 0.2, GOLD, Vector3(x, 0.78, -0.32), false))
			o.add_child(Fx.limb([[0.5, 0.55, 0.2, 0.3, 0.3], [0.85, 0.45, -0.15, 0.26, 0.26], [0.85, 0.2, -0.5, 0.18, 0.18]], STEEL.darkened(0.1)))
		_: o.free(); return Revel.build(what, r)
	return o
static func land(m: Node3D, at: Vector3, r: float, what: String) -> void:
	if Fx.off: return
	var o := build(what, r); var c: Color = TINT[what]; m.add_child(o); o.position = at; var t := o.create_tween()
	if what in FALLS: o.position.y = 1.5; t.tween_property(o, "position:y", at.y, 0.04).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(o, "scale", Vector3(1.12, 0.82, 1.12), 0.05); t.tween_property(o, "scale", Vector3.ONE, 0.1); Fx.quake(m, at, r, c if what == "starfallen" else STONE)
	else: o.scale = Vector3(0.6, 0.04, 0.6); t.tween_property(o, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if what in ["glamour", "sevenyears", "embrace"]: t.parallel().tween_property(o, "rotation:y", 1.6, 0.8)
	Fx.ring(m, at, r, c); Fx.burst(m, at + Vector3.UP * 0.4, c, 16, 6.0, 0.16)
	if what == "hawthorn": Fx.petals(m, at + Vector3.UP * 1.4, Color(1, 0.97, 0.95), 16)
	if what == "starfallen": Fx.beam(m, at + Vector3(3.0, 14.0, -5.0), at, c, 0.3, 0.2); Fx.boom(m, at, r * 0.8, c)
	t.tween_interval(LANDS[what]); t.tween_property(o, "position:y", at.y - 3.6, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(o.queue_free)

# ---- what stays: s is the scene being filled, each part gets a number that step() moves it by
static func tower(s: Spectacle, i: int, n: int, r: float, tall: float) -> void:
	var h := s.hub(s.about(i, n, r)); var w := Color(0.93, 0.92, 0.88); s.own(Fx.rod(Vector3(0.95, tall, 0.95), w, Vector3(0, tall * 0.45, 0)), h); s.own(Fx.disc_of(0.6, 0.3, w.lightened(0.05), Vector3(0, tall * 0.92, 0), false), h); s.own(Fx.cone(Vector3(1.15, 1.2, 1.15), Color(0.3, 0.42, 0.75), Vector3(0, tall * 0.92 + 0.72, 0)), h)
	s.own(Fx.block(Vector3(0.16, 0.42, 0.08), Color(1, 0.86, 0.45), Vector3(0, tall * 0.55, 0.47), true), h); var f := s.own(Fx.cut("petal", Vector3(0.3, 0.06, 0.62), Color(0.95, 0.2, 0.25), Vector3(0.3, tall * 0.92 + 1.4, 0)), h); f.rotation.y = -PI / 2; s.put(h, i)
static func scene(s: Spectacle, men: Array) -> bool:   # true: it was one of these
	var rad := s.rad
	match s.kind:
		"swordstone":
			s.own(Fx.chip(Vector3(1.6, 1.0, 1.4), STONE, Vector3(0, 0.35, 0), 1)); s.own(Fx.chip(Vector3(0.8, 0.5, 0.8), STONE.darkened(0.1), Vector3(0.8, 0.15, 0.45), 3)); var w := sword(1.9, STEEL, Color(0.25, 0.3, 0.6)); s.add_child(w); w.position.y = 2.3
			for i in 8: s.put(s.own(Fx.drip(Vector3(0.16, 0.16, 0.6), GOLD)), i)
			s.paint(rad, "float ray = smoothstep(0.2, 0.9, sin(w * 10.0 + t * 0.8)); k = step(d, 0.97) * (0.1 + 0.35 * ray * (1.0 - d * 0.7)); c = mix(b.rgb, a.rgb, d);", Color(1, 0.72, 0.25), Color(1, 0.95, 0.7))
		"roundtable":   # the table itself is the floor: planks, a gold ring, a place for each knight
			s.paint(rad, "float seg = floor(w / 0.5236); float gr = 0.05 * sin(d * 46.0 + sin(w * 6.0) * 2.0); vec3 z = mod(seg, 2.0) < 1.0 ? a.rgb : b.rgb; c = z * (0.95 + gr); float ring = step(0.86, d) * step(d, 0.92) + step(0.3, d) * step(d, 0.34); c = mix(c, vec3(1.0, 0.82, 0.38), min(ring, 1.0)); k = step(d, 0.97) * 0.86;", Color(0.62, 0.4, 0.24), Color(0.78, 0.55, 0.34))
			for i in 12: var h := s.hub(s.about(i, 12, rad * 0.92, 0.1)); h.rotation.y = -TAU * i / 12.0 - PI / 2; s.own(Fx.made(Vector3(0.5, 0.75, 0.12), WOOD.lightened(0.1), Vector3(0, 0.35, -0.12)), h); s.own(Fx.cut("petal", Vector3(0.3, 0.1, 0.36), [Color(0.9, 0.22, 0.25), Color(0.25, 0.45, 0.9), Color(0.95, 0.95, 0.95), Color(0.35, 0.7, 0.35)][i % 4], Vector3(0, 0.45, 0.0)), h).rotation.x = PI / 2; s.put(h, i)
			for i in 6: s.put(s.own(Fx.ball(Vector3.ONE * 0.16, Color(0.6, 1, 0.6))), 20 + i)
		"grail":
			var g := s.hub(Vector3(0, 0, 0)); var cup := Node3D.new(); g.add_child(cup); s.own(Fx.limb([[0, 0, 0, 0.42, 0.42], [0, 0.1, 0, 0.12, 0.12], [0, 0.32, 0, 0.12, 0.12], [0, 0.46, 0, 0.5, 0.5], [0, 0.72, 0, 0.62, 0.62]], GOLD, true), cup); s.own(Fx.disc_of(0.26, 0.05, Color(1, 0.97, 0.85), Vector3(0, 1.0, 0)), cup); s.put(g, -1)
			for i in 14: s.put(s.own(Fx.drip(Vector3(0.14, 0.14, 0.42), Color(1, 0.93, 0.62) if i % 2 else Color(0.65, 1, 0.65))), i)
			s.paint(rad, "float r1 = fract(d * 2.0 - t * 0.7); k = step(d, 0.97) * (0.1 + 0.4 * smoothstep(0.75, 1.0, r1)); c = mix(a.rgb, b.rgb, d);", Color(1, 0.95, 0.75), Color(0.55, 0.95, 0.55))
		"camlann":   # a field after the battle: broken swords, torn flags, a red sun low on it
			s.paint(rad, "float n = sin(q.x * 7.0 + sin(q.y * 5.0)) * sin(q.y * 8.0 + sin(q.x * 6.0 + t * 0.2)); c = mix(a.rgb, b.rgb, step(0.25, n)); k = step(d, 0.97) * (0.66 + 0.1 * step(0.6, n));", Color(0.17, 0.07, 0.09), Color(0.44, 0.07, 0.1))
			for i in 13: var h := s.hub(s.about(i, 13, rad * (0.86 if i % 2 else 0.55))); var w := sword(1.35, Color(0.6, 0.62, 0.7), Color(0.2, 0.12, 0.14), false); w.position.y = 1.05; w.rotation = Vector3(0.3 * sin(i * 2.0), i * 1.4, 0.35 * cos(i * 3.0)); h.add_child(w); s.put(h, i)
			for i in 4: var h := s.hub(s.about(i, 4, rad * 0.72)); s.own(Fx.rod(Vector3(0.12, 2.6, 0.12), WOOD.darkened(0.3), Vector3(0, 1.2, 0)), h).rotation.z = 0.2 * (i % 2 * 2 - 1); for q in 3: s.own(Fx.cut("petal", Vector3(0.34, 0.05, 0.9 - 0.2 * q), Color(0.7, 0.1, 0.14).darkened(0.12 * q), Vector3(0.42, 2.2 - 0.28 * q, 0)), h).rotation.y = -PI / 2
			for i in 12: s.put(s.own(Fx.drip(Vector3(0.16, 0.16, 0.5), Color(1, 0.35, 0.15))), 20 + i)
		"avalonmist":
			for i in 7: var h := s.hub(); s.own(Fx.cumulus(Vector3(1.3, 0.7, 1.1), Color(0.72, 0.88, 0.8).darkened(0.05 * (i % 3)), Vector3.ZERO, i), h); s.put(h, i)
			s.paint(rad, "k = step(d, 0.96) * (0.3 + 0.18 * step(0.3, sin(w * 4.0 + d * 8.0 - t * 1.4))); c = mix(a.rgb, b.rgb, d);", Color(0.3, 0.55, 0.45), Color(0.6, 0.9, 0.75))
		"valley":   # briars close it, the way in is the way in again
			s.paint(rad, "float sp = sin(w * 3.0 + log(d + 0.05) * 7.0 + t * 2.2); c = mix(a.rgb, b.rgb, smoothstep(0.1, 0.9, sp)); k = step(d, 0.97) * (0.55 + 0.25 * smoothstep(0.5, 1.0, sp));", Color(0.05, 0.12, 0.1), Color(0.18, 0.62, 0.38))
			for i in 14:
				var h := s.hub(s.about(i, 14, rad * 0.95)); h.rotation.y = -TAU * i / 14.0; s.own(Fx.limb([[0, -0.2, 0, 0.3, 0.3], [0.2, 0.7, 0.2, 0.24, 0.24], [-0.05, 1.4, -0.1, 0.18, 0.18], [-0.7, 1.9, 0.1, 0.12, 0.12], [-1.15, 1.7, 0.2, 0.04, 0.04]], Color(0.14, 0.22, 0.18)), h)
				for q in 3: var at := Vector3(0.12 - 0.2 * q, 0.7 + 0.5 * q, 0.1); var y := s.own(Fx.cone(Vector3(0.12, 0.4, 0.12), Color(0.5, 0.95, 0.6), at), h); y.rotation.z = 1.2 if q % 2 else -1.2
				s.put(h, i)
			for i in 9: var b := shot("raven", Color(0.4, 0.95, 0.6)); b.scale = Vector3.ONE * 1.25; s.put(b, 20 + i)
		"courtbanner":
			s.own(Fx.rod(Vector3(0.14, 4.0, 0.14), GOLD, Vector3(0, 1.9, 0))); s.own(Fx.limb([[-0.85, 3.7, 0, 0.12, 0.12], [0.85, 3.7, 0, 0.12, 0.12]], GOLD)); var f := s.hub(Vector3(0, 3.65, 0.06)); s.own(Fx.block(Vector3(1.5, 1.7, 0.07), Color(0.86, 0.14, 0.2), Vector3(0, -0.85, 0), true), f)
			for x in [-1, 1]: s.own(Fx.cone(Vector3(0.75, 0.55, 0.07), Color(0.86, 0.14, 0.2), Vector3(0.375 * x, -1.95, 0), true), f).rotation.z = PI
			for i in 3: var h := s.hub(); h.reparent(f, false); h.position = Vector3(0.38 * (i - 1), -0.5 - 0.42 * (i % 2 * 1.0), 0.09); s.own(Fx.block(Vector3(0.34, 0.09, 0.05), GOLD, Vector3(0, -0.12, 0), true), h); for x in 3: s.own(Fx.cone(Vector3(0.11, 0.24, 0.05), GOLD, Vector3(0.11 * (x - 1), 0.02, 0), true), h)
			s.put(f, -1); for i in 10: s.put(s.own(Fx.cut("petal", Vector3(0.24, 0.08, 0.3), Color(1, 0.5, 0.55) if i % 2 else Color(1, 0.94, 0.9))), i)
			s.paint(rad, "float r1 = fract(d * 2.5 - t * 0.6); k = step(d, 0.97) * (0.12 + 0.3 * step(0.8, r1) + 0.18 * step(0.9, sin(w * 12.0))); c = mix(a.rgb, b.rgb, d);", Color(1, 0.8, 0.5), Color(0.95, 0.3, 0.38))
		"camelot":
			for i in 8: tower(s, i, 8, rad * 0.98, 2.3 if i % 2 else 3.0)
			for i in 8: var a := s.about(i, 8, rad * 0.98, 0.42); var b := s.about(i + 1, 8, rad * 0.98, 0.42); var l := s.own(Fx.made(Vector3(0.36, 0.9, a.distance_to(b) - 0.8), Color(0.88, 0.87, 0.83), (a + b) * 0.5)); l.rotation.y = -TAU * (i + 0.5) / 8.0
			for i in 12: s.put(s.own(Fx.drip(Vector3(0.15, 0.15, 0.5), Color(0.65, 1, 0.6) if i % 2 else GOLD)), 20 + i)
			s.paint(rad, "vec2 u = q * 7.0; float ch = mod(floor(u.x) + floor(u.y), 2.0); vec2 f = abs(fract(u) - 0.5); c = mix(a.rgb, b.rgb, ch) * (1.0 - 0.15 * step(0.45, max(f.x, f.y))); float ring = step(0.5, d) * step(d, 0.54); c = mix(c, vec3(0.92, 0.25, 0.3), ring); k = step(d, 0.95) * 0.62;", Color(0.95, 0.9, 0.78), Color(0.75, 0.82, 0.92))
		"paddy":   # flooded, with seedlings in rows
			s.paint(rad, "float w1 = sin(q.x * 16.0 + t * 1.6 + sin(q.y * 9.0)) * sin(q.y * 13.0 - t); c = mix(a.rgb, b.rgb, smoothstep(0.35, 0.8, w1)); float bank = step(0.88, d); c = mix(c, vec3(0.42, 0.3, 0.18), bank); k = step(d, 0.98) * 0.78;", Color(0.27, 0.34, 0.24), Color(0.62, 0.82, 0.85))
			for i in 5: for j in 5: var p := Vector3((i - 2) * rad * 0.34, 0, (j - 2) * rad * 0.34); if p.length() < rad * 0.82: s.put(shoot(s, p, Color(0.5, 0.82, 0.3), 0.66), i * 5 + j)
		"fieldrain":
			for i in 4: var h := s.hub(Vector3(cos(i * 1.6) * rad * 0.42, 4.2, sin(i * 1.6) * rad * 0.42)); s.own(Fx.cumulus(Vector3(2.0, 0.9, 1.5), Color(0.8, 0.88, 0.95).darkened(0.06 * i), Vector3.ZERO, i), h); s.put(h, -1 - i)
			for i in 26: var d := s.own(Fx.drip(Vector3(0.1, 0.1, 0.55), Color(0.55, 0.85, 1))); d.rotation.x = PI / 2; s.put(d, i)
			s.paint(rad, "vec2 u = q * 5.0; vec2 iu = floor(u); vec2 o = fract(sin(vec2(dot(iu, vec2(127.1, 311.7)), dot(iu, vec2(269.5, 183.3)))) * 43758.5); float p = fract(t * 0.9 + o.x); float l = length(fract(u) - 0.3 - 0.4 * o); float ring = smoothstep(0.05, 0.0, abs(l - p * 0.4)) * (1.0 - p); c = mix(a.rgb, b.rgb, ring); k = step(d, 0.97) * (0.32 + 0.5 * ring);", Color(0.32, 0.62, 0.42), Color(0.85, 0.97, 1))
		"terraces":   # step over step, each with its water and its green edge
			s.paint(rad, "float a1 = d + 0.045 * sin(w * 3.0 + 1.0) + 0.03 * sin(w * 7.0); float z = a1 * 6.0; float st = floor(z); float f = fract(z); vec3 wet = mix(vec3(0.5, 0.78, 0.82), vec3(0.8, 0.94, 0.9), step(0.6, sin(w * 9.0 + st * 2.0 + t))); vec3 green = mod(st, 2.0) < 1.0 ? a.rgb : b.rgb; c = f < 0.62 ? mix(green, wet, 0.4 * step(0.15, f)) : (f < 0.8 ? green * 0.75 : vec3(0.45, 0.33, 0.2)); k = step(d, 0.97) * 0.84;", Color(0.48, 0.76, 0.28), Color(0.72, 0.86, 0.34))
			for i in 30: var a := i * 2.4; var r := rad * sqrt((i + 1.0) / 31.0) * 0.93; s.put(shoot(s, Vector3(cos(a) * r, 0, sin(a) * r), Color(0.6, 0.85, 0.3), 0.72, true), i)
			for i in 10: s.put(s.own(Fx.drip(Vector3(0.14, 0.14, 0.42), Color(0.7, 1, 0.6))), 100 + i)
		"ford":   # shallow water over stones, bank to bank
			s.paint(rad, "float y = abs(q.y) / 0.279; float wv = sin(q.x * 20.0 - t * 5.0 + sin(q.y * 26.0) * 1.4); float foam = smoothstep(0.55, 0.95, wv); float bank = step(0.86, y); k = step(y, 1.0) * step(abs(q.x), 0.98) * (0.62 + 0.25 * foam + 0.3 * bank); c = mix(a.rgb, b.rgb, max(foam, 0.0)); c = mix(c, vec3(0.72, 0.68, 0.55), bank);", Color(0.18, 0.44, 0.62), Color(0.88, 0.97, 1))
			for i in 9: var p := Vector3(lerpf(-rad * 0.88, rad * 0.88, i / 8.0), 0.06, rad * 0.279 * 0.62 * sin(i * 2.4)); s.put(s.own(Fx.chip(Vector3(0.46, 0.24, 0.38) * (0.8 + 0.12 * (i % 4)), STONE.darkened(0.1 * (i % 2)), p, i)), i)
			for x in [-1, 1]: for i in 3: s.put(shoot(s, Vector3(rad * (0.62 - 0.5 * i) + 0.2, 0, x * rad * 0.279), Color(0.42, 0.66, 0.3), 0.85), 10 + i)
			for i in 10: s.put(s.own(Fx.drip(Vector3(0.1, 0.1, 0.5), Color(0.9, 1, 1))), 20 + i)
		"vats":   # three vats, and the water in each boils away when he gets in
			for i in 3: var h := s.hub(s.about(i, 3, rad * 0.62)); var v := s.own(Fx.rod(Vector3(0.78, 0.6, 0.78), WOOD.lightened(0.08), Vector3(0, 0.3, 0)), h); v.name = "vat"; for y in [0.14, 0.48]: s.own(Fx.hoop(0.4, 0.06, GOLD, Vector3(0, y, 0)), h); s.put(h, i)
			for i in 3: s.own(Fx.ball(Vector3(0.66, 0.12, 0.66), Color(0.6, 0.9, 1), s.about(i, 3, rad * 0.62, 0.6)))
			for i in 12: s.put(s.own(Fx.cumulus(Vector3(0.75, 0.55, 0.75), Color(0.96, 0.97, 1), Vector3.ZERO, i % 4)), 10 + i)
			s.paint(rad, "float r1 = fract(d * 2.5 - t * 0.9); k = step(d, 0.97) * (0.22 + 0.4 * smoothstep(0.75, 1.0, r1)); c = mix(a.rgb, b.rgb, r1);", Color(0.9, 0.3, 0.25), Color(1, 0.92, 0.88))
		# --- around whoever let it go
		"cu_chulainn":   # the dark blood stands up like a mast, light breaks from his brow, and the ground gives way in rings
			var col := s.hub(); s.own(Fx.limb([[0, 0, 0, 0.9, 0.9], [0.1, 1.5, 0, 0.5, 0.5], [-0.08, 3.4, 0, 0.42, 0.42], [0.06, 5.2, 0, 0.5, 0.5], [0, 6.4, 0, 0.9, 0.9], [0, 6.9, 0, 0.2, 0.2]], Color(0.75, 0.06, 0.14), true), col); s.put(col, -1)
			for i in 18: s.put(s.own(Fx.cut("blade", Vector3(0.2, 0.1, 1.5), Color(0.95, 0.14, 0.18) if i % 3 else Color(1, 0.75, 0.3))), i)
			for i in 9: s.put(s.own(Fx.chip(Vector3.ONE * (0.34 + 0.08 * (i % 3)), STONE, Vector3.ZERO, i)), 20 + i)
			s.paint(rad, "vec2 u = q * 4.0; float a1 = sin(w * 9.0 + sin(d * 14.0) * 1.6); float crack = smoothstep(0.86, 1.0, a1) * step(0.1, d); float r1 = min(1.0, t * 4.0); k = step(d, r1) * step(d, 0.97) * (0.3 + 0.6 * crack); c = mix(a.rgb, b.rgb, crack);", Color(0.4, 0.03, 0.08), Color(1, 0.42, 0.25))
		"riastrad":   # the barbs open behind the throw
			for i in 10: s.put(s.own(Fx.cut("blade", Vector3(0.18, 0.1, 1.2), Color(1, 0.25, 0.25) if i % 2 else Color(1, 0.8, 0.5))), i)
		"arthur":   # the sword he was given stands over him, and a crown over everyone who follows
			var w := sword(4.6, Color(1, 0.93, 0.7), Color(0.3, 0.36, 0.75)); s.add_child(w); s.put(w, -1); s.paint(rad, "float ray = step(0.35, sin(w * 14.0)); float r1 = min(1.0, t * 3.0); k = step(d, r1) * step(d, 0.97) * (0.18 + 0.4 * ray * (1.0 - d)); c = mix(b.rgb, a.rgb, d);", Color(1, 0.7, 0.25), Color(1, 0.97, 0.8))
			for i in 12: s.put(s.own(Fx.cut("blade", Vector3(0.24, 0.1, 1.2), GOLD)), i)
			s.hang(men, false, func(_f) -> Node3D: return crown())
		"galahad":
			var g := s.hub(); s.own(Fx.limb([[0, 0, 0, 0.9, 0.9], [0, 0.2, 0, 0.25, 0.25], [0, 0.7, 0, 0.25, 0.25], [0, 1.0, 0, 1.1, 1.1], [0, 1.55, 0, 1.35, 1.35]], GOLD, true), g); s.put(g, -1); for i in 9: s.put(s.bit(Vector3(0.3, 7.0, 0.1), Color(1, 0.97, 0.84, 0.4)), i)
			for i in 14: s.put(s.own(Fx.cut("feather", Vector3(0.24, 0.07, 0.6), Color.WHITE if i % 2 else Color(1, 0.94, 0.75))), 20 + i)
			s.paint(rad, "float x = min(abs(q.x), abs(q.y)); float cr = step(x, 0.1) * step(d, min(0.95, t * 3.0)); float ray = step(0.3, sin(w * 16.0 + t * 0.5)); c = mix(b.rgb, a.rgb, cr); k = step(d, min(0.97, t * 3.0)) * (0.2 + 0.2 * ray + 0.4 * cr);", Color(0.95, 0.2, 0.24), Color(1, 0.96, 0.82))
		"lancelot":   # a rack of lances, one after another down the field
			for i in 6: var l := shot("lance", STEEL); l.scale = Vector3(1.6, 1.6, 2.0); s.put(l, i)
		"gawain":
			var x := s.hub(); var a := shot("greenaxe", Color(0.42, 0.85, 0.35)); a.scale = Vector3.ONE * 3.6; a.position = Vector3(0, 0, -1.7); x.add_child(a); s.put(x, -1); s.set_meta("axe", 0)
		"bastet":   # the boats come in, the lamps are lit
			for i in 10: var h := s.hub(); s.own(Fx.ball(Vector3(0.3, 0.4, 0.3), Color(1, 0.75, 0.3)), h); s.own(Fx.hoop(0.16, 0.06, Color(0.2, 0.75, 0.72), Vector3(0, 0.2, 0)), h); s.put(h, i)
			s.paint(2.6, "float e = length((q - vec2(0.0, 0.0)) * vec2(1.0, 1.9)); float iris = length(q); c = mix(a.rgb, b.rgb, step(iris, 0.3)); k = max(step(abs(e - 0.82), 0.07), step(iris, 0.36) * step(0.06, abs(q.x))) * 0.75;", Color(0.15, 0.85, 0.8), Color(1, 0.82, 0.3))
		_: return Revel.scene(s, men)
	return true
static func step(s: Spectacle, n: Node3D, k: int, out: float, up: float) -> void:
	var t := s.t; var rad := s.rad
	match s.kind:
		"swordstone": var a := TAU * k / 8.0 + t * 0.9; var q := fmod(k * 0.37 + t * 0.8, 1.0); n.position = Vector3(cos(a) * 1.1, 0.4 + 2.4 * q, sin(a) * 1.1); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"roundtable":
			if k < 20: n.scale = Vector3.ONE * clampf(t * 6.0 - k * 0.12, 0.01, 1.0)
			else: var q := fmod(k * 0.29 + t * 0.6, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.55 + Vector3.UP * (0.3 + 1.5 * q); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"grail":
			if k < 0: n.position = Vector3(0, 2.9 + 0.1 * sin(t * 3.0), 0); n.rotation.y = t
			else: var q := fmod(k * 0.137 + t * 0.7, 1.0); var a := k * 2.4 + t * 0.6; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.15 + 0.75 * q) + Vector3.UP * (3.4 * (1.0 - q * q)); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"camlann":
			if k < 20: n.position.y = -1.6 + 1.6 * clampf(t * 4.0 - k * 0.09, 0.0, 1.0)
			else: var q := fmod(k * 0.137 + t * 0.55, 1.0); var a := k * 2.4; n.position = Vector3(cos(a) * rad * 0.8 * fmod(k * 0.31, 1.0) + 0.3 * sin(t * 3.0 + k), 0.2 + 2.2 * q, sin(a) * rad * 0.8 * fmod(k * 0.31, 1.0)); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"avalonmist": var a := TAU * k / 7.0 + t * 0.5 * (1 if k % 2 else -1); n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.68 if k % 2 else 0.4) + Vector3.UP * (0.25 + 0.08 * sin(t * 2.0 + k)); n.scale = Vector3.ONE * up
		"valley":
			if k < 20: n.scale = Vector3(1, clampf(t * 5.0 - k * 0.06, 0.02, 1.0), 1); n.rotation.z = 0.05 * sin(t * 2.0 + k)
			else: var a := TAU * k / 9.0 - t * 1.7; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.5 + 0.3 * (k % 2)) + Vector3.UP * (1.5 + 0.4 * (k % 3) + 0.15 * sin(t * 4.0 + k)); n.rotation = Vector3(0, -a, 0.35); flap(n, t * 11.0 + k)
		"courtbanner":
			if k < 0: n.rotation = Vector3(0.08 * sin(t * 2.6), 0.14 * sin(t * 1.7), 0)
			else: var q := fmod(k * 0.137 + t * 0.35, 1.0); var a := k * 2.4 + t * 0.5; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.3 + 0.55 * fmod(k * 0.31, 1.0)) + Vector3.UP * (2.6 * (1.0 - q)); n.rotation = Vector3(t * 2.0 + k, a, 0.4); n.scale = Vector3.ONE * maxf(0.01, minf(1.0, sin(q * PI) * 2.0))
		"camelot":
			if k < 20: n.position.y = -3.6 * (1.0 - minf(1.0, maxf(0.0, t * 3.2 - k * 0.1)))
			else: var q := fmod(k * 0.137 + t * 0.5, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.8 * sqrt(fmod(k * 0.31, 1.0)) + Vector3.UP * (0.2 + 2.2 * q); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"paddy": n.scale = Vector3.ONE * minf(1.0, maxf(0.01, t * 5.0 - k * 0.05)); n.rotation.z = 0.12 * sin(t * 2.4 + k)
		"fieldrain":
			if k < 0: n.position.y = 4.2 + 0.1 * sin(t * 1.5 + k); n.scale = Vector3.ONE * up
			else: var q := fmod(k * 0.237 + t * 1.9, 1.0); var a := k * 2.4; var r := rad * sqrt((k + 0.5) / 26.0) * 0.92; n.position = Vector3(cos(a) * r, 4.0 * (1.0 - q), sin(a) * r)
		"terraces":
			if k < 100: n.scale = Vector3.ONE * clampf(t * 5.0 - k * 0.07, 0.01, 1.0); n.rotation.z = 0.14 * sin(t * 2.0 + n.position.x)
			else: var q := fmod(k * 0.137 + t * 0.6, 1.0); var a := k * 2.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.7 + Vector3.UP * (0.4 + 2.0 * q); n.rotation.x = PI / 2; n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
		"ford":
			if k < 10: n.position.y = 0.06 * minf(1.0, t * 4.0)
			elif k < 20: n.rotation.z = 0.14 * sin(t * 2.6 + k)
			else: var q := fmod(t * 0.9 + k * 0.137, 1.0); n.position = Vector3(lerpf(-rad * 0.95, rad * 0.95, q), 0.14 + 0.07 * sin(q * 20.0), rad * 0.24 * sin(k * 2.4)); n.rotation.y = -PI / 2
		"vats":
			if k < 10: n.scale = Vector3.ONE * minf(1.0, maxf(0.01, t * 6.0 - k * 0.5)); n.rotation = Vector3(0.05 * sin(t * 18.0 + k), 0, 0.05 * cos(t * 15.0 + k))
			else: var q := fmod(t * 0.7 + k * 0.083, 1.0); n.position = s.about(k % 3, 3, rad * 0.62, 0.7 + 2.2 * q) + Vector3(0.3 * sin(k * 2.0 + t), 0, 0.3 * cos(k * 3.0)); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * out)
		"cu_chulainn":
			if k < 0: n.scale = Vector3(maxf(0.01, out), maxf(0.01, minf(1.0, t * 3.4)), maxf(0.01, out)) * Vector3(1.0 + 0.12 * sin(t * 22.0), 1, 1); n.rotation.y = t * 3.0
			elif k < 20: var a := TAU * k / 18.0; var g := minf(1.0, t * 4.0); n.position = Vector3(cos(a), 0, sin(a)) * lerpf(0.5, 1.7, g) + Vector3.UP * (1.5 + 0.7 * sin(k * 2.0)); n.rotation = Vector3(0.5, -a - PI / 2, 0); n.scale = Vector3.ONE * maxf(0.01, g * out)
			else: var a := TAU * k / 9.0; var q := minf(1.0, t * 1.1); n.position = Vector3(cos(a), 0, sin(a)) * (1.2 + 2.4 * q) + Vector3.UP * (2.4 * sin(q * PI)); n.rotation = Vector3(t * 6.0 + k, t * 4.0, 0); n.scale = Vector3.ONE * maxf(0.01, out)
		"riastrad": var a := TAU * k / 10.0; var q := minf(1.0, t * 3.0); n.position = Vector3(cos(a), 0, sin(a)) * (0.5 + 1.5 * q) + Vector3.UP * 1.3; n.rotation = Vector3(0.35, -a - PI / 2, 0); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI * 0.8) * out)
		"arthur":
			if k < 0: n.position = Vector3(0, 7.6 - 1.3 * up + 0.15 * sin(t * 4.0), 0); n.rotation.y = t * 1.2; n.scale = Vector3.ONE * maxf(0.01, out * up)
			else: var a := TAU * k / 12.0; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.9 * minf(1.0, t * 3.0) + Vector3.UP * 0.6; n.rotation = Vector3(PI / 2 - 0.3, -a - PI / 2, 0); n.scale = Vector3.ONE * maxf(0.01, out)
		"galahad":
			if k < 0: n.position.y = lerpf(3.0, 5.4, minf(1.0, t * 0.7)); n.rotation.y = t * 1.4; n.scale = Vector3.ONE * maxf(0.01, out)
			elif k < 20: var a := TAU * k / 9.0 + t * 0.35; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.55 * up + Vector3.UP * 3.5; n.rotation = Vector3(0, -a - PI / 2, 0); n.scale = Vector3(maxf(0.01, out), 1, 1)
			else: var q := fmod(k * 0.137 + t * 0.45, 1.0); var a := k * 2.4 + t; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.75 * fmod(k * 0.31, 1.0) + Vector3.UP * (5.0 * (1.0 - q)); n.rotation = Vector3(t * 2.0, a, 0.6); n.scale = Vector3.ONE * maxf(0.01, out)
		"lancelot": var q := fmod(t / 0.2 * 0.5 + k * 0.37, 1.0); var a := (fmod(k * 0.618, 1.0) - 0.5) * 0.95; var d := 1.0 + s.rad_of() * 0.62 * sin(q * PI); n.position = Vector3(sin(a) * d, 1.15 + 0.12 * (k % 3), -cos(a) * d); n.rotation = Vector3(0, -a, 0); n.scale = Vector3(1.6, 1.6, 2.0) * maxf(0.01, sin(q * PI) * out)
		"gawain": var q := fmod(t, 0.7) / 0.7; n.position = Vector3(0, 1.2, 0); n.rotation = Vector3(lerpf(1.9, -0.2, clampf(q * 3.4 - 0.15, 0.0, 1.0)) , 0.5 * (int(t / 0.7) % 3 - 1), 0); n.scale = Vector3.ONE * maxf(0.01, out * (1.0 if q < 0.75 else 1.0 - (q - 0.75) * 3.0))
		"bastet": var a := TAU * k / 10.0 + t * 1.6; n.position = Vector3(cos(a), 0, sin(a)) * 2.2 * up + Vector3.UP * (0.7 + 0.25 * sin(t * 4.0 + k * 2)); n.scale = Vector3.ONE * maxf(0.01, out)
		_: Revel.step(s, n, k, out, up)
static func flap(n: Node3D, at: float) -> void:
	for s in [-1, 1]: var w := n.get_node_or_null("wing_right" if s > 0 else "wing_left") as Node3D; if w: w.rotation.z = s * (0.15 + 0.6 * sin(at))
