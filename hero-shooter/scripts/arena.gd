class_name Arena
extends Node3D
## Builds an arena from a Maps drawing: ground, walls, ramps, water, props, paths for the bots.
const T := 2.0                    # metres per letter
const WALL := 6.4                # how high walls stand, unless the map says otherwise
static var tall := WALL
const TEAM_COL := [Color(0.35, 0.62, 1.0), Color(1.0, 0.45, 0.35)]
const PIT := -16.0                 # how deep a chasm is drawn. Nobody gets to the bottom
const LEVEL := {"_": PIT, "1": 0.9, "2": 3.0, "3": 5.4, "4": 5.6, "5": 8.0, "b": 1.15, "B": 4.15, "~": -0.35, "#": WALL}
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
var room_at := {}                # cell -> which room it is part of, its side passage (s) included
var nav_map: RID
var region: RID
var links: Array[RID] = []         # the way up a spring, for the bots
var packs: Array = []             # ambrosia: {at, big, cd, node}
var flames: Array = []            # per point: {disc, fire, light}
var night := false
var info: Dictionary
var theme: Dictionary
var has_pits := false
var pull := 1.0                   # how hard the ground draws you
var h := {}                       # cell -> corner heights [nw, ne, se, sw]
static var tex_cache := {}

func build(m: Match, which: String) -> void:
	id = which; var t0 := Time.get_ticks_msec()
	match_ = m
	info = Maps.ALL[id]
	look = info.get("theme", "olympus"); theme = Maps.THEMES.get(info.get("theme", "olympus"))
	tall = info.get("wall", WALL); g = Maps.grid(id); pull = info.get("pull", 1.0)
	rows = g.size(); cols = g[0].size(); has_pits = g.any(func(l): return "_" in l)
	for r in rows:
		for c in cols: h[Vector2i(c, r)] = _corners(c, r)
	_scan()
	if info.mode == "siege": points.sort_custom(func(a, b): return a.distance_to(room_mid[2]) < b.distance_to(room_mid[2])); first = 0   # the altar nearest the attackers' first room falls first
	_mesh()
	_props()
	_light()
	if not Fx.off: _beyond()
	if not Fx.off and info.get("smooth", false): _gather()
	if OS.has_environment("AGON_SHOT"): print("built %s in %d ms" % [id, Time.get_ticks_msec() - t0])

const MANY := 6000                 # corners. A finer piece stays by itself, for the engine draws it coarser from afar
const STILL := ["roots", "vine", "bigleaf", "serpent_head", "sunstone", "skullrack", "skull", "stela", "spire", "crystal", "torch", "runestone", "obelisk", "moonroof", "lantern", "lotus_pad", "lotus_blue", "lotus_white", "basin", "maya_pyramid", "far_pyramid", "far_temple", "pavilion"]   # models that never move
static var coarse := {}
func _coarse(mesh: Mesh, i: int, slack: float) -> Array:   # merged pieces lose the engine's own coarser versions, so one is picked here: at most this far from the true shape
	var key := [mesh, i, snappedf(log(slack), 0.5)]
	if not coarse.has(key):
		coarse[key] = [mesh, i]; var raw := RenderingServer.mesh_get_surface(mesh.get_rid(), i); var pick := PackedByteArray()
		for l in raw.get("lods", []): if l.edge_length <= slack: pick = l.index_data
		if not pick.is_empty():
			var arr := mesh.surface_get_arrays(i); var wide: bool = raw.vertex_count > 65535; var idx := PackedInt32Array(); idx.resize(pick.size() / (4 if wide else 2))
			for k in idx.size(): idx[k] = pick.decode_u32(k * 4) if wide else pick.decode_u16(k * 2)
			arr[Mesh.ARRAY_INDEX] = idx; var made := ArrayMesh.new(); made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); coarse[key] = [made, 0]
	return coarse[key]
func _gather() -> void:   # hundreds of single stones, beams and models become a few pieces, each no larger than its lamps can light
	var piles := {}; var keep := {}; var gone := []
	for x in gates: for q in x.sheets: keep[q] = true
	var add := func(mesh: Mesh, i: int, m: Material, shadow: int, tr: Transform3D, room := 18.0):   # what shines by itself needs no lamps, so it can lie in wider pieces
		var key: Variant = m
		if m is StandardMaterial3D and m.normal_texture == null: key = [m.albedo_color, m.emission_enabled, m.emission, m.emission_energy_multiplier, m.shading_mode, m.transparency, m.albedo_texture, m.vertex_color_use_as_albedo]
		var pile := [key, shadow, Vector2i(floori(tr.origin.x / room), floori(tr.origin.z / room)), mesh.surface_get_format(i) if mesh is ArrayMesh else 0]
		if not piles.has(pile): piles[pile] = [m]
		piles[pile].append([mesh, i, tr])
	for n in get_children():
		if n is MeshInstance3D:
			if keep.has(n) or n.get_child_count() or n.material_override == null or n.mesh.get_surface_count() != 1: continue
			add.call(n.mesh, 0, n.material_override, n.cast_shadow, n.transform, 60.0 if n.is_in_group("wide") else 18.0); gone.append(n)
		elif n.is_in_group("still") or n.scene_file_path.get_file().get_basename() in STILL:
			for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				if not x.mesh is ArrayMesh or not x.is_visible_in_tree() or range(x.mesh.get_surface_count()).any(func(i): return x.mesh.surface_get_array_index_len(i) > MANY or x.get_active_material(i) == null): continue
				for i in x.mesh.get_surface_count():
					var tr_ := global_transform.affine_inverse() * x.global_transform; var thin := _coarse(x.mesh, i, 0.014 / tr_.basis.get_scale().x)
					add.call(thin[0], thin[1], x.get_active_material(i), x.cast_shadow, tr_)
				x.mesh = null
	for pile in piles:
		var st := SurfaceTool.new(); var list: Array = piles[pile]
		for q in list.slice(1): st.append_from(q[0], q[1], q[2])
		var one := MeshInstance3D.new(); one.mesh = st.commit(); one.material_override = list[0]; one.cast_shadow = pile[1]; add_child(one)
	for n in gone: n.queue_free()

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
	if ch == "#": return _top(c, r)
	return LEVEL.get(ch, _dais(c, r))
const TIER := 3.4                  # each step of a stepped wall
const ROOF := 17.0                 # the walls of a roofed hall
var deep := {}                    # cell -> how far inside a wall it lies
func _top(c: int, r: int) -> float:   # on the grand maps walls climb in steps the thicker they are, like the sides of a pyramid
	if not info.get("smooth", false): return tall
	if _hall(c, r, 3): return ROOF
	if _alone(c, r): return tall
	return tall + TIER * (_deep(c, r) - 1)
func _alone(c: int, r: int) -> bool: return look != "jungle" and _isle(c, r) != Rect2i()   # carries a small building on its roof instead of steps
var isles := {}                   # cell -> the size of the block it belongs to, if that stands free of the outer wall and is a plain square or oblong
func _isle(c: int, r: int) -> Rect2i:
	var from := Vector2i(c, r)
	if isles.has(from): return isles[from]
	var todo := [from]; var all := {}; var lo := from; var hi := from
	while todo:
		var x: Vector2i = todo.pop_back()
		if all.has(x) or x.x < 0 or x.y < 0 or x.x >= cols or x.y >= rows or at(x.x, x.y) != "#": continue
		all[x] = true; lo = lo.min(x); hi = hi.max(x)
		for d: Vector2i in DIR.values(): todo.append(x + d)
	var box := Rect2i(lo, hi - lo + Vector2i.ONE); var fits: bool = all.size() == box.get_area() and mini(box.size.x, box.size.y) >= 3 and lo.x > 0 and lo.y > 0 and hi.x < cols - 1 and hi.y < rows - 1
	for x in all: isles[x] = box if fits else Rect2i()
	return isles.get(from, Rect2i())

const CROWNS := {"xibalba": ["maya_pyramid", 14.75, 14.75], "egypt": ["far_pyramid", 17.6, 17.6], "moon": ["pavilion", 12.0, 12.0], "norse": ["runestone", 3.4, 2.6]}   # what stands on the free blocks, and how wide and deep it is
const CLOTH := "shader_type spatial; render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform vec4 base : source_color; uniform vec4 mark : source_color; uniform int kind = 0;
void vertex(){ float t = TIME * 1.1 + VERTEX.x * 0.7 + VERTEX.z * 0.7; VERTEX += NORMAL * (sin(t + UV.y * 4.0) * 0.5 + 0.5) * 0.16 * UV.y; }
float ring(vec2 p, float r, float w){ return abs(length(p) - r) - w; }
float bar(vec2 p, vec2 h){ vec2 d = abs(p) - h; return max(d.x, d.y); }
float tri(vec2 p, float r){ return max(max(p.y, -p.y * 0.5 + p.x * 0.866), -p.y * 0.5 - p.x * 0.866) - r; }
float seg(vec2 p, vec2 a, vec2 b){ vec2 u = p - a, v = b - a; return length(u - v * clamp(dot(u, v) / dot(v, v), 0.0, 1.0)) - 0.032; }
float sign_(vec2 p){
	float a = atan(p.x, p.y);
	if (kind == 0) { float leaf = abs(length(p) - 0.36 - 0.03 * sin(a * 22.0)) - 0.035 - 0.022 * cos(a * 11.0); if (p.y > 0.3 && abs(p.x) < 0.09) leaf = 1.0;   // laurel round a thunderbolt
		return min(leaf, min(seg(p, vec2(0.08, 0.25), vec2(-0.09, -0.01)), min(seg(p, vec2(-0.09, -0.01), vec2(0.09, 0.02)), seg(p, vec2(0.09, 0.02), vec2(-0.07, -0.25))))); }
	if (kind == 1) { vec2 q = floor(abs(p) * 11.0 + 0.5) / 11.0; float d = q.x + q.y; return max(min(abs(d - 0.40) - 0.05, d - 0.20), -(d - 0.08)); }   // stepped diamonds
	if (kind == 2) { float k = abs(cos(a * 3.0)); return max(length(p) - 0.14 - 0.26 * k, -(length(p) - 0.075)); }   // asphodel
	if (kind == 3) { vec2 e = (p - vec2(0.0, 0.2)) * vec2(1.25, 1.0); return min(ring(e, 0.17, 0.045), min(bar(p + vec2(0.0, 0.19), vec2(0.05, 0.23)), bar(p + vec2(0.0, 0.045), vec2(0.25, 0.05)))); }   // ankh
	if (kind == 4) return min(max(length(p) - 0.36, -(length(p - vec2(0.13, 0.06)) - 0.30)), length(p - vec2(0.15, 0.05)) - 0.07);   // the moon and its pearl
	float d = 1.0; for (int i = 0; i < 3; i++) { vec2 q = p - 0.15 * vec2(sin(float(i) * 2.0944), cos(float(i) * 2.0944)); d = min(d, abs(tri(q, 0.12)) - 0.022); } return d; }   // three knotted triangles
void fragment(){
	vec2 u = UV; float cut = kind == 0 || kind == 5 ? 1.0 - abs(u.x - 0.5) * 0.22 : kind == 4 ? 1.0 : 0.985; if (kind == 0) cut = 0.89 + abs(u.x - 0.5) * 0.22; if (u.y > cut) discard;
	float side = min(u.x, 1.0 - u.x); float a = smoothstep(0.045, 0.05, side) * (1.0 - smoothstep(0.075, 0.08, side));
	a = max(a, smoothstep(0.03, 0.033, u.y) * (1.0 - smoothstep(0.048, 0.051, u.y)));
	float low = cut - u.y; a = max(a, smoothstep(0.03, 0.033, low) * (1.0 - smoothstep(0.048, 0.051, low)));
	float d = sign_(vec2(u.x - 0.5, (0.40 - u.y) * 2.3)); float e = fwidth(d) + 0.004; a = max(a, 1.0 - smoothstep(-e, e, d));
	if (low < 0.16 && low > 0.07 && side > 0.1) a = max(a, step(0.5, fract(floor(u.x * 16.0) * 0.5)) * step(0.5, fract(low * 22.0)));
	float weave = 0.94 + 0.06 * sin(u.x * 260.0) * sin(u.y * 600.0); float fold = 0.88 + 0.12 * sin(u.x * 13.0 + u.y * 2.0 + TIME * 0.5);
	ALBEDO = mix(base.rgb, mark.rgb, a) * weave * fold; ROUGHNESS = 1.0; }"
const HANGS := {   # each place's cloth, its figures, which sign it bears, and who is carved into its walls. Never plain blue or red: those are the two sides
	"olympus": [Color(0.42, 0.24, 0.40), Color(0.86, 0.72, 0.42), 0, ["atalanta", "achilles", "hyacinthus", "persephone"]],
	"xibalba": [Color(0.10, 0.36, 0.30), Color(0.88, 0.74, 0.44), 1, ["ah_puch", "hun_batz", "camazotz", "quetzalcoatl"]],
	"jungle": [Color(0.12, 0.32, 0.29), Color(0.80, 0.70, 0.46), 1, ["ah_puch", "hun_batz", "camazotz", "quetzalcoatl"]],
	"asphodel": [Color(0.34, 0.31, 0.42), Color(0.80, 0.80, 0.84), 2, ["hades", "persephone", "charon", "medusa"]],
	"egypt": [Color(0.16, 0.42, 0.38), Color(0.92, 0.76, 0.40), 3, ["horus", "khepri", "set", "ra"]],
	"moon": [Color(0.80, 0.78, 0.70), Color(0.34, 0.26, 0.46), 4, ["chang_e", "hou_yi", "ne_zha", "sun_wukong"]],
	"norse": [Color(0.30, 0.36, 0.26), Color(0.86, 0.80, 0.62), 5, ["thor", "freya", "loki", "heimdall"]]}
var hung := []                     # where cloth and carvings already are
func _hangings() -> void:   # long bare walls carry cloth and carved gods, above the height of heads
	var how: Array = HANGS[look]; var cloth := ShaderMaterial.new(); cloth.shader = Fx._shader("cloth", CLOTH)
	cloth.set_shader_parameter("base", how[0]); cloth.set_shader_parameter("mark", how[1]); cloth.set_shader_parameter("kind", how[2])
	var n := 0; var carved := 0
	for d: Vector2i in DIR.values():
		var along := Vector2i(absi(d.y), absi(d.x))
		var open_ := func(x: Vector2i) -> bool:
			return at(x.x, x.y) == "#" and not at(x.x + d.x, x.y + d.y) in ["#", "S", "s"] and flat(x.x + d.x, x.y + d.y) < 1.0 and not DIR.has(at(x.x + d.x, x.y + d.y)) and not range(4).any(func(i): return covered.has([x, i]))
		for r in rows: for c in cols:
			var x := Vector2i(c, r)
			if not open_.call(x) or open_.call(x - along): continue
			var long := 0
			while open_.call(x + along * long): long += 1
			if long < 3: continue
			var many := maxi(1, long / 7)
			for i in many:
				var on := pos(c, r) + Vector3(along.x, 0, along.y) * T * ((i + 0.5) * long / many - 0.5) + Vector3(d.x, 0, d.y) * (T * 0.5 + 0.02)
				if hung.any(func(q): return q.distance_to(on) < 7.0): continue
				hung.append(on); n += 1
				var high := minf(_top(c, r), 11.0); var turn := yaw_to(Vector3.ZERO, Vector3(d.x, 0, d.y))
				var b := Basis(Vector3.UP, turn)
				if look == "jungle" and n % 4 == 1 and long >= 4: _put("sunstone", on - b.z * 0.12 + Vector3.UP * (high * 0.5 + 0.9), turn, minf(high * 0.17, 1.6))
				elif look == "jungle" and n % 4 == 3 and long >= 4: _put("skullrack", on - b.z * 0.2 + Vector3.UP * 3.2, turn, 1.25)
				elif n % 3 == 0 and long >= 4 and carved < 10 and high >= 7.0 and not room_at.has(x + d): _relief(on, high, turn, how[3][carved % how[3].size()]); carved += 1
				else: _banner(on, high, turn, cloth)
