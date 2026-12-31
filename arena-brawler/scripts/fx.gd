class_name Fx
## Every visual effect, built from blocks, rings and particles. Skipped when nobody is watching (tests).
const LOOK_COL := {"dolphin": Color(0.45, 0.6, 0.95), "brokenspear": Color(0.6, 0.92, 1), "pinetrunk": Color(0.4, 0.8, 0.5), "bulltail": Color(0.78, 0.5, 0.3), "bullleg": Color(1, 0.55, 0.4), "heavenbull": Color(0.5, 0.6, 1), "breeze": Color(0.55, 0.95, 0.75), "windcoil": Color(0.55, 0.95, 0.78), "windhorse": Color(0.6, 1, 0.85), "turneddisc": Color(1, 0.82, 0.36), "redlotus": Color(1, 0.36, 0.46), "huntspear": Color(1, 0.45, 0.5), "waterlamp": Color(1, 0.7, 0.35), "huntlion": Color(1, 0.72, 0.35), "twindrop": Color(0.38, 0.72, 1), "lilyarm": Color(0.38, 0.72, 1), "dovepair": Color(1, 0.6, 0.8), "nectar": Color(1, 0.78, 0.3), "zeuseagle": Color(1, 0.75, 0.4), "omenbird": Color(0.5, 0.92, 0.7), "twinsnake": Color(0.4, 0.85, 0.5), "brightdisc": Color(1, 0.5, 0.85), "cursebowl": Color(0.5, 0.95, 0.45),
	"sliotar": Color(1, 0.85, 0.6), "scythes": Color(1, 0.35, 0.3), "gaebolg": Color(1, 0.22, 0.25), "swordlight": Color(1, 0.86, 0.45), "graillight": Color(1, 0.95, 0.72), "lance": Color(0.7, 0.85, 1), "oath": Color(0.9, 0.2, 0.25), "greenaxe": Color(0.45, 0.85, 0.35), "mau": Color(0.25, 0.85, 0.8), "wisp": Color(0.5, 0.65, 1), "redwyrm": Color(1, 0.35, 0.2), "whitewyrm": Color(0.85, 0.93, 1), "raven": Color(0.35, 0.85, 0.55), "mantle": Color(1, 0.45, 0.18), "courtrose": Color(1, 0.35, 0.45), "ricegrain": Color(1, 0.95, 0.75), "fishnet": Color(0.92, 0.84, 0.62),
	"slab": Color(0.7, 0.85, 1), "goldnet": Color(1, 0.8, 0.3), "copal": Color(0.95, 0.95, 0.9), "adder": Color(0.45, 0.8, 0.75), "javelin": Color(1, 0.5, 0.42), "valkyrie": Color(1, 0.86, 0.5), "tomoe": Color(1, 0.9, 0.35), "goldring": Color(1, 0.82, 0.3), "xiuhcoatl": Color(0.25, 0.95, 0.9), "glassknife": Color(0.55, 0.45, 0.75), "doe": Color(0.85, 0.6, 0.35), "nightowl": Color(0.95, 0.35, 0.5), "nightwind": Color(0.6, 0.45, 0.9), "imp": Color(0.9, 0.25, 0.4), "cacao": Color(0.55, 0.33, 0.2), "ball": Color(1, 0.9, 0.6), "pointer": Color(0.85, 0.75, 0.6), "stag": Color(0.7, 0.5, 0.3), "trumpeter": Color(1, 0.8, 0.3), "moment": Color(1, 0.9, 0.6), "twins": Color(0.95, 0.95, 1), "dust": Color(0.8, 0.75, 0.6), "syllable": Color(1, 0.82, 0.45), "scroll": Color(1, 0.92, 0.7), "ships": Color(0.6, 0.4, 0.3), "magpie": Color(0.9, 0.95, 1), "silver": Color(0.88, 0.94, 1), "swanpair": Color(1, 1, 1), "dreamer": Color(0.75, 0.8, 1), "wedge": Color(0.8, 0.5, 0.35), "grapes": Color(0.65, 0.25, 0.6), "tablet": Color(0.75, 0.52, 0.38), "stoneling": Color(0.75, 1, 0.3), "goose": Color(1, 0.97, 0.9), "egg": Color(1, 0.8, 0.3), "basin": Color(0.85, 0.1, 0.15), "name": Color(0.6, 1, 0.5), "coach": Color(0.6, 1, 0.5), "star8": Color(1, 0.68, 0.35), "lion": Color(1, 0.7, 0.3), "brine": Color(0.25, 0.55, 0.95), "viper": Color(0.6, 0.95, 0.4), "sting": Color(1, 0.75, 0.35), "mushussu": Color(0.4, 0.6, 1), "scorp": Color(1, 0.45, 0.25), "bullman": Color(0.9, 0.6, 0.3), "stormcrow": Color(1, 0.95, 0.5), "fishman": Color(0.4, 0.95, 0.9), "bull": Color(0.4, 0.55, 1), "sickle": Color(0.85, 0.92, 1), "ropes": Color(0.95, 0.82, 0.45), "icearrow": Color(0.62, 0.9, 1), "harpoon": Color(0.8, 0.86, 1), "blindfold": Color(0.95, 0.94, 0.88), "sunarrow": Color(1, 0.72, 0.2), "skull": Color(0.7, 1, 0.4), "dumpling": Color(1, 0.88, 0.62), "rider_night": Color(0.45, 0.35, 0.8), "rider_sun": Color(1, 0.45, 0.25), "duck": Color(1, 0.86, 0.3), "plume": Color(0.3, 0.9, 0.6), "serpent": Color(0.3, 0.9, 0.7), "moon": Color(0.82, 0.88, 1), "rabbit": Color(0.6, 0.95, 0.78), "ember": Color(1, 0.6, 0.25), "ray": Color(1, 0.88, 0.45), "sunball": Color(1, 0.62, 0.25), "scarab": Color(0.35, 0.85, 0.75), "hammer": Color(0.65, 0.8, 1), "ring": Color(1, 0.82, 0.35), "knife": Color(0.7, 1, 0.55), "coffin": Color(1, 0.6, 0.35), "wolf": Color(0.7, 0.85, 1), "coin": Color(1, 0.85, 0.4), "web": Color(0.92, 0.88, 1), "spider": Color(0.8, 0.5, 1), "boar": Color(1, 0.78, 0.25), "palm": Color(1, 0.6, 0.25), "quill": Color(1, 0.25, 0.28), "deed": Color(0.98, 0.9, 0.68), "poodle": Color(1, 0.3, 0.25), "brand": Color(0.85, 0.45, 1), "ghosthound": Color(0.75, 0.7, 1), "snowball": Color(0.88, 0.97, 1), "avalanche": Color(0.85, 0.95, 1), "king": Color(1, 0.8, 0.35), "troupe": Color(0.3, 0.95, 0.7), "feather": Color(1, 0.86, 0.65), "cat": Color(0.95, 0.85, 0.7),
	"hound": Color(0.6, 0.4, 0.9), "eagle": Color(1, 0.85, 0.5), "bat": Color(0.9, 0.35, 0.4), "drum": Color(0.95, 0.45, 0.35), "petal": Color(1, 0.55, 0.7), "butterfly": Color(1, 0.65, 0.3), "glyph": Color(0.5, 0.75, 1), "needle": Color(1, 0.4, 0.45), "cake": Color(0.98, 0.8, 0.45), "thread": Color(1, 0.3, 0.38), "owl": Color(0.8, 0.65, 0.45),
	"bolt": Color(0.65, 0.85, 1), "water": Color(0.45, 0.85, 0.9), "wave": Color(0.45, 0.85, 0.9), "firearrow": Color(1, 0.45, 0.12), "wingedsun": Color(1, 0.78, 0.25), "necklace": Color(1, 0.62, 0.15), "universering": Color(1, 0.82, 0.3), "sash": Color(1, 0.2, 0.25), "falcon": Color(0.35, 0.65, 1.0), "heavyarrow": Color(0.95, 0.75, 0.4), "dawnball": Color(1, 0.62, 0.5), "flood": Color(0.36, 0.62, 0.72), "seawall": Color(0.12, 0.32, 0.78), "songwave": Color(0.32, 0.9, 0.8), "flintknife": Color(0.75, 0.25, 0.3), "morningstar": Color(0.75, 1.0, 0.92), "arrow": Color(1, 0.9, 0.7), "spear": Color(1, 0.8, 0.5), "orb": Color(0.55, 0.95, 0.78),
	"venom": Color(0.7, 0.95, 0.35), "note": Color(0.5, 0.95, 0.8), "lullaby": Color(0.75, 0.65, 1), "rock": Color(0.75, 0.68, 0.55), "apple": Color(1, 0.82, 0.3), "soul": Color(0.75, 0.5, 1), "chain": Color(0.7, 0.65, 0.85),
	"discus": Color(1, 0.8, 0.45), "sun": Color(1, 0.75, 0.3), "chisel": Color(0.4, 0.9, 0.7), "ink": Color(0.42, 0.5, 0.95), "monkey": Color(1, 0.75, 0.3), "thorn": Color(1, 0.55, 0.75), "rot": Color(0.68, 0.88, 0.38)}
static var off := false          # headless tests
static var mats := {}
static var numbers: Callable     # the HUD takes over floating text

static func glow(c: Color, alpha := 1.0) -> StandardMaterial3D:
	alpha *= c.a
	var k := [c, alpha]
	if not mats.has(k):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(c.r, c.g, c.b, alpha)
		if alpha < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; _beside(m)
		mats[k] = m
	return mats[k]

## Nothing see-through is painted over a champion: they carry a number in the stencil (fighter_model.gd), and this only draws where there is none.
## So whoever stands in a dome, a flood or a ward keeps their own colours, and only the space round them is tinted.
const BESIDE := "\nstencil_mode read, compare_equal, 0;"
static func _beside(m: BaseMaterial3D) -> void: m.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; m.stencil_flags = BaseMaterial3D.STENCIL_FLAG_READ; m.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_EQUAL; m.stencil_reference = 0
const PASSING := 200   # small things in flight carry this one: a champion behind them needs no ghost, they are gone in a moment
static func passing(n: Node3D) -> Node3D:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		var m := mi.material_override as BaseMaterial3D
		if m == null or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.stencil_reference == PASSING: continue
		if not mats.has([m, PASSING]): var q: BaseMaterial3D = m.duplicate(); q.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; q.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE; q.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; q.stencil_reference = PASSING; mats[[m, PASSING]] = q
		mi.material_override = mats[[m, PASSING]]
	return n
static var brush: Texture2D
static func _brush(m: StandardMaterial3D) -> void:   # painted by hand like the champions, not one flat colour; tools/brush.py makes the picture
	if brush == null: brush = load("res://art/effects/brush.png")
	m.albedo_texture = brush; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * 0.9; m.albedo_color = Color(m.albedo_color * 1.12, m.albedo_color.a).clamp(); m.vertex_color_use_as_albedo = true
	if m.emission_enabled: m.emission_texture = brush; m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
static func plain(c: Color) -> StandardMaterial3D:
	var k := ["p", c]
	if not mats.has(k):
		var m := StandardMaterial3D.new(); m.albedo_color = c.darkened(0.24 * smoothstep(0.55, 1.0, c.get_luminance())); m.roughness = 1.0; m.metallic_specular = 0.1; _brush(m)   # near white is held back, or the light burns its shape away
		mats[k] = m
	return mats[k]

static func gleam(c: Color) -> StandardMaterial3D:   # bright in any light, and still round: what is thrown, conjured or alive
	if c.a < 0.99: return glow(c)
	var k := ["g", c]
	if not mats.has(k):
		var m := StandardMaterial3D.new(); var pale := smoothstep(0.7, 1.0, c.get_luminance()); m.albedo_color = c.darkened(0.2 + 0.2 * pale).lerp(Color(0.55, 0.62, 0.8), 0.22 * pale); m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = lerpf(0.66, 0.16, clampf(c.get_luminance(), 0.0, 1.0)); m.roughness = 0.6; m.rim_enabled = true; m.rim = 0.4; m.rim_tint = 0.5; _brush(m); mats[k] = m
	return mats[k]
static func block(size: Vector3, c: Color, at := Vector3.ZERO, lit := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = pebble(size); mi.material_override = gleam(c) if lit else plain(c); mi.position = at
	return mi

# Flat things with a real outline: x is to the side, y is forwards (up here). A wing is drawn for the right side, from the shoulder out.
const CUTS := {
	"batwing": [[-0.5, 0.16], [-0.2, 0.42], [0.12, 0.5], [0.3, 0.34], [0.5, -0.02], [0.3, -0.1], [0.2, -0.42], [0.06, -0.22], [-0.1, -0.5], [-0.24, -0.24], [-0.5, -0.3]],
	"birdwing": [[-0.5, 0.2], [-0.25, 0.42], [0.05, 0.5], [0.3, 0.36], [0.5, 0.0], [0.4, -0.06], [0.38, -0.26], [0.26, -0.2], [0.2, -0.42], [0.06, -0.3], [-0.04, -0.5], [-0.2, -0.36], [-0.5, -0.34]],
	"flywing": [[-0.5, 0.02], [-0.3, 0.3], [0.1, 0.5], [0.4, 0.46], [0.5, 0.24], [0.34, 0.02], [0.1, -0.05], [0.26, -0.2], [0.24, -0.42], [0.04, -0.5], [-0.22, -0.36]],
	"petal": [[0.0, 0.5], [0.3, 0.34], [0.5, 0.05], [0.4, -0.25], [0.14, -0.5], [-0.14, -0.5], [-0.4, -0.25], [-0.5, 0.05], [-0.3, 0.34]],
	"leaf": [[0.0, 0.5], [0.24, 0.28], [0.46, 0.0], [0.36, -0.3], [0.0, -0.5], [-0.36, -0.3], [-0.46, 0.0], [-0.24, 0.28]],
	"feather": [[0.0, 0.5], [0.28, 0.36], [0.46, 0.1], [0.5, -0.14], [0.3, -0.2], [0.38, -0.36], [0.1, -0.5], [-0.1, -0.5], [-0.38, -0.32], [-0.5, -0.08], [-0.4, 0.2], [-0.22, 0.4]],
	"blade": [[0.0, 0.5], [0.34, 0.2], [0.5, -0.2], [0.42, -0.5], [-0.42, -0.5], [-0.5, -0.2], [-0.34, 0.2]],
	"axe": [[-0.5, 0.14], [-0.12, 0.2], [0.16, 0.48], [0.34, 0.5], [0.47, 0.27], [0.5, 0.0], [0.47, -0.27], [0.34, -0.5], [0.16, -0.48], [-0.12, -0.2], [-0.5, -0.14]],
	"star": [[0.0, 0.5], [0.13, 0.17], [0.48, 0.15], [0.21, -0.07], [0.3, -0.42], [0.0, -0.22], [-0.3, -0.42], [-0.21, -0.07], [-0.48, 0.15], [-0.13, 0.17]],
	"bolt": [[0.1, 0.5], [0.34, 0.1], [0.1, 0.1], [0.4, -0.5], [-0.28, 0.0], [0.0, 0.0], [-0.3, 0.42]],
	"moon": []}
static func cut(kind: String, size: Vector3, c: Color, at := Vector3.ZERO, lit := true, side := 1) -> MeshInstance3D:   # size: across, thick, long; its front looks north
	var k := "%s%s%d" % [kind, (size * 100.0).round(), side]
	if not pebbles.has(k):
		var l := PackedVector2Array(); var raw: Array = CUTS[kind]; var n := raw.size()
		for i in n:   # corners eased into curves, the sharp ones kept fairly sharp
			var a := Vector2(raw[i][0], raw[i][1]); var b := Vector2(raw[(i + 1) % n][0], raw[(i + 1) % n][1]); l.append(a.lerp(b, 0.22)); l.append(a.lerp(b, 0.78))
		var mid := PackedVector2Array(); mid.resize(l.size()); mid.fill(Vector2(-0.05, 0.12) if kind.ends_with("wing") else Vector2.ZERO)
		if kind == "moon": for i in 24:   # out along the back, home along the hollow
			var q := (i if i < 12 else 23 - i) / 11.0; var a := lerpf(-2.0, 2.0, q); var w := 0.17 * sin(PI * q) + 0.004; var line := Vector2(sin(a), cos(a)); l.append(line * (0.33 + w * (1.0 if i < 12 else -1.0))); mid.append(line * 0.33)
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var rings := [[1.0, 0.0], [0.88, 0.7], [0.5, 1.0], [0.0, 1.05]]; var m := l.size()
		for up in [1.0, -1.0]: for q in 3: for i in m:
			var v := []
			for e in [[q, i], [q, (i + 1) % m], [q + 1, (i + 1) % m], [q + 1, i]]: var w := mid[e[1]].lerp(l[e[1]], rings[e[0]][0]); v.append(Vector3(w.x * size.x * side, rings[e[0]][1] * size.y * 0.5 * up, -w.y * size.z))
			for z in ([0, 1, 2, 0, 2, 3] if up * side > 0.0 else [0, 2, 1, 0, 3, 2]): st.add_vertex(v[z])
		st.generate_normals(); pebbles[k] = st.commit()
	return _solid(pebbles[k], c, at, lit)
static func _solid(m: Mesh, c: Color, at: Vector3, lit: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = gleam(c) if lit else plain(c); mi.position = at; return mi
static func chip(size: Vector3, c: Color, at := Vector3.ZERO, which := 0, lit := false) -> MeshInstance3D:   # broken stone: a few flat faces, every edge knocked off; `which`: one of six breaks
	var k := "chip%d" % (which % 6)
	if not pebbles.has(k):
		var dice := RandomNumberGenerator.new(); dice.seed = 40 + which % 6; var cuts := []   # a ball with slices taken off it
		for i in 9: var y := 1.0 - 2.0 * (i + 0.5) / 9.0; var a := i * 2.4 + dice.randf() * 0.9; var w := sqrt(1.0 - y * y); cuts.append([Vector3(cos(a) * w, y, sin(a) * w), 0.3 + 0.13 * dice.randf()])
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var spot := func(i: int, j: int) -> Array:
			var up := PI * j / 20.0; var a := TAU * (i % 32) / 32.0; var d := Vector3(sin(up) * cos(a), cos(up), sin(up) * sin(a)); var far := 0.0; var n := Vector3.ZERO
			for q in cuts: far += pow(maxf(d.dot(q[0]), 0.0) / q[1], 14.0)   # the nearest slice wins, softly where two meet
			far = pow(far, -1.0 / 14.0)
			for q in cuts: n += q[0] * pow(maxf(d.dot(q[0]), 0.0) * far / q[1], 13.0) / q[1]
			return [d * far, n.normalized()]
		for j in 20: for i in 32: for z in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]: var v: Array = spot.call(i + z[0], j + z[1]); st.set_normal(v[1]); st.add_vertex(v[0])
		pebbles[k] = st.commit()
	var b := _solid(pebbles[k], c, at, lit); b.scale = size; return b
static func ball(size: Vector3, c: Color, at := Vector3.ZERO, lit := true) -> MeshInstance3D:
	var k := "ball%s" % (size * 100.0).round()
	if not pebbles.has(k): var m := SphereMesh.new(); m.radius = 0.5; m.height = 1.0; m.radial_segments = 20; m.rings = 10; pebbles[k] = m
	var b := _solid(pebbles[k], c, at, lit); b.scale = size; return b
static func cumulus(size: Vector3, c: Color, at := Vector3.ZERO, which := 0) -> MeshInstance3D:   # one cloud in one piece: a flat foot, round tops, darker where two tops meet
	var k := "cumulus%d" % (which % 4)
	if not pebbles.has(k):
		var dice := RandomNumberGenerator.new(); dice.seed = 70 + which % 4; var tops := [[Vector3(0, 0.02, 0), 0.27]]
		for i in 7: var a := TAU * (i + 0.5 * dice.randf()) / 7.0; tops.append([Vector3(cos(a) * 0.31, -0.05 + 0.05 * dice.randf(), sin(a) * 0.24), 0.15 + 0.045 * dice.randf()])
		for i in 3: var a := TAU * (i + dice.randf() * 0.6) / 3.0; tops.append([Vector3(cos(a) * 0.14, 0.17 + 0.05 * dice.randf(), sin(a) * 0.1), 0.15 + 0.04 * dice.randf()])
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var spot := func(i: int, j: int) -> Array:
			var up := PI * j / 22.0; var a := TAU * (i % 40) / 40.0; var d := Vector3(sin(up) * cos(a), cos(up), sin(up) * sin(a)); var far := 0.0; var n := Vector3.ZERO; var all := 0.0; var first := 0.0; var hits := []
			for q in tops:
				var along: float = d.dot(q[0]); var under: float = q[1] * q[1] - q[0].length_squared() + along * along
				if under > 0.0 and along + sqrt(under) > 0.0: var t := along + sqrt(under); hits.append([t, q]); far += pow(t, 16.0)
			far = pow(far, 1.0 / 16.0)
			for h in hits: var w := pow(h[0] / far, 16.0); n += (d * h[0] - h[1][0]).normalized() * w; all += w; first = maxf(first, w)
			var v: Vector3 = d * far; var foot := smoothstep(-0.12, -0.02, v.y); v.y = maxf(v.y, -0.13 + 0.04 * v.y)
			var g := (0.62 + 0.38 * smoothstep(-0.12, 0.3, v.y)) * (1.0 - 0.55 * (1.0 - first / all)); return [v, n.normalized().lerp(Vector3.DOWN, 1.0 - foot).normalized(), Color(g, g, minf(1.0, g * 1.06))]
		for j in 22: for i in 40: for z in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]: var v: Array = spot.call(i + z[0], j + z[1]); st.set_color(v[2]); st.set_normal(v[1]); st.add_vertex(v[0])
		pebbles[k] = st.commit()
	var b := _solid(pebbles[k], c, at, false); b.scale = size; return b
