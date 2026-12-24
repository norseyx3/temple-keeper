class_name Arena
extends Node3D
## Builds an arena from a Maps drawing: ground, walls, ramps, water, props, paths for the bots.
const T := 2.0                    # metres per letter
const WALL := 6.4
const TEAM_COL := [Color(0.35, 0.62, 1.0), Color(1.0, 0.45, 0.35)]
const LEVEL := {"1": 0.9, "2": 3.0, "b": 1.15, "B": 4.15, "~": -0.35, "#": WALL}
const POINT_R := 6.0

var match_: Match
var id := ""
var g: Array
var rows := 0
var cols := 0
var points: Array[Vector3] = []
var first := 0
var spawns: Array = []            # rooms: arrays of Vector3
var room_mid: Array[Vector3] = []
var nav_map: RID
var region: RID
var links: Array[RID] = []         # the way up a spring, for the bots
var packs: Array = []             # ambrosia: {at, big, cd, node}
var flames: Array = []            # per point: {disc, fire, light}
var night := false
var info: Dictionary
var theme: Dictionary
var pull := 1.0                   # how hard the ground draws you
var h := {}                       # cell -> corner heights [nw, ne, se, sw]
static var tex_cache := {}

func build(m: Match, which: String) -> void:
	id = which
	match_ = m
	info = Maps.ALL[id]
	look = info.get("theme", "olympus"); theme = Maps.THEMES.get(info.get("theme", "olympus"))
	g = Maps.grid(id); pull = info.get("pull", 1.0)
	rows = g.size(); cols = g[0].size()
	for r in rows:
		for c in cols: h[Vector2i(c, r)] = _corners(c, r)
	_scan()
	if info.mode == "siege": points.reverse(); first = 0   # drawn from the defenders' end, taken from the other
	_mesh()
	_props()
	_light()

func at(c: int, r: int) -> String:
	if r < 0 or c < 0 or r >= rows or c >= cols: return "#"
	return g[r][c]
func pos(c: float, r: float, y := 0.0) -> Vector3:
	return Vector3((c - (cols - 1) * 0.5) * T, y, (r - (rows - 1) * 0.5) * T)
func cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / T + (cols - 1) * 0.5), roundi(p.z / T + (rows - 1) * 0.5))
func flat(c: int, r: int) -> float:
	var ch := at(c, r)
	if ch == "b": return 0.0
	return LEVEL.get(ch, _dais(c, r))
func _dais(c: int, r: int) -> float:   # an altar in the middle of a raised floor sits on it
	if at(c, r) == "A" and at(c - 1, r) == "1": return LEVEL["1"]
	if at(c, r) == "A" and at(c - 1, r) == "2": return LEVEL["2"]
	return 0.0
const DIR := {"^": Vector2i(0, -1), "v": Vector2i(0, 1), "<": Vector2i(-1, 0), ">": Vector2i(1, 0)}

func _corners(c: int, r: int) -> Array:
	var ch := at(c, r)
	if not DIR.has(ch):
		var y: float = LEVEL["b"] if ch == "b" else flat(c, r)
		return [y, y, y, y]
	var d: Vector2i = DIR[ch]
	var a := Vector2i(c, r); var b := Vector2i(c, r)
	var k := 0; var n := 1
	while at(a.x - d.x, a.y - d.y) == ch: a -= d; k += 1; n += 1
	while at(b.x + d.x, b.y + d.y) == ch: b += d; n += 1
	var lo := flat(a.x - d.x, a.y - d.y); var hi := flat(b.x + d.x, b.y + d.y)
	var y0 := lerpf(lo, hi, float(k) / n); var y1 := lerpf(lo, hi, float(k + 1) / n)
	match ch:
		"^": return [y1, y1, y0, y0]
		"v": return [y0, y0, y1, y1]
		"<": return [y1, y0, y0, y1]
	return [y0, y1, y1, y0]

var perches := {}                 # altar index -> places up high that look down on it
func perch(i: int, rng: RandomNumberGenerator) -> Vector3:   # INF when there is none
	if not perches.has(i):
		perches[i] = []
		for c in h:
			if at(c.x, c.y) != "2": continue
			var p := pos(c.x, c.y, LEVEL["2"])
			var r := Vector2(p.x - points[i].x, p.z - points[i].z).length()
			if r > 5.0 and r < 20.0 and match_.sees(p + Vector3.UP * 1.7, points[i] + Vector3.UP * 1.6): perches[i].append(p)
	return perches[i][rng.randi() % perches[i].size()] if perches[i] else Vector3.INF

func _scan() -> void:
	var seen := {}
	for r in rows:
		for c in cols:
			var ch := at(c, r)
			if ch == "A":
				points.append(pos(c, r, _dais(c, r)))
				if absf(pos(c, r).length()) < 1.0: first = points.size() - 1
			elif ch == "S" and not seen.has(Vector2i(c, r)):
				var room: Array = []; var todo := [Vector2i(c, r)]
				while todo:
					var x: Vector2i = todo.pop_back()
					if seen.has(x) or at(x.x, x.y) != "S": continue
					seen[x] = true; room.append(pos(x.x, x.y))
					for d in DIR.values(): todo.append(x + d)
				spawns.append(room)
				var mid := Vector3.ZERO
				for p in room: mid += p
				room_mid.append(mid / room.size())

# --- where teams come from: each side takes one of the two rooms nearest the lit altar
func room_for(team: int, point: int) -> int:
	if match_.mode == "siege": return 0 if team != match_.attack else (2 if point == 0 else 1)   # defenders at the far end; attackers move up once the first altar falls
	if room_mid.size() == 2: return 0 if (room_mid[0].z > 0) == (team == 0) else 1
	var order := range(room_mid.size())
	order.sort_custom(func(a, b): return room_mid[a].distance_to(points[point]) + a * 0.01 < room_mid[b].distance_to(points[point]) + b * 0.01)
	var a: int = order[0]; var b: int = order[1]
	if point == first:   # the middle: opposite ends
		a = 0
		for i in room_mid.size():
			if room_mid[i].z > room_mid[a].z: a = i
		b = 0
		for i in room_mid.size():
			if room_mid[i].z < room_mid[b].z: b = i
		return a if team == 0 else b
	# keep each side on the half it already knows
	var sa := room_mid[a].z - room_mid[a].x * 0.5; var sb := room_mid[b].z - room_mid[b].x * 0.5
	if (sa > sb) == (team == 0): return a
	return b

func spawn_point(team: int, i: int, point: int) -> Vector3:
	var k := room_for(team, point)
	var mid := room_mid[k]
	var out := (points[point] - mid) * Vector3(1, 0, 1)
	var side := out.normalized().cross(Vector3.UP)
	if absf(side.x) > absf(side.z): side = Vector3(signf(side.x), 0, 0)
	else: side = Vector3(0, 0, signf(side.z))
	return mid + side * [0, -1, 1, -2, 2][i % 5] * 1.7 + Vector3.UP * 0.05

func yaw_to(a: Vector3, b: Vector3) -> float:
	var v := b - a
	return atan2(-v.x, -v.z)

func in_room(p: Vector3, k: int) -> bool:
	var c := cell(p)
	return at(c.x, c.y) == "S" and p.distance_to(room_mid[k]) < 14.0

func in_spawn(p: Vector3, team: int) -> bool: return in_room(p, room_for(team, match_.point))

func guard_spawns(f: Fighter, dt: float) -> void:
	if match_.state == Match.READY and match_.mode == "siege" and f.team != match_.attack: return   # defenders may take up their places
	if match_.state == Match.READY:   # the gates are shut: stay in the room
		var c := cell(f.global_position)
		if at(c.x, c.y) != "S":
			var best: Vector3 = room_mid[room_for(f.team, match_.point)]
			for p in spawns[room_for(f.team, match_.point)]:
				if p.distance_to(f.global_position) < best.distance_to(f.global_position): best = p
			var v := (best - f.global_position) * Vector3(1, 0, 1)
			f.global_position += v.limit_length(maxf(0.0, v.length() - T * 0.5))
	else:
		if in_spawn(f.global_position, f.team): f.heal(dt * 90.0)
		elif match_.mode != "range" and in_spawn(f.global_position, 1 - f.team): f.hurt(dt * 160.0, null)

