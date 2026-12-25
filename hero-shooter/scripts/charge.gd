class_name Charge
extends Node
## (Never blend_add: this renderer adds such things once more for every lamp near them, until they are white.)
## Fire along the weapon of whoever hits harder just now, for the one who holds it and for everyone who should run from it.
const GOLD := Color(1.0, 0.70, 0.24)
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform vec3 col : source_color; uniform float amount = 0.0; uniform float grow = 0.01; varying vec3 w;
float h(vec3 p){ p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n(vec3 p){ vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y), mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float k = length(MODEL_MATRIX[0].xyz); VERTEX += NORMAL * grow * amount / max(k, 0.001); }
void fragment(){ float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.7); float a = n(w * 9.0 - vec3(0.0, TIME * 3.4, 0.0)); float b = n(w * 21.0 - vec3(TIME, TIME * 6.0, 0.0)); float lick = smoothstep(0.42, 0.72, a * 0.65 + b * 0.35);
 ALBEDO = mix(col, vec3(1.0, 0.95, 0.75), lick * 0.55); ALPHA = clamp(rim * 0.85 + lick * 0.70 + 0.06, 0.0, 0.95) * amount; }"
var on: Array[MeshInstance3D] = []
var mat: ShaderMaterial
var sparks: CPUParticles3D
var level := 0.0

static func make(root: Node, skip: Array, grow: float, spark: float) -> Charge:
	var c := Charge.new(); c.mat = ShaderMaterial.new(); c.mat.shader = Fx._shader("charged", CODE); c.mat.set_shader_parameter("col", GOLD); c.mat.set_shader_parameter("grow", grow)
	var big := 0.0; var home: MeshInstance3D
	for x: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if x in skip or x.mesh == null: continue
		var called := String(x.name); var inside: bool = x.get_parent().name == "weapon"
		if called.contains("hand") or called.contains("fist") or not inside and not ["knife", "shield", "disc"].any(func(w): return called.begins_with(w)): continue
		var skin := x.mesh.surface_get_material(0) if x.mesh.get_surface_count() else null
		if skin and "glow" in skin.resource_name: continue   # already burning
		c.on.append(x); var s := x.get_aabb().size.length() * x.transform.basis.get_scale().x
		if s > big: big = s; home = x
	if home and not Fx.off:
		var p := CPUParticles3D.new(); var b := home.get_aabb(); p.amount = 14; p.lifetime = 0.7; p.emitting = false; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = b.size * 0.5; p.position = b.get_center()
		p.direction = Vector3.UP; p.spread = 25.0; p.gravity = Vector3(0, 1.6, 0); p.initial_velocity_min = 0.2; p.initial_velocity_max = 0.7; p.scale_amount_min = 0.4; p.scale_amount_max = 1.0
		var q := SphereMesh.new(); q.radius = spark; q.height = spark * 2.0; q.radial_segments = 6; q.rings = 3; q.material = Fx.glow(GOLD); p.mesh = q; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; home.add_child(p); c.sparks = p
	return c

func run(dt: float, want: bool) -> void:
	var was := level; level = move_toward(level, 1.0 if want else 0.0, dt * (5.0 if want else 2.5))
	if level == was: return
	if was == 0.0 or level == 0.0: for x in on: if is_instance_valid(x): x.material_overlay = mat if level > 0.0 else null
	mat.set_shader_parameter("amount", level)
	if is_instance_valid(sparks): sparks.emitting = want
