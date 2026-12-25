class_name AltarView extends Node3D
## A side altar: a low stone step anyone can walk over, with a golden bolt above it while it burns.
## The ring on the floor fills in the colour of the side that is claiming it.
const STEP := [[1.25, 0.0], [1.25, 0.05], [1.18, 0.09], [0.98, 0.09], [0.94, 0.06], [0.0, 0.06]]
const GOLD := Color(1.0, 0.8, 0.3)
var ring: MeshInstance3D
var sign_ := Node3D.new()
var fire: CPUParticles3D
var up := 0.0        # 1 while it burns
var spin := 0.0
var pop := 0.0
var high := 0.0     # it lifts out of the way of whoever stands under it
var small := 0.0    # and shrinks while a fight goes on around it (only those who can be seen count)

func build(flame: Color, look: Dictionary) -> void:
	var step := ArenaView.turned(STEP, (look.wall_tint as Color) * 0.55); step.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(step)
	ring = Fx.mark(Sim.ALTAR_R, GOLD); ring.position.y = 0.11; add_child(ring)
	var own := Art.prop("altar")
	if own: sign_.add_child(own)
	else:   # the badge that points here from the edge of the screen, hanging in the air
		var badge := Node3D.new(); badge.rotation.x = 0.6; badge.scale = Vector3.ONE * 0.9; sign_.add_child(badge)
		badge.add_child(Fx.disc_of(0.86, 0.12, Color(0.13, 0.12, 0.2), Vector3.ZERO, false)); badge.add_child(Fx.hoop(0.88, 0.11, GOLD))
		var n := MeshInstance3D.new(); n.mesh = _bolt(); n.position.y = 0.06; n.material_override = Fx.gleam(GOLD.lightened(0.1)); badge.add_child(n)
	add_child(sign_)
	if not Fx.off: fire = Effect.fire(0.9); Effect.paint(fire, flame); fire.position.y = 0.1; add_child(fire)

const BOLT := [[0.2, -0.66], [-0.4, 0.1], [-0.05, 0.1], [-0.2, 0.66], [0.4, -0.12], [0.05, -0.12], [0.34, -0.66]]
static var bolt: ArrayMesh
static func _bolt() -> ArrayMesh:   # a zigzag lying flat, thick enough to catch the light: its top a little smaller than its foot
	if bolt: return bolt
	var foot := PackedVector2Array(); for p in BOLT: foot.append(Vector2(p[0], p[1]))
	var top: PackedVector2Array = Geometry2D.offset_polygon(foot, -0.035)[0]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cap := Geometry2D.triangulate_polygon(top)
	for k in range(0, cap.size(), 3):
		var t := [top[cap[k]], top[cap[k + 1]], top[cap[k + 2]]]
		if (t[1] - t[0]).cross(t[2] - t[0]) < 0.0: t.reverse()
		for v: Vector2 in t: st.set_normal(Vector3.UP); st.add_vertex(Vector3(v.x, 0.12, v.y))
	for i in foot.size():
		var a := foot[i]; var b := foot[(i + 1) % foot.size()]; var out := Vector2(b.y - a.y, a.x - b.x).normalized(); if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.01, foot): out = -out
		var quad := [Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), _over(top, b), Vector3(a.x, 0, a.y), _over(top, b), _over(top, a)]
		if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(Vector3(out.x, 0.3, out.y)) > 0.0: quad.reverse()
		for v: Vector3 in quad: st.set_normal(Vector3(out.x, 0.6, out.y).normalized()); st.add_vertex(v)
	bolt = st.commit(); return bolt
static func _over(top: PackedVector2Array, v: Vector2) -> Vector3:
	var near := top[0]
	for q in top: if q.distance_to(v) < near.distance_to(v): near = q
	return Vector3(near.x, 0.12, near.y)

func taken() -> void: pop = 1.0

func follow(a: Dictionary, side: Color, fighting: bool, crowded: bool, dt: float) -> void:
	var lit: bool = a.t <= 0.0 and fighting
	up = move_toward(up, 1.0 if lit else 0.0, dt * (3.0 if lit else 6.0)); pop = maxf(0.0, pop - dt * 3.0); spin += dt * (1.4 + a.k * 7.0)
	sign_.visible = up > 0.01; high = move_toward(high, 1.0 if a.k > 0.0 else 0.0, dt * 4.0); small = move_toward(small, 1.0 if a.k > 0.0 or crowded else 0.0, dt * 4.0); sign_.position.y = 1.7 + high * 2.1 + sin(spin * 1.3) * 0.08 + pop * 0.8; sign_.rotation.y = sin(spin) * 0.35; sign_.scale = Vector3.ONE * maxf(0.01, up) * (1.0 - 0.5 * small)   # and makes itself small
	if fire: fire.emitting = lit
	var m := ring.material_override as ShaderMaterial; ring.visible = fighting
	m.set_shader_parameter("col", Color(side if a.k > 0.0 else GOLD, 1.0 if lit else 0.35)); m.set_shader_parameter("prog", a.k if lit else 1.0 - a.t / Sim.ALTAR_BACK)
