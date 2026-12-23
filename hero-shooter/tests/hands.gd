extends Node
## Plays through the screens with real clicks and key presses, as a person would. AGON_HANDS=1
var main: Node
var bad := 0
func _ready() -> void:
	main = get_parent(); Sfx.off = true
	await wait(8)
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
	await tap(KEY_ESCAPE); check("Esc pauses", main.in_menu)
	await press("Options"); check("options", button("Done") != null); await press("Done"); check("back to pause", button("Back to the fight") != null)
	await press("Back to the fight"); check("resumed", not main.in_menu and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	f.respawn_in = 9.0; f.hurt(99999.0, null); await wait(4); await tap(KEY_H); check("H opens hero screen when fallen", main.in_menu)
	main.pick = "atalanta" if f.hero != "atalanta" else "zeus"; main.show_hero(); await press("Change to this hero"); check("hero changed", f.hero == main.pick)
	m.finish(0)
	for i in 1500:
		await wait(1)
		if button("Fight again") != null: break
	check("end screen", button("Fight again") != null); await press("Fight again"); check("again", main.m != null and main.m != m and main.m.state == Match.READY)
	await tap(KEY_ESCAPE); await press("Leave match"); check("title", button("Flashpoint") != null)
	await press("Play with friends"); await press("Host a match"); check("lobby", button("Start the match") != null)
	await press("Change hero"); main.pick = "medusa"; await press("Take this hero"); check("lobby hero", main.net.people[1].hero == "medusa"); check("lobby again", button("Start the match") != null)
	await press("Mode:"); await press("Switch sides"); await press("Start the match"); await wait(10); check("hosted match", main.m != null and main.m.mode == "flash" and main.m.me.team == 1)
	await tap(KEY_ESCAPE); await press("Leave match"); check("title", button("Flashpoint") != null)
	print("fails: ", bad); get_tree().quit()
func check(what: String, ok: bool) -> void: print("ok    " if ok else "FAIL  ", what); bad += int(not ok)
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
func click(on: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = Vector2(DisplayServer.window_get_size()) * 0.5; Input.parse_input_event(e)
func mid() -> void: for on in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_MIDDLE; e.pressed = on; e.position = Vector2(DisplayServer.window_get_size()) * 0.5; Input.parse_input_event(e)
func hold(k: int, on: bool) -> void: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = on; Input.parse_input_event(e)
func tap(k: int) -> void: hold(k, true); await wait(2); hold(k, false); await wait(4)
func wait(n: int) -> void: for i in n: await get_tree().process_frame
func phys(n: int) -> void: for i in n: await get_tree().physics_frame
