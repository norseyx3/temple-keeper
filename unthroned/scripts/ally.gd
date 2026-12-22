class_name Ally
extends Body
## A follower who joined Zeus from a consecrated room. Fights on their own.

var game: Node
var kind := "hoplite"
var speed := 3.0
var damage := 5.0
var every := 1.0
var reach := 1.5
var _cd := 0.5

func setup(k: String, g: Node) -> void:
	kind = k
	game = g
	var s: Array = Tune.ALLIES[k]["stats"]
	max_hp = s[0]
	hp = max_hp
	speed = s[1]
	damage = s[2]
	every = s[3]
	reach = s[4]
	build(Tune.ALLIES[k]["color"], 0.24, 1.0)
	var bronze := Color(0.8, 0.6, 0.3)
	match k:
		"hoplite":
			part(cyl(0.24, 0.24, 0.05), Vector3(-0.28, 0.6, 0.08), bronze, Vector3(0, 0, 90), true)
			part(cyl(0.02, 0.02, 1.4), Vector3(0.3, 0.7, 0.05), Color(0.45, 0.32, 0.2))
			part(box(Vector3(0.06, 0.12, 0.38)), Vector3(0, 1.05, -0.02), Color(0.75, 0.15, 0.12))
		"archer":
			part(box(Vector3(0.04, 1.0, 0.05)), Vector3(-0.3, 0.65, 0.08), Color(0.42, 0.28, 0.15))
			part(cyl(0.22, 0.24, 0.07), Vector3(0, 1.05, 0), Color(0.55, 0.45, 0.3))
		"captive":
			part(prism(Vector3(0.06, 0.26, 0.4)), Vector3(0, 1.05, -0.02), Color(1.0, 0.85, 0.35))

func tick(delta: float) -> void:
	_cd -= delta
	position += push * delta
	push = push.move_toward(Vector3.ZERO, 45.0 * delta)
	var foe: Foe = null
	var best := 99.0
	for f in game.foes:
		if f.state != "rise":
			var d: float = f.position.distance_to(position)
			if d < best:
				best = d
				foe = f
	var goal: Vector3 = game.hero.position + Vector3(1.4 if kind != "archer" else -1.4, 0, 1.2)
	var stop := 0.6
	if foe:
		goal = foe.position
		stop = reach + foe.radius - 0.1
	var to := goal - position
	to.y = 0
	var moving := to.length() > stop
	if moving:
		position += to.normalized() * speed * delta
	face(to)
	if foe and not moving and _cd <= 0.0:
		_cd = every
		lean()
		if kind == "archer":
			Fx.beam(game.world, position + Vector3(0, 0.8, 0), foe.position + Vector3(0, 0.7, 0), Color(0.95, 0.9, 0.7, 0.9), 0.04, 0.15)
		game.hurt_foe(foe, damage * (1.6 if Rites.has_link("bronze", game.temple) else 1.0), to.normalized() * 1.5, false)
	position = game.fit(position, radius)
	animate(delta, moving)
