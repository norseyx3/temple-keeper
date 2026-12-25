class_name Jet
extends Node3D
## A flame that is poured: it leaves the head of the drill, licks along to whatever stops it and dies when nobody feeds it.
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform vec4 heart : source_color; uniform float full = 0.0; uniform float thin = 1.0; uniform float others = 0.0; uniform float seed = 0.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p, float n){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 j = vec2(mod(i.x + 1.0, n), i.y); i.x = mod(i.x, n); return mix(mix(h1(i), h1(j), f.x), mix(h1(i + vec2(0, 1)), h1(j + vec2(0, 1)), f.x), f.y); }
void fragment(){ float far = UV.y; float t = TIME + seed;   // far: 0 at the drill, 1 where the flame ends
	float n = soft(vec2(UV.x * 7.0, far * 2.6 - t * 6.5), 7.0) * 0.62 + soft(vec2(UV.x * 14.0, far * 5.0 - t * 10.0), 14.0) * 0.38;
	float body = n * 1.25 - 0.30 + 0.42 * pow(1.0 - far, 4.0) - far * 0.34 - (1.0 - full) * 0.9; body -= (1.0 - smoothstep(0.05, 0.75, abs(dot(normalize(NORMAL), normalize(VIEW))))) * 0.42; float e = max(fwidth(body), 0.01);
	float a = smoothstep(0.0, e, body); float mid = smoothstep(0.13, 0.13 + e, body); float hot = smoothstep(0.34, 0.34 + e, body);
	ALBEDO = mix(mix(pow(col.rgb, vec3(1.7)), col.rgb, mid), heart.rgb, hot);
	ALPHA = a * mix(0.45, 0.9, mid) * thin * smoothstep(0.35, 1.5, -VERTEX.z) * mix(1.0, 0.2 + 0.8 * smoothstep(1.5, 6.0, -VERTEX.z), others); }   // somebody else's fire never shuts the view of whoever stands in it"
var f: Fighter
var kept := 0.0
var full := 0.0
var long := 1.0
var want := 9.0
var mats: Array[ShaderMaterial] = []
var up: CPUParticles3D

static func hold(who: Fighter, reach: float) -> void:
	var j: Jet = who.get_node_or_null("Jet")
	if j == null: j = Jet.new(); j.name = "Jet"; j.f = who; who.add_child(j)
	j.kept = 0.18; j.want = reach

static func cone(c: Color, heart: Color, r0: float, r1: float, seed_: float) -> MeshInstance3D:   # one long, along -Z
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var around := 20; var along := 10
	for i in along + 1:
		var v := float(i) / along; var r := lerpf(r0, r1, pow(v, 0.72))
		for k in around + 1: var a := TAU * k / around; st.set_uv(Vector2(float(k) / around, v)); st.set_normal(Vector3(cos(a), sin(a), 0)); st.add_vertex(Vector3(cos(a) * r, sin(a) * r, -v))
	for i in along:
		for k in around: var q := i * (around + 1) + k; for x: int in [q, q + 1, q + around + 1, q + 1, q + around + 2, q + around + 1]: st.add_index(x)
	var x := MeshInstance3D.new(); x.mesh = st.commit(); var m := ShaderMaterial.new(); m.shader = Fx._shader("jet", CODE)
	m.set_shader_parameter("col", c); m.set_shader_parameter("heart", heart); m.set_shader_parameter("seed", seed_); x.material_override = m
	x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.extra_cull_margin = 12.0; return x

func _ready() -> void:
	top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for l in [[FireKits.TURQUOISE, Color(0.85, 1.0, 0.94), 0.10, 1.75, 0.0], [FireKits.GOLDEN, Color(1.0, 0.96, 0.78), 0.05, 0.85, 3.7]]:
		var x := cone(l[0], l[1], l[2], l[3], l[4]); add_child(x); mats.append(x.material_override)
	up = Effect.burst("fx_glow", FireKits.TURQUOISE.lightened(0.4), 14, 9.0, 0.09, 0.6); up.one_shot = false; up.explosiveness = 0.0; up.spread = 13.0; up.gravity = Vector3(0, 3.0, 0); up.direction = Vector3.FORWARD; add_child(up)

func _process(dt: float) -> void:
	kept -= dt; var on := kept > 0.0 and f.alive
	full = move_toward(full, 1.0 if on else 0.0, dt * (7.0 if on else 5.0)); long = lerpf(long, want, 1.0 - exp(-dt * 14.0)); up.emitting = on
	if full <= 0.0 and not on: queue_free(); return
	var eye := get_viewport().get_camera_3d(); var own: bool = eye != null and f == f.match_.me and eye.global_position.distance_to(f.head_pos()) < 1.5
	var from := f.body.tip() if f.body.staff > 0.0 else f.muzzle(); if own: from = eye.global_transform * Vector3(0.34, -0.26, -1.15)
	var to := f.cmd.aim_at - from; if own: to = eye.global_position - eye.global_basis.z * maxf(want, 3.0) - from
	if to.length() < 0.3: return
	global_position = from; look_at(from + to, Vector3.UP if absf(to.normalized().y) < 0.98 else Vector3.RIGHT)
	for i in 2: (get_child(i) as Node3D).scale = Vector3(1, 1, maxf(long, 0.6)) * Vector3(lerpf(0.55, 1.0, clampf(long / 9.0, 0.0, 1.0)), lerpf(0.55, 1.0, clampf(long / 9.0, 0.0, 1.0)), 1.0 if i == 0 else 0.86)
	for m in mats: m.set_shader_parameter("full", full); m.set_shader_parameter("thin", 0.5 if own else 0.95 if Fx.is_foe(f) else 0.5); m.set_shader_parameter("others", 0.0 if own else 1.0)
