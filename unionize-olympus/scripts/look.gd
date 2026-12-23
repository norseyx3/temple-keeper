class_name Look
## Colours, fonts and small building blocks for the interface. The style is Greek pottery
## crossed with a union poster: black, terracotta, cream, and one loud red.

const INK := Color("1b1512")
const INK2 := Color("2a201b")
const CLAY := Color("d9824a")
const CLAY_DIM := Color("8a5534")
const CREAM := Color("f3e9d2")
const SOFT := Color("c9b795")
const RED := Color("c8402f")
const GOLD := Color("e6bf55")
const GREEN := Color("8fc267")
const BLUE := Color("7fb0dc")
const COST := [Color("b9ab90"), Color("8fb86a"), Color("6fa3d8"), Color("c07ad0"), Color("e6bf55")]

static var title_font: Font
static var body: Font
static var bold: Font
static var _tex := {}

static func tex(path: String) -> Texture2D:
	## path without extension, e.g. "units/echo". Missing art gives null.
	if not _tex.has(path):
		var p := "res://art/%s.png" % path
		_tex[path] = load(p) if ResourceLoader.exists(p) else null
	return _tex[path]

static func make_theme() -> Theme:
	title_font = load("res://fonts/CinzelDecorative-Bold.ttf")
	body = _weight(500)
	bold = _weight(750)
	var t := Theme.new()
	t.default_font = body
	t.default_font_size = 17
	t.set_color("font_color", "Label", CREAM)
	t.set_color("default_color", "RichTextLabel", CREAM)
	t.set_font("bold_font", "RichTextLabel", bold)
	t.set_font("font", "Button", bold)
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_disabled_color", "Button", Color(SOFT, 0.45))
	t.set_stylebox("normal", "Button", box(INK2, CLAY_DIM, 2, 10))
	t.set_stylebox("hover", "Button", box(Color("3a2a21"), CLAY, 2, 10))
	t.set_stylebox("pressed", "Button", box(INK, GOLD, 2, 10))
	t.set_stylebox("disabled", "Button", box(INK, Color(CLAY_DIM, 0.4), 2, 10))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", box(Color(INK, 0.94), CLAY_DIM, 2, 14))
	return t

static func _weight(w: int) -> Font:
	var f := FontVariation.new()
	f.base_font = load("res://fonts/InterTight.ttf")
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	return f

static func box(fill: Color, edge: Color, width := 2, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(3)
	s.set_content_margin_all(pad)
	return s

static func label(text: String, size := 17, color := CREAM, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if font:
		l.add_theme_font_override("font", font)
	return l

static func wrapped(text: String, width: float, size := 16, color := SOFT) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	return l

static func button(text: String, act: Callable, size := 18) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	b.pressed.connect(act)
	return b

static func loud(b: Button) -> Button:
	## The one button you're meant to press next.
	b.add_theme_stylebox_override("normal", box(Color("a5301f"), Color("e8765a"), 2, 12))
	b.add_theme_stylebox_override("hover", box(Color("c13c28"), CREAM, 2, 12))
	b.add_theme_stylebox_override("pressed", box(Color("7d2216"), GOLD, 2, 12))
	return b

static func icon(path: String, px: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex(path)
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func vbox(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func hbox(gap := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h

static func meander(ci: CanvasItem, from: Vector2, width: float, h: float, color: Color) -> void:
	## A Greek key border, drawn with lines.
	var u := h / 4.0
	var x := from.x
	var y := from.y
	while x + u * 5.0 <= from.x + width:
		ci.draw_polyline(PackedVector2Array([
			Vector2(x, y + h), Vector2(x, y), Vector2(x + u * 4, y), Vector2(x + u * 4, y + u * 3),
			Vector2(x + u * 2, y + u * 3), Vector2(x + u * 2, y + u * 1.8)]), color, maxf(1.5, u * 0.55))
		ci.draw_line(Vector2(x, y + h), Vector2(x + u * 5.0, y + h), color, maxf(1.5, u * 0.55))
		x += u * 5.0
