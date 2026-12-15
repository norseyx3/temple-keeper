extends SceneTree
## Saves a screenshot of the level after some digging. Needs a display (not --headless):
##   godot --rendering-driver opengl3 --fixed-fps 60 --script res://tests/screenshot.gd -- out.png

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var out := "user://screenshot.png"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	var home: Vector2i = main.map.throne_cells[4]
	main.map.toggle_marks(Rect2i(home + Vector2i(4, -1), Vector2i(6, 2)), true)
	main.map.toggle_marks(Rect2i(home + Vector2i(-1, -8), Vector2i(2, 5)), true)
	main.zeus.selected = true
	for i in 60 * 12:
		await process_frame
	main.rig.position = GameMap.cell_to_world(home) + Vector3(2, 0, 1)
	for i in 10:
		await process_frame
	root.get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()
