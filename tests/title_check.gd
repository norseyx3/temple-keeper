extends SceneTree
## Shows the title screen and saves a screenshot (needs a display):
##   godot --rendering-driver opengl3 --script res://tests/title_check.gd -- out.png
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	var t = load("res://title.tscn").instantiate()
	root.add_child(t)
	var args0 := OS.get_cmdline_user_args()
	if args0.size() > 1 and args0[1] == "options":
		for b in t.find_children("*", "Button", true, false):
			if b.text == "Options":
				b.pressed.emit()
	for i in 10:
		await process_frame
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		root.get_viewport().get_texture().get_image().save_png(args[0])
	quit()
