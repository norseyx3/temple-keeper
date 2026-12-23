class_name Reel
extends Net
## Shows the best moment of the match again, through the eyes of whoever did it.
signal over
var tape_in: Array = []
var what := {}
var eyes: Player
var ended := false
var live := false                # shown while a real fight goes on (KillCam): time must not slow down

func _ready() -> void: process_physics_priority = 10

func play(b: Dictionary, roster: Array, team: int) -> void:
	watching = true; what = b; tape_in = b.tape.duplicate(); role_for(b, roster, team)

func role_for(b: Dictionary, roster: Array, _team: int) -> void:
	m = Match.new(); m.remote = true; add_child(m)
	m.start(roster, b.who, 1, "koth", b.map)
	m.me.is_player = false; m.watched = true
	tick = tape_in[0][0]
	_step()
	m.arena.light(m.point, m.owner_team, m.open)
	_look()

func _look() -> void:
	eyes = Player.new(); m.add_child(eyes); eyes.setup(m); eyes.set_physics_process(false); eyes.set_process_unhandled_input(false)

func again(who: int, tape_: Array, at: int) -> void:   # another moment of the same match
	what = {"who": who, "at": at}; tape_in = tape_.duplicate(); ended = false; tick = tape_in[0][0]
	for n in nodes.values(): if is_instance_valid(n): n.queue_free()
	nodes.clear(); snaps.clear()
	if is_instance_valid(eyes): eyes.free()
	m.me = m.fighters[who]
	_step()
	for f in m.fighters: m.paint(f); f.reset_physics_interpolation()
	m.arena.light(m.point, m.owner_team, m.open)
	_look()

func _step() -> void:
	while tape_in and tape_in[0][0] <= tick:
		var x: Array = tape_in.pop_front()
		_read(x[1])
		for e in x[2]: _do(_open(bytes_to_var(e)))

func _physics_process(_dt: float) -> void:
	if ended: return
	tick += 1
	_step(); _others(m.me)
	eyes.yaw = m.me.cmd.yaw; eyes.pitch = m.me.cmd.pitch
	if not live: Engine.time_scale = 0.35 if tick > what.at - 8 and tick < what.at + 22 else 1.0   # the last blow, slowly
	if tape_in.is_empty(): stop_now()

func stop_now() -> void:
	if ended: return
	ended = true; if not live: Engine.time_scale = 1.0
	over.emit()

func _exit_tree() -> void:
	if not live: Engine.time_scale = 1.0
func _process(_dt: float) -> void: pass
