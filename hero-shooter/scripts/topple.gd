class_name Topple
extends RefCounted
## How a fighter falls: thrown the way of the blow, limbs loose, the weapon let go. Pictures only; the rules know nothing of it.
const STAY := 2.1      # seconds they lie there
const GO := 0.7        # and how long the going takes
var b: FighterModel
var t := 0.0
var way := Vector3.BACK      # the blow, along the ground
var axis := Vector3.RIGHT
var ang := 0.0; var turn := 0.0; var rolls := 0
var com := Vector3.ZERO; var vel := Vector3.ZERO     # the middle of the body, from where they stood
var ground := 0.0; var high := 1.0; var thick := 0.2
var start: Basis
var limbs: Array = []        # [joint, spring, first pose]
var was: Array = []          # [node, how it was]
var arm: Node3D; var arm_at: Transform3D; var arm_v := Vector3.ZERO; var arm_w := Vector3.ZERO; var arm_down := false; var arm_scale := Vector3.ONE
var motes := false
var room_ := 1.0             # how far they can slide

func _init(body: FighterModel, blow: Vector3) -> void:
	b = body; var f := b.who; var h: float = f.d.h
	way = Vector3(blow.x, 0, blow.z); way = way.normalized() if way.length() > 0.05 else -f.facing()
	way = _free(way.rotated(Vector3.UP, randf_range(-0.3, 0.3)), h * 1.05); axis = Vector3.UP.cross(way)
	high = h * 0.5; thick = h * lerpf(0.12, 0.17, absf(way.dot(f.right()))); com = Vector3(0, high, 0)
	vel = way * (randf_range(1.3, 2.1) + minf(Vector2(blow.x, blow.z).length(), 9.0) * 0.3) + Vector3.UP * (1.7 + clampf(blow.y, 0.0, 9.0) * 0.5); turn = randf_range(2.0, 3.0)
	start = Basis(Vector3.UP, b.rotation.y) * b.root.basis.orthonormalized()
	var from := f.global_position + Vector3.UP * 0.6; ground = -60.0
	var hit := f.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 40.0, 1))
	if hit: ground = (hit.position as Vector3).y - f.global_position.y
	var robed: bool = f.hero in FighterModel.ROBED; var loose := 0.35 if robed else 1.0
	var spin := (start.inverse() * axis) * -turn   # what is loose stays behind at first
	_limb(b.chest, Vector3(randf_range(-0.12, 0.1), randf_range(-0.25, 0.25), 0), spin * 0.4, 90.0)
	_limb(b.head, Vector3(randf_range(-0.2, 0.25), randf_range(-0.7, 0.7), randf_range(-0.2, 0.2)), spin * 1.6, 70.0)
	_limb(b.arm_r, Vector3(randf_range(-0.3, 0.3), 0, randf_range(0.5, 1.7)), spin * 3.0 + Vector3(0, 0, 4), 45.0)
	_limb(b.arm_l, Vector3(randf_range(-0.3, 0.3), 0, -randf_range(0.5, 1.7)), spin * 3.0 - Vector3(0, 0, 4), 45.0)
	for e in b.elbows: _limb(e.fore, Vector3(randf_range(0.25, 1.4), 0, 0), Vector3(randf_range(-2.0, 5.0), 0, 0), 45.0)
	var s := 1.0; var bent := randi() % 2
	for i in b.knees.size():
		var k: Array = b.knees[i]; s = signf((k[0] as Node3D).position.x)
		_limb(k[0], Vector3(randf_range(0.2, 0.6) * float(i == bent) * loose, 0, s * randf_range(0.06, 0.3) * loose), spin * 1.6 * loose, 60.0); _limb(k[1], Vector3(-(randf_range(0.6, 1.2) if i == bent else 0.12) * loose, 0, 0), spin * loose, 60.0)
	_limb(b.cape, Vector3(0.16 if way.dot(f.facing()) > 0.3 else -0.04, 0, 0), spin * 1.5, 50.0); _limb(b.cape_tip, Vector3.ZERO, spin * 2.0, 40.0)
	arm = b.held
	if arm:
		was.append([arm, arm.transform]); arm_at = f.global_transform.affine_inverse() * arm.global_transform; arm_scale = arm_at.basis.get_scale(); arm_at.basis = arm_at.basis.orthonormalized()
		arm_v = way * randf_range(1.2, 2.4) + f.right() * randf_range(-1.0, 1.4) + Vector3.UP * randf_range(2.2, 3.2); arm_w = axis * randf_range(2.0, 5.0) + Vector3.UP * randf_range(-3.0, 3.0)
	for x in b.edges: x.visible = false   # the fallen are nobody's target

