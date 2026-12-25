class_name Garnish
## What grows or stands on the walls of an arena. Only on top of them or flat against the side that faces the camera,
## never on the floor, small enough to hide nobody, and in quieter colours than any champion.

const LEAF := [Vector2(0, 0), Vector2(0.42, 0.22), Vector2(0.5, 0.55), Vector2(0.26, 0.8), Vector2(0, 1.0), Vector2(-0.26, 0.8), Vector2(-0.5, 0.55), Vector2(-0.42, 0.22)]
const GREEN := {   # leaf, leaf in the light, stalk
	"olympus": [Color(0.24, 0.36, 0.20), Color(0.42, 0.52, 0.28), Color(0.34, 0.28, 0.2)],
	"xibalba": [Color(0.14, 0.32, 0.24), Color(0.24, 0.46, 0.30), Color(0.26, 0.22, 0.18)],
	"asphodel": [Color(0.30, 0.34, 0.44), Color(0.46, 0.50, 0.60), Color(0.3, 0.27, 0.36)],
	"kunlun": [Color(0.20, 0.38, 0.30), Color(0.36, 0.54, 0.38), Color(0.32, 0.25, 0.2)],
	"duat": [Color(0.22, 0.36, 0.26), Color(0.44, 0.52, 0.30), Color(0.40, 0.31, 0.22)],
	"yggdrasil": [Color(0.17, 0.27, 0.25), Color(0.30, 0.40, 0.34), Color(0.26, 0.20, 0.18)],
}
var st := SurfaceTool.new()
var dice := RandomNumberGenerator.new()
var any := false
var own: Array
var pivot := Vector3.ZERO
var large := 1.0
var shade := 1.0
static var paint: StandardMaterial3D

static var kept := {}   # an arena always grows the same: the second visit finds it ready
static func _plant(node: Node3D, mesh: Mesh) -> MeshInstance3D:
	if mesh == null: return null
	if paint == null: paint = StandardMaterial3D.new(); paint.vertex_color_use_as_albedo = true; paint.vertex_color_is_srgb = true; paint.roughness = 1.0; paint.metallic_specular = 0.0; paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = paint; node.add_child(mi); return mi
static func dress(node: Node3D, theme: String, map: MapData, cells: Array, wide: float, high: float, ground: Color) -> void:   # one mesh for a whole block
	var key := hash([theme, cells, wide, high])
	if key in kept: var was := _plant(node, kept[key]); if was: was.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if key in kept: return
	var g := Garnish.new(); g.st.begin(Mesh.PRIMITIVE_TRIANGLES); g.own = GREEN[theme]
	for q: Vector2i in cells:
		var twin := Vector2i(map.cols - 1 - q.x, map.rows - 1 - q.y); var first := q if q < twin else twin   # both halves of an arena wear the same
		g.dice.seed = hash(first) + theme.hash(); var p := map.pos(q.x, q.y); var turn := 1.0 if q == first else -1.0
		var roll := g.dice.randf(); var off := Vector2(g.dice.randf_range(-0.35, 0.35), g.dice.randf_range(-0.3, 0.2)) * turn
		if roll < 0.62:
			var at := Vector3(p.x + off.x, high, p.y + off.y); g.pivot = at; g.large = 1.4; g.disc(at + Vector3.UP * 0.012, 0.38, ground.darkened(0.4))
			g.call(theme, at, roll / 0.62); g.large = 1.0
		if map.at(q.x, q.y + 1) != "#" and g.dice.randf() < 0.6: g.call("icicles" if theme == "yggdrasil" else "creeper", Vector3(p.x, high, p.y + wide + 0.13), wide)
	if g.any: g.st.generate_normals()
	kept[key] = g.st.commit() if g.any else null; var mi := _plant(node, kept[key]); if mi: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---- shapes
func tri(a: Vector3, b: Vector3, c: Vector3, k: Array) -> void:
	any = true
	for q in [[a, k[0]], [b, k[1]], [c, k[2]]]: st.set_color(Color(q[1].r * shade, q[1].g * shade, q[1].b * shade)); st.add_vertex(pivot + (q[0] - pivot) * large)
func leaf(at: Vector3, way: Vector3, up: Vector3, size: float, c: Color, lit: Color) -> void:   # folded a little along the middle
	st.set_smooth_group(-1); var side := way.cross(up).normalized(); var mid := at + way * size * 0.5 - up * size * 0.06
	for i in LEAF.size():
		var a: Vector2 = LEAF[i]; var b: Vector2 = LEAF[(i + 1) % LEAF.size()]
		var f := func(v: Vector2) -> Vector3: return at + (side * v.x * 0.9 + way * v.y + up * absf(v.x) * 0.22) * size
		tri(mid, f.call(a), f.call(b), [c, c.lerp(lit, a.y), c.lerp(lit, b.y)])
