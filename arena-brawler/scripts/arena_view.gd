class_name ArenaView
extends Node3D
## Builds what you see of an arena from its MapData: floor, walls, water, stands full of worshippers, light.
const T := MapData.T
const GROUND := -0.08             # the land around lies level with the arena
const WALL := 3.0                 # a little taller than the tallest champion
const THEMES := {
	"olympus": {"flag": Color(0.26, 0.34, 0.62), "tint": Color(0.74, 0.72, 0.7), "sky": Color(0.42, 0.55, 0.75), "sun": Color(1, 0.95, 0.84), "amb": Color(0.7, 0.75, 0.9), "power": 1.02,
		"crowd": [Color(0.86, 0.82, 0.72), Color(0.45, 0.55, 0.8), Color(0.8, 0.68, 0.38)]},
	"xibalba": {"flag": Color(0.5, 0.14, 0.13), "sky": Color(0.13, 0.12, 0.2), "sun": Color(1, 0.76, 0.55), "amb": Color(0.6, 0.52, 0.72), "power": 1.3,
		"crowd": [Color(0.75, 0.7, 0.58), Color(0.3, 0.5, 0.42), Color(0.6, 0.28, 0.25)]},
	"asphodel": {"flag": Color(0.36, 0.28, 0.52), "sky": Color(0.26, 0.3, 0.4), "sun": Color(0.9, 0.94, 1.0), "amb": Color(0.78, 0.84, 1.0), "power": 1.35,
		"crowd": [Color(0.62, 0.7, 0.78), Color(0.75, 0.78, 0.85), Color(0.5, 0.45, 0.65)]},
	"kunlun": {"flag": Color(0.62, 0.2, 0.17), "sky": Color(0.45, 0.6, 0.6), "sun": Color(1, 0.93, 0.8), "amb": Color(0.72, 0.85, 0.86), "power": 1.15,
		"crowd": [Color(0.8, 0.4, 0.34), Color(0.4, 0.62, 0.52), Color(0.85, 0.75, 0.5)]},
	"duat": {"flag": Color(0.12, 0.4, 0.44), "sky": Color(0.2, 0.17, 0.32), "sun": Color(1, 0.88, 0.68), "amb": Color(0.66, 0.62, 0.86), "power": 1.2,
		"crowd": [Color(0.85, 0.8, 0.68), Color(0.25, 0.52, 0.56), Color(0.78, 0.56, 0.26)]},
	"yggdrasil": {"flag": Color(0.2, 0.26, 0.44), "sky": Color(0.36, 0.44, 0.58), "sun": Color(1.0, 0.95, 0.88), "amb": Color(0.7, 0.78, 0.95), "power": 1.05,
		"crowd": [Color(0.55, 0.42, 0.32), Color(0.4, 0.48, 0.6), Color(0.66, 0.6, 0.5)]},
}
const PAINT := {   # the painted surfaces each arena is made of; ground covers 8 x 8 metres
	"olympus": {"floor": "ground_marble", "floor_tint": Color(0.62, 0.60, 0.60), "home": "marble_floor", "wall": "marble_wall", "wall_tint": Color(1.15, 1.12, 1.06), "band": "band_greek", "band_tint": Color(0.95, 0.72, 0.34), "top": Color(0.42, 0.44, 0.55), "land": "rock", "land_tint": Color(0.5, 0.52, 0.62)},
	"xibalba": {"floor": "ground_temple", "floor_tint": Color(0.78, 0.80, 0.84), "home": "dark_floor", "wall": "dark_wall", "wall_tint": Color(1.2, 1.2, 1.18), "band": "band_maya", "band_tint": Color(0.34, 0.72, 0.66), "top": Color(0.36, 0.34, 0.42), "land": "earth", "land_tint": Color(0.42, 0.36, 0.42)},
	"asphodel": {"floor": "ground_meadow", "floor_tint": Color(0.78, 0.74, 0.68), "home": "flagstone", "wall": "violet_wall", "wall_tint": Color(1.25, 1.2, 1.2), "band": "band_wave", "band_tint": Color(0.72, 0.72, 0.84), "top": Color(0.36, 0.34, 0.46), "land": "rock", "land_tint": Color(0.40, 0.40, 0.52)},
	"kunlun": {"floor": "ground_gravel", "floor_tint": Color(0.64, 0.63, 0.63), "home": "planks", "wall": "frost_wall", "wall_tint": Color(1.0, 1.08, 1.02), "band": "band_cloud", "band_tint": Color(0.85, 0.42, 0.36), "top": Color(0.36, 0.44, 0.50), "land": "rock", "land_tint": Color(0.42, 0.52, 0.52)},
	"duat": {"floor": "ground_duat", "floor_tint": Color(0.70, 0.76, 0.86), "home": "sandstone_floor", "wall": "sandstone_wall", "wall_tint": Color(1.02, 1.0, 1.0), "band": "band_lotus", "band_tint": Color(0.3, 0.68, 0.7), "top": Color(0.44, 0.36, 0.36), "land": "rock", "land_tint": Color(0.52, 0.44, 0.44)},
	"yggdrasil": {"floor": "ground_snow", "floor_tint": Color(0.62, 0.62, 0.64), "home": "flagstone", "wall": "planks", "wall_tint": Color(0.95, 0.92, 0.95), "band": "band_norse", "band_tint": Color(0.88, 0.68, 0.36), "top": Color(0.78, 0.84, 0.94), "land": "rock", "land_tint": Color(0.62, 0.68, 0.78)},
}
var map: MapData
var th: Dictionary
var look: Dictionary
var crowd: MultiMeshInstance3D
## Somebody in the stands: UV.x says what a point is (0 cloth, 1 skin, 2 hair, 3 hem), UV.y how much it goes with the arms.
const CROWD := "shader_type spatial; render_mode specular_disabled; uniform float cheer = 0.0; uniform float dim = 1.0; varying vec3 c;
void vertex(){ vec4 k = INSTANCE_CUSTOM; float beat = TIME * (5.0 + k.y * 4.0) + k.x * 6.28; float h = abs(sin(beat)); float up = clamp(cheer * 1.6 - k.y * 0.5, 0.0, 1.0);
 if (UV.y > 0.5) { float s = sign(VERTEX.x); vec2 o = vec2(s * 0.19, 0.66); float a = s * (up * (2.35 + 0.3 * sin(beat * 1.7)) + 0.12 * sin(beat * 0.3)); VERTEX.xy = o + mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (VERTEX.xy - o); }
 VERTEX.x += 0.05 * VERTEX.y * sin(beat * 0.31); VERTEX.y += h * (0.015 + up * (0.16 + k.y * 0.2));
 vec3 skin = mix(vec3(0.26, 0.14, 0.09), vec3(0.9, 0.64, 0.46), k.z); vec3 hair = k.w < 0.6 ? vec3(0.035, 0.025, 0.03) : k.w < 0.8 ? vec3(0.16, 0.07, 0.03) : k.w < 0.9 ? vec3(0.5, 0.48, 0.46) : vec3(0.5, 0.28, 0.08);
 c = UV.x < 0.5 ? COLOR.rgb : UV.x < 1.5 ? skin * dim : UV.x < 2.5 ? hair * dim : COLOR.rgb * 0.45; }