func on_point(p: Vector3, i: int) -> bool:
	var v := p - points[i]
	return Vector2(v.x, v.z).length() < POINT_R and absf(v.y) < 2.6

func is_water(p: Vector3) -> bool:
	if p.y > 0.05: return false
	var c := cell(p)
	return at(c.x, c.y) == "~"

func spring(p: Vector3) -> bool:   # standing on one of the springs that throw you up
	var c := cell(p)
	return at(c.x, c.y) == "J" and p.y < 0.5

func floor_at(p: Vector3) -> Vector3:
	var w := match_.wall(p + Vector3.UP * 0.5, p + Vector3.DOWN * 12.0)
	return w.position if w else p

# ---------------------------------------------------------------- looks
static func tex(n: String) -> Texture2D:
	if not tex_cache.has(n): tex_cache[n] = Art.tex("tiles", n)
	return tex_cache[n]

static var quiet := {}
static func calm(n: String) -> Texture2D:   # the same tile with its contrast and colour turned down, so fighters are always the loudest thing in view
	if quiet.has(n): return quiet[n]
	var src := tex(n)
	if src == null: return src
	var i := src.get_image(); i = i.duplicate()
	if i.is_compressed(): i.decompress()
	i.clear_mipmaps(); i.convert(Image.FORMAT_RGBA8)
	var sum := Vector3.ZERO; var px := i.get_width() * i.get_height()
	for y in i.get_height(): for x in i.get_width(): var c := i.get_pixel(x, y); sum += Vector3(c.r, c.g, c.b)
	var mean := Color(sum.x / px, sum.y / px, sum.z / px); var lum := mean.get_luminance()
	var goal := lerpf(lum, 0.34 if "side" in n or "wall" in n or "column" in n else 0.44, 0.65)
	for y in i.get_height(): for x in i.get_width():
		var c := i.get_pixel(x, y); var a := c.a
		c = mean.lerp(c, 0.45); var g := c.get_luminance(); c = Color(g, g, g).lerp(c, 0.5) * (goal / maxf(lum, 0.05)); c.a = a
		i.set_pixel(x, y, c.clamp())
	i.generate_mipmaps(); quiet[n] = ImageTexture.create_from_image(i)
	return quiet[n]

const PAINT := {"gate_marble": "marble_plain", "gate_column": "marble_plain", "room_shrine": "marble_floor", "room_prison_fill": "flagstone", "room_statue_fill": "marble_floor", "room_barracks_fill": "dark_floor", "room_treasury": "sandstone_floor", "room_dormitory": "planks", "room_door": "planks",
	"dirt": "earth", "dirt_2": "earth", "room_grove_fill": "grass", "room_forge": "dark_floor", "room_range_fill": "earth", "zeus_floor": "marble_floor", "poseidon_floor": "frost_floor", "zeus_wall_top": "marble_plain", "poseidon_wall_side": "frost_wall", "poseidon_wall_top": "frost_floor",
	"rock_side": "dark_wall", "rock_side_2": "dark_wall", "rock_side_3": "dark_wall", "rock_side_4": "dark_wall", "rock_top": "rock", "rock_top_2": "rock", "rock_top_3": "dark_floor", "bedrock_side": "violet_wall", "bedrock_top": "violet_floor", "orichalcum_side": "violet_wall", "gold_side": "dark_wall", "prop_grit": "marble_plain", "bridge": "planks"}
static var look := ""
static func mat(n: String, tint := Color.WHITE) -> Material:
	var to: String = PAINT.get(n, "marble_wall" if n.begins_with("zeus_wall_side") else n); var more := {}
	if look == "egypt": to = {"gate_marble": "sandstone_wall", "room_prison_fill": "sandstone_floor", "gate_column": "sandstone_plain"}.get(n, to)
	if to.ends_with("_wall"): more = {"low_reach": 3.5, "band": {"egypt": "band_lotus", "xibalba": "band_maya", "underworld": "band_maya", "norse": "band_norse", "moon": "band_cloud"}.get(look, "band_greek"), "band_top": 5.9, "band_tall": 0.9, "band_tint": Surface.mean(to).lightened(0.15)}
	elif to.ends_with("_floor") or to in ["flagstone", "earth", "grass", "planks"]: more = {"quiet": 0.35, "depth": 0.8}; tint = Color(tint.r * 0.84, tint.g * 0.84, tint.b * 0.86, tint.a)   # floors stay behind the fighters
	return Surface.mat(to, tint, more)

func quarter(c: int, r: int) -> int:   # which corner of the map, for its look: 0 grove, 1 forge, 2 ball court, 3 sea shrine, -1 middle
	var p := pos(c, r)
	if info.has("theme") or maxf(absf(p.x), absf(p.z)) < 18.0: return -1
	if p.x < 0 and p.z < 0: return 0
	if p.z < 0: return 1
	return 2 if p.x > 0 else 3

func ward(c: int, r: int) -> int:   # which altar's ground this is, in the order altars are read
	var p := pos(c, r)
	if maxf(absf(p.x), absf(p.z)) < 13.0: return 2
	return (0 if p.x < 0 else 1) + (0 if p.z < 0 else 3)

func point_name(i: int) -> String: return info.names[i] if info.has("names") else "The altar"

func floor_tex(c: int, r: int) -> String:
	var ch := at(c, r); var q := quarter(c, r)
	var v := absi(c * 7 + r * 13 + c * r * 3) % 9
	if info.has("marks") and ch in [".", ","]: return "room_prison_fill" if ch == "." else "room_treasury"
	if info.has("theme"):
		if info.theme == "olympus" and ch == ".": return "room_prison_fill" if (r > 12 and r < rows - 13) else ("room_barracks_fill" if v > 1 else "gate_marble")
		if info.theme == "olympus" and ch == "," and (c + r) % 4 == 0 and c % 2 == 0: return "zeus_floor" if r > rows / 2 else "poseidon_floor"
		if info.has("rivers") and ch in [".", ","]:   # dark stone along the banks, pale marble between the rivers
			for o in [[1, 0], [-1, 0], [0, 1], [0, -1]]: if at(c + o[0], r + o[1]) == "~": return "gate_marble"
			return "room_statue_fill"
		if ch == "S": return "room_dormitory"
		if ch in ["1", "A"]: ch = "p"
		if DIR.has(ch): ch = "ramp"
		var l: Array = theme.get(ch, theme["."])
		return l[(v * 5 + c) % l.size()]
	match ch:
		"p", "A":
			if ch == "A" and q == -1: return "room_shrine"
			return ["room_grove_fill", "room_forge", "room_barracks_fill", "room_shrine"][q] if q >= 0 else "room_shrine"
		"1": return "room_shrine"
		"2": return "gate_marble"
		"S": return "room_dormitory"
		",": return "room_treasury"
	if DIR.has(ch): return "gate_marble"
	match q:
		0: return "room_range_fill" if v == 40 else ("dirt" if v < 3 else "room_grove_fill" if v == 3 else "dirt_2")
		1: return "rock_top" if v < 5 else "rock_top_2"
		2: return "room_prison_fill" if v < 7 else "rock_top_3"
		3: return "poseidon_floor" if v == 0 else "room_statue_fill"
	return "room_statue_fill" if v < 6 else "gate_marble"

