extends SceneTree
## Screenshot of a plain scene: godot ... --script res://tests/shot_scene.gd -- out.png res://editor.tscn [random]

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	Settings.ensure_loaded()
	var scene = load(args[1]).instantiate()
	root.add_child(scene)
	if args.size() > 2 and args[2] == "art":
		for c in scene.get_children():
			if c is VBoxContainer:
				c.visible = false
		scene.add_child(scene.art_check_panel(func(): pass))
	if args.size() > 2 and args[2] == "news":
		for c in scene.get_children():
			if c is VBoxContainer:
				c.visible = false
		scene.add_child(scene.whats_new_panel(func(): pass))
	for i in 10:
		await process_frame
	if args.size() > 2 and args[2] == "random":
		scene._random_temple()
		scene.mirror = 1
		scene._hover = Vector2i(20, 20)
		scene._refresh()
	if args.size() > 2 and args[2] == "soundtest":
		scene.get_child(scene.get_child_count() - 1)   # title built
		for c in scene.get_children():
			if c is Control and c.visible and c.get_child_count() > 0 and c is VBoxContainer:
				c.visible = false
		var stp: Control = scene.sound_test_panel(func(): pass)
		scene.add_child(stp)
		if args.size() > 3 and args[3] == "bottom":
			for i in 5:
				await process_frame
			var sc: ScrollContainer = stp.find_children("*", "ScrollContainer", true, false)[0]
			sc.scroll_vertical = 100000
	for i in 10:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(args[0])
	quit()
