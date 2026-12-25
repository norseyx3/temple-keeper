class_name Projectile
extends Node3D
## Anything thrown. o holds: dmg, heal, speed, rad, splash, grav, life, homing, crit, look, on_hit, info, pierce_friends
var o: Dictionary
var f: Fighter
var team := 0
var vel := Vector3.ZERO
var life := 2.0
var home: Fighter = null
var spin: Node3D
var tail: Node3D; var gone_by := 0.0   # the light behind it, never longer than the way it has come
var struck: Array = []
var back := false
var seen_only := false
var told := 0
var cause := ""
static var view: Hands           # the arms on this screen: my own shots leave from them
var small := 0.22; var off := Vector3.ZERO; var flown := 0.0; var full := Vector3.ONE   # how far the picture still is from the true path

func _emerge(dt: float) -> void:   # drawn from the weapon's tip and small, then it joins its true path and size within a few metres. What it hits is not touched
	if off == Vector3.ZERO: return
	flown += vel.length() * dt; var k := clampf(1.0 - flown / 10.0, 0.0, 1.0); k *= k
	spin.position = global_basis.inverse() * (off * k); spin.scale = full * lerpf(small, 1.0, clampf(flown / 8.0, 0.0, 1.0))
	if k <= 0.0 and flown > 8.0: off = Vector3.ZERO; spin.position = Vector3.ZERO; spin.scale = full

const WEAPONS := ["hammer", "sun"]   # what leaves the hand empty until it is back
func _mine() -> void:
	if not Fx.off and is_instance_valid(view) and view.f == f and view.brood: view.bite()
	var own_weapon: bool = o.has("back") and o.get("look", "") in WEAPONS
	if own_weapon and is_instance_valid(f) and f.body: f.body.away = self
	if not Fx.off and Fx.CAST.has(o.get("look", "bolt")):   # a blink of light where it leaves the staff
		var own := is_instance_valid(view) and view.f == f and view.is_visible_in_tree()
		if own:   # what is thrown leaves the hand, everything else leaves the end of the weapon
			var threw: bool = f.d.model in Hands.THROWN; var held := is_instance_valid(view.held)
			Fx.blink(view.arm.r if threw and held else view.held if held else view, view.held.global_position if threw and held else view.tip(), Fx.CAST[o.get("look", "bolt")], 0.5)
		elif not f.body.own: Fx.blink(f.match_, f.body.tip() if f.body.staff > 0.0 else global_position, Fx.CAST[o.get("look", "bolt")], 0.95)
	if Fx.off or not is_instance_valid(view) or view.f != f or not view.is_visible_in_tree(): return
	full = spin.scale; off = view.tip() - global_position; _emerge(0.0)
	if own_weapon: view.away = self
	if o.has("back") or f.d.model in Hands.THROWN: small = 0.55 if o.get("look", "bolt") != "bolt" else 0.2; _emerge(0.0)   # a thunderbolt is as long as you are: full size at arm's length it would hide everything

static func launch(who: Fighter, from: Vector3, dir: Vector3, opts: Dictionary) -> Projectile:
	var p := Projectile.new()
	p.o = opts; p.f = who; p.team = who.team; p.cause = Match.cause
	p.vel = dir * opts.speed
	p.life = opts.get("life", 2.0)
	# do not let the muzzle poke through a wall
	var w := {} if opts.get("free", false) else who.match_.wall(who.chest(), from, 1 | Arena.DOOR | Match.barrier_bit(1 - who.team))
	if w: from = w.position + w.normal * 0.05
	p.position = from
	p.spin = Fx.shot(opts.get("look", "bolt"))
	p.add_child(p.spin); Fx.side_shot(p.spin, who); p.tail = Fx.comet(p.spin, opts, who)
	who.match_.add_child(p)
	if vel_ok(dir): p.look_at(from + dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT)
	p._mine(); p.reset_physics_interpolation()
	var bare := {}
	for k in ["look", "grav", "life", "spin", "roll"]: if opts.has(k): bare[k] = opts[k]
	Net.track(p, "shot", [who, from, p.vel, bare])
	return p

