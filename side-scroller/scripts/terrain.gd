class_name Terrain
extends Node2D
## Draws a room's ground from its tiles: dark body, uneven edge, a lit rim,
## and whatever grows on top.

const T := Grid.T
var grid: Grid
var pal: Dictionary
var plants: Node2D
var water: Node2D
var seed_n := 0
var region := ""


func setup(g: Grid, palette: Dictionary, room_seed: int) -> void:
	grid = g
	pal = palette
	seed_n = room_seed
	region = pal.get("id", "")
	if plants == null:
		plants = Node2D.new()
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/sway.gdshader")
		plants.material = m
		plants.draw.connect(_draw_plants)
		add_child(plants)
		water = Node2D.new()
		var wm := ShaderMaterial.new()
		wm.shader = preload("res://shaders/lethe.gdshader")
		water.material = wm
		water.draw.connect(_draw_water)
		add_child(water)
	redraw()


func redraw() -> void:
	queue_redraw()
	if plants:
		plants.queue_redraw()
		water.queue_redraw()


## Outside the room we draw solid tiles as if they carry on, 6 tiles deep.
func _ground(x: int, y: int) -> bool:
	var c := grid.at(x, y)
	return c == Grid.SOLID or c == Grid.WEAK or c == Grid.CRACK


func _draw() -> void:
	var ink: Color = pal.ink
	var pad := 8
	# Body, one strip per run of tiles
	for y in range(-pad, grid.h + pad):
		var x := -pad
		while x < grid.w + pad:
			if _ground(x, y):
				var x0 := x
				while x < grid.w + pad and _ground(x, y):
					x += 1
				draw_rect(Rect2(x0 * T, y * T, (x - x0) * T, T + 0.5), ink)
			else:
				x += 1
	var own := Art.tile(region, "ground", 0.0) != null
	if own:
		for y in range(-pad, grid.h + pad):
			for x in range(-pad, grid.w + pad):
				if _ground(x, y):
					draw_texture_rect(Art.tile(region, "ground", Ink.h(x, y, seed_n + 1)), Rect2(x * T, y * T, T + 0.5, T + 0.5), false)
	# Faint stones inside the body
	for y in range(-1, grid.h + 1):
		for x in range(-1, grid.w + 1):
			if not own and _ground(x, y) and Ink.h(x, y, seed_n) > 0.8:
				var c := Vector2(x + 0.5, y + 0.5) * T
				var s := Ink.h(x, y, 5)
				draw_colored_polygon(Ink.smooth(PackedVector2Array([c + Vector2(-20, -8 - 6 * s), c + Vector2(14, -14), c + Vector2(24 * s + 4, 10), c + Vector2(-14, 14)]), 1), ink.lightened(0.045))
	# Edges
	for y in range(-1, grid.h + 1):
		for x in range(-1, grid.w + 1):
			if not _ground(x, y):
				continue
			if not _ground(x, y - 1):
				_edge(Vector2(x, y) * T, Vector2.RIGHT, Vector2.UP, x, y, not _ground(x - 1, y), not _ground(x + 1, y))
			if not _ground(x, y + 1):
				_edge(Vector2(x + 1, y + 1) * T, Vector2.LEFT, Vector2.DOWN, x + 7, y, not _ground(x + 1, y), not _ground(x - 1, y))
			if not _ground(x - 1, y):
				_edge(Vector2(x, y + 1) * T, Vector2.UP, Vector2.LEFT, y + 31, x, not _ground(x, y + 1), not _ground(x, y - 1))
			if not _ground(x + 1, y):
				_edge(Vector2(x + 1, y) * T, Vector2.DOWN, Vector2.RIGHT, y + 57, x, not _ground(x, y - 1), not _ground(x, y + 1))
	for y in range(-1, grid.h + 1):
		for x in range(-1, grid.w + 1):
			var c := grid.at(x, y)
			if c == Grid.PLANK:
				_plank(x, y)
			elif c == Grid.THORN:
				_thorn(x, y)
			elif c == Grid.CRACK:
				_crack(x, y)
			elif c == Grid.WEAK:
				_weak(x, y)


