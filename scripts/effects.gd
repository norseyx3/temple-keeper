class_name Effects
extends RefCounted
## Short-lived visual effects for powers.

static func _glow_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

static func _fade_out(parent: Node, node: Node3D, mat: StandardMaterial3D, light: OmniLight3D, time: float) -> void:
	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mat, "albedo_color:a", 0.0, time)
	if light:
		tw.tween_property(light, "light_energy", 0.0, time)
	tw.chain().tween_callback(node.queue_free)

static var _star: Texture2D = null

## A tiny four-pointed twinkle, for gold seams catching the light (v0.4.282).
static func glint(parent: Node, at: Vector3, c := Color(1.0, 0.9, 0.5)) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	if _star == null:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var dx := absf(x - 7.5)
				var dy := absf(y - 7.5)
				var a := clampf(1.0 - minf(dx, dy) / 1.6, 0.0, 1.0) * clampf(1.0 - maxf(dx, dy) / 8.0, 0.0, 1.0)
				a = maxf(a, clampf(1.0 - Vector2(dx, dy).length() / 3.0, 0.0, 1.0))
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_star = ImageTexture.create_from_image(img)
	var sp := Sprite3D.new()
	sp.texture = _star
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.modulate = c
	sp.pixel_size = 0.028
	sp.no_depth_test = false
	sp.position = at
	sp.scale = Vector3.ONE * 0.1
	parent.add_child(sp)
	var tw := sp.create_tween()
	tw.tween_property(sp, "scale", Vector3.ONE, 0.18)
	tw.parallel().tween_property(sp, "rotation:z", 0.6, 0.45)
	tw.tween_property(sp, "scale", Vector3.ONE * 0.05, 0.27)
	tw.tween_callback(sp.queue_free)

static var _fx_tex := {}

## Hya's effect pictures (v0.4.277): art/effects/<name>.png, or null.
static func fx_tex(n: String) -> Texture2D:
	if _fx_tex.has(n):
		return _fx_tex[n]
	var p := "res://art/effects/" + n + ".png"
	var t: Texture2D = null
	if ResourceLoader.exists(p):
		t = load(p)
	elif FileAccess.file_exists(p):
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img:
			t = ImageTexture.create_from_image(img)
	_fx_tex[n] = t
	return t

static func lightning(parent: Node, at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var pic := fx_tex("lightning")
	if pic:
		# Hya's bolt: a tall picture that always faces the camera, standing 9 tiles high.
		var sp := Sprite3D.new()
		sp.texture = pic
		sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sp.shaded = false
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sp.pixel_size = 9.0 / float(pic.get_height())
		sp.position.y = 4.5
		sp.modulate = Color(1, 1, 1, 0.8 if Settings.calm_flashes else 1.0)
		root.add_child(sp)
		var tw := sp.create_tween()
		tw.tween_property(sp, "modulate:a", 0.0, 0.7 if Settings.calm_flashes else 0.4)
	var bolt := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.04
	cyl.bottom_radius = 0.1
	cyl.height = 9.0
	var mat := _glow_mat(Color(0.85, 0.92, 1.0, 1.0))
	cyl.material = mat
	bolt.mesh = cyl
	bolt.position.y = 4.5
	root.add_child(bolt)
	var light := OmniLight3D.new()
	light.light_color = Color(0.7, 0.8, 1.0)
	light.light_energy = 1.5 if Settings.calm_flashes else 8.0   # Reduce flashing (v0.4.258)
	light.omni_range = 8.0
	light.position.y = 1.0
	root.add_child(light)
	if Settings.calm_flashes:
		mat.albedo_color.a = 0.6
	if pic:
		bolt.visible = false
	_fade_out(parent, root, mat, light, 0.7 if Settings.calm_flashes else 0.4)

static func ring(parent: Node, at: Vector3, radius: float, color := Color(0.7, 0.85, 1.0, 0.9)) -> void:
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	var mat := _glow_mat(color)
	t.material = mat
	mi.mesh = t
	mi.position = at + Vector3(0, 0.2, 0)
	mi.scale = Vector3(0.2, 0.2, 0.2)
	parent.add_child(mi)
	var tw := parent.create_tween()
	tw.tween_property(mi, "scale", Vector3(radius, 0.3, radius), 0.35)
	_fade_out(parent, mi, mat, null, 0.6)

static func arc(parent: Node, from: Vector3, to: Vector3) -> void:
	## A crackling bolt jumping from one foe to the next (Zeus's Storm Strike).
	if parent == null or not parent.is_inside_tree() or from.distance_to(to) < 0.05:
		return
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.05, 0.05, from.distance_to(to))
	var mat := _glow_mat(Color(0.8, 0.9, 1.0, 1.0))
	b.material = mat
	mi.mesh = b
	parent.add_child(mi)
	mi.look_at_from_position((from + to) * 0.5, to, Vector3.UP)
	_fade_out(parent, mi, mat, null, 0.3)

