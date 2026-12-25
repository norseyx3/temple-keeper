extends SceneTree
## Quick rule checks: godot --headless --fixed-fps 60 --script res://tests/checks.gd
var fails := 0
func ok(what: String, good: bool) -> void:
	print(("ok    " if good else "FAIL  ") + what); if not good: fails += 1
func ticks(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void: run()
func run() -> void:
	Fx.off = true; Sfx.off = true
	await process_frame
	Settings.new().set("sens", 2.5); ok("options can be set", Settings.sens == 2.5)
	Settings.binds = Settings.DEFAULTS.duplicate(true)
	for a in Settings.binds: InputMap.add_action(a) if not InputMap.has_action(a) else null
	OS.set_environment("AGON_SHOT", "1")
	if OS.has_environment("ONLY_TECH"): await tech(); print("fails: ", fails); quit(); return
	if OS.has_environment("ONLY_DOORS"): await doors(); print("fails: ", fails); quit(); return
	if OS.has_environment("ONLY_SIEGE"): await siege(); print("fails: ", fails); quit(); return
	if OS.has_environment("ONLY_PAIRS"): await pairs(); print("fails: ", fails); quit(); return
	if OS.has_environment("ONLY_HIGH"): await heights(); print("fails: ", fails); quit(); return
	var part := OS.get_environment("PART")   # "1/3": the first third of the heroes and nothing else; tools/checks.sh runs all parts at once
	for id in Heroes.ORDER:   # the player presses every button of every hero against a still foe
		if part and Heroes.ORDER.find(id) % int(part.get_slice("/", 1)) != int(part.get_slice("/", 0)) - 1: continue
		var m := Match.new(); root.add_child(m)
		m.start([[id, 0, "me"], ["polyphemus", 1, "foe"], ["zeus", 0, "pal"]], 0, 1, "koth")
		for f in m.fighters:
			for c in f.get_children():
				if c is Brain: c.free()
		var p := Player.new(); m.add_child(p); p.setup(m)
		await ticks(3)
		m.state = Match.PLAY; m.open = true
		var me := m.me; var foe := m.fighters[1]; var pal := m.fighters[2]
		var spot := m.arena.points[0]
		me.revive(spot + Vector3(0, 0, 4), 0.0); foe.revive(spot + Vector3(0, 0, 0.8), PI); pal.revive(spot + Vector3(1.8, 0, 3.0), 0.0)
		p.was_alive = true; p.yaw = 0.0; p.pitch = -0.02
		await ticks(5)
		var used := []
		for k in ["fire", "alt", "e", "q", "shift"]:
			foe.hp = 500.0; pal.hp = 60.0; me.hp = me.max_hp * 0.5; me.faith = 100.0; me.global_position = spot + Vector3(0, 0, 4); foe.global_position = spot + Vector3(0, 0, 0.8); p.yaw = 0.0
			if k == "alt" and id in ["persephone", "pythia", "ah_puch", "khepri", "arachne", "charon", "quetzalcoatl"]: var v: Vector3 = pal.global_position - me.global_position; p.yaw = atan2(-v.x, -v.z)
			var b := [foe.hp, pal.hp, me.hp, me.ward + pal.ward, me.st.size(), me.global_position, m.get_child_count(), foe.st.size()]
			Input.action_press(k); await ticks(6)
			if k in ["fire", "alt"]: await ticks(30)
			Input.action_release(k); await ticks(45)
			if [foe.hp, pal.hp, me.hp, me.ward + pal.ward, me.st.size(), me.global_position, m.get_child_count(), foe.st.size()] != b: used.append(k)
			for f in m.fighters:
				f.alive = true; for n in f.st.keys(): f.drop(n)
		ok("%s: %s" % [id, used], used.size() == 5)
		foe.alive = true; foe.hp = 500.0; me.fire_cd = 0.0; me.melee_cd = 0.0; me.velocity = Vector3.ZERO; me.global_position = spot + Vector3(0, 0, 4); foe.global_position = spot + Vector3(0, 0, 2.2); p.yaw = 0.0; await ticks(3)
		for f in m.fighters: for n in f.st.keys(): f.drop(n)
		foe.hp = 500.0; Input.action_press("melee"); await ticks(20); Input.action_release("melee")
		ok("%s melee: %.0f" % [id, 500.0 - foe.hp], foe.hp <= 500.0 - 20.0)
		if id == "camazotz":   # wings: up, then a glide, and rested again on the ground
			me.vars.ult_t = 0.0; me.global_position = spot + Vector3(0, 0.1, 4); me.velocity = Vector3.ZERO; await ticks(20)
			var top := 0.0; var low := 0.0; var y0 := me.global_position.y; Input.action_press("jump")
			for i in 260:
				await ticks(1); top = maxf(top, me.global_position.y - y0)
				if i > 130: low = minf(low, me.velocity.y)
			ok("camazotz flies %.1f m up and glides down at %.1f m/s" % [top, -low], top > 5.0 and top < 11.0 and low > -2.6 and low < -1.0)
			Input.action_release("jump"); await ticks(150); ok("his wings rest on the ground", me.grounded and me.vars.climb == me.stamina())
		m.queue_free(); await ticks(2)
	if part == "": await pairs(); await siege(); await tech()
	print("fails: ", fails); quit(1 if fails else 0)

## a small stage: [[hero, team], ...] standing still at the altar, in full view of each other
func stage(who: Array) -> Match:
	var m := Match.new(); root.add_child(m); m.start(who.map(func(x): return [x[0], x[1], "x"]), 0, 1, "koth", OS.get_environment("ON_MAP")); m.me.is_player = false
	for f in m.fighters: for c in f.get_children(): if c is Brain: c.free()
	await ticks(3); m.state = Match.PLAY; m.open = true
	var spot := m.arena.points[0]
	for i in m.fighters.size(): var f := m.fighters[i]; f.revive(spot + (Vector3(i * 1.4 - 1.0, 0.05, 3.0) if f.team == 0 else Vector3(i * 1.4 - 2.0, 0.05, -2.5)), 0.0 if f.team == 0 else PI)
	await ticks(10); return m
func aim(f: Fighter, at: Vector3) -> void:
	var v := at - f.head_pos(); f.cmd.yaw = atan2(-v.x, -v.z); f.cmd.pitch = atan2(v.y, Vector2(v.x, v.z).length()); f.cmd.aim_at = at
func tap(f: Fighter, k: String, hold := 2) -> void:
	f.cmd.set(k, true); await ticks(hold); f.cmd.set(k, false); await ticks(1)

func siege() -> void:   # two altars in order, thirds that stay, sides that change, and who wins
	seed(5); var m := Match.new(); root.add_child(m); m.start([["zeus", 0, "a"], ["hades", 0, "b"], ["zeus", 1, "c"], ["hades", 1, "d"]], 0, 1, "siege"); m.me.is_player = false
	for f in m.fighters: for c in f.get_children(): if c is Brain: c.free()
	await ticks(30); var a := m.arena; var put := func(f: Fighter, at: Vector3): f.global_position = at + Vector3(2, 0.2, 0); f.velocity = Vector3.ZERO; f.hp = f.max_hp
	for i in 300:   # the ways are worked out in the background; a busy machine needs longer
		if a.path(a.room_mid[2], a.points[0]).size() > 1: break
		await ticks(1)
	ok("siege: attackers start at the near end, defenders at the far one", m.attack == 0 and m.fighters[0].global_position.distance_to(a.points[1]) > m.fighters[0].global_position.distance_to(a.points[0]) + 40.0 and m.fighters[2].global_position.distance_to(a.points[1]) < 30.0)
	ok("siege: the first altar is the nearer one", a.room_mid[2].distance_to(a.points[0]) < a.room_mid[2].distance_to(a.points[1]))
	for i in 5: var way := a.path(a.room_mid[[2, 0, 1, 0, 2][i]], a.points[[0, 0, 1, 1, 1][i]]); ok("siege: way %d arrives" % i, way.size() > 1 and way[-1].distance_to(a.points[[0, 0, 1, 1, 1][i]]) < 1.5)
	for k in 2: for w in a.info.ways[k]: for c in w: ok("siege: %s is open ground" % [c], a.at(c[0], c[1]) not in ["#", "c", "T"])
	m.clock = 99.0; await ticks(3); ok("siege: it opens", m.state == Match.PLAY and m.open)
	var z: Fighter = m.fighters[0]
	while m.take < 0.4 and m.unlock > 60.0: put.call(z, a.points[0]); await ticks(1)
	put.call(m.fighters[2], a.points[0]); await ticks(2); var held := m.take; for i in 60: put.call(z, a.points[0]); put.call(m.fighters[2], a.points[0]); await ticks(1)
	ok("siege: a defender on the altar stops it", absf(m.take - held) < 0.03)
	for f in [z, m.fighters[2]]: f.global_position = a.room_mid[2 if f.team == 0 else 0]
	for i in 420: await ticks(1)
	ok("siege: a taken third stays: %.2f" % m.take, absf(m.take - 1.0 / 3.0) < 0.01)
	while m.point == 0 and m.unlock > 1.0: put.call(z, a.points[0]); await ticks(1)
	ok("siege: the first altar falls, and the attackers move up", m.point == 1 and m.wins[0] == 1 and a.spawn_point(0, 0, 1).distance_to(a.room_mid[1]) < 8.0)
	z.global_position = a.room_mid[1]; m.unlock = 0.1; await ticks(20); ok("siege: out of time, the sides change", m.state == Match.BREAK)
	m.clock = 99.0; await ticks(3); ok("siege: now the others attack", m.attack == 1 and m.point == 0 and m.fighters[2].global_position.distance_to(a.room_mid[2]) < 8.0)
	m.clock = 99.0; await ticks(3); z = m.fighters[2]; m.fighters[0].global_position = a.room_mid[0]; m.fighters[1].global_position = a.room_mid[0]
	while m.point == 0 and m.unlock > 1.0: put.call(z, a.points[0]); await ticks(1)
	ok("siege: level, and it goes on", m.state == Match.PLAY and m.wins == [1, 1])
	while m.state == Match.PLAY and m.unlock > 1.0: put.call(z, a.points[1]); await ticks(1)
	ok("siege: a third further is enough to win", m.state == Match.OVER and m.winner == 1); m.queue_free(); await ticks(2)

func tech() -> void:   # keeping speed, and flinging out of dashes and swings
	OS.set_environment("ON_MAP", "court"); var m := await stage([["hun_batz", 0], ["zeus", 1]]); var f := m.fighters[0]; m.fighters[1].global_position = Vector3(60, 0, 60)
	var flat := func() -> float: return Vector2(f.velocity.x, f.velocity.z).length()
	var ready_ := func(): f.global_position = m.arena.points[0] + Vector3(0, 0.3, 0); f.velocity = Vector3.ZERO; f.dash_t = -1.0; f.dash_v = Vector3.ZERO; f.cmd = Cmd.new(); await ticks(20)
	await ready_.call(); f.velocity = Vector3(0, 0, -11); f.cmd.move = Vector2(0, 1); f.cmd.jump = true; await ticks(70)
	ok("holding jump keeps speed: %.1f of 11" % flat.call(), flat.call() > 9.5)
	f.cmd.jump = false; await ticks(75); ok("and the ground takes it: %.1f" % flat.call(), flat.call() < f.speed() + 0.2)
	await ready_.call(); f.velocity = Vector3(0, 6, -11); f.cmd.move = Vector2(0, -1); await ticks(30); ok("pulling back brakes in the air: %.1f" % flat.call(), f.velocity.z > -1.0)
	await ready_.call(); f.cmd.move = Vector2(0, 1); await ticks(15); f.cmd.jump = true; var top := 0.0
	for i in 160: f.cmd.move = Vector2(1, 0); f.cmd.yaw -= 0.028; await ticks(1); top = maxf(top, flat.call())
	ok("a sidestep and a turn gain speed: %.1f of %.1f" % [top, f.speed()], top > f.speed() * 1.2 and top <= f.speed() * Fighter.HOP_MAX + 0.1)
	for late in [4, 16, 40]:   # in the dash, just after it, and too late
		await ready_.call(); var n := f.flings; f.dash(Vector3(0, 6, -28), 0.2); await ticks(late); f.cmd.jump = true; await ticks(2)
		ok("space %d ticks into a swing: %.1f m/s" % [late, flat.call()], (f.flings > n) == (late < 27) and (late > 27 or flat.call() > 12.0))
	await ready_.call(); f.cmd.move = Vector2(0, 1); await ticks(15); var h0 := f.tall(); f.cmd.slide = true; await ticks(4)
	ok("a slide: %.1f m/s, %.1f m tall of %.1f" % [flat.call(), f.tall(), h0], flat.call() > f.speed() * 1.35 and f.tall() < h0 * 0.7)
	f.cmd.jump = true; await ticks(20); ok("a jump out of it keeps the speed: %.1f" % flat.call(), flat.call() > f.speed() * 1.3 and not f.sliding())
	await ready_.call(); f.cmd.move = Vector2(0, 1); await ticks(15); f.cmd.slide = true; await ticks(80); ok("a slide ends by itself: %.1f" % flat.call(), not f.sliding() and flat.call() < f.speed() + 0.3)
	await ready_.call(); f.cmd.slide = true; await ticks(30); f.cmd.move = Vector2(0, 1); await ticks(40); ok("a crouch: %.1f m/s, %.2f m tall of %.1f" % [flat.call(), f.tall(), h0], f.crouch and not f.sliding() and flat.call() < f.d.speed * 0.6 and flat.call() > 2.0 and f.tall() < h0 * 0.8)
	f.cmd.slide = false; await ticks(20); ok("and up again", not f.crouch and flat.call() > f.d.speed * 0.9)
	m.state = Match.READY; m.clock = 0.0; f.global_position = m.arena.spawn_point(0, 0, 0); await ticks(10); f.ammo = 9; f.fire_cd = 0.0; f.cmd.fire = true; await ticks(3); f.cmd.fire = false
	ok("shots fly before the gates open", f.ammo < 9); f.cmd = Cmd.new(); f.cmd.move = Vector2(0, 1); m.clock = -5.0; await ticks(200); ok("but nobody gets out", m.arena.in_spawn(f.global_position, 0)); m.state = Match.PLAY
	f.become("achilles"); f.human = true; await ready_.call(); var wall := m.wall(f.center() + Vector3(0, 3, 0), f.center() + Vector3(60, 3, 0)); f.global_position = Vector3(wall.position.x - f.d.r - 0.15, 2.0, f.global_position.z); await ticks(50); f.cmd.jump = true; await ticks(12); f.cmd.jump = false; await ticks(2); f.cmd.jump = true; await ticks(2)
	ok("a kick off the wall: %.1f, up %.1f" % [f.velocity.x, f.velocity.y], f.velocity.x < -3.0 and f.velocity.y > 5.0); f.cmd.jump = false; await ticks(2); f.cmd.jump = true; await ticks(2); ok("only once", f.kicks == 1)
	f.human = false; await ready_.call(); f.dash(Vector3(0, 0, -28), 0.3); f.give("stun", 1.0); f.cmd.jump = true; var n0 := f.flings; await ticks(5); ok("nobody flings out of being thrown", f.flings == n0)
	m.queue_free(); await ticks(2); await gaps()

func gaps() -> void:   # the side way into the Black Road: two gaps a plain jump falls short of and a hop with speed clears
	OS.set_environment("ON_MAP", "black_road"); var m := await stage([["atalanta", 0], ["zeus", 1]]); m.state = Match.PLAY; m.open = true; var f := m.fighters[0]; m.fighters[1].global_position = m.arena.pos(80, 30, 0.2)
	for who in ["atalanta", "zeus", "hades"]:
		f.become(who); f.human = true
		for way in ["walk", "bhop"]:
			if not f.alive: f.revive(m.arena.pos(36, 12, 0.1), 0.0)
			f.cmd = Cmd.new(); f.cmd.yaw = -PI * 0.5; f.velocity = Vector3.ZERO; f.global_position = m.arena.pos(36, 12, 0.1); await ticks(20); f.cmd.move = Vector2(0, 1); var over := 0
			for i in 560:
				var x := f.global_position.x; var edge := false; f.cmd.slide = false
				for c in [42, 49]:
					var on := x - m.arena.pos(c, 0).x
					edge = edge or on > 0.95 and on < 1.4
					if way == "bhop" and on > 0.3 and on < 1.4: f.cmd.slide = true
				f.cmd.jump = edge and f.grounded; await ticks(1)
				if not f.alive: break
				if x > m.arena.pos(53, 0).x: over = 1; break
			ok("%s over the gaps, %s: %s %.1f" % [who, way, "across" if over else "fell at", f.footing.x - m.arena.pos(42, 0).x], (over == 1) == (way == "bhop"))
	m.queue_free(); await ticks(2)

func doors() -> void:   # every starting room has two ways out, neither in view of the other, and no foe, shot or blow comes through
	var part := OS.get_environment("ONLY_DOORS"); var n := -1   # "1/3": a third of the maps
	for id: String in Maps.ALL:
		if Maps.ALL[id].has("marks"): continue
		n += 1
		if part and n % int(part.get_slice("/", 1)) != int(part.get_slice("/", 0)) - 1: continue
		OS.set_environment("ON_MAP", id); var m := await stage([["achilles", 0], ["atalanta", 1]]); var ar := m.arena; var a := m.fighters[0]; var b := m.fighters[1]
		for k in ar.spawns.size():
			var runs: Array = ar._front(k); ok("%s room %d has two exits" % [id, k], runs.size() == 2)
			if runs.size() != 2: continue
			var seen := 0
			for x in runs[0]: for y in runs[1]: for up in [1.0, 1.8, 3.0]:
				if m.sees(x[0] + Vector3(x[1].x, 0, x[1].y) * 1.0 + Vector3.UP * up, y[0] + Vector3(y[1].x, 0, y[1].y) * 1.0 + Vector3.UP * up): seen += 1
			ok("%s room %d: one exit can't be seen from the other (%d)" % [id, k, seen], seen == 0)
		var home := ar.room_for(0, m.point)
		for run in ar._front(home):
			var f: Array = run[run.size() / 2] if run[run.size() / 2][2] else run[1]; var d := Vector3(f[1].x, 0, f[1].y); var yaw := atan2(d.x, d.z)
			for who in [a, b]:   # the owner walks in, a foe is held at the door
				who.human = true; who.cmd = Cmd.new(); who.cmd.yaw = yaw; who.velocity = Vector3.ZERO; who.global_position = f[0] + d * 2.0 + Vector3.UP * 0.1; await ticks(4); who.cmd.move = Vector2(0, 1); await ticks(40); who.cmd.move = Vector2.ZERO
				ok("%s, %s at the door" % [id, "friend walks in" if who == a else "foe is stopped"], ar.room_at.has(ar.cell(who.global_position)) == (who == a)); who.global_position = ar.points[0] + Vector3.UP * 0.1; await ticks(2)
			for team in 2: ok("%s, team %d shoots neither in nor out" % [id, team], not m.trace(f[0] + d * 2.0 + Vector3.UP, f[0] - d * 2.0 + Vector3.UP, 0.1, team).is_empty() and not m.trace(f[0] - d * 2.0 + Vector3.UP, f[0] + d * 2.0 + Vector3.UP, 0.1, team).is_empty())
		m.queue_free(); await ticks(2)
	OS.set_environment("ON_MAP", "")

func pairs() -> void:   # what the newer fighters do to and with others
	var m := await stage([["chang_e", 0], ["hou_yi", 0], ["zeus", 1]])
	var a := m.fighters[0]; var b := m.fighters[1]; var foe := m.fighters[2]
	ok("the lovers feel each other", a.has("bond") and b.has("bond"))
	foe.d = foe.d.duplicate(); foe.max_hp = 5000.0; foe.hp = 5000.0
	for i in 4: aim(a, foe.chest() + Vector3(i - 1.5, 0, 0)); a.fire_cd = 0.0; await tap(a, "fire"); await ticks(40)
	var n: int = a.vars.get("petals", []).size(); ok("crescents leave petals: %d" % n, n >= 3)
	foe.global_position = (a.global_position + a.vars.petals[0].global_position) * 0.5; await ticks(3)
	var was := foe.hp; await tap(a, "alt"); await ticks(70); ok("petals come back and cut: %.0f, petals left %d" % [was - foe.hp, a.vars.petals.size()], was - foe.hp > 15.0 and a.vars.petals.is_empty())
	var at := b.global_position   # the map is drawn at random: stand where he can see her
	for way in [Vector3(9, 0, 3), Vector3(-9, 0, 3), Vector3(0, 0, 9), Vector3(6, 0, 1), Vector3(-6, 0, 1)]:
		b.global_position = at + way; await ticks(3)
		if m.sees(b.head_pos(), a.center()): break
	aim(b, a.center()); await tap(b, "shift"); await ticks(40); ok("Hou Yi leaps to her: %.1f m, ward %.0f" % [b.global_position.distance_to(a.global_position), a.ward], b.global_position.distance_to(a.global_position) < 3.5 and a.ward > 30.0)
	b.hurt(9999.0, foe); await ticks(2); ok("if he falls she burns with it", a.has("fury")); m.queue_free(); await ticks(2)
	m = await stage([["charon", 0], ["ah_puch", 0], ["zeus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]
	b.hp = 100.0; aim(a, b.center()); await tap(a, "alt"); ok("Charon takes a friend aboard", b.has("aboard"))
	var from := b.global_position; a.cmd.move = Vector2(0, -1); await ticks(60); ok("and carries them %.1f m, mending to %.0f" % [b.global_position.distance_to(from), b.hp], b.global_position.distance_to(from) > 3.0 and b.hp > 120.0 and b.global_position.distance_to(a.global_position) < 2.5)
	a.cmd.move = Vector2.ZERO; aim(b, foe.center()); was = foe.hp; b.fire_cd = 0.0; await tap(b, "fire", 6); await ticks(40); ok("who can shoot from the boat", foe.hp < was)
	await tap(a, "alt"); ok("pressing again sets them down", not b.has("aboard") and a.cds.alt > 1.0)
	a.cds.alt = 0.0; await ticks(30); aim(a, b.center()); await tap(a, "alt"); var there := b.has("aboard"); await tap(b, "jump"); await ticks(3); ok("and they can jump off", there and not b.has("aboard")); m.queue_free(); await ticks(2)
	m = await stage([["hephaestus", 0], ["loki", 0], ["zeus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]
	aim(a, foe.global_position); await tap(a, "e"); was = foe.hp; await ticks(150); ok("the sentry shoots: %.0f" % (was - foe.hp), was - foe.hp > 20.0)
	var g: Gadget = m.things[0]; g.hurt(100.0); var low := g.hp; a.global_position = g.global_position + Vector3(0, 0, 1.5); aim(a, g.center()); await ticks(2); await tap(a, "alt"); ok("a hammer blow mends it: %.0f to %.0f" % [low, g.hp], g.hp > low)
	g.hurt(9999.0); await ticks(2); ok("and it can be broken", m.things.is_empty())
	aim(b, b.head_pos() + Vector3(10, 0, 0)); await tap(b, "alt"); await ticks(60); ok("Loki's double walks away", m.things.size() == 1 and m.things[0].global_position.distance_to(b.global_position) > 3.0)
	from = b.global_position; var to: Vector3 = m.things[0].global_position; await tap(b, "e"); ok("they trade places", b.global_position.distance_to(to) < 1.5 and m.things[0].global_position.distance_to(from) < 1.5); m.queue_free(); await ticks(2)
	m = await stage([["ra", 0], ["horus", 0], ["polyphemus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]
	aim(a, foe.chest()); a.cmd.fire = true; await ticks(60); var one := foe.max_hp - foe.hp; foe.hp = foe.max_hp; await ticks(60); var two := foe.max_hp - foe.hp; a.cmd.fire = false; ok("Ra's ray grows hotter: %.0f, then %.0f a second" % [one, two], two > one * 1.2)
	aim(b, foe.chest()); b.cmd.alt = true; await ticks(5); was = b.hp; b.hurt(50.0, foe, {"from": foe.global_position}); ok("Horus blocks with his disc", b.hp == was and b.vars.shield < 280.0); b.cmd.alt = false
	b.faith = 100.0; await tap(b, "q"); b.cmd.jump = true; await ticks(120); ok("and flies: %.1f m up" % (b.global_position.y - m.arena.points[0].y), b.global_position.y - m.arena.points[0].y > 5.0); m.queue_free(); await ticks(2)
	m = await stage([["khepri", 0], ["arachne", 0], ["zeus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]
	b.hp = 60.0; aim(a, foe.chest()); a.cmd.fire = true; await ticks(60); a.cmd.fire = false; ok("Khepri's harm heals: %.0f" % b.hp, b.hp > 75.0)
	a.hp = 60.0; aim(b, a.center()); await tap(b, "alt"); await ticks(120); ok("Arachne's thread heals: %.0f" % a.hp, a.hp > 120.0); m.queue_free(); await ticks(2)
	m = await stage([["patroclus", 0], ["achilles", 0], ["zeus", 1]]); m.fighters[0].hurt(9999.0, m.fighters[2]); await ticks(2); ok("the wrath of Achilles", m.fighters[1].has("fury")); m.queue_free(); await ticks(2)
	await causes()
	await heights()
	# what you see is what hits: every shape against a body on the ground and one in the air
	m = await stage([["persephone", 0], ["ra", 0], ["zeus", 1], ["hephaestus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]
	var spot := foe.global_position
	for s in [["low", 4.0, 1.1, 0.0, true], ["low", 4.0, 1.1, 1.3, false], ["column", 3.6, 5.6, 4.0, true], ["column", 3.6, 5.6, 6.5, false], ["dome", 6.0, 6.0, 5.0, true], ["dome", 6.0, 6.0, 7.0, false], ["ball", 8.5, 3.0, 10.0, true], ["ball", 8.5, 3.0, 12.5, false]]:
		var z := Zone.make(a, spot, s[1], 5.0, 1.0, func(_z): pass, [["%s" % s[0], s[1], s[2]]])
		ok("%s, feet %.1f m up: %s" % [s[0], s[3], "hit" if s[4] else "missed"], z.holds(spot + Vector3.UP * s[3], foe.d.h, foe.d.r * 0.5) == s[4]); z.queue_free()
	for height in [0.0, 5.0]:
		foe.hp = foe.max_hp; foe.global_position = spot; MoreKits._sun(b, spot, 0.3, 3.5, 60.0, 0.5, false)
		for i in 30: foe.global_position = spot + Vector3.UP * height; foe.velocity = Vector3.ZERO; await ticks(1)
		ok("a sun hits at %.0f m: %.0f" % [height, foe.max_hp - foe.hp], foe.hp < foe.max_hp - 20.0)
	foe.global_position = spot + Vector3(6, 0, 0); MoreKits.cast(m.fighters[3], "e"); await ticks(3); var sentry: Node3D = m.things[0]; var full: float = sentry.hp
	MoreKits._sun(b, sentry.global_position, 0.3, 3.5, 60.0, 0.0); await ticks(30); ok("and it hits a sentry", not is_instance_valid(sentry) or sentry.hp < full)
	foe.global_position = spot; ok("a ground wave catches who stands", foe in m.low(spot, 5.0, 1.4, 0))
	foe.global_position = spot + Vector3.UP * 2.0; ok("and passes under who is up", not foe in m.low(spot, 5.0, 1.4, 0)); m.queue_free(); await ticks(2)
	for place in ["court", "ball_court", "asphodel", "two_truths", "moon", "five_altars", "houses", "rivers", "black_road", "yggdrasil"]:   # every spring throws you up to the ledge beside it
		OS.set_environment("ON_MAP", place); m = await stage([["zeus", 0], ["zeus", 1]]); a = m.fighters[0]; var springs := 0; var short := []
		for c in m.arena.h:
			if m.arena.at(c.x, c.y) != "J": continue
			springs += 1
			for d: Vector2i in Arena.DIR.values():
				if m.arena.at(c.x + d.x, c.y + d.y) != "2": continue
				a.global_position = m.arena.pos(c.x, c.y, 0.3); a.velocity = Vector3.ZERO; a.cmd.yaw = atan2(-d.x, -d.y); a.cmd.move = Vector2(0, 1); var p0 := a.global_position
				for i in 190:
					await ticks(1)
					if Vector2(a.global_position.x - p0.x, a.global_position.z - p0.z).length() > 2.4: a.cmd.move = Vector2.ZERO
					if i > 20 and a.grounded: break
				a.cmd.move = Vector2.ZERO; await ticks(10)
				if absf(a.global_position.y - 3.0) > 0.2: short.append([c, a.global_position])
				break
		ok("%s: %d springs reach their ledge %s" % [place, springs, short], springs > 0 and short.is_empty())
		if place != "yggdrasil": m.queue_free(); await ticks(2)
	for i in 5:
		var way := m.arena.path(m.arena.spawn_point(0, 0, i), m.arena.points[i]); ok("%s can be reached: %.1f m short" % [m.arena.point_name(i), way[-1].distance_to(m.arena.points[i])], way[-1].distance_to(m.arena.points[i]) < 1.6)
	m.queue_free(); await ticks(2)

func causes() -> void:   # every fall names the ability that did it, and every ability has a picture
	var bare: Array = []; var wrong: Array = []; var seen := 0
	for hero in Heroes.ORDER:
		var m: Match = await stage([[hero, 0], ["zeus", 1]]); var a := m.fighters[0]; var foe := m.fighters[1]; var got: Array = []
		var home := foe.global_position
		m.feed.connect(func(k, v, how): if k == a and v == foe: got.append(how))
		for slot in ["fire", "alt", "shift", "e", "q", "melee"]:
			if slot != "melee" and not Icons.ART.has("%s_%s" % [hero, slot]): bare.append("%s_%s" % [hero, slot])
			Heroes.deed("%s_%s" % [hero, slot])
			for x in m.get_children(): if x is Projectile or x is Zone or x is Hound: x.free()
			Kits.reset(a)
			foe.revive(home, foe.cmd.yaw); foe.hp = 1.0; got.clear(); a.faith = 100.0; a.vars.ult_t = 0.0; a.fire_cd = 0.0; a.melee_cd = 0.0
			for k in a.cds: a.cds[k] = 0.0
			a.global_position = home + (a.global_position - home).normalized() * Vector3(2.2, 0, 2.2); a.velocity = Vector3.ZERO; aim(a, foe.center())
			if slot == "fire": a.cmd.fire = true; await ticks(50); a.cmd.fire = false
			else: await tap(a, slot)
			for i in 14:
				if got: break
				await ticks(5)
			if got: seen += 1
			if got and got[0] != "%s_%s" % [hero, slot]: wrong.append("%s_%s said %s" % [hero, slot, got[0]])
		m.queue_free(); await ticks(2)
	ok("every ability has an icon %s" % [bare], bare.is_empty())
	ok("%d falls named the right ability %s" % [seen, wrong], wrong.is_empty() and seen > 70)
	var m: Match = await stage([["persephone", 0], ["zeus", 0], ["hades", 1]]); var up: Array = []
	m.risen.connect(func(k, v, how): up.append([k.hero, v.hero, how]))
	m.fighters[1].hurt(9999.0, m.fighters[2]); await ticks(5); m.fighters[0].faith = 100.0; await tap(m.fighters[0], "q"); await ticks(3)
	ok("whoever rises is told by what: %s" % [up], up == [["persephone", "zeus", "persephone_q"]]); m.queue_free(); await ticks(2)

func heights() -> void:   # clouds, rainbows, the wind, and blows from above
	OS.set_environment("ON_MAP", "court")
	var m := await stage([["sun_wukong", 0], ["zeus", 0], ["zeus", 1]]); var a := m.fighters[0]; var b := m.fighters[1]; var foe := m.fighters[2]; var y0 := a.global_position.y
	await tap(a, "shift"); await ticks(60); var s: Step = m.steps[0] if m.steps else null
	ok("Sun Wukong stands on his cloud: %.1f m up" % (a.global_position.y - y0), s != null and a.grounded and a.global_position.y - y0 > 2.0)
	if s:
		b.global_position = s.global_position + Vector3(0.8, 1.0, 0); b.velocity = Vector3.ZERO; await ticks(40); ok("a friend can stand there too", b.grounded and absf(b.global_position.y - s.global_position.y) < 0.1)
		foe.global_position = s.global_position + Vector3(-0.8, 0.5, 0); foe.velocity = Vector3.ZERO; await ticks(60); ok("a foe falls through", foe.global_position.y < s.global_position.y - 1.0)
		b.global_position = s.global_position + Vector3(0.5, -2.0, 0); b.velocity = Vector3.UP * 9.6; b.grounded = false; await ticks(75); ok("and you can jump up through it: %s" % [(b.global_position - s.global_position).snapped(Vector3.ONE * 0.01) if is_instance_valid(s) else "gone"], b.grounded and absf(b.global_position.y - s.global_position.y) < 0.1)
		var was := foe.hp; foe.global_position = a.global_position * Vector3(1, 0, 1) + Vector3(1, foe.global_position.y, 0); s.life = 0.0; await ticks(70)
		ok("he lands on them hard: %.0f" % (was - foe.hp), was - foe.hp > 20.0 and m.steps.is_empty())
	a.global_position = m.arena.points[0]; await ticks(20); y0 = a.global_position.y; var top := 0.0; await tap(a, "alt")
	for i in 50: await ticks(1); top = maxf(top, a.global_position.y - y0)
	ok("the pillar lifts him %.1f m" % top, top > 3.5); m.queue_free(); await ticks(2)
	m = await stage([["quetzalcoatl", 0], ["hades", 0], ["zeus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]; b.hp = 200.0; y0 = b.global_position.y; aim(a, b.global_position); await tap(a, "e"); top = 0.0
	for i in 120: await ticks(1); top = maxf(top, b.global_position.y - y0)
	ok("the wind carries a friend %.1f m up and mends to %.0f" % [top, b.hp], top > 5.0 and b.hp > 230.0)
	for x in m.steps.duplicate(): x.gone()
	b.global_position.y = y0; b.hp = 200.0; aim(a, b.center()); await tap(a, "alt"); ok("he lends wings", b.has("float") and b.hp > 250.0)
	for up in [0.0, 3.0]:
		foe.hp = foe.max_hp; a.global_position = foe.global_position + Vector3(0, up, 3); foe.hurt(40.0, a); a.vars["d%d" % int(up)] = foe.max_hp - foe.hp
	ok("blows from above: %.0f against %.0f" % [a.vars.d3, a.vars.d0], a.vars.d3 > a.vars.d0 * 1.2); m.queue_free(); await ticks(2)
	# the rainbow, from the ground to a gallery
	OS.set_environment("ON_MAP", "yggdrasil"); m = await stage([["heimdall", 0], ["hades", 0], ["zeus", 1]]); a = m.fighters[0]; b = m.fighters[1]; foe = m.fighters[2]; var done := false
	for c in m.arena.h:
		if done or m.arena.at(c.x, c.y) != "2" or m.arena.at(c.x + 1, c.y) != "2": continue
		var n := 1
		while n < 7 and m.arena.at(c.x - n, c.y) == ".": n += 1
		if n < 5: continue
		done = true; a.global_position = m.arena.pos(c.x - n + 1, c.y, 0.2); await ticks(20); aim(a, m.arena.pos(c.x, c.y, 2.5)); await tap(a, "shift"); await ticks(2)
		ok("a bridge up to the ledge: %s" % [m.steps.map(func(x): return [x.global_position.snapped(Vector3.ONE * 0.1), x.to.snapped(Vector3.ONE * 0.1)])], m.steps.size() == 1 and m.steps[0].to.y > 2.5)
		if m.steps.is_empty(): break
		await ticks(10); var end := m.steps[0].to
		for i in 60:   # the walking map is rebuilt on another thread, in real time
			if m.arena.path(a.global_position, end, 0) != m.arena.path(a.global_position, end, 1): break
			OS.delay_msec(5); await ticks(1)
		var way := m.arena.path(a.global_position, end, 0); var theirs := m.arena.path(a.global_position, end, 1); var one := 0.0; var two := 0.0
		for i in way.size() - 1: one += way[i].distance_to(way[i + 1])
		for i in theirs.size() - 1: two += theirs[i].distance_to(theirs[i + 1])
		ok("bots know the way over it: %.0f m, foes go round: %.0f m" % [one, two], one < two)
		for f in [b, foe]: f.global_position = a.global_position; f.velocity = Vector3.ZERO; f.cmd.yaw = a.cmd.yaw; f.cmd.move = Vector2(0, 1)
		b.global_position += Vector3(0.5, 0, 0); a.global_position += Vector3(-3, 0, 0); await ticks(110)
		ok("a friend walks up it: %.1f m, a foe can't: %.1f m" % [b.global_position.y, foe.global_position.y], b.global_position.y > 2.8 and foe.global_position.y < 1.0)
	ok("found a ledge to try", done); m.queue_free(); await ticks(2); OS.set_environment("ON_MAP", "")
	# and level, across the raised altar: over the steps, never inside them
	OS.set_environment("ON_MAP", "court"); m = await stage([["heimdall", 0], ["zeus", 1]]); a = m.fighters[0]; a.global_position = m.arena.points[0] + Vector3(0, 0.1, 9.0); await ticks(20)
	a.vars["bridge_to"] = m.arena.floor_at(m.arena.points[0] + Vector3(0, 1.0, -9.0)); await tap(a, "shift"); await ticks(2); var sunk := 0
	if m.steps:
		for i in 19: var p: Vector3 = m.steps[0].global_position.lerp(m.steps[0].to, (i + 0.5) / 19.0); if m.steps[0].top(p) < m.arena.floor_at(p + Vector3.UP * 3.0).y: sunk += 1
	var far := (a.global_position - m.arena.points[0]).z; a.cmd.yaw = 0.0; a.cmd.move = Vector2(0, 1); var high := 0.0
	for i in 200: await ticks(1); high = maxf(high, a.global_position.y - m.arena.points[0].y)
	ok("a level bridge clears the altar's steps: %d of 19 places sunk, walked from %.0f to %.0f m, %.1f m over it" % [sunk, far, (a.global_position - m.arena.points[0]).z, high], m.steps.size() == 1 and sunk == 0 and (a.global_position - m.arena.points[0]).z < -6.0)
	m.queue_free(); await ticks(2); OS.set_environment("ON_MAP", "")
