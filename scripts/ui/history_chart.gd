class_name HistoryChart
extends Control
## A small line chart for the end-of-level screen (v0.4.244): your followers and the
## Tidecallers on the map over the level, sampled every 30 seconds by main.gd.

var samples: Array = []   # [seconds, followers, enemies, offerings]
const LINES := [[1, "Followers", Color(1.0, 0.85, 0.4)], [2, "Tidecallers", Color(0.45, 0.8, 1.0)]]


func _init() -> void:
	custom_minimum_size = Vector2(420, 120)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2(36, 8), size - Vector2(44, 30))
	draw_rect(r, Color(0, 0, 0, 0.35))
	if samples.size() < 2:
		return
	var top := 1.0
	for s in samples:
		top = maxf(top, maxf(float(s[1]), float(s[2])))
	var t_end: float = maxf(1.0, float(samples.back()[0]))
	var font := get_theme_default_font()
	draw_string(font, Vector2(4, r.position.y + 12), str(int(top)), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.8, 0.8, 0.75))
	draw_string(font, Vector2(4, r.end.y), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.8, 0.8, 0.75))
	draw_string(font, Vector2(r.end.x - 60, r.end.y + 16), "%d min" % int(t_end / 60.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.8, 0.8, 0.75))
	var lx := r.position.x
	for line in LINES:
		var pts := PackedVector2Array()
		for s in samples:
			pts.append(Vector2(r.position.x + r.size.x * float(s[0]) / t_end, r.end.y - r.size.y * float(s[line[0]]) / top))
		draw_polyline(pts, line[2], 2.0, true)
		draw_string(font, Vector2(lx, r.end.y + 16), line[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, line[2])
		lx += 90
