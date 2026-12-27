class_name Keys
extends RefCounted
## Rebindable keys (v0.4.194). Every keyboard shortcut is an action with a default physical key;
## Options > Controls changes them, saved in user://keys.json. Arrow keys always pan as well,
## and Esc and the F-keys stay fixed so nobody can lock themselves out.

const PATH := "user://keys.json"

## [action, label, default key], in the order the Controls panel lists them.
const ACTIONS := [
	["pan_up", "Pan camera up", KEY_W], ["pan_down", "Pan camera down", KEY_S],
	["pan_left", "Pan camera left", KEY_A], ["pan_right", "Pan camera right", KEY_D],
	["turn_left", "Turn camera left", KEY_Q], ["turn_right", "Turn camera right", KEY_E],
	["pause", "Pause", KEY_P], ["speed", "Game speed", KEY_F], ["mute", "Sound on/off", KEY_M],
	["home", "Jump to the Throne", KEY_H], ["zeus", "Select Zeus", KEY_Z],
	["event", "Jump to the last event", KEY_J], ["guard", "Zeus stands guard", KEY_G],
	["needy", "Next follower in need", KEY_N], ["repeat", "Repeat last room", KEY_R],
	["overlay", "Room overlay", KEY_O], ["sell", "Sell tool", KEY_X],
	["power_lightning", "Lightning Bolt", KEY_NONE], ["power_summon", "Summon Acolyte", KEY_NONE],
	["power_favor", "Divine Favor", KEY_NONE], ["power_thunderclap", "Thunderclap", KEY_NONE],
	["power_call", "Call to Arms", KEY_NONE], ["power_possess", "Possess", KEY_NONE],
	["power_sight", "Eagle's Sight", KEY_NONE],
	["room_treasury", "Treasury", KEY_NONE], ["room_dormitory", "Dormitory", KEY_NONE],
	["room_grove", "Olive Grove", KEY_NONE], ["room_shrine", "Shrine", KEY_NONE],
	["room_barracks", "Barracks", KEY_NONE], ["room_prison", "Penitentiary", KEY_NONE],
	["room_door", "Bronze Door", KEY_NONE], ["room_range", "Archery Range", KEY_NONE],
	["room_forge", "Forge", KEY_NONE], ["room_sentry", "Sentry Post", KEY_NONE],
	["room_bridge", "Bridge", KEY_NONE], ["room_statue", "Statue of Zeus", KEY_NONE],
	["trap_spikes", "Spike Trap", KEY_NONE], ["trap_fire", "Greek Fire", KEY_NONE],
	["trap_boulder", "Rolling Boulder", KEY_NONE], ["trap_gaze", "Gorgon's Gaze", KEY_NONE],
]
## Rooms, traps and powers have no key by default since v0.4.344 (Hya: the side panel is enough,
## the keys only add clutter); they can still be bound in Options.
const UNBOUND_SINCE := 2
## Keys that can't be bound: they keep their fixed jobs.
const FIXED := [KEY_ESCAPE, KEY_F1, KEY_F2, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10, KEY_F11, KEY_F12, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE,
	KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]

static var binds := {}      # action -> physical keycode
static var _by_key := {}    # physical keycode -> action
static var _loaded := false

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	reset(false)
	if FileAccess.file_exists(PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			var old: bool = int(d.get("_v", 1)) < UNBOUND_SINCE
			for a in d:
				if old and (str(a).begins_with("room_") or str(a).begins_with("trap_") or str(a).begins_with("power_")):
					continue   # an older keys file: drop its room/trap/power keys
				if binds.has(a) and int(d[a]) > 0 and not FIXED.has(int(d[a])):
					binds[a] = int(d[a])
	_reindex()

static func reset(save_now := true) -> void:
	binds.clear()
	for row in ACTIONS:
		binds[row[0]] = row[2]
	_reindex()
	if save_now:
		save()

static func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		var d := binds.duplicate()
		d["_v"] = UNBOUND_SINCE
		f.store_string(JSON.stringify(d))

static func _reindex() -> void:
	_by_key.clear()
	for a in binds:
		if int(binds[a]) != KEY_NONE:
			_by_key[binds[a]] = a

## The action a key press means, or "".
static func action_for(physical_keycode: int) -> String:
	ensure_loaded()
	return _by_key.get(physical_keycode, "")

static var pad_held := {}   # actions a gamepad is holding right now (v0.4.238)

static func held(action: String) -> bool:
	ensure_loaded()
	return pad_held.has(action) or Input.is_physical_key_pressed(binds.get(action, KEY_NONE))

## Binds a key. A key already used elsewhere swaps over, so nothing is left without a key.
## Returns false for a key that can't be bound.
static func bind(action: String, key: int) -> bool:
	ensure_loaded()
	if FIXED.has(key) or not binds.has(action):
		return false
	var other: String = _by_key.get(key, "")
	if other != "" and other != action:
		binds[other] = binds[action]   # swaps (an unbound action leaves the other one unbound)
	binds[action] = key
	_reindex()
	save()
	return true

const SHORT := {KEY_MINUS: "-", KEY_EQUAL: "=", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]",
	KEY_PERIOD: ".", KEY_COMMA: ",", KEY_SLASH: "/", KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'",
	KEY_BACKSLASH: "\\", KEY_QUOTELEFT: "`"}

static func label(action: String) -> String:
	ensure_loaded()
	var k: int = binds.get(action, KEY_NONE)
	return "" if k == KEY_NONE else key_name(k)

## " (K)" after a name, or "" when the action has no key.
static func paren(action: String) -> String:
	var l := label(action)
	return "" if l == "" else " (%s)" % l

static func key_name(key: int) -> String:
	return SHORT.get(key, OS.get_keycode_string(key))

static func action_label(action: String) -> String:
	for row in ACTIONS:
		if row[0] == action:
			return row[1]
	return action

## The action for a room or trap, from its art name (room_treasury, trap_spikes, bridge).
static func room_action(r: int) -> String:
	var art: String = Rooms.INFO[r]["art"]
	return "room_bridge" if art == "bridge" else art

static func room_key(r: int) -> String:
	return label(room_action(r))

static func power_action(p: int) -> String:
	return {Powers.LIGHTNING: "power_lightning", Powers.SUMMON: "power_summon", Powers.FAVOR: "power_favor",
		Powers.THUNDERCLAP: "power_thunderclap", Powers.CALL: "power_call", Powers.POSSESS: "power_possess",
		Powers.SIGHT: "power_sight"}.get(p, "")

static func power_key(p: int) -> String:
	return label(power_action(p))
