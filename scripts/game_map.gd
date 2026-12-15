class_name GameMap
extends Node3D
## The tile grid: data, pathfinding, the job board for Acolytes, and drawing.

signal tile_changed(cell: Vector2i)

const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var width := Config.MAP_W
var height := Config.MAP_H
var tiles := PackedInt32Array()
var marked := {}          # Vector2i -> true: rock the player wants dug
var reserved := {}        # Vector2i -> worker: claim/fortify jobs, one worker each
var diggers := {}         # Vector2i -> Array of workers digging it (up to MAX_DIGGERS)
var dig_progress := {}    # Vector2i -> seconds of digging done so far
var throne_cells: Array[Vector2i] = []
var astar := AStarGrid2D.new()

var _layers := {}         # mesh key -> MultiMeshInstance3D
var _mark_layer: MultiMeshInstance3D
var _preview_layer: MultiMeshInstance3D
var _dirty := true


func _ready() -> void:
	tiles.resize(width * height)
	_build_layers()


# ---------- data ----------

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height

func get_tile(c: Vector2i) -> int:
	if not in_bounds(c):
		return Tiles.BEDROCK
	return tiles[c.y * width + c.x]

func set_tile(c: Vector2i, t: int) -> void:
	if not in_bounds(c):
		return
	tiles[c.y * width + c.x] = t
	astar.set_point_solid(c, not Tiles.is_walkable(t))
	if not Tiles.is_diggable(t):
		marked.erase(c)
	_dirty = true
	tile_changed.emit(c)

func is_walkable(c: Vector2i) -> bool:
	return in_bounds(c) and Tiles.is_walkable(get_tile(c))

static func cell_to_world(c: Vector2i) -> Vector3:
	return Vector3(c.x + 0.5, 0.0, c.y + 0.5)

static func world_to_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x), floori(p.z))


# ---------- level ----------

func generate(seed_value: int = Config.LEVEL_SEED) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	tiles.fill(Tiles.ROCK)
	# Bedrock border, two tiles thick.
	for y in height:
		for x in width:
			if x < 2 or y < 2 or x >= width - 2 or y >= height - 2:
				tiles[y * width + x] = Tiles.BEDROCK
	var home := Vector2i(12, height / 2)
	# Bedrock outcrops and gold veins, kept away from the start.
	for i in 7:
		_blob(rng, Tiles.BEDROCK, home, 10, rng.randi_range(5, 12))
	for i in 12:
		_blob(rng, Tiles.GOLD, home, 6, rng.randi_range(3, 7))
	# Two guaranteed gold tiles close to home so the first dig pays off.
	_put(home + Vector2i(5, -1), Tiles.GOLD)
	_put(home + Vector2i(5, 0), Tiles.GOLD)
	# An underground lake in the middle of the map.
	for y in range(height / 2 - 8, height / 2 - 2):
		for x in range(28, 36):
			if Vector2(x - 31.5, (y - (height / 2 - 5)) * 1.3).length() < 4.2:
				_put(Vector2i(x, y), Tiles.WATER)
	# Starting temple: 7x7 claimed floor with the 3x3 Throne in the middle.
	throne_cells.clear()
	for y in range(-3, 4):
		for x in range(-3, 4):
			var c := home + Vector2i(x, y)
			if absi(x) <= 1 and absi(y) <= 1:
				_put(c, Tiles.THRONE)
				throne_cells.append(c)
			else:
				_put(c, Tiles.CLAIMED)
	_rebuild_astar()
	marked.clear()
	reserved.clear()
	diggers.clear()
	dig_progress.clear()
	_dirty = true

func _put(c: Vector2i, t: int) -> void:
	if in_bounds(c):
		tiles[c.y * width + c.x] = t

func _blob(rng: RandomNumberGenerator, t: int, avoid: Vector2i, min_dist: int, size: int) -> void:
	var c := Vector2i(rng.randi_range(4, width - 5), rng.randi_range(4, height - 5))
	if c.distance_to(avoid) < min_dist:
		return
	for i in size:
		if get_tile(c) == Tiles.ROCK:
			_put(c, t)
		c += DIRS[rng.randi() % 4]

func _rebuild_astar() -> void:
	astar.region = Rect2i(0, 0, width, height)
	astar.cell_size = Vector2.ONE
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			astar.set_point_solid(c, not Tiles.is_walkable(get_tile(c)))


# ---------- player orders ----------

func toggle_marks(rect: Rect2i, mark: bool) -> int:
	var changed := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			if not Tiles.is_diggable(get_tile(c)):
				continue
			if mark and not marked.has(c):
				marked[c] = true
				changed += 1
			elif not mark and marked.has(c):
				marked.erase(c)
				dig_progress.erase(c)
				changed += 1
	_dirty = true
	return changed

func set_mark(c: Vector2i, mark: bool) -> void:
	toggle_marks(Rect2i(c, Vector2i.ONE), mark)

func dig(c: Vector2i) -> int:
	## Turns a block into dirt floor. Returns the Offerings it yields.
	var t := get_tile(c)
	if not Tiles.is_diggable(t):
		return 0
	var amount := Config.GOLD_PER_VEIN if t == Tiles.GOLD else 0
	marked.erase(c)
	set_tile(c, Tiles.DIRT)
	return amount


# ---------- jobs and paths ----------

