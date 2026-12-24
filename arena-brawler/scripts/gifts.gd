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
}

static func piece(what: String, c: Color, d: Color) -> Node3D:
	var n := Node3D.new(); var l := []   # size, colour, place, turn
	match what:
		"petal": l = [[Vector3(0.34, 0.05, 0.24), c, Vector3.ZERO], [Vector3(0.16, 0.06, 0.16), d, Vector3(-0.12, 0, 0)]]
		"leaf": l = [[Vector3(0.44, 0.05, 0.16), c, Vector3.ZERO], [Vector3(0.44, 0.06, 0.04), d, Vector3.ZERO]]
		"feather": l = [[Vector3(0.18, 0.05, 0.72), c, Vector3.ZERO], [Vector3(0.05, 0.07, 0.92), d, Vector3(0, 0, -0.08)]]
		"drop": l = [[Vector3(0.2, 0.2, 0.34), c, Vector3.ZERO], [Vector3(0.1, 0.1, 0.12), d, Vector3(0, 0.08, 0.14)]]
		"flake": l = [[Vector3(0.46, 0.06, 0.08), c, Vector3.ZERO], [Vector3(0.08, 0.06, 0.46), c, Vector3.ZERO], [Vector3(0.18, 0.09, 0.18), d, Vector3.ZERO]]
		"flame": l = [[Vector3(0.3, 0.3, 0.3), c, Vector3.ZERO], [Vector3(0.16, 0.34, 0.16), d, Vector3(0, 0.12, 0)]]
		"coin": l = [[Vector3(0.62, 0.12, 0.38), c, Vector3.ZERO], [Vector3(0.38, 0.12, 0.62), c, Vector3.ZERO], [Vector3(0.24, 0.16, 0.24), d, Vector3.ZERO]]
		"needle": l = [[Vector3(0.09, 0.09, 1.0), c, Vector3.ZERO], [Vector3(0.18, 0.1, 0.18), d, Vector3(0, 0, -0.5)]]
		"ribbon": l = [[Vector3(0.36, 0.3, 0.36), c, Vector3.ZERO], [Vector3(0.38, 0.08, 0.38), Color("d6574a"), Vector3.ZERO]]
		"sprout": l = [[Vector3(0.09, 0.6, 0.09), c.darkened(0.25), Vector3(0, 0.3, 0)], [Vector3(0.36, 0.07, 0.16), c, Vector3(0.18, 0.42, 0)], [Vector3(0.36, 0.07, 0.16), c, Vector3(-0.18, 0.3, 0)], [Vector3(0.2, 0.2, 0.2), d, Vector3(0, 0.66, 0)]]
		"note": l = [[Vector3(0.26, 0.09, 0.2), c, Vector3.ZERO], [Vector3(0.07, 0.09, 0.56), c, Vector3(0.11, 0, -0.26)], [Vector3(0.24, 0.09, 0.09), d, Vector3(0.2, 0, -0.5)]]
		"rock": l = [[Vector3(0.5, 0.44, 0.46), c, Vector3.ZERO], [Vector3(0.3, 0.12, 0.3), d, Vector3(0.04, 0.24, 0)]]
		"bolt": l = [[Vector3(0.1, 0.1, 0.42), c, Vector3(-0.08, 0, 0.3)], [Vector3(0.34, 0.1, 0.1), d, Vector3(0, 0, 0.08)], [Vector3(0.1, 0.1, 0.42), c, Vector3(0.1, 0, -0.14)]]
		"bone": l = [[Vector3(0.12, 0.12, 0.6), c, Vector3.ZERO], [Vector3(0.3, 0.14, 0.14), c, Vector3(0, 0, 0.3)], [Vector3(0.3, 0.14, 0.14), d, Vector3(0, 0, -0.3)]]
		"shard": l = [[Vector3(0.2, 0.12, 0.44), c, Vector3(0, 0, -0.12)], [Vector3(0.1, 0.1, 0.4), d, Vector3(0, 0, 0.26)]]
		"cloud": l = [[Vector3(0.6, 0.34, 0.44), c, Vector3.ZERO], [Vector3(0.36, 0.34, 0.36), d, Vector3(0.16, 0.2, 0)]]
		"star": l = [[Vector3(0.52, 0.09, 0.12), c, Vector3.ZERO], [Vector3(0.12, 0.09, 0.52), c, Vector3.ZERO], [Vector3(0.22, 0.12, 0.22), d, Vector3.ZERO]]
		"heart": l = [[Vector3(0.2, 0.12, 0.2), c, Vector3(-0.12, 0, -0.1)], [Vector3(0.2, 0.12, 0.2), c, Vector3(0.12, 0, -0.1)], [Vector3(0.42, 0.12, 0.14), c, Vector3(0, 0, 0.04)], [Vector3(0.2, 0.12, 0.14), d, Vector3(0, 0, 0.17)]]
		"sun":
			l = [[Vector3(0.56, 0.56, 0.2), c, Vector3.ZERO], [Vector3(0.36, 0.36, 0.24), d, Vector3.ZERO]]
			for i in 8: l.append([Vector3(0.12, 0.12, 0.12), d, Vector3(cos(i * PI / 4), sin(i * PI / 4), 0) * 0.5])
	for x in l: var b := Fx.block(x[0], x[1], x[2], true); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(b)
	return n

static func send(m: Node3D, hero: String, from: Vector3, to: Vector3, mends := true) -> void:
	if Fx.off: return
	var o: Array = OF.get(hero, ["drop", "swirl", 12, Gait.WAKE.get(hero, [GREEN])[0].lightened(0.12), GREEN]); var how: String = o[1]; var c: Color = o[3]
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
				wait = i * 0.07; p.scale = Vector3.ONE * (1.35 if n == 1 else 1.0)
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
		t.tween_callback(p.show); t.tween_method(go, 0.0, 1.0, last).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if how == "rain" else Tween.EASE_IN_OUT); t.tween_callback(p.queue_free)
	var lands := GREEN if mends else GUARD; var late := m.create_tween(); late.tween_interval(secs); late.tween_callback(func(): Fx.burst(m, to, lands, 12, 3.2, 0.14); Fx.burst(m, to, c, 6, 2.6, 0.14); Fx.ring(m, to + Vector3.DOWN * 1.0, 1.25, lands))
