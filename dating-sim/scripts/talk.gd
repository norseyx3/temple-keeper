extends Control
## Plays one scene of a story file: words, faces, choices.

var main: Control
var arg := {}            ## {who, scene}
var owner_id := ""
var steps: Array = []
var at := 0
var picks: Array = []     ## the choices on screen
var log_lines: Array[String] = []
var faces := {}           ## id -> TextureRect
var typing := 0.0
var skipping := false
var scene_id := ""
var playing: Control     ## the small game on screen, if any

var back: TextureRect
var name_label: Label
var name_plate := PanelContainer.new()
var text := RichTextLabel.new()
var box := PanelContainer.new()
var choices := VBoxContainer.new()
var more: Label


func _ready() -> void:
	var here: String = Game.s.place
	back = Ui.backdrop(here)
	add_child(back)
	box.add_theme_stylebox_override("panel", Ui.box(Ui.GLAZE, Ui.CLAY, 5, 28))
	box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(Ui.place(box, 60, 610 if Ui.big else 640, 1480, 275 if Ui.big else 230))
	text.bbcode_enabled = true
	text.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(text)
	text.custom_minimum_size.x = 1396
	text.size.x = 1396   # so the first line can be measured before the box is laid out
	name_label = Ui.title("", 36)
	var edge := Ui.box(Ui.GLAZE, Ui.CLAY, 5, 4)
	edge.content_margin_left = 20
	edge.content_margin_right = 20
	name_plate.add_theme_stylebox_override("panel", edge)
	name_plate.mouse_filter = MOUSE_FILTER_IGNORE
	name_plate.add_child(name_label)
	add_child(Ui.place(name_plate, 84, 546 if Ui.big else 584))
	more = Ui.label("▼", Ui.GOLD)
	add_child(Ui.place(more, 1470 if Ui.big else 1484, 826))
	choices.add_theme_constant_override("separation", 12)
	add_child(choices)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	add_child(Ui.place(tools, 1216, 76))
	for t in [["Log", _show_log], ["Skip", func(): skipping = not skipping]]:
		var b := Ui.button(t[0], t[1])
		b.focus_mode = FOCUS_NONE
		b.add_theme_font_size_override("font_size", Ui.fs(20))
		tools.add_child(b)
	tools.position.x = 1560 - tools.get_combined_minimum_size().x
	owner_id = arg.get("who", "")
	scene_id = arg.get("scene", "")
	if scene_id == "":
		scene_id = Game.next_scene(owner_id)
	if owner_id == "":
		Game.s.flags["seen " + scene_id] = 1
	if scene_id.begins_with("heard."):
		Game.s.flags["listened"] = int(Game.s.day)
	if scene_id.begins_with("letter."):
		back.texture = Ui.backdrop("dorm").texture
	if owner_id != "":
		if not ".gift" in scene_id:
			Game.begin_talk(owner_id)
		if ".date" in scene_id:
			Game.s.nectar = maxi(0, int(Game.s.nectar) - 1)
		_face(owner_id, "neutral")
	_enter(scene_id)
	advance()


func _enter(id: String) -> void:
	steps = Story.scenes[id].steps
	at = 0


func _process(d: float) -> void:
	if text.visible_ratio < 1.0:
		typing += d * Game.settings.text_speed
		text.visible_characters = int(typing)
		if skipping:
			text.visible_ratio = 1.0
	elif skipping and picks.is_empty() and playing == null:
		advance()
	more.visible = playing == null and text.visible_ratio >= 1.0 and picks.is_empty()


func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree() or has_node("Log") or playing:
		return
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if click or e.is_action_pressed("ui_accept"):
		accept_event()
		tap()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_9:
		var n: int = e.keycode - KEY_1
		if n < picks.size() and text.visible_ratio >= 1.0:
			pick(picks[n])


func tap() -> void:
	if text.visible_ratio < 1.0:
		text.visible_ratio = 1.0
	elif picks.is_empty():
		advance()


