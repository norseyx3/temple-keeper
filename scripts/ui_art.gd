class_name UiArt
extends RefCounted
## Hya's own UI art (v0.4.191). Drop PNGs into art/ui/ and the menus and side panel use them;
## anything missing keeps the built-in look. See docs/ART_SPEC.md "UI elements".
##   art/ui/panel.png          side panel, pause menu and popup backgrounds (9-slice)
##   art/ui/button.png         button, plus button_hover / button_pressed / button_disabled
##   art/ui/tab.png            selected tab, plus tab_off (unselected) / tab_hover
##   art/ui/bar.png, bar_fill.png   progress bar back and fill
##   art/ui/tooltip.png        tooltip background
##   art/ui/frame.png          the frame around the minimap
##   art/ui/font.ttf (or .otf) the font for everything (default fonts/InterTight.ttf)
##   art/ui/title_font.ttf (or .otf) the font for titles (default fonts/CinzelDecorative-Bold.ttf)
##   art/ui/icons/<name>.png   icons on buttons: room_treasury, trap_spikes, lightning_bolt,
##                             blessing_walls, gold, faith ... (UiArt.ICONS lists every name)

const DIR := "res://art/ui/"
const SLICE := 6          # border pixels that stay unstretched in 9-slice pieces
const ICON_MAX := 24      # icons bigger than this are shrunk on buttons
const TEXT := Color(0.95, 0.9, 0.8)

static var dir := DIR     # tests point this somewhere else
static var _tex := {}
static var _theme: Theme
static var _theme_done := false

static func clear_cache() -> void:
	_tex.clear()
	_theme = null
	_theme_done = false
	_title_done = false

static func tex(name: String) -> Texture2D:
	if _tex.has(name):
		return _tex[name]
	var t: Texture2D = null
	var p: String = dir + name + ".png"
	if ResourceLoader.exists(p):
		t = load(p)
	elif FileAccess.file_exists(p):
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img:
			t = ImageTexture.create_from_image(img)
	_tex[name] = t
	return t

static func icon(name: String) -> Texture2D:
	return tex("icons/" + name)

static func box(name: String) -> StyleBoxTexture:
	var t := tex(name)
	if t == null:
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = t
	var m := mini(SLICE, int(mini(t.get_width(), t.get_height()) / 3.0))
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		sb.set_texture_margin(side, m)
		# Less padding above and below, so a framed side panel still fits on screen (v0.4.318).
		sb.set_content_margin(side, m + 2 if side == SIDE_LEFT or side == SIDE_RIGHT else maxi(2, m - 2))
	return sb

## Game fonts chosen by Hya (v0.4.218, both SIL Open Font Licence, in fonts/): Inter Tight for
## all text, Cinzel Decorative for titles. art/ui/font.* and art/ui/title_font.* override them.
const BODY_FONT := "res://fonts/InterTight.ttf"
const TITLE_FONT := "res://fonts/CinzelDecorative-Bold.ttf"
static var _title_font: Font = null
static var _body: FontVariation = null
static var _title_done := false

static func font() -> Font:
	var own := _font_file("font")
	if own:
		return own
	if _body == null and ResourceLoader.exists(BODY_FONT):
		# Inter Tight is a variable font; its default instance is thin, so pick a sturdy weight
		# that reads well light-on-dark.
		_body = FontVariation.new()
		_body.base_font = load(BODY_FONT)
		_body.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 480}
	return _body

static func title_font() -> Font:
	if not _title_done:
		_title_done = true
		_title_font = _font_file("title_font")
		if _title_font == null and ResourceLoader.exists(TITLE_FONT):
			_title_font = load(TITLE_FONT)
	return _title_font

## Sets a heading or screen title in the title font.
static func titled(c: Control) -> void:
	var f := title_font()
	if f:
		c.add_theme_font_override("font", f)

static func _font_file(name: String) -> Font:
	for ext in ["ttf", "otf"]:
		var p: String = dir + name + "." + ext
		if ResourceLoader.exists(p):
			return load(p)
		if FileAccess.file_exists(p):
			var f := FontFile.new()
			if f.load_dynamic_font(ProjectSettings.globalize_path(p)) == OK:
				f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
				return f
	return null

