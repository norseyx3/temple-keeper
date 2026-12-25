class_name River
extends MeshInstance3D
## The river that runs with Charon: it rises just ahead, lies as broad as it sweeps foes away, and sinks into the ground behind.
const LONG := 1.5     # seconds a stretch of it stands
const AHEAD := 3.6    # metres it runs before the ferryman
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, cull_front, depth_draw_never, shadows_disabled;
uniform vec3 col : source_color;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment(){ float x = abs(UV.x); vec2 p = vec2(UV.x * 2.6, UV.y * 0.55 + TIME * 1.9); float n = soft(p) * 0.6 + soft(p * vec2(2.3, 2.0) + 7.0) * 0.4;
 float line = smoothstep(0.045, 0.02, abs(n - 0.52)) + smoothstep(0.03, 0.012, abs(n - 0.66)); float crest = smoothstep(0.80, 0.93, x + (n - 0.5) * 0.28);
 vec3 c = mix(col * 0.35, col * 0.85, n); c = mix(c, mix(col, vec3(1.0), 0.55), clamp(line, 0.0, 1.0)); c = mix(c, vec3(0.93, 1.0, 0.98), max(crest, smoothstep(0.72, 0.95, COLOR.g)));
 float near = smoothstep(1.2, 3.4, length(VERTEX)); ALBEDO = c; ALPHA = COLOR.a * mix(0.66, 0.95, max(crest, clamp(line, 0.0, 1.0))) * near * smoothstep(1.0, 0.96, x); }"
const ACROSS := [[-1.0, 0.03], [-0.9, 0.87], [-0.8, 0.76], [-0.7, 0.29], [-0.6, 0.15], [-0.5, 0.13], [-0.4, 0.12], [-0.3, 0.11], [-0.2, 0.10], [-0.1, 0.10], [0.0, 0.10], [0.1, 0.10], [0.2, 0.10], [0.3, 0.11], [0.4, 0.12], [0.5, 0.13], [0.6, 0.15], [0.7, 0.29], [0.8, 0.76], [0.9, 0.87], [1.0, 0.03]]   # [place, height]
var f: Fighter
var secs := 3.0
var wide := 2.9
var t := 0.0
var run := 0.0
var path: Array = []   # [when, middle of the bed, way, metres run]
var im := ImmediateMesh.new()

static func with(who: Fighter, for_: float) -> void:
	var r := River.new(); r.f = who; r.secs = for_; who.match_.add_child(r)

func _ready() -> void:
	var s := ShaderMaterial.new(); s.shader = Fx._shader("river", CODE); s.set_shader_parameter("col", f.d.color.lerp(Look.foe(), 0.45) if Fx.is_foe(f) else f.d.color)
	mesh = im; material_override = s; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; top_level = true; global_transform = Transform3D.IDENTITY; extra_cull_margin = 30.0

func _bed(p: Vector3) -> Vector3:
	var hit := f.match_.wall(p + Vector3.UP * 1.2, p + Vector3.DOWN * 5.0); return hit.position if hit else p

func _process(dt: float) -> void:
	t += dt
	if not is_instance_valid(f) or t > secs + LONG: queue_free(); return
	var flat := f.velocity * Vector3(1, 0, 1); var way: Vector3 = flat.normalized() if flat.length() > 1.0 else path[-1][2] if not path.is_empty() else f.facing() * Vector3(1, 0, 1)
	var on := t < secs and f.alive
	if on and (path.is_empty() or (path[-1][1] as Vector3).distance_to(f.global_position) > 0.45):
		var at := _bed(f.global_position)
		if not path.is_empty(): run += minf(2.0, (path[-1][1] as Vector3).distance_to(at))
		if not path.is_empty() and (path[-1][1] as Vector3).distance_to(at) > 5.0: path.clear()
		path.append([t, at, way, run])
	while not path.is_empty() and t - float(path[0][0]) > LONG: path.pop_front()
	im.clear_surfaces()
	var line := path.duplicate()
	if on and not path.is_empty():
		for i in 5: line.append([t, (path[-1][1] as Vector3).lerp(f.global_position * Vector3(1, 0, 1) + Vector3.UP * path[-1][1].y, 1.0) + way * AHEAD * (i + 1) / 5.0, way, run + AHEAD * (i + 1) / 5.0])
	if line.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := []
	for i in line.size():
		var q: Array = line[i]; var side := (q[2] as Vector3).cross(Vector3.UP).normalized(); var age := clampf((t - float(q[0])) / LONG, 0.0, 1.0); var front := clampf((i - (line.size() - 4)) / 3.0, 0.0, 1.0) if on else 0.0
		var stand := (1.0 - age * age) * minf(1.0, t * 4.0); var narrow := 1.0 - 0.35 * front * front; var row := []
		for a in ACROSS:
			var high: float = a[1] * stand * (1.0 + 0.2 * sin(q[3] * 1.5 + t * 7.0 + a[0] * 2.0)) + (0.75 * front * (1.0 - absf(a[0]) * 0.7) if front > 0.0 else 0.0)
			row.append([q[1] + side * float(a[0]) * wide * narrow + Vector3.UP * (0.04 + high) + q[2] * (0.35 * front), Vector2(a[0], q[3]), Color(1, front, 1, (1.0 - age) * (1.0 if i > 0 else 0.0))])
		rows.append(row)
	for i in rows.size() - 1:
		for k in ACROSS.size() - 1:
			for v in [rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i][k], rows[i + 1][k + 1], rows[i + 1][k]]: im.surface_set_color(v[2]); im.surface_set_uv(v[1]); im.surface_add_vertex(v[0])
	im.surface_end()
