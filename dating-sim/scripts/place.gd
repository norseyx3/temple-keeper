extends Control
## One place in the temple. People stand in it; things wait to be noticed.

var main: Control
var tip := PanelContainer.new()
var tip_text := Label.new()
var last_day := -1


func _ready() -> void:
	if Game.s.finished and not Game.s.flags.has("finale_seen"):
		Game.s.flags["finale_seen"] = 1
	_build()


func _build() -> void:
	Ui.clear(self)
	var here: String = Game.s.place
	main.sound.tune(here)
	add_child(Ui.backdrop(here))
	for p in Story.at_place(here):
		_add_person(p)
	_top_bar(here)
	_map(here)
	tip = PanelContainer.new()
	tip_text = Label.new()
	tip.add_child(tip_text)
	tip.mouse_filter = MOUSE_FILTER_IGNORE
	tip.visible = false
	add_child(tip)
	if here == "dorm":
		add_child(Ui.place(Ui.button("Sleep until morning", _sleep), 640, 700, 320))
	var gossip := Game.overheard(here)
	if gossip != "":
		add_child(Ui.place(Ui.button("Listen: someone is talking", func(): main.sound.play("click"); main.talk("", gossip), "Costs no nectar. Once a day."), 30, 164))
	if here == "throne" and Game.lamps() >= Game.LAMPS_TO_FINISH and not Game.s.flags.has("finale_seen"):
		add_child(Ui.place(Ui.button("Light the festival lamps", func(): Game.s.flags["finale_seen"] = 1; main.talk("", "finale")), 600, 700, 400))


func _add_person(p: Dictionary) -> void:
	var v := []
	for n in String(p.get("spot", "600 200 400 500")).split(" ", false):
		v.append(float(n))
	var b := TextureButton.new()
	add_child(Ui.place(b, v[0], v[1], v[2], v[3]))
	var known: bool = Game.value(p.id + ".met", "")
	if p.get("kind", "") == "thing":
		# Things are already painted into the place, so only their waking spark is drawn.
		var spark := preload("res://scripts/spark.gd").new()
		spark.lit = Game.can_talk(p.id) and Game.next_scene(p.id) != ""
		spark.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(Ui.place(spark, v[2] / 2 - 30, v[3] / 2 - 30, 60, 60))
		b.mouse_entered.connect(func(): spark.scale = Vector2(1.35, 1.35))
		b.mouse_exited.connect(func(): spark.scale = Vector2.ONE)
	else:
		b.texture_normal = Story.portrait(p.id, "neutral")
		b.texture_hover = Story.portrait(p.id, "smile")
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT
		b.flip_h = p.get("faces", "left") == "right"
		if not Game.can_talk(p.id) and Game.person(p.id).ending == "":
			b.modulate = Color(.72, .66, .66)
	b.mouse_entered.connect(_show_tip.bind(p, b, known))
	b.mouse_exited.connect(func(): tip.visible = false)
	b.focus_entered.connect(_show_tip.bind(p, b, known))
	b.pressed.connect(_talk.bind(p))


func _show_tip(p: Dictionary, b: Control, known: bool) -> void:
	var q := Game.person(p.id)
	var text: String = "%s, %s\n%s" % [p.name, p.get("title", ""), p.get("pronouns", "")] if known else p.get("glimpse", "Someone new")
	if q.ending != "":
		text += "\n" + {"love": "In love with you", "friend": "Your friend", "spurned": "Not speaking kindly of you"}[q.ending]
	elif not Game.can_talk(p.id):
		text += "\nTomorrow, perhaps"
	tip_text.text = text
	tip.visible = true
	tip.reset_size()
	tip.position = Vector2(clampf(b.position.x + b.size.x / 2 - tip.size.x / 2, 20, 1580 - tip.size.x), clampf(b.position.y - tip.size.y - 6, 74, 640))


