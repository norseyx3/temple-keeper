class_name SkyKits
## The three made for high ground: Heimdall, Sun Wukong, Quetzalcoatl. Called from more_kits.gd.
const WHO := ["heimdall", "sun_wukong", "quetzalcoatl"]
const REACH := 20.0              # how far the rainbow goes

static func cast(f: Fighter, slot: String) -> bool:
	var m := f.match_; var here := f.global_position; var dir := f.aim_dir()
	var go := (f.move_dir() if f.move_dir().length() > 0.2 else f.facing()).normalized()
	match [f.hero, slot]:
		["heimdall", "alt"]:
			Zone.make(f, here, 5.5, 4.0, 0.2, func(z: Zone):
				for t in m.friends(f.team): if z.inside(t): t.give("guard", 0.35, 0.55), [["dome", 5.5]])
			Sfx.at(m, "ward", here, 2, 0.8)
		["heimdall", "shift"]:
			var end = f.vars.get("bridge_to") if f.vars.has("bridge_to") else ledge(f)
			f.vars.erase("bridge_to")
			if end == null or ((end - here) * Vector3(1, 0, 1)).length() < 3.0: return false
			var from := m.arena.floor_at(here + Vector3.UP * 0.2) if not f.grounded else here
			Step.make(f, "bridge", from, end); Sfx.at(m, "chime", here, 4, 0.7); Sfx.at(m, "wave", here, -2, 1.5)
		["heimdall", "e"]:
			Fx.wedge(f, 10.0, 42.0); Sfx.at(m, "horn", here, 3, 0.8); m.shaken.emit(here, 0.4)
			for t in MoreKits.in_front(f, 10.0, 0.74):
				t.hurt(50.0, f, {"from": here})
				if t is Fighter: t.knock(((t.global_position - here) * Vector3(1, 0, 1)).normalized() * 15.0 + Vector3.UP * 4.5); t.give("slow", 1.2, 0.3)
		["heimdall", "q"]:
			f.vars.ult_t = 8.0; Fx.wave(f, here, 22.0); Sfx.at(m, "horn", here, 8, 0.55); m.shaken.emit(here, 0.8)
			for t in MoreKits.around(f, 22.0):
				t.ward = maxf(t.ward, 130.0); t.give("haste", 8.0, 0.3); t.give("fury", 8.0, 1.3); t.give("hunt", 8.0); Fx.ring(m, t.global_position, 1.4, f.d.color)
		# ---- Sun Wukong
		["sun_wukong", "alt"]:
			f.velocity = go * 7.5 + Vector3.UP * 14.5; f.grounded = false; f.drop("root")
			Fx.beam(m, here, here + Vector3.UP * 4.0, Color(1, 0.8, 0.35), 0.3, 0.35); Fx.quake(m, here, 2.0, f.d.color); Sfx.at(m, "swing_big", here, 2, 0.7)
		["sun_wukong", "shift"]:
			f.velocity = go * 6.5 + Vector3.UP * 12.8; f.grounded = false; f.vars["cloud"] = 0.55; f.drop("slow"); Fx.trail(f, 0.5, Color(1, 1, 1)); Sfx.at(m, "wind", here, 0, 1.2)
		["sun_wukong", "e"]:
			f.vars["whirl"] = [1.5, 0.0]; f.give("guard", 1.5, 0.45); Fx.bubble(f, 4.2, 1.5); Sfx.at(m, "swing_big", here, 0, 1.2)
		["sun_wukong", "q"]:
			f.vars.ult_t = 7.0; f.give("haste", 7.0, 0.3); f.give("guard", 7.0, 0.3); f.give("fury", 7.0, 1.4); Fx.ring(m, here, 6.0, f.d.color); Sfx.at(m, "howl", here, 4, 0.9); Sfx.at(m, "horn", here, 0, 1.3)
		# ---- Quetzalcoatl
		["quetzalcoatl", "alt"]:
			var t := MoreKits._friend(f, 26.0, 0.88)
			if t == null: return false
			t.heal(70.0, f); t.give("float", 2.5); t.drop("root"); t.drop("slow")
			if not t.human: t.velocity.y = maxf(t.velocity.y, 3.0)
			Fx.beam(m, f.muzzle(), t.center(), f.d.color, 0.08, 0.3); Fx.trail(t, 2.0, f.d.color); Fx.heal(m, t.center()); Sfx.at(m, "wind", t.global_position, -2, 1.5)
		["quetzalcoatl", "shift"]:
			f.velocity = go * 7.0 + Vector3.UP * 13.0; f.grounded = false; f.give("float", 1.4); f.vars["climb"] = f.stamina(); Fx.trail(f, 1.0, f.d.color); Sfx.at(m, "wind", here, 1, 1.0)
		["quetzalcoatl", "e"]:
			var at := Kits.ground(f, 18.0); Step.make(f, "wind", at); Sfx.at(m, "wind", at, 4, 0.7); var thrown: Array = []
			Zone.make(f, at, 2.4, 7.0, 0.25, func(z: Zone):
				for t in m.fighters:
					if not z.inside(t): continue
					if t.team == f.team: t.heal(11.0, f)
					elif not t in thrown: thrown.append(t); t.hurt(30.0, f, {"from": at}); t.knock(Vector3.UP * 11.0), [["column", 2.4, 8.0]])
		["quetzalcoatl", "q"]:
			Sfx.at(m, "howl", here, 5, 0.6); Sfx.at(m, "wind", here, 5, 0.5); f.vars.ult_t = 0.5
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 130.0, "heal": 220.0, "speed": 19.0, "rad": 2.3, "look": "serpent", "life": 2.6, "pierce": true, "free": true, "ghost": true, "on_pass": func(t):
				if t is Fighter and t.team != f.team: t.knock(Vector3.UP * 9.0); Fx.burst(m, t.center(), f.d.color, 18, 5.0)})
	return true

