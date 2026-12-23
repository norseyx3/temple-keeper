class_name Player
extends Node3D
## The person at the keyboard: turns mouse and keys into a Cmd and shows the world through the fighter's eyes.
var m: Match
var f: Fighter
var cam: Camera3D
var hands: Node3D
var arm_r: Node3D
var arm_l: Node3D
var weapon: Node3D
var yaw := 0.0
var pitch := 0.0
var bob := 0.0
var kick := 0.0
var swing := 0.0
var shook := 0.0
var locked := true               # false while a menu is open
var shown := ""                  # hero whose hands are up
var was_alive := false
var eye_dip := 0.0
var killer: Fighter
# where the hands sit for each model: [arm tilt, weapon tilt, offset, left arm too]
const HOLD := {
	"zeus": [78, -28, Vector3(0.5, -0.62, -0.75), false], "poseidon": [60, -52, Vector3(0.5, -0.62, -0.62), false], "hades": [60, -52, Vector3(0.5, -0.62, -0.62), false],
	"achilles": [72, -80, Vector3(0.4, -0.44, -0.6), true], "atalanta": [80, 0, Vector3(0.24, -0.46, -0.8), true], "pythia": [62, -40, Vector3(0.48, -0.66, -0.75), false],
	"polyphemus": [66, -38, Vector3(0.72, -0.8, -0.95), false], "medusa": [84, 0, Vector3(0.36, -0.42, -0.62), true], "siren": [78, 0, Vector3(0.3, -0.46, -0.75), true],
	"hyacinthus": [68, 0, Vector3(0.46, -0.44, -0.8), false], "hun_batz": [68, -42, Vector3(0.44, -0.46, -0.72), false], "persephone": [62, -40, Vector3(0.48, -0.66, -0.75), false], "ah_puch": [62, -40, Vector3(0.48, -0.66, -0.75), false]}

func setup(match_: Match) -> void:
	m = match_; f = m.me
	cam = Camera3D.new(); cam.near = 0.04; cam.far = 260.0; cam.keep_aspect = Camera3D.KEEP_WIDTH
	add_child(cam); cam.make_current()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hands = Node3D.new(); cam.add_child(hands)
	process_physics_priority = -1
	yaw = f.cmd.yaw
	f.hurt_by.connect(_hurt)
	f.died.connect(func(k): killer = k if k is Fighter else null)
	m.shaken.connect(func(at, p): shook = maxf(shook, p * clampf(1.4 - at.distance_to(cam.global_position) / 26.0, 0, 1)))
	_hands()

func _hurt(amount: float, _from: Vector3, _crit: bool) -> void:
	shook = maxf(shook, clampf(amount / 160.0, 0.0, 0.5))

func _hands() -> void:
	shown = f.hero
	for c in hands.get_children(): c.queue_free()
	arm_l = null
	var h: Array = HOLD[f.d.model]
	var src := (load("res://art/models/%s.glb" % f.d.model) as PackedScene).instantiate() as Node3D
	var k: float = minf(f.d.h, 2.2) / (float(f.d.top) / 16.0)
	for n in ["arm_right", "arm_left"]:
		var a := src.find_child(n, true, false) as Node3D
		if a == null: continue
		var has_weapon := a.find_child("weapon", true, false) != null
		if n == "arm_left" and not h[3]: continue
		a.get_parent().remove_child(a); a.owner = null
		var hold := Node3D.new(); hands.add_child(hold); hold.add_child(a)
		a.position = Vector3.ZERO; a.rotation = Vector3(deg_to_rad(h[0]), 0, 0); a.scale = Vector3.ONE * k * 0.9
		var o: Vector3 = h[2]
		hold.position = o if n == "arm_right" else Vector3(-o.x if o.x > 0.2 else -0.3, o.y, o.z)
		hold.position.z += 0.12
		hold.rotation.y = deg_to_rad(8.0 if n == "arm_right" else -10.0)
		if has_weapon:
			weapon = a.find_child("weapon", true, false); weapon.rotation.x = deg_to_rad(-h[0] + h[1])
		for x: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			x.owner = null; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			x.set_meta("fp", true)
			for i in x.mesh.get_surface_count():
				var mt := (x.mesh.surface_get_material(i) as StandardMaterial3D).duplicate() as StandardMaterial3D
				mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; mt.roughness = 1.0
				x.set_surface_override_material(i, mt)
		if n == "arm_right": arm_r = hold
		else: arm_l = hold
	src.queue_free()

func _unhandled_input(e: InputEvent) -> void:
	if locked and e.is_action_pressed("ping"): _ping()

func _input(e: InputEvent) -> void:   # before any menu can take it
	if not locked or m.watched: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := 0.0022 * Settings.sens * (0.75 if f.draw > 0.6 else 1.0)
		yaw = wrapf(yaw - e.relative.x * s, -PI, PI)
		pitch = clampf(pitch - e.relative.y * s * (-1.0 if Settings.invert else 1.0), -1.5, 1.5)

