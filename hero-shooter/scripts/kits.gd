class_name Kits
## What each fighter can actually do. Numbers live in heroes.gd; behaviour lives here.

static func reset(f: Fighter) -> void:
	f.vars = {"shield": f.d.alt.get("block", 300.0), "blocking": false, "ult_t": 0.0}
	f.draw = 0.0

static func interrupt(f: Fighter) -> void:   # stunned, asleep, charmed or dead
	f.vars["blocking"] = false
	f.vars.erase("gaze")
	f.vars.erase("stomp")
	f.vars.erase("chain"); f.vars.erase("bloom")
	MoreKits.interrupt(f)

static func ready(f: Fighter, slot: String) -> bool:
	match [f.hero, slot]:
		["medusa", "alt"], ["zeus", "alt"]: return aimed_foe(f, 20.0, 0.93) != null or not f.human
		["pythia", "alt"]: return true
	return true

static func again(f: Fighter, slot: String) -> bool:   # abilities that can be pressed a second time
	return f.hero == "persephone" and slot == "shift" and f.vars.has("seed") or MoreKits.again(f, slot)

static func speed_mult(f: Fighter) -> float:
	if f.vars.get("blocking", false): return 0.62
	if f.hero == "atalanta" and f.draw > 0.0 and not f.has("hunt"): return 0.7
	return 1.0

static func block(f: Fighter, amount: float, from: Vector3) -> float:   # a raised shield
	if f.vars.get("blocking", false):
		var v := (from - f.global_position) * Vector3(1, 0, 1)
		if v.length() < 0.1 or f.facing().dot(v.normalized()) > 0.25:
			f.vars.shield -= amount
			f.stats.blocked += amount
			f.gain_faith(amount * 0.5)
			f.vars["mend"] = 1.5
			Sfx.at(f.match_, "clang", f.global_position, -4)
			Fx.spark(f.match_, f.chest() + f.facing() * 0.8, Color(1, 0.9, 0.6))
			if f.vars.shield <= 0.0:
				f.vars.blocking = false; f.vars["broken"] = 4.0; f.vars.shield = 0.0
				Fx.text(f.match_, f.head_pos(), "Shield broken", Color(1, 0.6, 0.3))
			return 0.0
	return amount

## The foe (or friend) closest to the aim line, in sight.
static func aimed(f: Fighter, reach: float, least: float, side: int) -> Fighter:
	var best: Fighter = null
	var bk := least
	var eye := f.head_pos()
	var dir := (f.cmd.aim_at - eye).normalized()
	for t: Fighter in f.match_.fighters:
		if t == f or not t.alive or t.team != side: continue
		var v := t.center() - eye
		if v.length() > reach: continue
		var k := maxf(v.normalized().dot(dir), (t.head_pos() - eye).normalized().dot(dir))
		if k > bk and (f.match_.sees(eye, t.center()) or f.match_.sees(eye, t.head_pos())): bk = k; best = t
	return best
static func aimed_foe(f: Fighter, reach: float, least: float) -> Fighter: return aimed(f, reach, least, 1 - f.team)

static func ground(f: Fighter, reach: float) -> Vector3:   # where the aim meets the floor, within reach
	var from := f.head_pos()
	var v := f.cmd.aim_at - from
	var p := from + v.limit_length(reach)
	var w := f.match_.wall(from, p)
	if w: p = w.position + w.normal * 0.3
	var dn := f.match_.wall(p + Vector3.UP * 0.2, p + Vector3.DOWN * 14.0)
	return dn.position if dn else p

# ---------------------------------------------------------------- quick melee, the same for everyone
const JAB := {"dmg": 40.0 / Match.PACE, "reach": 2.5, "cone": 100.0, "wait": 0.14, "secs": 0.55, "cd": 1.0}
static func melee(f: Fighter) -> void:
	f.melee_cd = JAB.cd; f.fire_cd = maxf(f.fire_cd, JAB.secs); f.draw = 0.0; f.vars.erase("swing")
	f.vars["jab"] = JAB.wait
	f.body.attack(JAB.secs, "melee", JAB.wait)
	Sfx.at(f.match_, "swing", f.global_position, -4, 1.15)

static func _jab(f: Fighter) -> void:
	Match.cause = f.hero + "_melee"
	_strike(f, JAB)
	if f.grounded and f.cmd.move.y > 0.5: f.impulse += f.facing() * 3.0   # a step into it

