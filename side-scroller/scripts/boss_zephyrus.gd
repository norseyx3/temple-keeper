class_name BossZephyrus
extends Foe
## Zephyrus, the west wind, who turned the discus. He throws it again here,
## and this time it can be struck back at him.

const MAX := 370.0
var title := "Zephyrus"
var sub := "the west wind, who turned the discus"
var last := ""
var did := 0
var taken := 0.0
var floor_y := 0.0
var left := 0.0
var right := 0.0
var goal := Vector2.ZERO
var from := Vector2.ZERO
var blow := 0.0              # the wind he is making, pixels a second


func setup(_k: String, p: Vector2) -> void:
	kind = "zephyrus"
	pos = p
	home = p
	hp = MAX
	hw = 28
	tall = 100
	worth = 160
	state = "sleep"
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 34, pos.y - 104, 68, 100)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x + 70
	right = main.arena.end.x - 70
	go("intro")
	Sfx.play("dash", 1.0, 0.5)


func angry() -> bool:
	return hp < MAX * 0.5


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var pp := pl.m.pos
	var q := 1.2 if angry() else 1.0
	var want := 0.0
	match state:
		"sleep": pass
		"intro":
			pos.y = lerpf(pos.y, floor_y - 120.0, dt * 2.0)
			if st > 1.4: _choose()
		"drift":
			face = 1 if pp.x > pos.x else -1
			pos = pos.lerp(goal, minf(1.0, dt * 3.4 * q))
			if st > 0.75 / q:
				go(last)
				did = 0
				from = pos
		"cast":       # the discus, and the wind behind it
			var n := 3 if angry() else 2
			if did < n and st > 0.35 + did * 0.55 / q:
				did += 1
				var up_ := -0.9 if did % 2 else -0.25
				main.disc_at(pos + Vector2(face * 24, -70), Vector2(face * 560.0, 560.0 * up_))
				Sfx.play("throw", 0.9, 0.9)
			if st > 0.35 + n * 0.55 / q + 1.3: _choose()
		"gust":       # leans on you while feathers go by, some low, some high
			var side := 1.0 if from.x < (left + right) * 0.5 else -1.0
			want = side * (190.0 if angry() else 150.0) if st < 2.6 else 0.0
			face = int(side)
			var n := 7 if angry() else 5
			if did < n and st > 0.45 + did * 0.38:
				did += 1
				var low := did % 2 == 1
				main.shoot(Vector2(left - 60 if side > 0 else right + 60, floor_y - (26.0 if low else 118.0)), Vector2(side * 520.0, 0), 0.0, "plume")
				Sfx.play("lunge", 0.4, 1.3)
			if st > 3.1: _choose()
		"twist":
			if did == 0 and st > 0.4:
				did = 1
				Sfx.play("dash", 0.9, 0.6)
				for k: int in ([-1, 1] if not angry() else [-1, 1, -2, 2]):
					main.twister(pos.x + k * 40.0, floor_y, signf(k) * (190.0 if absi(k) == 1 else 330.0))
			if st > 1.7 / q: _choose()
		"aim":
			pos.x -= face * 50.0 * dt
			if st > 0.45 / q:
				go("swoop")
				from = pos
				goal = Vector2(right if face > 0 else left, floor_y - 210.0)
				Sfx.play("lunge", 0.9, 0.7)
		"swoop":      # one long curve that touches the floor in the middle
			var f := minf(1.0, st / (0.85 / q))
			var low := Vector2((from.x + goal.x) * 0.5, floor_y + 185.0)
			pos = from.lerp(low, f).lerp(low.lerp(goal, f), f)
			pos.y = minf(pos.y, floor_y)
			if int(st * 60) % 3 == 0:
				main.fx.burst(pos + Vector2(0, -50), 2, 100, Color("e8f6ff"), 1, 6, 0.6, 60)
			if f >= 1.0:
				did += 1
				face = -face
				if did < (3 if angry() else 2):
					state = "aim"
					st = 0.1
				else: _choose()
		"stagger":
			pos.y = move_toward(pos.y, floor_y, dt * 700.0)
			if st > 2.2: _choose()
		"fall":
			pos.y = move_toward(pos.y, floor_y, dt * 220.0)
			if fmod(st, 0.08) < dt:
				main.fx.burst(pos + Vector2(randf_range(-60, 60), randf_range(-110, -20)), 3, 200, Color("f4fbff"), 1, 9, 1.4, 60)
			if st > 1.8:
				dead = true
				main.boss_fell(self)
	blow = move_toward(blow, want, dt * 420.0)
	pl.m.wind = blow if not pl.locked else 0.0
	main.wind_show = blow
	position = pos
	if state in ["swoop", "twist"] and Rect2(pos.x - 22, pos.y - 94, 44, 82).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func _choose() -> void:
	var picks: Array[String] = ["cast", "gust", "twist", "aim"]
	picks.erase(last)
	last = picks[randi() % picks.size()]
	var side := -1.0 if main.player.m.pos.x > (left + right) * 0.5 else 1.0
	match last:
		"gust": goal = Vector2(left + 40 if side < 0 else right - 40, floor_y - 200.0)
		"aim": goal = Vector2(left if side < 0 else right, floor_y - 210.0)
		_: goal = Vector2(clampf(main.player.m.pos.x + side * randf_range(280, 420), left, right), floor_y - randf_range(20, 70))
	go("drift")


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 1.1)
	main.fx.burst(middle(), 8, 280, Color("e8f6ff"), 1, 7, 0.8, 60)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		main.boss_dying()
	elif taken >= 100.0 and state != "swoop":
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return Color("dff1fb")


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, state):
		return
	var down := state in ["stagger", "fall", "sleep"]
	var tilt := 0.0
	if state == "swoop": tilt = 0.75 * face
	draw_set_transform(Vector2(0, -50), tilt, Vector2(face, 1))
	var o := Vector2(0, 50)
	var skin := body(Color("c79a7a"))
	var robe := body(Color("3f8fa8"))
	var white := body(Color("eef8ff"))
	var b := sin(t * 2.4) * 4.0
	var sag := 18.0 if down else 0.0
	# Wings: two rows of long feathers each side
	for k: int in [-1, 1]:
		var flap := sin(t * (3.0 if state != "swoop" else 1.0)) * 0.22
		var root := o + Vector2(k * 6, -78 + b + sag)
		for row in 2:
			for i in 7:
				var spread := 0.18 + 0.23 * i
				var a := -PI * 0.5 + k * (spread + flap + (0.75 if down else 0.0) + (0.5 if state == "swoop" else 0.0))
				var l := (62.0 - 4.0 * i) * (1.0 if row == 0 else 0.62)
				Ink.blob(self, Ink.oval(root + Vector2.from_angle(a) * l * 0.62, l * 0.62, 7.5 - row, a, 14), white.darkened(0.05 * i).lerp(robe, 0.25 if row == 0 else 0.0), LINE, 1.6)
	# Trailing legs and a robe the wind has hold of
	for k in 2:
		var hip := o + Vector2(-4 + k * 8, -44 + b + sag)
		var foot := o + Vector2(-16 + k * 13 + sin(t * 2 + k) * 4, -8 + b + sag * 0.4) if not down else o + Vector2(-14 + k * 26, 0)
		var knee := Ink.joint(hip, foot, 21, 21, -1.0)
		Ink.limb(self, hip, knee, 6.5, 5, skin.darkened(0.12 * (1 - k)), LINE)
		Ink.limb(self, knee, foot, 5, 3.4, skin.darkened(0.12 * (1 - k)), LINE)
	var f := sin(t * 4.0) * 6.0
	Ink.blob(self, Ink.smooth(PackedVector2Array([o + Vector2(-12, -82 + b + sag), o + Vector2(11, -83 + b + sag), o + Vector2(13, -56 + b + sag), o + Vector2(18, -34 + b + sag * 0.7), o + Vector2(-6, -28 + b + sag * 0.7), o + Vector2(-34 - f, -22 + f + sag * 0.5), o + Vector2(-54 - f, -32 - f + sag * 0.5), o + Vector2(-26, -44 + b + sag), o + Vector2(-13, -58 + b + sag)]), 2), robe, LINE, 2.4)
	draw_line(o + Vector2(-12, -58 + b + sag), o + Vector2(13, -57 + b + sag), body(Color("ffd98a")), 3.4, true)
	# Arms: one points the wind, one holds the discus
	var a1 := -0.15 + sin(t * 1.8) * 0.12
	if state == "cast": a1 = -1.2 + 1.3 * absf(sin(st * 5.5))
	if state == "gust": a1 = 0.0
	if down: a1 = 1.15
	for k in 2:
		var s := o + Vector2(8 - k * 14, -76 + b + sag)
		var hand := s + Vector2.from_angle(a1 + k * 0.5) * 33
		var elbow := Ink.joint(s, hand, 19, 19, 1.0)
		Ink.limb(self, s, elbow, 5.4, 4.2, skin, LINE)
		Ink.limb(self, elbow, hand, 4.2, 3.2, skin, LINE)
		if k == 0 and not down and state != "gust":
			Figure.discus(self, hand + Vector2(4, 0), 13, t * 2.0, 1.0)
	# Head, hair blown forward, cheeks puffed when he blows
	var hc := o + Vector2(5 + sag * 0.5, -97 + b + sag * 1.4)
	for i in 6:
		Ink.blob(self, Ink.oval(hc + Vector2(-9 - i * 5, -8 + i * 2 + sin(t * 5 + i) * 3), 11, 5, 0.25, 12), body(Color("7ad0c8")).darkened(0.05 * i), LINE, 1.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-11, -9), hc + Vector2(1, -14), hc + Vector2(12, -8), hc + Vector2(13 + (5 if state == "gust" else 0), 4), hc + Vector2(4, 13), hc + Vector2(-9, 8)]), 2), skin, LINE, 2.2)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-13, 0), hc + Vector2(-11, -12), hc + Vector2(3, -17), hc + Vector2(14, -9), hc + Vector2(4, -8), hc + Vector2(-7, -3)]), 2), body(Color("7ad0c8")), LINE, 1.6)
	for k in 2:
		var e := hc + Vector2(1 + k * 8, -1)
		if down: draw_line(e + Vector2(-2, 0), e + Vector2(2, 0), LINE, 2.0, true)
		else:
			Ink.blob(self, Ink.oval(e, 2.6, 4.2, 0.0, 12), LINE)
			draw_circle(e + Vector2(0.7, -1), 1.6, Color("ffe08a") if angry() else Color("eaffff"), true, -1.0, true)
	if state == "gust": draw_circle(hc + Vector2(15, 5), 2.6, LINE, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
