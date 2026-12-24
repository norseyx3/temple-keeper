class_name Gadget
extends Node3D
## Things that stand or walk about and can be broken: Hephaestus' bronze sentry and Loki's doubles.
var match_: Match
var owner_: Fighter
var kind := "sentry"
var team := 0
var hp := 150.0
var most := 150.0
var alive := true
var tall := 1.3
var wide := 0.45
var life := 1e9
var cd := 0.8
var over := 0.0                  # seconds of shooting twice as fast
var d := {"r": 0.45}
var turning: Node3D
var fall := 0.0
var dir := Vector3.ZERO

var cause := ""

static func make(f: Fighter, what: String, at: Vector3, yaw: float) -> Gadget:
	var g := Gadget.new(); f.match_.add_child(g); g.setup(f, what, at, yaw)
	f.match_.things.append(g); Net.track(g, "gadget", [f, what, at, yaw])
	return g

func setup(f: Fighter, what: String, at: Vector3, yaw: float) -> void:
	cause = Match.cause; match_ = f.match_; owner_ = f; team = f.team; kind = what
	position = at; rotation.y = yaw
	if kind == "double":
		hp = 70.0; life = 6.0; tall = f.d.h; wide = f.d.r; dir = Vector3(-sin(yaw), 0, -cos(yaw))
		if not Fx.off:
			var b := FighterModel.new(); add_child(b); b.setup("loki", Heroes.DATA.loki.h, float(Heroes.DATA.loki.top) / 16.0)
			var foe: bool = match_.me != null and team != match_.me.team
			b.set_rim(Look.foe() if foe else Look.FRIEND, 1.0 if foe else 0.5); b.thin_out(not foe)
			b.tree.active = false; b.ap.play(b.clip("walk"))
	else:
		var bronze := Color(0.72, 0.5, 0.28); var dark := Color(0.35, 0.28, 0.26)
		for i in 3:
			var a := TAU * i / 3.0; var l := Fx.block(Vector3(0.12, 0.75, 0.12), dark, Vector3(cos(a) * 0.28, 0.32, sin(a) * 0.28)); l.rotation = Vector3(sin(a) * 0.45, 0, -cos(a) * 0.45); add_child(l)
		turning = Node3D.new(); turning.position.y = 0.95; add_child(turning)
		turning.add_child(Fx.block(Vector3(0.5, 0.42, 0.6), bronze)); turning.add_child(Fx.block(Vector3(0.56, 0.12, 0.66), Color(1, 0.8, 0.45), Vector3(0, 0.2, 0)))
		for s in [-1, 1]:
			turning.add_child(Fx.block(Vector3(0.12, 0.12, 0.62), dark, Vector3(0.14 * s, -0.04, -0.5))); turning.add_child(Fx.block(Vector3(0.1, 0.1, 0.05), Color(1, 0.6, 0.25), Vector3(0.12 * s, 0.09, -0.31), true))
			turning.add_child(Fx.block(Vector3(0.08, 0.34, 0.24), bronze, Vector3(0.3 * s, 0.22, 0.12)))
		Art.swap(self, "sentry"); Fx.sided(self, f, 0.9, 0.12)
	scale = Vector3.ONE * 0.1
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK)

func center() -> Vector3: return global_position + Vector3.UP * tall * 0.55

func hurt(amount: float, src = null, _info := {}) -> float:
	if not alive or match_.remote: return 0.0
	amount *= Match.PACE; hp -= amount
	if src is Fighter: src.dealt.emit(amount, false, false, self)
	if hp <= 0.0: gone()
	return amount

func mend(x: float) -> void: hp = minf(most, hp + x)

func gone() -> void:
	if not alive: return
	alive = false
	match_.things.erase(self)
	if kind == "double":
		if is_instance_valid(owner_) and not match_.remote:
			Match.cause = cause; match_.blast(center(), 3.0, 50.0, owner_, {}, 0.6)
			Fx.boom(match_, center(), 3.0, Color(0.6, 0.95, 0.5)); Sfx.at(match_, "blink", global_position, 0, 0.8)
	else: Fx.burst(match_, center(), Color(1, 0.7, 0.35), 20, 4.5); Sfx.at(match_, "clang", global_position)
	queue_free()

func _physics_process(dt: float) -> void:
	life -= dt; cd -= dt; over -= dt; Match.cause = cause
	if life <= 0.0 or not is_instance_valid(owner_) or owner_.hero != ("loki" if kind == "double" else "hephaestus"): gone(); return
	if kind == "double": _walk(dt); return
	var t: Fighter = null
	var best := 19.0
	var eye := global_position + Vector3.UP * 0.95
	for f in match_.foes(team):
		var r: float = f.center().distance_to(eye)
		if r < best and not f.has("hidden") and match_.sees(eye, f.center()): best = r; t = f
	if t == null: turning.rotation.y += dt * 0.6; return
	var to := t.chest() - eye; turning.rotation.y = lerp_angle(turning.rotation.y, atan2(-to.x, -to.z) - rotation.y, 1.0 - exp(-dt * 12.0))
	if cd <= 0.0 and not match_.remote:
		cd = 0.23 if over > 0.0 else 0.46
		Projectile.launch(owner_, eye + to.normalized() * 0.8, to.normalized(), {"dmg": 17.0, "speed": 46.0, "rad": 0.14, "look": "ember", "life": 0.6, "free": true})
		Sfx.at(match_, "bolt", global_position, -12, 1.5)

func _walk(dt: float) -> void:   # a double strides ahead and keeps to the floor
	var w := match_.wall(center(), center() + dir * 0.8)
	if w: dir = dir.bounce(Vector3(w.normal.x, 0, w.normal.z).normalized()) if Vector2(w.normal.x, w.normal.z).length() > 0.3 else -dir
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-dt * 10.0))
	fall += 22.0 * dt
	var next := global_position + dir * 5.6 * dt + Vector3.DOWN * fall * dt
	var g := match_.wall(Vector3(next.x, global_position.y + 0.9, next.z), next + Vector3.DOWN * 0.1)
	if g: next.y = g.position.y; fall = 0.0
	global_position = next
	if next.y < -12.0: life = 0.0