## One tile's edge: a lumpy lip outside the tile, a glow fading inwards, a bright line.
func _edge(a: Vector2, along: Vector2, out: Vector2, k: int, k2: int, open_a: bool, open_b: bool) -> void:
	var part := "top" if out == Vector2.UP else ("under" if out == Vector2.DOWN else "side")
	var tex := Art.tile(region, part, Ink.h(k, k2, seed_n + 2))
	if tex:       # the ground's edge is 24 from the open side of the picture
		var flip := Vector2(-1, 1) if out == Vector2.RIGHT else Vector2.ONE
		var corner := Vector2(minf(a.x, a.x + along.x * T), minf(a.y, a.y + along.y * T))
		draw_set_transform(corner, 0.0, flip)
		draw_texture_rect(tex, {"top": Rect2(0, -24, T, 72), "under": Rect2(0, -48, T, 72), "side": Rect2(-24, 0, 48, T)}[part], false)
		draw_set_transform(Vector2.ZERO)
		return
	var n := 4
	var lip := PackedVector2Array()
	var top := out == Vector2.UP
	var bump := 3.0 if top else 9.0
	for i in n + 1:
		var f := float(i) / n
		var o := 0.0
		if i > 0 and i < n:
			o = Ink.h(k * n + i, k2, seed_n + 3) * bump
		elif i == 0 and not open_a:
			o = Ink.h(k, k2, seed_n + 9) * bump * 0.6
		elif i == n and not open_b:
			o = Ink.h(k + (1 if along.x > 0 or along.y > 0 else -1), k2, seed_n + 9) * bump * 0.6
		lip.append(a + along * (f * T) + out * o)
	var body := lip.duplicate()
	body.append(a + along * T - out * 2.0)
	body.append(a - out * 2.0)
	draw_colored_polygon(body, pal.ink)
	var rim: Color = pal.rim
	var depth := 30.0 if top else 20.0
	var glow_a := 0.30 if top else 0.13
	var cols := PackedColorArray([Color(rim, glow_a), Color(rim, glow_a), Color(rim, 0), Color(rim, 0)])
	for i in n:
		draw_polygon(PackedVector2Array([lip[i], lip[i + 1], lip[i + 1] - out * depth, lip[i] - out * depth]), cols)
	draw_polyline(lip, Color(rim, 0.85 if top else 0.32), 2.4 if top else 1.6, true)


## One whole tile from a picture. False if there is none.
func _tile(part: String, x: int, y: int, turn: float) -> bool:
	var tex := Art.tile(region, part, Ink.h(x, y, seed_n + 4))
	if tex == null:
		return false
	draw_set_transform(Vector2(x + 0.5, y + 0.5) * T, turn)
	draw_texture_rect(tex, Rect2(-T * 0.5, -T * 0.5, T, T), false)
	draw_set_transform(Vector2.ZERO)
	return true


func _plank(x: int, y: int) -> void:
	var p := Vector2(x, y) * T
	if _tile("plank", x, y, 0.0):
		return
	var left := grid.at(x - 1, y) != Grid.PLANK
	var right := grid.at(x + 1, y) != Grid.PLANK
	var ink: Color = pal.ink
	var l := 5.0 if left else 0.0
	var r := T - 5.0 if right else T
	draw_colored_polygon(PackedVector2Array([p + Vector2(l - (6 if left else 0), 0), p + Vector2(r + (6 if right else 0), 0), p + Vector2(r, 9), p + Vector2(T * 0.5, 12 + 5 * Ink.h(x, y)), p + Vector2(l, 9)]), ink)
	draw_line(p + Vector2(l - (6 if left else 0), 0.5), p + Vector2(r + (6 if right else 0), 0.5), Color(pal.rim, 0.9), 2.4, true)
	# Roots hanging under it
	for i in 2:
		var rx := T * (0.2 + 0.5 * i + 0.2 * Ink.h(x, y, i))
		draw_line(p + Vector2(rx, 8), p + Vector2(rx + 4 * Ink.h(x, y, i + 4), 16 + 16 * Ink.h(x, y, i + 8)), ink, 2.0, true)


func _thorn(x: int, y: int) -> void:
	# Points away from whatever solid tile it grows on
	var out := Vector2.UP
	if _ground(x, y + 1):
		out = Vector2.UP
	elif _ground(x, y - 1):
		out = Vector2.DOWN
	elif _ground(x - 1, y):
		out = Vector2.RIGHT
	elif _ground(x + 1, y):
		out = Vector2.LEFT
	elif grid.at(x, y + 1) == Grid.THORN:
		pass
	if _tile("thorn", x, y, out.angle() + PI * 0.5):
		return
	var c := Vector2(x + 0.5, y + 0.5) * T
	var along := out.orthogonal()
	var root := c - out * T * 0.5
	for i in 4:
		var f := (i + 0.5) / 4.0 - 0.5 + (Ink.h(x, y, i) - 0.5) * 0.12
		var b := root + along * f * T
		var tip := b + out * T * (0.62 + 0.34 * Ink.h(x, y, i + 9)) + along * (Ink.h(x, y, i + 20) - 0.5) * 18.0
		var pts := PackedVector2Array([b - along * 6.5 - out * 3, tip, b + along * 6.5 - out * 3])
		draw_colored_polygon(pts, Color("1c0a18"))
		draw_polyline(PackedVector2Array([pts[0], tip, pts[2]]), Color("ff6b8f", 0.75), 1.6, true)


