extends Hud
## The table on the last page.
func _process(_d: float) -> void: queue_redraw()
func _draw() -> void: table(Vector2.ZERO, 1080)
