class_name BossScholiast
extends Foe
## The Scholiast, who wrote "friend" in every margin. Not from a myth: he stands
## for the commentators who explained Sappho's loves away.

const MAX := 310.0
const INK := Color("1a1230")
var title := "The Scholiast"
var sub := "who wrote \"friend\" in the margin"
var last := ""
var did := 0
var taken := 0.0
var floor_y := 0.0
var left := 0.0
var right := 0.0
var goal := Vector2.ZERO


func setup(_k: String, p: Vector2) -> void:
	kind = "scholiast"
	pos = p
	home = p
	hp = MAX
	hw = 34
	tall = 120
	worth = 120
	state = "sleep"
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 40, pos.y - 122, 80, 118)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x + 70
	right = main.arena.end.x - 70
	go("intro")
	Sfx.play("roar", 0.7, 1.5)


func angry() -> bool:
	return hp < MAX * 0.55


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var pp := pl.m.pos
	var q := 1.22 if angry() else 1.0
	match state:
		"sleep": pass
		"intro":
			if st > 1.3: _choose()
		"drift":
			face = 1 if pp.x > pos.x else -1
			pos = pos.move_toward(goal, dt * 330.0 * q)
			if pos.distance_to(goal) < 6.0 or st > 1.6:
				st = 0.0
				state = last
				did = 0
		"strike":     # crosses out lines of the page, with you in them
			var n := 5 if angry() else 3
			if did < n and st > 0.15 + did * (0.42 / q):
				did += 1
				var a := randf_range(-0.5, 0.5) if did % 2 else PI * 0.5 + randf_range(-0.25, 0.25)
				var c := pp + Vector2(pl.m.vel.x * 0.3, -28)
				main.stroke(c - Vector2.from_angle(a) * 900, c + Vector2.from_angle(a) * 900, 0.62 / q)
			if st > 0.15 + n * (0.42 / q) + 0.9: _choose()
		"blots":
			var n := 6 if angry() else 4
			if did < n and st > 0.25 + did * 0.13:
				did += 1
				main.shoot(pos + Vector2(face * 20, -100), Vector2((pp.x - pos.x) * 0.75 + randf_range(-260, 260), randf_range(-620, -420)), 1000.0, "ink")
				Sfx.play("spit", 0.5, 0.8)
			if st > 1.5 / q: _choose()
		"pens":
			var n := 9 if angry() else 6
			if did < n and st > 0.2 + did * (0.2 / q):
				did += 1
				var x := pp.x if did % 3 == 0 else randf_range(left, right)
				main.pen(x, floor_y)
			if st > 0.2 + n * (0.2 / q) + 0.8: _choose()
		"aim":
			pos.x -= face * 40.0 * dt
			if st > 0.5 / q:
				go("dash")
				Sfx.play("dash", 0.9, 0.6)
		"dash":
			pos.x += face * 980.0 * dt
			if int(st * 60) % 3 == 0:
				main.fx.burst(pos + Vector2(0, -50), 2, 120, INK.lightened(0.2), 0, 9, 0.5, 200)
			if (face > 0 and pos.x >= right) or (face < 0 and pos.x <= left):
				pos.x = clampf(pos.x, left, right)
				did += 1
				main.shake(6.0)
				if did < (3 if angry() else 2):
					face = -face
					state = "aim"
					st = 0.12
				else:
					go("rest")
		"rest":
			if st > 1.0 / q: _choose()
		"stagger":
			pos = pos.move_toward(Vector2(pos.x, floor_y), dt * 500.0)
			if st > 2.3: _choose()
		"fall":
			pos = pos.move_toward(Vector2(pos.x, floor_y), dt * 260.0)
			if fmod(st, 0.08) < dt:
				main.fx.burst(pos + Vector2(randf_range(-40, 40), randf_range(-110, 0)), 5, 280, Color("f3e3bd"), 1, 6, 0.8, 60)
			if st > 1.7:
				dead = true
				main.boss_fell(self)
	position = pos
	if not state in ["sleep", "stagger", "intro", "fall", "drift", "rest"] and Rect2(pos.x - 28, pos.y - 104, 56, 98).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func _choose() -> void:
	var picks: Array[String] = ["strike", "blots", "pens", "aim"]
	picks.erase(last)
	last = picks[randi() % picks.size()]
	var side := -1.0 if main.player.m.pos.x > (left + right) * 0.5 else 1.0
	if last == "aim":
		goal = Vector2(left if side < 0 else right, floor_y)
	else:
		goal = Vector2(clampf(main.player.m.pos.x + side * randf_range(230, 380), left, right), floor_y - (0.0 if last == "blots" else 70.0))
	go("drift")


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 0.95)
	main.fx.burst(middle(), 8, 300, INK.lightened(0.25), 0, 6, 0.5)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		Sfx.play("roar", 0.8, 1.2)
		main.boss_dying()
	elif taken >= 90.0 and state != "dash":
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return Color("f3e3bd")


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, state):
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var ink := body(INK.lightened(0.08))
	var paper := body(Color("efdfba"))
	var skin := body(Color("b9a58c"))
	var bow := 24.0 if state in ["stagger", "fall", "sleep"] else 0.0
	var lean := 26.0 if state == "dash" else 0.0
	var b := sin(t * 2.0) * 3.0
	# A robe of ink that drips upward from the floor
	var hem := PackedVector2Array([Vector2(-20 + lean, -86 + b + bow), Vector2(18 + lean, -88 + b + bow), Vector2(34, -46 + b)])
	for i in 7:
		var x := 42.0 - i * 14.0
		hem.append(Vector2(x, -4.0 - (0.0 if i % 2 == 0 else 15.0 + 5.0 * sin(t * 4 + i))))
	hem.append(Vector2(-34, -44 + b))
	Ink.blob(self, Ink.smooth(hem, 2), ink, Color("5a4a90"), 2.4)
	# Scroll he wears as a stole, with words crossed out
	for k: int in [-1, 1]:
		var top := Vector2(k * 9 + lean * 0.9, -84 + b + bow)
		var end := Vector2(k * 17 + sin(t * 1.7 + k) * 4, -22)
		var n := (end - top).normalized().orthogonal() * 7
		Ink.blob(self, PackedVector2Array([top - n, top + n, end + n, end - n]), paper, LINE, 1.8)
		for j in 5:
			var p := top.lerp(end, 0.14 + j * 0.18)
			draw_line(p - n * 0.6, p + n * 0.6, Color("6a5a78"), 1.6, true)
			if j % 2 == 0:
				draw_line(p - n * 0.8 + Vector2(0, 2), p + n * 0.8 - Vector2(0, 2), Color("c23a4b"), 2.0, true)
	# Four arms, four pens
	for k in 4:
		var s := Vector2(8 + lean, -78 + b + bow + (k % 2) * 13)
		var a := -0.9 + k * 0.55 + sin(t * 3.0 + k * 1.7) * 0.16
		if state == "strike": a += sin(st * 18.0 + k) * 0.5
		if state == "pens": a = -1.5 + k * 0.12
		if state in ["aim", "dash"]: a = -0.1 + k * 0.07
		if k > 1: s.x -= 14
		var hand := s + Vector2.from_angle(a) * 38
		var elbow := Ink.joint(s, hand, 23, 23, 1.0)
		Ink.limb(self, s, elbow, 6, 4, ink.lightened(0.05), Color("5a4a90"))
		Ink.limb(self, elbow, hand, 4, 3, skin.darkened(0.12 * (k / 2)), LINE)
		var d := Vector2.from_angle(a + 0.35)
		draw_line(hand - d * 6, hand + d * 34, paper, 2.6, true)
		Ink.blob(self, PackedVector2Array([hand - d * 4, hand - d * 22 + d.orthogonal() * 7, hand - d * 34, hand - d * 20 - d.orthogonal() * 6]), body(Color("d8d0f0")), LINE, 1.4)
		Ink.blob(self, PackedVector2Array([hand + d * 30 - d.orthogonal() * 3, hand + d * 43, hand + d * 30 + d.orthogonal() * 3]), body(Color("c23a4b")), LINE, 1.0)
	# Head: long, bald, bearded, one lamp-lit eye squinting
	var hc := Vector2(8 + lean * 1.3 + bow * 0.7, -104 + b + bow * 1.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-13, -8), hc + Vector2(-4, -19), hc + Vector2(9, -16), hc + Vector2(15, -2), hc + Vector2(20, 3), hc + Vector2(11, 12), hc + Vector2(-9, 11)]), 2), skin, LINE, 2.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-9, 6), hc + Vector2(12, 7), hc + Vector2(13, 24), hc + Vector2(3, 38 + sin(t * 2) * 2), hc + Vector2(-5, 22)]), 1), body(Color("d9d2e6")), LINE, 1.8)
	draw_line(hc + Vector2(2, -7), hc + Vector2(13, -5), LINE, 2.4, true)
	if state in ["stagger", "sleep", "fall"]:
		draw_line(hc + Vector2(4, -1), hc + Vector2(11, 0), LINE, 2.0, true)
	else:
		Ink.blob(self, Ink.oval(hc + Vector2(8, -1), 4.2, 3.0, 0.0, 12), body(Color("ff7a5a") if angry() else Color("ffe9a0")), LINE, 1.4)
	draw_set_transform(Vector2.ZERO)
