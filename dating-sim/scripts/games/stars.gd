extends "res://scripts/games/game.gd"
## Someone points out a constellation, star by star. You draw it back.

const WORDS := ["the Lopsided Goat", "the Second Spoon", "the Turnip", "the Sandal", "the Very Long Dog", "the Argument", "the Kettle", "the Other Goat"]
var dots: Array[Vector2] = []
var path: Array[int] = []
var drawn: Array[int] = []
var level := 0
var showing := 0.0
var misses := 0
var names := WORDS.duplicate()


func heading() -> String: return "Constellations"
func help() -> String: return "Watch which stars light up, and in what order. Then touch them in the same order."


func start() -> void:
	names.shuffle()
	next()


func next() -> void:
	dots.clear()
	while dots.size() < 9:
		var at := Vector2(randf_range(380, 1220), randf_range(310, 690))
		if dots.all(func(d): return d.distance_to(at) > 110):
			dots.append(at)
	path.clear()
	var pool := range(9)
	pool.shuffle()
	for i in 3 + level:
		path.append(pool[i])
	replay()


func replay() -> void:
	drawn.clear()
	showing = path.size() * .75 + .4
	say("%s: \"That one's %s.\"" % [date_name(), names[level]])


func _process(d: float) -> void:
	super(d)
	if showing > 0:
		showing -= d
		if showing <= 0:
			say("Now you.")


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and showing <= 0 and not over:
		for i in 9:
			if dots[i].distance_to(e.position) < 48:
				touch(i)
				return


func touch(i: int) -> void:
	if i in drawn or drawn.size() >= path.size():
		return
	if path[drawn.size()] != i:
		misses += 1
		if misses >= 3:
			done(0, "\"No, no, that's a completely different goat.\"")
		else:
			replay()
			say("Not quite. Watch again.")
		return
	drawn.append(i)
	main.sound.play("meet")
	if drawn.size() == path.size():
		level += 1
		if level >= 3:
			done(2 if misses == 0 else 1, "You found all three.")
		else:
			showing = 0.0
			await get_tree().create_timer(.8).timeout
			if not over:
				next()


func paint() -> void:
	var lit := -1
	var trail: Array[int] = drawn
	if showing > 0:
		lit = clampi(int((path.size() * .75 - showing + .4) / .75), 0, path.size() - 1)
		trail = path.slice(0, lit + 1)
	for i in range(1, trail.size()):
		draw_line(dots[trail[i - 1]], dots[trail[i]], Color("8f9ad0"), 4, true)
	for i in dots.size():
		var on := i in trail
		if on:
			draw_circle(dots[i], 30 + sin(t * 5) * 3, Color(Ui.GOLD, .25))
		star(dots[i], 24 if on else 15 + sin(t * 2 + i) * 2, Ui.GOLD if on else Ui.CREAM)


func bot() -> void:
	if showing <= 0 and drawn.size() < path.size():
		touch(path[drawn.size()] if randf() < .95 else randi() % 9)
