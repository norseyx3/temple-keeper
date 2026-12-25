class_name Look
## Fonts, colours and small UI builders shared by the menus and the HUD.
const INK := Color(0.08, 0.09, 0.13)
const PANEL := Color(0.1, 0.12, 0.18, 0.88)
const GOLD := Color(0.86, 0.73, 0.4)
const CREAM := Color(0.95, 0.92, 0.82)
const DIM := Color(0.68, 0.68, 0.66)
const ROLE_COL := {"Tank": Color(0.45, 0.68, 1.0), "Damage": Color(1.0, 0.55, 0.42), "Support": Color(0.5, 0.92, 0.6)}
const FRIEND := Color(0.3, 0.66, 1.0)
const FOES := [["Red", Color(1.0, 0.24, 0.18)], ["Yellow", Color(1.0, 0.9, 0.1)], ["Magenta", Color(1.0, 0.2, 0.9)]]   # the player picks one in Options
static func foe() -> Color: return FOES[Settings.foe_col % FOES.size()][1]
static var title_font: Font
static var font: Font
static var bold: Font
static var faces := {}           # hero -> portrait Texture2D

static func ready() -> void:
	if font: return
	var tf := FontVariation.new(); tf.base_font = load("res://fonts/CinzelDecorative-Bold.ttf")
	var ts := TextServerManager.get_primary_interface()
	tf.opentype_features = {ts.name_to_tag("liga"): 0, ts.name_to_tag("dlig"): 0, ts.name_to_tag("clig"): 0}; title_font = tf
	var base := load("res://fonts/InterTight.ttf")
	var a := FontVariation.new(); a.base_font = base; a.variation_opentype = {ts.name_to_tag("wght"): 500}; font = a
	var b := FontVariation.new(); b.base_font = base; b.variation_opentype = {ts.name_to_tag("wght"): 720}; bold = b

static func label(text: String, size := 20, col := CREAM, f: Font = null) -> Label:
	var l := Label.new(); l.text = text
	l.add_theme_font_override("font", f if f else font); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	return l

static func box(bg: Color, border := Color.TRANSPARENT, w := 2, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = border; s.set_border_width_all(w if border.a > 0 else 0); s.set_content_margin_all(pad); s.set_corner_radius_all(10); s.corner_detail = 6
	return s

## A drawn frame from art/ui: the outer 6 pixels stay as they are, the middle stretches. Each pixel shows as 2.
static func frame(n: String, fall: StyleBox, pad := 12) -> StyleBox:
	var t := Art.tex("ui", n)
	if t == null: return fall
	var s := StyleBoxTexture.new(); var i := t.get_image(); i.resize(i.get_width() * 2, i.get_height() * 2, Image.INTERPOLATE_NEAREST)
	s.texture = ImageTexture.create_from_image(i); s.set_texture_margin_all(12); s.set_content_margin_all(pad); return s

static func button(text: String, act: Callable, size := 22, wide := 0) -> Button:
	var b := Button.new(); b.text = text; b.custom_minimum_size.x = wide
	b.add_theme_font_override("font", bold); b.add_theme_font_size_override("font_size", size)
	style(b)
	b.pressed.connect(func(): Sfx.ui("click"); act.call())
	return b

static func lead(b: Button) -> Button:   # the one button most people are here for: gold, with dark letters
	if frame("button", null) != null: return b   # the player drew buttons of their own
	b.add_theme_stylebox_override("normal", box(Color(0.93, 0.74, 0.36), Color(1, 0.93, 0.70), 2)); b.add_theme_stylebox_override("hover", box(Color(1.0, 0.84, 0.48), Color.WHITE, 2)); b.add_theme_stylebox_override("pressed", box(Color(0.80, 0.60, 0.26), Color(1, 0.93, 0.70), 2))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: b.add_theme_color_override(c, Color(0.16, 0.10, 0.05))
	return b

static func style(b: Button, on := false) -> void:
	var up := box(Color(0.32, 0.36, 0.52, 0.97) if on else Color(0.13, 0.15, 0.25, 0.9), GOLD if on else Color(1, 1, 1, 0.16), 3 if on else 2)
	var plain := frame("button", up)   # one drawing is enough: the other states fall back to it
	var own := plain != up
	b.add_theme_stylebox_override("normal", frame("button_pressed", plain) if on and own else plain)
	b.add_theme_stylebox_override("hover", frame("button_hover", plain if own else box(Color(0.3, 0.34, 0.52, 0.98), GOLD, 2)))
	b.add_theme_stylebox_override("pressed", frame("button_pressed", plain if own else box(Color(0.3, 0.28, 0.24), GOLD, 2)))
	b.add_theme_stylebox_override("disabled", frame("button_disabled", plain if own else box(Color(0.1, 0.11, 0.15, 0.8), Color(0.25, 0.25, 0.25), 2)))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, CREAM, 2))
	b.add_theme_color_override("font_color", GOLD.lightened(0.3) if on else CREAM); b.add_theme_color_override("font_hover_color", Color.WHITE); b.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45))
	if b.has_meta("tight"): for k in ["normal", "hover", "pressed", "disabled", "focus"]: if b.has_theme_stylebox_override(k): var x: StyleBox = b.get_theme_stylebox(k).duplicate(); x.set_content_margin_all(3); b.add_theme_stylebox_override(k, x)   # a face fills its frame

