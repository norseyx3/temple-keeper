extends "res://scripts/games/game.gd"
## Strike while it's orange. The heat runs along the bar; stop it in the glowing part, five times.

var heat := 0.0
var speed := .62
var zone := .55
var width := .2
var strikes: Array[int] = []
var flash := 0.0


func heading() -> String: return "The orange part"
func help() -> String: return "The metal heats and cools. Strike when the marker is in the bright part. Tap, click or press Space. Five strikes."


func start() -> void:
	focus_mode = FOCUS_ALL
	grab_focus()
	say("Wait for it.")


func _process(d: float) -> void:
	super(d)
	flash = maxf(0, flash - d * 3)
	if not over:
		heat = pingpong(t * speed, 1.0)


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or e.is_action_pressed("ui_accept"):
		accept_event()
		strike()


func strike() -> void:
	if over or flash > .6:
		return
	flash = 1.0
	var off := absf(heat - zone)
	var good := 2 if off < width * .22 else 1 if off < width / 2 else 0
	strikes.append(good)
	main.sound.play("click" if good == 0 else "meet")
	say(["Too cold, or too hot.", "Good.", "Right on the orange!"][good])
	speed += .1
	zone = randf_range(.2, .85)
	if strikes.size() >= 5:
		var total := 0
		for s in strikes:
			total += s
		done(2 if total >= 6 else 1 if total >= 3 else 0, "It's a %s spoon." % ["dreadful", "decent", "magnificent"][2 if total >= 6 else 1 if total >= 3 else 0])


func paint() -> void:
	var bar := Rect2(380, 470, 840, 56)
	for i in 84:
		var x := i / 84.0
		var glow := clampf(1.0 - absf(x - zone) / (width * .5), 0, 1)
		draw_rect(Rect2(bar.position.x + x * bar.size.x, bar.position.y, 11, bar.size.y), Color("4a3428").lerp(Color("f79a2a"), 1.0 if glow > .56 else .62 if glow > 0 else 0.0))
	draw_rect(bar, Ui.INK, false, 6)
	var hx := bar.position.x + heat * bar.size.x
	draw_colored_polygon([Vector2(hx, bar.position.y - 6), Vector2(hx - 18, bar.position.y - 40), Vector2(hx + 18, bar.position.y - 40)], Ui.CREAM)
	draw_line(Vector2(hx, bar.position.y - 6), Vector2(hx, bar.end.y + 6), Ui.CREAM, 5)
	if flash > 0:
		for k in 10:
			draw_line(Vector2(hx, 498) + Vector2.from_angle(k * TAU / 10) * 40 * (1.4 - flash), Vector2(hx, 498) + Vector2.from_angle(k * TAU / 10) * 70 * (1.6 - flash), Color(Ui.GOLD, flash), 5)
	for i in 5:
		var c := Vector2(640 + i * 80, 610)
		draw_circle(c, 22, [Color("5a4a44"), Color("d9774a"), Ui.GOLD][strikes[i]] if i < strikes.size() else Ui.INK)
		draw_circle(c, 22, Ui.CLAY, false, 4)


func bot() -> void:
	if absf(heat - zone) < width * .5 or randf() < .01:
		strike()