static func arrow(parent: Node, from: Vector3, to: Vector3) -> void:
	## A quick arrow flying from an Archer to its target.
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.03, 0.03, 0.45)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.8, 0.65)
	b.material = m
	mi.mesh = b
	parent.add_child(mi)
	mi.position = from
	if from.distance_to(to) > 0.05:
		mi.look_at_from_position(from, to, Vector3.UP)
	var tw := mi.create_tween()
	tw.tween_property(mi, "position", to, 0.15)
	tw.tween_callback(mi.queue_free)

## A burst of sparks where a blow lands (v0.4.231): more, faster sparks for a bigger hit
## (k = damage / the unit's max health), thrown away from the attacker.
static var _spark_mesh: BoxMesh = null

static func _spark() -> BoxMesh:
	if _spark_mesh == null:
		_spark_mesh = BoxMesh.new()
		_spark_mesh.size = Vector3(0.035, 0.035, 0.035)
		var m := _glow_mat(Color(1.0, 0.85, 0.45))
		m.vertex_color_use_as_albedo = true
		_spark_mesh.material = m
	return _spark_mesh

static func hit(parent: Node, at: Vector3, k: float, away: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles3D.new()
	p.mesh = _spark()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = clampi(int(4 + k * 24.0), 4, 28)
	p.lifetime = 0.35
	p.direction = (away + Vector3(0, 0.6, 0)).normalized() if away != Vector3.ZERO else Vector3.UP
	p.spread = 55.0
	p.initial_velocity_min = 1.5 + k * 2.0
	p.initial_velocity_max = 3.0 + k * 4.0
	p.gravity = Vector3(0, -9.0, 0)
	p.color = Color(1.0, 0.8, 0.4)
	p.position = at
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.0).timeout.connect(p.queue_free)

## Chunks and a puff of dust when a block is dug out (v0.4.236), in the block's colour.
static var _chunk_mesh: BoxMesh = null
static var _dust_mesh: QuadMesh = null

static func rubble(parent: Node, at: Vector3, c: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	if _chunk_mesh == null:
		_chunk_mesh = BoxMesh.new()
		_chunk_mesh.size = Vector3(0.09, 0.07, 0.08)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 1.0
		_chunk_mesh.material = m
		_dust_mesh = QuadMesh.new()
		_dust_mesh.size = Vector2(0.45, 0.45)
		var dm := StandardMaterial3D.new()
		dm.vertex_color_use_as_albedo = true
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		var puff := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var d := Vector2(x - 7.5, y - 7.5).length() / 7.5
				puff.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0) * clampf(1.0 - d, 0.0, 1.0)))
		dm.albedo_texture = ImageTexture.create_from_image(puff)
		_dust_mesh.material = dm
	var chunks := CPUParticles3D.new()
	chunks.mesh = _chunk_mesh
	chunks.one_shot = true
	chunks.explosiveness = 0.95
	chunks.amount = 14
	chunks.lifetime = 0.7
	chunks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	chunks.emission_box_extents = Vector3(0.35, 0.3, 0.35)
	chunks.direction = Vector3.UP
	chunks.spread = 70.0
	chunks.initial_velocity_min = 1.0
	chunks.initial_velocity_max = 2.6
	chunks.gravity = Vector3(0, -9.8, 0)
	chunks.angular_velocity_min = -400.0
	chunks.angular_velocity_max = 400.0
	chunks.color = c.darkened(0.1)
	chunks.position = at + Vector3(0, 0.5, 0)
	parent.add_child(chunks)
	chunks.emitting = true
	var dust := CPUParticles3D.new()
	dust.mesh = _dust_mesh
	dust.one_shot = true
	dust.explosiveness = 0.8
	dust.amount = 8
	dust.lifetime = 1.2
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(0.4, 0.2, 0.4)
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = 0.2
	dust.initial_velocity_max = 0.6
	dust.gravity = Vector3(0, 0.15, 0)
	dust.scale_amount_min = 0.6
	dust.scale_amount_max = 1.4
	var g := Gradient.new()
	var dc := c.lerp(Color(0.6, 0.55, 0.48), 0.5)
	g.set_color(0, Color(dc.r, dc.g, dc.b, 0.45))
	g.set_color(1, Color(dc.r, dc.g, dc.b, 0.0))
	dust.color_ramp = g
	dust.position = at + Vector3(0, 0.3, 0)
	parent.add_child(dust)
	dust.emitting = true
	var t := parent.get_tree().create_timer(1.6)
	t.timeout.connect(chunks.queue_free)
	t.timeout.connect(dust.queue_free)

