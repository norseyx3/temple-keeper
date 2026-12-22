extends SceneTree
## Pictures of the game. Needs a display: xvfb-run godot --rendering-driver opengl3 --script res://tests/shots.gd -- <folder>
var main
func _initialize() -> void:
	_run.call_deferred()
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + n + ".png")
func wait(n: int) -> void:
	for i in n: await physics_frame
func _run() -> void:
	main = load("res://main.tscn").instantiate()
	main.fast = true
	root.add_child(main)
	await wait(10)
	await snap("1_title")
	main.new_run()
	var h = main.hero
	var o := {"move": Vector2.ZERO, "aim": Vector3(0, 0, -5), "strike": false, "bolt": false, "dash": false, "wrath": false}
	h.bot = func(): return o
	main.temple = ["barracks", "forge", "range"]
	main.enter_chamber(4)
	h.position = Vector3(0, 0, 1)
	h.max_hp = 9999.0; h.hp = 9999.0
	await wait(150)
	h.max_hp = 100.0; h.hp = 72.0; h.wrath = 100.0
	var near = main.foes[0]
	near.position = h.position + Vector3(1.6, 0, -0.8)
	o["aim"] = near.position; o["strike"] = true; o["bolt"] = true
	await wait(8)
	await snap("2_fight")
	h.hp = 100
	for f in main.foes.duplicate(): main.hurt_foe(f, 9999, Vector3.ZERO)
	main.waves = []
	o["strike"] = false
	for i in 400:
		h.hp = 80
		if main.state == "choose": break
		await physics_frame
	main.offers = ["shrine", "gorgon", "prison"]
	main._show_offers()
	await wait(20)
	await snap("3_choose")
	main.choose(0)
	await wait(40)
	await snap("4_consecrated")
	main.enter_chamber(7)
	for i in 600:
		h.hp = 100
		await physics_frame
		if main.foes and main.foes[0].state == "warn" and main.foes[0].t < 0.35: break
	await snap("5_boss")
	quit()
