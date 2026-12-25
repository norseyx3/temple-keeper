class_name Settings
## The player's options, kept in user://settings.cfg.
static var sens := 1.0
static var fov := 95.0           # sideways, in degrees
static var volume := 0.8
static var invert := false
static var stick := 1.0
static var music := 0.6
static var hints := true
static var learned := []         # hints already followed
static var shake := true
static var numbers := true
static var calm := true          # floors and walls keep quiet so fighters stand out
static var stay_low := false      # crouch is pressed once, not held
static var foe_col := 0          # which colour marks a foe: see Look.FOES
static var cross := 0             # which mark stands in the middle: see Hud.RETICLES
static var cross_col := 0
static var cross_size := 1.0
static var soft := true          # shadows, glow and smooth edges; off for slower computers
static var sharp := 1.0          # how finely the world is drawn; words and signs stay sharp
static var vsync := true
static var rate := false         # the frame rate in the corner
static var replays := true       # show how you fell
static var difficulty := 1
static var fullscreen := false
static var hero := "hyacinthus"
static var mode := "koth"
static var map := ""
static var address := ""
static var name := "You"
const KEYS := ["sens", "stick", "music", "hints", "learned", "fov", "volume", "invert", "shake", "numbers", "calm", "foe_col", "stay_low", "cross", "cross_col", "cross_size", "sharp", "vsync", "rate", "replays", "soft", "difficulty", "fullscreen", "hero", "mode", "map", "address", "name"]
static var binds := {}           # action -> [type, code]
const ACTIONS := [["forward", "Forward"], ["back", "Back"], ["left", "Left"], ["right", "Right"], ["jump", "Jump"], ["fire", "Attack"], ["alt", "Second ability"], ["shift", "Movement ability"], ["e", "Third ability"], ["q", "Ultimate"], ["melee", "Quick melee"], ["reload", "Reload"], ["slide", "Crouch, slide"], ["score", "Scoreboard"], ["swap", "Change hero"], ["ping", "Ping"], ["say", "Say something (hold)"], ["ask", "Ask for healing"], ["help", "Show abilities"], ["drill", "Training menu"], ["fill", "Training: fill ultimate"]]
const DEFAULTS := {"forward": ["key", KEY_W], "back": ["key", KEY_S], "left": ["key", KEY_A], "right": ["key", KEY_D], "jump": ["key", KEY_SPACE], "fire": ["mouse", MOUSE_BUTTON_LEFT], "alt": ["mouse", MOUSE_BUTTON_RIGHT],
	"shift": ["key", KEY_SHIFT], "e": ["key", KEY_E], "q": ["key", KEY_Q], "melee": ["key", KEY_V], "reload": ["key", KEY_R], "slide": ["key", KEY_CTRL], "score": ["key", KEY_TAB], "swap": ["key", KEY_H], "ping": ["mouse", MOUSE_BUTTON_MIDDLE], "say": ["key", KEY_C], "ask": ["key", KEY_X], "help": ["key", KEY_F1], "drill": ["key", KEY_T], "fill": ["key", KEY_G]}
# a controller works alongside: [button] or [axis, direction]
const PAD := {"forward": [JOY_AXIS_LEFT_Y, -1.0], "back": [JOY_AXIS_LEFT_Y, 1.0], "left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "fire": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "alt": [JOY_AXIS_TRIGGER_LEFT, 1.0],
	"jump": [JOY_BUTTON_A], "shift": [JOY_BUTTON_LEFT_SHOULDER], "e": [JOY_BUTTON_RIGHT_SHOULDER], "q": [JOY_BUTTON_Y], "melee": [JOY_BUTTON_RIGHT_STICK], "reload": [JOY_BUTTON_X], "slide": [JOY_BUTTON_LEFT_STICK], "score": [JOY_BUTTON_BACK], "swap": [JOY_BUTTON_DPAD_UP], "ping": [JOY_BUTTON_B], "say": [JOY_BUTTON_DPAD_RIGHT], "help": [JOY_BUTTON_DPAD_DOWN], "drill": [JOY_BUTTON_DPAD_LEFT], "fill": [JOY_BUTTON_DPAD_RIGHT]}
const PAD_NAMES := {"fire": "RT", "alt": "LT", "jump": "A", "shift": "LB", "e": "RB", "q": "Y", "melee": "R3", "reload": "X", "slide": "L3", "score": "Back", "swap": "Up", "ping": "B", "say": "Right", "help": "Down", "drill": "Left", "fill": "Right"}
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

static func apply() -> void:
	Sfx.vol = volume
	var tree := Engine.get_main_loop() as SceneTree
	if tree and tree.root: tree.root.msaa_3d = Viewport.MSAA_4X if soft else Viewport.MSAA_DISABLED; tree.root.mesh_lod_threshold = 2.0 if soft else 5.0; tree.root.scaling_3d_scale = clampf(sharp, 0.5, 1.0)
	if DisplayServer.get_name() != "headless":
		var sync := DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
		if DisplayServer.window_get_vsync_mode() != sync: DisplayServer.window_set_vsync_mode(sync)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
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
