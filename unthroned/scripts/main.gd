extends Node3D
## Unthroned: Zeus fights through Poseidon's temple, turning each chamber he clears into a
## room of his own. This script runs the chambers, the choices between them, and the screen.

const HALF := Vector2(9.5, 6.0)      # the arena is 19 x 12 tiles, centred on 0,0
## Floors are drawn darker than their art, so figures and red warnings stand out.
const FLOOR_DIM := Color(0.42, 0.45, 0.52)
const FLOOR_LIT := Color(0.68, 0.68, 0.7)
const ALLY_FOR := {"barracks": "hoplite", "range": "archer"}

var state := "title"      # title, fight, clear, choose, exit, dead, won
var chamber := 0
var waves: Array = []
var temple: Array = []    # rooms consecrated this run, in order
var hero: Hero
var foes: Array = []
var allies: Array = []
var shots: Array = []     # {node, dir, speed, left, damage, mine, hit}
var pillars: Array = []   # {node, at}
var stats := {"time": 0.0, "slain": 0, "taken": 0.0}
var world := Node3D.new() # everything belonging to the current chamber
var room := Node3D.new()  # floor and walls
var paused := false
var fast := false         # tests: no hit-stop
var offers: Array = []
var _wait := 0.0
var _wave_gap := 0.0
var _captive_done := false
var _shake := 0.0
var _stop := 0.0
var _cam: Camera3D
var _mats := {}
var _ui: CanvasLayer
var _hp: ProgressBar
var _hp_text: Label
var _wrath: ProgressBar
var _bolts: Label
var _top: Label
var _rooms: Label
var _msg: Label
var _msg_t := 0.0
var _boss: ProgressBar
var _boss_name: Label
var _panel: Control
var _muted := false
var _gate: Node3D

func _ready() -> void:
	randomize()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.03, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.8)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.5
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, 28, 0)
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	add_child(sun)
	_cam = Camera3D.new()
	_cam.fov = 42.0
	add_child(_cam)
	add_child(Sfx.new())
	add_child(room)
	add_child(world)
	_build_ui()
	_show_title()

# ---------- a run ----------

func new_run() -> void:
	_close_panel()
	Engine.time_scale = 1.0
	temple = []
	chamber = 0
	stats = {"time": 0.0, "slain": 0, "taken": 0.0}
	if is_instance_valid(hero):
		hero.free()
	hero = Hero.new()
	hero.game = self
	add_child(hero)
	enter_chamber(1)

func enter_chamber(n: int) -> void:
	chamber = n
	world.free()
	world = Node3D.new()
	add_child(world)
	foes = []
	allies = []
	shots = []
	_gate = null
	_captive_done = false
	var versions: Array = Tune.CHAMBERS[n - 1]
	waves = versions.pick_random().duplicate(true)
	_build_room("poseidon_floor", Color.WHITE, "poseidon")
	_place_pillars()
	hero.position = Vector3(0, 0, HALF.y - 1.5)
	hero.facing = Vector3(0, 0, -1)
	hero.stun = 0.0
	hero.push = Vector3.ZERO
	for r in temple:
		if ALLY_FOR.has(r):
			add_ally(ALLY_FOR[r], hero.position + Vector3(1.3 * (1 if allies.is_empty() else -1), 0, 0.3))
	state = "fight"
	_wave_gap = 0.7
	if n == Tune.CHAMBERS.size():
		say("The Minotaur guards the last door. Make him charge into a pillar!")
	elif n == 1:
		say("Red on the floor means a blow is coming. Dash out of it!")

func add_ally(k: String, at: Vector3) -> Ally:
	var a := Ally.new()
	a.setup(k, self)
	a.position = at
	world.add_child(a)
	allies.append(a)
	return a

func spawn(k: String) -> Foe:
	var f := Foe.new()
	f.setup(k, self, chamber - 1)
	var at := Vector3(0, 0, -HALF.y + 3.0)
	if k != "minotaur":
		for tries in 30:   # somewhere clear, not on top of Zeus
			at = fit(Vector3(randf_range(-HALF.x + 1, HALF.x - 1), 0, randf_range(-HALF.y + 1, HALF.y - 1)), 0.6)
			if at.distance_to(hero.position) > 4.5:
				break
	f.position = at
	world.add_child(f)
	foes.append(f)
	Fx.ring(world, at, 1.2, Color(0.3, 0.8, 0.9, 0.9), 0.7)
	return f

