class_name SidePanel
extends PanelContainer
## The left-hand control panel: resources, minimap, and tabs for Rooms, Powers and
## Followers. Layout inspired by classic keeper games, with its own look.

const WIDTH := 300
const BG := Color(0.09, 0.08, 0.10, 0.94)
const GOLD := Color(1.0, 0.82, 0.35)
const FAITH := Color(0.55, 0.78, 1.0)

var game: Node
var minimap: TextureRect
var _img: Image
var _tex: ImageTexture
var _offer_bar: ProgressBar
var _offer_label: Label
var _faith_label: Label
var _prayer_row: HBoxContainer
var _prayer_btn: Button
var _status: Label
var _goal: Label
var _blessing_buttons := {}
var _hand_label: Label
var _room_buttons := {}
var _room_counts := {}
var _power_buttons := {}
var _follower_rows := {}
var _renown_label: Label
var _enslave_button: Button
var _research_label: Label
var _sell_buttons: Array[Button] = []
var _tabs: TabContainer
var _map_timer := 0.0
var _log: VBoxContainer
var _pause_label: Label
var _speed_label: Label
var _pause_menu: VBoxContainer
const MESSAGE_TIME := 8.0


func setup(g: Node) -> void:
	game = g
	custom_minimum_size = Vector2(WIDTH, 0)
	anchor_bottom = 1.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG
	sb.border_color = Color(0.55, 0.45, 0.25)
	sb.border_width_right = 2
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	var art := UiArt.box("panel")
	add_theme_stylebox_override("panel", art if art else sb)
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Scrolls only when it doesn't fit (big Interface size or a short window).
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)

	var title := Label.new()
	var temple := "TEMPLE OF " + Gods.display_name().to_upper()
	title.text = temple if game.level == 1 else "%s  (level %d)" % [temple, game.level]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	UiArt.titled(title)
	title.add_theme_color_override("font_color", GOLD)
	col.add_child(title)

	# Minimap: click to move the camera there.
	minimap = TextureRect.new()
	minimap.custom_minimum_size = Vector2(WIDTH - 70, WIDTH - 70)
	minimap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	minimap.stretch_mode = TextureRect.STRETCH_SCALE
	minimap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimap.mouse_filter = Control.MOUSE_FILTER_STOP
	minimap.gui_input.connect(_on_minimap_input)
	var frame := UiArt.box("frame")   # art/ui/frame.png around the minimap (v0.4.245)
	if frame:
		var holder := PanelContainer.new()
		holder.add_theme_stylebox_override("panel", frame)
		holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		holder.add_child(minimap)
		col.add_child(holder)
	else:
		col.add_child(minimap)
	_img = Image.create(game.map.width, game.map.height, false, Image.FORMAT_RGB8)
	_tex = ImageTexture.create_from_image(_img)
	minimap.texture = _tex

	# Resources.
	_offer_label = _label(_icon_row(col, "gold"), "", 16, GOLD)
	_offer_bar = ProgressBar.new()
	_offer_bar.show_percentage = false
	_offer_bar.custom_minimum_size = Vector2(0, 8)
	if UiArt.box("bar_fill") == null:   # Hya's bar_fill.png wins when it exists (v0.4.245)
		var fill := StyleBoxFlat.new()
		fill.bg_color = GOLD
		_offer_bar.add_theme_stylebox_override("fill", fill)
	col.add_child(_offer_bar)
	_faith_label = _label(_icon_row(col, "faith"), "", 16, FAITH)

	# Tabs (v0.4.344, Hya): only the map, gold and Faith stay above them; everything else
	# that used to sit here lives in the Temple tab. Rooms and traps have their own tabs.
	var tabs := TabContainer.new()
	tabs.name = "Tabs"
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", 12)
	col.add_child(tabs)
	# Five tabs in a narrow panel: slimmer tab padding so they all fit without scroll arrows.
	for st in ["tab_selected", "tab_unselected", "tab_hovered", "tab_disabled", "tab_focus"]:
		var box: StyleBox = tabs.get_theme_stylebox(st)
		if box:
			box = box.duplicate()
			box.content_margin_left = 4
			box.content_margin_right = 4
			tabs.add_theme_stylebox_override(st, box)
	tabs.add_theme_constant_override("side_margin", 0)
	tabs.add_theme_constant_override("icon_max_width", 10)
	_tabs = tabs
	var temple_tab := VBoxContainer.new()
	temple_tab.name = "Temple"
	temple_tab.add_theme_constant_override("separation", 6)
	tabs.add_child(temple_tab)
	tabs.add_child(_rooms_tab(false))
	tabs.add_child(_rooms_tab(true))
	tabs.add_child(_powers_tab())
	tabs.add_child(_followers_tab())
	tabs.current_tab = 1   # Rooms first
	_status = _label(temple_tab, "", 13, Color(0.85, 0.85, 0.85))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a wish can be long (v0.4.300)
	_status.custom_minimum_size.x = 10
	_status.mouse_filter = Control.MOUSE_FILTER_STOP
	_status.gui_input.connect(func(e: InputEvent):
		# Click the panel's status lines to find the follower with a wish (v0.4.301).
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and game.has_method("focus_wish"):
			game.focus_wish())
	# Answer the current prayer, for a price (v0.4.305).
	var prow := HBoxContainer.new()
	_prayer_row = prow
	prow.visible = false
	temple_tab.add_child(prow)
	_prayer_btn = _button("Answer")
	_prayer_btn.add_theme_font_size_override("font_size", 13)
	_prayer_btn.pressed.connect(func(): game.answer_prayer())
	prow.add_child(_prayer_btn)
	var ig := _button("Ignore")
	ig.add_theme_font_size_override("font_size", 13)
	ig.tooltip_text = "Let it fade now. The one who prayed sulks."
	ig.pressed.connect(func(): game.ignore_prayer())
	prow.add_child(ig)
	_goal = _label(temple_tab, "", 13, Color(0.75, 0.95, 0.75))
	_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal.custom_minimum_size.x = 10
	_research_label = _label(temple_tab, "", 12, Color(0.95, 0.85, 0.55))
	_research_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_research_label.custom_minimum_size.x = 10
	_enslave_button = _button("", false)
	_enslave_button.add_theme_font_size_override("font_size", 12)
	_enslave_button.tooltip_text = "Penitentiary order. Convert: captives join you as followers in 90s.\nEnslave: any captive is broken in 45s into a Bound Acolyte (digs and claims 15% slower)."
	_enslave_button.pressed.connect(func(): game.toggle_enslave())
	temple_tab.add_child(_enslave_button)

	# Announcements, top centre of the screen, newest at the bottom.
	_log = VBoxContainer.new()
	_log.position = Vector2(WIDTH + 24, 16)
	_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_parent().add_child.call_deferred(_log)
	_pause_label = Label.new()
	_pause_label.text = "PAUSED  (P or Space to resume)"
	_pause_label.add_theme_font_size_override("font_size", 34)
	UiArt.titled(_pause_label)
	_pause_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_pause_label.add_theme_constant_override("outline_size", 6)
	_pause_label.anchor_left = 0.5
	_pause_label.anchor_right = 0.5
	_pause_label.position = Vector2(-120, 120)
	_pause_label.visible = false
	_pause_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_parent().add_child.call_deferred(_pause_label)
	# Pause menu buttons under the PAUSED banner.
	_pause_menu = VBoxContainer.new()
	_pause_menu.anchor_left = 0.5
	_pause_menu.anchor_right = 0.5
	_pause_menu.position = Vector2(-60, 190)
	_pause_menu.custom_minimum_size = Vector2(260, 0)
	_pause_menu.add_theme_constant_override("separation", 8)
	_pause_menu.visible = false
	for item in [["Resume", func(): game.toggle_pause()],
			["Save game (F5)", func(): game.quicksave()],
			["Load game (F9)", func(): game.quickload()],
			["Save to a slot...", func(): _open_slots(true)],
			["Load a slot...", func(): _open_slots(false)],
			["Message history", func(): _open_history()],
			["Codex", func():
				_pause_menu.visible = false
				get_parent().add_child(Codex.panel(func():
					if is_instance_valid(_pause_menu):
						_pause_menu.visible = get_tree().paused))],
			["Help (F1)", func(): game.toggle_help()],
			["Options", func(): _open_options()],
			["Restart level", func(): _confirm_restart()],
			["Title screen", func(): game.to_title()]]:
		var b := Button.new()
		b.text = item[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 38)
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(item[1])
		if item[0] == "Restart level":
			b.name = "RestartButton"
		_pause_menu.add_child(b)
	get_parent().add_child.call_deferred(_pause_menu)
	_speed_label = Label.new()
	_speed_label.add_theme_font_size_override("font_size", 22)
	_speed_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	_speed_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_speed_label.add_theme_constant_override("outline_size", 5)
	_speed_label.anchor_left = 1.0
	_speed_label.anchor_right = 1.0
	_speed_label.position = Vector2(-170, 12)
	_speed_label.visible = false
	_speed_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_parent().add_child.call_deferred(_speed_label)
	_hand_label = _label(col, "", 13, Color(0.9, 0.8, 0.6))
	_hand_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hand_label.custom_minimum_size = Vector2(10, 40)   # room for two lines, so nothing above jumps (v0.4.344)

