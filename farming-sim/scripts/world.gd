class_name World
extends Node3D
## Draws one FarmMap: ground, cliffs, buildings, trees and crops. Reads State, never changes it.

const CLIFF := 1.5
const MARGIN := 9

var s: State
var m: FarmMap
var plant_mats := {}
var frames: Array[ArrayMesh] = []
var soil_nodes := {}      # cell -> {"key", "plant"}
var obj_nodes := {}       # cell -> Node3D
var soil_dry := MultiMeshInstance3D.new()
var soil_wet := MultiMeshInstance3D.new()
var altar_fire := {}      # god -> Node3D
var lamps: Array[OmniLight3D] = []
var gate_glow: MeshInstance3D
var yaw := 0.0
var static_root := Node3D.new()

func setup(state: State) -> void:
	s = state
	m = s.map()
	for f in 5: frames.append(_plant_quad(f, 5))
	frames.append(_plant_quad(0, 1))
	add_child(static_root)
	for pair in [[soil_dry, "soil"], [soil_wet, "soil_wet"]]:
		var q := PlaneMesh.new(); q.size = Vector2.ONE
		q.material = Art.mat(pair[1])
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q
		pair[0].multimesh = mm
		add_child(pair[0])
	rebuild()

func rebuild() -> void:
	m = s.map()
	for c in static_root.get_children(): c.queue_free()
	for c in obj_nodes: obj_nodes[c].queue_free()
	obj_nodes.clear()
	for c in soil_nodes:
		if soil_nodes[c].plant: soil_nodes[c].plant.queue_free()
	soil_nodes.clear()
	altar_fire.clear()
	lamps.clear()
	_ground()
	refresh()

func center(c: Vector2i) -> Vector3: return Vector3(c.x + .5, 0, c.y + .5)

func set_yaw(y: float) -> void:
	yaw = y
	for k in plant_mats: plant_mats[k].set_shader_parameter("yaw", y)

func grass_name() -> String:
	return "under_ground" if m.id == "under" else "grass_" + Data.SEASONS[s.season()]


# ---------- ground ----------

func _ground() -> void:
	var under := m.id == "under"
	var st := {}
	for y in range(-MARGIN, m.h + MARGIN):
		for x in range(-MARGIN, m.w + MARGIN):
			var c := Vector2i(x, y)
			match m.at(c):
				FarmMap.WALL:
					_quad(st, "top", Vector3(x, CLIFF, y), Vector3.RIGHT, Vector3.BACK, Vector3.UP, c)
					_sides(st, c, CLIFF, 0.0, "side")
				FarmMap.WATER:
					_quad(st, "water", Vector3(x, -.22, y), Vector3.RIGHT, Vector3.BACK, Vector3.UP, c)
				FarmMap.PATH: _flat(st, "path", c)
				FarmMap.MARBLE: _flat(st, "marble", c)
				_: _flat(st, "grass", c)
			if m.at(c) != FarmMap.WATER and m.at(c) != FarmMap.WALL: _sides(st, c, 0.0, -.3, "bank")
	var mats := {"top": Art.mat("rock_top" if under else grass_name(), Color(.75, .72, .95) if under else Color(.8, .85, .8)),
		"side": Art.mat("rock_side", Color(.8, .78, 1.1) if under else Color(1.5, 1.4, 1.25)),
		"path": Art.mat("path", Color(.55, .5, .7) if under else Color.WHITE), "marble": Art.mat("room_statue"),
		"grass": Art.mat(grass_name()), "bank": Art.mat("dirt", Color(.8, .8, 1.1) if under else Color(1.3, 1.2, 1.1))}
	for k in st:
		var mi := MeshInstance3D.new()
		mi.mesh = st[k].commit()
		if k == "water":
			var w := ShaderMaterial.new(); w.shader = load("res://shaders/water.gdshader")
			w.set_shader_parameter("tex", Art.tex("tiles/water"))
			if under: w.set_shader_parameter("tint", Color(.62, .5, .95))
			elif s.season() == 3: w.set_shader_parameter("tint", Color(.95, 1.0, 1.05))
			mi.material_override = w
		else: mi.material_override = mats[k]
		static_root.add_child(mi)

