class_name Whirl extends Node3D
## What flies round a fighter who spins: Xochipilli's petals, the bones Ah Puch shakes loose, the sand Set turns into.
## Your own circles you below the eyes and never crosses the middle of the view.
const KINDS := {   # how many, how fast in turns a second, how long each is drawn out along its way
	"petals": [30, 1.25, 1.0], "bones": [18, 1.35, 1.0], "sand": [70, 1.7, 1.0]}
var f: Fighter
var kind := "petals"
var secs := 1.0
var t := 0.0
var here := 0.0
var many := MultiMesh.new()

static func round_(who: Fighter, what: String, long: float) -> void:
	var old := who.get_node_or_null("Whirl"); if old: old.name = "Old"; old.queue_free()
	var w := Whirl.new(); w.name = "Whirl"; w.f = who; w.kind = what; w.secs = long; who.add_child(w)

func _ready() -> void:
	top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; global_transform = Transform3D.IDENTITY
	many.transform_format = MultiMesh.TRANSFORM_3D; var show_ := MultiMeshInstance3D.new(); show_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; show_.extra_cull_margin = 50.0
	match kind:
		"petals": many.mesh = Stream.petal(0.17, Color(1, 0.80, 0.90), Color(0.95, 0.42, 0.68)); show_.material_override = Stream.leafy()
		"bones": many.mesh = _bone(); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.96, 0.93, 0.84); m.roughness = 0.7; m.emission_enabled = true; m.emission = Color(0.35, 0.36, 0.30); show_.material_override = m
		_: var c := CapsuleMesh.new(); c.radius = 0.022; c.height = 0.5; c.radial_segments = 6; c.rings = 2; many.mesh = c; show_.material_override = Fx.glow(Color(0.98, 0.76, 0.42), 0.75)
	many.instance_count = KINDS[kind][0]; show_.multimesh = many; add_child(show_); _place()

static var bone: ArrayMesh
static func _bone() -> ArrayMesh:   # a shaft with two knuckles at each end
	if bone: return bone
	var st := SurfaceTool.new(); var c := CapsuleMesh.new(); c.radius = 0.024; c.height = 0.22; c.radial_segments = 8; c.rings = 2; st.append_from(c, 0, Transform3D.IDENTITY)
	var s := SphereMesh.new(); s.radius = 0.038; s.height = 0.076; s.radial_segments = 8; s.rings = 5
	for y: float in [-0.1, 0.1]: for x: float in [-0.026, 0.026]: st.append_from(s, 0, Transform3D(Basis.IDENTITY, Vector3(x, y, 0)))
	bone = st.commit(); return bone

func _process(dt: float) -> void:
	if not is_instance_valid(f): queue_free(); return
	t += dt; var stay := f.alive and t < secs
	here = move_toward(here, 1.0 if stay else 0.0, dt * (7.0 if stay else 3.0))
	if not stay and here <= 0.0: queue_free(); return
	_place()

func _place() -> void:
	var at := f.get_global_transform_interpolated().origin; var k: Array = KINDS[kind]; var eye := get_viewport().get_camera_3d()
	var own := eye != null and f == f.match_.me and eye.global_position.distance_to(f.head_pos()) < 0.8
	var low: float = f.d.h * 0.30 if own else 0.0; var tall: float = f.d.h * (0.44 if own else 1.0)
	for i in many.instance_count:
		var a1 := fposmod(i * 0.618, 1.0); var a2 := fposmod(i * 0.381 + 0.17, 1.0); var a3 := fposmod(i * 0.754 + 0.4, 1.0)
		var ang := a1 * TAU + t * TAU * float(k[1]) * (0.8 + 0.4 * a3); var r: float = (f.d.r + 0.55 + a2 * 0.75) * lerpf(0.5, 1.0, here) + (1.0 - here) * float(t > secs) * 1.2 + 0.45 * float(own)
		var y: float = tall * fposmod(a3 + t * 0.35, 1.0); var on := Vector3(sin(ang), 0, cos(ang)); var way := Vector3(cos(ang), 0.12, -sin(ang)).normalized()
		var fade := here * minf(1.0, 5.0 * sin(PI * y / tall) + 0.05)
		var b := Basis(on, way, on.cross(way)).orthonormalized()
		if kind != "sand": b = b * Basis.from_euler(Vector3(t * 5.0 + i, i * 1.3, t * 7.0 * (a1 - 0.4)))
		many.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * maxf(fade * (0.7 + 0.6 * a2), 0.001)), at + on * r + Vector3.UP * (y + low)))
