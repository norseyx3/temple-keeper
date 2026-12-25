extends SceneTree
## Bots left alone on an altar must look about them, level, and never at the sky.
## godot --headless --fixed-fps 60 --script res://tests/quiet.gd
func _initialize() -> void: run()

func run() -> void:
	Sfx.off = true; await process_frame
	OS.set_environment("ON_MAP", "court"); var m := Match.new(); root.add_child(m); var who := []
	for i in 10: who.append([Heroes.ORDER[i * 3], i / 5, "bot%d" % i])
	m.start(who, -1, 1, "koth"); m.state = Match.PLAY; m.open = true; var bad := 0
	for i in 40 * 60:
		await process_frame
		for f: Fighter in m.fighters: if f.team == 1: f.global_position = m.arena.spawn_point(1, f.get_index() % 5, 0); f.velocity = Vector3.ZERO; for b in f.get_children(): if b is Brain: b.free()
		if i % 120 == 0 and i > 25 * 60:
			var l := ""
			for f: Fighter in m.fighters:
				if f.team == 0: l += "%5.2f/%5.2f " % [f.cmd.yaw, f.cmd.pitch]; if absf(f.cmd.pitch) > 0.3: bad += 1
			print(l)
	# and they listen: a person who calls is joined, and a healer turns to whoever asks
	var me: Fighter = m.fighters[0]; for b in me.get_children(): if b is Brain: b.free()
	me.human = true; var mine := m.friends(0).filter(func(o): return o != me)
	me.global_position = m.arena.floor_at(Vector3(0, 1.5, 15)); me.velocity = Vector3.ZERO; me.cmd = Cmd.new(); await physics_frame
	m.words.speak(me, "here")
	if m.words.heard(0, "here") != me or m.words.heard(1, "here") != null: bad += 1; print("FAIL  who heard it")
	for i in 20: await process_frame
	var near := mine.filter(func(o): return o.get_children().any(func(b): return b is Brain and b.goal.distance_to(me.global_position) < 5.0)).size()
	print("coming when called: %d of %d" % [near, mine.size()]); if near < mine.size() - 1: bad += 1; print("FAIL  they do not come when called")
	for i in 6 * 60: await process_frame
	if m.words.heard(0, "here"): bad += 1; print("FAIL  the call never ends")
	mine[0].become("persephone"); var healer: Fighter = mine[0]; var other: Fighter = mine[1]; await physics_frame; await physics_frame
	if healer:
		var there := m.arena.floor_at(Vector3(0, 1.5, 15)); healer.global_position = there
		var b: Brain = healer.get_children().filter(func(x): return x is Brain)[0]; me.global_position = there + Vector3(3, 0.2, 0); other.global_position = there + Vector3(-3, 0.2, 0); me.hp = me.max_hp * 0.7; other.hp = other.max_hp * 0.5; b._look(); var before := b.hurt_friend
		m.words.speak(me, "heal"); b._look(); print("healer looks at ", before.label if before else "-", " then ", b.hurt_friend.label if b.hurt_friend else "-"); if b.hurt_friend != me: bad += 1; print("FAIL  the healer does not listen")
	print("fails: ", bad); quit()