## Runs steps until there is something to read or choose.
func advance() -> void:
	while at < steps.size():
		var st: Dictionary = steps[at]
		at += 1
		match st.op:
			"say":
				_say(st)
				# A choice right after a line is shown together with it.
				if at < steps.size() and steps[at].op == "menu":
					_menu(steps[at])
				return
			"menu":
				_menu(st)
				return
			"jump": at = st.to
			"unless":
				if not Game.test(st.cond, owner_id):
					at = st.to
			"goto": _enter(st.args[0])
			"bg":
				back.texture = Ui.backdrop(st.args[0]).texture
				main.sound.tune(st.args[0])
			"show": _face(st.args[0], st.args[1] if st.args.size() > 1 else "neutral")
			"hide":
				if faces.has(st.args[0]):
					faces[st.args[0]].queue_free()
					faces.erase(st.args[0])
			"sound": main.sound.play(st.args[0])
			"game":
				_play(st.args[0])
				return
			"needs": pass
			"shake": _shake()
			"place": Game.s.place = st.args[0]
			"finish": Game.s.finished = true
			"end": at = steps.size()
			_:
				Game.apply(st.op, st.args, owner_id)
				if st.op == "ending":
					_banner(st.args[0])
	_done()


## A small game on top of the scene. The story goes on afterwards, and can ask about `result`.
func _play(kind: String) -> void:
	playing = load("res://scripts/games/%s.gd" % kind).new()
	playing.who = owner_id
	playing.main = main
	box.visible = false
	name_plate.visible = false
	add_child(playing)
	playing.finished.connect(func(r: int):
		Game.s.flags["result"] = r
		playing.queue_free()
		playing = null
		box.visible = true
		advance())


func bot() -> void:
	if playing:
		playing.bot()
	else:
		tap()


func _done() -> void:
	set_process(false)
	if owner_id != "" and ".date" in scene_id:
		Game.s.flags["dates " + owner_id] = int(Game.s.flags.get("dates " + owner_id, 0)) + 1
		Game.save()
	elif owner_id != "" and not ".gift" in scene_id:
		Game.end_talk(owner_id)
	else:
		Game.save()
	main.go("place")


func _say(st: Dictionary) -> void:
	var line := Game.fill(st.text)
	var who: String = st.who
	name_label.text = Game.s.name if who == "you" else (Story.people[who].name if who != "" else "")
	name_label.add_theme_color_override("font_color", Color(Story.people[who].get("color", "e6b63c")) if Story.people.has(who) else Ui.CREAM)
	name_plate.visible = name_label.text != ""
	name_plate.reset_size()
	text.text = _emphasis(line) if who != "" else "[i]%s[/i]" % line.replace("*", "")
	_fit()
	text.visible_characters = 0
	typing = 0.0
	if who != "" and who != "you":
		_face(who, st.mood)
	for id in faces:
		faces[id].modulate = Color.WHITE if who in ["", "you", id] else Color(.62, .56, .56)
	log_lines.append(("[color=#e6b63c]%s[/color]  " % name_label.text if who != "" else "") + text.text)


## Long lines get smaller letters rather than running out of the box.
func _fit() -> void:
	var size_now := 42 if Ui.big else 31
	while true:
		for n in ["normal_font_size", "italics_font_size"]:
			text.add_theme_font_size_override(n, size_now)
		if size_now <= 24 or text.get_content_height() <= box.custom_minimum_size.y - 56:
			return
		size_now -= 2


static func _emphasis(t: String) -> String:
	var parts := t.split("*")
	var out := ""
	for i in parts.size():
		out += parts[i] if i % 2 == 0 else "[i]%s[/i]" % parts[i]
	return out