## A claimed tile flashes in the god's colour as it turns (v0.4.237).
## A few rock chips knocked off a block's face by one pickaxe swing (v0.4.380).
static func chips(parent: Node, at: Vector3, toward: Vector3, c: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	if _chunk_mesh == null:
		rubble(parent, Vector3(0, -50, 0), c)   # builds the shared chunk mesh
	var p := CPUParticles3D.new()
	p.mesh = _chunk_mesh
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 5
	p.lifetime = 0.6
	p.scale_amount_min = 0.4
	p.scale_amount_max = 0.8
	p.direction = (toward + Vector3(0, 0.8, 0)).normalized()
	p.spread = 35.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.0
	p.gravity = Vector3(0, -9.0, 0)
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	p.color = c
	p.position = at
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(0.9).timeout.connect(p.queue_free)

## A handful of coins tossed in an arc from an Acolyte onto the Treasury pile (v0.4.387).
static var _coin_mesh: CylinderMesh = null
static func coins(parent: Node, from: Vector3, to: Vector3, n := 5) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	if _coin_mesh == null:
		_coin_mesh = CylinderMesh.new()
		_coin_mesh.top_radius = 0.06
		_coin_mesh.bottom_radius = 0.06
		_coin_mesh.height = 0.02
		_coin_mesh.radial_segments = 8
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(1.0, 0.8, 0.25)
		m.metallic = 0.6
		m.roughness = 0.35
		m.emission_enabled = true
		m.emission = Color(0.4, 0.28, 0.05)
		_coin_mesh.material = m
	for i in n:
		var c := MeshInstance3D.new()
		c.mesh = _coin_mesh
		parent.add_child(c)
		var a := from + Vector3(0, 0.9, 0)
		var b := to + Vector3(randf_range(-0.25, 0.25), 0.3, randf_range(-0.25, 0.25))
		c.position = a
		c.visible = false
		var t := c.create_tween()
		t.tween_interval(i * 0.06)
		t.tween_callback(func(): c.visible = true)
		var dur := 0.4
		t.tween_method(func(k: float):
			c.position = a.lerp(b, k) + Vector3(0, sin(k * PI) * 0.6, 0)
			c.rotation = Vector3(k * 9.0, k * 4.0, 0), 0.0, 1.0, dur)
		t.tween_callback(c.queue_free)

static func claim_flash(parent: Node, at: Vector3, c: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(0.96, 0.96)
	var mat := _glow_mat(Color(c.r, c.g, c.b, 0.55))
	q.material = mat
	mi.mesh = q
	mi.position = at + Vector3(0, 0.03, 0)
	parent.add_child(mi)
	_fade_out(parent, mi, mat, null, 0.5)

## Golden motes drifting up a newly fortified wall (v0.4.237).
static func motes(parent: Node, at: Vector3, c: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles3D.new()
	p.mesh = _spark()
	p.one_shot = true
	p.explosiveness = 0.6
	p.amount = 10
	p.lifetime = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.5, 0.6, 0.5)
	p.direction = Vector3.UP
	p.spread = 20.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9
	p.gravity = Vector3.ZERO
	p.color = c
	p.position = at + Vector3(0, 0.7, 0)
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.4).timeout.connect(p.queue_free)

## A low puff of dust rolling out across a tile, when a room tile is built (v0.4.374).
static func floor_puff(parent: Node, at: Vector3, c := Color(0.62, 0.55, 0.45, 0.8)) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.14, 0.14, 0.14)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	m.material = mat
	p.mesh = m
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 16
	p.lifetime = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.2
	p.emission_ring_inner_radius = 0.1
	p.emission_ring_height = 0.0
	p.direction = Vector3(1, 0.25, 0)
	p.spread = 180.0
	p.flatness = 0.85
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.2
	p.damping_min = 1.2
	p.damping_max = 1.8
	p.gravity = Vector3(0, 0.15, 0)
	var g := Gradient.new()
	g.set_color(0, c)
	g.set_color(1, Color(c.r, c.g, c.b, 0.0))
	p.color_ramp = g
	p.position = at + Vector3(0, 0.08, 0)
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.2).timeout.connect(p.queue_free)

