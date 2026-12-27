class_name Gifts
## What a healer sends across to a friend. Everybody sends something of their own, and it travels in a way of its own;
## where it lands it always opens in the same green, so a mend is read as a mend whoever it came from.
const GREEN := Color(0.55, 1, 0.6)
const GUARD := Color(0.62, 0.86, 1.0)    # and a shield or another favour in this
## champion -> [what, how it travels, how many, colour, second colour]
const OF := {
	"persephone": ["petal", "swirl", 16, Color("ff8fc4"), Color("ffd6e8")], "hyacinthus": ["petal", "swirl", 14, Color("9a7bff"), Color("d9ccff")],
	"xochipilli": ["petal", "rain", 14, Color("ff9a3d"), Color("ff5d8f")], "itzpapalotl": ["petal", "swirl", 12, Color("ff6a4a"), Color("40304a")],
	"pythia": ["leaf", "swirl", 12, Color("8fc46a"), Color("e8d9a0")], "tuer_shen": ["petal", "toss", 3, Color("ffe9b8"), Color("ff7d8c")],
	"quetzalcoatl": ["feather", "volley", 7, Color("2fd08a"), Color("f04a4a")], "horus": ["feather", "volley", 6, Color("ffd257"), Color("4aa3e0")],
	"caer_ibormeith": ["feather", "rain", 10, Color("ffffff"), Color("cfe2f5")], "freya": ["drop", "rain", 9, Color("ffd257"), Color("ffefaf")],
	"khepri": ["sun", "roll", 1, Color("ffc13d"), Color("ff8f3d")], "ra": ["sun", "toss", 1, Color("ffd64a"), Color("fff2b0")],
	"arachne": ["needle", "stitch", 1, Color("f2ead8"), Color("c9a2ff")], "patroclus": ["ribbon", "stitch", 1, Color("fff4e0"), Color("ffffff")],
	"hecate": ["flame", "twin", 8, Color("ff9a3d"), Color("b06aff")], "xiuhtecuhtli": ["flame", "twin", 8, Color("ff7a2d"), Color("ffd257")],
	"khione": ["flake", "rain", 11, Color("e6f7ff"), Color("9fdcff")], "sequana": ["drop", "stream", 14, Color("5cc8ff"), Color("c8f0ff")],
	"geshtinanna": ["drop", "stream", 12, Color("a03068"), Color("e08ab0")], "morana": ["sprout", "ground", 9, Color("7fd65a"), Color("f4ffb0")],
	"geb": ["sprout", "ground", 8, Color("d6b64a"), Color("7fae4a")], "charon": ["coin", "toss", 1, Color("ffcf4a"), Color("fff0b0")],
	"ek_chuah": ["coin", "toss", 3, Color("8a5a35"), Color("ffd257")], "siren": ["note", "wave", 7, Color("6fe0d8"), Color("d8fffb")],
	"eitri": ["flame", "toss", 3, Color("ff8a3d"), Color("ffe08a")], "hephaestus": ["flame", "toss", 3, Color("ff6a2d"), Color("ffd257")],
	"zurvan": ["drop", "rain", 12, Color("e8c97a"), Color("fff0c0")], "calliope": ["note", "wave", 6, Color("ffd68a"), Color("fff6dd")], "barbatos": ["note", "wave", 6, Color("d6574a"), Color("ffd0a0")],
	"arthur": ["star", "toss", 5, Color("ffd257"), Color("fff6d0")], "galahad": ["star", "rain", 10, Color("fff2d8"), Color("ffd257")], "gawain": ["leaf", "swirl", 12, Color("5cb84a"), Color("ffd257")], "merlin": ["star", "swirl", 12, Color("7a9aff"), Color("fff2a8")],
	"morgan": ["feather", "swirl", 10, Color("243038"), Color("5ce08a")], "guinevere": ["petal", "volley", 9, Color("ff5a72"), Color("ffe0b0")], "lakapati": ["sprout", "ground", 9, Color("8cd04a"), Color("ffe08a")], "bastet": ["ankh", "swirl", 6, Color("2fc8bc"), Color("ffd257")],
	"cu_chulainn": ["shard", "swirl", 9, Color("c8323c"), Color("ffd257")], "riastrad": ["needle", "swirl", 12, Color("e01e2c"), Color("ffb03a")],
	"dionysus": ["leaf", "swirl", 12, Color("6ab04a"), Color("c878ff")], "caeneus": ["shard", "swirl", 9, Color("4ad0dc"), Color("ffffff")], "gilgamesh": ["star", "swirl", 9, Color("ffb43c"), Color("6a8aff")], "enkidu": ["sprout", "ground", 8, Color("9cc84a"), Color("e0884a")], "zephyrus": ["petal", "swirl", 12, Color("9cf6cc"), Color("ffc0dc")],
	"antinous": ["petal", "swirl", 10, Color("ff5a72"), Color("ffe08a")], "hermaphroditus": ["drop", "stream", 11, Color("5ab4ff"), Color("ffc8f0")], "ganymede": ["drop", "rain", 12, Color("ffc83c"), Color("fff6c0")], "tiresias": ["feather", "swirl", 9, Color("6ad69a"), Color("d0a0ff")], "asushunamir": ["drop", "volley", 9, Color("8ae8ff"), Color("ff9ade")],
}