func _label(parent: Control, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

## A row with Hya's icon (if drawn) in front, for a resource label.
func _icon_row(parent: Control, icon_name: String) -> Control:
	var t := UiArt.icon(icon_name)
	if t == null:
		return parent
	var row := HBoxContainer.new()
	var tr := TextureRect.new()
	tr.texture = t
	tr.name = "Icon"
	# Whole-number scaling keeps pixel art crisp: a 16x16 icon shows at 16, a 24x24 at 24 (v0.4.245).
	var side := UiArt.ICON_MAX
	var w := maxi(t.get_width(), t.get_height())
	if w <= UiArt.ICON_MAX:
		side = w * (UiArt.ICON_MAX / w)
	tr.custom_minimum_size = Vector2(side, side)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(tr)
	parent.add_child(row)
	return row

func _button(text: String, toggle := false) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = toggle
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true   # long labels never widen the panel
	return b

func _rooms_tab(traps: bool) -> Control:
	var box := VBoxContainer.new()
	box.name = "Traps" if traps else "Rooms"
	box.add_theme_constant_override("separation", 4)
	var grid := GridContainer.new()   # two columns so every room and trap fits
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	for r in Rooms.INFO:
		if Rooms.is_trap(r) != traps:
			continue
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 0)
		var b := _button(Rooms.INFO[r].get("short", Rooms.INFO[r]["label"]), true)
		b.add_theme_font_size_override("font_size", 12)
		b.tooltip_text = "%s: %d gold a tile" % [Rooms.INFO[r]["label"], Rooms.INFO[r]["cost"]]
		b.pressed.connect(func(): game.set_room_tool(r))
		UiArt.put_icon(b, str(Rooms.INFO[r]["art"]))
		row.add_child(b)
		var n := Label.new()
		n.custom_minimum_size = Vector2(28, 0)
		n.add_theme_font_size_override("font_size", 12)
		n.mouse_filter = Control.MOUSE_FILTER_PASS
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(n)
		grid.add_child(row)
		_room_buttons[r] = b
		_room_counts[r] = n
	var tools := HBoxContainer.new()
	var sell := _button("Sell", true)
	sell.tooltip_text = "Sell a room or trap: you get half its cost back (%s)" % Keys.label("sell")
	sell.pressed.connect(func(): game.set_room_tool(Rooms.SELL))
	sell.add_theme_font_size_override("font_size", 12)
	tools.add_child(sell)
	_sell_buttons.append(sell)
	UiArt.put_icon(sell, "sell")
	var dig := _button("Dig", false)
	dig.tooltip_text = "Back to marking rock to dig (Esc)"
	dig.add_theme_font_size_override("font_size", 12)
	dig.pressed.connect(func(): game.set_room_tool(-1))
	UiArt.put_icon(dig, "dig")
	tools.add_child(dig)
	box.add_child(tools)
	return box

