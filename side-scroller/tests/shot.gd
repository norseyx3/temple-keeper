extends SceneTree
## Takes pictures of the running game.
## xvfb-run -a godot --rendering-driver opengl3 --fixed-fps 60 --script res://tests/shot.gd -- OUTDIR spec...
## spec: name:room:tileX:tileY[:do]   do = title | talk | found | map | satchel | boss | wide | swing | pause | card
var main: Node
var g: Node

func _initialize() -> void:
	_go.call_deferred()

func _wait(n: int) -> void:
	# Skip drawing while the scene plays on: this machine draws slowly
	RenderingServer.render_loop_enabled = false
	for i in n: await physics_frame
	RenderingServer.render_loop_enabled = true

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	g = root.get_node("G")
	g.saving_on = false
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _wait(5)
	for s in args.slice(1):
		var p := s.split(":")
		var what := p[4] if p.size() > 4 else ""
		main.playing = what != "title"
		main.player.visible = main.playing
		main.player.locked = false
		main.player.resting = false
		main.ui.speaker = ""
		main.ui.set_mode("title" if what == "title" else "play")
		g.set_flag("begun")
		if what == "met":
			for id: String in main.STAGES: g.flags["boss_" + id] = true
		if what in ["map", "satchel"]:
			for id: String in load("res://scripts/world.gd").rooms: g.visited[id] = true
			g.charms = load("res://scripts/story.gd").CHARMS.keys()
			g.worn = ["reed", "fruit"]
			for k: String in load("res://scripts/story.gd").POWERS: g.flags["power:" + k] = true
		g.memory = 70.0
		main.fade = 0.0
		main.fade_to = 0.0
		main.enter_room(p[1], Vector2(int(p[2]), int(p[3])))
		main.player.inv_t = 0.0
		main.ui.region_t = 0.0
		await _wait(40)
		match what:
			"talk":
				main.use(main.near)
				main.ui.shown = 999.0
				main.ui._next_line()
				await _wait(1)
				main.ui.shown = 999.0
				await _wait(3)
			"found":
				main.gain_power("dash")
				await _wait(70)
			"map", "satchel", "pause":
				main.ui.set_mode(what)
				await _wait(10)
			"flood":
				for id: String in load("res://scripts/story.gd").NAMES: g.flags["met_" + id] = true
				await _wait(20)
				main.boss.hp = 200.0
				main.boss._choose()
				await _wait(110)
			"ending":
				for id: String in load("res://scripts/story.gd").NAMES: g.flags["met_" + id] = true
				main.ui.set_mode("ending")
				main.ui.end_page = int(p[5])
				await _wait(110)
			"songs":
				for id: String in main.STAGES: g.flags["boss_" + id] = true
				g.flags["best:monychus"] = 71.4
				main.ui.set_mode("songs")
				await _wait(10)
			"shop":
				g.obols = 180
				main.ui.set_mode("shop")
				main.ui.rumour = main.rumour()
				await _wait(10)
			"roots":
				for id: String in load("res://scripts/world.gd").rooms: g.visited[id] = true
				main.player.resting = true
				main.ui.set_mode("map")
				main.ui.pick = 3
				await _wait(10)
			"card":
				main.ui.region_card(main.pal.name)
				await _wait(70)
			"boss":
				await _wait(150 + (int(p[5]) if p.size() > 5 else 0))
				if p.size() > 6:
					# Show one move of the dancer, some frames in
					main.boss.move = p[6]
					main.boss.step_n = 0
					main.boss.hop = 1.0
					await _wait(int(p[7]))
			"swing":
				main.player.atk_buf = 0.1
				await _wait(4)
			"wide":
				var z := minf(1280.0 / (main.grid.w * 48.0), 720.0 / (main.grid.h * 48.0))
				main.cam.zoom = Vector2(z, z)
				main.set_physics_process(false)
				main.cam.position = Vector2(main.grid.w, main.grid.h) * 24.0
				await _wait(3)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(args[0] + "/" + p[0] + ".png")
		main.cam.zoom = Vector2.ONE
		main.set_physics_process(true)
	quit()
