class_name GameMap
extends Node3D
## The tile grid: data, pathfinding, the job board for Acolytes, and drawing.

signal tile_changed(cell: Vector2i)

const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

const ROOM_GLOW := {Rooms.FORGE: Color(1.0, 0.45, 0.15), Rooms.SHRINE: Color(0.6, 0.75, 1.0), Rooms.STATUE: Color(1.0, 0.92, 0.7)}
var room_glows: Array = []   # [position, colour] (v0.4.368)
var _block_slot := {}   # block cell -> [layer key, instance index], for cracks (v0.4.371)
var torch_spots: Array[Vector3] = []   # where wall torches burn, for the real lights near the camera (v0.4.363)
var width := Config.MAP_W
var height := Config.MAP_H
var tiles := PackedInt32Array()
var marked := {}          # Vector2i -> true: rock the player wants dug
var reserved := {}        # Vector2i -> worker: claim/fortify jobs, one worker each
var diggers := {}         # Vector2i -> Array of workers digging it (up to MAX_DIGGERS)
var dig_progress := {}    # Vector2i -> seconds of digging done so far
var throne_cells: Array[Vector2i] = []
var gate_cells: Array[Vector2i] = []
var wall_owner := {}   # fortified cell -> side (Factions), only for walls that aren't yours (v0.4.171)
var gate_owned := false   # the Pilgrim Gate only lets followers in once an Acolyte claims it
signal gate_claimed
signal relic_found(cell: Vector2i, id: String)
signal ruin_claimed(cell: Vector2i, room: int)
var lost_bands := {}      # Vector2i -> follower kind: pilgrims lost in a buried chamber (v0.4.81)
var lair := Vector2i(-1, -1)   # the Minotaur's buried lair (v0.4.122)
var lairs: Array[Vector2i] = []   # every lair; later temples hide more than one (v0.4.136)
var temple_level := 1             # set by main before generate(): later temples get extra features
var cyclopean := {}       # fortified walls rebuilt in Cyclopean masonry (v0.4.140)
var ruins := {}           # Vector2i -> room type: an ancient room buried in the rock; claim the floor and it is yours (v0.4.113)
var relics := {}          # Vector2i -> relic id, lying in buried chambers until an Acolyte claims the tile
var rooms := {}           # Vector2i -> room type (on claimed floor)
var room_counts := {}     # room type -> number of tiles
var ground_olives: Array[Olive] = []   # olives lying on the floor
var occupied := {}        # room tile -> unit using it (eating, training, praying)
var bed_owner := {}       # Dormitory tile -> follower who sleeps there
var treasury_fill := 0.0  # 0-1, drawn as gold piles
var _grove_timer := 0.0
var _grove_acc := {}       # grove cell -> fractional olives owed (room efficiency)
# Room efficiency (v0.4.45): each connected room scores on shape and walls.
var _eff := {}             # room cell -> [efficiency 0..1, tiles, shape 0..1, walls 0..1]
var _eff_dirty := true
var siege_progress := {}   # fortified wall -> Vector2(0..1 progress, frame last hammered)
var _bar_layers := {}
var repair := {}           # wall under siege -> seconds of repair waiting for the raider to lose
var repairers := {}        # wall under siege -> Acolytes shoring it up
var _wall_tops := WallTiles.available()
var _variants := {}        # art key -> number of looks (base + <name>_2.png ...), see TileArt.variant_count
var astar := AStarGrid2D.new()
var tunnel_astar := AStarGrid2D.new()   # for raiders, who dig through rock to reach you
var sea_astar := AStarGrid2D.new()      # for Hippocamp Riders, who swim the lake (v0.4.116)
var breaker_astar := AStarGrid2D.new()  # for Wall Breakers, who don't mind fortified walls (v0.4.67)
var rival_throne_cells: Array[Vector2i] = []
var revealed := PackedByteArray()   # 1 = the player has seen this tile

var _layers := {}         # mesh key -> MultiMeshInstance3D
var _mark_layer: MultiMeshInstance3D
var _preview_layer: MultiMeshInstance3D
var _dirty := true
var _prop_keys := {}
var decor_seed := 1                      # surface features (v0.4.189)
var _decor_noise: FastNoiseLite
var _prop_offsets := {}


func _ready() -> void:
	tiles.resize(width * height)
	revealed.resize(width * height)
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
	var was := tiles[c.y * width + c.x]
	tiles[c.y * width + c.x] = t
	if was == Tiles.BRIDGE:
		bridge_count -= 1
	if t == Tiles.BRIDGE:
		bridge_count += 1
	_eff_dirty = true
	astar.set_point_solid(c, not Tiles.is_walkable(t))
	_set_tunnel_point(c, t)
	if not Tiles.is_diggable(t):
		marked.erase(c)
	if t != Tiles.FORTIFIED:
		cyclopean.erase(c)
		wall_owner.erase(c)
	_dirty = true
	tile_changed.emit(c)

func is_revealed(c: Vector2i) -> bool:
	if not Config.FOG_OF_WAR:
		return true
	return in_bounds(c) and revealed[c.y * width + c.x] == 1

func reveal_all() -> void:
	revealed.fill(1)
	_dirty = true

func _reveal_area(center: Vector2i, r: int) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var c := center + Vector2i(x, y)
			if in_bounds(c):
				revealed[c.y * width + c.x] = 1

func reveal_circle(center: Vector2i, r: float) -> void:
	## Eagle's Sight (v0.4.71): everything within r tiles is seen for good.
	var ri := ceili(r)
	for y in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			var c := center + Vector2i(x, y)
			if in_bounds(c) and Vector2(x, y).length() <= r:
				revealed[c.y * width + c.x] = 1
	_dirty = true

func update_reveal() -> void:
	## Everything you can walk to from your Throne is seen, plus the walls around it.
	## Unseen rock and gold still show (you can plan digs); unseen open spaces look like rock.
	## Tiles stay seen once revealed.
	if throne_cells.is_empty():
		return
	var seen := {}
	var queue: Array[Vector2i] = [throne_cells[0]]
	seen[throne_cells[0]] = true
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		_reveal_area(c, 1)
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if not seen.has(n) and Tiles.is_walkable(get_tile(n)):
				seen[n] = true
				queue.append(n)

func is_owned(c: Vector2i) -> bool:
	var t := get_tile(c)
	return Tiles.is_owned_floor(t) or (t == Tiles.GATE and gate_owned)

func claim(c: Vector2i) -> void:
	## An Acolyte finished claiming this tile.
	match get_tile(c):
		Tiles.DIRT, Tiles.RIVAL_FLOOR:
			set_tile(c, Tiles.CLAIMED)
			if ruins.has(c):
				var rr: int = ruins[c]
				ruins.erase(c)
				place_room(c, rr)
				ruin_claimed.emit(c, rr)
			if relics.has(c):
				var id: String = relics[c]
				relics.erase(c)
				_dirty = true
				relic_found.emit(c, id)
		Tiles.GATE:
			if not gate_owned:
				gate_owned = true
				_dirty = true
				gate_claimed.emit()

func gate_center() -> Vector2i:
	return gate_cells[4]

func is_walkable(c: Vector2i) -> bool:
	return in_bounds(c) and Tiles.is_walkable(get_tile(c))

static func cell_to_world(c: Vector2i) -> Vector3:
	return Vector3(c.x + 0.5, 0.0, c.y + 0.5)

static func world_to_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x), floori(p.z))


# ---------- level ----------

func generate(seed_value: int = Config.LEVEL_SEED) -> void:
	decor_seed = seed_value
	_decor_noise = null
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	tiles.fill(Tiles.ROCK)
	cyclopean.clear()
	bridge_count = 0
	# Bedrock border, two tiles thick.
	for y in height:
		for x in width:
			if x < 2 or y < 2 or x >= width - 2 or y >= height - 2:
				tiles[y * width + x] = Tiles.BEDROCK
	var home := Vector2i(12, height / 2)
	# Bedrock outcrops and gold veins, kept away from the start.
	for i in 7:
		_blob(rng, Tiles.BEDROCK, home, 10, rng.randi_range(5, 12))
	for i in Config.GOLD_VEINS:
		_blob(rng, Tiles.GOLD, home, 7, rng.randi_range(6, 14))
	# Two guaranteed gold tiles close to home so the first dig pays off...
	_put(home + Vector2i(5, -1), Tiles.GOLD)
	_put(home + Vector2i(5, 0), Tiles.GOLD)
	# ...and two richer seams a short tunnel away, north and south-west.
	for d in [Vector2i(-1, -9), Vector2i(-7, 6)]:
		for y in 2:
			for x in 3:
				_put(home + d + Vector2i(x, y), Tiles.GOLD)
	# An underground lake in the middle of the map.
	for y in range(height / 2 - 8, height / 2 - 2):
		for x in range(28, 36):
			if Vector2(x - 31.5, (y - (height / 2 - 5)) * 1.3).length() < 4.2:
				_put(Vector2i(x, y), Tiles.WATER)
	if temple_level >= 2:
		_second_lake(rng, home)
	_place_relics(rng, home)
	_place_lost_bands(rng, home)
	_place_ruins(rng, home)
	_place_lair(rng, home)
	# Two seams of orichalcum, the gods' own metal: they never run out.
	for d in [Vector2i(6, -15), Vector2i(18, 13)]:
		for y in 2:
			for x in 2:
				var oc: Vector2i = home + d + Vector2i(x, y)
				if get_tile(oc) == Tiles.ROCK or get_tile(oc) == Tiles.GOLD:
					_put(oc, Tiles.ORICHALCUM)
	_build_gate_at(home + Vector2i(10, 8))
	_build_rival_at(Vector2i(width - 13, height / 2))
	var rival := rival_throne_cells[4]
	for x in range(rival.x - 12, rival.x - 3):
		_put(Vector2i(x, rival.y), Tiles.DIRT)
	_build_home_at(home)
	_finish_setup()

