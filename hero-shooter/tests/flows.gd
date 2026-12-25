extends Node
## Ways through the game that cross each other: a match that ends while a menu is open, leaving in the middle, fighting again. AGON_FLOWS=1, or 2 for a host who vanishes
var main: Node
var bad := 0
func check(what: String, ok: bool) -> void: print("ok    " if ok else "FAIL  ", what, "   (%.0f s)" % (Time.get_ticks_msec() * 0.001)); bad += int(not ok)
func wait(n: int) -> void: for i in n: await get_tree().process_frame
func fighting() -> bool: return main.m != null and is_instance_valid(main.hud) and main.hud.visible and main.hud.is_inside_tree() and not main.in_menu and (main.vista == null or main.vista.is_queued_for_deletion())
func board() -> bool: return main.page.get_children().any(func(c): return c.get_script() and c.get_script().resource_path.ends_with("end_board.gd"))
func shown(words: String) -> bool: return main.page.find_children("*", "Label", true, false).any(func(l): return l.text == words and l.is_visible_in_tree())
func press(words: String) -> bool:
	for b: Button in main.page.find_children("*", "Button", true, false):
		if b.text == words and b.is_visible_in_tree() and not b.is_queued_for_deletion(): b.pressed.emit(); return true
	return false
func last_page() -> bool:   # sees the end through to its last page
	var came := false; RenderingServer.render_loop_enabled = false   # nothing to see while it waits
	for i in 3000:
		await get_tree().process_frame; main.skip = true
		if is_instance_valid(main.reel) and not main.reel.ended: main.reel.stop_now()
		if board(): came = true; break
	RenderingServer.render_loop_enabled = true; return came

func _ready() -> void:
	main = get_parent(); Sfx.off = true; Settings.soft = false; Settings.apply(); get_tree().root.mesh_lod_threshold = 60.0; await wait(1)
	Engine.max_fps = 0
	if OS.get_environment("AGON_FLOWS") == "2": await together()
	else: await alone()
	print("fails: ", bad); get_tree().quit()

func alone() -> void:
	for how in ["fighting", "choosing a hero", "paused", "in the options"]:
		Settings.mode = "koth"; main.force_map = "court"; main.begin("zeus"); await wait(10); check("a match begins", fighting())
		match how:
			"choosing a hero": main.select(true)
			"paused": main.pause()
			"in the options": main.pause(); press("Options")
		await wait(5); main.m.finish(0)
		check("the last page comes, %s" % how, await last_page()); check("and no menu is left over it, %s" % how, not shown("Paused") and not shown("Pick your fighter") and not shown("Options"))
		await wait(3); check("Fight again, %s" % how, press("Fight again")); await wait(10); check("begins anew", fighting())
	main.pause(); await wait(3); press("Options"); await wait(3); press("Done"); await wait(3); check("the options lead back to the pause", shown("Paused")); press("Back to the fight"); await wait(3); check("and on to the fight", fighting())
	main.select(true); await wait(3); press("Back"); await wait(3); check("Back leaves the hero choice", fighting())
	main.pause(); await wait(3); press("Leave match"); await wait(5); check("leaving leads to the title", main.m == null and is_instance_valid(main.vista)); main.force_map = ""; check("which has its buttons", press("Practice range")); await wait(5)
	check("and on to the hero choice", shown("Pick your fighter")); press("Fight"); await wait(10); check("and into the range", fighting() and main.m.mode == "range")

func together() -> void:
	for how in ["in the fight", "in the hero choice", "as it ends"]:   # the host's game closes
		Settings.mode = "koth"; main.force_map = "court"; main.begin("zeus"); await wait(10)
		if how == "in the hero choice": main.select(true); await wait(3)
		if how == "as it ends": main.m.finish(1); await wait(20)
		main.net.left.emit("The host has left."); await wait(30)
		check("the host leaves %s: the lobby says so" % how, main.m == null and shown("The host has left.") and not board() and main.page.visible and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and is_equal_approx(Engine.time_scale, 1.0))
		RenderingServer.render_loop_enabled = false; await wait(150); RenderingServer.render_loop_enabled = true; check("and it stays there", main.m == null and shown("The host has left.") and not board())