func _physics_process(delta: float) -> void:
	if paused or not is_instance_valid(hero):
		return
	if state in ["fight", "clear", "exit"]:
		stats["time"] += delta
		hero.tick(delta)
		for a in allies.duplicate():
			a.tick(delta)
		for f in foes.duplicate():
			if not f.dead:
				f.tick(delta)
		_tick_shots(delta)
		if hero.dead:
			_end("dead")
			return
	match state:
		"fight":
			if foes.is_empty():
				_wave_gap -= delta
				if _wave_gap <= 0.0:
					_wave_gap = 0.9
					if waves.is_empty():
						state = "clear"
						_wait = 0.9
						for s in shots:
							s["node"].queue_free()
						shots.clear()
						Sfx.ui("chime")
					else:
						for k in waves.pop_front():
							spawn(k)
		"clear":
			_wait -= delta
			if _wait <= 0.0:
				if chamber >= Tune.CHAMBERS.size():
					_end("won")
				else:
					_offer()
		"exit":
			if hero.position.z < -HALF.y + 1.3 and absf(hero.position.x) < 1.7:
				enter_chamber(chamber + 1)

func _process(delta: float) -> void:
	# Hit-stop runs on real time, so it ends even while the game stands still.
	if _stop > 0.0:
		_stop -= delta / maxf(Engine.time_scale, 0.01)
		if _stop <= 0.0:
			Engine.time_scale = 1.0
	var look := Vector3.ZERO
	if is_instance_valid(hero):
		look = Vector3(hero.position.x * 0.35, 0, hero.position.z * 0.3)
	_shake = maxf(0.0, _shake - delta * 1.6)
	var jolt := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.5
	var want := look + Vector3(0, 14.2, 10.1)
	_cam.position = want + jolt if _cam.position == Vector3.ZERO else _cam.position.lerp(want, minf(1.0, delta * 6.0)) + jolt
	_cam.rotation_degrees = Vector3(-55, 0, 0)
	_msg_t -= delta
	_msg.modulate.a = clampf(_msg_t, 0.0, 1.0)
	_update_ui()

# ---------- rules the figures use ----------

func fit(p: Vector3, r: float) -> Vector3:
	## Keeps a figure inside the arena and out of the pillars.
	p.x = clampf(p.x, -HALF.x + r, HALF.x - r)
	p.z = clampf(p.z, -HALF.y + r, HALF.y - r)
	p.y = 0.0
	for pl in pillars:
		var d: Vector3 = p - pl["at"]
		d.y = 0
		if d.length() < 0.6 + r:
			p = pl["at"] + (d.normalized() if d.length() > 0.01 else Vector3.RIGHT) * (0.6 + r)
	return p

func foe_target(from: Vector3) -> Body:
	var best: Body = null if hero.dead else hero
	var bd := hero.position.distance_to(from) * 0.8   # they'd rather have the god
	for a in allies:
		var d: float = a.position.distance_to(from)
		if d < bd:
			bd = d
			best = a
	return best

func may_attack(_f: Foe) -> bool:
	var n := 0
	for f in foes:
		if f.state in ["warn", "charge"]:
			n += 1
	return n < Tune.MAX_ATTACKERS

