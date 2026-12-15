extends SceneTree
## Runs the level with no player input for N simulated minutes and prints a status line
## each minute, to catch runtime errors and see how raids play out.
##   godot --headless --fixed-fps 60 --script res://tests/soak.gd -- 12

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var minutes := 10
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		minutes = int(args[0])
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	var t0 := Time.get_ticks_msec()
	for m in minutes:
		for i in 60 * 60:
			await process_frame
		print("min %2d  throne %4d  zeus %s  enemies %d  raids %d  acolytes %d  followers %d  faith %d  result '%s'" % [
			m + 1, int(main.throne_hp), "dead" if main.zeus.dead else "%d hp" % int(main.zeus.hp), main.enemies.size(),
			main.raids_sent, main.acolytes.size(), main.followers.size(), int(main.faith), main.result])
		if main.result != "":
			break
	print("real time %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()