func side_tex(c: int, r: int) -> String:
	var ch := at(c, r); var v := absi(c * 5 + r * 11 + c * r) % 11
	if ch != "#": return theme.low
	match quarter(c, r):
		1: return ["rock_side", "rock_side_2", "gold_side", "rock_side_3"][v % 4] if v != 2 or v % 3 == 0 else "rock_side"
		2: return ["rock_side_4", "rock_side_2", "rock_side_3", "rock_side_4"][v % 4]
		3: return "poseidon_wall_side"
	if info.get("theme") == "olympus" and r < rows / 2: return "poseidon_wall_side"
	return theme.wall[v % theme.wall.size()]

func top_tex(c: int, r: int) -> String:
	match quarter(c, r):
		1, 2: return "rock_top"
		3: return "poseidon_wall_top"
	if info.get("theme") == "olympus" and r < rows / 2: return "poseidon_wall_top"
	if info.get("theme") == "xibalba" and at(c, r) == "#": return "rock_top_3"
	return theme.top

func _nook(c: int, r: int, i: int, y: float) -> float:   # corners of the ground beside something taller lie in soft shade
	var dx := -1 if i in [0, 3] else 1; var dz := -1 if i < 2 else 1
	for o in [Vector2i(dx, 0), Vector2i(0, dz), Vector2i(dx, dz)]:
		var k: Vector2i = Vector2i(c, r) + o
		if h.has(k) and (h[k] as Array).max() > y + 0.8: return 0.66
	return 1.0

static func _quad(st: Dictionary, n: String, q: Array, nrm: Array, shade: Array) -> void:
	if not st.has(n): st[n] = SurfaceTool.new(); st[n].begin(Mesh.PRIMITIVE_TRIANGLES)
	var flip: Array = [0, 1, 2, 0, 2, 3] if absf(float(shade[0]) + float(shade[2]) - float(shade[1]) - float(shade[3])) < 0.01 or shade[0] + shade[2] > shade[1] + shade[3] else [1, 2, 3, 1, 3, 0]
	if (q[1] - q[0]).cross(q[2] - q[0]).dot(nrm[0] + nrm[2]) > 0.0: flip.reverse()   # every face looks outwards
	for i in flip:
		st[n].set_normal(nrm[i]); st[n].set_color(Color(shade[i], shade[i], shade[i])); st[n].set_uv(Vector2.ZERO); st[n].add_vertex(q[i])

func _mesh() -> void:
	var st := {}
	var solid := PackedVector3Array()
	var walk := PackedVector3Array()
	var add := func(n: String, q: Array, uv: Array, nrm: Vector3, shade: float, is_solid := true, walkable := true):
		if n == "":
			for i in [0, 1, 2, 0, 2, 3]: solid.append(q[i]); walk.append(q[i])
			return
		if not st.has(n):
			st[n] = SurfaceTool.new(); st[n].begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in [0, 1, 2, 0, 2, 3]:
			st[n].set_normal(nrm); st[n].set_color(Color(shade, shade, shade)); st[n].set_uv(uv[i]); st[n].add_vertex(q[i])
			if is_solid: solid.append(q[i])
			if walkable: walk.append(q[i])
	for r in rows:
		for c in cols:
			var y: Array = h[Vector2i(c, r)]
			var p := pos(c, r); var e := T * 0.5; var ch := at(c, r)
			var q := [p + Vector3(-e, y[0], -e), p + Vector3(e, y[1], -e), p + Vector3(e, y[2], e), p + Vector3(-e, y[3], e)]
			var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
			var n: Vector3 = (q[3] - q[0]).cross(q[1] - q[0]).normalized()
			if ch == "~":
				add.call("dirt", q, uv, n, 0.55)
				var w := q.map(func(x): return x + Vector3.UP * 0.25)
				add.call("water%d" % (ward(c, r) if info.has("rivers") else (0 if r >= info.flows[0][0] else 1)) if info.has("rivers") or info.has("flows") else "water", w, uv, n, 1.0, false, false)
			else:
				var top := top_tex(c, r) if ch == "#" else ("room_door" if ch in ["b", "B"] else floor_tex(c, r)); var side := side_tex(c, r) if not ch in ["b", "B"] else "gate_marble"
				add.call("", q, uv, n, 1.0)   # what you stand on and run into stays a plain box
				# sides wherever a neighbour is lower
				var nb := [[Vector2i(0, -1), 1, 0, 2, 3, Vector3(0, 0, -1)], [Vector2i(1, 0), 2, 1, 3, 0, Vector3(1, 0, 0)], [Vector2i(0, 1), 3, 2, 0, 1, Vector3(0, 0, 1)], [Vector2i(-1, 0), 0, 3, 1, 2, Vector3(-1, 0, 0)]]
				var level: bool = y.max() - y.min() < 0.01; var edge := [0.0, 0.0, 0.0, 0.0]; var lows := [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0]]
				for k in 4:
					var o := Vector2i(c, r) + (nb[k][0] as Vector2i)
					if not h.has(o): continue
					var a: float = y[nb[k][1]]; var b: float = y[nb[k][2]]; var la: float = minf(h[o][nb[k][3]], a); var lb: float = minf(h[o][nb[k][4]], b)   # my two corners on this edge, and the neighbour's
					if a <= la + 0.01 and b <= lb + 0.01: continue
					lows[k] = [la, lb]; edge[k] = 1.0 if level and minf(a - la, b - lb) > 0.3 else -1.0
					add.call("", [q[nb[k][1]], q[nb[k][2]], Vector3(q[nb[k][2]].x, lb, q[nb[k][2]].z), Vector3(q[nb[k][1]].x, la, q[nb[k][1]].z)], uv, nb[k][5], 1.0)
				# what you see has round edges
				var turn := [[3, 0], [0, 1], [1, 2], [2, 3]]   # the edges that meet at each corner
				var big := 0.16 if ch == "#" else 0.09; var inn := []
				for i in 4:
					var v: Vector3 = q[i]
					for k in turn[i]: if edge[k] > 0.0: v -= (nb[k][5] as Vector3) * big
					inn.append(v)
				var dim := []
				for i in 4: dim.append(_nook(c, r, i, y[i]))
				_quad(st, top, inn, [n, n, n, n], dim)
				for k in 4:
					if edge[k] == 0.0: continue
					var ia: int = nb[k][1]; var ib: int = nb[k][2]; var out: Vector3 = nb[k][5]
					if edge[k] < 0.0: _quad(st, side, [q[ia], q[ib], Vector3(q[ib].x, lows[k][1], q[ib].z), Vector3(q[ia].x, lows[k][0], q[ia].z)], [out, out, out, out], [0.92, 0.92, 0.92, 0.92]); continue
					var ca: Vector3 = inn[ia] - Vector3.UP * big; var cb: Vector3 = inn[ib] - Vector3.UP * big
					for s in 3:
						var u0 := s * PI / 6.0; var u1 := (s + 1) * PI / 6.0; var n0 := Vector3.UP * cos(u0) + out * sin(u0); var n1 := Vector3.UP * cos(u1) + out * sin(u1)
						_quad(st, side, [ca + n0 * big, cb + n0 * big, cb + n1 * big, ca + n1 * big], [n0, n0, n1, n1], [1.1, 1.1, 1.04, 1.04])
					var fa := ca + out * big; var fb := cb + out * big
					_quad(st, side, [fa, fb, Vector3(fb.x, lows[k][1], fb.z), Vector3(fa.x, lows[k][0], fa.z)], [out, out, out, out], [0.96, 0.96, 0.9, 0.9])
				for i in 4:   # and round corners
					var k0: int = turn[i][0]; var k1: int = turn[i][1]
					if edge[k0] <= 0.0 or edge[k1] <= 0.0: continue
					var mid: Vector3 = inn[i] - Vector3.UP * big; var o0: Vector3 = nb[k0][5]; var o1: Vector3 = nb[k1][5]
					var low: float = minf(lows[k0][0 if nb[k0][1] == i else 1], lows[k1][0 if nb[k1][1] == i else 1])
					for s in 3:
						var a0 := s * PI / 6.0; var a1 := (s + 1) * PI / 6.0; var e0 := o0 * cos(a0) + o1 * sin(a0); var e1 := o0 * cos(a1) + o1 * sin(a1)
						_quad(st, side, [mid + e1 * big, mid + e0 * big, Vector3(mid.x, low, mid.z) + e0 * big, Vector3(mid.x, low, mid.z) + e1 * big], [e1, e0, e0, e1], [1.0, 1.0, 0.92, 0.92])
						for z in 3:
							var b0 := z * PI / 6.0; var b1 := (z + 1) * PI / 6.0
							var c0 := Vector3.UP * cos(b0) + e1 * sin(b0); var c1 := Vector3.UP * cos(b0) + e0 * sin(b0); var c2 := Vector3.UP * cos(b1) + e0 * sin(b1); var c3 := Vector3.UP * cos(b1) + e1 * sin(b1)
							_quad(st, side, [mid + c0 * big, mid + c1 * big, mid + c2 * big, mid + c3 * big], [c0, c1, c2, c3], [1.1, 1.1, 1.04, 1.04])
	var am := ArrayMesh.new()
	for n in st:
		var m: Material = mat(n, Color(0.74, 0.73, 0.72) if n in ["room_statue_fill", "room_barracks_fill"] else (Color(0.86, 0.86, 0.84) if n in ["gate_marble", "room_shrine", "room_treasury", "zeus_floor"] else Color.WHITE))
		if false: m.albedo_color = m.albedo_color * (theme.get("ground_tint", theme.tint) if n in ["room_prison_fill", "dirt"] else theme.tint as Color)
		if n.begins_with("water"):
			var wc := Color(theme.water if n == "water" else (info.rivers[int(n.trim_prefix("water"))] if info.has("rivers") else info.flows[int(n.trim_prefix("water"))][1]))
			m = Surface.water(Color(wc * Color(0.22, 0.42, 0.50), 0.9), Color(wc.lerp(Color(0.85, 1, 1), 0.35), 0.95), Vector2(0.05, 0.02), 0.0 if n == "water" else 0.25)
		if m is StandardMaterial3D: m.vertex_color_use_as_albedo = true
		st[n].commit(am); am.surface_set_material(am.get_surface_count() - 1, m)
	var mi := MeshInstance3D.new(); mi.mesh = am; add_child(mi)
	var body := StaticBody3D.new(); body.collision_layer = 1; add_child(body)
	var shape := ConcavePolygonShape3D.new(); shape.backface_collision = true; shape.set_faces(solid)
	var cs := CollisionShape3D.new(); cs.shape = shape; body.add_child(cs)
	# the sky is closed at the edges
	for s in [[Vector3(0, 10, -rows * T * 0.5), Vector3(cols * T, 34, 1)], [Vector3(0, 10, rows * T * 0.5), Vector3(cols * T, 34, 1)], [Vector3(-cols * T * 0.5, 10, 0), Vector3(1, 34, rows * T)], [Vector3(cols * T * 0.5, 10, 0), Vector3(1, 34, rows * T)]]:
		var bx := BoxShape3D.new(); bx.size = s[1]
		var c2 := CollisionShape3D.new(); c2.shape = bx; c2.position = s[0]; body.add_child(c2)
	for r in rows:
		for c in cols:
			if at(c, r) in ["c", "T"]:
				var bx := BoxShape3D.new(); bx.size = Vector3(1.3, 6, 1.3) if at(c, r) == "c" else Vector3(1.8, 5, 1.8)
				var c2 := CollisionShape3D.new(); c2.shape = bx; c2.position = pos(c, r, bx.size.y * 0.5); body.add_child(c2)
				var k := bx.size.x * 0.5; var o := pos(c, r)
				for f in [[Vector3(-k, 0, -k), Vector3(k, 0, -k)], [Vector3(k, 0, -k), Vector3(k, 0, k)], [Vector3(k, 0, k), Vector3(-k, 0, k)], [Vector3(-k, 0, k), Vector3(-k, 0, -k)]]:
					var u := Vector3.UP * 5
					walk.append_array([o + f[0] + u, o + f[1] + u, o + f[1], o + f[0] + u, o + f[1], o + f[0]])
	_nav(walk)

