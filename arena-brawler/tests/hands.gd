extends Node
## Plays through the screens with real clicks and key presses, as a person would. HUBRIS_TEST=hands (tools/hands_test.sh)
var main: Node
var bad := 0
func _ready() -> void:
	Epic.file = ""; main = get_parent(); get_viewport().scaling_3d_scale = 0.25; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; Sfx.off = true; get_tree().create_timer(290.0).timeout.connect(func(): print("FAIL  got stuck"); get_tree().quit()); Settings.boons = true; Settings.size = 1; Settings.map = "olympus"; Settings.pad = false
	main.title(); await wait(8)
	if OS.get_environment("HUBRIS_PART") == "friends": await friends(); print("fails: ", bad); get_tree().quit(); return
	await press("How to play"); check("how page", button("Back") != null); await press("Back")
	await press("Your art"); check("art page", button("Load again") != null); await press("Load again"); await press("Back")
	await press("Options"); check("options", button("Done") != null)
	await press("Q"); await tap(KEY_Z); check("Q became Z", Settings.key_name("q") == "Z"); await press("Reset keys"); check("keys reset", Settings.key_name("q") == "Q"); await press("Done")
	await press("Play"); check("ranked is closed", main.page.find_child("mode_ranked", true, false).disabled); await shot("play"); await press_at(main.page.find_child("mode_against_bots", true, false)); check("champion select", button("Fight") != null)
	await press_at(main.page.find_child("pick_raijin", true, false)); check("picked Raijin", main.pick == "raijin")
	await press(MapData.ALL[Settings.map].name if Settings.map in MapData.ALL else "Any arena"); check("arena page", main.page.find_child("arena_duat", true, false) != null); await tap(KEY_ESCAPE); check("Esc goes back", button("Fight") != null); await press(MapData.ALL[Settings.map].name if Settings.map in MapData.ALL else "Any arena"); await press_at(main.page.find_child("arena_olympus", true, false)); check("picked an arena", Settings.map == "olympus" and button("Steps of Olympus") != null)
	await press("2v2"); check("2v2", Settings.size == 2); await press("Fierce"); await press("Fight"); await shown(); await wait(10)
	var s: Sim = main.sim; check("match began", main.hud != null and s.bodies.size() == 4)
	check("boons offered", s.state == Sim.BOON); await click_at(main.hud.cards[1].get_center()); check("a click takes a boon", s.bodies[0].boons.size() == 1)
	for i in 900:
		await phys(1)
		if s.state == Sim.FIGHT: break
	check("the fight starts", s.state == Sim.FIGHT)
	main.brains.clear(); var b: Body = s.bodies[0]; for o in s.bodies: o.cmd.move = Vector2.ZERO; o.cmd.hold = 0; o.cmd.press = 0
	for k in [[KEY_W, Vector2.UP], [KEY_S, Vector2.DOWN], [KEY_A, Vector2.LEFT], [KEY_D, Vector2.RIGHT]]:
		b.pos = s.map.spot(s.map.orb + Vector2(0, 3), 0.5); await phys(5); var at := b.pos; hold(k[0], true); await phys(20); hold(k[0], false); check("%s walks" % OS.get_keycode_string(k[0]), (b.pos - at).dot(k[1]) > 0.5); await phys(5)
	for d in [Vector2(250, 0), Vector2(-250, 0), Vector2(0, -150), Vector2(0, 120)]:
		var from: Vector2 = main.view.cam.unproject_position(Vector3(b.pos.x, 0, b.pos.y)); move_to(from + d * 0.6); await wait(3); await phys(6)
		check("aims to the cursor %s" % d, b.cmd.aim.distance_to(b.pos) > 0.5 and (b.cmd.aim - b.pos).normalized().dot(d.normalized()) > 0.85)
	var e: Body = s.bodies.filter(func(o): return o.team == 1)[0]
	for x in [["m1", MOUSE_BUTTON_LEFT], ["m2", MOUSE_BUTTON_RIGHT], ["space", KEY_SPACE], ["q", KEY_Q], ["e", KEY_E], ["r", KEY_R], ["ex1", KEY_1], ["ex2", KEY_2], ["f", KEY_F]]:
		b.energy = b.full; b.hp = b.max_hp; b.cd[x[0]] = 0.0; b.pos = s.map.spot(s.map.orb + Vector2(-4, 5), 0.5); e.pos = b.pos + Vector2(2, 0); e.hp = e.max_hp; await phys(60); move_to(main.view.cam.unproject_position(Vector3(e.pos.x, 0, e.pos.y))); await wait(2); var u: int = b.tally.get("used", {}).get(x[0], 0)
		if x[0].begins_with("m"): button_down(x[1], true); await phys(8); button_down(x[1], false)
		else: hold(x[1], true); await phys(8); hold(x[1], false)
		await phys(50); check("%s works" % x[0], b.cd[x[0]] > 0.0 or b.energy < 90.0 or b.tally.dmg > 0.0)
	b.mark_t = 0.0; await tap(KEY_G); await phys(3); check("G calls out", main.hud.marks.size() == 1)
	hold(KEY_TAB, true); await phys(5); check("Tab shows the score", main.hud.show_score); hold(KEY_TAB, false)
	await tap(KEY_F1); check("F1 opens", main.hud.show_help); await tap(KEY_F1); check("F1 closes", not main.hud.show_help)
	await tap(KEY_ESCAPE); check("Esc pauses", main.paused); var c := s.clock; await phys(20); check("clock stands still", s.clock == c)
	await press("Options"); await press("Done"); await press("Go on"); check("resumed", not main.paused and Input.mouse_mode == Input.MOUSE_MODE_HIDDEN)
	await tap(KEY_ESCAPE); await press("Start over"); check("a new match", main.sim != s and main.sim != null); s = main.sim
	await tap(KEY_ESCAPE); await press("Change champion"); check("select again", button("Fight") != null); await press("Fight"); await shown(); s = main.sim
	s.score[0] = 2; var frames := 0
	while button("Again") == null and frames < 3000:
		frames += 1; await phys(1)
		if s.state == Sim.FIGHT: for o in s.bodies: if o.team == 1 and o.alive: s.hurt(o, 9999.0, s.bodies[0])
	check("the end screen", button("Again") != null); check("written down", Profile.games.size() == 1 and Profile.games[0].won and Profile.games[0].mode == "bots" and Profile.games[0].hero == "raijin"); await press("Again"); await shown(); check("again", main.sim != s and main.hud != null)
	await tap(KEY_ESCAPE); await press("Leave"); check("title", button("Practice") != null)
	await press("Profile"); check("profile", main.page.find_child("name", true, false).text == Settings.name and Settings.name.begins_with("Mortal")); await press("Champions"); await press_at(main.page.find_child("mode_casual", true, false)); await press_at(main.page.find_child("mode_all", true, false)); await shot("profile"); await tap(KEY_ESCAPE); check("title from the profile", button("Practice") != null)
	check("no labours on the title", button("The Twelve Labours") == null); main.labours(); await wait(3); check("labours page", button("Fighting as " + Heroes.DATA[main.pick].name) != null); await press("Fighting as " + Heroes.DATA[main.pick].name); await press_at(main.page.find_child("pick_skadi", true, false)); check("back with Skadi", button("Fighting as Skadi") != null)
	await press_at(main.page.find_child("labour_hydra", true, false)); await wait(10); s = main.sim; check("the hydra", s.labour != null and s.bodies[0].hero == "skadi" and s.bodies.filter(func(o): return o.away).size() == 6)
	main.brains.clear(); for i in 1500:
		await phys(1)
		if s.state == Sim.FIGHT and i % 20 == 0: for o in s.bodies: if o.team == 1 and o.alive: o.st = {}; s.hurt(o, 9999.0, s.bodies[0])
		if main.over: break
	await wait(3); check("a labour done", button("Next: Ceryneian Hind") != null and Labours.done("hydra") >= 0); await press("All labours"); await tap(KEY_ESCAPE); check("title from the labours", button("Practice") != null)
	await press("Practice"); check("practice", main.sim.practice and main.hud != null); await phys(200); check("it is running", main.sim.state == Sim.FIGHT)
	await range_tests()
	await tap(KEY_ESCAPE); await press("Leave"); Settings.binds = Settings.DEFAULTS.duplicate(true)
	print("fails: ", bad); get_tree().quit()
