extends Node
## Pictures for checking by eye. AGON_SHOT="title,select:hades,fp:zeus:koth:20,watch:flash:30" AGON_OUT=/tmp/shots
var main: Node
func _ready() -> void:
	main = get_parent(); Sfx.off = true; if OS.has_environment("AGON_SHARP"): Settings.sharp = float(OS.get_environment("AGON_SHARP")); Settings.rate = true; Settings.apply()
	if OS.has_environment("AGON_SOFT"): Settings.soft = true; Settings.apply()   # as a player with the usual settings sees it
	await get_tree().process_frame
	var out := OS.get_environment("AGON_OUT") if OS.has_environment("AGON_OUT") else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(out)
	var i := 0
	for job in OS.get_environment("AGON_SHOT").split(","):
		var a := job.split(":")
		match a[0]:
			"title": main.title(); await wait(4)
			"stances":   # stances:hero:hero... : how they stand in the menus, up to four
				main.title(); main.vista.empty(); var rest_ := a.slice(1)
				for k_ in rest_.size(): main.vista.fighter(rest_[k_], Vector3(0.1 + k_ * 1.3, 0, 0.2))
				await wait(20)
			"faces":   # faces:hero:hero:hero : heads up close, from the front and from the side a little
				main.title(); main.vista.empty(); var v_: Vista = main.vista; v_.set_process(false); v_.cam.fov = 8.5 + 3.0 * maxf(0.0, a.size() - 3); v_.cam.position = Vector3(0, 1.6, 9.0); v_.cam.look_at(Vector3(0, 1.6, 0))
				for c_ in main.ui.get_children(): if c_ != v_: c_.visible = false
				for k_ in (a.size() - 1) * 2:
					var x_: Node3D = v_.fighter(a[1 + k_ / 2], Vector3((k_ - a.size() + 1.5) * 0.68, 0, 2.0), PI + (0.75 if k_ % 2 else 0.0))
					for y_ in x_.get_children(): if y_ is Stance: y_.queue_free()
					var h_: Node3D = x_.find_child("head", true, false); x_.position.y += 1.42 - h_.global_position.y
				await wait(20)
			"friends": main.friends(); await wait(4)
			"lobby":
				main.net.host(); main.net.people[2] = {"name": "Damon", "team": 1, "hero": "medusa"}; main.net.people[3] = {"name": "Itzel", "team": 0, "hero": "ah_puch"}
				main.to_lobby(); await wait(6)
			"models": await models(a.slice(1)); await wait(4)   # models:hero:hero  front, side and back of each
			"things": things(a.slice(1)); await wait(4)   # things:cup:altar  props side by side, all made the same size
			"acts": await acts(a.slice(1), out, i)   # acts:hero:hero  one fighter from close by: at rest, running, running sideways, attacking, casting, in the air, with a shield up or a bow drawn
			"grips": await grips(a.slice(1), out, i)   # grips:hero:hero  what each sees: at rest, and in the middle of an attack
			"clips": await clips(a[1], a.slice(2)); await wait(4)
			"film": await film(a[1], a[2], out, i, a[3] if a.size() > 3 else "")   # film:hero:what, a strip of what you see
			"smooth": await smooth(float(a[1]))
			"poses": await poses(a[1]); await wait(2)   # poses:hero  forward, back, left, right, in the air, looking up, looking down
			"tie":   # tie:hero:secs[:foe[:out]] : a lasting thread to a friend (or foe), through your own eyes or from outside
				Settings.mode = "koth"; main.force_map = "court"; main.begin("pythia" if a.size() > 4 else a[1]); await run(0.4, ""); var mq: Match = main.m; mq.state = Match.PLAY; mq.open = true
				for o in mq.fighters: for b in o.get_children(): if b is Brain: b.free()
				var by2: Fighter = mq.me if a.size() <= 4 else mq.friends(0).filter(func(o): return o != mq.me and o.d.role == Heroes.DATA[a[1]].role)[0]
				if by2.hero != a[1]: mq.swap(by2, a[1])
				var who2: Fighter = mq.foes(0)[0] if a.size() > 3 and a[3] == "foe" else mq.friends(0).filter(func(o): return o != mq.me and o != by2)[0]
				if a.size() > 4: mq.me.global_position = Vector3(-6, 0.1, 9); main.player.yaw = -0.6; main.player.pitch = 0.0; by2.global_position = Vector3(-4.5, 0.1, 3)
				else: by2.global_position = Vector3(-2, 0.1, 9); main.player.yaw = 0.0; main.player.pitch = 0.0
				who2.global_position = by2.global_position + (Vector3(1.2, 0, -7) if a.size() <= 4 else Vector3(6, 0, -1)); who2.hp = 40.0; await run(0.3, "")
				for z in int(float(a[2]) * 60.0): by2.cmd.yaw = atan2(-(who2.global_position - by2.global_position).x, -(who2.global_position - by2.global_position).z) if by2 != mq.me else main.player.yaw; Fx.stream(by2, who2, {"hades": "chain", "arachne": "silk", "medusa": "gaze"}.get(a[1], "bloom")); await get_tree().process_frame
			"near":   # near:hero:metres : a friend right in front of you
				Settings.mode = "koth"; main.force_map = "court"; main.begin("zeus"); await run(1.0, "")
				var pal: Fighter = main.m.fighters.filter(func(o): return o.team == 0 and o != main.m.me)[0]
				for o in main.m.fighters: for b in o.get_children(): if b is Brain: b.set_physics_process(false)
				pal.global_position = main.m.me.global_position - Basis(Vector3.UP, main.player.yaw).z * float(a[2]); pal.reset_physics_interpolation(); await wait(4)
			"words":   # words:map : the wheel of words, and what friends say
				seed(3); Settings.mode = "koth"; main.force_map = a[1]; main.begin("hyacinthus"); await run(0.5, "")
				var mt: Match = main.m; var pals := mt.friends(0).filter(func(o): return o != mt.me); for o in mt.fighters: for b in o.get_children(): if b is Brain: b.free()
				mt.state = Match.PLAY; mt.open = true; mt.me.global_position = Vector3(0, 0.1, 13); main.player.yaw = 0.0; main.player.pitch = 0.0
				for j in 4: pals[j].global_position = mt.arena.floor_at(Vector3([-3, 3, 1, -5][j], 1.5, [6, 5, -1, -6][j])) + Vector3.UP * 0.1; pals[j].cmd.yaw = PI
				await run(0.4, ""); for j in 4: mt.words.speak(pals[j], ["heal", "hello", "ult", "thanks"][j])
				mt.words.speak(mt.me, "here"); await run(0.5, ""); await wait(2); get_viewport().get_texture().get_image().save_png("%s/words_0.png" % out)
				main.player.wheel = true; main.player.picked = Vector2(60, -58); await wait(3)
			"line":   # line:map : five foes and four friends standing at measured distances
				seed(3); Settings.mode = "koth"; main.force_map = a[1]; main.begin("pythia"); await run(0.5, "")
				var mt: Match = main.m; var foes := mt.foes(0); var pals := mt.friends(0).filter(func(o): return o != mt.me)
				for o in mt.fighters: for b in o.get_children(): if b is Brain: b.free()
				mt.state = Match.PLAY; mt.open = true
				for j in 5: mt.swap(foes[j], ["hades", "medusa", "set", "thor", "xochipilli"][j])
				for j in 4: mt.swap(pals[j], ["achilles", "loki", "ra", "khepri"][j])
				mt.me.global_position = Vector3(0, 0.1, 13 if a[1] != "two_truths" else 8.6); main.player.yaw = 0.0; main.player.pitch = -0.05
				for j in 5: foes[j].global_position = mt.arena.floor_at(Vector3([-4, 3, -6.5, 6, 0][j], 1.5, [4, 1, -5, -8, -13][j])) + Vector3.UP * 0.1; foes[j].cmd.yaw = PI
				for j in 4: pals[j].global_position = mt.arena.floor_at(Vector3([-2, 5, 1.5, -4.5][j], 1.5, [7, 6, -4, -10][j])) + Vector3.UP * 0.1
				await run(0.4, "")
				if a.size() > 2:   # line:map:signs : everyone under something
					for j in 5: foes[j].give(["stun", "fury", "stone", "root", "sleep"][j], 30.0, 1.0)
					for j in 4: pals[j].give(["fury", "guard", "slow", "charm"][j], 30.0, 0.5)
					mt.me.give("slow", 30.0, 0.5); mt.me.give("fury", 30.0, 1.2); foes[0].give("slow", 30.0, 0.5); foes[0].give("wither", 30.0); pals[0].give("invuln", 30.0); foes[1].give("ink", 30.0, 1.2)
					await run(0.3, "")
				Zone.make(foes[0], mt.arena.floor_at(Vector3(5, 1.5, 0)), 3.5, 9.0, 99.0, func(_z): pass, [["dome", 3.5], ["vapour", 3.5, Color(1, 0.7, 0.3)]])
				Zone.make(pals[0], mt.arena.floor_at(Vector3(-5, 1.5, -1)), 3.5, 9.0, 99.0, func(_z): pass, [["dome", 3.5], ["vapour", 3.5, Color(1, 0.7, 0.3)]])
				Projectile.launch(foes[1], Vector3(1.5, 1.6, 5), Vector3(-0.4, 0, 1).normalized(), {"dmg": 0.0, "speed": 1.0, "rad": 0.1, "look": "soul"}); Projectile.launch(pals[1], Vector3(1.8, 1.8, 6), Vector3(0, 0, -1), {"dmg": 0.0, "speed": 1.0, "rad": 0.1, "look": "soul"})
				await run(0.6, ""); await wait(2)
			"shape":   # shape:map:hero:slot:secs[:friend] : one ability, seen from in front
				Settings.mode = "koth"; main.force_map = a[1]; main.begin("pythia"); await run(0.3, "")
				var ms: Match = main.m; ms.state = Match.PLAY; ms.open = true
				for o in ms.fighters: for b in o.get_children(): if b is Brain: b.free()
				var by: Fighter = (ms.friends(0).filter(func(o): return o != ms.me) if a.size() > 5 else ms.foes(0))[0]
				for o in ms.foes(0) if a.size() <= 5 else ms.friends(0): if o != ms.me and o.hero == a[2]: by = o
				if by.hero != a[2]: ms.swap(by, a[2])
				ms.me.global_position = ms.arena.floor_at(Vector3(-1.5, 3, 11)) + Vector3.UP * 0.1; main.player.yaw = -0.15; main.player.pitch = 0.0; by.global_position = ms.arena.floor_at(Vector3(3, 3, 0)) + Vector3.UP * 0.1; await run(0.3, "")
				by.cmd.yaw = (2.6 if a[3] == "q" else 0.8) if a[3] != "alt" else PI * 1.25; by.cmd.aim_at = Vector3(-1, 1.0, 2) if a[3] != "alt" else Vector3(-2, 1.0, 9)
				if OS.has_environment("AGON_AT_ME"): by.global_position = ms.me.global_position + Vector3(1.0, 0, -5.5); by.cmd.aim_at = ms.me.head_pos() + Vector3(-0.3, -0.2, 0); by.cmd.yaw = PI   # what it is to stand in it
				if a[3] == "fire": by.body.pour = 9.0; Fx._jet(by, 8.0); by.get_node("Jet").kept = 9.0
				else: print("cast ", a[2], " ", Kits.cast(by, a[3])); if a[3] == "q": ms.on_ult(by)
				if OS.has_environment("AGON_UNDER"): var foot := by.global_position; ms.me.global_position = Vector3(foot.x + 0.6, 0.6, foot.z + 4.0); main.player.yaw = 0.0; main.player.pitch = 0.75   # and from right below
				await run(float(a[4]), ""); await wait(2)
			"falls":   # falls:hero:front|back|side : nine moments of someone being struck down
				Settings.mode = "koth"; main.force_map = "court"; main.begin("pythia"); await run(0.3, "")
				var mf: Match = main.m; mf.state = Match.PLAY; mf.open = true
				for o in mf.fighters: for b in o.get_children(): if b is Brain: b.free()
				var foe9: Fighter = mf.foes(0)[0]; if foe9.hero != a[1]: mf.swap(foe9, a[1])
				for o in mf.fighters: if o != foe9 and o != mf.me: o.global_position = Vector3(0, 0.3, 26)
				mf.me.global_position = Vector3(0, 0.2, 14); main.player.visible = false; main.hud.visible = false; foe9.global_position = Vector3(0, 0.4, 3); foe9.cmd.yaw = PI * 0.5
				var c9 := Camera3D.new(); mf.add_child(c9); c9.fov = 42.0; c9.look_at_from_position(Vector3(0, 3.2, 8.6), Vector3(0, 1.0, 3)); c9.make_current(); await run(0.5, "")
				foe9.hurt(9999.0, mf.me, {"from": foe9.global_position + {"front": Vector3(-3, 1, 0), "back": Vector3(3, 1, 0), "side": Vector3(0, 1, 3)}[a[2]]}); var st8 := Image.create(1440, 810, false, Image.FORMAT_RGB8)
				for ii in 9:
					await run([0.06, 0.12, 0.12, 0.14, 0.16, 0.25, 0.9, 0.55, 0.3][ii], ""); c9.make_current(); await wait(2)
					var i8 := get_viewport().get_texture().get_image(); i8.convert(Image.FORMAT_RGB8); i8.resize(480, 270, Image.INTERPOLATE_BILINEAR); st8.blit_rect(i8, Rect2i(0, 0, 480, 270), Vector2i(ii % 3 * 480, ii / 3 * 270))
				st8.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"mydeath":   # mydeath:hero : nine moments of falling yourself, and coming back
				Settings.mode = "koth"; main.force_map = "court"; main.begin(a[1]); await run(0.3, "")
				var md: Match = main.m; md.state = Match.PLAY; md.open = true; await run(14.0, "zeus"); for bb in md.me.get_children(): if bb is Brain: bb.free()
				var kil: Fighter = md.foes(0)[0]; md.me.hp = 5.0; md.me.hurt(9999.0, kil, {"from": kil.global_position}); var st7 := Image.create(1440, 810, false, Image.FORMAT_RGB8)
				for ii in 9:
					await run([0.12, 0.2, 0.25, 0.35, 0.4, 0.4, 1.0, 3.0, 2.0][ii], ""); await wait(3)
					var i7 := get_viewport().get_texture().get_image(); i7.convert(Image.FORMAT_RGB8); i7.resize(480, 270, Image.INTERPOLATE_BILINEAR); st7.blit_rect(i7, Rect2i(0, 0, 480, 270), Vector2i(ii % 3 * 480, ii / 3 * 270))
				st7.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"moves":   # moves:hero:run|back|side|jump|slide : eight moments side by side, seen from the side
				Settings.mode = "koth"; main.force_map = "court"; main.begin("pythia"); await run(0.3, "")
				var mv: Match = main.m; mv.state = Match.PLAY; mv.open = true
				for o in mv.fighters: for b in o.get_children(): if b is Brain: b.free()
				var one2: Fighter = mv.friends(0).filter(func(o): return o != mv.me)[0]
				for o in mv.friends(0): if o.hero == a[1]: one2 = o
				if one2.hero != a[1]: mv.swap(one2, a[1])
				for o in mv.fighters: if o != one2 and o != mv.me: o.global_position = Vector3(0, 0.3, 26)
				mv.me.global_position = Vector3(0, 0.2, 14); main.player.visible = false; main.hud.visible = false; one2.global_position = Vector3(-4, 0.4, 3); one2.cmd.yaw = -PI * 0.5
				var cm := Camera3D.new(); mv.add_child(cm); cm.fov = 40.0; cm.make_current(); await run(0.4, "")
				one2.cmd.slide = a[2] == "crouch"; await run(0.4, ""); one2.cmd.move = {"back": Vector2(0, -1), "side": Vector2(1, 0)}.get(a[2], Vector2(0, 1)); var strip := Image.create(1600, 900, false, Image.FORMAT_RGB8)
				await run(0.35 if a[2] in ["jump", "slide"] else 0.5, "")
				if a[2] == "jump": one2.cmd.jump = true
				if a[2] in ["slide", "crouch"]: one2.cmd.slide = true
				for ii in 8:
					await run(0.1 if a[2] in ["jump", "slide"] else 0.067, ""); var foot: Vector3 = one2.get_global_transform_interpolated().origin; if a[2] == "jump": foot.y = 0.4
					cm.look_at_from_position(foot + Vector3(0, 1.5, 7.0), foot + Vector3(0, 1.15 + 0.5 * float(a[2] == "jump"), 0)); cm.make_current(); await wait(2)
					var im2 := get_viewport().get_texture().get_image(); im2.convert(Image.FORMAT_RGB8); strip.blit_rect(im2, Rect2i(600, 225, 400, 450) if im2.get_width() == 1600 else Rect2i(0, 0, 1, 1), Vector2i(ii % 4 * 400, ii / 4 * 450))
				strip.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"draws":   # draws:hero:key:step : nine moments of one held attack or ability, from inside
				Settings.mode = "range"; main.begin(a[1]); await run(1.0, ""); var st9 := Image.create(1440, 810, false, Image.FORMAT_RGB8); Input.action_press(a[2])
				for ii in 9:
					await run(float(a[3]), ""); await RenderingServer.frame_post_draw
					if ii == 5: Input.action_release(a[2])
					var i9 := get_viewport().get_texture().get_image(); i9.convert(Image.FORMAT_RGB8); i9.resize(480, 270, Image.INTERPOLATE_BILINEAR); st9.blit_rect(i9, Rect2i(0, 0, 480, 270), Vector2i(ii % 3 * 480, ii / 3 * 270))
				st9.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"cast":   # cast:hero:key:step : six moments of an ability from inside, with three foes and a friend standing close
				Settings.mode = "koth"; main.force_map = "court"; main.begin(a[1]); await run(1.0, ""); var mc: Match = main.m; mc.state = Match.PLAY; mc.open = true; var s6 := Image.create(1920, 720, false, Image.FORMAT_RGB8)
				for o in mc.fighters: for b in o.get_children(): if b is Brain: b.free()
				mc.me.global_position = mc.arena.points[0] + Vector3(0, 0.1, 9.0); main.player.yaw = 0.0; mc.me.faith = 100.0; mc.me.reset_physics_interpolation(); var fo6: Array = mc.foes(0)
				for ii in mc.fighters.size(): if mc.fighters[ii] != mc.me: mc.fighters[ii].global_position = Vector3(40, 0, 40 + ii * 2)
				for ii in 3: fo6[ii].global_position = mc.me.global_position + Vector3([-3.0, 0.3, 3.4][ii], 0, [-8.0, -6.5, -10.0][ii]); fo6[ii].cmd = Cmd.new(); fo6[ii].cmd.yaw = PI; fo6[ii].reset_physics_interpolation()
				mc.friends(0).filter(func(o): return o != mc.me)[0].global_position = mc.me.global_position + Vector3(-2.2, 0, -4.0)
				if a[2] == "reload": mc.me.ammo = 0
				if OS.has_environment("AGON_DOWN"): mc.me.global_position.y += float(OS.get_environment("AGON_DOWN")); main.player.pitch = -1.25   # looking down from so high up
				if OS.has_environment("AGON_LAST"): mc.me.ammo = int(OS.get_environment("AGON_LAST"))   # the last few shots
				await run(0.3, ""); Input.action_press(a[2])
				if a.size() > 5: Input.action_press("forward")   # cast:hero:key:step:hold:run
				for ii in 6:
					await run(float(a[3]), ""); await RenderingServer.frame_post_draw
					if ii == int(a[4] if a.size() > 4 else "0"): Input.action_release(a[2])
					var i6 := get_viewport().get_texture().get_image(); i6.convert(Image.FORMAT_RGB8); i6.resize(640, 360, Image.INTERPOLATE_BILINEAR); s6.blit_rect(i6, Rect2i(0, 0, 640, 360), Vector2i(ii % 3 * 640, ii / 3 * 360))
				s6.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"carved":   # carved:map : the first three stone gods in its walls, and its altar's fire
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.5, ""); var mv: Match = main.m; main.player.visible = false; main.hud.visible = false; var cv := Camera3D.new(); mv.add_child(cv); cv.fov = 60.0; cv.make_current(); var sv := Image.create(2560, 720, false, Image.FORMAT_RGB8); var nv := 0
				for o in mv.fighters: for b in o.get_children(): if b is Brain: b.free()
				for g in mv.arena.niches.slice(0, 3) + [null]:
					var at_: Vector3 = g[0] + Vector3.UP * 1.0 if g else mv.altar_at() + Vector3.UP; var way: Vector3 = g[1] if g else Vector3.BACK
					cv.look_at_from_position(Vector3(0, 1.7 if g else mv.altar_at().y + 1.8, 0) + Vector3(at_.x, 0, at_.z) + (way + way.cross(Vector3.UP) * 0.45) * (8.0 if g else 4.0), at_); await wait(4)
					if g == null: mv.arena.light(mv.point, 1, true); await run(0.4, "")
					var iv := get_viewport().get_texture().get_image(); iv.convert(Image.FORMAT_RGB8); iv.resize(1280, 720); sv.blit_rect(iv, Rect2i(320, 0, 640, 720), Vector2i(nv * 640, 0)); nv += 1
				sv.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"look":   # look:map:column:row:up:column:row:up ... : a map from one place to another, by its squares. More sixes make more pictures
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.5, ""); var ml: Match = main.m; main.player.visible = false; main.hud.visible = false; var cl := Camera3D.new(); ml.add_child(cl); cl.fov = 72.0; cl.make_current()
				for o in ml.fighters: for b in o.get_children(): if b is Brain: b.free()
				for k in range(2, a.size() - 5, 6):
					cl.look_at_from_position(ml.arena.pos(float(a[k]), float(a[k + 1]), float(a[k + 2])), ml.arena.pos(float(a[k + 3]), float(a[k + 4]), float(a[k + 5]))); await wait(3); get_viewport().get_texture().get_image().save_png("%s/look_%d.png" % [out, k / 6])
			"around":   # around:map:column:row:metres : what stands there
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.3, ""); var spot: Vector3 = main.m.arena.pos(float(a[2]), float(a[3]), 1.0)
				for x_: GeometryInstance3D in main.m.find_children("*", "GeometryInstance3D", true, false):
					var bx: AABB = x_.global_transform * x_.get_aabb()
					if bx.grow(float(a[4])).has_point(spot): print("NEAR ", x_.name, " in ", x_.get_parent().name, " size ", bx.size.snappedf(0.1), " mat ", x_.material_override.shader.resource_name if x_.material_override is ShaderMaterial else x_.material_override)
			"load":   # load:map:secs : what a real fight costs, second by second. Script time is taken with nothing drawn, so it is the game's own work
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); var ml_: Match = main.m; var bl_ := Brain.new(); bl_.setup(ml_.me, 1); ml_.me.add_child(bl_); await run(25.0, ""); var tops := [0, 0, 0]
				for s_ in int(a[2]):
					await run(0.9, ""); get_viewport().disable_3d = true; await wait(3); var pr := 0.0; var ph := 0.0; var worst := 0.0
					for q_ in 12: await get_tree().process_frame; var one := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; pr += one; worst = maxf(worst, one); ph += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
					get_viewport().disable_3d = false; await wait(3); var dr := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); var tr_ := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
					print("LOAD %2d  scripts %.1f ms (worst %.1f)  physics %.1f ms  draws %d  triangles %dk  nodes %d" % [s_, pr / 12, worst, ph / 12, dr, tr_ / 1000, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
			"who":   # who:map : which scripts take the time in a fight. Each kind is stopped for a while and the difference is its share
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); var mw_: Match = main.m; var bw_ := Brain.new(); bw_.setup(mw_.me, 1); mw_.me.add_child(bw_); var Probe = load("res://tests/probe.gd")
				for q_ in 2: var pb = Probe.new(); pb.last = q_ == 1; pb.process_priority = 100000 * (1 if q_ else -1); pb.process_physics_priority = pb.process_priority; add_child(pb)
				await run(28.0, ""); get_viewport().disable_3d = true; var kinds := {}
				for x_ in get_tree().root.find_children("*", "", true, false):
					if x_.get_script() and (x_.is_processing() or x_.is_physics_processing()) and not x_.get_script().resource_path.contains("tests"): kinds[x_.get_script().resource_path.get_file()] = true
				for k_ in [""] + kinds.keys() + [""]:
					var tot := [0.0, 0.0, 0.0]; var cut := [0.0, 0.0, 0.0]; var count := 0
					for turn_ in 3:
						Probe.clear(); await run(0.35, ""); var one: Array = Probe.said(); for i_ in 3: tot[i_] += one[i_] / 3.0
						if k_ == "": continue
						var stopped := get_tree().root.find_children("*", "", true, false).filter(func(x): return x.get_script() and x.get_script().resource_path.get_file() == k_); count = stopped.size()
						var was_ := stopped.map(func(x): return [x, x.is_processing(), x.is_physics_processing()])
						for x in stopped: x.set_process(false); x.set_physics_process(false)
						Probe.clear(); await run(0.2, ""); one = Probe.said(); for i_ in 3: cut[i_] += one[i_] / 3.0
						for w_ in was_: if is_instance_valid(w_[0]): w_[0].set_process(w_[1]); w_[0].set_physics_process(w_[2])
					if k_ == "": print("WHO all: process %.2f ms (worst %.2f), physics %.2f ms" % [tot[0], tot[2], tot[1]])
					else: print("WHO %-20s x%-3d process %5.2f  physics %5.2f" % [k_, count, tot[0] - cut[0], tot[1] - cut[1]])
			"cost":   # cost:map : what there is to draw, the heaviest first
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.5, ""); var tally := {}
				for x_: GeometryInstance3D in main.m.find_children("*", "GeometryInstance3D", true, false):
					var tris := 0; var times := 1; var what_: Mesh = x_.mesh if x_ is MeshInstance3D else x_.multimesh.mesh if x_ is MultiMeshInstance3D else null
					if x_ is MultiMeshInstance3D: times = x_.multimesh.instance_count
					if what_ == null or not x_.is_visible_in_tree(): continue
					for k_ in what_.get_surface_count(): var ar := what_.surface_get_arrays(k_); tris += (ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] else ar[Mesh.ARRAY_VERTEX].size()) / 3
					var up_n: Node = x_; var key := String(x_.name)
					while up_n and up_n != main.m: if up_n is Fighter: key = "fighter"; break
					else: up_n = up_n.get_parent()
					if key.begins_with("@"): key = "%s surfaces %d" % [what_.resource_path.get_file() if what_.resource_path else what_.get_class(), what_.get_surface_count()]
					var t_: Array = tally.get(key, [0, 0, 0]); t_[0] += tris * times; t_[1] += what_.get_surface_count(); t_[2] += 1; tally[key] = t_
				var names_ := tally.keys(); names_.sort_custom(func(p_, q_): return tally[p_][0] > tally[q_][0])
				for n_ in names_.slice(0, 24): print("COST %-34s %8d triangles %5d draws %5d pieces" % [n_, tally[n_][0], tally[n_][1], tally[n_][2]])
				await wait(4); print("FRAME %d draws %d triangles %d objects" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
				names_.sort_custom(func(p_, q_): return tally[p_][1] > tally[q_][1])
				for n_ in names_.slice(0, 12): print("DRAW %-34s %8d triangles %5d draws %5d pieces" % [n_, tally[n_][0], tally[n_][1], tally[n_][2]])
			"wakes":   # wakes:map:team:point : what someone sees on coming back
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.1, ""); var mw: Match = main.m; mw.point = int(a[3]); var pw := mw.arena.spawn_point(int(a[2]), 0, mw.point)
				mw.me.global_position = pw; mw.me.velocity = Vector3.ZERO; main.player.yaw = mw.arena.facing(pw, mw.point); await wait(8)
			"room":   # room:map:team:point : inside where a team starts, looking out and then looking back
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("zeus"); await run(0.1, ""); var mr: Match = main.m; mr.point = int(a[3]); var ar := mr.arena; var k_r: int = ar.room_at[ar.cell(ar.spawn_point(int(a[2]), 0, mr.point))]
				var lo_r := Vector3.INF; var hi_r := -Vector3.INF; var out_r: Vector3 = ar._front(k_r)[0][0][0]
				for p_r: Vector3 in ar.spawns[k_r]: lo_r = lo_r.min(p_r); hi_r = hi_r.max(p_r)
				main.player.visible = false; main.hud.visible = false; for o in mr.fighters: o.visible = false
				var st_r := Image.create(1600, 450, false, Image.FORMAT_RGB8); var c_r := Camera3D.new(); c_r.fov = 80; mr.add_child(c_r); c_r.make_current(); var mid_r := (lo_r + hi_r) * 0.5; var back_r := mid_r + (mid_r - out_r) * Vector3(1, 0, 1) * 0.9
				for i_r in 2:
					c_r.look_at_from_position((back_r if i_r == 0 else out_r.lerp(mid_r, 0.2)) * Vector3(1, 0, 1) + Vector3.UP * 1.8, (out_r if i_r == 0 else back_r) * Vector3(1, 0, 1) + Vector3.UP * 1.9); c_r.make_current(); await wait(3)
					var im_r := get_viewport().get_texture().get_image(); im_r.convert(Image.FORMAT_RGB8); im_r.resize(800, 450); st_r.blit_rect(im_r, Rect2i(0, 0, 800, 450), Vector2i(i_r * 800, 0))
				st_r.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"flight":   # flight:hero:hero : each hero's shot in the air, a row each: three moments of your own, then three of a foe's that flies past you
				var sf := Image.create(1920, 180 * (a.size() - 1), false, Image.FORMAT_RGB8); Settings.mode = "koth"; main.force_map = "court"
				for r in range(1, a.size()):
					main.begin(a[r]); await run(1.0, ""); var mf: Match = main.m; mf.state = Match.PLAY; mf.open = true; var by: Fighter = mf.foes(0)[0]; by.become(a[r]); mf.paint(by); mf.me.global_position = mf.arena.points[0] + Vector3(4, 0.2, 14)
					main.player.yaw = 0.0; mf.me.cmd.yaw = 0.0; await run(0.2, "")
					for o in mf.fighters: for b in o.get_children(): if b is Brain: b.free()
					var fw3: Vector3 = -main.player.cam.global_basis.z; fw3.y = 0.0; fw3 = fw3.normalized(); by.global_position = mf.me.global_position + fw3 * 15.0 + fw3.cross(Vector3.UP) * -3.0; by.reset_physics_interpolation()
					for side3 in 2:
						if side3 == 0: Input.action_press("fire"); await run(0.72 if a[r] == "atalanta" else 0.02, ""); Input.action_release("fire")
						else: await run(1.0, ""); by.cmd.aim_at = mf.me.head_pos() + fw3.cross(Vector3.UP) * -1.0; var v3: Vector3 = by.cmd.aim_at - by.muzzle(); by.cmd.yaw = atan2(-v3.x, -v3.z); by.cmd.fire = true; await run(0.72 if a[r] == "atalanta" else 0.03, ""); by.cmd.fire = false
						for ii in 3:
							for z in 3: await get_tree().physics_frame
							await RenderingServer.frame_post_draw; var i9 := get_viewport().get_texture().get_image(); i9.convert(Image.FORMAT_RGB8); i9 = i9.get_region(Rect2i(i9.get_width() / 4, i9.get_height() / 4, i9.get_width() / 2, i9.get_height() / 2)); i9.resize(320, 180); sf.blit_rect(i9, Rect2i(0, 0, 320, 180), Vector2i((side3 * 3 + ii) * 320, (r - 1) * 180))
				sf.save_png("%s/%02d_flight_strip.png" % [out, i])
			"hits":   # hits:hero:metres:step : the same, with a foe in front of you
				Settings.mode = "range"; main.begin(a[1]); await run(1.0, ""); var sh := Image.create(1440, 810, false, Image.FORMAT_RGB8); var foe_: Fighter = main.m.foes(0)[0]
				for b in foe_.get_children(): if b is Brain: b.free()
				var fwd: Vector3 = -main.player.cam.global_basis.z; fwd.y = 0.0; foe_.global_position = main.m.me.global_position + fwd.normalized() * float(a[2]); foe_.reset_physics_interpolation(); await run(0.1, ""); Input.action_press("fire")
				for ii in 9:
					await run(float(a[3]), ""); await RenderingServer.frame_post_draw
					var i9 := get_viewport().get_texture().get_image(); i9.convert(Image.FORMAT_RGB8); var mid := Vector2i(i9.get_width() / 2, i9.get_height() / 2); sh.blit_rect(i9, Rect2i(mid - Vector2i(240, 135), Vector2i(480, 270)), Vector2i(ii % 3 * 480, ii / 3 * 270))
				Input.action_release("fire"); sh.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])
			"struck":   # struck:hero : being hit from three sides while low, and a kill
				Settings.mode = "range"; main.begin(a[1]); await run(1.0, ""); var ms: Fighter = main.m.me; ms.hp = ms.max_hp * (0.95 if a.size() < 3 else 0.3)
				ms.hurt(30.0, main.m.foes(0)[0], {"from": ms.global_position + Vector3(9, 0, 1)}); ms.hurt(8.0, main.m.foes(0)[0], {"from": ms.global_position + Vector3(-6, 0, 5)}); main.m.foes(0)[1].hurt(5000.0, ms, {})
				if a.size() > 3: ms.give("ink", 3.0); ms.give("slow", 3.0, 0.7); ms.give("root", 2.0); main.m.foes(0)[2].hurt(5000.0, ms, {})
				await run(0.05, ""); await wait(2)
			"mended":   # mended:hero[:thread] : healing the friend in front of you, and being healed; or the thread of petals that holds
				Settings.mode = "range"; main.force_map = ""; main.begin(a[1]); await run(1.0, ""); var mt: Match = main.m; var fr2: Fighter = mt.friends(0).filter(func(o): return o != mt.me)[0]
				var fw: Vector3 = -main.player.cam.global_basis.z; fw.y = 0.0; fr2.global_position = mt.me.global_position + fw.normalized() * 5.0; fr2.reset_physics_interpolation(); fr2.hp = fr2.max_hp * 0.3; mt.me.hp = mt.me.max_hp * 0.4
				if a.size() > 2:
					for ii in 70: Fx.stream(mt.me, fr2, a[2]); Fx.stream(fr2, mt.friends(0)[-1], a[2]); await get_tree().physics_frame
					await get_tree().process_frame; get_viewport().get_texture().get_image().save_png("%s/thread.png" % out); continue
				for ii in 5: fr2.heal(30.0, mt.me); mt.me.hp = 80.0; mt.me.heal(40.0, fr2); await run(0.21, "")
				await wait(2)
			"crowd":   # crowd:hero:metres... : friends side by side, each a little closer
				Settings.mode = "koth"; main.force_map = "court"; main.begin(a[1]); await run(0.5, ""); var mw: Match = main.m; var fw2: Vector3 = -main.player.cam.global_basis.z; fw2.y = 0.0; fw2 = fw2.normalized(); var side2 := fw2.cross(Vector3.UP); var ii2 := 0
				for o in mw.fighters: for b in o.get_children(): if b is Brain: b.free()
				for o in mw.friends(0).filter(func(o): return o != mw.me).slice(0, a.size() - 2):
					o.global_position = mw.me.global_position + (fw2 + side2 * (ii2 - 1) * 0.55).normalized() * float(a[2 + ii2]); o.cmd.yaw = PI; o.reset_physics_interpolation(); ii2 += 1
				await run(0.4, ""); await wait(2)
			"stutter":   # the longest picture while everything is used for the first time
				Settings.mode = "koth"; main.force_map = "court"; main.begin("zeus"); await wait(30); var ms2: Match = main.m; ms2.state = Match.PLAY; ms2.open = true
				var usual := 0; var worst := 0
				for ii in 40:
					var t0 := Time.get_ticks_msec(); var e2: Fighter = ms2.foes(0)[ii % 5]; var at2: Vector3 = main.player.cam.global_transform * Vector3(0, 0, -8)
					if ii == 10: Fx.unleash(e2); Fx.boom(ms2, at2, 3.0, Color.RED)
					if ii == 15: Projectile.launch(e2, at2, Vector3.UP, {"dmg": 1.0, "speed": 5.0, "rad": 0.2, "look": "soul", "life": 1.0}); Projectile.launch(e2, at2, Vector3.UP, {"dmg": 1.0, "speed": 5.0, "rad": 0.2, "look": "chain", "life": 1.0})
					if ii == 20: Fx.strike(ms2, at2, 3.0); Fx.wave(e2, at2, 4.0)
					await wait(1); var took := Time.get_ticks_msec() - t0
					if ii < 10: usual = maxi(usual, took)
					else: worst = maxi(worst, took)
				print("usual ", usual, " ms, worst ", worst, " ms")
			"close":   # close:hero:slot:secs[:friend] : one attack or ability from the side, with someone three metres in front
				Settings.mode = "koth"; main.force_map = "court"; main.begin("pythia"); await run(0.3, "")
				var mc: Match = main.m; mc.state = Match.PLAY; mc.open = true
				for o in mc.fighters: for b in o.get_children(): if b is Brain: b.free()
				var fr := mc.friends(0).filter(func(o): return o != mc.me); var one: Fighter = fr[0]; var two: Fighter = fr[1] if a.size() > 4 else mc.foes(0)[0]
				for o in fr: if o.hero == a[1]: one = o
				if one == two: two = fr[0]
				if one.hero != a[1]: mc.swap(one, a[1])
				for o in mc.fighters: if o != one and o != two and o != mc.me: o.global_position = Vector3(0, 0.3, 26)
				one.global_position = Vector3(-1.6, 0.4, 3); two.global_position = Vector3(1.8, 0.4, 3); one.cmd.yaw = -PI * 0.5; two.cmd.yaw = PI * 0.5; two.hp = two.max_hp * 0.5
				mc.me.global_position = Vector3(0, 0.2, 14); var cc := Camera3D.new(); mc.add_child(cc); cc.fov = 55.0; cc.look_at_from_position(Vector3(0.2, 2.1, 7.6), Vector3(0.2, 1.75, 3)); cc.make_current(); main.player.visible = false; main.hud.visible = false
				await run(0.4, ""); one.cmd.aim_at = two.chest(); one.cmd.pitch = 0.0
				if a[2] in ["fire", "melee"]: one.cmd.set(a[2], true)
				elif a[2] == "alt" and one.hero in ["persephone", "charon", "achilles", "horus"]: one.cmd.alt = true
				else:
					Kits.cast(one, a[2])
					if a[2] == "q": one.body.attack(1.0, "ult", 0.3); mc.on_ult(one)
					else: one.body.gesture(one.hero, a[2])
				if OS.has_environment("AGON_HIT") and one.vars.has("shield"): await run(0.3, ""); Kits.block(one, 160.0, two.global_position)
				await run(float(a[3]), ""); cc.make_current(); await wait(2)
			"high":   # high[:foe] : a rainbow up to a gallery, a cloud, a pillar of wind and the great serpent
				Settings.mode = "flash"; main.force_map = "yggdrasil"; main.begin("pythia"); await run(0.3, "")
				var mh: Match = main.m; mh.state = Match.PLAY; mh.open = true
				for o in mh.fighters: for b in o.get_children(): if b is Brain: b.free()
				var us: Array = mh.friends(0).filter(func(o): return o != mh.me) if a.size() < 2 else mh.foes(0); var names := ["heimdall", "sun_wukong", "quetzalcoatl", "atalanta"]
				for ii in 4: if us[ii].hero != names[ii]: mh.swap(us[ii], names[ii])
				us = mh.friends(0).filter(func(o): return o != mh.me) if a.size() < 2 else mh.foes(0)
				for ii in 4: us[ii].global_position = [Vector3(6, 0.2, -34), Vector3(8, 0.2, -29), Vector3(4, 0.2, -30), Vector3(7, 0.2, -34)][ii]; us[ii].cmd.yaw = -PI * 0.5
				await run(0.3, ""); us[0].vars["bridge_to"] = Vector3(18.3, 3, -34); Kits.cast(us[0], "shift"); us[2].cmd.aim_at = Vector3(4, 0, -38); us[2].cmd.pitch = -0.3; Step.make(us[2], "wind", Vector3(3.5, 0, -38)); Kits.cast(us[1], "shift")
				us[0].cmd.move = Vector2(0, 1); us[3].cmd.move = Vector2(0, 1); await run(1.0, ""); us[0].cmd.move = Vector2.ZERO; us[3].cmd.move = Vector2.ZERO
				us[2].cmd.aim_at = Vector3(20, 11, -44); us[2].cmd.yaw = -PI * 0.5; us[2].cmd.pitch = 0.1; Kits.cast(us[2], "q"); await run(0.35, "")

				var ch := Camera3D.new(); main.m.add_child(ch); ch.far = 400.0; ch.fov = 70.0; ch.look_at_from_position(Vector3(11, 4.6, -22.0), Vector3(10, 3.4, -36)); ch.make_current(); main.player.visible = false; await wait(3)
			"with":   # with:hero:status:seconds in : what it looks like to suffer something
				Settings.mode = "range"; main.begin(a[1]); await run(1.0, ""); main.m.me.give(a[2], 3.0); await run(float(a[3]), ""); await wait(4)
			"view":   # view:map:x_y_z:x_y_z : the place itself, from there towards there
				Settings.mode = Maps.ALL[a[1]].mode; main.force_map = a[1]; main.begin("pythia"); await run(0.4, "")
				var c := Camera3D.new(); main.m.add_child(c); c.far = 400.0; c.fov = 75.0; var u := Array(a[2].split_floats("_")); var w := Array(a[3].split_floats("_"))
				c.look_at_from_position(Vector3(u[0], u[1], u[2]), Vector3(w[0], w[1], w[2])); c.make_current(); main.player.visible = false; await wait(4); c.make_current(); await wait(2); print("%s: %d thousand triangles, %d draw calls" % [a[1], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
			"fall":   # fall:hero : be felled by a dummy and watch it again
				Settings.mode = "koth"; main.force_map = "asphodel" if a.size() < 3 else ""; main.begin(a[1]); main.m.clock = 9.9; main.m.unlock = 0.1; await run(6.0, a[1])
				for r in 2:
					var foe: Fighter = main.m.foes(0).filter(func(o): return o.alive)[r]
					main.player.set_physics_process(true); main.m.me.hurt(9999.0, foe)
					await run(1.3, ""); await wait(2); print("KILLCAM showing ", main.kill_cam.showing, " first ", r == 0)
					await run(2.0, ""); await wait(3); get_viewport().get_texture().get_image().save_png("%s/fall_%d.png" % [out, r]); await run(2.0, ""); await wait(2); print("still ", main.kill_cam.showing); await run(5.5, "")
					print("alive ", main.m.me.alive, " showing ", main.kill_cam.showing, " scale ", Engine.time_scale)
					if r == 0 and a.size() > 2:   # fall:hero:round : the round ends while you watch, and the next is on another map
						main.m.me.hurt(9999.0, main.m.foes(0)[1]); await run(1.6, ""); var was: String = main.m.arena.id
						main.m.score[1] = 99.99; main.m.owner_team = 1; main.m._point_won(1); await run(14.0, ""); print("map ", was, " > ", main.m.arena.id, " showing ", main.kill_cam.showing)
						print("changed ", main.m.swap(main.m.me, "achilles")); await run(14.0, "")
			"feed":   # feed[:down] : falls, a kill of mine and someone back on their feet; or lying there myself
				seed(4); Settings.mode = "koth"; main.force_map = "court"; main.begin("persephone"); await run(0.5, "")
				var ff: Match = main.m; ff.state = Match.PLAY; ff.open = true; var fo := ff.foes(0); var fr := ff.friends(0).filter(func(o): return o != ff.me)
				for o in ff.fighters: for b in o.get_children(): if b is Brain: b.free()
				for x in [[fo[0], fr[0], "q"], [fr[1], fo[1], "alt"], [fo[2], fr[2], "e"]]: ff.feed.emit(x[0], x[1], x[0].hero + "_" + x[2])
				ff.risen.emit(ff.me, fr[0], "persephone_q"); ff.feed.emit(ff.me, fo[3], "persephone_fire"); await run(0.3, "")
				if a.size() > 1: Match.cause = fo[1].hero + "_e"; ff.me.hurt(9999.0, fo[1]); await run(0.7, "")
				await wait(2)
			"icons":   # last in the list, it stays on top: every ability's picture, one hero to a row of six
				var board := Control.new(); var layer := CanvasLayer.new(); layer.layer = 50; layer.add_child(board); add_child(layer); board.set_anchors_preset(Control.PRESET_FULL_RECT)
				board.draw.connect(func():
					board.draw_rect(Rect2(0, 0, 1600, 900), Color(0.07, 0.08, 0.12))
					for n in Heroes.ORDER.size():
						var at := Vector2(30 + (n % 4) * 395, 60 + (n / 4) * 105); board.draw_string(ThemeDB.fallback_font, at + Vector2(0, -28), Heroes.ORDER[n])
						for k in 5: Icons.draw(board, Heroes.ORDER[n], ["fire", "alt", "shift", "e", "q"][k], at + Vector2(24 + k * 68, 10), 27, Color.WHITE)); await wait(4)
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
					if a[4] == "q": mm.me.faith = 100.0; mm.state = Match.PLAY; mm.open = true
					Input.action_press(a[4]); await run(float(a[5]) if a.size() > 5 else 0.15, "")
				if mm.me and OS.has_environment("AGON_PING"): var fo: Array = mm.foes(0); mm.show_ping(mm.me, mm.altar_at(), null); mm.show_ping(mm.friends(0)[-1], Vector3.ZERO, fo[0] if fo else null); await run(0.5, "")
				await wait(2)
			"seen":   # seen:hero:map:first:every : a match through one player's eyes (a bot steers), twelve moments on one sheet
				Settings.mode = Maps.ALL[a[2]].mode; main.force_map = a[2]; main.begin(a[1]); var ms: Match = main.m; var bs := Brain.new(); bs.setup(ms.me, 1); ms.me.add_child(bs); main.player.set_physics_process(false)
				var ss := Image.create(1920, 1440, false, Image.FORMAT_RGB8)
				for ii in 12:
					RenderingServer.render_loop_enabled = false
					for k in int(60.0 * float(a[3] if ii == 0 else a[4])):
						await get_tree().physics_frame
						if not is_instance_valid(ms) or not is_instance_valid(bs): break
						main.player.yaw = bs.f.cmd.yaw; main.player.pitch = bs.f.cmd.pitch
						if OS.has_environment("AGON_FELLED") and ii == 1 and k == 0 and ms.me.alive: var near_ := ms.foes(0); near_.sort_custom(func(p_, q_): return p_.global_position.distance_to(ms.me.global_position) < q_.global_position.distance_to(ms.me.global_position)); ms.me.hurt(9999.0, near_[0], {"from": near_[0].global_position})
					RenderingServer.render_loop_enabled = true
					for k in 5:
						if is_instance_valid(bs): main.player.yaw = bs.f.cmd.yaw; main.player.pitch = bs.f.cmd.pitch
						await get_tree().process_frame
					print("SEEN %d at %s yaw %.2f pitch %.2f" % [ii, main.player.cam.global_position, main.player.yaw, main.player.pitch])
					var i7 := get_viewport().get_texture().get_image(); i7.convert(Image.FORMAT_RGB8); i7.resize(640, 360, Image.INTERPOLATE_BILINEAR); ss.blit_rect(i7, Rect2i(0, 0, 640, 360), Vector2i(ii % 3 * 640, ii / 3 * 360))
					ss.save_png("%s/%02d_%s_strip.png" % [out, i, job.replace(":", "_")])   # after each moment, so a run cut short still shows something
			"after":   # after:hero : the scoreboard, the pause, changing hero in a match, and the last page of all
				Settings.mode = "koth"; main.force_map = "moon"; main.begin(a[1]); main.m.clock = 9.9; main.m.unlock = 0.1; await run(28.0, a[1]); var snap := func(n_): get_viewport().get_texture().get_image().save_png("%s/after_%s.png" % [out, n_])
				Input.action_press("score"); await wait(4); snap.call("score"); Input.action_release("score"); main.pause(); await wait(4); snap.call("pause"); main.resume(); await wait(3); main.select(true) if main.has_method("select") else null; await wait(8); snap.call("change"); main.resume(); await wait(3)
				snap.call("back")
			"ending":   # ending:hero : the last page of a match
				Settings.mode = "koth"; main.force_map = "moon"; main.begin(a[1]); main.m.clock = 9.9; main.m.unlock = 0.1; await run(22.0, a[1]); main.net.best = {}; main.m.finish(0); RenderingServer.render_loop_enabled = false
				for k in 60 * 40:
					await get_tree().process_frame; main.skip = true
					if main.page.get_children().any(func(c): return c.get_script() and c.get_script().resource_path.ends_with("end_board.gd")): break
				RenderingServer.render_loop_enabled = true; await wait(90)
			"podium":   # podium:secs : the winners, a moment after the end
				Settings.mode = "koth"; main.force_map = ""; main.begin("hyacinthus"); await run(0.3, ""); for o_ in main.m.fighters: o_.stats.kills = randi() % 20; o_.stats.dmg = randi() % 6000
				main.m.finish(0); RenderingServer.render_loop_enabled = false
				while not is_instance_valid(main.vista): await get_tree().process_frame
				RenderingServer.render_loop_enabled = true; await wait(int(a[1]))
			"star":   # star:hero:secs : whose moment it was, before the highlight
				Settings.mode = "koth"; main.force_map = ""; main.begin(a[1]); await run(0.3, ""); main.clear(); main.hud = null; main._star(main.m.me, "4 felled and 320 health mended"); await run(float(a[2]), ""); await wait(2)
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
				c.look_at_from_position(Vector3(0, 46, 40) if a.size() < 4 or a[3] == "top" else Vector3(16, 9, 16), Vector3(0, 0, 0)); if a.size() > 3 and a[3] == "sky": c.look_at_from_position(Vector3(0, 78, 26), Vector3(0, 0, 4))
				if a.size() > 3 and a[3] == "corner": c.look_at_from_position(Vector3(-10, 14, -8), Vector3(-28, 0, -28))
				c.make_current()
				await run(float(a[2]), ""); await wait(2)
		print("%s: %d thousand triangles, %d draw calls" % [job, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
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

func models(who: Array) -> void:
	for c in main.ui.get_children(): c.queue_free()
	if has_node("strip"): get_node("strip").free()
	var w := Node3D.new(); w.name = "strip"; add_child(w); Look.light(w)
	for z in w.get_children(): if z is WorldEnvironment: z.environment.background_color = Color(0.36, 0.4, 0.5)
	var turns := [0.45, 3.7]; var n := who.size() * turns.size()
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 4.3 if n < 8 else 3.6; w.add_child(c); c.look_at_from_position(Vector3(0, 2.2, -10), Vector3(0, 0.25, 0)); c.make_current()
	for i in who.size():
		var d: Dictionary = Heroes.DATA[who[i]]
		for k in turns.size():
			var x := (load("res://art/models/%s.glb" % who[i]) as PackedScene).instantiate() as Node3D; w.add_child(x); x.scale = Vector3.ONE * d.h / (d.top / 16.0) * (1.2 if n < 8 else 0.95)
			for q: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false): for u in q.mesh.get_surface_count(): Art.dress(q.mesh.surface_get_material(u))
			x.position = c.basis.x * (i * turns.size() + k - (n - 1) * 0.5) * (c.size * 1.72) / n + Vector3(0, -1.35, 0); x.rotation.y = turns[k]
			var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false)
			for a in ap.get_animation_list(): if "idle" in a: ap.play(a); ap.seek(0.4, true); ap.pause()

func things(who: Array) -> void:
	for c in main.ui.get_children(): c.queue_free()
	if has_node("strip"): get_node("strip").free()
	var w := Node3D.new(); w.name = "strip"; add_child(w); Look.light(w); var across := ceili(sqrt(who.size() * 1.8)); var down := ceili(float(who.size()) / across)
	for z in w.get_children(): if z is WorldEnvironment: z.environment.background_color = Color(0.36, 0.4, 0.5)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = down * 1.1; w.add_child(c); c.look_at_from_position(Vector3(-3, 4, -10), Vector3.ZERO); c.make_current()
	for i in who.size():
		var x := Art.prop(who[i]); w.add_child(x); var box := AABB(); var first := true
		for q: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
			var b := x.global_transform.affine_inverse() * q.global_transform * q.get_aabb(); box = b if first else box.merge(b); first = false
		var k := 0.8 / maxf(box.size.y, maxf(box.size.x, box.size.z) * 0.8); x.scale = Vector3.ONE * k
		x.position = c.basis.x * (i % across - (across - 1) * 0.5) * 1.78 * c.size / across + c.basis.y * ((down - 1) * 0.5 - i / across) * 1.1 - box.get_center() * k

## clips:melee:zeus:hades  one row for each hero, eight moments of the clip from left to right
func clips(clip: String, who: Array) -> void:
	for c in main.ui.get_children(): c.queue_free()
	if has_node("strip"): get_node("strip").free()
	var w := Node3D.new(); w.name = "strip"; add_child(w); Look.light(w)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = who.size() * 1.75; w.add_child(c); c.look_at_from_position(Vector3(-4, 2.2, -10), Vector3.ZERO); c.make_current()
	for r in who.size():
		for i in 8:
			var x := Art.model(Heroes.DATA[who[r]].model); w.add_child(x); x.scale = Vector3.ONE * 1.2 / (float(Heroes.DATA[who[r]].top) / 16.0)
			x.position = c.basis.x * (i - 3.5) * 1.55 + c.basis.y * ((who.size() - 1) * 0.5 - r) * 1.75 - c.basis.y * 0.65; x.rotation.y = 0.35
			var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false)
			for n in ap.get_animation_list(): if clip in n: ap.play(n); ap.seek(ap.get_animation(n).length * i / 7.99, true); ap.pause()

## film:zeus:attack|melee|cast|reload|jump|turn|look : twelve frames of the first-person hands, 1/20 s apart, saved small
func acts(who: Array, out: String, n: int) -> void:
	Settings.mode = "range"; main.begin("pythia"); await run(0.5, ""); var m: Match = main.m; for f in m.fighters: for c in f.get_children(): if c is Brain: c.free()
	main.hud.visible = false; var c := Camera3D.new(); c.fov = 34; for f in m.fighters: f.visible = false; f.global_position.x += 14.0
	add_child(c); c.make_current()
	for h: String in who:
		var o: Fighter = m.foes(0)[0]; if o.hero != h: m.swap(o, h)
		o.visible = true; var strip := Image.create(7 * 230, 7 * 260, false, Image.FORMAT_RGB8); var row := 0
		for what in (["rest", "run", "side", "attack", "cast", "air", "hold"] if not OS.has_environment("AGON_MORE") else Array(OS.get_environment("AGON_MORE").split(","))):   # of melee, slide, crouch, land, ult, reload, back
			o.global_position = Vector3(7, 0.1, 9); o.velocity = Vector3.ZERO; o.cmd.yaw = PI * 0.5; o.cmd.pitch = 0.0; o.cmd.move = Vector2.ZERO; o.reset_physics_interpolation(); c.position = o.global_position + Vector3(-3, 2, 0); await run(0.45, "")
			if what == "attack": o.body.attack(0.5, "attack", 0.13)
			if what == "cast": o.body.gesture(h, "e")
			if what.begins_with("do_"): o.body.gesture(h, what.trim_prefix("do_"))
			if what == "air": o.velocity.y = 8.0
			if what == "fire": o.cmd.aim_at = o.head_pos() + o.facing() * 8.0; o.body.pour = 5.0; Fx._jet(o, 8.0); o.get_node("Jet").kept = 5.0; await run(0.5, "")   # a flame that is poured
			if what == "melee": o.body.attack(0.45, "melee", 0.12)
			if what == "ult": o.body.attack(0.9, "ult")
			if what.begins_with("might"): c.fov = 56; Fx._might(o, 7.0, o.d.color); await run(0.5, "")   # might, mightrun, mightback: dressed for an ultimate
			if what == "land": o.global_position.y += 3.0; await run(0.5, "")
			if what == "reload": o.ammo = 0; o.reloading = o.d.fire.get("reload", 1.0)
			for i in range(-1, 7):
				var go := Vector3.ZERO if not what in ["run", "side", "slide", "crouch", "back", "mightrun", "mightback"] else o.facing() * 5.5
				if what in ["back", "mightback"]: go = -go
				if what == "crouch": go *= 0.4; o.crouch = true; o.cmd.slide = true
				if what == "slide": go *= 1.6; o.slide_t = 0.5; o.cmd.slide = true
				if what == "side": go = go.rotated(Vector3.UP, PI / 2)
				for k in 4:
					if go: o.velocity.x = go.x; o.velocity.z = go.z
					if what == "hold": o.draw = 1.0; o.vars["blocking"] = true
					await get_tree().process_frame
				var at: Vector3 = o.get_global_transform_interpolated().origin; c.look_at_from_position(at + (o.facing().rotated(Vector3.UP, -0.75) * 4.7 + Vector3(0, 1.5, 0)) * o.d.h / 1.8, at + Vector3(0, o.d.h * 0.52, 0))
				if i < 0 or (i == 0 and what.begins_with("do_")): await get_tree().process_frame
				if i < 0: continue
				await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var tall := im.get_height(); im = im.get_region(Rect2i((im.get_width() - tall * 8 / 9) / 2, 0, tall * 8 / 9, tall)); im.resize(230, 260, Image.INTERPOLATE_LANCZOS); strip.blit_rect(im, Rect2i(0, 0, 230, 260), Vector2i(i * 230, row * 260))
			o.vars["blocking"] = false; o.draw = 0.0; o.cmd.slide = false; o.crouch = false; row += 1
		strip.save_png("%s/acts_%02d_%s.png" % [out, n, h])
	c.queue_free()

func grips(who: Array, out: String, n: int) -> void:
	Settings.mode = "range"; main.begin(who[0]); await run(1.0, ""); var strip := Image.create(1440, 270 * ceili(who.size() / 1.5), false, Image.FORMAT_RGB8); var k := 0
	for h in who:
		if main.m.me.hero != h: main.m.swap(main.m.me, h)
		await run(0.55, "")
		for part in 2:
			if part == 1: Input.action_press("fire"); await run(0.16, "")
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(480, 270, Image.INTERPOLATE_BILINEAR)
			strip.blit_rect(im, Rect2i(0, 0, 480, 270), Vector2i(k % 3 * 480, k / 3 * 270)); k += 1
		Input.action_release("fire")
	strip.save_png("%s/grips_%d.png" % [out, n])

func film(hero: String, what: String, out: String, n: int, a4 := "") -> void:
	Settings.mode = "range"; main.begin(hero); await run(1.6, "")
	var m: Match = main.m; var p: Player = main.player; m.me.global_position.z += 2
	await run(0.3, "")
	var far := false
	match what:
		"attack": Input.action_press("fire")
		"melee": Input.action_press("melee")
		"cast": Input.action_press("e")
		"alt": Input.action_press("alt")
		"q": m.me.faith = 100.0; Input.action_press("q")
		"reload": m.me.ammo = 1; Input.action_press("reload")
		"shift": Input.action_press("shift")
		"slide": Input.action_press("forward"); await run(0.4, ""); Input.action_press("slide")
		"draw": Input.action_press("fire"); far = true
		"wind": Input.action_press("forward"); Input.action_press("jump"); m.me.velocity = Vector3(0, 5, -14)
		"dash":   # film:hero:dash, the Shift ability seen from the side, on somebody else
			main.begin("persephone" if hero != "persephone" else "pythia"); await run(0.6, ""); m = main.m; p = main.player
			var o: Fighter = m.foes(0)[0]; for f in m.fighters: for c in f.get_children(): if c is Brain: c.free()
			if o.hero != hero: m.swap(o, hero)
			o.global_position = m.me.global_position + Vector3(-3.5, 0, -6); o.cmd.yaw = -PI / 2; p.yaw = 0.0; p.pitch = 0.0; await run(0.7, "")
			o.body.gesture(hero, "shift"); o.velocity.y = 6.0; o.dash(Vector3(16, 1, 0), 0.25)
			if a4 == "slide": o.dash_t = -1.0; o.velocity = Vector3(9, 0, 0); o.slide_t = 0.75; o.cmd.slide = true; o.cmd.move = Vector2(0, 1)
			if a4 in ["arrive", "land", "hit"]: o.dash_t = -1.0; o.velocity = Vector3.ZERO; o.body.gest = ""
			if a4 in ["arrive", "land", "hit"]: o.global_position = m.me.global_position + Vector3(-1, 0.1 if a4 != "land" else 4.5, -4); o.cmd.yaw = PI * 0.8; o.reset_physics_interpolation()
			if a4 == "land": await run(0.5, "")
			if a4 == "arrive": await run(0.1, ""); o.body.arrive()
			if a4 == "hit": await run(0.5, ""); o.hurt(60.0, m.me)
			if a4 == "burst": o.dash_t = -1.0; o.velocity = Vector3.ZERO; await run(0.3, ""); Fx._burst(m, o.global_position + Vector3(0, 1.4, 1.5), Color(1, 0.3, 0.8), 24, 5.0, 0.2); Fx._heal(m, o.global_position + Vector3(1, 1.4, 1.5))
			if a4 == "fling": await run(0.2, ""); o._fling()
		"jump": Input.action_press("jump")
		"walk": Input.action_press("forward")
		"look": p.hands.still = 7.2
	var big: Image; var strip: Image
	for i in 12:
		if far and i == 8: Input.action_release("fire")
		if what == "turn" and i < 6: p.yaw += 0.12
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(480, 270, Image.INTERPOLATE_BILINEAR)
		if a4 == "still" and i == 6: big = get_viewport().get_texture().get_image()
		if strip == null: strip = Image.create_empty(480 * 4, 270 * 3, false, Image.FORMAT_RGB8)
		strip.blit_rect(im, Rect2i(0, 0, 480, 270), Vector2i(i % 4 * 480, i / 4 * 270))
		await run((0.05 if what != "look" else 0.27) if not far else (0.12 if i < 8 else 0.06), "")
	for k in ["fire", "melee", "e", "alt", "q", "reload", "jump", "forward", "shift", "slide"]: Input.action_release(k)
	if a4 == "still": strip = big
	strip.save_png("%s/film_%02d_%s_%s.png" % [out, n, hero, what])

## smooth:secs  how abruptly limbs change speed in a bot match, in degrees per frame per frame
func smooth(secs: float) -> void:
	Settings.mode = "koth"; main.force_map = "court"; main.begin("zeus"); main.m.clock = 9.9; main.m.unlock = 0.1
	var b := Brain.new(); b.setup(main.m.me, 1); main.m.me.add_child(b); main.player.set_physics_process(false)
	RenderingServer.render_loop_enabled = false
	var was := {}; var sp := {}; var all: Array[float] = []
	for i in int(secs * Engine.get_frames_per_second() if false else secs * 120.0):
		await get_tree().process_frame
		for f: Fighter in main.m.fighters:
			if not f.alive: was.erase(f); sp.erase(f); continue
			var now := []
			for n in ["head", "arm_right", "arm_left", "leg_right"]:
				var x: Node3D = f.body.root.find_child(n, true, false)
				now.append((f.body.root.global_basis.inverse() * x.global_basis).get_rotation_quaternion() if x else Quaternion.IDENTITY)
			if was.has(f):
				var v := []
				for j in 4: var d: Quaternion = now[j] * (was[f][j] as Quaternion).inverse(); v.append(d.get_axis() * wrapf(d.get_angle(), -PI, PI) if d.get_angle() > 0.0001 else Vector3.ZERO)
				if sp.has(f):
					for j in 4:
						var x := rad_to_deg((v[j] - sp[f][j]).length()); all.append(x)
						if x > 25.0: print("JUMP %.0f %s joint %d at %.2f st %s cd %.2f reload %.2f draw %.2f dt %.4f" % [x, f.hero, j, main.m.clock, f.st.keys(), f.fire_cd, f.reloading, f.draw, get_process_delta_time()])
				sp[f] = v
			was[f] = now
	RenderingServer.render_loop_enabled = true
	all.sort(); var n := all.size()
	print("SMOOTH samples %d  typical %.2f  worst in 100 %.1f  worst in 1000 %.1f  worst %.1f" % [n, all[n / 2], all[int(n * 0.99)], all[int(n * 0.999)], all[n - 1]])

func poses(hero: String) -> void:
	Settings.mode = "range"; main.begin("zeus"); await run(0.5, "")
	var m: Match = main.m; var ways := [[0, -6, 0, 1], [0, 6, 0, 1], [-6, 0, 0, 1], [6, 0, 0, 1], [0, -5, 0, 0], [0, 0, 1.0, 1], [0, 0, -1.0, 1]]
	main.hud.visible = false; main.player.set_process(false); main.player.hands.visible = false
	var g: Vector3 = m.me.global_position + Vector3(0, 0, -1)
	for i in ways.size():
		var f := Fighter.new(); f.set_physics_process(false); m.add_child(f); f.setup(m, hero, 1, "x"); f.set_physics_process(false)
		f.global_position = g + Vector3((i - 3) * 1.7, 0.0, -4); f.alive = true; f.visible = true
		var w: Array = ways[i]; f.cmd.yaw = PI - 0.45; f.velocity = Vector3(w[0], 0, w[1]).rotated(Vector3.UP, f.cmd.yaw); f.grounded = w[3] == 1; f.cmd.pitch = w[2]; f.body.who = f
	main.player.cam.look_at_from_position(g + Vector3(0, 1.9, 2.6), g + Vector3(0, 0.9, -4)); await run(0.75, "")