func hurt_foe(f: Foe, n: float, push: Vector3, by_zeus := true) -> void:
	if f.dead or f.state == "rise":
		return
	if f.stun > 0.0 and Rites.has_link("shatter", temple):
		n *= 1.4
	f.hp -= n
	f.flash()
	if f.kind == "minotaur":
		push *= 0.0
	elif f.kind == "breaker":
		push *= 0.35
	f.push += push
	Fx.pop(world, f.position, str(roundi(n)), Color(1.0, 0.95, 0.75) if n < 24 else Color(1.0, 0.8, 0.3), 48 if n < 24 else 72)
	if by_zeus:
		hero.wrath = minf(100.0, hero.wrath + n * Tune.WRATH_PER_DAMAGE)
	f.on_hurt()
	if f.hp <= 0.0:
		f.finish()
		foes.erase(f)
		stats["slain"] += 1
		Sfx.at("death", f.position)
		Fx.ring(world, f.position, 1.4, Color(0.5, 0.9, 0.9, 0.8))
		if f.kind == "minotaur":
			for g in foes.duplicate():
				hurt_foe(g, 999.0, Vector3.ZERO, false)
			shake(0.8)
		elif "prison" in temple and not _captive_done and state == "fight":
			_captive_done = true
			add_ally("captive", f.position)
			Fx.ring(world, f.position, 1.6, Color(1.0, 0.85, 0.4, 1.0), 0.5)
		var tw := f.create_tween()
		tw.tween_property(f, "scale", Vector3(1.3, 0.05, 1.3), 0.18)
		tw.tween_callback(f.queue_free)

func strike_body(b: Body, n: float, from: Vector3) -> bool:
	## A foe's blow lands on Zeus or an ally.
	if b == hero:
		return hero.hurt(n, from)
	b.hp -= n
	b.flash()
	b.push += (b.position - from).normalized() * 4.0
	if b.hp <= 0.0 and not b.dead:
		b.dead = true
		allies.erase(b)
		Sfx.at("death", b.position)
		b.queue_free()
	return true

func blast(at: Vector3, r: float, n: float, from: Vector3) -> bool:
	## Hurts everyone on Zeus's side inside the circle. Returns whether Zeus was hit.
	var got := false
	for b in [hero] + allies:
		if b.position.distance_to(Vector3(at.x, 0, at.z)) <= r + b.radius * 0.5:
			if strike_body(b, n, from) and b == hero:
				got = true
	return got

func _shot(at: Vector3, dir: Vector3, speed: float, damage: float, mine: bool, length: float, c: Color) -> void:
	var n := MeshInstance3D.new()
	n.mesh = Body.box(Vector3(0.14 if mine else 0.08, 0.14 if mine else 0.08, length))
	n.material_override = Fx.mat(c)
	world.add_child(n)
	n.position = at + Vector3(0, 0.8, 0) + dir * 0.5
	n.rotation.y = atan2(dir.x, dir.z)
	shots.append({"node": n, "dir": dir, "speed": speed, "damage": damage, "mine": mine, "left": 1.6, "hit": {}})

func throw_bolt(at: Vector3, dir: Vector3) -> void:
	_shot(at, dir, Tune.BOLT_SPEED, Tune.BOLT_DAMAGE, true, 1.1, Color(0.75, 0.9, 1.0, 1.0))
	Sfx.ui("lightning", -8.0)

func throw_harpoon(at: Vector3, dir: Vector3, damage: float) -> void:
	_shot(at, dir, 12.0, damage, false, 0.9, Color(1.0, 0.55, 0.3, 1.0))

func _tick_shots(delta: float) -> void:
	for s in shots.duplicate():
		var n: MeshInstance3D = s["node"]
		n.position += s["dir"] * s["speed"] * delta
		s["left"] -= delta
		var p := Vector3(n.position.x, 0, n.position.z)
		var gone: bool = s["left"] <= 0.0 or absf(p.x) > HALF.x or absf(p.z) > HALF.y
		for pl in pillars:
			if p.distance_to(pl["at"]) < 0.6:
				gone = true
		if s["mine"]:
			for f in foes.duplicate():
				if not s["hit"].has(f) and f.state != "rise" and p.distance_to(f.position) < f.radius + 0.4:
					s["hit"][f] = true
					var at: Vector3 = f.position
					hurt_foe(f, s["damage"], s["dir"] * 5.0)
					shake(0.1)
					if Rites.has_link("arc", temple):
						var other := _nearest_foe(at, 5.0, f)
						if other:
							Fx.beam(world, at + Vector3(0, 0.8, 0), other.position + Vector3(0, 0.8, 0), Color(0.8, 0.9, 1.0, 1.0))
							hurt_foe(other, s["damage"] * 0.6, Vector3.ZERO)
		else:
			for b in [hero] + allies:
				if not gone and p.distance_to(b.position) < b.radius + 0.25:
					if strike_body(b, s["damage"], p - s["dir"]):   # a dodged harpoon flies on
						gone = true
		if gone:
			shots.erase(s)
			n.queue_free()

