class_name Look
## Fonts, colours and small UI builders shared by the menus and the HUD.
const INK := Color(0.08, 0.09, 0.13)
const PANEL := Color(0.1, 0.12, 0.18, 0.88)
const GOLD := Color(0.86, 0.73, 0.4)
const CREAM := Color(0.95, 0.92, 0.82)
const DIM := Color(0.68, 0.68, 0.66)
const ROLE_COL := {"Tank": Color(1.0, 0.76, 0.35), "Fighter": Color(1.0, 0.55, 0.42), "Ranged": Color(0.55, 0.75, 1.0), "Support": Color(0.5, 0.92, 0.6)}
static var title_font: Font
static var font: Font
static var bold: Font
static var faces := {}           # hero -> portrait Texture2D

static func ready() -> void:
	if font: return
	var tf := FontVariation.new(); tf.base_font = load("res://fonts/CinzelDecorative-Bold.ttf")
	var ts := TextServerManager.get_primary_interface()
	tf.opentype_features = {ts.name_to_tag("liga"): 0, ts.name_to_tag("dlig"): 0, ts.name_to_tag("clig"): 0, ts.name_to_tag("calt"): 0, ts.name_to_tag("kern"): 0}; title_font = tf
	var base := load("res://fonts/InterTight.ttf")
	var a := FontVariation.new(); a.base_font = base; a.variation_opentype = {ts.name_to_tag("wght"): 500}; font = a
	var b := FontVariation.new(); b.base_font = base; b.variation_opentype = {ts.name_to_tag("wght"): 720}; bold = b

static func label(text: String, size := 20, col := CREAM, f: Font = null) -> Label:
	var l := Label.new(); l.text = text
	l.add_theme_font_override("font", f if f else font); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	return l

static func box(bg: Color, border := Color.TRANSPARENT, w := 2, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = border; s.set_border_width_all(w if border.a > 0 else 0); s.set_content_margin_all(pad); s.set_corner_radius_all(7); s.anti_aliasing = true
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
	b.mouse_entered.connect(func(): _lift(b, 1.04); if not b.disabled: Sfx.ui("hover", -10.0)); b.mouse_exited.connect(_lift.bind(b, 1.0)); b.button_down.connect(_lift.bind(b, 0.97)); b.button_up.connect(_lift.bind(b, 1.0))
	return b
static func _lift(b: Button, to: float) -> void:   # a button comes up to meet the cursor and gives when it is pressed
	if not b.is_inside_tree() or b.disabled: return
	b.pivot_offset = b.size * 0.5; b.create_tween().tween_property(b, "scale", Vector2.ONE * to, 0.07).set_ease(Tween.EASE_OUT)

static func style(b: Button, on := false) -> void:
	var up := box(Color(0.24, 0.27, 0.38, 0.96) if on else Color(0.14, 0.16, 0.24, 0.92), GOLD if on else Color(0.42, 0.4, 0.34), 2)
	var plain := frame("button", up)   # one drawing is enough: the other states fall back to it
	var own := plain != up
	b.add_theme_stylebox_override("normal", frame("button_pressed", plain) if on and own else plain)
	b.add_theme_stylebox_override("hover", frame("button_hover", plain if own else box(Color(0.22, 0.25, 0.36, 0.96), GOLD, 2)))
	b.add_theme_stylebox_override("pressed", frame("button_pressed", plain if own else box(Color(0.3, 0.28, 0.24), GOLD, 2)))
	b.add_theme_stylebox_override("disabled", frame("button_disabled", plain if own else box(Color(0.1, 0.11, 0.15, 0.8), Color(0.25, 0.25, 0.25), 2)))
	for n in ["normal", "hover"]: var x := b.get_theme_stylebox(n) as StyleBoxFlat; if x: x.set_corner_radius_all(10); x.shadow_color = Color(0, 0, 0, 0.45); x.shadow_size = 1; x.shadow_offset = Vector2(0, 3)   # a little thickness under the edge
	var down := b.get_theme_stylebox("pressed") as StyleBoxFlat; if down: down.set_corner_radius_all(10)
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, CREAM, 2))
	b.add_theme_color_override("font_color", GOLD.lightened(0.3) if on else CREAM); b.add_theme_color_override("font_hover_color", Color.WHITE); b.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45))