func _flat(st: Dictionary, k: String, c: Vector2i) -> void:
	_quad(st, k, Vector3(c.x, 0, c.y), Vector3.RIGHT, Vector3.BACK, Vector3.UP, c)

func _sides(st: Dictionary, c: Vector2i, top: float, bottom: float, k: String) -> void:
	for d in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var o := m.at(c + d)
		if (k == "side" and o == FarmMap.WALL) or (k == "bank" and o != FarmMap.WATER): continue
		if k == "side" and o == FarmMap.WATER: bottom = -.3
		var n := Vector3(d.x, 0, d.y)
		var r := Vector3.UP.cross(n)
		var start := Vector3(c.x + .5, top, c.y + .5) + n * .5 - r * .5
		_quad(st, k, start, r, Vector3.DOWN * (top - bottom), n, c, 1.0 if k == "side" else .3)

func _quad(st: Dictionary, k: String, p: Vector3, u: Vector3, v: Vector3, n: Vector3, c: Vector2i, vscale := 1.0) -> void:
	if not st.has(k):
		st[k] = SurfaceTool.new()
		st[k].begin(Mesh.PRIMITIVE_TRIANGLES)
	var t: SurfaceTool = st[k]
	var pts := [p, p + u, p + u + v, p, p + u + v, p + v]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, vscale), Vector2(0, 0), Vector2(1, vscale), Vector2(0, vscale)]
	for i in 6:
		t.set_normal(n)
		t.set_uv(uvs[i])
		t.add_vertex(pts[i])


# ---------- plants ----------

func _plant_quad(f: int, of: int) -> ArrayMesh:
	## Stretched a little upwards, because the tilted camera squashes upright pictures.
	var a := []; a.resize(Mesh.ARRAY_MAX)
	var w := .56; var h := 1.42
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-w, h, 0), Vector3(w, h, 0), Vector3(w, 0, 0), Vector3(-w, 0, 0)])
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	var u0 := float(f) / of; var u1 := float(f + 1) / of
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh.custom_aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
	return mesh

func plant_mat(k: String, dead := false) -> ShaderMaterial:
	var key := k + ("!" if dead else "")
	if not plant_mats.has(key):
		var sm := ShaderMaterial.new()
		sm.shader = load("res://shaders/plant.gdshader")
		sm.set_shader_parameter("tex", Art.tex("crops/" + k))
		sm.set_shader_parameter("yaw", yaw)
		if dead: sm.set_shader_parameter("tint", Color(.55, .42, .3))
		plant_mats[key] = sm
	return plant_mats[key]

func refresh() -> void:
	## Brings every tile and object in line with the state; only changed ones are touched.
	var dry := []; var wet := []
	for c in m.soil:
		(wet if m.soil[c].wet else dry).append(c)
		_refresh_plant(c)
	for c in soil_nodes.keys():
		if not m.soil.has(c):
			if soil_nodes[c].plant: soil_nodes[c].plant.queue_free()
			soil_nodes.erase(c)
	for pair in [[soil_dry, dry], [soil_wet, wet]]:
		pair[0].multimesh.instance_count = pair[1].size()
		for i in pair[1].size(): pair[0].multimesh.set_instance_transform(i, Transform3D(Basis(), center(pair[1][i]) + Vector3(0, .012, 0)))
	for c in obj_nodes.keys():
		if not m.obj.has(c):
			obj_nodes[c].queue_free()
			obj_nodes.erase(c)
	for c in m.obj:
		if m.obj[c].at == c and not obj_nodes.has(c):
			var n := _object(m.obj[c])
			n.position = Vector3(c.x + .5, 0, c.y + .5)
			add_child(n)
			obj_nodes[c] = n
	if gate_glow and is_instance_valid(gate_glow): gate_glow.visible = s.gate_open() or m.id == "under"
	for g in altar_fire: altar_fire[g].visible = s.offered_today.has(g)