static func disc_of(r: float, thick: float, c: Color, at := Vector3.ZERO, lit := true) -> MeshInstance3D:   # a coin, a quoit, a drum's skin: lying flat, its rim rounded
	var k := "disc%d_%d" % [roundi(r * 100.0), roundi(thick * 100.0)]
	if not pebbles.has(k):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var e := minf(thick * 0.5, r * 0.3); var line := [[0.0, 0.5 * thick], [r - e, 0.5 * thick], [r - e * 0.3, 0.5 * thick - e * 0.3], [r, 0.5 * thick - e], [r, e - 0.5 * thick], [r - e * 0.3, e * 0.3 - 0.5 * thick], [r - e, -0.5 * thick], [0.0, -0.5 * thick]]
		for i in 28: for j in 7:
			var v := []
			for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: float = TAU * (q[0] % 28) / 28.0; v.append(Vector3(cos(a) * line[q[1]][0], line[q[1]][1], sin(a) * line[q[1]][0]))
			for z in [0, 2, 1, 0, 3, 2]: st.add_vertex(v[z])
		st.generate_normals(); pebbles[k] = st.commit()
	return _solid(pebbles[k], c, at, lit)
static func hoop(r: float, thick: float, c: Color, at := Vector3.ZERO, lit := true) -> MeshInstance3D:
	var k := "hoop%d_%d" % [roundi(r * 100.0), roundi(thick * 100.0)]
	if not pebbles.has(k): var m := TorusMesh.new(); m.inner_radius = r - thick * 0.5; m.outer_radius = r + thick * 0.5; m.rings = clampi(int(r * 20.0), 28, 96); m.ring_segments = 10; pebbles[k] = m
	return _solid(pebbles[k], c, at, lit)
static func drip(size: Vector3, c: Color, at := Vector3.ZERO, lit := true) -> MeshInstance3D:   # a drop with its tail behind: souls, embers, drops
	if not pebbles.has("flame"):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var line := [[0.0, -0.5], [0.24, -0.45], [0.42, -0.32], [0.5, -0.12], [0.42, 0.08], [0.26, 0.26], [0.1, 0.42], [0.0, 0.5]]
		for i in 14: for j in 7:
			var v := []
			for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: float = TAU * (q[0] % 14) / 14.0; v.append(Vector3(cos(a) * line[q[1]][0], sin(a) * line[q[1]][0], line[q[1]][1]))
			for z in [0, 2, 1, 0, 3, 2]: st.add_vertex(v[z])
		st.generate_normals(); pebbles["flame"] = st.commit()
	var b := _solid(pebbles["flame"], c, at, lit); b.scale = size; return b

static func rod(size: Vector3, c: Color, at := Vector3.ZERO, lit := false) -> MeshInstance3D:   # a round post with round ends, standing; size: across, tall, deep
	var w := maxf(size.x, size.z); var k := "rod%d" % roundi(size.y / w * 20.0)
	if not pebbles.has(k): var m := CapsuleMesh.new(); m.radius = 0.5; m.height = maxf(size.y / w, 1.0); m.radial_segments = 16; m.rings = 4; pebbles[k] = m
	var b := _solid(pebbles[k], c, at, lit); b.scale = Vector3(size.x, w, size.z); return b
static func limb(line: Array, c: Color, lit := false, level := false) -> MeshInstance3D:   # flesh over a bone: [x, y, z, across, tall] at each joint, bent smoothly, with round ends
	var k := "limb%d%s" % [hash(line), level]
	if not pebbles.has(k):
		var on := []; var n := line.size()   # the joints, with three more between each two
		for i in n - 1: for q in 4:
			var e := []; for a in 5: e.append(cubic_interpolate(line[i][a], line[i + 1][a], line[maxi(i - 1, 0)][a], line[mini(i + 2, n - 1)][a], q / 4.0))
			on.append(e)
		on.append(line[n - 1]); var rings := []; var last := on.size() - 1; var lo := [INF, INF]; var hi := [-INF, -INF]
		for e in on: for a in 2: lo[a] = minf(lo[a], e[a * 2]); hi[a] = maxf(hi[a], e[a * 2])
		var flat := Vector3.RIGHT if hi[0] - lo[0] <= hi[1] - lo[1] else Vector3.BACK   # it bends in the plane across this
		if level: flat = Vector3.UP   # it lies along the ground
		for i in on.size():
			var at := Vector3(on[i][0], on[i][1], on[i][2]); var u: Array = on[maxi(i - 1, 0)]; var w: Array = on[mini(i + 1, last)]; var d := Vector3(w[0] - u[0], w[1] - u[1], w[2] - u[2]).normalized()
			var side := flat if absf(d.dot(flat)) < 0.95 else Vector3.UP; side = (side - d * side.dot(d)).normalized(); var up := side.cross(d); var a: float = on[i][3] * 0.5; var b: float = on[i][4] * 0.5; var r := minf(a, b)
			var ends := [[1.0, 0.0]] if i > 0 and i < last else ([[0.01, -1.0], [0.5, -0.87], [0.87, -0.5], [1.0, 0.0]] if i == 0 else [[1.0, 0.0], [0.87, 0.5], [0.5, 0.87], [0.01, 1.0]])
			for e in ends: rings.append([at + d * r * e[1], side * a * e[0], up * b * e[0]])
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0)
		for i in rings.size() - 1: for j in 14:
			var v := []; var dim: Array[Color] = []
			for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var a: float = TAU * (q[1] % 14) / 14.0; var out_: Vector3 = rings[q[0]][1] * cos(a) + rings[q[0]][2] * sin(a); v.append(rings[q[0]][0] + out_)
				dim.append(Color(0.56, 0.48, 0.66).lerp(Color.WHITE, smoothstep(-0.9, 0.5, out_.normalized().y)))   # the belly lies in shade
			for z in [0, 2, 1, 0, 3, 2]: st.set_color(dim[z]); st.add_vertex(v[z])
		st.generate_normals(); pebbles[k] = st.commit()
	return _solid(pebbles[k], c, Vector3.ZERO, lit)
static func cone(size: Vector3, c: Color, at := Vector3.ZERO, lit := false) -> MeshInstance3D:   # stands on its wide end
	if not pebbles.has("cone"): var m := CylinderMesh.new(); m.top_radius = 0.06; m.bottom_radius = 0.5; m.height = 1.0; m.radial_segments = 16; m.rings = 1; pebbles["cone"] = m
	var b := _solid(pebbles["cone"], c, at, lit); b.scale = size; return b
static var pebbles := {}
static func made(size: Vector3, c: Color, at := Vector3.ZERO, lit := false) -> MeshInstance3D: return _solid(pebble(size, true), c, at, lit)   # sawn, cast or forged: flat sides, and only its edges broken
static func pebble(size: Vector3, crisp := false) -> Mesh:   # a block with every edge and corner rounded off
	var k: Variant = "made%s" % (size * 200.0).round() if crisp else (size * 200.0).round()
	if not pebbles.has(k):
		var h := size * 0.5; var thin := minf(h.x, minf(h.y, h.z)); var mid := h.x + h.y + h.z - thin - maxf(h.x, maxf(h.y, h.z)); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var r := (h * 0.85).min(Vector3.ONE * maxf(thin, mid * 0.6)); var inner := h - r   # a thin plate gets round corners too, not only soft edges
		var most := maxf(h.x, maxf(h.y, h.z)); var plump := most < 0.55 and most < thin * 2.3   # small and about as long as wide: nearly a ball, not a box with soft corners
		if crisp: r = Vector3.ONE * clampf(thin * 0.4, 0.012, 0.07); inner = h - r; plump = false
		if plump: r = h * 0.92; inner = h - r
		var cuts := [1.0, 0.75, 0.5, 0.25, 0.0] if plump and most > 0.09 else [1.0, 0.5, 0.0] if h.x + h.y + h.z > 0.35 else [1.0, 0.0]; var n := cuts.size() * 2 - 1
		for f in 6:
			var ax := f % 3; var u := (ax + 1) % 3; var w := (ax + 2) % 3; var way := 1.0 if f < 3 else -1.0
			for i in n: for j in n:
				var v := []
				for q in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
					var p := Vector3.ZERO; p[ax] = h[ax] * way
					for e in [[u, q[0]], [w, q[1]]]: p[e[0]] = -inner[e[0]] - r[e[0]] * cuts[e[1]] if e[1] < cuts.size() else inner[e[0]] + r[e[0]] * cuts[n - e[1]]
					var c := p.clamp(-inner, inner); var d := ((p - c) / r).normalized(); v.append([c + d * r, (d / r).normalized()])
				for z in ([0, 2, 1, 0, 3, 2] if way > 0.0 else [0, 1, 2, 0, 2, 3]): st.set_normal(v[z][1]); st.add_vertex(v[z][0])
		pebbles[k] = st.commit()
	return pebbles[k]
