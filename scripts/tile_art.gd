class_name TileArt
extends RefCounted
## Builds tile meshes and materials. If a PNG exists in res://art/tiles/ it is used,
## otherwise the tile falls back to a flat placeholder colour. See docs/ART_SPEC.md.

const ART_DIR := "res://art/tiles/"
## Art belonging to one god is named after the god (v0.4.145, ian): zeus_floor.png, not
## claimed.png. Internal tile key -> file name prefix. Old names still load as a fallback.
const GOD_FILES := {
	"rival_throne_floor": "poseidon_throne",
	"rival_floor": "poseidon_floor",
	"throne_floor": "zeus_throne",
	"claimed": "zeus_floor",
	"fortified": "zeus_wall",
}


static func path(name: String) -> String:
	## The PNG for an art name (e.g. "fortified_top_2" -> zeus_wall_top_2.png), or "" if none.
	for old in GOD_FILES:
		if name == old or name.begins_with(old + "_"):
			var p: String = ART_DIR + GOD_FILES[old] + name.substr(old.length()) + ".png"
			if ResourceLoader.exists(p):
				return p
			break
	var legacy := ART_DIR + name + ".png"
	return legacy if ResourceLoader.exists(legacy) else ""

static func has(name: String) -> bool:
	return path(name) != ""