## champion.key -> the same, for a gift that is a thing of its own
const OWN := {
	"hecate.q": ["key", "toss", 3, Color("ffd257"), Color("b06aff")], "baba_yaga.ex2": ["yarn", "roll", 1, Color("e0483a"), Color("ff8a6a")], "ra.ex2": ["ankh", "toss", 1, Color("ffd64a"), Color("fff2b0")],
	"morana.q": ["wreath", "toss", 1, Color("5cb04a"), Color("ff9ac0")], "tuer_shen.q": ["heart", "swirl", 9, Color("ff5a7d"), Color("ffe3e8")], "quetzalcoatl.m2": ["bone", "swirl", 8, Color("f4ead0"), Color("e0483a")],
	"horus.r": ["eye", "toss", 1, Color("ffd257"), Color("2a6ac0")], "pythia.ex1": ["eye", "toss", 1, Color("b8e08a"), Color("6a3a9a")], "pythia.q": ["leaf", "rain", 12, Color("8fc46a"), Color("e8d9a0")], "charon.q": ["lamp", "toss", 1, Color("6adcd0"), Color("5a4632")],
	"khepri.q": ["scarab", "toss", 1, Color("2a8ad6"), Color("ffc13d")], "hephaestus.m2": ["cog", "toss", 2, Color("e0a040"), Color("fff0c0")], "zurvan.ex2": ["hourglass", "toss", 1, Color("ffd98a"), Color("9a6a35")],
	"geshtinanna.ex2": ["jar", "toss", 1, Color("b8623a"), Color("a03068")], "arachne.q": ["ribbon", "swirl", 9, Color("f6f2ff"), Color("c9a2ff")], "persephone.q": ["petal", "rain", 16, Color("ff8fc4"), Color("ffd6e8")],
	"ganymede.ex2": ["jar", "toss", 1, Color("ffc83c"), Color("e0503c")], "tiresias.r": ["eye", "toss", 1, Color("8af0b8"), Color("a06ae0")], "asushunamir.ex2": ["jar", "toss", 1, Color("6ad0f0"), Color("ff72d2")], "ganymede.m2": ["drop", "stream", 11, Color("ffc83c"), Color("fff6c0")],
}
static func piece(what: String, c: Color, d: Color) -> Node3D:
	var n := Node3D.new(); var l := []   # shapes, or [size, colour, place] for a plain block
	match what:
		"petal": l = [Fx.cut("petal", Vector3(0.32, 0.13, 0.44), c), Fx.cut("leaf", Vector3(0.12, 0.18, 0.3), d, Vector3(0, 0, 0.06))]
		"leaf": l = [Fx.cut("leaf", Vector3(0.24, 0.1, 0.52), c), Fx.block(Vector3(0.035, 0.13, 0.5), d, Vector3(0, 0, 0.05), true)]
		"feather": l = [Fx.cut("feather", Vector3(0.26, 0.09, 0.84), c), Fx.block(Vector3(0.045, 0.12, 0.8), d, Vector3(0, 0, 0.1), true)]
		"drop": l = [Fx.drip(Vector3(0.24, 0.24, 0.44), c), Fx.ball(Vector3.ONE * 0.1, d, Vector3(0.03, 0.08, -0.1))]
		"flake": l = [Fx.ball(Vector3(0.17, 0.12, 0.17), d)]; for i in 3: var a := Fx.cut("leaf", Vector3(0.11, 0.08, 0.56), c); a.rotation.y = i * PI / 3; l.append(a)
		"flame": l = [Fx.drip(Vector3(0.36, 0.36, 0.62), c), Fx.drip(Vector3(0.2, 0.36, 0.36), d, Vector3(0, 0.03, -0.05))]
		"coin": l = [Fx.disc_of(0.32, 0.12, c), Fx.disc_of(0.2, 0.17, d)]
		"needle": l = [Fx.drip(Vector3(0.12, 0.12, -1.1), c), Fx.hoop(0.09, 0.05, d, Vector3(0, 0, 0.5))]
		"ribbon": l = [[Vector3(0.36, 0.3, 0.36), c, Vector3.ZERO], [Vector3(0.38, 0.08, 0.38), Color("d6574a"), Vector3.ZERO]]
		"sprout": l = [Fx.rod(Vector3(0.08, 0.6, 0.08), c.darkened(0.25), Vector3(0, 0.3, 0), true), Fx.cut("leaf", Vector3(0.2, 0.09, 0.44), c, Vector3(0.2, 0.42, 0)), Fx.cut("leaf", Vector3(0.2, 0.09, 0.44), c, Vector3(-0.2, 0.3, 0)), Fx.ball(Vector3.ONE * 0.24, d, Vector3(0, 0.66, 0))]; l[1].rotation = Vector3(0, -PI / 2, 0.4); l[2].rotation = Vector3(0, PI / 2, -0.4)
		"note": l = [Fx.ball(Vector3(0.3, 0.12, 0.23), c), Fx.block(Vector3(0.06, 0.08, 0.56), c, Vector3(0.12, 0, -0.26), true), Fx.cut("petal", Vector3(0.14, 0.1, 0.3), d, Vector3(0.2, 0, -0.44))]; l[2].rotation.y = 0.7
		"rock": l = [[Vector3(0.5, 0.44, 0.46), c, Vector3.ZERO], [Vector3(0.3, 0.12, 0.3), d, Vector3(0.04, 0.24, 0)]]
		"bolt": l = [[Vector3(0.1, 0.1, 0.42), c, Vector3(-0.08, 0, 0.3)], [Vector3(0.34, 0.1, 0.1), d, Vector3(0, 0, 0.08)], [Vector3(0.1, 0.1, 0.42), c, Vector3(0.1, 0, -0.14)]]
		"bone": l = [Fx.block(Vector3(0.12, 0.12, 0.6), c, Vector3.ZERO, true)]; for i in 4: l.append(Fx.ball(Vector3.ONE * 0.19, c if i < 2 else d, Vector3(0.08 * (i % 2 * 2 - 1), 0, 0.3 if i < 2 else -0.3)))
		"shard": l = [Fx.cut("blade", Vector3(0.24, 0.16, 0.7), c), Fx.cut("blade", Vector3(0.12, 0.2, 0.5), d, Vector3(0.03, 0, -0.02))]
		"cloud": l = [Fx.cumulus(Vector3(0.95, 0.85, 0.8), c.lerp(d, 0.35))]
		"star":
			for i in 5: var a := TAU * i / 5.0; var y := Fx.cut("leaf", Vector3(0.24, 0.12, 0.42), c, Vector3(sin(a), 0, -cos(a)) * 0.14); y.rotation.y = -a; l.append(y)
			l.append(Fx.ball(Vector3(0.2, 0.15, 0.2), d))
		"heart":
			for i in [-1, 1]: var h := Fx.ball(Vector3(0.24, 0.16, 0.42), c, Vector3(0.08 * i, 0, 0)); h.rotation.y = 0.65 * i; l.append(h)
			l.append(Fx.ball(Vector3(0.09, 0.08, 0.12), d, Vector3(-0.11, 0.06, -0.09)))
		"key": l = [Fx.hoop(0.17, 0.08, c, Vector3(0, 0, -0.26)), Fx.ball(Vector3.ONE * 0.13, d, Vector3(0, 0, -0.26)), Fx.limb([[0, 0, -0.1, 0.09, 0.09], [0, 0, 0.42, 0.09, 0.09]], c, true), Fx.block(Vector3(0.2, 0.08, 0.08), c, Vector3(0.12, 0, 0.36), true), Fx.block(Vector3(0.15, 0.08, 0.08), c, Vector3(0.1, 0, 0.2), true)]
		"yarn":
			l = [Fx.ball(Vector3.ONE * 0.5, c)]; for i in 4: var h := Fx.hoop(0.25, 0.05, d if i % 2 else c.darkened(0.15)); h.rotation = Vector3(i * 0.8, 0, i * 1.1 + 0.4); l.append(h)
		"ankh": l = [Fx.hoop(0.18, 0.1, c, Vector3(0, 0, -0.27)), Fx.limb([[0, 0, -0.08, 0.12, 0.1], [0, 0, 0.45, 0.17, 0.1]], c, true), Fx.limb([[-0.3, 0, 0, 0.15, 0.1], [0, 0, 0, 0.1, 0.1], [0.3, 0, 0, 0.15, 0.1]], c, true), Fx.ball(Vector3.ONE * 0.13, d)]
		"wreath":
			l = [Fx.hoop(0.34, 0.09, c.darkened(0.2))]
			for i in 12:
				var a := TAU * i / 12.0; var at := Vector3(sin(a), 0, cos(a)) * 0.35
				if i % 3: var y := Fx.cut("leaf", Vector3(0.14, 0.08, 0.28), c, at); y.rotation.y = a + 0.7 * (i % 3 * 2 - 3); l.append(y)
				else: l.append(Fx.ball(Vector3(0.17, 0.13, 0.17), d, at + Vector3(0, 0.04, 0)))
		"eye": l = [Fx.cut("leaf", Vector3(0.5, 0.12, 0.95), c), Fx.cut("leaf", Vector3(0.36, 0.16, 0.74), Color.WHITE), Fx.ball(Vector3(0.28, 0.24, 0.28), d), Fx.ball(Vector3(0.12, 0.28, 0.12), Color("101018"))]
		"lamp": l = [Fx.ball(Vector3(0.36, 0.42, 0.36), c), Fx.hoop(0.17, 0.07, d, Vector3(0, 0.17, 0)), Fx.hoop(0.17, 0.07, d, Vector3(0, -0.17, 0)), Fx.hoop(0.09, 0.05, d, Vector3(0, 0.3, 0))]; l[3].rotation.x = PI / 2
		"scarab": l = [Fx.ball(Vector3(0.46, 0.26, 0.56), c), Fx.ball(Vector3(0.3, 0.2, 0.22), d, Vector3(0, 0, -0.32)), Fx.block(Vector3(0.04, 0.05, 0.46), d, Vector3(0, 0.12, 0.05), true)]; for i in 6: l.append(Fx.limb([[0, 0, 0, 0.06, 0.06], [0.34 * (i % 2 * 2 - 1), -0.04, (i / 2 - 1) * 0.24, 0.06, 0.06]], d.darkened(0.3), true))
		"cog": l = [Fx.hoop(0.24, 0.13, c), Fx.ball(Vector3.ONE * 0.16, d)]; for i in 8: var a := TAU * i / 8.0; var y := Fx.block(Vector3(0.12, 0.12, 0.14), c, Vector3(sin(a), 0, cos(a)) * 0.35, true); y.rotation.y = a; l.append(y)
		"hourglass": l = [Fx.disc_of(0.24, 0.09, d, Vector3(0, 0.33, 0)), Fx.disc_of(0.24, 0.09, d, Vector3(0, -0.33, 0)), Fx.ball(Vector3(0.36, 0.34, 0.36), c, Vector3(0, 0.15, 0)), Fx.ball(Vector3(0.36, 0.34, 0.36), c, Vector3(0, -0.15, 0))]
		"jar": l = [Fx.ball(Vector3(0.46, 0.5, 0.46), c), Fx.hoop(0.14, 0.09, c.lightened(0.15), Vector3(0, 0.28, 0)), Fx.disc_of(0.13, 0.06, d, Vector3(0, 0.29, 0)), Fx.hoop(0.23, 0.05, d, Vector3(0, 0.05, 0))]
		"sun":
			l = [Fx.disc_of(0.3, 0.2, c), Fx.disc_of(0.19, 0.26, d)]; for i in 8: var a := TAU * i / 8.0; l.append(Fx.cut("leaf", Vector3(0.16, 0.1, 0.26), d, Vector3(sin(a), 0, -cos(a)) * 0.45)); l[-1].rotation.y = -a
			n = Node3D.new(); var up := Node3D.new(); up.rotation.x = PI / 2; n.add_child(up); for b: MeshInstance3D in l: b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; up.add_child(b)
			return Fx.passing(n)
	for x in l: var b: MeshInstance3D = x if x is MeshInstance3D else Fx.block(x[0], x[1], x[2], true); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(b)
	return Fx.passing(n)