static func sparkle(parent: Node, at: Vector3, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	var mat := _glow_mat(Color(c.r, c.g, c.b, 0.7))
	s.material = mat
	mi.mesh = s
	mi.position = at + Vector3(0, 0.6, 0)
	parent.add_child(mi)
	var light := OmniLight3D.new()
	light.light_color = c
	light.light_energy = 3.0
	light.omni_range = 4.0
	mi.add_child(light)
	_fade_out(parent, mi, mat, light, 0.6)

static var _pops: Array = []   # live floating numbers: {label, t (ms), n (value or 0), c}

static func clear_pops() -> void:
	for e in _pops:
		var ref = e["label"]
		if is_instance_valid(ref):
			ref.queue_free()
	_pops.clear()

static func _pop_number(text: String) -> int:
	var t := text.strip_edges()
	var body := t.substr(1) if t.begins_with("+") or t.begins_with("-") else t
	if body.is_empty() or not body.is_valid_int():
		return 0
	return -int(body) if t.begins_with("-") else int(body)

static func pop(parent: Node, at: Vector3, text: String, color: Color, big := false) -> void:
	## A number or word that floats up and fades: damage, healing, gold, level-ups.
	if not Config.SHOW_POPS or not Settings.show_pops or parent == null or not parent.is_inside_tree():
		return
	# Calmer numbers (v0.4.324): hits on the same spot within half a second add up into one
	# number instead of piling on top of each other; anything else nearby stacks above.
	var now := Time.get_ticks_msec()
	var num := _pop_number(text)
	var stack := 0
	var top := -1.0
	for i in range(_pops.size() - 1, -1, -1):
		var e: Dictionary = _pops[i]
		var ref = e["label"]
		if not is_instance_valid(ref) or now - int(e["t"]) > 1000:
			_pops.remove_at(i)
			continue
		var old: Label3D = ref
		if Vector2(old.position.x - at.x, old.position.z - at.z).length() > 0.8:
			continue
		if num != 0 and int(e["n"]) != 0 and signi(num) == signi(int(e["n"])) and e["c"] == color and now - int(e["t"]) < 500:
			var total: int = int(e["n"]) + num
			e["n"] = total
			e["t"] = now
			old.text = ("+%d" % total) if text.begins_with("+") else ("-%d" % absi(total) if text.begins_with("-") else str(total))
			old.scale = Vector3.ONE * 1.15
			return
		stack += 1
		top = maxf(top, old.position.y - at.y)
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 64 if big else 44
	l.outline_size = 12
	l.modulate = color
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.pixel_size = 0.006
	var lift := 0.0 if stack == 0 else minf(top + 0.3, 1.4)
	l.position = at + Vector3(randf_range(-0.15, 0.15), lift, randf_range(-0.15, 0.15))
	parent.add_child(l)
	_pops.append({"label": l, "t": now, "n": num, "c": color})
	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", at.y + lift + 0.9, 1.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)

static func banner(parent: Node, at: Vector3, time: float) -> void:
	## A war banner that stands for the length of a Call to Arms.
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var pole := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.03
	c.bottom_radius = 0.03
	c.height = 2.0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.45, 0.32, 0.2)
	c.material = wood
	pole.mesh = c
	pole.position.y = 1.0
	root.add_child(pole)
	var flag := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.6, 0.4, 0.03)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.95, 0.8, 0.25)
	cloth.emission_enabled = true
	cloth.emission = Color(0.6, 0.45, 0.1)
	b.material = cloth
	flag.mesh = b
	flag.position = Vector3(0.32, 1.75, 0)
	root.add_child(flag)
	var tw := parent.create_tween()
	tw.tween_interval(time)
	tw.tween_callback(root.queue_free)


## A column of golden sparks rising round a unit that levels up (v0.4.253).
static func level_up(parent: Node, at: Vector3, c := Color(1.0, 0.85, 0.35)) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles3D.new()
	p.mesh = _spark()
	p.one_shot = true
	p.explosiveness = 0.2
	p.amount = 24
	p.lifetime = 1.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.45
	p.emission_ring_inner_radius = 0.35
	p.emission_ring_height = 0.05
	p.direction = Vector3.UP
	p.spread = 5.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.0
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.4
	p.color = c
	p.position = at + Vector3(0, 0.1, 0)
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.8).timeout.connect(p.queue_free)
	ring(parent, at, 1.2, Color(c.r, c.g, c.b, 0.8))


## Dust in the air (v0.4.370): a few faint motes drifting slowly near the middle of the view,
## catching the torchlight, so the temple feels like a real place underground.
static func air_dust(parent: Node3D) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.06, 0.06)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.0, 0.92, 0.75, 0.85)
	q.material = m
	p.mesh = q
	p.amount = 70
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(8.0, 1.2, 6.0)
	p.position = Vector3(0, 1.3, 0)
	p.direction = Vector3(0.3, 0.2, 0.1)
	p.spread = 180.0
	p.gravity = Vector3(0, -0.01, 0)
	p.initial_velocity_min = 0.03
	p.initial_velocity_max = 0.12
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.25, Color(1, 1, 1, 0.8))
	fade.add_point(0.75, Color(1, 1, 1, 0.8))
	p.color_ramp = fade
	p.local_coords = false
	parent.add_child(p)
	p.emitting = true
	return p
