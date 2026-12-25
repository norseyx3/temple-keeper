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
var drop_focus := Vector2i(-1, -1)   # where the player dropped us: pick the task there...
var drop_task := ""
var skill := 0.0                      # seconds of work done: Acolytes get better with practice (v0.4.86)
var rank := 1
var bound := false                    # enslaved captive (v0.4.161): iron shackles, works a little slower
var _shackles: MeshInstance3D
var _belt: MeshInstance3D                   # ...then keep doing that kind of job until none is left (ian, v0.4.54)


func _ready() -> void:
	speed = Config.ACOLYTE_SPEED
	var st := Config.ACOLYTE_STATS
	set_stats(st[0], st[1], st[2], st[3])
	_body = add_body(Color(0.62, 0.55, 0.42), 0.18, 0.7)
	add_part(cyl(0.012, 0.012, 0.5), Vector3(0.2, 0.45, 0.05), Color(0.45, 0.32, 0.2), Vector3(0, 0, 20))   # pick handle
	add_part(box(Vector3(0.24, 0.04, 0.04)), Vector3(0.28, 0.68, 0.05), Color(0.6, 0.6, 0.62), Vector3(0, 0, 20), true)
	_belt = add_part(cyl(0.19, 0.19, 0.05), Vector3(0, 0.38, 0), Color(0.45, 0.35, 0.25))   # rope belt: bronze, silver, gold with rank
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
	_gold.set_meta("keep", true)
	add_child(_gold)

func _process(delta: float) -> void:
	tick_status(delta)
	if dead or stunned > 0.0:
		_clear_claim_glow()
		return
	# Acolytes only fight back against enemies right next to them.
	if game and _attack_timer <= 0.0:
		var e: Unit = game.nearest_enemy(position, Config.ACOLYTE_FIGHT_RANGE)
		if e and can_attack(e):
			attack(e)
	_flee_check -= delta
	if game and _flee_check <= 0.0 and job.get("type") != "flee" and not (job.get("type") == "repair" and state == State.WORKING):
		_flee_check = 0.5
		if game.threat_near(position, Config.ACOLYTE_FLEE_RANGE) != null:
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
			_work_pose(delta)
			add_skill(delta)
			if job["type"] == "dig":
				_dig_tick(delta * strength() * work_mult())
			elif job["type"] == "repair":
				# Shore up a wall a raider is hammering from the other side (v0.4.64).
				var rt: Vector2i = job["target"]
				if not map.siege_progress.has(rt) or map.get_tile(rt) != Tiles.FORTIFIED:
					_drop_job()
				else:
					map.repair[rt] = map.repair.get(rt, 0.0) + delta * strength() * work_mult() * Config.REPAIR_RATE
					look_at_cell(rt)
			else:
				work_left -= delta * strength() * work_mult()
				if job["type"] == "claim":
					_claim_spread(1.0 - work_left / Config.CLAIM_TIME)
				elif job["type"] == "fortify":
					_fort_cell = job["target"]
					map._set_crack(_fort_cell, -clampf(1.0 - work_left / Config.FORTIFY_TIME, 0.03, 1.0))
				if work_left <= 0.0:
					_finish()
	if _fort_cell.x > -9000 and (state != State.WORKING or job.get("type") != "fortify"):
		if map.get_tile(_fort_cell) == Tiles.ROCK:
			map._set_crack(_fort_cell, 0.0)   # walked off part-way: the masonry goes (v0.4.386)
		_fort_cell = Vector2i(-9999, -9999)
	if _claim_glow and (state != State.WORKING or job.get("type") != "claim"):
		_clear_claim_glow()

var _claim_glow: MeshInstance3D = null
var _fort_cell := Vector2i(-9999, -9999)   # the rock this Acolyte is fortifying, for the masonry lines