func _stick(dt: float) -> void:   # aim with a controller: gentle near the middle, and slower while a foe is under the crosshair
	if not locked or m.watched: return
	var v := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if v.length() < 0.14: return
	v = v.normalized() * pow(clampf((v.length() - 0.14) / 0.84, 0, 1), 1.7) * Settings.stick * dt
	if f.alive and Kits.aimed_foe(f, 40.0, 0.995): v *= 0.55
	yaw = wrapf(yaw - v.x * 4.2, -PI, PI)
	pitch = clampf(pitch - v.y * 2.8 * (-1.0 if Settings.invert else 1.0), -1.5, 1.5)

func _ping() -> void:   # show friends what I am looking at
	var from := cam.global_position; var to := from + look() * 120.0
	var foe := Kits.aimed_foe(f, 60.0, 0.996) if f.alive else null
	var w := m.wall(from, to)
	if foe or w: m.ask_ping(f, foe.global_position if foe else w.position, foe)

func look() -> Vector3: return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))

func _physics_process(_dt: float) -> void:
	var c := f.cmd
	if f.alive and not was_alive: yaw = f.cmd.yaw; pitch = 0.0
	was_alive = f.alive
	var ok := locked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or OS.has_environment("AGON_SHOT")
	for k in ["jump", "fire", "alt", "shift", "e", "q", "reload"]: c.set(k, ok and Input.is_action_pressed(k))
	c.move = Vector2(Input.get_axis("left", "right"), Input.get_axis("back", "forward")).limit_length(1.0) if ok else Vector2.ZERO
	if f.has("charm") or f.has("lure"):   # someone else is steering
		pass
	c.yaw = yaw; c.pitch = pitch
	# the point under the crosshair
	var from := f.head_pos(); var to := from + look() * 90.0
	var hit := m.trace(from, to, 0.05, f.team, "any", f)
	c.aim_at = hit.pos if hit else to
	if c.aim_at.distance_to(from) < 1.6: c.aim_at = from + look() * 1.6

func fired() -> void: kick = 1.0

func _process(dt: float) -> void:
	if shown != f.hero: _hands()
	_stick(dt)
	f.slip *= exp(-dt * 14.0)
	var at := f.get_global_transform_interpolated().origin + f.slip
	cam.fov = lerpf(cam.fov, Settings.fov + (6.0 if f.dash_t > 0.0 or f.has("haste") else 0.0) - f.draw * 8.0, 1.0 - exp(-dt * 12.0))
	shook = maxf(0.0, shook - dt * 1.8)
	var sh := shook * shook * 0.09 if Settings.shake else 0.0
	if f.alive:
		var v := Vector2(f.velocity.x, f.velocity.z).length()
		if f.grounded: bob += dt * v * 1.5
		cam.position = at + Vector3.UP * (f.head_h() + sin(bob * 2.0) * 0.02)
		cam.rotation = Vector3(pitch + randf_range(-sh, sh), yaw + randf_range(-sh, sh), 0)
		hands.visible = true
		kick = maxf(0.0, kick - dt * 5.0)
		if f.fire_cd > 0.0 and f.fire_cd > swing: kick = 1.0
		swing = f.fire_cd
		var melee: bool = f.d.fire.has("reach")
		var kk := sin(minf(1.0, 1.0 - kick) * PI) if kick > 0.0 else 0.0
		hands.position = Vector3(cos(bob) * 0.012, -absf(sin(bob)) * 0.014 - (0.25 if f.reloading > 0.0 else 0.0) * sin(clampf(f.reloading / f.d.fire.get("reload", 1.0), 0, 1) * PI), 0)
		arm_r.rotation = Vector3(kk * (-0.5 if f.hero != "polyphemus" else -0.9), deg_to_rad(8), 0)
		if melee: arm_r.position.z = HOLD[f.d.model][2].z + 0.12 - kk * (0.75 if f.hero == "achilles" else 0.2)
		if arm_l:
			var up := 0.22 if f.vars.get("blocking", false) else 0.0
			arm_l.position.y = lerpf(arm_l.position.y, HOLD[f.d.model][2].y + up, 1.0 - exp(-dt * 18.0))
			arm_l.position.x = lerpf(arm_l.position.x, -0.05 if up > 0.0 else (-HOLD[f.d.model][2].x if HOLD[f.d.model][2].x > 0.2 else -0.3), 1.0 - exp(-dt * 18.0))
	else:   # watch the place you fell, then your killer
		hands.visible = false
		var back := Vector3(sin(yaw), 0, cos(yaw))
		var look_at_: Vector3 = f.fell_at + Vector3.UP * 0.8
		if is_instance_valid(killer) and killer.alive and f.time_dead > 1.2: look_at_ = killer.chest()
		var want: Vector3 = f.fell_at + back * 4.0 + Vector3.UP * 3.2
		var w := m.wall(f.fell_at + Vector3.UP, want)
		if w: want = w.position + w.normal * 0.3
		cam.position = cam.position.lerp(want, 1.0 - exp(-dt * 4.0))
		var t := cam.global_transform.looking_at(look_at_, Vector3.UP) if cam.global_position.distance_to(look_at_) > 0.5 else cam.global_transform
		cam.global_transform.basis = cam.global_transform.basis.slerp(t.basis, 1.0 - exp(-dt * 5.0)).orthonormalized()
	hands.scale = Vector3.ONE