# ---------------------------------------------------------------- primary
static func fire(f: Fighter, dt: float) -> void:
	Match.cause = f.hero + "_fire"
	var w: Dictionary = f.d.fire
	var m := f.match_
	if f.hero == "atalanta": _bow(f, dt); return
	if f.hero in MoreKits.WHO: MoreKits.fire(f, dt); return
	if not f.cmd.fire or f.fire_cd > 0.0 or f.vars.get("blocking", false): return
	if f.hero == "zeus" and f.vars.ult_t > 0.0: return
	if w.has("reach"):   # clubs and spears
		f.fire_cd = w.rate / (1.0 + f.power("haste") * 0.6)
		var wind := 0.3 if f.hero == "polyphemus" else 0.13
		f.body.attack(w.rate * 0.9, "attack", wind)
		f.vars["swing"] = wind
		Sfx.at(m, "swing_big" if f.hero == "polyphemus" else "swing", f.global_position, -4)
		return
	if f.hero == "persephone" and f.vars.has("bloom"): return
	if not f.use_ammo(): return
	f.fire_cd = w.rate
	var o := {"dmg": float(w.dmg), "speed": w.speed, "rad": w.rad, "crit": w.get("crit", 1.5)}
	var dir := f.aim_dir()
	match f.hero:
		"zeus":
			o.merge({"look": "bolt", "splash": w.splash, "splash_dmg": 18.0, "boom": "zap"})
			f.body.attack(0.4); Sfx.at(m, "bolt", f.global_position, -5)
		"poseidon":
			o.look = "water"; o.life = w.life; o.info = {}
			f.body.attack(0.5); Sfx.at(m, "splash", f.global_position, -5)
			for i in w.count:
				var a: float = deg_to_rad(w.spread) * (i - (w.count - 1) * 0.5)
				Projectile.launch(f, f.muzzle(), dir.rotated(Vector3.UP, a).rotated(f.right(), deg_to_rad(m.rng.randf_range(-1, 1))), o.duplicate())
			return
		"pythia":
			o.merge({"look": "orb", "heal": float(w.heal), "homing": w.homing}); o.erase("crit")
			f.body.attack(0.38); Sfx.at(m, "chime", f.global_position, -8)
		"medusa":
			o.look = "venom"
			dir = spread(m, dir, w.spread)
			if not f.vars.has("att") or f.time - f.vars.att > 0.4: f.body.attack(0.45); f.vars["att"] = f.time
			Sfx.at(m, "venom", f.global_position, -12)
		"hades":
			o.merge({"look": "soul", "splash": w.splash, "splash_dmg": 12.0}); o.erase("crit")
			f.body.attack(0.5); Sfx.at(m, "soul", f.global_position, -6)
			for s in [-0.16, 0.16]: Projectile.launch(f, f.muzzle() + f.right() * s, dir, o.duplicate())
			return
		"hyacinthus":
			var sun := f.has("sun")
			o.merge({"look": "sun" if sun else "discus", "bounce": w.bounce, "spin": 14.0, "life": 1.8})
			if sun: o.merge({"splash": 2.4, "splash_dmg": 38.0, "boom": "zap"}); f.fire_cd = w.rate * 0.6
			f.body.attack(0.45); Sfx.at(m, "discus", f.global_position, -5)
		"hun_batz":
			o.look = "chisel"; o.life = w.life
			f.body.attack(0.4); Sfx.at(m, "chisel", f.global_position, -6)
			for i in w.count: Projectile.launch(f, f.muzzle(), dir.rotated(Vector3.UP, deg_to_rad(w.spread) * (i - 1)), o.duplicate())
			return
		"camazotz":
			o.look = "flint"; dir = spread(m, dir, 0.5)
			if not f.vars.has("att") or f.time - f.vars.att > 0.25: f.body.attack(0.32); f.vars["att"] = f.time
			Sfx.at(m, "chisel", f.global_position, -9, 1.35)
		"persephone":
			o.look = "thorn"; dir = spread(m, dir, 0.5)
			if not f.vars.has("att") or f.time - f.vars.att > 0.45: f.body.attack(0.45); f.vars["att"] = f.time
			Sfx.at(m, "thorn", f.global_position, -9)
		"ah_puch":
			o.look = "rot"; o.erase("crit")
			o.on_hit = func(t: Fighter, _p): rot(f, t)
			f.body.attack(0.45); Sfx.at(m, "rot", f.global_position, -7)
		"siren":
			o.look = "note"; o.spin = 4.0
			f.body.attack(0.3); Sfx.at(m, "pluck", f.global_position, -7, 1.0 + 0.12 * [0, 2, 4, 5, 7][m.rng.randi() % 5])
			for t in m.friends(f.team):   # her song mends friends close by
				if t.global_position.distance_to(f.global_position) < 8.0: t.heal(5.0 if t != f else 2.0, f)
	Projectile.launch(f, f.muzzle(), dir, o)

static func rot(f: Fighter, t: Fighter) -> void:
	t.give("rot", 4.0, 1.0, f)

static func feast(f: Fighter, amount: float) -> void:   # life taken by Ah Puch goes to friends near him
	for t in f.match_.friends(f.team):
		if t.global_position.distance_to(f.global_position) < 15.0: t.heal(amount * (0.5 if t == f else 1.0), f)

static func spread(m: Match, dir: Vector3, deg: float) -> Vector3:
	var a := m.rng.randf() * TAU
	var r := deg_to_rad(deg) * sqrt(m.rng.randf())
	var u := dir.cross(Vector3.UP).normalized()
	return (dir + u * cos(a) * r + u.cross(dir) * sin(a) * r).normalized()

static func _bow(f: Fighter, dt: float) -> void:
	var w: Dictionary = f.d.fire
	if f.cmd.fire and f.fire_cd <= 0.0:
		if f.draw == 0.0: Sfx.at(f.match_, "draw", f.global_position, -10)
		f.draw = minf(1.0, f.draw + dt / (0.12 if f.has("hunt") else w.draw))
		if not f.has("hunt") or f.draw < 1.0: return
	if f.draw > 0.0:
		var k := f.draw
		f.draw = 0.0; f.fire_cd = 0.22 if f.has("hunt") else w.rate
		f.body.attack(0.35)
		Sfx.at(f.match_, "arrow", f.global_position, -3)
		Projectile.launch(f, f.muzzle(), f.aim_dir(), {"dmg": lerpf(w.min, w.dmg, k * k) * (0.7 if f.has("hunt") else 1.0), "speed": lerpf(50.0, w.speed, k), "rad": w.rad, "grav": 5.0, "crit": w.crit, "look": "arrow", "life": 2.5})

static func _strike(f: Fighter, blow = null) -> void:
	var w: Dictionary = blow if blow else f.d.fire
	if f.hero == "sun_wukong" and blow == null and f.vars.ult_t > 0.0: w = w.duplicate(); w.reach = 11.0; w.cone = 46.0
	var m := f.match_
	var eye := f.chest()
	var dir := (f.cmd.aim_at - eye).normalized()
	if f.cmd.aim_at.distance_to(eye) < 1.0: dir = f.facing()
	var any := false
	for t in m.near(eye, w.reach, f.team, false):
		var c: Vector3 = t.center()
		var v := c - eye
		var flat := Vector3(v.x, 0, v.z)
		var side: float = asin(clampf(t.d.r / maxf(flat.length(), 0.1), 0, 1)) if t is Fighter else 0.5
		var fd := Vector3(dir.x, 0, dir.z).normalized()
		if flat.length() > 0.9 and fd.angle_to(flat.normalized()) > deg_to_rad(w.cone * 0.5) + side: continue
		if absf(v.y - dir.y * v.length()) > 2.0 or not m.sees(eye, c): continue
		var hit := m.wall(eye, c, Match.barrier_bit(1 - f.team))
		if hit:
			if hit.collider is Barrier: hit.collider.hurt(w.dmg, f)
			continue
		var deep: bool = w.has("back") and t is Fighter and t.facing().dot(fd) > 0.45
		t.hurt(w.dmg * (w.back if deep else 1.0), f, {"from": f.global_position, "push": dir * 5.0, "crit": deep})
		if w.has("knock") and t is Fighter: t.knock(fd * w.knock + Vector3.UP * 3.0)
		Fx.spark(m, c - v.normalized() * 0.4, Color(1, 0.85, 0.6))
		any = true
	if any: Sfx.at(m, "hit_big" if f.hero == "polyphemus" else "hit", f.global_position, -2)
	if f.hero == "sun_wukong" and blow == null: Fx.beam(f.match_, f.muzzle(), f.head_pos() + dir * w.reach, Color(0.95, 0.35, 0.25), 0.13, 0.16)   # the staff itself shoots out
	else: Fx.slash(f, w.reach, w.cone, dir)