## The claimed colour spreads across the tile from the Acolyte's side as they work (v0.4.379),
## instead of the whole tile flipping at once.
func _claim_spread(f: float) -> void:
	if not visible:
		return
	var t: Vector2i = job["target"]
	if _claim_glow == null:
		_claim_glow = MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(1.0, 1.0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.82, 0.4, 0.34)
		if map.get_tile(t) == Tiles.RIVAL_FLOOR:
			m.albedo_color = Color(1.0, 0.95, 0.85, 0.42)   # stealing: Poseidon's floor scrubbed pale before it turns (v0.4.388)
		q.material = m
		_claim_glow.mesh = q
		get_parent().add_child(_claim_glow)
	var centre := GameMap.cell_to_world(t)
	if map.get_tile(t) == Tiles.RIVAL_FLOOR and randf() < get_process_delta_time() * 1.5:
		Effects.motes(get_parent(), centre + Vector3(randf_range(-0.3, 0.3), -0.6, randf_range(-0.3, 0.3)), Color(0.45, 0.75, 0.95))   # the sea's hold lifting off
	var from := Vector3(position.x - centre.x, 0, position.z - centre.z)
	from = from.normalized() * 0.5 if from.length() > 0.01 else Vector3(0, 0, 0.5)
	var k := clampf(f, 0.05, 1.0)
	# Grows from the edge nearest the Acolyte toward the far side.
	_claim_glow.position = centre + from * (1.0 - k) + Vector3(0, 0.025, 0)
	var sx := k if absf(from.x) > absf(from.z) else 1.0
	var sz := k if absf(from.z) >= absf(from.x) else 1.0
	_claim_glow.scale = Vector3(sx * 0.96, 1.0, sz * 0.96)

func work_mult() -> float:
	return (1.0 + Config.ACOLYTE_RANK_GAIN * (rank - 1)) * (Config.BOUND_WORK if bound else 1.0)

func set_bound(b: bool) -> void:
	bound = b
	if b and _shackles == null:
		_shackles = add_part(cyl(0.2, 0.2, 0.06), Vector3(0, 0.12, 0), Color(0.28, 0.28, 0.3), Vector3.ZERO, true)   # iron fetters at the ankles
		var m: StandardMaterial3D = _body.mesh.material
		m.albedo_color = Color(0.5, 0.46, 0.4)   # duller, ragged robe

func add_skill(secs: float, quiet := false) -> void:
	skill += secs
	while rank < Config.ACOLYTE_RANK_WORK.size() and skill >= Config.ACOLYTE_RANK_WORK[rank]:
		rank += 1
		var m: StandardMaterial3D = _belt.mesh.material
		m.albedo_color = [Color(0.45, 0.35, 0.25), Color(0.8, 0.55, 0.3), Color(0.8, 0.82, 0.85), Color(1.0, 0.82, 0.3)][rank - 1]
		m.metallic = 0.6
		if not quiet:
			Sfx.at("chime", position, -8.0)
			Effects.pop(get_parent(), position + Vector3(0, 1.2, 0), "Skilled! +%d%%" % roundi(100.0 * (work_mult() - 1.0)), Color(1.0, 0.9, 0.5))

