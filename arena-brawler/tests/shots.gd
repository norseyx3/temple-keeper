extends Node
## Pictures for checking by eye. HUBRIS_TEST=shots HUBRIS_SHOT="title;select:thoth;fight:raijin:12;boons:raijin;end" HUBRIS_OUT=/tmp/shots
var main: Node
func _ready() -> void:
	main = get_parent(); Sfx.off = true; await wait(3)
	var out := OS.get_environment("HUBRIS_OUT") if OS.has_environment("HUBRIS_OUT") else "/tmp/shots"; DirAccess.make_dir_recursive_absolute(out); var i := 0
	for job in OS.get_environment("HUBRIS_SHOT").split(";"):
		var a := job.split(":")
		match a[0]:
			"title": main.title(); await run(4.0)
			"select": main.leave(); main.pick = a[1]; main.select()
			"how": main.how()
			"options": main.options(main.title)
			"art": main.your_art()
			"practice": main.begin(a[1], true); await run(0.5)
			"boons": Settings.size = 3; Settings.boons = true; main.begin(a[1]); await run(0.5)
			"fight": seed(int(a[2]) * 7 + 3); Settings.map = a[3] if a.size() > 3 else ""; fight(a[1]); await run(float(a[2])); main.hud.show_help = a.size() > 4
			"calls":   # what call-outs look like
				Settings.map = "olympus"; Settings.size = 3; fight("thoth"); await run(6.0); var q: Sim = main.sim; var o: Body = q.bodies.filter(func(x): return x.team == 1)[0]
				q.ev.append(["mark", 1, o.id, q.bodies[0].pos + Vector2(-4, -3)]); q.ev.append(["mark", 2, -1, q.bodies[0].pos + Vector2(30, 2)]); q.ev.append(["mark", 0, -1, q.bodies[0].pos + Vector2(4, -4)]); await run(0.4)
			"use":   # use:hero:slot:seconds after : one ability against three foes close by
				Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; main.begin(a[1]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0; seed(4)
				for b in main.brains: b.stay = true
				for b in s.bodies: b.pos = Vector2(-7, 2.4) + (Vector2(4.0, -1.6 + b.id * 1.5 - 3.6) if b.team == 1 else Vector2(0, b.id * 2.2)); b.was = b.pos
				var me: Body = s.bodies[0]; me.energy = 100; main.view.focus = Vector3(-4, 0, 3); main.view.me = 3 if a.size() > 4 else 0; main.hud.visible = false; main.set_physics_process(false)
				for k in int((float(a[3]) + me.cast_time(a[2])) * 60): me.cmd.aim = s.bodies[4].pos; me.cmd.press = (1 << Body.SLOTS.find(a[2])) if k == 1 else 0; s.step(); main.view.hear(s.ev); s.ev.clear(); RenderingServer.render_loop_enabled = false; await get_tree().process_frame
				RenderingServer.render_loop_enabled = true
			"orb":   # orb:blows : the ambrosia after so many blows
				Settings.map = "olympus"; Settings.size = 1; Settings.boons = false; main.begin("thor"); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0; s.orb.hp = Sim.ORB_HP
				for b in main.brains: b.stay = true
				s.bodies[0].pos = s.orb.pos + Vector2(-2.2, 0.8); s.bodies[0].face = Vector2(1, -0.3).normalized(); s.bodies[0].cmd.aim = s.orb.pos; s.bodies[0].was = s.bodies[0].pos; main.set_physics_process(false); main.view.focus = View.v3(s.orb.pos); main.view._camera(0.0, true); main.view.still = true; main.hud.word_t = 0.0; await wait(8)
				for k in int(a[1]): s.hit_orb(s.bodies[0], 14.0); await wait(4)
				main.view.hear(s.ev); s.ev.clear(); main.hud.word_t = 0.0
			"faces": pass
			"thrown":   # everything that is thrown or set down, side by side
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v)
				for k in Art.SHOTS.size(): var x := Fx.shot(Art.SHOTS[k]); v.add_child(x); x.position = Vector3((k % 12 - 5.5) * 2.0, 3.6 - (k / 12) * 2.1, 0); x.rotation = Vector3(0.75, 0.6, 0)
				var ex := [Fx.turret(), Fx.web(0.9), Fx.nest()]
				for k in ex.size(): v.add_child(ex[k]); ex[k].position = Vector3(-9 + k * 2.6, -5.6, 0); ex[k].rotation = Vector3(0.75, 0.6, 0)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, -0.6, 20); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 13.5; c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_thrown.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"close":   # close:hero : the model, large
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := Heroes.ORDER if a[1] == "all" else [a[1]]
				for k in hs.size():
					for side in 2: var x := Art.model(Heroes.DATA[hs[k]].model); v.add_child(x); x.position = Vector3((k - (hs.size() - 1) * 0.5) * 1.35, 1.3 - side * 1.9, 0); x.scale = Vector3.ONE * 1.5 / 1.0; x.rotation.y = PI - 0.5 if side == 0 else 0.6; var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false); ap.play(ap.get_animation_list()[0]); for n in ap.get_animation_list(): if "idle" in n: ap.play(n)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 1.4, 9); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 4.6; c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_close.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"line":   # line:front or line:above[:a,b,c] : everybody on a dark floor, as large as each other's true size
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := Heroes.ORDER if a.size() < 3 else Array(a[2].split(",")); var across := mini(11 if hs.size() > 12 else 6, hs.size()); var up := a[1] == "above"
				for k in hs.size():
					var d: Dictionary = Heroes.DATA[hs[k]]; var x := FighterModel.new(); v.add_child(x); x.friendly = true; x.setup(d.model, d.h * Fighter.BIG, d.top / 16.0); x.position = Vector3((k % across - (across - 1) * 0.5) * 2.6, 0.0 if up else -(k / across) * 3.4, (k / across) * 4.0 if up else 0.0); x.rotation.y = PI + (0.45 if k % 2 else -0.45)
				var c := Camera3D.new(); v.add_child(c); var n := ceili(hs.size() / float(across)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = maxf(across * 2.6 * 0.5625, n * 3.5) + 0.4
				if up: c.rotation.x = -deg_to_rad(56); c.position = Vector3(0, 0.9, (n - 1) * 2.0) + c.basis.z * 30.0
				else: c.position = Vector3(0, 1.4 - (n - 1) * 1.7, 30)
				c.make_current(); await wait(6); get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, "_".join(a).left(20)]); i += 1; v.queue_free(); await wait(1); continue
			"end": Settings.map = ""; fight("xochipilli"); await run(4.0); main.sim.score = [3, 1]; main.finish()
		await wait(2); get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, "_".join(a)]); print("shot ", job); i += 1
	get_tree().quit()

func fight(h: String) -> void:
	Settings.size = 3; Settings.boons = false; main.begin(h); main.sim.clock = 0.1
	main.brains.append(Brain.new(main.sim.bodies[0], main.sim, 2)); main.set_meta("auto", true)
func wait(n: int) -> void: for k in n: await get_tree().process_frame
func run(secs: float) -> void:   # play on without drawing each frame
	main.set_physics_process(false); RenderingServer.render_loop_enabled = false
	for k in int(secs * 60):
		var s: Sim = main.sim
		for b in main.brains: b.tick(Sim.DT)
		s.step(); if main.view: main.view.cursor = s.bodies[0].cmd.aim; main.view.hear(s.ev)
		s.ev.clear()
		if k % 2 == 0: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
