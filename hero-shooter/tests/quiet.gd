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
	print("fails: ", bad); quit()