func _banner(on: Vector3, high: float, turn: float, cloth: Material) -> void:
	var k := (high - 1.5) / 5.5; var size := Vector2(1.75, 4.1) * k; var out := Basis(Vector3.UP, turn) * Vector3.FORWARD; var top := high - 1.5
	var q := PlaneMesh.new(); q.size = size; q.orientation = PlaneMesh.FACE_Z; q.subdivide_depth = 9; var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = cloth
	mi.basis = Basis(Vector3.UP, turn + PI); mi.position = on + out * 0.14 + Vector3.UP * (top - size.y * 0.5); add_child(mi)
	var rod := _box(Vector3(size.x + 0.5, 0.13, 0.13), "gate_marble", on + out * 0.14 + Vector3.UP * top, Color(0.5, 0.34, 0.2)); rod.basis = Basis(Vector3.UP, turn)
const HEWN := "shader_type spatial; render_mode diffuse_lambert, specular_disabled;
uniform vec3 tint : source_color; uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap; uniform sampler2D folds : hint_normal, repeat_enable, filter_linear_mipmap; uniform float much = 1.0; uniform float fine = 0.3; varying vec3 wn; varying vec3 wp;
void vertex(){ wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){ vec3 n = normalize(wn); vec3 w = abs(n); w /= w.x + w.y + w.z; vec3 g = texture(grain, wp.zy * fine).rgb * w.x + texture(grain, wp.xz * fine).rgb * w.y + texture(grain, wp.xy * fine).rgb * w.z;
 float up = n.y * 0.62 + dot(n, normalize(vec3(0.7, 0.0, 0.5))) * 0.38; float form = mix(0.62, 1.55, smoothstep(-0.8, 0.8, up)); float edge = 1.0 - pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * 0.45;   // light from above is worked into the stone, so it keeps its shape in the shade
 ALBEDO = tint * g * form * edge; NORMAL_MAP = texture(folds, UV).rgb; NORMAL_MAP_DEPTH = much; ROUGHNESS = 0.95; }"
static func hewn(c: Color, fine := 0.3) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Fx._shader("hewn", HEWN); m.set_shader_parameter("tint", c); m.set_shader_parameter("grain", load("res://art/surfaces/marble_plain.png")); m.set_shader_parameter("fine", fine); return m
var carvings := {}
var niches: Array = []   # where the stone gods stand, and which way they look
func _relief(on: Vector3, high: float, turn: float, who: String, indoors := false) -> void:   # a god of stone in an arched niche, above the height of heads
	var tint: Color = theme.get("tint", Color.WHITE) * 0.9; var b := Basis(Vector3.UP, turn); var out := b * Vector3.FORWARD; var foot := clampf(high * 0.3, 1.6, 2.5) if not indoors else 0.95; var tall_ := minf(high - foot - 1.75, 5.2) if not indoors else 2.55; var wide := tall_ * 0.62
	var r := wide * 0.5; var straight := tall_ - r; var mid := on + Vector3.UP * (foot + straight * 0.5)
	var slab := _box(Vector3(wide, straight, 0.10), "gate_marble", mid + out * 0.02, tint * 0.55); slab.basis = b
	var round_ := CylinderMesh.new(); round_.top_radius = r; round_.bottom_radius = r; round_.height = 0.10; round_.radial_segments = 32; round_.rings = 0
	var lunette := MeshInstance3D.new(); lunette.mesh = round_; lunette.material_override = slab.material_override if slab.material_override else slab.mesh.surface_get_material(0); lunette.basis = b * Basis(Vector3.RIGHT, PI * 0.5); lunette.position = mid + out * 0.018 + Vector3.UP * straight * 0.5; add_child(lunette)
	for s in [-1, 1]:
		var post := _box(Vector3(0.30, straight, 0.30), "gate_marble", mid + out * 0.10 + b.x * s * (r + 0.12), tint); post.basis = b
		var cap := _box(Vector3(0.46, 0.20, 0.42), "gate_marble", mid + out * 0.12 + b.x * s * (r + 0.12) + Vector3.UP * (straight * 0.5), tint); cap.basis = b
	for i in 9:   # the stones of the arch, the middle one a little prouder
		var a := PI * (i + 0.5) / 9.0; var proud := i == 4; var v := b.x * cos(a) + Vector3.UP * sin(a)
		var stone_ := _box(Vector3(0.34 if not proud else 0.46, (r + 0.24) * PI / 9.0 * 0.97, 0.30 if not proud else 0.42), "gate_marble", mid + Vector3.UP * straight * 0.5 + out * (0.10 if not proud else 0.14) + v * (r + 0.13), tint * (1.0 if i % 2 == 0 else 0.93)); stone_.basis = Basis(v, out.cross(v), out)
	for step_ in 2: var ledge := _box(Vector3(wide * (1.18 - 0.26 * step_) + 0.5, 0.24, 1.15 - 0.4 * step_), "gate_marble", on + Vector3.UP * (foot - 0.12 - 0.24 * step_) + out * (0.55 - 0.2 * step_), tint); ledge.basis = b
	if not carvings.has(who):
		var m := Art.model(who); add_child(m); var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
		if ap and ap.has_animation("loop_idle"): ap.play("loop_idle"); ap.seek(0.4, true); ap.stop(true)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var box := AABB(); var first_ := true
		for x: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			if not x.visible or x.mesh == null: continue
			var tr := m.global_transform.affine_inverse() * x.global_transform
			for i in x.mesh.get_surface_count(): st.append_from(x.mesh, i, tr)
			var bb := tr * x.mesh.get_aabb(); box = bb if first_ else box.merge(bb); first_ = false
		m.queue_free(); carvings[who] = [st.commit(), box]
	var bb_: AABB = carvings[who][1]; var k := minf((tall_ - 0.35) / bb_.size.y, (wide + 0.1) / bb_.size.x); var mi := MeshInstance3D.new(); mi.mesh = carvings[who][0]
	mi.material_override = hewn(Color(1.0, 0.98, 0.93) * tint, 0.5)
	mi.basis = b * Basis.from_scale(Vector3(k, k, k * 0.8)); mi.position = on + Vector3.UP * (foot - bb_.position.y * k) + out * 0.5 - b.x * bb_.get_center().x * k; add_child(mi); niches.append([mi.position, out])
func _crowns() -> void:
	var done := {}; var what: Array = CROWNS.get(look, ["far_temple", 18.75, 11.5])
	for r in rows: for c in cols:
		if at(c, r) != "#" or not _alone(c, r) or done.has(_isle(c, r)): continue
		var b := _isle(c, r); done[b] = true; var w := b.size.x * T - 0.8; var l := b.size.y * T - 0.8; var along := w >= l
		_put(what[0], pos(b.position.x + (b.size.x - 1) * 0.5, b.position.y + (b.size.y - 1) * 0.5, tall), 0.0 if along else PI * 0.5, minf(maxf(w, l) / what[1], minf(w, l) / what[2]))
func _deep(c: int, r: int) -> int:
	var x := Vector2i(c, r)
	if not deep.has(x):
		var n := 4
		for y in range(-3, 4): for z in range(-3, 4):
			if at(c + z, r + y) != "#": n = mini(n, maxi(absi(y), absi(z)))
		deep[x] = n
	return deep[x]
func _kin(c: int, r: int) -> String:   # the letter, and for a stepped wall which step
	var ch := at(c, r); return ch if ch != "#" or _hall(c, r, 3) or _alone(c, r) else ["#", "#", "II", "III", "IIII"][_deep(c, r)]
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
	if lo < -5.0 or at(a.x - d.x, a.y - d.y) == "#": lo = 0.0   # beside a chasm or a wall it still starts on the ground
	if at(b.x + d.x, b.y + d.y) == "B": hi = LEVEL["2"]   # not on top of the cover up there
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
			if not at(c.x, c.y) in ["2", "3", "4", "5"]: continue
			var p := pos(c.x, c.y, flat(c.x, c.y))
			var r := Vector2(p.x - points[i].x, p.z - points[i].z).length()
			if r > 5.0 and r < 24.0 and match_.sees(p + Vector3.UP * 1.7, points[i] + Vector3.UP * 1.6): perches[i].append(p)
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
					seen[x] = true; room.append(pos(x.x, x.y)); room_at[x] = spawns.size()
					for d in DIR.values(): todo.append(x + d)
				spawns.append(room)
				var on: Array = room_at.keys().filter(func(x): return room_at[x] == spawns.size() - 1)
				while on:   # the passage to its second door
					var x: Vector2i = on.pop_back()
					for d: Vector2i in DIR.values(): if at(x.x + d.x, x.y + d.y) == "s" and not room_at.has(x + d): room_at[x + d] = spawns.size() - 1; on.append(x + d)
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

func spawn_point(team: int, i: int, point: int) -> Vector3:   # a team stands in its great doorway, each with an opening before them
	var k := room_for(team, point); var run: Array = _front(k)[0]; var ways := run.filter(func(e): return e[2]); var n := ways.size(); var j := i % 5
	var back := 1.5
	if n >= 5: j = roundi([2, 1, 3, 0, 4][j] * (n - 1) / 4.0)
	elif j >= n: back = 2.5; j -= n   # a narrow door: the rest wait in a second row
	var d := Vector3(run[0][1].x, 0, run[0][1].y); var at_: Vector3 = ways[mini(j, n - 1)][0]
	while back > 0.5 and not in_room(at_ - d * T * back, k): back -= 0.5
	return Vector3(at_.x, 0.0, at_.z) - d * T * back + Vector3.UP * (room_mid[k].y + 0.05)

func facing(p: Vector3, point: int) -> float:   # which way to look on coming back: out of the door, to where the view is longest, leaning towards the altar
	var k: int = room_at.get(cell(p), -1); var altar := yaw_to(p, points[point])
	if k < 0 or _front(k).is_empty(): return altar
	var run: Array = _front(k)[0]; var posts := {}; var d: Vector2i = run[0][1]; var ahead := atan2(-d.x, -d.y)
	for e in run: if not e[2]: for u in [-0.3, 0.3]: posts[cell(e[0] + Vector3(d.x, 0, d.y) * u)] = true
	var best := ahead; var most := -INF
	for i in range(-11, 12):
		var a := ahead + i * 0.09; var sum := 0.0
		for q in [-3, -2, -1, 0, 1, 2, 3]:
			var way := Vector3(-sin(a + q * 0.13), 0, -cos(a + q * 0.13)); var far := 1.0
			while far < 40.0:
				var c := cell(p + way * far)
				if posts.has(c) and far < 8.0 or not room_at.has(c) and (at(c.x, c.y) == "#" or flat(c.x, c.y) > 1.9): break
				far += 1.0
			sum += far * (4 - absi(q)) / 16.0
		sum += cos(a - altar) * 6.0 - absf(i) * 0.7
		if sum > most: most = sum; best = a
	return best

static func yaw_to(a: Vector3, b: Vector3) -> float:
	var v := b - a
	return atan2(-v.x, -v.z)

func in_room(p: Vector3, k: int) -> bool:
	var c := cell(p)
	return room_at.get(c, -1) == k

func in_any_room(c: int, r: int) -> bool: return room_at.has(Vector2i(c, r))
func _front_near(p: Vector3) -> bool:   # beside a doorway, where everyone must be seen
	if fronts.is_empty(): for k in spawns.size(): for run in _front(k): fronts.append_array(run)
	return fronts.any(func(f): return f[0].distance_to(p) < 3.0)
var fronts := []
func in_spawn(p: Vector3, team: int) -> bool: return in_room(p, room_for(team, match_.point))

func guard_spawns(f: Fighter, dt: float) -> void:
	if not gates.is_empty(): _through(f)
	if match_.state == Match.READY and match_.mode == "siege" and f.team != match_.attack: return   # defenders may take up their places
	if match_.state == Match.READY:   # the gates are shut: stay in the room
		var c := cell(f.global_position)
		if not room_at.has(c):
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

func pit(p: Vector3) -> bool:   # nothing underfoot here
	var c := cell(p)
	return at(c.x, c.y) == "_"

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
	if Art.mine("tiles", n):   # a tile the player drew is laid as it was drawn, two metres to a tile
		var t := StandardMaterial3D.new(); t.albedo_texture = calm(n) if Settings.calm else tex(n); t.albedo_color = tint; t.uv1_triplanar = true; t.uv1_world_triplanar = true; t.uv1_scale = Vector3.ONE * 0.5; t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS; return t
	var to: String = PAINT.get(n, "marble_wall" if n.begins_with("zeus_wall_side") else n); var more := {}
	if look == "egypt": to = {"gate_marble": "sandstone_wall", "room_prison_fill": "sandstone_floor", "gate_column": "sandstone_plain"}.get(n, to)
	var indoors := tint == HALL
	if look == "jungle":   # old limestone under moss
		if n.begins_with("rock_side") or n == "bedrock_side": to = "sandstone_wall"; tint *= Color(0.80, 0.90, 0.92)
		elif n == "room_prison_fill": to = "flagstone_mossy"; tint *= Color(1.0, 1.0, 0.92)
		elif n in ["bedrock_top", "rock_top_3"]: to = "flagstone_mossy"
	if to.ends_with("_wall"): more = {"low_reach": 3.5, "band": {"egypt": "band_lotus", "xibalba": "band_maya", "jungle": "band_maya", "norse": "band_norse", "moon": "band_cloud"}.get(look, "band_greek"), "band_top": tall - 0.5, "band_tall": 0.9, "band_tint": Surface.mean(to).lightened(0.15)}
	elif to.ends_with("_floor") or to in ["flagstone", "flagstone_mossy", "earth", "grass", "planks"]: more = {"quiet": 0.35 if Settings.calm else 0.0, "depth": 0.8}; tint = Color(tint.r * 0.84, tint.g * 0.84, tint.b * 0.86, tint.a)   # floors stay behind the fighters
	if look == "jungle" and (to.ends_with("_wall") or to in ["flagstone_mossy", "earth"]) and not indoors: more.moss = 1.0; more.moss_top = tall
	return Surface.mat(to, tint, more)

