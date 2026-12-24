class_name Ward
extends Node3D
## What protects or drives a champion, to be seen on them: a pale bubble for a shield, golden scales that throw shots back,
## amber bands that close in on whoever is about to answer a blow, red flames for fury, wind for haste, leaves for slow mending, a bronze wall on the side that is guarded, stone stakes round whoever cannot be moved.
const SHELL := "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 col : source_color; uniform int kind = 0; uniform float k = 0.0; uniform float hit = 0.0;
varying vec3 v; void vertex(){ v = VERTEX; }
float comb(vec2 p){ p.x *= 1.1547; p.y += mod(floor(p.x), 2.0) * 0.5; p = abs(mod(p, 1.0) - 0.5); return abs(max(p.x * 1.5 + p.y, p.y * 2.0) - 1.0); }
void fragment(){ float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.4); vec3 c = col.rgb; float edge = smoothstep(0.3, 0.5, f); float a = f * 0.75 + edge * 0.35 + 0.12; c = mix(c, vec3(1.0), edge * 0.3);
 if (kind == 0) { float s = sin(UV.y * 7.0 + UV.x * 6.2832 - TIME * 1.3); a += smoothstep(0.7, 0.95, s) * 0.24; }
 else if (kind == 1) { float e = 1.0 - smoothstep(0.04, 0.16, comb(UV * vec2(15.0, 7.0) + vec2(TIME * 0.35, 0.0))); a += e * 0.7 * (0.5 + f) + 0.05; c = mix(c, vec3(1.0, 0.97, 0.82), e * 0.6); }
 else if (kind == 2) { float y = UV.y - 0.5; float b = fract(abs(y) * 5.0 + TIME * 1.7); float e = smoothstep(0.0, 0.08, b) * (1.0 - smoothstep(0.3, 0.42, b)); a = f * 0.75 + edge * 0.25 + e * 0.85 * (0.65 + 0.35 * f) + 0.08; c = mix(c, vec3(1.0, 0.93, 0.7), e * 0.35); }
 if (kind == 3) { float front = smoothstep(-0.16, -0.26, v.z); float rim = smoothstep(-0.44, -0.24, v.z); float e = 1.0 - smoothstep(0.04, 0.14, comb(UV * vec2(12.0, 5.0))); a = front * (0.42 + rim * 0.6 + e * 0.45); c = mix(col.rgb, vec3(1.0, 0.93, 0.75), max(rim, e) * 0.6); }
 else if (kind == 4) { float low = smoothstep(-0.2, -0.26, v.y); float bar = smoothstep(0.25, 0.4, abs(fract(UV.x * 9.0) - 0.5)); a = low * (0.12 + 0.7 * bar); }
 a += hit * (0.25 + 0.4 * f); ALBEDO = mix(c, vec3(1.0), hit * 0.5); ALPHA = clamp(a * k, 0.0, 0.92); }"
const FLAME := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; uniform float k = 0.0;
void fragment(){ float y = 1.0 - UV.y * 2.0; float a = UV.x * 6.2832; float n = sin(a * 5.0 + TIME * 3.1) * 0.5 + sin(a * 8.0 - TIME * 4.3) * 0.3 + sin(a * 13.0 + TIME * 6.0) * 0.2; float top = 0.66 + n * 0.34 + 0.08 * sin(TIME * 9.0 + a * 3.0);
 float body = 1.0 - smoothstep(top - 0.05, top, y); float core = 1.0 - smoothstep(top * 0.55 - 0.08, top * 0.55, y); ALBEDO = mix(vec3(0.95, 0.2, 0.12), vec3(1.0, 0.66, 0.22), core); ALPHA = body * k * mix(0.8, 0.4, y) * (FRONT_FACING ? 0.6 : 1.0); }"
const WIND := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; uniform float k = 0.0; uniform float at = 0.0;
void fragment(){ float x = UV.x; float run = fract(TIME * 1.9 + at); float w = 1.0 - abs(UV.y - 0.5) * 2.0; float a = smoothstep(run - 0.55, run, x) * (1.0 - smoothstep(run, run + 0.08, x)) * smoothstep(1.0, 0.7, x); ALBEDO = vec3(0.93, 0.98, 1.0); ALPHA = a * smoothstep(0.0, 0.5, w) * 0.7 * k; }"
const LOOK := {"shield": [0, Color(0.36, 0.7, 1.0)], "aegis": [1, Color(1.0, 0.8, 0.35)], "counter": [2, Color(1.0, 0.5, 0.1)], "block": [3, Color(0.86, 0.6, 0.28)], "steady": [4, Color(0.86, 0.8, 0.68)], "styx": [0, Color(0.36, 0.5, 0.95)], "prophecy": [0, Color(1.0, 0.86, 0.45)]}   # the river that hardened Achilles is dark blue; whoever cannot fall is golden
static var ball: SphereMesh; static var tube: CylinderMesh; static var ribbon: QuadMesh
var parts := {}          # what is shown -> [node, material, how much of it is there]
var leaves: CPUParticles3D
var had := 0.0; var left := 0.0; var hit := 0.0