func turned(at: Vector3, line: Array, n := 14) -> void:   # line: [how far out, how high, colour]
	st.set_smooth_group(0)
	for i in line.size() - 1:
		var u: Array = line[i]; var w: Array = line[i + 1]
		for k in n:
			var a := TAU * k / n; var b := TAU * (k + 1) / n; var da := Vector3(cos(a), 0, sin(a)); var db := Vector3(cos(b), 0, sin(b)); var up := Vector3.UP
			var p := [at + da * u[0] + up * u[1], at + db * u[0] + up * u[1], at + db * w[0] + up * w[1], at + da * w[0] + up * w[1]]
			tri(p[0], p[2], p[1], [u[2], w[2], u[2]]); tri(p[0], p[3], p[2], [u[2], w[2], w[2]])
func disc(at: Vector3, r: float, c: Color) -> void:
	for k in 16: var a := TAU * k / 16; var b := TAU * (k + 1) / 16; tri(at, at + Vector3(cos(b), 0, sin(b)) * r, at + Vector3(cos(a), 0, sin(a)) * r, [c, c, c])
func blob(at: Vector3, r: Vector3, low: Color, lit: Color) -> void:
	st.set_smooth_group(0); var R := 6; var N := 12
	var f := func(i: int, k: int) -> Array: var v := PI * i / R; var a := TAU * k / N; var y := -cos(v); return [at + Vector3(sin(v) * cos(a) * r.x, y * r.y, sin(v) * sin(a) * r.z), low.lerp(lit, clampf(y * 0.5 + 0.5, 0, 1))]
	for i in R: for k in N:
		var a: Array = f.call(i, k); var b: Array = f.call(i, k + 1); var c: Array = f.call(i + 1, k + 1); var d: Array = f.call(i + 1, k)
		tri(a[0], c[0], b[0], [a[1], c[1], b[1]]); tri(a[0], d[0], c[0], [a[1], d[1], c[1]])
func stalk(a: Vector3, b: Vector3, r: float, c: Color) -> void:
	st.set_smooth_group(0); var d := (b - a).normalized(); var x := d.cross(Vector3.BACK if absf(d.z) < 0.9 else Vector3.RIGHT).normalized(); var z := d.cross(x)
	for k in 6:
		var u := x * cos(TAU * k / 6) + z * sin(TAU * k / 6); var w := x * cos(TAU * (k + 1) / 6) + z * sin(TAU * (k + 1) / 6)
		tri(a + u * r, b + w * r * 0.7, a + w * r, [c, c, c]); tri(a + u * r, b + u * r * 0.7, b + w * r * 0.7, [c, c, c])
func blade(at: Vector3, out: Vector3, rise: float, size: float, c: Color, lit: Color) -> void:   # a broad leaf that rises, bends over and hangs its tip, folded along the middle
	var side := out.cross(Vector3.UP).normalized(); var pts := []; var p := at; var tilt := rise
	for i in 7: pts.append([p, tilt, sin(PI * pow(i / 6.0, 0.72)) * size * 0.27]); p += (out * cos(tilt) + Vector3.UP * sin(tilt)) * size / 6.0; tilt -= (0.14 + 0.07 * i) * (0.6 + rise * 0.45)
	for s in [-1.0, 1.0]:
		st.set_smooth_group(0 if s < 0.0 else 1); var tone := 0.0 if s * side.x < 0.0 else 0.22   # one half of the leaf catches the light
		for i in 6:
			var u: Array = pts[i]; var w: Array = pts[i + 1]; var nu: Vector3 = -out * sin(u[1]) + Vector3.UP * cos(u[1]); var nw: Vector3 = -out * sin(w[1]) + Vector3.UP * cos(w[1])
			var a: Vector3 = u[0] + side * s * u[2] + nu * u[2] * 0.35; var b: Vector3 = w[0] + side * s * w[2] + nw * w[2] * 0.35
			var cu := c.lerp(lit, clampf(i / 6.0 * 0.85 + tone, 0, 1)); var cw := c.lerp(lit, clampf((i + 1) / 6.0 * 0.85 + tone, 0, 1))
			if s > 0.0: tri(u[0], a, b, [cu, cu, cw]); tri(u[0], b, w[0], [cu, cw, cw])
			else: tri(u[0], b, a, [cu, cw, cu]); tri(u[0], w[0], b, [cu, cw, cw])
func tuft(at: Vector3, n: int, size: float) -> void:   # leaves out of one spot: a wide ring that bends to the ground, and a few young ones upright in the middle
	var inner := n / 3; var outer := n - inner; var turn := dice.randf() * TAU
	for i in outer: var a := turn + TAU * i / outer + dice.randf_range(-0.18, 0.18); blade(at, Vector3(cos(a), 0, sin(a)), dice.randf_range(0.75, 1.0), size * dice.randf_range(1.05, 1.35), own[0].darkened(0.12), own[0].lerp(own[1], 0.75))
	for i in inner: var a := turn + 0.5 + TAU * i / inner + dice.randf_range(-0.3, 0.3); blade(at, Vector3(cos(a), 0, sin(a)), dice.randf_range(1.2, 1.35), size * dice.randf_range(0.9, 1.1), own[0], own[1])
