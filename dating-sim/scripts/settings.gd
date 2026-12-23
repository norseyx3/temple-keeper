extends Control

var main: Control
var arg := "title"


func _ready() -> void:
	add_child(Ui.backdrop("dorm"))
	var panel := PanelContainer.new()
	add_child(Ui.place(panel, 400, 130, 800))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)
	v.add_child(Ui.title("Settings", 44))
	_slider(v, "Text speed", "text_speed", 15, 160)
	_slider(v, "Music", "music", 0, 1)
	_slider(v, "Sounds", "sounds", 0, 1)
	_tick(v, "Bigger text", "big_text")
	_tick(v, "Calm mode (no fades or shaking)", "calm")
	_tick(v, "Full screen (F11)", "fullscreen")
	var back := Ui.button("Back", func(): main.go(arg))
	v.add_child(back)
	back.grab_focus.call_deferred()


func _slider(v: Control, text: String, key: String, lo: float, hi: float) -> void:
	var row := HBoxContainer.new()
	var l := Ui.label(text)
	l.custom_minimum_size.x = 240
	row.add_child(l)
	var h := HSlider.new()
	h.min_value = lo
	h.max_value = hi
	h.step = (hi - lo) / 20
	h.value = Game.settings[key]
	h.size_flags_horizontal = SIZE_EXPAND_FILL
	h.size_flags_vertical = SIZE_SHRINK_CENTER
	h.value_changed.connect(func(x): Game.settings[key] = x; main.settings_changed())
	row.add_child(h)
	v.add_child(row)


func _tick(v: Control, text: String, key: String) -> void:
	var c := CheckButton.new()
	c.text = text
	c.button_pressed = Game.settings[key]
	c.toggled.connect(func(on): Game.settings[key] = on; main.settings_changed())
	v.add_child(c)
