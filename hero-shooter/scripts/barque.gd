class_name Barque extends Node3D
## The boat the sun crosses the sky in. It comes up under Ra's feet, turns and leans the way he flies, and is gone when he touches the ground.
const LONG := 3.7
var f: Fighter
var life := 0.0
var secs := 0.0
var t := 0.0
var aim := 0.0
var lean := Vector2.ZERO
var hull: Node3D

static func board(who: Fighter, long: float) -> void:
	var b: Barque = who.get_node_or_null("Barque")
	if b: b.secs = long; return
	b = Barque.new(); b.name = "Barque"; b.f = who; b.secs = long; who.add_child(b)

func _ready() -> void:
	top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hull = Art.prop("barque"); if hull == null: queue_free(); return
	var box := AABB(); for x: MeshInstance3D in hull.find_children("*", "MeshInstance3D", true, false): box = box.merge(x.transform * x.get_aabb())
	hull.scale = Vector3(1.6, 1.0, 1.0) * LONG / maxf(box.size.z, 0.1); add_child(hull); aim = f.rotation.y; scale = Vector3.ONE * 0.01; _follow(1.0)

func _process(dt: float) -> void:
	if not is_instance_valid(f): queue_free(); return
	t += dt; secs -= dt
	var on := f.alive and secs > 0.0 and (t < 0.35 or not f.grounded)
	life = move_toward(life, 1.0 if on else 0.0, dt * (6.0 if on else 4.5))
	if not on and life <= 0.0: queue_free(); return
	_follow(1.0 - exp(-dt * 7.0))

func _follow(k: float) -> void:
	var ahead := f.facing(); aim = lerp_angle(aim, atan2(-ahead.x, -ahead.z), k)
	var v := f.velocity.rotated(Vector3.UP, -aim); lean = lean.lerp(Vector2(clampf(v.y * 0.035, -0.22, 0.22), clampf(-v.x * 0.04, -0.3, 0.3)), k)
	var eye := get_viewport().get_camera_3d()   # from on board: a little further forward, so the prow stands low in the view
	var mine := Vector3(-sin(aim) * 0.75, 0.22, -cos(aim) * 0.75) if eye and f == f.match_.me and eye.global_position.distance_to(f.head_pos()) < 0.8 else Vector3.ZERO
	var grow := life * life * (3.0 - 2.0 * life)
	global_transform = Transform3D(Basis.from_euler(Vector3(lean.x + sin(t * 2.6) * 0.025, aim, lean.y + sin(t * 1.9) * 0.035)).scaled_local(Vector3(maxf(grow, 0.01), maxf(grow, 0.01), maxf(grow, 0.01))), f.get_global_transform_interpolated().origin + Vector3.DOWN * (0.3 + 0.5 * (1.0 - grow)) + mine)