func _build_gate_at(gate: Vector2i) -> void:
	## The Pilgrim Gate: a 3x3 temple front buried in the rock.
	gate_owned = false
	gate_cells.clear()
	for y in range(-2, 3):
		for x in range(-2, 3):
			if get_tile(gate + Vector2i(x, y)) != Tiles.ROCK:
				_put(gate + Vector2i(x, y), Tiles.ROCK)
	for y in range(-1, 2):
		for x in range(-1, 2):
			_put(gate + Vector2i(x, y), Tiles.GATE)
			gate_cells.append(gate + Vector2i(x, y))

func _build_rival_at(rival: Vector2i) -> void:
	## The Tidecallers' temple: 7x7 floor and their 3x3 Throne, walled in rock.
	rival_throne_cells.clear()
	for y in range(-4, 5):
		for x in range(-4, 5):
			_put(rival + Vector2i(x, y), Tiles.ROCK)
	for y in range(-3, 4):
		for x in range(-3, 4):
			var c := rival + Vector2i(x, y)
			if absi(x) <= 1 and absi(y) <= 1:
				_put(c, Tiles.RIVAL_THRONE)
				rival_throne_cells.append(c)
			else:
				_put(c, Tiles.RIVAL_FLOOR)

func _build_home_at(home: Vector2i) -> void:
	## Starting temple: 7x7 claimed floor with the 3x3 Throne in the middle.
	throne_cells.clear()
	for y in range(-3, 4):
		for x in range(-3, 4):
			var c := home + Vector2i(x, y)
			if absi(x) <= 1 and absi(y) <= 1:
				_put(c, Tiles.THRONE)
				throne_cells.append(c)
			else:
				_put(c, Tiles.CLAIMED)

func _finish_setup() -> void:
	# Poseidon's temple is walled in his own fortified stone (v0.4.171, Hya): the rock ring
	# round it becomes his walls; tunnels and entrances already cut through it stay open.
	wall_owner.clear()
	if not rival_throne_cells.is_empty():
		var rv := rival_throne_cells[4]
		for y in range(-4, 5):
			for x in range(-4, 5):
				var rc := rv + Vector2i(x, y)
				if (absi(x) == 4 or absi(y) == 4) and in_bounds(rc) and tiles[rc.y * width + rc.x] == Tiles.ROCK:
					tiles[rc.y * width + rc.x] = Tiles.FORTIFIED
					wall_owner[rc] = Factions.POSEIDON
	revealed.fill(0)
	_reveal_area(gate_center(), 2)
	for c in rival_throne_cells:
		_reveal_area(c, 0)
	_rebuild_astar()
	marked.clear()
	reserved.clear()
	rooms.clear()
	room_counts.clear()
	for o in ground_olives:
		o.queue_free()
	ground_olives.clear()
	occupied.clear()
	bed_owner.clear()
	diggers.clear()
	dig_progress.clear()
	_dirty = true

func load_custom(d: Dictionary) -> void:
	## Builds a map made in the Map Builder (see MapFile). Size must already be set.
	decor_seed = absi(hash(str(d.get("name", "")))) % 100000 + 7
	_decor_noise = null
	tiles = PackedInt32Array(d["tiles"])
	cyclopean.clear()
	bridge_count = 0
	relics.clear()
	lost_bands.clear()
	ruins.clear()
	lairs.clear()
	lair = Vector2i(-1, -1)
	var relic_ids: Array = Config.RELICS.keys()
	var markers: Dictionary = d["markers"]
	var big := {}
	for c in markers:
		var k: String = markers[c]
		if k in ["Z", "P", "G"]:
			big[k] = c
			continue
		if k == "3" or k == "4":
			# A PvP start, played solo: an empty temple site to claim (v0.4.181).
			for y in range(-3, 4):
				for x in range(-3, 4):
					_put(c + Vector2i(x, y), Tiles.DIRT)
			continue
		for y in range(-1, 2):
			for x in range(-1, 2):
				_put(c + Vector2i(x, y), Tiles.DIRT)
				if k == "s" or k == "k":
					ruins[c + Vector2i(x, y)] = Rooms.SHRINE if k == "s" else Rooms.BARRACKS
		match k:
			"r":
				if not relic_ids.is_empty():
					relics[c] = relic_ids.pop_front()
			"h": lost_bands[c] = Follower.Kind.HOPLITE
			"a": lost_bands[c] = Follower.Kind.ARCHER
			"m": lairs.append(c)
	if not lairs.is_empty():
		lair = lairs[0]
	_build_gate_at(big["G"])
	var painted := PackedInt32Array(tiles)
	_build_rival_at(big["P"])
	# Dug floor painted on the rival temple's wall stays open: an entrance into it.
	for y in range(-4, 5):
		for x in range(-4, 5):
			var rc: Vector2i = big["P"] + Vector2i(x, y)
			if (absi(x) == 4 or absi(y) == 4) and in_bounds(rc) and painted[rc.y * width + rc.x] == Tiles.DIRT:
				_put(rc, Tiles.DIRT)
	_build_home_at(big["Z"])
	# The outer two tiles are always bedrock, whatever the map says.
	for y in height:
		for x in width:
			if x < 2 or y < 2 or x >= width - 2 or y >= height - 2:
				tiles[y * width + x] = Tiles.BEDROCK
	_finish_setup()

func _place_relics(rng: RandomNumberGenerator, home: Vector2i) -> void:
	## Small forgotten chambers in the rock, each holding one relic. Kept away from home,
	## the gate, the lake and Poseidon's side of the map.
	relics.clear()
	var ids: Array = Config.RELICS.keys()
	var placed: Array[Vector2i] = []
	for id in ids:
		for attempt in 200:
			var c := Vector2i(rng.randi_range(5, width - 24), rng.randi_range(5, height - 6))
			var d := c.distance_to(home)
			if d < 9 or d > 30 or c.distance_to(home + Vector2i(10, 8)) < 5:
				continue
			if placed.any(func(p): return p.distance_to(c) < 10):
				continue
			var ok := true
			for y in range(-2, 3):
				for x in range(-2, 3):
					var t := get_tile(c + Vector2i(x, y))
					if t == Tiles.WATER or (t == Tiles.BEDROCK and absi(x) <= 1 and absi(y) <= 1):
						ok = false
			if not ok:
				continue
			for y in range(-1, 2):
				for x in range(-1, 2):
					_put(c + Vector2i(x, y), Tiles.DIRT)
			relics[c] = id
			placed.append(c)
			break

func _place_lost_bands(rng: RandomNumberGenerator, home: Vector2i) -> void:
	## Pilgrims who lost their way, sheltering in buried chambers. Dig to them and they join you.
	lost_bands.clear()
	var kinds: Array = Config.LOST_BAND_KINDS
	for kind in kinds:
		for attempt in 300:
			var c := Vector2i(rng.randi_range(5, width - 24), rng.randi_range(5, height - 6))
			var d := c.distance_to(home)
			if d < 11 or d > 28 or c.distance_to(home + Vector2i(10, 8)) < 5:
				continue
			if relics.keys().any(func(p): return p.distance_to(c) < 8) or lost_bands.keys().any(func(p): return p.distance_to(c) < 10):
				continue
			var ok := true
			for y in range(-2, 3):
				for x in range(-2, 3):
					var t := get_tile(c + Vector2i(x, y))
					if t != Tiles.ROCK and t != Tiles.GOLD:
						ok = false
			if not ok:
				continue
			for y in range(-1, 2):
				for x in range(-1, 2):
					_put(c + Vector2i(x, y), Tiles.DIRT)
			lost_bands[c] = kind
			break

