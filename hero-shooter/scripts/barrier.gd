class_name Barrier
extends StaticBody3D
## Poseidon's wall of water: stops the other team's shots and bodies until it runs dry.
var match_: Match
var owner_: Fighter
var team := 0
var hp := 700.0
var life := 7.0
var mesh: MeshInstance3D

func setup(f: Fighter, at: Vector3, yaw: float) -> void:
	match_ = f.match_; owner_ = f; team = f.team
	position = at; rotation.y = yaw
	collision_layer = Match.barrier_bit(team); collision_mask = 0
	var size := Vector3(7.0, 3.6, 0.5)
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = size
	c.shape = b; c.position.y = size.y * 0.5; add_child(c)
	mesh = MeshInstance3D.new()
	var m := BoxMesh.new(); m.size = size; mesh.mesh = m; mesh.position.y = size.y * 0.5
	var foe := match_.me != null and team != match_.me.team   # a foe's wall looks solid, because it stops you; a friend's you can see and shoot through
	mesh.material_override = Fx.water(Look.foe().lerp(Color(0.25, 0.75, 0.8), 0.35) if foe else Color(0.3, 0.72, 0.95), 0.42 if foe else 0.16)
	for s in [-1, 1]: mesh.add_child(Fx.block(Vector3(0.07, size.y, 0.07), Look.foe() if foe else Look.FRIEND, Vector3(s * size.x * 0.5, 0, 0), true))
	add_child(mesh)
	scale.y = 0.05
	create_tween().tween_property(self, "scale:y", 1.0, 0.25).set_ease(Tween.EASE_OUT)

func hurt(amount: float, src = null, _info := {}) -> float:
	hp -= amount
	if is_instance_valid(owner_):
		owner_.stats.blocked += amount
		owner_.gain_faith(amount * 0.4)
	if src is Fighter: src.dealt.emit(0.0, false, false, self)
	if hp <= 0.0: end()
	return 0.0

func end() -> void:
	Fx.burst(match_, global_position + Vector3.UP * 1.5, Color(0.4, 0.8, 0.85), 30, 5.0)
	queue_free()

func _physics_process(dt: float) -> void:
	life -= dt
	if life <= 0.0: end()
