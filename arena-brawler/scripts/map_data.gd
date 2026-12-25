class_name MapData
extends RefCounted
## Arenas drawn as text, one letter per T metres.
##   . , floors   # wall   o column   ~ water (shots cross it, feet do not)   space = outside
##   1 2 where each side starts   O the orb   + a healing cup   * a side altar
## Every arena is the same after half a turn, so neither side has the better ground. Each side starts in a room in its corner
## (bottom left, top right) with two doors, and a wall stands before each door so nobody sees out of one room to the other.
const T := 2.35
const ALL := {
	"olympus": {"name": "Steps of Olympus", "theme": "olympus", "music": "olympus", "about": "Wide open sides, and four columns round the orb to fight between.", "map": [
		"        .......#..222",
		"    ...........#..222",
		"  ....*..........#222",
		"  ......#.+.....##..#",
		".........,,,.........",
		"......#..,.,..+..###.",
		".....,.o..,..o.,.....",
		".....,....O....,.....",
		".....,.o..,..o.,.....",
		".###..+..,.,..#......",
		".........,,,.........",
		"#..##.....+.#......  ",
		"111#..........*....  ",
		"111..#...........    ",
		"111..#.......        "]},
	"xibalba": {"name": "Ball Court of Xibalba", "theme": "xibalba", "music": "xibalba", "about": "A long court between two walls. Longer sight than anywhere else.", "map": [
		"    ....#####..#..222",
		" ..............#..222",
		"......*...+......#222",
		"..##............##..#",
		".........,,,.........",
		"..+.....#,.,#....###.",
		".....,...,.,...,.....",
		".....,....O....,.....",
		".....,...,.,...,.....",
		".###....#,.,#.....+..",
		".........,,,.........",
		"#..##............##..",
		"111#......+...*......",
		"111..#.............. ",
		"111..#..#####....    "]},
	"asphodel": {"name": "Asphodel Ford", "theme": "asphodel", "music": "asphodel", "about": "Two rivers cut it in half. Shots cross them, feet do not.", "map": [
		"        .......#..222",
		"    ...........#..222",
		"  ....*......+...#222",
		"  ..#....~~~....##..#",
		".........~~~..o......",
		"....o....~~~.....###.",
		".......,.....,.......",
		"....#,...,O,...,#....",
		".......,.....,.......",
		".###.....~~~....o....",
		"......o..~~~.........",
		"#..##....~~~....#..  ",
		"111#...+......*....  ",
		"111..#...........    ",
		"111..#.......        "]},
	"kunlun": {"name": "Gardens of Kunlun", "theme": "kunlun", "music": "kunlun", "about": "Ponds at the corners of the middle, and healing far out at both ends.", "map": [
		"        .......#..222",
		"    ....,+,....#..222",
		"  ....*.....o....#222",
		"  .o....#.......##..#",
		"..+......#.#.........",
		".....~~.......~~.###.",
		".....~.,.,.,.,.~.....",
		".....,..,.O.,..,.....",
		".....~.,.,.,.,.~.....",
		".###.~~.......~~.....",
		".........#.#......+..",
		"#..##.......#....o.  ",
		"111#....o.....*....  ",
		"111..#....,+,....    ",
		"111..#.......        "]},
	"duat": {"name": "Pillars of the Duat", "theme": "duat", "music": "duat", "about": "Sixteen columns. There is always one to step behind.", "map": [
		"        .......#..222",
		"    ...........#..222",
		"  ....*....+.....#222",
		"  ..o...o...o...##..#",
		".......,,,,,,,.......",
		"..o...o.......o..###.",
		"....~...o.,.o...~....",
		".+..~..,..O..,..~..+.",
		"....~...o.,.o...~....",
		".###..o.......o...o..",
		".......,,,,,,,.......",
		"#..##...o...o...o..  ",
		"111#.....+....*....  ",
		"111..#...........    ",
		"111..#.......        "]},
	"yggdrasil": {"name": "Roots of Yggdrasil", "theme": "yggdrasil", "music": "yggdrasil", "about": "Short walls and crooked ponds. No straight way to anywhere.", "map": [
		"        .......#..222",
		"    ...........#..222",
		"  ....*...#......#222",
		"  ........#.+...##..#",
		".+.##.....,..........",
		".........,.,...~.###.",
		"......#.,...,.~~.....",
		"..##..#...O...#..##..",
		".....~~.,...,.#......",
		".###.~...,.,.........",
		"..........,.....##.+.",
		"#..##...+.#........  ",
		"111#......#...*....  ",
		"111..#...........    ",
		"111..#.......        "]},
}
var id := ""
var g: Array
var rows := 0; var cols := 0
var orb := Vector2.ZERO
var spawns := [[], []]
var cups: Array[Vector2] = []
var altars: Array[Vector2] = []
var cols_at: Array[Vector2] = []
var walls: Array[Rect2] = []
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
			"*": altars.append(p)
			"o": cols_at.append(p)
			"#": walls.append(Rect2(p - Vector2.ONE * T * 0.5, Vector2.ONE * T))
	for s in spawns:   # the middle of the room first, then two corners of it
		var l := []
		for i in [4, 2, 6, 0, 8, 1, 3, 5, 7]: l.append(s[i])
		s.assign(l)
	reach = Vector2(cols, rows).length() * T * 0.5
	var wide := Vector2i(ceili(cols * T * 0.5), ceili(rows * T * 0.5)); astar.region = Rect2i(-wide, wide * 2 + Vector2i.ONE); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	for x in range(-wide.x, wide.x + 1): for y in range(-wide.y, wide.y + 1): if blocked(Vector2(x, y), 0.5): astar.set_point_solid(Vector2i(x, y))

