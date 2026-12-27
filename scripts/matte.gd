class_name Matte
extends RefCounted
## "Less shiny" lighting (v0.4.189, Hya's note from 2026-12-16): an Options toggle that takes the
## specular highlights and most of the metal sheen off everything, and softens the glow and
## the hand-of-god light. Applied to each mesh as it enters the scene.

static func watch(tree: SceneTree) -> void:
	if not tree.node_added.is_connected(_on_added):
		tree.node_added.connect(_on_added)

static func _on_added(n: Node) -> void:
	if Settings.matte and n is GeometryInstance3D:
		_fix_node.call_deferred(n)   # after its mesh and materials are set

static func apply_all(n: Node) -> void:
	if n is GeometryInstance3D:
		_fix_node(n)
	for c in n.get_children():
		apply_all(c)

static func _fix_node(n: Node) -> void:
	if not is_instance_valid(n) or not Settings.matte:
		return
	var g := n as GeometryInstance3D
	_fix(g.material_override)
	var mesh: Mesh = null
	if g is MeshInstance3D:
		mesh = (g as MeshInstance3D).mesh
		for i in (g as MeshInstance3D).get_surface_override_material_count():
			_fix((g as MeshInstance3D).get_surface_override_material(i))
	elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
		mesh = (g as MultiMeshInstance3D).multimesh.mesh
	if mesh:
		for i in mesh.get_surface_count():
			_fix(mesh.surface_get_material(i))

static func _fix(m: Material) -> void:
	if m is StandardMaterial3D and not m.has_meta("matte"):
		m.set_meta("matte", true)
		m.metallic_specular = 0.05
		m.metallic *= 0.3
		m.roughness = maxf(m.roughness, 0.9)
	elif m is ShaderMaterial and m.shader and m.shader.resource_path.ends_with("block.gdshader"):
		m.set_shader_parameter("specular", 0.0)
