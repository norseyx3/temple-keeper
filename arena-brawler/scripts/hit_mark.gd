class_name HitMark
extends RefCounted
## The mark a blow leaves in the air for a moment, by what struck: claws leave three lines, a blade one, a hammer a star.
## Small, and gone in a fifth of a second.
const TINT := {"spear": Color(1, 0.95, 0.8), "blunt": Color(1, 0.85, 0.45), "staff": Color(1, 0.8, 0.4), "blade": Color(0.92, 0.97, 1), "knife": Color(0.85, 1, 0.8), "claw": Color(1, 0.75, 0.65), "zap": Color(0.7, 0.9, 1), "fire": Color(1, 0.6, 0.25),
	"water": Color(0.5, 0.82, 1), "arrow": Color(1, 0.95, 0.75), "bite": Color(0.8, 1, 0.6), "glass": Color(0.78, 0.92, 1), "petal": Color(1, 0.7, 0.82), "bone": Color(0.95, 0.92, 0.8), "silk": Color(0.95, 0.9, 1), "note": Color(1, 0.85, 0.55), "ring": Color(1, 0.88, 0.45),
	"light": Color(1, 0.95, 0.6), "stone": Color(0.85, 0.8, 0.72), "ink": Color(0.45, 0.4, 0.7)}
static var made := {}

static func put(m: Node3D, at: Vector3, dir: Vector2, stuff: String, dmg: float) -> void:
	if Fx.off or dmg < 3.0: return
	var n := MeshInstance3D.new(); n.mesh = shape(stuff); n.material_override = _paint(); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(n)
	n.position = at + Vector3(0, 0.25, 0.55); var big := clampf(0.55 + dmg * 0.022, 0.6, 1.25)
	n.basis = Basis(Vector3.RIGHT, -0.95) * Basis(Vector3.BACK, -Vector2(dir.x, dir.y).angle() + (randf_range(-0.5, 0.5) if stuff in ["claw", "blade", "knife", "bite"] else randf_range(-0.15, 0.15)))   # flat toward the camera, along the blow
	var b := n.basis; var tw := n.create_tween()
	tw.tween_method(func(k: float): n.basis = b.scaled_local(Vector3.ONE * big * (0.55 + 0.6 * k)), 0.0, 1.0, 0.07)
	tw.tween_method(func(k: float): n.basis = b.scaled_local(Vector3(big * (1.15 + 0.15 * k), big * 1.15 * maxf(0.02, 1.0 - k), big)), 0.0, 1.0, 0.13)
	tw.tween_callback(n.queue_free)

static func shape(stuff: String) -> ArrayMesh:   # made once for each kind; x is the way of the blow
	if made.has(stuff): return made[stuff]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var c: Color = TINT.get(stuff, Color.WHITE)
	for l in [[Color(c.darkened(0.72), 1.0), 1.0, 1.0, 0.035, -0.01], [c, 1.0, 1.0, 0.0, 0.0], [c.lightened(0.75), 0.42, 0.72, 0.0, 0.01]]:   # a dark edge, the colour, and a hot middle
		st.set_color(l[0]); thin = l[1]; short = l[2]; more = l[3]; up = l[4]; _draw(st, stuff)
	made[stuff] = st.commit(); return made[stuff]
static var thin := 1.0; static var short := 1.0; static var more := 0.0; static var up := 0.0
static func _paint() -> StandardMaterial3D:
	if ink == null: ink = StandardMaterial3D.new(); ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ink.vertex_color_use_as_albedo = true; ink.vertex_color_is_srgb = true; ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ink.cull_mode = BaseMaterial3D.CULL_DISABLED; ink.render_priority = 2
	return ink
