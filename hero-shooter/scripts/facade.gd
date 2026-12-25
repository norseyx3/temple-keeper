class_name Facade
## What makes a wall a building: a foot, half pillars, windows with light behind some of them, and a cornice along every top, in the style of the place.
## Only to look at. Nothing reaches further out than a fighter's own width, and nothing below the windows could be taken for a way in.
const PANE := "shader_type spatial; render_mode unshaded, shadows_disabled;
uniform int kind = 0; uniform vec4 lamp : source_color; uniform vec4 night : source_color; uniform float tall = 1.6;
float box(vec2 p, vec2 h){ vec2 d = abs(p) - h; return max(d.x, d.y); }
void fragment(){
	vec2 p = vec2(UV.x - 0.5, (0.5 - UV.y) * tall); float top = tall * 0.5; float d; float bars = 1.0;
	if (kind == 1) { d = min(box(p - vec2(0.0, top - 0.24), vec2(0.5, 0.24)), box(p + vec2(0.0, 0.2), vec2(0.27, top - 0.2))); bars = min(abs(p.x), 1.0); bars = 1.0; }   // the Maya sign of the wind
	else if (kind == 4) { d = length(p) - 0.5; vec2 q = abs(fract(p / 0.25) - 0.5) * 0.25; bars = min(0.125 - max(q.x, q.y), 1.0) * 1.6; }   // a moon door's lattice
	else if (kind == 3) { d = box(p, vec2(0.5, top)); bars = abs(mod(p.y + 9.0, 0.3) - 0.15); }   // slats of stone
	else if (kind == 5) { d = box(p, vec2(0.5, top)); bars = min(abs(p.x + p.y * 0.0), min(abs(p.y - 0.18), abs(p.y + 0.30))); }
	else { d = p.y > top - 0.5 ? length(p - vec2(0.0, top - 0.5)) - 0.5 : box(p, vec2(0.5, top)); bars = min(abs(p.x), abs(p.y - top + 0.5)); }
	if (d > 0.0) discard;
	float wide = fwidth(p.x); float line = 1.0 - smoothstep(0.03, 0.03 + wide * 1.5, bars); float deep = smoothstep(0.0, 0.09, -d) * smoothstep(-0.02, 0.28, top - p.y);
	float hot = exp(-dot(p + vec2(0.0, top * 0.35), p + vec2(0.0, top * 0.35)) * 2.2); vec3 lit = lamp.rgb * (0.42 + 0.75 * hot);
	vec3 dark = night.rgb * (0.75 + 0.5 * UV.y);
	ALBEDO = mix(mix(dark, lit, COLOR.r) * mix(0.35, 1.0, deep), night.rgb * 0.55, line * 0.85); }"
# which window, how wide and tall it is, the light behind it
const STYLE := {"olympus": [0, 1.0, 1.9, Color(1.0, 0.80, 0.48)], "asphodel": [2, 0.72, 2.0, Color(0.80, 0.72, 1.0)], "egypt": [3, 0.62, 1.7, Color(1.0, 0.80, 0.46)], "xibalba": [1, 1.15, 1.45, Color(1.0, 0.72, 0.34)],
	"moon": [4, 2.0, 1.0, Color(1.0, 0.76, 0.46)], "norse": [5, 1.05, 1.3, Color(1.0, 0.72, 0.38)]}

