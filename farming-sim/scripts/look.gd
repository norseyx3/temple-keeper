class_name Look
## The look of every panel, button and label, in one place.

const GOLD := Color("e6c15a")
const TEXT := Color("ece6d8")
const DIM := Color("b3aa9a")
const BG := Color("1d1a26")

static func theme() -> Theme:
	var t := Theme.new()
	t.default_font = Art.text_font(450)
	t.default_font_size = 18
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color("7d776c"))
	for st in [["normal", "332e40", "5d5570"], ["hover", "443d56", "e6c15a"], ["pressed", "28243a", "e6c15a"], ["disabled", "24212e", "3b3648"], ["focus", "00000000", "e6c15a"]]:
		var b := box(Color(st[1]), Color(st[2]), 6 if st[0] != "focus" else 6, 1)
		b.content_margin_left = 14; b.content_margin_right = 14; b.content_margin_top = 7; b.content_margin_bottom = 7
		t.set_stylebox(st[0], "Button", b)
	t.set_stylebox("panel", "PanelContainer", box(Color(BG, .95), Color("8a7440"), 10, 2, 18))
	var tip := box(Color("120f1a"), Color("8a7440"), 6, 1, 10)
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", 16)
	var bar := box(Color("120f1a"), Color("4b4458"), 5, 1)
	t.set_stylebox("background", "ProgressBar", bar)
	t.set_stylebox("fill", "ProgressBar", box(GOLD, GOLD, 5, 0))
	return t

static func box(bg: Color, border: Color, radius := 8, width := 1, margin := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	if margin: b.set_content_margin_all(margin)
	return b

static func label(text: String, size := 18, color := TEXT, wrap := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap
	return l

static func heading(text: String, size := 30, color := GOLD) -> Label:
	var l := label(text, size, color)
	l.add_theme_font_override("font", Art.title_font())
	return l

static func button(text: String, fn: Callable, w := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.x = w
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func():
		Sfx.play("click")
		fn.call())
	return b

static func picture(t: Texture2D, size := 40) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.custom_minimum_size = Vector2(size, size)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func row(sep := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func col(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v