func _powers_tab() -> Control:
	var box := VBoxContainer.new()
	box.name = "Powers"
	box.add_theme_constant_override("separation", 1)
	var order: Array = Powers.INFO.keys()
	order.sort_custom(func(x, y): return Config.POWER_UNLOCK.get(x, 0) * 10 + x < Config.POWER_UNLOCK.get(y, 0) * 10 + y)   # in the order they unlock (v0.4.351)
	for p in order:
		if not Gods.has_power(p):
			continue   # each god has their own powers (Gods)
		var b := _button("", true)
		b.add_theme_font_size_override("font_size", 12)
		b.tooltip_text = Powers.INFO[p]["help"]
		b.pressed.connect(func(): game.select_power(p))
		UiArt.put_icon(b, UiArt.snake(Powers.INFO[p]["label"]))
		box.add_child(b)
		_power_buttons[p] = b
	var hint := Label.new()
	hint.text = "Half price near Zeus. Only Summon while he's dead."
	hint.add_theme_font_size_override("font_size", 11)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(WIDTH - 30, 0)
	hint.modulate = Color(1, 1, 1, 0.7)
	box.add_child(hint)
	var head := Label.new()
	head.text = "Blessings (one-time)"
	head.add_theme_font_size_override("font_size", 13)
	head.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	box.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 1   # one per row, so no price gets cut off (v0.4.351)
	box.add_child(grid)
	var b_order: Array = Blessings.INFO.keys()
	b_order.sort_custom(func(x, y): return Blessings.INFO[x]["cost"] < Blessings.INFO[y]["cost"] or (Blessings.INFO[x]["cost"] == Blessings.INFO[y]["cost"] and str(x) < str(y)))
	for id in b_order:
		if not Gods.has_blessing(id):
			continue
		var b := _button("", true)
		b.add_theme_font_size_override("font_size", 12)
		b.tooltip_text = Blessings.INFO[id]["help"]
		b.pressed.connect(func(): game.buy_blessing(id))
		UiArt.put_icon(b, "blessing_" + str(id))
		grid.add_child(b)
		_blessing_buttons[id] = b
	return box