static func chief(b: Button) -> Button:   # the one button on a page that most people came for: gold all over
	if Art.tex("ui", "button"): return b
	for x in [["normal", Color(0.93, 0.72, 0.3)], ["hover", Color(1, 0.82, 0.42)], ["pressed", Color(0.8, 0.58, 0.22)]]: var s := box(x[1], Color(1, 0.92, 0.66), 2); s.set_corner_radius_all(12); s.shadow_color = Color(0.36, 0.22, 0.05, 0.9); s.shadow_size = 1; s.shadow_offset = Vector2(0, 4 if x[0] != "pressed" else 1); b.add_theme_stylebox_override(x[0], s)
	for n in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(n, Color(0.17, 0.1, 0.05))
	return b

static func pill(wide: int, tall: int, back: Color, dot: float, front: Color) -> ImageTexture:   # a round-ended bar with a knob at `dot` (0 left, 1 right); less than nothing: the knob alone
	var i := Image.create_empty(wide, tall, false, Image.FORMAT_RGBA8); var r := tall * 0.5
	for y in tall: for x in wide:
		var q := Vector2(x + 0.5, y + 0.5); var bar := r - 0.5 - q.distance_to(Vector2(clampf(q.x, r, wide - r), r)); var knob := r - 3.0 - q.distance_to(Vector2(lerpf(r, wide - r, maxf(dot, 0.0)), r)); var c := Color(back, clampf(bar, 0.0, 1.0) * back.a)
		c = c.lerp(front, clampf(knob, 0.0, 1.0)); c.a = maxf(c.a, clampf(knob, 0.0, 1.0)); i.set_pixel(x, y, c)
	return ImageTexture.create_from_image(i)
static func slider(s: HSlider) -> void:
	var back := box(Color(0.07, 0.08, 0.12), Color(0.3, 0.3, 0.34), 1, 0); back.content_margin_top = 5; back.content_margin_bottom = 5; s.add_theme_stylebox_override("slider", back)
	for n in ["grabber_area", "grabber_area_highlight"]: var full := box(GOLD if n == "grabber_area" else GOLD.lightened(0.2), Color.TRANSPARENT, 0, 0); full.content_margin_top = 5; full.content_margin_bottom = 5; s.add_theme_stylebox_override(n, full)
	var knob := pill(26, 26, Color(0.2, 0.13, 0.05), 0.0, CREAM); for n in ["grabber", "grabber_highlight", "grabber_disabled"]: s.add_theme_icon_override(n, knob)
