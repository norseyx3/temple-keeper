class_name MapData
extends RefCounted
## Arenas drawn as text, one letter per 2 metres.
##   . , floors   # wall   o column   ~ water (shots cross it, feet do not)   space = outside
##   1 2 where each side starts   O the orb   + a healing cup
const T := 2.0
const ALL := {
	"olympus": {"name": "Steps of Olympus", "theme": "olympus", "music": "olympus", "map": [
		"     .......     ",
		"   ....,,,....   ",
		"  ...+..,..+...  ",
		" .....#...#..... ",
		"..1...........2..",
		".1..,.o...o.,..2.",
		".1.,,...O...,,.2.",
		".1..,.o...o.,..2.",
		"..1...........2..",
		" .....#...#..... ",
		"  ...+..,..+...  ",
		"   ....,,,....   ",
		"     .......     "]},
	"xibalba": {"name": "Ball Court of Xibalba", "theme": "xibalba", "music": "xibalba", "map": [
		"  #####...#####  ",
		" ......+........ ",
		".......,,,.......",
		".1....#.,.#....2.",
		".1..,...,...,..2.",
		".1.,,...O...,,.2.",
		".1..,...,...,..2.",
		".1....#.,.#....2.",
		".......,,,.......",
		" ........+...... ",
		"  #####...#####  "]},
	"asphodel": {"name": "Asphodel Ford", "theme": "asphodel", "music": "asphodel", "map": [
		"    .........    ",
		"  ......+......  ",
		" .1....~~~....2. ",
		".1..o..~~~..o..2.",
		".1.............2.",
		".....,.....,.....",
		"..#..,..O..,..#..",
		".....,.....,.....",
		".1.............2.",
		".1..o..~~~..o..2.",
		" .1....~~~....2. ",
		"  ......+......  ",
		"    .........    "]},
}
var id := ""
var g: Array
var rows := 0; var cols := 0
var orb := Vector2.ZERO
var spawns := [[], []]
var cups: Array[Vector2] = []
var cols_at: Array[Vector2] = []
var reach := 20.0
var astar := AStarGrid2D.new()      # one point a metre, for the bots

func _init(which: String) -> void:
	id = which; g = ALL[id].map; rows = g.size(); cols = g[0].length()
	for r in rows: for c in cols:
		var p := pos(c, r)
		match at(c, r):
			"O": orb = p
			"1": spawns[0].append(p)
			"2": spawns[1].append(p)
			"+": cups.append(p)
			"o": cols_at.append(p)
	for s in spawns: s.sort_custom(func(a, b): return absf(a.y) + absf(a.x) * 0.1 < absf(b.y) + absf(b.x) * 0.1)
	reach = Vector2(cols, rows).length() * T * 0.5
	astar.region = Rect2i(-cols, -rows, cols * 2 + 1, rows * 2 + 1); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	for x in range(-cols, cols + 1): for y in range(-rows, rows + 1): if blocked(Vector2(x, y), 0.5): astar.set_point_solid(Vector2i(x, y))

func at(c: int, r: int) -> String:
	if r < 0 or c < 0 or r >= rows or c >= cols: return " "
	return g[r][c]
func pos(c: float, r: float) -> Vector2: return Vector2(c - (cols - 1) * 0.5, r - (rows - 1) * 0.5) * T
func cell(p: Vector2) -> Vector2i: return Vector2i(roundi(p.x / T + (cols - 1) * 0.5), roundi(p.y / T + (rows - 1) * 0.5))
const COL_R := 0.75

func _hits(p: Vector2, r: float, stop: String) -> bool:
	var c := cell(p)
	for dx in [-1, 0, 1]: for dy in [-1, 0, 1]:
		var k := at(c.x + dx, c.y + dy)
		if k == "o":
			if pos(c.x + dx, c.y + dy).distance_to(p) < COL_R + r: return true
		elif k in stop:
			var q := pos(c.x + dx, c.y + dy); var n := p.clamp(q - Vector2.ONE * T * 0.5, q + Vector2.ONE * T * 0.5)
			if n.distance_to(p) < r or n == p: return true
	return false
func solid(p: Vector2, r: float) -> bool: return _hits(p, r, "# ")      # stops shots
func blocked(p: Vector2, r: float) -> bool: return _hits(p, r, "# ~")    # stops feet

func slide(p: Vector2, r: float) -> Vector2:   # push a body out of whatever it is in
	for k in 3:
		var c := cell(p); var moved := false
		for dx in [-1, 0, 1]: for dy in [-1, 0, 1]:
			var ch := at(c.x + dx, c.y + dy); var q := pos(c.x + dx, c.y + dy)
			if ch == "o":
				var v := p - q
				if v.length() < COL_R + r: p = q + (v.normalized() if v.length() > 0.001 else Vector2.RIGHT) * (COL_R + r); moved = true
			elif ch in "# ~":
				var h := T * 0.5; var n := p.clamp(q - Vector2.ONE * h, q + Vector2.ONE * h); var v := p - n
				if v == Vector2.ZERO:   # inside: out by the nearest side
					var e := p - q
					if absf(e.x) > absf(e.y): p.x = q.x + signf(e.x) * (h + r)
					else: p.y = q.y + (signf(e.y) if e.y else 1.0) * (h + r)
					moved = true
				elif v.length() < r: p = n + v.normalized() * r; moved = true
		if not moved: break
	return p

func spot(p: Vector2, r: float) -> Vector2:   # the nearest place to stand
	if not blocked(p, r * 0.95): return p
	var best := orb + Vector2(0, 2); var bd := 1e9
	for ring in range(1, 14):
		for k in 16:
			var q := p + Vector2.from_angle(TAU * k / 16.0) * ring * 0.4
			if not blocked(q, r) and q.distance_to(p) < bd: best = q; bd = q.distance_to(p)
		if bd < 1e9: return best
	return best

func clear(a: Vector2, b: Vector2) -> bool:   # nothing solid between
	var n := ceili(a.distance_to(b) / 0.4)
	for i in range(1, n): if solid(a.lerp(b, float(i) / n), 0.05): return false
	return true
func walkable(a: Vector2, b: Vector2, r := 0.5) -> bool:
	var n := ceili(a.distance_to(b) / 0.4)
	for i in range(1, n + 1): if blocked(a.lerp(b, float(i) / n), r): return false
	return true

func toward(a: Vector2, b: Vector2) -> Vector2:   # which way to walk from a to get to b
	if a.distance_to(b) < 0.3: return Vector2.ZERO
	if walkable(a, b, 0.48): return (b - a).normalized()
	var from := _open(a); var to := _open(b)
	var path := astar.get_id_path(from, to)
	if path.size() < 2: return (b - a).normalized()
	var next := Vector2(path[1])
	for i in range(mini(path.size() - 1, 8), 0, -1): if walkable(a, Vector2(path[i]), 0.46): next = Vector2(path[i]); break
	return (next - a).normalized()
func _open(p: Vector2) -> Vector2i:
	var c := Vector2i(p.round())
	c = c.clamp(astar.region.position, astar.region.end - Vector2i.ONE)
	if not astar.is_point_solid(c): return c
	for r in range(1, 6): for x in range(-r, r + 1): for y in range(-r, r + 1):
		var q := c + Vector2i(x, y)
		if astar.is_in_boundsv(q) and not astar.is_point_solid(q): return q
	return c

static func near_seg(p: Vector2, a: Vector2, b: Vector2) -> float: return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
