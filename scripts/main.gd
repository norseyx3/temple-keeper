extends Node3D
## Level 1 prototype: builds the world and handles the player's mouse.
##
## Left-drag over rock: mark it for digging (drag over marked rock to unmark).
## Left-click Zeus: select him. Right-click a floor tile: move Zeus there.

var map: GameMap
var rig: CameraRig
var zeus: Zeus
var acolytes: Array[Acolyte] = []
var offerings := Config.START_OFFERINGS

var _dragging := false
var _drag_start := Vector2i.ZERO
var _drag_mark := true
var _hover := Vector2i(-1, -1)
var _cursor_light: OmniLight3D
var _hud: Label


func _ready() -> void:
	_build_environment()
	map = GameMap.new()
	add_child(map)
	map.generate()
	_build_throne()
	var home := map.throne_cells[4]
	rig = CameraRig.new()
	add_child(rig)
	rig.position = GameMap.cell_to_world(home) + Vector3(3, 0, 0)
	zeus = Zeus.new()
	zeus.map = map
	zeus.position = GameMap.cell_to_world(home + Vector2i(2, 0))
	add_child(zeus)
	for i in Config.START_ACOLYTES:
		spawn_acolyte(home + Vector2i(-2 + i, 2))
	_build_hud()

func spawn_acolyte(c: Vector2i) -> Acolyte:
	var a := Acolyte.new()
	a.map = map
	a.position = GameMap.cell_to_world(c)
	a.offerings_delivered.connect(func(n: int): offerings += n)
	add_child(a)
	acolytes.append(a)
	return a

func _process(_delta: float) -> void:
	_hud.text = "Offerings: %d     Acolytes: %d     Marked: %d" % [offerings, acolytes.size(), map.marked.size()]
	var mp := get_viewport().get_mouse_position()
	var hit := _mouse_world(mp)
	_cursor_light.position = hit + Vector3(0, 2.2, 0)
	var c := _mouse_cell(mp)
	if _dragging:
		var cells: Array[Vector2i] = []
		var r := _rect(_drag_start, c)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				cells.append(Vector2i(x, y))
		map.set_preview(cells)
	elif c != _hover:
		_hover = c
		var one: Array[Vector2i] = []
		if map.in_bounds(c):
			one.append(c)
		map.set_preview(one)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var c := _mouse_cell(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if _clicked_zeus(event.position):
					zeus.selected = true
					return
				zeus.selected = false
				if map.in_bounds(c):
					_dragging = true
					_drag_start = c
					_drag_mark = not map.marked.has(c)
			elif _dragging:
				_dragging = false
				map.toggle_marks(_rect(_drag_start, c), _drag_mark)
				_hover = Vector2i(-1, -1)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if zeus.selected and map.is_walkable(c):
				zeus.order_move(c)
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		zeus.selected = false
		_dragging = false

func _rect(a: Vector2i, b: Vector2i) -> Rect2i:
	var lo := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	var hi := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)

func _clicked_zeus(screen_pos: Vector2) -> bool:
	var cam := rig.camera
	var p := zeus.global_position + Vector3(0, 0.7, 0)
	if cam.is_position_behind(p):
		return false
	return cam.unproject_position(p).distance_to(screen_pos) < 28.0

func _mouse_world(screen_pos: Vector2) -> Vector3:
	var cam := rig.camera
	var o := cam.project_ray_origin(screen_pos)
	var d := cam.project_ray_normal(screen_pos)
	if absf(d.y) < 0.0001:
		return Vector3.ZERO
	# Try the tops of blocks first, then the floor.
	var top := o + d * ((Config.WALL_HEIGHT - o.y) / d.y)
	if Tiles.is_block(map.get_tile(GameMap.world_to_cell(top))) and map.in_bounds(GameMap.world_to_cell(top)):
		return top
	# Then the side faces between the top and the floor, stepping down the ray.
	var steps := 6
	for i in range(1, steps + 1):
		var y := Config.WALL_HEIGHT * (1.0 - float(i) / steps)
		var p := o + d * ((y - o.y) / d.y)
		if Tiles.is_block(map.get_tile(GameMap.world_to_cell(p))) and map.in_bounds(GameMap.world_to_cell(p)):
			return p
	return o + d * ((0.0 - o.y) / d.y)

func _mouse_cell(screen_pos: Vector2) -> Vector2i:
	return GameMap.world_to_cell(_mouse_world(screen_pos))

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.45, 0.6)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, 30, 0)
	sun.light_energy = 0.45
	sun.shadow_enabled = true
	add_child(sun)
	# The "hand of god" light that follows the mouse.
	_cursor_light = OmniLight3D.new()
	_cursor_light.light_color = Color(1.0, 0.85, 0.6)
	_cursor_light.light_energy = 1.6
	_cursor_light.omni_range = 6.0
	add_child(_cursor_light)

func _build_throne() -> void:
	var center := GameMap.cell_to_world(map.throne_cells[4])
	var throne := Node3D.new()
	throne.name = "Throne"
	throne.position = center
	add_child(throne)
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.9, 0.9, 0.86)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.78, 0.25)
	gold.metallic = 0.7
	gold.roughness = 0.35
	_box(throne, Vector3(2.2, 0.2, 2.2), Vector3(0, 0.1, 0), marble)
	_box(throne, Vector3(1.0, 0.5, 0.9), Vector3(0, 0.45, 0), gold)
	_box(throne, Vector3(1.0, 1.6, 0.18), Vector3(0, 1.0, -0.4), gold)
	_box(throne, Vector3(0.15, 0.35, 0.8), Vector3(-0.45, 0.85, 0.0), gold)
	_box(throne, Vector3(0.15, 0.35, 0.8), Vector3(0.45, 0.85, 0.0), gold)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.5)
	light.light_energy = 1.4
	light.omni_range = 7.0
	light.position = Vector3(0, 2.5, 0.5)
	throne.add_child(light)

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	b.material = mat
	mi.mesh = b
	mi.position = pos
	parent.add_child(mi)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = Label.new()
	_hud.position = Vector2(16, 12)
	_hud.add_theme_font_size_override("font_size", 22)
	layer.add_child(_hud)
	var help := Label.new()
	help.text = "Left-drag rock: mark to dig   |   Click Zeus, then right-click: move him   |   WASD: pan   Q/E: rotate   Wheel: zoom"
	help.add_theme_font_size_override("font_size", 16)
	help.modulate = Color(1, 1, 1, 0.75)
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.position = Vector2(16, -36)
	layer.add_child(help)