func set_power(p: int) -> void:
	for k in _power_buttons:
		_power_buttons[k].button_pressed = (k == p)

func _followers_tab() -> Control:
	var box := VBoxContainer.new()
	box.name = "Followers"
	var hint := Label.new()
	hint.text = "Click a row to pick one up.\nRight-click a row to find one."
	_renown_label = hint
	hint.add_theme_font_size_override("font_size", 12)
	hint.modulate = Color(1, 1, 1, 0.7)
	box.add_child(hint)
	for key in ["Acolyte", "Hoplite", "Oracle", "Archer", "Cyclops", "Centaur", "Supplicant"]:
		var b := _button("")
		b.add_theme_font_size_override("font_size", 13)
		b.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
				game.focus_next(key))
		b.pressed.connect(func(): game.pick_up_next(key))
		box.add_child(b)
		_follower_rows[key] = b
	var roster := _button("Roster")   # (v0.4.304)
	roster.add_theme_font_size_override("font_size", 13)
	roster.pressed.connect(func(): game.toggle_roster())
	box.add_child(roster)
	return box

## " (210 gold)" in red when the Treasury can't cover the next payday (v0.4.335).
func _wage_bill() -> String:
	var bill := 0
	for f in game.followers:
		if is_instance_valid(f) and not f.dead:
			bill += f.wage()
	if bill <= 0:
		return ""
	return " (%d gold%s)" % [bill, ", short!" if bill > game.offerings else ""]

func add_message(text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.set_meta("age", 0.0)
	# The same message again soon after: count it instead of stacking it (v0.4.319).
	for old in _log.get_children():
		if old.get_meta("base", old.text) == text and float(old.get_meta("age", 0.0)) < MESSAGE_TIME:
			var n := int(old.get_meta("count", 1)) + 1
			old.set_meta("count", n)
			old.set_meta("base", text)
			old.text = "%s  (x%d)" % [text, n]
			old.set_meta("age", 0.0)
			l.free()
			return
	# Warnings (reds and oranges: raids, attacks, Zeus falling) outlast chatter when too many
	# messages come at once: the oldest ordinary one goes first (v0.4.356).
	l.set_meta("urgent", color.r > 0.9 and color.g < 0.75 and color.b < 0.6)
	_log.add_child(l)
	while _log.get_child_count() > 4:   # at most 4 at once (was 6)
		var drop: Node = _log.get_child(0)
		for c in _log.get_children():
			if c != l and not c.get_meta("urgent", false):
				drop = c
				break
		drop.free()

func set_speed(sp: int) -> void:
	_speed_label.text = "Speed x%d  (F)" % sp
	_speed_label.visible = sp > 1

func _open_options() -> void:
	_pause_menu.visible = false
	var opts := Settings.make_panel(func():
		if is_instance_valid(_pause_menu):
			_pause_menu.visible = get_tree().paused)
	get_parent().add_child(opts)

## Five save slots (v0.4.239): pick one to save into or load from.
## Every message this game, newest at the bottom (v0.4.256).
## Restart asks twice so a slip of the mouse can't throw away a game (v0.4.285).
func _confirm_restart() -> void:
	var b: Button = _pause_menu.get_node_or_null("RestartButton")
	if b and b.text != "Click again to restart":
		b.text = "Click again to restart"
		get_tree().create_timer(3.0, true).timeout.connect(func():
			if is_instance_valid(b):
				b.text = "Restart level")
		return
	get_tree().paused = false
	get_tree().reload_current_scene()

func _open_history() -> void:
	_pause_menu.visible = false
	var panel := PanelContainer.new()
	panel.name = "HistoryPanel"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -380
	panel.offset_right = 380
	panel.offset_top = -230
	panel.offset_bottom = 310
	if UiArt.box("panel") == null:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.06, 0.05, 0.96)
		sb.border_color = Color(0.75, 0.6, 0.3)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(14)
		panel.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var t := Label.new()
	t.text = "Message history"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 22)
	UiArt.titled(t)
	box.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var log_rows: Array = game.get("message_log") if game.get("message_log") != null else []
	if log_rows.is_empty():
		var none := Label.new()
		none.text = "Nothing has happened yet."
		list.add_child(none)
	for row in log_rows:
		var l := Label.new()
		var sec := int(row[0])
		l.text = "%d:%02d  %s" % [sec / 60, sec % 60, row[1]]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", row[2])
		l.add_theme_font_size_override("font_size", 15)
		list.add_child(l)
	var back := Button.new()
	back.text = "Back"
	back.focus_mode = Control.FOCUS_NONE
	back.pressed.connect(func():
		panel.queue_free()
		if is_instance_valid(_pause_menu):
			_pause_menu.visible = get_tree().paused)
	box.add_child(back)
	get_parent().add_child(panel)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)

