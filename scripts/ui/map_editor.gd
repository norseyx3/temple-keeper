extends Control
## The Map Builder (v0.4.144): paint a temple map from above, save it, test-play it, and
## share it as a .tkmap file or as text on the clipboard. See MapFile for the format.

const MAIN_SCRIPT := preload("res://scripts/main.gd")
const BG := Color(0.07, 0.06, 0.06)
const TILE_TOOLS := [
	["Rock", Tiles.ROCK], ["Bedrock", Tiles.BEDROCK], ["Gold", Tiles.GOLD], ["Orichalcum", Tiles.ORICHALCUM],
	["Dug floor", Tiles.DIRT], ["Water", Tiles.WATER], ["Claimed floor", Tiles.CLAIMED], ["Fortified wall", Tiles.FORTIFIED],
]
const MARKER_TOOLS := ["Z", "P", "3", "4", "G", "r", "h", "a", "s", "k", "m"]
const MIRRORS := ["No mirror", "Mirror left-right", "Mirror top-bottom", "Mirror both", "Rotate (2 players)"]

static var current := {}   # the map being edited; kept while you test-play it

var d := {}
var tool: Variant = Tiles.ROCK    # a tile type (int), a marker letter (String), or "erase"
var brush := 1
var mirror := 0
var cell_px := 12.0
var offset := Vector2(20, 20)
var _undo: Array = []
var _redo: Array = []
var _painting := false
var _paint_button := MOUSE_BUTTON_LEFT
var _rect_start := Vector2i(-1, -1)
var _panning := false
var _hover := Vector2i(-1, -1)
var _canvas: Control
var _status: Label
var _problems: Label
var _fields := {}
var _tool_buttons := {}
var _popup: Control


func _ready() -> void:
	Engine.time_scale = 1.0
	Settings.ensure_loaded()
	UiArt.apply(get_tree())
	anchor_right = 1.0
	anchor_bottom = 1.0
	d = current if not current.is_empty() else MapFile.blank()
	var bg := ColorRect.new()
	bg.color = BG
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	add_child(bg)
	var root := HBoxContainer.new()
	root.anchor_right = 1.0
	root.anchor_bottom = 1.0
	add_child(root)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(300, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 8)
	scroll.add_child(pad)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(276, 0)
	col.add_theme_constant_override("separation", 5)
	pad.add_child(col)
	_build_panel(col)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	_canvas = Control.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_canvas_input)
	right.add_child(_canvas)
	_status = Label.new()
	_status.add_theme_color_override("font_color", Color(0.8, 0.78, 0.7))
	right.add_child(_status)
	_load_fields()
	_select_tool(Tiles.ROCK)
	_fit.call_deferred()
	_refresh()


# ---------- side panel ----------