static func send(m: Node3D, hero: String, from: Vector3, to: Vector3, mends := true, slot := "") -> void:
	if Fx.off: return
	var o: Array = OWN.get(hero + "." + slot, OF.get(hero, ["drop", "swirl", 12, Gait.WAKE.get(hero, [GREEN])[0].lightened(0.12), GREEN])); var how: String = o[1]; var c: Color = o[3]
	var far := from.distance_to(to); var ahead := (to - from) / maxf(far, 0.01); var side := ahead.cross(Vector3.UP).normalized(); var yaw := atan2(ahead.x, ahead.z)
	var secs: float = clampf(far * 0.045, 0.2, 0.38) * {"toss": 1.35, "roll": 1.2, "stitch": 1.1}.get(how, 1.0); var n: int = o[2]
	for i in n:
		var p := piece(o[0], c, o[4]); m.add_child(p); p.position = from; p.visible = false; var t := p.create_tween(); var one := i % 2 * 2 - 1; var part := float(i) / maxf(n - 1, 1.0)
		var wait := 0.0; var go: Callable; var last := secs
		match how:
			"swirl":   # loosely round one another, tumbling
				wait = i * 0.013; var bow := side * (0.55 * one * (0.4 + 0.16 * (i % 5))) + Vector3.UP * (0.5 + 0.12 * (i % 3))
				go = func(k: float): p.position = from.lerp(to, k) + bow * sin(k * PI); p.rotation = Vector3(k * 5.0, k * 7.0 + i, k * 3.0)
			"volley":  # side by side, points first, closing in on the friend
				wait = absf(part - 0.5) * 0.12; var bow := side * (part - 0.5) * 2.6 + Vector3.UP * 0.3
				go = func(k: float): p.position = from.lerp(to, k) + bow * sin(k * PI); p.rotation = Vector3(0, yaw - (part - 0.5) * cos(k * PI) * 1.2, 0)
			"rain":    # it comes down on them out of nowhere, turning
				last = 0.34; wait = secs * 0.35 + i * 0.022; var at := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.25 + 0.11 * (i % 6))
				go = func(k: float): p.position = to + at * (1.6 - k * 0.6) + Vector3(sin(k * 7.0 + i) * 0.15, 2.3 * (1.0 - k) - 0.5 * k, 0); p.rotation = Vector3(sin(k * 6.0 + i) * 0.7, i + k * 3.0, 0)
			"toss":    # up high, over and over, and caught
				wait = i * 0.07; p.scale = Vector3.ONE * (1.6 if n < 3 else 1.1)
				go = func(k: float): p.position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * (1.6 + i * 0.3) + side * (i - (n - 1) * 0.5) * 0.5 * sin(k * PI); p.rotation = Vector3(k * 14.0, yaw, 0)
			"roll":    # along the ground in front of a beetle
				p.scale = Vector3.ONE * 1.5; go = func(k: float): p.position = from.lerp(to, k) + Vector3.DOWN * 0.45 * (1.0 - k); p.rotation = Vector3(0, yaw + PI * 0.5, 0); p.rotate_object_local(Vector3.BACK, k * 9.0)
			"twin":    # two of them, round and round each other, each with a tail
				wait = (i / 2) * 0.028; p.scale = Vector3.ONE * (1.25 - 0.2 * (i / 2)); var turn := 0.0 if i % 2 else PI
				go = func(k: float): p.position = from.lerp(to, k) + (side * cos(k * 9.0 + turn) + Vector3.UP * sin(k * 9.0 + turn)) * 0.55 * sin(k * PI); p.rotation.y = k * 9.0
			"stream":  # poured, one close behind another
				wait = i * 0.018; var off := side * 0.12 * one
				go = func(k: float): p.position = from.lerp(to, k) + off + Vector3.UP * (sin(k * PI) * 0.8); p.look_at_from_position(p.position, p.position + ahead + Vector3.UP * cos(k * PI) * 0.7 + Vector3(0.001, 0, 0))
			"wave":    # in a line that goes up and down, like a stave being sung
				wait = i * 0.035; go = func(k: float): p.position = from.lerp(to, k) + side * sin(k * 8.0 + i * 0.4) * 0.5; p.rotation = Vector3(0.5, sin(k * 8.0) * 0.4, 0)
			"ground":  # it comes up along the way, one after another, until it is under their feet
				var foot := from.lerp(to, 0.12 + part * 0.88) + Vector3(0, -1.05, 0) + side * one * 0.22; wait = part * secs; last = 0.42
				go = func(k: float): p.position = foot; p.rotation.y = i * 1.7; p.scale = Vector3.ONE * (0.6 + 0.6 * part) * (sin(minf(k * 2.4, 1.0) * PI * 0.62) / 0.93 if k < 0.75 else (1.0 - k) * 4.0)
			"stitch":  # in and out, drawing a thread that then pulls tight
				var was := [from]; go = func(k: float):
					var now := from.lerp(to, k) + side * sin(k * PI * 4.0) * 0.6 * (1.0 - k * 0.5); if now.distance_to(was[0]) < 0.02: return
					p.look_at_from_position(now, now + (was[0] - now) + Vector3(0.001, 0, 0)); Fx.beam(m, was[0], now, c, 0.09 if o[0] == "needle" else 0.2, 0.22); was[0] = now
		if wait > 0.0: t.tween_interval(wait)
		t.tween_callback(p.show); t.tween_method(go, 0.0, 1.0, last).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if how == "rain" else Tween.EASE_IN_OUT)
		if n == 1 and how in ["toss", "roll"]:   # one thing: held up over them for a moment, flat to the camera, so that you see what it was
			t.tween_callback(func(): p.basis = Basis(Vector3.RIGHT, -0.5 if o[0] in ["jar", "lamp", "hourglass", "sun"] else 0.95) * Basis(Vector3.UP, PI / 2 if o[0] == "eye" else 0.0)); t.tween_method(func(k: float): p.position = to + Vector3.UP * (1.5 + 0.35 * k); p.scale = Vector3.ONE * (1.5 + 0.5 * sin(minf(k * 3.0, 1.0) * PI)) * minf(1.0, (1.0 - k) * 5.0 + 0.01), 0.0, 1.0, 0.6)
		t.tween_callback(p.queue_free)
	var lands := GREEN if mends else GUARD; var late := m.create_tween(); late.tween_interval(secs); late.tween_callback(func(): Fx.burst(m, to, lands, 12, 3.2, 0.14); Fx.burst(m, to, c, 6, 2.6, 0.14); Fx.ring(m, to + Vector3.DOWN * 1.0, 1.25, lands))
