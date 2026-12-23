class_name Ui
## Colours, fonts and small builders shared by every screen.

const INK := Color("1b100c")
const GLAZE := Color("241511")
const CLAY := Color("c26b38")
const CREAM := Color("f3e3c3")
const GOLD := Color("e6b63c")
const DIM := Color("b89c7d")
const KIND := {"love": Color("e2583a"), "friend": Color("e6b63c"), "spurned": Color("7d8aa0")}


static var big := false      ## Bigger text and buttons: on by itself on phones, or from Settings.


## A font size, a third larger when big text is on.
static func fs(n: int) -> int:
	return int(n * 1.32) if big else n


static func theme(large := false) -> Theme:
	big = large
	var t := Theme.new()
	t.default_font = load("res://fonts/InterTight.ttf")
	t.default_font_size = fs(25)
	for n in ["normal", "hover", "pressed", "disabled", "focus"]:
		t.set_stylebox(n, "Button", box(GLAZE if n in ["normal", "disabled"] else Color("3a2018"), CLAY if n != "disabled" else Color("5a4030"), 3 if n != "focus" else 5, 20 if big else 14))
	t.set_stylebox("focus", "Button", box(Color.TRANSPARENT, GOLD, 4, 14))
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", GOLD)
	t.set_color("font_focus_color", "Button", CREAM)
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_disabled_color", "Button", Color("8a705c"))
	t.set_stylebox("panel", "PanelContainer", box(Color(GLAZE, .96), CLAY, 4, 22))
	t.set_stylebox("normal", "LineEdit", box(INK, CLAY, 3, 12))
	t.set_stylebox("focus", "LineEdit", box(Color.TRANSPARENT, GOLD, 3, 12))
	t.set_color("font_color", "LineEdit", CREAM)
	t.set_color("font_color", "Label", CREAM)
	t.set_color("default_color", "RichTextLabel", CREAM)
	t.set_color("font_color", "CheckButton", CREAM)
	var italic := FontVariation.new()
	italic.base_font = t.default_font
	italic.variation_transform = Transform2D(Vector2(1, 0), Vector2(.2, 1), Vector2.ZERO)
	t.set_font("italics_font", "RichTextLabel", italic)
	for n in ["normal_font_size", "italics_font_size", "bold_font_size"]:
		t.set_font_size(n, "RichTextLabel", 42 if big else 31)
	return t


static func box(fill: Color, edge: Color, width: int, pad: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = edge
	b.set_border_width_all(width)
	b.set_corner_radius_all(3)
	b.content_margin_left = pad * 1.5
	b.content_margin_right = pad * 1.5
	b.content_margin_top = pad
	b.content_margin_bottom = pad
	return b


static func title(text: String, size := 44, color := GOLD) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load("res://fonts/CinzelDecorative-Bold.ttf"))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 10)
	return l


static func label(text: String, color := CREAM, size := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	if size > 0:
		l.add_theme_font_size_override("font_size", fs(size))
	return l


static func button(text: String, act: Callable, tip := "") -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.pressed.connect(act)
	return b


static func place(c: Control, x: float, y: float, w := 0.0, h := 0.0) -> Control:
	c.position = Vector2(x, y)
	if w > 0 or h > 0:
		c.custom_minimum_size = Vector2(w, h)
		c.size = Vector2(w, h)
	return c


## Fills the whole screen with a place, falling back to plain clay.
static func backdrop(place_id: String) -> TextureRect:
	var r := TextureRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture = picture("res://art/places/%s.png" % place_id)
	return r


static var _recent := {}

## Loads a picture, keeping the last few in memory: unpacking them is slow on phones.
static func picture(path: String) -> Texture2D:
	var t: Texture2D = _recent.get(path)
	if t == null:
		if not ResourceLoader.exists(path):
			return null
		t = load(path)
	_recent.erase(path)
	_recent[path] = t
	if _recent.size() > 40:
		_recent.erase(_recent.keys()[0])
	return t


static func focus(c: Control) -> void:
	(func(): if is_instance_valid(c) and c.is_inside_tree(): c.grab_focus()).call_deferred()


static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()
