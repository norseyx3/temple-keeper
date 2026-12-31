class_name Icons
## Ability icons and the coloured tiles behind them. The figures themselves are in signs.gd. A file art/icons/<champion>_<slot>.png replaces one.
static func word(ci: CanvasItem, at: Vector2, t: String, size: int, col: Color) -> void: ci.draw_string(Look.bold, at - Vector2(Look.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
static func laurel(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:   # two branches that nearly meet at the top
	for s in [-1.0, 1.0]:
		var stem := PackedVector2Array(); for k in 13: stem.append(at + Vector2.from_angle(PI * 0.5 - s * lerpf(0.12, 2.62, k / 12.0)) * r)
		ci.draw_polyline(stem, col.darkened(0.25), maxf(1.2, r * 0.07), true)
		for k in 6:
			var a: float = PI * 0.5 - s * (0.42 + k * 0.42); var root: Vector2 = at + Vector2.from_angle(a) * r; var on: Vector2 = Vector2.from_angle(a - s * PI * 0.5)
			for side in [-1.0, 1.0]:
				var way: Vector2 = on.rotated(side * 0.62); var long: float = r * (0.5 - 0.03 * k); var wide: Vector2 = way.orthogonal() * r * 0.13; ci.draw_colored_polygon([root, root + way * long * 0.45 + wide, root + way * long, root + way * long * 0.45 - wide], col if side * s < 0 else col.darkened(0.14))
static func role(ci: CanvasItem, what: String, at: Vector2, r: float, a := 1.0) -> void:   # a dark coin with the role's sign in its colour
	var t := Art.tex("icons", "role_" + what.to_lower())
	if t: ci.draw_texture_rect(t, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, a)); return
	ci.draw_circle(at, r, Color(Look.ROLE_COL[what], a), true, -1.0, true); ci.draw_circle(at, r * 0.86, Color(0.07, 0.08, 0.13, a), true, -1.0, true)
	var k := r * 0.7; ci.draw_texture_rect(tex(what), Rect2(at - Vector2(k, k), Vector2(k, k) * 2.0), false, Color(Look.ROLE_COL[what], a))
static func role_badge(what: String, wide: int) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(wide, wide); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.draw.connect(func(): role(c, what, Vector2(wide, wide) * 0.5, wide * 0.5)); return c
static func draw(ci: CanvasItem, hero: String, slot: String, at: Vector2, r: float, c: Color) -> void:
	var t := Art.tex("icons", hero + "_" + slot)
	if t: ci.draw_texture_rect(t, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, c.a) if c.get_luminance() > 0.5 else c); return
	glyph(ci, hero + "_" + slot, at, r, c)
static var drawn := {}
static func tex(n: String) -> ImageTexture:
	if not drawn.has(n): var i := Signs.picture(n); i.generate_mipmaps(); drawn[n] = ImageTexture.create_from_image(i)
	return drawn[n]
static func glyph(ci: CanvasItem, n: String, at: Vector2, r: float, c: Color) -> void:
	var k := r * 11.0 / 9.0; ci.draw_texture_rect(tex(n), Rect2(at - Vector2(k, k), Vector2(k, k) * 2.0), false, c)
static func sign_of(n: String, wide: int, c: Color) -> TextureRect:   # one sign on its own, for a menu
	var t := TextureRect.new(); t.texture = tex(n); t.modulate = c; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.custom_minimum_size = Vector2(wide, wide); t.size = Vector2(wide, wide); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t

# ---- the tile behind an icon says two things at a glance: its colour what the ability does, its shape how you use it. No two in a kit share a colour.
const HUES := {"plain": [Color(0.62, 0.64, 0.72)], "hurt": [Color(0.9, 0.2, 0.17), Color(0.98, 0.5, 0.1), Color(0.93, 0.25, 0.5), Color(0.62, 0.32, 0.16), Color(0.72, 0.66, 0.12)], "hold": [Color(0.56, 0.28, 0.92), Color(0.85, 0.3, 0.9), Color(0.36, 0.3, 0.75)],
	"mend": [Color(0.2, 0.72, 0.28), Color(0.55, 0.8, 0.12), Color(0.1, 0.5, 0.32)], "guard": [Color(0.18, 0.42, 0.95), Color(0.4, 0.62, 0.95), Color(0.2, 0.28, 0.6)], "move": [Color(0.08, 0.78, 0.82), Color(0.1, 0.52, 0.56), Color(0.5, 0.88, 0.84)], "ult": [Color(1, 0.74, 0.16)]}
const HOLDS := ["stun", "lift", "root", "silence", "charm", "fear", "sleep", "blind", "wither", "pact", "ink"]
const GUARDS := ["shield", "counter", "aegis", "block", "ghost", "steady", "styx", "prophecy", "reborn"]
static var _hues := {}

static func does(slot: String, a: Dictionary) -> String:
	if slot == "f": return "ult"
	if slot == "m1": return "plain"
	if a.kind in ["dash", "leap", "blink", "join", "recall", "swap", "fetch", "seed", "stead"] or a.has("undo") or a.has("hurry"): return "move"
	if a.get("wall", false): return "guard"
	var gives: Array = a.get("gift", []) + a.get("own", [])
	if gives.any(func(x): return x[0] in GUARDS) and a.get("dmg", 0.0) < 8.0: return "guard"
	if a.get("heal", 0.0) > 0.0 or gives.any(func(x): return x[0] == "regen"): return "mend"
	if a.get("fx", []).any(func(x): return x[0] in HOLDS) or a.has("lure") or a.has("pull") or a.has("suck") or a.has("gather"): return "hold"
	if a.kind == "self" or a.kind == "friend": return "move" if gives.any(func(x): return x[0] == "haste") else "guard"
	return "hurt"
## The plainest thing an ability does, as a sign and a word. The lighter words come twice in a kit only when nothing else is true.
const WORDS := {"weaken": "Expose", "crack": "Brittle", "return": "Go back", "fetch": "Fetch ally", "noheal": "No heal", "life": "Can't die", "power": "Power up", "lift": "Knock-up", "seek": "Homing", "strike": "Damage", "fear": "Scare"}
const LIGHT := ["strike", "blast", "slow", "burn", "poison", "bleed", "seek", "volley", "speed", "chain", "reveal"]   # said twice only when there is nothing else to say
const HARD := [["lift", "lift"], ["stun", "stun"], ["sleep", "sleep"], ["root", "root"], ["charm", "charm"], ["fear", "fear"], ["silence", "silence"], ["blind", "blind"], ["pact", "mark"], ["ink", "weaken"], ["wither", "noheal"], ["brittle", "crack"]]
const SELF := [["prophecy", "life"], ["reborn", "life"], ["styx", "life"], ["hide", "vanish"], ["ghost", "dodge"], ["aegis", "reflect"], ["block", "reflect"], ["shield", "shield"]]
static func senses(a: Dictionary) -> Array:   # everything true of it, the weightiest first
	var l := []; var land: Dictionary = a.get("land", {}); var fx: Array = a.get("fx", []) + land.get("fx", []); var gives: Array = a.get("gift", []) + a.get("own", []) + a.get("gust", []) + land.get("gift", []); var after: Dictionary = a.get("after", {})
	if a.get("wall", false): l.append("wall")
	if a.has("riposte"): l.append("counter")
	if a.has("undo"): l.append("rewind")
	match a.kind:
		"dash": l.append("dash")
		"leap", "join": l.append("leap")
		"blink": l.append("blink")
		"seed": l.append("return")
		"swap", "stead": l.append("swap")
		"fetch": l.append("fetch")
	if a.has("spit") and not a.get("follow", false): l.append("turret")
	if a.get("trap", false): l.append("trap")
	if a.has("lure") or a.has("pull") or a.has("suck") or a.has("gather") or a.has("flow") or land.has("pull"): l.append("pull")
	for x in HARD: if fx.any(func(y): return y[0] == x[0]): l.append(x[1])
	if a.get("push", 0.0) >= 2.5: l.append("push")
	if a.get("heal", 0.0) >= 10.0 or (a.get("heal", 0.0) > 0.0 and (a.get("dmg", 0.0) <= a.heal or a.has("every"))): l.append("heal")
	for x in SELF: if gives.any(func(y): return y[0] == x[0]): l.append(x[1])
	if gives.any(func(y): return y[0] in ["fury", "hunt", "ambush"]): l.append("power")
	if gives.any(func(y): return y[0] == "watch"): l.append("reveal")
	if a.has("hurry") or a.has("rewind") or a.get("refresh", false): l.append("rewind")
	if gives.any(func(y): return y[0] in ["haste", "glide"]): l.append("speed")
	if gives.any(func(y): return y[0] == "regen") or a.get("drain", 0.0) >= 8.0 or after.get("heal", 0.0) > 0.0: l.append("heal")
	if a.kind == "shot" and a.get("pull", 0.0) >= 8.0: l.push_front("hook")
	if a.kind == "chain": l.append("chain")
	if a.has("homing"): l.append("seek")
	for x in [["slow", "slow"], ["burn", "burn"], ["venom", "poison"], ["bleed", "bleed"]]: if fx.any(func(y): return y[0] == x[0]): l.append(x[1])
	if a.get("count", 1) > 2 or a.has("stream") and a.kind == "shot": l.append("volley")
	if a.kind in ["lob", "zone", "nova", "harvest"]: l.append("blast")
	l.append("strike"); return l
static var _senses := {}
static func sense(hero: String, slot: String) -> String:
	if not _senses.has(hero):
		var d: Dictionary = Heroes.DATA[hero]; var used := []; var out := {}
		for s in ["space", "q", "m2", "e", "r", "ex1", "ex2", "m1", "f"]:
			var l := senses(d[s]); var free := l.filter(func(x): return not x in used); out[s] = l[0] if not l[0] in LIGHT or not free else free[0]
			out["big_" + s] = out[s] in used and out[s] in ["heal", "stun", "root", "pull", "push", "shield", "dash", "leap", "blink"] and d[s].has("cost"); used.append(out[s])
		_senses[hero] = out
	return _senses[hero][slot]
static func says(hero: String, slot: String) -> String: var n := sense(hero, slot); return "Big " + n if _senses[hero]["big_" + slot] else WORDS.get(n, n.capitalize())

static func how(slot: String, a: Dictionary) -> String:
	if slot == "f": return "rays"
	if a.get("wall", false): return "wall"
	match a.kind:
		"swing", "sweep": return "slash"
		"shot", "call", "muster", "chain", "harvest": return "point"
		"dash", "leap", "blink", "join", "recall", "swap", "fetch", "stead": return "chevrons"
		"zone", "lob", "seed": return "ground"
		"nova": return "burst"
	return "cross" if a.get("heal", 0.0) > 0.0 else "shield"
static func hue(hero: String, slot: String) -> Color:
	if not _hues.has(hero):
		var out := {}; var d: Dictionary = Heroes.DATA[hero]; var used := []
		for s in ["m1", "f", "space", "m2", "q", "e", "r", "ex1", "ex2"]:
			var best := Color.WHITE; var far := -1.0
			var l: Array = HUES[does(s, d[s])]
			for c: Color in l:
				if not c in used: best = c; far = 1.0; break
			if far < 0.0:   # that family is used up: the free colour least like the rest of the kit
				for f in ["hurt", "hold", "guard", "mend", "move"]:
					for c: Color in HUES[f]:
						if c in used: continue
						var near := 9.0; for u: Color in used: near = minf(near, Vector3(c.r - u.r, c.g - u.g, c.b - u.b).length())
						if near > far: far = near; best = c
			out[s] = best; used.append(best)
		_hues[hero] = out
	return _hues[hero][slot]

static func _at(l: PackedVector2Array, at: Vector2, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for v: Vector2 in l: o.append(at + v * r)
	return o
static var cuts := {}
static func _cuts(kind: String) -> Array:   # the shape behind a sign, kept inside the tile's round corners
	if cuts.has(kind): return cuts[kind]
	var tile_ := PackedVector2Array(); for q in 4: for k in 6: tile_.append(Vector2(0.68, 0.68) * [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][q] + Vector2.from_angle(PI * 0.5 * (q + k / 5.0)) * 0.32)
	var l := []
	match kind:
		"tile": l = [tile_]
		"foot": l = [[Vector2(-1, 0.48), Vector2(1, 0.48), Vector2(1, 1), Vector2(-1, 1)]]
		"rays": for k in 8: l.append([Vector2.ZERO, Vector2.from_angle(TAU * k / 8.0) * 1.6, Vector2.from_angle(TAU * k / 8.0 + 0.4) * 1.6])
		"slash": l = [[Vector2(-1, 0.25), Vector2(0.25, -1), Vector2(1, -1), Vector2(1, -0.25), Vector2(-0.25, 1), Vector2(-1, 1)]]
		"point": l = [[Vector2(0, -1), Vector2(0.94, -0.05), Vector2(0.5, -0.05), Vector2(0.5, 1), Vector2(-0.5, 1), Vector2(-0.5, -0.05), Vector2(-0.94, -0.05)]]
		"chevrons": for x in [-1.0, -0.12]: l.append([Vector2(x, -0.95), Vector2(x + 0.5, -0.95), Vector2(x + 1.1, 0), Vector2(x + 0.5, 0.95), Vector2(x, 0.95), Vector2(x + 0.6, 0)])
		"burst": var o := []; for k in 16: o.append(Vector2.from_angle(TAU * k / 16.0) * (0.98 if k % 2 == 0 else 0.68)); l = [o]
		"cross": l = [[Vector2(-0.45, -0.95), Vector2(0.45, -0.95), Vector2(0.45, -0.45), Vector2(0.95, -0.45), Vector2(0.95, 0.45), Vector2(0.45, 0.45), Vector2(0.45, 0.95), Vector2(-0.45, 0.95), Vector2(-0.45, 0.45), Vector2(-0.95, 0.45), Vector2(-0.95, -0.45), Vector2(-0.45, -0.45)]]
		"wall": for y in 3: for x in 2: var z := Vector2(-0.94 + 0.98 * x, -0.9 + 0.62 * y); l.append([z, z + Vector2(0.9, 0), z + Vector2(0.9, 0.55), z + Vector2(0, 0.55)])
		_: l = [[Vector2(-0.9, -0.9), Vector2(0, -0.98), Vector2(0.9, -0.9), Vector2(0.86, 0.2), Vector2(0.5, 0.68), Vector2(0, 0.98), Vector2(-0.5, 0.68), Vector2(-0.86, 0.2)]]
	var out := []; for x in l: for y in Geometry2D.intersect_polygons(PackedVector2Array(x), tile_): out.append(y)
	cuts[kind] = out; return out
static func _fill(ci: CanvasItem, kind: String, at: Vector2, r: float, c: Color) -> void:
	for x: PackedVector2Array in _cuts(kind): var y := _at(x, at, r); ci.draw_colored_polygon(y, c); y.append(y[0]); ci.draw_polyline(y, c, 1.0, true)
static func tile(ci: CanvasItem, hero: String, slot: String, at: Vector2, r: float, on := true, a := 1.0) -> void:
	var ab: Dictionary = Heroes.DATA[hero][slot]; var c := hue(hero, slot); var shape := how(slot, ab)
	if not on: var g := c.get_luminance(); c = Color(g, g, g).lerp(c, 0.68).darkened(0.4)
	_fill(ci, "tile", at, r, Color(c.darkened(0.32 if shape == "rays" else 0.55), a))
	if shape == "ground": ci.draw_circle(at, r * 0.94, Color(c, a), true, -1.0, true); ci.draw_circle(at, r * 0.74, Color(c.darkened(0.3), a), true, -1.0, true)
	else: _fill(ci, shape, at, r, Color(c, a))
	var t := Art.tex("icons", hero + "_" + slot); var k := r * 0.7; var n := hero + "_" + slot; var band := r > 24.0 and slot != "m1"
	if slot != "m1" and slot != "f": n = "do_" + sense(hero, slot)   # the main attack and the ultimate keep the champion's own picture
	if band:   # the word along the foot of the tile
		_fill(ci, "foot", at, r, Color(0.05, 0.05, 0.09, 0.86 * a)); word(ci, at + Vector2(0, r * 0.86), says(hero, slot), roundi(r * 0.36), Color(1, 0.96, 0.84, a) if on else Color(0.62, 0.62, 0.66, a)); at.y -= r * 0.2; k = r * 0.6
	if t: ci.draw_texture_rect(t, Rect2(at - Vector2(k, k), Vector2(k, k) * 2), false, Color(1, 1, 1, a) if on else Color(0.6, 0.6, 0.6, a)); return
	var e := maxf(1.0, r * 0.075)
	for v in [Vector2(e, 0), Vector2(-e, 0), Vector2(0, e), Vector2(0, -e), Vector2(e, e), Vector2(0, e * 2.0)]: glyph(ci, n, at + v, k, Color(0.05, 0.04, 0.09, a))
	glyph(ci, n, at, k, Color(1, 0.98, 0.9, a) if on else Color(0.62, 0.62, 0.66, a))