func creeper(at: Vector3, wide: float) -> void:   # over the edge and down the side that faces the camera
	for s in dice.randi_range(3, 4):
		var x := dice.randf_range(-0.75, 0.75) * wide; var long := dice.randf_range(0.7, 1.9); var n := int(long / 0.15); var from := at + Vector3(x, 0.03, -0.4)
		for i in 3: leaf(from + Vector3(dice.randf_range(-0.1, 0.1), 0.02, i * 0.13), Vector3(dice.randf_range(-0.8, 0.8), 0.15, 1).normalized(), Vector3.UP, 0.26, own[0], own[1])
		var last := at + Vector3(x, 0, 0.04)
		for i in n:
			var k := float(i) / n; var p := at + Vector3(x + 0.12 * sin(i * 0.8 + x * 9.0), -i * 0.15, 0.05 if i * 0.15 < 0.5 else -0.09); if i: stalk(last, p, 0.018, own[2])
			var way := Vector3(0.9 if i % 2 else -0.9, -0.75, 0.25).normalized(); leaf(p + Vector3(0, 0, 0.02), way, Vector3.BACK.slide(way).normalized(), lerpf(0.3, 0.15, k) * dice.randf_range(0.85, 1.15), own[0].lerp(own[1], k * 0.4), own[1]); last = p

func icicles(at: Vector3, wide: float) -> void:   # where the snow on top has melted and thought better of it
	var ice := Color(0.62, 0.76, 0.88); var n := dice.randi_range(5, 8)
	for i in n: var p := at + Vector3((-0.85 + 1.7 * (i + dice.randf_range(0.2, 0.8)) / n) * wide, -0.38, 0.03); var long := dice.randf_range(0.18, 0.62); turned(p - Vector3.UP * long, [[0.0, 0.0, ice.lightened(0.3)], [0.035, long * 0.4, ice.lightened(0.15)], [0.075, long, ice], [0.0, long + 0.02, ice]], 7)

# ---- what each arena has on its walls; k is a throw of the dice
func olympus(at: Vector3, k: float) -> void:
	var clay := Color(0.62, 0.34, 0.22); var dark := Color(0.2, 0.14, 0.13)
	if k < 0.5:   # an olive in a pot
		turned(at, [[0.0, 0.0, clay], [0.2, 0.0, clay.darkened(0.3)], [0.3, 0.16, clay], [0.31, 0.17, dark], [0.33, 0.26, dark], [0.33, 0.27, clay], [0.28, 0.38, clay], [0.34, 0.42, clay.lightened(0.15)], [0.33, 0.47, clay.lightened(0.15)], [0.0, 0.42, dark]])
		stalk(at + Vector3.UP * 0.4, at + Vector3(0.05, 0.75, 0), 0.05, own[2]); for i in 4: var a := TAU * i / 4 + k * 9.0; blob(at + Vector3(cos(a) * 0.17, 0.82 + 0.08 * (i % 2), sin(a) * 0.17), Vector3(0.24, 0.2, 0.24), own[0], own[1])
		tuft(at + Vector3.UP * 0.88, 9, 0.3)
	elif k < 0.78:   # an amphora, and one that fell over
		turned(at, [[0.0, 0.0, clay], [0.1, 0.0, clay], [0.11, 0.06, clay], [0.24, 0.26, clay], [0.27, 0.36, dark], [0.27, 0.46, dark], [0.24, 0.54, clay], [0.1, 0.66, clay], [0.09, 0.76, clay], [0.15, 0.82, clay.lightened(0.15)], [0.0, 0.8, dark]])
		for s in [-1, 1]: stalk(at + Vector3(0.1 * s, 0.76, 0), at + Vector3(0.25 * s, 0.66, 0), 0.025, clay); stalk(at + Vector3(0.25 * s, 0.67, 0), at + Vector3(0.24 * s, 0.52, 0), 0.025, clay)
	else: tuft(at, 11, 0.42)
func xibalba(at: Vector3, k: float) -> void:
	var bone := Color(0.72, 0.68, 0.56); var low := Color(0.42, 0.38, 0.34); var jade := Color(0.24, 0.62, 0.48)
	if k < 0.55:   # skulls, looking out
		for i in (2 if k < 0.25 else 1):
			var p := at + Vector3(0.34 * (i * 2 - 1) if k < 0.25 else 0.0, 0.2, 0.05 * i); blob(p + Vector3(0, 0.06, 0), Vector3(0.23, 0.22, 0.25), low, bone); blob(p + Vector3(0, -0.12, 0.1), Vector3(0.15, 0.1, 0.13), low, bone)
			for s in [-1, 1]: blob(p + Vector3(0.09 * s, 0.05, 0.2), Vector3(0.065, 0.07, 0.05), Color(0.08, 0.06, 0.08), Color(0.08, 0.06, 0.08)); blob(p + Vector3(0.09 * s, 0.05, 0.235), Vector3(0.032, 0.035, 0.03), jade, jade.lightened(0.3))
			for z in 4: stalk(p + Vector3(-0.075 + 0.05 * z, -0.1, 0.22), p + Vector3(-0.075 + 0.05 * z, -0.17, 0.215), 0.02, bone.lightened(0.15))
	elif k < 0.8:   # a censer of black clay with a jade rim
		turned(at, [[0.0, 0.0, low], [0.2, 0.0, Color(0.16, 0.13, 0.16)], [0.13, 0.12, Color(0.2, 0.16, 0.19)], [0.3, 0.3, Color(0.24, 0.19, 0.22)], [0.31, 0.36, jade], [0.27, 0.38, jade], [0.24, 0.33, Color(0.1, 0.07, 0.08)], [0.0, 0.32, Color(0.75, 0.28, 0.12)]])
	else: tuft(at, 9, 0.6)