func _open_slots(saving: bool) -> void:
	_pause_menu.visible = false
	var panel := PanelContainer.new()
	panel.name = "SlotsPanel"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -260
	panel.offset_right = 260
	panel.offset_top = -170
	panel.offset_bottom = 170
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var t := Label.new()
	t.text = "Save to a slot" if saving else "Load a slot"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 22)
	UiArt.titled(t)
	box.add_child(t)
	var close := func():
		panel.queue_free()
		if is_instance_valid(_pause_menu):
			_pause_menu.visible = get_tree().paused
	for i in range(1, SaveGame.SLOTS + 1):
		var b := Button.new()
		b.text = SaveGame.slot_label(i)
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 36)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var empty := SaveGame.read(SaveGame.slot_path(i)).is_empty()
		b.disabled = not saving and empty
		b.pressed.connect(func():
			close.call()
			if saving:
				game.save_slot(i)
			else:
				game.load_slot(i))
		box.add_child(b)
	var back := Button.new()
	back.text = "Back"
	back.focus_mode = Control.FOCUS_NONE
	back.pressed.connect(close)
	box.add_child(back)
	get_parent().add_child(panel)

func set_paused(p: bool) -> void:
	_pause_label.visible = p
	_pause_menu.visible = p

func _age_messages(delta: float) -> void:
	delta /= maxf(Engine.time_scale, 0.01)   # messages last the same real time at any speed
	for l in _log.get_children():
		var age: float = l.get_meta("age") + delta
		l.set_meta("age", age)
		l.modulate.a = clampf((MESSAGE_TIME - age) / 1.5, 0.0, 1.0)
		if age > MESSAGE_TIME:
			l.queue_free()

func set_tool(t: int) -> void:
	for k in _room_buttons:
		_room_buttons[k].button_pressed = (k == t)
	for sb in _sell_buttons:
		sb.button_pressed = (t == Rooms.SELL)

## Times under a minute read "45s", longer ones "11:47" (v0.4.349).
static func _secs(t: float) -> String:
	var n := maxi(0, int(t))
	return "%ds" % n if n < 60 else "%d:%02d" % [n / 60, n % 60]

var _blank: ImageTexture

func _blank_icon() -> ImageTexture:
	if _blank == null:
		_blank = ImageTexture.create_from_image(Image.create(10, 10, false, Image.FORMAT_RGBA8))
	return _blank

