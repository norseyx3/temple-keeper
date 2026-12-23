extends Control
## What every small game shares: a panel over the scene, a title, one line of help, and a result.
## Results: 0 it went badly, 1 it went fine, 2 it went beautifully. Nobody minds a 0.

signal finished(result: int)

const AREA := Rect2(300, 170, 1000, 600)

var who := ""
var main: Control
var over := false
var info := Label.new()
var t := 0.0


func heading() -> String: return ""
func help() -> String: return ""
func start() -> void: pass
## Used by the automatic tester.
func bot() -> void: done(1)


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	var title := Ui.title(heading(), 40)
	add_child(Ui.place(title, AREA.position.x + 30, AREA.position.y + 14))
	var h := Ui.label(help(), Ui.DIM, 23 if not Ui.big else 20)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(Ui.place(h, AREA.position.x + 32, AREA.position.y + 68, 936, 60))
	info.add_theme_font_size_override("font_size", 27)
	add_child(Ui.place(info, AREA.position.x + 32, AREA.end.y - 52))
	var skip := Ui.button("Skip", done.bind(1), "Skip this game. The evening still goes well enough.")
	skip.focus_mode = FOCUS_NONE
	skip.add_theme_font_size_override("font_size", Ui.fs(19))
	add_child(skip)
	skip.position = AREA.end - skip.get_combined_minimum_size() - Vector2(14, 10)
	start()


func _process(d: float) -> void:
	t += d
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Ui.INK, .55))
	draw_rect(AREA, Ui.GLAZE)
	draw_rect(AREA, Ui.CLAY, false, 6)
	paint()


func paint() -> void: pass


func say(text: String) -> void:
	info.text = text


## Shows the last words for a moment, then hands back the result.
func done(result: int, words := "") -> void:
	if over:
		return
	over = true
	if words != "":
		say(words)
		await get_tree().create_timer(1.6).timeout
	finished.emit(result)


func date_name() -> String:
	return Story.people[who].name if Story.people.has(who) else "They"


func star(at: Vector2, r: float, col: Color) -> void:
	var pts: PackedVector2Array = []
	for k in 8:
		pts.append(at + Vector2.from_angle(k * PI / 4 - PI / 2) * (r if k % 2 == 0 else r * .32))
	draw_colored_polygon(pts, col)
