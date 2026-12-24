class_name OrbView extends Node3D
## The ambrosia: what it looks like, and how it shows each blow. It reads only its health, so guests see the same as the host.
var hp := 0.0        # as last seen: blows struck out of sight stay unknown until somebody looks
var lag := 0.0       # health a moment ago, for the bar that trails behind
var sum := 0.0       # blows close together add up into one number
var num_t := 9.0     # since the last blow
var body: Node3D
var flash := StandardMaterial3D.new()
var spin := 0.0

func _init() -> void:
	body = Art.prop("orb")
	if body == null:
		body = Node3D.new()
		var ball := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.52; sm.height = 1.04; ball.mesh = sm; ball.material_override = Fx.gleam(Color(1, 0.8, 0.32)); ball.position.y = 1.0; body.add_child(ball)
		for k in 2:   # two golden bands that turn about it
			var band := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 0.62 + k * 0.1; t.outer_radius = 0.72 + k * 0.1; t.rings = 40; t.ring_segments = 10; band.mesh = t; band.material_override = Fx.gleam(Color(1, 0.95, 0.72)); band.position.y = 1.0; band.rotation = Vector3(0.5 + k * 1.3, 0, 0.35 - k * 0.9); body.add_child(band)
	add_child(body)
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; flash.albedo_color = Color(1, 1, 1, 0)
	for m in body.find_children("*", "GeometryInstance3D", true, false): (m as GeometryInstance3D).material_overlay = flash
	if not Fx.off and Art.prop("orb") == null: var halo := Effect.one("fx_glow", Vector2.ONE * 3.2, Color(1, 0.8, 0.35, 0.5)); halo.position.y = 1.0; body.add_child(halo)

func follow(now: float, seen: bool, time: float, dt: float) -> void:
	visible = now > 0.0
	if now <= 0.0 or now > hp: hp = now; lag = now; sum = 0.0; num_t = 9.0   # gone, or new
	elif seen and now < hp - 0.01: _struck(hp - now); hp = now
	num_t += dt; lag = move_toward(lag, hp, dt * maxf(20.0, (lag - hp) * 3.0))
	var left := clampf(hp / Sim.ORB_HP, 0.0, 1.0); var hot := clampf(1.0 - num_t / 0.22, 0.0, 1.0)
	spin += dt * (1.2 + (1.0 - left) * 3.0)
	var jolt := Vector3(sin(num_t * 95.0), 0.0, cos(num_t * 80.0)) * 0.16 * hot
	body.rotation.y = spin; body.position = jolt + Vector3.UP * sin(time * 2.0) * 0.12
	body.scale = Vector3.ONE * (0.68 + 0.32 * left) * (1.0 + 0.22 * hot)
	flash.albedo_color = Color(1, 0.3, 0.2, 0.45 * absf(sin(time * 7.0))) if left < 0.34 and hot <= 0.0 else Color(1, 0.25, 0.15, 0.9 * hot)   # nearly broken: it throbs red

func _struck(dmg: float) -> void:
	sum = sum + dmg if num_t < 0.6 else dmg; num_t = 0.0
	if is_inside_tree(): Fx.burst(get_parent(), position + Vector3.UP, Color(1, 0.86, 0.45), 6 + int(minf(dmg, 30.0) * 0.4), 5.0, 0.15)