## A plain 16x16 tick box: a light outline, with a gold tick when on.
static func _drawn_box(on: bool) -> Texture2D:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.82, 0.8, 0.72)
	for i in range(1, 15):
		for j in [1, 14]:
			img.set_pixel(i, j, edge)
			img.set_pixel(j, i, edge)
	for y in range(2, 14):
		for x in range(2, 14):
			img.set_pixel(x, y, Color(0.08, 0.08, 0.1, 0.85))
	if on:
		var gold := Color(1.0, 0.82, 0.35)
		for p in [Vector2i(4, 8), Vector2i(5, 9), Vector2i(6, 10), Vector2i(7, 9), Vector2i(8, 8), Vector2i(9, 7), Vector2i(10, 6), Vector2i(11, 5)]:
			img.set_pixel(p.x, p.y, gold)
			img.set_pixel(p.x, p.y - 1, gold)
	return ImageTexture.create_from_image(img)

## A Theme built from whatever pieces exist, or null when there are none.
static func theme() -> Theme:
	if _theme_done:
		return _theme
	_theme_done = true
	var th := Theme.new()
	var any := false
	var pieces := {
		["Button", "normal"]: "button", ["Button", "hover"]: "button_hover",
		["Button", "pressed"]: "button_pressed", ["Button", "disabled"]: "button_disabled",
		["Button", "hover_pressed"]: "button_pressed",
		["OptionButton", "normal"]: "button", ["OptionButton", "hover"]: "button_hover",
		["OptionButton", "pressed"]: "button_pressed",
		["PanelContainer", "panel"]: "panel", ["Panel", "panel"]: "panel",
		["PopupMenu", "panel"]: "panel",
		["TabContainer", "panel"]: "panel", ["TabContainer", "tab_selected"]: "tab",
		["TabContainer", "tab_unselected"]: "tab_off", ["TabContainer", "tab_hovered"]: "tab_hover",
		["ProgressBar", "background"]: "bar", ["ProgressBar", "fill"]: "bar_fill",
		["TooltipPanel", "panel"]: "tooltip",
	}
	for k in pieces:
		var sb := box(pieces[k])
		if sb == null and str(pieces[k]).begins_with("button_"):
			sb = box("button")   # one button picture is enough to start
		if sb:
			th.set_stylebox(k[1], k[0], sb)
			any = true
	if box("panel") == null:
		# No panel art yet: a solid dark window with a bronze edge, so menus over the game
		# stay readable (v0.4.261). Hya's panel.png replaces it.
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.06, 0.05, 0.96)
		sb.border_color = Color(0.75, 0.6, 0.3)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(12)
		th.set_stylebox("panel", "PanelContainer", sb)
		any = true
	if box("button"):
		th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			th.set_color(c, "Button", TEXT)
	for k in [["checked", "check_on"], ["unchecked", "check_off"]]:   # tick boxes (v0.4.212)
		var t := tex(k[1])
		if t == null:
			t = _drawn_box(k[1] == "check_on")   # visible on dark panels until Hya draws their own (v0.4.232)
		th.set_icon(k[0], "CheckBox", t)
		any = true
	var f := font()
	if f:
		th.default_font = f
		any = true
	_theme = th if any else null
	return _theme

## Puts the theme on the whole window (title, game, editor) and keeps pixel art crisp.
static func apply(tree: SceneTree) -> void:
	var th := theme()
	tree.root.theme = th
	if th == null:
		return
	tree.root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	# Controls under a CanvasLayer don't see the window's theme, so each top Control gets it.
	if not tree.node_added.is_connected(_adopt):
		tree.node_added.connect(_adopt)
	for n in tree.root.find_children("*", "Control", true, false):
		_adopt(n)

static func _adopt(n: Node) -> void:
	if n is Control and not (n.get_parent() is Control) and (n as Control).theme == null:
		(n as Control).theme = theme()

## The window's icon from art/ui/icon.png, if drawn (v0.4.210). 32x32 or 64x64 works well.
static func apply_window_icon() -> void:
	var t := tex("icon")
	if t and DisplayServer.get_name() != "headless":
		DisplayServer.set_icon(t.get_image())

## Gives a button its icon if Hya drew one.
static func put_icon(b: Button, name: String) -> void:
	var t := icon(name)
	if t == null:
		return
	b.icon = t
	b.add_theme_constant_override("icon_max_width", ICON_MAX)

## Every icon name the game looks for, for the art guide and the tests.
static func icon_names() -> Array:
	var out := ["gold", "faith", "dig", "sell", "hero"]
	for id in Config.RELICS:
		out.append("relic_" + str(id))   # relic cards (v0.4.280)
	for r in Rooms.INFO:
		out.append(str(Rooms.INFO[r]["art"]))
	for p in Powers.INFO:
		out.append(snake(Powers.INFO[p]["label"]))
	for id in Blessings.INFO:
		out.append("blessing_" + str(id))
	return out

static func snake(s: String) -> String:
	return s.to_lower().replace("'", "").replace(" ", "_")
