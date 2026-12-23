extends Control
## Swaps between the screens: title, new game, a place, a conversation, the Frieze.

var screen: Control
var sound: Node


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	theme = Ui.theme(Game.settings.big_text)
	sound = preload("res://scripts/sound.gd").new()
	add_child(sound)
	Game.toast.connect(_toast)
	_apply_fullscreen()
	if "--selfcheck" in OS.get_cmdline_user_args():
		print("selfcheck: %d people, %d scenes, %d errors, portrait %s" % [Story.daters().size(), Story.scenes.size(), Story.errors.size(), Story.portrait("pyle", "smile") != null])
		get_tree().quit()
		return
	go("title")


func go(kind: String, arg: Variant = null) -> void:
	var next: Control
	match kind:
		"title": next = preload("res://scripts/title.gd").new()
		"create": next = preload("res://scripts/create.gd").new()
		"place": next = preload("res://scripts/place.gd").new()
		"talk": next = preload("res://scripts/talk.gd").new()
		"frieze": next = preload("res://scripts/frieze.gd").new()
		"settings": next = preload("res://scripts/settings.gd").new()
	next.set("main", self)
	if arg != null:
		next.set("arg", arg)
	next.set_anchors_preset(PRESET_FULL_RECT)
	if screen:
		screen.queue_free()
		remove_child(screen)
	screen = next
	add_child(next)
	move_child(next, 0)
	if not Game.settings.calm:
		next.modulate = Color.BLACK
		create_tween().tween_property(next, "modulate", Color.WHITE, .25)


## Plays a scene that belongs to nobody, or a person's next scene, then returns to the place.
func talk(id: String, scene := "") -> void:
	go("talk", {"who": id, "scene": scene})


func _toast(text: String) -> void:
	var l := Ui.title(text, 30)
	add_child(l)
	l.position = Vector2(60, 90)
	var t := create_tween()
	t.tween_property(l, "position:y", 76.0, 1.4)
	t.parallel().tween_property(l, "modulate:a", 0.0, .5).set_delay(1.2)
	t.tween_callback(l.queue_free)


func _apply_fullscreen() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Game.settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


func settings_changed() -> void:
	theme = Ui.theme(Game.settings.big_text)
	sound.refresh()
	_apply_fullscreen()
	Game.save_settings()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.keycode == KEY_F11:
		Game.settings.fullscreen = not Game.settings.fullscreen
		settings_changed()
