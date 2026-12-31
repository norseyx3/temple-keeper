extends SceneTree
## Draws the dumps of tests/play.luau: godot --path ANY_PROJECT --script ABSOLUTE/look.gd -- a.json a.png b.json b.png
var made := {}
func _init() -> void: go()
func cf(a: Array) -> Transform3D: return Transform3D(Basis(Vector3(a[3], a[6], a[9]), Vector3(a[4], a[7], a[10]), Vector3(a[5], a[8], a[11])), Vector3(a[0], a[1], a[2]))
func go() -> void:
	var l := OS.get_cmdline_user_args(); root.size = Vector2i(1600, 900)
	for i in range(0, l.size(), 2):
		if not FileAccess.file_exists(l[i]): continue
		var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(l[i])); var w := Node3D.new(); root.add_child(w); made = {}
		var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.3, 0.35, 0.5); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(s.amb[0], s.amb[1], s.amb[2]); e.environment.ambient_light_energy = 1.0; w.add_child(e)
		var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-55, 35, 0); sun.shadow_enabled = true; sun.light_energy = 0.9; w.add_child(sun)
		for k in s.meshes:
			var m: Dictionary = s.meshes[k]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var col: bool = m.c.size() == m.v.size()
			for t in m.f.size() / 3: for o in [0, 2, 1]:
				var v: int = m.f[t * 3 + o]
				if col: st.set_color(Color(m.c[v * 3], m.c[v * 3 + 1], m.c[v * 3 + 2]))
				st.set_smooth_group(0); st.add_vertex(Vector3(m.v[v * 3], m.v[v * 3 + 1], m.v[v * 3 + 2]))
			st.index(); st.generate_normals(); made[k] = st.commit()
		for p in s.parts:
			var mi := MeshInstance3D.new(); var size := Vector3(p[2][0], p[2][1], p[2][2]); var t := cf(p[1])
			match p[0]:
				"b": var b := BoxMesh.new(); b.size = size; mi.mesh = b
				"s": var b := SphereMesh.new(); b.radial_segments = 16; b.rings = 8; mi.mesh = b; t.basis = t.basis * Basis.from_scale(size)
				"c": var b := CylinderMesh.new(); b.height = size.x; b.top_radius = size.y / 2; b.bottom_radius = size.y / 2; b.radial_segments = 32; mi.mesh = b; t.basis = t.basis * Basis(Vector3.BACK, -PI / 2)
				_: mi.mesh = made[p[0]]
			mi.transform = t; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(p[3][0], p[3][1], p[3][2], 1.0 - p[4])
			if p[4] > 0.01: mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			if p[5] == 1: mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			if p[5] == 2: mt.albedo_color.a = 0.25; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			if made.has(p[0]): mt.vertex_color_use_as_albedo = true; mt.vertex_color_is_srgb = true; if p[4] > 0.01: mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.material_override = mt; w.add_child(mi)
		var c := Camera3D.new(); c.transform = cf(s.cam); c.fov = s.fov; c.far = 2000; w.add_child(c); c.current = true
		for k in 4: await process_frame
		root.get_texture().get_image().save_png(l[i + 1]); w.queue_free(); await process_frame
	quit()
