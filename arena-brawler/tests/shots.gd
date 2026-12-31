extends Node
## Pictures for checking by eye. HUBRIS_TEST=shots HUBRIS_SHOT="title;select:thoth;fight:raijin:12;boons:raijin;end" HUBRIS_OUT=/tmp/shots
var main: Node
func _ready() -> void:
	Epic.file = ""; main = get_parent(); Sfx.off = true; await wait(3)
	var out := OS.get_environment("HUBRIS_OUT") if OS.has_environment("HUBRIS_OUT") else "/tmp/shots"; DirAccess.make_dir_recursive_absolute(out); var i := 0
	for job in OS.get_environment("HUBRIS_SHOT").split(";"):
		var a := job.split(":")
		Warm.skip = not a[0] in ["hitch", "clock"]
		match a[0]:
			"cover": seed(int(a[1])); main.title(); await run(float(a[2])); main.page.visible = false; await run(0.1)   # the picture behind the browser page
			"title": main.title(); await run(4.0)
			"codex": Codex.last = a[1] if a.size() > 1 else "hyacinthus"; main.backdrop(); Codex.open(main, main.title); await wait(40)
			"select":   # select:hero[:secs[:words]] : the words typed into the search box
				main.leave(); main.pick = a[1]; main.select()
				if a.size() > 3: var f: Finder = main.page.find_children("*", "HBoxContainer", true, false).filter(func(n): return n is Finder)[0]; f.box.text = a[3]; f.sift()
				await wait(int(60 * float(a[2])) if a.size() > 2 else 16)
			"how": main.how(); await wait(16)
			"options": main.options(main.title); await wait(16)
			"runes": main.backdrop(); main.rune_page(main.select); await wait(30)
			"arenas": main.backdrop(); main.arena_page("duat", func(m): pass); await wait(30)
			"art": main.your_art()
			"sheet":   # sheet:slot:from:to[:seconds after][:map] : one moment of everybody's ability, nine to a row, to see which ones look alike
				var from := int(a[2]); var to := mini(int(a[3]), Heroes.ORDER.size()); var rows := ceili((to - from) / 9.0); var strip := Image.create(9 * 210, rows * 170, false, Image.FORMAT_RGB8); var sl := a[1]
				for n in range(from, to):
					var h: String = Heroes.ORDER[n]; RenderingServer.render_loop_enabled = false; Settings.map = a[5] if a.size() > 5 else "olympus"; Settings.size = 2; Settings.boons = false; seed(3); main.begin(h); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0
					for q in main.get_children(): if q is CanvasLayer and q.layer == 9: q.visible = false
					for b in main.brains: b.stay = true
					var me: Body = s.bodies[0]; me.energy = me.full; var ab: Dictionary = me.abil[sl]; var friend: bool = ab.kind == "friend"; me.pos = s.map.orb + Vector2(-2.4, 4.8)
					var near := 2.2 if ab.kind == "swing" else 4.2
					for b in s.bodies: if b != me: b.pos = me.pos + (Vector2(near if friend else -1.2, -0.2 if friend else -1.8) if b.team == 0 else Vector2(near, (b.id - 2) * 1.5 - 0.4 + (3.0 if friend else 0.0))); b.hp = b.max_hp * 0.6
					for b in s.bodies: b.was = b.pos
					main.view.still = true; main.view.fog.visible = false; main.view.cam.position = View.v3(me.pos + Vector2(1.9, 0)) + Vector3(0, 9.6, 6.5); main.hud.visible = false; main.set_physics_process(false)
					var till := int((me.cast_time(sl) + (float(a[4]) if a.size() > 4 else 0.22)) * 60)
					for k in till + 3: me.cmd.hold = 1 if sl == "m1" else 0; me.cmd.aim = s.bodies[1 if friend else 2].pos; me.cmd.press = (1 << Body.SLOTS.find(sl)) if k == 2 else 0; s.step(); main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
					RenderingServer.render_loop_enabled = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im = im.get_region(Rect2i(im.get_width() / 2 - 450, im.get_height() / 2 - 390, 900, 728)); im.resize(210, 170); strip.blit_rect(im, Rect2i(0, 0, 210, 170), Vector2i((n - from) % 9 * 210, (n - from) / 9 * 170))
				strip.save_png("%s/%02d_sheet.png" % [out, i]); i += 1; continue
			"arcs":   # arcs : every kind of swing, sideways above and outward below, each stopped half way
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); v.add_child(Fx.block(Vector3(80, 0.1, 80), Color("8d8371"), Vector3(0, -0.05, 0))); var c := Camera3D.new(); v.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 14.5; c.position = Vector3(0, 20, 13); c.look_at(Vector3(0, 0, 0)); c.make_current()
				for k in 12: for w in 2:
					Fx.arc(v, Vector3((k % 6 - 2.5) * 4.2, 0.8, (k / 6) * 7.6 - 4.6 + w * 3.6 + 1.6), 0.0, 2.7, 110.0, [Color("9fc4ff"), Color("ff6a7d"), Color("ff8a3d"), Color("3aa8e8"), Color("8fdcff"), Color("b09a7a"), Color("ffd257"), Color("ffe9b8"), Color("7ac85a"), Color("7a5ad6"), Color("5ad67a"), Color("bfe8ff")][k], 0.5, 1 + w, Color(0.4, 0.7, 1), k)
				await wait(14); get_viewport().get_texture().get_image().save_png("%s/%02d_arcs.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"cup":   # cup:hero:slot:seconds:energy as a part of one bar : the page's bottom with the second bar, and a mighty ultimate
				Settings.map = "olympus"; Settings.size = 2; Settings.boons = false; main.begin(a[1]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0
				for b in main.brains: b.stay = true
				for b in s.bodies: b.pos = s.map.orb + Vector2(-2.4, 4.6) + (Vector2(5.4, (b.id - 3) * 1.7) if b.team == 1 else Vector2(-b.id * 2.4, b.id * 0.6)); b.was = b.pos
				var me: Body = s.bodies[0]; me.second = 1; me.energy = me.full * float(a[4]); main.set_physics_process(false)
				for k in int((float(a[3]) + me.cast_time(a[2])) * 60): me.cmd.aim = s.bodies[3].pos; me.cmd.press = (1 << Body.SLOTS.find(a[2])) if k == 20 else 0; me.cmd.hold = 0; s.step(); main.view.hear(s.ev); s.ev.clear(); RenderingServer.render_loop_enabled = false; await get_tree().process_frame
				RenderingServer.render_loop_enabled = true; await wait(2)
			"practice":   # practice:hero[:to] : the range; with a second champion, their switch; with "pick", the row of faces; with "card", an ability explained
				Settings.map = "olympus"; main.begin(a[1], true); await run(0.5); main.set_physics_process(false); var s: Sim = main.sim
				for k in 90: s.bodies[0].cmd.aim = s.bodies[1].pos; s.bodies[0].cmd.hold = 1; s.bodies[0].cmd.move = Vector2.UP if s.bodies[0].pos.distance_to(s.bodies[1].pos) > 1.8 else Vector2.ZERO; main.range_.before(Sim.DT, s.bodies[0]); s.step(); main.range_.after(Sim.DT); main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
				if a.size() > 2 and a[2] == "pick": main.pick_page()
				elif a.size() > 2 and a[2] == "card": main.hud.set_process(false); main.hud.over_slot = 3; main.hud.over_t = 1.0; main.hud.queue_redraw()
				elif a.size() > 2: main.switch_to(a[2]); await wait(6)
			"boons": Settings.size = 3; Settings.boons = true; main.begin(a[1]); await run(1.2)
			"shells": Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; fight(a[1]); await run(6.0); main.sim.bodies.map(func(x): main.sim.status(x, "shield", 3.0, 60.0, x)); await run(0.4)   # everybody in a shield
			"news": Settings.map = "olympus"; fight(a[1]); await run(5.0); [0, 1, 2].map(func(k): main.hud.notice("News number %d" % k, View.KIN)); main.hud.call_out(main.sim.bodies[0], "An Ultimate"); await run(0.5)   # three lines of news and an ultimate at once
			"foes": Settings.foes = int(a[1])   # which colour enemies wear, for the pictures after it
			"fight": seed(int(a[2]) * 7 + 3); Settings.map = a[3] if a.size() > 3 else ""; fight(a[1]); await run(float(a[2])); main.hud.show_help = a.size() > 4
			"last":   # last:hero : the last fall of a round, eight moments of it
				Settings.map = "olympus"; fight(a[1]); await run(3.0); var s: Sim = main.sim; var b: Body = s.bodies[0]; var strip := Image.create(1600, 1800, false, Image.FORMAT_RGB8); var v: Body
				for o in s.bodies: if o.team != b.team: o.alive = false; v = o
				v.alive = true; v.pos = b.pos + Vector2(4, 0); v.was = v.pos; await wait(3); s.hurt(v, 999.0, b)
				for k in 8:
					var till := Time.get_ticks_msec() + 170
					while Time.get_ticks_msec() < till: await get_tree().process_frame
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(800, 450); strip.blit_rect(im, Rect2i(0, 0, 800, 450), Vector2i((k % 2) * 800, k / 2 * 450))
				strip.save_png("%s/%02d_last.png" % [out, i]); i += 1; continue
			"turn":   # turn:hero : from the pause into the options and on: how bright the picture is, frame by frame
				fight(a[1]); await run(3.0); main.pause_page(); await wait(30); var row := []
				for k in 24:
					if k == 4: main.options(main.pause_page)
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(80, 45, Image.INTERPOLATE_TRILINEAR); var sum := 0.0
					for y in 45: for x in 80: sum += im.get_pixel(x, y).get_luminance()
					row.append(snappedf(sum / 3600.0, 0.001))
				print("shot bright ", row)
			"between":   # between:hero[:plain] : from the end of one round into the next, twelve moments (plain: no boons)
				Settings.map = "olympus"; fight(a[1]); await run(3.0); var s: Sim = main.sim; s.use_boons = a.size() < 3; var b: Body = s.bodies[0]; var strip := Image.create(1920, 1440, false, Image.FORMAT_RGB8)
				for o in s.bodies: if o.team != b.team and o.alive: s.hurt(o, 9999.0, b)
				for k in 12:
					match k:
						0: await play(func(): return s.state == Sim.OVER and s.clock < 1.0)
						1: await play(func(): return s.clock < 0.12 or s.state != Sim.OVER)
						2: await play(func(): return s.state != Sim.OVER)
						6: if s.state == Sim.BOON: main.choose(1); await play(func(): return false, 0.06)
						9: await play(func(): return s.state == Sim.READY and s.clock < 2.9, 3.0)
						_: await play(func(): return false, 0.14 if k < 9 else 0.5)
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(640, 360); strip.blit_rect(im, Rect2i(0, 0, 640, 360), Vector2i((k % 3) * 640, k / 3 * 360))
				strip.save_png("%s/%02d_between.png" % [out, i]); i += 1; continue
			"topple":   # topple:hero : struck from in front, the side and behind, six moments
				Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; main.begin(a[1]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.visible = false; main.brains.clear(); main.view.fog.visible = false; var b: Body = s.bodies[0]; var q := s.bodies.filter(func(x): return x.team == 1); var strip := Image.create(1600, 1350, false, Image.FORMAT_RGB8)
				for k in 3: q[k].pos = b.pos + Vector2(3.0, (k - 1) * 3.4); q[k].was = q[k].pos; q[k].face = [Vector2.LEFT, Vector2.UP, Vector2.RIGHT][k]
				await run(0.4); for o in q: s.hurt(o, 9999.0, b)
				for k in 6:
					await run(0.12 if k < 2 else 0.7 if k < 3 else 0.9 if k < 5 else 2.0); await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(800, 450); strip.blit_rect(im, Rect2i(0, 0, 800, 450), Vector2i((k % 2) * 800, k / 2 * 450))
				strip.save_png("%s/%02d_topple.png" % [out, i]); i += 1; continue
			"calls":   # what call-outs look like
				Settings.map = "olympus"; Settings.size = 3; fight("thoth"); await run(6.0); var q: Sim = main.sim; var o: Body = q.bodies.filter(func(x): return x.team == 1)[0]
				q.ev.append(["mark", 1, o.id, q.bodies[0].pos + Vector2(-4, -3)]); q.ev.append(["mark", 2, -1, q.bodies[0].pos + Vector2(30, 2)]); q.ev.append(["mark", 0, -1, q.bodies[0].pos + Vector2(4, -4)]); await run(0.4)
			"use":   # use:hero:slot:seconds after : one ability against three foes close by
				Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; main.begin(a[1]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0; seed(4)
				for b in main.brains: b.stay = true
				for b in s.bodies: b.hp = b.max_hp * 0.7 if b.team == 0 and b.id else b.hp; b.pos = s.map.orb + Vector2(-3.4, 4.6) + (Vector2(2.0 if a[2] == "m1" and Chains.fights(a[1]) else 5.4, (b.id - 4) * 1.7) if b.team == 1 else Vector2(-b.id * 2.4, b.id * 0.6)); b.was = b.pos
				var me: Body = s.bodies[0]; me.energy = me.full; main.view.focus = View.v3(s.map.orb + Vector2(0, 4.2)); main.view.still = true; main.view.me = 3 if a.size() > 4 else 0; main.hud.visible = false; main.set_physics_process(false)
				for k in int((float(a[3]) + me.cast_time(a[2])) * 60): me.cmd.aim = s.bodies[2 if me.abil[a[2]].kind == "friend" else 4].pos; me.cmd.press = (1 << Body.SLOTS.find(a[2])) if k == 1 else 0; me.cmd.hold = 1 if a[2] == "m1" else 0; s.step(); main.view.hear(s.ev); s.ev.clear(); RenderingServer.render_loop_enabled = false; await get_tree().process_frame
				RenderingServer.render_loop_enabled = true
			"film":   # film:hero.slot,hero.slot.. : each ability in six moments, a row each
				var rows := a[1].split(","); var strip := Image.create(6 * 330, rows.size() * 240, false, Image.FORMAT_RGB8)
				for n in rows.size():
					var h := rows[n].get_slice(".", 0); var sl := rows[n].get_slice(".", 1); RenderingServer.render_loop_enabled = false; Settings.map = "olympus"; Settings.size = 2; Settings.boons = false; main.begin(h); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0; main.set_physics_process(false); seed(4); for b in main.brains: b.stay = true
					for q in main.get_children(): if q is CanvasLayer and q.layer == 9: q.visible = false
					var me: Body = s.bodies[0]; me.energy = me.full; var near := float(a[2]) if a.size() > 2 else (2.0 if Chains.fights(h) else 4.4); var foe := s.bodies.filter(func(o): return o.team == 1); var kin: Body = s.bodies[1]
					me.pos = s.map.orb + Vector2(-2.2, 4.8); kin.pos = me.pos + (Vector2(3.0, 0.6) if me.abil[sl].kind == "friend" else Vector2(1.2, -2.0) if sl != "space" else Vector2(5.5, -1.5)); kin.hp = kin.max_hp * 0.6; for k in 2: foe[k].pos = me.pos + Vector2(near, k * 1.5 - 0.4)
					for b in s.bodies: b.was = b.pos
					main.view.still = true; main.view.fog.visible = false; main.view.cam.position = View.v3(me.pos + Vector2(1.6, 0)) + Vector3(0, 9.2, 6.2); main.hud.visible = false; main.set_physics_process(false); var c := me.cast_time(sl); var when := [c * 0.6, c + 0.05, c + 0.15, c + 0.3, c + 0.55, c + 0.95]; var got := 0; var step := 0
					while got < 6 and step < 400:
						me.cmd.aim = kin.pos if me.abil[sl].kind == "friend" else foe[0].pos; me.cmd.press = (1 << Body.SLOTS.find(sl)) if step == 1 else 0; s.step(); main.view.hear(s.ev); s.ev.clear(); step += 1
						await get_tree().process_frame
						RenderingServer.render_loop_enabled = step / 60.0 + 0.034 >= when[got]
						if step / 60.0 >= when[got]: await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im = im.get_region(Rect2i(im.get_width() / 2 - 495, im.get_height() / 2 - 360, 990, 720)); im.resize(330, 240); strip.blit_rect(im, Rect2i(0, 0, 330, 240), Vector2i(got * 330, n * 240)); got += 1
				RenderingServer.render_loop_enabled = true; strip.save_png("%s/%02d_film.png" % [out, i]); i += 1; continue
			"plates":   # plates:hero:seconds : how much of a fight names and bars spend on top of one another
				seed(int(a[2]) + 5); Settings.map = ""; fight(a[1]); RenderingServer.render_loop_enabled = false; var bad := 0; var of := 0; var pairs := 0
				for n in int(float(a[2]) * 60):
					await get_tree().process_frame; var l := []
					for f: Fighter in main.view.men:
						if not main.hud._labelled(f.b): continue
						var at: Vector2 = main.hud._head(f) + Vector2(0, main.hud.shift.get(f.b.id, 0.0)); var up := (14.0 if f.b.id == main.hud.me else 28.0) + (18.0 if main.hud._state(f.b) != "" else 0.0); l.append(Rect2(at.x - 46, at.y - up, 92, up))
					of += 1; var c := 0
					for x in l.size(): for y in x: var z: Rect2 = l[x].intersection(l[y]); if z.size.x > 8 and z.size.y > 4: c += 1
					if c: bad += 1; pairs += c
				RenderingServer.render_loop_enabled = true; print("shot plates %d of %d frames, %d pairs" % [bad, of, pairs])
			"edge":   # edge:map:n|s|w : standing at the edge of an arena, as the game shows it
				Settings.map = a[1]; Settings.size = 2; Settings.boons = false; main.begin("zeus"); var s: Sim = main.sim; s.state = Sim.FIGHT; main.set_physics_process(false); main.hud.word_t = 0.0; var way: Vector2 = {"n": Vector2(-0.35, -1), "s": Vector2(0.2, 1), "w": Vector2(-1, 0)}[a[2]]
				var p: Vector2 = way * Vector2(s.map.cols, s.map.rows) * 0.5 * MapData.T; while s.map.blocked(p, 0.6): p -= way * 0.3
				s.bodies[0].pos = p; s.bodies[0].was = p; s.bodies[0].face = way.normalized(); await run(1.0)
			"floors":   # floors:page or floors:a,b,c : every patch of ground that stays, twelve to a page
				var l: Array = Array(a[1].split(",")) if not a[1].is_valid_int() else Array(Spectacle.GROUND).slice(int(a[1]) * 12, int(a[1]) * 12 + 12); Settings.map = "olympus"; Settings.size = 2; Settings.boons = false; main.begin("zeus"); main.sim.state = Sim.FIGHT; main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false
				for q in main.get_children(): if q is CanvasLayer and q.layer == 9: q.visible = false
				for m in main.view.men: m.visible = false
				var mid := View.v3(main.sim.map.orb); var c := Camera3D.new(); main.add_child(c); c.position = mid + Vector3(0, 19, 12.5); c.look_at(mid); c.fov = 42.0; c.make_current()
				for k in l.size(): var g := Spectacle.ground(l[k], 2.0); main.view.add_child(g); g.position = mid + Vector3((k % 4 - 1.5) * 5.4, 0, (k / 4 - 1) * 5.6)
				await wait(50)
			"lands":   # lands:a,b,c,d,e[:radius] : what lands, with nobody in the way, at three moments
				var l := a[1].split(","); var r := float(a[2]) if a.size() > 2 else 1.9; var strip := Image.create(1500, 3 * 300, false, Image.FORMAT_RGB8); Settings.map = "olympus"; Settings.size = 2; Settings.boons = false; main.begin("zeus"); main.sim.state = Sim.FIGHT; main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false
				for q in main.get_children(): if q is CanvasLayer and q.layer == 9: q.visible = false
				for m in main.view.men: m.visible = false
				var mid: Vector2 = main.sim.map.orb + Vector2(0, 4.6); main.view.cam.position = View.v3(mid) + Vector3(0, 12.6, 8.4); await wait(6)
				for k in l.size(): Fx.drop(main.view, View.v3(mid + Vector2((k - (l.size() - 1) * 0.5) * 4.4, 0)), r, l[k], Color(0.5, 0.75, 1))
				for n in 3:
					await wait([5, 7, 9][n]); var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im.get_region(Rect2i(50, im.get_height() / 2 - 170, 1500, 300)), Rect2i(0, 0, 1500, 300), Vector2i(0, n * 300))
				strip.save_png("%s/%02d_lands.png" % [out, i]); i += 1; continue
			"woes":   # what is wrong with whom, a row of six at a time: hands of state[=who did it]
				var l: Array = (a[1] if a.size() > 1 else "stun,sleep,charm,lure,fear,silence;root=persephone,root=arachne,root=hephaestus,root=khione,root=poseidon,root=hades").replace("/", ";").split(";"); var strip := Image.create(1500, l.size() * 420, false, Image.FORMAT_RGB8)
				for n in l.size():
					var row: PackedStringArray = l[n].split(","); Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; main.begin("persephone"); var s: Sim = main.sim; s.state = Sim.FIGHT; main.hud.visible = a.size() > 2; main.set_physics_process(false); main.view.still = true; main.view.fog.visible = false; main.view.me = -1
					for q in main.get_children(): if q is CanvasLayer and q.layer == 9: q.visible = false
					for k in 6:
						var b: Body = s.bodies[k]; b.pos = s.map.orb + Vector2((k - 2.5) * 2.5, 4.0); b.was = b.pos; b.face = Vector2(0.3, 1).normalized(); b.st = {}
						var by: String = row[k].get_slice("=", 1) if "=" in row[k] else ""; s.bodies[5 - k].hero = by if by else s.bodies[5 - k].hero; b.st[row[k].get_slice("=", 0)] = {"t": 9.0, "p": 1.0, "by": 5 - k, "all": 9.0, "at": Vector2.ZERO}
					main.view.cam.position = View.v3(s.map.orb + Vector2(0, 4.0)) + Vector3(0, 12.6, 8.4); await wait(14)
					var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im = im.get_region(Rect2i(50, 130, 1500, 420)); strip.blit_rect(im, Rect2i(0, 0, 1500, 420), Vector2i(0, n * 420))
				strip.save_png("%s/%02d_woes.png" % [out, i]); i += 1; continue
			"beasts":   # everything that runs, as it runs
				main.leave(); main.show_page(null); main.ui.visible = false; var v := Node3D.new(); main.add_child(v); Look.light(v); for q in v.get_children(): if q is WorldEnvironment: q.environment.background_mode = Environment.BG_COLOR; q.environment.background_color = Color(0.36, 0.43, 0.58)
				var l := Beasts.RUNS.filter(func(z): return z != "")
				for k in l.size(): var x := Summon.make(l[k]); v.add_child(x); x.step(0.3, k); x.position += Vector3((k % 7 - 3) * 3.7 + 0.8, 3.6 - (k / 7) * 4.0, 0); x.rotation = Vector3(0.35, 2.2, 0)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 0, 30); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 18.0; c.make_current(); await wait(4)
			"eyes":  # eyes:a,b,c : open, half shut, shut, wide, close up
				var row := Node3D.new(); main.leave(); main.ui.visible = false; main.add_child(row); Look.light(row); var ln := 0
				for h in a[1].split(","):
					for k in 4: var m := Art.model(Heroes.DATA[h].model); row.add_child(m); m.position = Vector3(k * 0.75, -ln * 0.8, 0); m.scale = Vector3.ONE * 1.0; var e := Eyes.open(m); e.still = true; e.scale.y = [1.0, 0.55, 0.1, 1.16][k]
					ln += 1
				var c := Camera3D.new(); row.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = ln * 0.8 + 0.1; c.look_at_from_position(Vector3(1.12, 0.45 - (ln - 1) * 0.4 , -4), Vector3(1.12, 0.45 - (ln - 1) * 0.4, 0)); c.make_current(); await wait(5)
			"heads":   # heads[:turn] : every face, close up
				var row := Node3D.new(); main.leave(); main.ui.visible = false; main.add_child(row); Look.light(row); var l := Heroes.ORDER; var by := float(a[1]) if a.size() > 1 else 0.0
				for k in l.size():
					var m := Art.model(Heroes.DATA[l[k]].model); row.add_child(m); m.rotation.y = by; var ey := Eyes.open(m); if ey: ey.still = true
					var h := m.find_child("head", true, false) as Node3D; var g := h.global_transform; h.reparent(row); h.global_transform = Transform3D(g.basis, Vector3((k % 10) * 0.55, -(k / 10) * 0.52, 0)); m.visible = false
				var c := Camera3D.new(); row.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 3.2; c.look_at_from_position(Vector3(2.5, -1.15, -6), Vector3(2.5, -1.15, 0)); c.make_current(); await wait(5)
			"sweep":   # sweep:map : the first seconds of a round, eight moments
				Settings.map = a[1]; Settings.size = 3; Settings.boons = false; main.begin("thor"); main.set_physics_process(false); await wait(30); var strip := Image.create(1600, 1800, false, Image.FORMAT_RGB8); var s: Sim = main.sim
				for k in 8:
					for n in 12: s.step(); s.step(); main.view.hear(s.ev); s.ev.clear(); Engine.time_scale = (1.0 / 30.0) / maxf(get_process_delta_time() / Engine.time_scale, 0.001); await get_tree().process_frame
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(800, 450); strip.blit_rect(im, Rect2i(0, 0, 800, 450), Vector2i((k % 2) * 800, k / 2 * 450))
				Engine.time_scale = 1.0; strip.save_png("%s/%02d_sweep.png" % [out, i]); i += 1; continue
			"won":   # won:hero : a round just taken
				Settings.map = "olympus"; Settings.size = 3; fight(a[1]); await run(1.5); var s: Sim = main.sim; var foes := s.bodies.filter(func(o): return o.team == 1); s.score = [1, 1]
				for o in foes: s.hurt(o, 999.0, s.bodies[0])
				await run(1.6)
			"orb":   # orb:blows : the ambrosia after so many blows
				Settings.map = "olympus"; Settings.size = 1; Settings.boons = false; main.begin("thor"); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; main.hud.word_t = 0.0; s.orb.hp = Sim.ORB_HP
				for b in main.brains: b.stay = true
				s.bodies[0].pos = s.orb.pos + Vector2(-2.2, 0.8); s.bodies[0].face = Vector2(1, -0.3).normalized(); s.bodies[0].cmd.aim = s.orb.pos; s.bodies[0].was = s.bodies[0].pos; main.set_physics_process(false); main.view.focus = View.v3(s.orb.pos); main.view._camera(0.0, true); main.view.still = true; main.hud.word_t = 0.0; await wait(8)
				for k in int(a[1]): s.hit_orb(s.bodies[0], 14.0); await wait(4)
				main.view.hear(s.ev); s.ev.clear(); main.hud.word_t = 0.0
			"behind":   # behind:hero:foe[:plain] : my champion with a foe right in front of them
				main.begin_net([[a[1], 0, "You"], [a[2], 1, "Foe"]], 0, "olympus", false, 0, [0]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; s.orb.hp = 0.0
				for b in main.brains: b.stay = true
				var mid: Vector2 = s.map.orb + Vector2(0, 1.5); s.bodies[0].pos = mid; s.bodies[1].pos = mid + Vector2(0.35, 0.95)
				for b in s.bodies: b.was = b.pos; b.face = Vector2(1, 0.2).normalized()
				if a.size() > 3: main.view.men[0].model.rim.next_pass = null
				main.set_physics_process(false); main.view.focus = View.v3(mid); main.view._camera(0.0, true); main.view.still = true; main.hud.word_t = 0.0; await wait(20); main.hud.word_t = 0.0
			"under":   # under:hero:foe : a foe where the ability bar is, and one below the clock
				main.begin_net([[a[1], 0, "You"], [a[2], 1, "Foe"], [a[2], 0, "Friend"]], 0, "olympus", false, 0, [0]); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 1.0; s.orb.hp = 0.0
				for b in main.brains: b.stay = true
				var mid: Vector2 = s.map.orb + Vector2(0, 0.5); s.bodies[0].pos = mid; s.bodies[1].pos = mid + Vector2(1.2, 6.0); s.bodies[2].pos = mid + Vector2(-1.5, -6.6)
				for b in s.bodies: b.was = b.pos; b.face = Vector2(0, 1)
				main.set_physics_process(false); main.view.focus = View.v3(mid); main.view._camera(0.0, true); main.view.still = true; await wait(40); main.hud.word_t = 0.0
			"down":   # down:hero : fallen, watching a friend
				Settings.map = "olympus"; Settings.size = 3; Settings.boons = false; main.begin(a[1]); main.sim.state = Sim.FIGHT; main.sim.clock = 5.0; main.hud.word_t = 0.0; await wait(5); main.sim.hurt(main.sim.bodies[0], 9999.0, main.sim.bodies[4], "hit"); main.hud.notice("Your side took the ambrosia", View.KIN); main.hud.notice("Cooldowns and energy are off", Look.CREAM); await wait(30); if a.size() > 2: main.pressed = 1; await wait(40)
			"air":   # air:map : an arena without anybody in it
				Settings.map = a[1]; main.begin("thor", true); await wait(30); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; var cam: Camera3D = main.view.cam; cam.position = Vector3(-8, 13, 9); cam.rotation = Vector3(-0.98, 0, 0); await wait(10)
			"whole":   # whole:map : all of an arena from above, altars burning
				Settings.map = a[1]; Settings.boons = false; main.begin("thor", true); await wait(2); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; main.set_physics_process(false); main.sim.state = Sim.FIGHT; main.sim.orb.hp = 60.0
				for x in main.sim.altars: x.t = 0.0
				main.sim.altars[0].by = 0; main.sim.altars[0].k = 0.6; var cam: Camera3D = main.view.cam; cam.position = Vector3(0, 55, 26); cam.look_at(Vector3(0, 0, 1.5)); cam.fov = 45.0; await skip(60)
			"card":   # card:map : the picture of an arena for the page where you choose one (tools/cards.sh)
				main.leave(); if main.page: main.page.visible = false
				main.set_physics_process(false); var s := Sim.new(a[1]); s.add("thor", 0); s.add("loki", 1); s.begin(); s.state = Sim.FIGHT; main.sim = s; var v := View.new(); main.view = v; main.add_child(v); v.setup(s, -1); v.still = true
				for x in s.altars: x.t = 0.0
				v.cam.position = Vector3(-5, 36, 32); v.cam.look_at(Vector3(0, 0, 0.5)); v.cam.fov = 42.0; await wait(14); for f in v.men: f.visible = false
				await wait(2)
			"start":   # start:map:hero : what a player sees as the count runs
				Settings.map = a[1]; Settings.size = 3; Settings.boons = false; main.begin(a[2]); await wait(3); main.set_physics_process(false); main.sim.state = Sim.READY; main.view.sweep = 0.0; main.view._camera(0.0, true); await skip(75)
			"altar":   # altar:map:hero : somebody claiming a side altar
				Settings.map = a[1]; Settings.size = 3; Settings.boons = false; main.begin(a[2]); await wait(3); main.set_physics_process(false); var s: Sim = main.sim; s.state = Sim.FIGHT; s.clock = 9.0; s.altars[0].t = 0.0; s.altars[0].by = 0; s.altars[0].k = 0.6; s.bodies[0].pos = s.altars[0].pos + (Vector2(3.0, 3.6) if a[2] == "ra" else Vector2(0.2, 0.3)); s.bodies[0].was = s.bodies[0].pos; main.view.sweep = 0.0; main.view._camera(0.0, true); s.altars[1].t = 0.0; await skip(70); main.view.fog.visible = a.size() < 4; if a.size() > 3: main.view.still = true; main.view.cam.position += View.v3(s.altars[1].pos - s.altars[0].pos)
				await wait(3)
			"stands":   # stands:map:cheer : the people who watch
				Settings.map = a[1]; main.begin("thor", true); await wait(4); main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; var ar: ArenaView = main.view.arena; var m := ar.crowd.multimesh; var far := Vector3.ZERO
				for k in m.instance_count: if m.get_instance_transform(k).origin.z < far.z and absf(m.get_instance_transform(k).origin.x) < 9.0: far = m.get_instance_transform(k).origin
				var cam: Camera3D = main.view.cam; cam.position = far + Vector3(1.5, 2.5, 13.0); cam.look_at(far + Vector3(1.5, -0.6, 0)); cam.fov = 34.0
				for k in 20: ar.cheer = float(a[2]); await wait(1)
			"arcs":   # the sweep a swing leaves: each way it can run, at five moments
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); v.add_child(Fx.block(Vector3(40, 0.1, 40), Color(0.55, 0.53, 0.5), Vector3(0, -0.6, 0)))
				var ts := [0.15, 0.35, 0.55, 0.75, 0.95]
				for r in 4: for k in 5:
					var was := v.get_child_count(); Fx.arc(v, Vector3((k - 2) * 5.4, 0, r * 3.4 - 3.6), 0.0, 2.8, 100.0 if r != 2 else 45.0, [Color(1, 0.97, 0.88), Color(0.45, 0.75, 1), Color(1, 0.5, 0.4), Color(0.5, 1, 0.6)][r], 90.0, [1, -1, 2, 3][r]); (v.get_child(was) as MeshInstance3D).material_override.set_meta("t", ts[k])
				await wait(2); for x in v.get_children(): if x is MeshInstance3D and x.material_override is ShaderMaterial and x.material_override.has_meta("t"): var y := x.duplicate() as MeshInstance3D; y.material_override = x.material_override.duplicate(); y.material_override.set_shader_parameter("t", x.material_override.get_meta("t")); x.visible = false; v.add_child(y)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 16, 9.5); c.look_at(Vector3(0, 0, 0.6)); c.fov = 46.0; c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_arcs.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"chain":   # chain:hero : every blow of the chain, drawn back and landing, in one row
				Settings.map = "olympus"; main.begin(a[1], true); await wait(4); main.set_physics_process(false); main.hud.visible = false; var s: Sim = main.sim; var b: Body = s.bodies[0]; b.pos = s.map.orb + Vector2(0.8, 5.0); b.was = b.pos; s.bodies[1].pos = b.pos + Vector2(-2.0, 1.2); s.bodies[1].was = s.bodies[1].pos
				main.view.still = true; main.view.fog.visible = false; var cam: Camera3D = main.view.cam; cam.position = View.v3(b.pos) + Vector3(-1.0, 6.6, 7.4); cam.look_at(View.v3(b.pos) + Vector3(-0.5, 0.9, 0)); cam.fov = 42.0
				var n := Chains.size(a[1]); var strip := Image.create(400 * n * 2, 400, false, Image.FORMAT_RGB8); var was_t := -1.0; var at_ := 0; b.energy = 0.0; RenderingServer.render_loop_enabled = false
				for k in 400:
					b.cmd.aim = s.bodies[1].pos; b.cmd.hold = 1; s.step(); main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
					var t: float = b.cast.t / b.cast.all if b.cast else 0.0; var snap := (was_t > 0.45 and t <= 0.45 and b.cast) or (was_t > 0.0 and not b.cast); was_t = t if b.cast else -1.0
					if snap: for _q in 3: await get_tree().process_frame
					if snap: RenderingServer.render_loop_enabled = true; await RenderingServer.frame_post_draw; RenderingServer.render_loop_enabled = false; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im, Rect2i((im.get_width() - 400) / 2, (im.get_height() - 400) / 2, 400, 400), Vector2i(at_ * 400, 0)); at_ += 1
					if at_ >= n * 2: break
				RenderingServer.render_loop_enabled = true; strip.save_png("%s/%02d_chain_%s.png" % [out, i, a[1]]); i += 1; continue
			"faces": pass
			"enter":   # enter:map:seconds:seed : everybody coming in
				seed(int(a[3])); Settings.map = a[1]; Settings.size = 3; Settings.boons = false; fight("wukong"); main.sim.clock = 3.0; main.view.fog.visible = false; await wait(int(float(a[2]) * 60)); main.view.focus = main.view.focus
			"falls":   # falls:a,b,c : how each one goes
				Settings.map = "olympus"; Settings.boons = false; main.begin("thor", true); await wait(4); main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; var hs := a[1].split(",")
				for k in hs.size(): var b := Sim.new("olympus", 1).add(hs[k], 0); Gait.farewell(main.view, View.v3(main.sim.map.orb) + Vector3((k - (hs.size() - 1) * 0.5) * 4.2, 0.0, 4.0), b)
				main.view.focus = View.v3(main.sim.map.orb + Vector2(0, 4.0)); main.view._camera(0.0, true); await wait(22)
			"marks":   # the mark every kind of blow leaves
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var l := HitMark.TINT.keys()
				for k in l.size(): var x := MeshInstance3D.new(); x.mesh = HitMark.shape(l[k]); x.material_override = HitMark._paint(); v.add_child(x); x.position = Vector3((k % 7 - 3) * 2.0, 2.0 - (k / 7) * 2.0, 0); var tx := Label3D.new(); tx.text = l[k]; tx.position = x.position + Vector3(0, -0.95, 0); tx.pixel_size = 0.008; v.add_child(tx)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 0, 9); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 6.6; c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_marks.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"gait":   # gait:a,b,c : each champion on the move, seen from the side: six moments of a stride, then standing still
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := a[1].split(","); var sim := Sim.new("olympus", 1); var fs := []
				for k in hs.size():
					var f := Fighter.new(); v.add_child(f); f.setup(sim.add(hs[k], 0), v, Color(0.4, 1, 0.5), true, true); fs.append(f); f.position = Vector3(0, -k * 3.4, 0)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(6, 1.2 - (hs.size() - 1) * 1.7 + 3.0, 12); c.look_at(Vector3(0, 1.2 - (hs.size() - 1) * 1.7, 0)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = hs.size() * 3.4; c.make_current()
				var strip := Image.create(300 * 8, 900, false, Image.FORMAT_RGB8)
				for k in 8:
					for f in fs: f.cmd.yaw = -PI / 2; f.velocity = Vector3(5.2, 0, 0) if k < 6 else Vector3.ZERO
					await wait(40 if k in [0, 6] else 25 if k == 7 else 7); await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im, Rect2i(650, 0, 300, 900), Vector2i(k * 300, 0))
				strip.save_png("%s/%02d_gait.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"asked":   # asked:hero : the bar with one ability under way, the next one asked for, and one refused for want of energy
				main.begin(a[1]); var s: Sim = main.sim; s.state = Sim.FIGHT; main.set_physics_process(false); var b: Body = s.bodies[0]; b.energy = 12.0; b.cast = {"slot": "m2", "t": 0.3, "all": 0.4}; b.want = "e"; b.want_t = 0.3; await wait(50); main.hud.deny["ex1"] = 0.3; await wait(1)
			"pops":   # pops:hero:secs : what vanishes from one picture to the next while it is still large, solid and in sight
				seed(int(a[3]) if a.size() > 3 else 7); fight(a[1]); await run(3.0); main.set_physics_process(false); RenderingServer.render_loop_enabled = false; var had := {}; var gone := {}; var born := {}
				for k in int(float(a[2]) * 60):
					var s: Sim = main.sim; for b in main.brains: b.tick(Sim.DT)
					s.step(); main.view.cursor = s.bodies[0].cmd.aim; main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
					var now := {}; var tops: Array = main.view.get_children().filter(func(n): return n is Node3D and not n is Camera3D and not n is ArenaView and not n is Fog and not n is Light3D)
					for f in main.view.men: tops.erase(f); if f.ward: tops.append_array(f.ward.get_children())
					for n: Node3D in tops:
						if n in [main.view.aim, main.view.spot, main.view.far] or not n.is_visible_in_tree() or n.is_queued_for_deletion(): continue
						var big := 0.0; var ms := n.find_children("*", "MeshInstance3D", true, false); if n is MeshInstance3D: ms.append(n)
						for m: MeshInstance3D in ms:
							if not m.is_visible_in_tree() or m.mesh == null or m.global_position.y < -0.6: continue
							var w := m.get_aabb().size * m.global_transform.basis.get_scale(); var see := 1.0 - m.transparency; var mt := m.material_override if m.material_override else m.mesh.surface_get_material(0)
							if mt is StandardMaterial3D: see *= mt.albedo_color.a
							if mt is ShaderMaterial:
								for q in ["col", "t", "k", "fade", "a", "strong", "alpha", "life", "see", "left", "thin"]:
									var x = mt.get_shader_parameter(q); if q == "col" and x is Color: x = x.a
									if x is float: see *= clampf(x, 0.0, 1.0) if not q in ["k", "t", "thin"] else clampf(1.15 - x, 0.0, 1.0)
							big = maxf(big, (w.x * w.z + w.x * w.y + w.y * w.z) ** 0.5 * see)
						if big > 0.02:
							var o: Array = had.get(n.get_instance_id(), [0.0, "", 0.0]); var nm := str(n.get_meta("look", "")) + " " + str(n.name).rstrip("0123456789").trim_prefix("@") + " " + ",".join(n.get_children().slice(0, 3).map(func(c): return str(c.name).trim_prefix("@").rstrip("0123456789@")))
							if n is MeshInstance3D: var mq := (n as MeshInstance3D).material_override; nm = "MESH " + str(Fx.shaders.find_key(mq.shader) if mq is ShaderMaterial and Fx.shaders.find_key(mq.shader) else mq.shader.code.right(60).replace("\n", " ") if mq is ShaderMaterial else mq) + ("" if mq else str((n as MeshInstance3D).mesh.get_class()) + str(n.get_child_count()) + str((n as MeshInstance3D).mesh.surface_get_material(0))) + " " + str(n.get_script().get_global_name() if n.get_script() else "")
							elif ms: var q0 := (ms[0] as MeshInstance3D).material_override; nm += " of " + str(ms.size()) + " " + str(Fx.shaders.find_key(q0.shader) if q0 is ShaderMaterial else "#" + (q0 as StandardMaterial3D).albedo_color.to_html(false) if q0 is StandardMaterial3D else "") + " " + str((ms[0] as MeshInstance3D).get_aabb().size.snappedf(0.1))
							if n.get_script(): nm = str(n.get_script().get_global_name()) + " " + str(n.get("kind"))
							for id in main.view.shots: if main.view.shots[id] == n: nm = "SHOT " + (str(s.shots.filter(func(z): return z.id == id)[0].look) if s.shots.any(func(z): return z.id == id) else o[1].trim_prefix("SHOT "))
							for id in main.view.zones: if main.view.zones[id] == n: nm = "ZONE " + (str(s.zones.filter(func(z): return z.id == id)[0].get("look", "?")) if s.zones.any(func(z): return z.id == id) else o[1].trim_prefix("ZONE "))
							now[n.get_instance_id()] = [big, nm, maxf(big, o[2] * 0.93)]
					for id in had: if not now.has(id) and had[id][0] > 0.3 and had[id][0] > had[id][2] * 0.5: had[id][1] += " hidden" if is_instance_id_valid(id) and not instance_from_id(id).is_queued_for_deletion() else ""; var g: Array = gone.get(had[id][1], [0, 0.0]); gone[had[id][1]] = [g[0] + 1, maxf(g[1], snappedf(had[id][0], 0.1))]
					had = now
				var ks := gone.keys(); ks.sort_custom(func(x, y): return gone[x][0] * gone[x][1] > gone[y][0] * gone[y][1]); print("shot pops")
				for k in ks.slice(0, 30): print("shot   %4d  %s  size %s" % [gone[k][0], k, gone[k][1]])
				RenderingServer.render_loop_enabled = true; continue
			"jumps":   # jumps:hero:secs : where in a fight a limb or a body starts, stops or turns too suddenly between two pictures, and what was going on
				seed(7); fight(a[1]); await run(3.2); main.set_physics_process(false); RenderingServer.render_loop_enabled = false; var last := {}; var tally := {}; var worst := {}; var frames := 0
				for k in int(float(a[2]) * 60):
					var s: Sim = main.sim; for b in main.brains: b.tick(Sim.DT)
					s.step(); main.view.cursor = s.bodies[0].cmd.aim; main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
					for f: Fighter in main.view.men:
						var m := f.model; if m == null or m.dead or not f.b.alive or m.hold_t > 0.0 or f.b.has("stone"): last.erase(f); continue   # a blow that is held for a moment is meant to stop
						var now := [f.global_position, []]; for j in m.joints: now[1].append(j.quaternion)
						frames += 1; var was: Array = last.get(f, []); var why := "cast " + str(f.b.cast.slot) if f.b.cast else "act " + m.act_g if m.act_on else "blow" if m.busy_blow > 0.0 else "bad" if f.b.helpless() else str(f.b.move.kind) if f.b.move else "walk" if f.b.vel.length() > 0.6 else "stand"
						if was.size() == 3:
							var go: Vector3 = now[0] - was[0]; var turn := []; for z in m.joints.size(): turn.append((was[1][z] as Quaternion).inverse() * now[1][z])
							var jolt := (go - was[2][0] as Vector3).length()
							if jolt > 0.12: var key := "BODY  " + why; tally[key] = tally.get(key, 0) + 1; worst[key] = [worst.get(key, [0.0, ""]), [snappedf(jolt, 0.01), f.b.hero]].max()
							for w in turn.size():
								var d: float = (was[2][1][w] as Quaternion).angle_to(turn[w])
								if d > 0.22: var key := str(m.joints[w].name) + "  " + why; tally[key] = tally.get(key, 0) + 1; worst[key] = [worst.get(key, [0.0, ""]), [snappedf(d, 0.01), f.b.hero]].max()
							last[f] = [now[0], now[1], [go, turn]]
						if was.size() < 3: last[f] = now if was.is_empty() else [now[0], now[1], [now[0] - was[0], range(m.joints.size()).map(func(z): return (was[1][z] as Quaternion).inverse() * now[1][z])]]
				var ks := tally.keys(); ks.sort_custom(func(x, y): return tally[x] > tally[y]); print("shot jumps in %d pictures" % frames)
				for k in ks.slice(0, 26): print("shot   %4d  %s  worst %s" % [tally[k], k, worst[k]])
				RenderingServer.render_loop_enabled = true; continue
			"slide":   # slide[:a,b] : how far the standing foot slips over the floor for each metre walked; 0 is planted, 1 is skating
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs: Array = Heroes.ORDER if a.size() < 2 else Array(a[1].split(",")); var sim := Sim.new("olympus", 1); var out_ := []; RenderingServer.render_loop_enabled = false; var fs := []
				for h: String in hs: var f := Fighter.new(); v.add_child(f); f.setup(sim.add(h, 0), v, Color(0.4, 1, 0.5), true, true); fs.append(f); f.position = Vector3(fs.size() * 3.0, 0, 0)
				var was := {}; var sum := {}; var step := {}
				for k in 90:
					for f in fs: f.cmd.yaw = -PI / 2; f.velocity = Vector3(f.b.speed(), 0, 0)
					await get_tree().process_frame
					for f in fs:
						for l: String in ["leg_right", "leg_left"]:
							var n := f.model.root.find_child(l, true, false) as Node3D; if n == null: continue
							var foot: Vector3 = n.global_transform * Vector3(0, -0.5, 0) if n.get_meta("foot", null) == null else n.global_transform * n.get_meta("foot")
							if n.get_meta("foot", null) == null:
								var low := AABB(); var got := false
								for m in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []): var bx: AABB = n.global_transform.affine_inverse() * (m.global_transform * m.get_aabb()); low = bx if not got else low.merge(bx); got = true
								n.set_meta("foot", Vector3(low.get_center().x, low.position.y, low.get_center().z)); continue
							var id := str(f.get_instance_id()) + l
							if k > 45 and was.has(id):
								var d: Vector3 = foot - was[id]; var go: float = f.b.speed() / 60.0
								if d.x < 0.0: sum[f] = sum.get(f, 0.0) - d.x; step[f] = step.get(f, 0.0) + go
							was[id] = foot
				for f in fs: out_.append([1.0 - sum.get(f, 0.0) / maxf(step.get(f, 0.0), 0.001), f.b.hero, f.b.speed()])
				out_.sort_custom(func(x, y): return x[0] > y[0]); var line := ""; for x in out_: line += "%s:%.2f@%.1f " % [x[1], x[0], x[2]]
				print("shot slide ", line); RenderingServer.render_loop_enabled = true; v.queue_free(); await wait(1); continue
			"acts":   # acts:hero.q,hero.f[:run] : each ability's gesture, ten moments of it from left to right
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := a[1].split(","); var sim := Sim.new("olympus", 1); var fs := []
				for k in hs.size():
					var f := Fighter.new(); v.add_child(f); f.setup(sim.add(hs[k].get_slice(".", 0), 0), v, Color(0.4, 1, 0.5), true, true); fs.append(f); f.position = Vector3(0, -k * 3.8, 0)
				var c := Camera3D.new(); v.add_child(c); var mid := Vector3(0, 1.3 - (hs.size() - 1) * 1.9, 0); c.position = mid + Vector3(8, 4.0, 11); c.look_at(mid); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = hs.size() * 3.8; c.make_current()
				var wide := int(900.0 / hs.size() * 0.9); var strip := Image.create(wide * 10, 900, false, Image.FORMAT_RGB8)
				for f in fs: f.cmd.yaw = PI * 0.92; f.velocity = Vector3(0, 0, 5.0) if a.size() > 2 else Vector3.ZERO
				await wait(40)
				for k in hs.size():
					var s := hs[k].get_slice(".", 1)
					if s.begins_with("b"): fs[k].model.blow(int(s.substr(1)), 0.3)
					else: fs[k].model.act(s, fs[k].b.abil[s], fs[k].b.cast_time(s))
				for k in 10:
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im, Rect2i(800 - wide / 2, 0, wide, 900), Vector2i(k * wide, 0)); await wait(5)
				strip.save_png("%s/%02d_acts.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"move":   # move:hero:slot : ten moments of a dash or a leap, seen by the game's own camera
				Settings.map = "olympus"; main.begin(a[1], true); await wait(4); main.set_physics_process(false); main.hud.visible = false; main.view.still = true; var s: Sim = main.sim; var b: Body = s.bodies[0]; b.pos = s.map.orb + Vector2(-3.6, 4.0); b.was = b.pos; b.energy = 100.0; main.view.focus = View.v3(s.map.orb + Vector2(0, 4.0))
				for o in s.bodies: if o != b: o.pos = s.map.orb + Vector2(4.0, 1.5 + o.id * 0.4); o.was = o.pos
				if a.size() > 3: var o: Body = s.bodies[1]; o.pos = b.pos + Vector2(6, 0); o.was = o.pos; o.hp *= 0.6;   # move:hero:slot:friend : a hurt friend stands in front
				var strip := Image.create(1600, 2000, false, Image.FORMAT_RGB8); b.cmd.aim = b.pos + Vector2(7, 0); b.cmd.move = Vector2.RIGHT
				for k in 10:
					for j in 5: b.cmd.press = (1 << Body.SLOTS.find(a[2])) if k == 0 and j == 1 else 0; s.step(); main.view.hear(s.ev); s.ev.clear(); await get_tree().process_frame
					await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im, Rect2i(400, 300, 800, 400), Vector2i((k % 2) * 800, k / 2 * 400))
				strip.save_png("%s/%02d_move_%s.png" % [out, i, a[1]]); i += 1; continue
			"plight":   # plight:hero : everything that can take someone's body from them, from left to right, six moments of it downwards
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var sim := Sim.new("olympus", 1); var all := ["", "stun", "fear", "charm", "blind", "root", "slow"]; var fs := []
				for k in all.size(): var f := Fighter.new(); v.add_child(f); f.setup(sim.add(a[1], 0), v, Color(0.4, 1, 0.5), true, true); f.position = Vector3((k - 3) * 2.5, 0, 0); f.cmd.yaw = PI * 0.92; fs.append(f); if all[k]: f.b.st[all[k]] = {"t": 99.0, "p": 1.0, "all": 99.0}
				for k in fs.size(): fs[k].velocity = Vector3(0, 0, 3.0) if all[k] in ["", "fear", "charm", "blind", "slow"] else Vector3.ZERO
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 7.0, 11); c.look_at(Vector3(0, 1.1, 0)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 9.9; c.make_current(); var strip := Image.create(1600, 1800, false, Image.FORMAT_RGB8); await wait(40)
				for k in 6: await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); strip.blit_rect(im, Rect2i(0, 280, 1600, 300), Vector2i(0, k * 300)); await wait(14)
				strip.save_png("%s/%02d_plight.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"bursts":   # bursts:hero.slot,... : what goes off around each of them, six moments from left to right
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := a[1].split(","); v.add_child(Fx.block(Vector3(90, 0.1, 90), Color("5d574b"), Vector3(0, -0.05, 0)))
				var c := Camera3D.new(); v.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 13.0; c.make_current(); var strip := Image.create(1800, 300 * hs.size(), false, Image.FORMAT_RGB8); await wait(3)
				for k in hs.size():
					var q := hs[k].split("."); var ab: Dictionary = Sim.new("olympus", 1).add(q[0], 0).abil[q[1]]; if ab.get("kind", "") != "nova": ab = ab.get("land", ab.get("crash", ab))
					var spot := Vector3(0, 0, k * 40.0); c.position = spot + Vector3(0, 20, 13.5); c.look_at(spot); v.add_child(Fx.block(Vector3(0.8, 2, 0.8), Color.WHITE, spot + Vector3.UP)); await wait(2)
					Bursts.go(v, spot, q[0], Bursts.way(ab), ab.get("rad", 3.0)); Volume.burst(v, spot, {}, ab.get("rad", 3.0), 0.0, View.FOE if "foe" in q else View.KIN, "foe" in q, q[0])
					for j in 6: await wait(4); await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var cut := im.get_region(Rect2i(350, 0, 900, 900)); cut.resize(300, 300); strip.blit_rect(cut, Rect2i(0, 0, 300, 300), Vector2i(j * 300, k * 300))
				strip.save_png("%s/%02d_bursts.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"gifts":   # gifts:hero,hero,... : what each healer sends across, eight moments of it from left to right, from above as in a match
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := a[1].split(","); var floor_ := Fx.block(Vector3(60, 0.1, 80), Color("8d8371"), Vector3(0, -0.05, 0)); v.add_child(floor_)
				var c := Camera3D.new(); v.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = hs.size() * 2.7; c.position = Vector3(0, 20, 13); c.look_at(Vector3.ZERO); c.make_current(); var wide := 200; var strip := Image.create(1600, 900, false, Image.FORMAT_RGB8); await wait(3)
				for k in hs.size(): var z := (k - (hs.size() - 1) * 0.5) * 3.22; Gifts.send(v, hs[k].get_slice(".", 0), Vector3(-6.0 / 5.0 * hs.size() * 0.45, 1.3, z), Vector3(6.0 / 5.0 * hs.size() * 0.45, 1.1, z), true, hs[k].get_slice(".", 1) if "." in hs[k] else "")
				for k in 8:
					await wait(4); await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(800, 450); strip.blit_rect(im, Rect2i(200, 0, 400, 450), Vector2i((k % 4) * 400, k / 4 * 450))
				strip.save_png("%s/%02d_gifts.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"versus":   # versus:seconds[:size[:map]] : both sides being shown before a match
				Settings.size = int(a[2]) if a.size() > 2 else 3; Settings.map = a[3] if a.size() > 3 else "olympus"; main.pick = Heroes.ORDER.pick_random(); var pl: Dictionary = main.plan(main.pick); pl.roster[1][2] = "Morrigan99"; pl.roster[-1][2] = "a very long nam"
				var vv: Versus = main.online.show_all(pl.roster, 0, pl.map, "Casual, 3 against 3"); vv.t = maxf(0.0, float(a[1]) - 0.7); while vv.t < float(a[1]): await wait(1)
			"play", "queue", "choose", "profile":   # the pages around a match; choose[:locked], profile:matches or profile:champions
				main.leave(); Settings.name = "Hya"
				if a[0] == "play": main.online.play()
				elif a[0] == "queue": main.online.queue(); main.net.people = {1: {"name": "Hya", "team": 0, "hero": "hyacinthus", "locked": false}, 2: {"name": "Morrigan99", "team": 1, "hero": "skadi", "locked": false}}; main.net.set_process(false); main.net.stage = "queue"; main.net.left_t = 14.0; main.online._queue_news()
				elif a[0] == "choose": main.net.host(); main.net.people = {1: {"name": "Hya", "team": 0, "hero": "hyacinthus", "locked": false}, 2: {"name": "Morrigan99", "team": 1, "hero": "", "locked": true}, 3: {"name": "a very long nam", "team": 0, "hero": "medusa", "locked": true}, 4: {"name": "Bo", "team": 1, "hero": "", "locked": false}}; main.net.set_process(false); main.net.stage = "pick"; main.net.left_t = 27.0; main.online.changed()
				else:
					Profile.games = []; Profile.sums = {}
					for k in 24:
						var sm := Sim.new(MapData.ALL.keys()[k % MapData.ALL.size()])
						for h in 6: sm.add(["hyacinthus", "medusa", "thoth", "skadi", "zeus"][k % 5] if h == 0 else Heroes.ORDER[(k * 7 + h * 11) % 60], h % 2)
						for o in sm.bodies: o.tally.dmg = randf() * 900.0; o.tally.heal = randf() * 300.0; o.tally.kills = randi() % 9; o.tally.helps = randi() % 6; o.tally.falls = randi() % 5
						sm.bodies[2].name = "Morrigan99"; sm.time = 200.0 + randf() * 300.0; sm.score = [3, k % 3] if k % 5 != 1 and k % 7 != 2 else [k % 3, 3]; Profile.record(sm, 0, ["casual", "friends", "bots"][k % 3]).at -= k * k * 2000
					ProfilePage.open(main, main.title, "", a[1])
				await wait(30)
			"online":   # online:friends or online:lobby : the pages for playing with friends (needs relay/server.py running here)
				main.leave(); Settings.relay = "127.0.0.1"; main.friends()
				if a[1] == "lobby": main._host(true); await wait(90)
				await wait(30)
			"flights":   # flights:map : every champion's own shot over the floor of an arena, an ally's (left) beside an enemy's (right)
				Settings.map = a[1]; Settings.size = 3; Settings.boons = false; main.begin("thor"); await wait(4); main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; main.view.me = -1
				for f in main.view.men: f.visible = false
				var who := Heroes.ORDER.filter(func(h): return Heroes.DATA[h].m1.kind == "shot"); var s: Sim = main.sim; var mid := s.map.orb; var all := []
				for k in who.size(): for t in 2: var q := s.shot(s.bodies[t * 3], Heroes.DATA[who[k]].m1, Vector2.RIGHT, mid + Vector2(-13.4 + (k / 10) * 5.6 + t * 2.7, -5.6 + (k % 10) * 1.2)); all.append(q)
				await wait(2); for q in all: q.pos += Vector2(1.6, 0); q.was = q.pos
				var cam: Camera3D = main.view.cam; cam.position = View.v3(mid) + Vector3(0, 13.5, 9.0); cam.look_at(View.v3(mid) + Vector3(0, 0, 0.4)); cam.fov = 56.0; await wait(14)
				for f in main.view.men: f.visible = false
				print(who)
			"thrown":   # thrown[:a,b,c] : everything that is thrown or set down, side by side, or just some of it, large
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v)
				var small := Art.SHOTS.filter(func(z): return z not in Beasts.RUNS and (a.size() < 2 or z in a[1].split(","))); for k in small.size(): var x := Fx.shot(small[k]); v.add_child(x); x.position = Vector3((k % 16 - 7.5) * 1.5, 5.0 - (k / 16) * 1.6, 0); x.rotation = Vector3(0.75, 0.6, 0); if a.size() > 1: x.position = Vector3(-9.3 + (k % 6 - 2.5) * 2.1, 6.4 - (k / 6) * 2.2, 0)
				var ex := [Fx.turret(), Fx.web(0.9), Fx.nest()]
				for k in ex.size(): v.add_child(ex[k]); ex[k].position = Vector3(-9 + k * 2.6, -5.6, 0); ex[k].rotation = Vector3(0.75, 0.6, 0)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, -0.6, 20); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 13.5 if a.size() < 2 else 7.0; if a.size() > 1: c.position = Vector3(-9.3, 4.8, 20)
				c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_thrown.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"ground":   # everything that lies on the ground or is about to land, side by side
				Settings.map = "olympus"; main.begin("thor", true); await wait(4); main.set_physics_process(false); main.hud.visible = false; main.view.still = true; main.view.fog.visible = false; var mid := View.v3(main.sim.map.orb) + Vector3(0, 0, 0); var l := []
				for q in ["forest", "slag", "hill", "turret", "wall", "drift", "stones", "packs", "nest", "ice", "doll", "bulb", "web", "snare", "flowers", "blade"]: l.append(main.view._ink({"a": {"look": q}, "team": 0, "rad": 1.1, "by": 0, "id": 3, "side": Vector2(0, -1)}))
				l.append(main.view._ink({"a": {"look": "", "seed": true}, "team": 0, "rad": 1.1, "by": 0, "id": 3, "side": Vector2(0, -1)}))
				for q in ["roots", "frost", "tapestry", "pillar", "glyph", "sunfall"]: var o := Volume.coming({"boom": q}, 1.1, Vector3.ZERO, View.MINE); l.append(o); Volume.fall(o, 0.95)
				for q in ["spider", "scarab"]: var o := Node3D.new(); var x := Summon.make(q); o.add_child(x); x.position.y = 0.95; l.append(o)
				for k in l.size(): main.view.add_child(l[k]); l[k].position += mid + Vector3((k % 6 - 2.5) * 2.7, 0, (k / 6 - 2) * 2.6)
				var cam: Camera3D = main.view.cam; cam.position = mid + Vector3(0, 13, 11.5); cam.look_at(mid + Vector3(0, 0, 0.6)); cam.fov = 48.0; main.view.set_process(false); await wait(20)
			"close":   # close:hero : the model, large
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := Heroes.ORDER if a[1] == "all" else [a[1]]
				for k in hs.size():
					for side in 2: var x := Art.model(Heroes.DATA[hs[k]].model); v.add_child(x); x.position = Vector3((k - (hs.size() - 1) * 0.5) * 1.35, 1.3 - side * 1.9, 0); x.scale = Vector3.ONE * 1.5 / 1.0; x.rotation.y = PI - 0.5 if side == 0 else 0.6; var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false); ap.play(ap.get_animation_list()[0]); for n in ap.get_animation_list(): if "idle" in n: ap.play(n)
				var c := Camera3D.new(); v.add_child(c); c.position = Vector3(0, 1.4, 9); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 4.6; c.make_current(); await wait(4); get_viewport().get_texture().get_image().save_png("%s/%02d_close.png" % [out, i]); i += 1; v.queue_free(); await wait(1); continue
			"stand":   # stand:front|back|play:a,b,c[:frames][:run] : how they hold themselves, alive, as close as you like
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := Array(a[2].split(",")); var across := mini(5, hs.size()); var n := ceili(hs.size() / float(across)); var l := []
				for k in hs.size():
					var b := Sim.new("olympus", 1).add(hs[k], 0); var f := Fighter.new(); v.add_child(f); f.setup(b, v, b.d.color, true, true); f.marks.visible = false; f.position = Vector3((k % across - (across - 1) * 0.5) * 3.2, -(k / across) * 4.0, 0)
					f.cmd.yaw = PI - 0.4 if a[1] == "front" else 0.5; f.model.rotation.y = f.cmd.yaw; f.model.feet = f.cmd.yaw; f.model.habit_t = 60.0; l.append(f)
					if a.size() > 4: f.velocity = f.facing_yaw() * 4.4
				var c := Camera3D.new(); v.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = maxf(across * 3.2 * 0.5625, n * 4.0) + 0.3; c.rotation.x = -deg_to_rad(12 if a[1] == "front" else 34); c.position = Vector3(0, 1.4 - (n - 1) * 2.0, 0) + c.basis.z * 30.0; c.make_current()
				await wait(int(a[3]) if a.size() > 3 else 40); get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, "_".join(a).left(20)]); i += 1; v.queue_free(); await wait(1); continue
			"line":   # line:front or line:above[:a,b,c] : everybody on a dark floor, as large as each other's true size
				main.leave(); main.show_page(null); var v := Node3D.new(); main.add_child(v); Look.light(v); var hs := Heroes.ORDER if a.size() < 3 else Array(a[2].split(",")); var across := mini(11 if hs.size() > 12 else 6, hs.size()); var up := a[1] == "above"
				for k in hs.size():
					var d: Dictionary = Heroes.DATA[hs[k]]; var x := FighterModel.new(); v.add_child(x); x.friendly = true; x.setup(d.model, d.h * Fighter.BIG, d.top / 16.0); x.position = Vector3((k % across - (across - 1) * 0.5) * 2.6, 0.0 if up else -(k / across) * 3.4, (k / across) * 4.0 if up else 0.0); x.rotation.y = (0.0 if a[1] == "back" else PI) + (0.45 if k % 2 else -0.45)
				var c := Camera3D.new(); v.add_child(c); var n := ceili(hs.size() / float(across)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = maxf(across * 2.6 * 0.5625, n * 3.5) + 0.4
				if up: c.rotation.x = -deg_to_rad(56); c.position = Vector3(0, 0.9, (n - 1) * 2.0) + c.basis.z * 30.0
				else: c.position = Vector3(0, 1.4 - (n - 1) * 1.7, 30)
				c.make_current(); await wait(6); get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, "_".join(a).left(20)]); i += 1; v.queue_free(); await wait(1); continue
			"end": Settings.map = ""; Settings.size = int(a[2]) if a.size() > 2 else 3; fight("xochipilli"); await run(float(a[3]) if a.size() > 3 else 24.0); main.sim.score = [3, 1]; main.sim.state = Sim.DONE; main.finish(); RenderingServer.render_loop_enabled = false; await wait(int(60 * float(a[1])) if a.size() > 1 else 4); RenderingServer.render_loop_enabled = true; await wait(3)
			"cost":   # cost:hero:secs[:map] : how much is drawn in each frame of a fight, and which kinds of things there are most of in the busiest
				seed(3); Settings.map = a[3] if a.size() > 3 else "olympus"; fight(a[1]); var most := 0; var sum := 0; var tri := 0; var who := {}; var n := int(float(a[2]) * 60)
				for k in n:
					await RenderingServer.frame_post_draw; var c := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME); sum += c; tri = maxi(tri, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
					if c > most:
						most = c; who = {}
						for x: Node in main.view.find_children("*", "GeometryInstance3D", true, false):
							if not (x as Node3D).is_visible_in_tree(): continue
							var p: Node = x; while p.get_parent() != main.view: p = p.get_parent()
							var key := "%s %s" % [p.get_class(), (p.get_script() as Script).resource_path.get_file() if p.get_script() else p.get_meta("look", p.name) if not String(p.name).begins_with("@") else "small"]; who[key] = who.get(key, 0) + 1
				var top := who.keys(); top.sort_custom(func(x, y): return who[x] > who[y]); print("shot  draws: usual %d, most %d; triangles at most %d" % [sum / n, most, tri]); for x in top.slice(0, 14): print("shot  %4d  %s" % [who[x], x])
				continue
			"pile":   # pile:hero:rounds of 20 s : does anything pile up in a long match? No picture needed; works with --headless
				Settings.map = "olympus"; fight(a[1])
				for k in int(a[2]):
					await run(20.0); if main.sim.state == Sim.DONE: main.again() if main.has_method("again") else fight(a[1])
					print("pile %d s: nodes %d, objects %d, orphans %d, in the view %d" % [(k + 1) * 20, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), main.view.get_child_count()])
				var lost := {}
				for id in Node.get_orphan_node_ids():
					var o := instance_from_id(id) as Node; if o == null or o.get_parent(): continue
					var sc = o.get_script(); var what := "%s %s kids %d" % [o.get_class(), sc.get_global_name() if sc else o.name.rstrip("0123456789"), o.get_child_count()]
					if o is MeshInstance3D and o.mesh: what += " " + o.mesh.get_class() + " " + str(o.mesh.get_aabb().size.snapped(Vector3.ONE * 0.01))
					lost[what] = lost.get(what, 0) + 1
				var ks := lost.keys(); ks.sort_custom(func(x, y): return lost[x] > lost[y]); for x in ks.slice(0, 12): print("pile lost ", lost[x], " x ", x)
			"clock":   # clock:hero:secs : how long each part of a frame thinks, in milliseconds; runs with --headless
				seed(3); Settings.map = "olympus"; fight(a[1]); main.set_physics_process(false); main.view.set_process(false); var spent := {}; var worst := {}; var n := int(float(a[2]) * 60)
				for k in n:
					var s: Sim = main.sim; var v: View = main.view; if s.state == Sim.DONE: break
					var parts := {"brains": func(): for b in main.brains: b.tick(Sim.DT), "rules": func(): s.step(), "events": func(): v.cursor = s.bodies[0].cmd.aim; _hear(v, s),
						"champions": func(): for f in v.men: f.follow(1.0, Sim.DT), "sight": func(): v._look(Sim.DT), "shots": func(): v._shots(1.0, Sim.DT), "ground": func(): v._marks(Sim.DT), "camera and aim": func(): v._camera(Sim.DT); v._aim()}
					for x in parts: var t0 := Time.get_ticks_usec(); parts[x].call(); var t := (Time.get_ticks_usec() - t0) / 1000.0; spent[x] = spent.get(x, 0.0) + t; worst[x] = maxf(worst.get(x, 0.0), t)
					if k % 4 == 0: await get_tree().process_frame
				for x in spent: print("clock  %-15s usual %.2f  worst %.1f" % [x, spent[x] / n, worst[x]])
			"pad":   # can a controller get to every button of every page from where it starts? Runs with --headless
				Settings.pad = true
				var pages := {"title": func(): main.title(), "select": func(): main.pick = "hades"; main.select(), "options": func(): main.options(main.title), "runes": func(): main.rune_page(main.select), "arenas": func(): main.arena_page("duat", func(_m): pass), "how to play": func(): main.how(), "art": func(): main.your_art(), "codex": func(): Codex.open(main, main.title), "friends": func(): main.friends(), "play": func(): main.online.play(),
					"profile": func(): ProfilePage.open(main, main.title), "pause": func(): fight("hades"); await run(1.0); main.esc(), "end": func(): fight("hades"); await run(4.0); main.sim.score = [3, 1]; main.sim.state = Sim.DONE; main.finish()}
				for x in pages:
					get_tree().paused = false; main.leave(); await pages[x].call(); await wait(12)
					var all := main.find_children("*", "Control", true, false).filter(func(q): return q is Control and q.focus_mode == Control.FOCUS_ALL and q.is_visible_in_tree() and not (q is BaseButton and q.disabled) and not q is ScrollBar)
					var on := get_viewport().gui_get_focus_owner(); if on == null: print("pad  %s: nothing is chosen, of %d" % [x, all.size()]); continue
					var got := {on: true}; var todo := [on]
					while todo:
						var q: Control = todo.pop_back()
						for side in 4: var z := q.find_valid_focus_neighbor(side); if z and not got.has(z): got[z] = true; todo.append(z)
					var lost := all.filter(func(q): return not got.has(q)); print("pad  %s: starts on %s, reaches %d of %d %s" % [x, on.get("text"), got.size(), all.size(), lost.slice(0, 6).map(func(q): return str(q.get("text")) + "/" + q.get_class())])
				get_tree().paused = false
			"doors":   # doors:times : in and out of matches and menus; what stays behind
				for k in int(a[1]):
					Settings.map = MapData.ALL.keys()[k % MapData.ALL.size()]; fight(Heroes.ORDER[(k * 7) % Heroes.ORDER.size()]); await run(3.0); main.leave(); main.title(); await wait(4); main.pick = Heroes.ORDER[(k * 11) % Heroes.ORDER.size()]; main.select(); await wait(4); main.options(main.title); await wait(3); Codex.open(main, main.title); await wait(4); main.title(); await wait(4)
					print("doors %d: nodes %d, objects %d, orphans %d, resources %d, memory %.0f MB" % [k, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])
			"hitch":   # hitch:hero:secs:seed : the frames of a match that took much longer than those around them, and which paint was new in them. Start it small: --resolution 320x180
				seed(int(a[3]) if a.size() > 3 else 1); Settings.map = "olympus"; fight(a[1]); get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; get_viewport().scaling_3d_scale = 0.4; main.hud.visible = false; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; var took := []; var had: Dictionary = Fx.shaders.duplicate(); var t0 := Time.get_ticks_usec(); var bad := []; var born := []; var shown := {}; get_tree().node_added.connect(func(x): if x is GeometryInstance3D: born.append(x)); var kinds := {}; var draw := [0]; RenderingServer.frame_pre_draw.connect(func(): draw[0] = Time.get_ticks_usec())
				match OS.get_environment("CUT"):
					"brains": main.brains.clear()
					"fx": Fx.off = true
					"wake": for f in main.view.men: if f.wake: f.wake.free(); f.wake = null
					"act": for b in main.brains: b.set_meta("calm", true)
					"loose": for f in main.view.men: f.model.loose.set_process(false)
					"men": for f in main.view.men: f.scale = Vector3.ONE * 0.001
				for k in int(float(a[2]) * 60):
					await RenderingServer.frame_post_draw; var t1 := Time.get_ticks_usec(); var ms := (t1 - t0) / 1000.0; t0 = t1; var ink: float = (t1 - draw[0]) / 1000.0; var fresh := []
					for x in born: if is_instance_valid(x): for m in paints(x): if not kinds.has(m): kinds[m] = true; fresh.append(m)
					var crowd := {}
					for x in born: if is_instance_valid(x): for m in paints(x): crowd[m] = crowd.get(m, 0) + 1
					if OS.has_environment("BORN"): fresh.append("born %s" % crowd)
					born.clear()
					var lit := 0; var now := {}
					for x in main.view.find_children("*", "VisualInstance3D", true, false):
						if not x.is_visible_in_tree(): continue
						now[x] = true
						if not shown.has(x) and OS.has_environment("BORN"): fresh.append("+" + String(main.view.get_path_to(x)).left(60))
						if x is Light3D: lit += 1
						elif x is GeometryInstance3D: for m in paints(x): if not kinds.has(m): kinds[m] = true; fresh.append("seen " + m + " " + String(x.get_path()).right(40))
					shown = now; fresh.append("lights %d" % lit)
					for x in Fx.shaders: if not had.has(x): fresh.append(x); had[x] = true
					var near := took.slice(-40); near.sort(); var mid: float = near[near.size() / 2] if near.size() > 5 else 9999.0; took.append(ms); if k == 6: printerr("shot begun")
					t0 = Time.get_ticks_usec()
					if ms > mid * 1.8 + 6.0: bad.append([ms - mid, k, ink, fresh])
				if OS.has_environment("BORN"): print("shot all ", took.map(func(x): return int(x)))
				took.sort(); var sum := 0.0; for x in bad: sum += x[0]
				print("shot hitch: usual %.1f ms, %d late frames, %.0f ms lost" % [took[took.size() / 2], bad.size(), sum]); bad.sort_custom(func(x, y): return x[0] > y[0])
				for x in bad.slice(0, 14): print("shot  +%.0f ms at %.1f s, %.0f of them drawing: %s" % [x[0], x[1] / 60.0, x[2], ", ".join(x[3])])
				continue
			"score": Settings.map = ""; fight("hecate"); await run(float(a[1])); main.hud.show_score = true; main.hud.queue_redraw()
		await wait(2); get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [out, i, "_".join(a)]); print("shot ", job); i += 1
	get_tree().quit()

