extends SceneTree
## Bots play the Twelve Labours, so that none is impossible or free. godot --headless --script res://tests/labours.gd -- TRIES SKILL [id]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[0]) if a.size() > 0 else 6; var hard := int(a[1]) if a.size() > 1 else 1
	for l in Labours.LIST:
		if a.size() > 2 and l.id != a[2]: continue
		var won := 0; var secs := 0.0; var lost := []
		for k in n:
			var s := Sim.new(l.map, k + 1); seed(k * 7 + 3); var lab := Labours.new(l.id); var br := []
			for h in Labours.company(Heroes.ORDER[(k * 17 + 5) % 60], l.friends): br.append(Brain.new(s.add(h, 0), s, maxi(1, hard) if br else 1))
			lab.enter(s); for b in lab.foes_: br.append(Brain.new(b, s, hard)); br[-1].runs = l.get("rule", "") == "runs"
			s.begin(); var t := 0
			while s.state != Sim.DONE and t < 60 * 240:
				for b in br: b.tick(Sim.DT)
				s.step(); s.ev.clear(); t += 1
			if s.score[0] > s.score[1]: won += 1; secs += s.time_round
			else: lost.append(s.bodies[0].hero + ("!" if s.state != Sim.DONE else "" if s.bodies.any(func(o): return o.team == 0 and o.alive) == false else " (late)"))
		print("%-8s won %3d%%  %3.0f s   lost with %s" % [l.id, 100 * won / n, secs / maxi(won, 1), ", ".join(lost)])
	quit()
