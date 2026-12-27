class_name Finder extends HBoxContainer
## Finds champions among many: a box to type a name or a pantheon in, and a list of the pantheons.
## Give it the tiles (hero -> Control) and, for pages with headings, what stands over and round each group of tiles.
signal changed(shown: Array)
var tiles := {}
var groups := []          # [heading, the container its tiles are in]
var box: LineEdit
var list: OptionButton

func setup(m: Node, wide := 250) -> Finder:
	add_theme_constant_override("separation", 8); size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box = m._box("", wide); box.placeholder_text = "Search a name or pantheon"; box.clear_button_enabled = true; box.max_length = 24; box.text_changed.connect(func(_t): sift()); add_child(box)
	list = OptionButton.new(); list.add_theme_font_override("font", Look.font); list.add_theme_font_size_override("font_size", 17); list.custom_minimum_size = Vector2(170, 40); list.focus_mode = Control.FOCUS_ALL
	for s in ["normal", "hover", "pressed", "focus"]: list.add_theme_stylebox_override(s, Look.box(Color(0.06, 0.07, 0.11) if s == "normal" else Color(0.1, 0.11, 0.17), Color(0.42, 0.4, 0.34) if s == "normal" else Look.GOLD, 2, 8))
	list.add_item("Every pantheon"); for p in Heroes.pantheons(): list.add_item(p)
	var menu := list.get_popup(); menu.add_theme_font_override("font", Look.font); menu.add_theme_font_size_override("font_size", 18); menu.add_theme_stylebox_override("panel", Look.box(Color(0.07, 0.08, 0.13), Look.GOLD, 2, 8))
	list.item_selected.connect(func(_i): sift()); add_child(list); return self

func clear() -> void: box.text = ""; list.select(0); sift()

func sift() -> void:
	var only := list.get_item_text(list.selected) if list.selected > 0 else ""; var shown := []
	for h in tiles:
		tiles[h].visible = fits(h, box.text, only)
		if tiles[h].visible: shown.append(h)
	for g in groups:
		var any: bool = g[1].get_children().any(func(k): return k.visible)
		g[0].visible = any; g[1].visible = any
	changed.emit(shown)

static func plain(t: String) -> String:   # "Cú Chulainn" is found by "cu ch"
	t = t.to_lower(); var out := ""
	for c in t:
		var i := "áàâäãéèêëíìîïóòôöõúùûüñç".find(c); out += "aaaaaeeeeiiiiooooouuuunc"[i] if i >= 0 else ("" if c in "'’.-" else c)
	return out.strip_edges()

static func fits(h: String, words: String, pantheon := "") -> bool:   # every word typed has to be found somewhere
	if pantheon and Heroes.pantheon(h) != pantheon: return false
	var d: Dictionary = Heroes.DATA[h]; var all := " " + plain("%s %s %s %s %s %s" % [d.name, d.title, d.from, Heroes.pantheon(h), Heroes.ALSO.get(Heroes.pantheon(h), ""), d.role])
	for w in plain(words).split(" ", false):
		if not (" " + w) in all: return false
	return true