func asphodel(at: Vector3, k: float) -> void:
	var white := Color(0.80, 0.80, 0.88); var heart := Color(0.62, 0.45, 0.72)
	if k < 0.7:   # the flower the meadow is named for
		tuft(at, 9, 0.4)
		for i in 4:
			var a := TAU * i / 4 + k * 7.0; var top := at + Vector3(cos(a) * 0.2, 0.5 + 0.12 * (i % 3), sin(a) * 0.2); stalk(at, top, 0.022, own[0])
			for z in 3: var c := top - Vector3(0, z * 0.13, 0); for q in 5: var b := TAU * q / 5 + z; var way := Vector3(cos(b), 0.45, sin(b)).normalized(); leaf(c, way, Vector3.UP.slide(way).normalized(), 0.15 - 0.02 * z, heart, white)
	else:   # a little oil lamp, burning blue
		turned(at, [[0.0, 0.0, own[2]], [0.16, 0.0, own[2]], [0.12, 0.06, own[2]], [0.24, 0.14, own[2].lightened(0.15)], [0.2, 0.24, own[2].lightened(0.25)], [0.07, 0.27, own[2]], [0.0, 0.26, own[2]]]); blob(at + Vector3(0, 0.38, 0), Vector3(0.07, 0.14, 0.07), Color(0.4, 0.6, 1.0), Color(0.85, 0.95, 1.0))
func kunlun(at: Vector3, k: float) -> void:
	var bark: Color = own[2]; var grey := Color(0.5, 0.52, 0.5)
	if k < 0.55:   # a small old pine in a tray
		var glaze := Color(0.24, 0.36, 0.46); turned(at, [[0.0, 0.0, glaze], [0.3, 0.0, glaze.darkened(0.3)], [0.38, 0.14, glaze], [0.42, 0.17, glaze.lightened(0.2)], [0.36, 0.18, glaze], [0.0, 0.17, Color(0.3, 0.34, 0.2)]])
		var s := 1.0 if k < 0.28 else -1.0; var p := [Vector3(0, 0.15, 0), Vector3(0.12 * s, 0.38, 0), Vector3(-0.06 * s, 0.6, 0.02), Vector3(0.05 * s, 0.82, 0)]
		for i in 3: stalk(at + p[i], at + p[i + 1], 0.06 - 0.014 * i, bark)
		for q in [[0.32, 0.46, 0.05, 0.26], [-0.3, 0.64, 0.0, 0.28], [0.08, 0.9, 0.0, 0.3], [0.02, 0.58, 0.24, 0.2]]: blob(at + Vector3(q[0] * s, q[1], q[2]), Vector3(q[3], 0.1, q[3] * 0.9), own[0], own[1])
	elif k < 0.82:   # a stone lantern
		turned(at, [[0.0, 0.0, grey], [0.22, 0.0, grey.darkened(0.3)], [0.2, 0.07, grey], [0.08, 0.1, grey], [0.08, 0.3, grey], [0.2, 0.34, grey], [0.2, 0.38, grey]], 6); turned(at, [[0.13, 0.38, Color(0.95, 0.78, 0.45)], [0.13, 0.56, Color(1.0, 0.88, 0.6)]], 6); turned(at, [[0.34, 0.54, grey.darkened(0.2)], [0.3, 0.6, grey], [0.09, 0.72, grey.lightened(0.1)], [0.05, 0.82, grey.lightened(0.1)], [0.0, 0.84, grey]], 6)
	else: for i in 3: var a := TAU * i / 3 + k * 9.0; blob(at + Vector3(cos(a) * 0.25, 0.02, sin(a) * 0.2), Vector3(0.3, 0.1, 0.26), own[0], own[1])

func papyrus(at: Vector3, n: int, tall: float) -> void:   # a stalk with a tassel on it, several times
	for i in n:
		var a := TAU * i / n + dice.randf(); var foot := at + Vector3(cos(a) * 0.13, 0, sin(a) * 0.12); var top := foot + Vector3(cos(a) * 0.3, dice.randf_range(0.75, 1.0), sin(a) * 0.22) * tall; stalk(foot, top, 0.022 * maxf(1.0, tall), own[0])
		for z in 9: var b := TAU * z / 9 + i; var way := Vector3(cos(b), 0.55 + 0.5 * (z % 2), sin(b)).normalized(); leaf(top, way, Vector3.UP.slide(way).normalized(), 0.26 * tall, own[0], own[1])
