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
var body_of: MeshInstance3D       # and that shape standing up
var ground: MeshInstance3D
var told := ""; var col_ := Color.WHITE
var foe := false
var was_alive := true
var going := ""; var ghost_t := 0.0   # the leap, dash or blink under way
var wake: CPUParticles3D        # what they leave behind them on the floor

var crown := 0.0
var woe: Woe                    # stunned, charmed, rooted: see woe.gd
var guise: Guise                 # what they have turned into or ride: see guise.gd
var ward: Ward                  # shields, fury, wind: see ward.gd

func setup(body: Body, v: Node3D, col: Color, mine: bool, kin: bool) -> void:
	b = body; view = v; match_ = v; d = {"fire": {"reload": 1.0}}
	model = FighterModel.new(); add_child(model); model.friendly = kin
	model.hero = b.hero; model.chain = Chains.OF.get(b.hero, []) if b.d.model == Heroes.DATA[b.hero].model else []; model.setup(b.d.model, b.d.h * BIG, b.d.top / 16.0); model.set_rim(col); model.rim.set_shader_parameter("w", 0.024 if kin else 0.034)
	marks = Fx.feet(b.r + 0.34, col, not kin); add_child(marks); tell = Fx.tell(col); add_child(tell); foe = not kin; col_ = col
	cmd.yaw = yaw_of(b.face); model.rotation.y = cmd.yaw
	wake = Gait.wake(b.hero); if wake: add_child(wake)
	hilt = Node3D.new(); add_child(hilt); hilt.position.y = 0.85
	ward = Ward.new(); add_child(ward); woe = Woe.new(); add_child(woe)
	crown = clampf(_crown(), b.d.h * BIG, b.d.h * BIG * 1.4); model.animate(self, 0.0)

func _crown() -> float:   # how high the hat, the hair or the horns go: names and bars stay above them
	var head := model.find_child("head", true, false) as Node3D; var top := 0.0
	if head == null: return top
	for m: MeshInstance3D in head.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null: continue
		var x := Transform3D(); var n: Node3D = m
		while n != self: x = n.transform * x; n = n.get_parent()
		top = maxf(top, (x * m.get_aabb()).end.y)
	return top

func _tell() -> void:
	var a: Dictionary = b.abil[b.cast.slot] if foe and b.cast and b.alive and b.cast.slot != "m1" else {}
	var on: bool = a.get("kind", "") in ["swing", "nova", "dash"] and (a.has("dmg") or a.has("fx")) and b.cast.all > 0.14
	if told != (b.cast.slot if on else ""):
		if body_of: body_of.queue_free(); body_of = null
		if ground: ground.queue_free(); ground = null
		told = b.cast.slot if on else ""; tell.visible = on and a.kind != "nova"
		if on:
			var w: float = b.r + 0.35; var far: float = a.reach + 0.3 if a.kind == "swing" else a.get("range", 1.0)
			match a.kind:
				"nova": body_of = Volume.wall(a, a.rad, 0.2, col_, true); ground = Fx.mark(a.rad, col_, true, a); add_child(ground)
				"swing": body_of = Volume.curtain(Volume.wedge(far, a.cone), 0.2, col_, true)
				"dash": body_of = Volume.curtain([PackedVector2Array([Vector2(-w, 0), Vector2(-w, -far), Vector2(w, -far), Vector2(w, 0)])], 0.2, col_, true)
			add_child(body_of)
			var m: ShaderMaterial = tell.material_override; tell.scale = Vector3(far, 1, far)
			m.set_shader_parameter("half", deg_to_rad(maxf(a.get("cone", 0.0), 8.0)) * 0.5); m.set_shader_parameter("lane", w / far if a.kind == "dash" else 0.0)
	if not on: return
	var k: float = 1.0 - b.cast.t / b.cast.all; var y := yaw_of(b.face) if a.kind != "nova" else -Form.turned(a, b.face).angle()
	body_of.rotation.y = y; body_of.position.y = 0.05 - height; Volume.rise(body_of, 0.25 + 0.85 * k); tell.position.y = 0.05 - height; tell.rotation.y = y
	((ground if ground else tell).material_override as ShaderMaterial).set_shader_parameter("prog", k)
	if ground: ground.rotation.y = y; ground.position.y = 0.05 - height

