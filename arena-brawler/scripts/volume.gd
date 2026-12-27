class_name Volume
## The part of an ability that stands up from the ground: faint see-through walls, domes and columns, and whatever is on its way down.
const PX := 7.0   # pixels to a metre

const CURTAIN := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float strong = 1.0; uniform float high = 1.0; uniform bool foe = false; uniform float px = 7.0;
void fragment(){ float rows = max(2.0, floor(high * px)); float y = UV.y; float x = UV.x * px;
 float tooth = foe ? step(2.0, mod(x, 4.0)) * step(1.0 - 1.6 / rows, y) : 0.0; if (tooth > 0.5) discard;
 float mote = step(0.965, fract(sin(floor(x) * 12.9898) * 43758.5453 + y * 0.9 * high - TIME * 0.45)) * (1.0 - y);
 float lip = step(1.0 - 1.1 / rows, y); ALBEDO = mix(col.rgb, vec3(1.0), mote * 0.5); ALPHA = clamp((0.5 * pow(1.0 - y, 1.7) + 0.08 + lip * 0.34 + mote * 0.4) * strong * col.a, 0.0, 1.0); }"
const DOME := "shader_type spatial; render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float strong = 1.0; uniform bool foe = false; varying vec3 p; void vertex(){ p = VERTEX; }
void fragment(){ float rim = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); rim = rim * rim; float band = foe ? step(0.72, fract(p.y * 5.0 - TIME * 0.35)) * 0.1 : 0.0; float foot = 1.0 - step(0.045, p.y); float shine = step(0.988, dot(normalize(p), normalize(vec3(-0.5, 0.75, 0.15)))) * 0.25;
 ALBEDO = mix(col.rgb, vec3(1.0), clamp(shine + foot * 0.2 + rim * 0.2, 0.0, 0.6)); ALPHA = clamp((0.045 + rim * 0.8 + band + foot * 0.5 + shine) * strong * col.a, 0.0, 1.0); }"
static var meshes := {}

