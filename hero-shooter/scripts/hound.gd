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
	var c := Color(0.2, 0.17, 0.25)
	add_child(Fx.block(Vector3(1.7, 1.5, 3.0), c, Vector3(0, 1.7, 0.4)))
	add_child(Fx.block(Vector3(0.3, 0.3, 1.4), c.lightened(0.1), Vector3(0, 2.4, 2.4)))
	for i in 3:
		var h := Node3D.new(); h.position = Vector3((i - 1) * 0.95, 2.3 + (0.45 if i == 1 else 0.0), -1.3); h.rotation.y = -(i - 1) * 0.35
		h.add_child(Fx.block(Vector3(0.75, 0.75, 1.1), c.lightened(0.08), Vector3(0, 0, -0.5)))
		h.add_child(Fx.block(Vector3(0.5, 0.35, 0.7), c.lightened(0.18), Vector3(0, -0.1, -1.3)))
		h.add_child(Fx.block(Vector3(0.44, 0.12, 0.6), Color(0.75, 0.2, 0.15), Vector3(0, -0.36, -1.2)))
		for s in [-1, 1]:
			h.add_child(Fx.block(Vector3(0.14, 0.12, 0.06), Color(1, 0.5, 0.2), Vector3(0.2 * s, 0.15, -1.07), true))
			h.add_child(Fx.block(Vector3(0.16, 0.4, 0.12), c, Vector3(0.26 * s, 0.5, -0.3)))
		add_child(h); heads.append(h)
	for x in [-0.6, 0.6]:
		for z in [-0.7, 1.5]:
			var l := Node3D.new(); l.position = Vector3(x, 1.2, z)
			l.add_child(Fx.block(Vector3(0.45, 1.2, 0.5), c.darkened(0.15), Vector3(0, -0.6, 0)))
			add_child(l); legs.append(l)
	Art.swap(self, "hound"); scale = Vector3.ONE * 1.3
	Fx.quake(m, position, 3.0, Color(0.6, 0.4, 0.9))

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