func _choose_job() -> void:
	## Jobs come first even while carrying gold (dig > claim > fortify > carry captives);
	## the gold is dropped off when there's nothing but idle fortifying left, or the load is heavy.
	var can_store: bool = game.storage_space() > 0
	job = {}
	if carrying >= Config.ACOLYTE_GOLD_CAP and can_store:
		_deliver_job()
	if job.is_empty() and drop_focus.x >= 0:
		# Just dropped: the job under the hand decides what this Acolyte keeps doing.
		job = map.find_job_near(drop_focus, self)
		drop_focus = Vector2i(-1, -1)
		drop_task = job.get("type", "")
	elif job.is_empty() and drop_task != "":
		job = map.find_job(cell(), self, drop_task)
		if job.is_empty():
			drop_task = ""   # nothing of that kind left anywhere: back to normal priorities
	if job.is_empty():
		job = map.find_job(cell(), self)
		if carrying > 0 and can_store and (job.is_empty() or job["type"] == "fortify"):
			if not job.is_empty():
				map.release(job["target"], self)
			_deliver_job()
		if not job.is_empty():
			# A captive about to die beats any other job (v0.4.333): one Acolyte runs for it,
			# the rest keep digging. Without this, busy Acolytes let every captive die.
			var urgent: Dictionary = game.find_carry_job(self, true)
			if not urgent.is_empty():
				map.release(job["target"], self)
				job = urgent
		if job.is_empty():
			job = game.find_carry_job(self)   # carry captives
		if (job.is_empty() or job["type"] == "fortify") and carrying < Config.ACOLYTE_GOLD_CAP:
			var sp: Dictionary = game.find_spoils_job(self)   # then gather the spoils of war (v0.4.118)
			if not sp.is_empty():
				if not job.is_empty():
					map.release(job["target"], self)
				job = sp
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
	if game.zeus_alive() and game.threat_near(game.zeus.position, Config.ACOLYTE_FLEE_RANGE) == null:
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
				if visible:
					Effects.coins(get_parent(), position, GameMap.cell_to_world(t), clampi(stored / 25 + 2, 2, 7))
				Effects.pop(get_parent(), position + Vector3(0, 1.3, 0), "+%d" % stored, Color(1.0, 0.82, 0.3))
			_gold.visible = carrying > 0
			_drop_job()
		"dig":
			if map.marked.has(t):
				look_at_cell(t)
				state = State.WORKING
			else:
				_drop_job()
		"repair":
			if map.siege_progress.has(t):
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
		"spoils":
			var got: int = game.take_spoils(t)
			if got > 0:
				carrying += got
				_gold.visible = true
				Sfx.at("gold", position, -8.0)
			_drop_job()
		"deliver_captive":
			var captive: Enemy = job["captive"]
			if is_instance_valid(captive) and captive.subdued:
				captive.imprison(t)
				Sfx.at("lock", position)
				game.note("A %s has been locked in the Penitentiary." % captive.kind_name(), Color(0.8, 0.8, 0.95))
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
	_line_up(t, delta)
	var was: int = map.get_tile(t)
	var got := map.add_dig_progress(t, delta)
	if randf() < delta * 2.5:
		Sfx.at("dig", GameMap.cell_to_world(t), -8.0)
		if visible and Engine.time_scale <= 1.5:
			var face := GameMap.cell_to_world(t)
			var out := Vector3(position.x - face.x, 0, position.z - face.z).normalized()
			Effects.chips(get_parent(), face + out * 0.5 + Vector3(0, 0.55, 0), out, Tiles.INFO[was]["color"])
	if got >= 0:
		Sfx.at("rock_break", GameMap.cell_to_world(t), -2.0)
		if visible:
			Effects.rubble(get_parent(), GameMap.cell_to_world(t), Tiles.INFO[was]["color"])
		carrying += got
		_gold.visible = carrying > 0
		_drop_job()

func dig_slot_position(t: Vector2i) -> Vector3:
	## Diggers on one tile stand side by side in a row of up to 3, facing the rock (ian, v0.4.54).
	var stand: Vector2i = job.get("stand", cell())
	var crew: Array = map.diggers.get(t, [])
	var i := maxi(crew.find(self), 0)
	var side: float = [0.0, -0.3, 0.3][i % 3]
	var dir := Vector2(t - stand)
	if dir == Vector2.ZERO:
		dir = Vector2(0, 1)
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var p: Vector3 = GameMap.cell_to_world(stand) + Vector3(dir.x, 0, dir.y) * 0.22 + Vector3(perp.x, 0, perp.y) * side
	return Vector3(p.x, position.y, p.z)

func _line_up(t: Vector2i, delta: float) -> void:
	var want := dig_slot_position(t)
	position = position.move_toward(want, 1.5 * delta)
	var to := GameMap.cell_to_world(t) - GameMap.cell_to_world(job.get("stand", cell()))
	if to != Vector3.ZERO:
		rotation.y = atan2(to.x, to.z)

func _finish() -> void:
	var t: Vector2i = job["target"]
	match job["type"]:
		"claim":
			map.claim(t)
			Sfx.at("claim", GameMap.cell_to_world(t), -10.0)
			if visible:
				Effects.claim_flash(get_parent(), GameMap.cell_to_world(t), Color(1.0, 0.85, 0.4))
		"fortify":
			if map.get_tile(t) == Tiles.ROCK and not map.marked.has(t):
				map.set_tile(t, Tiles.FORTIFIED)
				if visible:
					Effects.motes(get_parent(), GameMap.cell_to_world(t), Color(1.0, 0.85, 0.45))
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
	if job.get("type") == "spoils":
		game.release_spoils(job["target"], self)
	if job.has("target") and job.get("type") in ["dig", "claim", "fortify", "repair"]:
		map.release(job["target"], self)
	job = {}
	state = State.IDLE
	_think = 0.0
	_clear_pose()

