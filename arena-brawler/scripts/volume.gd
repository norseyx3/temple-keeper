class_name Volume
## The part of an ability that stands up from the ground: faint see-through walls, domes and columns, and whatever is on its way down.
const PX := 7.0   # pixels to a metre

const CURTAIN := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float strong = 1.0; uniform float high = 1.0; uniform bool foe = false; uniform float px = 7.0;
void fragment(){ float rows = max(2.0, floor(high * px)); float y = floor(UV.y * rows) / rows; float x = floor(UV.x * px);
 float tooth = foe ? step(2.0, mod(x, 4.0)) * step(1.0 - 1.6 / rows, y) : 0.0; if (tooth > 0.5) discard;
 float mote = step(0.965, fract(sin(x * 12.9898) * 43758.5453 + y * 0.9 * high - TIME * 0.45)) * (1.0 - y);
 float lip = step(1.0 - 1.1 / rows, y); ALBEDO = mix(col.rgb, vec3(1.0), mote * 0.5); ALPHA = clamp((0.5 * pow(1.0 - y, 1.7) + 0.08 + lip * 0.34 + mote * 0.4) * strong * col.a, 0.0, 1.0); }"
const DOME := "shader_type spatial; render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float strong = 1.0; uniform bool foe = false; varying vec3 p; void vertex(){ p = VERTEX; }
void fragment(){ float rim = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); rim = floor(rim * rim * 7.0) / 7.0; float band = foe ? step(0.72, fract(p.y * 5.0 - TIME * 0.35)) * 0.1 : 0.0; float rib = max(step(0.992, abs(cos(atan(p.z, p.x) * 3.0))), step(abs(p.y - 0.55), 0.018)) * 0.26 * (1.0 - step(0.97, p.y)); float shine = step(0.985, dot(normalize(p), normalize(vec3(-0.5, 0.75, 0.15)))) * 0.35;
 ALBEDO = mix(col.rgb, vec3(1.0), clamp(shine + rib * 2.2 + rim * 0.25, 0.0, 0.75)); ALPHA = clamp((0.09 + rim * 0.85 + band + rib + shine) * strong * col.a, 0.0, 1.0); }"
static var meshes := {}