func _go(dt: float) -> void:   # afterimages on the way; a little of themselves where they vanish and where they land
	var k: String = b.move.get("kind", "") if b.alive else ""; ghost_t -= dt; var seen_ := visible and not (foe and b.has("hide"))
	if k != going:
		if seen_ and (k == "blink" or going in ["blink", "leap"]): Gait.scatter(view, position, b, 10, 0.55)
		if seen_ and k == "blink": model.ghost(view, col_, 0.4); Bursts.vanish(view, Vector3(position.x, 0, position.z), b.hero, false)
		if seen_ and going == "blink": Bursts.vanish(view, Vector3(position.x, 0, position.z), b.hero, true)
		if going == "blink": model.bump.v[2] += 2.5
		going = k; ghost_t = 0.0
	if k in ["dash", "leap"] and ghost_t <= 0.0 and seen_: ghost_t = 0.055 if k == "dash" else 0.09; if guise == null: model.ghost(view, col_, 0.22)

static func yaw_of(v: Vector2) -> float: return atan2(-v.x, -v.y)
func has(n: String) -> bool: return b.has(n)
func facing() -> Vector3: return Vector3(b.face.x, 0, b.face.y)
func facing_yaw() -> Vector3: return Vector3(-sin(cmd.yaw), 0, -cos(cmd.yaw))
func chest() -> Vector3: return global_position + Vector3.UP * b.d.h * 0.55
func head_pos() -> Vector3: return global_position + Vector3.UP * b.d.h * 0.9

var hilt: Node3D                 # the sweep of a blow hangs here, so it goes and turns with them
func follow(k: float, dt: float) -> void:
	var p := b.was.lerp(b.pos, k) + b.slip
	b.slip *= exp(-dt * 12.0)
	var up := 0.0
	if b.move.get("kind", "") == "leap": up = sin(clampf(b.move.t / b.move.all, 0, 1) * PI) * 2.4
	elif b.has("shove"): up = sin(clampf(b.st.shove.t / b.st.shove.all, 0, 1) * PI) * minf(1.2, Vector2(b.st.shove.at).length() * 0.12)   # thrown, not slid
	elif b.has("lift"): up = pow(sin(clampf(b.st.lift.t / b.st.lift.all, 0, 1) * PI), 0.75) * 2.3   # flung up, hanging a moment
	height = lerpf(height, up, 1.0 - exp(-dt * 26.0))
	position = Vector3(p.x, height, p.y); grounded = height < 0.25
	marks.position.y = 0.06 - height; _tell()
	_go(dt)
	cmd.yaw = yaw_of(b.face); hilt.rotation.y = cmd.yaw
	velocity = Vector3(b.vel.x, 0.0, b.vel.y) if b.move.is_empty() or b.move.kind == "dash" else Vector3.ZERO
	if b.move.get("kind", "") == "leap":   # so that the body leans into the jump and gives at the knees when it lands
		var way: Vector2 = (Vector2(b.move.to) - Vector2(b.move.from)) / maxf(b.move.all, 0.1); velocity = Vector3(way.x, cos(clampf(b.move.t / b.move.all, 0, 1) * PI) * 9.0, way.y)
	if wake: wake.emitting = grounded and b.alive and velocity.length() > 1.5 and not (foe and b.has("hide")); wake.position.y = 0.08 - height
	fire_cd = 1.0 if b.cast else 0.0
	for n in ["stun", "lift", "sleep", "charm", "lure", "fear", "slow", "root", "fury", "ink", "brittle", "pact", "blind", "rot", "ghost", "hide", "burn", "steady", "aegis", "counter"]:
		var on := b.has(n)
		if shown.get(n, false) != on: shown[n] = on; model.status({"hide": "hidden"}.get(n, n), on)
	vars["blocking"] = b.has("block"); vars["braced"] = b.has("counter") or b.has("aegis")
	ward.tick(self, dt); woe.tick(self, dt)
	if b.alive != was_alive:
		was_alive = b.alive; marks.visible = b.alive
		if b.alive: model.revive()
		else: var from: Body = view.sim.bodies[b.last_hit] if b.last_hit >= 0 and b.last_hit != b.id else null; var way := (b.pos - from.pos).normalized() if from and from.pos.distance_to(b.pos) > 0.1 else -b.face; way = lie(view.sim.map, b.pos, way); model.die(Vector3(way.x, 0, way.y) * 2.6)

static func lie(map: MapData, at: Vector2, way: Vector2) -> Vector2:   # where there is room to lie down: the way they were struck, or as near to it as the walls allow
	for far in [3.1, 2.2]:   # thrown back a step and then their whole length; with less room they drop where they stood
		for turn in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, 2.5, -2.5, PI]:
			var w := way.rotated(turn); if not map.solid(at + w * 1.1, 0.4) and not map.solid(at + w * far, 0.4) and not map.solid(at + w * 2.0, 0.4): return w * (1.0 if far > 3.0 else 0.2)
	return way * 0.2
