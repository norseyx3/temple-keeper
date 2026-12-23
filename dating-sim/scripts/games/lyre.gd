extends "res://scripts/games/game.gd"
## Notes come down four strings. Pluck each one as it crosses the bridge.

const KEYS := [KEY_1, KEY_2, KEY_3, KEY_4]
const PITCH := [1.0, 1.2, 1.5, 1.8]
const BRIDGE := 660.0
var notes: Array = []       ## [string, time, state]
var hits := 0
var glow := [0.0, 0.0, 0.0, 0.0]
var voice := AudioStreamPlayer.new()


func heading() -> String: return "A duet"
func help() -> String: return "Pluck a string as its note reaches the line: tap the string, or press 1, 2, 3 and 4."


func start() -> void:
	focus_mode = FOCUS_ALL
	grab_focus()
	voice.stream = main.sound.find("click")
	voice.volume_db = main.sound.fx.volume_db
	voice.max_polyphony = 6
	add_child(voice)
	var at := 2.4
	var s := randi() % 4
	for i in 20:
		notes.append([s, at, 0])
		s = clampi(s + [-1, 1, 1, -1, 2, -2, 0].pick_random(), 0, 3)
		at += [.55, .55, .8, 1.1 if i % 4 == 3 else .55].pick_random()
	say("%s counts you in." % date_name())


func x_of(s: int) -> float:
	return 560.0 + s * 160


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		for s in 4:
			if absf(e.position.x - x_of(s)) < 80:
				pluck(s)
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode in KEYS:
		accept_event()
		pluck(KEYS.find(e.keycode))


func pluck(s: int) -> void:
	glow[s] = 1.0
	voice.pitch_scale = PITCH[s]
	voice.play()
	for n in notes:
		if n[0] == s and n[2] == 0 and absf(n[1] - t) < .24:
			n[2] = 1
			hits += 1
			return


func _process(d: float) -> void:
	super(d)
	for s in 4:
		glow[s] = maxf(0, glow[s] - d * 4)
	for n in notes:
		if n[2] == 0 and t - n[1] > .24:
			n[2] = 2
	if not over:
		if t > 2.0:
			say("%d of %d" % [hits, notes.size()])
		if t > notes[-1][1] + .8:
			done(2 if hits >= 16 else 1 if hits >= 9 else 0, ["You'll both laugh about this. You already are.", "Not bad at all!", "Somebody in the next room is crying."][2 if hits >= 16 else 1 if hits >= 9 else 0])


func paint() -> void:
	for s in 4:
		draw_line(Vector2(x_of(s), 300), Vector2(x_of(s) + sin(t * 90) * glow[s] * 5, 700), Ui.CLAY.lerp(Ui.GOLD, glow[s]), 5)
		draw_circle(Vector2(x_of(s), BRIDGE), 34, Color(Ui.GOLD, .15 + glow[s] * .5))
		draw_circle(Vector2(x_of(s), BRIDGE), 34, Ui.CREAM, false, 4)
	for n in notes:
		var y: float = BRIDGE - (n[1] - t) * 230
		if n[2] != 1 and y > 300 and y < 700:
			draw_circle(Vector2(x_of(n[0]), y), 22, Ui.CREAM if n[2] == 0 else Color("6b4a3a"))
			draw_circle(Vector2(x_of(n[0]), y), 22, Ui.INK, false, 5)


func bot() -> void:
	for n in notes:
		if n[2] == 0 and absf(n[1] - t) < .05 and randf() < .5:
			pluck(n[0])
