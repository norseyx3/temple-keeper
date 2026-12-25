class_name Regalia
extends Node3D
## What a fighter wears for as long as an ultimate lasts, so each one is told apart from far off:
## the sun behind Hyacinthus, the Styx round Achilles, two ghost hounds beside Atalanta, wings of light on Horus,
## the painted book unfolding over Hun Batz.
## Whoever wears it sees only what would reach into their sight: the hounds ahead, the water round the waist, the tips of the wings.
const WEARS := {"hyacinthus": "_sun", "achilles": "_styx", "atalanta": "_pack", "horus": "_wings", "hun_batz": "_codex", "xiuhtecuhtli": "_coils"}
const SUN := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.8, 0.3, 1.0); uniform float here = 0.0;
void vertex(){   // faces whoever looks, and stands behind its fighter
	vec3 at = MODEL_MATRIX[3].xyz; vec3 to = normalize(CAMERA_POSITION_WORLD - at); vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to)); vec3 up = cross(to, right);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + (right * VERTEX.x + up * VERTEX.y) * here - to * 0.55, 1.0); }
float ray(float a, float n, float turn){ return abs(fract(a * n / 6.28318 + turn) - 0.5) * 2.0; }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x);
	float disc = 0.50; float longs = 0.98 - ray(a, 12.0, TIME * 0.10) * 0.62; float shorts = 0.80 - ray(a, 12.0, 0.5 - TIME * 0.16) * 0.5;
	float e = max(fwidth(d), 0.004) * 1.5; float body = 1.0 - smoothstep(disc - e, disc, d); float hole = smoothstep(0.36 - e, 0.36, d);
	float rays = max(1.0 - smoothstep(longs - e, longs, d), 1.0 - smoothstep(shorts - e, shorts, d)) * smoothstep(0.54 - e, 0.54, d);
	ALBEDO = mix(pow(col.rgb, vec3(1.35)), vec3(1.0, 0.97, 0.8), body * hole * 0.75); ALPHA = max(rays * 0.85, body * mix(0.34, 0.95, hole)); }"
const STYX := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float here = 0.0;
void fragment(){ float h = 1.0 - UV.y * 2.0; h = clamp(h, 0.0, 1.0); float wob = sin(UV.x * 18.85 - TIME * 5.0) * 0.035 + sin(UV.x * 31.4 + TIME * 7.0) * 0.02;
	float k = fract((h + wob) * 1.7 - UV.x * 2.0 + TIME * 0.55); float wide = 0.52 * here * smoothstep(1.0, 0.72, h) * smoothstep(-0.05, 0.12, h);
	float e = max(fwidth(k), 0.01); if (e > 0.4) e = 0.01; float on = smoothstep(0.0, e, k) * (1.0 - smoothstep(wide - e, wide, k));
	float foam = max(1.0 - smoothstep(0.05, 0.05 + e, k), smoothstep(wide - 0.09, wide - 0.09 + e, k)); float streak = step(0.72, sin(UV.x * 44.0 - TIME * 9.0 + k * 9.0) * 0.5 + 0.5);
	ALBEDO = mix(mix(vec3(0.05, 0.24, 0.33), vec3(0.12, 0.45, 0.52), streak), vec3(0.78, 0.97, 0.95), foam); ALPHA = on * (FRONT_FACING ? 0.8 : 0.6); }"
const GHOST := "shader_type spatial; render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled;
uniform vec4 col : source_color; uniform float here = 0.0;
void fragment(){ float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6); ALBEDO = mix(pow(col.rgb, vec3(1.4)), vec3(1.0), smoothstep(0.45, 0.8, edge) * 0.5); ALPHA = (0.5 + 0.35 * edge) * here; }"
const FEATHER := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float here = 0.0;
void fragment(){ float rim = smoothstep(0.62, 0.7, abs(UV.x)); float quill = 1.0 - smoothstep(0.05, 0.09, abs(UV.x)); float tip = smoothstep(0.55, 1.0, UV.y);
	ALBEDO = mix(mix(col.rgb, pow(col.rgb, vec3(1.8)), tip), vec3(1.0, 0.98, 0.86), max(rim, quill) * 0.7); ALPHA = 0.86 * here; }"