func _build_panel(col: VBoxContainer) -> void:
	var title := Label.new()
	title.text = "MAP BUILDER"
	title.add_theme_font_size_override("font_size", 26)
	UiArt.titled(title)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
	col.add_child(title)
	var top := HBoxContainer.new()
	col.add_child(top)
	var play := Button.new()
	play.text = "Test play"
	play.add_theme_font_size_override("font_size", 18)
	play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play.pressed.connect(test_play)
	top.add_child(play)
	var save := Button.new()
	save.text = "Save"
	save.add_theme_font_size_override("font_size", 18)
	save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save.pressed.connect(_save)
	top.add_child(save)
	_problems = Label.new()
	_problems.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_problems.custom_minimum_size = Vector2(270, 0)
	col.add_child(_problems)
	for f in [["name", "Name"], ["author", "Made by"], ["about", "About"]]:
		var e := LineEdit.new()
		e.placeholder_text = f[1]
		e.text_changed.connect(func(t): d[f[0]] = t)
		col.add_child(e)
		_fields[f[0]] = e
	_fields["level"] = _spin(col, "Temple level (toughness)", 1, 9, 1, func(v): d["level"] = int(v))
	_fields["faith"] = _spin(col, "Starting Faith", 0, 100000, 100, func(v): d["faith"] = int(v))
	var biome_row := HBoxContainer.new()
	var biome_l := Label.new()
	biome_l.text = "Biome"
	biome_l.custom_minimum_size = Vector2(120, 0)
	biome_row.add_child(biome_l)
	var biome_opt := OptionButton.new()
	for b in Biomes.LIST:
		biome_opt.add_item(Biomes.NAMES[b])
	biome_opt.focus_mode = Control.FOCUS_NONE
	biome_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	biome_opt.item_selected.connect(func(i): d["biome"] = Biomes.LIST[i])
	biome_row.add_child(biome_opt)
	col.add_child(biome_row)
	_fields["biome"] = biome_opt
	var rules_row := HBoxContainer.new()   # challenge rules for challenge maps (v0.4.275)
	var rules_l := Label.new()
	rules_l.text = "Rules"
	rules_l.custom_minimum_size = Vector2(120, 0)
	rules_row.add_child(rules_l)
	var rules_opt := OptionButton.new()
	rules_opt.add_item("Normal")
	for id in Challenges.LIST:
		rules_opt.add_item(Challenges.LIST[id]["name"])
	rules_opt.focus_mode = Control.FOCUS_NONE
	rules_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rules_opt.tooltip_text = "Play this map with a challenge's rules: hold out, race the clock, a glass Throne..."
	rules_opt.item_selected.connect(func(i): d["rules"] = "" if i == 0 else Challenges.LIST.keys()[i - 1])
	rules_row.add_child(rules_opt)
	col.add_child(rules_row)
	_fields["rules"] = rules_opt
	var mode_row := HBoxContainer.new()
	var mode_l := Label.new()
	mode_l.text = "Mode"
	mode_l.custom_minimum_size = Vector2(120, 0)
	mode_row.add_child(mode_l)
	var mode_opt := OptionButton.new()
	for m in MapFile.MODES:
		mode_opt.add_item(MapFile.MODE_NAMES[m])
	mode_opt.focus_mode = Control.FOCUS_NONE
	mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_opt.tooltip_text = "Which kind of game the map is for. PvP maps place Start 3 and 4 for more players.\nSolo play treats extra starts as empty temple sites until multiplayer arrives."
	mode_opt.item_selected.connect(func(i): d["mode"] = MapFile.MODES.keys()[i]; _refresh())
	mode_row.add_child(mode_opt)
	col.add_child(mode_row)
	_fields["mode"] = mode_opt
	var size_row := HBoxContainer.new()
	var sl := Label.new()
	sl.text = "Size"
	size_row.add_child(sl)
	var ws := SpinBox.new()
	ws.min_value = MapFile.MIN_SIZE
	ws.max_value = MapFile.MAX_SIZE
	size_row.add_child(ws)
	var hs := SpinBox.new()
	hs.min_value = MapFile.MIN_SIZE
	hs.max_value = MapFile.MAX_SIZE
	size_row.add_child(hs)
	var rs := Button.new()
	rs.text = "Resize"
	rs.pressed.connect(func(): resize_map(int(ws.value), int(hs.value)))
	size_row.add_child(rs)
	col.add_child(size_row)
	_fields["w"] = ws
	_fields["h"] = hs

	_heading(col, "Paint")
	var grid := GridContainer.new()
	grid.columns = 2
	col.add_child(grid)
	for t in TILE_TOOLS:
		_tool_button(grid, t[0], t[1])
	_heading(col, "Place")
	var grid2 := GridContainer.new()
	grid2.columns = 2
	col.add_child(grid2)
	for k in MARKER_TOOLS:
		_tool_button(grid2, MapFile.MARKERS[k][0].replace(" (your start)", ""), k)
	_tool_button(grid2, "Remove placed", "erase")

	var brow := HBoxContainer.new()
	var bl := Label.new()
	bl.text = "Brush"
	brow.add_child(bl)
	var bopt := OptionButton.new()
	for n in [1, 3, 5, 9]:
		bopt.add_item("%d x %d" % [n, n])
	bopt.item_selected.connect(func(i): brush = [1, 3, 5, 9][i])
	brow.add_child(bopt)
	col.add_child(brow)
	var mopt := OptionButton.new()
	for n in MIRRORS:
		mopt.add_item(n)
	mopt.tooltip_text = "Paint both halves at once, for fair two-player maps."
	mopt.item_selected.connect(func(i): mirror = i)
	col.add_child(mopt)

	_heading(col, "Map")
	var g3 := GridContainer.new()
	g3.columns = 2
	col.add_child(g3)
	_action(g3, "New", func(): _set_map(MapFile.blank(int(d["width"]), int(d["height"]))))
	_action(g3, "Random temple", _random_temple)
	_action(g3, "Open...", _open_list)
	_action(g3, "Fit to screen", func(): _fit(); _canvas.queue_redraw())
	_action(g3, "Copy as text", _copy)
	_action(g3, "Paste text", _paste)
	_action(g3, "Undo (Ctrl+Z)", undo)
	_action(g3, "Redo (Ctrl+Y)", redo)
	_action(g3, "Maps folder", func(): DirAccess.make_dir_recursive_absolute(MapFile.USER_DIR); OS.shell_open(ProjectSettings.globalize_path(MapFile.USER_DIR)))
	_action(g3, "Title screen", func(): current = d; get_tree().change_scene_to_file("res://title.tscn"))
	var help := Label.new()
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size = Vector2(270, 0)
	help.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	help.add_theme_font_size_override("font_size", 13)
	help.text = "Left-click paints, right-click paints rock. Hold Shift and drag for a rectangle. Middle-drag or Space+drag pans, the wheel zooms. The outer two tiles are always bedrock. Rooms, relic chambers and lairs are built around the spot you place them on."
	col.add_child(help)