static func ghost(m: Match, who: Fighter, from: Vector3, v: Vector3, opts: Dictionary) -> Projectile:   # on a guest's screen: flies, but hurts nobody
	var p := Projectile.new()
	p.o = opts; p.f = who; p.team = who.team; p.vel = v; p.life = opts.get("life", 2.0) + 0.5; p.seen_only = true
	p.position = from; p.spin = Fx.shot(opts.get("look", "bolt")); p.add_child(p.spin); Fx.side_shot(p.spin, who); p.tail = Fx.comet(p.spin, opts, who); m.add_child(p)
	if vel_ok(v): p.look_at(from + v, Vector3.UP if absf(v.normalized().y) < 0.98 else Vector3.RIGHT)
	p._mine(); p.reset_physics_interpolation()
	return p

static func vel_ok(v: Vector3) -> bool: return v.length_squared() > 0.01

func _process(_dt: float) -> void:   # what passes right by an eye is drawn smaller: a flower as wide as the screen hides the fight
	if Fx.off or spin == null or off != Vector3.ZERO and small > 0.5: return
	var eye := get_viewport().get_camera_3d(); if eye == null: return
	var near := clampf((eye.global_position.distance_to(spin.global_position) - 0.4) / 5.0, 0.16, 1.0)
	if off == Vector3.ZERO: spin.scale = (full if full != Vector3.ONE else _whole()) * near
	else: spin.scale = full * minf(near, lerpf(small, 1.0, clampf(flown / 8.0, 0.0, 1.0)))
var whole := Vector3.ZERO
func _whole() -> Vector3:
	if whole == Vector3.ZERO: whole = spin.scale
	return whole