func _free(d: Vector3, far: float) -> Vector3:   # nobody falls into a wall: the nearest way with room to lie down
	var f := b.who; var space := f.get_world_3d().direct_space_state; var from := f.global_position + Vector3.UP * 0.7; var best := d; var most := -1.0
	for a: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, PI]:
		var x := d.rotated(Vector3.UP, a); var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + x * (far + 0.6), 1))
		var room := from.distance_to(hit.position) if hit else far + 0.6
		if room > most + 0.05: most = room; best = x
		if not hit: break
	room_ = most - far * 0.95; return best

func _limb(n: Node3D, to: Vector3, kick: Vector3, stiff: float) -> void:
	if n == null: return
	was.append([n, n.transform]); var s := Hands.Spring.new(3, stiff, 0.5); var e := n.quaternion.get_euler()
	for i in 3: s.x[i] = e[i]; s.goal[i] = to[i]; s.v[i] = kick[i]
	limbs.append([n, s])

func run(dt: float) -> void:
	t += dt; dt = minf(dt, 0.034); var f := b.who
	# --- the body: thrown, tipping over whatever part of it touches the ground
	vel.y -= 15.0 * dt; com += vel * dt
	var out := Vector2(com.x, com.z)
	if out.length() > maxf(room_, 0.05): out = out.limit_length(maxf(room_, 0.05)); com.x = out.x; com.z = out.y; vel.x *= 0.5; vel.z *= 0.5
	var least := ground + high * absf(cos(ang)) + thick * absf(sin(ang))
	if com.y <= least:
		com.y = least; vel.y = maxf(vel.y, 0.0); var drag := 1.0 - exp(-dt * (2.5 if ang < 1.2 else 13.0)); vel.x = lerpf(vel.x, 0.0, drag); vel.z = lerpf(vel.z, 0.0, drag)
		turn += 13.0 * sin(clampf(ang, 0.06, PI * 0.5)) * dt
	ang += turn * dt
	if ang >= PI * 0.5:
		ang = PI * 0.5
		if turn > 0.9 and rolls < 3:
			if rolls == 0 and ground > -50.0:
				Fx._dust(f.match_, f.global_position + Vector3(com.x, ground, com.z), 1.4, 8); Sfx.at(f.match_, "land", f.global_position, -4, 0.7)
				for l in limbs: for i in 3: (l[1] as Hands.Spring).v[i] += randf_range(-2.5, 2.5)
			turn *= -0.2; rolls += 1
		else: turn = 0.0
	var gone := clampf((t - STAY) / GO, 0.0, 1.0); var sunk := gone * gone * (thick * 2.0 + (0.8 if b.cape else 0.45))
	var lie := Basis(axis, ang) * start; var place := Transform3D(lie, com - Basis(axis, ang) * Vector3(0, high, 0) - Vector3(0, sunk, 0))
	b.root.transform = b.transform.affine_inverse() * place; b.root.scale = b.full
	for l in limbs:
		var s: Hands.Spring = l[1]; s.run(dt); (l[0] as Node3D).quaternion = Quaternion.from_euler(Vector3(s.x[0], s.x[1], s.x[2]))
	for e in b.elbows: e.follow()
	# --- the weapon goes its own way
	if arm:
		if not arm_down:
			arm_v.y -= 15.0 * dt; arm_at.origin += arm_v * dt
			if arm_w.length() > 0.01: arm_at.basis = Basis(arm_w.normalized(), arm_w.length() * dt) * arm_at.basis
			if arm_at.origin.y <= ground + 0.12: arm_down = true; arm_at.origin.y = ground + 0.12
		else:   # clatters flat and slides a little
			var up := arm_at.basis.y; var flat := Vector3(up.x, 0, up.z); flat = flat.normalized() if flat.length() > 0.05 else way
			arm_at.basis = (Basis(Quaternion(up, flat)) * arm_at.basis).orthonormalized() if up.dot(flat) > 0.9995 else arm_at.basis.slerp((Basis(Quaternion(up, flat)) * arm_at.basis).orthonormalized(), 1.0 - exp(-dt * 14.0)).orthonormalized()
			arm_v *= exp(-dt * 6.0); arm_at.origin += Vector3(arm_v.x, 0, arm_v.z) * dt
		var shown := arm_at; shown.origin.y -= sunk; shown.basis = shown.basis.scaled_local(arm_scale); arm.global_transform = f.global_transform * shown
	if gone > 0.0 and not motes:   # and they are gone, back to where such people come from
		motes = true; var p := Effect.burst("fx_glow", f.d.color.lightened(0.35), 16, 0.6, 0.16, 1.1); p.gravity = Vector3(0, 1.8, 0); p.explosiveness = 0.35; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.6, 0.1, 0.6)
		Fx.put(f.match_, p, f.global_position + Vector3(com.x, ground + 0.25, com.z)); p.finished.connect(p.queue_free)
	if gone >= 1.0: b.visible = false

func undo() -> void:
	for w in was: if is_instance_valid(w[0]): (w[0] as Node3D).transform = w[1]
