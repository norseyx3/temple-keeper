extends Node
## Does a real mouse move turn the view, and do the keys work? Sends events the way the system would. AGON_MOUSE=1
var main: Node
func _ready() -> void:
	main = get_parent(); Sfx.off = true; Settings.soft = false; Settings.apply(); get_tree().root.mesh_lod_threshold = 60.0
	await get_tree().process_frame
	Settings.mode = "range"; main.begin("zeus")
	for i in 20: await get_tree().process_frame
	var bad := 0; var way := -1.0
	for step in ["in the match", "after pause and resume", "after changing hero", "after F1"]:
		match step:
			"after pause and resume": main.pause(); await wait(5); main.resume()
			"after changing hero": main.select(true); await wait(5); main.pick = "hades"; main._go()
			"after F1": key(KEY_F1); await wait(5); key(KEY_F1)
		await wait(5); way = -way   # up, then down, or the view stops at its limit
		var y: float = main.player.yaw; var p: float = main.player.pitch
		for i in 5:
			var e := InputEventMouseMotion.new(); e.relative = Vector2(40, 15 * way); e.screen_relative = e.relative; e.position = Vector2(DisplayServer.window_get_size()) * 0.5; e.global_position = e.position
			Input.parse_input_event(e); await wait(1)
		var ok: bool = absf(main.player.yaw - y) > 0.1 and absf(main.player.pitch - p) > 0.05
		print("ok    " if ok else "FAIL  ", "mouse turns the view ", step, "  mode ", Input.mouse_mode, "  turned %.2f %.2f" % [main.player.yaw - y, main.player.pitch - p]); bad += int(not ok)
		var bare: bool = main.vista == null or main.vista.is_queued_for_deletion()   # nothing of the menus may stay in front of the fight
		print("ok    " if bare else "FAIL  ", "only the fight is on the screen ", step); bad += int(not bare)
	print("fails: ", bad); get_tree().quit()
func key(k: int) -> void:
	for on in [true, false]:
		var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
func wait(n: int) -> void: for i in n: await get_tree().process_frame