func _nav(tris: PackedVector3Array) -> void:
	var nm := NavigationMesh.new()
	nm.cell_size = 0.25; nm.cell_height = 0.2
	nm.agent_radius = 0.75; nm.agent_height = 2.0; nm.agent_max_climb = 0.4; nm.agent_max_slope = 42.0
	nm.region_min_size = 20.0
	var src := NavigationMeshSourceGeometryData3D.new()
	src.add_faces(tris, Transform3D.IDENTITY)
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	nav_map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(nav_map, 0.25); NavigationServer3D.map_set_cell_height(nav_map, 0.2)
	NavigationServer3D.map_set_active(nav_map, true)
	region = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(region, nav_map)
	NavigationServer3D.region_set_navigation_mesh(region, nm)
	for c in h:
		if at(c.x, c.y) != "J": continue
		for d: Vector2i in DIR.values():
			if at(c.x + d.x, c.y + d.y) != "2": continue
			var l := NavigationServer3D.link_create(); links.append(l); NavigationServer3D.link_set_map(l, nav_map); NavigationServer3D.link_set_bidirectional(l, false)
			NavigationServer3D.link_set_start_position(l, pos(c.x, c.y, 0.1)); NavigationServer3D.link_set_end_position(l, pos(c.x + d.x * 1.6, c.y + d.y * 1.6, LEVEL["2"] + 0.1)); break

func _exit_tree() -> void:
	for l in links: NavigationServer3D.free_rid(l)
	if region.is_valid(): NavigationServer3D.free_rid(region)
	if nav_map.is_valid(): NavigationServer3D.free_rid(nav_map)

func path(a: Vector3, b: Vector3, team := -1) -> PackedVector3Array:   # each team may walk its own rainbow bridges
	return NavigationServer3D.map_get_path(nav_map, a, b, true, 1 if team < 0 else 1 | 2 << team)