func _place_ruins(rng: RandomNumberGenerator, home: Vector2i) -> void:
	## Ancient rooms of an older faith, buried in 3x3 chambers. Claiming their floor
	## gives you the room for free (v0.4.113).
	ruins.clear()
	var placed: Array[Vector2i] = []
	for kind in Config.RUIN_ROOMS:
		for attempt in 400:
			var c := Vector2i(rng.randi_range(5, width - 24), rng.randi_range(5, height - 6))
			var d := c.distance_to(home)
			if d < 10 or d > 26 or c.distance_to(home + Vector2i(10, 8)) < 6:
				continue
			if relics.keys().any(func(p): return p.distance_to(c) < 6) or lost_bands.keys().any(func(p): return p.distance_to(c) < 7) \
					or placed.any(func(p): return p.distance_to(c) < 10):
				continue
			var ok := true
			for y in range(-2, 3):
				for x in range(-2, 3):
					var t := get_tile(c + Vector2i(x, y))
					if t != Tiles.ROCK and t != Tiles.GOLD:
						ok = false
			if not ok:
				continue
			for y in range(-1, 2):
				for x in range(-1, 2):
					_put(c + Vector2i(x, y), Tiles.DIRT)
					ruins[c + Vector2i(x, y)] = kind
			placed.append(c)
			break

func _place_lair(rng: RandomNumberGenerator, home: Vector2i) -> void:
	lair = Vector2i(-1, -1)
	lairs.clear()
	for n in (2 if temple_level >= 3 else 1):
		_place_one_lair(rng, home)
	if not lairs.is_empty():
		lair = lairs[0]

func _second_lake(rng: RandomNumberGenerator, home: Vector2i) -> void:
	## Later temples have a second, smaller underground lake (v0.4.136).
	for attempt in 300:
		var c := Vector2i(rng.randi_range(8, width - 24), rng.randi_range(6, height - 7))
		var d := c.distance_to(home)
		if d < 11 or d > 24 or c.distance_to(home + Vector2i(10, 8)) < 6:
			continue
		var ok := true
		for y in range(-4, 5):
			for x in range(-4, 5):
				if get_tile(c + Vector2i(x, y)) != Tiles.ROCK:
					ok = false
		if not ok:
			continue
		for y in range(-3, 4):
			for x in range(-3, 4):
				if Vector2(x, y * 1.3).length() < 2.8:
					_put(c + Vector2i(x, y), Tiles.WATER)
		return

func _place_one_lair(rng: RandomNumberGenerator, home: Vector2i) -> void:
	for attempt in 400:
		var c := Vector2i(rng.randi_range(5, width - 22), rng.randi_range(5, height - 6))
		var d := c.distance_to(home)
		if d < 14 or d > 28 or c.distance_to(home + Vector2i(10, 8)) < 7:
			continue
		if relics.keys().any(func(p): return p.distance_to(c) < 6) or lost_bands.keys().any(func(p): return p.distance_to(c) < 9) \
				or ruins.keys().any(func(p): return p.distance_to(c) < 7) or lairs.any(func(p): return p.distance_to(c) < 10):
			continue
		var ok := true
		for y in range(-2, 3):
			for x in range(-2, 3):
				var t := get_tile(c + Vector2i(x, y))
				if t != Tiles.ROCK and t != Tiles.GOLD:
					ok = false
		if not ok:
			continue
		for y in range(-1, 2):
			for x in range(-1, 2):
				_put(c + Vector2i(x, y), Tiles.DIRT)
		lairs.append(c)
		return

func _put(c: Vector2i, t: int) -> void:
	if in_bounds(c):
		tiles[c.y * width + c.x] = t

func _blob(rng: RandomNumberGenerator, t: int, avoid: Vector2i, min_dist: int, size: int) -> void:
	var c := Vector2i(rng.randi_range(4, width - 5), rng.randi_range(4, height - 5))
	for attempt in 20:
		if c.distance_to(avoid) >= min_dist:
			break
		c = Vector2i(rng.randi_range(4, width - 5), rng.randi_range(4, height - 5))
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
	for g in [tunnel_astar, breaker_astar, sea_astar]:
		g.region = Rect2i(0, 0, width, height)
		g.cell_size = Vector2.ONE
		g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		g.update()
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			_set_tunnel_point(c, get_tile(c))

func _set_tunnel_point(c: Vector2i, t: int) -> void:
	## Raiders walk open floor and dig through rock; fortified walls slow them a lot.
	if tunnel_astar.region.size == Vector2i.ZERO:
		return
	var solid := t == Tiles.BEDROCK or (t == Tiles.WATER and not Biomes.frozen()) or t == Tiles.ORICHALCUM
	tunnel_astar.set_point_solid(c, solid)
	breaker_astar.set_point_solid(c, solid)
	var w := 1.0
	if rooms.get(c, -1) == Rooms.DOOR:
		w = 25.0
	elif t == Tiles.ROCK or t == Tiles.GOLD:
		w = 4.0
	elif t == Tiles.FORTIFIED and wall_owner.has(c):
		w = 4.0   # the Tidecallers' own walls: they open them like rock
	elif t == Tiles.FORTIFIED:
		# Priced by how long it takes to break (v0.4.57): raiders look for a way round first.
		w = 4.0 * Config.ENEMY_FORTIFIED_DIG_TIME / Config.ENEMY_DIG_TIME
	tunnel_astar.set_point_weight_scale(c, w)
	sea_astar.set_point_solid(c, solid and (t != Tiles.WATER or Biomes.no_swim()))
	sea_astar.set_point_weight_scale(c, 0.6 if t == Tiles.WATER else w)
	if t == Tiles.FORTIFIED and rooms.get(c, -1) != Rooms.DOOR and not wall_owner.has(c):
		w = 4.0 * Config.BREAKER_FORTIFIED_TIME / Config.ENEMY_DIG_TIME
	breaker_astar.set_point_weight_scale(c, w)

func find_tunnel(from: Vector2i, to: Vector2i, breaker := false, swimmer := false) -> Array[Vector2i]:
	## A raider's route: open floor where possible, digging where not. Excludes the start.
	if not in_bounds(from) or not in_bounds(to):
		return []
	var ids := (sea_astar if swimmer else (breaker_astar if breaker else tunnel_astar)).get_id_path(from, to)
	var out: Array[Vector2i] = []
	for i in range(1, ids.size()):
		out.append(ids[i])
	return out

func rival_center() -> Vector2i:
	return rival_throne_cells[4]


# ---------- player orders ----------

func toggle_marks(rect: Rect2i, mark: bool) -> int:
	var changed := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			if not can_mark(c):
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

## Rock you can dig, or an unexplored open space, which looks like rock and must take a mark
## just the same, so marking can't be used to find hidden caves (Hya, v0.4.314).
func can_mark(c: Vector2i) -> bool:
	if not in_bounds(c):
		return false
	var t := get_tile(c)
	return Tiles.is_diggable(t) or (Config.FOG_OF_WAR and not Tiles.is_block(t) and not is_revealed(c))

## Whether a marked tile is real rock to dig. A mark on a hidden open space is dropped once it's seen.
func _dig_ok(n: Vector2i) -> bool:
	if Tiles.is_diggable(get_tile(n)):
		return true
	if is_revealed(n):
		marked.erase(n)
		_dirty = true
	return false

func set_mark(c: Vector2i, mark: bool) -> void:
	toggle_marks(Rect2i(c, Vector2i.ONE), mark)

func dig(c: Vector2i) -> int:
	## Turns a block into dirt floor. Returns the Offerings it yields.
	var t := get_tile(c)
	if not Tiles.is_diggable(t):
		return 0
	if t == Tiles.ORICHALCUM:
		return Config.ORICHALCUM_GOLD   # mined, never dug away; stays marked so Acolytes keep at it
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