func find_path(from: Vector2i, to: Vector2i) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if from == to:
		return out
	if not is_walkable(to):
		return out
	# If the walker stands on a tile that just became solid, path from it anyway.
	var was_solid := astar.is_point_solid(from)
	astar.set_point_solid(from, false)
	var ids := astar.get_id_path(from, to)
	astar.set_point_solid(from, was_solid)
	for i in range(1, ids.size()):
		out.append(cell_to_world(ids[i]))
	return out

func find_job(from: Vector2i, worker: Object) -> Dictionary:
	## Breadth-first search from the worker. Digging marked rock beats claiming.
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	var claim_job := {}
	var fortify_job := {}
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d in DIRS:
			var n: Vector2i = c + d
			if marked.has(n):
				var crew: Array = diggers.get(n, [])
				if crew.size() < Config.MAX_DIGGERS and not crew.has(worker):
					crew.append(worker)
					diggers[n] = crew
					return {"type": "dig", "target": n, "stand": c}
		if fortify_job.is_empty() and Tiles.is_owned_floor(get_tile(c)):
			for d in DIRS:
				var w: Vector2i = c + d
				if get_tile(w) == Tiles.ROCK and not marked.has(w) and not reserved.has(w):
					fortify_job = {"type": "fortify", "target": w, "stand": c}
					break
		if claim_job.is_empty() and get_tile(c) == Tiles.DIRT and not reserved.has(c) and _touches_owned(c):
			claim_job = {"type": "claim", "target": c, "stand": c}
		for d in DIRS:
			var n: Vector2i = c + d
			if not seen.has(n) and is_walkable(n):
				seen[n] = true
				queue.append(n)
	# Claiming beats fortifying; fortifying is what idle Acolytes do.
	var job := claim_job if not claim_job.is_empty() else fortify_job
	if not job.is_empty():
		reserved[job["target"]] = worker
	return job

func release(c: Vector2i, worker: Object) -> void:
	if reserved.get(c) == worker:
		reserved.erase(c)
	if diggers.has(c):
		diggers[c].erase(worker)
		if diggers[c].is_empty():
			diggers.erase(c)

func add_dig_progress(c: Vector2i, seconds: float) -> int:
	## One worker's digging this frame. Returns -1 while the tile still stands,
	## or the Offerings it yields once this worker breaks it.
	var needed := Config.DIG_TIME
	match get_tile(c):
		Tiles.GOLD: needed = Config.GOLD_DIG_TIME
		Tiles.FORTIFIED: needed = Config.FORTIFIED_DIG_TIME
	var done: float = dig_progress.get(c, 0.0) + seconds
	if done < needed:
		dig_progress[c] = done
		return -1
	dig_progress.erase(c)
	return dig(c)

func nearest_throne_cell(from: Vector2i) -> Vector2i:
	var best := throne_cells[0]
	for c in throne_cells:
		if c.distance_squared_to(from) < best.distance_squared_to(from):
			best = c
	return best

func _touches_owned(c: Vector2i) -> bool:
	for d in DIRS:
		if Tiles.is_owned_floor(get_tile(c + d)):
			return true
	return false


# ---------- drawing ----------

func set_preview(cells: Array[Vector2i]) -> void:
	var mm := _preview_layer.multimesh
	mm.instance_count = cells.size()
	for i in cells.size():
		var c := cells[i]
		var y := Config.WALL_HEIGHT if Tiles.is_block(get_tile(c)) else 0.0
		mm.set_instance_transform(i, Transform3D(Basis(), cell_to_world(c) + Vector3(0, y, 0)))

func _process(_delta: float) -> void:
	if _dirty:
		_dirty = false
		_redraw()

func _redraw() -> void:
	var per_key := {}
	for key in _layers:
		per_key[key] = []
	for y in height:
		for x in width:
			var t := tiles[y * width + x]
			per_key[Tiles.INFO[t]["name"]].append(Vector3(x + 0.5, 0, y + 0.5))
	for key in _layers:
		var mm: MultiMesh = _layers[key].multimesh
		var list: Array = per_key[key]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, Transform3D(Basis(), list[i]))
	var mm2 := _mark_layer.multimesh
	mm2.instance_count = marked.size()
	var j := 0
	for c in marked:
		mm2.set_instance_transform(j, Transform3D(Basis(), cell_to_world(c) + Vector3(0, Config.WALL_HEIGHT * 0.5, 0)))
		j += 1

func _build_layers() -> void:
	for t in Tiles.INFO:
		var info: Dictionary = Tiles.INFO[t]
		var name_key: String = info["name"]
		var mesh: Mesh
		if info["block"]:
			mesh = TileArt.block_mesh(name_key, info["color"], Config.WALL_HEIGHT)
		else:
			var y := -0.12 if t == Tiles.WATER else 0.0
			mesh = TileArt.floor_mesh(name_key, info["color"], y)
		_layers[name_key] = _make_layer(mesh)
	var mark_box := BoxMesh.new()
	mark_box.size = Vector3(1.04, Config.WALL_HEIGHT + 0.04, 1.04)
	mark_box.material = TileArt.overlay_material(Color(1.0, 0.85, 0.2, 0.35))
	_mark_layer = _make_layer(mark_box)
	var hover := BoxMesh.new()
	hover.size = Vector3(1.02, 0.06, 1.02)
	hover.material = TileArt.overlay_material(Color(0.4, 0.9, 1.0, 0.55))
	_preview_layer = _make_layer(hover)

func _make_layer(mesh: Mesh) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mmi.multimesh = mm
	add_child(mmi)
	return mmi