func _nearest_foe(at: Vector3, r: float, skip: Foe) -> Foe:
	var best: Foe = null
	for f in foes:
		if f != skip and f.state != "rise" and f.position.distance_to(at) < r:
			r = f.position.distance_to(at)
			best = f
	return best

func unleash_wrath() -> void:
	Sfx.ui("thunderclap")
	shake(0.8)
	Fx.ring(world, hero.position, 9.0, Color(0.7, 0.85, 1.0, 1.0), 0.5)
	for f in foes.duplicate():
		if f.state != "rise":
			Fx.bolt(world, f.position)
			f.stagger(1.0 if f.kind != "minotaur" else 0.0)
			hurt_foe(f, Tune.WRATH_DAMAGE, Vector3.ZERO, false)

func shake(n: float) -> void:
	_shake = maxf(_shake, n)

func hit_stop(secs: float) -> void:
	if not fast:
		Engine.time_scale = 0.05
		_stop = secs

# ---------- between fights ----------

func _offer() -> void:
	state = "choose"
	var pool := Rites.INFO.keys().filter(func(k): return k not in temple)
	pool.shuffle()
	# If a room would complete a link, make sure one such room is on offer.
	for k in pool:
		if not Rites.link_with(k, temple).is_empty():
			pool.erase(k)
			pool.push_front(k)
			break
	offers = pool.slice(0, 4 if "treasury" in temple else 3)
	offers.shuffle()
	_show_offers()

func choose(i: int) -> void:
	if state != "choose" or i >= offers.size():
		return
	var id: String = offers[i]
	var link := Rites.link_with(id, temple)
	temple.append(id)
	_close_panel()
	match id:
		"grove": hero.heal(30)
		"dormitory":
			hero.max_hp += 30
			hero.heal(30)
		"treasury":
			hero.max_hp += 15
			hero.heal(15)
	if "grove" in temple and id != "grove":
		hero.heal(10)
	var info: Dictionary = Rites.INFO[id]
	_build_room(info["floor"], info["tint"], "zeus")
	Fx.ring(world, hero.position, 9.0, Color(1.0, 0.85, 0.4, 1.0), 0.6)
	Sfx.ui("favor")
	say(link[3] if not link.is_empty() else "%s consecrated. The way north is open." % info["name"])
	state = "exit"
	_open_gate()

func _open_gate() -> void:
	_gate = Node3D.new()
	_gate.position = Vector3(0, 0, -HALF.y)
	world.add_child(_gate)
	var glow := MeshInstance3D.new()
	glow.mesh = Body.box(Vector3(2.6, 1.7, 0.1))
	glow.material_override = Fx.mat(Color(1.0, 0.85, 0.45, 0.85))
	glow.position = Vector3(0, 0.85, 0.08)
	_gate.add_child(glow)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 0.4)
	l.light_energy = 3.0
	l.omni_range = 6.0
	l.position = Vector3(0, 1.2, 1.0)
	_gate.add_child(l)
	var t := Label3D.new()
	t.text = "Next chamber"
	t.font_size = 64
	t.outline_size = 16
	t.pixel_size = 0.008
	t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	t.no_depth_test = true
	t.position = Vector3(0, 2.4, 0)
	_gate.add_child(t)

func _end(how: String) -> void:
	state = how
	Engine.time_scale = 1.0
	Sfx.ui("victory" if how == "won" else "defeat")
	_show_end()

# ---------- the chamber itself ----------

func _tex_mat(tex: String, tint: Color) -> StandardMaterial3D:
	var key := tex + str(tint)
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://art/%s.png" % tex)
		m.albedo_color = tint
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.roughness = 1.0
		m.metallic_specular = 0.1
		_mats[key] = m
	return _mats[key]