func quarter(c: int, r: int) -> int:   # which corner of the map, for its look: 0 grove, 1 forge, 2 ball court, 3 sea shrine, -1 middle
	var p := pos(c, r)
	if info.has("theme") or maxf(absf(p.x), absf(p.z)) < 20.0: return -1
	if p.x < 0 and p.z < 0: return 0
	if p.z < 0: return 1
	return 2 if p.x > 0 else 3

func ward(c: int, r: int) -> int:   # which altar's ground this is, in the order altars are read
	var p := pos(c, r)
	if maxf(absf(p.x), absf(p.z)) < 16.0: return 2
	return (0 if p.x < 0 else 1) + (0 if p.z < 0 else 3)

func point_name(i: int) -> String: return info.names[i] if info.has("names") else "The altar"

func _edging(c: int, r: int) -> bool:   # a border of the second stone runs along the walls and round the altars, as a mason would lay it
	if info.get("smooth", false): return false
	for o in [[1, 0], [-1, 0], [0, 1], [0, -1]]: if at(c + o[0], r + o[1]) in ["#", "p", "1", "A"]: return true
	return false

func _hall(c: int, r: int, out := 0) -> bool:   # inside the great house, if this map has one
	if not info.has("hall"): return false
	var k: Array = info.hall; return c >= k[0] - out and c <= k[2] + out and r >= k[1] - out and r <= k[3] + out

var blocks := {}
func _block(c: int, r: int) -> int:   # everything built in one piece is of one stone
	var from := Vector2i(c, r)
	if not blocks.has(from):
		var n := blocks.size() + 1 if blocks else 0; var todo := [from]; var k := 0 if n == 0 else (c * 7 + r * 3) % 7
		while todo:
			var x: Vector2i = todo.pop_back()
			if blocks.has(x) or x.x < 0 or x.y < 0 or x.x >= cols or x.y >= rows or at(x.x, x.y) != "#": continue
			blocks[x] = k
			for d: Vector2i in DIR.values(): todo.append(x + d)
	return blocks.get(from, 0)   # past the edge of the map

func _early(c: int) -> bool: return info.has("flows") and c < info.flows[0][0]   # on the side of the map where the first river runs

func _deck(d: Array, solid: PackedVector3Array, walk: PackedVector3Array) -> void:   # a bridge with a way beneath it
	var up: float = LEVEL["4"]; var a := pos(d[0], d[1], up); var b := pos(d[2], d[3], up); var along := (b - a).normalized(); var side := along.cross(Vector3.UP) * float(d[4]) * 0.5; var down := Vector3.DOWN * 0.5
	var q := [a - side, a + side, b + side, b - side]
	for f in [[q[0], q[1], q[2], q[3]], [q[3] + down, q[2] + down, q[1] + down, q[0] + down], [q[1], q[1] + down, q[2] + down, q[2]], [q[3], q[3] + down, q[0] + down, q[0]]]:
		var turned: bool = (f[2] - f[0]).cross(f[1] - f[0]).y < -0.01 and f[0].y == up
		for i in ([0, 2, 1, 0, 3, 2] if turned else [0, 1, 2, 0, 2, 3]): solid.append(f[i]); walk.append(f[i])
	if Fx.off: return
	var far := a.distance_to(b); var on := Node3D.new(); add_child(on); on.position = (a + b) * 0.5; on.rotation.y = atan2(along.x, along.z)
	var trim := TRIM; var wide: float = d[4]; var n := int(far / 1.6)
	for i in n: _box(Vector3(wide - 0.5, 0.3, far / n - 0.05), "planks", Vector3(0, -0.15, (i + 0.5) * far / n - far * 0.5), Color(0.85, 0.72, 0.66) * (0.94 + 0.06 * (i % 3)), on)
	for s in [-1, 1]:
		_box(Vector3(0.42, 0.62, far), "gate_marble", Vector3(s * (wide * 0.5 - 0.2), -0.24, 0), trim, on)   # a beam along each side, and jade under it so the edge reads from below
		on.add_child(Fx.block(Vector3(0.1, 0.1, far), JADE, Vector3(s * (wide * 0.5 + 0.03), -0.5, 0), true))
	for i in 5: _box(Vector3(wide + 0.5, 0.34, 0.5), "gate_marble", Vector3(0, -0.46, (i + 0.5) * far / 5.0 - far * 0.5), trim.darkened(0.2), on)

func _screen(d: Array, body: StaticBody3D, walk: PackedVector3Array) -> void:   # a wall from floor to roof with doors and windows in it, at any slant
	var a := pos(d[0], d[1]); var b := pos(d[2], d[3]); var far := a.distance_to(b); var along := (b - a) / far; var turned := Basis(along, Vector3.UP, along.cross(Vector3.UP))
	var cuts := [0.0, far]
	for o in d[5]: cuts.append_array([clampf(o[0], 0, far), clampf(o[1], 0, far)])
	cuts.sort()
	for i in cuts.size() - 1:
		var x0: float = cuts[i]; var x1: float = cuts[i + 1]
		if x1 - x0 < 0.05: continue
		var ys := [0.0, ROOF]
		for o in d[5]: if o[0] <= x0 + 0.01 and o[1] >= x1 - 0.01: ys.append_array([o[2], o[3]])
		ys.sort()
		for j in range(0, ys.size() - 1, 2):   # what stands is below, between and above the openings
			var y0: float = ys[j]; var y1: float = ys[j + 1]
			if y1 - y0 < 0.05: continue
			var size := Vector3(x1 - x0, y1 - y0, d[4]); var mid := a + along * (x0 + x1) * 0.5 + Vector3.UP * (y0 + y1) * 0.5
			var bx := BoxShape3D.new(); bx.size = size; var cs := CollisionShape3D.new(); cs.shape = bx; cs.transform = Transform3D(turned, mid); body.add_child(cs)
			if y0 < 0.1:
				for s in [-0.5, 0.5]:
					var p: Array = [Vector3(-0.5, -0.5, s), Vector3(0.5, -0.5, s), Vector3(0.5, 0.5, s), Vector3(-0.5, 0.5, s)].map(func(v): return mid + turned * (v * size))
					for k in [0, 1, 2, 0, 2, 3]: walk.append(p[k])
				for s in [-0.5, 0.5]:
					var p: Array = [Vector3(s, -0.5, -0.5), Vector3(s, -0.5, 0.5), Vector3(s, 0.5, 0.5), Vector3(s, 0.5, -0.5)].map(func(v): return mid + turned * (v * size))
					for k in [0, 1, 2, 0, 2, 3]: walk.append(p[k])
			if Fx.off: continue
			var mi := _box(size, "rock_side_4", mid, HALL); mi.basis = turned
	if Fx.off: return
	for o in d[5]:   # a heavy frame round each opening, lit from inside the stone
		if o[0] < 0.0: continue
		var w: float = o[1] - o[0]; var tall_: float = o[3] - o[2]; var c: Vector3 = a + along * (o[0] + o[1]) * 0.5; var trim := TRIM
		for s in [-1, 1]:
			var post := _box(Vector3(0.7, tall_ + 0.7, d[4] + 0.7), "gate_marble", c + along * s * (w * 0.5 + 0.3) + Vector3.UP * (o[2] + tall_ * 0.5 + 0.35), trim); post.basis = turned
			var strip := Fx.block(Vector3(w + 0.4, 0.12, 0.1), JADE, c + Vector3.UP * (o[3] + 0.3) + turned.z * s * (d[4] * 0.5 + 0.42), true); strip.basis = turned; add_child(strip)
		var beam := _box(Vector3(w + 2.0, 0.8, d[4] + 0.8), "gate_marble", c + Vector3.UP * (o[3] + 0.75), trim); beam.basis = turned
		if o[2] > 0.1: var sill := _box(Vector3(w + 1.2, 0.35, d[4] + 0.6), "gate_marble", c + Vector3.UP * (o[2] - 0.1), trim); sill.basis = turned

func _roof(body: StaticBody3D) -> void:   # the great hall is closed: a vault in steps, each narrower and higher than the last
	var k: Array = info.hall; var a := pos(k[0] - 2.5, k[1] - 1.5); var b := pos(k[2] + 1.5, k[3] + 1.5); var mid := (a + b) * 0.5
	var bx := BoxShape3D.new(); bx.size = Vector3(b.x - a.x, 1.0, b.z - a.z); var cs := CollisionShape3D.new(); cs.shape = bx; cs.position = Vector3(mid.x, ROOF + 0.5, mid.z); body.add_child(cs)
	if Fx.off: return
	var red := HALL.darkened(0.2)
	for i in 6:
		var w := b.x - a.x - i * 9.0; var l := b.z - a.z - i * 9.0; var y := ROOF - 2.6 + i * 1.9; var deep_ := 5.2
		for s in [-1, 1]:
			for on: MeshInstance3D in [_box(Vector3(w, 1.9, deep_), "rock_side_4", Vector3(mid.x, y + 0.95, mid.z + s * (l - deep_) * 0.5), red.darkened(i * 0.05)), _box(Vector3(deep_, 1.9, l - 1.0), "rock_side_4", Vector3(mid.x + s * (w - deep_) * 0.5, y + 0.94, mid.z), red.darkened(i * 0.05))]: on.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			for on: MeshInstance3D in [Fx.block(Vector3(w - deep_ * 2.0, 0.14, 0.1), JADE, Vector3(mid.x, y + 0.3, mid.z + s * (l * 0.5 - deep_ - 0.02)), true), Fx.block(Vector3(0.1, 0.14, l - deep_ * 2.0), JADE, Vector3(mid.x + s * (w * 0.5 - deep_ - 0.02), y + 0.3, mid.z), true)]: add_child(on)
	var edge := Vector2(b.x - a.x - 45.0 - 10.4, b.z - a.z - 45.0 - 10.4) * 0.5; var rim_y := ROOF - 2.6 + 5 * 1.9   # the middle has fallen in: daylight comes down on the altar and the forest hangs in after it
	for s in [-1, 1]:
		for k_ in 5: _put("vine", Vector3(mid.x + s * edge.x, rim_y, mid.z + (k_ - 2) * edge.y * 0.42), yaw_to(Vector3.ZERO, Vector3(-s, 0, 0)), 2.2)
		for k_ in 2: _put("vine", Vector3(mid.x + (k_ - 0.5) * edge.x * 0.9, rim_y, mid.z + s * edge.y), yaw_to(Vector3.ZERO, Vector3(0, 0, -s)), 2.2)
	var throne := room_mid[0]; var face := pos(k[2] + 0.5, 0).x - 0.1   # the lord of the house looks down on the altar from over the defenders' door, with the sun behind it
	_put("sunstone", Vector3(face, 10.6, throne.z), PI * 0.5, 3.0); _put("skull", Vector3(face - 1.2, 10.4, throne.z), PI * 0.5, 5.0)
	var day := OmniLight3D.new(); day.position = points[-1] + Vector3.UP * 9.0; day.omni_range = 17.0; day.light_energy = 1.3; day.light_color = Color(1.0, 0.95, 0.76); add_child(day)
	var glow := OmniLight3D.new(); glow.position = throne + Vector3(-4.0, 11.0, 0); glow.omni_range = 14.0; glow.light_energy = 1.6; glow.light_color = JADE; add_child(glow)

func floor_tex(c: int, r: int) -> String:
	if look == "jungle" and _hall(c, r) and at(c, r) in ["p", "A"]: return "room_prison_fill"   # the court of the altar: moss has taken the floor under the broken roof, and shows where the point is
	if _hall(c, r) and not DIR.has(at(c, r)): return "hall_edge" if _edging(c, r) or at(c, r) in ["2", "3", "4", "5"] else "hall_floor"
	var ch := at(c, r); var q := quarter(c, r)
	var v := absi(c * 7 + r * 13 + c * r * 3) % 9
	if info.has("marks") and ch in [".", ","]: return "room_prison_fill" if ch == "." else "room_treasury"
	if info.has("theme"):
		if info.theme == "olympus" and ch == ".": return "room_prison_fill" if (r > 12 and r < rows - 13) else ("gate_marble" if _edging(c, r) else "room_barracks_fill")
		if info.theme == "olympus" and ch == "," and (c + r) % 4 == 0 and c % 2 == 0: return "zeus_floor" if r > rows / 2 else "poseidon_floor"
		if info.has("rivers") and ch in [".", ","]:   # dark stone along the banks, pale marble between the rivers
			for o in [[1, 0], [-1, 0], [0, 1], [0, -1]]: if at(c + o[0], r + o[1]) == "~": return "gate_marble"
			return "room_statue_fill"
		if ch in ["S", "s"]: return "room_dormitory"
		if ch in ["1", "A"]: ch = "p"
		if ch in ["3", "4", "5"]: ch = "2"
		if DIR.has(ch): ch = "ramp"
		var l: Array = theme.get(ch, theme["."])
		return l[-1] if ch == "." and _edging(c, r) else l[0]
	match ch:
		"p", "A":
			if ch == "A" and q == -1: return "room_shrine"
			return ["room_grove_fill", "room_forge", "room_barracks_fill", "room_shrine"][q] if q >= 0 else "room_shrine"
		"1": return "room_shrine"
		"2": return "gate_marble"
		"S", "s": return "room_dormitory"
		",": return "room_treasury"
	if DIR.has(ch): return "gate_marble"
	match q:
		0: return "room_grove_fill" if _edging(c, r) else "dirt"   # grass grows where nobody treads
		1: return "rock_top_2" if _edging(c, r) else "rock_top"
		2: return "rock_top_3" if _edging(c, r) else "room_prison_fill"
		3: return "poseidon_floor" if _edging(c, r) else "room_statue_fill"
	return "gate_marble" if _edging(c, r) else "room_statue_fill"

func side_tex(c: int, r: int) -> String:
	if _hall(c, r, 1) and (at(c, r) in ["#", "2", "3", "4", "5"] or DIR.has(at(c, r))): return "hall_side"
	var ch := at(c, r); var v := absi(c * 5 + r * 11 + c * r) % 11
	if ch != "#":
		if theme.low != "gate_marble": return theme.low
		var o := Vector2i(c, r)   # the high galleries and the stairs up to them are built in courses, like the walls. Bare marble that size looks unfinished
		while DIR.has(ch) and at(o.x, o.y) == ch: o += DIR[ch]
		return theme.wall[0] if at(o.x, o.y) in ["2", "3", "4", "5", "_"] else theme.low
	match quarter(c, r):
		1: return ["rock_side", "rock_side_2", "gold_side", "rock_side_3"][v % 4] if v != 2 or v % 3 == 0 else "rock_side"
		2: return ["rock_side_4", "rock_side_2", "rock_side_3", "rock_side_4"][v % 4]
		3: return "poseidon_wall_side"
	if info.get("theme") == "olympus" and r < rows / 2: return "zeus_wall_side"
	if info.get("smooth", false): return theme.wall[_block(c, r) % theme.wall.size()]
	return theme.wall[v % theme.wall.size()]