func _box(size: Vector3, n: String, p: Vector3, tint := Color.WHITE, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = Round.box(size)
	var m := mat(n, tint)
	mi.material_override = m; mi.position = p; parent.add_child(mi)
	return mi

func _solid(mesh: Mesh, n: String, p: Vector3, tint := Color.WHITE, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat(n, tint); mi.position = p; parent.add_child(mi)
	return mi

func _props() -> void:
	for r in rows:
		for c in cols:
			var p := pos(c, r)
			match at(c, r):
				"c":
					var own := Art.prop("column")
					if own: own.position = p; add_child(own); continue
					if info.get("theme") == "egypt":   # an obelisk with a gilded tip
						_box(Vector3(1.6, 0.5, 1.6), "gate_marble", p + Vector3.UP * 0.25, theme.tint)
						for k in 4: _box(Vector3(1.15 - k * 0.14, 1.4, 1.15 - k * 0.14), "gate_marble", p + Vector3.UP * (1.2 + k * 1.4), theme.tint)
						add_child(Fx.block(Vector3(0.55, 0.45, 0.55), Color(1, 0.8, 0.35), p + Vector3.UP * 6.3, true)); add_child(Fx.block(Vector3(0.28, 0.35, 0.28), Color(1, 0.88, 0.5), p + Vector3.UP * 6.7, true))
						continue
					if info.get("theme") == "moon":   # a red pillar with a round lantern
						_box(Vector3(1.5, 0.4, 1.5), "gate_marble", p + Vector3.UP * 0.2, theme.tint)
						_solid(Round.pillar(4.7, 0.5, 0.46), "lacquer_red", p + Vector3.UP * 0.3)
						for k in 3: add_child(Fx.block(Vector3(1.5 + k * 0.5, 0.28, 1.5 + k * 0.5), Color(0.2, 0.36, 0.5).lightened(0.08 * k), p + Vector3.UP * (5.6 - k * 0.28)))
						continue
					if info.get("theme") == "underworld":   # a carved stela with a skull on top, whose eyes are lit
						_box(Vector3(1.6, 0.5, 1.6), "bedrock_side", p + Vector3.UP * 0.25); _box(Vector3(1.2, 4.2, 0.95), "rock_side_4", p + Vector3.UP * 2.6, theme.tint)
						for s in [-1, 1]:
							for k in 4: add_child(Fx.block(Vector3([0.6, 0.3, 0.7, 0.4][k], 0.14, 0.05), JADE, p + Vector3([0.0, -0.15, 0.0, 0.15][k], 1.5 + k * 0.75, s * 0.49), true))
						add_child(_skull(1.15)); get_child(-1).position = p + Vector3.UP * 5.25; get_child(-1).rotation.y = yaw_to(p, Vector3(0, 0, p.z + 40.0))
						continue
					if info.get("theme") == "norse":   # a standing stone with a rune that glows
						_box(Vector3(1.25, 3.4, 1.0), "rock_side", p + Vector3.UP * 1.7, theme.tint); _box(Vector3(1.0, 1.6, 0.85), "rock_side_2", p + Vector3.UP * 4.1, theme.tint)
						for s in [-1, 1]:
							for b in [[Vector3(0.1, 1.2, 0.05), Vector3(-0.1, 2.3, 0)], [Vector3(0.36, 0.1, 0.05), Vector3(0.1, 2.75, 0)], [Vector3(0.36, 0.1, 0.05), Vector3(0.1, 2.4, 0)]]:
								add_child(Fx.block(b[0], Color(0.55, 0.95, 1), p + b[1] + Vector3(0, 0, s * 0.52), true))
						continue
					_box(Vector3(1.6, 0.3, 1.6), "gate_marble", p + Vector3.UP * 0.15)   # a fluted column
					_solid(Round.turned([[0.74, 0.28], [0.80, 0.38], [0.74, 0.5], [0.60, 0.56], [0.62, 0.66]]), "gate_marble", p); _solid(Round.pillar(4.3, 0.6, 0.5, 14), "gate_column", p + Vector3.UP * 0.6)
					_solid(Round.turned([[0.5, 4.85], [0.56, 4.92], [0.52, 5.0], [0.66, 5.14], [0.82, 5.22]]), "gate_marble", p); _box(Vector3(1.75, 0.34, 1.75), "gate_marble", p + Vector3.UP * 5.38)
				"J":   # a spring: a bright basin with water leaping out of it
					add_child(Fx.block(Vector3(1.7, 0.1, 1.7), Color(0.2, 0.3, 0.36), p + Vector3.UP * 0.05)); add_child(Fx.block(Vector3(1.25, 0.12, 1.25), Color(0.75, 1, 0.95), p + Vector3.UP * 0.08, true))
					if not Fx.off:
						var up := Fx.vapour(0.8, Color(0.8, 1, 0.95), 3.4); up.position = p; add_child(up); add_child(Fx.shaft(p, 0.75, 3.6))
				"T":   # a statue of the side's patron
					_box(Vector3(1.9, 1.1, 1.9), "gate_marble", p + Vector3.UP * 0.55)
					var s := Art.model(theme.statues[0 if p.z > 0 else 1])
					var own := Art.prop("statue_" + String(theme.statues[0 if p.z > 0 else 1]))   # drawn as a statue: it keeps its own paint and size
					if own: s.queue_free(); own.position = p + Vector3.UP * 1.1; own.rotation.y = yaw_to(p, Vector3.ZERO); add_child(own); continue
					s.position = p + Vector3.UP * 1.1; s.scale = Vector3.ONE * (3.0 if theme.statues[0] == "zeus" else 4.4); s.rotation.y = yaw_to(p, Vector3.ZERO)
					var stone := StandardMaterial3D.new(); stone.albedo_color = Color(0.72, 0.71, 0.68); stone.roughness = 0.9; stone.rim_enabled = true; stone.rim = 0.3
					for x: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): x.material_override = stone
					add_child(s)
				"h", "H":
					var n := Node3D.new(); n.position = p; add_child(n)
					_box(Vector3(0.9, 0.3, 0.9), "gate_marble", Vector3.UP * 0.15, Color.WHITE, n)
					var cup := Node3D.new(); n.add_child(cup); cup.position.y = 0.9
					cup.add_child(Fx.block(Vector3(0.42, 0.3, 0.42), Color(0.95, 0.78, 0.35), Vector3.ZERO, true)); cup.add_child(Fx.block(Vector3(0.16, 0.25, 0.16), Color(0.8, 0.62, 0.3), Vector3(0, -0.25, 0))); Art.swap(cup, "cup")
					packs.append({"at": p, "amount": 75.0, "cd": 0.0, "cup": cup})
	for i in points.size():
		var p := points[i]
		var n := Node3D.new(); n.position = p; add_child(n)
		_box(Vector3(1.2, 0.5, 1.2), "gate_marble", Vector3.UP * 0.25, Color.WHITE, n); _box(Vector3(0.8, 0.5, 0.8), "gate_column", Vector3.UP * 0.75, Color.WHITE, n); _box(Vector3(1.1, 0.2, 1.1), "gate_marble", Vector3.UP * 1.1, Color.WHITE, n); Art.swap(n, "altar")
		var ring := Fx.point_ring(POINT_R); n.add_child(ring)
		var fire := Fx.fire(); fire.position.y = 1.25; n.add_child(fire)
		var lamp := OmniLight3D.new(); lamp.position.y = 2.5; lamp.omni_range = 11.0; lamp.light_energy = 1.6; n.add_child(lamp)
		var beam := Fx.pillar(); n.add_child(beam)
		flames.append({"ring": ring, "fire": fire, "lamp": lamp, "beam": beam})
		light(i, -1, false)
	if info.has("maw"): _maw(pos(info.maw[0], info.maw[1]))
	_dress()
	if info.has("marks"):   # the training ground: no altar, but distances
		for f in flames: for k in ["ring", "fire", "lamp", "beam"]: f[k].queue_free()
		flames.clear()
		for w in info.marks:
			for c in [5, 11, 17]:   # painted on the ground
				var g_ := Label3D.new(); g_.text = w; g_.font = Look.bold; g_.font_size = 128; g_.pixel_size = 0.012; g_.outline_size = 30; g_.modulate = Color(1, 0.9, 0.55); g_.rotation.x = -PI * 0.42
				g_.position = pos(c, info.marks[w] + 1.1, 0.35); add_child(g_)
			for c in [2, cols - 3]:
				var l := Label3D.new(); l.text = w; l.font = Look.bold; l.font_size = 96; l.pixel_size = 0.011; l.outline_size = 24; l.modulate = Color(1, 0.9, 0.55); l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
				l.position = pos(c, info.marks[w], 1.5); add_child(l)
	for k in room_mid.size():   # braziers beside each gate
		var out := (Vector3.ZERO - room_mid[k]) * Vector3(1, 0, 1)
		var l := OmniLight3D.new(); l.position = room_mid[k] + Vector3.UP * 3.5; l.omni_range = 10.0; l.light_energy = 0.7; l.light_color = Color(1, 0.85, 0.6); add_child(l)

func _tree() -> void:   # the world ash stands over the middle altar on four great roots
	const BARK := Color(0.33, 0.27, 0.24)
	for k in 4:
		var out := Vector3(-9, 0, -15).normalized().rotated(Vector3.UP, k * PI * 0.5)   # the roots rest on the four inner walls
		var was := out * 17.5 + Vector3.UP * WALL
		for s in [[12.5, 9.5, 2.0], [8.5, 13.0, 2.6], [3.5, 17.5, 3.4]]:   # from the wall tops up into the trunk
			var to: Vector3 = out * s[0] + Vector3.UP * s[1]
			var b := Fx.block(Vector3(s[2], s[2], was.distance_to(to) + 1.2), BARK, Vector3.ZERO); add_child(b); b.look_at_from_position((was + to) * 0.5, to); was = to
		for s in [[6.0, 36.0, 2.6], [16.0, 41.0, 2.0], [28.0, 43.0, 1.4]]:   # and the branches
			var from := Vector3.UP * 31.0 if s[0] == 6.0 else was
			var to: Vector3 = out.rotated(Vector3.UP, 0.5) * s[0] + Vector3.UP * s[1]
			var b := Fx.block(Vector3(s[2], s[2], from.distance_to(to) + 1.0), BARK, Vector3.ZERO); add_child(b); b.look_at_from_position((from + to) * 0.5, to); was = to
			for j in 2: add_child(Fx.block(Vector3(11 - j * 3, 3.2, 11 - j * 3), Color(0.2, 0.36, 0.3).lightened(0.06 * j), to + Vector3(0, 2.0 + j * 2.6, 0)))
	add_child(Fx.block(Vector3(7, 22, 7), BARK, Vector3.UP * 26.0)); add_child(Fx.block(Vector3(5.6, 22, 8.4), BARK.darkened(0.12), Vector3.UP * 26.0)); add_child(Fx.block(Vector3(8.4, 22, 5.6), BARK.lightened(0.05), Vector3.UP * 26.0))

const JADE := Color(0.42, 1.0, 0.68)
const BONE := Color(0.78, 0.74, 0.66)
func _skull(s: float) -> Node3D:   # looks along -z
	var n := Node3D.new()
	n.add_child(Fx.block(Vector3(s, s * 0.8, s), BONE, Vector3(0, s * 0.1, 0))); n.add_child(Fx.block(Vector3(s * 0.66, s * 0.34, s * 0.8), BONE.darkened(0.12), Vector3(0, s * -0.42, -s * 0.06)))
	for k in [-1, 1]: n.add_child(Fx.block(Vector3(s * 0.28, s * 0.26, s * 0.06), JADE, Vector3(k * s * 0.24, s * 0.08, -s * 0.5), true))
	n.add_child(Fx.block(Vector3(s * 0.12, s * 0.16, s * 0.06), Color(0.12, 0.1, 0.14), Vector3(0, -s * 0.14, -s * 0.5)))
	for k in 4: n.add_child(Fx.block(Vector3(s * 0.1, s * 0.14, s * 0.05), Color(0.9, 0.87, 0.78), Vector3((k - 1.5) * s * 0.15, -s * 0.36, -s * 0.47)))
	return n

func _maw(p: Vector3) -> void:   # you walk into Xibalba between its teeth. The upper jaw stops shots and flyers, the way below is clear
	var body := StaticBody3D.new(); body.collision_layer = 1; add_child(body); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(6.4, 5.2, 4.2); cs.shape = bx; cs.position = p + Vector3.UP * 6.9; body.add_child(cs)
	if Fx.off: return
	var stone := Color(0.3, 0.29, 0.28); var gum := Color(0.36, 0.12, 0.13)
	add_child(Fx.block(Vector3(6.4, 1.6, 4.4), stone, p + Vector3.UP * 5.2)); add_child(Fx.block(Vector3(6.2, 0.4, 4.7), gum, p + Vector3.UP * 4.5))
	add_child(Fx.block(Vector3(13.0, 2.6, 4.8), stone.lightened(0.05), p + Vector3.UP * 7.4)); add_child(Fx.block(Vector3(10.0, 1.6, 4.2), stone.darkened(0.1), p + Vector3.UP * 9.3)); add_child(Fx.block(Vector3(5.0, 1.4, 3.4), JADE.darkened(0.55), p + Vector3.UP * 10.6))
	for s in [-1, 1]:   # both faces
		var z: float = s * 2.45
		for k in 6: add_child(Fx.block(Vector3(0.55, 0.75 if k % 5 else 1.7, 0.4), Color(0.88, 0.85, 0.76), p + Vector3((k - 2.5) * 1.06, 4.0 if k % 5 else 3.5, z * 0.92)))
		add_child(Fx.block(Vector3(2.2, 1.0, 0.9), stone.lightened(0.1), p + Vector3(0, 6.5, z + s * 0.3)))
		for x in [-1, 1]:
			add_child(Fx.block(Vector3(0.45, 0.4, 0.2), Color(0.1, 0.06, 0.1), p + Vector3(x * 0.55, 6.5, z + s * 0.78)))
			add_child(Fx.block(Vector3(2.3, 1.5, 0.4), Color(0.1, 0.07, 0.12), p + Vector3(x * 3.3, 7.6, z + s * 0.05))); add_child(Fx.block(Vector3(1.2, 0.9, 0.3), Color(1, 0.72, 0.3), p + Vector3(x * 3.1, 7.55, z + s * 0.2), true)); add_child(Fx.block(Vector3(0.4, 0.9, 0.2), Color(0.12, 0.05, 0.08), p + Vector3(x * 3.0, 7.55, z + s * 0.34)))
			add_child(Fx.block(Vector3(2.9, 0.5, 0.9), stone.darkened(0.2), p + Vector3(x * 3.3, 8.6, z + s * 0.2)))
			add_child(Fx.block(Vector3(0.5, 2.2, 0.5), Color(0.88, 0.85, 0.76), p + Vector3(x * 2.85, 1.1, z + s * 0.1)))   # the lower fangs stand in the corners of the gate
			for k in 3: add_child(Fx.block(Vector3(1.2 - k * 0.3, 1.2 - k * 0.3, 0.3 + k * 0.2), [stone.lightened(0.12), gum, JADE.darkened(0.3)][k], p + Vector3(x * 7.6, 5.0, z + s * 0.1)))
	add_child(Fx.block(Vector3(3.4, 0.06, 13.0), Color(0.24, 0.12, 0.12), p + Vector3(0, 0.03, 0)))   # the tongue
	var l := OmniLight3D.new(); l.position = p + Vector3(0, 3.4, 0); l.omni_range = 11.0; l.light_energy = 1.5; l.light_color = Color(1, 0.45, 0.35); add_child(l)

func _under(r0: RandomNumberGenerator) -> void:   # the cave above, the lords' pyramid at the far end, the four coloured roads, and what lives in the rivers
	var rock := Color(0.16, 0.155, 0.165); var from := pos(0, 0).z
	for k in 8:   # the pyramid
		var w := 64.0 - k * 7.4; add_child(Fx.block(Vector3(w, 4.6, w * 0.6), rock.lightened(0.03 + 0.02 * (k % 2)), Vector3(0, 1.5 + k * 4.4, from - 26.0)))
		add_child(Fx.block(Vector3(w * 0.9, 0.3, 0.3), Color(0.85, 0.42, 0.18), Vector3(0, 3.4 + k * 4.4, from - 26.0 + w * 0.3), true))
	add_child(Fx.block(Vector3(7, 32, 22), rock.lightened(0.1), Vector3(0, 17, from - 18.0))); add_child(Fx.block(Vector3(13, 9, 9), rock.lightened(0.07), Vector3(0, 40, from - 26.0))); add_child(Fx.block(Vector3(4.4, 5.6, 0.5), JADE, Vector3(0, 39, from - 21.4), true))
	var sk := _skull(5.0); sk.position = Vector3(0, 47.5, from - 25.0); sk.rotation.y = PI; add_child(sk)
	for i in 46:   # stone hanging out of the dark, none of it low enough to matter
		var side := i % 2 * 2 - 1; var x := side * r0.randf_range(14, 62) if i < 34 else r0.randf_range(-24, 24); var z := r0.randf_range(from - 6.0, -from + 20.0); var long := r0.randf_range(6, 17) if absf(x) > 30.0 else r0.randf_range(4, 8); var w := r0.randf_range(2.4, 5.0)
		for k in 3: add_child(Fx.block(Vector3(w * (1.0 - k * 0.3), long * 0.42, w * (1.0 - k * 0.3)), rock.darkened(0.12 * k), Vector3(x, 44.0 - long * (0.2 + k * 0.38), z)))
		if i % 5 == 0: add_child(Fx.block(Vector3(0.8, 2.0, 0.8), JADE.lerp(Color(0.7, 0.5, 1), float(i % 2)), Vector3(x, 44.0 - long * 1.2, z), true))
	var road := [Color(0.9, 0.88, 0.82), Color(0.75, 0.62, 0.2), Color(0.09, 0.08, 0.1), Color(0.6, 0.12, 0.12)]   # white, yellow, black, red: the black one is the way
	for k in 4:
		var x: float = pos([6, 10, 14, 20][k], 0).x; var long := 10.0 if k != 2 else 17.0
		var strip := Fx.block(Vector3(1.7, 0.05, long), road[k].lerp(Color(0.4, 0.38, 0.42), 0.35), Vector3(x, 0.03, pos(0, 54).z - long * 0.5)); add_child(strip)
	var torches := 0; var last := Vector2i(-9, -9)
	for r in rows:
		for c in cols:
			var p := pos(c, r)
			if at(c, r) == "~" and r >= info.flows[0][0] and r0.randf() < 0.4:
				var s := Node3D.new(); s.position = p + Vector3(r0.randf_range(-0.7, 0.7), -0.04, r0.randf_range(-0.7, 0.7)); s.rotation.y = r0.randf() * TAU; add_child(s); var d := Color(0.16, 0.1, 0.08)
				s.add_child(Fx.block(Vector3(0.2, 0.12, 0.4), d)); for q in 3: s.add_child(Fx.block(Vector3(0.09, 0.09, 0.12), d.lightened(0.08 * q), Vector3(0, 0.08 + q * 0.11, 0.24 - q * 0.02)))
				for q in [-1, 1]: s.add_child(Fx.block(Vector3(0.1, 0.07, 0.22), d.lightened(0.1), Vector3(q * 0.17, 0, -0.28)))
			elif at(c, r) == "~" and r0.randf() < 0.12: var v := Fx.vapour(1.0, Color(0.7, 0.15, 0.2), 1.0); v.position = p; add_child(v)
			elif at(c, r) == "#" and torches < 16 and Vector2(c - last.x, r - last.y).length() > 7.0 and r0.randf() < 0.3 and DIR.values().any(func(d): return at(c + d.x, r + d.y) == "."):
				for d: Vector2i in DIR.values():   # a torch on the wall
					if at(c + d.x, r + d.y) != ".": continue
					torches += 1; last = Vector2i(c, r); var o := p + Vector3(d.x * 1.25, 3.1, d.y * 1.25)
					add_child(Fx.block(Vector3(0.22, 0.9, 0.22), Color(0.3, 0.2, 0.13), o)); add_child(Fx.block(Vector3(0.5, 0.25, 0.5), Color(0.25, 0.23, 0.22), o + Vector3.UP * 0.5))
					var f := Fx.fire(); Fx.fire_col(f, Color(1, 0.6, 0.25)); f.position = o + Vector3.UP * 0.7; add_child(f)
					var l := OmniLight3D.new(); l.position = o + Vector3(d.x * 0.6, 0.9, d.y * 0.6); l.omni_range = 11.0; l.light_energy = 1.7; l.light_color = Color(1, 0.62, 0.32); add_child(l); break
			elif at(c, r) == "#" and r0.randf() < 0.13:   # skulls along the tops of the walls, looking down at the road
				for d: Vector2i in DIR.values():
					if at(c + d.x, r + d.y) in ["#", "S"]: continue
					var s := _skull(r0.randf_range(0.8, 1.3)); s.position = p + Vector3(d.x * 0.35, WALL + 0.5, d.y * 0.35); s.rotation.y = yaw_to(Vector3.ZERO, Vector3(d.x, 0, d.y)); add_child(s); break
			elif at(c, r) == "c" or at(c, r) == "T":
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * 5.2; l.omni_range = 9.0; l.light_energy = 1.2; l.light_color = JADE; add_child(l)
	for i in 3: var b := Bats.new(); b.position = Vector3(r0.randf_range(-12, 12), 13.0 + i * 3.0, from * (0.7 - i * 0.65)); add_child(b)

class Bats extends Node3D:   # a few bats that never come down
	var t := randf() * 9.0; var all: Array[Node3D] = []
	func _ready() -> void:
		for i in 7:
			var n := Node3D.new(); add_child(n); all.append(n); n.add_child(Fx.block(Vector3(0.3, 0.25, 0.5), Color(0.1, 0.07, 0.12)))
			for s in [-1, 1]: var w := Node3D.new(); n.add_child(w); w.add_child(Fx.block(Vector3(0.9, 0.05, 0.45), Color(0.16, 0.1, 0.16), Vector3(s * 0.5, 0, 0)))
	func _process(dt: float) -> void:
		t += dt
		for i in all.size():
			var a := t * (0.5 + 0.05 * i) + i * 0.9; var r := 8.0 + 2.0 * sin(i * 2.1 + t * 0.3); var n := all[i]
			n.position = Vector3(cos(a) * r, sin(t * 1.3 + i) * 1.6, sin(a) * r); n.rotation.y = -a + PI; var f := sin(t * 14.0 + i) * 0.7
			n.get_child(1).rotation.z = -f; n.get_child(2).rotation.z = f

func _dress() -> void:   # small things that make each place itself; none of them block anyone
	if Fx.off: return
	var r0 := RandomNumberGenerator.new(); r0.seed = 7
	if info.get("theme") == "norse": _tree()
	if info.get("theme") == "underworld": _under(r0)
	for r in rows:
		for c in cols:
			var ch := at(c, r); var p := pos(c, r, flat(c, r))
			var q := quarter(c, r)
			if info.get("theme") == "egypt" and ch == "~" and r0.randf() < 0.35:   # lotus on the river
				var o := p + Vector3(r0.randf_range(-0.6, 0.6), 0.28, r0.randf_range(-0.6, 0.6))
				add_child(Fx.block(Vector3(0.9, 0.05, 0.9), Color(0.25, 0.5, 0.3), o))
				if r0.randf() < 0.6: add_child(Fx.block(Vector3(0.3, 0.22, 0.3), [Color(0.5, 0.65, 1), Color(1, 0.9, 0.95)][r0.randi() % 2], o + Vector3.UP * 0.12, true))
			elif info.get("theme") == "moon" and ch == "c":
				var l := OmniLight3D.new(); l.position = p + Vector3(0, 4.2, 0); l.omni_range = 9.0; l.light_energy = 1.4; l.light_color = Color(1, 0.7, 0.45); add_child(l)
				for s in [-1, 1]: add_child(Fx.block(Vector3(0.42, 0.5, 0.42), Color(1, 0.55, 0.3), p + Vector3(s * 1.0, 4.4, 0), true))
			elif info.get("theme") == "moon" and ch == "." and r0.randf() < 0.03:   # osmanthus, always in flower up here
				var f := Fx.flowers(0.8, 3, Color(0.55, 0.52, 0.5), false); f.position = p; add_child(f)
			elif info.get("theme") == "asphodel" and ch == "." and r0.randf() < 0.14 or q == 0 and ch == "." and r0.randf() < 0.22:
				var f := Fx.flowers(0.9, 3, Color(0.5, 0.48, 0.6) if q != 0 else [Color(0.62, 0.4, 0.48), Color(0.46, 0.42, 0.62), Color(0.62, 0.55, 0.36)][r0.randi() % 3], false); f.position = p; add_child(f)
			elif info.has("lamps") and (ch == "c" or info.get("theme") != "norse" and ch == "2" and at(c - 1, r) != "2" and at(c, r - 1) != "2" or ch == "2" and at(c + 1, r) != "2" and at(c, r + 1) != "2"):
				var col: Color = info.lamps[ward(c, r)]
				var y := 5.6 if ch == "c" else 0.9
				if ch == "2": _box(Vector3(0.6, 0.8, 0.6), "gate_marble", p + Vector3.UP * 0.4)
				var f := Fx.fire(); Fx.fire_col(f, col); f.position = p + Vector3.UP * y; add_child(f)
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * (y + 0.6); l.omni_range = 11.0; l.light_energy = 1.7; l.light_color = col; add_child(l)
			elif info.get("theme") == "xibalba" and ch == "c" or q in [1, 2] and ch == "c":
				var f := Fx.fire(); Fx.fire_col(f, Color(0.45, 1, 0.6) if q != 1 else Color(1, 0.55, 0.25)); f.position = p + Vector3.UP * 5.6; add_child(f)
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * 5.0; l.omni_range = 9.0; l.light_energy = 1.3; l.light_color = Color(0.5, 1, 0.65) if q != 1 else Color(1, 0.6, 0.35); add_child(l)

func light(i: int, team: int, lit: bool) -> void:
	Net.sure("light", [match_.point, i, team, lit])
	if flames.is_empty(): return
	var f: Dictionary = flames[i]
	var c := Color(1, 0.92, 0.7)
	if team >= 0: c = side_col(team)
	f.ring.material_override.set_shader_parameter("col", c); f.ring.visible = i == match_.point
	Fx.fire_col(f.fire, c); f.fire.emitting = lit or team >= 0
	f.lamp.light_color = c; f.lamp.visible = lit
	f.beam.visible = i == match_.point; f.beam.material_override.set_shader_parameter("col", c)
	f.beam.material_override.set_shader_parameter("power", 0.5 if lit else 0.2)

func side_col(team: int) -> Color:   # friends are always blue, foes always red
	if match_.me == null: return TEAM_COL[team]
	return Look.FRIEND if team == match_.me.team else Look.foe()

const SKY := "shader_type sky; uniform vec3 top : source_color; uniform vec3 low : source_color; uniform vec3 sun : source_color; uniform float stars = 0.0; uniform float disc = 0.9975; uniform vec3 orb = vec3(0.0); uniform float aurora = 0.0; uniform float clouds = 1.0;
float h(vec3 p){ return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float vn(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(vec3(i, 1.0)), h(vec3(i + vec2(1.0, 0.0), 1.0)), f.x), mix(h(vec3(i + vec2(0.0, 1.0), 1.0)), h(vec3(i + vec2(1.0), 1.0)), f.x), f.y); }
float fbm(vec2 p){ return vn(p) * 0.52 + vn(p * 2.1 + 3.7) * 0.27 + vn(p * 4.3 + 9.1) * 0.14 + vn(p * 8.9 + 1.3) * 0.07; }
void sky(){ vec3 d = EYEDIR; float y = clamp(d.y, 0.0, 1.0); vec3 c = mix(low, top, pow(y, 0.55));
 vec2 u = d.xz / max(d.y, 0.06); vec2 m = u * 0.55 + vec2(TIME * 0.006, 0.0); float n = fbm(m); float cl = smoothstep(0.50, 0.68, n) * smoothstep(0.04, 0.22, d.y) * clouds; float lit = smoothstep(-0.10, 0.16, n - fbm(m + vec2(0.16, -0.12))); vec3 puff = mix(mix(low, top, 0.35), mix(low, vec3(1.0), 0.75 * (1.0 - stars)), 0.35 + 0.65 * lit); c = mix(c, puff, cl * 0.88);
 if (aurora > 0.0) for (int i = 0; i < 2; i++) { float k = float(i); float w = d.x * (2.6 + k) + d.z * 1.4 + k * 2.0; float mid = 0.42 + k * 0.2 + 0.09 * sin(w * 2.0 + TIME * 0.08) + 0.04 * sin(w * 5.0 - TIME * 0.13);
  float band = smoothstep(0.0, 0.03, d.y - mid) * smoothstep(0.26, 0.0, d.y - mid) * (0.6 + 0.4 * sin(w * 22.0 + TIME * 0.3)); c += mix(vec3(0.25, 0.95, 0.6), vec3(0.5, 0.45, 1.0), clamp((d.y - mid) * 5.0, 0.0, 1.0)) * band * aurora; }
 vec3 g = floor(EYEDIR * 220.0); c += stars * step(0.9982, h(g)) * smoothstep(0.02, 0.3, EYEDIR.y) * (0.6 + 0.4 * sin(TIME * 1.5 + h(g + 1.0) * 30.0));
 float s = dot(EYEDIR, length(orb) > 0.5 ? orb : LIGHT0_DIRECTION); c = mix(c, sun * (1.0 - 0.10 * smoothstep(0.35, 0.65, fbm(EYEDIR.xy * 14.0)) * step(disc, 0.99)), smoothstep(disc - 0.0006, disc + 0.0004, s)); c += sun * pow(max(s, 0.0), 40.0) * 0.18; if (EYEDIR.y < 0.0) c = mix(low, low * 0.4, min(1.0, -EYEDIR.y * 3.0)); COLOR = c; }"

