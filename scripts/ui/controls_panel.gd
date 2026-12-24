class_name ControlsPanel
extends PanelContainer
## Options > Controls (v0.4.194): click an action, press a key. Taken keys swap over.

var _waiting := ""
var _buttons := {}   # action -> Button
var _note: Label
var on_close: Callable

func _init() -> void:
	Keys.ensure_loaded()
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	position = Vector2(-330, -330)
	custom_minimum_size = Vector2(660, 660)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	var title := Label.new()
	title.text = "Controls"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	UiArt.titled(title)
	box.add_child(title)
	_note = Label.new()
	_note.text = "Click a key to change it. Arrow keys, Space, Esc and F-keys stay as they are."
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_font_size_override("font_size", 13)
	box.add_child(_note)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	scroll.add_child(grid)
	for row in Keys.ACTIONS:
		var a: String = row[0]
		var l := Label.new()
		l.text = row[1]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_theme_font_size_override("font_size", 13)
		grid.add_child(l)
		var b := Button.new()
		b.custom_minimum_size = Vector2(90, 0)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func(): _wait_for(a))
		grid.add_child(b)
		_buttons[a] = b
	var foot := HBoxContainer.new()
	var reset := Button.new()
	reset.text = "Reset to defaults"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func():
		Keys.reset()
		_waiting = ""
		_refresh())
	foot.add_child(reset)
	var done := Button.new()
	done.text = "Done"
	done.focus_mode = Control.FOCUS_NONE
	done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done.pressed.connect(close)
	foot.add_child(done)
	box.add_child(foot)
	_refresh()

func close() -> void:
	queue_free()
	if on_close.is_valid():
		on_close.call()

func _wait_for(a: String) -> void:
	_waiting = a
	_refresh()

func _refresh() -> void:
	for a in _buttons:
		_buttons[a].text = "press a key" if a == _waiting else (Keys.label(a) if Keys.label(a) != "" else "none")

func _input(event: InputEvent) -> void:
	if _waiting == "" or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	var key: int = event.physical_keycode
	if key == KEY_ESCAPE:
		_waiting = ""
	elif Keys.bind(_waiting, key):
		_note.text = "%s is now %s." % [Keys.action_label(_waiting), Keys.label(_waiting)]
		_waiting = ""
	else:
		_note.text = "%s can't be used: it already has a fixed job." % Keys.key_name(key)
	_refresh()

## Feeds a key press as if typed, for tests.
func press(key: int) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = key
	e.pressed = true
	_input(e)