func range_tests() -> void:
	var s: Sim = main.sim; check("six dummies", s.bodies.size() == 7); var b: Body = s.bodies[0]; var hp := s.bodies[4].hp + s.bodies[5].hp; await phys(150); check("two of them spar", s.bodies[4].hp + s.bodies[5].hp != hp); check("their blows are not yours", main.range_.counts.values().all(func(c): return absf(c.sum) < 0.01))
	b.energy = 0.0; b.cd["q"] = 5.0; await tap(KEY_T); await phys(2); check("T refills", b.energy > 99.0 and b.cd["q"] <= 0.0)
	await tap(KEY_Y); b.cd["q"] = 5.0; await phys(3); check("Y: no cooldowns", b.cd["q"] <= 0.0 and main.range_.free); await tap(KEY_Y); check("Y again: cooldowns", not main.range_.free)
	var at := b.pos; var t := s.time; await tap(KEY_TAB); check("Tab opens the row of champions", main.picking()); await press_at(main.page.find_child("pick_thor", true, false)); await phys(3)
	check("switched on the spot", main.sim == s and s.time >= t and s.bodies[0].hero == "thor" and s.bodies[0].pos.distance_to(at) < 0.5 and not main.picking() and not main.paused)
	var d := Settings.zoom; var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_UP; e.pressed = true; e.position = Vector2(600, 300); Input.parse_input_event(e); await phys(3); check("the wheel zooms in", Settings.zoom < d); Settings.zoom = d