void fragment(){ ALBEDO = c; ROUGHNESS = 1.0; }"
var cheer := 0.0

func build(m: MapData) -> void:
	map = m; th = THEMES[MapData.ALL[m.id].theme]; look = PAINT[MapData.ALL[m.id].theme]
	for r in map.rows: for c in map.cols:
		if map.at(c, r) == "#": _box(c, r, map.pos(c, r))
		elif map.at(c, r) == "o": _column(map.pos(c, r))
	if not Art.prop("wall"): for i in blocks.size(): if blocks[i].has("cells"): _raise(blocks[i]); Garnish.dress(blocks[i].node, MapData.ALL[m.id].theme, map, blocks[i].cells, blocks[i].wide, WALL, look.top)
	_plate(); _home("1"); _home("2"); _water(); _ground(); _stands(); _light()

## The floor is one slab with a soft outline and a low kerb, so nobody is ever in doubt where it ends.
const KERB := [[0.42, GROUND], [0.42, 0.04], [0.38, 0.12], [0.28, 0.16], [0.06, 0.16], [-0.04, 0.12], [-0.08, 0.04], [-0.08, 0.0]]
static func rims(poly: PackedVector2Array) -> Array:   # a drawn outline as _sweep wants it: each point and which way is out
	var l := PackedVector2Array()
	for q in poly: if l.is_empty() or q.distance_to(l[-1]) > 0.04: l.append(q)
	if l[0].distance_to(l[-1]) < 0.04: l.remove_at(l.size() - 1)
	if Geometry2D.is_polygon_clockwise(l): l.reverse()
	var pts := []; var n := l.size()
	for i in n: var d := (l[(i + 1) % n] - l[i]).normalized() + (l[i] - l[i - 1]).normalized(); pts.append([l[i], Vector2(-d.y, d.x).normalized(), 0.0])
	return pts
const FINE := Transform2D(Vector2(100, 0), Vector2(0, 100), Vector2.ZERO)   # Godot draws round corners for pixels, too coarse for metres
static func ease_out(poly: PackedVector2Array, hollow: float, corner: float) -> PackedVector2Array:   # hollow corners filled, outer corners rounded
	poly = FINE * poly
	for by: float in [hollow, -hollow - corner, corner]: poly = Geometry2D.offset_polygon(poly, by * 100.0, Geometry2D.JOIN_ROUND)[0]
	return FINE.affine_inverse() * poly
