class_name Stream
extends Node3D
## A thread between two fighters that lasts: a heal, a chain, a gaze. It is told every tick that it still holds,
## swells when it starts, hangs in a curve that trails behind both ends, and thins out when it is let go.
const STYLE := {   # colour, second colour, thickness, sag, beads, bead size, speed towards the target (minus: back to the caster)
	"bloom": [Color(1, 0.55, 0.75), Color(1, 0.85, 0.92), 0.06, 0.7, 20, 0.17, 1.1],
	"silk": [Color(0.93, 0.88, 1), Color.WHITE, 0.035, 0.35, 10, 0.07, 1.3],
	"chain": [Color(0.62, 0.42, 0.95), Color(0.85, 0.7, 1), 0.035, 0.2, 26, 0.19, -1.4],
	"tide": [Color(0.30, 0.78, 0.92), Color(0.86, 0.98, 1), 0.13, -0.25, 26, 0.19, -3.2],   # a rope of sea, hauled in
	"gaze": [Color(0.7, 1, 0.4), Color(0.9, 1, 0.7), 0.09, 0.0, 12, 0.08, 1.8],
	"bond": [Color(1, 0.7, 0.8), Color(1, 0.9, 0.92), 0.02, 0.4, 5, 0.06, 0.4]}
var f: Fighter; var to: Fighter
var style := ""
var kept := 0.0                  # still held for this long
var life := 0.0                  # 0 thin, 1 full
var t := 0.0
var mid := Vector3.INF; var mid_v := Vector3.ZERO
var last_b := Vector3.ZERO
var ribbon := ImmediateMesh.new()
var beads := MultiMesh.new()
var halo := MultiMesh.new()       # what winds round the one who is held
const ROUND := 14

static func hold(from: Fighter, target: Fighter, kind: String) -> void:
	var n: Stream = from.get_node_or_null("Stream_" + kind)
	if n == null:
		n = Stream.new(); n.name = "Stream_" + kind; n.f = from; n.style = kind; n.to = target; from.add_child(n)
	if n.to != target: n.to = target; n.life *= 0.3
	n.kept = 0.12
	if kind in ["bloom", "silk", "chain", "tide"]: from.body.pour = 0.15

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var s: Array = STYLE[style]
	var r := MeshInstance3D.new(); r.mesh = ribbon; r.material_override = Fx.glow(s[0], 0.85); r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.extra_cull_margin = 100.0; add_child(r)
	beads.transform_format = MultiMesh.TRANSFORM_3D; var b: PrimitiveMesh; var k: float = s[5]
	if style == "chain": var link := TorusMesh.new(); link.inner_radius = k * 0.42; link.outer_radius = k * 0.78; link.rings = 14; link.ring_segments = 6; b = link
	elif style == "bloom": beads.mesh = petal(k, s[1], s[0])
	else: var bead := SphereMesh.new(); bead.radius = k * 0.5; bead.height = k; bead.radial_segments = 12; bead.rings = 6; b = bead
	if b: beads.mesh = b
	beads.instance_count = s[4]
	halo.transform_format = MultiMesh.TRANSFORM_3D; halo.mesh = b if b else petal(k, s[1], s[0]); halo.instance_count = ROUND if style != "bond" else 0
	var hm := MultiMeshInstance3D.new(); hm.multimesh = halo; hm.material_override = _bead(s[0]); hm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hm.extra_cull_margin = 100.0; add_child(hm)
	var mm := MultiMeshInstance3D.new(); mm.multimesh = beads; mm.material_override = _bead(s[1]); mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mm.extra_cull_margin = 100.0; add_child(mm)