func friends() -> void:
	await press("Play"); await press_at(main.page.find_child("mode_casual", true, false)); for i in 200: if Net.role != Net.HOST: await phys(1)
	check("in the queue", Net.role == Net.HOST and main.net.stage == "queue"); await shot("queue"); await press("Cancel"); check("out of it", Net.role == Net.OFF and main.online.want == "")
	await press_at(main.page.find_child("mode_casual", true, false)); for i in 200: if Net.role != Net.HOST: await phys(1)
	await press("Start with bots now"); await chosen("skadi"); check("casual is three a side", main.sim != null and main.sim.bodies.size() == 6 and main.sim.bodies[main.me].hero == "skadi"); await tap(KEY_ESCAPE); check("nobody ends the queue's match", button("End the match") == null); await press("Leave"); check("play page", main.page.find_child("mode_casual", true, false) != null)
	await press_at(main.page.find_child("mode_with_friends", true, false)); check("friends page", button("Host a game") != null); await shot("friends")
	await press("Host a game"); check("lobby", button("Start the match") != null)
	await press("Join this side"); check("changed side", main.net.people[1].team == 1); await press("3v3"); check("size turns", main.net.rules.size == 1); await press("1v1"); check("2v2", main.net.rules.size == 2)
	await press("Fair bots"); await press("Any arena"); await press_at(main.page.find_child("arena_yggdrasil", true, false)); check("picked an arena", main.net.rules.map == "yggdrasil" and button("Roots of Yggdrasil") != null); await shot("lobby"); await press("Start the match"); await chosen("wukong"); await wait(5); var s: Sim = main.sim
	check("match began", main.hud != null and s.bodies.size() == 4 and s.bodies[main.me].hero == "wukong" and s.bodies[main.me].team == 1)
	await click_at(main.hud.cards[0].get_center()); check("a click takes a boon", s.bodies[main.me].boons.size() == 1)
	for i in 900:
		await phys(1)
		if s.state == Sim.FIGHT: break
	var b: Body = s.bodies[main.me]; var at := b.pos; hold(KEY_A, true); await phys(20); hold(KEY_A, false); check("A walks", b.pos.x < at.x - 0.4)
	await tap(KEY_ESCAPE); check("menu", button("End the match") != null); var c := s.time; await phys(20); check("the fight goes on", s.time > c); await press("Go on"); check("menu gone", main.page == null)
	s.score = [0, 2]
	for i in 3000:
		await phys(1)
		if s.state == Sim.FIGHT: for o in s.bodies: if o.team == 0 and o.alive: s.hurt(o, 9999.0, b)
		if main.over: break
	await wait(3); check("the end", button("Back to the lobby") != null); await press("Back to the lobby"); check("lobby again", button("Start the match") != null)
	await press("Leave"); check("friends page again", button("Host a game") != null and Net.role == Net.OFF); main.page.get_meta("box").text = "127.0.0.1:9"; await press("Join"); check("calling", button("Stop") != null); await press("Stop"); check("back on the page", button("Host a game") != null); await press("Back"); await press("Back"); check("title again", button("Quit") != null)
