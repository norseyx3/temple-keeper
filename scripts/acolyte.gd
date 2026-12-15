class_name Acolyte
extends Unit
## Worker follower. Digs marked rock, claims dirt next to your floor,
## carries gold Offerings back to the Throne, and fortifies walls when there's nothing else to do.

var game: Node   # main: deposit(), storage_space()

enum State { IDLE, MOVING, WORKING }

var state := State.IDLE
var job := {}
var work_left := 0.0
var carrying := 0
var _think := 0.0
var _flee_check := 0.0
var _bob := 0.0
var _body: MeshInstance3D
var _gold: MeshInstance3D
var drop_focus := Vector2i(-1, -1)   # where the player dropped us: work around here first
var _focus_left := 0.0


func _ready() -> void:
	speed = Config.ACOLYTE_SPEED
	var st := Config.ACOLYTE_STATS
	set_stats(st[0], st[1], st[2], st[3])
	_body = add_body(Color(0.62, 0.55, 0.42), 0.18, 0.7)
	add_part(cyl(0.012, 0.012, 0.5), Vector3(0.2, 0.45, 0.05), Color(0.45, 0.32, 0.2), Vector3(0, 0, 20))   # pick handle
	add_part(box(Vector3(0.24, 0.04, 0.04)), Vector3(0.28, 0.68, 0.05), Color(0.6, 0.6, 0.62), Vector3(0, 0, 20), true)
	add_part(cyl(0.19, 0.19, 0.05), Vector3(0, 0.38, 0), Color(0.45, 0.35, 0.25))   # rope belt
	_gold = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.12
	s.height = 0.24
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.8, 0.2)
	m.emission_enabled = true
	m.emission = Color(0.6, 0.45, 0.1)
	s.material = m
	_gold.mesh = s
	_gold.position.y = 0.95
	_gold.visible = false
	add_child(_gold)

func _process(delta: float) -> void:
	tick_status(delta)
	_focus_left -= delta
	if dead or stunned > 0.0:
		return
	# Acolytes only fight back against enemies right next to them.
	if game and _attack_timer <= 0.0:
		var e: Unit = game.nearest_enemy(position, Config.ACOLYTE_FIGHT_RANGE)
		if e and can_attack(e):
			attack(e)
	_flee_check -= delta
	if game and _flee_check <= 0.0 and job.get("type") != "flee":
		_flee_check = 0.5
		if game.nearest_enemy(position, Config.ACOLYTE_FLEE_RANGE) != null:
			_flee()
	if job.get("type") == "deliver_captive" and is_instance_valid(job.get("captive")):
		job["captive"].position = position + Vector3(0, 0.95, 0)
	match state:
		State.IDLE:
			_think -= delta
			if _think <= 0.0:
				_think = 0.4
				_choose_job()
		State.MOVING:
			step_along_path(delta)
			if not is_moving():
				_arrived()
		State.WORKING:
			_bob += delta
			_body.position.y = 0.35 + absf(sin(_bob * 12.0)) * 0.08
			if job["type"] == "dig":
				_dig_tick(delta * strength())
			else:
				work_left -= delta * strength()
				if work_left <= 0.0:
					_finish()

func _choose_job() -> void:
	## Jobs come first even while carrying gold (dig > claim > fortify > carry captives);
	## the gold is dropped off when there's nothing but idle fortifying left, or the load is heavy.
	var can_store: bool = game.storage_space() > 0
	job = {}
	if carrying >= Config.ACOLYTE_GOLD_CAP and can_store:
		_deliver_job()
	if job.is_empty() and drop_focus.x >= 0:
		job = map.find_job_near(drop_focus, self)
		if job.is_empty() or _focus_left <= 0.0:
			if not job.is_empty():
				map.release(job["target"], self)
				job = {}
			drop_focus = Vector2i(-1, -1)   # nothing left around the drop: back to normal
	if job.is_empty():
		job = map.find_job(cell(), self)
		if carrying > 0 and can_store and (job.is_empty() or job["type"] == "fortify"):
			if not job.is_empty():
				map.release(job["target"], self)
			_deliver_job()
		if job.is_empty():
			job = game.find_carry_job(self)   # lowest priority: carry captives
		if job.is_empty():
			return
	if walk_to(job["stand"]):
		state = State.MOVING
	else:
		_drop_job()

func _deliver_job() -> void:
	job = {"type": "deliver", "target": map.nearest_storage_cell(cell())}
	job["stand"] = job["target"]

func _flee() -> void:
	## Run to Zeus if he's alive and not in the fight himself, otherwise to the Throne.
	var safe: Vector2i = map.throne_cells[7]
	if game.zeus_alive() and game.nearest_enemy(game.zeus.position, Config.ACOLYTE_FLEE_RANGE) == null:
		safe = game.zeus.cell()
	if position.distance_to(GameMap.cell_to_world(safe)) < 1.5:
		return
	_drop_job()
	job = {"type": "flee", "stand": safe}
	if walk_to(safe):
		state = State.MOVING
	else:
		job = {}

