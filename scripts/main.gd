extends Node3D
## Level 1 prototype: builds the world and handles the player's mouse.
##
## Left-drag: paint dig marks under the cursor (Shift-drag: rectangle). Start on a
## marked tile to unmark instead. Left-click Zeus: select. Right-click: move Zeus.
## Left-click an Acolyte: pick it up. Right-click your floor: drop it. Right-drag: pan.

var map: GameMap
var rig: CameraRig
var zeus: Zeus
var acolytes: Array[Acolyte] = []
var followers: Array[Follower] = []
var offerings := Config.START_OFFERINGS
var faith := 0.0
var room_tool := -1          # -1 = digging; a Rooms type; or Rooms.SELL
var payday_in := Config.PAYDAY_INTERVAL
var _arrival_in := Config.ARRIVAL_INTERVAL
var _rng := RandomNumberGenerator.new()

enum Drag { NONE, PAINT, RECT }
var _drag := Drag.NONE
var _drag_start := Vector2i.ZERO
var _drag_mark := true
var _last_paint := Vector2i.ZERO
var _hover := Vector2i(-1, -1)
var hand: Array[Node3D] = []   # picked-up Acolytes, followers and olives; last in = first out
var _right_down := false
var _right_press_pos := Vector2.ZERO
var _right_dragging := false
var _grab_point := Vector3.ZERO
var _cursor_light: OmniLight3D
var _gate_light: OmniLight3D
var panel: SidePanel
var _tooltip: Label
var _focus_index := -1


func _ready() -> void:
	_build_environment()
	map = GameMap.new()
	add_child(map)
	map.generate()
	_build_throne()
	_build_gate()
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
	a.game = self
	add_child(a)
	acolytes.append(a)
	return a

func spawn_follower(kind: int, c: Vector2i) -> Follower:
	var f := Follower.new()
	f.kind = kind
	f.map = map
	f.game = self
	f.position = GameMap.cell_to_world(c)
	add_child(f)
	followers.append(f)
	return f

func follower_left(f: Follower) -> void:
	hand.erase(f)
	followers.erase(f)
	map.free_bed(f)
	f.queue_free()


# ---------- economy ----------

func storage_capacity() -> int:
	return Config.THRONE_STORE + Config.TREASURY_TILE_STORE * map.room_count(Rooms.TREASURY)

func storage_space() -> int:
	return maxi(0, storage_capacity() - offerings)

func deposit(n: int) -> int:
	## Stores up to n Offerings. Returns how many fit.
	var accepted := mini(n, storage_space())
	offerings += accepted
	return accepted

func spend(n: int) -> bool:
	if offerings < n:
		return false
	offerings -= n
	return true

func place_room(c: Vector2i, r: int) -> bool:
	if not map.can_place_room(c) or offerings < Rooms.INFO[r]["cost"]:
		return false
	spend(Rooms.INFO[r]["cost"])
	return map.place_room(c, r)

func sell_room(c: Vector2i) -> bool:
	var r := map.sell_room(c)
	if r < 0:
		return false
	offerings = mini(offerings + Rooms.INFO[r]["cost"] / 2, storage_capacity())
	return true

func payday() -> void:
	for f in followers.duplicate():
		f.pay(spend(f.wage()))

func eligible_kinds() -> Array[int]:
	var kinds: Array[int] = []
	if map.room_count(Rooms.BARRACKS) >= Config.HOPLITE_BARRACKS_MIN:
		kinds.append(Follower.Kind.HOPLITE)
	if map.room_count(Rooms.SHRINE) >= Config.ORACLE_SHRINE_MIN:
		kinds.append(Follower.Kind.ORACLE)
	return kinds

func try_arrival() -> Follower:
	## A follower walks in through your Pilgrim Gate if there's a free bed and a room that attracts them.
	var kinds := eligible_kinds()
	if not map.gate_owned or kinds.is_empty() or map.free_beds() <= 0:
		return null
	var kind: int = kinds[_rng.randi() % kinds.size()]
	return spawn_follower(kind, map.gate_center())