const PAGE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, shadows_disabled;
uniform float here = 0.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
void fragment(){ vec2 p = vec2(UV.x * 2.0, UV.y * 4.0); vec2 id = floor(p); vec2 q = fract(p) - 0.5; float n = h1(id + 3.0); float d = max(abs(q.x), abs(q.y)); float r = length(q);   // two columns of painted signs on every leaf
	float ink = step(0.36, d) * step(d, 0.41); ink = max(ink, n < 0.35 ? step(0.16, r) * step(r, 0.25) + step(r, 0.07) : (n < 0.7 ? step(abs(q.x) + abs(q.y), 0.27) - step(abs(q.x) + abs(q.y), 0.15) : step(abs(fract(q.y * 5.0) - 0.5), 0.22) * step(d, 0.27)));
	float edge = step(0.94, max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0); vec3 paper = vec3(0.95, 0.87, 0.68); vec3 paint = n < 0.5 ? vec3(0.08, 0.50, 0.42) : vec3(0.20, 0.24, 0.42);
	ALBEDO = mix(mix(paper, paint, clamp(ink, 0.0, 1.0)), vec3(0.16, 0.72, 0.55), edge); ALPHA = 0.95 * here; }"
const CODES := {"regal_page": PAGE, "regal_sun": SUN, "regal_styx": STYX, "regal_ghost": GHOST, "regal_feather": FEATHER}   # drawn once as a match opens, see Fx.warm

var f: Fighter
var of := ""                     # whose dress it is, even if its wearer becomes someone else
var t := 0.0
var secs := 7.0
var here := 0.0
var mats: Array[ShaderMaterial] = []
var limbs: Array[Node3D] = []     # wings: left, right. Hounds: each a body with its legs after it
var tread := 0.0
var mine := false                 # seen from inside

static func on(who: Fighter, for_: float) -> Regalia:
	if not WEARS.has(who.hero): return null
	var r := Regalia.new(); r.f = who; r.of = who.hero; r.secs = for_; r.call(WEARS[who.hero]); return r

func _mat(code: String, c := Color.WHITE) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Fx._shader(code, CODES[code]); m.set_shader_parameter("here", 0.0); mats.append(m)
	if c != Color.WHITE: m.set_shader_parameter("col", c)
	return m

func _show(mesh: Mesh, m: Material, at: Vector3, to: Node3D = self) -> MeshInstance3D:
	var x := MeshInstance3D.new(); x.mesh = mesh; x.material_override = m; x.position = at; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(x); return x

func _sun() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE * 3.0
	_show(q, _mat("regal_sun"), Vector3(0, f.d.h * 0.86, 0)).extra_cull_margin = 2.0

func _styx() -> void:
	var c := CylinderMesh.new(); c.top_radius = 1.45; c.bottom_radius = 1.0; c.height = 1.3; c.radial_segments = 32; c.rings = 1; c.cap_top = false; c.cap_bottom = false
	_show(c, _mat("regal_styx"), Vector3(0, 0.65, 0))

func _pack() -> void:
	var m := _mat("regal_ghost", Color(0.55, 0.95, 0.6))
	for s: float in [-1.0, 1.0]:
		var dog := Node3D.new(); dog.position = Vector3(s * 1.5, 0, 0.5); dog.scale = Vector3.ONE * 0.36; add_child(dog); limbs.append(dog)
		_part("hound_body", dog, Vector3.ZERO, m); _part("hound_head", dog, Vector3(0, 2.4, -1.3), m)
		for x: float in [-0.6, 0.6]: for z: float in [-0.7, 1.5]: limbs.append(_part("hound_leg", dog, Vector3(x, 1.2, z), m))

func _part(what: String, to: Node3D, at: Vector3, m: Material) -> Node3D:
	var n := Node3D.new(); n.position = at; to.add_child(n); var x := Art.prop(what)
	if x:
		n.add_child(x)
		for y: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false): y.material_override = m; y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func _coils() -> void:   # two serpents of turquoise and fire that chase each other round their lord
	for i in 2:
		var s := Node3D.new(); add_child(s); limbs.append(s); var x := Art.prop("shot_coatl")
		if x: x.rotation.y = -PI * 0.5; x.scale = Vector3.ONE * 1.5; s.add_child(x)

func _wings() -> void:
	var m := _mat("regal_feather", Color(1.0, 0.78, 0.3)); var mesh := _fan()
	for s: float in [-1.0, 1.0]:
		var w := Node3D.new(); w.position = Vector3(s * 0.12, f.d.h * 0.74, 0.32); add_child(w); limbs.append(w)
		_show(mesh, m, Vector3.ZERO, w).scale.x = s

