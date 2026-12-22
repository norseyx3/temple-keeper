extends SceneTree
## Quick rule checks:  godot --headless --fixed-fps 60 --script res://tests/checks.gd
var main
var bad := 0
func _initialize() -> void: _run.call_deferred()
func ok(what: String, yes: bool) -> void:
	if not yes: bad += 1
	print(("ok    " if yes else "FAIL  ") + what)
func key(k: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k; e.keycode = k; e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func button(b: int, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b; e.pressed = down; e.position = Vector2(800, 300)
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func wait(n: int) -> void:
	for i in n: await physics_frame
func arena(rooms: Array) -> Hero:
	main.temple = rooms
	main.enter_chamber(1)
	main.waves = [["raider"]]
	main.pillars = []
	main._wave_gap = 9999.0
	main.hero.position = Vector3.ZERO
	main.hero.safe = 0.0
	return main.hero
func dummy(at: Vector3, kind := "raider") -> Foe:
	var f: Foe = main.spawn(kind)
	f.state = "rest"; f.t = 999.0; f.scale = Vector3.ONE
	f.position = at
	return f
func _run() -> void:
	main = load("res://main.tscn").instantiate()
	main.fast = true
	root.add_child(main)
	await wait(3)
	ok("title first", main.state == "title")
	key(KEY_ENTER, true); key(KEY_ENTER, false)
	await wait(3)
	ok("Enter starts a run", main.state == "fight" and main.chamber == 1)
	var h := arena([])
	key(KEY_D, true); await wait(20); key(KEY_D, false)
	ok("D moves right", h.position.x > 1.0)
	h.position = Vector3.ZERO
	key(KEY_W, true); key(KEY_SPACE, true); await wait(4)
	ok("Space dashes and nothing can hurt him", h.dash_left > 0.0 and not h.hurt(50, Vector3.ZERO))
	await wait(20); key(KEY_SPACE, false); key(KEY_W, false)
	ok("dash covers ground", h.position.z < -3.5)
	h = arena([])
	var f := dummy(Vector3(0, 0, -1.2)); var hp := f.hp
	button(MOUSE_BUTTON_LEFT, true); await wait(4); button(MOUSE_BUTTON_LEFT, false)
	ok("left button strikes for 12", is_equal_approx(hp - f.hp, 12.0))
	button(MOUSE_BUTTON_RIGHT, true); await wait(2); button(MOUSE_BUTTON_RIGHT, false)
	ok("right button spends a thunderbolt", h.bolts == 1 and main.shots.size() == 1)
	await wait(200); ok("thunderbolt comes back", h.bolts == 2)
	ok("being hit hurts, then gives a moment's safety", h.hurt(10, Vector3.ONE) and h.hp == 90.0 and not h.hurt(10, Vector3.ONE))
	h.wrath = 100.0; f = dummy(Vector3(3, 0, 0)); f.max_hp = 500; f.hp = 500
	key(KEY_Q, true); await wait(3); key(KEY_Q, false)
	ok("Q unleashes Wrath", f.hp == 440.0 and h.wrath == 0.0)
	key(KEY_ESCAPE, true); key(KEY_ESCAPE, false); await wait(2)
	var t0: float = main.stats["time"]; await wait(10)
	ok("Esc pauses", main.paused and main.stats["time"] == t0)
	key(KEY_ESCAPE, true); key(KEY_ESCAPE, false); await wait(2); ok("Esc carries on", not main.paused)
	h = arena(["barracks", "range"]); ok("Barracks and Range bring allies", main.allies.size() == 2)
	h = arena(["prison"]); f = dummy(Vector3(3, 0, 0)); main.hurt_foe(f, 999, Vector3.ZERO)
	ok("Penitentiary turns the first foe slain", main.allies.size() == 1)
	h = arena(["shrine"]); ok("Shrine: three thunderbolts", h.bolt_max() == 3)
	h = arena(["grove", "dormitory"]); h.reborn = false; h.hurt(999, Vector3.ONE)
	ok("Second Dawn saves him once", h.hp == 30.0 and not h.dead)
	h.safe = 0.0; h.hurt(999, Vector3.ONE); ok("but only once", h.dead); h.dead = false; h.hp = 100
	h = arena(["gorgon", "range"]); main.allies.clear(); f = dummy(Vector3(3, 0, 0)); f.max_hp = 100; f.hp = 100; f.stagger(1.0); main.hurt_foe(f, 10, Vector3.ZERO)
	ok("Shatter: stunned foes take 40% more", is_equal_approx(f.hp, 86.0))
	h = arena(["statue"]); f = dummy(Vector3(0, 0, -2)); hp = f.hp
	key(KEY_W, true); key(KEY_SPACE, true); await wait(12); key(KEY_W, false); key(KEY_SPACE, false)
	ok("Statue: dashing through shocks for 18", is_equal_approx(hp - f.hp, 18.0))
	ok("a link is only announced when it completes", Rites.link_with("forge", ["barracks"]).size() > 0 and Rites.link_with("range", ["barracks", "forge"]).is_empty())
	for id in Rites.INFO: ok("art for " + id, ResourceLoader.exists("res://art/%s.png" % Rites.INFO[id]["floor"]))
	main.enter_chamber(7); f = main.spawn("minotaur"); f.state = "charge"; f.dir = Vector3.RIGHT; f._left = 11.0; f.position = Vector3(0, 0, -2); f.scale = Vector3.ONE
	h.position = Vector3(0, 0, 5); await wait(40)
	ok("Minotaur is dazed by a pillar and breaks it", f.stun > 0.0 and main.pillars.size() == 3)
	h.hurt(9999, Vector3.ONE); h.safe = 0.0; h.hurt(9999, Vector3.ONE); await wait(2); ok("death ends the run", main.state == "dead")
	key(KEY_ENTER, true); key(KEY_ENTER, false); await wait(2); ok("Enter starts another, with nothing carried over", main.state == "fight" and main.temple.is_empty() and main.hero.hp == 100.0)
	print("%d failed" % bad)
	quit(bad)