func _lay_flat(poly: PackedVector2Array, y: float, m: Material) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in Geometry2D.triangulate_polygon(poly): st.set_normal(Vector3.UP); st.set_uv(poly[i] / T); st.add_vertex(Vector3(poly[i].x, y, poly[i].y))
	st.generate_tangents(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; add_child(mi)
func _trim(pts: Array, line: Array) -> void:   # a strip of stone along an outline
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _sweep(st, pts, line, 0, line.size() - 1); st.generate_tangents()
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Surface.mat("marble_plain", (look.wall_tint as Color) * 0.6); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
var slab: PackedVector2Array   # the outline of the floor
func _plate() -> void:
	var cells := []; var hush := 0.3 if Settings.calm else 0.0
	for r in map.rows: for c in map.cols: if map.at(c, r) != " ": cells.append(Vector2i(c, r))
	var raw := PackedVector2Array()
	for q in outline(cells)[0]: raw.append(q[0] + q[1] * q[2])
	var poly := ease_out(raw, 1.6, 0.9); var pts := rims(poly); slab = poly
	_lay_flat(poly, 0.0, Surface.mat(look.floor, look.floor_tint, {"metres": 8.0, "quiet": 0.25 + hush, "depth": 0.7, "mark": "emblem_" + String(MapData.ALL[map.id].theme), "mark_at": Vector3(map.orb.x, 0, map.orb.y), "mark_radius": 5.0, "mark_strength": 0.55 if not Settings.calm else 0.42}))
	_trim(pts, KERB); var foot := SurfaceTool.new(); foot.begin(Mesh.PRIMITIVE_TRIANGLES); _shade_foot(foot, pts, 0.4, 1.2); _lay(foot)
func _home(side: String) -> void:   # the room a side starts in: its own floor, and a low parapet along the edge of the arena
	var room := Rect2()
	for r in map.rows: for c in map.cols: if map.at(c, r) == side: var one := Rect2(map.pos(c, r), Vector2.ZERO); room = one if room == Rect2() else room.merge(one)
	var in_ := room.grow(T * 0.5 - 1.0); var corners := PackedVector2Array([in_.position, Vector2(in_.end.x, in_.position.y), in_.end, Vector2(in_.position.x, in_.end.y)])
	var poly := FINE.affine_inverse() * Geometry2D.offset_polygon(FINE * corners, 82.0, Geometry2D.JOIN_ROUND)[0]
	var out_ := room.get_center().sign(); var far := room.get_center() + out_ * (room.size * 0.5 + Vector2.ONE * (T * 0.5 + 0.2)); var stone := Surface.mat("marble_plain", (look.wall_tint as Color) * 0.62, {"own_space": true})
	for k in 2:   # two sides of the room look out over the edge
		var size := Vector3(room.size.x + T + 0.7, 0.85, 0.55) if k == 0 else Vector3(0.55, 0.85, room.size.y + T + 0.7); var mid := Vector2(room.get_center().x, far.y) if k == 0 else Vector2(far.x, room.get_center().y)
		for q: Array in [[size, 0.34], [size * Vector3(1, 0.24, 1) + Vector3(0.16, 0, 0.16), 0.82]]: var mi := MeshInstance3D.new(); mi.mesh = Fx.pebble(q[0]); mi.material_override = stone; mi.position = Vector3(mid.x, q[1], mid.y); add_child(mi)
	_lay_flat(poly, 0.008, Surface.mat(look.home, look.floor_tint, {"quiet": 0.65 if Settings.calm else 0.35, "depth": 0.6})); _trim(rims(poly), [[0.13, 0.008], [0.09, 0.02], [-0.09, 0.02], [-0.13, 0.008]])

## Walls and columns always stand. One turns a little see-through while it covers you, or ground that you can see, and for nothing else:
## a wall that faded for a foe out of sight would give them away.
const THIN := 0.5                 # how much of it is left then
var blocks: Array = []            # {node, spots, wide, high, stay, a, skins, floor}: walls that touch are one block
var of_cell := {}
var turn_ := 0
static var clear_: Shader
static func _see_through(m: Material) -> Material:   # the same surface, but it can fade
	if m is ShaderMaterial:
		if clear_ == null: clear_ = Shader.new(); clear_.code = (m as ShaderMaterial).shader.code.replace("render_mode ", "render_mode depth_draw_never, ").replace("void vertex()", "uniform float thin = 1.0;\nvoid vertex()").replace("ALBEDO = c;", "ALBEDO = c; ALPHA = thin;")
		var o := m.duplicate() as ShaderMaterial; o.shader = clear_; return o
	var s := m.duplicate() as BaseMaterial3D; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; return s
func _tall(mi: MeshInstance3D, to: Node3D, m: ShaderMaterial) -> void:   # its shadow never fades
	var sh := mi.duplicate() as MeshInstance3D; sh.material_override = null; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(sh); sh.position += to.position
	mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(mi)
func _block(spots: Array, wide: float, high: float) -> Node3D:
	var n := Node3D.new(); add_child(n); var floor_ := []
	for q: Vector2 in spots: for x: float in [-0.7, 0.0, 0.7]: for z: float in [0.5, 1.4]:
		var p := q + Vector2(x * wide, -wide - z); if not map.blocked(p, 0.1): floor_.append(p)
	blocks.append({"node": n, "spots": spots, "wide": wide, "high": high, "stay": 0.0, "a": 1.0, "skins": [], "floor": floor_}); return n
func hides(x: Dictionary, at: Vector3, eye: Vector3) -> bool:   # does it stand between the camera and any part of a champion here?
	for up: float in [0.05, 0.9, 1.9]:
		var from := at + Vector3.UP * up; var way := (eye - from).normalized()
		for k in 9:
			var p := from + way * (0.2 + k * 0.4)
			if p.y > x.high: break
			for q: Vector2 in x.spots: if absf(p.x - q.x) < x.wide + 0.1 and absf(p.z - q.y) < x.wide + 0.1: return true
	return false
func _covers(x: Dictionary, lit: Callable) -> bool:   # is there ground behind it that the player can see?
	var n := 0
	for p: Vector2 in x.floor:
		if lit.call(p): n += 1
		if n >= 2: return true
	return false
func _skins(x: Dictionary) -> void:   # made when a block first fades: [mesh, surface or -1, as it is, see-through]
	for mi: MeshInstance3D in x.node.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override: x.skins.append([mi, -1, mi.material_override, _see_through(mi.material_override)])
		else: for k in mi.mesh.get_surface_count(): if mi.get_active_material(k): x.skins.append([mi, k, mi.get_surface_override_material(k), _see_through(mi.get_active_material(k))])
## men: whom the picture must not hide (you, and foes you can see). lit: can the player see this spot?
func part(cam: Camera3D, men: Array, lit: Callable, dt: float) -> void:
	turn_ = (turn_ + 1) % 5   # each block is looked at every fifth picture, so the work is spread
	for i in blocks.size():
		var x: Dictionary = blocks[i]; x.stay -= dt
		if i % 5 == turn_ and (men.any(func(f): return hides(x, Vector3(f.global_position.x, 0, f.global_position.z), cam.global_position)) or lit.is_valid() and _covers(x, lit)): x.stay = 0.3   # so it doesn't flicker while you look about
		var to := THIN if x.stay > 0.0 else 1.0
		if x.a == to: continue
		if x.skins.is_empty(): _skins(x)
		var was: float = x.a; x.a = move_toward(was, to, dt * 3.5)
		for s in x.skins:
			if s[3] is ShaderMaterial: s[3].set_shader_parameter("thin", x.a)
			else: s[3].albedo_color.a = x.a
			if (was == 1.0) != (x.a == 1.0):
				var m: Material = s[2] if x.a == 1.0 else s[3]
				if s[1] < 0: s[0].material_override = m
				else: s[0].set_surface_override_material(s[1], m)

const SIDES := [[Vector2i(0, 1), Vector2(-1, 1), Vector2(1, 1)], [Vector2i(0, -1), Vector2(1, -1), Vector2(-1, -1)], [Vector2i(1, 0), Vector2(1, 1), Vector2(1, -1)], [Vector2i(-1, 0), Vector2(-1, -1), Vector2(-1, 1)]]
func _box(c: int, r: int, p: Vector2) -> void:
	if not of_cell.has(Vector2i(c, r)):   # find every wall that touches this one
		var l := [Vector2i(c, r)]; var spots := []; var l_all := []; of_cell[l[0]] = blocks.size()
		while l:
			var q: Vector2i = l.pop_back(); spots.append(map.pos(q.x, q.y)); l_all.append(q)
			for s in SIDES: if map.at(q.x + s[0].x, q.y + s[0].y) == "#" and not of_cell.has(q + s[0]): of_cell[q + s[0]] = blocks.size(); l.append(q + s[0])
		_block(spots, T * 0.5, WALL); blocks[-1]["cells"] = l_all
	var id: int = of_cell[Vector2i(c, r)]; var own := Art.prop("wall")
	if own: own.position = Vector3(p.x, 0, p.y); blocks[id].node.add_child(own); return

## Walls are one piece of stone with round corners, a foot and a lip: the outline of the block, drawn up through FACE.
const FACE := [[0.15, 0.0, 1], [0.15, 0.24, 1], [0.1, 0.33, 1], [0.0, 0.38, 0], [0.0, 2.44, 0], [0.07, 2.5, 1], [0.15, 2.56, 1], [0.15, 2.84, 1], [0.1, 2.95, 1], [-0.02, 3.0, 1]]   # how far out, how high, and whether it is trim
const ROUND := 0.34
func outline(cells: Array) -> Array:   # each point: where it turns about, which way is out, and its reach there (less than nothing in an inner corner)
	var go := {}
	for q: Vector2i in cells: for s in SIDES:
		if q + s[0] in cells: continue
		var p := map.pos(q.x, q.y); var a: Vector2 = p + s[1] * T * 0.5; var k := Vector2i((a * 10.0).round())
		if not go.has(k): go[k] = []
		go[k].append([a, (s[2] - s[1]) * 0.5])
	var loops := []
	while go:
		var k: Vector2i = go.keys()[0]; var e: Array = go[k].pop_back(); if go[k].is_empty(): go.erase(k)
		var pts := []; var start: Vector2i = k; var d: Vector2 = e[1]; var at: Vector2 = e[0]
		var first := d; var turns := []
		while true:
			at += d * T; k = Vector2i((at * 10.0).round()); var nx := d
			if k == start: nx = first
			elif not go.has(k): break
			else:
				var best := 0
				for i in go[k].size(): if go[k][i][1].is_equal_approx(Vector2(d.y, -d.x)): best = i
				nx = go[k][best][1]; go[k].remove_at(best); if go[k].is_empty(): go.erase(k)
			turns.append([at, d, nx]); d = nx
			if k == start: break
		for t in turns:
			var n1 := Vector2(-t[1].y, t[1].x); var n2 := Vector2(-t[2].y, t[2].x)
			if n1.is_equal_approx(n2): pts.append([t[0], n1, 0.0]); continue
			var inner: bool = not (t[2] as Vector2).is_equal_approx(Vector2(t[1].y, -t[1].x)); var c: Vector2 = t[0] + (n1 + n2) * ROUND * (1.0 if inner else -1.0)
			for i in 6: pts.append([c, n1.slerp(n2, i / 5.0), -ROUND if inner else ROUND])
		loops.append(pts)
	return loops
static func _person() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var up := Vector3.UP
	_turn(st, Vector3.ZERO, up, [[0.0, 0.0], [0.0, 0.24], [0.1, 0.23]], 0.8, 3, 0); _turn(st, Vector3.ZERO, up, [[0.1, 0.23], [0.4, 0.17], [0.6, 0.2], [0.69, 0.15], [0.74, 0.06]], 0.8, 0, 0)
	_turn(st, Vector3(0, 0.74, -0.01), up, [[-0.04, 0.07], [0.03, 0.13], [0.14, 0.165], [0.25, 0.14], [0.32, 0.0]], 1.0, 1, 0)
	_turn(st, Vector3(0, 0.88, 0.03), Vector3(0, 1, 0.45).normalized(), [[-0.05, 0.17], [0.06, 0.182], [0.16, 0.13], [0.21, 0.0]], 1.0, 2, 0)
	for s: float in [-1.0, 1.0]: var d := Vector3(s * 0.38, -1, -0.12).normalized(); var o := Vector3(s * 0.18, 0.65, 0); _turn(st, o, d, [[-0.05, 0.0], [0.0, 0.075], [0.18, 0.07]], 1.0, 0, 1); _turn(st, o, d, [[0.17, 0.045], [0.34, 0.045], [0.38, 0.062], [0.44, 0.055], [0.47, 0.0]], 1.0, 1, 1)
	st.index(); st.generate_normals(); return st.commit()
static func _turn(st: SurfaceTool, at_: Vector3, way: Vector3, line: Array, flat: float, what: int, arm: int) -> void:   # a round thing along `way`: [how far, how wide]
	var x := way.cross(Vector3.BACK).normalized(); var z := way.cross(x).normalized() * flat; var N := 9 if Settings.fine else 5; st.set_smooth_group(what + arm * 4)
	for k in line.size() - 1: for i in N: for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
		var a: float = TAU * (i + q[1]) / N; var j: Array = line[k + q[0]]; st.set_uv(Vector2(what, arm)); st.add_vertex(at_ + way * j[0] + (x * cos(a) + z * sin(a)) * j[1])

static func _sweep(st: SurfaceTool, pts: Array, face: Array, from: int, to: int) -> void:   # the outline drawn from one height of the profile to another
	var run := 0.0; var n := pts.size()
	for i in n:
		var a: Array = pts[i]; var b: Array = pts[(i + 1) % n]; var wide: float = (a[0] + a[1] * a[2]).distance_to(b[0] + b[1] * b[2]) + a[1].distance_to(b[1]) * 0.1
		if wide < 0.0001: continue
		for j in range(from, to):
			var v := []
			for q in [[a, j + 1, run], [b, j + 1, run + wide], [b, j, run + wide], [a, j, run]]:
				var f: Array = face[q[1]]; var x: Vector2 = q[0][0] + q[0][1] * (q[0][2] + f[0]); var best := Vector2.ZERO; var len_ := 0.0
				for z in [q[1] - 1, q[1]]:   # lit like the longer of the two faces that meet here, so flat stays flat
					if z < 0 or z >= face.size() - 1: continue
					var e := Vector2(face[z + 1][0] - face[z][0], face[z + 1][1] - face[z][1]); if e.length() > len_ * 1.5: len_ = e.length(); best = Vector2(e.y, -e.x) / len_
					elif e.length() > len_ / 1.5: best = (best + Vector2(e.y, -e.x) / e.length()).normalized()
				v.append([Vector3(x.x, f[1], x.y), Vector3(q[0][1].x * best.x, best.y, q[0][1].y * best.x), Vector2(q[2] / T, 1.0 - f[1] / T)])
			for k in [0, 1, 2, 0, 2, 3]: st.set_normal(v[k][1]); st.set_uv(v[k][2]); st.add_vertex(v[k][0])
		run += wide
func _raise(x: Dictionary) -> void:
	var loops := outline(x.cells); var sides := SurfaceTool.new(); var trim := SurfaceTool.new(); var top := SurfaceTool.new(); var foot := SurfaceTool.new()
	for st in [sides, trim, top, foot]: st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pts in loops:
		_sweep(trim, pts, FACE, 0, 3); _sweep(sides, pts, FACE, 3, 4); _sweep(trim, pts, FACE, 4, FACE.size() - 1); _shade_foot(foot, pts, 0.15, 1.15)
		var flat := PackedVector2Array()
		for q in pts: flat.append(q[0] + q[1] * (q[2] + FACE[-1][0]))
		var tri := Geometry2D.triangulate_polygon(flat)
		for i in range(0, tri.size(), 3):
			var a := flat[tri[i]]; var b := flat[tri[i + 1]]; var c := flat[tri[i + 2]]; if (b - a).cross(c - a) < 0.0: var z := b; b = c; c = z
			for q: Vector2 in [a, b, c]: top.set_normal(Vector3.UP); top.set_uv(q / T); top.add_vertex(Vector3(q.x, WALL, q.y))
	for q in [[sides, Surface.mat(look.wall, look.wall_tint, {"own_space": true, "low_reach": 2.2, "band": look.band, "band_top": 2.4, "band_tall": 0.56, "band_tint": look.band_tint})], [trim, Surface.mat("marble_plain", (look.wall_tint as Color) * 0.72, {"own_space": true})], [top, Surface.mat("marble_plain", look.top, {"own_space": true})]]:
		var mi := MeshInstance3D.new(); q[0].generate_tangents(); mi.mesh = q[0].commit(); _tall(mi, x.node, q[1])
	_lay(foot)
static func _shade_foot(st: SurfaceTool, pts: Array, near: float, far: float) -> void:   # the floor is darker close to a wall
	var n := pts.size(); var most := PackedFloat32Array(); most.resize(n); most.fill(far)
	for i in n:   # in a hollow corner it goes no further than the corner is round, or it would fold over itself
		var a: Array = pts[i]; var b: Array = pts[(i + 1) % n]; var e: Vector2 = b[0] - a[0]; var shut: float = -(b[1] - a[1]).dot(e)
		if shut > 0.0001: var r: float = maxf(near + 0.02, e.length_squared() / shut * 0.92 - maxf(a[2], b[2])); most[i] = minf(most[i], r); most[(i + 1) % n] = minf(most[(i + 1) % n], r)
	for turn in 2: for q in n * 2: var i := q % n if turn == 0 else n - 1 - q % n; var j := posmod(i - 1, n) if turn == 0 else (i + 1) % n; most[i] = minf(most[i], most[j] + (pts[i][0] as Vector2).distance_to(pts[j][0]) * 0.8)   # and it narrows gently toward it
	for i in n:
		var a: Array = pts[i]; var b: Array = pts[(i + 1) % n]; var v := []
		for q in [[a, near, 0.5], [b, near, 0.5], [b, most[(i + 1) % n], 0.0], [a, most[i], 0.0]]:
			var reach: float = q[0][2] + q[1]; var x: Vector2 = q[0][0] + q[0][1] * (minf(reach, 0.0) if q[0][2] < 0.0 else reach); v.append([Vector3(x.x, 0.012, x.y), q[2]])
		for k in [0, 1, 2, 0, 2, 3]: st.set_color(Color(1, 1, 1, v[k][1])); st.add_vertex(v[k][0])
const FOOT := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled; void fragment(){ ALBEDO = vec3(0.035, 0.03, 0.09); ALPHA = COLOR.a * COLOR.a * 1.9; }"
func _lay(st: SurfaceTool) -> void:
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); var m := ShaderMaterial.new(); m.shader = Fx._shader("foot", FOOT); m.render_priority = -10; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
static func ring(n: int) -> Array:   # a round outline, for columns and steps
	var pts := []
	for i in n: pts.append([Vector2.ZERO, Vector2.from_angle(-TAU * i / n), 0.0])
	return pts
