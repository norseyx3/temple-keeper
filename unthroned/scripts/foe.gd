class_name Foe
extends Body
## One enemy. Every blow is announced by a red patch on the floor that fills up; when it's full, it lands.

var game: Node
var kind := "raider"
var info: Dictionary
var state := "rise"        # rise, chase, warn, charge, rest
var t := 0.9
var target: Body
var warn: Node3D
var warn_line := false
var warn_time := 1.0
var move_kind := ""        # which attack is being wound up
var spot := Vector3.ZERO
var dir := Vector3.FORWARD
var _charged := {}
var _left := 0.0           # charge distance still to run
var _raged := false
var _strafe := 1.0

func setup(k: String, g: Node, chamber: int) -> void:
	kind = k
	game = g
	info = Tune.FOES[k].duplicate()
	if k != "minotaur":
		info["damage"] *= 1.0 + Tune.FOE_DAMAGE_PER_CHAMBER * chamber
	max_hp = info["hp"] * (1.0 if k == "minotaur" else 1.0 + Tune.FOE_HP_PER_CHAMBER * chamber)
	hp = max_hp
	var s: Array = info["size"]
	build(info["color"], s[0], s[1])
	var top: float = s[1]
	_strafe = 1.0 if randf() < 0.5 else -1.0
	match k:
		"raider":
			part(prism(Vector3(0.06, 0.26, 0.4)), Vector3(0, top + 0.05, -0.02), Color(0.1, 0.35, 0.4))
			part(cyl(0.02, 0.02, 1.1), Vector3(0.32, 0.65, 0.1), Color(0.7, 0.7, 0.65), Vector3(20, 0, 0))
		"harpooner":
			for dx in [-0.14, 0.0, 0.14]:
				part(cyl(0.018, 0.018, 1.1), Vector3(dx, 0.85, -0.24), Color(0.8, 0.8, 0.75), Vector3(20, 0, dx * 60.0))
			part(cyl(0.18, 0.24, 0.1), Vector3(0, top, 0), Color(0.15, 0.25, 0.4))
		"breaker":
			part(cyl(0.035, 0.035, 1.2), Vector3(0.42, 0.95, 0), Color(0.45, 0.35, 0.25), Vector3(-20, 0, 0))
			part(box(Vector3(0.36, 0.3, 0.3)), Vector3(0.42, 1.5, -0.2), Color(0.85, 0.5, 0.45), Vector3(-20, 0, 0), true)
		"siren":
			part(box(Vector3(0.36, 0.7, 0.1)), Vector3(0, top - 0.3, -0.2), Color(0.2, 0.55, 0.45))
			part(cyl(0.16, 0.1, 0.08), Vector3(-0.28, 0.7, 0.16), Color(0.95, 0.8, 0.75), Vector3(90, 0, 0), true)
		"minotaur":
			part(box(Vector3(0.6, 0.5, 0.62)), Vector3(0, top, 0.16), Color(0.34, 0.21, 0.14))
			for hx in [-1.0, 1.0]:
				part(cyl(0.0, 0.1, 0.65), Vector3(hx * 0.45, top + 0.3, 0.16), Color(0.92, 0.88, 0.78), Vector3(0, 0, -hx * 50.0))
				part(box(Vector3(0.09, 0.07, 0.04)), Vector3(hx * 0.16, top + 0.08, 0.48), Color(1.0, 0.35, 0.1))
			part(cyl(0.05, 0.05, 2.0), Vector3(0.75, 1.0, 0.1), Color(0.4, 0.3, 0.2))
			for ax in [-1.0, 1.0]:
				part(prism(Vector3(0.07, 0.6, 0.45)), Vector3(0.75 + ax * 0.28, 1.85, 0.1), Color(0.75, 0.75, 0.8), Vector3(0, 0, ax * 90.0), true)
	scale = Vector3(1, 0.05, 1)

func stagger(secs: float) -> void:
	stun = maxf(stun, secs)
	if state == "warn" or (state == "charge" and kind != "minotaur"):
		_cancel()

func _cancel() -> void:
	if is_instance_valid(warn):
		warn.queue_free()
	warn = null
	state = "rest"
	t = 0.4

func tick(delta: float) -> void:
	position += push * delta
	push = push.move_toward(Vector3.ZERO, 45.0 * delta)
	var moving := false
	if state == "rise":
		t -= delta
		scale.y = clampf(1.0 - t / 0.9, 0.05, 1.0)
		if t <= 0.0:
			scale = Vector3.ONE
			state = "chase"
			t = randf_range(0.0, 0.5)
		return
	stun = maxf(0.0, stun - delta)
	if stun > 0.0:
		position = game.fit(position, radius)
		animate(delta, false)
		return
	target = game.foe_target(position)
	if target == null:
		return
	var to := target.position - position
	to.y = 0
	var dist := to.length()
	match state:
		"chase":
			t -= delta
			face(to)
			var want := _wish(to, dist)
			moving = want.length() > 0.1
			position += want * info["speed"] * _pace() * delta
			if t <= 0.0 and dist <= _reach() and game.may_attack(self):
				_begin(to.normalized(), dist)
		"warn":
			t -= delta
			if is_instance_valid(warn):
				Fx.warn_grow(warn, 1.0 - t / warn_time, warn_line)
			if t <= 0.0:
				_land()
		"charge":
			_charge(delta)
			moving = true
		"rest":
			t -= delta
			if t <= 0.0:
				state = "chase"
				t = 0.0
	# Don't stand inside each other.
	for o in game.foes:
		if o != self and o.state != "rise":
			var d: Vector3 = position - o.position
			d.y = 0
			var gap: float = radius + o.radius + 0.15 - d.length()
			if gap > 0.0 and d.length() > 0.01:
				position += d.normalized() * gap * 6.0 * delta
	position = game.fit(position, radius)
	animate(delta, moving)