func _arrived() -> void:
	var t: Vector2i = job.get("target", Vector2i.ZERO)
	match job.get("type", ""):
		"flee":
			job = {}
			state = State.IDLE
			_think = 2.0
		"deliver":
			var stored: int = game.deposit(carrying)
			carrying -= stored
			if stored > 0:
				Sfx.at("gold", position, -4.0)
				Effects.pop(get_parent(), position + Vector3(0, 1.3, 0), "+%d" % stored, Color(1.0, 0.82, 0.3))
			_gold.visible = carrying > 0
			_drop_job()
		"dig":
			if map.marked.has(t):
				look_at_cell(t)
				state = State.WORKING
			else:
				_drop_job()
		"claim":
			if map.get_tile(t) in [Tiles.DIRT, Tiles.RIVAL_FLOOR] or (map.get_tile(t) == Tiles.GATE and not map.gate_owned):
				work_left = Config.CLAIM_TIME
				state = State.WORKING
			else:
				_drop_job()
		"fortify":
			if map.get_tile(t) == Tiles.ROCK and not map.marked.has(t):
				work_left = Config.FORTIFY_TIME
				look_at_cell(t)
				state = State.WORKING
			else:
				_drop_job()
		"carry":
			var captive: Enemy = job["captive"]
			if is_instance_valid(captive) and captive.subdued and captive.carrier == self and captive.cell_in_prison.x < 0:
				var c := map.claim_spot(Rooms.PRISON, cell(), captive)
				if c.x >= 0:
					job = {"type": "deliver_captive", "captive": captive, "stand": c, "target": c}
					if walk_to(c):
						state = State.MOVING
						return
					map.release_spot(c, captive)
			_drop_job()
		"deliver_captive":
			var captive: Enemy = job["captive"]
			if is_instance_valid(captive) and captive.subdued:
				captive.imprison(t)
				Sfx.at("lock", position)
				game.announce("A %s has been locked in the Penitentiary." % captive.kind_name(), Color(0.8, 0.8, 0.95))
				job.erase("captive")
			_drop_job()
		_:
			_drop_job()

func _dig_tick(delta: float) -> void:
	## Up to MAX_DIGGERS Acolytes share one tile's progress; whoever breaks it takes the gold.
	var t: Vector2i = job["target"]
	if not map.marked.has(t):
		_drop_job()
		return
	var got := map.add_dig_progress(t, delta)
	if randf() < delta * 2.5:
		Sfx.at("dig", GameMap.cell_to_world(t), -8.0)
	if got >= 0:
		Sfx.at("rock_break", GameMap.cell_to_world(t), -2.0)
		carrying += got
		_gold.visible = carrying > 0
		_drop_job()

func _finish() -> void:
	var t: Vector2i = job["target"]
	match job["type"]:
		"claim":
			map.claim(t)
			Sfx.at("claim", GameMap.cell_to_world(t), -10.0)
		"fortify":
			if map.get_tile(t) == Tiles.ROCK and not map.marked.has(t):
				map.set_tile(t, Tiles.FORTIFIED)
	_drop_job()

func _drop_job() -> void:
	if job.has("captive"):
		# Put down a captive we were carrying (it stays knocked out where it falls).
		var captive = job["captive"]
		if is_instance_valid(captive) and captive.carrier == self:
			captive.carrier = null
			captive.position = Vector3(position.x, 0.2, position.z)
			if job.get("type") == "deliver_captive":
				map.release_spot(job["target"], captive)
	if job.has("target") and job.get("type") in ["dig", "claim", "fortify"]:
		map.release(job["target"], self)
	job = {}
	state = State.IDLE
	_think = 0.0
	_body.position.y = 0.35

func activity() -> String:
	var gold := " (carrying %d gold)" % carrying if carrying > 0 else ""
	match job.get("type", ""):
		"carry", "deliver_captive": return "Carrying a captive" + gold
		"dig": return "Digging" + gold
		"claim": return "Claiming" + gold
		"fortify": return "Fortifying" + gold
		"deliver": return "Taking %d gold to storage" % carrying
		"flee": return "Running from danger"
	return "Idle" + gold

func picked_up() -> void:
	_drop_job()
	super()

func dropped(at: Vector3) -> void:
	super(at)
	_think = 0.5   # a moment to recover from the fall
	drop_focus = cell()
	_focus_left = Config.DROP_FOCUS_TIME

func look_at_cell(c: Vector2i) -> void:
	var to := GameMap.cell_to_world(c) - position
	rotation.y = atan2(to.x, to.z)
