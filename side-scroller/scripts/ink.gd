class_name Ink
## Small drawing helpers. All art is drawn by code; shapes get a smooth edge.

static var _glow: GradientTexture2D


static func glow_tex() -> GradientTexture2D:
	if _glow == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.1), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = g
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 128
		_glow.height = 128
	return _glow


## A soft light. Put it on a node with an additive material for a real glow.
static func glow(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
	ci.draw_texture_rect(glow_tex(), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)


static func blob(ci: CanvasItem, pts: PackedVector2Array, fill: Color, edge := Color(0, 0, 0, 0), width := 1.6) -> void:
	if pts.size() < 3:
		return
	if Geometry2D.triangulate_polygon(pts).is_empty():
		return
	ci.draw_colored_polygon(pts, fill)
	var ring := pts.duplicate()
	ring.append(pts[0])
	ci.draw_polyline(ring, edge if edge.a > 0.0 else fill, width, true)


static func oval(c: Vector2, rx: float, ry: float, rot := 0.0, n := 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return out


## A tapered limb: thick at a, thin at b.
static func limb(ci: CanvasItem, a: Vector2, b: Vector2, wa: float, wb: float, c: Color, edge := Color(0, 0, 0, 0)) -> void:
	var d := b - a
	if d.length() < 0.5:
		return
	var n := d.normalized().orthogonal()
	var base := d.angle()
	var pts := PackedVector2Array()
	for i in 7:
		pts.append(b + Vector2.from_angle(base - PI / 2 + PI * i / 6.0) * wb)
	for i in 7:
		pts.append(a + Vector2.from_angle(base + PI / 2 + PI * i / 6.0) * wa)
	blob(ci, pts, c, edge)


## Knee or elbow position for a two-part limb of the given lengths.
static func joint(a: Vector2, b: Vector2, l1: float, l2: float, bend: float) -> Vector2:
	var d := clampf(a.distance_to(b), 1.0, l1 + l2 - 0.1)
	var c := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	return a + (b - a).normalized().rotated(acos(c) * bend) * l1


## Round a closed shape's corners.
static func smooth(pts: PackedVector2Array, times := 2) -> PackedVector2Array:
	for _t in times:
		var out := PackedVector2Array()
		var n := pts.size()
		for i in n:
			var a := pts[i]
			var b := pts[(i + 1) % n]
			out.append(a.lerp(b, 0.25))
			out.append(a.lerp(b, 0.75))
		pts = out
	return pts


static func curve(a: Vector2, b: Vector2, c: Vector2, d: Vector2, n := 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(a.bezier_interpolate(b, c, d, float(i) / n))
	return out


## A repeatable random number from 0 to 1 for a tile or an index.
static func h(a: int, b := 0, c := 0) -> float:
	var v := (a * 374761393 + b * 668265263 + c * 1274126177) & 0x7fffffff
	v = ((v ^ (v >> 13)) * 1274126177) & 0x7fffffff
	return float((v ^ (v >> 16)) & 0xffff) / 65535.0
