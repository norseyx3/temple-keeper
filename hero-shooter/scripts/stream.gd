class_name Stream
extends Node3D
## A thread between two fighters that lasts: a heal, a chain, a gaze. It is told every tick that it still holds,
## swells when it starts, hangs in a curve that trails behind both ends, and thins out when it is let go.
const STYLE := {   # colour, second colour, thickness, sag, beads, bead size, speed towards the target (minus: back to the caster)
	"bloom": [Color(1, 0.55, 0.75), Color(1, 0.85, 0.92), 0.06, 0.7, 20, 0.17, 1.1],
	"silk": [Color(0.93, 0.88, 1), Color.WHITE, 0.035, 0.35, 10, 0.07, 1.3],
	"chain": [Color(0.62, 0.42, 0.95), Color(0.85, 0.7, 1), 0.05, 0.2, 22, 0.15, -1.4],
	"gaze": [Color(0.7, 1, 0.4), Color(0.9, 1, 0.7), 0.045, 0.0, 12, 0.08, 1.8],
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
	if kind in ["bloom", "silk", "chain"]: from.body.pour = 0.15

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var s: Array = STYLE[style]
	var r := MeshInstance3D.new(); r.mesh = ribbon; r.material_override = Fx.glow(s[0], 0.85); r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.extra_cull_margin = 100.0; add_child(r)
	beads.transform_format = MultiMesh.TRANSFORM_3D; var b: PrimitiveMesh; var k: float = s[5]
	if style == "chain": var link := TorusMesh.new(); link.inner_radius = k * 0.42; link.outer_radius = k * 0.78; link.rings = 14; link.ring_segments = 6; b = link
	else: var bead := SphereMesh.new(); bead.radius = k * 0.5; bead.height = k * (0.3 if style == "bloom" else 1.0); bead.radial_segments = 12; bead.rings = 6; b = bead   # petals are flat
	beads.mesh = b; beads.instance_count = s[4]
	halo.transform_format = MultiMesh.TRANSFORM_3D; halo.mesh = b; halo.instance_count = ROUND if style != "gaze" and style != "bond" else 0
	var hm := MultiMeshInstance3D.new(); hm.multimesh = halo; hm.material_override = Fx.glow(s[0]); hm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hm.extra_cull_margin = 100.0; add_child(hm)
	var mm := MultiMeshInstance3D.new(); mm.multimesh = beads; mm.material_override = Fx.glow(s[1]); mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mm.extra_cull_margin = 100.0; add_child(mm)

func _process(dt: float) -> void:
	kept -= dt; t += dt
	var on := kept > 0.0 and is_instance_valid(to) and f.alive
	life = move_toward(life, 1.0 if on else 0.0, dt * (6.0 if on else 4.0))
	if life <= 0.0 and not on: queue_free(); return
	var s: Array = STYLE[style]
	var eye := get_viewport().get_camera_3d()
	var a := f.get_global_transform_interpolated().origin + (f.muzzle() - f.global_position)
	if eye and f == f.match_.me and eye.global_position.distance_to(f.head_pos()) < 1.5: a = eye.global_transform * Vector3(0.27, 0.08, -1.35)   # out of the hand you see
	elif f.body and f.body.staff > 0.0: a = f.body.tip()
	if is_instance_valid(to): last_b = to.get_global_transform_interpolated().origin + (to.center() - to.global_position)
	var b := last_b; var long := a.distance_to(b)
	if long < 0.2: return
	var want: Vector3 = (a + b) * 0.5 + Vector3.DOWN * s[3] * clampf(long / 8.0, 0.3, 1.4) + Vector3(sin(t * 1.3), 0, cos(t * 1.1)) * 0.12 * float(s[3] > 0.0)
	if mid == Vector3.INF: mid = want
	mid_v += ((want - mid) * 90.0 - mid_v * 13.0) * minf(dt, 0.033); mid += mid_v * minf(dt, 0.033)
	if mid.distance_to(want) > 4.0: mid = want; mid_v = Vector3.ZERO
	var grow := life * life * (3.0 - 2.0 * life)
	var at := func(u: float) -> Vector3: return a.lerp(mid, u).lerp(mid.lerp(b, u), u)
	var near := func(p: Vector3) -> float: return clampf((eye.global_position.distance_to(p) - 0.7) / 3.5, 0.0, 1.0) if eye and is_instance_valid(to) and to == f.match_.me else 1.0   # what reaches me thins out before my eyes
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
		if style == "bloom":   # petals wind round the thread
			var up := Vector3.UP; var sd := d.cross(up).normalized(); around = (sd * cos(u * 14.0 + i * 2.1 + t * 2.0) + sd.cross(d).normalized() * sin(u * 14.0 + i * 2.1 + t * 2.0)) * 0.24 * sin(u * PI)
		var basis := Basis.looking_at(d if d.length() > 0.001 else Vector3.FORWARD, Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT)
		if style == "bloom": basis = basis * Basis.from_euler(Vector3(t * 3.0 + i, t * 2.0 + i * 1.7, i))
		elif style == "chain" and i % 2: basis = basis * Basis(Vector3.FORWARD, PI * 0.5)
		beads.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * maxf(size * near.call(p), 0.001)), p + around))
	if halo.instance_count == 0 or not is_instance_valid(to): return
	var mine := eye != null and eye.global_position.distance_to(to.head_pos()) < 1.0   # round my own head they would only be in the way
	var foot := to.get_global_transform_interpolated().origin; var tall: float = to.d.h; var wide: float = to.d.r + 0.35
	for i in ROUND:   # up from the feet to the crown, round and round
		var u := fposmod(float(i) / ROUND + t * 0.32, 1.0); var ang := u * TAU * 1.6 + i * TAU / 2.0 + t * 1.2; var r := wide * (1.0 - 0.45 * u * u)
		if style == "chain": u = 0.35 + 0.3 * float(i % 2); ang = TAU * i / ROUND + t * 2.0 * (1.0 if i % 2 else -1.0); r = wide
		var size: float = grow * (1.7 * sqrt(sin(u * PI)) if style != "chain" else 1.1)
		if mine: size = 0.0
		halo.set_instance_transform(i, Transform3D((Basis(Vector3.UP, -ang) * Basis.from_euler(Vector3(0.5, 0, sin(t * 3.0 + i) * 0.6))).scaled(Vector3.ONE * maxf(size, 0.001)), foot + Vector3(cos(ang) * r, tall * u, sin(ang) * r)))
