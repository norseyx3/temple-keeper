class_name FarmMap
## One area: its ground, the things standing on it, and its soil. Pure data, no nodes.

enum { GRASS, PATH, WATER, MARBLE, WALL }

var id := ""
var w := 0
var h := 0
var ground := PackedByteArray()
var obj := {}      # Vector2i -> {"t": type, ...}; parts of a big thing point at its corner with "at"
var soil := {}     # Vector2i -> {"wet", "crop", "age", "picks", "ripe", "ash", "dead"}
var start := Vector2i.ZERO

func _init(id_ := "", w_ := 0, h_ := 0) -> void:
	id = id_
	w = w_
	h = h_
	ground.resize(w * h)

func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < w and c.y < h

func at(c: Vector2i) -> int:
	return ground[c.y * w + c.x] if inside(c) else WALL

func put(c: Vector2i, g: int) -> void:
	if inside(c): ground[c.y * w + c.x] = g

func rect(x: int, y: int, rw: int, rh: int, g: int) -> void:
	for yy in rh:
		for xx in rw: put(Vector2i(x + xx, y + yy), g)

func place(c: Vector2i, size: Vector2i, data: Dictionary) -> void:
	for y in size.y:
		for x in size.x:
			var d := data.duplicate()
			d["at"] = c
			obj[c + Vector2i(x, y)] = d

func blocked(c: Vector2i) -> bool:
	if at(c) == WATER or at(c) == WALL: return true
	if obj.has(c): return obj[c].t != "weed"
	return soil.has(c) and soil[c].crop == "grapes"

func near_water(c: Vector2i, r: int) -> bool:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if at(c + Vector2i(x, y)) == WATER: return true
	return false

func free_for_growth(c: Vector2i) -> bool:
	return at(c) == GRASS and not obj.has(c) and not soil.has(c)


# ---------- the two areas ----------

static func make_farm(rng: RandomNumberGenerator) -> FarmMap:
	var m := FarmMap.new("farm", 46, 34)
	for y in m.h:
		for x in m.w:
			if x == 0 or y == 0 or x == m.w - 1 or y == m.h - 1 or (y == 1 and x < 38): m.put(Vector2i(x, y), WALL)
	# the river comes down from the cliffs and bends round the sanctuary
	for y in range(0, m.h):
		var cx := 40.0 + sin(y * 0.33) * 1.6 - (maxf(0, y - 20) * 0.45)
		for x in m.w:
			if absf(x - cx) < 1.6: m.put(Vector2i(x, y), WATER)
	# paths: house to altars to gate
	m.rect(8, 8, 21, 1, PATH)
	m.rect(9, 7, 2, 1, PATH)
	m.rect(17, 3, 1, 5, PATH)
	m.rect(24, 4, 11, 9, MARBLE)
	for c in [Vector2i(24, 4), Vector2i(34, 4), Vector2i(24, 12), Vector2i(34, 12)]: m.put(c, GRASS)
	m.place(Vector2i(8, 4), Vector2i(4, 3), {"t": "house"})
	m.place(Vector2i(13, 6), Vector2i(1, 1), {"t": "hermes"})
	m.place(Vector2i(6, 7), Vector2i(1, 1), {"t": "well"})
	m.place(Vector2i(16, 2), Vector2i(3, 1), {"t": "gate"})
	var spots := [Vector2i(26, 5), Vector2i(29, 5), Vector2i(32, 5), Vector2i(26, 11), Vector2i(29, 11), Vector2i(32, 11)]
	for i in 6: m.place(spots[i], Vector2i.ONE, {"t": "altar", "god": Data.GOD_ORDER[i]})
	m.start = Vector2i(10, 8)
	_scatter(m, rng, [["olive", 12], ["oak", 24], ["cypress", 12], ["rock", 26], ["weed", 70]], Rect2i(4, 3, 26, 16))
	return m

static func make_under(rng: RandomNumberGenerator) -> FarmMap:
	var m := FarmMap.new("under", 30, 24)
	for y in m.h:
		for x in m.w:
			var d := Vector2((x - 14.5) / 14.0, (y - 11.5) / 11.0).length()
			if d + sin(x * 1.3) * .03 + cos(y * 1.7) * .03 > .97: m.put(Vector2i(x, y), WALL)
			elif absf(y - (17.5 + sin(x * .5) * 1.2)) < 1.2: m.put(Vector2i(x, y), WATER)
	m.rect(14, 3, 1, 5, PATH)
	m.place(Vector2i(13, 2), Vector2i(3, 1), {"t": "gate"})
	m.start = Vector2i(14, 3)
	_scatter(m, rng, [["poplar", 10], ["rock", 16], ["weed", 22]], Rect2i(10, 2, 9, 9))
	return m

static func _scatter(m: FarmMap, rng: RandomNumberGenerator, list: Array, clear: Rect2i) -> void:
	for entry in list:
		var left: int = entry[1]
		for attempt in 2000:
			if left == 0: break
			var c := Vector2i(rng.randi_range(1, m.w - 2), rng.randi_range(1, m.h - 2))
			if not m.free_for_growth(c): continue
			if clear.has_point(c) and not (entry[0] in ["weed", "rock"] and rng.randf() < .35 and c.y > 9): continue
			if absi(c.x - m.start.x) < 3 and absi(c.y - m.start.y) < 3: continue
			var hp := 3 if entry[0] in ["olive", "oak", "cypress", "poplar"] else 2 if entry[0] == "rock" else 1
			var t: String = "tree" if hp == 3 else entry[0]
			m.obj[c] = {"t": t, "kind": entry[0], "hp": hp, "at": c, "v": rng.randi() % 1000}
			left -= 1


# ---------- saving ----------

func to_dict() -> Dictionary:
	return {"id": id, "w": w, "h": h, "ground": Marshalls.raw_to_base64(ground), "obj": var_to_str(obj), "soil": var_to_str(soil), "start": [start.x, start.y]}

static func from_dict(d: Dictionary) -> FarmMap:
	var m := FarmMap.new(d.id, int(d.w), int(d.h))
	m.ground = Marshalls.base64_to_raw(d.ground)
	m.obj = str_to_var(d.obj)
	m.soil = str_to_var(d.soil)
	m.start = Vector2i(int(d.start[0]), int(d.start[1]))
	return m