func activity() -> String:
	var gold := " (carrying %d gold)" % carrying if carrying > 0 else ""
	if drop_task != "":
		gold += " [sticking to %s until it's done]" % {"dig": "digging", "claim": "claiming", "fortify": "fortifying"}.get(drop_task, drop_task)
	match job.get("type", ""):
		"carry", "deliver_captive": return "Carrying a captive" + gold
		"dig": return "Digging" + gold
		"repair": return "Shoring up a wall under attack" + gold
		"claim": return "Claiming" + gold
		"fortify": return "Fortifying" + gold
		"deliver": return "Taking %d gold to storage" % carrying
		"spoils": return "Gathering spoils of war" + gold
		"flee": return "Running from danger"
	return "Idle" + gold

func picked_up() -> void:
	_drop_job()
	_clear_claim_glow()
	super()

func _clear_claim_glow() -> void:
	if _claim_glow and is_instance_valid(_claim_glow):
		_claim_glow.queue_free()
	_claim_glow = null

func _exit_tree() -> void:
	_clear_claim_glow()

func dropped(at: Vector3) -> void:
	super(at)
	_think = 0.5   # a moment to recover from the fall
	drop_focus = cell()
	drop_task = ""

func look_at_cell(c: Vector2i) -> void:
	var to := GameMap.cell_to_world(c) - position
	rotation.y = atan2(to.x, to.z)

func model_name() -> String:
	return "acolyte"

func is_working() -> bool:
	return state == State.WORKING

## Each job looks different (v0.4.345, Hya): digging swings the pick; claiming kneels and
## blesses the floor; stealing Poseidon's floor wrests it back, faster and in his sea colour;
## fortifying and shoring up walls press and pat the stone. Hya's model can carry clips named
## claim / steal / fortify; until then these are poses laid over the idle clip.
func work_style() -> String:
	match job.get("type", ""):
		"claim":
			return "steal" if map.get_tile(job.get("target", NONE_CELL)) == Tiles.RIVAL_FLOOR else "claim"
		"fortify", "repair":
			return "fortify"
	return "dig"

func work_clip() -> String:
	var st := work_style()
	return "work" if st == "dig" else st

func fallback_clip(wanted: String) -> String:
	return "idle" if wanted in ["claim", "steal", "fortify"] else "work"

var _fx_t := 0.0
const NONE_CELL := Vector2i(-1, -1)

func _work_pose(delta: float) -> void:
	var st := work_style()
	var own_clip: bool = _anim != null and _clips.has(st)
	var tilt := 0.0
	var sway := 0.0
	var drop := 0.0
	var push := 0.0
	match st:
		"dig":
			if model == null:
				_body.position.y = 0.35 + absf(sin(_bob * 12.0)) * 0.08
			return
		"claim":
			tilt = 0.35
			sway = 0.14 * sin(_bob * 2.5)
			drop = 0.12 + 0.03 * sin(_bob * 5.0)
		"steal":
			tilt = 0.45
			sway = 0.2 * sin(_bob * 5.5)
			drop = 0.1 + 0.05 * absf(sin(_bob * 5.5))
		"fortify":
			tilt = 0.2 + 0.18 * maxf(0.0, sin(_bob * 4.5))
			push = 0.08 * maxf(0.0, sin(_bob * 4.5))
	if not own_clip:
		var pose := Transform3D(Basis.from_euler(Vector3(tilt, 0.0, sway)), Vector3(0.0, -drop, push))
		if model:
			model.transform = _model_base * pose
		else:
			_body.position = Vector3(0.0, 0.35 - drop, push)
			_body.rotation = Vector3(tilt, 0.0, sway)
	# Small effects so the job reads from afar.
	_fx_t -= delta
	if _fx_t <= 0.0 and visible and get_parent():
		var t: Vector2i = job.get("target", NONE_CELL)
		match st:
			"claim":
				_fx_t = 0.9
				Effects.glint(get_parent(), position + Vector3(0, 0.1, 0), Color(1.0, 0.85, 0.4))
			"steal":
				_fx_t = 0.6
				Effects.glint(get_parent(), position + Vector3(0, 0.1, 0), Color(0.45, 0.85, 1.0))
			"fortify":
				_fx_t = 1.1
				if t != NONE_CELL:
					Effects.glint(get_parent(), position.lerp(GameMap.cell_to_world(t), 0.45) + Vector3(0, 0.7, 0), Color(0.85, 0.8, 0.7))

func _clear_pose() -> void:
	if model:
		model.transform = _model_base
	if _body:
		_body.position = Vector3(0.0, 0.35, 0.0)
		_body.rotation = Vector3.ZERO
