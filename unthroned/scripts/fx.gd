class_name Fx
extends RefCounted
## Short-lived effects: floor warnings, bolts, rings, floating numbers.

static func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = c
	return m

static func _mesh(parent: Node, mesh: Mesh, m: Material, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func fade(mi: MeshInstance3D, time: float) -> void:
	var tw := mi.create_tween()
	tw.tween_property(mi.material_override, "albedo_color:a", 0.0, time)
	tw.tween_callback(mi.queue_free)

static func warn_circle(parent: Node, at: Vector3, r: float, c := Color(1.0, 0.2, 0.1, 0.38)) -> Node3D:
	## A red patch on the floor; fill it with warn_grow() as the blow comes closer.
	var root := Node3D.new()
	root.position = Vector3(at.x, 0.03, at.z)
	parent.add_child(root)
	var disc := Body.cyl(r, r, 0.01)
	_mesh(root, disc, mat(Color(c.r, c.g, c.b, c.a * 0.55)), Vector3.ZERO)
	_mesh(root, disc, mat(c), Vector3(0, 0.012, 0))
	return root

static func warn_line(parent: Node, from: Vector3, dir: Vector3, length: float, width: float, c := Color(1.0, 0.2, 0.1, 0.38)) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(from.x, 0.03, from.z)
	root.rotation.y = atan2(dir.x, dir.z)
	parent.add_child(root)
	var strip := Body.box(Vector3(width, 0.01, length))
	_mesh(root, strip, mat(Color(c.r, c.g, c.b, c.a * 0.55)), Vector3(0, 0, length / 2.0))
	var fill := Node3D.new()
	root.add_child(fill)
	_mesh(fill, strip, mat(c), Vector3(0, 0.012, length / 2.0))
	return root

static func warn_grow(w: Node3D, k: float, line: bool) -> void:
	var fill: Node3D = w.get_child(1)
	k = clampf(k, 0.02, 1.0)
	fill.scale = Vector3(1, 1, k) if line else Vector3(k, 1, k)

static func ring(parent: Node, at: Vector3, r: float, c: Color, time := 0.35) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.88
	t.outer_radius = 1.0
	var mi := _mesh(parent, t, mat(c), Vector3(at.x, 0.12, at.z))
	mi.scale = Vector3(0.2, 0.2, 0.2)
	mi.create_tween().tween_property(mi, "scale", Vector3(r, 0.3, r), time)
	fade(mi, time * 1.4)

static func bolt(parent: Node, at: Vector3) -> void:
	## Lightning from the sky: a jagged column and a flash.
	var p := Vector3(at.x, 0, at.z)
	for i in 6:
		var n := Vector3(at.x + randf_range(-0.35, 0.35), 0, at.z + randf_range(-0.35, 0.35)) if i < 5 else p
		var a := Vector3(p.x, 8.0 - i * 1.4, p.z)
		var b := Vector3(n.x, 8.0 - (i + 1) * 1.4, n.z)
		beam(parent, a, b, Color(0.85, 0.93, 1.0, 1.0), 0.1, 0.35)
		p = n
	var l := OmniLight3D.new()
	l.light_color = Color(0.7, 0.82, 1.0)
	l.light_energy = 6.0
	l.omni_range = 7.0
	l.position = Vector3(at.x, 1.2, at.z)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.35)
	tw.tween_callback(l.queue_free)

static func beam(parent: Node, a: Vector3, b: Vector3, c: Color, width := 0.08, time := 0.25) -> void:
	if a.distance_to(b) < 0.05:
		return
	var mi := _mesh(parent, Body.box(Vector3(width, width, a.distance_to(b))), mat(c), Vector3.ZERO)
	var up := Vector3.RIGHT if absf((b - a).normalized().y) > 0.95 else Vector3.UP
	mi.look_at_from_position((a + b) / 2.0, b, up)
	fade(mi, time)

static func slash(parent: Node, at: Vector3, dir: Vector3, r: float, arc: float, heavy: bool) -> void:
	## The sweep of a strike: a fan of light in front of Zeus.
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var a0 := atan2(dir.x, dir.z) - deg_to_rad(arc) / 2.0
	for i in 15:
		var a := a0 + deg_to_rad(arc) * i / 14.0
		var d := Vector3(sin(a), 0, cos(a))
		im.surface_add_vertex(d * r)
		im.surface_add_vertex(d * r * (0.45 if heavy else 0.62))
	im.surface_end()
	var mi := _mesh(parent, im, mat(Color(1.0, 0.85, 0.4, 0.85) if heavy else Color(0.8, 0.92, 1.0, 0.7)), at + Vector3(0, 0.7, 0))
	fade(mi, 0.2 if heavy else 0.14)

static func pop(parent: Node, at: Vector3, text: String, c: Color, size := 56) -> void:
	var l := Label3D.new()
	l.text = text
	l.modulate = c
	l.font_size = size
	l.outline_size = 14
	l.pixel_size = 0.007
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = at + Vector3(randf_range(-0.25, 0.25), 1.6, 0)
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.9, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)