func find_job(from: Vector2i, worker: Object, only := "") -> Dictionary:
	## Breadth-first search from the worker. Priority: dig > claim > fortify
	## (> carry creature, once there are prisons or conversion).
	## only = "dig", "claim" or "fortify" finds just that kind (a dropped Acolyte sticks to its task).
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	var claim_job := {}
	var fortify_job := {}
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		if only == "" and not siege_progress.is_empty() and is_owned(c):
			for d in DIRS:
				var w: Vector2i = c + d
				var crew_r: Array = repairers.get(w, [])
				if siege_progress.has(w) and crew_r.size() < Config.MAX_REPAIRERS and not crew_r.has(worker):
					crew_r.append(worker)
					repairers[w] = crew_r
					return {"type": "repair", "target": w, "stand": c}
		for d in DIRS:
			var n: Vector2i = c + d
			if marked.has(n) and (only == "" or only == "dig") and _dig_ok(n):
				var crew: Array = diggers.get(n, [])
				if crew.size() < Config.MAX_DIGGERS and not crew.has(worker):
					crew.append(worker)
					diggers[n] = crew
					return {"type": "dig", "target": n, "stand": c}
		if only == "dig":
			pass
		elif fortify_job.is_empty() and is_owned(c) and only != "claim":
			fortify_job = _fortify_job_at(c)
		if only == "dig" or only == "fortify":
			pass
		elif claim_job.is_empty() and get_tile(c) in [Tiles.DIRT, Tiles.RIVAL_FLOOR] and not reserved.has(c) and _touches_owned(c):
			claim_job = {"type": "claim", "target": c, "stand": c}
		elif claim_job.is_empty() and get_tile(c) == Tiles.GATE and not gate_owned and not reserved.has(c) and _touches_owned(c):
			claim_job = {"type": "claim", "target": c, "stand": c}
		for d in DIRS:
			var n: Vector2i = c + d
			if not seen.has(n) and is_walkable(n):
				seen[n] = true
				queue.append(n)
		if only == "claim" and not claim_job.is_empty():
			break   # nearest claim found; no need to search further
	# Claiming beats fortifying; fortifying is what idle Acolytes do.
	var job := claim_job if not claim_job.is_empty() else fortify_job
	if not job.is_empty():
		reserved[job["target"]] = worker
	return job

const DIAGONALS: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

func _fortifiable(w: Vector2i) -> bool:
	return get_tile(w) == Tiles.ROCK and not marked.has(w) and not reserved.has(w)

func _fortify_job_at(c: Vector2i) -> Dictionary:
	## A wall to fortify from owned floor tile c: rock beside it, or the rock corner where
	## two fortified walls meet diagonally across from it (so corners get finished too).
	for d in DIRS:
		var w: Vector2i = c + d
		if _fortifiable(w):
			return {"type": "fortify", "target": w, "stand": c}
	for dd in DIAGONALS:
		var w: Vector2i = c + dd
		if _fortifiable(w) and get_tile(c + Vector2i(dd.x, 0)) == Tiles.FORTIFIED and get_tile(c + Vector2i(0, dd.y)) == Tiles.FORTIFIED:
			return {"type": "fortify", "target": w, "stand": c}
	return {}

func find_job_near(center: Vector2i, worker: Object) -> Dictionary:
	## Jobs within 1 tile of center (where the player dropped an Acolyte), in the usual
	## order dig > claim > fortify. Empty if there's nothing to do there.
	var area: Array[Vector2i] = []
	for y in range(-1, 2):
		for x in range(-1, 2):
			area.append(center + Vector2i(x, y))
	for n in area:
		if marked.has(n) and _dig_ok(n):
			var crew: Array = diggers.get(n, [])
			if crew.size() < Config.MAX_DIGGERS and not crew.has(worker):
				for d in DIRS:
					if is_walkable(n + d):
						crew.append(worker)
						diggers[n] = crew
						return {"type": "dig", "target": n, "stand": n + d}
	for n in area:
		var t := get_tile(n)
		if ((t in [Tiles.DIRT, Tiles.RIVAL_FLOOR]) or (t == Tiles.GATE and not gate_owned)) and not reserved.has(n) and _touches_owned(n):
			reserved[n] = worker
			return {"type": "claim", "target": n, "stand": n}
	for n in area:
		if is_owned(n):
			var job := _fortify_job_at(n)
			if not job.is_empty() and Vector2(job["target"] - center).length() <= 1.5:
				reserved[job["target"]] = worker
				return job
	return {}

func release(c: Vector2i, worker: Object) -> void:
	if reserved.get(c) == worker:
		reserved.erase(c)
	if repairers.has(c):
		repairers[c].erase(worker)
		if repairers[c].is_empty():
			repairers.erase(c)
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
		Tiles.ORICHALCUM: needed = Config.ORICHALCUM_DIG_TIME
		Tiles.FORTIFIED: needed = Config.FORTIFIED_DIG_TIME
	var done: float = dig_progress.get(c, 0.0) + seconds
	if done < needed:
		dig_progress[c] = done
		return -1
	dig_progress.erase(c)
	return dig(c)

# ---------- rooms ----------

func can_place_room(c: Vector2i) -> bool:
	return get_tile(c) == Tiles.CLAIMED and not rooms.has(c)

func place_room(c: Vector2i, r: int) -> bool:
	if not can_place_room(c):
		return false
	rooms[c] = r
	_eff_dirty = true
	room_counts[r] = room_count(r) + 1
	_set_tunnel_point(c, get_tile(c))
	_dirty = true
	return true

func is_door(c: Vector2i) -> bool:
	return rooms.get(c, -1) == Rooms.DOOR

func sell_room(c: Vector2i) -> int:
	## Removes the room from this tile. Returns the room type, or -1 if there was none.
	if not rooms.has(c):
		return -1
	var r: int = rooms[c]
	rooms.erase(c)
	_eff_dirty = true
	room_counts[r] = room_count(r) - 1
	occupied.erase(c)
	_set_tunnel_point(c, get_tile(c))
	if bed_owner.has(c):
		var owner = bed_owner[c]
		bed_owner.erase(c)
		if is_instance_valid(owner):
			owner.bed = Vector2i(-1, -1)
	_dirty = true
	return r

func room_efficiency(c: Vector2i) -> float:
	## 0..1. Half from shape (how much of its bounding rectangle the room fills),
	## half from walls (how much of its edge is wall or Bronze Door; one opening is free).
	return room_eff_info(c)[0]

func room_eff_info(c: Vector2i) -> Array:
	if _eff_dirty:
		_compute_efficiency()
	return _eff.get(c, [0.5, 1, 1.0, 0.0])

func room_mult(c: Vector2i) -> float:
	## Work/rest/growth multiplier for a room tile: 0.75 (sprawling, open) to 1.25 (neat and walled).
	## An open rectangle in a big hall comes out at 1.0.
	return Config.ROOM_EFF_MIN + (Config.ROOM_EFF_MAX - Config.ROOM_EFF_MIN) * room_efficiency(c)

func preview_efficiency(cells: Array, r: int) -> Array:
	## What room r would score if built on these cells (only the ones it can go on).
	## Returns room_eff_info for the new room, or [] if none of the cells can take it.
	var added: Array[Vector2i] = []
	for c in cells:
		if can_place_room(c):
			rooms[c] = r
			added.append(c)
	if added.is_empty():
		return []
	_compute_efficiency()
	var info: Array = _eff.get(added[0], [])
	for c in added:
		rooms.erase(c)
	_eff_dirty = true
	return info

func _compute_efficiency() -> void:
	_eff_dirty = false
	_eff.clear()
	for start in rooms:
		var r: int = rooms[start]
		if _eff.has(start) or r == Rooms.DOOR or Rooms.is_trap(r):
			continue
		var blob: Array[Vector2i] = [start]
		var seen := {start: true}
		var i := 0
		while i < blob.size():
			for d in DIRS:
				var n: Vector2i = blob[i] + d
				if not seen.has(n) and rooms.get(n, -1) == r:
					seen[n] = true
					blob.append(n)
			i += 1
		var lo: Vector2i = start
		var hi: Vector2i = start
		var edges := 0
		var closed := 0
		for b in blob:
			lo = Vector2i(mini(lo.x, b.x), mini(lo.y, b.y))
			hi = Vector2i(maxi(hi.x, b.x), maxi(hi.y, b.y))
			for d in DIRS:
				var n: Vector2i = b + d
				if seen.has(n):
					continue
				edges += 1
				if not is_walkable(n) or is_door(n):
					closed += 1
		var shape := float(blob.size()) / float((hi.x - lo.x + 1) * (hi.y - lo.y + 1))
		var walls := minf(1.0, float(closed + 1) / float(maxi(edges, 1)))
		var e := 0.5 * shape + 0.5 * walls
		for b in blob:
			_eff[b] = [e, blob.size(), shape, walls]

func room_at(c: Vector2i) -> int:
	return rooms.get(c, -1)

func room_count(r: int) -> int:
	if r == Rooms.BRIDGE:
		return bridge_count
	return room_counts.get(r, 0)

var bridge_count := 0

func can_bridge(c: Vector2i) -> bool:
	## Water next to your own floor (or another bridge) can be bridged (v0.4.121).
	if get_tile(c) != Tiles.WATER:
		return false
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if is_owned(c + d):
			return true
	return false

func build_bridge(c: Vector2i) -> bool:
	if not can_bridge(c):
		return false
	set_tile(c, Tiles.BRIDGE)
	return true