func _refresh_plant(c: Vector2i) -> void:
	var so: Dictionary = m.soil[c]
	var key := "%s%d%s%s" % [so.crop, s.frame(so) if so.crop else 0, so.dead, so.ash]
	var old = soil_nodes.get(c)
	if old and old.key == key: return
	if old and old.plant: old.plant.queue_free()
	var p: Node3D = null
	if so.crop or so.ash:
		p = Node3D.new()
		p.position = center(c)
		add_child(p)
		if so.crop:
			var mi := MeshInstance3D.new()
			mi.mesh = frames[s.frame(so)]
			mi.material_override = plant_mat(so.crop, so.dead)
			mi.position.z = .22
			p.add_child(mi)
			if s.frame(so) > 0:
				mi.scale = Vector3(.7, .5, .7)
				create_tween().tween_property(mi, "scale", Vector3.ONE, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if so.ash:
			for i in 5: Art.box(p, Vector3(.1, .02, .1), Vector3(sin(i * 2.4) * .33, .02, cos(i * 2.4) * .33), Art.mat("", Color("b9b2ab")))
	soil_nodes[c] = {"key": key, "plant": p}

func bump(c: Vector2i) -> void:
	## A small shake for something hit but still standing.
	if obj_nodes.has(c):
		var t := create_tween()
		t.tween_property(obj_nodes[c], "rotation:z", .09, .05)
		t.tween_property(obj_nodes[c], "rotation:z", -.05, .07)
		t.tween_property(obj_nodes[c], "rotation:z", 0.0, .08)


# ---------- things standing about ----------

func _object(o: Dictionary) -> Node3D:
	var n := Node3D.new()
	match o.t:
		"tree": _tree(n, o)
		"rock":
			var r := RandomNumberGenerator.new(); r.seed = o.v
			for i in 3:
				var z := .5 - i * .13
				Art.box(n, Vector3(z, z * .8, z), Vector3(r.randf_range(-.18, .18), z * .35, r.randf_range(-.18, .18)), Art.mat("rock_top", Color(1.9, 1.8, 1.7) if m.id == "farm" else Color(1.3, 1.2, 1.9), 1.3), Vector3(r.randf_range(-10, 10), r.randf_range(0, 90), 0))
		"weed":
			var mi := MeshInstance3D.new()
			mi.mesh = frames[5]
			mi.material_override = plant_mat("weed_under" if m.id == "under" else "weed")
			mi.position = Vector3(((o.v % 10) - 5) * .03, 0, .15)
			mi.scale = Vector3.ONE * (.6 + (o.v % 7) * .06)
			n.add_child(mi)
		"house": _house(n)
		"hermes": _hermes(n)
		"well": _well(n)
		"gate": _gate(n)
		"altar": _altar(n, o.god)
	return n

func _tree(n: Node3D, o: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = o.v
	var bark := Art.mat("bark", Color(.7, .65, .95) if o.kind == "poplar" else Color.WHITE, 1.2)
	var winter := s.season() == 3 and m.id == "farm"
	var lf: String = {"olive": "leaves_olive", "cypress": "leaves_cypress", "poplar": "leaves_under"}.get(o.kind, "leaves_oak")
	if o.kind == "oak" and s.season() == 2: lf = "leaves_autumn"
	if winter and o.kind != "cypress": lf = "leaves_winter"
	var l := Art.mat(lf, Color.WHITE, .8)
	if o.kind in ["cypress", "poplar"]:
		Art.box(n, Vector3(.18, .4, .18), Vector3(0, .2, 0), bark)
		for i in 4: Art.box(n, Vector3(.62 - i * .13, .62, .62 - i * .13), Vector3(0, .6 + i * .5, 0), l, Vector3(0, i * 20 + r.randf() * 20, 0))
	else:
		var h := .75 if o.kind == "olive" else 1.0
		Art.box(n, Vector3(.22, h, .22), Vector3(0, h * .5, 0), bark, Vector3(0, r.randf() * 90, 8 if o.kind == "olive" else 0))
		for i in 4:
			var z := r.randf_range(.65, .95) * (.9 if o.kind == "olive" else 1.1)
			Art.box(n, Vector3(z, z * .75, z), Vector3(r.randf_range(-.32, .32), h + .1 + i * .2, r.randf_range(-.32, .32)), l, Vector3(0, r.randf() * 90, 0))
	n.scale = Vector3.ONE * r.randf_range(.9, 1.15)

func _house(n: Node3D) -> void:
	## A small farmhouse with a temple front. The corner tile is top left; it covers 4 x 3.
	var o := Node3D.new(); o.position = Vector3(1.5, 0, 1); n.add_child(o)
	var wall := Art.mat("gate_marble", Color(1.15, 1.08, .95), .8)
	var col := Art.mat("gate_column", Color(1.2, 1.15, 1.05), 1.4)
	var roof := Art.mat("roof", Color.WHITE, .8)
	Art.box(o, Vector3(4, .12, 3), Vector3(0, .06, 0), Art.mat("gate_marble", Color(.9, .88, .82), .8))
	Art.box(o, Vector3(3.6, 1.5, 2), Vector3(0, .85, -.4), wall)
	for x in [-1.65, -.6, .6, 1.65]: Art.box(o, Vector3(.24, 1.45, .24), Vector3(x, .82, 1.15), col)
	Art.box(o, Vector3(4, .2, 3), Vector3(0, 1.65, 0), wall)
	for side in [-1, 1]: Art.box(o, Vector3(2.3, .12, 3.2), Vector3(side * 1.02, 2.15, 0), roof, Vector3(0, 0, -side * 25))
	for i in 4: Art.box(o, Vector3(3.6 - i * .9, .22, 2.6), Vector3(0, 1.84 + i * .2, 0), wall)
	Art.box(o, Vector3(.7, 1.1, .06), Vector3(0, .65, .62), Art.mat("planks"))
	Art.box(o, Vector3(.08, .08, .08), Vector3(.22, .62, .68), Art.glow(Color("e0b84c"), .3))
	for x in [-1.1, 1.1]: Art.box(o, Vector3(.5, .45, .05), Vector3(x, .95, .62), Art.glow(Color("ffca6a"), .5))
	_lamp(o, Vector3(0, 1.2, 1.7), Color("ffc070"), 5.0)

func _hermes(n: Node3D) -> void:
	## A herm: a square pillar with Hermes's head, and his chest in front.
	var marble := Art.mat("gate_marble", Color(1.2, 1.15, 1.05), 1.4)
	Art.box(n, Vector3(.3, 1.0, .3), Vector3(0, .5, -.25), marble)
	Art.box(n, Vector3(.28, .28, .28), Vector3(0, 1.14, -.25), marble)
	Art.box(n, Vector3(.4, .06, .4), Vector3(0, 1.3, -.25), Art.mat("", Color("d39a44")))
	for x in [-.22, .22]: Art.box(n, Vector3(.16, .1, .04), Vector3(x, 1.36, -.25), Art.mat("", Color("f3ecd2")), Vector3(0, 0, x * 120))
	Art.box(n, Vector3(.7, .36, .42), Vector3(0, .18, .22), Art.mat("planks", Color(1.1, .9, .75), 1.5))
	Art.box(n, Vector3(.74, .1, .46), Vector3(0, .4, .22), Art.mat("planks", Color(1.3, 1.0, .8), 1.5))
	Art.box(n, Vector3(.1, .14, .04), Vector3(0, .33, .45), Art.glow(Color("e0b84c"), .3))

func _well(n: Node3D) -> void:
	var st := Art.mat("rock_top", Color(2.0, 1.9, 1.8), 1.4)
	for a in 8:
		var v := Vector3(cos(a * PI / 4), 0, sin(a * PI / 4)) * .36
		Art.box(n, Vector3(.3, .42, .16), v + Vector3(0, .21, 0), st, Vector3(0, 90 - a * 45, 0))
	Art.box(n, Vector3(.55, .02, .55), Vector3(0, .28, 0), Art.mat("", Color("3b7f96")))
	for x in [-.42, .42]: Art.box(n, Vector3(.08, 1.0, .08), Vector3(x, .5, 0), Art.mat("planks"))
	Art.box(n, Vector3(1.05, .08, .6), Vector3(0, 1.05, 0), Art.mat("roof", Color.WHITE, 1.2))

func _gate(n: Node3D) -> void:
	## The way down: a dark door between two columns, lit from inside while it stands open.
	var o := Node3D.new(); o.position = Vector3(1, 0, 0); n.add_child(o)
	var col := Art.mat("gate_column", Color(.95, .9, 1.1), 1.4)
	for x in [-1.1, 1.1]: Art.box(o, Vector3(.4, 1.9, .4), Vector3(x, .95, .1), col)
	Art.box(o, Vector3(3.0, .35, .7), Vector3(0, 2.0, .1), Art.mat("gate_marble", Color(.95, .9, 1.1), 1.0))
	Art.box(o, Vector3(1.8, 1.8, .3), Vector3(0, .9, -.2), Art.mat("", Color("0d0a16")))
	gate_glow = Art.box(o, Vector3(1.7, 1.75, .05), Vector3(0, .9, -.03), Art.glow(Color("5b45a8"), .8))
	for x in [-1.1, 1.1]: Art.box(o, Vector3(.16, .16, .16), Vector3(x, 2.28, .1), Art.glow(Color("9a86ff"), 2.0), Vector3(45, 45, 0))
	_lamp(o, Vector3(0, 1.2, 1.2), Color("8f7aff"), 5.0)

func _altar(n: Node3D, god: String) -> void:
	var c := Color(Data.GODS[god].color)
	var marble := Art.mat("gate_marble", Color(1.2, 1.17, 1.08), 1.2)
	Art.box(n, Vector3(.96, .14, .96), Vector3(0, .07, 0), marble)
	Art.box(n, Vector3(.62, .5, .5), Vector3(0, .36, 0), marble)
	Art.box(n, Vector3(.8, .1, .66), Vector3(0, .66, 0), marble)
	Art.box(n, Vector3(.64, .12, .52), Vector3(0, .42, 0), Art.mat("", c))
	# the more a god favours you, the more of their statue stands behind the altar
	var r := s.rank(god)
	if r >= 1: Art.box(n, Vector3(.34, .8, .22), Vector3(0, 1.0, -.36), marble)
	if r >= 2:
		Art.box(n, Vector3(.24, .26, .24), Vector3(0, 1.55, -.36), marble)
		for x in [-.24, .24]: Art.box(n, Vector3(.1, .5, .14), Vector3(x, 1.1, -.36), marble, Vector3(0, 0, x * 60))
	if r >= 3:
		for a in 7: Art.box(n, Vector3(.05, .14, .05), Vector3(cos(a * TAU / 7) * .14, 1.74, -.36 + sin(a * TAU / 7) * .14), Art.glow(c, 1.4))
	var fire := Node3D.new(); fire.position.y = .74; n.add_child(fire)
	for i in 3: Art.box(fire, Vector3(.2 - i * .05, .2, .2 - i * .05), Vector3(0, .08 + i * .13, 0), Art.glow(c.lerp(Color("ff8a3a"), .5 - i * .2), 2.0), Vector3(0, i * 30, 0))
	fire.visible = s.offered_today.has(god)
	altar_fire[god] = fire

func redo_object(c: Vector2i) -> void:
	if obj_nodes.has(c):
		obj_nodes[c].queue_free()
		obj_nodes.erase(c)
	refresh()

func _lamp(p: Node3D, at: Vector3, c: Color, r: float) -> void:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = c
	l.omni_range = r
	l.light_energy = 0
	l.light_specular = 0
	p.add_child(l)
	lamps.append(l)

func burst(at: Vector3, kind: String) -> void:
	var c: Color = {"dirt": Color("7a5232"), "water": Color("8fd0e8"), "leaf": Color("7dbb4e"), "chip": Color("a87446")}.get(kind, Color.WHITE)
	var p := CPUParticles3D.new()
	var b := BoxMesh.new(); b.size = Vector3.ONE * .07
	b.material = Art.mat("", c)
	p.mesh = b
	p.amount = 10
	p.one_shot = true
	p.explosiveness = .9
	p.lifetime = .5
	p.direction = Vector3.UP
	p.spread = 55
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.6
	p.gravity = Vector3(0, -9, 0)
	p.position = at + Vector3(0, .15, 0)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
