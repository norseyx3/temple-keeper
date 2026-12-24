class_name Effect
## Cartoon effects made of the shared fx_ pictures. Everything returned is a node to add and place; one_shot ones start at once.
static var dir := "res://art/effects/"
static var shader: Shader
static var mats := {}
static var fading: Gradient

static func mat(n: String, heat := 0.5, glow := 1.0, flat := false) -> ShaderMaterial:
	var key := [n, heat, glow, flat]
	if not mats.has(key):
		if shader == null: shader = load("res://art/effects/effect.gdshader")
		var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("pic", load(dir + n + ".png")); m.set_shader_parameter("heat", heat); m.set_shader_parameter("glow", glow); m.set_shader_parameter("flat_on", flat)
		if n in ["fx_flame", "fx_smoke"]: m.set_shader_parameter("frames", Vector2(4, 4))
		mats[key] = m
	return mats[key]

static func _many(n: String, size: float, amount: int, life: float, heat := 0.5, glow := 1.0) -> CPUParticles3D:
	var p := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2(size, size); q.material = mat(n, heat, glow); p.mesh = q
	p.amount = amount; p.lifetime = life; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return p
static func _curve(l: Array) -> Curve:
	var c := Curve.new(); for v in l: c.add_point(v)
	return c

static func smoke(size: float, c: Color, amount := 8, once := true) -> CPUParticles3D:   # puffs that swell and are eaten away
	var p := _many("fx_smoke", size, amount, 0.9, 0.5); p.one_shot = once; p.explosiveness = 0.9 if once else 0.0; p.emitting = true; p.color = c; p.direction = Vector3.UP; p.spread = 80.0; p.initial_velocity_min = 0.6 * size; p.initial_velocity_max = 1.8 * size
	p.gravity = Vector3(0, 0.5, 0); p.damping_min = 1.0; p.damping_max = 2.0; p.anim_speed_min = 1.0; p.anim_speed_max = 1.0; p.angle_min = -40; p.angle_max = 40; p.scale_amount_min = 0.6; p.scale_amount_max = 1.1
	if fading == null: fading = Gradient.new(); fading.set_color(0, Color.WHITE); fading.set_color(1, Color(1, 1, 1, 0)); fading.set_offset(0, 0.35); fading.set_offset(1, 0.8)   # gone before only odd scraps of it are left
	p.color_ramp = fading; return p

static func burst(n: String, c: Color, amount := 10, speed := 4.0, size := 0.3, life := 0.5) -> CPUParticles3D:   # fx_spark, fx_petal, fx_leaf, fx_drop, fx_glow
	var p := _many(n, size, amount, life, 0.7, 1.1); p.one_shot = true; p.explosiveness = 0.95; p.emitting = true; p.color = c; p.direction = Vector3.UP; p.spread = 180.0; p.initial_velocity_min = speed * 0.5; p.initial_velocity_max = speed; p.gravity = Vector3(0, -5, 0)
	p.angle_max = 360; p.angular_velocity_min = -200; p.angular_velocity_max = 200; p.scale_amount_min = 0.6; p.scale_amount_max = 1.2; p.scale_amount_curve = _curve([Vector2(0, 1), Vector2(0.5, 0.9), Vector2(1, 0)]); return p

static func one(n: String, size: Vector2, c: Color, flat := false, heat := 0.5) -> MeshInstance3D:   # a single picture: fx_hit, fx_ring, fx_slash, fx_cloud_1 to 3, fx_bolt, fx_bubble
	var mi := MeshInstance3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		st.set_color(c); st.set_uv(v); st.set_normal(Vector3.UP if flat else Vector3.BACK); var a := (v - Vector2(0.5, 0.5)) * size; st.add_vertex(Vector3(a.x, 0, a.y) if flat else Vector3(a.x, -a.y, 0))
	mi.mesh = st.commit(); mi.material_override = mat(n, heat, 1.1, flat); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi
