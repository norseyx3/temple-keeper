class_name Jungle
## Everything that grows over the Black Road: moss is in the paint of the stones, the rest is planted here. None of it stops anyone, and nothing tall stands where people fight.
const LEAF := "shader_type spatial; render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
uniform vec3 young : source_color; uniform vec3 old : source_color; uniform float pairs = 11.0; uniform float slant = 1.4; uniform float sway = 0.05; varying vec3 w0;
void vertex(){ w0 = MODEL_MATRIX[3].xyz; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float k = UV.y * UV.y * sway; VERTEX += vec3(sin(TIME * 1.3 + w.x * 0.7 + w.z * 0.4), sin(TIME * 1.7 + w.z) * 0.6, cos(TIME * 1.1 + w.z * 0.6)) * k; }
void fragment(){ float x = abs(UV.x); float wide = sin(3.1416 * pow(clamp(UV.y * 0.94 + 0.06, 0.0, 1.0), 0.72)); if (x > max(wide, 0.06)) discard;
 float v = UV.y * pairs - x * slant; float f = abs(fract(v) - 0.5) * 2.0; float rib = smoothstep(0.07, 0.03, x); if (rib < 0.5 && f > 1.02 - 0.62 * pow(x / max(wide, 0.01), 2.2)) discard;
 vec3 c = mix(old, young, smoothstep(0.0, 0.9, UV.y)); c *= 0.80 + 0.22 * (1.0 - f) + 0.12 * sin(w0.x * 3.0 + w0.z * 5.0); c = mix(c, young * 1.2, rib * 0.5); ALBEDO = c; ROUGHNESS = 0.9; BACKLIGHT = young * 0.35; NORMAL = normalize(mix(NORMAL * (FRONT_FACING ? 1.0 : -1.0), (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.65)); }"
const BEAM := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;
uniform vec3 col : source_color; uniform vec3 way; uniform float half_wide = 3.0; varying float phase;
void vertex(){ vec3 mid = MODEL_MATRIX[3].xyz + way * (UV.y - 0.5) * 30.0; vec3 side = normalize(cross(way, CAMERA_POSITION_WORLD - mid)); vec3 w = mid + side * (UV.x * 2.0 - 1.0) * half_wide; phase = MODEL_MATRIX[3].x; VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = vec3(0.0, 0.0, 1.0); }
void fragment(){ float x = UV.x * 2.0 - 1.0; float body = pow(1.0 - x * x, 2.0) * (0.75 + 0.25 * sin(x * 9.0 + phase + TIME * 0.2)); ALBEDO = col; ALPHA = body * smoothstep(3.0, 14.0, -VERTEX.z) * smoothstep(0.0, 0.4, UV.y) * smoothstep(0.0, 0.25, 1.0 - UV.y) * 0.46; }"   # sunlight that has found a way through the leaves

static func _leaf(young: Color, old: Color, pairs: float, slant: float, sway: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Fx._shader("leaf", LEAF)
	m.set_shader_parameter("young", young); m.set_shader_parameter("old", old); m.set_shader_parameter("pairs", pairs); m.set_shader_parameter("slant", slant); m.set_shader_parameter("sway", sway); return m

## A ring of long leaves that rise, bend over and hang: [how many, length, rise, drop, half width, turn]
static func crown(rings: Array, m: Material, N := 7) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for g in rings:
		for i in int(g[0]):
			var a: float = TAU * i / g[0] + g[5] + 0.25 * sin(i * 4.1); var long: float = g[1] * (1.0 + 0.16 * sin(i * 2.7)); var d := Vector3(sin(a), 0, cos(a)); var side := Vector3(cos(a), 0, -sin(a)); var line := []
			for k in N + 1: var t := float(k) / N; line.append(d * long * (t - 0.16 * t * t * t) + Vector3.UP * (g[2] * sin(minf(t * 1.9, 1.57)) - g[3] * t * t))
			for k in N:
				for q in [[k, -1], [k + 1, -1], [k + 1, 0], [k, -1], [k + 1, 0], [k, 0], [k, 0], [k + 1, 0], [k + 1, 1], [k, 0], [k + 1, 1], [k, 1]]:
					st.set_uv(Vector2(q[1], float(q[0]) / N)); st.set_normal(Vector3.UP); st.add_vertex(line[q[0]] + side * float(q[1]) * g[4] - Vector3.UP * absf(q[1]) * g[4] * 0.35)
	st.generate_normals(); var made := st.commit(); made.surface_set_material(0, m); return made

static func _many(on: Node3D, mesh: Mesh, all: Array, shadow := false, room := 30.0) -> void:   # the same plant many times over, in squares so what is behind you costs nothing
	var tiles := {}
	for t: Transform3D in all:
		var k := Vector2i(floori(t.origin.x / room), floori(t.origin.z / room))
		if not tiles.has(k): tiles[k] = []
		tiles[k].append(t)
	for k in tiles:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = tiles[k].size()
		for i in tiles[k].size(): mm.set_instance_transform(i, tiles[k][i])
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; on.add_child(x)

static func plant(a: Arena) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 12
	var ferns := []; var fronds := []; var trees: Array[Vector3] = []; var vines: Array[Vector3] = []
	for r in a.rows: for c in a.cols:
		var ch := a.at(c, r); var p := a.pos(c, r)
		if ch == "#":
			if a._hall(c, r, 2): continue
			var top := a._top(c, r); var room := a._deep(c, r)
			if room >= 2 and rng.randf() < (0.30 if room > 2 else 0.2):   # trees stand on the walls, never on the paths
				var kind := rng.randf(); var gap := 11.0 if kind < 0.3 else 5.0; var at_ := p + Vector3(rng.randf_range(-0.5, 0.5), top - 0.2, rng.randf_range(-0.5, 0.5))
				if not trees.any(func(q): return Vector2(q.x - at_.x, q.z - at_.z).length() < gap):
					trees.append(at_)
					if kind < 0.3: Arena.put(a, "ceiba", at_ - Vector3.UP * 0.5, rng.randf() * TAU, rng.randf_range(0.62, 0.95))
					elif kind < 0.75:
						var k := rng.randf_range(0.8, 1.25); var turn := rng.randf() * TAU; Arena.put(a, "palm", at_, turn, k)
						fronds.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * k), at_ + Basis(Vector3.UP, turn) * Vector3(1.25, 8.0, 0.25) * k))
					else: Arena.put(a, "bigleaf", at_, rng.randf() * TAU, rng.randf_range(2.0, 3.0))
			if room >= 1 and room < 4 and rng.randf() < 0.3: ferns.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.0, 1.7)), p + Vector3(0, top, 0)))
			for i in 4:
				var d: Vector2i = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)][i]; var next := a.at(c + d.x, r + d.y)
				if next in ["#", "S", "s", "_"] or a._hall(c + d.x, r + d.y, 1) or a.covered.has([Vector2i(c, r), i]): continue
				var face := p + Vector3(d.x, 0, d.y) * (Arena.T * 0.5); var turn := Arena.yaw_to(Vector3.ZERO, Vector3(d.x, 0, d.y))
				if rng.randf() < 0.55 and not vines.any(func(q): return q.distance_to(face) < 3.4) and not a.hung.any(func(q): return Vector2(q.x - face.x, q.z - face.z).length() < 2.6):
					vines.append(face); Arena.put(a, "vine", face + Vector3.UP * (top + 0.05), turn, rng.randf_range(0.85, 1.15))
		elif ch in [".", ","] and not a._hall(c, r, 1) and not a.in_any_room(c, r):
			for d: Vector2i in Arena.DIR.values():   # at the foot of a wall, up against it
				if a.at(c + d.x, r + d.y) != "#" or rng.randf() > 0.42 or a.covered.has([Vector2i(c + d.x, r + d.y), [Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0)].find(d)]): continue
				var side := Vector3(-d.y, 0, d.x) * rng.randf_range(-0.7, 0.7); var foot := p + Vector3(d.x, 0, d.y) * 0.72 + side
				if a._front_near(foot): continue
				var corner: bool = a.at(c + d.y, r + d.x) == "#" or a.at(c - d.y, r - d.x) == "#"
				if corner and rng.randf() < 0.7: Arena.put(a, "bigleaf", foot, rng.randf() * TAU, rng.randf_range(0.7, 0.95))
				else: ferns.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.0)), foot))
	var fallen: Array[Vector3] = []; var racks: Array[Vector3] = []
	for r in a.rows: for c in a.cols:
		var ch := a.at(c, r); var inside: bool = a._hall(c, r, 1)
		if not ch in ["#", "4", "5"]: continue
		for i in 4:
			var d: Vector2i = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)][i]; var next := a.at(c + d.x, r + d.y); var along := Vector2i(absi(d.y), absi(d.x))
			if not next in [".", ",", "p"] or a.covered.has([Vector2i(c, r), i]) or not [1, -1].all(func(q): return a.at(c + along.x * q, r + along.y * q) == ch and a.at(c + along.x * q + d.x, r + along.y * q + d.y) in [".", ",", "p"]): continue   # a stretch of plain wall three squares long
			var face := a.pos(c, r) + Vector3(d.x, 0, d.y) * (Arena.T * 0.5); var turn := Arena.yaw_to(Vector3.ZERO, Vector3(d.x, 0, d.y))
			if a._front_near(face) or a.hung.any(func(q): return Vector2(q.x - face.x, q.z - face.z).length() < 4.6): continue
			if ch != "#":
				if inside and not racks.any(func(q): return q.distance_to(face) < 9.0): racks.append(face); Arena.put(a, "skullrack", face + Vector3(d.x, 0, d.y) * 0.1 + Vector3.UP * 1.5, turn, 1.15)
			elif rng.randf() < 0.5 and not fallen.any(func(q): return q.distance_to(face) < 15.0):
				var high := (Arena.ROOF - 3.0) if inside else a._top(c, r); fallen.append(face); Arena.put(a, "roots", face + Vector3(d.x, 0, d.y) * 0.12, turn, high / 9.2)
	_many(a, crown([[8, 0.95, 0.55, 0.62, 0.17, 0.0], [5, 0.6, 0.72, 0.3, 0.13, 0.4]], _leaf(Color(0.40, 0.58, 0.27), Color(0.10, 0.27, 0.17), 13.0, 1.6, 0.05)), ferns)
	_many(a, crown([[9, 4.4, 1.5, 3.4, 0.62, 0.0], [6, 3.4, 2.2, 1.7, 0.52, 0.3]], _leaf(Color(0.42, 0.56, 0.24), Color(0.13, 0.30, 0.16), 24.0, 2.2, 0.35)), fronds, true)
	for s in a.info.get("beams", []):   # [column, row, how wide]
		var m := ShaderMaterial.new(); m.shader = Fx._shader("sunbeam", BEAM); m.set_shader_parameter("col", Color(1.0, 0.93, 0.66))
		var down := Basis.from_euler(Vector3(deg_to_rad(-52), deg_to_rad(35), 0)) * Vector3.FORWARD; m.set_shader_parameter("way", down); m.set_shader_parameter("half_wide", s[2])
		var mi := MeshInstance3D.new(); mi.mesh = QuadMesh.new(); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = a.pos(s[0], s[1]) - down * 14.0; mi.custom_aabb = AABB(Vector3.ONE * -18.0, Vector3.ONE * 36.0); a.add_child(mi)
	var fall := CPUParticles3D.new(); fall.amount = 70; fall.lifetime = 12.0; fall.preprocess = 12.0; fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; fall.emission_box_extents = Vector3(a.cols * 0.7, 1.0, a.rows * 0.7); fall.position.y = 15.0
	fall.gravity = Vector3(0, -0.04, 0); fall.direction = Vector3(0.4, -1, 0.2); fall.spread = 25.0; fall.initial_velocity_min = 0.9; fall.initial_velocity_max = 1.5; fall.angular_velocity_min = -90.0; fall.angular_velocity_max = 90.0; fall.angle_max = 360.0
	var leaf := QuadMesh.new(); leaf.size = Vector2(0.16, 0.09); var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.56, 0.62, 0.26); lm.cull_mode = BaseMaterial3D.CULL_DISABLED; leaf.material = lm; fall.mesh = leaf; fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.add_child(fall)
