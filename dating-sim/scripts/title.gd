extends Control

var main: Control


func _ready() -> void:
	main.sound.tune("title")
	add_child(Ui.backdrop("rooftop"))
	for spec in [["asterion", 1010, 170], ["ligeia", 1230, 230]]:
		var t := TextureRect.new()
		t.texture = Story.portrait(spec[0], "smile")
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		add_child(Ui.place(t, spec[1] - 80, spec[2], 600, 750))
	add_child(Ui.place(Ui.title("Votive Hearts", 104), 90, 120))
	add_child(Ui.place(Ui.label("Love a god. Love a monster. Love the furniture.", Ui.CREAM, 32), 100, 262))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	add_child(Ui.place(v, 100, 340, 560))
	for n in [1, 2, 3]:
		var d := Game.peek(n)
		var row := HBoxContainer.new()
		var text := "New game" if n == 1 else "New game (space %d)" % n
		if not d.is_empty():
			text = "%s, day %d" % [d.name, int(d.day)]
		var b := Ui.button(text, _pick.bind(n, d.is_empty()))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(b)
		if not d.is_empty():
			var x := Button.new()
			x.text = "Erase"
			x.pressed.connect(_erase.bind(n, x))
			row.add_child(x)
		v.add_child(row)
		if n == 1:
			Ui.focus(b)
	v.add_child(Ui.button("Settings", func(): main.go("settings", "title")))
	if not OS.has_feature("web"):
		v.add_child(Ui.button("Quit", func(): get_tree().quit()))
	add_child(Ui.place(Ui.label("Version %s" % ProjectSettings.get_setting("application/config/version"), Ui.DIM, 20), 100, 850))


func _pick(n: int, empty: bool) -> void:
	main.sound.play("click")
	Game.slot = n
	if empty:
		main.go("create")
	elif Game.load_slot(n):
		main.go("place")


## Erasing takes two presses, so a slip can't lose a game.
func _erase(n: int, b: Button) -> void:
	if b.text == "Erase":
		b.text = "Really?"
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.path(n)))
	main.go("title")