## The person this scene is about stands on the right; company stands on the left, facing them.
func _face(id: String, mood: String) -> void:
	var r: TextureRect = faces.get(id)
	if r == null:
		r = TextureRect.new()
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.mouse_filter = MOUSE_FILTER_IGNORE
		var left: bool = owner_id != "" and id != owner_id or owner_id == "" and faces.size() % 2 == 1
		if Story.people[id].get("side", "") == "right":
			left = false
		r.flip_h = left
		add_child(Ui.place(r, 120 if left else 860, 62, 640, 800))
		move_child(r, box.get_index())
		faces[id] = r
		if not Game.settings.calm:
			r.modulate.a = 0
			r.position.x += -40 if left else 40
			var t := create_tween().set_parallel()
			t.tween_property(r, "modulate:a", 1.0, .25)
			t.tween_property(r, "position:x", r.position.x + (40 if left else -40), .3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if mood != "" or r.texture == null:
		r.texture = Story.portrait(id, mood if mood != "" else "neutral")


func _menu(st: Dictionary) -> void:
	Ui.clear(choices)
	picks = []
	for o in st.options:
		var ok: bool = o.need == "" or Game.test(o.need, owner_id)
		if not ok and not _is_virtue(o.need):
			continue
		var b := Ui.button("%d.  %s" % [picks.size() + 1, Game.fill(o.text).replace("*", "")] if ok else "%s  (needs %s)" % [Game.fill(o.text).replace("*", ""), _need_words(o.need)], pick.bind(o))
		b.disabled = not ok
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 860 if Ui.big else 700
		choices.add_child(b)
		if ok:
			picks.append(o)
	choices.reset_size()
	choices.position = Vector2(60, (532 if Ui.big else 568) - choices.get_combined_minimum_size().y)
	if choices.get_child_count():
		Ui.focus(choices.get_child(0))


## Only choices locked by one of your virtues are shown greyed out; the rest stay secret.
static func _is_virtue(need: String) -> bool:
	return need.get_slice(" ", 0) in Story.VIRTUES and not " and " in need


static func _need_words(need: String) -> String:
	return "%s %s" % [need.get_slice(" ", 0).capitalize(), need.get_slice(" ", 2)]


func pick(o: Dictionary) -> void:
	main.sound.play("click")
	log_lines.append("[color=#c26b38]> %s[/color]" % Game.fill(o.text).replace("*", ""))
	picks = []
	Ui.clear(choices)
	at = o.goto
	advance()


func _banner(kind: String) -> void:
	main.sound.play(kind)
	var words: String = ({"love": "%s love you", "friend": "%s are your friends", "spurned": "%s are done with you"} if " and " in Story.people[owner_id].name else {"love": "%s loves you", "friend": "%s is your friend", "spurned": "%s is done with you"})[kind] % Story.people[owner_id].name
	var l := Ui.title(words, 62, Ui.KIND[kind].lightened(.2))
	add_child(l)
	l.position = Vector2(800 - l.get_combined_minimum_size().x / 2, 250)
	var t := create_tween()
	t.tween_interval(2.4)
	t.tween_property(l, "modulate:a", 0.0, .8)
	t.tween_callback(l.queue_free)


func _shake() -> void:
	if Game.settings.calm:
		return
	var t := create_tween()
	for i in 8:
		t.tween_property(self, "position", Vector2(randf_range(-9, 9), randf_range(-9, 9)), .04)
	t.tween_property(self, "position", Vector2.ZERO, .04)


func _show_log() -> void:
	if has_node("Log"):
		return
	var p := PanelContainer.new()
	p.name = "Log"
	add_child(Ui.place(p, 160, 100, 1280, 700))
	var v := VBoxContainer.new()
	p.add_child(v)
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.scroll_following = true
	r.size_flags_vertical = SIZE_EXPAND_FILL
	r.text = "\n\n".join(log_lines)
	v.add_child(r)
	var b := Ui.button("Close", func(): p.name = "Closing"; p.queue_free())
	v.add_child(b)
	b.grab_focus()