static func water(c: Color, a: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _shader("water", "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix;
uniform vec4 col : source_color; uniform float a;
varying vec3 p; void vertex(){ p = VERTEX; }
void fragment(){ vec2 q = vec2(p.x + p.z, p.y); float w = sin(q.x * 3.0 + TIME * 2.0) + sin(q.y * 4.0 - TIME * 4.0 + q.x); ALBEDO = col.rgb * (0.85 + 0.2 * step(0.9, w)); ALPHA = a + 0.25 * step(0.9, w); }")
	m.set_shader_parameter("col", c); m.set_shader_parameter("a", a)
	return m

static var shaders := {}
static func _shader(n: String, code: String) -> Shader:
	if not shaders.has(n):
		var s := Shader.new(); var cut := code.find("void vertex"); var hard := cut >= 0 and "step(" in code.substr(cut, maxi(0, code.find("void fragment") - cut))   # every hard edge is drawn soft by one pixel, so shapes on the ground are clean lines
		s.code = code if hard else code.insert(code.find(";") + 1, "\n#define step(a, b) clamp(((b) - (a)) / max(fwidth((b) - (a)), 0.00001) + 0.5, 0.0, 1.0)\n")
		if "depth_draw_never" in code and not "stencil_mode" in code and not n in ["arc", "ray", "mark", "streak"]:   # blows do cross a body
			s.code = s.code.insert(s.code.find(";", s.code.find("render_mode")) + 1, BESIDE)
		shaders[n] = s
	return shaders[n]

const BARE := "shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;
void fragment(){ ALBEDO = vec3(0.0); ALPHA = 0.0; }"   # nothing to see, but whatever of the same body lies behind it stays unseen as well
const SPIRIT := "shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color; uniform sampler2D skin : source_color, hint_default_white; uniform float painted = 0.0;
void fragment(){ float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 1.7); float l = mix(0.62, dot(texture(skin, UV).rgb, vec3(0.3, 0.55, 0.15)), painted);
ALBEDO = mix(mix(col.rgb * 0.5, mix(col.rgb, vec3(1.0), 0.18), smoothstep(0.05, 0.75, l)), mix(col.rgb, vec3(1.0), 0.5), rim * 0.85); ALPHA = clamp(col.a * (1.0 + rim * 0.9), 0.0, 1.0); }"
static func spirit(c: Color, of: Mesh = null) -> ShaderMaterial:   # a see-through body in one piece: only what faces the camera shows, with a bright edge, and its paint if it is known
	var bare := ShaderMaterial.new(); bare.shader = _shader("bare", BARE); bare.render_priority = 1
	var m := ShaderMaterial.new(); m.shader = _shader("spirit", SPIRIT); m.render_priority = 2; m.set_shader_parameter("col", c); m.next_pass = bare
	var own := of.surface_get_material(0) as BaseMaterial3D if of and of.get_surface_count() > 0 else null
	if own and own.albedo_texture: m.set_shader_parameter("skin", own.albedo_texture); m.set_shader_parameter("painted", 1.0)
	return m

static func build(l: Array) -> Node3D:   # marks and dressing for a Zone, by name so guests can build them too
	if not l[0] in ["disc", "cloud", "vapour", "flowers", "thorns", "block"]: return Node3D.new()
	return Fx.new().callv(l[0], l.slice(1))

# --- the look of thrown things ---
static func shot(look: String) -> Node3D:
	if off: return Node3D.new()
	if look in Beasts.KNOWS: return Beasts.make(look)
	if look in Court.SHOTS: return Art.swap(Court.shot(look, LOOK_COL[look]), "shot_" + look)
	var n := Node3D.new()
	var c: Color = LOOK_COL.get(look, Color.WHITE)
	match look:
		"bolt": n.add_child(cut("bolt", Vector3(0.42, 0.14, 1.15), c.lightened(0.25))); var q := cut("bolt", Vector3(0.36, 0.12, 1.0), c.lightened(0.5)); q.rotation.z = PI / 2; n.add_child(q)
		"water": n.add_child(drip(Vector3(0.3, 0.3, 0.95), c)); for i in 3: n.add_child(ball(Vector3.ONE * (0.12 - 0.02 * i), c.lightened(0.4), Vector3(0.12 * sin(i * 2.2), 0.08 * cos(i * 2.2), 0.42 + i * 0.17)))
		"firearrow":
			n.add_child(block(Vector3(0.08, 0.08, 1.5), Color(0.55, 0.2, 0.14), Vector3(0, 0, 0.1))); n.add_child(cut("leaf", Vector3(0.28, 0.14, 0.5), Color(1, 0.9, 0.55), Vector3(0, 0, -0.75)))
			n.add_child(drip(Vector3(0.42, 0.42, 1.0), c, Vector3(0, 0, -0.35))); n.add_child(drip(Vector3(0.24, 0.3, 0.6), Color(1, 0.88, 0.4), Vector3(0, 0.1, -0.5))); for s in [-1, 1]: n.add_child(cut("feather", Vector3(0.2, 0.05, 0.4), Color(0.9, 0.25, 0.2), Vector3(0.1 * s, 0, 0.75)))
		"wingedsun":   # the disc over the temple doors, let go
			n.add_child(disc_of(0.36, 0.2, c)); n.add_child(hoop(0.38, 0.08, Color(0.95, 0.4, 0.2))); for s in [-1, 1]: for i in 4: var f := cut("feather", Vector3(0.24, 0.07, 0.95 - 0.13 * i), [Color(0.25, 0.55, 0.95), Color(1, 0.82, 0.35), Color(0.9, 0.35, 0.25), Color(0.25, 0.75, 0.6)][i], Vector3((0.72 - 0.08 * i) * s, 0.02 * i, 0.06 + 0.15 * i)); f.rotation.y = -(PI / 2 + 0.16 * i) * s; n.add_child(f)
		"necklace":   # amber on gold, thrown open
			n.add_child(hoop(0.42, 0.05, Color(1, 0.85, 0.45))); for i in 11: var a := TAU * i / 11.0; n.add_child(ball(Vector3.ONE * (0.2 if i % 2 else 0.14), c if i % 2 else Color(1, 0.88, 0.5), Vector3(sin(a), 0, cos(a)) * 0.42))
			n.add_child(drip(Vector3(0.28, 0.24, 0.42), Color(1, 0.45, 0.12), Vector3(0, 0, -0.62)))
		"universering":   # with a red ribbon tied on
			n.add_child(hoop(0.42, 0.13, c)); n.add_child(hoop(0.42, 0.05, Color(1, 0.97, 0.75), Vector3(0, 0.07, 0))); for i in 4: var a := TAU * i / 4.0; n.add_child(ball(Vector3.ONE * 0.2, Color(1, 0.4, 0.2), Vector3(sin(a), 0, cos(a)) * 0.42))
			for s in [-1, 1]: n.add_child(limb([[0, 0, 0.42, 0.1, 0.05], [0.14 * s, 0.05, 0.75, 0.16, 0.05], [0.04 * s, 0, 1.05, 0.16, 0.05], [0.2 * s, 0.05, 1.35, 0.07, 0.04]], Color(1, 0.22, 0.25), true))
		"sash":   # broad silk, rippling
			var line := []; for i in 10: line.append([0.16 * sin(i * 1.3), 0.12 * cos(i * 1.1), -0.5 + 0.22 * i, 0.42 - 0.015 * i, 0.07])
			n.add_child(limb(line, c, true)); for s in [-1, 1]: n.add_child(cut("leaf", Vector3(0.16, 0.06, 0.4), Color(1, 0.82, 0.4), Vector3(0.1 * s, 0.12, -0.68)))
		"falcon":   # blue and gold, wings folded for the stoop
			n.add_child(ball(Vector3(0.3, 0.26, 0.62), Color(0.95, 0.9, 0.78))); n.add_child(ball(Vector3(0.24, 0.24, 0.28), c.darkened(0.3), Vector3(0, 0.06, -0.36))); n.add_child(cone(Vector3(0.1, 0.18, 0.1), Color(1, 0.8, 0.25), Vector3(0, 0.03, -0.54))); n.get_child(2).rotation.x = -PI / 2
			for s in [-1, 1]: for i in 3: var f := cut("feather", Vector3(0.24, 0.06, 0.86 - 0.14 * i), [c, c.darkened(0.3), Color(1, 0.8, 0.3)][i], Vector3((0.36 - 0.06 * i) * s, 0.05, 0.12 + 0.12 * i)); f.rotation.y = -(PI / 2 + 0.75) * s; n.add_child(f)
			n.add_child(cut("feather", Vector3(0.26, 0.05, 0.5), c.darkened(0.3), Vector3(0, 0, 0.5)))
		"javelin":   # light, a throwing strap round the middle, a red ribbon behind
			n.add_child(block(Vector3(0.1, 0.1, 1.9), Color(0.86, 0.68, 0.42), Vector3(0, 0, 0.1))); n.add_child(cut("blade", Vector3(0.26, 0.12, 0.62), Color(0.9, 0.94, 1), Vector3(0, 0, -1.1)))
			for i in 3: n.add_child(block(Vector3(0.17, 0.17, 0.1), Color(0.62, 0.2, 0.18), Vector3(0, 0, 0.02 + 0.16 * i)))
			n.add_child(limb([[0, 0.04, 0.95, 0.2, 0.06], [0.16, 0.08, 1.25, 0.26, 0.06], [-0.1, 0.05, 1.6, 0.2, 0.05], [0.08, 0.05, 1.95, 0.06, 0.04]], Color(0.95, 0.25, 0.25), true))
		"valkyrie":   # one of the ten: a helm with wings, a cloak streaming, a lance in front
			n.add_child(block(Vector3(0.12, 0.12, 1.9), Color(1, 0.86, 0.5), Vector3(0.26, 0, -0.35), true)); n.add_child(cut("blade", Vector3(0.4, 0.16, 0.7), Color(1, 0.98, 0.9), Vector3(0.26, 0, -1.5)))
			n.add_child(ball(Vector3(0.46, 0.46, 0.5), Color(0.86, 0.88, 0.95), Vector3(-0.08, 0.2, -0.25), false)); n.add_child(ball(Vector3(0.16, 0.2, 0.3), Color(1, 0.8, 0.3), Vector3(-0.08, 0.42, -0.28)))
			n.add_child(limb([[-0.08, 0.05, 0.0, 0.42, 0.34], [-0.08, 0.0, 0.5, 0.56, 0.24], [0.02, 0.02, 1.05, 0.62, 0.12], [-0.1, 0.0, 1.55, 0.3, 0.06]], Color(0.32, 0.5, 0.78)))
			for s in [-1, 1]: for k in 3: var f := cut("feather", Vector3(0.24, 0.06, 0.8 - 0.14 * k), Color(1, 0.98, 0.92), Vector3((0.34 + 0.16 * k) * s - 0.08, 0.32, 0.02 + 0.14 * k)); f.rotation = Vector3(0.1, (0.95 - 0.22 * k) * s, 0); n.add_child(f)
		"tomoe":   # thunder off a drum: three commas chasing each other, and the sparks they throw
			n.add_child(disc_of(0.4, 0.14, Color(1, 0.97, 0.82))); n.add_child(hoop(0.42, 0.1, c))
			for i in 3: var a := TAU * i / 3.0; var d := drip(Vector3(0.26, 0.1, 0.46), Color(0.2, 0.28, 0.62), Vector3(cos(a) * 0.18, 0.09, sin(a) * 0.18), false); d.rotation.y = -a; n.add_child(d); var b := cut("bolt", Vector3(0.24, 0.09, 0.66), c.lightened(0.3), Vector3(cos(a + 0.6) * 0.62, 0, sin(a + 0.6) * 0.62)); b.rotation.y = -a - 0.6 + PI / 2; n.add_child(b)
		"heavyarrow":   # made for a boar
			n.add_child(block(Vector3(0.13, 0.13, 1.9), Color(0.5, 0.32, 0.2), Vector3(0, 0, 0.1))); n.add_child(cut("blade", Vector3(0.5, 0.18, 0.75), Color(0.86, 0.9, 0.95), Vector3(0, 0, -1.05))); n.add_child(hoop(0.09, 0.08, c, Vector3(0, 0, -0.66))); n.get_child(2).rotation.x = PI / 2
			for r in [0.0, PI / 2]: for s in [-1, 1]: var h := Node3D.new(); h.rotation.z = r; n.add_child(h); var f := cut("feather", Vector3(0.24, 0.05, 0.62), Color(0.85, 0.42, 0.2), Vector3(0.14 * s, 0, 0.85)); f.rotation.y = 0.35 * s; h.add_child(f)
		"dawnball":   # soft, pink at the edge, a few rays
			n.add_child(ball(Vector3.ONE * 0.5, c)); n.add_child(ball(Vector3(0.36, 0.2, 0.36), Color(1, 0.93, 0.6), Vector3(0, 0.18, 0))); for i in 7: var a := TAU * i / 7.0; var f := cut("leaf", Vector3(0.13, 0.08, 0.3), Color(1, 0.84, 0.5), Vector3(sin(a), 0, cos(a)) * 0.38); f.rotation.y = a; n.add_child(f)
		"flood":   # brown water, white on top, and the ark riding it
			n.add_child(limb([[-0.78, -0.2, 0.3, 0.24, 0.3], [-0.38, -0.05, 0.05, 0.62, 0.6], [0.0, 0.0, -0.05, 0.74, 0.7], [0.38, -0.05, 0.05, 0.62, 0.6], [0.78, -0.2, 0.3, 0.24, 0.3]], c, true)); n.add_child(limb([[-0.7, -0.02, 0.05, 0.12, 0.12], [-0.34, 0.2, -0.3, 0.2, 0.16], [0.0, 0.26, -0.44, 0.22, 0.18], [0.34, 0.2, -0.3, 0.2, 0.16], [0.7, -0.02, 0.05, 0.12, 0.12]], Color(0.9, 0.98, 1), true))
			n.add_child(limb([[0, 0.62, -0.42, 0.16, 0.22], [0, 0.46, -0.2, 0.4, 0.3], [0, 0.46, 0.24, 0.4, 0.3], [0, 0.6, 0.42, 0.2, 0.22]], Color(0.52, 0.33, 0.18))); n.add_child(block(Vector3(0.28, 0.24, 0.42), Color(0.72, 0.5, 0.3), Vector3(0, 0.72, 0.02))); n.add_child(cone(Vector3(0.44, 0.24, 0.6), Color(0.85, 0.3, 0.22), Vector3(0, 0.92, 0.02)))
		"seawall":   # as high as a house, and dark all the way up
			for y in 3: n.add_child(limb([[-0.85, 0.02 + 0.36 * y, 0.26 - 0.1 * y, 0.26, 0.4], [-0.42, 0.04 + 0.36 * y, 0.04 - 0.1 * y, 0.44, 0.46], [0.0, 0.05 + 0.36 * y, -0.04 - 0.1 * y, 0.5, 0.48], [0.42, 0.04 + 0.36 * y, 0.04 - 0.1 * y, 0.44, 0.46], [0.85, 0.02 + 0.36 * y, 0.26 - 0.1 * y, 0.26, 0.4]], c.lightened(0.14 * y), true))
			for i in 7: var e := drip(Vector3(0.2, 0.2, 0.46), Color(0.85, 0.96, 1), Vector3((i - 3) * 0.26, 0.98 - 0.02 * absi(i - 3), -0.36 + 0.03 * absi(i - 3))); e.rotation.x = 0.9; n.add_child(e)
		"songwave":   # thin and clear, with what she sings running along the top
			n.add_child(limb([[-0.76, -0.2, 0.3, 0.16, 0.2], [-0.36, -0.04, 0.02, 0.36, 0.42], [0.0, 0.0, -0.08, 0.42, 0.5], [0.36, -0.04, 0.02, 0.36, 0.42], [0.76, -0.2, 0.3, 0.16, 0.2]], c, true)); n.add_child(limb([[-0.62, 0.0, 0.1, 0.08, 0.08], [0.0, 0.26, -0.2, 0.16, 0.12], [0.62, 0.0, 0.1, 0.08, 0.08]], c.lightened(0.6), true))
			for i in 3: var q := Gifts.piece("note", Color(1, 0.72, 0.62), Color(1, 0.95, 0.8)); q.position = Vector3((i - 1) * 0.46, 0.5 + 0.1 * (i % 2), -0.1); q.rotation = Vector3(0.5, 0.2 * (i - 1), 0); q.scale = Vector3.ONE * 0.8; n.add_child(q)
		"flintknife":   # chipped stone, a wrapped grip, a red tassel
			n.add_child(cut("blade", Vector3(0.34, 0.16, 0.78), Color(0.3, 0.32, 0.38), Vector3(0, 0, -0.3))); n.add_child(cut("blade", Vector3(0.18, 0.2, 0.56), Color(0.62, 0.66, 0.72), Vector3(0.03, 0, -0.3))); n.add_child(rod(Vector3(0.14, 0.34, 0.14), Color(0.72, 0.52, 0.3), Vector3(0, 0, 0.24))); n.get_child(2).rotation.x = PI / 2
			for i in 3: n.add_child(drip(Vector3(0.09, 0.09, 0.34), c, Vector3((i - 1) * 0.09, 0, 0.52)))
		"morningstar":   # Venus, eight points, the long one behind
			for i in 8: var a := TAU * i / 8.0; var y := cut("leaf", Vector3(0.2, 0.14, 1.0 if i % 2 == 0 else 0.6), c if i % 2 else Color(1, 1, 0.94), Vector3(sin(a), 0, cos(a)) * (0.4 if i % 2 == 0 else 0.28)); y.rotation.y = a; n.add_child(y)
			n.add_child(ball(Vector3(0.42, 0.34, 0.42), Color(1, 1, 0.96))); n.add_child(drip(Vector3(0.3, 0.3, 1.9), Color(c, 1), Vector3(0, -0.04, 1.1)))
		"wave":   # it curls over at the front
			n.add_child(limb([[-0.72, -0.18, 0.28, 0.24, 0.3], [-0.36, 0.0, 0.05, 0.6, 0.7], [0.0, 0.06, -0.05, 0.72, 0.85], [0.36, 0.0, 0.05, 0.6, 0.7], [0.72, -0.18, 0.28, 0.24, 0.3]], c, true)); n.add_child(limb([[-0.66, 0.0, 0.16, 0.12, 0.12], [-0.34, 0.32, -0.18, 0.2, 0.18], [0.0, 0.42, -0.32, 0.24, 0.2], [0.34, 0.32, -0.18, 0.2, 0.18], [0.66, 0.0, 0.16, 0.12, 0.12]], c.lightened(0.55), true))
			for i in 4: n.add_child(ball(Vector3.ONE * (0.17 - 0.02 * i), c.lightened(0.5), Vector3(-0.42 + 0.28 * i, 0.3 + 0.1 * sin(i * 2.0), -0.42)))
		"arrow":
			n.add_child(block(Vector3(0.05, 0.05, 1.0), Color(0.6, 0.45, 0.3))); n.add_child(cut("blade", Vector3(0.2, 0.1, 0.32), Color(0.9, 0.9, 0.85), Vector3(0, 0, -0.55)))
			for s in [0.0, PI / 2]: var f := cut("feather", Vector3(0.24, 0.04, 0.32), c, Vector3(0, 0, 0.42)); f.rotation.z = s; n.add_child(f)
		"spear":
			n.add_child(block(Vector3(0.08, 0.08, 2.4), Color(0.55, 0.4, 0.28))); n.add_child(cut("leaf", Vector3(0.3, 0.14, 0.75), Color(0.95, 0.9, 0.8), Vector3(0, 0, -1.4))); n.add_child(ball(Vector3(0.16, 0.16, 0.2), c, Vector3(0, 0, -1.05)))
		"rock": n.add_child(chip(Vector3(1.05, 0.95, 1.1), Color(0.5, 0.46, 0.4))); n.add_child(chip(Vector3(0.7, 0.6, 0.7), Color(0.42, 0.39, 0.34), Vector3(0.3, 0.16, 0.24), 2))
		"note":
			var h := ball(Vector3(0.24, 0.18, 0.16), c); h.rotation.z = 0.35; n.add_child(h); n.add_child(rod(Vector3(0.05, 0.46, 0.05), c, Vector3(0.1, 0.22, 0), true)); n.add_child(limb([[0.1, 0.44, 0, 0.07, 0.07], [0.22, 0.34, 0, 0.09, 0.09], [0.24, 0.16, 0, 0.03, 0.03]], c, true))
		"lullaby":
			var h := ball(Vector3(0.24, 0.18, 0.16) * 1.9, c); h.rotation.z = 0.35; n.add_child(h); n.add_child(rod(Vector3(0.05, 0.46, 0.05) * 1.9, c, Vector3(0.1, 0.22, 0) * 1.9, true)); n.add_child(limb([[0.19, 0.84, 0, 0.07, 0.07], [0.42, 0.65, 0, 0.09, 0.09], [0.46, 0.3, 0, 0.03, 0.03]], c, true))
		"apple":
			n.add_child(ball(Vector3(0.38, 0.35, 0.38), c)); n.add_child(block(Vector3(0.05, 0.16, 0.05), Color(0.4, 0.3, 0.2), Vector3(0, 0.2, 0))); n.add_child(cut("leaf", Vector3(0.12, 0.03, 0.2), Color(0.45, 0.8, 0.35), Vector3(0.08, 0.22, 0)))
		"discus", "sun":
			n.add_child(disc_of(0.32, 0.1, c, Vector3.ZERO, look == "sun")); n.add_child(disc_of(0.2, 0.14, c.lightened(0.25), Vector3.ZERO, look == "sun")); n.add_child(disc_of(0.09, 0.18, Color(0.6, 0.42, 0.25), Vector3.ZERO, false))
			if look == "sun": n.scale = Vector3.ONE * 1.5
			var s := Node3D.new(); s.add_child(n); n = s
		"chisel": n.add_child(block(Vector3(0.09, 0.05, 0.5), Color(0.2, 0.2, 0.28))); n.add_child(block(Vector3(0.05, 0.06, 0.3), c, Vector3(0, 0, -0.25), true))
		"chain":   # a gold grapple, open, with the dead's light at its heart; the chain itself is a Leash
			n.add_child(limb([[0, 0, 0.45, 0.13, 0.13], [0, 0, -0.1, 0.17, 0.17]], Color(0.42, 0.36, 0.62))); n.add_child(ball(Vector3(0.34, 0.34, 0.34), Color(0.24, 0.85, 0.78), Vector3(0, 0, -0.16), true))
			for i in 3: var q := limb([[0, 0.08, 0.02, 0.17, 0.17], [0, 0.44, -0.12, 0.16, 0.16], [0, 0.52, -0.46, 0.12, 0.12], [0, 0.3, -0.72, 0.03, 0.03]], Color(0.95, 0.72, 0.26)); q.rotation.z = TAU * i / 3.0; n.add_child(q)
		"monkey":
			n.add_child(block(Vector3(0.36, 0.34, 0.36), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.24, 0.2, 0.12), c.lightened(0.5), Vector3(0, -0.03, -0.2), true)); n.add_child(block(Vector3(0.08, 0.08, 0.6), c, Vector3(0, 0.12, 0.42), true))
			for s in [-1, 1]: n.add_child(block(Vector3(0.12, 0.14, 0.06), c.lightened(0.3), Vector3(0.23 * s, 0.05, 0), true))
		"drum":
			var o := Node3D.new(); o.rotation.x = PI / 2; n.add_child(o); o.add_child(disc_of(0.75, 0.6, Color(0.6, 0.18, 0.2), Vector3.ZERO, false)); o.add_child(disc_of(0.67, 0.8, Color(0.95, 0.9, 0.78)))
			for z in [-0.24, 0.24]: o.add_child(hoop(0.75, 0.1, c, Vector3(0, z, 0)))
		"petal":
			n.add_child(cut("petal", Vector3(0.34, 0.12, 0.62), c)); n.add_child(cut("leaf", Vector3(0.14, 0.17, 0.44), c.lightened(0.4)))
		"butterfly":
			for s in [-1, 1]: var w := cut("flywing", Vector3(0.44, 0.05, 0.56), c if s < 0 else c.lightened(0.15), Vector3(0.23 * s, 0.06, 0), true, s); w.rotation.z = 0.5 * s; n.add_child(w); w.add_child(ball(Vector3(0.13, 0.07, 0.13), c.lightened(0.55), Vector3(0.1 * s, 0, -0.12)))
			n.add_child(block(Vector3(0.07, 0.07, 0.4), Color(0.25, 0.18, 0.2)))
		"glyph":
			n.add_child(hoop(0.36, 0.1, c)); for k in 4: var a := TAU * k / 4.0; n.add_child(ball(Vector3.ONE * 0.16, c.lightened(0.3), Vector3(cos(a) * 0.36, 0, sin(a) * 0.36)))
			n.add_child(cut("leaf", Vector3(0.2, 0.12, 0.42), c.lightened(0.5)))
		"needle":
			n.add_child(limb([[0, 0, -0.5, 0.02, 0.02], [0, 0, -0.1, 0.07, 0.07], [0, 0, 0.22, 0.08, 0.06]], Color(0.95, 0.92, 0.85), true)); n.add_child(limb([[0, 0, 0.2, 0.06, 0.06], [0.1, 0, 0.45, 0.06, 0.06], [-0.09, 0, 0.72, 0.05, 0.05], [0.07, 0, 1.0, 0.04, 0.04], [0, 0, 1.25, 0.02, 0.02]], c, true))
		"thread": var l := []; for i in 10: l.append([0.18 * sin(i * 1.3), 0.05 * sin(i * 2.1), i * 0.27, 0.13 - 0.009 * i, 0.13 - 0.009 * i]); if i == 9: n.add_child(limb(l, c, true))
		"cake":   # a moon cake, its rim pressed into petals
			n.add_child(disc_of(0.24, 0.2, c, Vector3.ZERO, false)); for i in 8: n.add_child(ball(Vector3(0.15, 0.19, 0.15), c, Vector3(cos(i * PI / 4) * 0.22, 0, sin(i * PI / 4) * 0.22), false))
			n.add_child(disc_of(0.13, 0.06, c.lightened(0.35), Vector3(0, 0.1, 0)))
		"owl":
			n.add_child(ball(Vector3(0.34, 0.32, 0.6), c.darkened(0.3), Vector3.ZERO, false)); n.add_child(ball(Vector3(0.38, 0.32, 0.32), c, Vector3(0, 0.12, -0.28)))
			for s in [-1, 1]: n.add_child(cut("birdwing", Vector3(0.56, 0.07, 0.48), c.darkened(0.12), Vector3(0.36 * s, 0.1, 0.02), true, s)); n.add_child(ball(Vector3(0.12, 0.12, 0.06), Color(1, 0.85, 0.35), Vector3(0.09 * s, 0.16, -0.43)))
		"eagle":
			n.add_child(ball(Vector3(0.32, 0.28, 0.95), Color(0.5, 0.34, 0.2), Vector3.ZERO, false)); n.add_child(ball(Vector3(0.26, 0.25, 0.3), Color(0.98, 0.95, 0.88), Vector3(0, 0.08, -0.46), false)); n.add_child(drip(Vector3(0.12, 0.12, -0.24), c, Vector3(0, 0.05, -0.66))); n.add_child(cut("petal", Vector3(0.4, 0.06, 0.42), c, Vector3(0, 0.02, 0.52), false))
			for t in [-1, 1]: var w := cut("birdwing", Vector3(1.15, 0.09, 0.62), Color(0.62, 0.43, 0.25), Vector3(0.62 * t, 0.14, 0), false, t); w.rotation.z = 0.25 * t; n.add_child(w); w.add_child(cut("birdwing", Vector3(0.7, 0.13, 0.34), c, Vector3(-0.06 * t, 0, -0.05), true, t))
		"bat":
			n.add_child(ball(Vector3(0.2, 0.2, 0.34), Color(0.24, 0.16, 0.2), Vector3.ZERO, false))
			for t in [-1, 1]: var w := cut("batwing", Vector3(0.56, 0.05, 0.46), c, Vector3(0.33 * t, 0.05, 0), true, t); w.rotation.z = 0.35 * t; n.add_child(w); n.add_child(cut("leaf", Vector3(0.09, 0.05, 0.2), Color(0.24, 0.16, 0.2), Vector3(0.07 * t, 0.12, -0.12), false))
		"moon":
			n.add_child(cut("moon", Vector3(1.0, 0.2, 1.0), c, Vector3(0, 0, -0.05)))
		"rabbit":
			n.add_child(ball(Vector3(0.42, 0.4, 0.56), c, Vector3(0, 0, 0.04))); n.add_child(ball(Vector3(0.32, 0.31, 0.34), c.lightened(0.2), Vector3(0, 0.22, -0.3))); n.add_child(ball(Vector3.ONE * 0.17, Color.WHITE, Vector3(0, 0.05, 0.34)))
			for t in [-1, 1]: n.add_child(limb([[0.07 * t, 0.32, -0.28, 0.09, 0.07], [0.1 * t, 0.52, -0.22, 0.12, 0.07], [0.12 * t, 0.74, -0.12, 0.05, 0.04]], c.lightened(0.25), true)); n.add_child(ball(Vector3.ONE * 0.06, Color(0.2, 0.08, 0.15), Vector3(0.11 * t, 0.27, -0.44))); n.add_child(ball(Vector3(0.13, 0.12, 0.28), c, Vector3(0.14 * t, -0.17, -0.14))); n.add_child(ball(Vector3(0.16, 0.14, 0.34), c, Vector3(0.15 * t, -0.16, 0.2)))
		"ember":
			n.add_child(drip(Vector3(0.3, 0.3, 0.7), c, Vector3(0, 0, 0.14))); n.add_child(drip(Vector3(0.19, 0.32, 0.42), c.lightened(0.5), Vector3(0, 0.02, 0.02)))
		"ray": n.add_child(block(Vector3(0.09, 0.09, 1.3), c.lightened(0.4), Vector3.ZERO, true)); n.add_child(block(Vector3(0.17, 0.17, 0.5), c, Vector3(0, 0, -0.35), true))
		"sunball":
			n.add_child(ball(Vector3.ONE * 1.3, c)); n.add_child(ball(Vector3(1.0, 0.4, 1.0), Color(1, 0.9, 0.6), Vector3(0, 0.5, 0)))
			for k in 8: var a := TAU * k / 8.0; var f := cut("leaf", Vector3(0.3, 0.16, 0.5), c.lightened(0.25), Vector3(cos(a), 0, sin(a)) * 0.78); f.rotation.y = -a - PI / 2; n.add_child(f)
		"scarab", "spider":
			var dark := Color(0.12, 0.3, 0.34) if look == "scarab" else Color(0.22, 0.15, 0.27)
			n.add_child(block(Vector3(0.34, 0.2, 0.4), dark)); n.add_child(block(Vector3(0.22, 0.24, 0.26), c, Vector3(0, 0.03, 0.04), true)); n.add_child(block(Vector3(0.22, 0.15, 0.16), dark.lightened(0.2), Vector3(0, 0, -0.26)))
			for t in [-1, 1]: for z in 3: var l := block(Vector3(0.3, 0.05, 0.05), dark.lightened(0.15), Vector3(0.27 * t, -0.04, (z - 1) * 0.15)); l.rotation.z = -0.5 * t; l.rotation.y = (z - 1) * -0.4 * t; n.add_child(l)
		"hammer":   # short in the handle, by an old mistake
			n.add_child(made(Vector3(0.94, 0.46, 0.46), Color(0.56, 0.6, 0.7))); for s in [-1, 1]: n.add_child(made(Vector3(0.16, 0.56, 0.56), Color(0.68, 0.73, 0.84), Vector3(0.4 * s, 0, 0))); n.add_child(made(Vector3(0.06, 0.5, 0.5), Color(1, 0.8, 0.35), Vector3(0.25 * s, 0, 0), true))
			n.add_child(cut("bolt", Vector3(0.2, 0.08, 0.36), c.lightened(0.4), Vector3(0, 0.24, 0))); n.add_child(limb([[0, 0, 0.2, 0.13, 0.13], [0, 0, 0.8, 0.12, 0.12]], Color(0.48, 0.3, 0.2))); for k in 3: n.add_child(ball(Vector3(0.17, 0.17, 0.08), Color(0.75, 0.55, 0.35), Vector3(0, 0, 0.38 + 0.15 * k), false))
			n.add_child(ball(Vector3.ONE * 0.2, Color(1, 0.8, 0.35), Vector3(0, 0, 0.86), false)); n.add_child(limb([[0, 0, 0.9, 0.05, 0.05], [0.14, 0, 1.06, 0.05, 0.05], [0.02, 0, 1.24, 0.04, 0.04]], c, true))
		"ring":
			n.add_child(hoop(0.42, 0.14, c)); for k in 5: var a := TAU * k / 5.0; n.add_child(ball(Vector3.ONE * 0.18, c.lightened(0.4), Vector3(cos(a) * 0.42, 0, sin(a) * 0.42)))
		"knife":
			n.add_child(cut("blade", Vector3(0.13, 0.05, 0.46), Color(0.88, 0.95, 0.9), Vector3(0, 0, -0.18))); n.add_child(block(Vector3(0.2, 0.07, 0.07), c, Vector3(0, 0, 0.05), true)); n.add_child(block(Vector3(0.07, 0.07, 0.2), Color(0.3, 0.22, 0.2), Vector3(0, 0, 0.17)))
		"coffin":   # head first, arms crossed, and very well made
			n.add_child(limb([[0, 0, -0.66, 0.3, 0.3], [0, 0, -0.46, 0.46, 0.42], [0, 0, -0.26, 0.42, 0.38], [0, 0, -0.08, 0.78, 0.44], [0, 0, 0.36, 0.62, 0.42], [0, 0, 0.72, 0.4, 0.36], [0, 0, 0.84, 0.46, 0.4]], Color(0.95, 0.72, 0.28), true)); n.add_child(ball(Vector3(0.27, 0.16, 0.32), Color(0.75, 0.46, 0.3), Vector3(0, 0.17, -0.46), false))
			for s in [-1, 1]: n.add_child(limb([[0.2 * s, 0.1, -0.6, 0.1, 0.12], [0.24 * s, 0.12, -0.36, 0.12, 0.12], [0.17 * s, 0.2, -0.1, 0.1, 0.06]], Color(0.16, 0.35, 0.7))); n.add_child(limb([[0.26 * s, 0.2, 0.0, 0.1, 0.07], [-0.12 * s, 0.24, 0.14, 0.1, 0.07]], Color(0.75, 0.46, 0.3))); n.add_child(ball(Vector3(0.05, 0.04, 0.03), Color(0.1, 0.1, 0.15), Vector3(0.06 * s, 0.25, -0.5), false))
			for k in 3: n.add_child(limb([[-0.25 + 0.04 * k, 0.16, 0.32 + 0.15 * k, 0.06, 0.05], [0, 0.22 - 0.01 * k, 0.32 + 0.15 * k, 0.07, 0.05], [0.25 - 0.04 * k, 0.16, 0.32 + 0.15 * k, 0.06, 0.05]], Color(0.75, 0.2, 0.16) if k % 2 else Color(0.16, 0.35, 0.7)))
		"coin":
			n.add_child(disc_of(0.19, 0.08, c)); n.add_child(disc_of(0.11, 0.11, c.darkened(0.3), Vector3.ZERO, false))
		"web":   # a net still opening, and the thread it hangs on
			var w := web(0.42); w.position.y = -0.05; n.add_child(w); n.add_child(ball(Vector3.ONE * 0.2, c)); n.add_child(limb([[0, 0, 0.1, 0.07, 0.07], [0.1, 0, 0.45, 0.05, 0.05], [-0.07, 0, 0.8, 0.04, 0.04], [0.03, 0, 1.1, 0.02, 0.02]], c, true))
		"feather":
			n.add_child(cut("feather", Vector3(0.26, 0.07, 0.8), c)); n.add_child(block(Vector3(0.04, 0.09, 0.8), c.lightened(0.45), Vector3(0, 0, 0.08), true))
		"plume":
			n.add_child(cut("feather", Vector3(0.24, 0.05, 1.1), c)); n.add_child(cut("petal", Vector3(0.36, 0.08, 0.4), c.darkened(0.15), Vector3(0, 0, -0.32))); n.add_child(ball(Vector3(0.17, 0.12, 0.19), Color(0.3, 0.45, 1), Vector3(0, 0.01, -0.34))); n.add_child(block(Vector3(0.04, 0.07, 1.1), c.lightened(0.6), Vector3(0, 0.01, 0.1), true))
		"palm":   # an open hand of flame, held up
			n.add_child(limb([[0, 0, 0.72, 0.5, 0.2], [0, 0, 0.35, 0.56, 0.22], [0, 0, 0.0, 0.86, 0.24], [0, 0, -0.26, 0.84, 0.2]], c, true)); for i in 4: var x := -0.31 + 0.205 * i; var far := 0.62 + 0.14 * (1 if i in [1, 2] else 0); n.add_child(limb([[x, 0, -0.24, 0.19, 0.18], [x * 1.12, 0.04, -0.24 - far * 0.55, 0.18, 0.17], [x * 1.2, 0, -0.24 - far, 0.11, 0.11]], c.lightened(0.3), true))
			n.add_child(limb([[0.36, 0, 0.12, 0.22, 0.2], [0.6, 0.02, -0.08, 0.19, 0.18], [0.7, 0, -0.36, 0.11, 0.11]], c.lightened(0.2), true)); n.add_child(cut("star", Vector3(0.4, 0.1, 0.4), Color(1, 1, 0.8), Vector3(0, 0.13, 0.02))); for k in 3: n.add_child(drip(Vector3(0.24, 0.2, 0.62), Color(0.95, 0.3, 0.12), Vector3(0.2 * (k - 1), 0, 0.86 - 0.1 * absf(k - 1))))
		"quill":
			n.add_child(block(Vector3(0.05, 0.05, 1.2), Color(1, 0.92, 0.8), Vector3.ZERO, true)); n.add_child(block(Vector3(0.24, 0.05, 0.6), c, Vector3(0, 0, 0.3), true)); n.add_child(block(Vector3(0.36, 0.05, 0.28), c.darkened(0.15), Vector3(0.03, 0, 0.42), true)); n.add_child(block(Vector3(0.08, 0.08, 0.16), Color(0.1, 0.05, 0.1), Vector3(0, 0, -0.62)))
		"deed":   # a sheet with writing on it, and a red seal
			n.add_child(block(Vector3(0.72, 0.05, 0.95), c, Vector3.ZERO, true)); for i in 4: n.add_child(block(Vector3(0.5 - 0.1 * (i % 2), 0.03, 0.06), Color(0.25, 0.12, 0.15), Vector3(-0.03, 0.035, -0.3 + i * 0.15)))
			n.add_child(block(Vector3(0.2, 0.08, 0.2), Color(1, 0.12, 0.15), Vector3(0.18, 0.04, 0.34), true)); for s in [-1, 1]: n.add_child(block(Vector3(0.8, 0.13, 0.12), c.darkened(0.12), Vector3(0, 0, 0.5 * s)))
		"brand":
			n.add_child(drip(Vector3(0.46, 0.42, 1.0), c, Vector3(0, 0, 0.2))); n.add_child(drip(Vector3(0.28, 0.44, 0.6), Color(1, 0.85, 0.4), Vector3(0, 0.02, 0.02))); n.add_child(drip(Vector3(0.18, 0.18, 0.45), c.darkened(0.2), Vector3(0.1, 0.05, 0.55)))
		"snowball", "avalanche":
			var o := Node3D.new(); n.add_child(o); if look == "avalanche": o.scale = Vector3.ONE * 3.0; o.position.y = 0.1
			o.add_child(ball(Vector3.ONE * 0.5, c)); o.add_child(ball(Vector3(0.36, 0.2, 0.36), c.lightened(0.3), Vector3(0, 0.17, 0)))
			if look == "avalanche": for i in 9: var a := i * 2.4; o.add_child(chip(Vector3.ONE * (0.2 - 0.012 * i), Color(0.62, 0.84, 1) if i % 2 else Color(0.9, 0.96, 1), Vector3(sin(a) * 0.27, 0.16 * cos(i * 1.7), 0.08 + 0.07 * i), i))
		"icearrow": n.add_child(limb([[0, 0, -0.35, 0.07, 0.07], [0, 0, 0.62, 0.07, 0.07]], Color(0.5, 0.36, 0.26))); for z in 2: var q := cut("blade", Vector3(0.3, 0.12, 0.62), c.lightened(0.35 * z), Vector3(0, 0, -0.52)); q.rotation.z = PI / 2 * z; n.add_child(q); var f := cut("feather", Vector3(0.26, 0.05, 0.4), Color(0.95, 0.97, 1), Vector3(0, 0, 0.5)); f.rotation.z = PI / 2 * z; n.add_child(f)
		"harpoon":   # barbed head, and the line behind it
			n.add_child(limb([[0, 0, -0.4, 0.1, 0.1], [0, 0, 0.55, 0.08, 0.08]], Color(0.5, 0.36, 0.26))); n.add_child(cut("blade", Vector3(0.28, 0.14, 0.6), c, Vector3(0, 0, -0.6))); for s in [-1, 1]: n.add_child(limb([[0.04 * s, 0, -0.5, 0.1, 0.1], [0.2 * s, 0, -0.34, 0.08, 0.08], [0.27 * s, 0, -0.14, 0.02, 0.02]], c, true))
			n.add_child(limb([[0, 0, 0.5, 0.07, 0.07], [0.12, 0, 0.85, 0.07, 0.07], [-0.12, 0, 1.25, 0.07, 0.07], [0.1, 0, 1.65, 0.06, 0.06], [0, 0, 2.0, 0.04, 0.04]], Color(0.85, 0.75, 0.55), true))
		"blindfold":   # a strip of white cloth with the frost god's black stripes, both ends loose
			n.add_child(limb([[-1.0, 0.02, 0.62, 0.04, 0.2], [-0.72, 0.1, 0.3, 0.06, 0.34], [-0.4, 0, 0.02, 0.08, 0.44], [0, 0.04, -0.1, 0.09, 0.48], [0.4, 0, 0.02, 0.08, 0.44], [0.72, 0.08, 0.34, 0.06, 0.34], [0.95, 0, 0.7, 0.04, 0.2]], c, true, true))
			for x in [-0.56, -0.28, 0.0, 0.28, 0.56]: var y := limb([[0, 0, -0.22, 0.13, 0.05], [0, 0, 0.22, 0.13, 0.05]], Color(0.12, 0.13, 0.2)); y.position = Vector3(x, 0.075, 0.6 * x * x - 0.08); y.rotation.y = -x * 0.9; n.add_child(y)
		"sunarrow":   # still hot from where it came from
			n.add_child(limb([[0, 0, -0.7, 0.13, 0.13], [0, 0, 0.75, 0.1, 0.1]], c, true)); n.add_child(cut("blade", Vector3(0.44, 0.18, 0.72), Color(1, 0.95, 0.65), Vector3(0, 0, -0.9))); for i in 3: var q := cut("feather", Vector3(0.34, 0.06, 0.62), Color(0.3, 0.8, 0.7) if i % 2 else Color(0.9, 0.25, 0.2), Vector3(0, 0, 0.62)); q.rotation.z = PI * i / 3.0; n.add_child(q)
		"skull":
			var h := Node3D.new(); h.rotation.x = 0.85; n.add_child(h)   # it looks up at you
			h.add_child(ball(Vector3(0.5, 0.46, 0.52), Color(0.95, 0.92, 0.8), Vector3.ZERO, false)); h.add_child(limb([[0, -0.12, -0.04, 0.34, 0.3], [0, -0.28, -0.12, 0.28, 0.16]], Color(0.88, 0.84, 0.7))); for s in [-1, 1]: h.add_child(ball(Vector3(0.15, 0.16, 0.12), Color(0.12, 0.08, 0.1), Vector3(0.11 * s, 0.0, -0.21), false)); h.add_child(ball(Vector3.ONE * 0.08, c, Vector3(0.11 * s, 0.0, -0.26)))
			for k in 3: n.add_child(drip(Vector3(0.36, 0.3, 0.95 - 0.12 * absf(k - 1)), c, Vector3(0.17 * (k - 1), -0.1, 0.48))); n.add_child(drip(Vector3(0.24, 0.24, 0.6), Color(1, 1, 0.6), Vector3(0, 0.02, 0.46)))
		"dumpling": n.add_child(limb([[-0.34, -0.02, 0.06, 0.1, 0.1], [-0.16, 0, -0.02, 0.32, 0.3], [0, 0.02, -0.05, 0.4, 0.38], [0.16, 0, -0.02, 0.32, 0.3], [0.34, -0.02, 0.06, 0.1, 0.1]], c, true)); for i in 5: n.add_child(ball(Vector3(0.13, 0.15, 0.16), c.lightened(0.3), Vector3(-0.24 + 0.12 * i, 0.19 - 0.03 * absf(i - 2), -0.02)))
		"duck":   # a small yellow one, in a hurry
			n.add_child(ball(Vector3(0.44, 0.34, 0.6), c)); n.add_child(ball(Vector3(0.33, 0.33, 0.33), c.lightened(0.2), Vector3(0, 0.27, -0.24))); n.add_child(ball(Vector3(0.22, 0.1, 0.26), Color(1, 0.5, 0.12), Vector3(0, 0.23, -0.44))); var tl := cone(Vector3(0.2, 0.26, 0.2), c.lightened(0.2), Vector3(0, 0.12, 0.32), true); tl.rotation.x = 0.9; n.add_child(tl)
			for s in [-1, 1]: n.add_child(ball(Vector3(0.07, 0.08, 0.07), Color(0.1, 0.08, 0.05), Vector3(0.12 * s, 0.33, -0.36), false)); var wg := cut("petal", Vector3(0.2, 0.1, 0.36), c.darkened(0.12), Vector3(0.21 * s, 0.05, 0.05)); wg.rotation = Vector3(0, PI, 1.2 * s); n.add_child(wg); var w := block(Vector3(0.1, 0.05, 0.7), Color(0.75, 0.97, 1), Vector3(0.3 * s, -0.14, 0.35), true); w.rotation.y = 0.4 * s; n.add_child(w)
		"serpent":   # the feathered serpent, winding, ruffed with plumes
			for k in 13:
				var at := Vector3(sin(k * 0.66) * 0.44, 0.1 * cos(k * 0.9), 0.34 * k - 0.1); var w := 0.66 - k * 0.042; var way := cos(k * 0.66) * 0.7
				var seg := ball(Vector3(w, w * 0.84, 0.62), c.darkened(0.14 * (k % 2)), at); seg.rotation.y = way; n.add_child(seg)
				if k % 2 == 0: var f := cut("feather", Vector3(0.2, 0.09, 0.62 - k * 0.022), [Color(1, 0.35, 0.4), Color(1, 0.8, 0.35), Color(0.35, 0.55, 1)][k / 2 % 3], at + Vector3(0, w * 0.44, 0.12)); f.rotation = Vector3(-0.7, PI + way, 0); n.add_child(f)
			for k in 3: var f := cut("feather", Vector3(0.24, 0.08, 0.95), [Color(1, 0.4, 0.45), Color(0.2, 0.75, 0.5), Color(1, 0.8, 0.35)][k], Vector3(0.42 + 0.16 * (k - 1), -0.05, 4.4)); f.rotation.y = PI + 0.4 * (k - 1); n.add_child(f)
			n.add_child(ball(Vector3(0.84, 0.6, 1.0), c.lightened(0.15), Vector3(0, 0.05, -0.65))); n.add_child(ball(Vector3(0.62, 0.3, 0.7), Color(1, 0.8, 0.4), Vector3(0, -0.1, -1.05)))
			for s in [-1, 1]:
				n.add_child(ball(Vector3(0.2, 0.2, 0.2), Color(1, 0.95, 0.6), Vector3(0.28 * s, 0.28, -0.88))); n.add_child(ball(Vector3(0.09, 0.12, 0.09), Color(0.1, 0.08, 0.12), Vector3(0.32 * s, 0.32, -0.97), false))
				for k in 5: var f := cut("feather", Vector3(0.3, 0.09, 1.0 - k * 0.09), [Color(0.2, 0.75, 0.5), Color(0.35, 0.95, 0.7), Color(1, 0.4, 0.45), Color(1, 0.8, 0.35), Color(0.3, 0.5, 1)][k], Vector3((0.42 + k * 0.03) * s, 0.1 + k * 0.1, -0.35 + k * 0.1)); f.rotation = Vector3(0.0, PI + s * (1.25 - k * 0.2), 0.0); f.rotate_z(s * (0.1 + k * 0.16)); n.add_child(f)
		"thorn":
			n.add_child(drip(Vector3(0.13, 0.13, -0.5), c))
		"venom":
			n.add_child(drip(Vector3(0.18, 0.18, 0.46), c)); n.add_child(ball(Vector3.ONE * 0.07, c.lightened(0.5), Vector3(0.03, 0.06, -0.12)))
		"slab":   # a giant's whetstone, still ringing
			n.add_child(chip(Vector3(0.7, 0.42, 1.5), Color(0.56, 0.6, 0.68), Vector3.ZERO, 3)); for s in [-1, 1]: n.add_child(limb([[0.1 * s, 0.17, -0.34 + 0.3 * s, 0.05, 0.05], [-0.06 * s, 0.18, -0.2 + 0.3 * s, 0.05, 0.05], [0.12 * s, 0.17, -0.02 + 0.3 * s, 0.05, 0.05]], Color(0.36, 0.4, 0.5)))
			for i in 3: var a := TAU * i / 3.0; var b := cut("bolt", Vector3(0.22, 0.08, 0.7), c.lightened(0.3), Vector3(cos(a) * 0.5, 0.05, sin(a) * 0.7)); b.rotation.y = -a; n.add_child(b)
		"goldnet":   # links too fine to see, until it is too late: a loose golden mesh with weights along its edge
			for i in 5: for way in 2:
				var x := (i - 2) * 0.24; var w := sqrt(maxf(0.0, 0.32 - x * x * 0.9)); var r := limb([[x, 0.02, -w, 0.045, 0.045], [x * 1.06, 0.2 - absf(x) * 0.3, 0, 0.045, 0.045], [x, 0.02, w, 0.045, 0.045]], c, true); if way: r.rotation.y = PI / 2
				n.add_child(r)
			n.add_child(hoop(0.57, 0.07, c.darkened(0.15))); for i in 8: var a := TAU * i / 8.0; n.add_child(ball(Vector3.ONE * 0.16, Color(0.75, 0.5, 0.25), Vector3(cos(a), -0.05, sin(a)) * 0.58, false))
		"copal":   # incense in a clay cup, and the three stones it will stand on
			for i in 3: var a := TAU * i / 3.0 + 0.5; n.add_child(chip(Vector3.ONE * 0.4, Color(0.4, 0.36, 0.36), Vector3(cos(a) * 0.42, -0.12, sin(a) * 0.42), i))
			n.add_child(limb([[0, -0.16, 0, 0.3, 0.3], [0, 0.02, 0, 0.42, 0.42], [0, 0.2, 0, 0.6, 0.6]], Color(0.78, 0.42, 0.26))); n.add_child(disc_of(0.24, 0.08, Color(1, 0.55, 0.2), Vector3(0, 0.36, 0)))
			for i in 4: n.add_child(ball(Vector3.ONE * (0.36 - 0.05 * i), c, Vector3(0.12 * sin(i * 2.0), 0.42 + 0.04 * i, 0.26 * i)))
		"adder":   # what the small snake spits is smaller snakes
			n.add_child(limb([[0, 0, -0.36, 0.17, 0.13], [0, 0, -0.2, 0.13, 0.13], [0.12, 0, 0.02, 0.13, 0.13], [-0.1, 0, 0.26, 0.11, 0.11], [0.08, 0, 0.5, 0.07, 0.07], [0, 0, 0.7, 0.02, 0.02]], c, true)); for s in [-1, 1]: n.add_child(ball(Vector3.ONE * 0.06, Color(1, 0.9, 0.3), Vector3(0.06 * s, 0.07, -0.36)))
			n.add_child(limb([[0, 0, -0.42, 0.035, 0.02], [0, 0, -0.62, 0.04, 0.02]], Color(1, 0.3, 0.35), true))
		"soul":   # what is left of somebody: a small face with a long tail
			n.add_child(limb([[0, 0, -0.2, 0.28, 0.28], [0, 0, 0.02, 0.4, 0.38], [0.08, 0, 0.34, 0.24, 0.22], [-0.08, 0, 0.62, 0.12, 0.12], [0.05, 0, 0.9, 0.03, 0.03]], c, true)); for s in [-1, 1]: n.add_child(ball(Vector3(0.1, 0.07, 0.15), Color(0.16, 0.08, 0.26), Vector3(0.09 * s, 0.17, -0.1), false))
			n.add_child(ball(Vector3(0.09, 0.07, 0.09), Color(0.16, 0.08, 0.26), Vector3(0, 0.19, 0.08), false))
		"orb":    # a round thing with a ring about it
			n.add_child(ball(Vector3.ONE * 0.38, c)); n.add_child(ball(Vector3.ONE * 0.16, c.lightened(0.6), Vector3(-0.07, 0.14, -0.08))); var h := hoop(0.3, 0.05, c.lightened(0.35)); h.rotation = Vector3(0.5, 0, 0.35); n.add_child(h); n.add_child(drip(Vector3(0.2, 0.2, 0.6), c.darkened(0.2), Vector3(0, 0, 0.3)))
		"rot":    # a lump gone bad, with what drips off it
			n.add_child(ball(Vector3(0.4, 0.34, 0.42), c.darkened(0.25))); for i in 5: var a := i * 2.4; n.add_child(ball(Vector3.ONE * (0.2 - 0.02 * i), c if i % 2 else c.lightened(0.3), Vector3(cos(a) * 0.16, 0.1, sin(a) * 0.16))); 
			for i in 3: n.add_child(drip(Vector3(0.15 - 0.03 * i, 0.14 - 0.03 * i, 0.4), c.darkened(0.12 * i), Vector3(0.12 * (i - 1), 0, 0.34 + 0.13 * (i % 2))))
		"ink":    # flung off a pen: one big drop, and small ones that cannot keep up
			n.add_child(drip(Vector3(0.36, 0.3, 0.66), c.darkened(0.35), Vector3(0, 0, 0.08))); n.add_child(drip(Vector3(0.1, 0.32, 0.3), c.lightened(0.5), Vector3(-0.06, 0.03, 0.02))); for i in 3: n.add_child(ball(Vector3.ONE * (0.15 - 0.03 * i), c.darkened(0.35), Vector3(0.14 * (1 if i % 2 else -1), 0, 0.45 + 0.2 * i)))
		_: # orbs of soul, rot, omen, ink
			n.add_child(drip(Vector3(0.34, 0.34, 0.72), c, Vector3(0, 0, 0.16))); n.add_child(ball(Vector3.ONE * 0.2, c.lightened(0.45), Vector3(0, 0.08, -0.02)))
	return Art.swap(n, "shot_" + look)

