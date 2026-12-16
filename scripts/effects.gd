class_name Effects
extends RefCounted
## Short-lived visual effects for powers.

static func _glow_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

static func _fade_out(parent: Node, node: Node3D, mat: StandardMaterial3D, light: OmniLight3D, time: float) -> void:
	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mat, "albedo_color:a", 0.0, time)
	if light:
		tw.tween_property(light, "light_energy", 0.0, time)
	tw.chain().tween_callback(node.queue_free)

static func lightning(parent: Node, at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var bolt := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.04
	cyl.bottom_radius = 0.1
	cyl.height = 9.0
	var mat := _glow_mat(Color(0.85, 0.92, 1.0, 1.0))
	cyl.material = mat
	bolt.mesh = cyl
	bolt.position.y = 4.5
	root.add_child(bolt)
	var light := OmniLight3D.new()
	light.light_color = Color(0.7, 0.8, 1.0)
	light.light_energy = 8.0
	light.omni_range = 8.0
	light.position.y = 1.0
	root.add_child(light)
	_fade_out(parent, root, mat, light, 0.4)

static func ring(parent: Node, at: Vector3, radius: float, color := Color(0.7, 0.85, 1.0, 0.9)) -> void:
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	var mat := _glow_mat(color)
	t.material = mat
	mi.mesh = t
	mi.position = at + Vector3(0, 0.2, 0)
	mi.scale = Vector3(0.2, 0.2, 0.2)
	parent.add_child(mi)
	var tw := parent.create_tween()
	tw.tween_property(mi, "scale", Vector3(radius, 0.3, radius), 0.35)
	_fade_out(parent, mi, mat, null, 0.6)

static func arc(parent: Node, from: Vector3, to: Vector3) -> void:
	## A crackling bolt jumping from one foe to the next (Zeus's Storm Strike).
	if parent == null or not parent.is_inside_tree() or from.distance_to(to) < 0.05:
		return
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.05, 0.05, from.distance_to(to))
	var mat := _glow_mat(Color(0.8, 0.9, 1.0, 1.0))
	b.material = mat
	mi.mesh = b
	parent.add_child(mi)
	mi.look_at_from_position((from + to) * 0.5, to, Vector3.UP)
	_fade_out(parent, mi, mat, null, 0.3)

static func arrow(parent: Node, from: Vector3, to: Vector3) -> void:
	## A quick arrow flying from an Archer to its target.
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.03, 0.03, 0.45)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.8, 0.65)
	b.material = m
	mi.mesh = b
	parent.add_child(mi)
	mi.position = from
	if from.distance_to(to) > 0.05:
		mi.look_at_from_position(from, to, Vector3.UP)
	var tw := mi.create_tween()
	tw.tween_property(mi, "position", to, 0.15)
	tw.tween_callback(mi.queue_free)

static func sparkle(parent: Node, at: Vector3, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	var mat := _glow_mat(Color(c.r, c.g, c.b, 0.7))
	s.material = mat
	mi.mesh = s
	mi.position = at + Vector3(0, 0.6, 0)
	parent.add_child(mi)
	var light := OmniLight3D.new()
	light.light_color = c
	light.light_energy = 3.0
	light.omni_range = 4.0
	mi.add_child(light)
	_fade_out(parent, mi, mat, light, 0.6)

static func pop(parent: Node, at: Vector3, text: String, color: Color, big := false) -> void:
	## A number or word that floats up and fades: damage, healing, gold, level-ups.
	if not Config.SHOW_POPS or not Settings.show_pops or parent == null or not parent.is_inside_tree():
		return
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 64 if big else 44
	l.outline_size = 12
	l.modulate = color
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.pixel_size = 0.006
	l.position = at + Vector3(randf_range(-0.15, 0.15), 0, randf_range(-0.15, 0.15))
	parent.add_child(l)
	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", at.y + 0.9, 1.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)

static func banner(parent: Node, at: Vector3, time: float) -> void:
	## A war banner that stands for the length of a Call to Arms.
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var pole := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.03
	c.bottom_radius = 0.03
	c.height = 2.0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.45, 0.32, 0.2)
	c.material = wood
	pole.mesh = c
	pole.position.y = 1.0
	root.add_child(pole)
	var flag := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.6, 0.4, 0.03)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.95, 0.8, 0.25)
	cloth.emission_enabled = true
	cloth.emission = Color(0.6, 0.45, 0.1)
	b.material = cloth
	flag.mesh = b
	flag.position = Vector3(0.32, 1.75, 0)
	root.add_child(flag)
	var tw := parent.create_tween()
	tw.tween_interval(time)
	tw.tween_callback(root.queue_free)