func _crack(x: int, y: int) -> void:
	if _tile("crack", x, y, 0.0):
		return
	var p := Vector2(x, y) * T
	var c := Color(pal.rim, 0.75)
	var m := p + Vector2(T * (0.3 + 0.4 * Ink.h(x, y)), T * 0.45)
	draw_polyline(PackedVector2Array([p + Vector2(T * 0.5, 0), m, p + Vector2(T * 0.35, T)]), c, 2.0, true)
	draw_line(m, p + Vector2(T, T * 0.6), c, 1.6, true)
	draw_line(m, p + Vector2(0, T * 0.7), c, 1.6, true)


func _weak(x: int, y: int) -> void:
	if _tile("weak", x, y, 0.0):
		return
	var p := Vector2(x, y) * T
	var c := Color(pal.rim, 0.3)
	draw_polyline(PackedVector2Array([p + Vector2(4, T * 0.3), p + Vector2(T * 0.45, T * 0.5), p + Vector2(T * 0.4, T * 0.9)]), c, 1.5, true)


## River water, one strip per run, reaching half a tile above its cells' foot.
func _draw_water() -> void:
	for y in grid.h:
		var x := 0
		while x < grid.w:
			if grid.at(x, y) != Grid.LETHE:
				x += 1
				continue
			var x0 := x
			while x < grid.w and grid.at(x, y) == Grid.LETHE:
				x += 1
			var top := grid.at(x0, y - 1) != Grid.LETHE
			var n := (x - x0) * 4
			for i in n:
				var a := (x0 + i / 4.0) * T
				var b := a + T / 4.0
				var y0 := y * T + (4.0 if top else 0.0)
				var c0 := Color("cfe6ff", 0.75) if top else Color("5b6fb8", 0.55)
				var c1 := Color("3c4a94", 0.75)
				var uv := 1.0 if top else 0.0
				water.draw_polygon(PackedVector2Array([Vector2(a, y0), Vector2(b, y0), Vector2(b, (y + 1) * T), Vector2(a, (y + 1) * T)]),
					PackedColorArray([c0, c0, c1, c1]), PackedVector2Array([Vector2(0, uv), Vector2(0, uv), Vector2.ZERO, Vector2.ZERO]))


# ---- Things that sway --------------------------------------------------------

func _draw_plants() -> void:
	var scene: String = pal.scene
	for y in range(0, grid.h + 1):
		for x in range(-1, grid.w + 1):
			if not _ground(x, y) or grid.at(x, y) == Grid.CRACK:
				continue
			var above := grid.at(x, y - 1)
			if not _ground(x, y - 1) and Art.tile(region, "top", 0.0) == null and (above == Grid.EMPTY or above == Grid.GATE):
				_tuft(x, y)
				var r := Ink.h(x, y, seed_n + 40)
				if r > 0.62:
					_flower(x, y, r, scene)
			if not _ground(x, y + 1) and Art.tile(region, "under", 0.0) == null and Ink.h(x, y, seed_n + 60) > 0.55:
				_hanging(x, y)


func _blade(a: Vector2, b: Vector2, w: float, c: Color) -> void:
	var n := (b - a).normalized().orthogonal() * w
	plants.draw_polygon(PackedVector2Array([a - n, b, a + n]), PackedColorArray([c, c, c]), PackedVector2Array([Vector2.ZERO, Vector2(0, clampf(absf(b.y - a.y) / 60.0, 0.1, 1.6)), Vector2.ZERO]))


func _dot(c: Vector2, r: float, col: Color, sway: float, squash := 1.0, rot := 0.0) -> void:
	var pts := Ink.oval(c, r, r * squash, rot, 9)
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(col)
	var uv := PackedVector2Array()
	uv.resize(pts.size())
	uv.fill(Vector2(0, sway))
	plants.draw_polygon(pts, cols, uv)


