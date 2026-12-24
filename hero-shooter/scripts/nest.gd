class_name Nest
extends Node3D
## Medusa's snake nest: a small turret that can be shot.
var match_: Match
var owner_: Fighter
var team := 0
var hp := 90.0
var alive := true
var tall := 0.9
var wide := 0.5
var life := 12.0
var cd := 0.4
var d := {"r": 0.5}
var snakes: Array[Node3D] = []

func setup(f: Fighter, at: Vector3) -> void:
	match_ = f.match_; owner_ = f; team = f.team
	position = at
	add_child(Fx.block(Vector3(1.0, 0.35, 1.0), Color(0.36, 0.46, 0.27), Vector3(0, 0.17, 0)))
	for i in 3:
		var a := TAU * i / 3.0
		var s := Node3D.new(); s.position = Vector3(cos(a) * 0.25, 0.3, sin(a) * 0.25)
		s.add_child(Fx.block(Vector3(0.14, 0.7, 0.14), Color(0.36, 0.55, 0.32), Vector3(0, 0.3, 0)))
		s.add_child(Fx.block(Vector3(0.2, 0.18, 0.34), Color(0.5, 0.7, 0.35), Vector3(0, 0.7, -0.08)))
		add_child(s); snakes.append(s)
	Art.swap(self, "nest")
	scale = Vector3.ONE * 0.1
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)

func center() -> Vector3: return global_position + Vector3.UP * 0.5

func hurt(amount: float, src = null, _info := {}) -> float:
	if not alive: return 0.0
	hp -= amount
	if src is Fighter: src.dealt.emit(amount, false, hp <= 0.0, self)
	if hp <= 0.0: gone()
	return amount

func gone() -> void:
	if not alive: return
	alive = false
	match_.things.erase(self)
	Fx.burst(match_, center(), Color(0.5, 0.7, 0.35), 14, 3.5)
	queue_free()

func _physics_process(dt: float) -> void:
	life -= dt; cd -= dt
	if life <= 0.0 or not is_instance_valid(owner_): gone(); return
	var t: Fighter = null
	var best := 14.0
	for f in match_.foes(team):
		var r: float = f.center().distance_to(center())
		if r < best and match_.sees(center() + Vector3.UP * 0.4, f.center()): best = r; t = f
	for i in snakes.size():
		snakes[i].rotation.z = sin(life * 5.0 + i * 2.0) * 0.18
		if t: snakes[i].look_at(Vector3(t.global_position.x, snakes[i].global_position.y, t.global_position.z))
	if t and cd <= 0.0 and not match_.remote:
		cd = 0.42
		var from := center() + Vector3.UP * 0.4
		Match.cause = "medusa_e"; Projectile.launch(owner_, from, (t.chest() - from).normalized(), {"dmg": 12.0, "speed": 34.0, "rad": 0.15, "look": "venom", "life": 0.6})
		Sfx.at(match_, "venom", global_position, -8)
