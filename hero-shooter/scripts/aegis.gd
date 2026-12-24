class_name Aegis
extends Node3D
## The light in front of a raised shield (Achilles, Horus). It bends round its bearer as far as it protects them, turns with them,
## flares when struck, and frays as it runs out. Faint enough in the middle that you always see who stands behind it.
const LOOK := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform float left = 1.0; uniform float open = 0.0; uniform float struck = 0.0;
float grain(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(grain(i), grain(i + vec2(1, 0)), f.x), mix(grain(i + vec2(0, 1)), grain(i + vec2(1, 1)), f.x), f.y); }
void fragment(){
	vec2 p = (UV - 0.5) * vec2(2.3, 1.8);
	vec2 q = abs(p) - vec2(1.15, 0.9) * open + 0.42; float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.42;
	d += (1.0 - left) * 0.34 * soft(p * 5.0 + vec2(0.0, TIME * 0.7));
	if (d > 0.0) discard;
	float rim = smoothstep(-0.055, -0.03, d); float inner = smoothstep(-0.15, -0.135, d) * (1.0 - smoothstep(-0.12, -0.105, d));
	float r = length(p); float rings = smoothstep(0.03, 0.0, abs(r - 0.42)) + smoothstep(0.02, 0.0, abs(r - 0.5)) * 0.6;
	float ray = smoothstep(0.93, 1.0, cos(atan(p.y, p.x) * 12.0)) * smoothstep(0.52, 0.56, r) * smoothstep(0.8, 0.6, r);
	float wave = struck * smoothstep(0.16, 0.0, abs(r - (1.0 - struck) * 1.5));
	ALBEDO = mix(col.rgb, vec3(1.0), rim * 0.2 + struck * 0.35 + wave * 0.4);
	ALPHA = clamp(rim * 0.9 + inner * 0.4 + (rings + ray) * 0.22 + 0.07 + smoothstep(-0.5, 0.0, d) * 0.12 + struck * 0.14 + wave * 0.5, 0.0, 0.95);
}"
var f: Fighter
var on := false
var opened := 0.0; var struck := 0.0; var was := -1.0
var m := ShaderMaterial.new()

func _init(who: Fighter) -> void:
	f = who; name = "Shield"; m.shader = Fx._shader("aegis", LOOK)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); const N := 18
	var dot := func(i: int, up: int) -> void: var u := float(i) / N; var a := lerpf(-1.08, 1.08, u); st.set_uv(Vector2(u, 1 - up)); st.add_vertex(Vector3(sin(a) * 1.08, 0.2 + up * 1.8, -cos(a) * 1.08 - 0.02))
	for i in N: for c in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]: dot.call(i + c[0], c[1])
	var x := MeshInstance3D.new(); x.mesh = st.commit(); x.material_override = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x)
	scale = Vector3.ONE * maxf(1.0, who.d.h / 1.85); visible = false

func _process(dt: float) -> void:
	var held := on and f.alive and not f.is_player
	opened = move_toward(opened, 1.0 if held else 0.0, dt * (7.0 if held else 9.0)); visible = opened > 0.01
	if not visible: was = -1.0; return
	var most: float = f.d.alt.get("block", 300.0); var now: float = f.vars.get("shield", most)
	if was >= 0.0 and now < was - 0.5: struck = 1.0
	was = now; struck = maxf(0.0, struck - dt * 3.2); rotation.y = f.cmd.yaw
	var foe := f.match_.me != null and f.team != f.match_.me.team
	m.set_shader_parameter("col", Look.foe() if foe else Color(1, 0.84, 0.45)); m.set_shader_parameter("left", clampf(now / most, 0.0, 1.0)); m.set_shader_parameter("open", 1.0 - pow(1.0 - opened, 3.0)); m.set_shader_parameter("struck", struck)
