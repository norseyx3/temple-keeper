extends Control
## Title screen: three farms to choose from, over a small living field.

var _bg: World
var _cam := Camera3D.new()
var _t := 0.0

func _ready() -> void:
	Prefs.load_once()
	theme = Look.theme()
	_scene()
	var shade := ColorRect.new()
	shade.color = Color(.06, .05, .1, .35)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	var c := CenterContainer.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	add_child(c)
	var v := Look.col(14)
	c.add_child(v)
	var h := Look.heading("First Fruits", 96)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_constant_override("outline_size", 14)
	h.add_theme_color_override("font_outline_color", Color("1d1a26"))
	v.add_child(h)
	var sub := Look.label("A farm at the foot of the mountain, and six gods who are watching it.", 22)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_constant_override("outline_size", 8)
	sub.add_theme_color_override("font_outline_color", Color("1d1a26"))
	v.add_child(sub)
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(p)
	var list := Look.col(8)
	p.add_child(list)
	for i in [1, 2, 3]: list.add_child(_slot_row(i))
	list.add_child(Look.button("Quit", func(): get_tree().quit(), 460))
	var ver := Look.label("v%s  ·  working title  ·  in the world of Temple Keeper" % Prefs.VERSION, 14, Color("d9d2c2"))
	ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE, 14)
	add_child(ver)
	add_child(Sfx.new())

func _slot_row(i: int) -> Control:
	var r := Look.row(8)
	var s := Prefs.load_game(i)
	if s == null:
		r.add_child(Look.button("New farm", _play.bind(i), 460))
		return r
	r.add_child(Look.button("Year %d, %s %d   ·   %d drachmas" % [s.year(), Data.SEASON_NAMES[s.season()], s.day_of_season(), s.coins], _play.bind(i), 372))
	var d := Look.button("Clear", func(): pass, 80)
	d.pressed.connect(func():
		if d.text == "Sure?":
			DirAccess.remove_absolute(Prefs.save_path(i))
			get_tree().reload_current_scene()
		else: d.text = "Sure?")
	r.add_child(d)
	return r

func _play(i: int) -> void:
	Prefs.slot = i
	get_tree().change_scene_to_file("res://main.tscn")

func _scene() -> void:
	var s := State.fresh(11)
	var ks := ["barley", "hyacinth", "narcissus", "anemone", "grapes", "heliotrope", "gourd", "cabbage", "saffron", "pomegranate", "moly", "barley"]
	for y in 4:
		for x in 12:
			var c := Vector2i(8 + x, 10 + y)
			s.map().obj.erase(c)
			s.map().soil[c] = {"wet": true, "crop": ks[x], "age": 99, "picks": 0, "ripe": 0, "ash": false, "dead": false}
	_bg = World.new()
	add_child(_bg)
	_bg.setup(s)
	add_child(_cam)
	_cam.fov = 38
	var sky := Sky3.new()
	add_child(sky)
	sky.set_time(17.6 * 60, "clear", "farm")

func _process(delta: float) -> void:
	_t += delta
	var a := sin(_t * .08) * .35
	var at := Vector3(14, .5, 11.5)
	_cam.position = at + Vector3(sin(a) * 11, 7.5, cos(a) * 11)
	_cam.look_at(at)
	_bg.set_yaw(a)
