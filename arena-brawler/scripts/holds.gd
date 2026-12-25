class_name Holds
## What comes out of the ground, or down on it, to keep somebody where they are: vines, the hands of the dead, a serpent, a net of bronze wire.
const SECS := {"roots": 1.1, "hands": 0.55, "coils": 1.3, "net": 1.3, "frost": 0.9, "brick": 0.75, "inksplash": 0.5, "thunderwall": 0.45, "heat": 0.4, "whirl": 0.65, "molten": 0.9, "omen": 0.55, "oldskin": 0.7, "shards": 0.4, "trick": 0.45, "steam": 0.35, "etna": 0.3, "drumfall": 0.3, "whetstone": 0.7, "goldapple": 1.4, "winter": 0.9, "blackfrost": 0.9}   # how long it stands there
static var made := {}     # built once for every size, then copied
static func land(m: Node3D, at: Vector3, r: float, what: String) -> void:
	if Fx.off: return
	var key := "%s%.1f" % [what, r]
	if not made.has(key) or not is_instance_valid(made[key]): made[key] = _build(what, r)
	var o: Node3D = made[key].duplicate(); m.add_child(o); o.position = at; var t := o.create_tween()
	match what:
		"net":      # it drops, flat and wide, and settles over whoever is there
			o.position.y = 3.6; o.scale = Vector3(1.15, 0.3, 1.15); t.tween_property(o, "position:y", at.y, 0.13).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(o, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			Fx.ring(m, at, r, Color(1, 0.8, 0.4))
		"coils":    # round it goes, and tighter
			o.scale = Vector3(1.25, 0.1, 1.25); o.rotation.y = -1.6; t.tween_property(o, "scale", Vector3.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(o, "rotation:y", 0.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			Fx.ring(m, at, r, Color(0.55, 0.85, 0.4))
		"hands":    # up at the edge, and in towards the middle
			for h: Node3D in o.get_children():
				var far := h.position; h.position = far * 1.05 + Vector3.DOWN * 1.8; var u := h.create_tween(); u.tween_property(h, "position", far, 0.12).set_ease(Tween.EASE_OUT); u.tween_property(h, "position", far * 0.5, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			t.tween_interval(0.15); Fx.ring(m, at, r, Color(0.25, 0.75, 0.72)); Fx.quake(m, at, r * 0.8, Color(0.2, 0.24, 0.3))
		"brick":    # it drops, and it does not bounce
			o.position.y = 6.0; o.rotation.y = 0.35; t.tween_property(o, "position:y", at.y, 0.12).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(o, "scale", Vector3(1.12, 0.78, 1.12), 0.06); t.tween_property(o, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			Fx.quake(m, at, r, Color(0.6, 0.56, 0.5)); Fx.burst(m, at + Vector3.UP * 0.3, Color(1, 0.85, 0.4), 16, 6.0, 0.16)
		"inksplash":
			o.scale = Vector3(0.3, 0.05, 0.3); t.tween_property(o, "scale", Vector3(1, 1.15, 1), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(o, "scale", Vector3(1.08, 0.12, 1.08), 0.4).set_ease(Tween.EASE_IN)
			Fx.blot(m, at + Vector3.UP * 0.04, r, Color(0.13, 0.12, 0.36), 1.6); Fx.burst(m, at + Vector3.UP * 0.4, Color(0.12, 0.12, 0.3), 16, 6.0, 0.16)
		"thunderwall":
			o.scale = Vector3(1, 0.05, 1); t.tween_property(o, "scale", Vector3.ONE, 0.09).set_ease(Tween.EASE_OUT); Fx.zap(m, at + Vector3.UP * 6.0, at); Fx.burst(m, at + Vector3.UP * 0.4, Color(0.9, 0.7, 0.4), 8, 5.0, 0.16)
		"heat":     # the sun itself, low over them
			o.position.y = 3.2; t.tween_property(o, "position:y", at.y, 0.16).set_ease(Tween.EASE_IN); t.parallel().tween_property(o, "rotation:y", 1.6, 0.9); Fx.ring(m, at, r, Color(1, 0.8, 0.3)); Fx.burst(m, at + Vector3.UP * 0.4, Color(1, 0.7, 0.2), 14, 5.0, 0.16)
		"whirl":
			o.scale = Vector3(0.4, 0.1, 0.4); t.tween_property(o, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(o, "rotation:y", -14.0, 1.2)
		"molten":
			o.scale = Vector3(0.3, 0.6, 0.3); t.tween_property(o, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.burst(m, at + Vector3.UP * 0.4, Color(1, 0.6, 0.15), 18, 6.5, 0.16)
		"omen":     # it opens, it looks at them, it shuts
			o.scale = Vector3(1, 0.05, 1); t.tween_property(o, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.ring(m, at, r, Color(0.6, 0.35, 0.9))
		"oldskin":  # the empty skin splits, and what was in it comes out
			t.tween_property(o, "scale", Vector3(1.06, 0.75, 1.06), 0.12).set_ease(Tween.EASE_OUT); Fx.burst(m, at + Vector3.UP * 0.4, Color(0.7, 0.95, 0.35), 18, 6.0, 0.16); Fx.ring(m, at, r, Color(0.7, 0.95, 0.35))
		"shards", "trick":   # whoever stood here was never here
			for h: Node3D in o.get_children(): var far := h.position; h.position = Vector3(far.x * 0.15, far.y, far.z * 0.15); h.create_tween().tween_property(h, "position", far, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			t.tween_interval(0.12); Fx.ring(m, at, r, Color(0.8, 0.78, 0.72) if what == "shards" else Color(0.6, 0.95, 0.35)); Fx.puff(m, at, r * 0.7, Color(0.75, 0.72, 0.66) if what == "shards" else Color(0.45, 0.75, 0.35), 5)
		"steam":
			o.scale = Vector3(0.5, 0.1, 0.5); t.tween_property(o, "scale", Vector3(1, 1.2, 1), 0.16).set_ease(Tween.EASE_OUT); 
			for k in 4: Fx.puff(m, at + Vector3.UP * (0.2 + 0.75 * k), r * (0.95 - 0.13 * k), Color(0.95, 0.97, 1), 8 - k)
			Fx.ring(m, at, r, Color(0.95, 0.97, 1))
		"etna", "drumfall", "whetstone":   # down it comes
			o.position.y = 6.5; t.tween_property(o, "position:y", at.y, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(o, "scale", Vector3(1.15, 0.8, 1.15), 0.05); t.tween_property(o, "scale", Vector3.ONE, 0.1)
			if what != "etna": Fx.zap(m, at + Vector3.UP * 7.0, at)
			Fx.quake(m, at, r, Color(1, 0.55, 0.2) if what == "etna" else (Color(1, 0.85, 0.4) if what == "drumfall" else Color(0.6, 0.62, 0.68))); Fx.burst(m, at + Vector3.UP * 0.3, Color(1, 0.6, 0.2) if what == "etna" else Color(0.8, 0.9, 1), 12, 6.0, 0.16)
		"goldapple":   # it bounces once, and lies there shining
			o.position.y = 1.4; t.tween_property(o, "position:y", at.y, 0.14).set_ease(Tween.EASE_IN); t.tween_property(o, "position:y", at.y + 0.7, 0.14).set_ease(Tween.EASE_OUT); t.tween_property(o, "position:y", at.y, 0.14).set_ease(Tween.EASE_IN); t.parallel().tween_property(o, "rotation:y", 1.2, 0.5); Fx.ring(m, at, r, Color(1, 0.82, 0.3)); Fx.burst(m, at + Vector3.UP * 0.5, Color(1, 0.88, 0.45), 14, 4.5, 0.16)
		_:          # they shoot up one after the other, and curl over
			for i in o.get_child_count():
				var h: Node3D = o.get_child(i); h.scale = Vector3(1.6, 0.02, 1.6); var u := h.create_tween(); u.tween_interval(0.02 * (i % 4)); u.tween_property(h, "scale", Vector3.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if what in ["frost", "winter", "blackfrost"]: var c := Color(0.55, 0.5, 0.75) if what == "blackfrost" else Color(0.75, 0.92, 1); Fx.ring(m, at, r, c); Fx.burst(m, at + Vector3.UP * 0.4, c.lightened(0.4), 14, 6.0, 0.14)
			else: Fx.petals(m, at, Color(0.5, 0.75, 0.4), 12)
	t.tween_interval(SECS[what]); t.tween_property(o, "position:y", at.y - 2.2, 0.32).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(o.queue_free)
static func _build(what: String, r: float) -> Node3D:
	var o := Node3D.new()
	match what:
		"net":
			var gold := Color(0.95, 0.72, 0.32)
			for way in 2: for i in 7:
				var x := (i - 3) / 3.5; var half := sqrt(1.0 - x * x); var line := []
				for k in 7: var z := (k - 3) / 3.0 * half; var y := 0.12 + 0.95 * pow(1.0 - minf(1.0, x * x + z * z), 0.8); line.append([x * r, y, z * r, 0.1, 0.1] if way == 0 else [z * r, y, x * r, 0.1, 0.1])
				o.add_child(Fx.limb(line, gold, true))
			for i in 12: var a := TAU * i / 12.0; o.add_child(Fx.ball(Vector3.ONE * 0.3, Color(0.62, 0.44, 0.24), Vector3(cos(a) * r * 0.97, 0.14, sin(a) * r * 0.97), false))
		"coils":
			var line := []; var n := 30
			for k in n + 1:
				var q := float(k) / n; var a := q * TAU * 1.45; var fat := 0.22 + 0.6 * minf(1.0, q * 2.6) - 0.2 * smoothstep(0.85, 1.0, q); line.append([cos(a) * r * (0.78 - 0.1 * q), 0.3 + 0.75 * smoothstep(0.62, 1.0, q), sin(a) * r * (0.78 - 0.1 * q), fat, fat])
			o.add_child(Fx.limb(line, Color(0.2, 0.42, 0.2), false, true))
			for k in range(3, n - 1, 2): var p: Array = line[k]; o.add_child(Fx.ball(Vector3(p[3] * 0.5, 0.14, p[3] * 0.5), Color(0.62, 0.6, 0.2), Vector3(p[0], p[1] + p[4] * 0.47, p[2]), false))
			var e: Array = line[n]; var head := Node3D.new(); o.add_child(head); head.position = Vector3(e[0], e[1] + 0.1, e[2]); head.rotation.y = -1.45 * TAU + PI   # nose along its own body
			head.add_child(Fx.ball(Vector3(0.8, 0.55, 1.05), Color(0.24, 0.48, 0.22), Vector3(0, 0, -0.25), false)); for s in [-1, 1]: head.add_child(Fx.ball(Vector3.ONE * 0.19, Color(1, 0.85, 0.2), Vector3(0.25 * s, 0.2, -0.42)))
			head.add_child(Fx.rod(Vector3(0.07, 0.06, 0.6), Color(0.9, 0.2, 0.25), Vector3(0, -0.05, -0.9), true))
		"winter":   # her flowers, caught in the ice
			var n := clampi(int(r * 3.4), 3, 8)
			for i in n:
				var q := sqrt((i + 0.3) / n); var a := i * 2.4; var h := Node3D.new(); o.add_child(h); h.position = Vector3(cos(a), 0, sin(a)) * r * 0.8 * q; var z := lerpf(1.0, 0.72, q) * clampf(r / 1.2, 0.6, 1.15)
				h.add_child(Fx.rod(Vector3(0.09, 1.0 * z, 0.09), Color(0.4, 0.62, 0.55), Vector3(0, 0.45 * z, 0))); h.add_child(Fx.ball(Vector3(0.22, 0.16, 0.22) * z, Color(0.8, 0.9, 1), Vector3(0, 1.08 * z, 0)))
				for k in 5: var w := TAU * k / 5.0; var f := Fx.cut("leaf", Vector3(0.28, 0.1, 0.4) * z, Color(0.74, 0.8, 1) if i % 2 else Color(0.9, 0.72, 0.9), Vector3(cos(w) * 0.26 * z, 0.95 * z, sin(w) * 0.26 * z), false); f.rotation.y = -w + PI / 2; h.add_child(f)
				for k in 3: var w := TAU * k / 3.0 + i; var y := Fx.cone(Vector3(0.42, 1.55 - 0.25 * k, 0.42) * z, Color(0.6, 0.84, 1).lightened(0.15 * k), Vector3(cos(w) * 0.42, 0.6, sin(w) * 0.42) * z, k == 0); y.rotation = Vector3(0.35 * sin(w), 0, -0.35 * cos(w)); h.add_child(y)
		"blackfrost":   # dead stalks, bent over, in black ice
			o.add_child(Fx.disc_of(r * 0.85, 0.07, Color(0.16, 0.16, 0.26), Vector3(0, 0.04, 0), false))
			for i in 11:
				var q := sqrt((i + 0.4) / 11.0); var a := i * 2.4; var h := Node3D.new(); o.add_child(h); h.position = Vector3(cos(a), 0, sin(a)) * r * 0.82 * q; h.rotation.y = i * 1.9
				if i % 2: h.add_child(Fx.limb([[0, 0, 0, 0.14, 0.14], [0.05, 0.7, 0, 0.11, 0.11], [0.3, 1.0, 0, 0.09, 0.09], [0.55, 0.72, 0, 0.12, 0.08]], Color(0.42, 0.36, 0.28))); h.add_child(Fx.drip(Vector3(0.16, 0.14, 0.34), Color(0.55, 0.45, 0.3), Vector3(0.58, 0.62, 0), false))
				else: h.add_child(Fx.cone(Vector3(0.42, 1.2 - 0.05 * i, 0.42), Color(0.22, 0.22, 0.36), Vector3(0, 0.5, 0))); h.add_child(Fx.cone(Vector3(0.15, 1.0 - 0.05 * i, 0.15), Color(0.72, 0.7, 0.98), Vector3(-0.1, 0.45, -0.15), true))
		"frost":    # blades of ice, leaning outwards, the tallest in the middle
			var n := clampi(int(r * 5.0), 4, 11)
			for i in n:
				var q := sqrt((i + 0.3) / n); var a := i * 2.4; var h := Node3D.new(); o.add_child(h); h.position = Vector3(cos(a), 0, sin(a)) * r * 0.85 * q; h.rotation = Vector3(sin(a) * 0.5 * q, 0, -cos(a) * 0.5 * q); var tall := lerpf(1.7, 0.8, q) * clampf(r / 1.6, 0.55, 1.15)
				h.add_child(Fx.cone(Vector3(0.46, tall, 0.46), Color(0.55, 0.8, 0.98), Vector3(0, tall * 0.5 - 0.1, 0))); h.add_child(Fx.cone(Vector3(0.2, tall * 0.8, 0.2), Color(0.92, 0.98, 1), Vector3(-0.1, tall * 0.42, -0.14), true))
		"brick":
			var g := Color(1, 0.76, 0.24)   # cast gold: wide foot, narrower top, raised rim and a red seal
			o.add_child(Fx.block(Vector3(r * 1.5, 0.42, r * 0.95), g.darkened(0.22), Vector3(0, 0.2, 0))); o.add_child(Fx.block(Vector3(r * 1.3, 0.6, r * 0.78), g, Vector3(0, 0.55, 0)))
			for s in [-1, 1]: o.add_child(Fx.limb([[-r * 0.56, 0.87, r * 0.32 * s, 0.1, 0.1], [r * 0.56, 0.87, r * 0.32 * s, 0.1, 0.1]], Color(1, 0.93, 0.6), true)); o.add_child(Fx.limb([[r * 0.56 * s, 0.87, -r * 0.32, 0.1, 0.1], [r * 0.56 * s, 0.87, r * 0.32, 0.1, 0.1]], Color(1, 0.93, 0.6), true))
			o.add_child(Fx.disc_of(r * 0.24, 0.1, Color(0.8, 0.16, 0.12), Vector3(0, 0.88, 0), false)); o.add_child(Fx.hoop(r * 0.14, 0.05, Color(1, 0.9, 0.55), Vector3(0, 0.94, 0)))
		"inksplash":
			var c := Color(0.13, 0.12, 0.36)
			for i in 11: var a := TAU * i / 11.0; var q := 0.8 + 0.35 * (i % 3) * 0.5; var d := Vector3(cos(a), 0, sin(a)); o.add_child(Fx.limb([[d.x * r * 0.4, 0, d.z * r * 0.4, 0.34, 0.2], [d.x * r * 0.6, 0.55 * q, d.z * r * 0.6, 0.2, 0.2], [d.x * r * 0.82, 0.86 * q, d.z * r * 0.82, 0.12, 0.12], [d.x * r * 1.0, 0.82 * q, d.z * r * 1.0, 0.05, 0.05]], c.lightened(0.09 * (i % 2)), true)); o.add_child(Fx.ball(Vector3.ONE * (0.16 + 0.05 * (i % 3)), c.lightened(0.15), Vector3(d.x * r * 1.08, 0.7 * q, d.z * r * 1.08), true))
		"thunderwall":
			for k in 2: var b := Fx.cut("bolt", Vector3(0.8, 0.16, 2.6), Color(1, 0.93, 0.5) if k else Color(0.75, 0.6, 1), Vector3(0.24 * (k * 2 - 1), 1.3, 0.12 * k)); b.rotation = Vector3(PI / 2, 0.5 * k, 0); o.add_child(b)
			for i in 4: var a := TAU * i / 4.0; o.add_child(Fx.ball(Vector3(1.0, 0.7, 0.9), Color(0.86, 0.66, 0.38).darkened(0.1 * (i % 2)), Vector3(cos(a) * r * 0.5, 0.25, sin(a) * r * 0.5), false))
		"heat":
			var s := Gifts.piece("sun", Color(1, 0.72, 0.2), Color(1, 0.93, 0.55)); s.rotation.x = -PI / 2; s.position.y = 1.9; s.scale = Vector3.ONE * r * 0.95; o.add_child(s)
			for i in 9: var a := TAU * i / 9.0; var y := Fx.cone(Vector3(0.16, 1.7, 0.16), Color(1, 0.86, 0.4), Vector3(cos(a) * r * 0.8, 0.85, sin(a) * r * 0.8), true); y.rotation = Vector3(-0.25 * sin(a), 0, 0.25 * cos(a)); o.add_child(y)
		"whirl":
			for k in 4:
				var line := []; for q in 13: var a := TAU * k / 4.0 + q * 0.42; var w := r * (0.25 + 0.06 * q); line.append([cos(a) * w, 0.1 + 0.2 * q, sin(a) * w, 0.08 + 0.16 * sin(PI * q / 12.0), 0.08 + 0.2 * sin(PI * q / 12.0)])
				o.add_child(Fx.limb(line, Color(0.82, 1, 0.94) if k % 2 else Color(0.4, 0.88, 0.72), true))
			for i in 7: var a := i * 2.4; var f := Fx.cut("feather", Vector3(0.26, 0.08, 0.8), [Color("2fd08a"), Color("f04a4a"), Color("38b8d8")][i % 3], Vector3(cos(a) * r * (0.5 + 0.06 * i), 0.4 + 0.3 * i, sin(a) * r * (0.5 + 0.06 * i))); f.rotation = Vector3(0.4, -a, 0.3); o.add_child(f)
		"molten":
			for i in 9:   # one pool out of many, so its edge runs every way
				var a := i * 2.4; var q := 0.0 if i == 0 else 0.42 + 0.14 * (i % 4); var at_ := Vector3(cos(a) * r * q, 0.04, sin(a) * r * q); var w := r * (0.6 if i == 0 else 0.42 - 0.085 * (i % 4))
				o.add_child(Fx.disc_of(w, 0.08, Color(0.95, 0.34, 0.06), at_)); if i % 4 < 2: o.add_child(Fx.disc_of(w * 0.7, 0.1, Color(1, 0.72, 0.2), at_ * 0.92 + Vector3.UP * 0.03))
			for i in 8: var a := i * 2.4 + 0.6; var q := 0.28 + 0.07 * i; o.add_child(Fx.chip(Vector3(0.62 - 0.03 * i, 0.32, 0.5), Color(0.25, 0.15, 0.14), Vector3(cos(a) * r * q, 0.12, sin(a) * r * q), i))
			for i in 7: var a := TAU * i / 7.0; var d := Fx.drip(Vector3(0.24, 0.24, 0.62), Color(1, 0.6, 0.15), Vector3(cos(a) * r * 0.8, 0.55, sin(a) * r * 0.8)); d.rotation.x = PI / 2; o.add_child(d)
		"omen":
			var e := Gifts.piece("eye", Color(0.62, 0.9, 0.5), Color(0.45, 0.2, 0.75)); e.basis = Basis(Vector3.RIGHT, 0.95) * Basis(Vector3.UP, PI / 2); e.basis = e.basis.scaled(Vector3.ONE * r * 1.45); e.position.y = 2.7; o.add_child(e)
			for i in 10: var a := TAU * i / 10.0; var l := Fx.cut("leaf", Vector3(0.24, 0.08, 0.56), Color(0.42, 0.62, 0.34) if i % 2 else Color(0.5, 0.3, 0.75), Vector3(cos(a) * r * 0.9, 0.2, sin(a) * r * 0.9)); l.rotation.y = -a + 0.5; o.add_child(l)
		"oldskin":   # a long empty tube of scales, see-through at the edges, split down the back
			var line := []; for q in 22: var a := q * 0.5; var w := r * (0.2 + 0.031 * q); line.append([cos(a) * w, 0.16, sin(a) * w, 0.16 + 0.42 * sin(PI * q / 21.0), 0.1 + 0.16 * sin(PI * q / 21.0)])
			o.add_child(Fx.limb(line, Color(0.78, 0.86, 0.6), false, true))
			for q in range(2, 20, 2): var p: Array = line[q]; o.add_child(Fx.ball(Vector3(p[3] * 0.7, 0.08, p[3] * 0.7), Color(0.56, 0.7, 0.38), Vector3(p[0], 0.18 + p[4] * 0.5, p[2]), false))
			for i in 6: var a := TAU * i / 6.0 + 0.3; o.add_child(Fx.ball(Vector3.ONE * (0.2 + 0.05 * (i % 3)), Color(0.7, 0.95, 0.35), Vector3(cos(a) * r * 0.85, 0.16, sin(a) * r * 0.85)))
		"shards":    # pieces of a stone monkey
			for i in 11: var a := i * 2.4; var q := 0.4 + 0.05 * i; var z := 0.62 - 0.03 * i; var b := Fx.chip(Vector3(z * 1.15, z * 0.8, z), Color(0.66, 0.63, 0.58).darkened(0.12 * (i % 3)), Vector3(cos(a) * r * q, 0.2 + 0.35 * (i % 3), sin(a) * r * q), i); b.rotation = Vector3(i, i * 1.7, i * 0.6); o.add_child(b)
		"trick":     # playing cards would be too late for him: masks, all of them grinning
			for i in 6:
				var a := TAU * i / 6.0; var g := Node3D.new(); g.position = Vector3(cos(a) * r * 0.75, 1.0 + 0.25 * (i % 2), sin(a) * r * 0.75); g.rotation = Vector3(-0.75, 0.0, 0.25 * (i % 3 - 1)); o.add_child(g); var c := Color(0.42, 0.85, 0.3) if i % 2 else Color(1, 0.8, 0.28)
				g.add_child(Fx.ball(Vector3(0.62, 0.72, 0.2), c, Vector3.ZERO, false))
				for s in [-1, 1]: var e := Fx.ball(Vector3(0.17, 0.09, 0.1), Color(0.1, 0.12, 0.1), Vector3(0.14 * s, 0.1, 0.09), false); e.rotation.z = 0.4 * s; g.add_child(e); var w := Fx.cone(Vector3(0.13, 0.42, 0.13), c.lightened(0.3), Vector3(0.24 * s, 0.44, 0)); w.rotation.z = -0.5 * s; g.add_child(w)
				g.add_child(Fx.limb([[-0.17, -0.1, 0.1, 0.05, 0.05], [0, -0.2, 0.12, 0.08, 0.08], [0.17, -0.1, 0.1, 0.05, 0.05]], Color(0.1, 0.12, 0.1)))
		"steam":     # a burst boiler: white columns out of a ring of bronze
			o.add_child(Fx.hoop(r * 0.45, 0.16, Color(0.72, 0.5, 0.26), Vector3(0, 0.1, 0), false))
			for i in 7: var a := i * 2.4; var b := Fx.block(Vector3(0.34, 0.1, 0.5), Color(0.8, 0.56, 0.3).darkened(0.12 * (i % 3)), Vector3(cos(a) * r * (0.55 + 0.05 * i), 0.3 + 0.25 * (i % 3), sin(a) * r * (0.55 + 0.05 * i))); b.rotation = Vector3(i, i * 1.3, 0.4 * i); o.add_child(b)
		"etna":      # a lump of the mountain, still burning
			for i in 5: var a := i * 2.4; var z := (0.95 if i == 0 else 0.55) * r * 0.62; var b := Fx.chip(Vector3(z, z * 0.9, z) * 1.15, Color(0.3, 0.19, 0.17).lightened(0.05 * (i % 2)), Vector3(cos(a) * r * (0.0 if i == 0 else 0.42), z * 0.4, sin(a) * r * (0.0 if i == 0 else 0.42))); b.rotation = Vector3(0.3 * i, i * 1.3, 0.2 * i); o.add_child(b)
			o.add_child(Fx.disc_of(r * 0.7, 0.08, Color(1, 0.45, 0.1), Vector3(0, 0.05, 0)))
			for i in 6: var a := TAU * i / 6.0; var d := Fx.drip(Vector3(0.3, 0.3, 0.8), Color(1, 0.62, 0.16), Vector3(cos(a) * r * 0.5, 0.75, sin(a) * r * 0.5)); d.rotation.x = PI / 2; o.add_child(d)
		"drumfall":  # one of the eight, on its side as he wears them
			var c := Color(0.86, 0.24, 0.24); o.add_child(Fx.disc_of(r * 0.5, 0.75, c, Vector3(0, 0.4, 0), false)); o.add_child(Fx.disc_of(r * 0.46, 0.1, Color(1, 0.95, 0.82), Vector3(0, 0.8, 0), false)); o.add_child(Fx.hoop(r * 0.5, 0.13, Color(1, 0.8, 0.3), Vector3(0, 0.78, 0))); o.add_child(Fx.hoop(r * 0.5, 0.13, Color(1, 0.8, 0.3), Vector3(0, 0.08, 0)))
			for i in 3: var a := TAU * i / 3.0; o.add_child(Fx.drip(Vector3(0.26, 0.08, 0.5), Color(0.25, 0.3, 0.55), Vector3(cos(a) * r * 0.2, 0.88, sin(a) * r * 0.2), false)); var b := Fx.cut("bolt", Vector3(0.4, 0.1, 1.1), Color(1, 0.94, 0.5), Vector3(cos(a) * r * 0.8, 0.1, sin(a) * r * 0.8)); b.rotation.y = -a + PI / 2; o.add_child(b)
		"whetstone":   # three pieces of it, standing where they struck
			for i in 3: var a := TAU * i / 3.0 + 0.5; var b := Fx.chip(Vector3(0.8 - 0.1 * i, 2.3 - 0.45 * i, 0.6), Color(0.56, 0.6, 0.68).darkened(0.08 * i), Vector3(cos(a) * r * 0.3, 0.75 - 0.18 * i, sin(a) * r * 0.3), i + 1); b.rotation = Vector3(0.28 * sin(a), i, -0.35 * cos(a)); o.add_child(b)
			for i in 5: var a := TAU * i / 5.0; var b := Fx.cut("bolt", Vector3(0.4, 0.1, 1.2), Color(0.7, 0.88, 1), Vector3(cos(a) * r * 0.72, 0.1, sin(a) * r * 0.72)); b.rotation.y = -a + PI / 2; o.add_child(b)
		"goldapple":
			var c := Color(1, 0.78, 0.22); o.add_child(Fx.ball(Vector3(1.05, 0.95, 1.05), c, Vector3(0, 0.5, 0), false)); o.add_child(Fx.ball(Vector3(0.34, 0.26, 0.2), Color(1, 0.97, 0.8), Vector3(-0.24, 0.8, 0.26))); o.add_child(Fx.rod(Vector3(0.1, 0.4, 0.1), Color(0.45, 0.28, 0.16), Vector3(0, 1.08, 0))); var l := Fx.cut("leaf", Vector3(0.28, 0.07, 0.6), Color(0.45, 0.78, 0.3), Vector3(0.28, 1.16, 0), false); l.rotation = Vector3(0.2, PI / 2, 0); o.add_child(l)
			for i in 10: var a := TAU * i / 10.0; var y := Fx.cone(Vector3(0.14, 0.7, 0.07), Color(1, 0.9, 0.5), Vector3(cos(a), 0, sin(a)) * r * 0.62 + Vector3.UP * 0.08, true); y.basis = (Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -PI / 2)) * Basis.from_scale(y.scale); o.add_child(y)
		"hands":
			for i in 8:
				var a := TAU * i / 8.0; var h := Node3D.new(); o.add_child(h); h.position = Vector3(cos(a), 0, sin(a)) * r * 0.82; h.rotation.y = -a; var c := Color(0.42, 0.62, 0.62).darkened(0.12 * (i % 3)); var tall := 0.75 + 0.3 * (i % 2)   # its palm looks inwards, along -x
				h.add_child(Fx.limb([[0.12, -0.4, 0, 0.24, 0.24], [0.06, tall * 0.5, 0, 0.18, 0.18], [0, tall, 0, 0.2, 0.2]], c)); h.add_child(Fx.ball(Vector3(0.24, 0.42, 0.46), c, Vector3(-0.02, tall + 0.18, 0), false))
				for k in 4: var z := (k - 1.5) * 0.14; h.add_child(Fx.limb([[0, tall + 0.3, z, 0.12, 0.12], [-0.08, tall + 0.62, z * 1.35, 0.11, 0.11], [-0.36, tall + 0.66, z * 1.35, 0.08, 0.08]], c.lightened(0.12)))
				h.add_child(Fx.limb([[-0.02, tall + 0.1, 0.2, 0.13, 0.13], [-0.2, tall + 0.25, 0.4, 0.09, 0.09]], c.lightened(0.12)))
		_:
			for i in 9:
				var a := TAU * i / 9.0 + 0.2; var h := Node3D.new(); o.add_child(h); var out := 0.86 if i % 3 else 0.5; h.position = Vector3(cos(a), 0, sin(a)) * r * out; h.rotation.y = -a + 0.35 * (i % 2 * 2 - 1); var s := 0.85 + 0.25 * (i % 3)
				var c := Color(0.36, 0.5, 0.24) if i % 2 else Color(0.45, 0.36, 0.22)
				h.add_child(Fx.limb([[0.25, -0.2, 0, 0.34, 0.34], [0.2, 0.55 * s, 0.05, 0.27, 0.27], [-0.12, 1.15 * s, 0, 0.2, 0.2], [-0.6, 1.25 * s, -0.06, 0.13, 0.13], [-0.78, 0.92 * s, 0, 0.05, 0.05]], c))
				for k in 2: var l := Fx.cut("leaf", Vector3(0.26, 0.07, 0.5), Color(0.45, 0.72, 0.32), Vector3(0.12 - 0.35 * k, (0.8 + 0.42 * k) * s, 0.22 * (k * 2 - 1)), false); l.rotation.y = 0.9 * (1 - k * 2); h.add_child(l)
	for g in o.find_children("*", "GeometryInstance3D", true, false): g.owner = null
	return o