func _tiles(cells: Array, mesh: Mesh, m: Material, y: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = cells.size()
	for i in cells.size():
		var c: Vector2 = cells[i]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(c.x, y, c.y)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	room.add_child(mi)

func _build_room(floor_tex: String, tint: Color, god: String) -> void:
	room.free()
	room = Node3D.new()
	add_child(room)
	var inner := []
	var outer := []
	var edge := []
	for y in 12:
		for x in 19:
			var c := Vector2(x - 9.0, y - 5.5)
			if god == "zeus" and (x < 3 or x > 15 or y < 2 or y > 9):
				outer.append(c)
			else:
				inner.append(c)
	var pl := PlaneMesh.new()
	pl.size = Vector2.ONE
	_tiles(inner, pl, _tex_mat(floor_tex, tint * (FLOOR_DIM if god == "poseidon" else FLOOR_LIT)), 0.0)
	if not outer.is_empty():
		_tiles(outer, pl, _tex_mat("zeus_floor", FLOOR_DIM), 0.0)
	# Walls: a ring of blocks, lower on the camera's side so they never hide the fight.
	var side := PlaneMesh.new()
	side.size = Vector2(1.0, 1.5)
	side.orientation = PlaneMesh.FACE_Z
	for x in range(-10, 11):
		for z in [-6.5, 6.5]:
			edge.append(Vector2(x, z))
	for z in range(12):
		for x in [-10.0, 10.0]:
			edge.append(Vector2(x, z - 5.5))
	var tops := edge.filter(func(c): return c.y < 6.0)
	var low := edge.filter(func(c): return c.y > 6.0)
	_tiles(tops, pl, _tex_mat(god + "_wall_top", Color.WHITE), 1.5)
	_tiles(low, pl, _tex_mat(god + "_wall_top", Color(0.75, 0.75, 0.75)), 0.05)
	var m := _tex_mat(god + "_wall_side", Color.WHITE)
	var north := MultiMesh.new()
	north.transform_format = MultiMesh.TRANSFORM_3D
	north.mesh = side
	north.instance_count = 19 + 24
	var i := 0
	for x in 19:
		north.set_instance_transform(i, Transform3D(Basis(), Vector3(x - 9.0, 0.75, -6.0)))
		i += 1
	for z in 12:
		north.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(-9.5, 0.75, z - 5.5)))
		north.set_instance_transform(i + 1, Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(9.5, 0.75, z - 5.5)))
		i += 2
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = north
	mi.material_override = m
	room.add_child(mi)

func _place_pillars() -> void:
	pillars = []
	var sets := [
		[Vector3(-5, 0, -2), Vector3(5, 0, -2), Vector3(-5, 0, 2.5), Vector3(5, 0, 2.5)],
		[Vector3(-4, 0, 0), Vector3(4, 0, 0)],
		[Vector3(0, 0, -1), Vector3(-6, 0, 2), Vector3(6, 0, 2)],
	]
	for at in (sets[0] if chamber == Tune.CHAMBERS.size() else sets.pick_random()):
		var n := Node3D.new()
		n.position = at
		world.add_child(n)
		var shaft := MeshInstance3D.new()
		shaft.mesh = Body.cyl(0.42, 0.48, 1.9)
		shaft.material_override = _tex_mat("gate_column", Color.WHITE)
		shaft.position.y = 0.95
		n.add_child(shaft)
		for y in [0.1, 1.95]:
			var slab := MeshInstance3D.new()
			slab.mesh = Body.box(Vector3(1.15, 0.2, 1.15))
			var stone := StandardMaterial3D.new()
			stone.albedo_color = Color(0.62, 0.6, 0.55)
			slab.material_override = stone
			slab.position.y = y
			n.add_child(slab)
		pillars.append({"node": n, "at": at})

func break_pillar(near: Vector3) -> void:
	## The Minotaur's charge brings a pillar down.
	for pl in pillars.duplicate():
		if near.distance_to(pl["at"]) < 1.6:
			pillars.erase(pl)
			var tw: Tween = pl["node"].create_tween()
			tw.tween_property(pl["node"], "scale", Vector3(1.4, 0.05, 1.4), 0.25)
			tw.tween_callback(pl["node"].queue_free)
			return

func room_ahead(from: Vector3, dir: Vector3, most: float) -> float:
	## How far a straight line can go before it leaves the arena.
	var n := 0.0
	while n < most and absf(from.x + dir.x * n) < HALF.x and absf(from.z + dir.z * n) < HALF.y:
		n += 0.25
	return maxf(n, 0.5)