func top_tex(c: int, r: int) -> String:
	match quarter(c, r):
		1, 2: return "rock_top"
		3: return "poseidon_wall_top"
	if info.get("theme") == "olympus" and r < rows / 2: return "zeus_wall_top"
	if info.get("theme") == "xibalba" and at(c, r) == "#": return "rock_top_3"
	return theme.top

static func _dark(y: float) -> float: return 0.92 if y > -4.0 else 0.04   # the light does not reach down there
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

# the outline of a trim, seen end on: [out from the edge, up from it, which way it faces out, and up]
const KERB := [[-0.34, -0.12, -1.0, 0.0], [-0.34, 0.09, -1.0, 0.1], [-0.27, 0.16, -0.1, 1.0], [0.0, 0.16, 0.1, 1.0], [0.07, 0.09, 1.0, 0.1], [0.07, -0.24, 1.0, 0.0], [0.0, -0.32, 0.5, -0.8]]
const LIP := [[-0.24, 0.0, 0.0, 1.0], [-0.24, 0.018, 0.0, 1.0], [0.02, 0.018, 0.1, 1.0], [0.07, -0.01, 0.6, 0.8], [0.1, -0.06, 1.0, 0.1], [0.1, -0.26, 1.0, 0.0], [0.0, -0.36, 0.6, -0.7]]
static func _trim(st: Dictionary, n: String, line: Array, a: Vector3, b: Vector3, out: Vector3, cut: Array, caps: Array, sunk := [0.0, 0.0]) -> void:   # that outline drawn along the edge from a to b. Only seen, never touched
	var along := ((b - a) * Vector3(1, 0, 1)).normalized()
	var at_ := func(j: int, end: int) -> Vector3: return (b if end else a) + out * line[j][0] + Vector3.UP * (line[j][1] - (float(sunk[end]) if line[j][1] > 0.0 else 0.0)) + along * float(line[j][0]) * float(cut[end]) * (1.0 if end else -1.0)
	var way := func(j: int) -> Vector3: return (out * line[j][2] + Vector3.UP * line[j][3]).normalized()
	for j in line.size() - 1:
		var n0: Vector3 = way.call(j); var n1: Vector3 = way.call(j + 1); var s0 := 1.0 + 0.1 * n0.y; var s1 := 1.0 + 0.1 * n1.y
		_quad(st, n, [at_.call(j, 0), at_.call(j, 1), at_.call(j + 1, 1), at_.call(j + 1, 0)], [n0, n0, n1, n1], [s0, s0, s1, s1])
	for end in 2:
		if not caps[end]: continue
		var f := along * (1.0 if end else -1.0)
		for j in range(1, line.size() - 1): _quad(st, n, [at_.call(0, end), at_.call(j, end), at_.call(j + 1, end), at_.call(j + 1, end)], [f, f, f, f], [0.95, 0.95, 0.95, 0.95])

static func _steps(st: Dictionary, n: String, q: Array, up_: Vector2i, dim: Array) -> void:   # a ramp is drawn as a stair. What you walk on is still the slope between its treads, so nobody stumbles
	var lo := []; var order: Array = {Vector2i(0, -1): [3, 2, 1, 0], Vector2i(0, 1): [0, 1, 2, 3], Vector2i(-1, 0): [1, 2, 3, 0], Vector2i(1, 0): [0, 3, 2, 1]}[up_]   # low left, low right, high right, high left
	for i in order: lo.append(q[i])
	var rise: float = lo[3].y - lo[0].y; var many := maxi(1, roundi(rise / 0.2)); var h_ := rise / many; var back := Vector3(-up_.x, 0, -up_.y); var soft := 0.035
	var dl := [dim[order[0]], dim[order[1]], dim[order[2]], dim[order[3]]]
	for i in many:
		var u := float(i) / many; var v := float(i + 1) / many; var l0: Vector3 = lo[0].lerp(lo[3], u); var r0: Vector3 = lo[1].lerp(lo[2], u); var l1: Vector3 = lo[0].lerp(lo[3], v); var r1: Vector3 = lo[1].lerp(lo[2], v)
		var y_: float = l0.y + h_ * 0.5; var under := y_ - h_ if i else l0.y
		l0.y = y_; r0.y = y_; l1.y = y_; r1.y = y_
		var d0 := lerpf(dl[0], dl[3], u); var d1 := lerpf(dl[1], dl[2], u); var lip := Vector3.UP * -soft + back * soft
		_quad(st, n, [l0, r0, r1, l1], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [1.06 * d0, 1.06 * d1, 0.88 * d1, 0.88 * d0])
		var ne := (Vector3.UP + back).normalized(); _quad(st, n, [l0, r0, r0 + lip, l0 + lip], [Vector3.UP, Vector3.UP, ne, ne], [1.15 * d0, 1.15 * d1, 1.1 * d1, 1.1 * d0])
		var lb := l0 + back * soft; var rb := r0 + back * soft; lb.y = under; rb.y = under
		_quad(st, n, [l0 + lip, r0 + lip, rb, lb], [back, back, back, back], [1.2 * d0, 1.2 * d1, 1.0 * d1, 1.0 * d0])
	var tl: Vector3 = lo[3] - Vector3.UP * h_ * 0.5; var tr: Vector3 = lo[2] - Vector3.UP * h_ * 0.5
	_quad(st, n, [lo[3], lo[2], tr, tl], [back, back, back, back], [0.95, 0.95, 0.75, 0.75])

const DEEP := "shader_type spatial; render_mode unshaded, shadows_disabled;
uniform vec4 col : source_color; varying vec3 w; void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment(){ vec2 p = w.xz * 0.16; float a = n(p + vec2(TIME * 0.10, TIME * 0.05)); float b = n(p * 2.3 - vec2(TIME * 0.07, a)); float v = smoothstep(0.25, 0.95, a * 0.6 + b * 0.5); ALBEDO = mix(col.rgb * 0.10, col.rgb * 1.25, v * v); }"   # a slow glow under the dark
const COVER := {   # sides and their colour, top and its colour, frieze and its colour
	"olympus": ["marble_plain", Color(0.88, 0.87, 0.86), "marble_floor", Color(0.78, 0.77, 0.80), "band_greek", Color(0.80, 0.76, 0.70)],
	"asphodel": ["marble_plain", Color(0.74, 0.70, 0.84), "violet_floor", Color(0.82, 0.80, 0.90), "band_greek", Color(0.60, 0.54, 0.76)],
	"egypt": ["sandstone_plain", Color(0.92, 0.90, 0.84), "sandstone_floor", Color(0.80, 0.78, 0.74), "band_lotus", Color(0.52, 0.74, 0.72)],
	"xibalba": ["marble_plain", Color(0.60, 0.74, 0.74), "flagstone", Color(0.66, 0.78, 0.78), "band_maya", Color(0.50, 0.72, 0.66)],
	"jungle": ["sandstone_plain", Color(0.82, 0.90, 0.88), "flagstone_mossy", Color(0.86, 0.88, 0.80), "band_maya", Color(0.74, 0.76, 0.62)],
	"norse": ["planks", Color(0.74, 0.72, 0.74), "planks", Color(0.86, 0.80, 0.76), "band_norse", Color(0.62, 0.70, 0.78)],
	"moon": ["marble_plain", Color(0.72, 0.76, 0.94), "marble_floor", Color(0.62, 0.68, 0.92), "band_cloud", Color(0.60, 0.68, 0.96)],
}
func _coat(n: String) -> Material:   # what each kind of ground is painted with
	if n.begins_with("deep"): var d := ShaderMaterial.new(); d.shader = Fx._shader("deep", DEEP); d.set_shader_parameter("col", info.get("deep", [Color(0.85, 0.42, 0.12), Color(0.8, 0.07, 0.1)])[int(n.right(1))]); return d
	if n.begins_with("rim"): var e := StandardMaterial3D.new(); var rc: Color = info.get("deep", [Color(0.85, 0.42, 0.12), Color(0.8, 0.07, 0.1)])[int(n.right(1))]; e.albedo_color = rc.lerp(Color(0.8, 0.78, 0.74), 0.2); e.emission_enabled = true; e.emission = rc; e.emission_energy_multiplier = 0.32; e.roughness = 0.6; return e   # the lip of a chasm glows, so you know where not to step
	if n.begins_with("cover"):   # what you hide behind is cut from the stone of the place, with its own frieze
		var c_: Array = COVER.get(look, COVER.olympus); var up := n == "cover_top"
		if up: return Surface.mat(c_[2], c_[3], {"depth": 0.8, "quiet": 0.35 if Settings.calm else 0.0})
		return Surface.mat(c_[0] if n == "cover_low" else c_[0].replace("_plain", "_wall"), c_[1], {"band": c_[4], "band_top": LEVEL["b" if n == "cover_low" else "B"] - 0.27, "band_tall": 0.46, "band_tint": c_[5]})
	if n.begins_with("hall"): return {"hall_side": mat("rock_side_4", HALL), "hall_floor": mat("room_treasury", Color(0.52, 0.44, 0.42)), "hall_edge": mat("room_barracks_fill", Color(0.86, 0.74, 0.6))}[n]
	var m: Material = mat(n, Color(0.74, 0.73, 0.72) if n in ["room_statue_fill", "room_barracks_fill"] else (Color(0.86, 0.86, 0.84) if n in ["gate_marble", "room_shrine", "room_treasury", "zeus_floor"] else Color.WHITE))
	if n.begins_with("water"):
		var wc := Color(theme.water if n == "water" else (info.rivers[int(n.trim_prefix("water"))] if info.has("rivers") else info.flows[int(n.trim_prefix("water"))][1]))
		m = Surface.water(Color(wc * Color(0.22, 0.42, 0.50), 0.9), Color(wc.lerp(Color(0.85, 1, 1), 0.35), 0.95), Vector2(0.05, 0.02), 0.0 if n == "water" else 0.25)
	if m is StandardMaterial3D: m.vertex_color_use_as_albedo = true
	return m

var wedges: Array = []            # slanted pieces laid into the corners of a stepped edge
var covered := {}                 # [cell, side] -> hidden behind one of them
func _smooth() -> void:   # a wall, a ledge or a cliff drawn in steps becomes one straight slant from corner to corner
	var used := {}
	for kind in [["#", "."], ["#", "_"], ["II", "#"], ["III", "II"], ["IIII", "III"], ["2", "."], ["2", "p"], [".", "_"], ["p", "."]]:   # what stands, and what it stands in
		for r in rows: for c in cols:
			if _kin(c, r) != kind[1]: continue
			for sx in [-1, 1]: for sz in [-1, 1]:
				var o := Vector2i(c, r); var dx := Vector2i(sx, 0); var dz := Vector2i(0, sz)
				if _kin(c + sx, r) != kind[0] or _kin(c, r + sz) != kind[0] or _kin(c + sx, r + sz) not in [kind[0], "#", "II", "III", "IIII"]: continue
				var a := _leg(o, -dx, dz, kind); var b := _leg(o, -dz, dx, kind)
				if a == 0 or b == 0: continue
				if not (mini(a, b) == 1 and maxi(a, b) <= 4 or a == 2 and b == 2 and _kin(c - sx, r - sz) == kind[1]): a = 1; b = 1
				var mine := []
				for i in a: mine.append(o - dx * i)
				for i in b: mine.append(o - dz * i)
				if mine.any(func(x): return used.has(x)): continue
				for x in mine: used[x] = true
				if kind[0] != "p":
					for i in a: covered[[o - dx * i + dz, 0 if sz > 0 else 2]] = true
					for i in b: covered[[o - dz * i + dx, 3 if sx > 0 else 1]] = true
				var p := pos(c, r) + Vector3(sx, 0, sz) * T * 0.5
				wedges.append({"cell": o, "of": o + dz, "kind": kind, "p": p, "a": p - Vector3(sx * a * T, 0, 0), "b": p - Vector3(0, 0, sz * b * T), "out": Vector3(-sx * b, 0, -sz * a).normalized()})
func _leg(o: Vector2i, step: Vector2i, wall: Vector2i, kind: Array) -> int:   # how far the edge runs before it turns away. 0 when it runs into something else
	for i in 9:
		var x := o + step * i
		if _kin(x.x + wall.x, x.y + wall.y) != kind[0]: return i
		if _kin(x.x, x.y) != kind[1]: return 0 if i < 2 else 9
	return 9

func _lay(w: Dictionary, st: Dictionary, solid: PackedVector3Array, walk: PackedVector3Array) -> void:
	var o: Vector2i = w.of; var wall_: bool = w.kind[0] in ["#", "II", "III", "IIII"]; var up: float = _top(o.x, o.y) if wall_ else 0.012 if w.kind[0] == "p" else LEVEL.get(w.kind[0], 0.0); var lift := Vector3.UP * up
	var p: Vector3 = w.p + lift; var a: Vector3 = w.a + lift; var b: Vector3 = w.b + lift; var top := top_tex(o.x, o.y) if wall_ else floor_tex(o.x, o.y)
	_quad(st, top, [p, a, b, b], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [1.0, 1.0, 1.0, 1.0])
	if w.kind[0] == "p": return
	var low := Vector3.DOWN * (up - (PIT if w.kind[1] == "_" else _top(w.cell.x, w.cell.y) if w.kind[1] in ["#", "II", "III"] else 0.0)); var d := _dark(low.y + up); var out: Vector3 = w.out
	var side := side_tex(o.x, o.y); var along := Vector3.UP.cross(out); var q := [a, b, b + low, a + low]; var shade := [1.0, 1.0, d, d]
	if not st.has(side): st[side] = SurfaceTool.new(); st[side].begin(Mesh.PRIMITIVE_TRIANGLES)
	var order := [0, 1, 2, 0, 2, 3]
	if (b - a).cross(low).dot(out) > 0.0: order.reverse()
	for i in order: st[side].set_normal(out); st[side].set_color(Color(shade[i], shade[i], shade[i])); st[side].set_uv(Vector2(along.dot(q[i]), 100.0)); st[side].add_vertex(q[i])
	for t in [p, a, b, a, b, b + low, a, b + low, a + low]: solid.append(t); walk.append(t)
	if wall_: return
	var flip := (b - a).cross(Vector3.UP).dot(out) < 0.0
	_trim(st, "rim%d" % (0 if _early(o.x) else 1) if w.kind[1] == "_" else "gate_marble", LIP, a if flip else b, b if flip else a, out, [0.0, 0.0], [false, false])