func at(c: int, r: int) -> String:
	if r < 0 or c < 0 or r >= rows or c >= cols: return " "
	return g[r][c]
func pos(c: float, r: float) -> Vector2: return Vector2(c - (cols - 1) * 0.5, r - (rows - 1) * 0.5) * T
func cell(p: Vector2) -> Vector2i: return Vector2i(roundi(p.x / T + (cols - 1) * 0.5), roundi(p.y / T + (rows - 1) * 0.5))
const COL_R := 0.85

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
## Can an eye at a see b? Walls and columns stand taller than anyone; water and the drop outside hide nothing.
func sight(a: Vector2, b: Vector2) -> bool:
	for c in cols_at: if near_seg(c, a, b) < COL_R - 0.05: return false
	var way := b - a
	for w in walls: if _enter(a, way, w) < 1.0: return false
	return true
static func _enter(a: Vector2, way: Vector2, w: Rect2) -> float:   # how far along `way` it runs into w; INF if it never does
	var lo := 0.0; var hi := 1e9
	for k in 2:
		if absf(way[k]) < 1e-6:
			if a[k] <= w.position[k] or a[k] >= w.end[k]: return INF
			continue
		var x := (w.position[k] - a[k]) / way[k]; var y := (w.end[k] - a[k]) / way[k]
		lo = maxf(lo, minf(x, y)); hi = minf(hi, maxf(x, y))
	return lo if lo < hi else INF
## How far an eye sees along n rays, fanned evenly from angle `from` to `from + wide`.
## rims, if given, gets every corner and tangent on the way: [which ray it comes after, how far past it, how far off].
func fan(a: Vector2, from: float, wide: float, n: int, rims = null) -> PackedFloat32Array:
	var out := PackedFloat32Array(); out.resize(n); out.fill(99.0)
	var step := wide / (n - 1)
	var spans := []   # each thing in the way only touches the rays that point at it
	var rim := func(angle: float, d: float) -> void: var t := wrapf(angle - from, 0.0, TAU) / step; rims.append([int(t), t - int(t), d])
	for c in cols_at:
		var d := c.distance_to(a); spans.append([(c - a).angle(), asin(clampf(COL_R / maxf(d, COL_R), 0, 1)), c, null])
		if rims != null: for s in [-1.0, 1.0]: rim.call(spans[-1][0] + spans[-1][1] * s, sqrt(maxf(0.0, d * d - COL_R * COL_R)))
	for w in walls:
		var mid := (w.get_center() - a).angle(); var half := 0.0
		for q in [w.position, w.end, Vector2(w.position.x, w.end.y), Vector2(w.end.x, w.position.y)]:
			var on: float = (q - a).angle(); half = maxf(half, absf(angle_difference(mid, on)))
			if rims != null: rim.call(on, q.distance_to(a))
		spans.append([mid, half, null, w])
	for s in spans:
		var at := wrapf(s[0] - s[1] - from, 0.0, TAU); if at > TAU - s[1] * 2.0 - step: at -= TAU   # it may begin before the first ray
		for i in range(maxi(0, floori(at / step)), mini(n, ceili((at + s[1] * 2.0) / step) + 1)):
			var way := Vector2.from_angle(from + i * step); var d := INF
			if s[3] != null: d = _enter(a, way, s[3])
			else:
				var v: Vector2 = s[2] - a; var along := v.dot(way); var off := v.length_squared() - along * along
				if along > 0.0 and off < COL_R * COL_R: d = along - sqrt(COL_R * COL_R - off)
			if d < out[i]: out[i] = d
	return out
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