func fight(h: String) -> void:
	Settings.size = 3; Settings.boons = false; main.begin(h); main.sim.clock = 0.1
	main.brains.append(Brain.new(main.sim.bodies[0], main.sim, 2)); main.set_meta("auto", true)
func _hear(v: View, s: Sim) -> void:
	for e in s.ev:
		var t0 := Time.get_ticks_usec(); v.hear([e]); var t := (Time.get_ticks_usec() - t0) / 1000.0
		if t > 6.0: print("clock  %.1f ms for %s %s" % [t, str(e).left(90), s.bodies[e[1]].hero if e.size() > 1 and e[1] is int and e[1] < s.bodies.size() else ""])
	s.ev.clear()
func paints(x: GeometryInstance3D) -> Array:   # which program each surface needs: a name for every sort of paint
	var out := []; var ms := [x.material_override, x.material_overlay]; var mesh: Mesh = x.mesh if x is MeshInstance3D or x is CPUParticles3D else (x.multimesh.mesh if x is MultiMeshInstance3D and x.multimesh else null)
	if mesh: for k in mesh.get_surface_count(): ms.append((x.get_surface_override_material(k) if x is MeshInstance3D and x.get_surface_override_material(k) else mesh.surface_get_material(k)))
	for m in ms:
		var n := 0
		while m:
			var key := "?"
			if m is ShaderMaterial and m.shader: key = "own %d" % m.shader.get_rid().get_id(); var nm = Fx.shaders.find_key(m.shader); if nm: key = nm
			elif m is StandardMaterial3D: key = "std t%d b%d c%d s%d d%d v%d bb%d %s%s%s%s" % [m.transparency, m.blend_mode, m.cull_mode, m.shading_mode, m.depth_draw_mode, int(m.vertex_color_use_as_albedo), m.billboard_mode, "tex " if m.albedo_texture else "", "emi " if m.emission_enabled else "", "rim " if m.rim_enabled else "", "sten " if m.stencil_mode else ""]
			out.append(key + (" many" if not x is MeshInstance3D else "")); m = m.next_pass; n += 1
			if n > 5: break
	return out
