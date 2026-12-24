class_name Wake
extends MeshInstance3D
## What a dash leaves in the air: a soft broad band with two bright edges, drawn along the way the fighter really went.
const LONG := 0.5     # seconds a stretch of it lasts
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){ float across = abs(UV.y * 2.0 - 1.0); float body = 1.0 - smoothstep(0.35, 1.0, across);
 float frays = 0.72 + 0.28 * sin(UV.y * 34.0); ALBEDO = COLOR.rgb; ALPHA = body * frays * COLOR.a; }"
static var look: ShaderMaterial
var f: Fighter
var secs := 0.5
var c := Color.WHITE
var t := 0.0
var path: Array = []   # [when, middle, right, up]
var im := ImmediateMesh.new()

static func after(who: Fighter, for_: float, col: Color) -> void:
	var w := Wake.new(); w.f = who; w.secs = for_; w.c = col; who.match_.add_child(w)

func _ready() -> void:
	if look == null: look = ShaderMaterial.new(); look.shader = Shader.new(); look.shader.code = CODE
	mesh = im; material_override = look; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; top_level = true; global_transform = Transform3D.IDENTITY; extra_cull_margin = 30.0

func _process(dt: float) -> void:
	t += dt
	if not is_instance_valid(f) or t > secs + LONG: queue_free(); return
	if t < secs and f.alive:
		var here := f.global_position
		if path.is_empty() or (path[-1][1] as Vector3).distance_to(here) > 0.12:
			if not path.is_empty() and (path[-1][1] as Vector3).distance_to(here) > 4.0: path.clear()   # carried off or put elsewhere: no line across the map
			path.append([t, here])
	while not path.is_empty() and t - float(path[0][0]) > LONG: path.pop_front()
	im.clear_surfaces()
	if path.size() < 3: return
	var tall: float = f.d.h
	for band in [[0.52, 0.62, 0.62, 0.0], [0.86, 0.1, 1.0, 0.24], [0.3, 0.1, 1.0, -0.22]]:   # how high, half its width, how strong, how far to the side
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in path.size():
			var a: Vector3 = path[maxi(i - 1, 0)][1]; var b: Vector3 = path[mini(i + 1, path.size() - 1)][1]; var go := (b - a).normalized()
			var side := go.cross(Vector3.UP); side = side.normalized() if side.length() > 0.1 else f.right()
			var up := side.cross(go).normalized(); var age := (t - float(path[i][0])) / LONG; var thin := 1.0 - age
			var at: Vector3 = path[i][1] + Vector3.UP * tall * float(band[0]) + side * float(band[3]); var half := up * float(band[1]) * sqrt(thin) * tall * 0.55
			var tint := c.lightened(0.25 if band[1] < 0.2 else 0.05); tint.a = float(band[2]) * minf(1.0, thin * 1.5)
			im.surface_set_color(tint); im.surface_set_uv(Vector2(i * 0.2, 0)); im.surface_add_vertex(at + half)
			im.surface_set_color(tint); im.surface_set_uv(Vector2(i * 0.2, 1)); im.surface_add_vertex(at - half)
		im.surface_end()