# --- marks on the ground ---
static func _flat(r: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * r * 2.0
	mi.mesh = q; mi.material_override = m; mi.position.y = 0.07; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
const DISC := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0); uniform float fill = 0.22; uniform float px = 24.0;
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float e = 2.6 / px; float ring = step(1.0 - e * 1.6, d) * step(d, 1.0);
 float a = atan(q.y, q.x); float dash = step(0.0, sin(a * 10.0 + TIME * 0.8)); ALBEDO = col.rgb; ALPHA = max(ring * (0.55 + 0.4 * dash), step(d, 1.0) * fill) * col.a; }"
static func feet(r: float, c: Color, foe: bool) -> MeshInstance3D:   # friends stand in a smooth ring, foes in a toothed one: shape as well as colour
	var m := ShaderMaterial.new(); m.shader = _shader("feet", "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never; uniform vec4 col : source_color; uniform bool foe;
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float a = atan(q.y, q.x); float out_ = foe ? 0.78 + 0.22 * step(0.0, sin(a * 8.0)) : 0.92; float ring = step(foe ? 0.6 : 0.7, d) * step(d, out_); ALBEDO = mix(col.rgb, vec3(0.03), step(out_, d) * step(d, out_ + 0.1)); ALPHA = max(max(ring, step(d, out_) * 0.4), step(d, out_ + 0.1) * 0.55 * step(out_, d)); }")
	m.set_shader_parameter("col", c); m.set_shader_parameter("foe", foe); return _flat(r, m)