func _heading(col: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	col.add_child(l)

func _spin(col: Control, label: String, lo: float, hi: float, step: float, cb: Callable) -> SpinBox:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value_changed.connect(cb)
	row.add_child(s)
	col.add_child(row)
	return s

func _tool_button(parent: Control, label: String, t: Variant) -> void:
	var b := Button.new()
	b.text = label
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(134, 0)
	b.add_theme_font_size_override("font_size", 14)
	b.clip_text = true
	b.tooltip_text = label
	b.pressed.connect(func(): _select_tool(t))
	parent.add_child(b)
	_tool_buttons[t] = b

func _action(parent: Control, label: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(134, 0)
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(cb)
	parent.add_child(b)

func _select_tool(t: Variant) -> void:
	tool = t
	for k in _tool_buttons:
		_tool_buttons[k].button_pressed = typeof(k) == typeof(t) and k == t

func _load_fields() -> void:
	for k in ["name", "author", "about"]:
		_fields[k].text = str(d[k])
	_fields["level"].set_value_no_signal(int(d["level"]))
	_fields["faith"].set_value_no_signal(int(d["faith"]))
	_fields["biome"].selected = maxi(0, Biomes.LIST.find(str(d.get("biome", "temple"))))
	_fields["mode"].selected = maxi(0, MapFile.MODES.keys().find(str(d.get("mode", "campaign"))))
	_fields["rules"].selected = Challenges.LIST.keys().find(str(d.get("rules", ""))) + 1
	_fields["w"].set_value_no_signal(int(d["width"]))
	_fields["h"].set_value_no_signal(int(d["height"]))


# ---------- map actions ----------

func _set_map(nd: Dictionary) -> void:
	_push_undo()
	d = nd
	current = d
	_load_fields()
	_fit()
	_refresh()

func _random_temple() -> void:
	var m := GameMap.new()
	m.temple_level = int(d["level"])
	m.tiles.resize(m.width * m.height)
	m.revealed.resize(m.width * m.height)
	m.generate(randi())
	var nd := MapFile.from_game_map(m)
	m.free()
	nd["name"] = "Random temple"
	_set_map(nd)

func resize_map(w: int, h: int) -> void:
	## Keeps the top-left of the map; new space is rock. Markers off the map are dropped.
	_push_undo()
	var nd := MapFile.blank(w, h)
	for k in ["name", "author", "about", "level", "faith", "biome", "mode", "rules"]:
		nd[k] = d.get(k, MapFile.blank()[k])
	nd["markers"] = {}
	var ow: int = d["width"]
	for y in mini(h, int(d["height"])):
		for x in mini(w, ow):
			if x >= 2 and y >= 2 and x < w - 2 and y < h - 2:
				nd["tiles"][y * w + x] = d["tiles"][y * ow + x]
	for c in d["markers"]:
		if c.x < w and c.y < h:
			nd["markers"][c] = d["markers"][c]
	d = nd
	current = d
	_fit()
	_refresh()

func _save() -> void:
	var path := MapFile.save(d)
	_flash("Saved to %s" % ProjectSettings.globalize_path(path) if path != "" else "Could not save the map.")

func _copy() -> void:
	DisplayServer.clipboard_set(MapFile.to_text(d))
	_flash("Map copied as text. Paste it into a message to share it.")

func _paste() -> void:
	var nd := MapFile.parse(DisplayServer.clipboard_get())
	if not nd["errors"].is_empty() and nd["markers"].is_empty():
		_flash("The clipboard doesn't hold a map.")
		return
	_set_map(nd)
	_flash("Map pasted.")

func test_play() -> void:
	var errors := MapFile.validate(d)
	if not errors.is_empty():
		_flash("Fix the problems on the left first.")
		return
	current = d
	# Round-trip through the text format so what you test is exactly what you share.
	MAIN_SCRIPT.custom_map = MapFile.parse(MapFile.to_text(d))
	MAIN_SCRIPT.editor_return = true
	Challenges.current = str(d.get("rules", ""))
	get_tree().change_scene_to_file("res://main.tscn")

func _open_list() -> void:
	if _popup:
		_popup.queue_free()
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.15
	panel.position = Vector2(-260, 0)
	panel.custom_minimum_size = Vector2(520, 0)
	add_child(panel)
	_popup = panel
	var box := VBoxContainer.new()
	panel.add_child(box)
	var l := Label.new()
	l.text = "Open a map"
	l.add_theme_font_size_override("font_size", 22)
	UiArt.titled(l)
	box.add_child(l)
	var paths := MapFile.list()
	if paths.is_empty():
		var none := Label.new()
		none.text = "No saved maps yet."
		box.add_child(none)
	for p in paths:
		var md := MapFile.load_path(p)
		var b := Button.new()
		b.text = "%s%s" % [md.get("name", p.get_file()), ("  by " + str(md["author"])) if str(md.get("author", "")) != "" else ""]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func():
			panel.queue_free()
			_popup = null
			md.erase("errors")
			md.erase("path")
			_set_map(md))
		box.add_child(b)
	var close := Button.new()
	close.text = "Cancel"
	close.pressed.connect(func(): panel.queue_free(); _popup = null)
	box.add_child(close)


# ---------- painting ----------

func _push_undo() -> void:
	_undo.append(_snapshot())
	if _undo.size() > 60:
		_undo.pop_front()
	_redo.clear()

func _snapshot() -> Dictionary:
	var s := d.duplicate()
	s["tiles"] = PackedInt32Array(d["tiles"])
	s["markers"] = d["markers"].duplicate()
	return s

func undo() -> void:
	if _undo.is_empty():
		return
	_redo.append(_snapshot())
	d = _undo.pop_back()
	current = d
	_load_fields()
	_refresh()

func redo() -> void:
	if _redo.is_empty():
		return
	_undo.append(_snapshot())
	d = _redo.pop_back()
	current = d
	_load_fields()
	_refresh()

func mirrored(c: Vector2i) -> Array[Vector2i]:
	var w: int = d["width"]
	var h: int = d["height"]
	var out: Array[Vector2i] = [c]
	var extra: Array[Vector2i] = []
	match mirror:
		1: extra = [Vector2i(w - 1 - c.x, c.y)]
		2: extra = [Vector2i(c.x, h - 1 - c.y)]
		3: extra = [Vector2i(w - 1 - c.x, c.y), Vector2i(c.x, h - 1 - c.y), Vector2i(w - 1 - c.x, h - 1 - c.y)]
		4: extra = [Vector2i(w - 1 - c.x, h - 1 - c.y)]
	for e in extra:
		if not out.has(e):
			out.append(e)
	return out

func paint(c: Vector2i, t: Variant) -> void:
	## Paints one brush stamp at c (and its mirror images) with tool t.
	var r := brush / 2
	for base in mirrored(c):
		if typeof(t) == TYPE_STRING and t != "erase":
			if base == c or not t in MapFile.SINGLE:   # one Throne, start and Gate each, never mirrored
				_place_marker(base, t)
			continue
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var p: Vector2i = base + Vector2i(x, y)
				if not _inside(p):
					continue
				if typeof(t) == TYPE_STRING:   # erase placed things whose footprint covers p
					_erase_marker_at(p)
				else:
					d["tiles"][p.y * int(d["width"]) + p.x] = t

func _place_marker(c: Vector2i, k: String) -> void:
	if not _inside(c):
		return
	if k in MapFile.SINGLE:   # one each: placing it again moves it
		for o in d["markers"].keys():
			if d["markers"][o] == k:
				d["markers"].erase(o)
	_erase_marker_at(c)
	d["markers"][c] = k

func _erase_marker_at(p: Vector2i) -> void:
	for o in d["markers"].keys():
		var rr: int = MapFile.MARKERS[d["markers"][o]][1]
		if absi(o.x - p.x) <= rr and absi(o.y - p.y) <= rr:
			d["markers"].erase(o)

func _inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < int(d["width"]) and c.y < int(d["height"])

func _cell_at(pos: Vector2) -> Vector2i:
	var p := (pos - offset) / cell_px
	return Vector2i(floori(p.x), floori(p.y))

func _canvas_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed:
				var before: Vector2 = (e.position - offset) / cell_px
				cell_px = clampf(cell_px * (1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.15), 3.0, 48.0)
				offset = e.position - before * cell_px
				_canvas.queue_redraw()
			return
		if e.button_index == MOUSE_BUTTON_MIDDLE or (e.button_index == MOUSE_BUTTON_LEFT and Input.is_key_pressed(KEY_SPACE)):
			_panning = e.pressed
			return
		if e.button_index == MOUSE_BUTTON_LEFT or e.button_index == MOUSE_BUTTON_RIGHT:
			var t: Variant = tool if e.button_index == MOUSE_BUTTON_LEFT else (Tiles.ROCK if typeof(tool) == TYPE_INT else "erase")
			var c := _cell_at(e.position)
			if e.pressed:
				_push_undo()
				_paint_button = e.button_index
				if e.shift_pressed and (typeof(t) == TYPE_INT or t == "erase"):
					_rect_start = c
				else:
					_painting = true
					paint(c, t)
					_refresh()
			else:
				if _rect_start.x >= 0:
					var r := Rect2i(_rect_start, Vector2i.ZERO).expand(c)
					var keep := brush
					brush = 1
					for y in range(r.position.y, r.end.y + 1):
						for x in range(r.position.x, r.end.x + 1):
							paint(Vector2i(x, y), t)
					brush = keep
					_rect_start = Vector2i(-1, -1)
					_refresh()
				_painting = false
	elif e is InputEventMouseMotion:
		if _panning:
			offset += e.relative
			_canvas.queue_redraw()
			return
		var c := _cell_at(e.position)
		if c != _hover:
			_hover = c
			if _painting:
				var t: Variant = tool if _paint_button == MOUSE_BUTTON_LEFT else (Tiles.ROCK if typeof(tool) == TYPE_INT else "erase")
				if typeof(t) == TYPE_INT or t == "erase":
					paint(c, t)
					_refresh()
			_update_status()
			_canvas.queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.ctrl_pressed:
		if e.physical_keycode == KEY_Z:
			if e.shift_pressed:
				redo()
			else:
				undo()
		elif e.physical_keycode == KEY_Y:
			redo()
		elif e.physical_keycode == KEY_S:
			_save()


# ---------- drawing ----------

func _fit() -> void:
	if _canvas == null or _canvas.size.x < 10:
		return
	var w: int = d["width"]
	var h: int = d["height"]
	cell_px = clampf(minf((_canvas.size.x - 20) / w, (_canvas.size.y - 20) / h), 3.0, 48.0)
	offset = (_canvas.size - Vector2(w, h) * cell_px) / 2

func preview_tiles() -> PackedInt32Array:
	## What the game will build: the painted tiles with every structure stamped on.
	var w: int = d["width"]
	var h: int = d["height"]
	var t := PackedInt32Array(d["tiles"])
	var put := func(c: Vector2i, v: int):
		if c.x >= 0 and c.y >= 0 and c.x < w and c.y < h:
			t[c.y * w + c.x] = v
	for c in d["markers"]:
		var k: String = d["markers"][c]
		match k:
			"Z":
				for y in range(-3, 4):
					for x in range(-3, 4):
						put.call(c + Vector2i(x, y), Tiles.THRONE if absi(x) <= 1 and absi(y) <= 1 else Tiles.CLAIMED)
			"P":
				for y in range(-4, 5):
					for x in range(-4, 5):
						var edge := absi(x) == 4 or absi(y) == 4
						var pc: Vector2i = c + Vector2i(x, y)
						if edge and pc.x >= 0 and pc.y >= 0 and pc.x < w and pc.y < h and d["tiles"][pc.y * w + pc.x] == Tiles.DIRT:
							continue   # dug floor on the wall is an entrance
						put.call(c + Vector2i(x, y), Tiles.ROCK if edge else (Tiles.RIVAL_THRONE if absi(x) <= 1 and absi(y) <= 1 else Tiles.RIVAL_FLOOR))
			"3", "4":
				for y in range(-3, 4):
					for x in range(-3, 4):
						put.call(c + Vector2i(x, y), Tiles.THRONE if absi(x) <= 1 and absi(y) <= 1 else Tiles.DIRT)
			"G":
				for y in range(-2, 3):
					for x in range(-2, 3):
						put.call(c + Vector2i(x, y), Tiles.GATE if absi(x) <= 1 and absi(y) <= 1 else Tiles.ROCK)
			_:
				for y in range(-1, 2):
					for x in range(-1, 2):
						put.call(c + Vector2i(x, y), Tiles.DIRT)
	for y in h:
		for x in w:
			if x < 2 or y < 2 or x >= w - 2 or y >= h - 2:
				t[y * w + x] = Tiles.BEDROCK
	return t

static func tile_color(t: int) -> Color:
	match t:
		Tiles.ROCK: return Color(0.30, 0.25, 0.21)
		Tiles.FORTIFIED: return Color(0.52, 0.50, 0.47)
		Tiles.BEDROCK: return Color(0.08, 0.08, 0.10)
		Tiles.GOLD: return Color(0.80, 0.64, 0.18)
		Tiles.ORICHALCUM: return Color(0.25, 0.72, 0.62)
		Tiles.DIRT: return Color(0.50, 0.38, 0.26)
		Tiles.CLAIMED: return Color(0.78, 0.76, 0.70)
		Tiles.THRONE: return Color(0.40, 0.50, 0.85)
		Tiles.GATE: return Color(0.62, 0.78, 0.95)
		Tiles.WATER: return Color(0.14, 0.34, 0.58)
		Tiles.RIVAL_FLOOR: return Color(0.20, 0.55, 0.55)
		Tiles.RIVAL_THRONE: return Color(0.10, 0.75, 0.80)
	return Color.MAGENTA

func _draw_map() -> void:
	var w: int = d["width"]
	var h: int = d["height"]
	var t := preview_tiles()
	var gap := 1.0 if cell_px >= 8 else 0.0
	for y in h:
		for x in w:
			_canvas.draw_rect(Rect2(offset + Vector2(x, y) * cell_px, Vector2.ONE * (cell_px - gap)), tile_color(t[y * w + x]))
	var font := get_theme_default_font()
	for c in d["markers"]:
		var k: String = d["markers"][c]
		var r: int = MapFile.MARKERS[k][1]
		var rect := Rect2(offset + Vector2(c - Vector2i(r, r)) * cell_px, Vector2.ONE * (2 * r + 1) * cell_px)
		_canvas.draw_rect(rect, Color(1, 0.9, 0.5, 0.9), false, 2.0)
		var fs := int(clampf(cell_px * 1.2, 10, 28))
		_canvas.draw_string(font, offset + Vector2(c) * cell_px + Vector2(cell_px * 0.15, cell_px * 0.9), k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1))
	# Mirror guides.
	var guide := Color(1, 1, 1, 0.25)
	if mirror == 1 or mirror == 3:
		_canvas.draw_line(offset + Vector2(w / 2.0, 0) * cell_px, offset + Vector2(w / 2.0, h) * cell_px, guide, 2.0)
	if mirror == 2 or mirror == 3:
		_canvas.draw_line(offset + Vector2(0, h / 2.0) * cell_px, offset + Vector2(w, h / 2.0) * cell_px, guide, 2.0)
	if mirror == 4:
		_canvas.draw_circle(offset + Vector2(w, h) / 2.0 * cell_px, 5.0, guide)
	# Brush outline under the cursor.
	if _inside(_hover):
		var rr := brush / 2 if typeof(tool) == TYPE_INT or tool == "erase" else 0
		for p in mirrored(_hover):
			_canvas.draw_rect(Rect2(offset + Vector2(p - Vector2i(rr, rr)) * cell_px, Vector2.ONE * (2 * rr + 1) * cell_px), Color(1, 1, 1, 0.8), false, 1.5)

