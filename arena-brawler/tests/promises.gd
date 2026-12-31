extends SceneTree
## Every ability is cast at foes and beside a hurt friend: does everything its data promises happen? A quarter of the champions each:
## for q in 0 1 2 3; do godot --headless --script res://tests/promises.gd -- $q & done; wait
## Fine to see: healing of shots nobody aimed at a friend, what a wall is needed for (eitri.space), traps nobody walks into, and what gathers up something laid before.
func _init() -> void:
	var part := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args() else 0; var all := Heroes.every(); var n := 0
	for hi in all.size():
		if hi % 4 != part: continue
		var h: String = all[hi]
		for s: String in Body.SLOTS:
			var a: Dictionary = Heroes.DATA[h][s]; var want := {}; var got := {}; _want(a, want)
			for gap: float in [1.6, 3.0, 5.0, 7.0]:
				if want.keys().all(func(w): return got.has(w)): break
				_try(h, s, a, gap, want, got)
			for w in want: if not got.has(w): n += 1; print("%s.%s: %s never happens" % [h, s, w])
	print("part %d done, %d to look at" % [part, n]); quit()

func _try(h: String, s: String, a: Dictionary, gap: float, want: Dictionary, got: Dictionary) -> void:
	var sim := Sim.new("olympus", 5); sim.use_boons = false; var b := sim.add(h, 0); var f := sim.add("arthur", 0); var foes := [sim.add("thor", 1), sim.add("set", 1)]
	sim.begin(); sim.state = Sim.FIGHT; sim.orb.hp = 0.0; sim.orb.t = 999.0; b.pos = sim.map.spot(sim.map.orb + Vector2(-3, 4.2), b.r); f.pos = b.pos + Vector2(-1.2, 0)
	for i in 2: foes[i].pos = b.pos + Vector2(gap, 1.1 * i)
	for x: Body in sim.bodies: x.was = x.pos; x.max_hp = 9000.0; x.hp = 5000.0; x.cap = 9000.0
	b.energy = b.room(); b.face = Vector2.RIGHT; var pressed := false
	for t in 330:
		if t % 20 == 0 and want.keys().all(func(w): return got.has(w)): return
		b.cmd.aim = f.pos if a.kind == "friend" else foes[0].pos; b.cmd.press = 1 << Body.SLOTS.find(s) if s == "m1" or not pressed and sim.can(b, s) else 0
		if t > 2 and (b.cast or b.move): pressed = true
		var had := sim.bodies.map(func(x): return x.hp); sim.step(); sim.ev.clear()
		for i in 4:
			var x: Body = sim.bodies[i]; if x.team == 1 and x.hp < had[i] - 0.5: got["dmg"] = true
			if x.team == 0 and x.hp > had[i] + 0.5: got["heal"] = true
			for k in x.st: got[("fx " if x.team == 1 else "own ") + k] = true

func _want(a: Dictionary, w: Dictionary) -> void:
	for k in ["dmg", "heal"]: if a.get(k, 0.0) > 0.0: w[k] = true
	for x in a.get("fx", []): w["fx " + x[0]] = true
	for x in a.get("own", []) + a.get("gift", []) + a.get("gust", []): w["own " + x[0]] = true
	for k in a: if a[k] is Dictionary and k != "riposte": _want(a[k], w)
