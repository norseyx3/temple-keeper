class_name MapData
extends RefCounted
## Arenas drawn as text, one letter per 2 metres.
##   . , floors   # wall   o column   ~ water (shots cross it, feet do not)   space = outside
##   H high ground   * a cup up there   < > ^ v steps, pointing the way they climb. Feet cannot climb a ledge, but can drop off one; leaps go anywhere.
##   1 2 where each side starts   O the orb   + a healing cup
const T := 2.0
const HIGH := 1.0                 # how far up the high ground is
const UP := "H*"
const STEPS := {"<": Vector2.LEFT, ">": Vector2.RIGHT, "^": Vector2.UP, "v": Vector2.DOWN}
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
	"kunlun": {"name": "Terraces of Kunlun", "theme": "kunlun", "music": "asphodel", "map": [
		"    .........    ",
		"  ...HHHHHHH...  ",
		" .1..>HH*HH<..2. ",
		".1...HHHHHHH...2.",
		".1..,.......,..2.",
		".1.,.#.,.,.#.,.2.",
		".1.,....O....,.2.",
		".1.,.#.,.,.#.,.2.",
		".1..,.......,..2.",
		".1...HHHHHHH...2.",
		" .1..>HH*HH<..2. ",
		"  ...HHHHHHH...  ",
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
var steep := false                # has it any high ground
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
			"*": cups.append(p); steep = true
			"H": steep = true
			"o": cols_at.append(p)
	for s in spawns: s.sort_custom(func(a, b): return absf(a.y) + absf(a.x) * 0.1 < absf(b.y) + absf(b.x) * 0.1)
	reach = Vector2(cols, rows).length() * T * 0.5
	astar.region = Rect2i(-cols, -rows, cols * 2 + 1, rows * 2 + 1); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	for x in range(-cols, cols + 1): for y in range(-rows, rows + 1): if blocked(Vector2(x, y), 0.5, height(Vector2(x, y))) or _brink(Vector2(x, y)): astar.set_point_solid(Vector2i(x, y))

func at(c: int, r: int) -> String:
	if r < 0 or c < 0 or r >= rows or c >= cols: return " "
	return g[r][c]
func pos(c: float, r: float) -> Vector2: return Vector2(c - (cols - 1) * 0.5, r - (rows - 1) * 0.5) * T
func cell(p: Vector2) -> Vector2i: return Vector2i(roundi(p.x / T + (cols - 1) * 0.5), roundi(p.y / T + (rows - 1) * 0.5))
const COL_R := 0.75

func height(p: Vector2) -> float:   # how far up the ground is here
	if not steep: return 0.0
	var c := cell(p); var ch := at(c.x, c.y)
	if ch in UP: return HIGH
	return clampf((p - pos(c.x, c.y)).dot(STEPS[ch]) / T + 0.5, 0.0, 1.0) * HIGH if STEPS.has(ch) else 0.0
func _brink(p: Vector2) -> bool:   # on the lip of a ledge: bots plan their way round by the steps
	if not steep: return false
	var up := false; var down := false
	for d in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.4), Vector2(0.4, 0.4)]:
		var c := cell(p + d); var ch := at(c.x, c.y); up = up or ch in UP; down = down or not ch in UP and height(p + d) < 0.7
	return up and down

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
func solid(p: Vector2, r: float, high := false) -> bool: return _hits(p, r, " " if high else "# ")      # stops shots; from high ground they clear the walls
func blocked(p: Vector2, r: float, from := 0.0) -> bool: return _hits(p, r, "# ~" if from > 0.65 or not steep else "# ~" + UP)    # stops feet that stand `from` high
func bars(p: Vector2, r: float, from: float) -> bool: return _hits(p, r, "# " if from > 0.65 or not steep else "# " + UP)      # stops a dash

func slide(p: Vector2, r: float, from := 0.0) -> Vector2:   # push a body out of whatever it is in
	var stop := "# ~" if from > 0.65 or not steep else "# ~" + UP
	for k in 3:
		var c := cell(p); var moved := false
		for dx in [-1, 0, 1]: for dy in [-1, 0, 1]:
			var ch := at(c.x + dx, c.y + dy); var q := pos(c.x + dx, c.y + dy)
			if ch == "o":
				var v := p - q
				if v.length() < COL_R + r: p = q + (v.normalized() if v.length() > 0.001 else Vector2.RIGHT) * (COL_R + r); moved = true
			elif ch in stop:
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
	if not blocked(p, r * 0.95, height(p)): return p
	var best := orb + Vector2(0, 2); var bd := 1e9
	for ring in range(1, 14):
		for k in 16:
			var q := p + Vector2.from_angle(TAU * k / 16.0) * ring * 0.4
			if not blocked(q, r, height(q)) and q.distance_to(p) < bd: best = q; bd = q.distance_to(p)
		if bd < 1e9: return best
	return best

func clear(a: Vector2, b: Vector2) -> bool:   # nothing solid between
	var n := ceili(a.distance_to(b) / 0.4)
	var high := height(a) > 0.5
	for i in range(1, n): if solid(a.lerp(b, float(i) / n), 0.05, high): return false
	return true
func walkable(a: Vector2, b: Vector2, r := 0.5) -> bool:
	var n := ceili(a.distance_to(b) / 0.4)
	var up := height(a)
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		if blocked(q, r, up): return false
		up = height(q)
	return true

func toward(a: Vector2, b: Vector2) -> Vector2:   # which way to walk from a to get to b
	if a.distance_to(b) < 0.3: return Vector2.ZERO
	if walkable(a, b, 0.48): return (b - a).normalized()
	if height(a) > 0.7 and height(b) < 0.35: return (b - a).normalized()   # nobody takes the steps down
	var from := _open(a); var to := _open(b)
	var path := astar.get_id_path(from, to)
	if path.size() < 2: return (b - a).normalized()
	if steep:   # on the steps: straight up or straight down
		var c := cell(a); var up: Vector2 = STEPS.get(at(c.x, c.y), Vector2.ZERO)
		if up:
			for i in range(path.size() - 2, -1, -1):
				if cell(Vector2(path[i])) != c: continue
				var k := cell(Vector2(path[i + 1])) if i + 2 < path.size() else cell(b); return (up if at(k.x, k.y) in UP else -up) + (pos(c.x, c.y) - a) * up.orthogonal().abs() * 0.8
	var next := Vector2(path[1])
	for i in range(mini(path.size() - 1, 8), 0, -1): if walkable(a, Vector2(path[i]), 0.46): next = Vector2(path[i]); break
	return (next - a).normalized()
func _open(p: Vector2) -> Vector2i:
	var c := Vector2i(p.round())
	c = c.clamp(astar.region.position, astar.region.end - Vector2i.ONE)
	var up := height(p)
	if not astar.is_point_solid(c) and absf(height(Vector2(c)) - up) < 0.6: return c
	for r in range(1, 6): for x in range(-r, r + 1): for y in range(-r, r + 1):
		var q := c + Vector2i(x, y)
		if astar.is_in_boundsv(q) and not astar.is_point_solid(q) and absf(height(Vector2(q)) - up) < 0.6: return q
	return c

static func near_seg(p: Vector2, a: Vector2, b: Vector2) -> float: return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