static var ink: StandardMaterial3D
static func _draw(st: SurfaceTool, stuff: String) -> void:
	match stuff:
		"claw": for k in [-1, 0, 1]: _cut(st, Vector2(k * 0.27, k * -0.1), PI * 0.5 - 0.3, 0.8 - absf(k) * 0.2, 0.07, 0.14)
		"blade": _cut(st, Vector2.ZERO, PI * 0.5 - 0.3, 1.15, 0.12, 0.3)
		"knife": _cut(st, Vector2.ZERO, 0.8, 0.7, 0.08, 0.0); _cut(st, Vector2.ZERO, -0.8, 0.7, 0.08, 0.0)
		"spear", "arrow": _cut(st, Vector2(0.15, 0), 0.0, 1.05, 0.09, 0.0); _cut(st, Vector2.ZERO, PI * 0.5, 0.42, 0.07, 0.0)
		"blunt", "staff", "stone": _star(st, 9 if stuff != "stone" else 6, 0.62, 0.3)
		"zap": _star(st, 5, 0.85, 0.13)
		"light", "note": _star(st, 8 if stuff == "light" else 4, 0.8, 0.12)
		"fire": for k in 5: _drop(st, k * TAU / 5.0, 0.18, 0.75, 0.17)
		"water": _ring(st, 0.5, 0.1); for k in 4: _drop(st, k * TAU / 4.0 + 0.4, 0.62, 0.86, 0.08)
		"petal": for k in 5: _drop(st, k * TAU / 5.0, 0.12, 0.6, 0.2)
		"glass": for k in 6: _shard(st, k * TAU / 6.0 + (k % 2) * 0.2, 0.22, 0.6 + 0.25 * (k % 2), 0.13)
		"bone": _cut(st, Vector2.ZERO, 0.6, 0.6, 0.12, 0.0); _cut(st, Vector2.ZERO, -0.6, 0.6, 0.12, 0.0); _star(st, 4, 0.35, 0.2)
		"bite": for side in [-1, 1]: for k in 4: _shard(st, side * PI * 0.5 + (k - 1.5) * 0.42, 0.66, 0.24, 0.13)
		"silk": _ring(st, 0.36, 0.045); _ring(st, 0.62, 0.045); for k in 3: _cut(st, Vector2.ZERO, k * PI / 3.0, 0.72, 0.035, 0.0)
		"ring": _ring(st, 0.6, 0.12)
		"ink": _star(st, 7, 0.55, 0.38); for k in 3: _drop(st, k * 2.1 + 0.3, 0.58, 0.85, 0.1)
		_: _star(st, 7, 0.6, 0.28)

static func _tri(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2) -> void:
	for p in ([a, b, c] if (b - a).cross(c - a) < 0.0 else [a, c, b]): st.add_vertex(Vector3(p.x, p.y, up))
static func _strip(st: SurfaceTool, l: Array, r: Array) -> void: for k in l.size() - 1: _tri(st, l[k], r[k], l[k + 1]); _tri(st, r[k], r[k + 1], l[k + 1])
static func _cut(st: SurfaceTool, mid: Vector2, turn: float, half: float, fat: float, bow: float) -> void:   # thin at both ends, a little curved
	var l := []; var r := []; half = half * short + more * 2.0
	for k in 19: var u := k / 9.0 - 1.0; var w := (fat * thin + more) * (1.0 - u * u); var y := bow * (1.0 - u * u * short * short) - bow * 0.5; l.append(Vector2(u * half, y + w).rotated(turn) + mid); r.append(Vector2(u * half, y - w).rotated(turn) + mid)
	_strip(st, l, r)
static func _star(st: SurfaceTool, points: int, far: float, near: float) -> void:   # its sides are drawn in, as a splash's are
	far = far * short + more * 2.0; near = near * (0.5 + 0.5 * thin) + more
	for k in points:
		var a := k * TAU / points; var h := PI / points; var tip := far * (1.0 if k % 2 == 0 else 0.78); var l := []; var r := []
		for q in 8: var u := q / 7.0; var d := lerpf(near, tip, u); var w := h * pow(1.0 - u, 1.7) * near / d; l.append(Vector2.from_angle(a - w) * d); r.append(Vector2.from_angle(a + w) * d)
		_strip(st, l, r); _tri(st, Vector2.ZERO, l[0], r[0])
static func _drop(st: SurfaceTool, a: float, near: float, far: float, fat: float) -> void:   # round behind, pointed in front
	var d := Vector2.from_angle(a); var s := d.orthogonal() * (fat * lerpf(thin, 1.0, 0.25) + more); var l := []; var r := []; var mid := (near + far) * 0.5; near = mid + (near - mid) * short - more; far = mid + (far - mid) * short + more * 1.6
	for k in 13: var u := k / 12.0; var w := sin(PI * pow(u, 0.72)); l.append(d * lerpf(near, far, u) + s * w); r.append(d * lerpf(near, far, u) - s * w)
	_strip(st, l, r)
static func _shard(st: SurfaceTool, a: float, near: float, far: float, fat: float) -> void:
	var d := Vector2.from_angle(a); var w := signf(far - near); var s := d.orthogonal() * (fat * lerpf(thin, 1.0, 0.2) + more); near -= more * w; far = near + (far - near) * short + more * 2.0 * w; _tri(st, d * near + s, d * near - s, d * far)
static func _ring(st: SurfaceTool, r: float, fat: float) -> void:
	var l := []; var o := []; fat = fat * thin + more
	for k in 41: var p := Vector2.from_angle(k * TAU / 40.0); l.append(p * (r - fat)); o.append(p * (r + fat))
	_strip(st, l, o)