func _tuft(x: int, y: int) -> void:
	var g: Color = pal.grass
	for i in 6:
		var h1 := Ink.h(x, y, i)
		var px := (x + (i + h1) / 6.0) * T
		var a := Vector2(px, y * T + 3)
		var tall := 7.0 + 17.0 * Ink.h(x, y, i + 10) * (0.6 + 0.8 * Ink.h(x / 3, y, 77))
		_blade(a, a + Vector2((h1 - 0.5) * 14, -tall), 2.2, g.lerp(pal.rim, 0.25 * Ink.h(x, y, i + 30)))


func _flower(x: int, y: int, r: float, scene: String) -> void:
	var root := Vector2((x + 0.2 + 0.6 * Ink.h(x, y, 41)) * T, y * T + 2)
	var bloom: Color = pal.bloom
	var stem: Color = pal.grass
	match scene:
		"meadow":  # asphodel: a tall stalk with pale stars up it
			var tall := 46.0 + 44.0 * Ink.h(x, y, 42)
			_blade(root, root + Vector2(4, -tall), 2.4, stem)
			for i in 7:
				var f := 0.45 + 0.55 * i / 6.0
				var p := root + Vector2(4 * f + (4 if i % 2 else -4) * (1.25 - f), -tall * f)
				_dot(p, 4.6 * (1.3 - f * 0.8), Color(bloom, 0.92), f * tall / 60.0, 0.8)
		"pines":
			if r > 0.8:
				for i in 3:
					_blade(root + Vector2(i * 5 - 5, 0), root + Vector2(i * 13 - 13, -20 - 8 * (i % 2)), 3.0, stem.lightened(0.08))
			else:  # mushrooms
				_blade(root, root + Vector2(0, -13), 3.0, stem.lightened(0.2))
				_dot(root + Vector2(0, -13), 8.0, Color(bloom, 0.8), 0.1, 0.5)
		"court":  # spider lilies
			var tall := 34.0 + 22.0 * Ink.h(x, y, 42)
			_blade(root, root + Vector2(0, -tall), 1.8, stem)
			for i in 7:
				var a := -PI * (0.08 + 0.84 * i / 6.0)
				_blade_at(root + Vector2(0, -tall), Vector2.from_angle(a) * (13 + 4 * (i % 2)), Color(bloom, 0.95), tall / 60.0)
		"isle":  # violets
			for i in 3:
				var tip := root + Vector2(i * 11 - 11, -15 - 7 * (i % 2))
				_blade(root, tip, 1.4, stem.lightened(0.1))
				for k in 4:
					_dot(tip + Vector2.from_angle(TAU * k / 4 + 0.6) * 3.4, 3.4, bloom, 0.3)
				_dot(tip, 1.8, Color("ffe08a"), 0.3)
		"kur":  # nothing grows here; clay lamps, lit
			if r > 0.8:
				_dot(root + Vector2(0, -4), 8.0, (pal.rim as Color).darkened(0.45), 0.0, 0.55)
				_dot(root + Vector2(6, -11), 4.6, Color("ffb84a"), 0.35, 1.5)
				_dot(root + Vector2(6, -10), 2.4, Color("fff1c0"), 0.35, 1.5)
		"garden":  # dahlias and marigolds
			var tall := 26.0 + 34.0 * Ink.h(x, y, 42)
			var c := bloom if Ink.h(x, y, 43) > 0.5 else Color("ff9a3d")
			_blade(root, root + Vector2(0, -tall), 2.4, stem)
			for ring_n: int in [10, 7]:
				var rr := 9.0 if ring_n == 10 else 4.5
				for k in ring_n:
					_dot(root + Vector2(0, -tall) + Vector2.from_angle(TAU * k / ring_n) * rr, 4.2, c.lightened(0.0 if ring_n == 10 else 0.22), tall / 60.0)


func _blade_at(a: Vector2, d: Vector2, c: Color, sway: float) -> void:
	var n := d.normalized().orthogonal() * 1.6
	var uv := Vector2(0, sway)
	plants.draw_polygon(PackedVector2Array([a - n, a + d + Vector2(0, -3), a + n]), PackedColorArray([c, c, c]), PackedVector2Array([uv, uv, uv]))


func _hanging(x: int, y: int) -> void:
	var a := Vector2((x + 0.15 + 0.7 * Ink.h(x, y, 61)) * T, (y + 1) * T - 2)
	var l := 16.0 + 46.0 * Ink.h(x, y, 62)
	_blade(a, a + Vector2(5, l), 2.6, (pal.ink as Color).lightened(0.05))
	_blade(a + Vector2(8, 0), a + Vector2(6, l * 0.6), 2.0, (pal.ink as Color).lightened(0.05))