static var petals: ArrayMesh
static func petal(k: float, pale: Color, deep: Color) -> ArrayMesh:   # cupped, notched at the tip, deep at the root and pale at the rim
	if petals: return petals
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var up := 7; var wide := 6
	for i in up + 1:
		var v := float(i) / up; var w := 0.62 * pow(sin(PI * lerpf(0.04, 0.80, v)), 0.8)
		for j in wide + 1:
			var u := float(j) / wide * 2.0 - 1.0; var y := v * (1.0 - 0.16 * v * exp(-u * u * 9.0) - 0.14 * v * u * u)
			st.set_color(deep.darkened(0.16).lerp(pale, clampf(v * 0.85 + absf(u) * 0.25 * v - 0.18 * float(j == wide / 2) * (1.0 - v), 0.0, 1.0))); st.add_vertex(Vector3(u * w, (y - 0.5) * 1.35, (u * u * 0.30 + v * v * 0.28) * 0.9) * k)
	for i in up:
		for j in wide: var a := i * (wide + 1) + j; for q: int in [a, a + 1, a + wide + 1, a + 1, a + wide + 2, a + wide + 1]: st.add_index(q)
	petals = st.commit(); return petals
static var leaf: StandardMaterial3D
static func leafy() -> StandardMaterial3D:
	if leaf == null: leaf = StandardMaterial3D.new(); leaf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; leaf.vertex_color_use_as_albedo = true; leaf.vertex_color_is_srgb = true; leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	return leaf

func _bead(c: Color) -> Material:   # links and drops are things, with a light side and a dark one; the rest is only light
	if style == "bloom": return leafy()
	if style not in ["chain", "tide"]: return Fx.glow(c)
	var m := StandardMaterial3D.new(); m.albedo_color = c.darkened(0.25); m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 0.35 if style == "chain" else 0.25; m.roughness = 0.18; m.metallic_specular = 0.9; m.rim_enabled = true; m.rim = 0.8; m.rim_tint = 0.3; return m

