extends Node
## Pictures for checking by eye. AGON_SHOT="title,select:hades,fp:zeus:koth:20,watch:flash:30" AGON_OUT=/tmp/shots
var main: Node
func _ready() -> void:
	main = get_parent(); Sfx.off = true
	await get_tree().process_frame
	var out := OS.get_environment("AGON_OUT") if OS.has_environment("AGON_OUT") else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(out)
	var i := 0
	for job in OS.get_environment("AGON_SHOT").split(","):
		var a := job.split(":")
		match a[0]:
			"title": main.title(); await wait(4)
			"friends": main.friends(); await wait(4)
			"lobby":
				main.net.host(); main.net.people[2] = {"name": "Damon", "team": 1, "hero": "medusa"}; main.net.people[3] = {"name": "Itzel", "team": 0, "hero": "ah_puch"}
				main.to_lobby(); await wait(6)
			"art": main.your_art(); await wait(4)
			"options": main.options(main.title); await wait(4)
			"select": main.pick = a[1]; main.select(); await wait(8)
			"fp", "act":   # fp:hero:mode:seconds[:key held]
				Settings.mode = a[2]; main.force_map = OS.get_environment("AGON_MAP"); main.begin(a[1])
				var mm: Match = main.m
				if a[0] == "act": mm.clock = 9.9; mm.unlock = 0.1
				await run(float(a[3]), a[1])
				if a.size() > 4 and a[4] == "drill": load("res://scripts/drill_menu.gd").open(main); await wait(3)
				elif a.size() > 4 and a[4] == "help": main.hud.show_help = true; await wait(2)
				elif a.size() > 4:
					Input.action_press(a[4]); await run(float(a[5]) if a.size() > 5 else 0.15, "")
				if mm.me and OS.has_environment("AGON_PING"): var fo: Array = mm.foes(0); mm.show_ping(mm.me, mm.altar_at(), null); mm.show_ping(mm.friends(0)[-1], Vector3.ZERO, fo[0] if fo else null); await run(0.5, "")
				await wait(2)
			"reel":   # reel:mode:seconds : play a while, end the match, show the highlight
				Settings.mode = a[1]; main.force_map = ""; main.begin("hyacinthus"); main.m.clock = 9.9; main.m.unlock = 0.1
				await run(float(a[2]), "x"); print("best ", main.net.best.get("n"), " by ", main.net.best.get("who"), " tape ", main.net.tape.size())
				main.m.finish(0)
				RenderingServer.render_loop_enabled = false
				for k in 60 * 60:
					await get_tree().physics_frame
					if main.reel and main.reel.tick > main.reel.what.at - 6: break
				RenderingServer.render_loop_enabled = true; await wait(3)
				if a.size() > 3 and main.reel: main.reel.stop_now(); await wait(5)
			"watch":
				Settings.mode = a[1]; main.force_map = a[4] if a.size() > 4 else ""; main.begin("zeus", true)
				var c := Camera3D.new(); main.m.add_child(c); c.fov = 60
				c.look_at_from_position(Vector3(0, 46, 40) if a.size() < 4 or a[3] == "top" else Vector3(16, 9, 16), Vector3(0, 0, 0)); c.make_current()
				await run(float(a[2]), ""); await wait(2)
		get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, job.replace(":", "_")]); i += 1
		for k in Settings.DEFAULTS: Input.action_release(k)
		if main.m: main.leave()
	get_tree().quit()
func wait(n: int) -> void:
	for i in n: await RenderingServer.frame_post_draw
func run(secs: float, walk: String) -> void:   # the player follows a bot brain so there is something to see
	var b: Brain = null
	if walk != "" and main.m.me:
		b = Brain.new(); b.setup(main.m.me, 1); main.m.me.add_child(b); main.player.set_physics_process(false)
	RenderingServer.render_loop_enabled = false
	for i in int(secs * 60): await get_tree().physics_frame
	RenderingServer.render_loop_enabled = true
	if b:
		main.player.yaw = b.f.cmd.yaw; main.player.pitch = b.f.cmd.pitch
		b.queue_free(); main.player.was_alive = b.f.alive; main.player.set_physics_process(true)