const PLASTER := {"egypt": ["marble_plain", Color(1.0, 0.90, 0.72), Color(0.30, 0.66, 0.62)], "asphodel": ["marble_plain", Color(0.93, 0.92, 0.97), Color(0.93, 0.92, 0.97)], "moon": ["marble_plain", Color(0.80, 0.83, 0.97), Color(0.86, 0.70, 0.40)]}   # where the half pillars and the cornice stand out from the wall behind: their stone and the two colours
static var slabs := {}
static func slab(size: Vector3) -> Mesh:   # a stone set against a wall: a face, slanted edges and four sides. There is no back, for nobody ever sees it
	var key := size.snapped(Vector3.ONE * 0.01)
	if slabs.has(key): return slabs[key]
	var h := size * 0.5; var r := minf(0.05, minf(h.x, minf(h.y, size.z)) * 0.5); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(x: float, y: float, z: float) -> Array: return [Vector3(-x, y, z), Vector3(x, y, z), Vector3(x, -y, z), Vector3(-x, -y, z)]
	var face: Array = ring.call(h.x - r, h.y - r, h.z); var edge: Array = ring.call(h.x, h.y, h.z - r); var foot: Array = ring.call(h.x, h.y, -h.z); var out := [Vector3.UP, Vector3.RIGHT, Vector3.DOWN, Vector3.LEFT]
	var quad := func(q: Array, n: Array) -> void:
		for i in [0, 1, 2, 0, 2, 3]: st.set_color(Color.WHITE); st.set_normal(n[i]); st.add_vertex(q[i])
	quad.call(face, [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	for i in 4:
		var j := (i + 1) % 4; var o: Vector3 = out[i]; var soft := (o + Vector3.BACK * 2.0).normalized(); var hard := (o * 2.0 + Vector3.BACK).normalized()
		quad.call([edge[i], edge[j], face[j], face[i]], [hard, hard, soft, soft]); quad.call([foot[i], foot[j], edge[j], edge[i]], [o, o, o, o])
	var m := st.commit(); slabs[key] = m; return m

static func raise(a: Arena) -> void:
	if not STYLE.has(a.look): return
	var how: Array = STYLE[a.look]; var c: Array = PLASTER.get(a.look, [Arena.COVER[a.look][0], Arena.COVER[a.look][1].darkened(0.07), Arena.COVER[a.look][1].darkened(0.07)]); var stone: Color = c[1]; var trim := stone; var crest: Color = c[2]   # one colour for all of it: the shapes tell the parts apart, and it is drawn in one go
	var i := 0
	var pane := ShaderMaterial.new(); pane.shader = Fx._shader("pane", PANE); pane.set_shader_parameter("kind", how[0]); pane.set_shader_parameter("tall", how[2] if how[0] != 4 else 1.0)
	pane.set_shader_parameter("lamp", how[3]); pane.set_shader_parameter("night", Color(0.10, 0.11, 0.17) if a.look != "olympus" else Color(0.17, 0.19, 0.27))
	for s: Dictionary in _faces(a):
		var long: float = s.a.distance_to(s.b); var mid: Vector3 = (s.a + s.b) * 0.5; var out: Vector3 = s.out; var b := Basis(Vector3.UP.cross(out), Vector3.UP, out); var high: float = s.top - s.low
		var bar := func(size: Vector3, x: float, y: float, dye: Color) -> void:
			var m := a._solid(slab(size), c[0], mid + b * Vector3(x, 0, size.z * 0.5 - 0.02) + Vector3.UP * y, dye); m.basis = b; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var more: float = 0.32 * (int(s.ends[0]) + int(s.ends[1])); var off: float = 0.16 * (int(s.ends[1]) - int(s.ends[0]))
		if not s.wall:   # a gallery or a tall block: a foot and half pillars up to its own edge
			if not s.foot or long < 3.5: continue
			var n := maxi(1, roundi(long / 4.0)); var gap: float = 0.55 if s.high_block else 0.27; bar.call(Vector3(long, 0.4, 0.12), 0.0, s.low + 0.2, trim)
			for k in n + 1: var x := clampf(k * long / n, 0.3, long - 0.3) - long * 0.5; bar.call(Vector3(0.5, high - 0.4 - gap, 0.14), x, s.low + (high - 0.4 - gap) * 0.5 + 0.4, trim); bar.call(Vector3(0.66, 0.2, 0.2), x, s.top - gap - 0.09, trim)
			continue
		bar.call(Vector3(long + more, 0.36, 0.36), off, s.top - 0.10, crest); bar.call(Vector3(long + more * 0.5, 0.2, 0.2), off * 0.5, s.top - 0.36, stone)
		if s.foot: bar.call(Vector3(long + more * 0.4, 0.5, 0.15), off * 0.4, s.low + 0.25, trim)
		if s.slant or long < 3.5: continue
		var many := maxi(1, roundi(long / 4.0)); var wide := long / many; var free := func(x: float, near: float) -> bool: return not a.hung.any(func(q): return absf((q - mid).dot(out)) < 0.6 and absf((q - mid).dot(b.x) - x) < near)
		for k in many + 1:
			var x := clampf(k * wide, 0.10 if s.ends[0] else 0.34, long - (0.10 if s.ends[1] else 0.34)) - long * 0.5   # at a free corner the two sides' pillars close into one
			if not s.foot or high < 5.0 or not free.call(x, 2.3): continue
			bar.call(Vector3(0.56, high - 0.9, 0.2), x, s.low + (high - 0.9) * 0.5 + 0.45, stone); bar.call(Vector3(0.74, 0.62, 0.27), x, s.low + 0.31, trim); bar.call(Vector3(0.74, 0.24, 0.28), x, s.top - 0.56, trim)
		for k in many:
			i += 1; var x := (k + 0.5) * wide - long * 0.5
			if high < 3.0 or not free.call(x, 2.6): continue
			if (high < 5.0 or how[0] == 4) and i % 2: continue
			_window(a, how, Transform3D(b, mid + b.x * x + Vector3.UP * (s.top - (2.05 if high >= 5.0 else 1.9))), c[0], trim, pane, i * 7 % 5 < 3)

static func _window(a: Arena, how: Array, at: Transform3D, stone: String, dye: Color, pane: Material, lit: bool) -> void:
	var w: float = how[1]; var t: float = how[2]
	if how[0] == 4: t = w
	var q := QuadMesh.new(); q.size = Vector2(w, t); var arr := q.get_mesh_arrays(); var cols := PackedColorArray(); cols.resize(4); cols.fill(Color.WHITE if lit else Color.BLACK); arr[Mesh.ARRAY_COLOR] = cols
	var glass := ArrayMesh.new(); glass.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var g := MeshInstance3D.new(); g.mesh = glass; g.material_override = pane; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_to_group("wide"); g.transform = at * Transform3D(Basis(), Vector3(0, 0, 0.03)); a.add_child(g)
	var put := func(size: Vector3, x: float, y: float, lean := 0.0) -> void:
		var m := a._solid(slab(size), stone, Vector3.ZERO, dye); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transform = at * Transform3D(Basis(Vector3.BACK, lean), Vector3(x, y, size.z * 0.5 - 0.02))
	var hw := w * 0.5; var ht := t * 0.5
	if how[0] == 4:
		var ring := TorusMesh.new(); ring.inner_radius = hw - 0.04; ring.outer_radius = hw + 0.16; ring.rings = 24; ring.ring_segments = 6
		var m := a._solid(ring, stone, Vector3.ZERO, dye); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transform = at * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.06)); return
	put.call(Vector3(w + 0.5, 0.16, 0.26), 0.0, -ht - 0.07)
	if how[0] in [0, 2]:   # an arch of cut stones
		for s in [-1, 1]: put.call(Vector3(0.17, t - hw, 0.17), s * (hw + 0.07), -hw * 0.5)
		for k in 7: var u := (k + 0.5) / 7.0 * PI; put.call(Vector3(0.17, (hw + 0.16) * PI / 7.0, 0.24 if k == 3 else 0.17), cos(u) * (hw + 0.07), ht - hw + sin(u) * (hw + 0.07), u)
	elif how[0] == 1:
		put.call(Vector3(w + 0.6, 0.24, 0.24), 0.0, ht + 0.11)
		for s in [-1, 1]: put.call(Vector3(0.2, 0.62, 0.17), s * (hw + 0.08), ht - 0.29); put.call(Vector3(hw - 0.24 * w + 0.16, 0.16, 0.17), s * (hw + 0.27 * w) * 0.5, ht - 0.62); put.call(Vector3(0.16, t - 0.6, 0.17), s * (0.27 * w + 0.08), -0.3)
	elif how[0] == 3:
		for s in [-1, 1]: put.call(Vector3(0.17, t, 0.17), s * (hw + 0.07), 0.0)
		put.call(Vector3(w + 0.4, 0.18, 0.2), 0.0, ht + 0.08); put.call(Vector3(w + 0.64, 0.16, 0.32), 0.0, ht + 0.24)
	else:
		for s in [-1, 1]: put.call(Vector3(0.17, t, 0.17), s * (hw + 0.07), 0.0); put.call(Vector3(hw + 0.62, 0.18, 0.24), s * (hw + 0.1) * 0.5, ht + 0.3, -s * 0.56)

