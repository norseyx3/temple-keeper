class_name Zeus
extends Unit
## The player's deity, walking the temple. Select with left-click, move with right-click.
## Cannot be picked up.

var selected := false:
	set(v):
		selected = v
		if _ring:
			_ring.visible = v

var _ring: MeshInstance3D


func _ready() -> void:
	speed = Config.ZEUS_SPEED
	var st := Config.ZEUS_STATS
	set_stats(st[0], st[1], st[2], st[3])
	add_body(Color(0.95, 0.93, 0.86), 0.3, 1.3)
	# Golden laurel crown.
	var crown := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.16
	tm.outer_radius = 0.24
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(1.0, 0.8, 0.25)
	gm.metallic = 0.8
	gm.roughness = 0.3
	tm.material = gm
	crown.mesh = tm
	crown.position.y = 1.32
	add_child(crown)
	# Selection ring on the floor.
	_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.42
	rm.outer_radius = 0.5
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.5, 0.85, 1.0)
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.material = sm
	_ring.mesh = rm
	_ring.position.y = 0.03
	_bar_height = 1.8
	_ring.scale = Vector3(1, 0.2, 1)
	_ring.visible = false
	add_child(_ring)
	# A faint glow so he stands out in dark corridors.
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.75, 0.85, 1.0)
	glow.light_energy = 0.8
	glow.omni_range = 3.0
	glow.position.y = 1.6
	add_child(glow)

func _process(delta: float) -> void:
	tick_status(delta)
	if dead:
		return
	step_along_path(delta)

func order_move(c: Vector2i) -> bool:
	return walk_to(c)