func duat(at: Vector3, k: float) -> void:
	var gold := Color(0.78, 0.58, 0.24); var night := Color(0.15, 0.14, 0.19); var lime := Color(0.68, 0.62, 0.52)
	if k < 0.36: papyrus(at, 5, 0.8)
	elif k < 0.64:   # a cat, watching the fight
		var y := Vector3.UP; turned(at, [[0.0, 0.0, lime], [0.32, 0.0, lime.darkened(0.3)], [0.32, 0.1, lime], [0.0, 0.1, lime]], 4); at += y * 0.1
		blob(at + y * 0.2, Vector3(0.19, 0.22, 0.24), night, night.lightened(0.12)); blob(at + Vector3(0, 0.4, 0.06), Vector3(0.12, 0.26, 0.13), night, night.lightened(0.14)); blob(at + Vector3(0, 0.7, 0.1), Vector3(0.14, 0.13, 0.14), night, night.lightened(0.18)); blob(at + Vector3(0, 0.66, 0.22), Vector3(0.06, 0.05, 0.06), night, night.lightened(0.18))
		turned(at + Vector3(0, 0.53, 0.08), [[0.125, 0.0, gold], [0.14, 0.03, gold.lightened(0.2)], [0.12, 0.07, gold]], 12)
		for s in [-1, 1]: tri(at + Vector3(0.03 * s, 0.8, 0.09), at + Vector3(0.13 * s, 0.77, 0.09), at + Vector3(0.1 * s, 0.97, 0.07), [night, night, night.lightened(0.2)]); blob(at + Vector3(0.055 * s, 0.72, 0.225), Vector3(0.025, 0.03, 0.02), gold, gold.lightened(0.4)); blob(at + Vector3(0.07 * s, 0.13, 0.22), Vector3(0.05, 0.14, 0.07), night, night.lightened(0.14))
	elif k < 0.86:   # jars with a head for a lid
		for i in 2:
			var p := at + Vector3(0.3 * (i * 2 - 1), 0, 0.08 * i); turned(p, [[0.0, 0.0, lime], [0.13, 0.0, lime.darkened(0.3)], [0.21, 0.28, lime], [0.22, 0.4, lime.lightened(0.08)], [0.15, 0.48, gold], [0.15, 0.52, gold], [0.0, 0.52, lime]])
			blob(p + Vector3(0, 0.62, 0.01), Vector3(0.14, 0.15, 0.14), night if i else lime.darkened(0.2), night.lightened(0.15) if i else lime.lightened(0.05)); blob(p + Vector3(0, 0.6, 0.15), Vector3(0.05, 0.05, 0.09 if i else 0.04), night if i else gold, night.lightened(0.15) if i else gold)
			if i: for s in [-1, 1]: tri(p + Vector3(0.02 * s, 0.72, 0), p + Vector3(0.12 * s, 0.7, 0), p + Vector3(0.09 * s, 0.92, 0), [night, night, night.lightened(0.2)])
	else: tuft(at, 9, 0.5)
func yggdrasil(at: Vector3, k: float) -> void:
	var snow := Color(0.86, 0.91, 0.97); var stone := Color(0.42, 0.45, 0.5); var glow := Color(0.98, 0.78, 0.4)
	if k < 0.34:   # a small stone with something cut in it
		boulder(at + Vector3(0, 0.36, 0), Vector3(0.34, 0.6, 0.2), stone.darkened(0.35), stone); blob(at + Vector3(0, 0.84, 0), Vector3(0.24, 0.07, 0.17), snow.darkened(0.1), snow)
		for q in [[0, 0.12, 0, 0.6], [0, 0.56, 0.11, 0.46], [0, 0.4, 0.11, 0.3]]: stalk(at + Vector3(q[0], q[1], 0.21), at + Vector3(q[2], q[3], 0.21), 0.022, glow)
	elif k < 0.56:   # a raven; the other one is elsewhere
		var ink := Color(0.12, 0.13, 0.19); var p := at + Vector3(0, 0.3, 0); var s := 1.0 if k < 0.45 else -1.0; blob(p, Vector3(0.17, 0.17, 0.27), ink, ink.lightened(0.16)); blob(p + Vector3(0.05 * s, 0.24, 0.17), Vector3(0.12, 0.12, 0.13), ink, ink.lightened(0.2)); turned(at, [[0.0, 0.0, stone], [0.3, 0.0, stone.darkened(0.3)], [0.26, 0.12, stone], [0.0, 0.16, snow]])
		for i in 3: leaf(p + Vector3(0.05 * (i - 1), 0.02, -0.18), Vector3(0.18 * (i - 1), -0.15, -1).normalized(), Vector3.UP, 0.3, ink, ink.lightened(0.15))
		for z in [-1, 1]: leaf(p + Vector3(0.13 * z, 0.08, 0.12), Vector3(0.12 * z, -0.15, -1).normalized(), Vector3(z, 0.3, 0).normalized(), 0.42, ink, ink.lightened(0.18)); blob(p + Vector3(0.05 * s + 0.07 * z, 0.28, 0.25), Vector3(0.02, 0.022, 0.02), glow, glow.lightened(0.4))
		tri(p + Vector3(0.05 * s - 0.04, 0.24, 0.27), p + Vector3(0.05 * s + 0.04, 0.24, 0.27), p + Vector3(0.05 * s, 0.2, 0.45), [stone.darkened(0.4), stone.darkened(0.4), stone.darkened(0.2)])
	else:   # a drift, and a sprig that came through it
		for i in 3: var a := TAU * i / 3 + k * 9.0; blob(at + Vector3(cos(a) * 0.28, 0.02, sin(a) * 0.22), Vector3(0.36, 0.14, 0.3), snow.darkened(0.16), snow)
		if k > 0.75: tuft(at + Vector3.UP * 0.08, 6, 0.34); for i in 5: var a := i * 2.4; blob(at + Vector3(cos(a) * 0.12, 0.2 + 0.04 * i, sin(a) * 0.12), Vector3.ONE * 0.045, Color(0.5, 0.14, 0.14), Color(0.72, 0.24, 0.2))