func room_cells(r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in rooms:
		if rooms[c] == r:
			out.append(c)
	return out

func nearest_room_cell(r: int, from: Vector2i, free_only := false) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := INF
	for c in room_cells(r):
		if free_only and occupied.has(c):
			continue
		var d := Vector2(c - from).length_squared()
		if d < best_d:
			best_d = d
			best = c
	return best

func claim_spot(r: int, from: Vector2i, unit: Object) -> Vector2i:
	## Finds the nearest free tile of a room and reserves it for the unit.
	var c := nearest_room_cell(r, from, true)
	if c.x >= 0:
		occupied[c] = unit
	return c

func release_spot(c: Vector2i, unit: Object) -> void:
	if occupied.get(c) == unit:
		occupied.erase(c)

# ---------- olives ----------

func spawn_olive(at: Vector3, grove := Vector2i(-1, -1), golden := false) -> Olive:
	var o := Olive.new()
	o.golden = golden
	o.grove_cell = grove
	o.position = at
	add_child(o)
	ground_olives.append(o)
	return o

func remove_olive(o: Olive) -> void:
	ground_olives.erase(o)
	o.queue_free()

func olives_from(grove: Vector2i) -> int:
	var n := 0
	for o in ground_olives:
		if o.grove_cell == grove:
			n += 1
	return n

func reserve_nearest_olive(from: Vector2i, unit: Object) -> Olive:
	## Nearest olive on the floor that nobody else is going for.
	var best: Olive = null
	var best_d := INF
	for o in ground_olives:
		if o.reserved_by != null and is_instance_valid(o.reserved_by):
			continue
		var d := Vector2(o.cell() - from).length_squared()
		if d < best_d and is_walkable(o.cell()):
			best_d = d
			best = o
	if best:
		best.reserved_by = unit
	return best

func assign_bed(unit: Object) -> Vector2i:
	for c in room_cells(Rooms.DORMITORY):
		if not bed_owner.has(c):
			bed_owner[c] = unit
			return c
	return Vector2i(-1, -1)

func free_bed(unit: Object) -> void:
	for c in bed_owner.keys():
		if bed_owner[c] == unit:
			bed_owner.erase(c)

func free_beds() -> int:
	return room_count(Rooms.DORMITORY) - bed_owner.size()

func random_owned_near(from: Vector2i, radius: int, rng: RandomNumberGenerator) -> Vector2i:
	for i in 12:
		var c := from + Vector2i(rng.randi_range(-radius, radius), rng.randi_range(-radius, radius))
		if is_owned(c):
			return c
	return Vector2i(-1, -1)

func nearest_storage_cell(from: Vector2i) -> Vector2i:
	## Gold goes to the nearest Treasury, or to the Throne if there is none.
	var t := nearest_room_cell(Rooms.TREASURY, from)
	return t if t.x >= 0 else nearest_throne_cell(from)

func set_treasury_fill(f: float) -> void:
	if not is_equal_approx(f, treasury_fill):
		treasury_fill = f
		_dirty = true

func nearest_throne_cell(from: Vector2i) -> Vector2i:
	var best := throne_cells[0]
	for c in throne_cells:
		if c.distance_squared_to(from) < best.distance_squared_to(from):
			best = c
	return best

func _touches_owned(c: Vector2i) -> bool:
	for d in DIRS:
		if is_owned(c + d):
			return true
	return false


# ---------- drawing ----------

func set_preview(cells: Array[Vector2i]) -> void:
	var mm := _preview_layer.multimesh
	mm.instance_count = cells.size()
	for i in cells.size():
		var c := cells[i]
		var y := Config.WALL_HEIGHT if _drawn_block(c) else 0.0   # hidden spaces look like rock here too (v0.4.315)
		mm.set_instance_transform(i, Transform3D(Basis(), cell_to_world(c) + Vector3(0, y, 0)))

var puppet := false   # LAN watch: the host's map is copied in, nothing grows here (v0.4.205)

func _process(delta: float) -> void:
	if puppet:
		if _dirty:
			_dirty = false
			_redraw()
		return
	_grove_timer += delta
	if _grove_timer >= Config.GROVE_GROW_TIME / (1.5 if Blessings.has("groves") else 1.0):
		_grove_timer = 0.0
		# Each tree drops an olive at its foot, up to a few per tree.
		for c in room_cells(Rooms.GROVE):
			_grove_acc[c] = _grove_acc.get(c, 0.0) + room_mult(c)
			if _grove_acc[c] < 1.0:
				continue
			_grove_acc[c] -= 1.0
			if olives_from(c) < Config.GROVE_MAX_OLIVES:
				var jitter := Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35))
				spawn_olive(cell_to_world(c) + jitter, c, randf() < Config.AMBROSIA_CHANCE)
	if _dirty:
		_dirty = false
		_redraw()
	_draw_bars()

func masonry_spot(from: Vector2i, by: Object) -> Array:
	## The nearest plain fortified wall beside your floor, and a free tile to work it from.
	var best: Array = []
	var best_d := INF
	for y in range(maxi(0, from.y - 14), mini(height, from.y + 15)):
		for x in range(maxi(0, from.x - 14), mini(width, from.x + 15)):
			var w := Vector2i(x, y)
			if tiles[y * width + x] != Tiles.FORTIFIED or cyclopean.has(w) or reserved.has(w) or wall_owner.has(w):
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var st: Vector2i = w + d
				if is_owned(st) and is_walkable(st) and not occupied.has(st):
					var dd := Vector2(st - from).length()
					if dd < best_d:
						best_d = dd
						best = [st, w]
					break
	if not best.is_empty():
		reserved[best[1]] = by
	return best

func tend_grove(c: Vector2i, work: float) -> void:
	## A Centaur tending this tree makes it drop olives faster (v0.4.119).
	_grove_acc[c] = _grove_acc.get(c, 0.0) + work * Config.CENTAUR_TEND / Config.GROVE_GROW_TIME

func _draw_bars() -> void:
	if _bar_layers.is_empty():
		return
	var sets := {"dig": {}, "siege": {}}
	var now := Engine.get_process_frames()
	for c in siege_progress.keys():
		var sp: Vector2 = siege_progress[c]
		if now - int(sp.y) > 3 or get_tile(c) != Tiles.FORTIFIED:
			repair.erase(c)
			siege_progress.erase(c)   # nobody's hammering it any more
		else:
			sets["siege"][c] = sp.x
	for c in dig_progress:
		sets["dig"][c] = _dig_fraction(c)
		_set_crack(c, sets["dig"][c])
	for k in sets:
		var mm: MultiMesh = _bar_layers[k].multimesh
		var d: Dictionary = sets[k]
		mm.instance_count = d.size()
		var i := 0
		for c in d:
			var f: float = maxf(0.02, d[c])
			var pos := cell_to_world(c) + Vector3(-0.5 + f * 0.5, Config.WALL_HEIGHT + 0.06, 0)
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(f, 1, 1)), pos))
			i += 1

func _decor_at(c: Vector2i, bedrock: bool) -> Array:
	## Surface features in clusters (v0.4.189). Not next to open ground, so tunnel walls stay clear.
	if _decor_noise == null:
		_decor_noise = FastNoiseLite.new()
		_decor_noise.seed = decor_seed
		_decor_noise.frequency = 0.09
	if not bedrock:
		for d in _FACES:
			var n := c + d
			if in_bounds(n) and not Tiles.is_block(get_tile(n)) and is_revealed(n):
				return []
	return SurfaceDecor.pick(decor_seed, c, bedrock, _decor_noise)

