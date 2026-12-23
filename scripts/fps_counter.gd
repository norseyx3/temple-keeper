class_name FpsCounter
extends CanvasLayer
## Frames-per-second readout in the top-right corner, shown when Options > "Show FPS" is on
## (v0.4.232). One copy lives on the window for the whole session.

static var _made := false
var _label: Label


static func ensure() -> void:
	if _made:
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	_made = true
	tree.root.add_child.call_deferred(FpsCounter.new())


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.anchor_left = 1.0
	_label.anchor_right = 1.0
	_label.offset_left = -110
	_label.offset_right = -8
	_label.offset_top = 4
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func _process(_delta: float) -> void:
	visible = Settings.show_fps
	if visible:
		_label.text = "%d FPS" % Engine.get_frames_per_second()