static func tell(c: Color) -> MeshInstance3D:   # a wedge, a circle or a lane that fills up as the blow comes
	var m := ShaderMaterial.new(); m.shader = _shader("tell", "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never; uniform vec4 col : source_color; uniform float half = 0.5; uniform float lane = 0.0; uniform float prog = 0.0;
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float a = abs(atan(q.x, -q.y)); bool in_ = lane > 0.0 ? (abs(q.x) < lane && q.y < 0.0 && q.y > -1.0) : (d < 1.0 && a < half); float k = lane > 0.0 ? -q.y : d; if (!in_) discard;
 float edge = max(step(0.955, k), lane > 0.0 ? step(lane * 0.8, abs(q.x)) : (half < 3.0 ? step(half - 0.05 / max(d, 0.1), a) : 0.0)); ALBEDO = col.rgb; ALPHA = max(edge * 0.95, 0.2 + 0.28 * step(k, prog)); }")
	m.set_shader_parameter("col", c); var n := _flat(1.0, m); n.visible = false; return n
static var rims := {}
static func outline(n: Node, c: Color) -> void:   # a thrown thing wears its side's colour
	if off: return
	if not rims.has(c):
		var m := ShaderMaterial.new(); m.shader = _shader("rim", FighterModel.RIM); m.set_shader_parameter("col", c); m.set_shader_parameter("w", 0.045); rims[c] = m
	for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): x.material_overlay = rims[c]
static func streak(c: Color, r: float, long: float) -> MeshInstance3D:   # the ground it has just crossed
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(r * 2.0, long); mi.mesh = q; mi.position = Vector3(0, -0.9, long * 0.5); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = _shader("streak", "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never; uniform vec4 col : source_color; void fragment(){ vec2 q = UV; ALBEDO = col.rgb; ALPHA = (1.0 - q.y) * 0.7 * step(abs(q.x - 0.5), 0.5 - q.y * 0.4); }"); m.set_shader_parameter("col", c); mi.material_override = m; return mi
const COMET := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 col : source_color; uniform float long = 2.0; uniform float wide = 0.6; uniform int kind = 0;
void fragment(){ float back = UV.y * long; float x = (UV.x - 0.5) * wide; float r = wide * 0.42; float along = clamp((back - r) / (long - r), 0.0, 1.0); float w = back < r ? sqrt(max(0.0, r * r - (r - back) * (r - back))) : r * pow(1.0 - along, 0.8);
 float run = back / r - TIME * 9.0; float on = smoothstep(0.0, 0.12, along);
 if (kind == 0) w *= 1.0 + 0.16 * along * sin(back * 7.0 + TIME * 30.0);
 else if (kind == 1) { float q = back / r * 0.42 + floor(TIME * 18.0) * 0.37; x += r * 0.75 * on * (abs(fract(q) * 2.0 - 1.0) * 2.0 - 1.0); w *= mix(1.0, 0.45, on); }
 else if (kind == 2) { float q = fract(run * 0.42) * 2.0 - 1.0; w *= mix(1.0, sqrt(max(0.0, 1.0 - q * q * 1.5)), on); }
 else if (kind == 3) w *= mix(1.0, 0.42, on);
 else if (kind == 4) { x += r * 0.6 * on * sin(run * 1.1); w *= mix(1.0, 0.5, on); }
 else if (kind == 5) { float q = fract(run * 0.36); w *= mix(1.0, step(q, 0.62) * (0.75 + 0.25 * step(0.3, q)), on); }
 else if (kind == 6) w *= mix(1.0, 0.72 + 0.4 * abs(sin(run * 0.9)), on);
 else { float q = abs(fract(run * 0.34) * 2.0 - 1.0); w *= mix(1.0, max(0.0, 1.15 - q * 1.5), on); }
 float d = abs(x) / max(w, 0.001); float lick = step(0.35 + 0.65 * along, fract(back * 1.3 + TIME * 5.0 + d * 0.6)); vec3 c = mix(col.rgb, col.rgb * 0.62, step(0.72, d)); c = mix(c, vec3(1.0, 1.0, 0.95), step(d, 0.3 * (1.0 - along * 1.6)) * 0.85); ALBEDO = mix(c, vec3(1.0), 0.2 * lick * step(d, 0.72)); ALPHA = step(d, 1.0) * (1.0 - smoothstep(0.6, 1.0, along)) * 0.92; }"
static func comet(c: Color, r: float, long: float, kind := 0) -> MeshInstance3D:   # what flies drags its own light behind it, through the air; kind: Bursts.stuff
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); var wide := r * 2.6; q.size = Vector2(wide, long); mi.mesh = q; mi.position = Vector3(0, -0.12, long * 0.5 - wide * 0.4); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = _shader("comet", COMET); m.set_shader_parameter("col", vivid(c)); m.set_shader_parameter("long", long); m.set_shader_parameter("wide", wide); m.set_shader_parameter("kind", kind); mi.material_override = m; return mi
static func vivid(c: Color) -> Color: return Color.from_hsv(c.h, clampf(c.s * 1.35, 0.0, 1.0) if c.s > 0.08 else c.s, maxf(c.v, 0.92), c.a)   # pale and dark paints alike, as light
static func disc(r: float, c: Color, _team := 0) -> Node3D:
	if off: return Node3D.new()
	var m := ShaderMaterial.new(); m.shader = _shader("disc", DISC); m.set_shader_parameter("col", c); m.set_shader_parameter("px", clampf(r * 12.0, 16.0, 96.0))
	return _flat(r, m)
static func point_ring(r: float) -> MeshInstance3D:
	var m := ShaderMaterial.new(); m.shader = _shader("disc", DISC); m.set_shader_parameter("fill", 0.1); m.set_shader_parameter("px", 96.0)
	return _flat(r, m)