func _redraw() -> void:
	update_reveal()
	var per_key := {}
	var shade := {}   # layer key -> Array of Color: block shading masks, one per instance
	_block_slot.clear()
	for key in _layers:
		per_key[key] = []
	for y in height:
		for x in width:
			var t := tiles[y * width + x]
			var c := Vector2i(x, y)
			var key: String = Tiles.INFO[t]["name"]
			if t == Tiles.CLAIMED and rooms.has(c):
				key = Rooms.INFO[rooms[c]]["art"]
			elif t == Tiles.BRIDGE and _bridge_art and _bridge_runs_east_west(c):
				key = "bridge@r"   # an east-west bridge: planks turned to run across it
			elif t == Tiles.THRONE and _layers.has(key + "@0") and throne_cells.has(c):
				key = key + "@%d" % throne_cells.find(c)   # one 96x96 picture across the 3x3 Throne
			elif t == Tiles.RIVAL_THRONE and _layers.has(key + "@0") and rival_throne_cells.has(c):
				key = key + "@%d" % rival_throne_cells.find(c)   # Poseidon's 96x96 throne art (v0.4.167)
			elif t == Tiles.GATE and _layers.has(key + "@0") and gate_cells.has(c):
				key = key + "@%d" % gate_cells.find(c)   # and across the 3x3 Pilgrim Gate (v0.4.162)
				if key.ends_with("@4"):
					continue   # the middle is the arrival pit, built by main.gd (v0.4.163)
			elif Config.FOG_OF_WAR and revealed[y * width + x] == 0 and not Tiles.is_block(t):
				key = "unknown"
			if Config.SURFACE_DECOR and (t == Tiles.ROCK or t == Tiles.BEDROCK or key == "unknown"):
				var dec := _decor_at(c, t == Tiles.BEDROCK)
				if not dec.is_empty():
					per_key["decor_" + dec[0]].append(Transform3D(dec[1].basis, cell_to_world(c) + dec[1].origin))
			var vk := _variant_key(key, x, y)
			if t == Tiles.FORTIFIED and _wall_tops:
				vk = _wall_layer(vk, WallTiles.mask_at(self, c), wall_owner.get(c, 0))
			elif t == Tiles.CLAIMED and rooms.get(c, -1) == Rooms.DOOR and TileArt.has(key) and _passage_runs_east_west(c):
				vk = _turned_layer(key)   # the threshold runs across the passage (v0.4.219)
			elif t == Tiles.CLAIMED and rooms.has(c) and RugTiles.available(key):
				vk = _rug_layer(key, RugTiles.mask_at(self, c))   # rugs follow the room's outline (v0.4.169)
			elif t == Tiles.CLAIMED and not rooms.has(c) and key == "claimed":
				var em := _room_edge_mask(c)
				if em != 0:
					vk = _edged_claimed_layer(em)   # a dark lip where the floor meets a room (v0.4.170)
			if not per_key.has(vk):
				per_key[vk] = []
			per_key[vk].append(Vector3(x + 0.5, 0, y + 0.5))
			if Tiles.is_block(t) or key == "unknown":
				if not shade.has(vk):
					shade[vk] = []
				var bs := block_shade(c)
				bs.a = _dig_fraction(c)
				shade[vk].append(bs)
				_block_slot[c] = [vk, shade[vk].size() - 1]
	# Furniture on room tiles.
	for c in rooms:
		var r: int = rooms[c]
		var parts: Array = _prop_keys.get(r, [])
		for i in parts.size():
			var off = _prop_offsets[r][i]
			if off is Transform3D:   # a part of Hya's model (v0.4.185)
				per_key[parts[i]].append(Transform3D(off.basis, cell_to_world(c) + off.origin))
			else:
				per_key[parts[i]].append(cell_to_world(c) + off)
		if r == Rooms.TREASURY and treasury_fill > 0.01:
			per_key["gold_pile"].append(Transform3D(Basis().scaled(Vector3(1, treasury_fill, 1)), cell_to_world(c)))
	# A bronze-banded course on Cyclopean walls (v0.4.140).
	for c in cyclopean:
		per_key["cyclopean_band"].append(cell_to_world(c) + Vector3(0, Config.WALL_HEIGHT + 0.02, 0))
	# Bridges: plank seams when there is no bridge art, and posts and rails along the water (v0.4.157).
	var posts := {}
	for y in height:
		for x in width:
			if tiles[y * width + x] != Tiles.BRIDGE:
				continue
			var bc := Vector2i(x, y)
			if not _bridge_art:
				for dz in [-0.25, 0.0, 0.25]:
					per_key["bridge_seam"].append(cell_to_world(bc) + Vector3(0, 0.01, dz))
			for d in _FACES:
				if get_tile(bc + d) != Tiles.WATER:
					continue
				var edge := cell_to_world(bc) + Vector3(d.x, 0, d.y) * 0.46
				var basis := Basis() if d.y != 0 else Basis(Vector3.UP, PI / 2)
				per_key["bridge_rail"].append(Transform3D(basis, edge + Vector3(0, 0.32, 0)))
				per_key["bridge_beam"].append(Transform3D(basis, cell_to_world(bc) + Vector3(d.x, 0, d.y) * 0.49 + Vector3(0, -0.07, 0)))
				var along := Vector3(absi(d.y), 0, absi(d.x)) * 0.46
				for p in [edge - along, edge + along]:
					posts[Vector3i(roundi(p.x * 100), 0, roundi(p.z * 100))] = p
	for p in posts.values():
		per_key["bridge_post"].append(p + Vector3(0, 0.2, 0))
	# Broken columns mark ancient ruins you have seen but not yet claimed.
	for c in ruins:
		if is_revealed(c) and (c.x + c.y) % 2 == 0:
			per_key["ruin_column"].append(cell_to_world(c) + Vector3(0.22, 0, -0.18))
	# Relics glow on their pedestals once you have seen them.
	for c in relics:
		if is_revealed(c):
			per_key["relic_base"].append(cell_to_world(c))
			per_key["relic_glow"].append(cell_to_world(c) + Vector3(0, 0.85, 0))
	# Torches on fortified walls, every few tiles, facing your floor.
	torch_spots.clear()
	# Rooms that glow (v0.4.368): the Forge's fires, the Shrine's holy light, the Statue's gleam.
	# One spot every few tiles; main moves a few real lights to the ones nearest the camera.
	room_glows.clear()
	for rc in rooms:
		var rr: int = rooms[rc]
		if ROOM_GLOW.has(rr) and (rc.x + rc.y * 3) % 5 == 0:
			room_glows.append([cell_to_world(rc) + Vector3(0, 0.9, 0), ROOM_GLOW[rr]])
	for y in height:
		for x in width:
			if tiles[y * width + x] != Tiles.FORTIFIED or (x + y * 2) % 3 != 0:
				continue
			for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
				var n: Vector2i = Vector2i(x, y) + d
				if Tiles.is_owned_floor(get_tile(n)):
					var at := cell_to_world(Vector2i(x, y)) + Vector3(d.x, 0, d.y) * 0.53 + Vector3(0, Config.WALL_HEIGHT * 0.62, 0)
					per_key["torch"].append(at)
					per_key["torch_flame"].append(at + Vector3(0, 0.2, 0))
					torch_spots.append(at + Vector3(d.x, 0, d.y) * 0.45)
					break
	for key in _layers:
		var mm: MultiMesh = _layers[key].multimesh
		var list: Array = per_key.get(key, [])
		mm.instance_count = list.size()
		var masks: Array = shade.get(key, [])
		for i in list.size():
			var item = list[i]
			mm.set_instance_transform(i, item if item is Transform3D else Transform3D(Basis(), item))
			if i < masks.size():
				mm.set_instance_custom_data(i, masks[i])
	var mm2 := _mark_layer.multimesh
	mm2.instance_count = marked.size()
	var j := 0
	for c in marked:
		mm2.set_instance_transform(j, Transform3D(Basis(), cell_to_world(c) + Vector3(0, Config.WALL_HEIGHT * 0.5, 0)))
		j += 1

func _add_variants(key: String, block: bool, color: Color, y: float) -> void:
	var n := TileArt.variant_count(key, block)
	_variants[key] = n
	for v in range(2, n + 1):
		var mesh: Mesh = TileArt.block_mesh(key, color, Config.WALL_HEIGHT, v) if block else TileArt.floor_mesh(key, color, y, v)
		_layers[key + "#%d" % v] = _make_layer(mesh)

const IVY_FOR_VARIANT := [0, 1, 0, 1, 2, 3, 2, 1, 0, 3]   # wall-side look -> ivy on its top

var _bridge_art := false

func _bridge_runs_east_west(c: Vector2i) -> bool:
	## Which way a bridge tile runs, from where it connects: more links east-west than
	## north-south. A T keeps its main line; a corner follows the bridge (not the shore).
	var link := func(n: Vector2i) -> int:
		var nt := get_tile(n)
		return 2 if nt == Tiles.BRIDGE else (1 if Tiles.is_walkable(nt) else 0)
	var ew: int = link.call(c + Vector2i(1, 0)) + link.call(c + Vector2i(-1, 0))
	var ns: int = link.call(c + Vector2i(0, 1)) + link.call(c + Vector2i(0, -1))
	return ew > ns

func drawn_block(c: Vector2i) -> bool:
	return _drawn_block(c)

func _drawn_block(c: Vector2i) -> bool:
	## Whether a block is drawn on this tile (unexplored floor is drawn as rock too).
	if not in_bounds(c):
		return true
	var t := get_tile(c)
	return Tiles.is_block(t) or (Config.FOG_OF_WAR and not Tiles.is_block(t) and revealed[c.y * width + c.x] == 0)

const _ORE := [Tiles.GOLD, Tiles.ORICHALCUM]
const _FACES: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]   # N E S W