func _codex() -> void:   # a book of one long folded sheet: it opens from the middle, six leaves in a zigzag
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var x := (i - 3) * 0.62; var z := 0.22 if i % 2 else 0.0; var a := Vector3(x, 0.55, z); var b := Vector3(x + 0.62, 0.55, 0.22 - z); var down := Vector3.DOWN * 1.1
		for v in [[a, Vector2(0, 0)], [b, Vector2(1, 0)], [a + down, Vector2(0, 1)], [a + down, Vector2(0, 1)], [b, Vector2(1, 0)], [b + down, Vector2(1, 1)]]: st.set_uv(v[1]); st.set_normal(Vector3.BACK); st.add_vertex(v[0])
	limbs.append(_show(st.commit(), _mat("regal_page"), Vector3(0, f.d.h + 0.55, 0.45)))

static func _fan() -> ArrayMesh:   # nine long feathers spread from the shoulder, the top ones longest
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var k := i / 8.0; var a := lerpf(1.0, -0.85, k); var long := lerpf(2.5, 1.0, k * k * 0.6 + k * 0.4); var wide := lerpf(0.27, 0.2, k)
		var way := Vector3(cos(a), sin(a), 0.0); var side := Vector3(-way.y, way.x, 0.0); var from := way * 0.2 + Vector3(0, 0, i * 0.012); var was := []
		for j in 9:
			var u := j / 8.0; var w := wide * sin(PI * pow(u * 0.94 + 0.03, 0.62)); var mid := from + way * long * u + Vector3.DOWN * u * u * 0.35 * long * 0.4
			var now := [mid + side * w, mid - side * w, u]
			if was:
				for v in [[was[0], 1.0, was[2]], [now[0], 1.0, u], [was[1], -1.0, was[2]], [was[1], -1.0, was[2]], [now[0], 1.0, u], [now[1], -1.0, u]]: st.set_uv(Vector2(v[1], v[2])); st.set_normal(Vector3.BACK); st.add_vertex(v[0])
			was = now
	return st.commit()

func _process(dt: float) -> void:
	t += dt; here = move_toward(here, 1.0 if t < secs - 0.4 and f.alive and f.hero == of else 0.0, dt * 2.8)
	var k := here * here * (3.0 - 2.0 * here)
	for m in mats: m.set_shader_parameter("here", k * (0.6 if mine and of == "horus" else 1.0))
	visible = mine == f.body.own and (not mine or not of in ["hyacinthus", "hun_batz"]); if t > 0.2 and here <= 0.0: queue_free(); return
	rotation.y = f.cmd.yaw if mine else lerp_angle(rotation.y, f.cmd.yaw, 1.0 - exp(-dt * 12.0)) if t > 0.1 else f.cmd.yaw
	match of:
		"horus":
			var beat := sin(t * 5.0) * 0.28 + 0.1
			for i in 2:
				var s := 1.0 if i == 0 else -1.0; limbs[i].scale = Vector3.ONE * maxf(k, 0.02)
				limbs[i].rotation = Vector3(0.12, (beat + 0.25) * s, (1.0 - k) * 0.9 * s)
				if mine: limbs[i].position = Vector3(-s * 1.18, f.d.h * 0.66, -1.25); limbs[i].rotation.y = beat * 0.7 * s   # only the roots of the feathers, at the edges of the view
		"xiuhtecuhtli":
			tread += dt * 3.2; var out := 2.7 * k
			for i in 2:
				var a := tread + PI * i; limbs[i].position = Vector3(cos(a) * out, 0.95 + 0.45 * sin(tread * 1.7 + PI * i), sin(a) * out); limbs[i].rotation.y = -a - PI * 0.5; limbs[i].scale = Vector3.ONE * maxf(k, 0.02)
		"hun_batz":
			limbs[0].scale = Vector3(maxf(k, 0.02), 1.0, 1.0 + (1.0 - k) * 2.0); limbs[0].position.y = f.d.h + 0.55 + sin(t * 2.2) * 0.06
		"atalanta":
			var run := clampf(Vector2(f.velocity.x, f.velocity.z).length() / 6.0, 0.0, 1.3); tread += dt * (2.5 + run * 13.0)
			for i in 2:
				var dog := limbs[i * 5]; var s := -1.0 if i == 0 else 1.0
				dog.position = Vector3(s * (2.3 if mine else 1.5), absf(sin(tread + i)) * 0.12 * run, lerpf(dog.position.z, (-3.6 if mine else 0.5) - run * 0.9 + sin(t * 1.7 + i * 2.0) * 0.2, 1.0 - exp(-dt * 4.0))); dog.rotation.x = sin(tread + i) * 0.1 * run
				for j in 4: limbs[i * 5 + 1 + j].rotation.x = sin(tread + i + (PI if j % 2 else 0.0)) * 0.75 * run