func _mesh() -> void:
	if info.get("smooth", false): _smooth()
	var parts := {}; var now := [{}]   # drawn in squares of ground, so what is behind you costs nothing and each square has its own lamps
	var solid := PackedVector3Array()
	var walk := PackedVector3Array()
	var add := func(n: String, q: Array, uv: Array, nrm: Vector3, shade: float, is_solid := true, walkable := true):
		if n == "":
			for i in [0, 1, 2, 0, 2, 3]: solid.append(q[i]); walk.append(q[i])
			return
		var st: Dictionary = now[0]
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
			var part := Vector2i(c / 12, r / 12)
			if not parts.has(part): parts[part] = {}
			var st: Dictionary = parts[part]; now[0] = st
			if ch == "_":   # nothing there at all but a glow far down
				if not Fx.off: _quad(st, "deep%d" % (0 if _early(c) else 1), q.map(func(x): return Vector3(x.x, -8.0, x.z)), [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [1.0, 1.0, 1.0, 1.0])
				continue
			if ch == "~":
				add.call("dirt", q, uv, n, 0.55)
				var w := q.map(func(x): return x + Vector3.UP * 0.25)
				add.call("water%d" % (ward(c, r) if info.has("rivers") else (0 if _early(c) else 1)) if info.has("rivers") or info.has("flows") else "water", w, uv, n, 1.0, false, false)
			else:
				var top := top_tex(c, r) if ch == "#" else ("cover_top" if ch in ["b", "B"] else floor_tex(c, r)); var side := side_tex(c, r) if not ch in ["b", "B"] else ("cover_low" if ch == "b" else "cover_high")
				add.call("", q, uv, n, 1.0)   # what you stand on and run into stays a plain box
				# sides wherever a neighbour is lower
				var nb := [[Vector2i(0, -1), 1, 0, 2, 3, Vector3(0, 0, -1)], [Vector2i(1, 0), 2, 1, 3, 0, Vector3(1, 0, 0)], [Vector2i(0, 1), 3, 2, 0, 1, Vector3(0, 0, 1)], [Vector2i(-1, 0), 0, 3, 1, 2, Vector3(-1, 0, 0)]]
				var level: bool = y.max() - y.min() < 0.01; var edge := [0.0, 0.0, 0.0, 0.0]; var lows := [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0]]
				for k in 4:
					var o := Vector2i(c, r) + (nb[k][0] as Vector2i)
					if not h.has(o) or covered.has([Vector2i(c, r), k]): continue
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
				var up_: Vector2i = DIR.get(ch, Vector2i.ZERO); var stairs: bool = up_ != Vector2i.ZERO and y.max() - y.min() > 0.15
				if stairs: _steps(st, top, q, up_, dim)
				else: _quad(st, top, inn, [n, n, n, n], dim)
				for k in 4:   # a kerb up the open sides of a stair, and a lip along the edge of anything raised
					if edge[k] == 0.0 or ch == "#": continue
					var dv: Vector2i = nb[k][0]
					if stairs and dv.x * up_.x + dv.y * up_.y != 0: continue
					if not stairs and (edge[k] < 0.0 or y[0] - maxf(lows[k][0], lows[k][1]) < 0.55): continue
					var i0: int = nb[k][1]; var i1: int = nb[k][2]
					if stairs:
						var foot: bool = y[i0] < y[i1]; var on := at(c + up_.x, r + up_.y) != ch; var under := at(c - up_.x, r - up_.y) != ch
						_trim(st, "gate_marble", KERB, q[i0], q[i1], nb[k][5], [0.0, 0.0], [under and foot, under and not foot], [0.15 if on and not foot else 0.0, 0.15 if on and foot else 0.0])   # at the top it sinks into the floor
					else:   # two lips that meet at a corner are cut to fit
						var turns := func(i: int) -> float:
							var other: int = turn[i][0] if turn[i][1] == k else turn[i][1]
							return 1.0 if edge[other] > 0.0 and y[0] - maxf(lows[other][0], lows[other][1]) >= 0.55 else 0.0
						_trim(st, "rim%d" % (0 if _early(c) else 1) if maxf(lows[k][0], lows[k][1]) < -5.0 else "gate_marble", LIP, q[i0], q[i1], nb[k][5], [turns.call(i0), turns.call(i1)], [false, false])
				for k in 4:
					if edge[k] == 0.0: continue
					var ia: int = nb[k][1]; var ib: int = nb[k][2]; var out: Vector3 = nb[k][5]
					if edge[k] < 0.0: _quad(st, side, [q[ia], q[ib], Vector3(q[ib].x, lows[k][1], q[ib].z), Vector3(q[ia].x, lows[k][0], q[ia].z)], [out, out, out, out], [0.92, 0.92, _dark(lows[k][1]), _dark(lows[k][0])]); continue
					var ca: Vector3 = inn[ia] - Vector3.UP * big; var cb: Vector3 = inn[ib] - Vector3.UP * big
					for s in 3:
						var u0 := s * PI / 6.0; var u1 := (s + 1) * PI / 6.0; var n0 := Vector3.UP * cos(u0) + out * sin(u0); var n1 := Vector3.UP * cos(u1) + out * sin(u1)
						_quad(st, side, [ca + n0 * big, cb + n0 * big, cb + n1 * big, ca + n1 * big], [n0, n0, n1, n1], [1.1, 1.1, 1.04, 1.04])
					var fa := ca + out * big; var fb := cb + out * big
					_quad(st, side, [fa, fb, Vector3(fb.x, lows[k][1], fb.z), Vector3(fa.x, lows[k][0], fa.z)], [out, out, out, out], [0.96, 0.96, minf(0.9, _dark(lows[k][1])), minf(0.9, _dark(lows[k][0]))])
				for i in 4:   # and round corners
					var k0: int = turn[i][0]; var k1: int = turn[i][1]
					if edge[k0] <= 0.0 or edge[k1] <= 0.0: continue
					var mid: Vector3 = inn[i] - Vector3.UP * big; var o0: Vector3 = nb[k0][5]; var o1: Vector3 = nb[k1][5]
					var low: float = minf(lows[k0][0 if nb[k0][1] == i else 1], lows[k1][0 if nb[k1][1] == i else 1])
					for s in 3:
						var a0 := s * PI / 6.0; var a1 := (s + 1) * PI / 6.0; var e0 := o0 * cos(a0) + o1 * sin(a0); var e1 := o0 * cos(a1) + o1 * sin(a1)
						_quad(st, side, [mid + e1 * big, mid + e0 * big, Vector3(mid.x, low, mid.z) + e0 * big, Vector3(mid.x, low, mid.z) + e1 * big], [e1, e0, e0, e1], [1.0, 1.0, _dark(low), _dark(low)])
						for z in 3:
							var b0 := z * PI / 6.0; var b1 := (z + 1) * PI / 6.0
							var c0 := Vector3.UP * cos(b0) + e1 * sin(b0); var c1 := Vector3.UP * cos(b0) + e0 * sin(b0); var c2 := Vector3.UP * cos(b1) + e0 * sin(b1); var c3 := Vector3.UP * cos(b1) + e1 * sin(b1)
							_quad(st, side, [mid + c0 * big, mid + c1 * big, mid + c2 * big, mid + c3 * big], [c0, c1, c2, c3], [1.1, 1.1, 1.04, 1.04])
	for w in wedges: _lay(w, parts[Vector2i(w.cell.x / 12, w.cell.y / 12)], solid, walk)
	var made := {}
	for part in parts:
		var st: Dictionary = parts[part]; var am := ArrayMesh.new()
		for n in st:
			if not made.has(n): made[n] = _coat(n)
			st[n].commit(am); am.surface_set_material(am.get_surface_count() - 1, made[n])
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
				var bx := BoxShape3D.new(); bx.size = Vector3(1.5, ROOF, 1.5) if at(c, r) == "c" and info.get("smooth", false) and _hall(c, r) else Vector3(4.2, 12, 4.2) if at(c, r) == "T" and info.get("smooth", false) else Vector3(1.3, 6, 1.3) if at(c, r) == "c" else Vector3(1.8, 5, 1.8)
				var c2 := CollisionShape3D.new(); c2.shape = bx; c2.position = pos(c, r, bx.size.y * 0.5); body.add_child(c2)
				var k := bx.size.x * 0.5; var o := pos(c, r)
				for f in [[Vector3(-k, 0, -k), Vector3(k, 0, -k)], [Vector3(k, 0, -k), Vector3(k, 0, k)], [Vector3(k, 0, k), Vector3(-k, 0, k)], [Vector3(-k, 0, k), Vector3(-k, 0, -k)]]:
					var u := Vector3.UP * 5
					walk.append_array([o + f[0] + u, o + f[1] + u, o + f[1], o + f[0] + u, o + f[1], o + f[0]])
	if not info.has("marks"): _rooms(body, walk)
	for d in info.get("decks", []): _deck(d, solid, walk)
	for d in info.get("screens", []): _screen(d, body, walk)
	if info.get("smooth", false) and info.has("hall"): _roof(body)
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

func _put(what: String, p: Vector3, turn := 0.0, size := 1.0, parent: Node = self) -> bool:   # a model from art/models. False when there is none, or nothing is drawn at all
	return put(parent, what, p, turn, size) != null

static func put(on: Node, what: String, p: Vector3, turn := 0.0, size := 1.0) -> Node3D:
	var x := Art.prop(what)
	if x: x.position = p; x.rotation.y = turn; x.scale = Vector3.ONE * size; on.add_child(x)
	if x and what in ["vine", "bigleaf", "sunstone", "skullrack"]:   # flat against a wall: their shadows cost more than they show
		for q: GeometryInstance3D in x.find_children("*", "GeometryInstance3D", true, false): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return x

func _props() -> void:
	var cuts := {}
	for r in rows:
		for c in cols:
			var p := pos(c, r)
			match at(c, r):
				"c":
					if info.get("smooth", false) and _hall(c, r): _giant(p); continue
					var own := Art.prop("column")
					if own: own.position = p; add_child(own); continue
					match info.get("theme"):
						"egypt": _put("obelisk", p, 0.0, 1.05); continue
						"jungle": _put("stela", p, yaw_to(p, Vector3(0, 0, p.z + 40.0))); continue   # its skull's eyes are lit
						"norse": _put("runestone", p); continue
						"moon":   # a dark lacquered pillar with a small roof
							_box(Vector3(1.5, 0.4, 1.5), "gate_marble", p + Vector3.UP * 0.2, theme.tint)
							_solid(Round.pillar(4.7, 0.5, 0.46), "marble_plain", p + Vector3.UP * 0.3, Color(0.26, 0.27, 0.47)); for y_ in [0.9, 4.3]: _solid(Round.pillar(0.22, 0.56, 0.56), "gold", p + Vector3.UP * y_); _put("moonroof", p + Vector3.UP * 5.05); continue
					_box(Vector3(1.6, 0.3, 1.6), "gate_marble", p + Vector3.UP * 0.15)   # a fluted column
					_solid(Round.turned([[0.74, 0.28], [0.80, 0.38], [0.74, 0.5], [0.60, 0.56], [0.62, 0.66]]), "gate_marble", p); _solid(Round.pillar(4.3, 0.6, 0.5, 14), "gate_column", p + Vector3.UP * 0.6)
					_solid(Round.turned([[0.5, 4.85], [0.56, 4.92], [0.52, 5.0], [0.66, 5.14], [0.82, 5.22]]), "gate_marble", p); _box(Vector3(1.75, 0.34, 1.75), "gate_marble", p + Vector3.UP * 5.38)
				"J":   # a spring: a bright basin with water leaping out of it
					_put("basin", p)
					if not Fx.off:
						var up := Fx.vapour(0.8, Color(0.8, 1, 0.95), 3.4); up.position = p; add_child(up); add_child(Fx.shaft(p, 0.75, 3.6))
				"T":   # a statue of the side's patron
					var big := 1.0 if not info.get("smooth", false) else 2.3   # on the grand maps they tower
					_box(Vector3(1.9, 1.1, 1.9) * Vector3(big, big if big == 1.0 else 1.6, big), "gate_marble", p + Vector3.UP * 0.55 * (big if big == 1.0 else 1.6))
					var s := Art.model(theme.statues[0 if p.z > 0 else 1])
					var own := Art.prop("statue_" + String(theme.statues[0 if p.z > 0 else 1]))   # drawn as a statue: it keeps its own paint and size
					if own: s.queue_free(); own.position = p + Vector3.UP * 1.1; own.rotation.y = yaw_to(p, Vector3.ZERO); add_child(own); continue
					s.position = p + Vector3.UP * 1.1 * (1.0 if big == 1.0 else 1.6); s.scale = Vector3.ONE * (3.0 if theme.statues[0] == "zeus" else 4.4) * big; s.rotation.y = yaw_to(p, Vector3.ZERO)
					var stone := hewn(Color(0.72, 0.71, 0.68) if look != "jungle" else Color(0.50, 0.52, 0.43))
					for x: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
						var was := x.mesh.surface_get_material(0) as StandardMaterial3D if x.mesh.get_surface_count() == 1 else null
						if was == null or was.normal_texture == null: x.material_override = stone; continue
						if cuts.has(was): x.material_override = cuts[was]; continue
						var cut: ShaderMaterial = stone.duplicate(); cuts[was] = cut   # the folds and hems painted on the fighter show as carving
						cut.set_shader_parameter("folds", was.normal_texture); cut.set_shader_parameter("much", 1.6); x.material_override = cut
					add_child(s); s.add_to_group("still")
				"h", "H":
					var n := Node3D.new(); n.position = p; add_child(n)
					_box(Vector3(0.9, 0.3, 0.9), "gate_marble", Vector3.UP * 0.15, Color.WHITE, n)
					var cup := Node3D.new(); n.add_child(cup); cup.position.y = 0.9
					_put("cup", Vector3.UP * 0.05, 0.0, 1.0, cup)
					packs.append({"at": p, "amount": 75.0, "cd": 0.0, "cup": cup})
	for i in points.size():
		var p := points[i]
		var n := Node3D.new(); n.position = p; add_child(n)
		_put("altar", Vector3.ZERO, 0.0, 1.0, n)
		var ring := Fx.point_ring(POINT_R); n.add_child(ring)
		var fire := Fx.fire(); fire.position.y = 1.25; n.add_child(fire)
		var lamp := OmniLight3D.new(); lamp.position.y = 2.5; lamp.omni_range = 11.0; lamp.light_energy = 1.6; n.add_child(lamp)
		var beam := Fx.pillar(); n.add_child(beam)
		flames.append({"ring": ring, "fire": fire, "lamp": lamp, "beam": beam})
		light(i, -1, false)
	if info.has("maw"): _maw(pos(info.maw[0], info.maw[1]), info.maw[2], deg_to_rad(info.maw[3]))
	if not info.has("marks"): _make_gates()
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

func _giant(p: Vector3) -> void:   # a pillar as thick as a hut, from the floor of the hall to its roof
	var trim := TRIM; var high := ROOF - 2.6
	for x in [[2.1, 0.0, 0.7], [1.8, 0.7, 0.5], [1.8, high - 1.7, 0.5], [2.3, high - 1.2, 0.6], [2.9, high - 0.6, 0.7]]: _box(Vector3(x[0], x[2], x[0]), "gate_marble", p + Vector3.UP * (x[1] + x[2] * 0.5), trim)
	_box(Vector3(1.5, high - 2.8, 1.5), "rock_side_4", p + Vector3.UP * high * 0.5, HALL)
	for y in [3.0, 6.4, 9.8]:
		_box(Vector3(1.72, 0.5, 1.72), "gate_marble", p + Vector3.UP * y, trim); add_child(Fx.block(Vector3(1.62, 0.1, 1.62), JADE, p + Vector3.UP * (y + 0.32), true))

