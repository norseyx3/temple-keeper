class_name SurfaceDecor
extends RefCounted
## Features on top of the uncut rock (v0.4.189, Hya: "break up the monotony, like Civ 6's fog
## of war"): groves, peaks, dunes, ice spikes, coral... in clusters that fit the biome. They sit
## on rock and unexplored ground, so they vanish as you dig. Bedrock carries the big features
## (mountains, great stalagmites) since it never goes away.
## Simple low-poly shapes for now; art/models/decor_<name>.glb replaces one (docs/ART_SPEC.md).

const KINDS := ["stalagmite", "crystal", "dune", "spire", "pine", "ice_spike", "obsidian",
	"vent", "coral", "kelp", "tree", "bush", "boulder", "olive", "cypress", "palm", "grass",
	"mountain", "big_stalagmite", "fern"]

## Biome -> [features on rock, features on bedrock]. Repeats make a feature commoner.
const SETS := {
	"temple": [["stalagmite", "stalagmite", "crystal", "boulder"], ["big_stalagmite"]],
	"desert": [["dune", "dune", "spire", "boulder"], ["spire"]],
	"snow": [["pine", "pine", "ice_spike", "boulder"], ["mountain"]],
	"lava": [["obsidian", "vent", "boulder"], ["obsidian"]],
	"underwater": [["coral", "coral", "kelp", "kelp", "boulder"], ["big_stalagmite"]],
	"outdoor": [["tree", "tree", "bush", "boulder", "grass"], ["mountain"]],
	"mediterranean": [["olive", "olive", "cypress", "bush", "boulder"], ["mountain"]],
	"jungle": [["palm", "fern", "fern", "tree", "bush"], ["mountain"]],
	"beach": [["palm", "dune", "grass", "boulder"], ["spire"]],
	"volcano": [["obsidian", "vent", "vent", "boulder"], ["mountain"]],
	"forest": [["tree", "pine", "pine", "bush", "fern"], ["mountain"]],
	"plains": [["grass", "grass", "bush", "tree", "boulder"], ["mountain"]],
}
const DENSITY := 0.55     # share of tiles inside a cluster that get a feature (0.8 until v0.4.354: calmer rock)
const CLUSTER := 0.12      # noise threshold: higher = smaller, rarer clusters (0.02 until v0.4.354)

static var _meshes := {}   # kind|biome -> Mesh


static func pick(seed_val: int, c: Vector2i, bedrock: bool, noise: FastNoiseLite) -> Array:
	## [kind, Transform3D (local to the tile centre, on the block top)] or [] for none.
	var sets: Array = SETS.get(Biomes.current, SETS["temple"])
	var h := _hash(seed_val, c)
	if bedrock:
		if (h % 100) >= 22:
			return []
	else:
		if noise.get_noise_2d(c.x, c.y) < CLUSTER or float(h % 1000) / 1000.0 > DENSITY:
			return []
	var list: Array = sets[1] if bedrock else sets[0]
	var kind: String = list[(h >> 10) % list.size()]
	var rot := float((h >> 4) % 360) * PI / 180.0
	var s := 0.8 + float((h >> 13) % 40) / 100.0
	var off := Vector3(float((h >> 17) % 30) / 100.0 - 0.15, Config.WALL_HEIGHT, float((h >> 21) % 30) / 100.0 - 0.15)
	return [kind, Transform3D(Basis(Vector3.UP, rot).scaled(Vector3(s, s, s)), off)]

static func _hash(seed_val: int, c: Vector2i) -> int:
	var h := (c.x * 73856093) ^ (c.y * 19349663) ^ (seed_val * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))

static func mesh(kind: String) -> Mesh:
	var key := kind + "|" + Biomes.current
	if _meshes.has(key):
		return _meshes[key]
	var m: Mesh = null
	if Models.has("decor_" + kind):
		var parts := []
		var root := Models.instance("decor_" + kind)
		Rooms._collect(root, Transform3D.IDENTITY, parts)
		root.free()
		if parts.size() > 0:
			m = _merge_models(parts)
	if m == null:
		m = _build(kind)
	_meshes[key] = m
	return m

static func clear_cache() -> void:
	_meshes.clear()

static func _merge_models(parts: Array) -> Mesh:
	var st := SurfaceTool.new()
	var out := ArrayMesh.new()
	for p in parts:
		var pm: Mesh = p[0]
		for i in pm.get_surface_count():
			st.clear()
			st.append_from(pm, i, p[1])
			st.commit(out)
			out.surface_set_material(out.get_surface_count() - 1, pm.surface_get_material(i))
	return out

