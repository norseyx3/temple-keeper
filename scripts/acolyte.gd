class_name Acolyte
extends Unit
## Worker follower. Digs marked rock, claims dirt next to your floor,
## and carries gold Offerings back to the Throne.

signal offerings_delivered(amount: int)

enum State { IDLE, MOVING, WORKING }

var state := State.IDLE
var job := {}
var work_left := 0.0
var carrying := 0
var _think := 0.0
var _body: MeshInstance3D
var _gold: MeshInstance3D


func _ready() -> void:
	speed = Config.ACOLYTE_SPEED
	_body = add_body(Color(0.62, 0.55, 0.42), 0.18, 0.7)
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
			work_left -= delta
			_body.position.y = 0.35 + absf(sin(work_left * 12.0)) * 0.08
			if work_left <= 0.0:
				_body.position.y = 0.35
				_finish()

func _choose_job() -> void:
	if carrying > 0:
		job = {"type": "deliver", "target": map.nearest_throne_cell(cell())}
		job["stand"] = job["target"]
	else:
		job = map.find_job(cell(), self)
		if job.is_empty():
			return
	if walk_to(job["stand"]):
		state = State.MOVING
	else:
		_drop_job()

func _arrived() -> void:
	var t: Vector2i = job.get("target", Vector2i.ZERO)
	match job.get("type", ""):
		"deliver":
			offerings_delivered.emit(carrying)
			carrying = 0
			_gold.visible = false
			_drop_job()
		"dig":
			if map.marked.has(t):
				work_left = Config.GOLD_DIG_TIME if map.get_tile(t) == Tiles.GOLD else Config.DIG_TIME
				look_at_cell(t)
				state = State.WORKING
			else:
				_drop_job()
		"claim":
			if map.get_tile(t) == Tiles.DIRT:
				work_left = Config.CLAIM_TIME
				state = State.WORKING
			else:
				_drop_job()
		_:
			_drop_job()

func _finish() -> void:
	var t: Vector2i = job["target"]
	match job["type"]:
		"dig":
			if map.marked.has(t):
				carrying += map.dig(t)
				_gold.visible = carrying > 0
		"claim":
			if map.get_tile(t) == Tiles.DIRT:
				map.set_tile(t, Tiles.CLAIMED)
	_drop_job()

func _drop_job() -> void:
	if job.has("target") and job.get("type") != "deliver":
		map.release(job["target"], self)
	job = {}
	state = State.IDLE
	_think = 0.0

func look_at_cell(c: Vector2i) -> void:
	var to := GameMap.cell_to_world(c) - position
	rotation.y = atan2(to.x, to.z)
