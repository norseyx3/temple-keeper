class_name Owl
extends Node3D
## Xibalba's messenger owl, or Khepri's scarab: finds its friend wherever they stand, then mends them.
var f: Fighter
var who: Fighter
var left := 100.0
var t := 0.0
var wings: Array[Node3D] = []

func setup(from: Fighter, to: Fighter, much := 100.0, kind := "owl") -> void:
	f = from; who = to; left = much
	position = f.muzzle()
	var body := Art.prop(kind)
	if body: body.scale = Vector3.ONE * 0.95; add_child(body)
	for s in [1, -1]:
		var w := Node3D.new(); w.position = Vector3(0.12 * s, 0.1, -0.02); add_child(w); wings.append(w)
		var x := Art.prop(kind + "_wing")
		if x: x.scale = Vector3(0.95 * s, 0.95, 0.95); w.add_child(x)

func _physics_process(dt: float) -> void:
	t += dt
	if not is_instance_valid(who) or not is_instance_valid(f) or not who.alive or t > 8.0: queue_free(); return
	var goal := who.head_pos() + Vector3(cos(t * 4.0) * 0.8, 0.5, sin(t * 4.0) * 0.8)
	var far := global_position.distance_to(goal)
	if far > 0.05 and absf((goal - global_position).normalized().y) < 0.95: look_at(goal)
	global_position = global_position.move_toward(goal, dt * 26.0)
	wings[0].rotation.z = sin(t * 22.0) * 0.7; wings[1].rotation.z = -sin(t * 22.0) * 0.7
	if far < 2.0:
		var x := minf(left, dt * 50.0)
		left -= x; who.heal(x, f)
		if left <= 0.0: Fx.burst(f.match_, global_position, Color(0.7, 0.88, 0.45), 8, 2.0); queue_free()