static func pillar() -> MeshInstance3D:   # a shaft of light over the lit altar, seen across the map
	var mi := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.7; c.bottom_radius = 0.7; c.height = 40.0; c.radial_segments = 24; c.cap_top = false; c.cap_bottom = false
	mi.mesh = c; mi.position.y = 21.5; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = _shader("pillar", "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform float power = 0.4;
void fragment(){ ALBEDO = col.rgb; float near = smoothstep(9.0, 26.0, length(VERTEX)); ALPHA = near * power * pow(UV.y * 2.0, 0.7) * 0.55 * (0.85 + 0.15 * sin(TIME * 2.0 + UV.y * 30.0)); }")
	mi.material_override = m
	return mi

static func _blink(n: Node3D, secs: float, r: float) -> void:   # a flash: open at once, then closing
	n.scale = Vector3.ONE * r * 0.45; var tw := n.create_tween(); tw.tween_property(n, "scale", Vector3.ONE * r, secs * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(n, "scale", Vector3.ONE * 0.02, secs * 0.65).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(n.queue_free)
static func _fade(n: Node3D, secs: float, grow := Vector3.ZERO) -> void:
	var tw := n.create_tween()
	if grow != Vector3.ZERO: tw.tween_property(n, "scale", grow, secs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else: tw.tween_interval(secs)
	tw.tween_callback(n.queue_free)

static var no_ring := false       # while something that is not round goes off
static func blot(m: Node3D, at: Vector3, r: float, c: Color, secs: float) -> void:   # a splash of ink, drying
	if off: return
	var t := ShaderMaterial.new(); t.shader = _shader("blot", "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never; uniform vec4 col : source_color; uniform float left = 1.0; uniform float turn = 0.0; float die(float x){ return fract(sin(x * 91.7 + turn * 13.0) * 4375.85); }
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q) - 0.46 - 0.05 * sin(atan(q.y, q.x) * 3.0 + turn); for (int i = 0; i < 11; i++) { float k = float(i); float w = turn + 0.571 * k + 0.35 * die(k); float far = 0.42 + 0.44 * die(k + 20.0); float r = mix(0.17, 0.05, (far - 0.42) / 0.44); float o = length(q - vec2(cos(w), sin(w)) * far) - r; float h = clamp(0.5 + 0.5 * (o - d) / 0.09, 0.0, 1.0); d = mix(o, d, h) - 0.09 * h * (1.0 - h); }
 float dry = (1.0 - left) * 0.12; d += dry; if (d > 0.0) discard; float wet = step(-0.045, d); float shine = step(abs(d + 0.12), 0.018) * step(0.0, -q.x - q.y - 0.1); ALBEDO = mix(col.rgb * mix(1.15, 0.7, wet), vec3(1.0), shine * 0.45); ALPHA = (0.62 + 0.2 * wet) * min(1.0, left * 2.0); }")
	t.set_shader_parameter("col", c); t.set_shader_parameter("turn", randf() * TAU); var n := _flat(r * 1.3, t); m.add_child(n); n.position = at
	n.create_tween().tween_method(func(k): t.set_shader_parameter("left", k), 1.0, 0.0, secs); _fade(n, secs)
static func ring(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off or no_ring: return
	var n := disc(r, c); m.add_child(n); n.global_position = at + Vector3.UP * 0.12; n.scale = Vector3.ONE * 0.15
	_fade(n, 0.45, Vector3.ONE)
	var mm: ShaderMaterial = n.material_override
	n.create_tween().tween_method(func(a): mm.set_shader_parameter("col", Color(c, a)), 1.0, 0.0, 0.45).set_ease(Tween.EASE_IN)

static func quake(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	ring(m, at, r, c); puff(m, at + Vector3.UP * 0.25, r, Color(0.8, 0.76, 0.7), 8)
	var n := 4 if no_ring else 9
	for i in n:
		var a := TAU * i / n + randf() * 0.3; var d := randf_range(0.35, 0.95) * r
		var b := chip(Vector3(0.42, randf_range(0.4, 0.85), 0.42), Color(0.45, 0.42, 0.38).lerp(c, 0.25), at + Vector3(cos(a) * d, -0.5, sin(a) * d), i)
		m.add_child(b); b.rotation = Vector3(randf_range(-0.4, 0.4), a, randf_range(-0.4, 0.4))
		var tw := b.create_tween()
		tw.tween_property(b, "position:y", at.y + 0.1, 0.09).set_delay(d / r * 0.12)
		tw.tween_interval(0.35); tw.tween_property(b, "position:y", at.y - 1.2, 0.35); tw.tween_callback(b.queue_free)

# --- particles ---
static func burst(m: Node3D, at: Vector3, c: Color, n := 16, speed := 4.0, size := 0.13, pic := "fx_star") -> void:
	if off: return
	var p := Effect.burst(pic, c, maxi(4, int(n * 0.6)), speed, size * 3.6, 0.55)
	p.emitting = false; p.local_coords = true; m.add_child(p); p.global_position = at; p.restart()   # or the first grains fly from the middle of the arena
	p.finished.connect(p.queue_free)
static func puff(m: Node3D, at: Vector3, r: float, c: Color, n := 6) -> void:   # dust thrown up, that swells and is gone
	if off: return
	var p := Effect.smoke(clampf(r * 0.75, 0.5, 1.5), Color(c, 0.75), n); p.emitting = false; p.local_coords = true; p.direction = Vector3.RIGHT; p.flatness = 1.0; p.spread = 180.0; p.lifetime = 0.6
	p.initial_velocity_min = r * 0.8; p.initial_velocity_max = r * 2.0; p.damping_min = r * 1.5; p.damping_max = r * 2.5; m.add_child(p); p.global_position = at; p.restart(); p.finished.connect(p.queue_free)
static func tint(look: String) -> Color: return LOOK_COL.get(look, Color(1, 0.92, 0.7))
const FLASH := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 col : source_color; uniform int kind = 0; uniform float turn = 0.0;
void vertex(){ mat4 b = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); float s = length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX = VIEW_MATRIX * b * mat4(vec4(s, 0, 0, 0), vec4(0, s, 0, 0), vec4(0, 0, s, 0), vec4(0, 0, 0, 1)); }
void fragment(){ vec2 q = UV * 2.0 - 1.0; float a = atan(q.y, q.x) + turn; float r = length(q); float e = 1.0;
 if (kind == 1) { float k = abs(fract(a * 7.0 / 6.2832) * 2.0 - 1.0); e = 0.3 + 0.65 * pow(k, 2.5); }
 else if (kind == 2) { float k = fract(a * 7.0 / 6.2832) * 2.0 - 1.0; float drop_ = length(vec2(k * 0.33, r - 0.76)) / 0.17; e = drop_ < 1.0 ? r / max(drop_, 0.02) : 0.5; }
 else if (kind == 4) e = 0.42 + 0.5 * sqrt(abs(sin(a * 2.5)));
 else if (kind == 5) { float k = mod(a, 1.0472) - 0.5236; e = 0.66 / cos(k); }
 else if (kind == 6) e = 0.66 + 0.2 * abs(sin(a * 3.5));
 else { float k = abs(fract(a * 4.0 / 6.2832) * 2.0 - 1.0); e = 0.16 + 0.8 * pow(k, 3.5); }
 float d = r / e; if (d > 1.0) discard; ALBEDO = mix(vec3(1.0), col.rgb, smoothstep(0.35, 0.75, d)); ALPHA = 0.95; }"
static func pop(m: Node3D, at: Vector3, c: Color, r: float, kind := 0) -> void:   # a small bright flash, shaped like what it is made of (Bursts.stuff)
	if off: return
	if kind in [0, 3]: var hit := Effect.one("fx_flash", Vector2.ONE * 1.6, c.lightened(0.3)); m.add_child(hit); hit.global_position = at; _blink(hit, 0.15, r); return
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 1.35; mi.mesh = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var t := ShaderMaterial.new(); t.shader = _shader("flash", FLASH)
	t.set_shader_parameter("col", vivid(c)); t.set_shader_parameter("kind", kind); t.set_shader_parameter("turn", randf() * TAU); mi.material_override = t; m.add_child(mi); mi.global_position = at; _blink(mi, 0.17, r)
static func spark(m: Node3D, at: Vector3, c: Color) -> void: burst(m, at, c, 7, 3.0, 0.08)
static func petals(m: Node3D, at: Vector3, c: Color, n := 24, speed := 5.0) -> void:
	burst(m, at, c, n, speed, 0.13, "fx_petal"); burst(m, at, c.lightened(0.35), n / 2, speed * 0.7, 0.1, "fx_petal")
static func heal(m: Node3D, at: Vector3) -> void: burst(m, at, Color(0.55, 1, 0.6), 8, 2.5, 0.1)
static func boom(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	burst(m, at, c, 12, r * 3.0, 0.14); puff(m, at, r * 0.8, c.lerp(Color(0.85, 0.82, 0.8), 0.55), 5)
	var hit := Effect.one("fx_flash", Vector2.ONE * 2.0, c); m.add_child(hit); hit.global_position = at + Vector3.UP * 0.3; _blink(hit, 0.22, r)
static func fire() -> CPUParticles3D: return Effect.fire(1.0)
static func fire_col(p: CPUParticles3D, c: Color) -> void: Effect.paint(p, c)
static func vapour(r: float, c: Color, thin := 0.0) -> Node3D:
	if off: return Node3D.new()
	var p := Effect.smoke(0.95, Color(c, 0.32), maxi(5, int(r * 4)), false); p.lifetime = 1.8; p.direction = Vector3.UP; p.spread = 25.0; p.initial_velocity_min = 0.4; p.initial_velocity_max = 1.1; p.gravity = Vector3.ZERO
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(r * 0.7, 0.1, (thin if thin > 0.0 else r) * 0.7)
	return p
static func cloud(at: Vector3, c: Color) -> Node3D:
	var n := Node3D.new(); n.position = at
	if not off:
		for i in 3: var x := Effect.one("fx_cloud_%d" % (i + 1), Vector2(4.6, 2.4) * randf_range(0.8, 1.05), c.lightened(0.15)); x.position = Vector3((i - 1) * 1.3, randf_range(-0.2, 0.3), (i % 2) * 0.9 - 0.4); n.add_child(x)
	return n
static func drift(half: float) -> Node3D:   # Khione's snow, piled up, with ice showing through
	var o := Node3D.new(); var n := int(half * 3.0) + 1
	for i in n:
		var x := -half + 0.2 + i * (half * 2.0 - 0.4) / (n - 1); var h := 1.25 + 0.35 * sin(i * 2.3); o.add_child(ball(Vector3(0.95, h * 1.1, 0.85), Color(0.72, 0.83, 0.97), Vector3(x, h * 0.42, 0.1 * sin(i * 1.9)), false)); o.add_child(ball(Vector3(0.6, 0.5, 0.6), Color(0.84, 0.91, 1), Vector3(x + 0.16, h * 0.86, 0.12 * sin(i * 2.9)), false))
		if i % 2: var ic := cone(Vector3(0.34, h + 1.0, 0.34), Color(0.5, 0.82, 1), Vector3(x + 0.1, h * 0.5 + 0.2, -0.2), true); ic.rotation.z = 0.3 * sin(i); o.add_child(ic)
	return o
static func packs(half: float) -> Node3D:   # a merchant's load: bales, jars, a jaguar skin, quetzal feathers
	var o := Node3D.new(); var n := maxi(4, int(half * 1.8))
	for i in n:
		var x := -half + 0.45 + i * (half * 2.0 - 0.9) / (n - 1); o.add_child(block(Vector3(0.95, 0.8, 0.85), Color(0.72, 0.55, 0.34).darkened(0.12 * (i % 2)), Vector3(x, 0.4, 0))); for y in [0.2, 0.6]: o.add_child(block(Vector3(0.99, 0.08, 0.89), Color(0.4, 0.26, 0.16), Vector3(x, y, 0)))
		if i % 2: o.add_child(limb([[x, 0.86, 0, 0.34, 0.34], [x, 1.12, 0, 0.62, 0.62], [x, 1.36, 0, 0.3, 0.3]], Color(0.8, 0.4, 0.24))); o.add_child(disc_of(0.2, 0.1, Color(0.45, 0.24, 0.14), Vector3(x, 1.5, 0), false))
		else: o.add_child(block(Vector3(0.85, 0.55, 0.7), Color(0.95, 0.72, 0.35), Vector3(x, 1.08, 0))); for k in 5: o.add_child(block(Vector3(0.14, 0.12, 0.72), Color(0.25, 0.16, 0.1), Vector3(x - 0.32 + k * 0.16, 1.0 + 0.16 * (k % 2), 0.0)))
		for k in 3: var f := cut("feather", Vector3(0.24, 0.05, 0.95), Color(0.15, 0.85, 0.55).lightened(0.12 * k), Vector3(x + (k - 1) * 0.18, 1.7, 0.25)); f.rotation = Vector3(PI / 2, 0, -(k - 1) * 0.3); o.add_child(f)
	return o
static func hill(half: float) -> Node3D:   # turf over rock, and barley along the top
	var o := Node3D.new(); var n := maxi(5, int(half * 2.0))
	for i in n:
		var x := -half + 0.35 + i * (half * 2.0 - 0.7) / (n - 1); var h := 1.1 + 0.6 * sin(PI * (i + 0.5) / n); o.add_child(chip(Vector3(1.35, h * 1.15, 1.25), Color(0.46, 0.37, 0.28).darkened(0.1 * (i % 2)), Vector3(x, h * 0.4, 0), i)); o.add_child(ball(Vector3(1.25, 0.6, 1.3), Color(0.27, 0.5, 0.24).lightened(0.05 * (i % 2)), Vector3(x, h * 0.92, 0), false))
		for k in 3: var at := Vector3(x + (k - 1) * 0.28, h + 0.2, 0.2 * sin(i + k)); o.add_child(limb([[0, 0, 0, 0.05, 0.05], [0.02, 0.4, 0, 0.04, 0.04]], Color(0.8, 0.7, 0.3), true)); o.get_child(-1).position = at; var ear := cut("leaf", Vector3(0.16, 0.12, 0.34), Color(1, 0.85, 0.4), at + Vector3(0.02, 0.5, 0)); ear.rotation.x = PI / 2; o.add_child(ear)
	return o
static func stones(half: float) -> Node3D:   # his sons, shoulder to shoulder
	var o := Node3D.new(); var n := maxi(4, int(half * 1.7))
	for i in n: var b := Beasts.make("stoneling"); b.scale = Vector3.ONE * (1.35 + 0.12 * sin(i * 2.0)); b.position = Vector3(-half + 0.45 + i * (half * 2.0 - 0.9) / (n - 1), 1.3, 0); b.rotation.y = PI; o.add_child(b)
	return o
static func henge(half: float) -> Node3D: return Court.henge(half)
static func forest(half: float) -> Node3D:   # a comb's worth of trees, shoulder to shoulder
	var o := Node3D.new(); var n := maxi(5, int(half * 2.2))
	for i in n:
		var x := -half + 0.25 + i * (half * 2.0 - 0.5) / (n - 1); var h := 1.5 + 0.35 * sin(i * 2.7); var z := 0.14 * sin(i * 1.9); o.add_child(rod(Vector3(0.2, h, 0.2), Color(0.36, 0.25, 0.19), Vector3(x, h * 0.4, z)))
		for k in 4: var b := cone(Vector3(1.12 - 0.22 * k, 0.72, 1.12 - 0.22 * k), Color(0.13, 0.31, 0.2).lightened(0.07 * k), Vector3(x, h * 0.42 + 0.4 * k, z)); b.rotation = Vector3(0.05 * sin(i + k), i * 0.7 + k, 0.05 * cos(i * 2.0 + k)); o.add_child(b)
		if i % 2 == 0: for s in [-1, 1]: o.add_child(ball(Vector3(0.09, 0.12, 0.07), Color(0.85, 1, 0.35), Vector3(x + 0.11 * s, h * 0.55, z + 0.48)))
	return o
static func ice(r: float) -> Node3D:   # a frozen floor: cracks, and a rim of small points
	var o := Node3D.new(); var m := ShaderMaterial.new(); m.shader = _shader("ice", "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float w = atan(q.y, q.x); float crack = step(abs(sin(w * 3.5 + 1.6 * sin(d * 9.0))), 0.09) + step(abs(sin(q.x * 6.0 + 2.0 * sin(q.y * 5.0))), 0.07); float shine = step(0.93, sin((q.x + q.y) * 6.0 + TIME * 0.6)); ALBEDO = mix(vec3(0.55, 0.83, 0.97), vec3(0.95, 1.0, 1.0), clamp(crack + shine, 0.0, 1.0)); ALPHA = step(d, 0.96) * (0.45 + 0.4 * clamp(crack, 0.0, 1.0) + 0.2 * shine); }"); o.add_child(_flat(r, m))
	for i in 14: var a := TAU * i / 14.0; var h := 0.35 + 0.25 * (i % 3); var b := cone(Vector3(0.24, h * 1.4, 0.24), Color(0.75, 0.94, 1), Vector3(cos(a) * r * 0.95, h * 0.5, sin(a) * r * 0.95), true); b.rotation = Vector3(0.3 * sin(a), a, -0.3 * cos(a)); o.add_child(b)
	return o
static func wall(half: float) -> Node3D:   # Poseidon's water, standing up
	var o := Node3D.new(); var n := maxi(3, int(half * 3.4))
	for i in n:
		var x := -half + 0.28 + i * (half * 2.0 - 0.56) / (n - 1); var h := 1.35 + 0.24 * sin(i * 1.9); var b := limb([[0, 0.05, 0.12, 0.62, 0.5], [0, 0.7, 0.1, 0.66, 0.42], [0, 1.2, -0.02, 0.62, 0.36], [0, 1.45, -0.3, 0.5, 0.26]], Color(0.3, 0.75, 0.85).lightened(0.1 * (i % 2)), true); b.position.x = x; b.scale.y = h / 1.4; o.add_child(b)
		o.add_child(ball(Vector3(0.52, 0.3, 0.36), Color(0.92, 1, 1), Vector3(x, h + 0.06, -0.34))); o.add_child(ball(Vector3(0.3, 0.22, 0.3), Color(0.92, 1, 1), Vector3(x + 0.2, 0.1, -0.24)))
	return o
static func jorm() -> Node3D:   # one snake, small for its family: a fat coil with its head up
	var o := Node3D.new(); var line := []; var c := Color(0.24, 0.5, 0.62)
	for i in 20: var a := i * 0.62; var r := 0.62 - 0.018 * i; var fat := 0.12 + 0.22 * minf(1.0, i / 6.0); line.append([cos(a) * r, 0.14 + 0.02 * i, sin(a) * r, fat, fat])
	o.add_child(limb(line, c, false, true)); for i in range(4, 20, 2): var p: Array = line[i]; o.add_child(ball(Vector3(0.17, 0.1, 0.17), Color(0.7, 0.9, 0.62), Vector3(p[0], p[1] + 0.15, p[2]), false))
	var h := Node3D.new(); h.name = "Head"; o.add_child(h); h.add_child(limb([[0, 0.4, 0.2, 0.34, 0.34], [0, 0.85, 0.24, 0.3, 0.3], [0, 1.25, 0.06, 0.28, 0.28]], c)); h.add_child(ball(Vector3(0.5, 0.36, 0.66), c.lightened(0.12), Vector3(0, 1.34, -0.14), false)); h.add_child(limb([[0, 1.28, -0.42, 0.05, 0.04], [0, 1.24, -0.72, 0.09, 0.03]], Color(0.95, 0.3, 0.35), true))
	for s in [-1, 1]: h.add_child(ball(Vector3.ONE * 0.13, Color(1, 0.88, 0.3), Vector3(0.17 * s, 1.46, -0.28))); var f := cut("leaf", Vector3(0.16, 0.06, 0.44), Color(0.9, 0.65, 0.3), Vector3(0.2 * s, 1.46, 0.16)); f.rotation = Vector3(0.5, 0.35 * s, 0); h.add_child(f)
	return o
static func nest() -> Node3D:
	var o := Node3D.new(); o.add_child(ball(Vector3(1.15, 0.5, 1.15), Color(0.36, 0.46, 0.27), Vector3(0, 0.14, 0), false)); o.add_child(hoop(0.46, 0.2, Color(0.44, 0.36, 0.22), Vector3(0, 0.28, 0), false))
	for i in 5:
		var a := TAU * i / 5.0; var h := 0.6 + 0.16 * (i % 3); var w := Node3D.new(); w.position = Vector3(cos(a) * 0.3, 0.25, sin(a) * 0.3); w.rotation.y = -a - PI / 2; o.add_child(w)
		w.add_child(limb([[0, 0, 0, 0.17, 0.17], [0.05, h * 0.5, 0.12, 0.15, 0.15], [0, h, -0.02, 0.14, 0.14], [0, h + 0.04, -0.22, 0.24, 0.17], [0, h - 0.02, -0.4, 0.1, 0.08]], Color(0.42, 0.72, 0.36))); for s in [-1, 1]: w.add_child(ball(Vector3.ONE * 0.07, Color(1, 0.95, 0.4), Vector3(0.08 * s, h + 0.13, -0.24)))
	return o
static func turret() -> Node3D:   # it looks north until it has somebody to look at
	var o := Node3D.new(); var br := Color(0.72, 0.5, 0.26)
	for a in 3: var w := TAU * a / 3; var d := Vector3(cos(w), 0, sin(w)); o.add_child(limb([[d.x * 0.1, 0.62, d.z * 0.1, 0.15, 0.15], [d.x * 0.42, 0.42, d.z * 0.42, 0.12, 0.12], [d.x * 0.5, 0.05, d.z * 0.5, 0.1, 0.1]], br.darkened(0.35))); o.add_child(ball(Vector3(0.2, 0.1, 0.2), br.darkened(0.1), d * 0.52 + Vector3.UP * 0.05, false))
	o.add_child(disc_of(0.25, 0.14, br.darkened(0.2), Vector3(0, 0.66, 0), false)); var h := Node3D.new(); h.name = "Head"; h.position.y = 0.95; o.add_child(h)
	h.add_child(made(Vector3(0.62, 0.42, 0.7), br)); h.add_child(made(Vector3(0.7, 0.1, 0.78), br.lightened(0.25), Vector3(0, 0.22, 0))); for s in [-1, 1]: h.add_child(made(Vector3(0.08, 0.3, 0.42), Color(0.42, 0.45, 0.52), Vector3(0.33 * s, 0, -0.05))); h.add_child(rod(Vector3(0.12, 0.34, 0.12), Color(0.42, 0.45, 0.52), Vector3(0.18 * s, 0.34, 0.24)))
	h.add_child(limb([[0, 0, -0.3, 0.3, 0.3], [0, 0, -0.72, 0.24, 0.24], [0, 0, -0.86, 0.32, 0.32], [0, 0, -0.92, 0.32, 0.32]], br.darkened(0.4))); h.add_child(ball(Vector3(0.2, 0.2, 0.12), Color(1, 0.6, 0.2), Vector3(0, 0, -1.02))); h.add_child(ball(Vector3(0.34, 0.14, 0.2), Color(1, 0.75, 0.3), Vector3(0, 0.3, -0.26)))
	return o
static func web(r: float) -> Node3D:   # spokes and two rings, flat on the ground
	var o := Node3D.new(); var c := Color(0.92, 0.88, 1); var n := 8
	for i in n:
		var a := TAU * i / n; var s := block(Vector3(0.05, 0.04, r), c, Vector3(sin(a) * r * 0.5, 0.06, cos(a) * r * 0.5), true); s.rotation.y = a; o.add_child(s)
		for k in ([0.45, 0.85] if r < 2.0 else [0.3, 0.6, 0.9]): var d: float = r * k * cos(PI / n); var b := a + PI / n; var t := block(Vector3(2.0 * r * k * sin(PI / n), 0.04, 0.05), c, Vector3(sin(b) * d, 0.06, cos(b) * d), true); t.rotation.y = b; o.add_child(t)
	return o
static func slag() -> Node3D:   # molten rock, cooling
	var o := Node3D.new(); var k := Color(0.27, 0.22, 0.24)
	var line := [[0.12, 2.55, 0.1, 0.2, 0.2], [0.3, 2.0, 0.34, 0.26, 0.26], [-0.12, 1.45, 0.46, 0.2, 0.2], [0.24, 0.9, 0.62, 0.3, 0.3], [0.0, 0.25, 0.8, 0.46, 0.36]]   # it runs down between the lumps, on every side
	for x in [[Vector3(1.8, 1.4, 1.7), Vector3(0, 0.45, 0), 0], [Vector3(1.3, 1.4, 1.25), Vector3(0.05, 1.3, 0), 1], [Vector3(0.85, 1.1, 0.9), Vector3(-0.05, 2.15, 0), 2], [Vector3(0.8, 0.8, 0.8), Vector3(0.75, 0.25, -0.3), 3], [Vector3(0.75, 0.8, 0.7), Vector3(-0.72, 0.4, 0.35), 4]]: var b := chip(x[0], k.lightened(0.05 * x[2]), x[1], x[2]); b.rotation.y = x[2] * 1.3; o.add_child(b)
	for i in 3: var l := limb(line, Color(1, 0.5 + 0.08 * i, 0.15), true); l.rotation.y = TAU * i / 3.0; l.scale = Vector3(1.05, 1.0 - 0.14 * i, 1.05); o.add_child(l)
	o.add_child(ball(Vector3(0.42, 0.16, 0.42), Color(1, 0.86, 0.4), Vector3(-0.02, 2.62, 0)))
	return o
static func flame(m: Node3D, at: Vector3, yaw: float, reach: float, cone: float, venom := false) -> void:   # a breath of forge fire that fills its cone
	if off: return
	var p := Effect.fire(1.0); p.mesh = (p.mesh as QuadMesh).duplicate(); (p.mesh as QuadMesh).size = Vector2.ONE * 1.1; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINT
	p.emitting = false; p.local_coords = true; p.amount = 26; p.one_shot = true; p.explosiveness = 0.75; p.lifetime = 0.4; p.direction = Vector3.FORWARD; p.spread = cone * 0.5; p.flatness = 0.75; p.gravity = Vector3(0, 2.5, 0)
	p.initial_velocity_min = reach / 0.4 * 0.6; p.initial_velocity_max = reach / 0.4 * 1.2; p.scale_amount_min = 0.5; p.scale_amount_max = 1.2
	var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 0.97, 0.7), Color(1, 0.62, 0.15), Color(0.75, 0.2, 0.08)]); g.offsets = PackedFloat32Array([0.0, 0.4, 1.0]); p.color_ramp = g
	if venom: g.colors = PackedColorArray([Color(0.95, 1, 0.6), Color(0.6, 0.85, 0.2), Color(0.2, 0.42, 0.16)])
	var cu := Curve.new(); cu.add_point(Vector2(0, 0.5)); cu.add_point(Vector2(0.6, 1)); cu.add_point(Vector2(1, 0)); p.scale_amount_curve = cu
	m.add_child(p); p.global_position = at; p.rotation.y = yaw; p.restart(); p.finished.connect(p.queue_free)
static func bats(r: float) -> Node3D:   # they circle by themselves
	var o := Node3D.new()
	for i in 14: var p := Node3D.new(); var a := TAU * i / 14.0; var d := r * (0.45 + 0.5 * fmod(i * 0.37, 1.0)); p.position = Vector3(cos(a) * d, 0.6 + 0.8 * fmod(i * 0.53, 1.0), sin(a) * d); p.rotation.y = PI - a; p.add_child(shot("bat")); o.add_child(p)
	return o
static func flowers(r: float, n: int, c: Color) -> Node3D:
	var o := Node3D.new()
	if off: return o
	for i in n:
		var a := randf() * TAU; var d := sqrt(randf()) * r; var h := randf_range(0.25, 0.6); var at := Vector3(cos(a) * d, 0, sin(a) * d)
		o.add_child(block(Vector3(0.05, h, 0.05), Color(0.35, 0.55, 0.3), at + Vector3.UP * h * 0.5)); var bud := cut("petal", Vector3(0.26, 0.2, 0.3), c.lightened(randf() * 0.3), at + Vector3.UP * h); bud.rotation = Vector3(randf_range(-0.4, 0.4), a, 0); o.add_child(bud); o.add_child(ball(Vector3(0.1, 0.1, 0.1), Color(1, 0.88, 0.45), at + Vector3.UP * (h + 0.09)))
	return o
static func thorns(r: float) -> Node3D:
	var o := Node3D.new()
	if off: return o
	for i in 16:
		var a := randf() * TAU; var d := sqrt(randf()) * r; var h := randf_range(0.5, 1.3)
		var b := cone(Vector3(0.24, h * 1.15, 0.24), Color(0.36, 0.5, 0.26), Vector3(cos(a) * d, h * 0.4, sin(a) * d)); b.rotation = Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)); o.add_child(b)
	return o