# ---- the land between the arena and the stands: trees where nobody can be hidden behind them, stones and shrubs elsewhere
static func around(view: Node3D, theme: String, slab: PackedVector2Array, rx: float, ry: float, y: float) -> void:
	var key := hash([theme, slab, rx, ry])
	if key in kept: _plant(view, kept[key]); return
	var g := Garnish.new(); g.st.begin(Mesh.PRIMITIVE_TRIANGLES); g.own = GREEN[theme]; g.dice.seed = theme.hash(); var taken: Array[Vector2] = []
	g.shade = 0.68
	for n in 900:
		if taken.size() >= 46: break
		var a := g.dice.randf() * TAU; var p := Vector2(cos(a) * (rx - 1.6), sin(a) * (ry - 1.6)) * g.dice.randf_range(0.7, 1.0); var free := INF
		for i in slab.size(): free = minf(free, Geometry2D.get_closest_point_to_segment(p, slab[i], slab[(i + 1) % slab.size()]).distance_to(p))
		if Geometry2D.is_point_in_polygon(p, slab) or free < 1.5: continue
		var tall := p.y < -4.0 and free > 1.9 and taken.size() % 2 == 0   # behind the arena as the camera sees it
		if taken.any(func(q: Vector2) -> bool: return q.distance_to(p) < (2.5 if tall else 1.7)): continue
		var by_stairs := false
		for t0: float in [PI + 0.075, TAU * 0.75 + 0.075, TAU + 0.075]: if absf(angle_difference(a, t0)) < 0.17: by_stairs = true
		if by_stairs: continue
		taken.append(p); var at := Vector3(p.x, y, p.y); g.pivot = at; g.large = g.dice.randf_range(1.1, 1.45) if tall else g.dice.randf_range(0.9, 1.25)
		if tall: g.call(theme + "_tree", at, g.dice.randf())
		else: g.call(theme + "_low", at, g.dice.randf())
	g.st.generate_normals(); kept[key] = g.st.commit(); _plant(view, kept[key])
func rock(at: Vector3, r: float, c: Color) -> void:
	for i in 3: var a := TAU * i / 3 + dice.randf(); var s := r * dice.randf_range(0.5, 1.0); boulder(at + Vector3(cos(a) * r * 0.5, s * 0.3, sin(a) * r * 0.4), Vector3(s * 1.0, s * 0.8, s * 0.85), c.darkened(0.35), c.lightened(0.08))
func boulder(at: Vector3, r: Vector3, low: Color, lit: Color) -> void:   # broken stone, as Fx.chip has it: a ball with slices taken off
	var cuts := []; for i in 8: var y := 1.0 - 2.0 * (i + 0.5) / 8.0; var a := i * 2.4 + dice.randf(); var w := sqrt(1.0 - y * y); cuts.append([Vector3(cos(a) * w, y, sin(a) * w), 0.62 + 0.24 * dice.randf()])
	st.set_smooth_group(-1); var R := 9; var N := 16
	var f := func(i: int, k: int) -> Array:
		var v := PI * i / R; var a := TAU * (k % N) / N; var d := Vector3(sin(v) * cos(a), -cos(v), sin(v) * sin(a)); var far := INF; for q in cuts: var on := d.dot(q[0]); if on > 0.05: far = minf(far, q[1] / on)
		return [at + d * far * r, low.lerp(lit, clampf(d.y * 0.5 + 0.55, 0, 1))]
	for i in R: for k in N:
		var a: Array = f.call(i, k); var b: Array = f.call(i, k + 1); var c: Array = f.call(i + 1, k + 1); var d: Array = f.call(i + 1, k)
		tri(a[0], c[0], b[0], [a[1], c[1], b[1]]); tri(a[0], d[0], c[0], [a[1], d[1], c[1]])
	st.set_smooth_group(0)
func arch(at: Vector3, way: Vector3, long: float, drop: float, n: int, size: float) -> void:   # a palm leaf: a bent rib with blades on both sides
	var last := at
	for i in range(1, n + 1):
		var k := float(i) / n; var p := at + way * long * k + Vector3.UP * (0.55 * long * k - drop * k * k); stalk(last, p, 0.035, own[2])
		var on := (p - last).normalized(); var side := on.cross(Vector3.UP).normalized()
		for s in [-1, 1]: leaf(p, (side * s * 0.9 + on * 0.7 + Vector3.DOWN * 0.35).normalized(), Vector3.UP, size * (1.15 - 0.6 * k), own[0], own[1])
		last = p