static func turned(line: Array, tint: Color, stone := "marble_plain", grooves := -1) -> MeshInstance3D:   # anything round made of stone: its outline from the floor up, [how far out, how high]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pts := ring(56)
	if grooves < 0: _sweep(st, pts, line, 0, line.size() - 1)
	else:
		_sweep(st, pts, line, 0, grooves); _sweep(st, pts, line, grooves + 1, line.size() - 1); var fluted := []
		for i in 72: fluted.append([Vector2.ZERO, Vector2.from_angle(-TAU * i / 72.0), -0.05 * (0.5 + 0.5 * cos(TAU * i / 6.0))])
		_sweep(st, fluted, line, grooves, grooves + 1)
	st.generate_tangents(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Surface.mat(stone, tint, {"own_space": true}); return mi
static func drum(r: float, tall: float) -> Array:   # the outline of a step or a plinth: a foot, a straight side, a rounded lip
	var e := minf(0.09, tall * 0.25); return [[r + e, 0.0], [r + e, e], [r + e * 0.6, e * 1.5], [r, e * 1.9], [r, tall - e * 1.6], [r + e * 0.7, tall - e * 1.2], [r + e, tall - e * 0.7], [r + e * 0.8, tall - e * 0.2], [r + e * 0.3, tall], [0.0, tall]]
func _column(p: Vector2) -> void:
	var o := _block([p], 0.9, 3.3); o.position = Vector3(p.x, 0, p.y); var own := Art.prop("column")
	if own: o.add_child(own); return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pts := ring(40); var shape: Array = LOTUS if look.band == "band_lotus" else COLUMN; _sweep(st, pts, shape, 0, 7); _sweep(st, pts, shape, 8, shape.size() - 1)
	var fluted := []   # twelve soft grooves up the shaft
	for i in 72: fluted.append([Vector2.ZERO, Vector2.from_angle(-TAU * i / 72.0), -0.05 * (0.5 + 0.5 * cos(TAU * i / 6.0))])
	_sweep(st, fluted, shape, 7, 8); st.generate_tangents()
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); var m := Surface.mat("marble_plain", (look.wall_tint as Color) * 0.62, {"own_space": true, "low_reach": 2.0}); _tall(mi, o, m)
	if shape == LOTUS:
		for paint in 2:   # the turquoise and the gold, each in one piece; the column already casts the shadow
			var b := SurfaceTool.new(); b.begin(Mesh.PRIMITIVE_TRIANGLES)
			for q in PAINTED: if q[1] == paint: _sweep(b, pts, q[0], 0, q[0].size() - 1)
			b.generate_tangents(); var ribbon := MeshInstance3D.new(); ribbon.mesh = b.commit(); ribbon.material_override = Surface.mat("marble_plain", [Color(0.16, 0.5, 0.52), Color(0.95, 0.68, 0.25)][paint], {"own_space": true}); ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(ribbon)
	var foot := SurfaceTool.new(); foot.begin(Mesh.PRIMITIVE_TRIANGLES); var round_ := []
	for q in ring(28): round_.append([p, q[1], 0.0])
	_shade_foot(foot, round_, 0.95, 1.9); _lay(foot)