func _dig_fraction(c: Vector2i) -> float:
	if not dig_progress.has(c):
		return 0.0
	var needed := Config.DIG_TIME
	match get_tile(c):
		Tiles.GOLD: needed = Config.GOLD_DIG_TIME
		Tiles.ORICHALCUM: needed = Config.ORICHALCUM_DIG_TIME
		Tiles.FORTIFIED: needed = Config.FORTIFIED_DIG_TIME
	return clampf(dig_progress[c] / needed, 0.0, 1.0)

## Cracks on a block being dug (v0.4.371): its instance's custom alpha in the block shader.
func _set_crack(c: Vector2i, f: float) -> void:
	var slot: Array = _block_slot.get(c, [])
	if slot.is_empty() or not _layers.has(slot[0]):
		return
	var mm: MultiMesh = _layers[slot[0]].multimesh
	if slot[1] >= mm.instance_count:
		return
	var cd := mm.get_instance_custom_data(slot[1])
	if absf(cd.a - f) > 0.02:
		cd.a = f
		mm.set_instance_custom_data(slot[1], cd)

func block_shade(c: Vector2i) -> Color:
	## Shading masks for one block (shaders/block.gdshader): r = top edges touching ore,
	## g = wall-face edges at an outer or inner corner.
	var t := get_tile(c)
	var top := 0
	var side := 0
	for i in 4:
		var d: Vector2i = _FACES[i]
		var n := c + d
		if t == Tiles.ROCK and get_tile(n) in _ORE:
			top |= 1 << i
		if _drawn_block(n):
			continue   # this face is hidden
		# The face's uv.x = 0 side points along -r, with r = (-n) x up, as in TileArt.block_mesh.
		var r3 := Vector3(-d.x, 0, -d.y).cross(Vector3.UP)
		var r := Vector2i(roundi(r3.x), roundi(r3.z))
		for k in 2:
			var along: Vector2i = -r if k == 0 else r
			var beside := c + along
			# Outer corner: the wall stops here. Inner corner: another wall juts out in front.
			if not _drawn_block(beside) or _drawn_block(beside + d):
				side |= 1 << (i * 2 + k)
	var hidden := 1 if Config.FOG_OF_WAR and not is_revealed(c) else 0
	return Color(top, side, hidden, 0)

func _wall_layer(vk: String, mask: int, owner := 0) -> String:
	## Fortified walls: one layer per (neighbour mask, look, side). The top joins its neighbours
	## (WallTiles); the side keeps the look's PNG so ivy on top matches ivy down the face.
	## Each side's walls wear its own art, or Zeus's recoloured (Factions, v0.4.171).
	var v := 1
	if "#" in vk:
		v = int(vk.get_slice("#", 1))
	var god := Factions.wall_god(owner)
	if owner != 0:
		v = 1   # other sides have one look for now
	var k := "fwall_%d_%d_o%d" % [mask, v, owner]
	if not _layers.has(k):
		var info: Dictionary = Tiles.INFO[Tiles.FORTIFIED]
		var tint := Factions.tint(owner)
		var tex := WallTiles.texture(mask, IVY_FOR_VARIANT[v] if owner == 0 else 0, god, tint)
		var key := "fortified" if god == "zeus" or god == "" else god + "_wall"
		var side: Texture2D = null
		if god == "":
			var sp := TileArt.path("fortified_side")
			if sp != "":
				var si: Image = (load(sp) as Texture2D).get_image()
				if si.is_compressed():
					si.decompress()
				side = ImageTexture.create_from_image(Factions.recolour(si, tint))
		_layers[k] = _make_layer(TileArt.block_mesh(key, info["color"], Config.WALL_HEIGHT, v, tex, side, Config.WALL_INSET))
	return k

func _room_edge_mask(c: Vector2i) -> int:
	## Sides (N1 E2 S4 W8) and corners (NE16 SE32 SW64 NW128) of a claimed tile that touch a room.
	var m := 0
	for d in [[Vector2i(0, -1), 1], [Vector2i(1, 0), 2], [Vector2i(0, 1), 4], [Vector2i(-1, 0), 8],
			[Vector2i(1, -1), 16], [Vector2i(1, 1), 32], [Vector2i(-1, 1), 64], [Vector2i(-1, -1), 128]]:
		if rooms.has(c + d[0]) and get_tile(c + d[0]) == Tiles.CLAIMED:
			m |= d[1]
	return m

static var _claimed_img: Image

func _edged_claimed_layer(mask: int) -> String:
	## Hya (v0.4.170): claimed floor darkens in a 2 px lip along any side that meets a room,
	## so rugs and room floors don't start abruptly.
	var k := "claimed@edge%d" % mask
	if _layers.has(k):
		return k
	if _claimed_img == null:
		var p := TileArt.path("claimed")
		if p == "":
			return "claimed"
		_claimed_img = (load(p) as Texture2D).get_image()
		if _claimed_img.is_compressed():
			_claimed_img.decompress()
		_claimed_img.convert(Image.FORMAT_RGBA8)
	var img: Image = _claimed_img.duplicate()
	var w := img.get_width()
	var dark := [0.62, 0.8]   # outer row, next row
	for x in w:
		for y in w:
			var k2 := 1.0
			for i in 2:
				if (mask & 1 and y == i) or (mask & 4 and y == w - 1 - i) or (mask & 8 and x == i) or (mask & 2 and x == w - 1 - i):
					k2 = minf(k2, dark[i])
			# corner touches only: a small dark notch
			for cn in [[16, w - 1 - x, y], [32, w - 1 - x, w - 1 - y], [64, x, w - 1 - y], [128, x, y]]:
				if mask & cn[0] and cn[1] < 2 and cn[2] < 2:
					k2 = minf(k2, dark[maxi(cn[1], cn[2])])
			if k2 < 1.0:
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(c.r * k2, c.g * k2, c.b * k2, c.a))
	var mesh := TileArt.floor_mesh("claimed", Color.WHITE, 0.0)
	var m: StandardMaterial3D = mesh.surface_get_material(0)
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.albedo_color = Color.WHITE
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_layers[k] = _make_layer(mesh)
	return k