func shown() -> void:   # both sides are being shown: a key goes past it
	await wait(20); check("both sides are shown", main.page is Versus and main.page.men[0].size() == Settings.size); await tap(KEY_ESCAPE); await wait(3); check("and it can be skipped", main.page == null and main.sim != null)
func chosen(hero: String) -> void:   # the champion select, and the showing after it
	await wait(3); check("choosing", main.net.stage == "pick" and main.online.at == "pick"); await press_at(main.page.find_child("pick_" + hero, true, false)); check("looks at " + hero, main.net.people[1].hero == hero and not main.net.people[1].locked); await press("Lock in"); check("locked", main.net.people[1].locked)
	for i in 200: if not main.page is Versus: await phys(1)
	check("everybody is shown", main.page is Versus); await tap(KEY_ESCAPE); check("nobody skips it for the others", main.page is Versus)
	for i in 700: if main.hud == null: await phys(1)
	check("then it begins", main.hud != null and main.page == null)
func shot(n: String) -> void:
	if OS.has_environment("HUBRIS_OUT"): await wait(3); get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("HUBRIS_OUT"), n])
func check(what: String, ok: bool) -> void: print("ok    " if ok else "FAIL  ", what); bad += int(not ok)
func button(t: String) -> Button:
	if main.page == null: return null
	for b: Button in main.page.find_children("*", "Button", true, false):
		if b.text.begins_with(t) and b.is_visible_in_tree() and not b.is_queued_for_deletion(): return b
	return null
func press(t: String) -> void:
	await wait(3); var b := button(t)
	if b == null: check("button " + t, false); return
	await press_at(b)
func press_at(b: Control) -> void:
	if b == null: check("control missing", false); return
	var p := b.get_global_rect().get_center(); check("on screen", get_viewport().get_visible_rect().encloses(b.get_global_rect())); await click_at(p)
	while main.going: await wait(1)   # the dark before a match
func click_at(p: Vector2) -> void: move_to(p); await wait(1); button_down(MOUSE_BUTTON_LEFT, true, p); await wait(1); button_down(MOUSE_BUTTON_LEFT, false, p); await wait(4)
var at_p := Vector2.ZERO
func move_to(p: Vector2) -> void: at_p = get_viewport().get_screen_transform() * p; Input.warp_mouse(at_p); var mo := InputEventMouseMotion.new(); mo.position = at_p; mo.global_position = at_p; mo.relative = Vector2(5, 5); Input.parse_input_event(mo)
func button_down(i: int, on: bool, _p := Vector2.ZERO) -> void: var e := InputEventMouseButton.new(); e.button_index = i as MouseButton; e.pressed = on; e.position = at_p; e.global_position = at_p; Input.parse_input_event(e)
func hold(k: int, on: bool) -> void: var e := InputEventKey.new(); e.keycode = k as Key; e.physical_keycode = k as Key; e.pressed = on; Input.parse_input_event(e)
func tap(k: int) -> void: hold(k, true); await wait(2); hold(k, false); await wait(4)
func wait(n: int) -> void: for i in n: await get_tree().process_frame
func phys(n: int) -> void:   # drawing is off meanwhile, which makes this quick
	RenderingServer.render_loop_enabled = false
	for i in n: await get_tree().physics_frame
	RenderingServer.render_loop_enabled = true
