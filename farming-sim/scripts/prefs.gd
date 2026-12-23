class_name Prefs
## Options and save files.

const VERSION := "0.1.0"
const PATH := "user://options.cfg"
static var slot := 1
static var sound := 1.0
static var music := .7
static var day_speed := 1.0     # 1 = about 8 minutes a day
static var fullscreen := false
static var _loaded := false

static func load_once() -> void:
	if _loaded: return
	_loaded = true
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		sound = c.get_value("o", "sound", sound)
		music = c.get_value("o", "music", music)
		day_speed = c.get_value("o", "day_speed", day_speed)
		fullscreen = c.get_value("o", "fullscreen", fullscreen)
	apply()

static func apply() -> void:
	Sfx.volume = sound
	Sfx.music = music
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

static func store() -> void:
	var c := ConfigFile.new()
	for k in ["sound", "music", "day_speed", "fullscreen"]: c.set_value("o", k, {"sound": sound, "music": music, "day_speed": day_speed, "fullscreen": fullscreen}[k])
	c.save(PATH)
	apply()

static func save_path(n: int) -> String: return "user://farm_%d.save" % n

static func save_game(s: State) -> void:
	## Written beside the old file first, so a crash half way never loses a farm.
	var p := save_path(slot)
	var f := FileAccess.open(p + ".new", FileAccess.WRITE)
	if f == null: return
	f.store_string(s.to_text())
	f.close()
	DirAccess.rename_absolute(p + ".new", p)

static func load_game(n: int) -> State:
	if not FileAccess.file_exists(save_path(n)): return null
	return State.from_text(FileAccess.get_file_as_string(save_path(n)))
