class_name Unit
extends Node3D
## Anything that walks the grid: Acolytes, Zeus, and later followers and enemies.

var map: GameMap
var speed := 3.0
var path: Array[Vector3] = []


func cell() -> Vector2i:
	return GameMap.world_to_cell(position)

func walk_to(c: Vector2i) -> bool:
	## Returns false when there is no route.
	if c == cell():
		path.clear()
		return true
	path = map.find_path(cell(), c)
	return not path.is_empty()

func is_moving() -> bool:
	return not path.is_empty()

func step_along_path(delta: float) -> void:
	if path.is_empty():
		return
	var target: Vector3 = path[0]
	var to := Vector3(target.x - position.x, 0, target.z - position.z)
	var dist := to.length()
	var travel := speed * delta
	if dist > 0.001:
		rotation.y = atan2(to.x, to.z)
	if dist <= travel:
		position = Vector3(target.x, position.y, target.z)
		path.pop_front()
	else:
		position += to / dist * travel

func picked_up() -> void:
	path.clear()
	set_process(false)

func dropped(at: Vector3) -> void:
	position = at
	set_process(true)

func add_body(color: Color, radius: float, body_height: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = radius
	cap.height = body_height
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	cap.material = m
	mi.mesh = cap
	mi.position.y = body_height * 0.5
	add_child(mi)
	# A small nose so you can see which way it faces.
	var nose := MeshInstance3D.new()
	var nb := BoxMesh.new()
	nb.size = Vector3(radius * 0.6, radius * 0.4, radius * 0.6)
	nb.material = m
	nose.mesh = nb
	nose.position = Vector3(0, body_height * 0.75, radius)
	add_child(nose)
	return mi
