extends Control
## The little eye that opens on a thing when its spirit can be heard.

var lit := true
var t := randf() * 6.0


func _process(d: float) -> void:
	t += d
	queue_redraw()


func _draw() -> void:
	pivot_offset = size / 2
	var c := size / 2
	var open := 1.0 if lit else .12
	if lit and fmod(t, 4.0) < .16:
		open = .1
	var pts: PackedVector2Array = []
	for i in 25:
		var a := i / 24.0 * TAU
		pts.append(c + Vector2(cos(a) * 26, sin(a) * 14 * open * (1.0 - .35 * absf(cos(a)))))
	if lit:
		draw_circle(c, 34 + sin(t * 2.0) * 3, Color(Ui.GOLD, .28))
	draw_colored_polygon(pts, Ui.CREAM if lit else Ui.DIM)
	draw_polyline(pts, Ui.INK, 4, true)
	if lit and open > .5:
		draw_circle(c, 8, Ui.INK)
		draw_circle(c + Vector2(-2, -3), 2.4, Ui.CREAM)