# ---------- the stand-in shapes ----------

static func _build(kind: String) -> Mesh:
	var parts := []   # [Mesh, Transform3D, Color]
	var up := func(y: float) -> Transform3D: return Transform3D(Basis(), Vector3(0, y, 0))
	match kind:
		"stalagmite":
			parts.append([_cone(0.16, 0.7), up.call(0.35), Color(0.42, 0.38, 0.34)])
			parts.append([_cone(0.09, 0.4), Transform3D(Basis(), Vector3(0.2, 0.2, 0.1)), Color(0.36, 0.33, 0.30)])
		"big_stalagmite":
			parts.append([_cone(0.35, 1.6), up.call(0.8), Color(0.38, 0.35, 0.32)])
			parts.append([_cone(0.18, 0.8), Transform3D(Basis(), Vector3(0.3, 0.4, -0.2)), Color(0.33, 0.30, 0.28)])
		"crystal":
			for i in 3:
				var b := Basis(Vector3.UP, i * 2.1) * Basis(Vector3.RIGHT, 0.35)
				parts.append([_prism(0.09, 0.45), Transform3D(b, Vector3(0.08 * cos(i * 2.1), 0.2, 0.08 * sin(i * 2.1))), Color(0.45, 0.75, 1.0) * 1.6])
		"dune":
			parts.append([_sphere(0.45), Transform3D(Basis().scaled(Vector3(1.0, 0.35, 0.7)), Vector3.ZERO), Color(0.86, 0.70, 0.45)])
		"spire":
			parts.append([_cyl(0.12, 0.22, 0.9), up.call(0.45), Color(0.72, 0.50, 0.30)])
			parts.append([_cyl(0.18, 0.12, 0.18), up.call(0.95), Color(0.66, 0.45, 0.27)])
		"pine":
			parts.append([_cyl(0.05, 0.05, 0.25), up.call(0.12), Color(0.35, 0.24, 0.15)])
			parts.append([_cone(0.32, 0.45), up.call(0.4), Color(0.12, 0.30, 0.18)])
			parts.append([_cone(0.22, 0.4), up.call(0.68), Color(0.14, 0.34, 0.20)])
			if Biomes.current == "snow":
				parts.append([_cone(0.12, 0.2), up.call(0.86), Color(0.95, 0.97, 1.0)])
		"ice_spike":
			parts.append([_prism(0.14, 0.7), up.call(0.35), Color(0.75, 0.9, 1.0)])
			parts.append([_prism(0.08, 0.4), Transform3D(Basis(Vector3.FORWARD, 0.4), Vector3(0.15, 0.18, 0)), Color(0.85, 0.95, 1.0)])
		"obsidian":
			parts.append([_prism(0.16, 0.75), Transform3D(Basis(Vector3.FORWARD, 0.15), Vector3(0, 0.37, 0)), Color(0.08, 0.06, 0.09)])
			parts.append([_prism(0.1, 0.45), Transform3D(Basis(Vector3.RIGHT, -0.3), Vector3(-0.12, 0.22, 0.1)), Color(0.12, 0.08, 0.10)])
		"vent":
			parts.append([_cyl(0.12, 0.32, 0.35), up.call(0.17), Color(0.16, 0.13, 0.12)])
			parts.append([_cyl(0.11, 0.11, 0.02), up.call(0.35), Color(2.2, 0.7, 0.15)])
		"coral":
			var cc: Color = [Color(0.95, 0.45, 0.5), Color(1.0, 0.6, 0.3), Color(0.8, 0.4, 0.85)][randi_from(kind) % 3]
			for i in 4:
				var b := Basis(Vector3.UP, i * 1.6) * Basis(Vector3.RIGHT, 0.45)
				parts.append([_cyl(0.03, 0.05, 0.4), Transform3D(b, Vector3(0, 0.18, 0)), cc])
			parts.append([_sphere(0.1), up.call(0.05), cc.darkened(0.2)])
		"kelp":
			for i in 3:
				parts.append([_box(Vector3(0.06, 0.8, 0.02)), Transform3D(Basis(Vector3.FORWARD, 0.15 * (i - 1)), Vector3(0.1 * (i - 1), 0.4, 0.05 * i)), Color(0.20, 0.45, 0.25)])
		"tree":
			parts.append([_cyl(0.05, 0.07, 0.35), up.call(0.17), Color(0.38, 0.26, 0.16)])
			parts.append([_sphere(0.3), up.call(0.55), Color(0.24, 0.45, 0.20)])
			parts.append([_sphere(0.2), Transform3D(Basis(), Vector3(0.15, 0.7, 0.05)), Color(0.28, 0.50, 0.22)])
		"bush":
			parts.append([_sphere(0.2), up.call(0.1), Color(0.25, 0.42, 0.20)])
			parts.append([_sphere(0.14), Transform3D(Basis(), Vector3(0.16, 0.08, 0.08)), Color(0.22, 0.38, 0.18)])
		"boulder":
			parts.append([_sphere(0.22), Transform3D(Basis().scaled(Vector3(1.2, 0.75, 1.0)), Vector3(0, 0.1, 0)), Color(0.45, 0.43, 0.40)])
			parts.append([_sphere(0.12), Transform3D(Basis().scaled(Vector3(1.0, 0.7, 1.1)), Vector3(0.22, 0.05, 0.1)), Color(0.40, 0.38, 0.36)])
		"olive":
			parts.append([_cyl(0.05, 0.08, 0.3), Transform3D(Basis(Vector3.FORWARD, 0.2), Vector3(0, 0.15, 0)), Color(0.42, 0.36, 0.28)])
			parts.append([_sphere(0.28), Transform3D(Basis().scaled(Vector3(1.2, 0.7, 1.0)), Vector3(0.05, 0.42, 0)), Color(0.45, 0.52, 0.35)])
		"cypress":
			parts.append([_cyl(0.04, 0.04, 0.15), up.call(0.07), Color(0.35, 0.25, 0.16)])
			parts.append([_sphere(0.16), Transform3D(Basis().scaled(Vector3(1.0, 3.2, 1.0)), Vector3(0, 0.62, 0)), Color(0.12, 0.26, 0.15)])
		"palm":
			parts.append([_cyl(0.04, 0.06, 0.8), Transform3D(Basis(Vector3.FORWARD, 0.15), Vector3(0.05, 0.4, 0)), Color(0.50, 0.38, 0.24)])
			for i in 5:
				var b := Basis(Vector3.UP, i * 1.256) * Basis(Vector3.RIGHT, 1.1)
				parts.append([_box(Vector3(0.1, 0.45, 0.02)), Transform3D(b, Vector3(0.1, 0.8, 0) + b * Vector3(0, 0.2, 0)), Color(0.22, 0.50, 0.20)])
		"fern":
			for i in 5:
				var b := Basis(Vector3.UP, i * 1.256) * Basis(Vector3.RIGHT, 0.9)
				parts.append([_box(Vector3(0.08, 0.35, 0.02)), Transform3D(b, b * Vector3(0, 0.15, 0)), Color(0.18, 0.42, 0.18)])
		"grass":
			for i in 6:
				var b := Basis(Vector3.UP, i * 1.05) * Basis(Vector3.RIGHT, 0.3)
				parts.append([_box(Vector3(0.03, 0.22, 0.01)), Transform3D(b, Vector3(0.08 * cos(i * 2.0), 0.1, 0.08 * sin(i * 2.0))), Color(0.55, 0.62, 0.28)])
		"mountain":
			parts.append([_cone(0.5, 1.4), up.call(0.7), Color(0.40, 0.38, 0.36)])
			parts.append([_cone(0.2, 0.45), up.call(1.18), Color(0.92, 0.94, 0.96)])
			parts.append([_cone(0.3, 0.8), Transform3D(Basis(), Vector3(0.35, 0.4, 0.2)), Color(0.36, 0.34, 0.32)])
	return _merge(parts)

static func randi_from(s: String) -> int:
	return absi(hash(s + Biomes.current))

static func _merge(parts: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in parts:
		var arrays: Array = (p[0] as PrimitiveMesh).get_mesh_arrays()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var xf: Transform3D = p[1]
		var col: Color = p[2]
		for i in idx:
			st.set_color(col)
			st.set_normal((xf.basis * norms[i]).normalized())
			st.add_vertex(xf * verts[i])
	var mesh := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	TileArt.grit(mat)   # the same light pixel grain as the other props
	mesh.surface_set_material(0, mat)
	return mesh

static func _cone(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 6
	c.rings = 1
	return c

static func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = 6
	c.rings = 1
	return c

static func _prism(r: float, h: float) -> CylinderMesh:
	var c := _cone(r, h)
	c.radial_segments = 4
	return c

static func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 8
	s.rings = 4
	return s

static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b