static func panel(pad := 18) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", frame("panel", box(PANEL, Color(1, 1, 1, 0.12), 2, pad), pad)); return p

## A picture of every fighter, for buttons and the HUD: from art/portraits (tools/portraits.gd), or photographed here when the player brought a model of their own.
static func portraits(host: Node) -> void:
	if faces or DisplayServer.get_name() == "headless": return
	for h in Heroes.ORDER:
		if Art.tex("portraits", h) and (Art.mine("portraits", h) or not Art.mine("models", Heroes.DATA[h].model)): faces[h] = Art.tex("portraits", h); continue
		var d: Dictionary = Heroes.DATA[h]
		var v := SubViewport.new(); v.size = Vector2i(320, 320); v.own_world_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; v.msaa_3d = Viewport.MSAA_4X
		host.add_child(v)
		var x := Art.prop(d.model); v.add_child(x)
		light(v)
		var c := Camera3D.new(); v.add_child(c)
		var y: float = d.eye / 16.0; var s: float = 0.2 * d.top / 11.5
		c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = s * 1.45
		c.look_at_from_position(Vector3(-1.2, y + 0.25, -2.6), Vector3(0, y + s * 0.12, 0))
		faces[h] = v.get_texture()

static func light(v: Node) -> void:
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.7, PI - 0.6, 0); l.light_energy = 0.8; l.light_color = Color(1, 0.95, 0.87); l.shadow_enabled = true; l.shadow_opacity = 0.6; v.add_child(l)
	var back := DirectionalLight3D.new(); back.rotation = Vector3(-0.35, 0.7, 0); back.light_energy = 0.35; back.light_color = Color(0.7, 0.8, 1.0); v.add_child(back)   # a cool edge from behind
	var w := WorldEnvironment.new(); var e := Environment.new(); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.75, 0.75, 0.88); e.ambient_light_energy = 0.5
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); w.environment = e; v.add_child(w)

static func switch_(on: bool) -> ImageTexture:   # gold and to the right when on, an empty outline when off: clear at a glance either way
	var i := Image.new()
	i.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="46" height="24"><rect x="1.5" y="1.5" width="43" height="21" rx="10.5" fill="%s" stroke="%s" stroke-width="2"/><circle cx="%d" cy="12" r="7" fill="%s"/></svg>' % (["#c9a24a", "#ffe6a0", 33, "#fffaf0"] if on else ["#141830", "#7f86a8", 13, "#a9afcb"]))
	return ImageTexture.create_from_image(i)