func _talk(p: Dictionary) -> void:
	main.sound.play("click")
	if Game.next_scene(p.id) == "":
		Game.toast.emit("%s has nothing more to say for now." % p.name)
	elif not Game.can_talk(p.id):
		Game.toast.emit("You have already spoken today. Sleep on it.")
	elif Game.person(p.id).ending == "" and int(Game.s.nectar) <= 0:
		Game.toast.emit("The nectar is gone for today. Sleep in the Dormitory.")
	elif Game.next_date(p.id) != "" and int(Game.s.nectar) > 0:
		_ask(p)
	else:
		main.talk(p.id)


## Somebody close to you: talk, or go out for the evening?
func _ask(p: Dictionary) -> void:
	tip.visible = false
	var shade := ColorRect.new()
	shade.color = Color(Ui.INK, .5)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()
	shade.add_child(Ui.place(panel, 550, 280, 500))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	v.add_child(Ui.title(p.name, 40, Color(p.get("color", "e6b63c"))))
	var chat := Ui.button("Talk", func(): main.talk(p.id))
	v.add_child(chat)
	v.add_child(Ui.button("Go out together (1 drop)", func(): main.talk(p.id, Game.next_date(p.id))))
	v.add_child(Ui.button("Not now", shade.queue_free))
	Ui.focus(chat)


func _top_bar(here: String) -> void:
	var name_label := Ui.title(Story.PLACES[here], 40)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", Ui.box(Color(Ui.GLAZE, .96), Ui.CLAY, 4, 10))
	plate.add_child(name_label)
	add_child(Ui.place(plate, 30, 76))
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 22)
	var panel := PanelContainer.new()
	panel.add_child(bar)
	add_child(panel)
	bar.add_child(Ui.label("Day %d" % int(Game.s.day)))
	var drops := preload("res://scripts/drops.gd").new()
	drops.full = int(Game.s.nectar)
	drops.custom_minimum_size = Vector2(Game.NECTAR * 28, 34)
	drops.tooltip_text = "Nectar. Each conversation takes one drop. Sleep to refill."
	bar.add_child(drops)
	bar.add_child(Ui.label("Lamps %d of %d" % [mini(Game.lamps(), Game.LAMPS_TO_FINISH), Game.LAMPS_TO_FINISH], Ui.GOLD))
	bar.add_child(Ui.button("Frieze", func(): main.go("frieze")))
	bar.add_child(Ui.button("Settings", func(): main.go("settings", "place")))
	bar.add_child(Ui.button("Title", func(): Game.save(); main.go("title")))
	panel.reset_size()
	panel.position = Vector2(1570 - panel.get_combined_minimum_size().x, 76)


## The strip of places along the bottom, with a mark where someone can still talk today.
func _map(here: String) -> void:
	var panel := PanelContainer.new()
	add_child(Ui.place(panel, 20, 768, 1560))
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	var tight := Ui.box(Color(Ui.GLAZE, .96), Ui.CLAY, 4, 8)
	panel.add_theme_stylebox_override("panel", tight)
	panel.add_child(grid)
	for id in Story.PLACES:
		var waiting := Story.at_place(id).filter(func(p): return Game.can_talk(p.id) and Game.next_scene(p.id) != "" and Game.person(p.id).ending == "").size()
		var b := Ui.button(Story.PLACES[id] + ("  •" if waiting else ""), _travel.bind(id), "%d waiting to talk" % waiting if waiting else "")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 21)
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, Ui.box(Ui.CLAY.darkened(.35) if id == here else Ui.INK, Ui.GOLD if id == here or st == "hover" else Color("5a4030"), 2, 6))
		grid.add_child(b)
		if id == here:
			Ui.focus(b)


func _travel(id: String) -> void:
	main.sound.play("step")
	Game.s.place = id
	Game.save()
	_build()


func _sleep() -> void:
	Game.sleep()
	main.sound.play("sleep")
	var veil := ColorRect.new()
	veil.color = Color(.05, .03, .06, 0)
	veil.set_anchors_preset(PRESET_FULL_RECT)
	add_child(veil)
	var t := create_tween()
	t.tween_property(veil, "color:a", 1.0, .5)
	t.tween_callback(_wake)


func _wake() -> void:
	Game.toast.emit("Day %d" % int(Game.s.day))
	var letter := Game.waiting("letter.")
	if letter != "":
		main.talk("", letter)
	else:
		_build()
