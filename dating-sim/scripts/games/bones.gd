extends "res://scripts/games/game.gd"
## Knucklebones. Throw and add up, or stop and keep it. A one loses the whole turn. First to 25.

var scores := [0, 0]
var pot := 0
var bones := [6, 4, 3]
var turn := 0
var busy := false
var throw_b: Button
var keep_b: Button


func heading() -> String: return "Knucklebones"
func help() -> String: return "Throw to add to the pot. Keep it before a 1 turns up and spills the lot. First to 25."


func start() -> void:
	throw_b = Ui.button("Throw", throw_bones)
	keep_b = Ui.button("Keep", keep)
	add_child(Ui.place(throw_b, 560, 600, 200))
	add_child(Ui.place(keep_b, 840, 600, 200))
	Ui.focus(throw_b)
	say("Your throw.")


func roll() -> bool:
	bones = [[1, 3, 4, 6].pick_random(), [3, 4, 6, 3, 4].pick_random()]
	main.sound.play("step")
	if bones[0] == 1:
		pot = 0
		return false
	pot += bones[0] + (1 if bones[0] == bones[1] else 0)
	return true


func throw_bones() -> void:
	if busy or over or turn != 0:
		return
	if roll():
		say("%d in the pot." % pot)
	else:
		say("A one! It's all gone.")
		theirs()


func keep() -> void:
	if busy or over or turn != 0:
		return
	scores[0] += pot
	pot = 0
	if scores[0] >= 25:
		done(2, "You win! %s demands a rematch." % date_name())
	else:
		theirs()


func theirs() -> void:
	busy = true
	turn = 1
	await get_tree().create_timer(.9).timeout
	while not over:
		if not roll():
			say("%s throws a one, and says a word you didn't know." % date_name())
			break
		say("%s has %d in the pot." % [date_name(), pot])
		await get_tree().create_timer(.8).timeout
		if pot >= 9 or scores[1] + pot >= 25:
			scores[1] += pot
			pot = 0
			break
	if over:
		return
	if scores[1] >= 25:
		done(0, "%s wins, and is unbearable about it." % date_name())
		return
	await get_tree().create_timer(.7).timeout
	busy = false
	turn = 0
	say("Your throw.")


func paint() -> void:
	throw_b.disabled = turn != 0
	keep_b.disabled = turn != 0 or pot == 0
	var f := get_theme_default_font()
	for i in 2:
		var x := 360.0 + i * 700
		draw_string(f, Vector2(x, 340), "You" if i == 0 else date_name(), HORIZONTAL_ALIGNMENT_LEFT, 240, 28, Ui.GOLD if turn == i else Ui.DIM)
		draw_string(f, Vector2(x, 420), str(scores[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 72, Ui.CREAM)
	for i in bones.size():
		var c := Vector2(740 + i * 120, 400)
		draw_set_transform(c, sin(bones[i] * 2.3 + i) * .4)
		draw_rect(Rect2(-40, -40, 80, 80), Ui.CREAM)
		draw_rect(Rect2(-40, -40, 80, 80), Ui.INK, false, 5)
		var v: int = bones[i]
		for k in v:
			var at := Vector2.ZERO if v == 1 else Vector2(-18 + (k % 2) * 36, -20 + floori(k / 2.0) * 20) if v > 3 else Vector2(-18 + k * 18, -18 + k * 18)
			draw_circle(at, 7, Color("b8391f") if v == 1 else Ui.INK)
		draw_set_transform(Vector2.ZERO)
	draw_string(f, Vector2(720, 520), "Pot: %d" % pot, HORIZONTAL_ALIGNMENT_CENTER, 160, 34, Ui.GOLD)


func bot() -> void:
	if turn == 0 and not busy:
		if pot >= 7: keep()
		else: throw_bones()
