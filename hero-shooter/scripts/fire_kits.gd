class_name FireKits
## The lord of fire: Xiuhtecuhtli. Called from more_kits.gd. Numbers of the primary are in heroes.gd.
const WHO := ["xiuhtecuhtli"]
const TURQUOISE := Color(0.25, 0.9, 0.85)
const GOLDEN := Color(1.0, 0.62, 0.25)
const HEARTH := 5.0              # how wide the hearth is
const DARK := 1.3                # seconds between the last fire of the old years and the first of the new
const NEW := 11.0                # how far the new fire reaches
const COILS := 4.4               # how near you have to be for the circling serpents to burn you
const MASK := 14.0               # seconds until the mask can come down again

static func burn(t, f: Fighter, secs := 2.5) -> void:   # goes on hurting for a while, see Kits.tick
	if t is Fighter and t.team != f.team: t.give("burn", secs, 1.0, f)

static func fire(f: Fighter) -> void:   # as long as it is held: everyone in the flame, not only the first
	var w: Dictionary = f.d.fire; var m := f.match_
	if not f.cmd.fire or f.fire_cd > 0.0 or f.vars.has("dark") or not f.use_ammo(): return
	f.fire_cd = w.rate; f.body.pour = 0.2
	var eye := f.head_pos(); var look := (f.cmd.aim_at - eye).normalized(); var hit := m.wall(eye, eye + look * w.jet, 1 | Arena.DOOR | Match.barrier_bit(1 - f.team))
	Fx.jet(f, eye.distance_to(hit.position) if hit else float(w.jet))
	if not f.vars.has("roar") or f.time - f.vars.roar > 0.28: f.vars["roar"] = f.time; Sfx.at(m, "fire", f.global_position, -7, 1.0)
	if hit and hit.collider is Barrier: hit.collider.hurt(w.dmg, f)
	for t in MoreKits.in_front(f, w.jet, w.wide):
		if m.wall(eye, t.center(), Match.barrier_bit(1 - f.team)): continue
		t.hurt(w.dmg, f, {"from": f.global_position}); burn(t, f)

static func cast(f: Fighter, slot: String) -> bool:
	var m := f.match_; var here := f.global_position; var dir := f.aim_dir()
	var go := (f.move_dir() if f.move_dir().length() > 0.2 else f.facing()).normalized()
	match slot:
		"alt":
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 55.0, "speed": 26.0, "rad": 0.5, "look": "coatl", "life": 2.2, "homing": 6.5, "splash": 2.6, "splash_dmg": 30.0, "boom": "splash", "on_pass": func(t): burn(t, f, 3.0)})
			Sfx.at(m, "slither", here, 2, 0.9); Sfx.at(m, "fire", here, 0, 1.4)
		"shift":
			f.dash(go * 19.0, 0.5); f.drop("slow"); f.drop("root"); f.vars["coals"] = [0.55, 0.0]; Fx.trail(f, 0.5, GOLDEN); Sfx.at(m, "charge", here, 0, 0.8)
		"e":
			Sfx.at(m, "stone", here, 2, 0.8); Sfx.at(m, "fire", here, 1, 0.7)
			Zone.make(f, m.arena.floor_at(here + Vector3.UP * 0.2), HEARTH, 6.0, 0.25, func(z: Zone):
				for t in m.friends(f.team): if z.inside(t): t.heal(9.0, f); t.give("guard", 0.4, 0.3)
				for t in z.caught(f.team): t.hurt(8.0, f, {"from": z.global_position}); burn(t, f, 1.0), [["dome", HEARTH], ["thing", "left_hearth", 0.0], ["blaze", TURQUOISE, 1.5]])
		"q":
			f.vars.ult_t = DARK + 6.0; f.vars["dark"] = DARK; f.vars["coils"] = 0.0; f.give("guard", DARK, 0.6)
			Fx.darken(f, NEW, DARK); Sfx.at(m, "wind", here, 4, 0.5)
	return true

static func tick(f: Fighter, dt: float) -> void:
	var v := f.vars; var m := f.match_; var here := f.global_position
	if v.has("coals"):
		v.coals[0] -= dt; v.coals[1] -= dt
		if v.coals[1] <= 0.0 and f.grounded:
			v.coals[1] = 0.11; Match.cause = "xiuhtecuhtli_shift"
			Zone.make(f, m.arena.floor_at(here + Vector3.UP * 0.3), 1.25, 4.0, 0.25, func(z: Zone):
				for t in z.caught(f.team):
					if z.owner_.vars.get("singed", {}).get(t, -1.0) > f.time - 0.24: continue   # standing on two coals burns no more than on one
					var s: Dictionary = f.vars.get("singed", {}); s[t] = f.time; f.vars["singed"] = s
					t.hurt(11.0, f, {"from": z.global_position}); burn(t, f, 1.0), [["low", 1.25, 1.2], ["lava", 1.2, GOLDEN]])
		if v.coals[0] <= 0.0: v.erase("coals")
	Match.cause = "xiuhtecuhtli_q"
	if v.has("dark"):
		v.dark -= dt
		if v.dark <= 0.0: v.erase("dark"); _new_fire(f)
	elif v.ult_t > 0.0:
		v["coils"] = v.get("coils", 0.0) - dt
		if v.coils <= 0.0:
			v.coils = 0.5
			for t in m.near(f.center(), COILS, f.team): t.hurt(26.0, f, {"from": here}); burn(t, f, 1.5)
	if f.hp < f.max_hp * 0.5 and f.time > v.get("mask", 0.0):
		v["mask"] = f.time + MASK; f.ward = maxf(f.ward, 125.0)
		for s in ["slow", "root", "wither", "ink", "rot", "burn"]: f.drop(s)
		Fx.bubble(f, 1.5, 0.8); Fx.burst(m, f.center(), TURQUOISE, 24, 4.0); Sfx.at(m, "ward", here, 1, 0.8)

static func _new_fire(f: Fighter) -> void:
	var m := f.match_; var at := f.global_position
	Fx.geysers(m, at, NEW, GOLDEN); Fx.wave(f, at, NEW); Fx.quake(m, at, 7.0, TURQUOISE); Fx.boom(m, f.center(), 6.0, TURQUOISE)
	Sfx.at(m, "ult_boom", at, 6, 0.9); Sfx.at(m, "fire", at, 6, 0.6); m.shaken.emit(at, 1.0)
	for t in m.near(f.center(), NEW, f.team):
		t.hurt(120.0, f, {"from": at}); burn(t, f, 4.0)
		if t is Fighter: t.knock(((t.global_position - at) * Vector3(1, 0, 1)).normalized() * 12.0 + Vector3.UP * 6.0)
	for t in MoreKits.around(f, NEW): t.heal(200.0, f); Fx.heal(m, t.center())
