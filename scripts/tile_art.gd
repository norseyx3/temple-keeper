class_name TileArt
extends RefCounted
## Builds tile meshes and materials. If a PNG exists in res://art/tiles/ it is used,
## otherwise the tile falls back to a flat placeholder colour. See docs/ART_SPEC.md.

const ART_DIR := "res://art/tiles/"


static func material(file_name: String, fallback: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var path := ART_DIR + file_name + ".png"
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	else:
		m.albedo_color = fallback
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func overlay_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	return m


static func block_mesh(key: String, color: Color, h: float) -> ArrayMesh:
	## A 1 x h x 1 block. Surface 0 = top (<key>_top.png), surface 1 = sides (<key>_side.png).
	var mesh := ArrayMesh.new()
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(top, Vector3(-0.5, h, -0.5), Vector3(0.5, h, -0.5), Vector3(0.5, h, 0.5), Vector3(-0.5, h, 0.5), Vector3.UP)
	top.commit(mesh)
	var sides := SurfaceTool.new()
	sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		var r: Vector3 = (-n).cross(Vector3.UP)
		var c: Vector3 = n * 0.5
		var up := Vector3(0, h, 0)
		_quad(sides, c - r * 0.5 + up, c + r * 0.5 + up, c + r * 0.5, c - r * 0.5, n)
	sides.commit(mesh)
	mesh.surface_set_material(0, material(key + "_top", color.darkened(0.45)))
	mesh.surface_set_material(1, material(key + "_side", color.darkened(0.15)))
	return mesh


static func floor_mesh(key: String, color: Color, y: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(st, Vector3(-0.5, y, -0.5), Vector3(0.5, y, -0.5), Vector3(0.5, y, 0.5), Vector3(-0.5, y, 0.5), Vector3.UP)
	st.commit(mesh)
	mesh.surface_set_material(0, material(key, color))
	return mesh


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	# a = top-left, b = top-right, c = bottom-right, d = bottom-left (as seen from outside).
	var verts := [a, b, c, a, c, d]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]
	for i in 6:
		st.set_normal(n)
		st.set_uv(uvs[i])
		st.add_vertex(verts[i])
