class_name Olive
extends Node3D
## An olive lying on the floor. Olive Grove trees drop them; hungry followers fetch
## them on their own. The player can pick one up and drop it on a follower to feed it.

var grove_cell := Vector2i(-1, -1)   # the grove tile that dropped it
var reserved_by: Object = null
var golden := false                  # ambrosia: a rare golden olive that heals fully (v0.4.87)


func _ready() -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.08
	s.height = 0.13
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.55, 0.15)
	m.roughness = 0.4
	if golden:
		m.albedo_color = Color(1.0, 0.82, 0.3)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.75, 0.2)
		m.emission_energy_multiplier = 1.5
		s.radius = 0.11
		s.height = 0.18
	s.material = m
	mi.mesh = s
	mi.position.y = 0.065
	var own := Models.merged("olive")   # Hya's olive model (v0.4.229)
	if own:
		mi.mesh = own
		mi.position.y = 0.0
		if golden:
			mi.scale = Vector3.ONE * 1.4
			mi.material_override = m
	add_child(mi)

func cell() -> Vector2i:
	return GameMap.world_to_cell(position)

func picked_up() -> void:
	if reserved_by and is_instance_valid(reserved_by) and reserved_by.has_method("olive_taken"):
		reserved_by.olive_taken(self)
	reserved_by = null

func dropped(at: Vector3) -> void:
	position = at + Vector3(randf_range(-0.25, 0.25), 0, randf_range(-0.25, 0.25))
