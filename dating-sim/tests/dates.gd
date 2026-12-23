extends SceneTree
## Plays every evening out, small game included, through the real talk screen.
##   godot --headless --fixed-fps 60 --script res://tests/dates.gd -- [part] [parts]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var part := int(args[0]) if args.size() > 1 else 0
	var parts := int(args[1]) if args.size() > 1 else 1
	seed(5 + part)
	await process_frame
	var game := root.get_node("Game")
	var story := root.get_node("Story")
	game.settings.calm = true
	game.settings.text_speed = 99999.0
	game.slot = 96
	var main: Control = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.go("create")
	await process_frame
	main.screen._start()
	await process_frame
	var bad := 0
	var tally := {}
	var all: Array = story.daters()
	for i in all.size():
		if i % parts != part:
			continue
		var who: String = all[i].id
		for ending in [["love", "friend"][(i / parts) % 2]]:
			game.person(who).ending = ending
			var id: String = game.next_date(who)
			if id == "":
				print("FAIL no date for ", who)
				bad += 1
				continue
			main.talk(who, id)
			await process_frame
			var screen: Control = main.screen
			var frames := 0
			var played := false
			while is_instance_valid(screen) and main.screen == screen and frames < 9000:
				if screen.playing:
					played = true
					if frames % 6 == 0:
						screen.bot()
				elif screen.picks.is_empty():
					screen.tap()
				frames += 1
				await process_frame
			var r = game.s.flags.get("result", -1)
			print("%s %s: result %s after %d frames" % [who, ending, r, frames])
			tally[r] = tally.get(r, 0) + 1
			if frames >= 9000 or not played:
				print("FAIL %s %s: stuck=%s played=%s" % [who, ending, frames >= 9000, played])
				bad += 1
	print("dates: %d problems, results %s" % [bad, tally])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.path(96)))
	quit(1 if bad else 0)