static func switch(b: CheckButton) -> void:
	b.add_theme_icon_override("checked", pill(50, 26, GOLD, 1.0, Color(0.17, 0.1, 0.05))); b.add_theme_icon_override("unchecked", pill(50, 26, Color(0.26, 0.28, 0.36), 0.0, Color(0.72, 0.72, 0.74)))
	for n in ["font_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(n, CREAM)
	b.add_theme_color_override("font_hover_color", Color.WHITE); b.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	var bare := StyleBoxEmpty.new(); bare.content_margin_top = 4; bare.content_margin_bottom = 4   # in line with everything above and below
	for n in ["normal", "pressed", "hover", "hover_pressed", "disabled"]: b.add_theme_stylebox_override(n, bare)

static func panel(pad := 18) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", frame("panel", box(PANEL, Color(0.42, 0.4, 0.34), 2, pad), pad)); var x := p.get_theme_stylebox("panel") as StyleBoxFlat; if x: x.set_corner_radius_all(14)
	return p

## Photographs every fighter once, for buttons and the HUD.
static func portraits(host: Node) -> void:
	if faces or DisplayServer.get_name() == "headless": return
	var shots := {}; var soft := Shader.new(); soft.code = "shader_type canvas_item; render_mode blend_mul; void fragment() { vec2 e = min(UV, 1.0 - UV); vec2 q = max(vec2(0.13) - e, 0.0); COLOR = vec4(1.0, 1.0, 1.0, 1.0 - smoothstep(0.115, 0.13, length(q))); }"
	var back := Shader.new(); back.code = "shader_type spatial; render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled; uniform vec4 col : source_color; void fragment(){ float r = length((SCREEN_UV - vec2(0.5, 0.42)) * vec2(1.0, 1.1)); vec3 g = vec3(dot(col.rgb, vec3(0.3, 0.55, 0.15))); vec3 c = mix(g, col.rgb, 0.8); ALBEDO = mix(c * 0.95 + 0.06, c * 0.26 + vec3(0.02, 0.024, 0.05), smoothstep(0.05, 0.62, r)); }"   # their own colour, bright behind the head
	for h in Heroes.every():
		if Art.tex("portraits", h): faces[h] = Art.tex("portraits", h); continue
		var d: Dictionary = Heroes.DATA[h]
		var v := SubViewport.new(); v.size = Vector2i(160, 160); v.own_world_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; v.msaa_3d = Viewport.MSAA_4X
		host.add_child(v)
		var x := Art.model(d.model); v.add_child(x)
		light(v)
		for q in [[Vector3(-0.25, PI + 0.5, 0), 0.8, Color(1, 0.95, 0.88)], [Vector3(-0.5, -0.5, 0), 0.9, Color(d.color).lightened(0.5)]]: var fill := DirectionalLight3D.new(); fill.rotation = q[0]; fill.light_energy = q[1]; fill.light_color = q[2]; v.add_child(fill)   # one on the face, one from behind along the edges
		var wall := MeshInstance3D.new(); wall.mesh = QuadMesh.new(); (wall.mesh as QuadMesh).size = Vector2(6, 6); var paint := ShaderMaterial.new(); paint.shader = back; paint.set_shader_parameter("col", d.color); wall.material_override = paint; v.add_child(wall)
		var c := Camera3D.new(); v.add_child(c)
		var at := Vector3(0, d.eye / 16.0, 0); var s: float = 0.4 * d.top / 11.5; var look := Eyes.open(x)   # the look goes in the middle of the picture, whatever sits on the head
		if look:
			at = look.global_position; s = clampf((look.get_parent() as MeshInstance3D).get_aabb().size.x * 1.85, s * 0.72, s * 1.05)
			if absf(at.x) > 0.1: s *= 1.25   # carried under an arm: the rest has to show as well
		c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = s
		c.look_at_from_position(at + Vector3(-1.2, 0.35, -2.6), at + Vector3(0, s * 0.03, 0)); wall.transform = Transform3D(c.basis, c.position - c.basis.z * 6.0)
		var edge := ColorRect.new(); edge.size = Vector2(v.size); edge.material = ShaderMaterial.new(); edge.material.shader = soft; v.add_child(edge)   # what the picture cuts off fades out
		var blank := Image.create_empty(160, 160, true, Image.FORMAT_RGBA8); faces[h] = ImageTexture.create_from_image(blank); shots[h] = v
	if shots.is_empty(): return
	await RenderingServer.frame_post_draw   # then keep only the pictures, with smaller copies so that they stay smooth in small places
	for h in shots:
		var i: Image = shots[h].get_texture().get_image(); i.convert(Image.FORMAT_RGBA8); i.generate_mipmaps(); faces[h].update(i); shots[h].queue_free()

static func light(v: Node) -> void:
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.7, PI - 0.6, 0); l.light_energy = 1.5; v.add_child(l)
	var w := WorldEnvironment.new(); var e := Environment.new(); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.75, 0.75, 0.88); e.ambient_light_energy = 0.9
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); w.environment = e; v.add_child(w)
