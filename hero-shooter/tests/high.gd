extends SceneTree
## Who uses high ground, and how: bot matches that count the time on ledges, clouds, bridges and in the wind. -- [real seconds] [mode] [map]
var m: Match
var tally := {}; var was := {}
var secs := 60.0
var arg: PackedStringArray
var up := {}; var all := {}; var made := {}; var used := {}; var seen := {}; var above := 0.0; var level := 0.0
func _initialize() -> void:
	arg = OS.get_cmdline_user_args(); Fx.off = true; Sfx.off = true
	if arg.size() > 0: secs = float(arg[0])
	seed(Time.get_ticks_usec())
func next() -> void:
	if m: _count()
	if m: m.queue_free()
	m = Match.new(); root.add_child(m); var who := []
	for t in 2:
		for h: String in ["heimdall", "sun_wukong", ["atalanta", "zeus", "medusa", "hou_yi", "ra", "freya", "hyacinthus", "chang_e"].pick_random(), "quetzalcoatl", ["arachne", "charon", "persephone"].pick_random()]:
			if h == "hou_yi": h = "hephaestus"
			who.append([h, t, h + str(t)])
	m.start(who, -1, 1, arg[1] if arg.size() > 1 else "koth", arg[2] if arg.size() > 2 else "")
func _count() -> void:   # what the three did for their trouble
	for f in m.fighters:
		if f.hero in SkyKits.WHO:
			var t: Dictionary = tally.get(f.hero, {}); tally[f.hero] = t
			for k in ["dmg", "kills", "deaths"]: t[k] = t.get(k, 0.0) + f.stats[k]
			t["mins"] = t.get("mins", 0.0) + m.total / 60.0

func _physics_process(dt: float) -> bool:
	if m == null or m.state == Match.OVER or m.total > 900.0: next(); return false
	if m.state == Match.PLAY:
		for f in m.fighters:
			if not f.alive: continue
			all[f.hero] = all.get(f.hero, 0.0) + dt; var floor_y: float = m.arena.floor_at(f.global_position).y
			var high: bool = was.get(f, false); was[f] = f.aloft
			if high and not f.aloft and f.hero == "sun_wukong":
				var near := m.foes(f.team).any(func(o): return Vector2(o.global_position.x - f.global_position.x, o.global_position.z - f.global_position.z).length() < 4.0)
				used["_left cloud over a foe" if near else "_left cloud elsewhere"] = used.get("_left cloud over a foe" if near else "_left cloud elsewhere", 0) + 1
			if f.global_position.y > 1.8: up[f.hero] = up.get(f.hero, 0.0) + dt
			for s: Step in m.steps:
				if s.team == f.team and (absf(s.top(f.global_position) - f.global_position.y) < 0.15 or s.holds(f.global_position)):
					var k := s.kind + (" himself" if f == s.owner_ else " friends"); used[k] = used.get(k, 0.0) + dt
		for s: Step in m.steps:
			if not seen.has(s.get_instance_id()): seen[s.get_instance_id()] = true; made[s.kind] = made.get(s.kind, 0) + 1
	if Time.get_ticks_msec() < secs * 1000: return false
	print("minutes ", snappedf(all.get("heimdall", 0.0) / 60.0, 0.1), "  made ", made)
	_count()
	for h in tally: print("  %s a minute: damage %.0f, kills %.2f, deaths %.2f" % [h, tally[h].dmg / tally[h].mins, tally[h].kills / tally[h].mins, tally[h].deaths / tally[h].mins])
	for k in used:
		if k[0] == "_": print("  ", k.substr(1), " ", used[k]); continue
		print("  %s: %.1f s each" % [k, used[k] / made[k.get_slice(" ", 0)]])
	for h in all: print("  %-13s %3.0f%% of the time over 1.8 m" % [h, 100.0 * up.get(h, 0.0) / all[h]])
	return true
