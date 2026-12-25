extends Node
## Plays through the screens with real clicks and key presses, as a person would. AGON_HANDS=1, or 2 for the practice range
var main: Node
var bad := 0
func _ready() -> void:
	main = get_parent(); Sfx.off = true; Settings.soft = false; Settings.apply(); get_tree().root.mesh_lod_threshold = 60.0
	await wait(8)
	if OS.get_environment("AGON_HANDS") == "2": await training()
	else: await fight()
	print("fails: ", bad); get_tree().quit()

func fight() -> void:
	await press("King of the Hill"); check("hero screen", main.page.find_child("Row", true, false) != null)
	await press("Fight"); await wait(10); check("match began", main.m != null and main.player != null)
	var m: Match = main.m; var f: Fighter = m.me
	m.clock = 9.95; await phys(20)
	var at := f.global_position
	hold(KEY_W, true); await phys(40); hold(KEY_W, false); check("W walks", f.global_position.distance_to(at) > 1.5)
	await phys(20); hold(KEY_SPACE, true); await phys(6); check("Space jumps", f.velocity.y > 1.0 or not f.grounded); hold(KEY_SPACE, false)
	f.fire_cd = 0.0; click(true); await phys(4); check("left button attacks", f.fire_cd > 0.0 or f.draw > 0.0); click(false)
	hold(KEY_TAB, true); await wait(5); check("Tab shows scores", main.hud.show_score); hold(KEY_TAB, false)
	await tap(KEY_F1); check("F1 opens", main.hud.show_help); await tap(KEY_ESCAPE); check("Esc closes F1", not main.hud.show_help and not main.in_menu)
	var was := m.pings.size(); mid(); await wait(5); check("middle button pings", m.pings.size() > was)
	var way: float = main.player.yaw; hold(KEY_C, true); await wait(3); check("C opens the wheel", main.player.wheel)
	var mo := InputEventMouseMotion.new(); mo.relative = Vector2(60, 0); Input.parse_input_event(mo); await wait(3); check("the mouse picks a word and the view stays", main.player.word() == "back" and absf(main.player.yaw - way) < 0.01)
	hold(KEY_C, false); await wait(5); check("letting go says it", m.words.heard(f.team, "back") == f and not main.player.wheel)
	await phys(70); await tap(KEY_X); check("X asks for healing", m.words.heard(f.team, "heal", f) == f)
	await phys(20); hold(KEY_CTRL, true); await phys(20); check("Ctrl crouches", f.crouch); hold(KEY_CTRL, false); await phys(20); check("and lets go", not f.crouch)
	main.told_slow = false; m.state = Match.PLAY; for i in 5: main._pace(2.0)
	check("a slow machine is told where to make it lighter", main.told_slow == (Engine.get_frames_per_second() < 40.0 and DisplayServer.window_is_focused())); print("ok    fps ", Engine.get_frames_per_second(), " focused ", DisplayServer.window_is_focused(), " told ", main.told_slow)
	await tap(KEY_ESCAPE); check("Esc pauses", main.in_menu)
	await press("Options"); check("options", button("Done") != null)
	await press("Ring"); await press("Green"); check("a crosshair is picked", Settings.cross == 3 and Settings.cross_col == 1); await press("Toggle crouch"); check("crouch is a switch", Settings.stay_low); await press("Show frame rate"); check("the frame rate is shown", Settings.rate); Settings.rate = false
	Settings.cross = 0; Settings.cross_col = 0; await press("Done"); await press("Back to the fight")
	hold(KEY_CTRL, true); await phys(4); hold(KEY_CTRL, false); await phys(20); check("one press stays low", f.crouch); hold(KEY_CTRL, true); await phys(4); hold(KEY_CTRL, false); await phys(20); check("the next stands up", not f.crouch)
	Settings.stay_low = false; await tap(KEY_ESCAPE); check("back to pause", button("Back to the fight") != null)
	await press("Back to the fight"); check("resumed", not main.in_menu and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	f.global_position = main.m.arena.points[0] + Vector3.UP * 0.2; await phys(4); f.hurt(99999.0, main.m.foes(f.team)[0]); f.respawn_in = 9.0; await phys(100); check("how you fell is shown", main.kill_cam.showing)
	await tap(KEY_SPACE); check("Space skips it", not main.kill_cam.showing); await phys(20); check("and it stays away", not main.kill_cam.showing)
	var o: Fighter = m.fighters.filter(func(x): return x != f and x.alive)[0]; var drawn := func() -> bool: return o.body.find_children("*", "VisualInstance3D", true, false).all(func(x): return x.layers == 1)
	o.give("invuln", 9.0)
	var gone := false; var steps := 0
	while not gone and steps < 40: o.global_position = main.player.cam.global_position - Vector3.UP; steps += 1; await phys(1); gone = not drawn.call()   # the view may still be gliding to its place
	check("nobody fills the view of the fallen (after %d steps, fallen %s, friend up %s, %.1f m off)" % [steps, not f.alive, o.alive, main.player.cam.global_position.distance_to(o.global_position)], gone)
	f.revive(main.m.post(f), 0.0); await phys(10); check("and they are back", drawn.call() and main.player.unseen.is_empty())
	f.respawn_in = 9.0; f.hurt(99999.0, null); await wait(4); await tap(KEY_H); check("H opens hero screen when fallen", main.in_menu)
	var taken: Array = main.m.fighters.filter(func(o): return o.team == f.team).map(func(o): return o.hero)
	main.pick = ["atalanta", "zeus", "medusa", "hun_batz", "hyacinthus"].filter(func(h): return h != f.hero and not h in taken)[0]; print("ok    team ", taken, " so picking ", main.pick); main.show_hero(); await press("Change to this hero"); check("hero changed", f.hero == main.pick)
	m.finish(0); RenderingServer.render_loop_enabled = false   # nothing to see while it waits
	var until := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < until:
		await wait(1)
		if button("Fight again") != null: break
	RenderingServer.render_loop_enabled = true; await wait(2); check("end screen", button("Fight again") != null); await press("Fight again"); check("again", main.m != null and main.m != m and main.m.state == Match.READY)
	await tap(KEY_ESCAPE); await press("Leave match"); check("title", button("Flashpoint") != null)
	await press("Play with friends"); await press("Host a match"); check("lobby", button("Start the match") != null)
	await press("Change hero"); main.pick = "medusa"; await press("Take this hero"); check("lobby hero", main.net.people[1].hero == "medusa"); check("lobby again", button("Start the match") != null)
	await press("Mode:"); await press("Switch sides"); await press("Start the match"); await wait(10); check("hosted match", main.m != null and main.m.mode == "flash" and main.m.me.team == 1)
	await tap(KEY_ESCAPE); await press("Leave match"); check("title", button("Flashpoint") != null)

func training() -> void:
	await press("Practice range"); await press("Fight"); await wait(6); await phys(60); var m: Match = main.m; var f: Fighter = m.me
	check("training began", m.mode == "range" and m.dummies(1).size() == 5 and m.dummies(0).size() == 2)
	check("looking down the range", absf(wrapf(main.player.yaw, -PI, PI)) < 0.2)
	await tap(KEY_V); check("V is a quick melee", f.melee_cd > 0.0 and main.player.hands.move != ""); await phys(60)
	await tap(KEY_G); check("G fills the ultimate", f.faith >= 99.0)
	await tap(KEY_T); check("T opens the menu", button("Back to training") != null)
	await press("All foes"); await press_at(main.page.find_child("as_hades", true, false)); check("dummies are Hades", m.dummies(1).all(func(d): return d.hero == "hades"))
	await press("Shoot at me"); await press("Ultimate always ready"); await press("No cooldowns"); await press("Back to training"); check("menu closed", not main.in_menu)
	await phys(150); check("they shoot", f.since_hurt < 2.0 and f.alive); check("ultimate stays ready", f.faith >= 100.0)
	await tap(KEY_T); await press("Hades,"); await press_at(main.page.find_child("as_zeus", true, false)); check("one swapped", m.dummies(1).filter(func(d): return d.hero == "zeus").size() == 1)
	await press("Fight me"); await press("Wrath of Olympus"); await phys(30); check("dummy used its ultimate", m.dummies(1).any(func(d): return d.hero == "zeus" and d.faith < 30.0))
	for d in m.dummies(1): d.set_meta("duty", "still"); d.hurt(9999.0, f)
	check("meter counts", m.last_hit.get("kill", false)); await phys(150); check("dummies come back", m.dummies(1).all(func(d): return d.alive))
	f.hurt(9999.0, null); check("I can't fall", f.alive)
	var sly: Fighter = m.dummies(1)[0]; var patch: Node3D = sly.body.find_child("Underfoot", true, false); var seen := patch.visible; sly.give("hidden", 5.0); await phys(4)
	check("a hidden foe has no shadow underfoot", seen and not patch.visible)
	await tap(KEY_T); await press("Everyone back"); await tap(KEY_ESCAPE); await press("Leave match")
func check(what: String, ok: bool) -> void: print("ok    " if ok else "FAIL  ", what, "   (%.0f s)" % (Time.get_ticks_msec() * 0.001)); bad += int(not ok)
func button(t: String) -> Button:
	for b: Button in main.page.find_children("*", "Button", true, false):
		if b.text.begins_with(t) and b.is_visible_in_tree() and not b.is_queued_for_deletion(): return b
	return null
func press(t: String) -> void:   # a real click where the button is drawn
	await wait(3); var b := button(t)
	if b == null: check("button " + t, false); return
	var p := get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	var mo := InputEventMouseMotion.new(); mo.position = p; mo.global_position = p; Input.parse_input_event(mo); await wait(1)
	for on in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = p; e.global_position = p; Input.parse_input_event(e); await wait(1)
	await wait(4)
func press_at(b: Control) -> void:
	await wait(2); var p := get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	for on in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = p; e.global_position = p; Input.parse_input_event(e); await wait(1)
	await wait(4)
func click(on: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = Vector2(DisplayServer.window_get_size()) * 0.5; Input.parse_input_event(e)
func mid() -> void: for on in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_MIDDLE; e.pressed = on; e.position = Vector2(DisplayServer.window_get_size()) * 0.5; Input.parse_input_event(e)
func hold(k: int, on: bool) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
func tap(k: int) -> void: hold(k, true); await wait(2); hold(k, false); await wait(4)
func wait(n: int) -> void: for i in n: await get_tree().process_frame
func phys(n: int) -> void:   # and at least two pictures, or a slow machine has not read the keys yet
	await wait(2)
	for i in n: await get_tree().physics_frame