static func material(file_name: String, fallback: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var p := path(file_name)
	if p != "":
		m.albedo_texture = Biomes.texture(p)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	else:
		m.albedo_color = fallback
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func normal_map(img: Image, strength := 2.5) -> ImageTexture:
	## A pixel-sharp normal map from a picture's brightness: light parts read as raised,
	## dark parts as sunken (v0.4.163, gate floor slabs). Wraps at the edges.
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		for x in w:
			var l := img.get_pixel((x - 1 + w) % w, y).get_luminance()
			var r := img.get_pixel((x + 1) % w, y).get_luminance()
			var u := img.get_pixel(x, (y - 1 + h) % h).get_luminance()
			var d := img.get_pixel(x, (y + 1) % h).get_luminance()
			var n := Vector3((l - r) * strength, (u - d) * strength, 1.0).normalized()
			out.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	return ImageTexture.create_from_image(out)


static func textured(file_name: String, fallback: Color, scale := Vector3.ONE, triplanar := false) -> StandardMaterial3D:
	## Material for props (the Pilgrim Gate's marble, v0.4.163): the PNG if there is one, else a flat colour.
	var m := StandardMaterial3D.new()
	var p := path(file_name)
	if p != "":
		m.albedo_texture = load(p)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.uv1_scale = scale
		m.uv1_triplanar = triplanar
		m.uv1_world_triplanar = triplanar
	else:
		m.albedo_color = fallback
	m.roughness = 0.9
	return m


static func grit(m: StandardMaterial3D, stone := false) -> StandardMaterial3D:
	## Give a plain-coloured prop material a pixel texture (v0.4.163): marble for stonework,
	## a light grit for everything else. The colour still tints it. World-mapped at 32 px a tile.
	var p := path("gate_marble" if stone else "prop_grit")
	if p == "" or m.albedo_texture != null:
		return m
	m.albedo_texture = load(p)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	if stone:
		m.albedo_color = m.albedo_color * Color(1.12, 1.12, 1.15)   # the marble PNG is already greyish
	return m


static func overlay_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	return m


static func variant_count(key: String, block: bool) -> int:
	## How many looks a tile has: the base PNG plus <name>_2.png, _3 ... (stops at the first gap).
	var n := 1
	while n < 9:
		var v := n + 1
		var names := [key + "_top_%d" % v, key + "_side_%d" % v] if block else [key + "_%d" % v]
		var found := false
		for nm in names:
			if has(nm):
				found = true
		if not found:
			break
		n = v
	return n


static func _variant_file(name: String, v: int) -> String:
	if v > 1 and has(name + "_%d" % v):
		return name + "_%d" % v
	return name


static func block_mesh(key: String, color: Color, h: float, v := 1, top_tex: Texture2D = null, side_tex: Texture2D = null, inset := 0.0) -> ArrayMesh:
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
		if inset > 0.0:
			_inset_face(sides, n, r, h, inset)
		else:
			_quad(sides, c - r * 0.5 + up, c + r * 0.5 + up, c + r * 0.5, c - r * 0.5, n)
		# A skirt below floor level, so walls meet the sunken water with no gap (v0.4.159).
		var down := Vector3(0, -0.2, 0)
		_quad(sides, c - r * 0.5, c + r * 0.5, c + r * 0.5 + down, c - r * 0.5 + down, n, true)
	sides.commit(mesh)
	var top_mat := block_material(_variant_file(key + "_top", v), color.darkened(0.45), top_tex)
	mesh.surface_set_material(0, top_mat)
	var side_mat := block_material(_variant_file(key + "_side", v), color.darkened(0.15), side_tex)
	mesh.surface_set_material(1, side_mat)
	if key == "gold" or key == "gems":   # ore glints now and then (v0.4.373)
		top_mat.set_shader_parameter("glint", 1.0)
		side_mat.set_shader_parameter("glint", 1.0)
	return mesh


const CAP_ROWS := 3    # fortified walls (v0.4.172, Hya): the side art's top 3 rows are a jutting cap,
const BASE_ROWS := 3   # its bottom 3 rows a jutting base, and the columns between sit back by `inset`

static func _inset_face(st: SurfaceTool, n: Vector3, r: Vector3, h: float, inset: float) -> void:
	## One wall face in three bands: cap and base flush with the tile edge, the middle set back,
	## with little ledges joining them. UVs match the flat face, so the art lines up the same.
	var row := h / 48.0
	var y_cap := h - CAP_ROWS * row
	var y_base := BASE_ROWS * row
	var v_cap := CAP_ROWS / 48.0
	var v_base := 1.0 - BASE_ROWS / 48.0
	var out := n * 0.5
	var back := n * (0.5 - inset)
	var l := -r * 0.5
	var rr := r * 0.5
	var Y := func(y: float) -> Vector3: return Vector3(0, y, 0)
	_quad_v(st, out + l + Y.call(h), out + rr + Y.call(h), out + rr + Y.call(y_cap), out + l + Y.call(y_cap), n, 0.0, v_cap)
	_quad_v(st, back + l + Y.call(y_cap), back + rr + Y.call(y_cap), back + rr + Y.call(y_base), back + l + Y.call(y_base), n, v_cap, v_base)
	_quad_v(st, out + l + Y.call(y_base), out + rr + Y.call(y_base), out + rr, out + l, n, v_base, 1.0)
	# Underside of the cap (seen when the camera tilts low) and the top of the base ledge.
	_quad_v(st, back + l + Y.call(y_cap), back + rr + Y.call(y_cap), out + rr + Y.call(y_cap), out + l + Y.call(y_cap), Vector3.DOWN, v_cap, v_cap)
	_quad_v(st, out + l + Y.call(y_base), out + rr + Y.call(y_base), back + rr + Y.call(y_base), back + l + Y.call(y_base), Vector3.UP, v_base - 0.5 / 48.0, v_base - 0.5 / 48.0)


static func _quad_v(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, v0: float, v1: float) -> void:
	# Like _quad, but the texture's rows v0..v1 run from the a-b edge to the d-c edge.
	var verts := [a, b, c, a, c, d]
	var uvs := [Vector2(0, v0), Vector2(1, v0), Vector2(1, v1), Vector2(0, v0), Vector2(1, v1), Vector2(0, v1)]
	for i in 6:
		st.set_normal(n)
		st.set_uv(uvs[i])
		st.add_vertex(verts[i])


const BLOCK_SHADER := preload("res://shaders/block.gdshader")
const WATER_SHADER := preload("res://shaders/water.gdshader")

static func block_material(file_name: String, fallback: Color, tex: Texture2D = null) -> ShaderMaterial:
	## Blocks use a shader that darkens edges and corners per tile (see shaders/block.gdshader).
	var m := ShaderMaterial.new()
	m.shader = BLOCK_SHADER
	var p := path(file_name)
	if tex == null and p != "":
		tex = Biomes.texture(p)
	m.set_shader_parameter("use_tex", tex != null)
	if tex:
		m.set_shader_parameter("tex", tex)
	else:
		m.set_shader_parameter("tint", fallback)
	return m


static func floor_mesh(key: String, color: Color, y: float, v := 1) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(st, Vector3(-0.5, y, -0.5), Vector3(0.5, y, -0.5), Vector3(0.5, y, 0.5), Vector3(-0.5, y, 0.5), Vector3.UP)
	st.commit(mesh)
	if key == "water":
		var wm := ShaderMaterial.new()
		wm.shader = WATER_SHADER
		var wp := path(_variant_file(key, v))
		wm.set_shader_parameter("use_tex", wp != "")
		if wp != "":
			wm.set_shader_parameter("tex", Biomes.texture(wp))
		else:
			wm.set_shader_parameter("tint", color)
		var bi := Biomes.info()
		if bi.get("water_still", false):
			wm.set_shader_parameter("drift", Vector2.ZERO)
			wm.set_shader_parameter("sway", 0.0)
		wm.set_shader_parameter("glow", float(bi.get("water_glow", 0.0)))
		mesh.surface_set_material(0, wm)
		return mesh
	mesh.surface_set_material(0, material(_variant_file(key, v), color))
	return mesh


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, bottom_row := false) -> void:
	# a = top-left, b = top-right, c = bottom-right, d = bottom-left (as seen from outside).
	# bottom_row stretches the texture's last row over the quad (for skirts below the floor).
	var verts := [a, b, c, a, c, d]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]
	if bottom_row:
		for i in uvs.size():
			uvs[i].y = 0.995
	for i in 6:
		st.set_normal(n)
		st.set_uv(uvs[i])
		st.add_vertex(verts[i])