func _tree() -> void:   # the world ash stands over the middle altar on four great roots that rest on the inner walls
	_put("ash", Vector3.ZERO)

const HALL := Color(1.16, 0.90, 0.76)   # warm stone
const TRIM := Color(0.23, 0.37, 0.36)   # beams, bases and lintels: dark jade. Nothing built is red, so foes and their outlines are the only red in sight
const JADE := Color(0.42, 1.0, 0.68)
func _maw(p: Vector3, k: float, way: float) -> void:   # you walk into Xibalba between its teeth. The upper jaw stops shots and flyers, the way below is clear
	var body := StaticBody3D.new(); body.collision_layer = 1; add_child(body); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(6.4, 5.2, 4.2) * k; cs.shape = bx; cs.position = p + Vector3.UP * 6.9 * k; cs.rotation.y = way; body.add_child(cs)
	if Fx.off: return
	_put("jaguar", p, way, k)
	add_child(Fx.block(Vector3(3.4 * k, 0.06, 7.5 * k), Color(0.24, 0.12, 0.12), p + Vector3(0, 0.03, 0))); get_child(-1).rotation.y = way   # the tongue
	var l := OmniLight3D.new(); l.position = p + Vector3(0, 3.4 * k, 0); l.omni_range = 11.0 * k; l.light_energy = 1.7; l.light_color = Color(1, 0.45, 0.35); add_child(l)

func _houses() -> void:   # blocks that stand by themselves become houses of the lords: a stepped roof with a comb, and a dark door on each long side
	var seen := {}
	for r in rows: for c in cols:
		if at(c, r) != "#" or seen.has(Vector2i(c, r)): continue
		var todo := [Vector2i(c, r)]; var lo := Vector2i(c, r); var hi := lo; var n := 0
		while todo:
			var x: Vector2i = todo.pop_back()
			if seen.has(x) or x.x < 0 or x.y < 0 or x.x >= cols or x.y >= rows or at(x.x, x.y) != "#": continue
			seen[x] = true; n += 1; lo = Vector2i(mini(lo.x, x.x), mini(lo.y, x.y)); hi = Vector2i(maxi(hi.x, x.x), maxi(hi.y, x.y))
			for d: Vector2i in DIR.values(): todo.append(x + d)
		var w := hi.x - lo.x + 1; var l := hi.y - lo.y + 1
		if n != w * l or w < 3 or l < 3 or w > 12 or l > 12: continue
		var mid := pos((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, tall); var size := Vector3(w * T, 0, l * T); var trim := TRIM
		var plain: bool = not info.get("smooth", false)
		if plain: for k in 3: _solid(Round.box(Vector3(size.x - 0.6 - k * 1.5, 0.9, size.z - 0.6 - k * 1.5), 0.25), "gate_marble", mid + Vector3.UP * (0.45 + k * 0.85), trim.lerp(Color(0.5, 0.42, 0.5), k * 0.4))
		var long := size.x >= size.z; var comb := Vector3(size.x - 5.0, 2.4, 0.7) if long else Vector3(0.7, 2.4, size.z - 5.0)
		if plain: _solid(Round.box(comb.max(Vector3(0.7, 2.4, 0.7)), 0.3), "rock_side_4", mid + Vector3.UP * 3.7, Color(0.7, 0.6, 0.75)); _put("skull", mid + Vector3.UP * 5.4, 0.0, 1.5 if plain else 0.01)
		for s in [-1, 1]:
			for on_x in [true, false]:
				var out := Vector3(s, 0, 0) if on_x else Vector3(0, 0, s); var half: float = (size.x if on_x else size.z) * 0.5
				var base := Vector3(mid.x, 0, mid.z) + out * half
				if hung.any(func(q): return Vector2(q.x - base.x, q.z - base.z).length() < 4.5): continue
				var along := Vector3(0.3, 1, 1) if on_x else Vector3(1, 1, 0.3)
				_solid(Round.box(Vector3(3.4, 4.4, 3.4) * along, 0.12), "gate_marble", base + Vector3.UP * 2.2 - out * 0.35, trim)
				add_child(Fx.block(Vector3(2.0, 3.3, 2.0) * along, Color(0.05, 0.035, 0.06), base + Vector3.UP * 1.65 - out * 0.05))
				add_child(Fx.block(Vector3(2.4, 0.22, 2.4) * along, JADE, base + Vector3.UP * 3.7 + out * 0.02, true))

func _great_house() -> void:   # open rafters over the lords' own hall, with green fire hanging from them
	var k: Array = info.hall; var a := pos(k[0], k[1]); var b := pos(k[2], k[3]); var mid := (a + b) * 0.5; var trim := TRIM; var tall := ROOF - 5.4 if info.get("smooth", false) else Arena.tall
	for i in 6:
		var x := lerpf(a.x, b.x, (i + 0.5) / 6.0)
		_solid(Round.box(Vector3(1.1, 1.3, b.z - a.z + 5.0), 0.2), "gate_marble", Vector3(x, tall + 2.4, mid.z), trim)
		if i in [1, 4]:
			for z in [a.z + 9.0, b.z - 9.0]:
				add_child(Fx.block(Vector3(0.09, 3.2, 0.09), Color(0.3, 0.24, 0.2), Vector3(x, tall + 0.3, z))); _solid(Round.turned([[0.12, -0.5], [0.8, -0.1], [0.95, 0.2], [0.8, 0.22]]), "gate_marble", Vector3(x, tall - 1.5, z), Color(0.75, 0.6, 0.3))
				var f := Fx.fire(); Fx.fire_col(f, JADE); f.position = Vector3(x, tall - 1.35, z); f.scale = Vector3.ONE * 1.6; add_child(f)
				var l := OmniLight3D.new(); l.position = Vector3(x, tall - 1.6, z); l.omni_range = 19.0; l.light_energy = 3.0; l.light_color = Color(1.0, 0.72, 0.5); add_child(l)
	for z in [a.z + 5.0, mid.z, b.z - 5.0]: _solid(Round.box(Vector3(b.x - a.x + 5.0, 0.8, 0.8), 0.2), "gate_marble", Vector3(mid.x, tall + 3.4, z), trim.lightened(0.1))

func _under(r0: RandomNumberGenerator) -> void:   # the lords' pyramid at the far end, the four coloured roads, and what lives in the rivers
	var from := pos(0, 0).z
	for k in 8:   # the pyramid
		var w := 64.0 - k * 7.4; _solid(Round.box(Vector3(w, 4.6, w * 0.6), 0.7), "rock_side_4", Vector3(0, 1.5 + k * 4.4, from - 26.0), Color(0.62, 0.56, 0.68)); _solid(Round.box(Vector3(w + 0.8, 0.9, w * 0.6 + 0.8), 0.4), "gate_marble", Vector3(0, 3.5 + k * 4.4, from - 26.0), Color(0.5, 0.42, 0.5))
		add_child(Fx.block(Vector3(w * 0.9, 0.3, 0.3), Color(1.0, 0.5, 0.22), Vector3(0, 4.1 + k * 4.4, from - 25.6 + w * 0.3), true))
	for k in 32: _solid(Round.box(Vector3(7, 1.6, 2.2), 0.25), "gate_marble", Vector3(0, 0.6 + k * 1.1, from - 6.4 - k * 0.5), Color(0.62, 0.54, 0.6))   # the long stair
	for s in [-1, 1]:
		var rail := _solid(Round.box(Vector3(1.3, 2.4, 40.0), 0.5), "gate_marble", Vector3(s * 4.1, 18.6, from - 14.3), Color(0.5, 0.42, 0.5)); rail.rotation.x = atan2(1.1, 0.5); _put("skull", Vector3(s * 4.1, 2.2, from - 4.4), PI, 2.4)
	_solid(Round.box(Vector3(13, 9, 9), 0.8), "rock_side_4", Vector3(0, 40, from - 26.0), Color(0.62, 0.56, 0.68)); _solid(Round.box(Vector3(15, 1.6, 11), 0.6), "gate_marble", Vector3(0, 44.6, from - 26.0), Color(0.5, 0.42, 0.5)); add_child(Fx.block(Vector3(4.4, 5.6, 0.5), JADE, Vector3(0, 39, from - 21.4), true))
	_put("skull", Vector3(0, 48.5, from - 24.0), PI, 6.0)
	var road := [Color(0.9, 0.88, 0.82), Color(0.75, 0.62, 0.2), Color(0.09, 0.08, 0.1), Color(0.6, 0.12, 0.12)]   # white, yellow, black, red: the black one is the way
	for k in 4:
		var x: float = pos(info.roads[0][k], 0).x; var long := 6.0 if k != 2 else 9.0
		var z0: float = pos(0, info.roads[1]).z; var hue: Color = road[k].lerp(Color(0.5, 0.48, 0.5), 0.25)
		for i in int(long / 0.92):   # coloured paving, whole by the gate and broken where the road goes on
			for s_ in [-1, 1]:
				var worn := i * 0.92 / long
				if r0.randf() < (worn - 0.45) * 1.1: continue
				_solid(Round.box(Vector3(0.84 - r0.randf() * 0.1, 0.09, 0.86 - r0.randf() * 0.12), 0.04), "gate_marble", Vector3(x + s_ * 0.44, 0.015 - worn * 0.02, z0 - 0.5 - i * 0.92 - r0.randf() * 0.05), hue.darkened(r0.randf() * 0.22)).rotation.y = (r0.randf() - 0.5) * (0.04 + worn * 0.16)
	_houses()
	if info.has("hall"): _great_house()
	var torches := 0; var last := Vector2i(-9, -9)
	for r in rows:
		for c in cols:
			var p := pos(c, r)
			if at(c, r) == "~" and _early(c) and r0.randf() < 0.4:
				_put("scorpion", p + Vector3(r0.randf_range(-0.7, 0.7), -0.06, r0.randf_range(-0.7, 0.7)), r0.randf() * TAU, 0.9)
			elif at(c, r) == "~" and r0.randf() < 0.12: var v := Fx.vapour(1.0, Color(0.7, 0.15, 0.2), 1.0); v.position = p; add_child(v)
			elif at(c, r) == "#" and torches < rows / 3 and Vector2(c - last.x, r - last.y).length() > 7.0 and r0.randf() < 0.3 and DIR.values().any(func(d): return at(c + d.x, r + d.y) == "."):
				for d: Vector2i in DIR.values():   # a torch on the wall
					if at(c + d.x, r + d.y) != "." or covered.has([Vector2i(c, r), [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)].find(d)]): continue
					torches += 1; last = Vector2i(c, r); var o := p + Vector3(d.x * 1.25, 3.1, d.y * 1.25)
					_put("torch", o)
					var f := Fx.fire(); Fx.fire_col(f, Color(1, 0.6, 0.25)); f.position = o + Vector3.UP * 0.7; add_child(f)
					var l := OmniLight3D.new(); l.position = o + Vector3(d.x * 0.6, 0.9, d.y * 0.6); l.omni_range = 11.0; l.light_energy = 1.7; l.light_color = Color(1, 0.62, 0.32); add_child(l); break
			elif at(c, r) == "#" and r0.randf() < 0.13:   # skulls along the tops of the walls, looking down at the road
				for d: Vector2i in DIR.values():
					if at(c + d.x, r + d.y) in ["#", "S", "s"]: continue
					var big := r0.randf_range(0.8, 1.3); var what := "skull"
					if r0.randf() < 0.3: what = "serpent_head"; big *= 1.2
					_put(what, p + Vector3(d.x * 0.35, _top(c, r) + (0.52 * big if what == "skull" else 0.0), d.y * 0.35), yaw_to(Vector3.ZERO, Vector3(d.x, 0, d.y)) + r0.randf_range(-0.4, 0.4), big); break
			elif at(c, r) == "c" or at(c, r) == "T":
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * 5.2; l.omni_range = 7.0; l.light_energy = 0.55; l.light_color = JADE; add_child(l)
	for i in 3: var b := Bats.new(); b.position = Vector3(r0.randf_range(-12, 12), 13.0 + i * 3.0, from * (0.7 - i * 0.65)); add_child(b)

## The land beyond the walls: low ground, the hills behind it, colour by height, and a few landmarks. Nobody can walk there.
const LANDS := {   # low ground, slopes, tops, how high, how rugged, then what stands on it: [model, how many, size, nearest, furthest]
	"olympus": [Color(0.36, 0.5, 0.33), Color(0.33, 0.41, 0.50), Color(0.95, 0.95, 1.0), 62.0, 0.9, [["cypress", 46, 1.5, 0.06, 0.4], ["far_temple", 4, 1.7, 0.22, 0.4]]],
	"xibalba": [Color(0.12, 0.27, 0.22), Color(0.14, 0.32, 0.27), Color(0.24, 0.42, 0.36), 40.0, 0.5, [["jungle", 60, 2.0, 0.03, 0.5], ["maya_pyramid", 4, 2.6, 0.2, 0.36]]],
	"jungle": [Color(0.16, 0.34, 0.2), Color(0.17, 0.36, 0.23), Color(0.26, 0.46, 0.3), 58.0, 0.5, [["ceiba", 30, 1.5, 0.16, 0.36], ["jungle", 80, 2.2, 0.2, 0.55], ["maya_pyramid", 5, 3.4, 0.16, 0.34]]],
	"asphodel": [Color(0.42, 0.4, 0.5), Color(0.4, 0.36, 0.5), Color(0.66, 0.62, 0.76), 34.0, 0.6, [["bare_tree", 34, 1.7, 0.05, 0.4]]],
	"egypt": [Color(0.86, 0.68, 0.45), Color(0.9, 0.71, 0.46), Color(0.98, 0.82, 0.56), 15.0, 0.25, [["far_pyramid", 3, 3.4, 0.5, 0.62]]],
	"norse": [Color(0.7, 0.8, 0.88), Color(0.36, 0.46, 0.58), Color(0.95, 0.98, 1.0), 85.0, 1.0, [["pine", 70, 1.6, 0.05, 0.42]]],
	"moon": [Color(0.6, 0.62, 0.8), Color(0.52, 0.54, 0.76), Color(0.84, 0.86, 1.0), 30.0, 0.7, [["pavilion", 5, 1.7, 0.16, 0.36]]]}
