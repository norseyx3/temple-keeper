class_name Toast
extends CanvasLayer
## A small card that slides in at the top right for a few seconds (v0.4.242), used for
## achievements. Shows Hya's achievement icon when there is one.

const SHOW_TIME := 4.5


static func pop(parent: Node, title: String, text: String, icon: Texture2D = null) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var t := Toast.new()
	t.layer = 60
	parent.add_child(t)
	t._build(title, text, icon)


func _build(title: String, text: String, icon: Texture2D) -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -360
	panel.offset_right = -12
	panel.offset_top = 48
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.06, 0.92)
	sb.border_color = Color(1.0, 0.82, 0.35)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(10)
	if UiArt.box("panel") == null:
		panel.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	if icon:
		var ir := TextureRect.new()
		ir.texture = icon
		ir.custom_minimum_size = Vector2(48, 48)
		ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ir.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		row.add_child(ir)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var head := Label.new()
	head.text = title
	head.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	head.add_theme_font_size_override("font_size", 18)
	UiArt.titled(head)
	col.add_child(head)
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(240, 0)
	col.add_child(body)
	add_child(panel)
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)
	tw.tween_interval(SHOW_TIME)
	tw.tween_property(panel, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)