func _tick_economy(delta: float) -> void:
	faith += Config.THRONE_FAITH_RATE * delta
	payday_in -= delta
	if payday_in <= 0.0:
		payday_in = Config.PAYDAY_INTERVAL
		payday()
	_arrival_in -= delta
	if _arrival_in <= 0.0:
		_arrival_in = Config.ARRIVAL_INTERVAL
		try_arrival()
	var store := Config.TREASURY_TILE_STORE * map.room_count(Rooms.TREASURY)
	map.set_treasury_fill(0.0 if store == 0 else clampf(float(offerings - Config.THRONE_STORE) / store, 0.0, 1.0))

func _process(delta: float) -> void:
	_tick_economy(delta)
	_update_hud(delta)
	var mp := get_viewport().get_mouse_position()
	var hit := _mouse_world(mp)
	_cursor_light.position = hit + Vector3(0, 2.2, 0)
	var c := _mouse_cell(mp)
	for i in hand.size():
		hand[i].position = hit + Vector3(0.15 * i, 1.2 + 0.25 * i, 0)
	if _drag == Drag.PAINT and Input.is_key_pressed(KEY_SHIFT):
		_drag = Drag.RECT   # Shift at any point turns the drag into a rectangle.
	if _drag == Drag.PAINT and c != _last_paint:
		# Mark every tile between the last one and this one, so fast drags leave no gaps.
		var steps := maxi(absi(c.x - _last_paint.x), absi(c.y - _last_paint.y))
		for i in range(1, steps + 1):
			var t := float(i) / steps
			_apply_tool(Vector2i(roundi(lerpf(_last_paint.x, c.x, t)), roundi(lerpf(_last_paint.y, c.y, t))))
		_last_paint = c
	if _drag == Drag.RECT:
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
				var unit := _unit_under(event.position)
				if unit == zeus:
					zeus.selected = true
					return
				if unit is Acolyte or unit is Follower:
					pick_up(unit)
					return
				var olive := _olive_under(event.position)
				if olive:
					pick_up(olive)
					return
				zeus.selected = false
				if map.in_bounds(c):
					# Start on unmarked rock = mark; start on marked rock = unmark.
					_drag_start = c
					_last_paint = c
					_drag_mark = not map.marked.has(c)
					if event.shift_pressed:
						_drag = Drag.RECT
					else:
						_drag = Drag.PAINT
						_apply_tool(c)
			elif _drag != Drag.NONE:
				if _drag == Drag.RECT:
					var r := _rect(_drag_start, c)
					for y in range(r.position.y, r.end.y):
						for x in range(r.position.x, r.end.x):
							_apply_tool(Vector2i(x, y))
				_drag = Drag.NONE
				_hover = Vector2i(-1, -1)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_right_down = true
				_right_dragging = false
				_right_press_pos = event.position
				_grab_point = _ground_point(event.position)
			else:
				# A short click (no drag) drops a held follower, or else moves Zeus.
				if _right_down and not _right_dragging:
					if not hand.is_empty():
						var target := _unit_under(event.position)
						drop_at(c, target)
					elif zeus.selected and map.is_walkable(c):
						zeus.order_move(c)
				_right_down = false
				_right_dragging = false
	elif event is InputEventMouseMotion and _right_down:
		if not _right_dragging and event.position.distance_to(_right_press_pos) > 6.0:
			_right_dragging = true
		if _right_dragging:
			# Keep the grabbed ground point under the cursor.
			rig.pan_by(_grab_point - _ground_point(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE:
				zeus.selected = false
				_drag = Drag.NONE
				set_room_tool(-1)
			KEY_1: set_room_tool(Rooms.TREASURY)
			KEY_2: set_room_tool(Rooms.DORMITORY)
			KEY_3: set_room_tool(Rooms.GROVE)
			KEY_4: set_room_tool(Rooms.SHRINE)
			KEY_5: set_room_tool(Rooms.BARRACKS)
			KEY_X: set_room_tool(Rooms.SELL)
			KEY_F2:
				# Debug: summon an Acolyte at the Throne until the real power exists.
				spawn_acolyte(map.throne_cells[_rng.randi() % 9])

func set_room_tool(t: int) -> void:
	room_tool = -1 if t == room_tool else t
	if panel:
		panel.set_tool(room_tool)

func _apply_tool(c: Vector2i) -> void:
	if room_tool == -1:
		map.set_mark(c, _drag_mark)
	elif room_tool == Rooms.SELL:
		sell_room(c)
	else:
		place_room(c, room_tool)

func _ground_point(screen_pos: Vector2) -> Vector3:
	var cam := rig.camera
	var o := cam.project_ray_origin(screen_pos)
	var d := cam.project_ray_normal(screen_pos)
	if absf(d.y) < 0.0001:
		return rig.position
	return o + d * (-o.y / d.y)

func _rect(a: Vector2i, b: Vector2i) -> Rect2i:
	var lo := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	var hi := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)

func pick_up(a: Node3D) -> void:
	if hand.has(a):
		return
	if a is Olive:
		map.ground_olives.erase(a)
		a.grove_cell = Vector2i(-1, -1)
	a.picked_up()
	hand.append(a)

func can_drop(item: Node3D, c: Vector2i) -> bool:
	## Acolytes and olives can go on any open floor; other followers only on yours.
	if item is Acolyte or item is Olive:
		return map.is_walkable(c)
	return map.is_owned(c)

func drop_at(c: Vector2i, onto: Unit = null) -> bool:
	if hand.is_empty():
		return false
	var item: Node3D = hand.back()
	if item is Olive and onto is Follower:
		# Hand-feeding: the follower eats it straight away.
		hand.pop_back()
		map.remove_olive(item)
		onto.feed()
		return true
	if not can_drop(item, c):
		return false
	hand.pop_back()
	item.dropped(GameMap.cell_to_world(c))
	if item is Olive:
		map.ground_olives.append(item)
	return true

func _olive_under(screen_pos: Vector2) -> Olive:
	var cam := rig.camera
	var best: Olive = null
	var best_d := 16.0
	for o in map.ground_olives:
		if hand.has(o) or cam.is_position_behind(o.global_position):
			continue
		var d := cam.unproject_position(o.global_position).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = o
	return best

func _unit_under(screen_pos: Vector2) -> Unit:
	## The nearest Zeus or Acolyte within a few pixels of the click.
	var best: Unit = null
	var best_d := 28.0
	var cam := rig.camera
	var units: Array[Unit] = [zeus]
	for a in acolytes:
		if not hand.has(a):
			units.append(a)
	for f in followers:
		if not hand.has(f):
			units.append(f)
	for u in units:
		var p := u.global_position + Vector3(0, 0.5, 0)
		if cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = u
	return best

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

func _build_gate() -> void:
	## A small temple front: steps, six columns, an architrave and a pediment.
	var gate := Node3D.new()
	gate.name = "PilgrimGate"
	gate.position = GameMap.cell_to_world(map.gate_center())
	add_child(gate)
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.88, 0.87, 0.82)
	_box(gate, Vector3(2.8, 0.12, 2.8), Vector3(0, 0.06, 0), marble)
	_box(gate, Vector3(2.5, 0.12, 2.5), Vector3(0, 0.18, 0), marble)
	for x in [-1.0, 0.0, 1.0]:
		for z in [-0.9, 0.9]:
			var col := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.11
			cm.bottom_radius = 0.13
			cm.height = 1.5
			cm.material = marble
			col.mesh = cm
			col.position = Vector3(x, 0.24 + 0.75, z)
			gate.add_child(col)
	_box(gate, Vector3(2.6, 0.18, 2.2), Vector3(0, 1.83, 0), marble)
	var ped := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(2.6, 0.5, 2.2)
	pm.material = marble
	ped.mesh = pm
	ped.position = Vector3(0, 2.17, 0)
	gate.add_child(ped)
	_gate_light = OmniLight3D.new()
	_gate_light.light_color = Color(0.6, 0.6, 0.6)
	_gate_light.light_energy = 0.4
	_gate_light.omni_range = 5.0
	_gate_light.position = Vector3(0, 1.2, 0)
	gate.add_child(_gate_light)
	map.gate_claimed.connect(func():
		_gate_light.light_color = Color(0.55, 0.75, 1.0)
		_gate_light.light_energy = 2.0)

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
	panel = SidePanel.new()
	layer.add_child(panel)
	panel.setup(self)
	_tooltip = Label.new()
	_tooltip.add_theme_font_size_override("font_size", 14)
	_tooltip.add_theme_color_override("font_outline_color", Color.BLACK)
	_tooltip.add_theme_constant_override("outline_size", 4)
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_tooltip)
	var help := Label.new()
	help.text = "Left-drag: dig, or paint the chosen room (Shift: rectangle)   |   Left-click: pick up   Right-click: drop / move Zeus   |   Right-drag, WASD: pan   Hold Q/E: rotate   Wheel: zoom   |   F2: test Acolyte"
	help.add_theme_font_size_override("font_size", 13)
	help.modulate = Color(1, 1, 1, 0.6)
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.position = Vector2(SidePanel.WIDTH + 16, -28)
	help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(help)