const COLUMN := [[1.0, 0.0], [1.0, 0.2], [0.95, 0.27], [0.86, 0.3], [0.9, 0.38], [0.86, 0.47], [0.72, 0.52], [0.7, 0.56], [0.62, 2.7], [0.7, 2.78], [0.74, 2.84], [0.92, 2.98], [0.98, 3.04], [0.98, 3.22], [0.93, 3.29], [0.84, 3.32], [0.0, 3.32]]
const LOTUS := [[1.0, 0.0], [1.0, 0.16], [0.95, 0.22], [0.84, 0.24], [0.8, 0.25], [0.77, 0.27], [0.75, 0.3], [0.74, 0.34], [0.6, 2.26], [0.66, 2.32], [0.66, 2.44], [0.61, 2.5], [0.63, 2.62], [0.74, 2.84], [0.94, 3.04], [1.02, 3.14], [1.0, 3.24], [0.9, 3.3], [0.0, 3.3]]   # a papyrus in flower, forty times its size
const PAINTED := [[[[0.76, 3.325], [0.6, 3.325]], 0], [[[0.54, 3.325], [0.47, 3.325]], 1], [[[0.67, 2.32], [0.685, 2.38], [0.67, 2.44]], 1], [[[0.625, 2.5], [0.645, 2.62], [0.755, 2.84], [0.855, 2.95]], 0], [[[0.768, 0.42], [0.758, 0.56]], 0], [[[0.755, 0.6], [0.752, 0.68]], 1]]