## A floor picture turned a quarter, for tiles that face along a passage (doorways).
func _turned_layer(art: String) -> String:
	var k := art + "@r"
	if not _layers.has(k):
		var img: Image = (load(TileArt.path(art)) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.rotate_90(CLOCKWISE)
		var mesh := TileArt.floor_mesh(art, Color.WHITE, 0.0)
		var m: StandardMaterial3D = mesh.surface_get_material(0)
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.albedo_color = Color.WHITE
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		_layers[k] = _make_layer(mesh)
	return k

## True when you walk through this tile east-west (open ground east and west, walls north and south).
func _passage_runs_east_west(c: Vector2i) -> bool:
	var open := func(n: Vector2i) -> int:
		return 1 if Tiles.is_walkable(get_tile(n)) else 0
	var ew: int = open.call(c + Vector2i(1, 0)) + open.call(c + Vector2i(-1, 0))
	var ns: int = open.call(c + Vector2i(0, 1)) + open.call(c + Vector2i(0, -1))
	return ew > ns

func _rug_layer(art: String, mask: int) -> String:
	var k := "%s@rug%d" % [art, mask]
	if not _layers.has(k):
		var mesh := TileArt.floor_mesh(art, Color.WHITE, 0.0)
		var m: StandardMaterial3D = mesh.surface_get_material(0)
		m.albedo_texture = RugTiles.texture(art, mask)
		m.albedo_color = Color.WHITE
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		_layers[k] = _make_layer(mesh)
	return k

func _variant_key(key: String, x: int, y: int) -> String:
	## Picks a look for this tile, the same one every time. The base PNG gets
	## TILE_BASE_WEIGHT shares (default 1) and every variant gets one.
	var n: int = _variants.get(key, 1)
	if n <= 1:
		return key
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	h = h ^ (h >> 16)
	var base_w: int = Config.TILE_BASE_WEIGHT.get(key, 1)
	var r := h % (base_w + n - 1)
	return key if r < base_w else key + "#%d" % (r - base_w + 2)

func _build_big_floor(t: int) -> void:
	## A 3x3 floor (the Throne, the Pilgrim Gate) can be drawn as one 96x96 picture: it is cut into nine
	## 32x32 layers, <name>@0 to @8, row by row from the north-west corner.
	var info: Dictionary = Tiles.INFO[t]
	var p := TileArt.path(info["name"])
	if p == "":
		return
	var img: Image = (load(p) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	if img.get_width() < 96 or img.get_height() < 96:
		return
	var cell := img.get_width() / 3
	for i in 9:
		var part := img.get_region(Rect2i((i % 3) * cell, (i / 3) * cell, cell, cell))
		var mesh := TileArt.floor_mesh(info["name"], info["color"], 0.0)
		var m: StandardMaterial3D = mesh.surface_get_material(0)
		m.albedo_texture = ImageTexture.create_from_image(part)
		m.albedo_color = Color.WHITE
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		if t == Tiles.GATE:
			m.normal_enabled = true   # raised slabs, sunken grout (v0.4.163)
			m.normal_texture = TileArt.normal_map(part)
		_layers[info["name"] + "@%d" % i] = _make_layer(mesh)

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
		_add_variants(name_key, info["block"], info["color"], -0.12 if t == Tiles.WATER else 0.0)
	# Unexplored floor is drawn as plain rock, hiding what is really there. All unexplored
	# blocks are darkened by the block shader (v0.4.155), so no separate art is needed.
	var unk_key := "unknown" if TileArt.has("unknown_top") else "rock"
	_layers["unknown"] = _make_layer(TileArt.block_mesh(unk_key, Tiles.INFO[Tiles.ROCK]["color"], Config.WALL_HEIGHT))
	_build_big_floor(Tiles.THRONE)
	_build_big_floor(Tiles.GATE)
	_build_big_floor(Tiles.RIVAL_THRONE)
	for r in Rooms.INFO:
		var info: Dictionary = Rooms.INFO[r]
		_layers[info["art"]] = _make_layer(TileArt.floor_mesh(info["art"], info["color"], 0.0))
		_add_variants(info["art"], false, info["color"], 0.0)
		var keys := []
		var offsets := []
		var parts := Rooms.model_props(r)
		if parts.is_empty():
			parts = Rooms.props(r)
		for i in parts.size():
			var k := "prop_%d_%d" % [r, i]
			_layers[k] = _make_layer(parts[i][0])
			keys.append(k)
			offsets.append(parts[i][1])
		_prop_keys[r] = keys
		_prop_offsets[r] = offsets
	for kind in SurfaceDecor.KINDS:
		_layers["decor_" + kind] = _make_layer(SurfaceDecor.mesh(kind), false)
	var pile := BoxMesh.new()
	pile.size = Vector3(0.7, 0.5, 0.7)
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(1.0, 0.8, 0.25)
	pm.metallic = 0.7
	pm.roughness = 0.35
	pile.material = pm
	# Pile mesh sits on the floor: shift it up so scaling grows it from the ground.
	var pile_mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.create_from(pile, 0)
	var arrays := st.commit_to_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i].y += 0.25
	arrays[Mesh.ARRAY_VERTEX] = verts
	pile_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	pile_mesh.surface_set_material(0, pm)
	var own_pile := Models.merged("gold_pile")   # Hya's Treasury gold model (v0.4.229)
	_layers["gold_pile"] = _make_layer(own_pile if own_pile else pile_mesh)
	var bracket := BoxMesh.new()
	bracket.size = Vector3(0.1, 0.3, 0.1)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.35, 0.25, 0.15)
	bracket.material = TileArt.grit(bm)
	_layers["torch"] = _make_layer(bracket)
	var flame := SphereMesh.new()
	flame.radius = 0.11
	flame.height = 0.28
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(1.0, 0.65, 0.2)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.5, 0.1)
	flame.material = fm
	_layers["torch_flame"] = _make_layer(flame)
	var pedestal := CylinderMesh.new()
	pedestal.top_radius = 0.22
	pedestal.bottom_radius = 0.3
	pedestal.height = 0.6
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.85, 0.82, 0.74)
	pedestal.material = TileArt.grit(stone, true)
	var ped_mesh := ArrayMesh.new()
	var pst := SurfaceTool.new()
	pst.create_from(pedestal, 0)
	var parr := pst.commit_to_arrays()
	var pv: PackedVector3Array = parr[Mesh.ARRAY_VERTEX]
	for i in pv.size():
		pv[i].y += 0.3
	parr[Mesh.ARRAY_VERTEX] = pv
	ped_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parr)
	ped_mesh.surface_set_material(0, stone)
	_layers["relic_base"] = _make_layer(ped_mesh)
	var orb := SphereMesh.new()
	orb.radius = 0.2
	orb.height = 0.4
	var om := StandardMaterial3D.new()
	om.albedo_color = Color(1.0, 0.85, 0.35)
	om.emission_enabled = true
	om.emission = Color(1.0, 0.75, 0.2)
	om.emission_energy_multiplier = 2.0
	orb.material = om
	_layers["relic_glow"] = _make_layer(orb)
	var col := CylinderMesh.new()
	col.top_radius = 0.1
	col.bottom_radius = 0.13
	col.height = 0.55
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color(0.78, 0.75, 0.66)
	col.material = TileArt.grit(cm, true)
	var col_mesh := ArrayMesh.new()
	var cst := SurfaceTool.new()
	cst.create_from(col, 0)
	var carr := cst.commit_to_arrays()
	var cv: PackedVector3Array = carr[Mesh.ARRAY_VERTEX]
	for i in cv.size():
		cv[i].y += 0.275
	carr[Mesh.ARRAY_VERTEX] = cv
	col_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, carr)
	col_mesh.surface_set_material(0, cm)
	_layers["ruin_column"] = _make_layer(col_mesh)
	var seam := BoxMesh.new()
	seam.size = Vector3(1.0, 0.02, 0.035)
	var sm2 := StandardMaterial3D.new()
	sm2.albedo_color = Color(0.25, 0.17, 0.1)
	seam.material = sm2
	_layers["bridge_seam"] = _make_layer(seam)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.19, 0.11)
	wood.roughness = 0.95
	if TileArt.has("bridge"):
		# Posts and rails wear the bridge planks, at the same pixel size as the tiles.
		wood.albedo_color = Color.WHITE
		wood.albedo_texture = load(TileArt.path("bridge"))
		wood.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		wood.uv1_triplanar = true
		wood.uv1_world_triplanar = true
		wood.uv1_scale = Vector3.ONE
	var post := BoxMesh.new()
	post.size = Vector3(0.09, 0.4, 0.09)
	post.material = wood
	_layers["bridge_post"] = _make_layer(post)
	var rail := BoxMesh.new()
	rail.size = Vector3(0.96, 0.05, 0.05)
	rail.material = wood
	_layers["bridge_rail"] = _make_layer(rail)
	var beam := BoxMesh.new()   # the side of the deck, down to the water, so there's no dark gap under it
	beam.size = Vector3(1.0, 0.16, 0.04)
	beam.material = wood
	_layers["bridge_beam"] = _make_layer(beam)
	# Bridge art runs its planks left to right; east-west bridges use it turned a quarter.
	_bridge_art = TileArt.has("bridge")
	if _bridge_art:
		var bimg: Image = (load(TileArt.path("bridge")) as Texture2D).get_image()
		if bimg.is_compressed():
			bimg.decompress()
		bimg.rotate_90(CLOCKWISE)
		var bmesh := TileArt.floor_mesh("bridge", Tiles.INFO[Tiles.BRIDGE]["color"], 0.0)
		var bmat: StandardMaterial3D = bmesh.surface_get_material(0)
		bmat.albedo_texture = ImageTexture.create_from_image(bimg)
		_layers["bridge@r"] = _make_layer(bmesh)
	var band := BoxMesh.new()
	band.size = Vector3(0.5, 0.05, 0.5)
	var bm3 := StandardMaterial3D.new()
	bm3.albedo_color = Color(0.72, 0.55, 0.3)
	bm3.metallic = 0.5
	band.material = bm3
	_layers["cyclopean_band"] = _make_layer(band)
	var mark_box := BoxMesh.new()
	mark_box.size = Vector3(1.04, Config.WALL_HEIGHT + 0.04, 1.04)
	mark_box.material = TileArt.overlay_material(Color(1.0, 0.85, 0.2, 0.35))
	_mark_layer = _make_layer(mark_box)
	# Progress bars on top of blocks being dug (gold) or hammered by raiders (red), v0.4.63.
	for bar in [["dig", Color(1.0, 0.8, 0.25)], ["siege", Color(1.0, 0.3, 0.2)]]:
		var bar_mesh := BoxMesh.new()
		bar_mesh.size = Vector3(1.0, 0.05, 0.14)
		var bar_mat := StandardMaterial3D.new()
		bar_mat.albedo_color = bar[1]
		bar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bar_mesh.material = bar_mat
		_bar_layers[bar[0]] = _make_layer(bar_mesh)
	var hover := BoxMesh.new()
	hover.size = Vector3(1.02, 0.06, 1.02)
	hover.material = TileArt.overlay_material(Color(0.4, 0.9, 1.0, 0.55))
	_preview_layer = _make_layer(hover)

func _make_layer(mesh: Mesh, custom := true) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	# Block shading masks (shaders/block.gdshader). Off for vertex-coloured meshes: in the
	# Compatibility renderer custom data blanks their vertex colours (v0.4.189).
	mm.use_custom_data = custom
	mm.mesh = mesh
	mmi.multimesh = mm
	add_child(mmi)
	return mmi
