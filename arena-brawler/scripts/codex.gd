class_name Codex
## The book of everybody: who they are and the story they are best known for. The stories are in codex.txt, which anybody can edit.
const BOOK := "res://codex.txt"
static var tales := {}           # champion -> {"text", "from"}
static var last := ""

static func read() -> Dictionary:
	if tales: return tales
	var h := ""; var text := FileAccess.get_file_as_string(BOOK)
	for line in text.split("\n"):
		line = line.strip_edges()
		if line.begins_with("== "): h = line.substr(3).strip_edges(); tales[h] = {"text": "", "from": ""}
		elif h == "" or line.begins_with("#"): continue
		elif line.begins_with("~"): tales[h].from = line.substr(1).strip_edges()
		elif line == "": tales[h].text += "\n\n" if tales[h].text != "" and not tales[h].text.ends_with("\n\n") else ""
		else: tales[h].text += ("" if tales[h].text == "" or tales[h].text.ends_with("\n") else " ") + line
	for k in tales: tales[k].text = tales[k].text.strip_edges()
	return tales

static func open(m: Node, back: Callable) -> void:
	read(); var now: Array = [last if last in Heroes.ORDER else m.pick]
	var c: Control = m.blank(m.DUSK); var all: BoxContainer = m.column(14); all.set_anchors_preset(Control.PRESET_FULL_RECT); all.offset_left = 50; all.offset_right = -50; all.offset_top = 26; all.offset_bottom = -26; c.add_child(all)
	var mid: BoxContainer = m.row(30); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; all.add_child(mid)
	var left: BoxContainer = m.column(10); mid.add_child(left); left.add_child(Look.label("Codex", 38, Look.GOLD, Look.title_font))
	var find: Finder = Finder.new().setup(m, 280); left.add_child(find)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.follow_focus = true; sc.custom_minimum_size.x = 8 * 68 + 22; left.add_child(sc)
	var grid := HFlowContainer.new(); grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6); grid.custom_minimum_size.x = 8 * 68
	var edge := MarginContainer.new(); edge.add_theme_constant_override("margin_left", 8); edge.add_theme_constant_override("margin_top", 6); sc.add_child(edge); edge.add_child(grid)   # room for the role signs that stick out of the tiles
	var right := MarginContainer.new(); right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid.add_child(right); var tiles := {}
	var turn := func(h: String) -> void:
		now[0] = h; last = h
		for k in tiles: Look.style(tiles[k], k == h)
		for k in right.get_children(): k.queue_free()
		right.add_child(leaf(m, h))
	for h: String in Heroes.by_name():
		var b: Button = m._tile(h, 62); tiles[h] = b; grid.add_child(b); b.pressed.connect(func(): turn.call(h))
	find.tiles = tiles
	find.changed.connect(func(shown: Array): if shown.size() == 1 and shown[0] != now[0]: turn.call(shown[0]))   # only one fits: that is who you were looking for
	var step := func(by: int) -> void:   # through everybody the search has left
		var on := Heroes.by_name().filter(func(h): return tiles[h].visible)
		if on: turn.call(on[posmod(on.find(now[0]) + by if now[0] in on else 0, on.size())]); sc.ensure_control_visible(tiles[now[0]])
	var foot: BoxContainer = m.row(12); all.add_child(foot); foot.add_child(Look.button("Back", back, 22, 130)); var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp)
	foot.add_child(Look.button("Previous", func(): step.call(-1), 20, 130)); foot.add_child(Look.button("Next", func(): step.call(1), 20, 130))
	foot.add_child(Look.button("Try in practice", func(): m.pick = now[0]; Settings.hero = now[0]; Settings.save(); m.go(now[0], true), 20, 200))
	turn.call(now[0]); m.show_page(c); m.first_focus(tiles[now[0]])
	sc.ready.connect(func(): sc.ensure_control_visible.call_deferred(tiles[now[0]]), CONNECT_ONE_SHOT)

static func leaf(m: Node, h: String) -> Control:   # one champion's page of the book
	var d: Dictionary = Heroes.DATA[h]; var tale: Dictionary = read().get(h, {"text": "", "from": ""}); var r: BoxContainer = m.row(22)
	var pic: BoxContainer = m.column(4); pic.custom_minimum_size.x = 390; r.add_child(pic)
	var show_ := Control.new(); show_.size_flags_vertical = Control.SIZE_EXPAND_FILL; show_.clip_contents = true; pic.add_child(show_)
	var halo := ColorRect.new(); var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = m.HALO; hm.set_shader_parameter("col", d.color); halo.material = hm; halo.set_anchors_preset(Control.PRESET_FULL_RECT); halo.mouse_filter = Control.MOUSE_FILTER_IGNORE; show_.add_child(halo)
	var st := Stage.new(h, 370, 520); st.eye.size *= 1.5; for x: Node3D in st.plinth: x.scale *= Vector3(0.86, 1, 0.86)
	st.material = _soft(); st.set_anchors_preset(Control.PRESET_FULL_RECT); st.custom_minimum_size = Vector2.ZERO; show_.add_child(st)
	var under := Look.label("No. %d" % Heroes.number(h), 16, Look.DIM); under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pic.add_child(under)
	var box := Look.panel(26); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(box); var v: BoxContainer = m.column(6); box.add_child(v)
	var nm: BoxContainer = m.row(12); v.add_child(nm); nm.add_child(Look.label(d.name, 44, d.color.lightened(0.25), Look.title_font))
	v.add_child(Look.label(d.title, 20, Look.GOLD))
	var tag: BoxContainer = m.row(8); v.add_child(tag); tag.add_child(Icons.role_badge(d.role, 26)); tag.add_child(Look.label("%s  ·  %s" % [d.role, d.from if d.from == Heroes.pantheon(h) else "%s (%s)" % [d.from, Heroes.pantheon(h)]], 17, Look.DIM))
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	var words := Look.label(tale.text, 19, Look.CREAM); words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; words.size_flags_horizontal = Control.SIZE_EXPAND_FILL; words.add_theme_constant_override("line_spacing", 5); sc.add_child(words)
	if tale.from: var f := Look.label("From: " + tale.from, 15, Look.DIM); f.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(f)
	return r

static func _soft() -> ShaderMaterial:   # wings and spears wider than the page fade out at its edge
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type canvas_item; void fragment() { vec2 e = min(UV, 1.0 - UV); COLOR = texture(TEXTURE, UV); COLOR.a *= smoothstep(0.0, 0.09, e.x) * smoothstep(0.0, 0.05, e.y); }"; return m
