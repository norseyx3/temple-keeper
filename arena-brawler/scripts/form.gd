class_name Form
## The shape an ability takes on the ground. Numbers only: the rules, the bots and the pictures all ask here, so they always agree.
## "" is a circle of `rad`. "ring" is safe inside `hole`. "lane", "cross" and "square" reach `rad` each way from the middle; lanes and crosses are `thin` to each side. "roads" is three lanes that meet in the middle.
const NAMES := ["", "ring", "lane", "cross", "square", "roads"]
const SUBS := ["", "land", "leave"]

static func turned(a: Dictionary, face: Vector2) -> Vector2:   # which way its long side points
	return face.orthogonal() if a.get("across", false) else face

static func _box(x: float, y: float) -> float: return Vector2(maxf(x, 0.0), maxf(y, 0.0)).length() + minf(maxf(x, y), 0.0)
static func out(a: Dictionary, rad: float, side: Vector2, v: Vector2) -> float:   # metres from the edge; below zero is inside
	match a.get("shape", ""):
		"ring": return maxf(v.length() - rad, a.hole - v.length())
		"lane": return _box(absf(v.dot(side)) - rad, absf(v.cross(side)) - a.thin)
		"square": return _box(absf(v.dot(side)) - rad, absf(v.cross(side)) - rad)
		"cross":
			var x := absf(v.dot(side)); var y := absf(v.cross(side))
			return minf(_box(x - rad, y - a.thin), _box(y - rad, x - a.thin))
		"roads":
			var o := 99.0; for k in 3: var u := side.rotated(TAU * k / 3.0); o = minf(o, _box(absf(v.dot(u) - rad * 0.5) - rad * 0.5, absf(v.cross(u)) - a.thin))
			return o
	return v.length() - rad

static func away(a: Dictionary, rad: float, side: Vector2, v: Vector2) -> Vector2:   # the quickest way out
	if a.get("shape", "") == "": return v.normalized() if v.length() > 0.1 else Vector2.ZERO
	var best := Vector2.ZERO; var far := -99.0
	for k in 8:
		var d := Vector2.from_angle(TAU * k / 8.0); var o := maxf(out(a, rad, side, v + d * 0.5), out(a, rad, side, v + d * 1.2) - 0.5)
		if o > far: far = o; best = d
	return best

static func thick(a: Dictionary, rad: float) -> float:   # how far the deepest point is from an edge
	match a.get("shape", ""):
		"ring": return (rad - a.hole) * 0.5
		"lane", "cross", "roads": return a.thin
	return rad

static func loops(a: Dictionary, rad: float) -> Array:   # its outline, with the long side along x
	var t: float = a.get("thin", rad)
	match a.get("shape", ""):
		"ring": return [_circle(rad), _circle(a.hole)]
		"lane": return [PackedVector2Array([Vector2(-rad, -t), Vector2(rad, -t), Vector2(rad, t), Vector2(-rad, t)])]
		"square": return [PackedVector2Array([Vector2(-rad, -rad), Vector2(rad, -rad), Vector2(rad, rad), Vector2(-rad, rad)])]
		"cross": return [PackedVector2Array([Vector2(-rad, -t), Vector2(-t, -t), Vector2(-t, -rad), Vector2(t, -rad), Vector2(t, -t), Vector2(rad, -t), Vector2(rad, t), Vector2(t, t), Vector2(t, rad), Vector2(-t, rad), Vector2(-t, t), Vector2(-rad, t)])]
		"roads":
			var l := PackedVector2Array()
			for k in 3: var w := TAU * k / 3.0; var u := Vector2.from_angle(w); l.append_array([u * rad - u.orthogonal() * -t, u * rad - u.orthogonal() * t, Vector2.from_angle(w + TAU / 6.0) * t / sin(TAU / 6.0)])
			return [l]
	return [_circle(rad)]
static func _circle(r: float) -> PackedVector2Array:
	var l := PackedVector2Array(); for k in 40: l.append(Vector2.from_angle(TAU * k / 40.0) * r)
	return l

static func along(a: Dictionary, rad: float) -> Array:   # a few spots spread over it, for whatever bursts out of the ground
	var l := []; var t := thick(a, rad)
	match a.get("shape", ""):
		"ring": for k in 7: l.append(Vector2.from_angle(TAU * k / 7.0) * (rad - t))
		"lane": for k in 4: l.append(Vector2(lerpf(-rad + t, rad - t, k / 3.0), 0))
		"cross": l = [Vector2.ZERO]; for k in 4: for m in [0.5, 1.0]: l.append(Vector2.from_angle(TAU * k / 4.0) * (rad - t) * m)
		"roads": l = [Vector2.ZERO]; for k in 3: for m in [0.5, 1.0]: l.append(Vector2.from_angle(TAU * k / 3.0) * (rad - t) * m)
		_: l = [Vector2.ZERO]
	return l

## Every ability has a number, the same on every computer, so a friend's screen can look up what a mark is.
static func stamp(abil: Dictionary, hero: String) -> void:
	var h := Heroes.every().find(hero)
	for i in Body.SLOTS.size():
		for k in SUBS.size():
			var a: Dictionary = abil[Body.SLOTS[i]] if k == 0 else abil[Body.SLOTS[i]].get(SUBS[k], {})
			if a: a["n"] = h * 64 + i * 4 + k + 1
static func of(n: int) -> Dictionary:
	n -= 1
	if n < 0 or n / 64 >= Heroes.every().size() or (n % 64) / 4 >= Body.SLOTS.size() or n % 4 >= SUBS.size(): return {}
	var a: Dictionary = Heroes.DATA[Heroes.every()[n / 64]][Body.SLOTS[(n % 64) / 4]]
	return a if n % 4 == 0 else a.get(SUBS[n % 4], {})
