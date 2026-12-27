class_name Bats
extends Node3D
## Cave bats (v0.4.241): a few bats flit about the bare dug tunnels (unclaimed dirt floor),
## for life in the dark. They scatter when a unit comes close and leave once a tunnel is
## claimed. Purely for looks: they don't fight or block anything. Not in the underwater level.

const MAX_BATS := 6
var map = null
var game = null
var _bats: Array = []    # each: {node, wings, target, speed, flap}
var _spawn_in := 3.0
var _rng := RandomNumberGenerator.new()
static var _wing_mesh: QuadMesh = null


func _ready() -> void:
	_rng.randomize()


func _process(delta: float) -> void:
	if map == null or Biomes.current == "underwater":
		return
	_spawn_in -= delta
	if _spawn_in <= 0.0:
		_spawn_in = _rng.randf_range(4.0, 9.0)
		if _bats.size() < MAX_BATS:
			var c := _random_tunnel()
			if c.x >= 0:
				_add(c)
	for b in _bats.duplicate():
		_fly(b, delta)


func _random_tunnel() -> Vector2i:
	for i in 30:
		var c := Vector2i(_rng.randi_range(1, map.width - 2), _rng.randi_range(1, map.height - 2))
		if map.get_tile(c) == Tiles.DIRT and map.is_revealed(c):
			return c
	return Vector2i(-1, -1)


func _add(c: Vector2i) -> void:
	if _wing_mesh == null:
		_wing_mesh = QuadMesh.new()
		_wing_mesh.size = Vector2(0.26, 0.14)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.08, 0.06, 0.07)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		_wing_mesh.material = m
	var n := Node3D.new()
	var body := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.07
	bm.height = 0.15
	bm.material = _wing_mesh.material
	body.mesh = bm
	n.add_child(body)
	var wings := []
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		var w := MeshInstance3D.new()
		w.mesh = _wing_mesh
		w.position = Vector3(side * 0.13, 0, 0)
		w.rotation.x = -PI / 2.0
		pivot.add_child(w)
		n.add_child(pivot)
		wings.append([pivot, side])
	n.position = GameMap.cell_to_world(c) + Vector3(0, 1.1, 0)
	add_child(n)
	_bats.append({"node": n, "wings": wings, "target": n.position, "speed": _rng.randf_range(1.6, 2.4),
		"flap": _rng.randf() * TAU, "life": _rng.randf_range(25.0, 60.0)})


func _fly(b: Dictionary, delta: float) -> void:
	var n: Node3D = b["node"]
	b["life"] -= delta
	var here := GameMap.world_to_cell(n.position)
	var leaving: bool = b["life"] <= 0.0 or map.get_tile(here) != Tiles.DIRT and map.get_tile(here) != Tiles.CLAIMED
	if leaving:
		n.position.y += delta * 1.5
		n.scale = n.scale.move_toward(Vector3.ZERO, delta * 1.2)
		if n.scale.x <= 0.02:
			_bats.erase(b)
			n.queue_free()
		return
	# Scatter from anyone close; otherwise pick a new spot in a nearby tunnel now and then.
	var spooked := false
	if game != null:
		for u in game.acolytes + game.followers + game.enemies:
			if is_instance_valid(u) and u.position.distance_to(Vector3(n.position.x, 0, n.position.z)) < 1.2:
				var away: Vector3 = n.position - u.position
				away.y = 0.0
				b["target"] = n.position + away.normalized() * 2.0
				spooked = true
				break
	if not spooked and n.position.distance_to(b["target"]) < 0.3:
		for i in 8:
			var c: Vector2i = here + Vector2i(_rng.randi_range(-3, 3), _rng.randi_range(-3, 3))
			if map.in_bounds(c) and map.get_tile(c) == Tiles.DIRT:
				b["target"] = GameMap.cell_to_world(c) + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0.8, 1.4), _rng.randf_range(-0.3, 0.3))
				break
	var to: Vector3 = b["target"] - n.position
	var step: float = b["speed"] * (1.8 if spooked else 1.0) * delta
	if to.length() > 0.01:
		var next: Vector3 = n.position + to.normalized() * minf(step, to.length())
		next.y += sin(b["flap"] * 0.5) * 0.004
		if Tiles.is_walkable(map.get_tile(GameMap.world_to_cell(next))) or map.get_tile(GameMap.world_to_cell(next)) == Tiles.WATER:
			n.position = next
		else:
			b["target"] = n.position
		n.rotation.y = atan2(to.x, to.z)
	b["flap"] += delta * 28.0
	for w in b["wings"]:
		w[0].rotation.z = sin(b["flap"]) * 0.9 * w[1]
