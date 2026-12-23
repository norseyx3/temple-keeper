class_name Fighter
extends Node3D
## What you see of a champion. It follows a Body and never changes it.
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
var was_alive := true

func setup(body: Body, v: Node3D, col: Color, mine: bool, kin: bool) -> void:
	b = body; view = v; match_ = v; d = {"fire": {"reload": 1.0}}
	model = FighterModel.new(); add_child(model); model.friendly = kin
	model.setup(b.d.model, b.d.h, b.d.top / 16.0); model.set_rim(col)
	marks = Fx.disc(b.r + 0.28, Color(1, 0.95, 0.7) if mine else col); add_child(marks)
	cmd.yaw = yaw_of(b.face); model.rotation.y = cmd.yaw
	model.animate(self, 0.0)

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
	marks.position.y = 0.0 - height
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