static func ledge(f: Fighter) -> Variant:   # where the rainbow comes down: the floor under the aim, or the top of the wall it meets
	var m := f.match_; var eye := f.head_pos(); var look := (f.cmd.aim_at - eye).normalized()
	var end := eye + look * REACH; var w := m.wall(eye, end)
	if w.is_empty():
		var d := m.wall(end + Vector3.UP * 0.5, end + Vector3.DOWN * 9.0)
		return d.position if d else null
	if w.normal.y > 0.6: return w.position
	var over: Vector3 = w.position - w.normal * 1.3
	var up := m.wall(Vector3(over.x, minf(w.position.y + 6.0, f.global_position.y + 8.0), over.z), over + Vector3.DOWN * 0.5)
	if up and up.normal.y > 0.6 and up.position.y - f.global_position.y < 7.0 and m.wall(up.position + Vector3.UP * 0.2, up.position + Vector3.UP * 2.0).is_empty(): return up.position
	return m.arena.floor_at(w.position + w.normal * 1.0)

static func tick(f: Fighter, dt: float) -> void:
	var v := f.vars; var m := f.match_
	match f.hero:
		"heimdall":
			for t in MoreKits.around(f, 13.0): t.give("watch", 0.3)
		"sun_wukong":
			if v.has("cloud"):
				v.cloud -= dt
				if v.cloud <= 0.0: v.erase("cloud"); Step.make(f, "cloud", f.global_position + Vector3.DOWN * 0.1); f.velocity.y = 0.0; Fx.burst(m, f.global_position, Color.WHITE, 24, 3.0)
			if v.has("whirl"):
				v.whirl[0] -= dt; v.whirl[1] -= dt
				if v.whirl[1] <= 0.0:
					v.whirl[1] = 0.3; Match.cause = "sun_wukong_e"; f.body.attack(0.3); Sfx.at(m, "swing", f.global_position, -2, 1.1)
					var round := f.facing().rotated(Vector3.UP, PI * 0.25 * signf(sin(v.whirl[0] * 10.0))); Fx.slash(f, 4.2, 300.0, round); Fx.slash(f, 4.2, 300.0, -round)
					for t in m.near(f.center(), 4.2, f.team): t.hurt(25.0, f, {"from": f.global_position})
				if v.whirl[0] <= 0.0: v.erase("whirl")
			# Down from Heaven: how high he has been since he last stood on something
			if f.grounded:
				var drop: float = v.get("peak", f.global_position.y) - f.global_position.y
				if drop > 2.0: _land(f, drop)
				v["peak"] = f.global_position.y
			else: v["peak"] = maxf(v.get("peak", f.global_position.y), f.global_position.y)

static func _land(f: Fighter, drop: float) -> void:
	var m := f.match_; var at := f.global_position; Match.cause = "sun_wukong_passive"
	Fx.quake(m, at, 4.0, f.d.color); Fx.wave(f, at, 4.0, "low", 1.4); m.shaken.emit(at, 0.4); Sfx.at(m, "quake", at, -2, 1.2)
	for t in m.low(at, 4.0, 1.4, f.team):
		t.hurt(minf(18.0 + drop * 13.0, 95.0), f, {"from": at})
		if t is Fighter: t.knock(Vector3.UP * 4.0)

static func think(b: Brain, x: Dictionary) -> void:
	var f := b.f; var m := f.match_
	match f.hero:
		"heimdall":   # a way up to whoever shoots at him from a ledge, else a faster way forward
			var v := Vector3.ZERO
			if x.up:
				v = b.foe.global_position - f.global_position
				if v.y > 2.0 and v.y < 7.0 and x.r < REACH and x.r > 5.0 and b.foe.grounded: f.vars["bridge_to"] = m.arena.floor_at(b.foe.global_position); b._press("shift")
			elif x.far and f.grounded and f.cds.shift <= 0.0:   # the furthest bend in the road he can reach in a straight line
				for i in range(b.way.size() - 1, b.wi - 1, -1):
					v = b.way[i] - f.global_position
					if v.length() > REACH - 1.0 and i == b.wi: v = v.limit_length(REACH - 2.0)
					if v.length() < 8.0 or v.length() > REACH - 1.0: continue
					var end := m.arena.floor_at(f.global_position + v + Vector3.UP * 0.6)
					if absf(end.y - f.global_position.y) > 5.0 or m.wall(f.global_position + Vector3.UP * 1.2, end + Vector3.UP * 1.2): continue
					f.vars["bridge_to"] = end; b._press("shift"); break
		"sun_wukong":   # from the cloud he drops on whoever is below, once he has caught his breath
			if x.up and x.on_it and x.r > 3.5 and x.r < 10.0 and f.hp > f.max_hp * 0.6 and f.grounded and f.cds.shift <= 0.0 and b.rng.randf() < 0.35: b._press("shift")

static func waits(f: Fighter) -> bool:   # a bot on its own cloud stays up there while it is weak and nobody shoots at it
	if f.hero != "sun_wukong" or not f.aloft: return false
	return f.hp < f.max_hp * 0.55 and f.since_hurt > 0.6
