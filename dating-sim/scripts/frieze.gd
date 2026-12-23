extends Control
## Everyone there is to meet, painted as a frieze. Unmet people are black silhouettes.

var main: Control


func _ready() -> void:
	add_child(Ui.backdrop("gallery"))
	var shade := ColorRect.new()
	shade.color = Color(Ui.INK, .72)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	add_child(shade)
	add_child(Ui.place(Ui.title("The Frieze", 52), 60, 74))
	var s := Game.s
	add_child(Ui.place(Ui.label("Loves %d    Friends %d    Spurned %d        Courage %d    Wit %d    Warmth %d    Mischief %d" % [Game.count_endings("love"), Game.count_endings("friend"), Game.count_endings("spurned"), s.courage, s.wit, s.warmth, s.mischief], Ui.CREAM), 64, 150))
	var back := Ui.button("Back", func(): main.go("place"))
	add_child(Ui.place(back, 1420, 84, 120))
	back.grab_focus.call_deferred()
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(Ui.place(scroll, 60, 204, 1490, 670))
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(grid)
	for p in Story.daters():
		grid.add_child(_card(p))


func _card(p: Dictionary) -> Control:
	var met: bool = Game.value(p.id + ".met", "")
	var q := Game.person(p.id)
	var edge: Color = Ui.KIND.get(q.ending, Color("5a4030"))
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(232, 320)
	var b := Ui.box(Ui.CLAY.darkened(.25) if met else Color("4a2c20"), edge, 5, 8)
	panel.add_theme_stylebox_override("panel", b)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var clip := Control.new()
	clip.clip_contents = true
	clip.custom_minimum_size = Vector2(200, 205)
	v.add_child(clip)
	var t := TextureRect.new()
	t.texture = Story.portrait(p.id, {"love": "smile", "friend": "laugh", "spurned": "angry"}.get(q.ending, "neutral"))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if not met:
		t.modulate = Color(0, 0, 0)
	clip.add_child(Ui.place(t, -2, 0, 208, 260))
	var n := Ui.label(p.name if met else "?", Ui.CREAM, 24)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var line: String = {"love": "In love", "friend": "Friends", "spurned": "Spurned"}.get(q.ending, "")
	if line == "":
		line = p.get("pronouns", "") if met else Story.PLACES[p.place]
	var sub := Ui.label(line, edge.lightened(.35) if q.ending != "" else Ui.DIM, 19)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	panel.tooltip_text = p.get("blurb", "") if met else "Not met yet"
	return panel