func _refresh() -> void:
	current = d
	var errors := MapFile.validate(d)
	_problems.text = "Ready to play." if errors.is_empty() else "Problems:\n- " + "\n- ".join(errors)
	_problems.add_theme_color_override("font_color", Color(0.6, 0.95, 0.6) if errors.is_empty() else Color(1.0, 0.6, 0.5))
	_update_status()
	_canvas.queue_redraw()

func _process(delta: float) -> void:
	_flash_t = maxf(0.0, _flash_t - delta)

func _update_status() -> void:
	if _flash_t > 0.0:
		return
	var s := "%d x %d" % [d["width"], d["height"]]
	if _inside(_hover):
		var t := preview_tiles()[_hover.y * int(d["width"]) + _hover.x]
		var what: String = Tiles.INFO[t]["name"].replace("_", " ")
		for c in d["markers"]:
			var r: int = MapFile.MARKERS[d["markers"][c]][1]
			if absi(c.x - _hover.x) <= r and absi(c.y - _hover.y) <= r:
				what = MapFile.MARKERS[d["markers"][c]][0]
		s += "    tile %d, %d: %s" % [_hover.x, _hover.y, what]
	_status.text = s

var _flash_t := 0.0
func _flash(text: String) -> void:
	_status.text = text
	_flash_t = 4.0