func refresh(delta: float) -> void:
	_age_messages(delta)
	var cap: int = game.storage_capacity()
	_offer_label.text = "Offerings  %d / %d" % [game.offerings, cap]
	_offer_bar.max_value = cap
	_offer_bar.value = game.offerings
	_faith_label.text = "Faith  %d" % int(game.faith)
	var zeus_text := "Zeus%s %d / %d hp" % ["" if game.zeus.level <= 1 else " (level %d)" % game.zeus.level, int(game.zeus.hp), int(game.zeus.max_hp)]
	zeus_text += "   Leap %s" % ("ready" if game.leap_cd <= 0.0 else "%ds" % ceili(game.leap_cd))   # (v0.4.274)
	if game.zeus.dead:
		zeus_text = "Zeus returns in %s" % _secs(game.zeus_respawn_in) if game.throne_hp > 0 else "Zeus cannot return"
	var raid := "Next raid in %s" % _secs(game.raid_in) if game.rival_throne_hp > 0 else "No more raids"
	var seen: String = game.oracle_foresight() if game.rival_throne_hp > 0 else ""
	if seen != "":
		raid = "Raid in %s: %s" % [_secs(game.raid_in), seen.get_slice(" ", 0) + " foes"]
	_status.tooltip_text = ("Your Oracles foresee the next raid: " + seen) if seen != "" else ""
	_status.mouse_filter = Control.MOUSE_FILTER_PASS
	# Only things you can't already see on the map (ian, v0.4.45): no bed/olive counts or "gate claimed".
	_status.text = ("%s\nThrone %d / %d    " + raid + "\nPoseidon's Throne %d / %d\nPayday in %s%s    Time %s") % [
		zeus_text, int(game.throne_hp), int(game.throne_max()), int(game.rival_throne_hp), int(game.rival_throne_max()),
		_secs(game.payday_in), _wage_bill(), "%d:%02d" % [int(game.stats["time"]) / 60, int(game.stats["time"]) % 60]]
	if Biomes.weather != "":
		_status.text += "\n%s: %s left" % [Biomes.WEATHER[Biomes.weather]["name"], _secs(game.weather_left)]
	var gate: String = game.gate_status()
	if gate.begins_with("needs"):
		_status.text += "\nGate " + gate   # only when it's blocking new followers
	var idle := 0   # (v0.4.270) Acolytes with nothing to do: a nudge to mark more rock
	for a in game.acolytes:
		if is_instance_valid(a) and not game.hand.has(a) and a.activity().begins_with("Idle"):
			idle += 1
	if game.has_method("wish_line") and game.wish_line() != "":
		_status.text += "\n" + game.wish_line()
		_prayer_btn.text = "Answer (%s)" % game.prayer_cost_text()
		_prayer_btn.disabled = not game.can_answer_prayer()
		_prayer_row.visible = true
	elif _prayer_row:
		_prayer_row.visible = false
	if idle > 0 and game.acolytes.size() > 0:
		_status.text += "\n%d Acolyte%s idle: mark rock to dig" % [idle, "" if idle == 1 else "s"]
	var ch: String = Challenges.status_text(game)
	if ch != "":
		_status.text += "\n" + ch
	var trial_line: String = game.trial_text()
	_goal.text = trial_line if trial_line != "" else game.current_objective()
	_goal.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if trial_line != "" else Color(0.75, 0.95, 0.75))
	for p in _power_buttons:
		var b: Button = _power_buttons[p]
		if game.power_unlocked(p):
			var cost_txt := "free" if game.power_base_cost(p) == 0 else "%d faith" % game.power_base_cost(p)
			b.text = "%s  (%s)" % [Powers.INFO[p]["label"], cost_txt]
		else:
			b.text = "%s  (locked: %d / %d earned)" % [Powers.INFO[p]["label"], int(game.faith_earned), Config.POWER_UNLOCK[p]]
		b.disabled = not game.power_available(p)
	for id in _blessing_buttons:
		var bb: Button = _blessing_buttons[id]
		var owned := Blessings.has(id)
		bb.text = "%s  (%s)" % [Blessings.INFO[id]["label"], "owned" if owned else "%d faith" % Blessings.INFO[id]["cost"]]
		bb.disabled = owned or game.faith < Blessings.INFO[id]["cost"]
	for r in _room_counts:
		var open: bool = game.room_unlocked(r)
		# The number is the price per tile, like Dungeon Keeper's panel; red when you can't afford one (v0.4.352)
		var cost: int = Rooms.INFO[r]["cost"]
		_room_counts[r].text = str(cost) if open else "?"
		_room_counts[r].modulate = (Color(1.0, 0.85, 0.4) if game.offerings >= cost else Color(1.0, 0.45, 0.4)) if open else Color(1, 1, 1, 0.5)
		_room_buttons[r].disabled = not open
		var tiles: int = game.map.room_count(r)
		_room_buttons[r].tooltip_text = "%s: %d gold a tile. You have %s." % [Rooms.INFO[r]["label"], cost, "none" if tiles == 0 else "%d tile%s" % [tiles, "" if tiles == 1 else "s"]] if open \
			else "%s: not discovered yet (research at the %s)" % [Rooms.INFO[r]["label"], "Forge" if Rooms.FORGE_RESEARCH.any(func(it): return it[0] == r) else "Shrine"]
	for r in _room_counts:
		_room_counts[r].tooltip_text = _room_buttons[r].tooltip_text
	if _research_label:
		_research_label.text = game.research_text()
		_enslave_button.text = "Captives: %s" % ("Enslave (Acolytes)" if game.enslave else "Convert")
	_refresh_followers()
	if _tabs:   # a prayer waiting shows on the Temple tab's name (v0.4.344)
		# v0.4.355: a blinking Faith icon too, like Dungeon Keeper's flashing panel buttons, unless you're on that tab
		var praying: bool = not game.wish.is_empty()
		var faith_icon: Texture2D = UiArt.icon("faith")
		_tabs.set_tab_title(0, "Temple" if praying and faith_icon else ("Temple !" if praying else "Temple"))
		var lit: bool = _tabs.current_tab == 0 or fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.7
		var want: Texture2D = null
		if praying and faith_icon:
			want = faith_icon if lit else _blank_icon()   # same width either way, so the tabs don't jump
		if _tabs.get_tab_icon(0) != want:
			_tabs.set_tab_icon(0, want)
	var names: Array[String] = []
	for item in game.hand:
		names.append("Acolyte" if item is Acolyte else ("Olive" if item is Olive else ("Captive " + item.kind_name() if item is Enemy else item.kind_name())))
	# Grouped and counted, like "3 Hoplites, Acolyte (4/8)" (v0.4.342).
	var counts := {}
	var order: Array = []
	for nm in names:
		if not counts.has(nm):
			order.append(nm)
		counts[nm] = int(counts.get(nm, 0)) + 1
	var parts: Array[String] = []
	for nm in order:
		parts.append(nm if counts[nm] == 1 else "%d %s" % [counts[nm], "Cyclopes" if nm == "Cyclops" else nm + "s"])
	_hand_label.text = "" if names.is_empty() else "In hand (%d/%d): %s" % [names.size(), Config.HAND_MAX, ", ".join(parts)]   # empty hand: nothing to say (v0.4.362); the label keeps its height
	if not game.hand.is_empty() and game.hand.back() is Follower:
		_hand_label.text += "\n%s: sacrifice the last one (+%d Faith)" % [Keys.label("sell"), Config.SACRIFICE_FAITH * game.hand.back().level]
	_map_timer -= delta
	if _map_timer <= 0.0:
		_map_timer = 0.25
		_draw_minimap()