func _physics_process(dt: float) -> void:
	_emerge(dt)
	if tail: gone_by += vel.length() * dt; tail.scale.z = minf(gone_by, tail.get_meta("long"))
	life -= dt; Match.cause = cause
	if seen_only:
		if life <= 0.0 or not is_instance_valid(f): queue_free(); return
		vel.y -= o.get("grav", 0.0) * dt
		var on := global_position + vel * dt
		if visible and not o.get("ghost", false) and f.match_.wall(global_position, on): visible = false
		if not visible: return
		global_position = _rolled(on)
		if vel_ok(vel): look_at(on + vel, Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT)
		spin.rotation.z += dt * o.get("spin", 0.0); return
	if life <= 0.0 or not is_instance_valid(f):
		if o.has("on_end") and is_instance_valid(f): o.on_end.call(global_position)
		if o.get("splash_at_end", false) and is_instance_valid(f): _burst(global_position)
		queue_free(); return
	vel.y -= o.get("grav", 0.0) * dt
	if o.has("back"):
		if not back:
			o.back -= dt
			if o.back <= 0.0: turn()
		else:
			vel = (f.chest() - global_position).normalized() * o.speed
			if global_position.distance_to(f.chest()) < 1.2: queue_free(); return
	if o.has("homing"): _home(dt)
	if o.has("homing") or back:
		told += 1
		if told % 5 == 0: Net.bend(self, vel)
	var to := global_position + vel * dt
	if o.get("ghost", false):   # goes through walls and touches everyone once
		for t: Fighter in f.match_.fighters:
			if t == f or not t.alive or t in struck or t.center().distance_to(to) > o.rad + t.d.r: continue
			struck.append(t); Match.cause = cause
			if t.team == team: t.heal(o.heal, f); Fx.heal(f.match_, t.center())
			else: t.hurt(o.dmg, f, {"from": f.global_position})
			if o.has("on_pass"): o.on_pass.call(t)
		global_position = to; look_at(to + vel, Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT); return
	var hit := f.match_.trace(global_position, to, o.rad, team, "any" if o.has("heal") else "foe", f)
	if hit:
		var t = hit.target
		if t == null and o.get("bounce", 0) > 0 and not hit.wall is Barrier:   # a discus rings off the stone
			o.bounce -= 1
			vel = vel.bounce(hit.normal); global_position = hit.pos + hit.normal * 0.05; Net.bend(self, vel)
			if not o.get("even", false): o.dmg *= 1.4
			Sfx.at(f.match_, "clang", hit.pos, -14, 1.5)
			return
		if o.get("pierce", false):
			if t:
				if not t in struck:
					struck.append(t)
					if t is Fighter and t.team == team: t.heal(o.heal, f); Fx.heal(f.match_, t.center())
					else: t.hurt(o.dmg, f, {"from": f.global_position}); Fx.spark(f.match_, hit.pos, Color(1, 0.85, 0.4))
					if o.has("on_pass"): o.on_pass.call(t)
				global_position = _rolled(to); return
			if back: global_position = to; return
			if o.has("back"): turn(); global_position = hit.pos + hit.normal * 0.2; return
		global_position = hit.pos
		if t is Fighter and t.team == team:
			if t.hp < t.max_hp:
				t.heal(o.heal, f)
				Fx.heal(f.match_, t.center())
				Sfx.at(f.match_, "heal", t.global_position, -8)
				queue_free(); return
			global_position = to   # a healthy friend: fly on
			return
		if t:
			var crit: bool = hit.crit and o.has("crit")
			var i: Dictionary = o.get("info", {}).duplicate()
			i["crit"] = crit; i["from"] = f.global_position
			var real: float = t.hurt(o.get("dmg", 0.0) * (Heroes.crit(o.crit, t) if crit else 1.0), f, i)
			if o.has("on_hurt") and real > 0.0: o.on_hurt.call(real)
			if o.has("on_hit") and t is Fighter: o.on_hit.call(t, self)
		elif hit.wall is Barrier:
			hit.wall.hurt(o.get("dmg", 0.0), f)
			if o.has("on_block"): o.on_block.call(hit.pos)
		if o.has("on_land"): o.on_land.call(hit.pos)
		if o.has("splash"): _burst(hit.pos + hit.normal * 0.15, t)
		else:
			Fx.spark(f.match_, hit.pos, Fx.LOOK_COL.get(o.get("look", ""), Color.WHITE))
			if t == null: Sfx.at(f.match_, "land", hit.pos, -9, 1.5)   # you hear a miss strike the wall
		queue_free(); return
	global_position = _rolled(to)
	if vel_ok(vel): look_at(to + vel, Vector3.UP if absf(vel.normalized().y) < 0.98 else Vector3.RIGHT)
	spin.rotation.z += dt * o.get("spin", 0.0)

func _rolled(at: Vector3) -> Vector3:   # some things run along the ground
	if o.has("roll"):
		var g := f.match_.wall(at + Vector3.UP * 0.6, at + Vector3.DOWN * 3.0)
		if g: at.y = lerpf(at.y, g.position.y + o.roll, 0.4)
	return at

func turn() -> void:
	back = true; struck.clear()

func _burst(at: Vector3, direct = null) -> void:
	var i: Dictionary = o.get("info", {})
	f.match_.blast(at, o.splash, o.get("splash_dmg", o.get("dmg", 0.0) * 0.5), f, i, 0.4, direct)
	Fx.boom(f.match_, at, o.splash, Fx.LOOK_COL.get(o.get("look", ""), Color.WHITE))
	if o.has("boom"): Sfx.at(f.match_, o.boom, at)

func _home(dt: float) -> void:
	if not (is_instance_valid(home) and home.alive):
		home = null
		var best: float = o.get("seek", 0.93)
		for t in f.match_.fighters:
			if t == f or not t.alive or (t.team == team and (not o.has("heal") or t.hp >= t.max_hp - 1.0)): continue
			var v: Vector3 = t.chest() - global_position
			if v.length() > 22.0: continue
			var k := v.normalized().dot(vel.normalized())
			if k > best and f.match_.sees(global_position, t.chest()): best = k; home = t
	if home:
		var want := (home.chest() - global_position).normalized()
		vel = vel.normalized().slerp(want, minf(1.0, dt * o.homing)).normalized() * vel.length() if vel.normalized().dot(want) > -0.9 else vel