func _part(n: String) -> Array:
	if parts.has(n): return parts[n]
	var o: Node3D; var m := ShaderMaterial.new()
	if LOOK.has(n):
		if ball == null: ball = SphereMesh.new(); ball.radius = 1.0; ball.height = 2.0; ball.radial_segments = 40; ball.rings = 20
		var mi := MeshInstance3D.new(); mi.mesh = ball; m.shader = Fx._shader("ward", SHELL) if LOOK[n][0] < 3 else Fx._shader("wall", SHELL.replace("unshaded,", "unshaded, cull_disabled,")); m.set_shader_parameter("kind", LOOK[n][0]); m.set_shader_parameter("col", LOOK[n][1]); mi.material_override = m; o = mi
	elif n == "fury":
		if tube == null: tube = CylinderMesh.new(); tube.top_radius = 1.12; tube.bottom_radius = 0.86; tube.height = 1.0; tube.cap_top = false; tube.cap_bottom = false; tube.radial_segments = 32; tube.rings = 1
		var mi := MeshInstance3D.new(); mi.mesh = tube; m.shader = Fx._shader("fury", FLAME); mi.material_override = m; o = mi
	else:
		if ribbon == null: ribbon = QuadMesh.new(); ribbon.size = Vector2(1.7, 0.1)
		o = Node3D.new(); m.shader = Fx._shader("wind", WIND)
		for i in 4: var mi := MeshInstance3D.new(); mi.mesh = ribbon; var own := m.duplicate() as ShaderMaterial; own.set_shader_parameter("at", i * 0.27); mi.material_override = own; mi.position = Vector3([-0.42, 0.38, -0.2, 0.5][i], [0.45, 0.8, 1.35, 1.6][i], 1.25); mi.rotation = Vector3(-0.9, PI / 2, 0); o.add_child(mi)
	for mi in [o] + o.get_children(): if mi is MeshInstance3D: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o); parts[n] = [o, m, 0.0]; return parts[n]

func tick(f: Fighter, dt: float) -> void:
	var b := f.b; var out := not b.alive or f.foe and b.has("hide"); var tall: float = b.d.h * Fighter.BIG; hit = maxf(0.0, hit - dt * 5.0)
	var now := b.amount("shield")
	if now < had - 0.5 and b.has("shield"): hit = 1.0
	elif had > 0.5 and not b.has("shield") and b.alive and left > 0.15 and not out: Fx.burst(f.match_, f.position + Vector3.UP * tall * 0.55, Color(0.8, 0.93, 1.0), 14, 5.0, 0.16)   # broken, not run out
	had = now; left = b.st.shield.t if b.has("shield") else 0.0
	for n: String in ["shield", "styx", "prophecy", "aegis", "counter", "block", "steady", "fury", "haste"]:
		var on: bool = b.has(n) and not out and not (n in ["shield", "styx", "prophecy"] and (b.has("aegis") or b.has("counter"))) and not (n == "steady" and b.has("styx")) and not (n == "shield" and (b.has("styx") or b.has("prophecy")))   # one shell at a time: the one that matters most
		if n == "haste" and on: on = f.velocity.length() > 2.0
		if not on and not parts.has(n): continue
		var p := _part(n); var was: float = p[2]; p[2] = move_toward(was, 1.0 if on else 0.0, dt * (9.0 if on else 6.0)); var k: float = p[2]; var o: Node3D = p[0]; o.visible = k > 0.01 and not out
		if not o.visible: continue
		var much := clampf(0.6 + now / 90.0, 0.6, 1.0) if n == "shield" else 1.0
		if n in LOOK and b.has(n) and b.st[n].t < 0.45: much *= 0.65 + 0.35 * sin(b.st[n].t * 40.0)   # about to end
		if n == "haste": for mi in o.get_children(): (mi.material_override as ShaderMaterial).set_shader_parameter("k", k)
		else: (p[1] as ShaderMaterial).set_shader_parameter("k", k * much)
		if LOOK.has(n):
			var wide := maxf(b.r + 0.42, tall * 0.43); var pop := 1.0 + 0.22 * sin(minf(k, 1.0) * PI) if on else 1.0 + 0.12 * (1.0 - k); o.scale = Vector3(wide, tall * 0.62, wide) * pop * (0.7 + 0.3 * k); o.position.y = tall * 0.52; o.rotation.y = f.cmd.yaw if n == "block" else o.rotation.y + dt * 0.5
			(p[1] as ShaderMaterial).set_shader_parameter("hit", hit if n == "shield" else 0.0)
		elif n == "fury": var wide := maxf(b.r + 0.42, tall * 0.36); o.scale = Vector3(wide, tall * 0.8, wide); o.position.y = tall * 0.4 - f.height
		else: o.rotation.y = lerp_angle(o.rotation.y, atan2(-f.velocity.x, -f.velocity.z), 1.0 - exp(-dt * 14.0))
	var heals := b.has("regen") and not out
	if heals and leaves == null:
		leaves = Effect.burst("fx_leaf", Color(0.55, 0.95, 0.5), 6, 0.5, 0.3, 1.1); leaves.one_shot = false; leaves.explosiveness = 0.0; leaves.gravity = Vector3(0, 1.1, 0); leaves.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; leaves.emission_box_extents = Vector3(0.55, 0.3, 0.55); leaves.position.y = 0.5; add_child(leaves)
	if leaves: leaves.emitting = heals