# ---------- input ----------

func mouse_point() -> Vector3:
	var mp := get_viewport().get_mouse_position()
	var from := _cam.project_ray_origin(mp)
	var d := _cam.project_ray_normal(mp)
	if absf(d.y) < 0.001:
		return Vector3.ZERO
	return from + d * (-from.y / d.y)

func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.physical_keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			choose(e.physical_keycode - KEY_1)
		KEY_ENTER, KEY_KP_ENTER:
			if state in ["title", "dead", "won"]:
				new_run()
		KEY_R:
			if state in ["dead", "won"] or paused:
				paused = false
				new_run()
		KEY_ESCAPE, KEY_P:
			if state in ["fight", "clear", "exit"]:
				paused = not paused
				if paused:
					_show_pause()
				else:
					_close_panel()
		KEY_M:
			_muted = not _muted
			Sfx.current.muted = _muted
		KEY_F11:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

# ---------- the screen ----------

func say(text: String) -> void:
	_msg.text = text
	_msg_t = 4.5

func _label(size: int, c := Color.WHITE) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _bar(c: Color, w: float, h: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(w, h)
	b.size = Vector2(w, h)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.05, 0.05, 0.08, 0.85)
	back.border_color = Color(0.75, 0.62, 0.3)
	back.set_border_width_all(2)
	back.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = c
	fill.set_corner_radius_all(3)
	b.add_theme_stylebox_override("background", back)
	b.add_theme_stylebox_override("fill", fill)
	return b

func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.name = "Root"
	_ui.add_child(root)
	var low := VBoxContainer.new()
	low.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	low.grow_vertical = Control.GROW_DIRECTION_BEGIN
	low.position = Vector2(28, -128)
	low.add_theme_constant_override("separation", 6)
	low.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(low)
	_bolts = _label(22, Color(0.75, 0.9, 1.0))
	low.add_child(_bolts)
	_hp = _bar(Color(0.8, 0.22, 0.2), 340, 30)
	low.add_child(_hp)
	_hp_text = _label(18)
	_hp_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp.add_child(_hp_text)
	_wrath = _bar(Color(0.45, 0.65, 1.0), 340, 16)
	_wrath.max_value = 100
	low.add_child(_wrath)
	_top = _label(24, Color(1.0, 0.88, 0.55))
	_top.position = Vector2(28, 20)
	root.add_child(_top)
	_rooms = _label(18, Color(0.88, 0.88, 0.95))
	_rooms.position = Vector2(28, 56)
	root.add_child(_rooms)
	_msg = _label(26, Color(1.0, 0.92, 0.7))
	_msg.anchor_left = 0.0
	_msg.anchor_right = 1.0
	_msg.offset_left = 0
	_msg.offset_right = 0
	_msg.offset_top = 88
	_msg.offset_bottom = 128
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_msg)
	_boss_name = _label(22, Color(1.0, 0.7, 0.5))
	_boss_name.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_boss_name.position = Vector2(-300, 14)
	_boss_name.size = Vector2(600, 30)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_boss_name)
	_boss = _bar(Color(0.85, 0.4, 0.15), 600, 22)
	_boss.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss.position = Vector2(-300, 48)
	root.add_child(_boss)

func _update_ui() -> void:
	var on := is_instance_valid(hero) and state != "title"
	for c in [_hp, _wrath, _bolts, _top, _rooms]:
		c.visible = on
	var boss: Foe = null
	for f in foes:
		if f.kind == "minotaur":
			boss = f
	_boss.visible = boss != null
	_boss_name.visible = boss != null
	if boss:
		_boss.max_value = boss.max_hp
		_boss.value = boss.hp
		_boss_name.text = boss.info["name"]
	if not on:
		return
	_hp.max_value = hero.max_hp
	_hp.value = hero.hp
	_hp_text.text = "%d / %d" % [ceili(hero.hp), roundi(hero.max_hp)]
	_wrath.value = hero.wrath
	_bolts.text = "Thunderbolts %d/%d%s" % [hero.bolts, hero.bolt_max(), "      WRATH READY: press Q" if hero.wrath >= 100.0 else ""]
	_top.text = "Chamber %d of %d" % [chamber, Tune.CHAMBERS.size()]
	var names := temple.map(func(r): return Rites.INFO[r]["name"])
	var links := Rites.LINKS.filter(func(l): return Rites.has_link(l[2], temple)).map(func(l): return str(l[3]).get_slice(":", 0))
	_rooms.text = ("Your temple: " + ", ".join(names) if not names.is_empty() else "") + ("\nLinks: " + ", ".join(links) if not links.is_empty() else "")

