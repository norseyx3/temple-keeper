extends SceneTree
## Movement by hand: how fast and how far each trick takes a fighter. ONLY=name for one.
var m: Match; var f: Fighter
func _initialize() -> void: run()
func tick(n: int, each := Callable()) -> void:
	for i in n:
		if each: each.call(i)
		await physics_frame
func flat() -> float: return Vector2(f.velocity.x, f.velocity.z).length()
func fresh(hero: String) -> void:
	if m: m.queue_free(); await tick(2)
	OS.set_environment("ON_MAP", "court"); m = Match.new(); root.add_child(m); m.start([[hero, 0, "a"], ["zeus", 1, "b"]], 0, 1, "koth"); m.me.is_player = false
	for o in m.fighters: for c in o.get_children(): if c is Brain: c.free()
	m.state = Match.PLAY; m.open = true; f = m.fighters[0]; m.fighters[1].global_position = Vector3(40, 0, 40)
	f.global_position = m.arena.points[0] + Vector3(0, 0.2, 0); f.cmd = Cmd.new(); await tick(20)
func say(what: String) -> void: print("%-34s %5.1f m/s" % [what, flat()])
func run() -> void:
	Fx.off = true; Sfx.off = true; await process_frame
	if OS.get_environment("ONLY") == "edges": await edges(); quit(); return
	await fresh("atalanta"); var from := f.global_position
	f.cmd.move = Vector2(0, 1); await tick(40); say("run")
	f.cmd.jump = true; await tick(100); say("hold jump, straight on")
	await fresh("atalanta"); f.cmd.move = Vector2(0, 1); await tick(20); f.cmd.jump = true; var top := 0.0
	for k in 8:   # strafe: sidestep and turn the same way, then the other
		var s := 1.0 if k % 2 else -1.0; f.cmd.move = Vector2(s, 0)
		for i in 45: f.cmd.yaw -= s * 0.035; await tick(1); top = maxf(top, flat())
	print("strafe hopping, best %.1f of %.1f, now %.1f" % [top, f.speed(), flat()])
	f.cmd.jump = false; f.cmd.move = Vector2(0, 1); await tick(60); say("and a second after stopping it")
	for h in ["zeus", "achilles", "hun_batz", "arachne", "hyacinthus", "patroclus", "ne_zha"]:
		for late in [-1, 3, 25, 45]:   # ticks after the press; -1 never
			await fresh(h); f.cmd.move = Vector2(0, 1); f.cmd.pitch = 0.15; f.cmd.aim_at = f.head_pos() + Vector3(0, 3, -20); from = f.global_position
			f.cmd.shift = true; await tick(2); f.cmd.shift = false; var high := 0.0; var best := 0.0
			for i in 110:
				f.cmd.jump = late >= 0 and i >= late and i < late + 4; await tick(1); high = maxf(high, f.global_position.y - from.y); best = maxf(best, flat() if f.dash_t <= 0.0 else 0.0)
			print("%-10s space at %3d: %4.1f m away, up %.1f, best %4.1f m/s, flung %d" % [h, late, (f.global_position - from).length(), high, best, f.flings])
	if m: m.queue_free(); m = null; await tick(2)
	await edges()
	quit()
func edges() -> void:   # a jump a little late off an edge, or a little early before landing
	for late in [1, 4, 6, 9, 14]:
		await fresh("persephone"); f.global_position.y += 0.02; f.grounded = true; f.velocity = Vector3.ZERO
		f.global_position += Vector3.UP * 3.0; await tick(late); f.cmd.jump = true; await tick(2); var up := f.velocity.y; f.cmd.jump = false
		print("jump %2d ticks past an edge: %s" % [late, "jumps" if up > 1.0 else "falls"])
	for early in [2, 5, 7, 12]:
		await fresh("persephone"); f.cmd.jump = true; await tick(2); f.cmd.jump = false; var n := 0
		while not f.grounded: await tick(1); n += 1
		f.cmd.jump = true; await tick(2); f.cmd.jump = false; await tick(n - early); f.cmd.jump = true; await tick(1); f.cmd.jump = false; await tick(early + 6)
		print("tap %2d ticks before landing: %s" % [early, "jumps" if f.velocity.y > 1.0 else "stands"])