func _water() -> void:
	var left := []   # every pool is one round-cornered basin with a stone rim, level with the floor
	for r in map.rows: for c in map.cols: if map.at(c, r) == "~": left.append(Vector2i(c, r))
	while left:
		var open: Array[Vector2i] = [left.pop_back()]; var cells := []
		while open:
			var q: Vector2i = open.pop_back(); cells.append(q)
			for s in SIDES: if q + s[0] in left: left.erase(q + s[0]); open.append(q + s[0])
		var deep := SurfaceTool.new(); deep.begin(Mesh.PRIMITIVE_TRIANGLES); var rim := SurfaceTool.new(); rim.begin(Mesh.PRIMITIVE_TRIANGLES)
		for pts in outline(cells):
			var flat := PackedVector2Array()
			for q in pts: flat.append(q[0] + q[1] * (q[2] - 0.1))
			for i in Geometry2D.triangulate_polygon(flat): deep.set_normal(Vector3.UP); deep.set_uv(flat[i] / T); deep.add_vertex(Vector3(flat[i].x, 0.008, flat[i].y))
			_sweep(rim, pts, [[0.14, 0.004], [0.1, 0.014], [-0.1, 0.014], [-0.14, 0.004]], 0, 3)
		var mi := MeshInstance3D.new(); mi.mesh = deep.commit(); var m := Surface.water(Color(0.10, 0.26, 0.32, 0.94), Color(0.50, 0.78, 0.80, 0.95), Vector2(0.06, 0.03)).duplicate() as Material; m.render_priority = -9; mi.material_override = m; add_child(mi)   # under the darkness of Fog
		var e := MeshInstance3D.new(); rim.generate_tangents(); e.mesh = rim.commit(); e.material_override = Surface.mat("marble_plain", (look.wall_tint as Color) * 0.72); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(e)

func _ground() -> void:
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(160, 160); mi.mesh = q; mi.position.y = GROUND
	mi.material_override = Surface.mat(look.land, look.land_tint); add_child(mi)

