class_name Player
extends Node3D
## The person at the keyboard: turns mouse and keys into a Cmd and shows the world through the fighter's eyes.
var m: Match
var f: Fighter
var cam: Camera3D
var hands: Hands
var kill_cam: KillCam
var yaw := 0.0
var pitch := 0.0
var up_again := false
var tilt := 0.0
var knock := Hands.Spring.new(2, 190.0, 0.6)
var low_on := false                  # crouching until the next press, when Options say so
var low_key := false
var low := 0.0                       # how high the eyes are, easing down into a slide
var shook := 0.0
var locked := true               # false while a menu is open
var shown := ""                  # hero whose hands are up
var was_alive := false
var stand := Vector3.ZERO   # where your eyes go when you fall
var killer: Fighter
func setup(match_: Match) -> void:
	m = match_; f = m.me
	cam = Camera3D.new(); cam.near = 0.04; cam.far = 420.0; cam.keep_aspect = Camera3D.KEEP_WIDTH
	add_child(cam); cam.make_current()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hands = Hands.new(); cam.add_child(hands); Projectile.view = hands
	process_physics_priority = -1
	yaw = f.cmd.yaw
	f.hurt_by.connect(_hurt)
	f.died.connect(func(k): killer = k if k is Fighter else null)
	m.unleashed.connect(func(who): if who == f: shook = maxf(shook, 0.75); cam.fov += 14.0)
	m.shaken.connect(func(at, p): shook = maxf(shook, p * clampf(1.4 - at.distance_to(cam.global_position) / 26.0, 0, 1)))
	_hands(); Fx.warm(f, cam)

func _hurt(amount: float, from: Vector3, _crit: bool) -> void:
	var v := ((from - f.global_position) * Vector3(1, 0, 1)).rotated(Vector3.UP, -yaw)   # the view is knocked away from the blow, and springs back
	if v.length() > 0.2: v = v.normalized(); var hard := clampf(amount / 60.0, 0.15, 1.0); knock.v[0] = clampf(knock.v[0] + v.x * hard * 1.5, -1.6, 1.6); knock.v[1] = clampf(knock.v[1] - v.z * hard * 0.35, -0.4, 0.4)
	shook = maxf(shook, clampf(amount / 160.0, 0.0, 0.5))

func _hands() -> void:
	shown = f.hero; hands.build(f)

func _unhandled_input(e: InputEvent) -> void:
	if locked and e.is_action_pressed("ping"): _ping()
	if locked and e.is_action_pressed("ask") and not m.watched: m.words.ask(f, "heal")
	if locked and e.is_action_pressed("say") and not m.watched and not (Settings.pad and m.mode == "range"): wheel = true; picked = Vector2.ZERO
	if e.is_action_released("say") and wheel:
		wheel = false; var w := word()
		if w: m.words.ask(f, w)

## The wheel of words, open while its key is held. The mouse picks from it instead of turning the view.
var wheel := false
var picked := Vector2.ZERO
func word() -> String:
	return Words.ALL[posmod(roundi((picked.angle() + PI * 0.5) / (TAU / Words.ALL.size())), Words.ALL.size())] if picked.length() > 28.0 else ""

func _input(e: InputEvent) -> void:   # before any menu can take it
	if not locked or m.watched: return
	if e is InputEventMouseMotion and wheel: picked = (picked + e.relative).limit_length(90.0); return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := 0.0022 * Settings.sens * (0.75 if f.draw > 0.6 else 1.0)
		yaw = wrapf(yaw - e.relative.x * s, -PI, PI)
		pitch = clampf(pitch - e.relative.y * s * (-1.0 if Settings.invert else 1.0), -1.5, 1.5)