func _pace() -> float:
	return 1.3 if _raged else 1.0

func _reach() -> float:
	if kind == "minotaur":
		return 14.0
	return info["reach"] + (0.0 if kind != "raider" else 0.25)

func _wish(to: Vector3, dist: float) -> Vector3:
	var d := to.normalized()
	var side := Vector3(-d.z, 0, d.x) * _strafe
	if kind == "harpooner" or kind == "siren":
		var near := 4.2 if kind == "harpooner" else 3.6
		if dist < near:
			return (-d + side * 0.4).normalized()
		return d if dist > _reach() - 1.0 else side * 0.6
	if dist < info["reach"] * 0.8:
		return side * 0.4      # waiting its turn: circle
	return d

func _begin(d: Vector3, dist: float) -> void:
	state = "warn"
	dir = d
	face(d)
	warn_time = info["warn"] / _pace()
	warn_line = false
	match kind:
		"raider":
			move_kind = "blow"
			spot = position + d * 1.2
			warn = Fx.warn_circle(game.world, spot, 1.15)
		"breaker":
			move_kind = "slam"
			spot = position + d * 1.4
			warn = Fx.warn_circle(game.world, spot, 2.2)
		"harpooner":
			move_kind = "throw"
			warn_line = true
			warn = Fx.warn_line(game.world, position, d, game.room_ahead(position, d, 9.0), 0.35)
		"siren":
			move_kind = "song"
			spot = target.position
			warn = Fx.warn_circle(game.world, spot, 2.4, Color(0.75, 0.35, 1.0, 0.4))
			Sfx.at("song", position)
		"minotaur":
			if dist > 3.4 or randf() < 0.35:
				move_kind = "charge"
				warn_line = true
				warn = Fx.warn_line(game.world, position, d, game.room_ahead(position, d, Tune.CHARGE_LENGTH), 1.7)
				Sfx.at("roar", position, -3.0)
			else:
				move_kind = "slam"
				spot = position + d * 1.2
				warn = Fx.warn_circle(game.world, spot, 3.1)
	t = warn_time

func _land() -> void:
	if is_instance_valid(warn):
		warn.queue_free()
	warn = null
	state = "rest"
	t = info["rest"] / _pace()
	lean()
	match move_kind:
		"blow":
			game.blast(spot, 1.15, info["damage"], position)
		"slam":
			var r := 2.2 if kind == "breaker" else 3.1
			game.blast(spot, r, info["damage"], position)
			Fx.ring(game.world, spot, r, Color(1.0, 0.6, 0.3, 0.9))
			Sfx.at("rock_break", spot)
			game.shake(0.2)
		"throw":
			game.throw_harpoon(position, dir, info["damage"])
		"song":
			if game.blast(spot, 2.4, info["damage"], position):
				game.hero.slow = Tune.SIREN_SLOW
			Fx.ring(game.world, spot, 2.4, Color(0.8, 0.5, 1.0, 0.9))
		"charge":
			state = "charge"
			_left = Tune.CHARGE_LENGTH
			_charged.clear()

func _charge(delta: float) -> void:
	var step := Tune.CHARGE_SPEED * delta
	_left -= step
	var want := position + dir * step
	for b in [game.hero] + game.allies:
		if not b.dead and not _charged.has(b) and b.position.distance_to(want) < radius + b.radius + 0.35:
			_charged[b] = true
			game.strike_body(b, info["damage"], position)
	var got: Vector3 = game.fit(want, radius)
	position = got
	if got.distance_to(want) > step * 0.5:   # ran into a wall or pillar
		stun = Tune.CHARGE_STUN
		state = "rest"
		t = 0.3
		game.break_pillar(got)
		game.shake(0.5)
		Sfx.at("rock_break", position)
		Fx.pop(game.world, position + Vector3(0, 1, 0), "Dazed!", Color(1.0, 0.9, 0.4), 72)
	elif _left <= 0.0:
		state = "rest"
		t = info["rest"] / _pace()

func on_hurt() -> void:
	if kind == "minotaur" and not _raged and hp < max_hp * 0.5 and hp > 0.0:
		_raged = true
		game.say("The Minotaur bellows for his guards!")
		Sfx.at("roar", position)
		game.spawn("raider")
		game.spawn("raider")

func finish() -> void:
	if is_instance_valid(warn):
		warn.queue_free()
	dead = true