# --- lines ---
const TOP := 6.0
const SHAFT := "shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec4 col : source_color;
void fragment() { vec3 a = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); vec3 v = VIEW - dot(VIEW, a) * a; float f = dot(normalize(NORMAL), normalize(v + vec3(0.0, 0.0, 0.0001))); ALBEDO = mix(col.rgb * 0.92, mix(col.rgb, vec3(1.0), 0.82), step(0.76, f)); }"
static func shaft(c: Color) -> ShaderMaterial:   # light in one piece: nearly white inside, its own colour at the edge
	var k := ["shaft", c]
	if not mats.has(k): var q := ShaderMaterial.new(); q.shader = _shader("shaft", SHAFT); q.set_shader_parameter("col", c); mats[k] = q
	return mats[k]
static func beam(m: Node3D, a: Vector3, b: Vector3, c: Color, w := 0.08, secs := 0.06) -> void:
	if off or a.distance_to(b) < 0.1: return
	# what comes down from the sky starts below the camera: nearer than that it would cover half the screen
	if a.y > TOP and b.y < TOP: a = a.lerp(b, (a.y - TOP) / (a.y - b.y))
	if not pebbles.has("beam"): var y := CylinderMesh.new(); y.top_radius = 0.5; y.bottom_radius = 0.5; y.height = 1.0; y.radial_segments = 24; y.rings = 1; pebbles["beam"] = y
	var n := _solid(pebbles["beam"], c, Vector3.ZERO, true); n.material_override = shaft(c); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(n)
	var up := (b - a).normalized(); var x := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.BACK).normalized()
	n.global_transform = Transform3D(Basis(x * w, up * a.distance_to(b), x.cross(up) * w), (a + b) * 0.5); n.reset_physics_interpolation(); _thin(n, secs)
const RAY := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform vec4 own : source_color; uniform float wide = 1.0; uniform float long = 8.0; uniform float t = 0.0;
void fragment(){ vec2 p = vec2((UV.x - 0.5) * wide * 1.3, UV.y * long); float r = wide * 0.5; float open = min(1.0, t * 9.0) * smoothstep(1.0, 0.55, t); float d = length(vec2(p.x, p.y - clamp(p.y, r, long - r))) / r; d += 0.05 * sin(p.y * 2.6 - t * 40.0) + 0.03 * sin(p.y * 7.0 - t * 70.0 + p.x * 4.0); d /= max(open, 0.01);
 float run = step(0.72, sin(p.y * 1.7 - t * 34.0 + abs(p.x / r) * 5.0)); vec3 c = mix(col.rgb, own.rgb, step(d, 0.76)); c = mix(c, mix(own.rgb, vec3(1.0), 0.55), step(d, 0.76) * run * 0.7); c = mix(c, vec3(1.0, 1.0, 0.94), step(d, 0.36)); ALBEDO = c; ALPHA = step(d, 1.0) * mix(0.9, 1.0, step(d, 0.76)); }"
static func ray(m: Node3D, a: Vector3, b: Vector3, side: Color, own: Color, w: float, secs: float) -> void:   # light let loose along a line, lying flat: white in the middle, its own colour round it, its side's along the edge
	if off or a.distance_to(b) < 0.3: return
	var mm := ShaderMaterial.new(); mm.shader = _shader("ray", RAY); var long := a.distance_to(b)
	for q in [["col", side], ["own", own], ["wide", w], ["long", long]]: mm.set_shader_parameter(q[0], q[1])
	var n := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(w * 1.3, long); n.mesh = q; n.material_override = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(n)
	n.position = (a + b) * 0.5; n.rotation.y = atan2(b.x - a.x, b.z - a.z)
	n.create_tween().tween_method(func(x): mm.set_shader_parameter("t", x), 0.0, 1.0, secs); _fade(n, secs)
static func _thin(n: Node3D, secs: float) -> void:   # it stays, and then closes to a thread
	var tw := n.create_tween(); tw.tween_interval(secs * 0.5); tw.tween_property(n, "scale", n.scale * (Vector3(0.02, 1, 0.02) if n.scale.y > n.scale.x * 1.01 else Vector3.ONE * 0.02), secs * 0.7).set_ease(Tween.EASE_IN); tw.tween_callback(n.queue_free)
static func zap(m: Node3D, a: Vector3, b: Vector3, c := Color(0.45, 0.72, 1.0)) -> void:   # a bolt: white hot, with its colour round it, a thinner fork or two leave it on the way
	if off: return
	if a.y > TOP and b.y < TOP: a = a.lerp(b, (a.y - TOP) / (a.y - b.y))
	var p := a; var n := maxi(3, int(a.distance_to(b) / 1.2)); var fork := randi_range(1, n - 1); var pale := c.lerp(Color.WHITE, 0.7)
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		if i < n: q += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.45
		var w := lerpf(0.24, 0.16, float(i) / n); beam(m, p, q, pale, w, 0.24); _halo(m, p, q, c, w * 3.6)
		if i < n: var k := ball(Vector3.ONE * w, pale, Vector3.ZERO, true); k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(k); k.global_position = q; k.reset_physics_interpolation(); _thin(k, 0.24)
		if i == fork or i == fork + 2:
			var way := (q - p).normalized().rotated(Vector3.UP, 1.1 if i == fork else -1.0) + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5)); var e := p + way * 0.8 + Vector3(randf_range(-0.6, 0.6), randf_range(-0.4, 0.2), randf_range(-0.6, 0.6)) + way * 0.5
			beam(m, p, p + way * 0.8, pale, 0.1, 0.18); beam(m, p + way * 0.8, e, pale, 0.06, 0.18); _halo(m, p, e, c, 0.3)
		p = q
	burst(m, b, c.lerp(Color.WHITE, 0.4), 10, 5.0, 0.11); pop(m, b, c, 1.5)
const HALO_ := "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 col : source_color; uniform float power = 1.0; void fragment(){ float d = abs(UV.x - 0.5) * 2.0; ALBEDO = col.rgb * power * pow(1.0 - d, 2.0) * smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.92, UV.y); }"
static func _halo(m: Node3D, a: Vector3, b: Vector3, c: Color, w: float) -> void:   # the air shining round it, turned to the camera
	var way := b - a; if way.length() < 0.1: return
	var mm := ShaderMaterial.new(); mm.shader = _shader("halo_line", HALO_); mm.set_shader_parameter("col", c); mm.set_shader_parameter("power", 0.9)
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; n.mesh = q; n.material_override = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(n)
	var up := way.normalized(); var x := up.cross(Vector3(0, 0.83, 0.56)); x = x.normalized() if x.length() > 0.05 else Vector3.RIGHT
	n.global_transform = Transform3D(Basis(x * w, up * way.length() * 1.08, x.cross(up)), (a + b) * 0.5); n.reset_physics_interpolation()
	n.create_tween().tween_method(func(v): mm.set_shader_parameter("power", v), 0.9, 0.0, 0.3).set_ease(Tween.EASE_IN); _fade(n, 0.3)
static func strike(m: Node3D, at: Vector3, r: float) -> void:
	if off: return
	zap(m, at + Vector3(randf_range(-2, 2), 16, randf_range(-2, 2)), at); ring(m, at, r, Color(0.75, 0.9, 1)); burst(m, at, Color(0.8, 0.92, 1), 14, 6.0)
static func trail(f: Fighter, secs: float, c: Color) -> void:
	if off: return
	var p := Effect.burst("fx_glow", Color(c, 0.6), 22, 1.0, 0.42, 0.4); p.one_shot = false; p.explosiveness = 0.0; p.local_coords = false
	p.amount = 22; p.lifetime = 0.4; p.gravity = Vector3.ZERO; p.spread = 180.0; p.initial_velocity_max = 0.8; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.35, 0.8, 0.35); p.position.y = 0.9
	f.add_child(p)
	var tw := p.create_tween(); tw.tween_interval(secs); tw.tween_callback(p.set_emitting.bind(false)); tw.tween_interval(0.8); tw.tween_callback(p.queue_free)
# --- made for the arena ---
const ARC := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, depth_test_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform vec4 side_col : source_color = vec4(0.0); uniform float t = 0.0; uniform int way = 1; uniform int kind = 0;
float h1(float n){ return fract(sin(n * 91.7) * 4375.5); }
float n1(float x){ float i = floor(x); return mix(h1(i), h1(i + 1.0), smoothstep(0.0, 1.0, fract(x))); }
float soft(float x){ return clamp(x / max(fwidth(x), 0.0001) + 0.5, 0.0, 1.0); }
void fragment(){ float side = abs(UV.x - 0.5) * 2.0; float head = t * 1.75; float far; float wide; float u = way == 1 ? UV.x : way == -1 ? 1.0 - UV.x : side;
 if (way == 2) { float v = UV.y * 0.8 + 0.2 * side * side; float back = min(head, 0.97) - v; float w = 0.42 * (1.0 - side * side); far = back; wide = w; }   // a wave driven outward
 else { float back = head - u; float k = clamp(back / 0.95, 0.0, 1.0); wide = 0.62 * pow(1.0 - k, 0.75) * smoothstep(0.0, 0.16, back) * smoothstep(0.0, 0.12, way == 3 ? 1.0 : u + 0.03) * step(0.0, back); far = 0.97 - UV.y; }   // a crescent, thick behind the weapon, thin where it began
 float go = 1.0 - smoothstep(0.62, 1.1, t); wide *= mix(0.35, 1.0, go); float has = 1.0; float x = way == 2 ? UV.x : u;
 if (kind == 0) wide *= 0.72;                                                                          // steel: thin and clean
 else if (kind == 1) { float b = far * 5.2; wide *= 1.25; has = soft(0.3 - abs(fract(b) - 0.5)); }                                  // claws: as many strokes as fingers
 else if (kind == 2) { float f = abs(fract(x * 9.0 + n1(x * 5.0) * 1.4) - 0.5) * 2.0; wide *= 0.55 + 0.95 * pow(1.0 - f, 1.4) * (0.6 + 0.6 * n1(x * 13.0 + 3.0)); }   // fire: tongues trailing inward
 else if (kind == 3) { far += 0.05 * sin(x * 30.0 - t * 9.0) - 0.05; wide *= 0.95 + 0.25 * sin(x * 19.0 + 1.0); has = 1.0 - soft(0.035 - length(vec2((fract(x * 8.0) - 0.5) * 0.4, far - wide * 0.72))) ; }   // water: a rolling edge, and bubbles
 else if (kind == 4) { far += 0.2 * abs(fract(x * 5.5) - 0.5) + 0.09 * abs(fract(x * 13.0) - 0.5) - 0.14; wide *= 0.6; }       // lightning
 else if (kind == 5) { float i = floor(x * 9.0); wide *= 0.85 + 0.75 * h1(i + 2.0); far -= 0.07 * h1(i + 7.0); }                     // stone: broken blocks
 else if (kind == 6) { float f = abs(fract(x * 11.0) - 0.5) * 2.0; wide = wide * 0.5 + wide * 1.1 * pow(1.0 - f, 5.0); }       // light: rays off its back
 else if (kind == 7) { float b = far * 4.0; wide *= 1.2; has = soft(0.16 + 0.1 * sin(x * 7.0 + floor(b) * 2.0) - abs(fract(b) - 0.5)); }     // wind: long thin strokes
 else if (kind == 8) { wide *= 0.5 + 0.75 * abs(sin(x * 15.7)); }                                                                       // leaves and petals, side by side
 else if (kind == 9) { wide *= 1.15; has = soft(n1(x * 12.0 + far * 5.0) * 0.6 + n1(far * 14.0 + x * 9.0) * 0.5 - 0.3 - 0.45 * far / max(wide, 0.05) - (1.0 - go) * 0.3); }   // shadow: it frays
 else if (kind == 10) { wide *= 1.05; has = 1.0 - soft(0.05 - abs(far - wide * 0.52)); }                                            // two blades
 else if (kind == 11) { float f = fract(x * 8.0); wide *= 0.45 + 1.0 * f * (0.7 + 0.5 * h1(floor(x * 8.0))); }                          // ice: a row of splinters
 float in_ = soft(far) * soft(wide - far) * step(0.012, wide) * has; float hot = soft(far - wide * 0.1) * soft(wide * 0.42 - far) * in_; float rim = in_ * (1.0 - soft(far - 0.028) * soft(wide - 0.028 - far));
 float lines = in_ * step(0.6, fract(far * 11.0)) * step(wide * 0.5, far);
 float floor_ = way == 2 ? step(UV.y, head) : step(way == 1 ? UV.x : way == -1 ? 1.0 - UV.x : side, head);
 ALBEDO = mix(mix(mix(col.rgb, col.rgb * 0.78, lines), vec3(1.0), hot * 0.9), mix(col.rgb * 0.3, side_col.rgb, side_col.a), rim * mix(0.7, 0.95, side_col.a)); ALPHA = max(in_ * mix(0.86, 1.0, hot) * mix(0.0, 1.0, min(go * 1.6, 1.0)), floor_ * go * 0.13 * smoothstep(0.0, 0.5, UV.y)) * col.a; }"
static func arc(m: Node3D, at: Vector3, yaw: float, reach: float, cone_: float, c: Color, secs := 0.24, way := 1, side := Color.TRANSPARENT, kind := 0) -> void:   # the sweep of a blow, seen from above: over whoever it goes through, with its side's colour round it
	if off: return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 24; var half := deg_to_rad(cone_) * 0.5
	for i in n: for j in 5: for k in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
		var a: float = half - half * 2.0 * k[0] / n; var o: float = k[1] / 5.0; var r := lerpf(reach * 0.3, reach, o)
		st.set_uv(Vector2(float(k[0]) / n, o)); st.add_vertex(Vector3(-sin(a) * r, o * 0.3 - 0.2, -cos(a) * r))
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); var mm := ShaderMaterial.new(); mm.shader = _shader("arc", ARC); mm.set_shader_parameter("col", c); mm.set_shader_parameter("way", way); mm.set_shader_parameter("kind", kind); mm.set_shader_parameter("side_col", side); mm.render_priority = 3; mi.material_override = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi); mi.position = at; mi.rotation.y = yaw
	mi.create_tween().tween_method(func(t): mm.set_shader_parameter("t", t), 0.0, 1.15, secs); _fade(mi, secs)

const GUST := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0); uniform float t = 0.0; uniform float turn = 0.0;
float soft(float x){ return clamp(x / max(fwidth(x), 0.0001) + 0.5, 0.0, 1.0); }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x) + turn - d * 2.6 + t * 1.1; float u = a / 6.2831853 * 7.0; float f = abs(fract(u) - 0.5) * 2.0; float odd = mod(floor(u), 2.0);
 float head = t * (1.0 + 0.12 * odd); float back = head - d; float long = 0.5 * (1.0 - t * 0.55); float k = clamp(back / long, 0.0, 1.0);
 float wide = (0.30 + 0.12 * odd) * pow(1.0 - k, 0.8) * smoothstep(0.0, 0.10, back) * step(d, 1.0); float far = wide - f; float in_ = soft(far) * step(0.015, wide);
 ALBEDO = mix(mix(col.rgb, vec3(1.0), 0.72), col.rgb, 1.0 - smoothstep(0.0, 0.16, far)); ALPHA = in_ * 0.8 * (1.0 - smoothstep(0.55, 1.0, t)); }"