func wait(n: int) -> void: for k in n: await get_tree().process_frame
func skip(n: int) -> void: RenderingServer.render_loop_enabled = false; await wait(n); RenderingServer.render_loop_enabled = true; await wait(3)   # time goes by without a picture of it
func play(till: Callable, most := 8.0) -> void:   # the match and its picture in step, one tick a frame
	main.set_physics_process(false); main.set_process(false); var n := int(most * 60)
	while n > 0 and not till.call():
		n -= 1
		for b in main.brains: b.tick(Sim.DT)
		main.sim.step(); main.view.cursor = main.sim.bodies[0].cmd.aim; main.view.hear(main.sim.ev); main.sim.ev.clear(); RenderingServer.render_loop_enabled = n % 6 == 0; await get_tree().process_frame
	RenderingServer.render_loop_enabled = true; await get_tree().process_frame
func run(secs: float) -> void:   # play on without drawing each frame
	main.set_physics_process(false); RenderingServer.render_loop_enabled = false
	for k in int(secs * 60):
		var s: Sim = main.sim
		for b in main.brains: b.tick(Sim.DT)
		s.step(); if main.view: main.view.cursor = s.bodies[0].cmd.aim; main.view.hear(s.ev)
		s.ev.clear()
		if k % 2 == 0: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