# ---------------------------------------------------------------- abilities
static func cast(f: Fighter, slot: String) -> bool:
	Match.cause = f.hero + "_" + slot; f.vars["cast"] = slot
	if f.hero in MoreKits.WHO: return MoreKits.cast(f, slot)
	var m := f.match_
	var dir := f.aim_dir()
	var go := f.move_dir() if f.move_dir().length() > 0.2 else f.facing()
	go = go.normalized()
	match [f.hero, slot]:
		# ---- Zeus
		["zeus", "alt"]:
			var t := aimed_foe(f, 20.0, 0.93)
			if t == null: return false
			var from := f.muzzle()
			var seen: Array = []
			var dmg := 42.0
			while t and seen.size() < 3:
				Fx.zap(m, from, t.chest())
				t.hurt(dmg, f, {"from": from})
				t.give("slow", 0.8, 0.25)
				seen.append(t); from = t.chest(); dmg *= 0.85
				var next: Fighter = null
				var best := 8.0
				for o in m.foes(f.team):
					if o in seen: continue
					var r: float = o.chest().distance_to(from)
					if r < best and m.sees(from, o.chest()): best = r; next = o
				t = next
			Sfx.at(m, "zap", f.global_position)
		["zeus", "shift"]:
			Fx.ring(m, f.global_position, 1.5, f.d.color)
			f.dash(go * 38.0 + Vector3.UP * 1.0, 0.22); Fx.trail(f, 0.3, Color(0.6, 0.85, 1.0))
			Sfx.at(m, "zap", f.global_position, -5, 1.4)
		["zeus", "e"]:
			var at := ground(f, 22.0)
			Zone.make(f, at, 3.6, 5.0, 0.8, func(z: Zone):
				Sfx.at(m, "zap", z.global_position, -9, 0.8)
				Fx.zap(m, z.global_position + Vector3(m.rng.randf_range(-1, 1), 5.5, m.rng.randf_range(-1, 1)), z.global_position + Vector3(m.rng.randf_range(-2, 2), 0, m.rng.randf_range(-2, 2)))
				for t in m.foes(f.team):
					if z.inside(t):
						Fx.zap(m, z.global_position + Vector3.UP * 5.5, t.head_pos())
						t.hurt(28.0, f, {"from": z.global_position}), [["column", 3.6, 5.6], ["cloud", Vector3(0, 5.6, 0), Color(0.35, 0.4, 0.5)]])
		["zeus", "q"]:
			f.vars.ult_t = 6.0; f.vars["bolt"] = 0.0
			f.give("haste", 6.0, 0.15); f.give("guard", 6.0, 0.25)
		# ---- Poseidon
		["poseidon", "alt"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 45.0, "speed": 52.7, "rad": 0.45, "look": "wave", "life": 0.42, "on_hit": func(t: Fighter, _p):
				var v := f.global_position + f.facing() * 1.6 - t.global_position
				var secs := clampf(v.length() / 30.0, 0.15, 0.5)
				t.give("stun", secs + 0.15); t.velocity = Vector3.ZERO; f.vars["tow"] = {"who": t, "t": secs + 0.12}
				if not t.has("invuln"): t.dash(v / secs + Vector3.UP * 1.5, secs)
				Sfx.at(m, "splash", t.global_position)})
			Sfx.at(m, "wave", f.global_position)
		["poseidon", "shift"]:
			f.dash(go * 24.0, 0.45); f.vars["ram"] = {"t": 0.5, "dmg": 35.0, "hit": [], "knock": 13.0, "stun": 0.0}
			Fx.trail(f, 0.5, Color(0.45, 0.85, 0.9)); Sfx.at(m, "wave", f.global_position)
		["poseidon", "e"]:
			for n in m.get_children():
				if n is Barrier and n.owner_ == f: n.end()
			var b := Barrier.new()
			var at := f.global_position + f.facing() * 3.0
			var dn := m.wall(at + Vector3.UP * 2.5, at + Vector3.DOWN * 4.0)
			if dn: at = dn.position
			m.add_child(b); b.setup(f, at, f.cmd.yaw); Net.track(b, "wall", [f, at, f.cmd.yaw])
			Sfx.at(m, "wave", f.global_position, 0, 0.8)
		["poseidon", "q"]:
			f.give("guard", 0.8, 0.5)
			Fx.quake(m, f.global_position, 14.0, Color(0.4, 0.75, 0.8)); Fx.wave(f, f.global_position, 14.0, "low", 1.4); Fx.geysers(m, f.global_position, 14.0, Color(0.45, 0.85, 0.9))
			m.shaken.emit(f.global_position, 1.0)
			Sfx.at(m, "quake", f.global_position, 4)
			for t in m.low(f.global_position, 14.0, 1.4, f.team):
				t.hurt(150.0, f, {"from": f.global_position})
				if t is Fighter:
					t.give("stun", 1.9); t.knock(Vector3.UP * 8.5)
		# ---- Achilles
		["achilles", "shift"]:
			f.dash(f.facing() * 27.0, 0.5); f.vars["ram"] = {"t": 0.52, "dmg": 50.0, "hit": [], "knock": 7.0, "stun": 0.9, "one": true}
			Fx.trail(f, 0.5, Color(1, 0.75, 0.4)); Sfx.at(m, "charge", f.global_position)
		["achilles", "e"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 85.0, "speed": 62.4, "rad": 0.2, "grav": 8.5, "crit": 1.5, "look": "spear", "life": 2.0, "info": {"push": dir * 8.0}})
			Sfx.at(m, "swing_big", f.global_position)
		["achilles", "q"]:
			f.give("invuln", 7.0); f.give("haste", 7.0, 0.3); f.give("fury", 7.0, 1.35); f.vars.ult_t = 7.0
			for n in ["slow", "sleep", "stun"]: f.drop(n)
		# ---- Atalanta
		["atalanta", "alt"]:
			for i in 5:
				Projectile.launch(f, f.muzzle(), dir.rotated(Vector3.UP, deg_to_rad(3.6 * (i - 2))), {"dmg": 30.0, "speed": 78.0, "rad": 0.12, "grav": 8.5, "crit": 1.5, "look": "arrow", "life": 1.2})
			Sfx.at(m, "arrow", f.global_position)
		["atalanta", "shift"]:
			f.velocity = go * 13.0 + Vector3.UP * 9.5
			Sfx.at(m, "jump", f.global_position)
		["atalanta", "e"]:
			var fn := func(at: Vector3):
				var dn := m.wall(at + Vector3.UP * 0.4, at + Vector3.DOWN * 12.0)
				if dn: at = dn.position
				Zone.make(f, at, 6.0, 1.9, 0.15, func(z: Zone):
					for t in m.foes(f.team):
						if z.inside(t) and not t in z.get_meta("had", []) and m.sees(z.global_position + Vector3.UP * 0.5, t.center()):
							t.give("lure", 1.2, 1.0, z); z.set_meta("had", z.get_meta("had", []) + [t]), [["dome", 6.0], ["thing", "shot_apple", 0.3, 1.5]])
				Sfx.at(m, "chime", at, 0, 1.5)
			Projectile.launch(f, f.muzzle(), (dir + Vector3.UP * 0.18).normalized(), {"dmg": 10.0, "speed": 28.6, "rad": 0.2, "grav": 30.4, "look": "apple", "on_land": fn})
		["atalanta", "q"]:
			f.give("hunt", 8.0); f.give("haste", 8.0, 0.25); f.give("fury", 8.0, 1.2); f.vars.ult_t = 8.0
		# ---- Pythia
		["pythia", "alt"]:
			var t := aimed(f, 26.0, 0.9, f.team)
			if t == null: t = f
			t.ward = maxf(t.ward, 90.0)
			for n in ["slow", "sleep"]: t.drop(n)
			f.stats.heal += 45.0; f.gain_faith(35.0)
			Fx.ring(m, t.global_position, 1.4, f.d.color); Fx.beam(m, f.muzzle(), t.chest(), f.d.color)
			Sfx.at(m, "ward", t.global_position)
		["pythia", "shift"]:
			var from := f.global_position
			var to := from + go * 8.0
			var w := m.wall(f.chest(), f.chest() + go * 8.6)
			if w: to = from + go * maxf(0.0, from.distance_to(Vector3(w.position.x, from.y, w.position.z)) - 0.8)
			var dn := m.wall(to + Vector3.UP * 1.6, to + Vector3.DOWN * 8.0)
			if dn: to = dn.position + Vector3.UP * 0.05
			Fx.burst(m, f.center(), f.d.color, 12, 3.0)
			f.global_position = to; f.reset_physics_interpolation()
			Fx.burst(m, f.center(), f.d.color, 12, 3.0); Sfx.at(m, "blink", to)
		["pythia", "e"]:
			var at := ground(f, 16.0)
			Zone.make(f, at, 4.2, 6.0, 0.25, func(z: Zone):
				for t in m.fighters:
					if not z.inside(t): continue
					if t.team == f.team: t.heal(9.0, f)
					else: t.give("slow", 0.4, 0.3), [["dome", 4.2], ["vapour", 4.2, f.d.color, 3.0]])
			Sfx.at(m, "ward", at, 0, 0.7)
		["pythia", "q"]:
			f.vars.ult_t = 5.0
			Fx.wave(f, f.global_position, 16.0)
			for t in m.friends(f.team):
				if t.global_position.distance_to(f.global_position) < 16.0: t.give("immortal", 5.0); t.heal(100.0, f)
		# ---- Polyphemus
		["polyphemus", "alt"]:
			Projectile.launch(f, f.muzzle() + Vector3.UP * 0.8, (dir + Vector3.UP * 0.16).normalized(), {"dmg": 90.0, "speed": 35.1, "rad": 0.5, "grav": 27.0, "splash": 3.4, "splash_dmg": 65.0, "look": "rock", "spin": 5.0, "life": 4.0, "boom": "quake", "info": {"knock": 6.0, "up": 4.0}})
			Sfx.at(m, "swing_big", f.global_position, 0, 0.8)
		["polyphemus", "shift"]:
			f.velocity = go * 11.0 + Vector3.UP * 8.5; f.vars["stomp"] = 0.15
			Sfx.at(m, "grunt", f.global_position)
		["polyphemus", "e"]:
			f.vars["feast"] = 2.0; Sfx.at(m, "sheep", f.global_position, 3)
		["polyphemus", "q"]:
			f.vars.ult_t = 8.0
			f.give("fury", 8.0, 1.6); f.give("haste", 8.0, 0.4); f.give("guard", 8.0, 0.4); f.heal(200.0, f); f.vars["tread"] = 0.6
			Sfx.at(m, "grunt", f.global_position, 5, 0.7)
		# ---- Medusa
		["medusa", "alt"]:
			var t := aimed_foe(f, 18.0, 0.92)
			if t == null: return false
			f.vars["gaze"] = {"who": t, "t": 0.0}
			t.give("slow", 1.2, 0.4); t.hurt(20.0, f)
			Sfx.at(m, "gaze", f.global_position)
		["medusa", "shift"]:
			f.give("haste", 1.6, 0.75); f.give("guard", 1.6, 0.4)
			Fx.trail(f, 1.5, Color(0.6, 0.8, 0.4)); Sfx.at(m, "slither", f.global_position)
		["medusa", "e"]:
			var n := Nest.new()
			for x in m.things.duplicate():
				if x is Nest and x.owner_ == f: x.gone()
			m.add_child(n); n.setup(f, ground(f, 9.0)); m.things.append(n); Net.track(n, "nest", [f, n.position])
			Sfx.at(m, "slither", f.global_position, 0, 1.3)
		["medusa", "q"]:
			Fx.wedge(f, 18.0, 60.0); Fx.gorgon(f, 18.0); Sfx.at(m, "gaze", f.global_position, 5, 0.7)
			for t in m.foes(f.team):
				var v: Vector3 = t.center() - f.head_pos()
				if v.length() > 18.0 or (f.cmd.aim_at - f.head_pos()).normalized().dot(v.normalized()) < 0.5 or not m.sees(f.head_pos(), t.head_pos()): continue
				if t.facing().dot((-v).normalized()) > 0.1: t.give("stone", 2.9); t.hurt(90.0, f); Fx.burst(m, t.center(), Color(0.72, 0.72, 0.68), 22, 3.5, 0.2)
				else: t.give("slow", 3.0, 0.5); t.hurt(45.0, f)
		# ---- Thelxi
		["siren", "alt"]:
			Fx.wave(f, f.global_position, 11.0); Sfx.at(m, "song", f.global_position, -2)
			for t in m.friends(f.team):
				if t.global_position.distance_to(f.global_position) < 11.0:
					t.heal(90.0, f); Fx.heal(m, t.center())
		["siren", "shift"]:
			f.dash(go * 22.0 + Vector3.UP * 0.5, 0.35)
			for t in m.friends(f.team):
				if t.global_position.distance_to(f.global_position) < 8.0: t.give("haste", 2.0, 0.3)
			Fx.trail(f, 0.5, f.d.color); Sfx.at(m, "wave", f.global_position, -4, 1.4)
		["siren", "e"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 5.0, "speed": 34.1, "rad": 0.4, "look": "lullaby", "spin": 2.0, "life": 0.90, "on_hit": func(t: Fighter, _p):
				t.give("sleep", 3.5, 3.5)
				Fx.text(m, t.head_pos(), "Asleep", Color(0.75, 0.65, 1))})
			Sfx.at(m, "pluck", f.global_position, 0, 0.5)
		["siren", "q"]:
			f.give("guard", 3.0, 0.5); f.vars.ult_t = 3.0; f.vars["song"] = 0.0; Fx.bubble(f, 16.0, 3.0)
			Sfx.at(m, "song", f.global_position, 6, 0.8)
		# ---- Hades
		["hades", "alt"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 30.0, "speed": 65.1, "rad": 0.35, "look": "chain", "life": 0.27, "on_hit": func(t: Fighter, _p):
				t.give("root", 1.6); f.vars["chain"] = {"who": t, "t": 1.6}
				Sfx.at(m, "chain", t.global_position)})
			Sfx.at(m, "chain", f.global_position, -4)
		["hades", "shift"]:
			f.give("hidden", 3.0); f.give("haste", 3.0, 0.35)
			for n in Fighter.HARM: f.drop(n)
			Fx.burst(m, f.center(), Color(0.3, 0.2, 0.4), 24, 3.0); Sfx.at(m, "blink", f.global_position, 0, 0.6)
		["hades", "e"]:
			var n := 0
			for t in m.foes(f.team):
				if t.global_position.distance_to(f.global_position) < 10.0:
					n += 1; Fx.beam(m, t.center(), f.center(), f.d.color, 0.1)
			f.ward = minf(400.0, f.ward + 75.0 + 60.0 * n)
			Fx.wave(f, f.global_position, 10.0); Fx.escort(f, "shade", mini(3 + n, 4), 12.0, true, 1.7); Sfx.at(m, "soul", f.global_position, 2, 0.6)
		["hades", "q"]:
			var h := Hound.new()
			m.add_child(h); h.setup(f); Net.track(h, "hound", [f, h.position, h.dir])
			Sfx.at(m, "cerberus", f.global_position, 6); m.shaken.emit(f.global_position, 0.6)
		# ---- Hyacinthus
		["hyacinthus", "alt"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 60.0, "speed": 62.0, "rad": 0.45, "look": "sun", "spin": 18.0, "life": 1.94, "pierce": true, "back": 0.35})
			Sfx.at(m, "discus", f.global_position, 0, 0.7)
		["hyacinthus", "shift"]:
			var d := (f.cmd.aim_at - f.head_pos()).normalized()
			if f.cmd.move.length() > 0.2 and f.cmd.move.y < 0.3: d = go
			d.y = clampf(d.y, -0.2, 0.75)
			f.dash(d.normalized() * 25.0 + Vector3.UP * 1.5, 0.32)
			Fx.trail(f, 0.4, Color(0.85, 0.95, 1)); Sfx.at(m, "wind", f.global_position)
		["hyacinthus", "e"]:
			var at := ground(f, 14.0)
			var z := Zone.make(f, at, 1.5, 25.0, 0.1, func(z: Zone):
				for t in m.foes(f.team):
					if z.inside(t):
						for t2 in m.near(z.global_position + Vector3.UP, 3.0, f.team):
							t2.hurt(55.0, f, {"from": z.global_position})
							if t2 is Fighter: t2.give("root", 1.1)
						Fx.petals(m, z.global_position + Vector3.UP * 0.6, f.d.color, 30); Sfx.at(m, "bloom", z.global_position)
						z.life = 0.0; return, [["dome", 1.5], ["flowers", 0.5, 4, f.d.color]])
			for x in m.get_children():
				if x is Zone and x != z and x.owner_ == f and x.has_meta("bulb"): x.queue_free()
			z.set_meta("bulb", true); Sfx.at(m, "thorn", at)
		["hyacinthus", "q"]:
			f.give("sun", 7.0); f.vars.ult_t = 7.0; f.give("fury", 7.0, 1.3); f.give("haste", 7.0, 0.2); Fx.ring(m, f.global_position, 5.0, Color(1, 0.85, 0.4))
			Sfx.at(m, "chime", f.global_position, 4, 0.6)
		# ---- Hun Batz
		["hun_batz", "alt"]:
			Fx.wedge(f, 8.0, 44.0); Sfx.at(m, "howl", f.global_position, 3)
			for t in m.near(f.head_pos(), 8.0, f.team):
				var v: Vector3 = t.center() - f.head_pos()
				if v.length() > 1.6 and (f.cmd.aim_at - f.head_pos()).normalized().dot(v.normalized()) < 0.72: continue
				t.hurt(40.0, f)
				if t is Fighter:
					t.knock(v.normalized() * Vector3(1, 0, 1) * 13.0 + Vector3.UP * 3.0); t.give("stun", 0.55)
		["hun_batz", "shift"]:
			var eye := f.head_pos()
			var end := eye + (f.cmd.aim_at - eye).normalized() * 20.0
			var w := m.wall(eye, end)
			if w: end = w.position + w.normal * 0.7
			var v := end - f.center()
			if v.length() < 3.0: return false
			var secs := clampf(v.length() / 30.0, 0.12, 0.7)
			f.dash(v / secs, secs); f.vars["air"] = 3
			Fx.beam(m, f.muzzle(), end, Color(0.35, 0.6, 0.3), 0.06, secs); Sfx.at(m, "vine", f.global_position)
		["hun_batz", "e"]:
			var splat := func(at: Vector3):
				Fx.splat(m, at, 3.6, Color(0.10, 0.09, 0.17)); Sfx.at(m, "splash", at, 0, 0.7)
				for t in m.near(at + Vector3.UP * 0.2, 3.6, f.team):
					t.hurt(25.0, f, {"from": at})
					if t is Fighter: t.give("ink", 4.0)
			Projectile.launch(f, f.muzzle(), (dir + Vector3.UP * 0.1).normalized(), {"dmg": 0.0, "speed": 33.8, "rad": 0.3, "grav": 23.7, "look": "ink", "on_land": splat, "spin": 6.0})
		["hun_batz", "q"]:
			f.vars.ult_t = 1.7; f.vars["troupe"] = 0.0; f.give("guard", 1.7, 0.3)
			Sfx.at(m, "howl", f.global_position, 6, 1.3)
		# ---- Camazotz
		["camazotz", "alt"]:
			f.dash((f.cmd.aim_at - f.head_pos()).normalized() * 27.0, 0.42); f.vars["ram"] = {"t": 0.46, "dmg": 50.0, "hit": [], "knock": 3.0, "stun": 0.0, "one": true, "drink": true}
			Fx.trail(f, 0.45, f.d.color); Sfx.at(m, "swing_big", f.global_position, 0, 1.4)
		["camazotz", "shift"]:
			f.velocity = go * 7.0 + Vector3.UP * 13.0; f.vars["climb"] = f.stamina(); f.grounded = false
			Fx.ring(m, f.global_position, 2.0, f.d.color); Sfx.at(m, "wave", f.global_position, -4, 1.6)
		["camazotz", "e"]:
			Fx.wedge(f, 14.0, 37.0); Sfx.at(m, "howl", f.global_position, 2, 2.1)
			f.give("hunt", 4.0)
			for t in m.near(f.head_pos(), 14.0, f.team):
				var v: Vector3 = t.center() - f.head_pos()
				if v.length() > 1.6 and (f.cmd.aim_at - f.head_pos()).normalized().dot(v.normalized()) < 0.8: continue
				t.hurt(35.0, f)
				if t is Fighter: t.give("slow", 2.2, 0.35)
		["camazotz", "q"]:
			f.vars.ult_t = 6.0; f.vars["bats"] = 0.0; Fx.bubble(f, 8.5, 6.0); f.give("guard", 6.0, 0.25)
			Sfx.at(m, "howl", f.global_position, 6, 1.7)
		# ---- Persephone
		["persephone", "shift"]:
			if f.vars.has("seed"):
				var z = f.vars.seed
				f.vars.erase("seed")
				if not is_instance_valid(z): return false
				Fx.petals(m, f.center(), f.d.color, 20)
				f.global_position = z.global_position + Vector3.UP * 0.05; f.velocity = Vector3.ZERO; f.dash_t = -1.0
				f.reset_physics_interpolation(); f.heal(60.0, f); f.drop("root"); f.drop("slow")
				Fx.petals(m, f.center(), Color(0.7, 0.15, 0.3), 20); Sfx.at(m, "blink", f.global_position)
				z.queue_free()
				return true
			f.vars["seed"] = Zone.make(f, f.global_position, 0.6, 8.0, 8.0, func(_z: Zone): pass, [["flat", 0.7], ["thing", "left_seed", 0.05, 0.7]])
			Sfx.at(m, "chime", f.global_position, -6, 0.7)
			f.cds.shift = 0.6   # a short pause before she may return; the full wait starts then
			return false
		["persephone", "e"]:
			var at := ground(f, 18.0)
			Fx.quake(m, at, 4.0, Color(0.5, 0.7, 0.35)); Sfx.at(m, "roots", at)
			Zone.make(f, at, 4.0, 1.4, 0.35, func(z: Zone):
				if z.has_meta("hit"): return
				z.set_meta("hit", true)
				for t in m.foes(f.team):
					if z.inside(t): t.hurt(60.0, f, {"from": at}); t.give("root", 1.7), [["low", 4.0, 1.1], ["thorns", 4.0]])
		["persephone", "q"]:
			Fx.petals(m, f.center(), f.d.color, 90, 9.0); Fx.wave(f, f.global_position, 20.0); Fx.meadow(m, f.global_position, 20.0, f.d.color); Fx.spring(m, f.footing, 20.0, f.d.color); Sfx.at(m, "spring", f.global_position, 5)
			for t: Fighter in m.fighters:
				if t.team != f.team: continue
				if t.alive:
					if t.global_position.distance_to(f.global_position) < 20.0: t.heal(200.0, f); t.give("guard", 3.0, 0.25)
				elif t.footing.distance_to(f.global_position) < 20.0 and t.time_dead < 12.0:
					t.revive(t.footing + Vector3.UP * 0.1, t.cmd.yaw); t.hp = t.max_hp * 0.8; t.give("guard", 1.5, 0.7)
					f.stats.heal += t.hp; m.risen.emit(f, t, Match.cause); Fx.petals(m, t.center(), f.d.color, 40)
		# ---- Ah Puch
		["ah_puch", "alt"]:
			var t := aimed(f, 30.0, 0.88, f.team)
			if t == null:
				var low := 1.0
				for x in m.friends(f.team):
					if x.hp / x.max_hp < low and x.global_position.distance_to(f.global_position) < 25.0: low = x.hp / x.max_hp; t = x
			if t == null: return false
			var o := Owl.new()
			m.add_child(o); o.setup(f, t); Net.track(o, "owl", [f, t, 100.0, "owl"]); Sfx.at(m, "owl", f.global_position, -2)
		["ah_puch", "shift"]:
			f.give("guard", 1.2, 0.85); f.give("haste", 1.2, 0.45); f.drop("root"); f.drop("slow"); f.vars["dance"] = 1.2
			Fx.whirl(f, "bones", 1.2); Sfx.at(m, "bells", f.global_position)
		["ah_puch", "e"]:
			var n := 0
			for t in m.foes(f.team):
				if t.has("rot") and t.center().distance_to(f.center()) < 30.0 and m.sees(f.head_pos(), t.center()):
					n += 1; t.drop("rot"); t.hurt(55.0, f); Fx.burst(m, t.center(), Color(0.6, 0.8, 0.3), 24, 5.0); Fx.beam(m, t.center(), f.center(), f.d.color, 0.1)
			if n == 0: return false
			feast(f, 45.0 * n); Sfx.at(m, "rot", f.global_position, 3, 0.6)
		["ah_puch", "q"]:
			var at := ground(f, 20.0)
			Fx.quake(m, at, 8.0, Color(0.45, 0.6, 0.3)); Sfx.at(m, "bells", at, 5, 0.5); m.shaken.emit(at, 0.6)
			Zone.make(f, at, 8.0, 6.0, 0.25, func(z: Zone):
				for t in m.fighters:
					if not z.inside(t): continue
					if t.team == f.team: t.heal(17.0, f)
					else: t.give("wither", 0.5); t.hurt(15.0, f, {"from": z.global_position}), [["dome", 8.0], ["lava", 8.0, Color(0.5, 0.9, 0.4)], ["vapour", 8.0, Color(0.45, 0.6, 0.3), 4.0]])
	return true

