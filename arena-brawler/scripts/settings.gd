class_name Settings
## The player's options, kept in user://settings.cfg.
static var volume := 0.8
static var music := 0.6
static var crowd := true         # the stands can be heard
static var shake := true
static var numbers := true
static var aim_line := true      # the faint line that shows your reach
static var runes: Array = [0, 0, 0]
static var eased := false       # the game has turned it off by itself once
static var fine := true          # full sharpness and smooth edges; off for slower computers
static var calm := true          # quieter floors and crowd, so champions stand out
static var foes := 0             # which colour foes wear: see View.FOES
static var ahead := 0.35         # how far the camera leans toward the cursor
static var zoom := 22.5         # how far away the camera is: the mouse wheel
static var difficulty := 1
static var fullscreen := false
static var hero := "hyacinthus"
static var size := 3
static var map := ""
static var boons := true
static var hints := true
static var intro := true         # both sides are shown before a match against bots
static var lessons := true      # first steps on the practice range, until they are done or skipped
static var shared := false       # friends see for each other
static var address := ""
static var name := "You"
static var labours := {}        # see labours.gd
static var relay := ""         # a relay of your own, for playing online with a room code
const KEYS := ["intro", "labours", "zoom", "lessons", "volume", "music", "crowd", "shake", "numbers", "aim_line", "calm", "fine", "eased", "foes", "ahead", "difficulty", "fullscreen", "hero", "size", "map", "boons", "runes", "shared", "hints", "address", "name", "relay"]
static var binds := {}           # action -> [type, code]
const ACTIONS := [["up", "Move up"], ["down", "Move down"], ["left", "Move left"], ["right", "Move right"], ["m1", "Main attack"], ["m2", "Defence or heal"], ["space", "Escape or leap"], ["q", "Second attack"], ["e", "Trick"], ["r", "Energy ability"], ["ex1", "Stronger ability 1"], ["ex2", "Stronger ability 2"], ["f", "Ultimate"], ["mark", "Call out"], ["cancel", "Cancel a cast"], ["score", "Scoreboard"], ["help", "Show abilities"]]
const DEFAULTS := {"up": ["key", KEY_W], "down": ["key", KEY_S], "left": ["key", KEY_A], "right": ["key", KEY_D], "m1": ["mouse", MOUSE_BUTTON_LEFT], "m2": ["mouse", MOUSE_BUTTON_RIGHT], "space": ["key", KEY_SPACE], "q": ["key", KEY_Q], "e": ["key", KEY_E], "r": ["key", KEY_R],
	"ex1": ["key", KEY_1], "ex2": ["key", KEY_2], "f": ["key", KEY_F], "mark": ["key", KEY_G], "cancel": ["key", KEY_C], "score": ["key", KEY_TAB], "help": ["key", KEY_F1]}
# a controller works alongside: [button] or [axis, direction]
const PAD := {"up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0], "left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "m1": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "m2": [JOY_AXIS_TRIGGER_LEFT, 1.0],
	"space": [JOY_BUTTON_A], "q": [JOY_BUTTON_LEFT_SHOULDER], "e": [JOY_BUTTON_RIGHT_SHOULDER], "r": [JOY_BUTTON_X], "f": [JOY_BUTTON_Y], "ex1": [JOY_BUTTON_DPAD_LEFT], "ex2": [JOY_BUTTON_DPAD_RIGHT], "mark": [JOY_BUTTON_DPAD_UP], "cancel": [JOY_BUTTON_B], "score": [JOY_BUTTON_BACK], "help": [JOY_BUTTON_DPAD_DOWN]}
const PAD_NAMES := {"m1": "RT", "m2": "LT", "space": "A", "q": "LB", "e": "RB", "r": "X", "f": "Y", "ex1": "Left", "ex2": "Right", "mark": "Up", "cancel": "B", "score": "Back", "help": "Down"}
static var pad := false          # the last thing touched was a controller
const PATH := "user://settings.cfg"

static func load_all() -> void:
	binds = DEFAULTS.duplicate(true)
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		var me := new()
		for k in KEYS: me.set(k, c.get_value("s", k, me.get(k)))
		for a in DEFAULTS: binds[a] = c.get_value("keys", a, DEFAULTS[a])
	if not Heroes.DATA.has(hero): hero = "hyacinthus"
	apply()

static func save() -> void:
	var c := ConfigFile.new(); var me := new()
	for k in KEYS: c.set_value("s", k, me.get(k))
	for a in binds: c.set_value("keys", a, binds[a])
	c.save(PATH)

static func picture() -> void:
	var w := Engine.get_main_loop() as SceneTree
	if w and w.root and not OS.has_environment("HUBRIS_TEST"): w.root.scaling_3d_scale = 1.0 if fine else 0.7; w.root.msaa_3d = Viewport.MSAA_4X if fine else Viewport.MSAA_DISABLED
static func screen() -> void:
	if DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
static func apply() -> void:
	Sfx.vol = volume; picture()
	if not Web.here(): screen()        # in a browser the page has filled the screen already, or not
	for a in binds:
		if not InputMap.has_action(a): InputMap.add_action(a)
		InputMap.action_erase_events(a)
		var b: Array = binds[a]
		if b[0] == "key":
			var e := InputEventKey.new(); e.physical_keycode = b[1]; InputMap.action_add_event(a, e)
		else:
			var e := InputEventMouseButton.new(); e.button_index = b[1]; InputMap.action_add_event(a, e)
		if PAD.has(a):
			if PAD[a].size() == 1: var e := InputEventJoypadButton.new(); e.button_index = PAD[a][0]; e.device = -1; InputMap.action_add_event(a, e)
			else: var e := InputEventJoypadMotion.new(); e.axis = PAD[a][0]; e.axis_value = PAD[a][1]; e.device = -1; InputMap.action_add_event(a, e); InputMap.action_set_deadzone(a, 0.25)

static func key_name(a: String) -> String:
	if pad and PAD_NAMES.has(a): return PAD_NAMES[a]
	var b: Array = binds.get(a, DEFAULTS.get(a, ["key", 0]))
	if b[0] == "mouse": return {1: "LMB", 2: "RMB", 3: "MMB"}.get(b[1], "M%d" % b[1])
	return OS.get_keycode_string(b[1])
