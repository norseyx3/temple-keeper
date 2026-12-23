extends SceneTree
## Plays through the real screens by pressing random buttons, to catch script errors.
##   godot --headless --fixed-fps 60 --script res://tests/uibot.gd -- [presses] [seed]

var main: Control


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	seed(int(args[1]) if args.size() > 1 else 1)
	await process_frame
	var game := root.get_node("Game")
	game.settings.calm = true
	game.settings.text_speed = 99999.0
	game.slot = 97
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.go("create")
	await process_frame
	main.screen._start()
	var seen := {}
	for n in (int(args[0]) if args.size() else 6000):
		await process_frame
		var s: Control = main.screen
		if s.has_method("tap") and s.playing:
			seen[s.scene_id] = true
			s.bot()
			continue
		if s.has_method("tap") and s.picks.is_empty():
			seen[s.scene_id] = true
			s.tap()
			continue
		var bs: Array = s.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and not (b is Button and b.text in ["Title", "Quit", "Settings", "Erase", "Log", "Skip", "Full screen (F11)"]))
		if bs.size():
			bs.pick_random().pressed.emit()
	print("uibot: day %d, %d scenes seen, %d loves, %d friends, %d spurned" % [int(game.s.day), seen.size(), game.count_endings("love"), game.count_endings("friend"), game.count_endings("spurned")])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.path(97)))
	quit()