func _light() -> void:
	var k: Array = Maps.SKIES[info.sky]
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-52), deg_to_rad(35), 0)
	sun.light_color = (k[2] as Color).lerp(Color(1.0, 0.86, 0.66), 0.35 if info.sky in ["day", "dusk", "gold"] else 0.0); sun.light_energy = k[3] * 1.45
	sun.shadow_enabled = Settings.soft; sun.shadow_opacity = 0.82; sun.light_angular_distance = 0.7; sun.directional_shadow_blend_splits = true; sun.directional_shadow_max_distance = 70.0; sun.shadow_blur = 1.2
	add_child(sun)
	var we := WorldEnvironment.new(); var env := Environment.new()
	var sky := Sky.new(); var sm := ShaderMaterial.new(); sm.shader = Fx._shader("heaven", SKY)
	sm.set_shader_parameter("top", k[0]); sm.set_shader_parameter("low", k[1]); sm.set_shader_parameter("sun", k[2]); sm.set_shader_parameter("stars", 0.0 if info.sky in ["day", "gold", "under"] else (0.4 if info.sky == "dusk" else 1.0))
	sm.set_shader_parameter("clouds", 0.0 if info.sky == "under" else 1.0)
	sm.set_shader_parameter("aurora", 0.4 if info.sky == "aurora" else 0.0)
	if info.sky == "moon": sm.set_shader_parameter("disc", 0.968); sm.set_shader_parameter("orb", Vector3(0.75, 0.52, -0.55).normalized())   # the moon fills a good part of the sky
	sky.sky_material = sm; env.background_mode = Environment.BG_SKY; env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = k[4]; env.ambient_light_energy = k[5]
	env.fog_enabled = true; env.fog_light_color = k[1]; env.fog_density = 0.0022 if info.sky in ["day", "dusk", "gold", "aurora"] else 0.006; env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 5.0; env.tonemap_exposure = 1.08
	env.glow_enabled = Settings.soft; env.glow_intensity = 0.55; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true; env.adjustment_saturation = 1.12; env.adjustment_contrast = 1.04
	if Settings.soft:   # deeper shade in the corners, where the graphics card can do it
		env.ssao_enabled = true; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_power = 1.4; env.ssao_light_affect = 0.15
	we.environment = env; add_child(we)

func _physics_process(dt: float) -> void:
	for k in packs:
		if k.cd > 0.0:
			k.cd -= dt
			if k.cd <= 0.0: k.cup.visible = true
			continue
		k.cup.rotation.y += dt * 1.5
		if match_.remote: continue
		for f in match_.fighters:
			if f.alive and f.hp < f.max_hp - 1.0 and f.global_position.distance_to(k.at) < 1.4:
				f.set_meta("cup", true); f.heal(k.amount); k.cd = 10.0; k.cup.visible = false; Net.sure("pack", [packs.find(k)])
				Fx.heal(match_, f.center()); Sfx.at(match_, "heal", f.global_position)
				break