func _process(dt: float) -> void:
	kept -= dt; t += dt
	var on := kept > 0.0 and is_instance_valid(to) and f.alive
	life = move_toward(life, 1.0 if on else 0.0, dt * ((6.0 if on else 4.0) if style != "tide" else 16.0 if on else 5.0))
	if life <= 0.0 and not on: queue_free(); return
	var s: Array = STYLE[style]
	var eye := get_viewport().get_camera_3d()
	var a := f.get_global_transform_interpolated().origin + (f.muzzle() - f.global_position)
	if eye and f == f.match_.me and eye.global_position.distance_to(f.head_pos()) < 1.5: a = eye.global_transform * (Vector3(0.27, 0.08, -1.35) if style != "gaze" else Vector3(0.0, -0.6, -1.5))   # out of the hand you see; a look comes from under the brow, or it would be a dot
	elif f.body and f.body.staff > 0.0: a = f.body.tip()
	var hands := Projectile.view
	if style != "gaze" and is_instance_valid(hands) and hands.f == f and hands.is_visible_in_tree(): a = hands.tip()   # out of the very end of what I hold
	if is_instance_valid(to): last_b = to.get_global_transform_interpolated().origin + (to.center() - to.global_position)
	var b := last_b; var long := a.distance_to(b)
	if long < 0.2: return
	var want: Vector3 = (a + b) * 0.5 + Vector3.DOWN * s[3] * clampf(long / 8.0, 0.3, 1.4) + Vector3(sin(t * 1.3), 0, cos(t * 1.1)) * 0.12 * float(s[3] > 0.0)
	if mid == Vector3.INF: mid = want
	mid_v += ((want - mid) * 90.0 - mid_v * 13.0) * minf(dt, 0.033); mid += mid_v * minf(dt, 0.033)
	if mid.distance_to(want) > 4.0: mid = want; mid_v = Vector3.ZERO
	var grow := life * life * (3.0 - 2.0 * life)
	var at := func(u: float) -> Vector3: return a.lerp(mid, u).lerp(mid.lerp(b, u), u)
	var near := func(p: Vector3) -> float: return clampf((eye.global_position.distance_to(p) - 0.7) / 3.0, 0.0, 1.0) if eye else 1.0   # what comes close to the eye thins out, mine or in the replay
	ribbon.clear_surfaces(); ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var reach := grow if on else 1.0
	for i in 21:
		var u := i / 20.0 * reach; var p: Vector3 = at.call(u); var d: Vector3 = (at.call(minf(u + 0.03, 1.03)) - p).normalized()
		var side := d.cross(eye.global_position - p).normalized() if eye else Vector3.RIGHT
		var w: float = s[2] * grow * (0.75 + 0.45 * sin(u * 16.0 - t * 9.0 * signf(s[6]))) * lerpf(0.35, 1.0, smoothstep(0.0, 0.25, u)) * near.call(p)
		ribbon.surface_add_vertex(p + side * w); ribbon.surface_add_vertex(p - side * w)
	ribbon.surface_end()
	for i in beads.instance_count:
		var u := fposmod(float(i) / beads.instance_count + t * s[6] * 0.5, 1.0); var size: float = sin(u * PI) ** 0.5 * grow * float(u <= reach)
		var p: Vector3 = at.call(u); var d: Vector3 = at.call(u + 0.02) - p; var around := Vector3.ZERO
		if style == "tide": var sd2 := d.cross(Vector3.UP).normalized(); var tw := u * 11.0 + i * PI + t * 5.0; around = (sd2 * cos(tw) + sd2.cross(d).normalized() * sin(tw)) * 0.17 * sin(u * PI); size *= 0.6 + 0.5 * fposmod(i * 0.618, 1.0)   # two strands of drops, wound round each other
		if style == "bloom":   # petals wind round the thread
			var up := Vector3.UP; var sd := d.cross(up).normalized(); around = (sd * cos(u * 14.0 + i * 2.1 + t * 2.0) + sd.cross(d).normalized() * sin(u * 14.0 + i * 2.1 + t * 2.0)) * 0.24 * sin(u * PI)
		var basis := Basis.looking_at(d if d.length() > 0.001 else Vector3.FORWARD, Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT)
		if style == "bloom": basis = basis * Basis.from_euler(Vector3(t * 3.0 + i, t * 2.0 + i * 1.7, i))
		elif style == "chain" and i % 2: basis = basis * Basis(Vector3.FORWARD, PI * 0.5)
		beads.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * maxf(size * near.call(p), 0.001)), p + around))
	if halo.instance_count == 0 or not is_instance_valid(to): return
	var mine := eye != null and eye.global_position.distance_to(to.center()) < 1.7   # round my own head they would only be in the way
	var foot := to.get_global_transform_interpolated().origin; var tall: float = to.d.h; var wide: float = to.d.r + 0.35
	for i in ROUND:   # up from the feet to the crown, round and round
		var u := fposmod(float(i) / ROUND + t * 0.32, 1.0); var ang := u * TAU * 1.6 + i * TAU / 2.0 + t * 1.2; var r := wide * (1.0 - 0.45 * u * u)
		if style == "chain": u = 0.35 + 0.3 * float(i % 2); ang = TAU * i / ROUND + t * 2.0 * (1.0 if i % 2 else -1.0); r = wide
		var size: float = grow * (1.7 * sqrt(sin(u * PI)) if style != "chain" else 1.1)
		if mine: size = 0.0
		elif style == "tide": size *= 0.62
		elif style == "chain": size *= 1.25
		elif style == "bloom" and eye: size *= lerpf(0.5, 1.0, clampf((eye.global_position.distance_to(foot) - 2.0) / 5.0, 0.0, 1.0))
		halo.set_instance_transform(i, Transform3D((Basis(Vector3.UP, -ang) * Basis.from_euler(Vector3(0.5, 0, sin(t * 3.0 + i) * 0.6))).scaled(Vector3.ONE * maxf(size, 0.001)), foot + Vector3(cos(ang) * r, tall * u, sin(ang) * r)))
