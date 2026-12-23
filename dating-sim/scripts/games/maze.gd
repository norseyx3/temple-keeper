extends "res://scripts/games/game.gd"
## A walk through the maze, side by side. Find the jasmine in the middle, and pick up what you pass.

const W := 13
const H := 7
const S := 60.0
var walls := {}      ## cell -> Array of open neighbours
var me := Vector2i.ZERO
var them := Vector2i.ZERO
var trail: Array[Vector2i] = []
var flowers := {}
var goal := Vector2i(6, 3)
var steps := 0
var origin := Vector2(410, 292)


func heading() -> String: return "A turn about the maze"
func help() -> String: return "Walk with the arrow keys, or tap where to go next. Flowers first, then the lamp."


func start() -> void:
	focus_mode = FOCUS_ALL
	grab_focus()
	var stack: Array[Vector2i] = [Vector2i.ZERO]
	walls[Vector2i.ZERO] = []
	while stack.size():
		var c: Vector2i = stack.back()
		var opts: Array = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].map(func(d): return c + d).filter(func(n): return Rect2i(0, 0, W, H).has_point(n) and not walls.has(n))
		if opts.is_empty():
			stack.pop_back()
			continue
		var n: Vector2i = opts.pick_random()
		walls[n] = [c]
		walls[c].append(n)
		stack.append(n)
	for i in 12:       # a few extra ways round, so nobody gets stuck for long
		var a := Vector2i(randi() % (W - 1), randi() % H)
		if not a + Vector2i.RIGHT in walls[a]:
			walls[a].append(a + Vector2i.RIGHT)
			walls[a + Vector2i.RIGHT].append(a)
	while flowers.size() < 5:
		var f := Vector2i(randi() % W, randi() % H)
		if f != goal and f != Vector2i.ZERO:
			flowers[f] = [Color("ead0e2"), Color("e6b63c"), Color("d9774a")].pick_random()
	trail = [me]
	say("%s takes your arm." % date_name())


func _gui_input(e: InputEvent) -> void:
	if over:
		return
	for k in [["ui_up", Vector2i.UP], ["ui_down", Vector2i.DOWN], ["ui_left", Vector2i.LEFT], ["ui_right", Vector2i.RIGHT]]:
		if e.is_action_pressed(k[0], true):
			accept_event()
			step(me + k[1])
	if e is InputEventMouseButton and e.pressed:
		var way: Vector2 = e.position - centre(me)
		if way.length() > 20:
			step(me + (Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) else Vector2i(0, int(signf(way.y)))))


func step(to: Vector2i) -> void:
	if not to in walls[me]:
		return
	them = me
	me = to
	steps += 1
	trail.append(me)
	if flowers.has(me):
		flowers.erase(me)
		main.sound.play("meet")
		say("%d still to find." % flowers.size() if flowers.size() else "That's all of them.")
	if me == goal:
		done(2 if flowers.is_empty() else 1, "The middle. You've %s." % ("a whole armful" if flowers.is_empty() else "found your way here together"))


func centre(c: Vector2i) -> Vector2:
	return origin + Vector2(c) * S + Vector2(S, S) / 2


func paint() -> void:
	draw_rect(Rect2(origin, Vector2(W, H) * S), Color("50614b"))
	var pts: PackedVector2Array = []
	for c in trail.slice(-60):
		pts.append(centre(c))
	if pts.size() > 1:
		draw_polyline(pts, Color("c23b2b"), 4, true)
	for f in flowers:
		for k in 5:
			draw_circle(centre(f) + Vector2.from_angle(k * TAU / 5 + t * .3) * 9, 7, flowers[f])
		draw_circle(centre(f), 5, Ui.GOLD)
	draw_circle(centre(goal), 21 + sin(t * 3) * 2, Color(Ui.GOLD, .4))
	star(centre(goal), 17, Ui.GOLD)
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			var p := origin + Vector2(c) * S
			if not c + Vector2i.RIGHT in walls[c]:
				draw_line(p + Vector2(S, 0), p + Vector2(S, S), Ui.INK, 7)
			if not c + Vector2i.DOWN in walls[c]:
				draw_line(p + Vector2(0, S), p + Vector2(S, S), Ui.INK, 7)
	draw_rect(Rect2(origin, Vector2(W, H) * S), Ui.INK, false, 7)
	draw_circle(centre(them), 13, Color(Story.people[who].get("color", "e6b63c")) if Story.people.has(who) else Ui.GOLD)
	draw_circle(centre(them), 13, Ui.INK, false, 4)
	draw_circle(centre(me), 15, Ui.CREAM)
	draw_circle(centre(me), 15, Ui.INK, false, 4)


func bot() -> void:
	for i in 12:
		if not over:
			step(walls[me].pick_random())