func _stands() -> void:   # steps of stone round the arena, and those who came to watch
	var at: Array[Vector3] = []; var rng := RandomNumberGenerator.new(); rng.seed = 5
	var rx := map.cols * T * 0.5 + 2.2; var ry := map.rows * T * 0.5 + 2.2; var n := 40; var wide := 1.0
	for q in slab: wide = maxf(wide, Vector2(q.x / (rx - 1.5), q.y / (ry - 1.5)).length())   # the front row never sits on the floor itself
	rx *= wide; ry *= wide
	var stone := Surface.mat("marble_plain", look.land_tint)
	for tier in 4:
		var a := rx + tier * 1.7; var b := ry + tier * 1.7; var run := []; var was := 0.0
		for i in n + 1:
			var t0 := TAU * i / n; var near_ := sin(t0) > 0.35; var y := (0.2 + tier * 0.3) if near_ else 0.45 + tier * 0.75
			var gone: bool = i == n or i % 10 == 0 or (near_ and tier > 1)   # stairs; and low on the near side, so nothing hides the fight
			if run and (gone or y != was): _step(run, was, a, b, stone); run = []
			if gone: continue
			was = y; run.append(i)
			var p := Vector3(cos(t0) * a, y, sin(t0) * b); var p2 := Vector3(cos(t0 + TAU / n) * a, y, sin(t0 + TAU / n) * b)
			for k in 3: if rng.randf() < 0.75: at.append(p.lerp(p2, (k + 0.5) / 3.0 + rng.randf_range(-0.06, 0.06)) + Vector3(0, 0, rng.randf_range(-0.3, 0.3)))
	for t0: float in [PI + 0.075, TAU * 0.75 + 0.075, TAU + 0.075]: for by: float in [-0.055, 0.055]: _flag(Vector3(cos(t0 + by) * (rx - 0.6), GROUND, sin(t0 + by) * (ry - 0.6)))   # beside the stairs, never on the near side
	for t0: float in [PI + 0.075, TAU * 0.75 + 0.075, TAU + 0.075]: for by: float in [-0.13, 0.13]: _brazier(Vector3(cos(t0 + by) * (rx - 1.25), GROUND, sin(t0 + by) * (ry - 1.25)), stone)
	_air(rx, ry); Garnish.around(self, MapData.ALL[map.id].theme, slab, rx, ry, GROUND)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.instance_count = at.size(); mm.mesh = _person()
	for i in at.size():
		var c: Color = th.crowd[rng.randi() % 3].lightened(0.12).darkened(rng.randf() * 0.2 + (0.5 if Settings.calm else 0.0)); var tall := rng.randf_range(0.9, 1.12)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(at[i].x, at[i].z) + rng.randf_range(-0.25, 0.25)).scaled_local(Vector3(1.0, tall, 1.0)), at[i])); mm.set_instance_color(i, c); mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	crowd = MultiMeshInstance3D.new(); crowd.multimesh = mm; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sm.shader.code = CROWD; sm.set_shader_parameter("dim", 0.5 if Settings.calm else 1.0)
	crowd.material_override = sm; add_child(crowd)

const FIRE := {"olympus": Color(1.0, 0.62, 0.22), "xibalba": Color(1.0, 0.42, 0.16), "asphodel": Color(0.55, 0.85, 0.95), "kunlun": Color(1.0, 0.7, 0.35), "duat": Color(1.0, 0.72, 0.3), "yggdrasil": Color(1.0, 0.58, 0.22)}
const BOWL := [[0.34, 0.0], [0.34, 0.06], [0.2, 0.12], [0.13, 0.22], [0.13, 0.62], [0.2, 0.74], [0.46, 0.9], [0.56, 1.02], [0.56, 1.1], [0.48, 1.12], [0.4, 1.04], [0.0, 1.0]]
func _brazier(at: Vector3, stone: Material) -> void:   # a bowl of fire where the stairs come down
	var b := turned(BOWL, Color.WHITE); b.material_override = stone; b.position = at; b.scale = Vector3.ONE * 0.85; add_child(b); var c: Color = FIRE[MapData.ALL[map.id].theme]
	var f := Effect.fire(0.8); Effect.paint(f, c.darkened(0.2 if Settings.calm else 0.0)); f.position = at + Vector3(0, 1.1, 0); f.preprocess = 1.0; add_child(f)
## What hangs in the air of each arena: [picture, colour, size, how many, how long, which way, how it drifts]. Faint, sparse and high up, so that it is never taken for an ability.
const AIR := {
	"olympus": ["fx_glow", Color(1.0, 0.9, 0.6, 0.8), 0.42, 55, 9.0, Vector3(0.35, 0.12, 0.1), 0.0],
	"xibalba": ["fx_glow", Color(1.0, 0.48, 0.2, 1.0), 0.38, 70, 6.0, Vector3(0.15, 0.75, 0.0), 0.05],
	"asphodel": ["fx_glow", Color(0.72, 0.9, 1.0, 0.75), 0.55, 45, 10.0, Vector3(-0.3, 0.16, 0.1), 0.0],
	"kunlun": ["fx_petal", Color(0.95, 0.62, 0.68, 1.0), 0.5, 60, 11.0, Vector3(0.7, -0.42, 0.25), 0.0],
	"duat": ["fx_glow", Color(1.0, 0.8, 0.42, 0.9), 0.36, 60, 9.0, Vector3(0.5, 0.1, 0.0), 0.0],
	"yggdrasil": ["fx_glow", Color(0.95, 0.98, 1.0, 1.0), 0.26, 110, 9.0, Vector3(0.45, -0.5, 0.2), 0.0]}
func _air(rx: float, ry: float) -> void:
	var a: Array = AIR[MapData.ALL[map.id].theme]; var p := Effect._many(a[0], a[2], a[3], a[4], 0.6, 1.0); var c: Color = a[1]
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(rx, 1.4, ry); p.position = Vector3(0, 3.4 if a[5].y <= 0.3 else 1.2, 0); p.direction = a[5].normalized(); p.spread = 24.0
	p.initial_velocity_min = a[5].length() * 0.6; p.initial_velocity_max = a[5].length() * 1.3; p.gravity = Vector3(0, a[6], 0); p.preprocess = a[4]; p.angle_max = 360.0; p.angular_velocity_min = -50.0; p.angular_velocity_max = 50.0; p.scale_amount_min = 0.5; p.scale_amount_max = 1.2
	var g := Gradient.new(); g.set_color(0, Color(c, 0.0)); g.set_color(1, Color(c, 0.0)); g.add_point(0.2, c); g.add_point(0.75, c); p.color_ramp = g; add_child(p)