func _stick(dt: float) -> void:   # aim with a controller: gentle near the middle, and slower while a foe is under the crosshair
	if not locked or m.watched: return
	var v := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if wheel: picked = v * 90.0 if v.length() > 0.4 else picked; return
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
	for k in ["jump", "fire", "alt", "shift", "e", "q", "reload", "melee", "slide"]: c.set(k, ok and Input.is_action_pressed(k))
	if Settings.stay_low:   # one press down, the next press or a jump up again
		if c.slide and not low_key: low_on = not low_on
		low_key = c.slide
		if c.jump or not ok or not f.alive: low_on = false
		c.slide = low_on
	c.move = Vector2(Input.get_axis("left", "right"), Input.get_axis("back", "forward")).limit_length(1.0) if ok else Vector2.ZERO
	if f.has("charm") or f.has("lure"):   # someone else is steering
		pass
	c.yaw = yaw; c.pitch = pitch
	# the point under the crosshair
	var from := f.head_pos(); var to := from + look() * 90.0
	var hit := m.trace(from, to, 0.05, f.team, "any", f)
	c.aim_at = hit.pos if hit else to
	if c.aim_at.distance_to(from) < 1.6: c.aim_at = from + look() * 1.6

func _process(dt: float) -> void:
	if shown != f.hero: _hands()
	if wheel and not locked: wheel = false
	_stick(dt)
	f.slip *= exp(-dt * 14.0)
	var at := f.get_global_transform_interpolated().origin + f.slip
	cam.fov = lerpf(cam.fov, Settings.fov + (6.0 if f.dash_t > 0.0 or f.has("haste") else 0.0) + 9.0 * f.fast() * float(f.dash_t <= 0.0) - f.draw * 8.0, 1.0 - exp(-dt * 12.0))
	shook = maxf(0.0, shook - dt * 1.8)
	var sh := shook * shook * 0.09 if Settings.shake else 0.0
	if f.alive:
		if up_again: hands.raise(); up_again = false; _clear_view(false)
		tilt = lerpf(tilt, 0.045 if f.sliding() else 0.0, 1.0 - exp(-dt * 10.0))
		knock.run(dt)
		hands.run(dt, Vector2(yaw, pitch))
		var soft := 1.0 if Settings.shake else 0.0   # steps, landings and leaning, felt in the view
		low = lerpf(low, f.head_h(), 1.0 - exp(-dt * 16.0)) if absf(low - f.head_h()) < 1.5 else f.head_h()
		cam.position = at + Vector3.UP * (low + (sin(hands.step * 2.0) * 0.016 * hands.going + hands.body.x[0] * 0.3 * float(hands.t > 1.0)) * soft)
		cam.rotation = Vector3(pitch + randf_range(-sh, sh) + knock.x[1] * soft, yaw + randf_range(-sh, sh), hands.sway.x[2] * 0.16 * soft + (tilt + knock.x[0]) * soft)
		hands.visible = true
	else:   # watch the place you fell, then your killer
		hands.visible = false
		if not up_again: up_again = true; moved = false; watched = null; unseen_for = 9.0; stand = _stand()
		var lies := f.fell_at + (f.body.falling.com if f.body.falling else Vector3.UP * 0.5)
		var look_at_ := lies + Vector3.UP * 0.25
		if is_instance_valid(killer) and killer != f and killer.alive and f.time_dead > 1.1: look_at_ = look_at_.lerp(killer.chest(), 0.4 if f.time_dead < 2.4 or f.time_dead > 6.0 else 0.75)
		var gone := smoothstep(3.0, 4.5, f.time_dead)   # nothing left lying there: look up, at whoever it was or at the fight over the altar
		if gone > 0.0 and not moved: moved = true; stand = _lookout(m.altar_at() + Vector3.UP * 1.5)
		if gone > 0.0: look_at_ = look_at_.lerp(_worth(dt), gone); look_at_.y = maxf(look_at_.y, lerpf(look_at_.y, stand.y - 0.3 * Vector2(look_at_.x - stand.x, look_at_.z - stand.z).length(), gone))
		cam.position = cam.position.lerp(stand, 1.0 - exp(-dt * 6.5)); _clear_view(true)
		var t := cam.global_transform.looking_at(look_at_, Vector3.UP) if cam.global_position.distance_to(look_at_) > 0.5 else cam.global_transform
		cam.global_transform.basis = cam.global_transform.basis.slerp(t.basis, 1.0 - exp(-dt * 5.0)).orthonormalized()