func olympus_tree(at: Vector3, k: float) -> void:
	if k < 0.72:   # a cypress
		stalk(at, at + Vector3.UP * 0.7, 0.13, own[2]); var line := []
		for i in 9: var z := i / 8.0; line.append([0.62 * sin(PI * pow(z, 0.62)) * (1.0 + 0.08 * (i % 2)) + 0.01, 0.45 + 3.7 * z, own[0].lerp(own[1], z * 0.8)])
		turned(at, line, 12)
	else:   # what is left of a column
		var m := Color(0.56, 0.55, 0.56); turned(at, [[0.0, 0.0, m], [0.6, 0.0, m.darkened(0.3)], [0.6, 0.22, m], [0.44, 0.32, m], [0.4, 1.5 + k, m], [0.36, 1.62 + k, m.lightened(0.1)], [0.0, 1.45 + k, m]], 12); turned(at + Vector3(0.95, 0, 0.3), [[0.0, 0.0, m], [0.4, 0.0, m.darkened(0.3)], [0.4, 0.42, m], [0.0, 0.42, m.lightened(0.05)]], 12)
func olympus_low(at: Vector3, k: float) -> void:
	if k < 0.55: tuft(at, 11, 0.62); tuft(at + Vector3(0.5, 0, 0.2), 8, 0.42)
	else: rock(at, 0.6, Color(0.46, 0.45, 0.48)); tuft(at + Vector3(-0.55, 0, 0.2), 7, 0.36)
func xibalba_tree(at: Vector3, k: float) -> void:
	if k < 0.65:   # a palm
		var top := at + Vector3(0.35 * sin(k * 20.0), 2.7, 0.2); var mid := at.lerp(top, 0.5) + Vector3(-0.12, 0, 0); stalk(at, mid, 0.15, own[2]); stalk(mid, top, 0.11, own[2])
		for i in 8: var a := TAU * i / 8 + k * 5.0; arch(top, Vector3(cos(a), 0, sin(a)), 1.25, 1.25, 6, 0.46)
	else:   # a carved stone with a jade face
		var s := Color(0.36, 0.33, 0.36); blob(at + Vector3(0, 0.95, 0), Vector3(0.75, 1.05, 0.55), s.darkened(0.4), s); var jade := Color(0.2, 0.46, 0.38)
		for z in [-1, 1]: blob(at + Vector3(0.26 * z, 1.2, 0.46), Vector3(0.14, 0.1, 0.08), jade, jade.lightened(0.2))
		blob(at + Vector3(0, 1.0, 0.54), Vector3(0.12, 0.2, 0.1), s, s.lightened(0.1)); blob(at + Vector3(0, 0.66, 0.5), Vector3(0.3, 0.08, 0.08), jade.darkened(0.3), jade)
func xibalba_low(at: Vector3, k: float) -> void:
	if k < 0.6: tuft(at, 10, 0.85)
	else: rock(at, 0.6, Color(0.34, 0.28, 0.3)); tuft(at + Vector3(0.5, 0, 0.25), 6, 0.5)
func asphodel_tree(at: Vector3, k: float) -> void:   # a willow with little left on it
	var top := at + Vector3(0.2, 1.9, 0); stalk(at, top, 0.2, own[2])
	for i in 8:
		var a := TAU * i / 8 + k * 4.0; var way := Vector3(cos(a), 0, sin(a)); var out_ := top + way * 0.85 + Vector3.UP * (0.75 + 0.2 * (i % 2)); stalk(top, out_, 0.09, own[2])
		for s in 2:
			var last := out_ + way * 0.3 * s
			if s: stalk(out_, last, 0.05, own[2])
			for z in 8: var p := last + Vector3(way.x * 0.05, -0.2, way.z * 0.05); stalk(last, p, 0.015, own[0]); leaf(p, (Vector3.DOWN + way * 0.5 * (1 if z % 2 else -1)).normalized(), way, 0.24, own[0], own[1]); last = p
func asphodel_low(at: Vector3, k: float) -> void:
	if k < 0.6: large *= 1.7; asphodel(at, 0.1 + k * 0.5)
	else: rock(at, 0.55, Color(0.36, 0.36, 0.46)); stalk(at + Vector3(0.1, 0, 0), at + Vector3(0.18, 1.3, 0), 0.3, Color(0.33, 0.33, 0.43))
