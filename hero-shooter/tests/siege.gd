extends SceneTree
## A siege, told in one line every few seconds: where both sides are, what is taken. -- [game seconds] [every]
var m: Match; var far := 200.0; var every := 6.0; var t := 0.0; var a: PackedStringArray; var still := {}
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); Fx.off = true; Sfx.off = true
	if a.size() > 0: far = float(a[0])
	if a.size() > 1: every = float(a[1])
func _physics_process(dt: float) -> bool:
	if m == null:
		m = Match.new(); root.add_child(m); var who := []; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else Time.get_ticks_usec())
		for team in 2:
			for role in Heroes.NEED:
				var pool := Heroes.pool().filter(func(h): return Heroes.DATA[h].role == role); pool.shuffle()
				for i in Heroes.NEED[role]: who.append([pool[i], team, "x"])
		m.start(who, -1, 1, OS.get_environment("MODE") if OS.has_environment("MODE") else "siege", OS.get_environment("MAP")); m.feed.connect(func(by, who_, how): if who_.global_position.y < -5.0: print("FELL %s at %s, by %s with %s, state %s, dash %.2f, imp %s" % [who_.hero, who_.footing, by.hero if by else "nobody", how, who_.st.keys(), who_.dash_t, who_.impulse])); m.notice.connect(func(s, _t): print("      ", s)); return false
	for f in m.fighters:   # an attacker who stands still for 15 seconds is stuck
		if m.mode == "siege" and f.team != m.attack or not m.open or m.arena.on_point(f.global_position, m.point) or f.get_children().any(func(c): return c is Brain and c.goal.distance_to(f.global_position) < 2.5) or not f.alive or m.state != Match.PLAY or m.on[f.team] > 0 or not still.has(f) or still[f][0].distance_to(f.global_position) > 1.5: still[f] = [f.global_position, m.total]; continue
		if m.total - still[f][1] > 15.0: print("STUCK %s at %s, going to %s, state %s" % [f.hero, f.global_position, f.get_children().filter(func(c): return c is Brain).map(func(c): return c.goal), f.st.keys()]); still[f][1] = m.total
	t -= dt
	if t <= 0.0:
		t = every; var s := ""
		for team in [m.attack, 1 - m.attack]:
			s += ("  attack: " if team == m.attack else "   defend: ") + " ".join(m.fighters.filter(func(f): return f.team == team).map(func(f): return "--------" if not f.alive else "%3d,%3d%s" % [f.global_position.x, f.global_position.z, "*" if m.arena.on_point(f.global_position, m.point) else " "]))
		print("%4.0f s  take %.2f  left %3.0f %s" % [m.total, m.take, m.unlock, s])
	return m.total > far or m.state == Match.OVER