var unseen := {}   # who stands right against the eye of the fallen, and so is not drawn
func _clear_view(fallen: bool) -> void:
	for o: Fighter in m.fighters:
		if o == f or not is_instance_valid(o.body): continue
		var by := cam.global_position - o.global_position; var tall := o.head_h() + 0.4   # how far the eye is from the pillar of air they fill
		var off := Vector3(by.x, by.y - clampf(by.y, 0.0, tall), by.z).length()
		var close := fallen and o.alive and off < (1.7 if unseen.has(o) else 1.4)   # a little further to come back, so nobody flickers
		if close == unseen.has(o): continue
		if close: unseen[o] = true
		else: unseen.erase(o)
		for x: VisualInstance3D in o.body.find_children("*", "VisualInstance3D", true, false): x.layers = 0 if close else 1
var watched: Fighter     # who the fallen follow with their eyes
var unseen_for := 9.0
func _worth(dt: float) -> Vector3:   # what is worth looking at from here: whoever did it, or else the nearest fighter in plain view, or else the altar. Never a wall with somebody behind it
	var there := func(o) -> bool: return is_instance_valid(o) and o != f and o.alive and not o.has("hidden") and o.global_position.distance_to(stand) < 32.0 and m.sees(stand, o.chest())
	unseen_for = 0.0 if there.call(watched) else unseen_for + dt
	if unseen_for > 0.7:
		watched = killer if there.call(killer) else null; var most := INF
		if watched == null:
			for o: Fighter in m.fighters:
				var far := o.global_position.distance_to(stand)
				if far > 3.0 and far < most and there.call(o): most = far; watched = o
		if watched: unseen_for = 0.0
	return watched.chest() if is_instance_valid(watched) and watched.alive and unseen_for <= 0.7 else m.altar_at() + Vector3.UP * 1.5
var moved := false
func _lookout(to: Vector3) -> Vector3:   # a clear place near by to follow the fight from, with no wall filling half the picture
	var from := f.fell_at + Vector3.UP * 0.9; var best := stand; var most := -INF
	for h: float in [1.6, 3.2, 4.8]:
		for i in 8:
			var want := from + Vector3(sin(i * TAU / 8), 0, cos(i * TAU / 8)) * 3.2 + Vector3.UP * h; var w := m.wall(from, want); var at: Vector3 = w.position + w.normal * 0.6 if w else want
			var d := (to - at).normalized(); var side := d.cross(Vector3.UP).normalized(); var good := -at.distance_to(stand) * 0.12 - h * 0.25
			for k: float in [-0.8, -0.4, 0.0, 0.4, 0.8]:
				var ray := (d + side * k).normalized() * 14.0; var stop := m.wall(at, at + ray); good += (at.distance_to(stop.position) if stop else 14.0) / 14.0
			if good > most: most = good; best = at
	return best

func _stand() -> Vector3:   # behind and above the body, whoever did it in the picture beyond, and nothing in between
	var from := f.fell_at + Vector3.UP * 0.9; var back := Vector3(sin(yaw), 0, cos(yaw)); var best := from + Vector3.UP * 2.0; var most := -1.0
	if is_instance_valid(killer) and killer != f:
		var v := f.fell_at - killer.global_position; v.y = 0.0
		if v.length() > 1.0: back = v.normalized()
	for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4, PI]:
		var want := from + back.rotated(Vector3.UP, a) * 4.2 + Vector3.UP * 1.9; var w := m.wall(from, want); var at: Vector3 = w.position + w.normal * 0.35 if w else want; var room := from.distance_to(at)
		if room > most + 0.4: most = room; best = at
		if not w: break
	return best
