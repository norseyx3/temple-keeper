extends SceneTree
## Everybody presses anything, for a minute: nobody may end in a wall, with broken numbers or busy forever. godot --headless --script res://tests/fuzz.gd -- [seed]
func _init() -> void:
	var q := int(OS.get_cmdline_user_args()[0]); var rng := RandomNumberGenerator.new(); rng.seed = 100 + q; var all := Heroes.ORDER; var bad := {}; var t0 := Time.get_ticks_msec(); var n := 0; var maps := MapData.ALL.keys(); var worst := 0.0; var most := {"shots": 0, "zones": 0}
	while Time.get_ticks_msec() - t0 < 55000:
		var sim := Sim.new(maps[n % maps.size()], n * 7 + q); n += 1
		for i in 6: sim.add(all[rng.randi() % all.size()], i / 3)
		for b in sim.bodies: Runes.wear(b, [rng.randi() % 3, rng.randi() % 3, rng.randi() % 3, rng.randi() % 3])
		sim.begin(); var stuck := {}; var cast_for := {}
		for t in 60 * 70:
			for b in sim.bodies:
				if rng.randf() < 0.06: b.cmd.move = Vector2.from_angle(rng.randf() * TAU) * float(rng.randi() % 4 > 0)
				if rng.randf() < 0.1: var o: Body = sim.bodies[rng.randi() % 6]; b.cmd.aim = o.pos + Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2)) if rng.randf() < 0.8 else Vector2(rng.randf_range(-60, 60), rng.randf_range(-60, 60))
				b.cmd.press = (1 << (rng.randi() % 9)) if rng.randf() < 0.3 else 0; b.cmd.cancel = rng.randf() < 0.004
				b.energy = minf(b.room(), b.energy + 0.05)
			var u0 := Time.get_ticks_usec(); sim.step(); worst = maxf(worst, (Time.get_ticks_usec() - u0) / 1000.0); sim.ev.clear()
			if sim.state == Sim.BOON:
				for b in sim.bodies: sim.choose(b, rng.randi() % 3)
			most.shots = maxi(most.shots, sim.shots.size()); most.zones = maxi(most.zones, sim.zones.size())
			for b in sim.bodies:
				var w := ""
				if not b.pos.is_finite() or is_nan(b.hp) or is_nan(b.energy): w = "not a number"
				elif b.hp > b.max_hp + 0.01: w = "too much health"
				elif b.energy > b.room() + 0.01 or b.energy < -0.01: w = "energy off"
				elif b.alive and b.move.is_empty():
					stuck[b.id] = stuck.get(b.id, 0) + 1 if sim.map.solid(b.pos, b.r * 0.6) else 0
					if stuck[b.id] == 40: w = "inside a wall"
				cast_for[b.id] = cast_for.get(b.id, 0) + 1 if b.cast or b.move or b.stream else 0
				if cast_for[b.id] == 60 * 9: w = "busy for nine seconds cast=%s move=%s" % [b.cast.get("slot", ""), b.move.get("kind", "")]
				if b.alive: for k in b.st: if b.st[k].t > 30.0: w = "endless " + k
				if w: var key := b.hero + ": " + w; bad[key] = bad.get(key, 0) + 1
	print(n, " matches, slowest tick %.1f ms, " % worst, most, "\n", bad); quit()
