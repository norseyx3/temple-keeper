class_name Garden
## What grows, hangs and falls in every place but the jungle, which has its own (see Jungle): ivy and blossom along the cornices, trees on the wall tops, snow and icicles in the north,
## lanterns on the moon, and something small drifting through the air. None of it stops anyone, and nothing stands where people fight.
## vine: how often one hangs over a half pillar. tufts: [how often, young colour, old colour, size] along the cornices. trees: [model, how often, least and greatest size] on thick walls. air: [colour, size, how many, how fast it falls, shines]
const GROWS := {
	"olympus": {"vine": 0.55, "tufts": [[0.55, Color(0.92, 0.36, 0.62), Color(0.50, 0.16, 0.42), 0.55], [0.5, Color(0.50, 0.62, 0.30), Color(0.16, 0.32, 0.18), 0.7]], "trees": ["cypress", 0.10, 0.55, 0.85], "air": [Color(0.96, 0.66, 0.80), 0.11, 60, 0.9, false]},
	"asphodel": {"vine": 0.0, "tufts": [[0.55, Color(0.95, 0.93, 1.0), Color(0.56, 0.52, 0.76), 0.6], [0.4, Color(0.46, 0.44, 0.66), Color(0.20, 0.18, 0.36), 0.75]], "trees": ["bare_tree", 0.10, 0.6, 1.0], "air": [Color(0.90, 0.86, 1.0), 0.09, 70, 0.5, false]},
	"egypt": {"vine": 0.0, "tufts": [[0.22, Color(0.56, 0.68, 0.30), Color(0.22, 0.38, 0.18), 0.8]], "trees": ["palm", 0.09, 0.55, 0.8], "air": [Color(0.98, 0.88, 0.62), 0.05, 60, 0.25, false]},
	"xibalba": {"vine": 0.5, "tufts": [[0.5, Color(0.36, 0.60, 0.40), Color(0.10, 0.28, 0.24), 0.75]], "trees": ["bigleaf", 0.10, 1.4, 2.2], "air": [Color(0.78, 1.0, 0.50), 0.07, 60, 0.08, true]},
	"moon": {"vine": 0.0, "tufts": [[0.45, Color(1.0, 0.80, 0.36), Color(0.62, 0.42, 0.20), 0.5], [0.4, Color(0.42, 0.58, 0.62), Color(0.16, 0.26, 0.42), 0.7]], "trees": ["", 0.0, 1.0, 1.0], "air": [Color(1.0, 0.86, 0.46), 0.08, 60, 0.35, false]},
	"norse": {"vine": 0.0, "tufts": [], "trees": ["pine", 0.14, 0.55, 0.9], "air": [Color(1, 1, 1), 0.07, 220, 1.3, false]}}