static func gust(m: Node3D, at: Vector3, r: float, c: Color) -> void:   # wind that leaves somebody and carries off whoever stands near: curled strokes running outward, low and at the hip
	if off: return
	for y: float in [0.12, 0.85]:
		var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * r * 2.0 * (1.0 if y < 0.5 else 0.8); mi.mesh = q; var mm := ShaderMaterial.new(); mm.shader = _shader("gust", GUST); mm.set_shader_parameter("col", c); mm.set_shader_parameter("turn", y * 3.0); mi.material_override = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(mi); mi.position = at + Vector3.UP * y
		mi.create_tween().tween_method(func(t): mm.set_shader_parameter("t", t), 0.0, 1.0, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE); _fade(mi, 0.55)
static func thrust(m: Node3D, at: Vector3, yaw: float, reach: float, c: Color) -> void:   # a staff that is suddenly much longer
	if off: return
	var o := Node3D.new(); m.add_child(o); o.position = at; o.rotation.y = yaw
	o.add_child(limb([[0, 0, 0, 0.1, 0.1], [0, 0, -0.5, 0.1, 0.1], [0, 0, -0.94, 0.1, 0.1]], Color(0.24, 0.22, 0.3))); o.add_child(limb([[0, 0, -0.9, 0.15, 0.15], [0, 0, -0.95, 0.17, 0.17], [0, 0, -1.0, 0.14, 0.14]], c, true)); o.scale = Vector3(1, 1, 0.5)
	var tw := o.create_tween(); tw.tween_property(o, "scale:z", reach, 0.07).set_ease(Tween.EASE_OUT); tw.tween_interval(0.06); tw.tween_property(o, "scale:z", 0.3, 0.12); tw.tween_callback(o.queue_free)

const SHAPE := "uniform int shape = 0; uniform float hole = 0.0; uniform float thin = 1.0;
float box(vec2 v){ return length(max(v, 0.0)) + min(max(v.x, v.y), 0.0); }
float edge(vec2 q){ vec2 p = abs(q); if (shape == 1) return max(length(q) - 1.0, hole - length(q)); if (shape == 2) return box(p - vec2(1.0, thin)); if (shape == 3) return min(box(p - vec2(1.0, thin)), box(p.yx - vec2(1.0, thin))); if (shape == 4) return box(p - vec2(1.0)); if (shape == 5) { float o = 9.0; for (int i = 0; i < 3; i++) { float w = 2.0944 * float(i); vec2 u = vec2(cos(w), sin(w)); o = min(o, box(vec2(abs(dot(q, u) - 0.5) - 0.5, abs(q.x * u.y - q.y * u.x) - thin))); } return o; } return length(q) - 1.0; }
float deep(){ return shape == 1 ? (1.0 - hole) * 0.5 : (shape == 2 || shape == 3 || shape == 5 ? thin : 1.0); }
"   # the same outlines as form.gd, one metre being `rad`
const MARK := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0); uniform float prog = 1.0; uniform float px = 48.0; uniform float strong = 1.0; uniform bool foe = false; uniform bool only = false; uniform float rad = 3.0;
" + SHAPE + "void fragment(){ vec2 q = UV * 2.0 - 1.0; float s = edge(q); float d = 1.0 + s / deep(); float in_ = step(s, 0.0); float e = 2.6 / px; float ring = step(-e * (foe ? 3.0 : 1.7), s) * in_; float a = atan(q.y, q.x);
 float teeth = shape < 2 ? step(0.55, sin(a * 24.0)) * step(-e * 4.0, s) * in_ : 0.0; float grow = step(d, prog); float lip = step(prog - e * 1.6 / deep(), d) * grow * step(prog, 0.999);
 ALBEDO = mix(col.rgb, vec3(1.0), lip * 0.5); ALPHA = clamp(max(ring, teeth * 0.8) + grow * 0.2 + lip * 0.6 + in_ * 0.1 + (foe ? 0.2 * in_ * step(0.5, fract((q.x + q.y) * px * 0.045)) : 0.0), 0.0, 1.0) * col.a * strong; if (only) { ALBEDO = col.rgb; ALPHA = clamp(step(-0.1 / rad, s) * in_ * 0.95 + (foe ? step(0.4, sin(a * 24.0)) * step(-0.2 / rad, s) * in_ * float(shape < 2) : 0.0), 0.0, 1.0) * col.a; } }"
static func edge_of(r: float, c: Color, foe: bool, a: Dictionary) -> MeshInstance3D:   # only the outline, to lie on top of a painted patch: whose it is
	var n := mark(r, c, foe, a); var m: ShaderMaterial = n.material_override; m.set_shader_parameter("only", true); m.set_shader_parameter("rad", r); m.render_priority = 1; n.position.y = 0.12; return n
static func shaped(m: ShaderMaterial, a: Dictionary, rad: float) -> void:
	m.set_shader_parameter("shape", maxi(0, Form.NAMES.find(a.get("shape", "")))); m.set_shader_parameter("hole", a.get("hole", 0.0) / rad); m.set_shader_parameter("thin", a.get("thin", rad) / rad)
static func mark(r: float, c: Color, foe := false, a := {}) -> MeshInstance3D:   # ground that is about to be dangerous (or kind)
	var m := ShaderMaterial.new(); m.shader = _shader("mark", MARK); m.set_shader_parameter("foe", foe); m.set_shader_parameter("col", c); m.set_shader_parameter("px", clampf(r * 22.0, 24.0, 160.0)); shaped(m, a, r)
	return _flat(r, m)

static func drop(m: Node3D, at: Vector3, r: float, what: String, c: Color) -> void:   # how a marked spot goes off
	if off: return
	if Court.LANDS.has(what): Court.land(m, at, r, what); return
	match what:
		"strike": strike(m, at, r); boom(m, at + Vector3.UP * 0.4, r * 0.7, Color(0.75, 0.9, 1))
		"petals": ring(m, at, r, c); petals(m, at + Vector3.UP * 0.3, Color(1, 0.55, 0.7), 30, r * 4.0)
		"roots", "hands", "coils", "net", "frost", "brick", "inksplash", "thunderwall", "heat", "whirl", "molten", "omen", "oldskin", "shards", "trick", "steam", "etna", "drumfall", "whetstone", "goldapple", "winter", "blackfrost": Holds.land(m, at, r, what)
		"glyph", "written":
			ring(m, at, r, c); burst(m, at, c.lightened(0.3), 20, 6.0)
			for k in 8: var a := TAU * k / 8.0; beam(m, at + Vector3(cos(a) * r * 0.8, 0, sin(a) * r * 0.8), at + Vector3(cos(a) * r * 0.8, 2.2 if what == "glyph" else 5.0, sin(a) * r * 0.8), c, 0.16, 0.22)
		"sunfall":
			boom(m, at, r, Color(1, 0.75, 0.3)); ring(m, at, r, Color(1, 0.8, 0.4)); burst(m, at, Color(1, 0.7, 0.25), 24, 9.0, 0.17); beam(m, at + Vector3.UP * 26.0, at, Color(1, 0.85, 0.5), 0.22, 0.14)
		"pillar":
			quake(m, at, r, Color(0.7, 0.6, 0.4)); var o := Node3D.new(); m.add_child(o); o.position = at + Vector3.UP * 1.8; o.add_child(disc_of(0.54, 3.7, Color(0.24, 0.22, 0.34), Vector3.ZERO, false))   # his staff, grown
			for y in [-1.42, 1.5]: o.add_child(disc_of(0.68, 0.62, Color(1, 0.8, 0.35), Vector3(0, y, 0))); o.add_child(hoop(0.62, 0.13, Color(0.86, 0.26, 0.2), Vector3(0, y * 0.76, 0), false))
			var tw := o.create_tween(); tw.tween_interval(0.35); tw.tween_property(o, "position:y", 16.0, 0.25); tw.tween_callback(o.queue_free)
		"abyss": quake(m, at, r * 0.6, Color(0.2, 0.12, 0.16)); burst(m, at + Vector3.UP * 0.3, Color(1, 0.35, 0.12), 34, 9.0, 0.2)
		"wine": boom(m, at, r, Color(1, 0.35, 0.2)); burst(m, at + Vector3.UP * 0.4, Color(0.75, 0.1, 0.25), 26, 7.0, 0.18)
		"slag": quake(m, at, r, Color(0.32, 0.26, 0.28)); burst(m, at + Vector3.UP * 0.4, Color(1, 0.55, 0.15), 30, 8.0, 0.2)
		"dust": burst(m, at + Vector3.UP * 0.3, Color(0.75, 0.7, 0.62), 22, 6.0, 0.2); ring(m, at, r, Color(0.8, 0.75, 0.65))
		"quake": quake(m, at, r, Color(0.5, 0.45, 0.4)); burst(m, at + Vector3.UP * 0.3, Color(0.75, 0.7, 0.62), 26, 7.0, 0.22); ring(m, at, r, c)
		"blood": blot(m, at + Vector3.UP * 0.05, r, Color(0.6, 0.04, 0.08), 2.0); burst(m, at + Vector3.UP * 0.4, Color(0.85, 0.1, 0.14), 26, 6.5, 0.18)
		"splashdown": ring(m, at, r, Color(0.5, 0.85, 1)); ring(m, at, r * 0.55, Color(0.9, 1, 1)); burst(m, at + Vector3.UP * 0.3, Color(0.6, 0.9, 1), 34, 8.0, 0.18)
		"gate":   # two leaves of a bronze door, straight down
			quake(m, at, r * 0.8, Color(0.5, 0.4, 0.3)); var o := Node3D.new(); m.add_child(o); o.position = at; var bronze := Color(0.72, 0.47, 0.24); var gold := Color(1, 0.8, 0.38); var w := r * 0.84
			for s in [-1, 1]:
				o.add_child(made(Vector3(w, 2.3, 0.34), bronze, Vector3(w * 0.52 * s, 1.1, 0))); o.add_child(rod(Vector3(0.3, 2.7, 0.3), bronze.darkened(0.3), Vector3(w * 1.06 * s, 1.2, 0))); o.add_child(ball(Vector3.ONE * 0.42, gold, Vector3(w * 1.06 * s, 2.6, 0)))
				for y in [0.55, 1.65]: o.add_child(made(Vector3(w * 0.68, 0.78, 0.12), bronze.lightened(0.18), Vector3(w * 0.52 * s, y, 0.18)))
				o.add_child(hoop(0.2, 0.09, gold, Vector3(w * 0.2 * s, 1.1, 0.3))); o.get_child(-1).rotation.x = PI / 2
			var tw := o.create_tween(); tw.tween_interval(0.5); tw.tween_property(o, "position:y", -2.9, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(o.queue_free)
		"starfall":
			for k in 8: var a := TAU * k / 8.0; var p := at + Vector3(cos(a) * r * 0.72, 0, sin(a) * r * 0.72); beam(m, p + Vector3(1.0, 10.0, -2.0), p, Color(1, 0.85, 0.5), 0.2, 0.2); burst(m, p + Vector3.UP * 0.2, Color(1, 0.8, 0.45), 5, 4.0, 0.15)
			ring(m, at, r, Color(1, 0.75, 0.4))
		"eruption": quake(m, at, r, Color(0.35, 0.2, 0.18)); boom(m, at, r * 0.8, Color(1, 0.5, 0.15)); burst(m, at + Vector3.UP * 0.4, Color(1, 0.75, 0.3), 30, 10.0, 0.22); beam(m, at + Vector3.UP * 5.0, at, Color(1, 0.55, 0.2), 0.7, 0.35)
		"newfire": Spectacle.land(m, at, r, what); boom(m, at, r * 0.8, Color(1, 0.6, 0.2)); burst(m, at + Vector3.UP * 0.6, Color(0.3, 1, 0.95), 40, 11.0, 0.2)
		"glassfall":
			for k in 14:   # splinters of black glass, standing where they fell
				var a := k * 2.4; var s := Node3D.new(); m.add_child(s); s.position = at + Vector3(cos(a), 0, sin(a)) * r * sqrt((k + 0.5) / 14.0) + Vector3.UP * 0.35; s.rotation = Vector3(0.3 * sin(a), a, 0.3 * cos(a))
				var g := cut("blade", Vector3(0.42, 0.2, 1.35 - 0.2 * (k % 3)), Color(0.24, 0.17, 0.4), Vector3.ZERO, true); g.rotation.x = PI / 2; s.add_child(g); var e := cut("blade", Vector3(0.18, 0.26, 1.0 - 0.15 * (k % 3)), Color(0.7, 0.58, 1), Vector3(0.05, 0.02, 0)); e.rotation.x = PI / 2; s.add_child(e)
				var tw := s.create_tween(); tw.tween_interval(0.7 + 0.03 * k); tw.tween_property(s, "position:y", -1.0, 0.2); tw.tween_callback(s.queue_free)
			ring(m, at, r, Color(0.62, 0.5, 0.95)); burst(m, at + Vector3.UP * 0.3, Color(0.8, 0.72, 1), 20, 6.0, 0.12)
		"copal":   # incense: it wells up along the floor, then climbs and is gone
			puff(m, at + Vector3.UP * 0.3, r * 0.8, Color(0.95, 0.94, 0.9), 8)
			if not off:
				var p := Effect.smoke(1.2, Color(0.95, 0.94, 0.9, 0.5), 10); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = r * 0.7; p.spread = 15.0; p.gravity = Vector3(0, 2.2, 0); p.lifetime = 1.3; p.emitting = false; p.local_coords = true; m.add_child(p); p.global_position = at + Vector3.UP * 0.4; p.restart(); p.finished.connect(p.queue_free)
			burst(m, at + Vector3.UP * 0.2, Color(1, 0.6, 0.25), 10, 3.0, 0.14)
		"tail":   # down it comes, sting first, and up again
			quake(m, at, r * 0.7, Color(0.4, 0.3, 0.24)); burst(m, at + Vector3.UP * 0.3, Color(0.7, 1, 0.3), 16, 6.0, 0.16)
			var o := Node3D.new(); m.add_child(o); o.position = at; for k in 9: var q := k / 8.0; o.add_child(ball(Vector3(0.78, 0.7, 0.78) * (0.66 + 0.62 * q), Color(0.24, 0.16, 0.2) if k % 2 else Color(0.55, 0.32, 0.18), Vector3(0.0, 0.95 + 5.5 * sin(q * 1.9), -3.6 * q * q - 0.1), false))
			var tip := cone(Vector3(0.34, 1.0, 0.34), Color(1, 0.72, 0.25), Vector3(0, 0.35, 0.02)); tip.rotation.x = PI; o.add_child(tip); var tw := o.create_tween(); tw.tween_interval(0.14); tw.tween_property(o, "position:y", 9.0, 0.28).set_ease(Tween.EASE_IN); tw.tween_callback(o.queue_free)
		"clockfall": ring(m, at, r, Color(1, 0.9, 0.6)); ring(m, at, r * 0.6, Color(0.55, 0.4, 0.85)); boom(m, at, r * 0.7, Color(1, 0.85, 0.5)); for k in 12: var a := TAU * k / 12.0; burst(m, at + Vector3(cos(a), 0.05, sin(a)) * r * 0.9, Color(1, 0.92, 0.65), 3, 3.0, 0.14)
		"dawn": beam(m, at + Vector3.UP * 4.0, at, Color(1, 0.6, 0.62), r * 0.5, 0.5); burst(m, at + Vector3.UP * 0.3, Color(1, 0.82, 0.55), 10, 4.0, 0.16); petals(m, at + Vector3.UP * 0.4, Color(1, 0.55, 0.6), 8)
		"swans": ring(m, at, r, Color(0.9, 0.96, 1)); ring(m, at, r * 0.6, Color(0.65, 0.78, 1)); petals(m, at + Vector3.UP * 0.6, Color(1, 1, 1), 70, 8.0)
		"vintage": blot(m, at + Vector3.UP * 0.05, r, Color(0.5, 0.1, 0.36), 1.0); petals(m, at + Vector3.UP * 0.4, Color(0.55, 0.9, 0.4), 10); burst(m, at + Vector3.UP * 0.4, Color(0.8, 0.3, 0.65), 18, 5.0, 0.16)
		"vines":
			for k in 3:   # a shoot that curls up, with a leaf and a bunch
				var a := k * 2.1 + 0.4; var s := Node3D.new(); m.add_child(s); s.position = at + Vector3(cos(a), 0, sin(a)) * r * 0.5; s.rotation.y = a
				s.add_child(limb([[0, -0.2, 0, 0.17, 0.17], [0.1, 0.4, 0, 0.14, 0.14], [-0.06, 0.85, 0.05, 0.11, 0.11], [0.2, 1.15, 0, 0.08, 0.08], [0.32, 0.98, 0, 0.05, 0.05]], Color(0.42, 0.56, 0.26)))
				for z in 2: var f := cut("leaf", Vector3(0.36, 0.1, 0.56), Color(0.4, 0.74, 0.34), Vector3(0.22 if z else -0.22, 0.42 + 0.34 * z, 0.05)); f.rotation = Vector3(-0.35, -PI / 2 if z else PI / 2, 0); s.add_child(f)
				for z in 4: s.add_child(ball(Vector3.ONE * 0.2, Color(0.66, 0.24, 0.62), Vector3(-0.14 + 0.13 * (z % 2), 0.62 - 0.12 * z, 0.18)))
				s.scale = Vector3(1, 0.1, 1); var tw := s.create_tween(); tw.tween_property(s, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(0.85); tw.tween_property(s, "scale", Vector3(1, 0.02, 1), 0.22); tw.tween_callback(s.queue_free)
			burst(m, at + Vector3.UP * 0.2, Color(0.5, 0.8, 0.35), 5, 4.0, 0.14)
		"ribs":
			quake(m, at, r, Color(0.45, 0.6, 0.35)); var o := Node3D.new(); m.add_child(o); o.position = at; for s in [-1, 1]: for k in 4: var z := (k - 1.5) * r * 0.45; o.add_child(limb([[r * 0.78 * s, -0.2, z, 0.3, 0.3], [r * 1.0 * s, 0.7, z, 0.3, 0.28], [r * 0.82 * s, 1.5, z, 0.26, 0.24], [r * 0.45 * s, 1.95, z, 0.2, 0.18], [r * 0.12 * s, 1.9, z, 0.05, 0.05]], Color(0.95, 0.92, 0.8)))
			var tw := o.create_tween(); tw.tween_interval(1.2); tw.tween_property(o, "position:y", -2.2, 0.3); tw.tween_callback(o.queue_free)
		"peak": Spectacle.land(m, at, r, what); quake(m, at, r, Color(0.6, 0.72, 0.85)); burst(m, at + Vector3.UP * 0.4, Color(0.92, 0.97, 1), 36, 9.0, 0.2)
		"stars":   # both of his eyes, one after the other
			for s in [-1, 1]: var p := at + Vector3(s * r * 0.4, 0, 0.2 * s); beam(m, p + Vector3(3.0 * s, 14.0, -6.0), p, Color(1, 0.96, 0.7), 0.24, 0.22); burst(m, p + Vector3.UP * 0.3, Color(1, 0.95, 0.6), 14, 6.0, 0.16)
			ring(m, at, r, Color(0.75, 0.88, 1)); boom(m, at, r * 0.7, Color(1, 0.95, 0.7))
		"tapestry", "noon", "sunrise": Spectacle.land(m, at, r, what); boom(m, at, r * 0.7, Color(1, 0.8, 0.4) if what != "tapestry" else c)
		_: boom(m, at, r, c); ring(m, at, r, c)
