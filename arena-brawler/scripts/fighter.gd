class_name Fighter
extends Node3D
## What you see of a champion. It follows a Body and never changes it.
const BIG := 1.14                # drawn a little larger than life
var b: Body
var view: Node3D
var match_: Node3D               # effects are added here
var d: Dictionary
var model: FighterModel
var cmd := {"yaw": 0.0, "pitch": 0.0}
var velocity := Vector3.ZERO
var grounded := true
var fire_cd := 0.0
var reloading := 0.0
var draw := 0.0
var vars := {}
var height := 0.0
var shown := {}
var marks: Node3D                # the ring at their feet
var tell: MeshInstance3D         # the shape of a blow a foe is winding up
var foe := false
var was_alive := true

func setup(body: Body, v: Node3D, col: Color, mine: bool, kin: bool) -> void:
	b = body; view = v; match_ = v; d = {"fire": {"reload": 1.0}}
	model = FighterModel.new(); add_child(model); model.friendly = kin
	model.setup(b.d.model, b.d.h * BIG, b.d.top / 16.0); model.set_rim(col); model.rim.set_shader_parameter("w", 0.024 if kin else 0.034)
	marks = Fx.feet(b.r + 0.34, col, not kin); add_child(marks); tell = Fx.tell(col); add_child(tell); foe = not kin
	cmd.yaw = yaw_of(b.face); model.rotation.y = cmd.yaw
	model.animate(self, 0.0)

func _tell() -> void:
	var a: Dictionary = b.abil[b.cast.slot] if foe and b.cast and b.alive and b.cast.slot != "m1" else {}
	tell.visible = a.get("kind", "") in ["swing", "nova", "dash"] and (a.has("dmg") or a.has("fx")) and b.cast.all > 0.14
	if not tell.visible: return
	var far: float = a.reach + 0.3 if a.kind == "swing" else (a.rad if a.kind == "nova" else a.range)
	tell.scale = Vector3(far, 1, far); tell.position.y = 0.05 - height; tell.rotation.y = yaw_of(b.face)
	var m: ShaderMaterial = tell.material_override
	m.set_shader_parameter("half", PI if a.kind == "nova" else (deg_to_rad(maxf(a.cone, 8.0)) * 0.5 if a.kind == "swing" else 0.0)); m.set_shader_parameter("lane", (b.r + 0.35) / far if a.kind == "dash" else 0.0); m.set_shader_parameter("prog", 1.0 - b.cast.t / b.cast.all)

static func yaw_of(v: Vector2) -> float: return atan2(-v.x, -v.y)
func has(n: String) -> bool: return b.has(n)
func facing() -> Vector3: return Vector3(b.face.x, 0, b.face.y)
func chest() -> Vector3: return global_position + Vector3.UP * b.d.h * 0.55
func head_pos() -> Vector3: return global_position + Vector3.UP * b.d.h * 0.9

func follow(k: float, dt: float) -> void:
	var p := b.was.lerp(b.pos, k) + b.slip
	b.slip *= exp(-dt * 12.0)
	var up := 0.0
	if b.move.get("kind", "") == "leap": up = sin(clampf(b.move.t / b.move.all, 0, 1) * PI) * 2.4
	height = lerpf(height, up, 1.0 - exp(-dt * 26.0))
	position = Vector3(p.x, height, p.y); grounded = height < 0.25
	marks.position.y = 0.06 - height; _tell()
	cmd.yaw = yaw_of(b.face)
	velocity = Vector3(b.vel.x, 0.0, b.vel.y) if b.move.is_empty() or b.move.kind == "dash" else Vector3.ZERO
	fire_cd = 1.0 if b.cast else 0.0
	for n in ["stun", "sleep", "charm", "lure", "fear", "slow", "root", "fury", "ink", "rot", "ghost", "hide", "burn", "steady", "aegis", "counter"]:
		var on := b.has(n)
		if shown.get(n, false) != on: shown[n] = on; model.status({"hide": "hidden"}.get(n, n), on)
	if b.alive != was_alive:
		was_alive = b.alive; marks.visible = b.alive
		if b.alive: model.revive()
		else: model.die(Vector3(-b.face.x, 0, -b.face.y) * 2.0)