func _close_panel() -> void:
	if is_instance_valid(_panel):
		_panel.queue_free()
	_panel = null

func _open_panel(title: String, sub: String) -> VBoxContainer:
	_close_panel()
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0.03, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.get_node("Root").add_child(shade)
	_panel = shade
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(mid)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_child(box)
	var t := _label(54, Color(1.0, 0.85, 0.45))
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var s := _label(22)
	s.text = sub
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(s)
	return box

func _button(text: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size = Vector2(280, 54)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		Sfx.ui("click")
		f.call())
	return b

const CONTROLS := "WASD  move          Mouse  aim\nLeft button (hold)  strike: every third blow is heavy\nRight button  throw a thunderbolt\nSpace  dash: nothing can hurt you mid-dash\nQ  Wrath, when the blue bar is full\nEsc  pause      M  sound      F11  fullscreen"

func _show_title() -> void:
	var b := _open_panel("UNTHRONED", "Poseidon has taken Olympus. Fight through his temple,\nand make every chamber you clear a room of your own.\n\n" + CONTROLS)
	b.add_child(_button("Begin (Enter)", new_run))

func _show_pause() -> void:
	var b := _open_panel("Paused", CONTROLS)
	b.add_child(_button("Carry on (Esc)", func():
		paused = false
		_close_panel()))
	b.add_child(_button("Start over (R)", func():
		paused = false
		new_run()))

func _show_end() -> void:
	var s := int(stats["time"])
	var names := temple.map(func(r): return Rites.INFO[r]["name"])
	var line := "Time %d:%02d      Foes slain %d      Damage taken %d\nYour temple: %s" % [s / 60, s % 60, stats["slain"], roundi(stats["taken"]),
		", ".join(names) if not names.is_empty() else "nothing yet"]
	var b := _open_panel("The Minotaur has fallen!" if state == "won" else "Zeus has fallen in chamber %d" % chamber, line)
	b.add_child(_button("Another run (Enter)", new_run))

func _show_offers() -> void:
	var b := _open_panel("Consecrate this chamber", "What will it become? Click a room or press its number.")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(row)
	for i in offers.size():
		var info: Dictionary = Rites.INFO[offers[i]]
		var card := Button.new()
		card.focus_mode = Control.FOCUS_NONE
		card.custom_minimum_size = Vector2(300, 330)
		card.pressed.connect(choose.bind(i))
		for look in [["normal", Color(0.09, 0.09, 0.14, 0.96), Color(0.55, 0.46, 0.25)], ["hover", Color(0.16, 0.15, 0.2, 1.0), Color(1.0, 0.85, 0.45)], ["pressed", Color(0.22, 0.2, 0.2, 1.0), Color.WHITE]]:
			var st := StyleBoxFlat.new()
			st.bg_color = look[1]
			st.border_color = look[2]
			st.set_border_width_all(3)
			st.set_corner_radius_all(8)
			card.add_theme_stylebox_override(look[0], st)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
		v.add_theme_constant_override("separation", 12)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(v)
		var pic := TextureRect.new()
		pic.texture = load("res://art/%s.png" % info["floor"])
		pic.modulate = info["tint"]
		pic.custom_minimum_size = Vector2(96, 96)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pic)
		var n := _label(25, Color(1.0, 0.88, 0.55))
		n.text = "%d. %s" % [i + 1, info["name"]]
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		var d := _label(18)
		d.text = info["text"]
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(d)
		var link := Rites.link_with(offers[i], temple)
		if not link.is_empty():
			var k := _label(17, Color(0.6, 0.9, 1.0))
			k.text = "Links with your temple. " + link[3]
			k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(k)
		row.add_child(card)