# ---------------------------------------------------------------- things that go on
static func tick(f: Fighter, dt: float) -> void:
	var v := f.vars
	var m := f.match_
	if v.has("jab"):
		v.jab -= dt
		if v.jab <= 0.0:
			v.erase("jab")
			if f.can_act(): _jab(f)
	if v.ult_t > 0.0: v.ult_t -= dt
	if v.has("swing"):
		v.swing -= dt
		if v.swing <= 0.0:
			v.erase("swing"); Match.cause = f.hero + "_fire"
			if f.can_act(): _strike(f)
	if v.has("ram"):
		var r: Dictionary = v.ram
		r.t -= dt
		if not r.has("by"): r["by"] = f.hero + "_" + v.get("cast", "shift")
		Match.cause = r.by
		for t in m.near(f.center() + f.dash_v.normalized() * 0.6, 1.3, f.team, false):
			if t in r.hit: continue
			r.hit.append(t)
			var bit: float = t.hurt(r.dmg, f, {"from": f.global_position})
			if r.has("drink"): f.heal(bit, f); Fx.burst(m, t.center(), Color(0.9, 0.15, 0.2), 14, 4.0)
			if t is Fighter:
				var away: Vector3 = (t.global_position - f.global_position) * Vector3(1, 0, 1)
				t.knock(away.normalized() * r.knock + Vector3.UP * r.get("up", 3.5))
				if r.stun > 0.0: t.give("stun", r.stun)
				if r.has("one"): f.dash_t = 0.0; r.t = 0.0
			Sfx.at(m, "hit_big", f.global_position)
		if r.t <= 0.0 or f.dash_t <= 0.0: v.erase("ram")
	if f.has("rot"):   # Ah Puch's curse eats at them and feeds his friends
		var by = f.st.rot[2]
		v["rot"] = v.get("rot", 0.0) + dt
		if v.rot >= 0.5 and is_instance_valid(by):
			v.rot = 0.0; Match.cause = "ah_puch_fire"; feast(by, f.hurt(7.0, by, {"from": f.global_position, "quiet": true}) * 0.8)
	if f.has("burn"):   # set alight by Xiuhtecuhtli
		var by = f.st.burn[2]
		v["burn"] = v.get("burn", 0.0) + dt
		if v.burn >= 0.5:
			v.burn = 0.0
			if is_instance_valid(by): Match.cause = "xiuhtecuhtli_fire"; f.hurt(6.0, by, {"from": f.global_position, "quiet": true}); Fx.lick(f)
	Match.cause = f.hero + "_q"
	if f.hero in MoreKits.WHO: MoreKits.tick(f, dt); return
	match f.hero:
		"poseidon":
			if v.has("tow"):
				v.tow.t -= dt
				if v.tow.t <= 0.0 or not is_instance_valid(v.tow.who) or not v.tow.who.alive: v.erase("tow")
				else: Fx.stream(f, v.tow.who, "tide")
		"hades":
			if v.has("chain"):
				var t = v.chain.who; Match.cause = "hades_alt"
				v.chain.t -= dt
				if v.chain.t <= 0.0 or not is_instance_valid(t) or not t.alive or t.global_position.distance_to(f.global_position) > 20.0: v.erase("chain"); return
				Fx.stream(f, t, "chain"); f.heal(t.hurt(28.0 * dt, f, {"quiet": true}) * 1.5, f)
		"hun_batz":
			if v.ult_t > 0.0 and f.alive:
				v.troupe -= dt
				if v.troupe <= 0.0:
					v.troupe = 0.21
					var d := (f.facing() + f.right() * m.rng.randf_range(-0.9, 0.9) + Vector3.UP * m.rng.randf_range(0.3, 0.9)).normalized()
					Projectile.launch(f, f.muzzle() + Vector3.UP * 0.4, d, {"dmg": 48.0, "speed": 19.0, "rad": 0.4, "look": "monkey", "homing": 7.0, "seek": -1.0, "life": 4.0, "bounce": 4, "even": true})
					Sfx.at(m, "chisel", f.global_position, -4, 0.7)
		"camazotz":
			if v.ult_t > 0.0 and f.alive:
				v.climb = f.stamina(); v.bats -= dt
				if v.bats <= 0.0:
					v.bats = 0.25
					Fx.burst(m, f.center(), Color(0.22, 0.13, 0.2), 16, 11.0, 0.2); Sfx.at(m, "swing", f.global_position, -8, 1.7)
					for t in m.near(f.center(), 8.5, f.team): f.heal(t.hurt(32.0, f, {"from": f.global_position}) * 0.35, f)
		"persephone":
			if v.has("seed") and not is_instance_valid(v.seed):
				v.erase("seed"); f.cds.shift = f.d.shift.cd
			var was: bool = v.has("bloom")
			var t: Fighter = null
			if f.cmd.alt and f.can_act() and m.state in [Match.PLAY, Match.READY]:
				if was and is_instance_valid(v.bloom) and v.bloom.alive and v.bloom.center().distance_to(f.center()) < 19.0 and m.sees(f.head_pos(), v.bloom.center()): t = v.bloom
				else: t = aimed(f, 17.0, 0.9, f.team)
			if t:
				v["bloom"] = t; t.heal(90.0 * dt, f); t.give("guard", 0.25, 0.15); f.heal(30.0 * dt, f)
				Fx.stream(f, t, "bloom")
				if not was: Sfx.at(m, "bloom", f.global_position, -8)
			elif was: v.erase("bloom")
		"ah_puch":
			if v.has("dance"):
				v.dance -= dt; f.body.dance = 0.1
				if v.dance <= 0.0: v.erase("dance")
		"achilles": guarding(f, dt)
		"zeus":
			if v.ult_t > 0.0 and f.can_act():
				v.bolt -= dt
				if v.bolt <= 0.0:
					v.bolt = 0.33
					var at := ground(f, 40.0)
					Fx.strike(m, at, 3.6); Sfx.at(m, "thunder", at, 0); m.shaken.emit(at, 0.35)
					m.blast(at + Vector3.UP * 0.6, 3.6, 74.0, f, {}, 0.6)
		"polyphemus":
			if v.ult_t > 0.0 and v.has("tread"):   # in his rage every other step shakes the ground
				v.tread -= dt
				if v.tread <= 0.0 and f.grounded:
					v.tread = 0.8; Fx.quake(m, f.global_position, 5.0, Color(0.8, 0.5, 0.35)); Fx.wave(f, f.global_position, 5.0, "low", 1.4); m.shaken.emit(f.global_position, 0.45); Sfx.at(m, "quake", f.global_position, -4, 1.2)
					for t in m.low(f.global_position, 5.0, 1.4, f.team): t.hurt(28.0, f, {"from": f.global_position})
			if v.has("stomp"):
				v.stomp -= dt
				if v.stomp <= 0.0 and f.grounded:
					v.erase("stomp"); Match.cause = "polyphemus_shift"
					Fx.quake(m, f.global_position, 5.5, Color(0.8, 0.7, 0.5)); Fx.wave(f, f.global_position, 5.5, "low", 1.4); m.shaken.emit(f.global_position, 0.5)
					Sfx.at(m, "quake", f.global_position)
					for t in m.low(f.global_position, 5.5, 1.4, f.team):
						t.hurt(50.0, f, {"from": f.global_position})
						if t is Fighter: t.give("slow", 2.0, 0.45); t.knock(Vector3.UP * 4.0)
			if v.has("feast"):
				v.feast -= dt; f.heal(110.0 * dt, f)
				if v.feast <= 0.0: v.erase("feast")
		"medusa":
			if v.has("gaze"):
				var t = v.gaze.who
				if not is_instance_valid(t) or not t.alive: v.erase("gaze"); return
				v.gaze.t += dt
				var look := (f.cmd.aim_at - f.head_pos()).normalized().dot((t.center() - f.head_pos()).normalized())
				if look < 0.94 or not m.sees(f.head_pos(), t.head_pos()): v.erase("gaze"); return
				Fx.stream(f, t, "gaze")
				if v.gaze.t >= 1.0:
					t.give("stone", 1.1); v.erase("gaze"); Sfx.at(m, "stone", t.global_position)
		"siren":
			if v.ult_t > 0.0 and f.alive:
				v.song -= dt
				if v.song <= 0.0:
					v.song = 0.5
					for t in m.foes(f.team):
						if t.global_position.distance_to(f.global_position) < 16.0 and m.sees(f.head_pos(), t.head_pos()): t.give("charm", 0.9, 1.0, f); t.hurt(17.0, f)

static func guarding(f: Fighter, dt: float) -> void:   # a shield held up with the second ability
	var v := f.vars; var most: float = f.d.alt.block
	v["broken"] = maxf(0.0, v.get("broken", 0.0) - dt)
	v["mend"] = maxf(0.0, v.get("mend", 0.0) - dt)
	var was: bool = v.blocking
	v.blocking = f.cmd.alt and f.can_act() and v.broken <= 0.0 and v.shield > 0.0 and f.dash_t <= 0.0
	if v.blocking != was: Fx.shield(f, v.blocking)
	if not v.blocking and v.mend <= 0.0: v.shield = minf(most, v.shield + dt * 60.0)
