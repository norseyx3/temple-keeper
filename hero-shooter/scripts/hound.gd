class_name Hound
extends Node3D
## Cerberus, let off the leash: runs straight ahead and tramples everything.
var f: Fighter
var m: Match
var dir := Vector3.FORWARD
var life := 2.0
var hit: Array = []
var legs: Array[Node3D] = []
var heads: Array[Node3D] = []
var t := 0.0

func setup(who: Fighter) -> void:
	f = who; m = who.match_
	dir = f.facing()
	position = f.global_position + dir * 1.5
	rotation.y = f.cmd.yaw
	_part("hound_body", self)
	for i in 3:
		var h := Node3D.new(); h.position = Vector3((i - 1) * 0.95, 2.3 + (0.45 if i == 1 else 0.0), -1.3); h.rotation.y = -(i - 1) * 0.35
		_part("hound_head", h); add_child(h); heads.append(h)
	for x in [-0.6, 0.6]:
		for z in [-0.7, 1.5]:
			var l := Node3D.new(); l.position = Vector3(x, 1.2, z)
			_part("hound_leg", l); add_child(l); legs.append(l)
	Art.swap(self, "hound"); scale = Vector3.ONE * 1.3
	Fx.quake(m, position, 3.0, Color(0.6, 0.4, 0.9))

func _part(what: String, on: Node3D) -> void:
	var x := Art.prop(what)
	if x: on.add_child(x)

func _physics_process(dt: float) -> void:
	life -= dt; t += dt; Match.cause = f.hero + "_q" if is_instance_valid(f) else ""
	if life <= 0.0 or not is_instance_valid(f): _end(); return
	var next := global_position + dir * 24.0 * dt
	var w := m.wall(global_position + Vector3.UP * 1.4, next + Vector3.UP * 1.4 + dir * 1.8)
	if w: _end(); return
	var g := m.wall(next + Vector3.UP * 2.2, next + Vector3.DOWN * 8.0)
	if g: next.y = move_toward(global_position.y, g.position.y, dt * 14.0)
	global_position = next
	for i in 4: legs[i].rotation.x = sin(t * 18.0 + (PI if i in [1, 2] else 0.0)) * 0.8
	for i in 3: heads[i].rotation.x = sin(t * 14.0 + i * 2.0) * 0.2
	for x in m.near(global_position + Vector3.UP * 1.5, 2.8, f.team, false):
		if x in hit: continue
		hit.append(x)
		x.hurt(200.0, f, {"from": global_position - dir})
		if x is Fighter:
			x.give("stun", 1.7)
			x.knock(dir * 10.0 + Vector3.UP * 6.0)

func _end() -> void:
	Fx.burst(m, global_position + Vector3.UP * 1.5, Color(0.45, 0.3, 0.7), 50, 7.0)
	queue_free()