func _refresh_followers() -> void:
	var groups := {"Acolyte": game.acolytes.duplicate()}
	for f in game.followers:
		groups[f.kind_name()] = groups.get(f.kind_name(), []) + [f]
	for key in _follower_rows:
		var list: Array = groups.get(key, [])
		var acts := {}
		var mood := 0.0
		var top_level := 1
		var armed := 0
		var heroes: Array[String] = []
		for u in list:
			var a: String = u.activity().get_slice(" (", 0)   # "digging (carrying 70 gold)" counts as digging (v0.4.350)
			acts[a] = acts.get(a, 0) + 1
			if u is Follower:
				mood += u.mood
				top_level = maxi(top_level, u.level)
				if u.armed:
					armed += 1
				if u.hero_name != "":
					heroes.append(u.hero_name)
		var parts: Array[String] = []
		for a in acts:
			parts.append("%s %d" % [a.to_lower(), acts[a]])
		var head := "%s  x%d" % ["Cyclopes" if key == "Cyclops" else key + "s", list.size()]
		if key != "Acolyte" and list.size() > 0:
			head += "   mood %d%%   best lvl %d" % [int(mood / list.size()), top_level]
			if armed > 0:
				head += "   armed %d" % armed
			if not heroes.is_empty():
				head += "\n  Heroes: " + ", ".join(heroes)
		if key == "Cyclops" and list.size() > 0:
			head += "\n  next Bronze Arms %d%%" % int(100.0 * game.forge_progress / Config.FORGE_ARMS_TIME)
		_follower_rows[key].text = head + ("\n  " + ", ".join(parts) if parts.size() > 0 else "")
		_follower_rows[key].modulate.a = 1.0 if list.size() > 0 else 0.45   # kinds you don't have yet fade back
	if _renown_label:
		_renown_label.text = "Renown %d: newcomers arrive at level %d\nClick a row to pick one up. Right-click to find one." % [game.renown(), game.arrival_level()]