const LAND := """shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 low : source_color; uniform vec3 slope : source_color; uniform vec3 top : source_color; uniform float craggy = 1.0;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap; uniform sampler2D ground : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 w; varying vec3 up;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = NORMAL; }
float grey(vec3 c) { return dot(c, vec3(0.33)); }
float side(vec2 s) { vec3 k = abs(up); return grey(texture(rock, w.zy * s).rgb) * k.x + grey(texture(rock, w.xy * s).rgb) * k.z + grey(texture(rock, w.xz * s.xx).rgb) * k.y; }   // rock seen from three sides, no stretching on cliffs
void fragment() {
	float dip = COLOR.r * 2.0 - 1.0; float high = COLOR.g; float mean = grey(textureLod(rock, vec2(0.5), 12.0).rgb);
	float far = side(vec2(0.022, 0.011)) / mean / 1.35; float near = side(vec2(0.07)) / mean / 1.35; float cut = far * 0.65 + near * 0.35;
	float g = grey(texture(ground, w.xz * 0.11).rgb) / max(grey(textureLod(ground, vec2(0.5), 12.0).rgb), 0.01);
	float steep = smoothstep(0.86, 0.62, up.y + (cut - 0.74) * 0.5);
	vec3 c = low * mix(1.0, g, 0.5) * (0.92 + 0.16 * far);
	float bands = 0.5 + 0.5 * sin(w.y * 0.55 + far * 5.0);   // layers in the cliffs
	vec3 stone = slope * (0.10 + 0.78 * cut) * mix(1.0, 0.86 + 0.24 * bands, craggy);
	c = mix(c, stone, max(steep, smoothstep(0.10, 0.30, high + (cut - 0.74) * 0.25)));
	float cap = smoothstep(0.0, 0.07, high - 0.58 + (up.y - 0.72) * 1.1 - (cut - 0.74) * 0.7 + dip * 0.16);   // snow lies in the gullies and on the ledges, with a clean edge
	c = mix(c, top * (0.74 + 0.10 * near), cap);
	c *= 1.0 - 0.38 * smoothstep(0.0, 0.8, dip); c = mix(c, c * 1.18 + 0.03, smoothstep(0.05, 0.8, -dip) * 0.6);
	NORMAL = normalize((VIEW_MATRIX * vec4(up, 0.0)).xyz);   // the same on both sides, or crests glitter
	ALBEDO = c * 0.86; ROUGHNESS = 1.0;
}"""
func _beyond() -> void: beyond(self, look, absf(pos(0, 0).x) + 3.0, absf(pos(0, 0).z) + 3.0, id.length())
static func beyond(on: Node3D, place: String, hx: float, hz: float, kind := 0, tall := 1.0) -> void:   # all round a court of this half width and length
	var l: Array = LANDS.get(place, LANDS.olympus); var fn := FastNoiseLite.new(); fn.seed = 11 + kind; fn.frequency = 0.012; fn.fractal_octaves = 4; fn.fractal_gain = 0.35 + 0.2 * float(l[4])
	const AROUND := 320; const OUT := 60; const FAR := 300.0
	var crest := FastNoiseLite.new(); crest.seed = 23 + kind; crest.frequency = 0.0085; crest.fractal_type = FastNoiseLite.FRACTAL_RIDGED; crest.fractal_octaves = 4; crest.fractal_gain = 0.42; var sharp := float(l[4])
	var spot := func(a: float, t: float) -> Vector3:   # t: 0 at the wall, 1 at the horizon
		var d := Vector2(cos(a), sin(a)); var edge := 1.0 / maxf(absf(d.x) / hx, absf(d.y) / hz); var r := edge + FAR * t * t + 30.0 * t
		var p := Vector3(d.x * r, 0, d.y * r); var n := fn.get_noise_2d(p.x, p.z); var rise := smoothstep(0.08, 0.75, t)
		var ridge := maxf(0.0, crest.get_noise_2d(p.x, p.z) * 0.5 + 0.5); ridge *= ridge
		p.y = -3.5 + n * 5.0 * smoothstep(0.0, 0.2, t) + rise * tall * float(l[3]) * (0.28 + maxf(0.0, n + 0.28) * 1.5 * (1.0 - 0.45 * sharp) + ridge * 0.75 * sharp * smoothstep(0.2, 0.6, t))
		return p
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var at_: Array[PackedVector3Array] = []
	for j in OUT + 1:
		var line := PackedVector3Array(); line.resize(AROUND); at_.append(line)
		for i in AROUND: at_[j][i] = spot.call(TAU * i / AROUND, float(j) / OUT)
	for j in OUT + 1:
		for i in AROUND:
			var p := at_[j][i]; var l0 := at_[j][(i + AROUND - 1) % AROUND]; var l1 := at_[j][(i + 1) % AROUND]; var o0 := at_[maxi(j - 1, 0)][i]; var o1 := at_[mini(j + 1, OUT)][i]
			var nrm := (l1 - l0).cross(o1 - o0).normalized(); if nrm.y < 0.0: nrm = -nrm
			var dip := clampf(((l0.y + l1.y + o0.y + o1.y) * 0.25 - p.y) / maxf(1.0, (l1 - l0).length()) * 2.2, -1.0, 1.0)   # above 0 in a gully, below on a crest
			st.set_color(Color(dip * 0.5 + 0.5, clampf((p.y + 3.0) / (float(l[3]) * tall), 0.0, 1.0), 0)); st.set_normal(nrm); st.add_vertex(p)
	for j in OUT:
		for i in AROUND:
			var a := j * AROUND + i; var b := j * AROUND + (i + 1) % AROUND
			for k in [a, b, b + AROUND, a, b + AROUND, a + AROUND]: st.add_index(k)
	var m := ShaderMaterial.new(); m.shader = Fx._shader("land", LAND)
	for k in 3: m.set_shader_parameter(["low", "slope", "top"][k], l[k])
	m.set_shader_parameter("rock", load("res://art/surfaces/rock.png")); m.set_shader_parameter("ground", load("res://art/surfaces/%s.png" % ("sandstone_plain" if place == "egypt" else "snow" if place == "norse" else "grass"))); m.set_shader_parameter("craggy", float(l[4]))
	var land := MeshInstance3D.new(); land.mesh = st.commit(); land.material_override = m; land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; on.add_child(land)
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for w in l[5]:
		var start := rng.randf() * TAU
		for i in int(w[1]):
			var p := Vector3.ZERO
			for go in 12:   # a few tries for a gentle slope: nothing grows out of a cliff
				var a := start + TAU * (i + rng.randf_range(-0.3, 0.3)) / float(w[1]); var t := rng.randf_range(w[3], w[4]); p = spot.call(a, t); var q: Vector3 = spot.call(a + 0.03, t); var o: Vector3 = spot.call(a, t + 0.02)
				if absf(q.y - p.y) < 0.45 * Vector2(q.x - p.x, q.z - p.z).length() and absf(o.y - p.y) < 0.45 * Vector2(o.x - p.x, o.z - p.z).length(): break
			var far := put(on, w[0], p + Vector3.DOWN * 1.2, yaw_to(p, Vector3.ZERO) + (rng.randf() * TAU if int(w[1]) > 9 else 0.0), float(w[2]) * rng.randf_range(0.8, 1.25))
			if far:
				for x: GeometryInstance3D in far.find_children("*", "GeometryInstance3D", true, false): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

class Bats extends Node3D:   # a few bats that never come down
	var t := randf() * 9.0; var all: Array[Node3D] = []
	func _ready() -> void:
		for i in 7:
			var n := Node3D.new(); add_child(n); all.append(n); n.scale = Vector3.ONE * 1.3; n.add_child(Art.prop("bat"))
			for s in [-1, 1]: var w := Node3D.new(); n.add_child(w); w.add_child(Art.prop("bat_wing")); w.scale.x = s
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
	if info.get("smooth", false) and look != "jungle": _crowns()
	if info.get("smooth", false): _hangings(); Facade.raise(self); Garden.plant(self)
	if info.get("theme") == "jungle": _under(r0); Jungle.plant(self)
	for r in rows:
		for c in cols:
			var ch := at(c, r); var p := pos(c, r, flat(c, r))
			var q := quarter(c, r)
			if info.get("theme") == "egypt" and ch == "~" and r0.randf() < 0.35:   # lotus on the river
				var o := p + Vector3(r0.randf_range(-0.6, 0.6), 0.28, r0.randf_range(-0.6, 0.6))
				_put("lotus_pad", o, r0.randf() * TAU, 0.9)
				if r0.randf() < 0.6: _put(["lotus_blue", "lotus_white"][r0.randi() % 2], o + Vector3.UP * 0.04, r0.randf(), 0.8)
			elif info.get("theme") == "moon" and ch == "c":
				var l := OmniLight3D.new(); l.position = p + Vector3(0, 4.2, 0); l.omni_range = 9.0; l.light_energy = 1.4; l.light_color = Color(1, 0.7, 0.45); add_child(l)
				for s in [-1, 1]: _put("lantern", p + Vector3(s * 1.05, 4.4, 0))
			elif info.get("theme") == "moon" and ch == "." and r0.randf() < 0.03:   # osmanthus, always in flower up here
				var f := Fx.flowers(0.8, 3, Color(0.55, 0.52, 0.5), false); f.position = p; add_child(f)
			elif info.get("theme") == "asphodel" and ch == "." and r0.randf() < 0.14 or q == 0 and ch == "." and r0.randf() < 0.22:
				var f := Fx.flowers(0.9, 3, Color(0.5, 0.48, 0.6) if q != 0 else [Color(0.62, 0.4, 0.48), Color(0.46, 0.42, 0.62), Color(0.62, 0.55, 0.36)][r0.randi() % 3], false); f.position = p; add_child(f)
			elif info.has("lamps") and (ch == "c" or info.get("theme") != "norse" and ch == "2" and at(c - 1, r) != "2" and at(c, r - 1) != "2" or ch == "2" and at(c + 1, r) != "2" and at(c, r + 1) != "2"):
				var col: Color = info.lamps[ward(c, r)]
				var top := 4.62 if info.get("theme") == "norse" else 5.5   # a runestone is lower than a pillar
				var y := top + 0.1 if ch == "c" else 0.9
				if ch == "2": _box(Vector3(0.6, 0.62, 0.6), "gate_marble", p + Vector3.UP * 0.31); y = 1.08
				_dish(p + Vector3.UP * (y - 0.46 if ch == "2" else top))
				var f := Fx.fire(); Fx.fire_col(f, col); f.position = p + Vector3.UP * (y if ch == "2" else top + 0.48); add_child(f)
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * (y + 0.6); l.omni_range = 11.0; l.light_energy = 1.7; l.light_color = col; add_child(l)
			elif info.get("theme") == "xibalba" and ch == "c" or q in [1, 2] and ch == "c":
				var f := Fx.fire(); Fx.fire_col(f, Color(0.45, 1, 0.6) if q != 1 else Color(1, 0.55, 0.25)); f.position = p + Vector3.UP * 5.98; add_child(f); _dish(p + Vector3.UP * 5.5)
				var l := OmniLight3D.new(); l.position = p + Vector3.UP * 5.0; l.omni_range = 9.0; l.light_energy = 1.3; l.light_color = Color(0.5, 1, 0.65) if q != 1 else Color(1, 0.6, 0.35); add_child(l)

func _dish(p: Vector3) -> void:   # a bronze bowl of coals for a flame to stand in
	_solid(Round.turned([[0.30, 0.0], [0.24, 0.07], [0.15, 0.13], [0.24, 0.20], [0.46, 0.30], [0.58, 0.44], [0.60, 0.49], [0.52, 0.47], [0.30, 0.42], [0.02, 0.41]]), "gold", p)

var gates: Array = []             # per room: {body, sheets, shut}
const GATE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float up = 1.0;
void fragment(){ vec2 p = vec2(UV.x * 3.0, UV.y * 4.0); float bars = smoothstep(0.86, 0.97, abs(fract(p.x) * 2.0 - 1.0)) + smoothstep(0.92, 0.99, abs(fract(p.y) * 2.0 - 1.0)) * 0.7;
 float run = 0.5 + 0.5 * sin(p.y * 5.0 + TIME * 2.0 + sin(p.x * 3.0) * 1.2); float edge = smoothstep(0.25, 0.0, UV.y) + smoothstep(0.8, 1.0, UV.y);
 ALBEDO = mix(col.rgb, vec3(1.0), clamp(bars * 0.5, 0.0, 1.0)); float near = smoothstep(1.5, 11.0, -VERTEX.z);   // clear when you stand waiting behind it, plain to see from across the field
 float lip = (1.0 - smoothstep(0.0, 0.05, abs(UV.y - up))) * step(up, 0.995) * step(0.005, up);
 ALPHA = clamp((0.10 + 0.08 * run) * mix(0.22, 1.0, near) + bars * mix(0.24, 0.42, near) + edge * mix(0.12, 0.3, near) + lip * 0.8, 0.0, 0.8) * step(UV.y, up + 0.02 * step(up, 0.995) * step(0.005, up)); }"   # a grille of light: you see the field through it, and it sinks away when the horn sounds
const DOOR := 64                   # doors stop sight and leaps; who may walk or shoot through is told by the barrier layers
const DOOR_H := 4.2
const GOLD := Color(1, 0.82, 0.45)
func _front(k: int) -> Array:   # the open sides of a room, each a run of squares: [middle of the edge, way out, is it a doorway]
	var out := []
	for d: Vector2i in DIR.values():
		var edge := []
		for x: Vector2i in room_at: if room_at[x] == k and not at(x.x + d.x, x.y + d.y) in ["S", "s", "#"]: edge.append(x)
		edge.sort_custom(func(a, b): return a.y * 1000 + a.x < b.y * 1000 + b.x)
		var runs := []
		for x: Vector2i in edge:
			if runs.is_empty() or absi(runs[-1][-1].x - x.x) + absi(runs[-1][-1].y - x.y) != 1: runs.append([])
			runs[-1].append(x)
		for run in runs:
			var n: int = run.size(); var line := []
			for i in n: line.append([pos(run[i].x + d.x * 0.5, run[i].y + d.y * 0.5), d, n < 5 or not (i == 0 or i == n - 1 or n % 2 == 1 and i == n / 2 or n == 8 and i in [3, 4])])
			out.append(line)
	out.sort_custom(func(a, b): return a.size() > b.size())   # the great door first, the way round after it
	return out
func way_round(p: Vector3) -> Vector3:   # from inside a room: just outside its other door
	var k: int = room_at.get(cell(p), -1); var f: Array = _front(k) if k >= 0 else []
	return Vector3.INF if f.size() < 2 else (f[1][0][0] + f[1][-1][0]) * 0.5 + Vector3(f[1][0][1].x, 0, f[1][0][1].y) * 2.6

