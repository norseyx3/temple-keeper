extends SceneTree
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var who := a[1].split(","); var out := PackedStringArray()
	for h in who: for s in Body.SLOTS: for far in [1.7, 3.6, 6.0]: for twice in 2:
		var sim := Sim.new("olympus", 1); sim.use_boons = false
		var me := sim.add(h, 0); var foe := sim.add("zeus", 1); var pal := sim.add("achilles", 0); var foe2 := sim.add("thor", 1)
		sim.begin(); sim.state = Sim.FIGHT; sim.clock = 0.0; sim.orb.t = 999.0
		for x in sim.altars: x.t = 999.0
		me.pos = Vector2(-6, 0); foe.pos = me.pos + Vector2(far, 0); pal.pos = me.pos + Vector2(0, 2.5); foe2.pos = foe.pos + Vector2(1.5, 1.0)
		for b in sim.bodies: b.energy = b.room(); b.hp = b.max_hp * 0.7; b.face = Vector2.RIGHT if b.team == 0 else Vector2.LEFT; b.was = b.pos
		if twice: Runes.wear(me, [1, 0, 1, 1]); me.energy = me.room(); me.hp = me.max_hp * 0.7
		for t in 300:
			me.cmd.aim = pal.pos if me.abil[s].kind in ["friend", "fetch"] else foe.pos; foe.cmd.aim = me.pos; pal.cmd.aim = foe.pos; foe2.cmd.aim = me.pos
			if t == 0 or (twice and t in [40, 80, 120]): me.cmd.press = 1 << Body.SLOTS.find(s)
			if t == 6 or t == 60: foe.cmd.press = 1
			if t == 30: foe2.cmd.move = Vector2(-1, 0.2); foe2.cmd.press = 1
			sim.step()
			if t in [30, 90, 299]:
				var l := "%s.%s far%.1f v%d t%d" % [h, s, far, twice, t]
				for b in sim.bodies:
					var k: Array = b.st.keys(); k.sort()
					l += " | %.2f %.2f %.2f %.2f %.1f %s" % [b.hp, b.cap, b.pos.x, b.pos.y, b.energy, ",".join(k)]
				l += " | z%d s%d" % [sim.zones.size(), sim.shots.size()]
				out.append(l)
	var f := FileAccess.open(a[0], FileAccess.WRITE); f.store_string("\n".join(out)); f.close(); quit()