func _tile_color(map: GameMap, c: Vector2i) -> Color:
	var t := map.get_tile(c)
	if t == Tiles.CLAIMED and map.rooms.has(c):
		return Rooms.INFO[map.rooms[c]]["color"].lightened(0.25)
	if map.marked.has(c):
		return Color(0.9, 0.75, 0.2)
	if not map.is_revealed(c) and not Tiles.is_block(t):
		return Color(0.22, 0.18, 0.15)   # looks like plain rock until explored
	match t:
		Tiles.ROCK: return Color(0.22, 0.18, 0.15)
		Tiles.FORTIFIED: return Color(0.42, 0.40, 0.38)
		Tiles.BEDROCK: return Color(0.05, 0.05, 0.06)
		Tiles.GOLD: return Color(0.75, 0.6, 0.15)
		Tiles.ORICHALCUM: return Color(0.25, 0.72, 0.62)   # ian drew it blue-green
		Tiles.DIRT: return Color(0.45, 0.33, 0.22)
		Tiles.CLAIMED: return Color(0.75, 0.73, 0.68)
		Tiles.THRONE: return Color(0.4, 0.5, 0.8)
		Tiles.GATE: return Color(0.6, 0.8, 1.0) if map.gate_owned else Color(0.55, 0.55, 0.55)
		Tiles.WATER: return Color(0.12, 0.3, 0.5)
		Tiles.RIVAL_FLOOR: return Color(0.2, 0.55, 0.55)
		Tiles.RIVAL_THRONE: return Color(0.1, 0.75, 0.8)
	return Color.MAGENTA

func _draw_minimap() -> void:
	var map: GameMap = game.map
	for y in map.height:
		for x in map.width:
			_img.set_pixel(x, y, _tile_color(map, Vector2i(x, y)))
	for a in game.acolytes:
		_dot(a.cell(), Color(0.95, 0.9, 0.75))
	var cb := Settings.colorblind
	for f in game.followers:
		_dot(f.cell(), Color(0.3, 0.65, 1.0) if cb else Follower.KINDS[f.kind]["color"].lightened(0.3))
	var enemies = game.get("enemies")
	if enemies != null:
		for e in enemies:
			if is_instance_valid(e) and e.visible:
				_dot(e.cell(), Color(1.0, 0.6, 0.0) if cb else Color(1.0, 0.2, 0.2))
	if game.poseidon and not game.poseidon.dead and game.poseidon.visible:
		_dot(game.poseidon.cell(), Color(0.3, 0.6, 1.0))
	if not game.zeus.dead:
		_dot(game.zeus.cell(), Color(1, 1, 1))
	# Flash a box around the latest event.
	if game.event_ping > 0.0 and (Settings.calm_flashes or int(game.event_ping * 4.0) % 2 == 0):
		var ev := GameMap.world_to_cell(game.last_event_at)
		for i in range(-3, 4):
			for d in [Vector2i(i, -3), Vector2i(i, 3), Vector2i(-3, i), Vector2i(3, i)]:
				_dot(ev + d, Color(1.0, 0.95, 0.4))
	# What the camera sees (v0.4.367): the view's outline on the ground, like Dungeon Keeper's
	# map, instead of four dots. It turns with the camera.
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var corners := [Vector2(WIDTH, 0), Vector2(vs.x, 0), Vector2(vs.x, vs.y), Vector2(WIDTH, vs.y)]
	var pts: Array[Vector2] = []
	for sc in corners:
		var g: Vector3 = game._ground_point(sc)
		pts.append(Vector2(g.x, g.z))   # world x/z is the cell grid (GameMap.world_to_cell)
	for i in 4:
		_line(pts[i], pts[(i + 1) % 4], Color(0.4, 1.0, 1.0))
	_tex.update(_img)

func _line(a: Vector2, b: Vector2, col: Color) -> void:
	var n := int(clampf(a.distance_to(b), 1.0, 400.0))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_dot(Vector2i(floori(p.x), floori(p.y)), col)

func _dot(c: Vector2i, col: Color) -> void:
	if c.x >= 0 and c.y >= 0 and c.x < _img.get_width() and c.y < _img.get_height():
		_img.set_pixelv(c, col)

func _on_minimap_input(e: InputEvent) -> void:
	# Right-click sends Zeus there, as on the map (v0.4.246).
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		var q: Vector2 = e.position / minimap.size * Vector2(game.map.width, game.map.height)
		var c := Vector2i(int(q.x), int(q.y))
		if game.zeus and not game.zeus.dead and game.map.in_bounds(c) and game.has_method("command"):
			if not game.command({"do": "zeus_move", "cell": c}):
				game.announce("Zeus can't find a way there.", Color(1.0, 0.7, 0.5))
		accept_event()
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		var p: Vector2 = e.position / minimap.size * Vector2(game.map.width, game.map.height)
		game.rig.position = Vector3(p.x, 0, p.y)
