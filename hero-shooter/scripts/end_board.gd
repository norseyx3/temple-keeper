extends Hud
## The scoreboard on the end screen.
var mm: Match
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func _process(_dt: float) -> void: queue_redraw()
func _draw() -> void:
	if mm == null or not is_instance_valid(mm): return
	f = mm.me
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.05, 0.1, 0.55))
	Hud.board(self, size * 0.5 - Vector2(520, 235), mm, f)
