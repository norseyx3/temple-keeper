extends Control
## The day's drops of nectar.

var full := 0


func _draw() -> void:
	for i in Game.NECTAR:
		var c := Vector2(14 + i * 28, size.y / 2 + 4)
		var pts: PackedVector2Array = [c + Vector2(0, -20)]
		for k in 13:
			var a := -.5 + k / 12.0 * (PI + 1.0)
			pts.append(c + Vector2(cos(a), sin(a)) * 10)
		draw_colored_polygon(pts, Ui.GOLD if i < full else Color("4a3428"))
		pts.append(pts[0])
		draw_polyline(pts, Ui.INK, 2.5, true)
