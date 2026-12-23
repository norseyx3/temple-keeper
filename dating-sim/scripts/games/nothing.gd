extends "res://scripts/games/game.gd"
## Do nothing, together, for as long as you can. Touching anything ends it.

const GOAL := 25.0
const THINGS := ["A duck goes by.", "There's a button. It says \"button\".", "Something in another room goes clang.", "You remember something embarrassing from nine years ago.",
	"The duck comes back.", "Your nose itches.", "You could be sweeping.", "The duck has brought a friend.", "It's very quiet. It's nice, isn't it."]
var still := 0.0
var duck := -100.0
var lure: Button


func heading() -> String: return "Doing nothing"
func help() -> String: return "Sit together. Don't press, tap or click anything at all for 25 seconds. That's the whole game."


func start() -> void:
	lure = Ui.button("Button", moved)
	lure.focus_mode = FOCUS_NONE
	add_child(Ui.place(lure, 1000, 560, 170))
	lure.visible = false


func _input(e: InputEvent) -> void:
	if not over and still > 1.0 and ((e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo)):
		if e is InputEventMouseButton and Rect2(AREA.end.x - 210, AREA.position.y, 210, 70).has_point(e.position):
			return
		get_viewport().set_input_as_handled()
		moved()


func moved() -> void:
	done(1 if still > 12 else 0, "You did something. %s noticed. It was %d seconds." % [date_name(), int(still)])


func _process(d: float) -> void:
	super(d)
	if over:
		return
	still += d
	var n := mini(int(still / 2.7), THINGS.size() - 1)
	say(THINGS[n])
	lure.visible = n >= 1 and n < 5
	duck = fmod(still * 70, 1000.0)
	if still >= GOAL:
		done(2, "That was the best nothing you've ever done.")


func paint() -> void:
	var c := Vector2(800, 450)
	draw_arc(c, 130, -PI / 2, -PI / 2 + TAU, 64, Color("4a3428"), 16, true)
	draw_arc(c, 130, -PI / 2, -PI / 2 + TAU * minf(1, still / GOAL), 64, Ui.GOLD, 16, true)
	for i in 2:      # two people, breathing
		var at := c + Vector2(-38 + i * 76, 20 + sin(t * 1.2 + i * .2) * 4)
		draw_circle(at + Vector2(0, -44), 24, Ui.CREAM if i == 0 else Color(Story.people[who].get("color", "e6b63c")) if Story.people.has(who) else Ui.GOLD)
		draw_colored_polygon([at + Vector2(-34, 56), at + Vector2(-22, -14), at + Vector2(22, -14), at + Vector2(34, 56)], Ui.CLAY if i == 0 else Ui.CLAY.darkened(.3))
	var x := AREA.position.x + duck
	if (still < 6 or (still > 10.5 and still < 14) or still > 18) and duck < 940:
		for i in (2 if still > 18 else 1):
			var d2 := Vector2(x + 20 - i * 70, 660 + sin(t * 9 + i) * 3)
			draw_circle(d2, 20, Ui.CREAM)
			draw_colored_polygon([d2 + Vector2(-34, -14), d2 + Vector2(-8, -12), d2 + Vector2(-10, 12)], Ui.CREAM)
			draw_circle(d2 + Vector2(20, -22), 12, Color("4b7a4a"))
			draw_colored_polygon([d2 + Vector2(30, -26), d2 + Vector2(46, -20), d2 + Vector2(30, -16)], Ui.GOLD)
			draw_circle(d2 + Vector2(23, -25), 2.5, Ui.INK)


func bot() -> void:
	if randf() < .001:
		moved()
