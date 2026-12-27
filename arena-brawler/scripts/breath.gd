class_name Breath
extends Node3D
## Fire, poison or sand from somebody's mouth: it stays at the mouth, turns with the head, and lies on the floor as far as it burns.
const LOOKS := {"fafnir": [Color(0.95, 1, 0.6), Color(0.6, 0.85, 0.2), Color(0.2, 0.42, 0.16)], "asag": [Color(1, 0.95, 0.55), Color(0.85, 0.65, 0.12), Color(0.42, 0.36, 0.14)], "set": [Color(1, 0.93, 0.7), Color(0.88, 0.62, 0.3), Color(0.55, 0.32, 0.16)]}
const FORGE := [Color(1, 0.97, 0.7), Color(1, 0.62, 0.15), Color(0.75, 0.2, 0.08)]
const FLOOR := "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled; uniform vec4 col : source_color; uniform vec4 side : source_color; uniform float k = 0.0; varying vec3 v; void vertex(){ v = VERTEX; }
void fragment(){ float r = length(v.xz); float run = fract(r * 2.2 - TIME * 3.0); float edge = max(smoothstep(0.93, 0.97, r), smoothstep(0.86, 0.95, abs(UV.x * 2.0 - 1.0))); float lick = smoothstep(0.55, 0.9, run + 0.18 * sin(UV.x * 40.0 + TIME * 9.0)); ALBEDO = mix(col.rgb, side.rgb, edge); ALPHA = k * (0.2 + 0.22 * lick + 0.55 * edge) * smoothstep(0.08, 0.2, r); }"
var who: Fighter; var left := 0.0; var reach := 0.0; var cone := 0.0; var jet: CPUParticles3D; var fan: MeshInstance3D; var paint: ShaderMaterial; var k := 0.0
static var fans := {}

static func _fan(deg: float) -> Mesh:
	if not fans.has(deg):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 24; var half := deg_to_rad(deg) * 0.5
		for i in n: for r in 5: for c in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]: var u := float(i + c[0]) / n; var d: float = (r + c[1]) / 5.0; var a := lerpf(-half, half, u); st.set_uv(Vector2(u, d)); st.add_vertex(Vector3(sin(a) * d, 0, -cos(a) * d))
		fans[deg] = st.commit()
	return fans[deg]

static func make(f: Fighter, far: float, wide: float, side: Color) -> Breath:
	var o := Breath.new(); o.who = f; o.reach = far; o.cone = wide; var l: Array = LOOKS.get(f.b.hero, FORGE)
	var p := Effect.fire(1.0); p.mesh = (p.mesh as QuadMesh).duplicate(); (p.mesh as QuadMesh).size = Vector2.ONE * 1.25; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINT; p.local_coords = true; p.amount = 46; p.one_shot = false; p.explosiveness = 0.0; p.lifetime = 0.42
	p.direction = Vector3.FORWARD; p.spread = wide * 0.5; p.flatness = 0.75; p.gravity = Vector3(0, 1.6, 0); p.initial_velocity_min = far / 0.42 * 0.72; p.initial_velocity_max = far / 0.42 * 1.05; p.scale_amount_min = 0.7; p.scale_amount_max = 1.35
	if f.b.hero == "set": var sand := Effect.smoke(1.3, Color.WHITE, 46, false); p.mesh = sand.mesh; p.material_override = sand.material_override; p.anim_speed_min = 1.0; p.anim_speed_max = 1.0; sand.free()
	var g := Gradient.new(); g.colors = PackedColorArray(l); g.offsets = PackedFloat32Array([0.0, 0.4, 1.0]); p.color_ramp = g; var cu := Curve.new(); cu.add_point(Vector2(0, 0.35)); cu.add_point(Vector2(0.6, 1)); cu.add_point(Vector2(1, 0.15)); p.scale_amount_curve = cu
	o.jet = p; o.add_child(p); p.emitting = true
	o.paint = ShaderMaterial.new(); o.paint.shader = Fx._shader("breath", FLOOR); o.paint.set_shader_parameter("col", l[1]); o.paint.set_shader_parameter("side", side)
	o.fan = MeshInstance3D.new(); o.fan.mesh = _fan(snappedf(wide, 1.0)); o.fan.material_override = o.paint; o.fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.fan.scale = Vector3(far, 1, far); o.add_child(o.fan); return o

func _process(dt: float) -> void:
	if who == null or not is_instance_valid(who): queue_free(); return
	left -= dt; var on := left > 0.0 and who.b.alive and not who.b.helpless(); k = move_toward(k, 1.0 if on else 0.0, dt * (10.0 if on else 5.0)); jet.emitting = on
	position = Vector3(who.position.x, 0.0, who.position.z); rotation.y = Fighter.yaw_of(who.b.face); jet.position = Vector3(0, who.b.d.h * 0.62, -0.45); fan.position.y = 0.07; paint.set_shader_parameter("k", k); visible = who.visible
	if not on and k <= 0.0 and left < -0.6: queue_free()