func _rooms(body: StaticBody3D, walk: PackedVector3Array) -> void:   # where a team starts is a closed room: a roof, a front wall, and doorways of light
	var add := func(size: Vector3, mid: Vector3, n: String, dye: Color, blocks_way: bool):
		var bx := BoxShape3D.new(); bx.size = size; var cs := CollisionShape3D.new(); cs.shape = bx; cs.position = mid; body.add_child(cs)
		if blocks_way:
			var h_ := size * 0.5; var at_ := [mid + Vector3(-h_.x, 0, -h_.z), mid + Vector3(h_.x, 0, -h_.z), mid + Vector3(h_.x, 0, h_.z), mid + Vector3(-h_.x, 0, h_.z)]
			for i in 4:
				var a: Vector3 = at_[i]; var b: Vector3 = at_[(i + 1) % 4]; var u := Vector3.UP * h_.y
				walk.append_array([a - u, b - u, b + u, a - u, b + u, a + u])
		if not Fx.off: _box(size, n, mid, dye)
	for k in spawns.size():
		var lo := Vector3.INF; var hi := -Vector3.INF
		for p: Vector3 in spawns[k]: lo = lo.min(p); hi = hi.max(p)
		var stone := _room_stone(spawns[k]); var tint := Color.WHITE
		if stone == "hall_side": stone = "rock_side_4"; tint = HALL
		var mid := (lo + hi) * 0.5; var size := hi - lo + Vector3(T, 0, T)
		add.call(Vector3(size.x, tall - 4.9, size.z), mid + Vector3.UP * (tall + 4.9) * 0.5, stone, tint, false)
		var sides := _front(k); var all := []
		for run in sides: all.append_array(run)
		for f in all:
			var d: Vector2i = f[1]; var p: Vector3 = f[0] - Vector3(d.x, 0, d.y) * 0.45; var wide := Vector3(T, 1, 0.9) if d.x == 0 else Vector3(0.9, 1, T)
			if f[2]: add.call(wide * Vector3(1, tall - DOOR_H, 1), p + Vector3.UP * (tall + DOOR_H) * 0.5, stone, tint, false)
			else: add.call(wide * Vector3(1, tall, 1), p + Vector3.UP * tall * 0.5, stone, tint, true)
			if not f[2] and not Fx.off: _box(Vector3(0.9, DOOR_H + 0.5, 0.5) if d.x == 0 else Vector3(0.5, DOOR_H + 0.5, 0.9), "gate_marble", f[0] + Vector3(d.x, 0, d.y) * 0.12 + Vector3.UP * (DOOR_H + 0.5) * 0.5)
		var lamp := 0
		for x: Vector2i in room_at:
			if room_at[x] != k or at(x.x, x.y) != "s": continue
			add.call(Vector3(T, tall - 4.9, T), pos(x.x, x.y, (tall + 4.9) * 0.5), stone, tint, false); lamp += 1
			if lamp % 6 == 3 and not Fx.off: var l := OmniLight3D.new(); l.position = pos(x.x, x.y, 3.2); l.omni_range = 7.0; l.light_energy = 1.4; l.light_color = Color(1, 0.88, 0.7); add_child(l)
		if Fx.off: continue
		for front in sides:
			var f0: Vector3 = front[0][0]; var f1: Vector3 = front[-1][0]; var dd: Vector2i = front[0][1]
			_box(Vector3(absf(f1.x - f0.x) + T, 0.5, 0.7) if dd.x == 0 else Vector3(0.7, 0.5, absf(f1.z - f0.z) + T), "gate_marble", (f0 + f1) * 0.5 + Vector3(dd.x, 0, dd.y) * 0.14 + Vector3.UP * (DOOR_H + 0.25))
			if look == "jungle": _put("serpent_head", (f0 + f1) * 0.5 + Vector3(dd.x, 0, dd.y) * 0.75 + Vector3.UP * (DOOR_H + 0.5), yaw_to(Vector3.ZERO, Vector3(dd.x, 0, dd.y)), 1.35)
		if info.get("smooth", false): Room.furnish(self, k)
		for u in [-0.28, 0.28]:   # it is lit from within, or the roof would leave it black
			var l := OmniLight3D.new(); l.position = mid + (Vector3(size.x, 0, 0) if size.x > size.z else Vector3(0, 0, size.z)) * u + Vector3.UP * 3.4; l.omni_range = 9.0; l.light_energy = 1.5; l.light_color = Color(1, 0.88, 0.7); add_child(l)
func _room_stone(room: Array) -> String:
	var in_: Vector2i = cell(room[0]); if _hall(in_.x, in_.y, 1): return "hall_side"
	for p: Vector3 in room:
		for d: Vector2i in DIR.values():
			var c := cell(p) + d
			if at(c.x, c.y) == "#": return side_tex(c.x, c.y)
	return "gate_marble"

func _make_gates() -> void:
	for k in spawns.size():
		var body := StaticBody3D.new(); body.collision_layer = 1 | DOOR; add_child(body); var sheets := []
		var all := []
		for run in _front(k): all.append_array(run)
		for f in all:
			if not f[2]: continue
			var d: Vector2i = f[1]; var p: Vector3 = f[0] - Vector3(d.x, 0, d.y) * 0.45
			var bx := BoxShape3D.new(); bx.size = Vector3(T, DOOR_H + 0.4, 0.3) if d.x == 0 else Vector3(0.3, DOOR_H + 0.4, T); var cs := CollisionShape3D.new(); cs.shape = bx; cs.position = p + Vector3.UP * bx.size.y * 0.5; body.add_child(cs)
			if Fx.off: continue
			var q := QuadMesh.new(); q.size = Vector2(T, DOOR_H); var mi := MeshInstance3D.new(); mi.mesh = q; var m := ShaderMaterial.new(); m.shader = Fx._shader("gate", GATE); mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = p + Vector3.UP * DOOR_H * 0.5; mi.rotation.y = 0.0 if d.x == 0 else PI * 0.5; add_child(mi); sheets.append(mi)
		gates.append({"body": body, "sheets": sheets, "state": -9, "col": Color.WHITE})
func _gates(dt: float) -> void:   # shut to all before the horn, and to everyone in a room nobody uses. Otherwise open to the team whose room it is, and a wall to the other
	for k in gates.size():
		var gate: Dictionary = gates[k]; var mine := -1
		for team in 2: if room_for(team, match_.point) == k: mine = team
		var shut: bool = match_.state == Match.READY and (match_.mode != "siege" or mine == match_.attack)
		var now := -2 if shut else mine
		if now != gate.state:
			gate.state = now; gate.body.collision_layer = 1 | DOOR if shut else DOOR | (Match.barrier_bit(mine) if mine >= 0 else Match.barrier_bit(0) | Match.barrier_bit(1))
		var want := GOLD if shut else Color(0.7, 0.7, 0.78) if mine < 0 else side_col(mine)
		if want != gate.col:
			var horn: bool = gate.col == GOLD and not shut and not gate.sheets.is_empty(); gate.col = want
			for s: MeshInstance3D in gate.sheets:
				var m: ShaderMaterial = s.material_override
				if not horn: m.set_shader_parameter("col", want); m.set_shader_parameter("up", 1.0); continue
				var tw := s.create_tween()   # the golden grille is drawn up out of the way, and the team's own light falls into its place
				tw.tween_method(func(x): m.set_shader_parameter("up", x), 1.0, 0.0, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
				tw.tween_callback(m.set_shader_parameter.bind("col", want)); tw.tween_interval(0.35)
				tw.tween_method(func(x): m.set_shader_parameter("up", x), 0.0, 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func _through(f: Fighter) -> void:   # whoever is in a room may always walk out of it
	var p := f.global_position; var c := cell(p); var in_: bool = room_at.has(c)
	if not in_ and f.indoors:
		for d: Vector2i in DIR.values():
			var o := cell(p + Vector3(d.x, 0, d.y) * (f.d.r + 0.6))
			if room_at.has(o): in_ = true
	if in_ != f.indoors: f.indoors = in_; f.collision_mask = 1 if in_ else 1 | Match.barrier_bit(1 - f.team)

func light(i: int, team: int, lit: bool) -> void:
	Net.sure("light", [match_.point, i, team, lit])
	if flames.is_empty(): return
	var f: Dictionary = flames[i]
	var c := Color(1, 0.92, 0.7)
	if team >= 0: c = side_col(team)
	f.ring.material_override.set_shader_parameter("col", c); f.ring.visible = i == match_.point
	Fx.fire_col(f.fire, c); f.fire.visible = lit or team >= 0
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
float oval(vec2 p, vec2 at, vec2 r, float a){ p -= at; p = vec2(cos(a) * p.x + sin(a) * p.y, cos(a) * p.y - sin(a) * p.x) / r; return (length(p) - 1.0) * min(r.x, r.y); }
vec3 moon(vec3 d){ vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), orb)); vec3 y = cross(orb, x); vec2 p = vec2(dot(d, x), dot(d, y)) / sqrt(1.0 - disc * disc); float r = length(p); vec2 q = p * (1.0 + 0.35 * r * r);   // rounder towards the rim
 float n = fbm(q * 5.0 + 3.0); vec2 w = p + (vec2(n, fbm(q * 5.0 + 11.0)) - 0.5) * 0.10;
 float hare = min(oval(w, vec2(0.12, -0.24), vec2(0.38, 0.27), -0.75), oval(w, vec2(-0.20, 0.12), vec2(0.20, 0.155), 0.25)); hare = min(hare, min(oval(w, vec2(-0.08, 0.42), vec2(0.27, 0.075), 1.25), oval(w, vec2(0.10, 0.35), vec2(0.27, 0.07), 0.8))); hare = min(hare, min(oval(w, vec2(0.46, -0.36), vec2(0.09), 0.0), oval(w, vec2(-0.30, -0.22), vec2(0.24, 0.07), 0.35)));   // the Jade Rabbit
 hare = min(hare, min(oval(w, vec2(-0.56, -0.40), vec2(0.13, 0.15), 0.0), oval(w, vec2(-0.52, -0.10), vec2(0.035, 0.24), -0.15)));   // and its mortar
 vec3 pale = mix(vec3(1.0, 0.98, 0.90), vec3(0.86, 0.87, 0.95), smoothstep(0.35, 0.68, n)); vec3 c = mix(pale, vec3(0.63, 0.66, 0.84), smoothstep(0.012, -0.012, hare) * 0.80);
 for (int i = 0; i < 9; i++) { float f = float(i); vec2 at = vec2(sin(f * 2.4 + 0.7), cos(f * 2.4 + 0.7)) * (0.52 + 0.40 * fract(f * 0.618)); float k = 0.035 + 0.055 * fract(f * 0.37); float e = length(q - at) / k; if (hare < 0.05) e = 9.0; c = mix(c, vec3(0.74, 0.76, 0.90), smoothstep(1.0, 0.86, e) * 0.75); c = mix(c, vec3(1.0), smoothstep(0.18, 0.0, abs(e - 1.08)) * 0.55); }
 return c * mix(1.0, 0.80, smoothstep(0.65, 1.0, r)); }
void sky(){ vec3 d = EYEDIR; float y = clamp(d.y, 0.0, 1.0); vec3 c = mix(low, top, pow(y, 0.55));
 vec2 u = d.xz / max(d.y, 0.06); vec2 m = u * 0.55 + vec2(TIME * 0.006, 0.0); float n = fbm(m); float cl = smoothstep(0.50, 0.68, n) * smoothstep(0.04, 0.22, d.y) * clouds; float lit = smoothstep(-0.10, 0.16, n - fbm(m + vec2(0.16, -0.12))); vec3 puff = mix(mix(low, top, 0.35), mix(low, vec3(1.0), 0.75 * (1.0 - stars)), 0.35 + 0.65 * lit); c = mix(c, puff, cl * 0.88);
 if (aurora > 0.0) for (int i = 0; i < 2; i++) { float k = float(i); float w = d.x * (2.6 + k) + d.z * 1.4 + k * 2.0; float mid = 0.42 + k * 0.2 + 0.09 * sin(w * 2.0 + TIME * 0.08) + 0.04 * sin(w * 5.0 - TIME * 0.13);
  float band = smoothstep(0.0, 0.03, d.y - mid) * smoothstep(0.26, 0.0, d.y - mid) * (0.6 + 0.4 * sin(w * 22.0 + TIME * 0.3)); c += mix(vec3(0.25, 0.95, 0.6), vec3(0.5, 0.45, 1.0), clamp((d.y - mid) * 5.0, 0.0, 1.0)) * band * aurora; }
 vec3 g = floor(EYEDIR * 220.0); c += stars * step(0.9982, h(g)) * smoothstep(0.02, 0.3, EYEDIR.y) * (0.6 + 0.4 * sin(TIME * 1.5 + h(g + 1.0) * 30.0));
 float s = dot(EYEDIR, length(orb) > 0.5 ? orb : LIGHT0_DIRECTION); vec3 face = sun; if (disc < 0.99) { face = moon(EYEDIR); c += sun * 0.30 * exp(-max(acos(clamp(s, -1.0, 1.0)) - acos(disc), 0.0) * 9.0); }
 c = mix(c, face, smoothstep(disc - 0.0006, disc + 0.0004, s)); c += sun * pow(max(s, 0.0), 40.0) * (disc < 0.99 ? 0.0 : 0.18); if (EYEDIR.y < 0.0) c = mix(low, low * 0.4, min(1.0, -EYEDIR.y * 3.0)); COLOR = c; }"

func _light() -> void: heavens(self, info.sky)
static func heavens(on: Node3D, heaven: String) -> void:   # the sun, the sky and the air
	var k: Array = Maps.SKIES[heaven]
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-52), deg_to_rad(35), 0)
	sun.light_color = (k[2] as Color).lerp(Color(1.0, 0.86, 0.66), 0.35 if heaven in ["day", "dusk", "gold", "jungle"] else 0.0); sun.light_energy = k[3] * (1.0 if Settings.soft else 1.45)   # a sun with shadows is laid over the rest in a brighter way
	sun.shadow_enabled = Settings.soft; sun.shadow_opacity = 0.94; sun.light_angular_distance = 0.7; sun.directional_shadow_blend_splits = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_split_1 = 0.22; sun.directional_shadow_max_distance = 70.0; sun.shadow_blur = 1.2
	on.add_child(sun)
	var we := WorldEnvironment.new(); var env := Environment.new()
	var sky := Sky.new(); var sm := ShaderMaterial.new(); sm.shader = Fx._shader("heaven", SKY)
	sm.set_shader_parameter("top", k[0]); sm.set_shader_parameter("low", k[1]); sm.set_shader_parameter("sun", k[2]); sm.set_shader_parameter("stars", 0.0 if heaven in ["day", "gold", "jungle"] else (0.4 if heaven == "dusk" else 1.0))
	sm.set_shader_parameter("aurora", 0.4 if heaven == "aurora" else 0.0)
	if heaven == "moon": sm.set_shader_parameter("disc", 0.968); sm.set_shader_parameter("orb", Vector3(0.75, 0.52, -0.55).normalized())   # the moon fills a good part of the sky
	sky.sky_material = sm; env.background_mode = Environment.BG_SKY; env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = k[4]; env.ambient_light_energy = k[5] * (0.8 if Settings.soft else 1.0)   # the shade must tell, or fighters seem to float
	env.fog_enabled = true; env.fog_light_color = k[1]; env.fog_density = 0.0030 if heaven == "jungle" else 0.0022 if heaven in ["day", "dusk", "gold", "aurora"] else 0.006; env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 5.0; env.tonemap_exposure = 1.08
	env.glow_enabled = Settings.soft; env.glow_intensity = 0.55; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true; env.adjustment_saturation = 1.12; env.adjustment_contrast = 1.04
	if Settings.soft:   # deeper shade in the corners, where the graphics card can do it
		env.ssao_enabled = true; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_power = 1.4; env.ssao_light_affect = 0.15
	we.environment = env; on.add_child(we)

func _physics_process(dt: float) -> void:
	_gates(dt)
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