static func _node(mesh: Mesh, code: String, c: Color, foe: bool, high: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.scale.y = high
	var m := ShaderMaterial.new(); m.shader = Fx._shader("curtain" if code == CURTAIN else "dome", code); m.set_shader_parameter("col", c); m.set_shader_parameter("foe", foe); m.set_shader_parameter("high", high); mi.material_override = m
	return mi

static func curtain(loops: Array, high: float, c: Color, foe: bool, key := []) -> MeshInstance3D:   # walls along an outline; friends' are smooth on top, foes' toothed
	if Fx.off: return MeshInstance3D.new()
	var mesh: Mesh = meshes.get(key) if key else null
	if mesh == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for l: PackedVector2Array in loops:
			var x := 0.0
			for i in l.size():
				var a := l[i]; var b := l[(i + 1) % l.size()]; var e := x + a.distance_to(b)
				for v in [[a, 0, x], [b, 0, e], [b, 1, e], [a, 0, x], [b, 1, e], [a, 1, x]]: st.set_uv(Vector2(v[2], v[1])); st.add_vertex(Vector3(v[0].x, v[1], v[0].y))
				x = e
		mesh = st.commit()
		if key and meshes.size() < 300: meshes[key] = mesh
	return _node(mesh, CURTAIN, c, foe, high)
static func wall(a: Dictionary, rad: float, high: float, c: Color, foe: bool) -> MeshInstance3D:   # an ability's own outline, standing up
	return curtain(Form.loops(a, rad), high, c, foe, [a.get("shape", ""), snappedf(rad, 0.01), a.get("hole", 0.0), a.get("thin", 0.0)])
static func dome(rad: float, high: float, c: Color, foe: bool) -> MeshInstance3D:
	if Fx.off: return MeshInstance3D.new()
	if not meshes.has("dome"): var s := SphereMesh.new(); s.is_hemisphere = true; s.radius = 1.0; s.height = 1.0; s.radial_segments = 24; s.rings = 8; meshes["dome"] = s
	var n := _node(meshes.dome, DOME, c, foe, high); n.scale = Vector3(rad, high, rad); return n
static func wedge(reach: float, cone: float) -> Array:   # in front of someone who looks north
	var l := PackedVector2Array([Vector2.ZERO]); var half := deg_to_rad(maxf(cone, 8.0)) * 0.5
	for k in 15: var a := lerpf(-half, half, k / 14.0); l.append(Vector2(sin(a), -cos(a)) * reach)
	return [l]

static func strong(n: MeshInstance3D, x: float) -> void: if n.material_override: (n.material_override as ShaderMaterial).set_shader_parameter("strong", x)
static func rise(n: MeshInstance3D, high: float) -> void:
	n.scale.y = maxf(high, 0.02)
	if n.material_override: (n.material_override as ShaderMaterial).set_shader_parameter("high", n.scale.y)

const POOLS := ["ink", "pool", "vapour", "webbing", "sand"]
static func lasting(a: Dictionary, rad: float, c: Color, foe: bool) -> MeshInstance3D:   # what stands over a patch of ground for as long as it lasts
	if a.get("tall", false): return wall(a, rad, 3.6, c, foe)
	if a.get("shape", "") != "": return wall(a, rad, 0.8, c, foe)
	if a.get("look", "") in POOLS: return wall(a, rad, 0.45, c, foe)
	return dome(rad, minf(rad * 0.95, 3.3), c, foe)

static func burst(m: Node3D, at: Vector3, a: Dictionary, rad: float, turn: float, c: Color, foe: bool) -> void:   # it goes off: a dome swells, or the walls of a shape shoot up
	if Fx.off: return
	var plain: bool = a.get("shape", "") == "" and not a.get("tall", false)
	var n := dome(1.0, 1.0, c, foe) if plain else wall(a, rad, 0.1, c, foe); m.add_child(n); n.position = at; n.rotation.y = -turn
	var high := minf(rad * 0.85, 3.2) if plain else (3.6 if a.get("tall", false) else 1.7); var tw := n.create_tween()
	if plain: n.scale = Vector3(rad, high, rad) * 0.25; tw.tween_property(n, "scale", Vector3(rad, high, rad), 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else: tw.tween_method(func(x): rise(n, x), 0.1, high, 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(x): strong(n, x), 1.0, 0.0, 0.26); tw.tween_callback(n.queue_free)

# --- on its way ---
static func coming(a: Dictionary, rad: float, from: Vector3, c: Color) -> Node3D:   # what is about to land here; `from` is where it was thrown, as seen from here
	var o := Node3D.new(); o.set_meta("from", from)
	if Fx.off: return o
	var what: String = "throw" if a.has("throw") else a.get("boom", "")
	o.set_meta("what", what)
	match what:
		"throw": var s := Fx.shot(a.throw); s.scale *= a.get("big", 1.0); o.add_child(s); Fx.outline(s, c)
		"sunrise":   # the light under the floor, growing
			var s := Fx.shot("sunball"); s.scale *= clampf(rad * 0.4, 0.5, 1.6); o.add_child(s); Fx.outline(s, c)
		"tapestry":
			for k in 8: var w := TAU * k / 8; o.add_child(Fx.block(Vector3(0.3, 1.1, 0.3), [Color(0.95, 0.3, 0.5), Color(1, 0.85, 0.5), Color(0.6, 0.4, 0.95), Color(0.4, 0.85, 0.9)][k % 4], Vector3(cos(w) * rad * 0.95, 0, sin(w) * rad * 0.95), true))
		"sunfall", "noon": var s := Fx.shot("sunball"); s.scale *= clampf(rad * 0.36, 0.5, 1.25); o.add_child(s); Fx.outline(s, c)
		"pillar":
			var s := staff(rad) if a.get("shape", "") == "lane" else Fx.block(Vector3(1.3, 0.7, 0.8), Color(0.95, 0.72, 0.3)); o.add_child(s); Fx.outline(s, c)
			if a.get("shape", "") == "lane": o.position.x = -rad; o.set_meta("what", "topple")
		"roots", "frost":
			var k := 0
			for p in Form.along(a, rad):
				for j in (3 if a.get("shape", "") != "" else 9):
					var q: Vector2 = p + Vector2.from_angle(k * 2.4) * Form.thick(a, rad) * (0.35 + 0.5 * fmod(k * 0.37, 1.0)); k += 1
					var b := Fx.block(Vector3(0.2, 1.1, 0.2), Color(0.42, 0.55, 0.3) if what == "roots" else Color(0.75, 0.92, 1), Vector3(q.x, 0, q.y), what == "frost"); b.rotation = Vector3(0.3 * sin(k), k, 0.3 * cos(k * 1.7)); o.add_child(b)
		"glyph", "written":
			var loop: PackedVector2Array = Form.loops(a, rad * 0.82)[0]; var n := 8
			for k in n: var p := loop[k * loop.size() / n] if loop.size() >= n else loop[k / 2].lerp(loop[(k / 2 + 1) % 4], 0.5 * (k % 2)); o.add_child(Fx.block(Vector3(0.22, 0.34, 0.22), c.lightened(0.35), Vector3(p.x, 0, p.y), true))
	return o
static func fall(o: Node3D, prog: float) -> void:   # prog 0 to 1: how near it is
	match o.get_meta("what", ""):
		"throw":
			var f: Vector3 = o.get_meta("from"); var p := f.lerp(Vector3(0, 0.3, 0), prog); p.y = lerpf(1.4, 0.3, prog) + sin(prog * PI) * (1.6 + Vector2(f.x, f.z).length() * 0.18); o.position = p; o.rotation = Vector3(prog * 7.0, prog * 3.0, 0)
		"sunrise": o.position.y = lerpf(-1.8, -0.3, prog); o.rotation.y = prog * 3.0
		"tapestry": o.position.y = lerpf(5.0, 0.5, prog * prog)
		"sunfall", "noon": o.position.y = lerpf(7.5, 0.5, prog * prog); o.rotation.y = prog * 4.0
		"pillar": o.position.y = lerpf(9.0, 0.4, prog * prog); o.rotation = Vector3(prog * 3.0, prog * 2.0, 0)
		"topple": o.rotation.z = -prog * prog * PI * 0.5
		"roots", "frost": o.position.y = lerpf(-0.6, 0.05, prog)
		"glyph", "written": o.position.y = 0.3 + prog * 1.1; for x: Node3D in o.get_children(): x.rotation.y = prog * 5.0
static func staff(half: float) -> Node3D:   # it stands on its end, and falls along +x
	var o := Node3D.new(); o.add_child(Fx.block(Vector3(0.75, half * 2.0, 0.75), Color(0.24, 0.22, 0.3), Vector3(0, half, 0)))
	for y in [0.35, half * 2.0 - 0.35]: o.add_child(Fx.block(Vector3(0.95, 0.6, 0.95), Color(1, 0.8, 0.35), Vector3(0, y, 0), true))
	return o
static func lay(m: Node3D, at: Vector3, half: float, turn: float) -> void:   # the staff, just fallen
	if Fx.off: return
	var hub := Node3D.new(); m.add_child(hub); hub.position = at; hub.rotation.y = -turn
	var s := staff(half); hub.add_child(s); s.position = Vector3(-half, 0.35, 0); s.rotation.z = -PI * 0.5
	var tw := hub.create_tween(); tw.tween_interval(0.3); tw.tween_property(hub, "position:y", -1.2, 0.25); tw.tween_callback(hub.queue_free)