const CLOTH := "shader_type spatial; render_mode cull_disabled, specular_disabled; uniform vec4 col : source_color; uniform vec4 trim : source_color;
void vertex(){ float k = UV.y; VERTEX.z += sin(UV.y * 5.0 - TIME * 2.6 + MODEL_MATRIX[3].x) * 0.16 * k + sin(TIME * 0.9 + MODEL_MATRIX[3].z) * 0.2 * k * k; VERTEX.x += sin(UV.y * 3.0 - TIME * 1.7) * 0.05 * k; }
void fragment(){ vec2 q = vec2(abs(UV.x - 0.5) * 2.0, UV.y); float tip = q.y - 0.86 - 0.12 * q.x; if (tip > 0.0) discard; float e = max(step(0.8, q.x), step(-0.055, tip)); float d = length(vec2(q.x * 0.52, (q.y - 0.42) * 1.4)); e = max(e, step(abs(d - 0.24), 0.035)); e = max(e, step(d, 0.11)); ALBEDO = mix(col.rgb, trim.rgb, e); ROUGHNESS = 1.0; }"
func _flag(at: Vector3) -> void:   # a long pennant on a pole, moving in a little wind
	var o := Node3D.new(); o.position = at; add_child(o); var pole := Fx.rod(Vector3(0.16, 4.8, 0.16), Color(0.36, 0.25, 0.18), Vector3(0, 2.3, 0)); o.add_child(pole); o.add_child(Fx.ball(Vector3.ONE * 0.34, Color(0.95, 0.74, 0.3), Vector3(0, 4.75, 0), false))
	var bar := Fx.rod(Vector3(0.1, 1.3, 0.1), Color(0.36, 0.25, 0.18), Vector3(0, 4.35, 0.1)); bar.rotation.z = PI / 2; o.add_child(bar)
	var cloth := MeshInstance3D.new(); var q := PlaneMesh.new(); q.orientation = PlaneMesh.FACE_Z; q.size = Vector2(1.1, 3.0); q.subdivide_depth = 14; cloth.mesh = q; cloth.position = Vector3(0, 2.8, 0.16); o.add_child(cloth)
	var m := ShaderMaterial.new(); m.shader = Fx._shader("cloth", CLOTH); m.set_shader_parameter("col", th.flag); m.set_shader_parameter("trim", Color(0.95, 0.84, 0.6)); cloth.material_override = m

const STEP := [[-0.92, -1.2], [-0.92, -0.1], [-0.88, -0.03], [-0.8, 0.0], [0.8, 0.0], [0.88, -0.03], [0.92, -0.1], [0.92, -1.2]]   # a tier seen from its end: how far out from its middle, how high
func _step(run: Array, y: float, a: float, b: float, stone: Material) -> void:   # one curved tier between two stairs
	var mi := MeshInstance3D.new(); mi.mesh = tier(TAU * run[0] / 40.0 + 0.012, TAU * (run[-1] + 1) / 40.0 - 0.012, run.size() * 3, y, a, b); mi.material_override = stone; add_child(mi)
static func tier(from: float, to: float, cuts: int, y: float, a: float, b: float) -> ArrayMesh:   # a, b: how far out, across and deep
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var spot := func(i: int, j: int) -> Vector3:
		var t := lerpf(from, to, float(i) / cuts); var out_ := Vector2(cos(t) / a, sin(t) / b).normalized(); return Vector3(cos(t) * a + out_.x * STEP[j][0], y + STEP[j][1], sin(t) * b + out_.y * STEP[j][0])
	for i in cuts: for j in STEP.size() - 1:
		var v := [spot.call(i, j), spot.call(i + 1, j), spot.call(i + 1, j + 1), spot.call(i, j + 1)]
		for k in [0, 2, 1, 0, 3, 2]: st.set_smooth_group(0 if j in [1, 2, 4, 5] else j + 1); st.add_vertex(v[k])
	for e in [0, cuts]: for j in range(1, STEP.size() - 1):
		var v := [spot.call(e, 0), spot.call(e, j), spot.call(e, j + 1)]
		for k in ([0, 2, 1] if e == 0 else [0, 1, 2]): st.set_smooth_group(20); st.add_vertex(v[k])
	st.generate_normals(); return st.commit()

func _process(dt: float) -> void:
	_dim(dt)
	cheer = maxf(0.0, cheer - dt * 0.5)
	if crowd: (crowd.material_override as ShaderMaterial).set_shader_parameter("cheer", minf(1.0, cheer))

var sun_: DirectionalLight3D; var air: Environment; var dusk_t := 0.0
func dusk() -> void: if Settings.fine: dusk_t = 1.0   # an ultimate goes off: for a moment the daylight steps back, and what burns stands out
func _dim(dt: float) -> void:
	if dusk_t <= 0.0: return
	dusk_t = maxf(0.0, dusk_t - dt / 1.1); var k := 1.0 - 0.38 * smoothstep(0.0, 0.55, dusk_t) * smoothstep(1.0, 0.9, dusk_t)
	sun_.light_energy = th.power * k; air.ambient_light_energy = 0.62 * lerpf(1.0, k, 0.8)
func _light() -> void:
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-1.0, -0.55, 0); l.light_color = th.sun; l.light_energy = th.power; l.shadow_enabled = true; l.shadow_blur = 1.6; l.shadow_opacity = 0.8; l.directional_shadow_max_distance = 44.0; l.shadow_normal_bias = 4.0; l.shadow_bias = 0.06; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; add_child(l)
	var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = th.sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = th.amb; e.ambient_light_energy = 0.62
	sun_ = l; air = e
	w.environment = e; add_child(w)