static func plant(a: Arena) -> void:
	if not GROWS.has(a.look): return
	var g: Dictionary = GROWS[a.look]; var rng := RandomNumberGenerator.new(); rng.seed = 21; var tufts := []; var ice := []; var fronds := []; var lit := 0
	for x in g.tufts: tufts.append([])
	for s: Dictionary in Facade._faces(a):
		if not s.wall: continue
		var long: float = s.a.distance_to(s.b); var along: Vector3 = (s.b - s.a) / long; var turn := Arena.yaw_to(Vector3.ZERO, s.out); var brim: Vector3 = s.a + s.out * 0.2 + Vector3.UP * s.top
		for i in g.tufts.size():
			for k in int(long / 1.1):
				if rng.randf() > g.tufts[i][0] * (0.35 + 0.65 * absf(sin(s.a.x * 0.31 + s.a.z * 0.23 + k * 0.45))): continue   # in drifts, not evenly
				tufts[i].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * g.tufts[i][3] * rng.randf_range(1.2, 2.1)), brim + along * (k + rng.randf()) * 1.1 + s.out * rng.randf_range(-0.05, 0.15)))
				if s.foot and rng.randf() < 0.45: tufts[i].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * g.tufts[i][3] * rng.randf_range(0.7, 1.1)), s.a + along * (k + rng.randf()) * 1.1 + s.out * rng.randf_range(0.25, 0.4) + Vector3.UP * s.low))
		if a.look == "norse":
			var lie := a._solid(Round.box(Vector3(long + 0.5, 0.30, 0.86), 0.14), "snow", brim + along * long * 0.5 + Vector3.UP * 0.12 - s.out * 0.12); lie.basis = Basis(Vector3.UP.cross(s.out), Vector3.UP, s.out); lie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for k in int(long / 0.45): if rng.randf() < 0.45 * absf(sin(s.a.x * 0.4 + s.a.z * 0.3 + k * 0.21)): var t := rng.randf_range(0.18, 0.62); ice.append(Transform3D(Basis.from_scale(Vector3(1.0, t, 1.0)), brim + s.out * 0.11 + along * (k + rng.randf()) * 0.45 - Vector3.UP * (0.20 + t * 0.5)))
		if s.slant or long < 3.5 or s.top - s.low < 5.0: continue
		var many := maxi(1, roundi(long / 4.0))
		for k in range(1, many):
			var on: Vector3 = brim + along * long * k / many
			if a.hung.any(func(q): return Vector2(q.x - on.x, q.z - on.z).length() < 2.2): continue
			if rng.randf() < g.vine: Arena.put(a, "vine", on + s.out * 0.1 + Vector3.UP * 0.05, turn, rng.randf_range(0.8, 1.1))
			elif a.look == "moon" and rng.randf() < 0.5:   # the light is in the lantern's own colours: lamps are few
				Arena.put(a, "lantern", on + s.out * 0.34 - Vector3.UP * 1.0, turn, 0.9); lit += 1
	var trees: Array[Vector3] = []
	for r in a.rows: for c in a.cols:
		if a.at(c, r) != "#" or a._alone(c, r) or a._deep(c, r) < 2 or rng.randf() > g.trees[1]: continue
		var p := a.pos(c, r, a._top(c, r) - 0.15) + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
		if trees.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 6.0): continue
		var size := rng.randf_range(g.trees[2], g.trees[3]); var turn := rng.randf() * TAU; trees.append(p); Arena.put(a, g.trees[0], p, turn, size)
		if g.trees[0] == "palm": fronds.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), p + Basis(Vector3.UP, turn) * Vector3(1.25, 8.0, 0.25) * size))
	for i in tufts.size(): Jungle._many(a, Jungle.crown([[7, 0.62, 0.42, 0.55, 0.2, 0.0], [5, 0.4, 0.55, 0.2, 0.17, 0.4]], Jungle._leaf(g.tufts[i][1], g.tufts[i][2], 5.0, 1.2, 0.04), 3), tufts[i], false, 48.0)
	if fronds: Jungle._many(a, Jungle.crown([[9, 4.4, 1.5, 3.4, 0.62, 0.0], [6, 3.4, 2.2, 1.7, 0.52, 0.3]], Jungle._leaf(Color(0.50, 0.60, 0.26), Color(0.18, 0.34, 0.16), 24.0, 2.2, 0.35)), fronds)
	if ice:
		var cone := CylinderMesh.new(); cone.top_radius = 0.06; cone.bottom_radius = 0.0; cone.height = 1.0; cone.radial_segments = 6; cone.rings = 0; cone.cap_top = false; cone.cap_bottom = false
		var im := StandardMaterial3D.new(); im.albedo_color = Color(0.80, 0.92, 1.0); im.roughness = 0.15; im.emission_enabled = true; im.emission = Color(0.35, 0.55, 0.7); im.emission_energy_multiplier = 0.35; cone.material = im; Jungle._many(a, cone, ice, false, 48.0)
	_air(a, g.air)

static func _air(a: Arena, how: Array) -> void:   # petals, snow, dust or fireflies
	var fall := CPUParticles3D.new(); var glows: bool = how[4]; var slow: float = how[3]; fall.amount = how[2]; fall.lifetime = 12.0; fall.preprocess = 12.0; fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fall.emission_box_extents = Vector3(a.cols * 0.8, 1.5 if slow > 0.3 else 3.5, a.rows * 0.8); fall.position.y = 14.0 if slow > 0.3 else 4.5; fall.gravity = Vector3(0, -0.03 if slow > 0.3 else 0.0, 0); fall.direction = Vector3(0.4, -1, 0.2); fall.spread = 28.0 if slow > 0.3 else 180.0
	fall.initial_velocity_min = slow * 0.8; fall.initial_velocity_max = slow * 1.4; fall.angle_max = 360.0; fall.angular_velocity_min = -80.0; fall.angular_velocity_max = 80.0; fall.scale_amount_min = 0.6; fall.scale_amount_max = 1.2
	var bit := QuadMesh.new(); bit.size = Vector2(how[1], how[1] * (1.0 if glows or slow > 1.0 else 0.65)); var m := StandardMaterial3D.new(); m.albedo_color = how[0]; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glows or slow > 1.0 or how[1] < 0.06: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if not glows and m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED: m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	if glows:   # they come and go
		var fade := Curve.new(); for k in 9: fade.add_point(Vector2(k / 8.0, float(k % 2)))
		fall.scale_amount_curve = fade
	var ball := SphereMesh.new(); ball.radius = how[1] * 0.5; ball.height = how[1]; ball.radial_segments = 8; ball.rings = 4
	var one: Mesh = ball if glows else bit; one.surface_set_material(0, m); fall.mesh = one; fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.add_child(fall)