func _update_hud(delta: float) -> void:
	panel.refresh(delta)
	var mp := get_viewport().get_mouse_position()
	_tooltip.position = mp + Vector2(18, 14)
	_tooltip.text = "" if mp.x < SidePanel.WIDTH else _describe_under(mp)

func _describe_under(mp: Vector2) -> String:
	var u := _unit_under(mp)
	if u is Follower:
		return "%s: %s\nmood %d   hunger %d   energy %d" % [u.kind_name(), u.activity(), int(u.mood), int(u.hunger), int(u.energy)]
	if u is Acolyte:
		return "Acolyte: " + u.activity()
	if u == zeus:
		return "Zeus" + (" (selected: right-click to move)" if zeus.selected else " (click to select)")
	var c := _mouse_cell(mp)
	if not map.in_bounds(c):
		return ""
	var t := map.get_tile(c)
	var text: String = Tiles.INFO[t]["name"].capitalize().replace("_", " ")
	if map.rooms.has(c):
		text = Rooms.INFO[map.rooms[c]]["label"]
	elif t == Tiles.GATE:
		text = "Pilgrim Gate" + ("" if map.gate_owned else " (claim it to let followers in)")
	elif t == Tiles.THRONE:
		text = "Throne of Olympus"
	if map.marked.has(c):
		text += " (marked for digging)"
	return text

func pick_up_next(kind_name: String) -> void:
	## Side panel: grab the next follower of this kind, idle ones first.
	var pool: Array = acolytes if kind_name == "Acolyte" else followers.filter(func(f): return f.kind_name() == kind_name)
	pool = pool.filter(func(u): return not hand.has(u))
	if pool.is_empty():
		return
	pool.sort_custom(func(a, b): return a.activity() == "Idle" and b.activity() != "Idle")
	pick_up(pool[0])

func focus_next(kind_name: String) -> void:
	## Side panel: jump the camera to followers of this kind, one after another.
	var pool: Array = acolytes if kind_name == "Acolyte" else followers.filter(func(f): return f.kind_name() == kind_name)
	if pool.is_empty():
		return
	_focus_index = (_focus_index + 1) % pool.size()
	rig.position = Vector3(pool[_focus_index].position.x, 0, pool[_focus_index].position.z)
