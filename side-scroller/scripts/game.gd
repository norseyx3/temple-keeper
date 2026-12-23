extends Node
## Everything that lasts between rooms: health, abilities, what's been found, saving.

const VERSION := "0.11.0"
const SETTINGS := "user://bloom_settings.json"
const START_ROOM := "wake"

signal changed

var save_path := "user://bloom_save.json"   # tests save elsewhere

var max_hp := 5
var hp := 5
var memory := 0.0            # fills as you strike; spent on healing and throwing
const MEMORY_MAX := 99.0
const CAST_COST := 33.0
var obols := 0
var abil := 0                # Motion.A_* bits
var can_throw := false
var flags := {}              # anything that happens once
var visited := {}            # room ids seen
var has_map := false
var charms: Array = []       # owned
var worn: Array = []
var notches := 3
var bench_room := START_ROOM
var bench_pos := Vector2(-1, -1)   # tile, in the room
var lost_obols := 0          # left where you fell
var lost_room := ""
var lost_pos := Vector2.ZERO
var petals := 0              # petal shards; 3 make a new petal
var play_time := 0.0
var deaths := 0
var bare := false            # past the seven gates, nothing you wear helps you
var settings := {"music": 0.7, "sound": 0.9, "shake": true, "flash": true, "full": false, "gentle": false}
var saving_on := true        # tests turn this off


func _ready() -> void:
	_bind_keys()
	if FileAccess.file_exists(SETTINGS):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS))
		if d is Dictionary:
			settings.merge(d, true)
	if settings.full and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func save_settings() -> void:
	if saving_on:
		var f := FileAccess.open(SETTINGS, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(settings))


func fresh() -> void:
	max_hp = 5
	hp = 5
	memory = 0.0
	obols = 0
	abil = 0
	can_throw = false
	flags = {}
	visited = {}
	has_map = false
	charms = []
	worn = []
	notches = 3
	bench_room = START_ROOM
	bench_pos = Vector2(-1, -1)
	lost_obols = 0
	lost_room = ""
	petals = 0
	play_time = 0.0
	deaths = 0


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func save_game() -> void:
	if not saving_on:
		return
	var d := {
		"version": VERSION, "max_hp": max_hp, "memory": memory, "obols": obols, "abil": abil,
		"can_throw": can_throw, "flags": flags, "visited": visited, "has_map": has_map,
		"charms": charms, "worn": worn, "notches": notches, "bench_room": bench_room,
		"bx": bench_pos.x, "by": bench_pos.y, "lost_obols": lost_obols, "lost_room": lost_room,
		"lx": lost_pos.x, "ly": lost_pos.y, "petals": petals, "play_time": play_time, "deaths": deaths,
	}
	# Write beside the old save first, so a crash midway can't lose it.
	var f := FileAccess.open(save_path + ".new", FileAccess.WRITE)
	if f == null:
		push_warning("Could not write the save file")
		return
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.rename_absolute(save_path + ".new", save_path)


func load_game() -> bool:
	if not has_save():
		return false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not v is Dictionary:
		return false
	var d: Dictionary = v
	fresh()
	max_hp = int(d.get("max_hp", 5))
	hp = max_hp
	memory = d.get("memory", 0.0)
	obols = int(d.get("obols", 0))
	abil = int(d.get("abil", 0))
	can_throw = d.get("can_throw", false)
	flags = d.get("flags", {})
	visited = d.get("visited", {})
	has_map = d.get("has_map", false)
	charms = d.get("charms", [])
	worn = d.get("worn", [])
	notches = int(d.get("notches", 3))
	bench_room = d.get("bench_room", START_ROOM)
	bench_pos = Vector2(d.get("bx", -1), d.get("by", -1))
	lost_obols = int(d.get("lost_obols", 0))
	lost_room = d.get("lost_room", "")
	lost_pos = Vector2(d.get("lx", 0), d.get("ly", 0))
	petals = int(d.get("petals", 0))
	play_time = d.get("play_time", 0.0)
	deaths = int(d.get("deaths", 0))
	return true


func flag(k: String) -> bool:
	return flags.has(k)


func set_flag(k: String) -> void:
	flags[k] = true
	changed.emit()


func heal_cost() -> float:
	return (24.0 if wears("violet") else CAST_COST) * (1.5 if wears("skin") else 1.0)


func add_memory(v: float) -> void:
	memory = clampf(memory + v, 0.0, MEMORY_MAX)


func wears(id: String) -> bool:
	return id in worn and not bare


# ---- Keys -------------------------------------------------------------------

func _bind_keys() -> void:
	_act("left", [KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [JOY_AXIS_LEFT_X, -1.0])
	_act("right", [KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [JOY_AXIS_LEFT_X, 1.0])
	_act("up", [KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [JOY_AXIS_LEFT_Y, -1.0])
	_act("down", [KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [JOY_AXIS_LEFT_Y, 1.0])
	_act("jump", [KEY_SPACE, KEY_Z], [JOY_BUTTON_A])
	_act("attack", [KEY_X, KEY_J], [JOY_BUTTON_X])
	_act("dash", [KEY_C, KEY_K, KEY_SHIFT], [JOY_BUTTON_RIGHT_SHOULDER], [JOY_AXIS_TRIGGER_RIGHT, 1.0])
	_act("focus", [KEY_V, KEY_L, KEY_F], [JOY_BUTTON_B])
	_act("map", [KEY_M, KEY_TAB], [JOY_BUTTON_BACK])
	_act("satchel", [KEY_I], [JOY_BUTTON_Y])
	_act("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_act("yes", [KEY_ENTER, KEY_SPACE, KEY_Z, KEY_X, KEY_J], [JOY_BUTTON_A])
	_mouse("attack", MOUSE_BUTTON_LEFT)
	_mouse("focus", MOUSE_BUTTON_RIGHT)


func _act(action: String, keys: Array, buttons: Array, axis: Array = []) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.45)
	for k: Key in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)
	for b: JoyButton in buttons:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		InputMap.action_add_event(action, e)
	if not axis.is_empty():
		var e := InputEventJoypadMotion.new()
		e.axis = axis[0]
		e.axis_value = axis[1]
		InputMap.action_add_event(action, e)


func _mouse(action: String, b: MouseButton) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	InputMap.action_add_event(action, e)
