class_name Gamepad
extends Node
## Gamepad play (v0.4.238), for Steam Deck and controllers. The pad drives the mouse, so
## every screen works with it without changes:
##   Left stick    move the cursor (faster the further you push)
##   Right stick   pan the camera
##   A             left click (hold and move to drag: digging, rectangles, sliders)
##   B             right click (drop, cancel, order Zeus; hold to drag the map)
##   LB / RB       zoom out / in
##   LT / RT       turn the camera left / right
##   Start         pause        Back / Select   help (F1)
##   X             select Zeus   Y              jump to the latest event
## Keyboard and mouse keep working alongside it.

const DEADZONE := 0.18
const CURSOR_SPEED := 1100.0   # pixels per second at full tilt

static var _made := false
var _a_down := false
var _b_down := false
var _pos := Vector2(-1, -1)


static func ensure() -> void:
	if _made:
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	_made = true
	var g := Gamepad.new()
	g.name = "Gamepad"
	tree.root.add_child.call_deferred(g)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy)


## Says so when a controller is plugged in or out (v0.4.273), in game as a message,
## on other screens as a small card.
func _on_joy(device: int, connected: bool) -> void:
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	var name_text := Input.get_joy_name(device) if connected else "Controller"
	var text := ("%s connected. Left stick moves the cursor, A clicks, B right-clicks, Back shows help." % name_text) if connected else "Controller disconnected."
	var scene := tree.current_scene
	if scene.has_method("announce"):
		scene.announce(text, Color(0.8, 0.9, 1.0))
	else:
		Toast.pop(scene, "Controller" if connected else "Controller unplugged", text)


## A stick's value with the dead zone removed and a gentle curve for fine aiming.
static func shape(v: Vector2) -> Vector2:
	var l := v.length()
	if l < DEADZONE:
		return Vector2.ZERO
	var k := (l - DEADZONE) / (1.0 - DEADZONE)
	return v / l * k * k


func _process(delta: float) -> void:
	if Input.get_connected_joypads().is_empty():
		Keys.pad_held.clear()
		return
	var vp := get_viewport()
	if _pos.x < 0:
		_pos = vp.get_mouse_position()
	var stick := shape(Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)))
	if stick != Vector2.ZERO:
		var size := vp.get_visible_rect().size
		var old := _pos
		var real := delta / maxf(Engine.time_scale, 0.01)   # cursor ignores game speed
		_pos = (_pos + stick * CURSOR_SPEED * real).clamp(Vector2.ZERO, size - Vector2.ONE)
		vp.warp_mouse(_pos)
		var mm := InputEventMouseMotion.new()
		mm.position = _pos
		mm.global_position = _pos
		mm.relative = _pos - old
		mm.button_mask = (MOUSE_BUTTON_MASK_LEFT if _a_down else 0) | (MOUSE_BUTTON_MASK_RIGHT if _b_down else 0)
		Input.parse_input_event(mm)
	else:
		_pos = vp.get_mouse_position()   # the real mouse moved it
	var pan := shape(Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)))
	_hold("pan_left", pan.x < -0.05)
	_hold("pan_right", pan.x > 0.05)
	_hold("pan_up", pan.y < -0.05)
	_hold("pan_down", pan.y > 0.05)
	_hold("turn_left", Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4)
	_hold("turn_right", Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.4)


func _hold(action: String, on: bool) -> void:
	if on:
		Keys.pad_held[action] = true
	else:
		Keys.pad_held.erase(action)


func _input(event: InputEvent) -> void:
	if not (event is InputEventJoypadButton):
		return
	var b: int = event.button_index
	var down: bool = event.pressed
	match b:
		JOY_BUTTON_A:
			_a_down = down
			_click(MOUSE_BUTTON_LEFT, down)
		JOY_BUTTON_B:
			_b_down = down
			_click(MOUSE_BUTTON_RIGHT, down)
		JOY_BUTTON_LEFT_SHOULDER:
			if down:
				_click(MOUSE_BUTTON_WHEEL_DOWN, true)
				_click(MOUSE_BUTTON_WHEEL_DOWN, false)
		JOY_BUTTON_RIGHT_SHOULDER:
			if down:
				_click(MOUSE_BUTTON_WHEEL_UP, true)
				_click(MOUSE_BUTTON_WHEEL_UP, false)
		JOY_BUTTON_START:
			_key(KEY_SPACE, down)
		JOY_BUTTON_BACK:
			_key(KEY_F1, down)
		JOY_BUTTON_X:
			_key(Keys.binds.get("zeus", KEY_Z), down)
		JOY_BUTTON_Y:
			_key(Keys.binds.get("event", KEY_J), down)


func _click(button: MouseButton, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = get_viewport().get_mouse_position()
	e.global_position = e.position
	e.button_mask = (MOUSE_BUTTON_MASK_LEFT if _a_down else 0) | (MOUSE_BUTTON_MASK_RIGHT if _b_down else 0)
	Input.parse_input_event(e)


func _key(key: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.physical_keycode = key
	e.pressed = down
	Input.parse_input_event(e)
