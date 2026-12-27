extends SceneTree
## Bot matches without pictures: godot --headless --script res://tests/sim.gd -- [matches] [size] [skill]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[0]) if a.size() > 0 else 10; var size := int(a[1]) if a.size() > 1 else 3; var skill := int(a[2]) if a.size() > 2 else 2
	var only := OS.get_environment("ONLY").split(",", false)   # these champions fill the first team wherever they fit
	var mvp := {}; var steps := {}; var lost := 0; var pts := 0.0
	var t := {}; var secs := 0.0; var rounds := 0; var late := 0; var used := {}
	for h in Heroes.ORDER: t[h] = {"n": 0, "won": 0, "dmg": 0.0, "heal": 0.0, "kills": 0, "falls": 0, "taken": 0.0}
	var rng := RandomNumberGenerator.new(); var from := int(a[3]) * 1000 if a.size() > 3 else 0; rng.seed = 11 + from; var start := Time.get_ticks_msec()
	for k in n:
		var sim := Sim.new(MapData.ALL.keys()[k % MapData.ALL.size()], k + 1 + from); var brains := []
		for team in 2:
			var bag := []
			for role in Heroes.PLAN: var l := Heroes.ORDER.filter(func(h): return Heroes.part(h) == role); var few := l.filter(func(h): return h in only); l = few if team == 0 and few.size() > 0 else l; bag.append(l[rng.randi() % l.size()])
			if size != 3: bag = Heroes.ORDER.duplicate(); for i in bag.size(): var j := rng.randi_range(i, bag.size() - 1); var x = bag[i]; bag[i] = bag[j]; bag[j] = x
			for i in size: brains.append(Brain.new(sim.add(bag[i], team), sim, skill))
		sim.begin(); var guard := 0
		while sim.state != Sim.DONE and guard < 60 * 60 * 12:
			for b in brains: b.tick(Sim.DT)
			sim.step(); guard += 1
			for e in sim.ev:
				if e[0] == "won": rounds += 1; secs += sim.time_round; late += int(sim.time_round > Sim.CLOSE_AT)
				if e[0] == "loose": var key: String = sim.bodies[e[1]].hero + "." + e[2]; used[key] = used.get(key, 0) + 1
			sim.ev.clear()
		var win := 0 if sim.score[0] > sim.score[1] else 1
		var top := Podium.ranked(sim); mvp[Heroes.DATA[top[0].hero].role] = mvp.get(Heroes.DATA[top[0].hero].role, 0) + 1; lost += int(top[0].team != win); pts += Podium.worth(top[0], top[0].team == win); for q in 3: steps[Heroes.DATA[top[q].hero].role] = steps.get(Heroes.DATA[top[q].hero].role, 0) + 1
		for b in sim.bodies: var x: Dictionary = t[Heroes.base(b.hero)]; x.n += 1; x.won += int(b.team == win); for q in ["dmg", "heal", "kills", "falls", "taken"]: x[q] += b.tally[q]
	print("%d matches, %d rounds, %.0f s a round, %d%% reached the closing ring, %.1f s to run" % [n, rounds, secs / maxi(1, rounds), 100 * late / maxi(1, rounds), (Time.get_ticks_msec() - start) / 1000.0])
	print("mvp by role %s, top three by role %s, mvp on the losing side %d, points %d" % [mvp, steps, lost, pts / n])
	for h in t: var x: Dictionary = t[h]; var c := maxf(1, x.n); print("%-11s n %3d  won %3d%%  dmg %5d  heal %5d  kills %4.1f  falls %4.1f" % [h, x.n, 100 * x.won / c, x.dmg / c, x.heal / c, x.kills / c, x.falls / c])
	if OS.has_environment("USES"):
		for h in Heroes.every(): print(h, "  ", " ".join(Body.SLOTS.map(func(s): return "%s:%.1f" % [s, used.get(h + "." + s, 0) / maxf(1, t[Heroes.base(h)].n)])))
	quit()
