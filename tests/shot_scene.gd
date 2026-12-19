extends SceneTree
## Screenshot of a plain scene: godot ... --script res://tests/shot_scene.gd -- out.png res://editor.tscn [random]

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	Settings.ensure_loaded()
	var scene = load(args[1]).instantiate()
	root.add_child(scene)
	for i in 10:
		await process_frame
	if args.size() > 2 and args[2] == "random":
		scene._random_temple()
		scene.mirror = 1
		scene._hover = Vector2i(20, 20)
		scene._refresh()
	for i in 10:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(args[0])
	quit()