## The same dome, made of what the champion is made of. Its rim keeps the side's colour, so nobody has to guess whose it is.
const SKINS := {"flame": 1, "drop": 2, "rock": 3, "bolt": 4, "cloud": 5, "feather": 5, "ribbon": 5, "leaf": 6, "petal": 6, "heart": 6, "star": 7, "sun": 7, "coin": 7, "shard": 8, "bone": 9, "note": 10, "needle": 11, "yarn": 11, "flake": 12, "sprout": 6, "wreath": 6, "ankh": 7, "key": 7}
const SKIN := "shader_type spatial; render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform vec4 own : source_color; uniform vec4 lit : source_color; uniform float strong = 1.0; uniform float age = 0.0; uniform float high = 1.0; uniform bool foe = false; uniform int skin = 0; varying vec3 p; void vertex(){ p = VERTEX; }
float die(vec2 v){ return fract(sin(dot(v, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment(){ float rim = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); rim = rim * rim; float w = atan(p.z, p.x); float y = p.y; float k = 0.0; float hot = 0.0;
 if (skin == 1) { float tongue = 0.34 + 0.2 * sin(w * 7.0 + age * 9.0) + 0.13 * sin(w * 13.0 - age * 14.0) + 0.45 * age; k = step(y, tongue); hot = step(y, tongue - 0.2); }
 else if (skin == 2) { float wave = 0.5 + 0.45 * age + 0.09 * sin(w * 6.0 + age * 8.0) + 0.04 * sin(w * 15.0 - age * 12.0); k = step(y, wave) * 0.85; hot = step(abs(y - wave + 0.05), 0.05) + step(0.84, sin(y * 34.0 + 2.0 * sin(w * 5.0) - age * 20.0)) * 0.5; }
 else if (skin == 3) { vec2 u = vec2(w * 1.91 + floor(y * 4.0) * 0.5, y * 4.0); vec2 f = fract(u); float gap = step(min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), 0.07); float there = step(age * 1.15, die(floor(u)) + 0.25); k = (1.0 - gap) * there * 0.8; hot = step(0.62, die(floor(u) + 3.0)) * 0.4; }
 else if (skin == 4) { float n = floor((w + 3.14159) * 1.4324); float mid = (n + 0.5) / 1.4324 - 3.14159; float jag = 0.16 * (abs(fract(y * 3.0 + die(vec2(n, floor(age * 6.0)))) - 0.5) * 4.0 - 1.0); float d = abs((w - mid) * sqrt(max(1.0 - y * y, 0.02)) - jag); k = step(d, 0.085); hot = step(d, 0.04); }
 else if (skin == 5) { float s = sin(w * 3.0 + y * 9.0 - age * 9.0); k = smoothstep(0.35, 0.75, s) * 0.8; hot = step(0.9, s); }
 else if (skin == 6) { vec2 u = vec2(w * 1.5915 + y * 2.2 - age * 1.2, y * 3.4); vec2 f = fract(u + vec2(0.5 * mod(floor(u.y), 2.0), 0.0)) - 0.5; float leaf = abs(f.x + f.y * 0.4) * 2.0 + f.y * f.y * 5.0; k = step(leaf, 0.62) * 0.9; hot = step(abs(f.x + f.y * 0.4), 0.035) * step(leaf, 0.55); }
 else if (skin == 7) { float ray = cos(w * 9.0 + age * 2.0); k = smoothstep(0.1, 0.35, ray - 0.35 * y) * (0.45 + 0.45 * y); hot = step(0.93, y) + step(0.86, ray); }
 else if (skin == 8) { vec2 u = vec2(w * 1.5915, y * 3.0); vec2 f = fract(u); vec2 id = floor(u) + (f.x + f.y > 1.0 ? vec2(0.37, 0.71) : vec2(0.0)); float side = min(min(f.x, f.y), abs(f.x + f.y - 1.0)); side = min(side, min(1.0 - f.x, 1.0 - f.y)); k = 0.25 + 0.5 * die(id); hot = step(side, 0.03) + step(0.8, die(id + floor(age * 5.0))); }
 else if (skin == 9) { float rib = abs(cos(w * 5.0)); k = step(0.86 - 0.1 * y, rib) * step(y, 0.9); hot = step(0.95, rib) + step(abs(y - 0.9), 0.05); k = max(k, step(abs(y - 0.9), 0.05)); }
 else if (skin == 10) { float v = (y - 0.32 - 0.07 * sin(w * 4.0 - age * 9.0)) * 9.0; float line = step(abs(fract(v) - 0.5), 0.13) * step(0.0, v) * step(v, 5.0); vec2 u = vec2(w * 1.2732 + age * 0.8, 0.0); float n = floor(u.x); float d = length(vec2((fract(u.x) - 0.5) * 4.2, v - 0.5 - floor(die(vec2(n, 1.0)) * 5.0))); hot = step(d, 0.62); k = max(line * 0.75, hot); }
 else if (skin == 11) { float spoke = step(abs(fract(w * 1.5915) - 0.5) * sqrt(max(1.0 - y * y, 0.02)), 0.022); float sag = 0.1 * (0.25 - pow(fract(w * 1.5915 + 0.5) - 0.5, 2.0)); float ring = step(abs(fract((y + sag) * 5.5) - 0.5), 0.085); k = max(spoke, ring) * 0.95 * step(y, age * 4.0 + 0.2); hot = spoke; }
 else if (skin == 12) { vec2 u = vec2(w * 1.2732 + 0.5 * floor(y * 2.6), y * 2.6 + age * 0.5); vec2 f = (fract(u) - 0.5) * vec2(1.25, 1.0); float r = length(f); float t = atan(f.y, f.x); float arm = abs(sin(t * 3.0)) * r; k = max(step(arm, 0.045), step(abs(r - 0.2) + abs(sin(t * 3.0)) * 0.1, 0.06)) * step(r, 0.42); hot = k; k = max(k, 0.14); }
 hot = clamp(hot, 0.0, 1.0); float edge = step(1.0 - 0.055 - (foe ? 0.03 * step(0.5, fract(w * 6.3662)) : 0.0), 1.0 - y); vec3 body = mix(own.rgb, lit.rgb, hot);
 float mine = clamp(rim * 1.1 + edge, 0.0, 1.0); ALBEDO = mix(body, mix(col.rgb, vec3(1.0), 0.15), mine); ALPHA = clamp(max(k * 0.62 + 0.05, mine * 0.9) * strong * col.a, 0.0, 1.0); }"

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
	if not meshes.has("dome"): var s := SphereMesh.new(); s.is_hemisphere = true; s.radius = 1.0; s.height = 1.0; s.radial_segments = 48; s.rings = 14; meshes["dome"] = s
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

static func burst(m: Node3D, at: Vector3, a: Dictionary, rad: float, turn: float, c: Color, foe: bool, hero := "") -> void:   # it goes off: a dome swells, or the walls of a shape shoot up
	if Fx.off: return
	var plain: bool = a.get("shape", "") == "" and not a.get("tall", false)
	var n := dome(1.0, 1.0, c, foe) if plain else wall(a, rad, 0.1, c, foe); m.add_child(n); n.position = at; n.rotation.y = -turn
	if plain and hero != "":
		var g: Array = Gifts.OF.get(hero, []); var of: Array = Bursts.OF.get(hero, [g[0], g[3], g[4]] if g else []); var m2 := ShaderMaterial.new(); m2.shader = Fx._shader("skin", SKIN)
		if of and SKINS.has(of[0]):
			for q in [["col", c], ["own", of[1]], ["lit", of[2]], ["foe", foe], ["skin", SKINS[of[0]]]]: m2.set_shader_parameter(q[0], q[1])
			n.material_override = m2; n.create_tween().tween_method(func(x: float) -> void: m2.set_shader_parameter("age", x), 0.0, 1.0, 0.44)
	var high := minf(rad * 0.85, 3.2) if plain else (3.6 if a.get("tall", false) else 1.7); var tw := n.create_tween()
	if plain: n.scale = Vector3(rad, high, rad) * 0.25; tw.tween_property(n, "scale", Vector3(rad, high, rad), 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else: tw.tween_method(func(x): rise(n, x), 0.1, high, 0.12).set_ease(Tween.EASE_OUT)
	if hero != "" and plain: tw.tween_interval(0.08)
	tw.tween_method(func(x): strong(n, x), 1.0, 0.0, 0.26); tw.tween_callback(n.queue_free)

# --- on its way ---
const SKY := ["clockfall", "drumfall", "glassfall", "peak", "starfall", "stars", "strike", "thunderwall", "mantlefire", "heat", "tail"]
const DEEP := ["abyss", "ribs", "hands", "hawthorn", "greenchapel", "eruption", "etna", "gate", "fountain", "embrace", "splashdown", "vines", "slag", "petals", "coils", "wine", "newfire"]
static func own(o: Node3D, a: Dictionary, rad: float, hero: String) -> void:   # nothing special is on its way: what the champion's magic is made of comes from above, out of the floor, or from all sides
	var g: Array = Gifts.OF.get(hero, ["star", "", 0, Heroes.DATA[hero].color, Color.WHITE]); var what: String = o.get_meta("what"); var l := Form.along(a, rad); var t := Form.thick(a, rad); var lit := Bursts.tint(hero)
	if what in SKY:
		o.set_meta("what", "sky")
		for p: Vector2 in (l if l.size() > 1 else [Vector2.ZERO]):
			var h := Node3D.new(); h.position = Vector3(p.x, 0, p.y); o.add_child(h); var big := clampf(t * 0.95, 0.8, 2.2); var q := Gifts.piece(g[0], g[3], g[4]); q.scale = Vector3.ONE * big * 1.5; h.add_child(q)
			h.add_child(Fx.ball(Vector3.ONE * big * 0.42, lit.lightened(0.6)))
			for k in 3: h.add_child(Fx.limb([[0, 0.2, 0, 0.3 * big, 0.3 * big], [0.24 * big * (k - 1), 1.6 * big, 0.1 * (k % 2), 0.16 * big, 0.16 * big], [0.34 * big * (k - 1), (3.2 + 0.5 * (k % 2)) * big, 0, 0.02, 0.02]], lit if k != 1 else lit.lightened(0.45), true))
		return
	var deep := what in DEEP; o.set_meta("what", "deep" if deep else "gather"); var n := maxi(9, l.size() * 3)
	if deep:   # the floor gives way in bright cracks first
		for p: Vector2 in l:
			for k in (5 if l.size() == 1 else 2): var w := k * TAU / 5.0 + p.x + 0.4; var r := Fx.cut("blade", Vector3(0.2, 0.05, t * 0.9), lit.lightened(0.35), Vector3(p.x + cos(w) * t * 0.5, 0.05, p.y + sin(w) * t * 0.5)); r.rotation.y = -w - PI / 2; r.set_meta("crack", r.scale); o.add_child(r)
	for k in n:
		var p: Vector2 = l[k % l.size()]; var w := k * 2.4; var h := Node3D.new(); h.set_meta("at", Vector3(p.x, 0, p.y)); h.set_meta("way", w); h.set_meta("far", t * (0.3 + 0.55 * fmod(k * 0.618, 1.0)) if deep else t * (1.05 if l.size() == 1 else 1.3)); h.set_meta("n", k)
		var q := Gifts.piece(g[0], g[3], g[4]); q.scale = Vector3.ONE * (1.25 if k % 2 else 0.95); h.add_child(q); o.add_child(h)
	if not deep: for p: Vector2 in l: var b := Fx.ball(Vector3.ONE * minf(t, 1.5) * 0.6, lit.lightened(0.55), Vector3(p.x, 0.7, p.y)); b.set_meta("core", b.scale); o.add_child(b)

static func coming(a: Dictionary, rad: float, from: Vector3, c: Color, hero := "") -> Node3D:   # what is about to land here; `from` is where it was thrown, as seen from here
	var o := Node3D.new(); o.set_meta("from", from)
	if Fx.off: return o
	var what: String = "throw" if a.has("throw") else a.get("boom", "")
	o.set_meta("what", what)
	match what:
		"throw": var s := Fx.shot(a.throw); s.scale *= a.get("big", 1.0); o.add_child(s); Fx.outline(s, c)
		"sunrise":   # the light under the floor, growing
			var s := Fx.shot("sunball"); s.scale *= clampf(rad * 0.4, 0.5, 1.6); o.add_child(s); Fx.outline(s, c); rays(o, rad, 12)
		"tapestry":
			for k in 8:   # her bobbins come down first, wound in every colour
				var w := TAU * k / 8; var h := Node3D.new(); h.position = Vector3(cos(w) * rad * 0.95, 0, sin(w) * rad * 0.95); h.rotation = Vector3(0.35 * sin(w), 0, -0.35 * cos(w)); o.add_child(h); var y: Color = [Color(0.95, 0.3, 0.5), Color(1, 0.8, 0.4), Color(0.6, 0.4, 0.95), Color(0.4, 0.85, 0.9)][k % 4]
				h.add_child(Fx.rod(Vector3(0.13, 1.2, 0.13), Color(0.62, 0.42, 0.26))); h.add_child(Fx.limb([[0, -0.34, 0, 0.2, 0.2], [0, 0, 0, 0.46, 0.46], [0, 0.34, 0, 0.2, 0.2]], y, true)); for e in [-1, 1]: h.add_child(Fx.disc_of(0.2, 0.08, Color(0.74, 0.52, 0.32), Vector3(0, 0.42 * e, 0), false)); h.add_child(Fx.hoop(0.2, 0.05, y.lightened(0.45), Vector3(0, 0.13 * e, 0)))
		"sunfall", "noon": var s := Fx.shot("sunball"); s.scale *= clampf(rad * 0.36, 0.5, 1.25); o.add_child(s); Fx.outline(s, c); rays(o, rad, 8)
		"pillar":
			var s := staff(rad) if a.get("shape", "") == "lane" else Fx.rod(Vector3(0.8, 1.5, 0.8), Color(0.95, 0.72, 0.3)); o.add_child(s); Fx.outline(s, c)
			if a.get("shape", "") == "lane": o.position.x = -rad; o.set_meta("what", "topple")
		"roots", "frost":
			var k := 0
			for p in Form.along(a, rad):
				for j in (3 if a.get("shape", "") != "" else 9):
					var q: Vector2 = p + Vector2.from_angle(k * 2.4) * Form.thick(a, rad) * (0.35 + 0.5 * fmod(k * 0.37, 1.0)); k += 1
					var b := Fx.cone(Vector3(0.28, 1.1, 0.28), Color(0.42, 0.55, 0.3) if what == "roots" else Color(0.75, 0.92, 1), Vector3(q.x, 0, q.y), what == "frost"); b.rotation = Vector3(0.3 * sin(k), k, 0.3 * cos(k * 1.7)); o.add_child(b)
		"glyph", "written":
			var loop: PackedVector2Array = Form.loops(a, rad * 0.86)[0]; var n := 28; var long := 0.0; var ink := c.lightened(0.35)   # the line round it is written stroke by stroke, and the sign of life stands up in the middle
			for k in loop.size(): long += loop[k].distance_to(loop[(k + 1) % loop.size()])
			var side := 0; var gone := 0.0
			for k in n:
				var way := long * k / n
				while gone + loop[side].distance_to(loop[(side + 1) % loop.size()]) < way and side < loop.size() - 1: gone += loop[side].distance_to(loop[side + 1]); side += 1
				var to := loop[(side + 1) % loop.size()] - loop[side]; var at := loop[side] + to.normalized() * (way - gone)
				var bar := Fx.block(Vector3(0.12, 0.1 + 0.22 * (k % 3), long / n * 0.72), ink, Vector3(at.x, 0.12, at.y), true); bar.rotation.y = atan2(to.x, to.y); bar.set_meta("stroke", float(k) / n); o.add_child(bar)
			var sign_ := Node3D.new(); sign_.set_meta("sign", clampf(rad * 0.5, 0.75, 1.5)); o.add_child(sign_); var up := Fx.hoop(0.34, 0.11, ink, Vector3(0, 1.5, 0)); up.rotation.x = PI / 2; up.scale = Vector3(0.8, 1, 1.2); sign_.add_child(up)
			sign_.add_child(Fx.block(Vector3(0.16, 1.1, 0.16), ink, Vector3(0, 0.55, 0), true)); sign_.add_child(Fx.block(Vector3(0.8, 0.16, 0.16), ink, Vector3(0, 0.98, 0), true)); o.set_meta("what", "write")
		"winejar": var s := Revel.jar(Color(0.85, 0.48, 0.3), Color(0.2, 0.12, 0.14), 1.15); o.add_child(s); Fx.outline(s, c); o.set_meta("what", "throw")
		_:
			if what in Court.FALLS: o.set_meta("what", "drop"); o.add_child(Court.build(what, rad))
			elif Heroes.DATA.has(hero): own(o, a, rad, hero)
	return o
static func rays(o: Node3D, rad: float, n: int) -> void:   # the sun's light on the floor, before the sun is there
	for i in n:
		var m := MeshInstance3D.new(); m.mesh = Bursts._bow(360.0 / n * 0.52, 0.8, 0.0); m.material_override = Fx.glow(Color(1.0, 0.8, 0.3) if i % 2 else Color(1.0, 0.62, 0.2), 0.6); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.rotation.y = TAU * i / n; m.set_meta("ray", rad * (0.98 if i % 2 else 0.8)); o.add_child(m)
static func _shine(o: Node3D, prog: float, out: float) -> void:
	for h: Node3D in o.get_children():
		if h.has_meta("ray"): h.position.y = 0.14 - o.position.y; h.scale = Vector3(1, 1, 1) * maxf(0.02, float(h.get_meta("ray")) * out * minf(1.0, prog * 6.0))
static func fall(o: Node3D, prog: float) -> void:   # prog 0 to 1: how near it is
	match o.get_meta("what", ""):
		"throw":
			var f: Vector3 = o.get_meta("from"); var p := f.lerp(Vector3(0, 0.3, 0), prog); p.y = lerpf(1.4, 0.3, prog) + sin(prog * PI) * (1.6 + Vector2(f.x, f.z).length() * 0.18); o.position = p; o.rotation = Vector3(prog * 7.0, prog * 3.0, 0)
		"sunrise": o.position.y = lerpf(-1.8, 0.35, prog * prog); o.rotation.y = prog * 1.2; _shine(o, prog, minf(1.0, 0.2 + prog * 0.9))
		"tapestry": o.position.y = lerpf(5.0, 0.5, prog * prog)
		"sunfall", "noon": o.position.y = lerpf(7.0, 0.5, pow(prog, 1.4)); o.rotation.y = prog * 2.0; _shine(o, prog, 0.35 + 0.65 * prog)
		"write":
			for h: Node3D in o.get_children():
				if h.has_meta("stroke"): h.visible = prog * 1.25 >= float(h.get_meta("stroke"))
				elif h.has_meta("sign"): var q := smoothstep(0.1, 0.8, prog); h.position.y = -0.6 + 0.8 * q; h.scale = Vector3.ONE * float(h.get_meta("sign")) * maxf(0.01, q); h.rotation.y = (1.0 - q) * 3.0
		"pillar": o.position.y = lerpf(9.0, 0.4, prog * prog); o.rotation = Vector3(prog * 3.0, prog * 2.0, 0)
		"topple": o.rotation.z = -prog * prog * PI * 0.5
		"drop": o.position.y = lerpf(8.0, 1.5, pow(prog, 1.4))
		"sky": var k := 0; for h: Node3D in o.get_children(): var q := clampf(prog * 1.35 - 0.35 * fmod(k * 0.618, 1.0), 0.0, 1.0); h.position.y = lerpf(8.0, 0.3, pow(q, 1.4)); (h.get_child(0) as Node3D).rotation = Vector3(prog * 6.0, prog * 9.0, 0); h.scale = Vector3.ONE * maxf(0.01, 1.0 if q < 1.0 else 0.01); k += 1
		"deep", "gather":
			var deep: bool = o.get_meta("what") == "deep"
			for h: Node3D in o.get_children():
				if h.has_meta("crack"): h.scale = (h.get_meta("crack") as Vector3) * Vector3(1, 1, minf(1.0, prog * 1.6 + 0.02)); continue
				if h.has_meta("core"): h.scale = (h.get_meta("core") as Vector3) * maxf(0.02, prog * prog); continue
				var k: int = h.get_meta("n"); var w: float = h.get_meta("way"); var far: float = h.get_meta("far"); var q := clampf(prog * 1.5 - 0.5 * fmod(k * 0.38, 1.0), 0.0, 1.0)
				if deep: h.position = (h.get_meta("at") as Vector3) + Vector3(cos(w) * far, -0.5 + 1.5 * q * q, sin(w) * far); h.rotation = Vector3(prog * 5.0, w, k)
				else: var r := far * (1.0 - prog * prog * 0.85); var v := w + prog * 5.0; h.position = (h.get_meta("at") as Vector3) + Vector3(cos(v) * r, 0.35 + 0.9 * prog, sin(v) * r); h.rotation = Vector3(0, -v, prog * 3.0)
				h.scale = Vector3.ONE * minf(1.0, prog * 6.0 + 0.01)
		"roots", "frost": o.position.y = lerpf(-0.6, 0.05, prog)
		"glyph", "written": o.position.y = 0.3 + prog * 1.1; for x: Node3D in o.get_children(): x.rotation.y = prog * 5.0
static func staff(half: float) -> Node3D:   # it stands on its end, and falls along +x
	var o := Node3D.new(); o.add_child(Fx.rod(Vector3(0.75, half * 2.0, 0.75), Color(0.24, 0.22, 0.3), Vector3(0, half, 0)))
	for y in [0.35, half * 2.0 - 0.35]: o.add_child(Fx.disc_of(0.5, 0.6, Color(1, 0.8, 0.35), Vector3(0, y, 0)))
	return o
static func lay(m: Node3D, at: Vector3, half: float, turn: float) -> void:   # the staff, just fallen
	if Fx.off: return
	var hub := Node3D.new(); m.add_child(hub); hub.position = at; hub.rotation.y = -turn
	var s := staff(half); hub.add_child(s); s.position = Vector3(-half, 0.35, 0); s.rotation.z = -PI * 0.5
	var tw := hub.create_tween(); tw.tween_interval(0.3); tw.tween_property(hub, "position:y", -1.2, 0.25); tw.tween_callback(hub.queue_free)