static func _faces(a: Arena) -> Array:   # every upright side of a wall: its two ends, which way it looks, where it begins and stops
	var out := []
	for d: Vector2i in Arena.DIR.values():
		var side := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)].find(d); var step := Vector2i(absi(d.y), absi(d.x))
		var kind := func(x: Vector2i) -> Array:   # [top, bottom, level ground before it], or nothing
			var own := a.at(x.x, x.y); if not own in ["#", "B", "2", "3", "4", "5"] or a.covered.has([x, side]): return []
			var y := x + d; var ch := a.at(y.x, y.y)
			if y.x < 0 or y.y < 0 or y.x >= a.cols or y.y >= a.rows or ch in ["S", "s"] or a._hall(x.x, x.y, 3): return []
			var low := 0.0 if ch in ["_", "~", "b", "B", "c", "T"] or Arena.DIR.has(ch) else a.flat(y.x, y.y); var top := a._top(x.x, x.y) if own == "#" else a.flat(x.x, x.y)
			return [top, low, ch != "_" and ch != "~" and not Arena.DIR.has(ch), own == "#", own == "B"] if top - low > 2.0 else []
		for r in a.rows: for c in a.cols:
			var x := Vector2i(c, r); var k: Array = kind.call(x)
			if k.is_empty() or kind.call(x - step) == k: continue
			var n := 1
			while kind.call(x + step * n) == k: n += 1
			var o := Vector3(d.x, 0, d.y); var along := Vector3(step.x, 0, step.y); var from := a.pos(c, r) + o * Arena.T * 0.5 - along * Arena.T * 0.5; var free := func(y: Vector2i) -> bool: return a.at(y.x, y.y) != "#" or a._top(y.x, y.y) < k[0] - 1.0
			var ends := [free.call(x - step), free.call(x + step * n)]
			if Vector3.UP.cross(o).dot(along) < 0.0: ends.reverse()
			out.append({"a": from, "b": from + along * n * Arena.T, "out": o, "top": k[0], "low": k[1], "foot": k[2], "slant": false, "ends": ends, "wall": k[3], "high_block": k[4]})
	for w in a.wedges:
		if not w.kind[0] in ["#", "II", "III", "IIII"] or a._hall(w.of.x, w.of.y, 3): continue
		out.append({"a": w.a, "b": w.b, "out": w.out, "top": a._top(w.of.x, w.of.y), "low": a._top(w.cell.x, w.cell.y) if w.kind[1] in ["#", "II", "III"] else 0.0, "foot": w.kind[1] == ".", "slant": true, "ends": [false, false], "wall": true})
	return out