func kunlun_tree(at: Vector3, k: float) -> void:
	if k < 0.6:   # a pine, grown the way the wind wanted
		var s := 1.0 if k < 0.3 else -1.0; var p := [Vector3.ZERO, Vector3(0.35 * s, 0.9, 0), Vector3(-0.15 * s, 1.8, 0.05), Vector3(0.2 * s, 2.7, 0)]
		for i in 3: stalk(at + p[i], at + p[i + 1], 0.2 - 0.045 * i, own[2])
		for q in [[1.0, 1.35, 0.1, 0.75], [-0.95, 1.95, 0.0, 0.8], [0.35, 3.0, 0.0, 0.95], [0.15, 2.0, 0.75, 0.6]]:
			stalk(at + Vector3(0.05 * s, q[1] - 0.35, 0), at + Vector3(q[0] * s * 0.8, q[1], q[2] * 0.8), 0.07, own[2]); blob(at + Vector3(q[0] * s, q[1], q[2]), Vector3(q[3], 0.24, q[3] * 0.85), own[0], own[1]); blob(at + Vector3(q[0] * s * 0.8, q[1] + 0.2, q[2]), Vector3(q[3] * 0.55, 0.2, q[3] * 0.5), own[0], own[1].lightened(0.06))
	else:   # bamboo
		var cane := Color(0.40, 0.50, 0.28)
		for i in 7:
			var a := TAU * i / 7 + k; var foot := at + Vector3(cos(a) * 0.35, 0, sin(a) * 0.3); var top := foot + Vector3(cos(a) * 0.3, 2.3 + 0.35 * (i % 3), sin(a) * 0.2); stalk(foot, top, 0.055, cane)
			for z in 6: var b := z * 2.1 + i; var way := Vector3(cos(b), -0.35, sin(b)).normalized(); leaf(foot.lerp(top, 0.5 + z * 0.1), way, Vector3.UP.slide(way).normalized(), 0.42, own[0], own[1])
func kunlun_low(at: Vector3, k: float) -> void:
	if k < 0.5: rock(at, 0.7, Color(0.42, 0.46, 0.46)); blob(at + Vector3(0.5, 0.05, 0.2), Vector3(0.4, 0.14, 0.32), own[0], own[1])
	else: tuft(at, 10, 0.6)
func duat_tree(at: Vector3, k: float) -> void:
	if k < 0.68:   # a date palm
		var lean := 0.4 * sin(k * 20.0); var top := at + Vector3(lean, 3.0, 0.1); var last := at
		for i in range(1, 9): var z := i / 8.0; var p := at + Vector3(lean * z * z, 3.0 * z, 0.1 * z); stalk(last, p, 0.17 - 0.05 * z, own[2].lightened(0.06 * (i % 2))); last = p
		for i in 9: var a := TAU * i / 9 + k * 5.0; arch(top, Vector3(cos(a), 0, sin(a)), 1.35, 1.35, 7, 0.4)
		for i in 5: var a := TAU * i / 5; blob(top + Vector3(cos(a) * 0.2, -0.22, sin(a) * 0.2), Vector3(0.1, 0.16, 0.1), Color(0.42, 0.22, 0.12), Color(0.62, 0.36, 0.16))
	else:   # an obelisk
		var s := Color(0.56, 0.48, 0.42); turned(at, [[0.0, 0.0, s], [0.75, 0.0, s.darkened(0.3)], [0.75, 0.3, s], [0.5, 0.34, s.darkened(0.2)], [0.36, 3.1, s.lightened(0.08)]], 4); turned(at, [[0.36, 3.1, Color(0.85, 0.64, 0.28)], [0.0, 3.6, Color(1.0, 0.85, 0.5)]], 4)
func duat_low(at: Vector3, k: float) -> void:
	if k < 0.6: papyrus(at, 6, 1.35)
	else: rock(at, 0.6, Color(0.52, 0.44, 0.38)); tuft(at + Vector3(0.5, 0, 0.2), 6, 0.45)
func yggdrasil_tree(at: Vector3, k: float) -> void:
	var snow := Color(0.84, 0.90, 0.97)
	if k < 0.75:   # a fir that has been snowed on
		stalk(at, at + Vector3.UP * 0.7, 0.16, own[2])
		for i in 5:
			var y := 0.45 + 0.68 * i; var r := 1.15 - 0.2 * i; turned(at, [[0.0, y + 0.12, own[0].darkened(0.35)], [r, y - 0.1, own[0]], [r * 0.96, y, own[1]], [r * 0.62, y + 0.34, own[1]]], 11); turned(at, [[r * 0.8, y + 0.17, snow.darkened(0.12)], [r * 0.55, y + 0.45, snow], [0.02, y + 0.98, snow]], 11)
	else:   # a standing stone
		var s := Color(0.42, 0.45, 0.52); boulder(at + Vector3(0, 1.0, 0), Vector3(0.75, 1.5, 0.45), s.darkened(0.35), s); blob(at + Vector3(0, 2.2, 0), Vector3(0.5, 0.14, 0.36), snow.darkened(0.12), snow)
		for q in [[0, 0.5, 0, 1.8], [0, 1.7, 0.3, 1.45], [0, 1.3, 0.3, 1.05]]: stalk(at + Vector3(q[0], q[1], 0.46), at + Vector3(q[2], q[3], 0.46), 0.05, Color(0.95, 0.74, 0.38))
func yggdrasil_low(at: Vector3, k: float) -> void:
	var snow := Color(0.84, 0.90, 0.97)
	if k < 0.5: rock(at, 0.6, Color(0.42, 0.45, 0.52)); blob(at + Vector3(0, 0.42, 0), Vector3(0.45, 0.12, 0.36), snow.darkened(0.12), snow)
	else: for i in 3: var a := TAU * i / 3 + k * 9.0; blob(at + Vector3(cos(a) * 0.45, 0, sin(a) * 0.35), Vector3(0.6, 0.26, 0.5), snow.darkened(0.18), snow)
