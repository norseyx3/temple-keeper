class_name BossMonychus
extends Foe
## Monychus, the centaur who called for the pine trunks (Ovid, Metamorphoses 12).
## He is still standing guard over the pile he buried Caeneus under.

const MAX := 195.0
var title := "Monychus"
var sub := "who called for the pines"
var last := ""
var taken := 0.0             # damage since the last stagger
var left := 0.0
var right := 0.0
var gait := 0.0
var did := false
var swing := 0.0             # club angle, drawn


func setup(_k: String, p: Vector2) -> void:
	kind = "monychus"
	pos = p
	home = p
	hp = MAX
	hw = 46
	tall = 112
	worth = 60
	state = "sleep"
	face = -1
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 52, pos.y - 118, 104, 118)


func hurts() -> Rect2:
	return Rect2(pos.x - 36, pos.y - 84, 72, 80)


func wake() -> void:
	awake = true
	left = main.arena.position.x + hw + 6
	right = main.arena.end.x - hw - 6
	go("roar")
	Sfx.play("roar")
	main.shake(12.0)


func angry() -> bool:
	return hp < MAX * 0.5


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var to := pl.m.pos - pos
	var vx := 0.0
	var quick := 1.28 if angry() else 1.0
	match state:
		"sleep":
			pass
		"roar":
			if st > 1.3: _choose(to)
		"walk":
			face = 1 if to.x > 0 else -1
			vx = face * 95.0 * quick
			if absf(to.x) < 150: vx = 0.0
			if st > 0.65 / quick: _choose(to)
		"paw":      # about to gallop
			vx = -face * 28.0
			if fmod(st, 0.22) < dt: main.fx.dust(pos + Vector2(-face * 40, 0), 4, main.pal.rim)
			if st > 0.95 / quick:
				go("gallop")
				Sfx.play("gallop")
		"gallop":
			vx = face * (600.0 if not angry() else 660.0)
			if fmod(st, 0.1) < dt: main.fx.dust(pos, 3, main.pal.rim)
			if (face > 0 and pos.x >= right - 2) or (face < 0 and pos.x <= left + 2):
				main.shake(10.0)
				Sfx.play("slam", 0.9, 0.85)
				for k in (5 if angry() else 3):
					main.shoot(Vector2(randf_range(left, right), main.arena.position.y + 6), Vector2(0, 40 + randf() * 110), 620.0, "cone")
				go("daze")
		"daze":
			if st > 1.15 / quick:
				face = -face
				_choose(to)
		"raise":    # trunk overhead
			swing = lerpf(swing, -2.3, dt * 9.0)
			if st > 0.62 / quick:
				go("smash")
		"smash":
			swing = lerpf(swing, 1.15, dt * 24.0)
			if st > 0.09 and not did:
				did = true
				main.shake(11.0)
				Sfx.play("slam")
				var at := pos + Vector2(face * 112, 0)
				main.fx.dust(at, 14, main.pal.rim)
				main.wave(at, face, 410.0)
				if angry(): main.wave(at, -face, 410.0)
			if st < 0.2 and Rect2(pos.x + (20 if face > 0 else -165), pos.y - 96, 145, 96).intersects(pl.hurtbox()):
				pl.hurt(1, pos.x)
			if st > 0.62 / quick: go("walk")
		"hurl":     # logs lobbed at you
			swing = lerpf(swing, -1.4 if st < 0.4 else 0.6, dt * 14.0)
			if st > 0.42 and not did:
				did = true
				Sfx.play("throw", 0.9, 0.7)
				var n := 3 if angry() else 2
				for k in n:
					main.shoot(pos + Vector2(face * 20, -120), Vector2(to.x * 0.9 + (k - (n - 1) * 0.5) * 190.0, -620.0), 1100.0, "log")
			if st > 0.95 / quick: go("walk")
		"crouch":
			if st > 0.42:
				vel.y = -900.0
				go("leap")
				Sfx.play("jump", 0.8, 0.6)
		"leap":
			vx = clampf((home.x - pos.x) * 2.6, -520, 520)
			if vel.y >= 0.0 and st > 0.1 and grid.on_ground(pos, hw):
				main.shake(14.0)
				Sfx.play("slam", 1.0, 0.8)
				main.wave(pos + Vector2(60, 0), 1, 520.0)
				main.wave(pos + Vector2(-60, 0), -1, 520.0)
				go("daze")
		"stagger":
			swing = lerpf(swing, 1.3, dt * 5.0)
			if st > 2.3:
				_choose(to)
		"fall":
			swing = lerpf(swing, 1.5, dt * 4.0)
			if fmod(st, 0.12) < dt:
				main.fx.burst(pos + Vector2(randf_range(-60, 60), randf_range(-120, 0)), 6, 300, Color("ffd98a"), 0, 6, 0.6, 100)
			if st > 1.6:
				dead = true
				main.boss_fell(self)
	if state in ["leap"]:
		home.x = pl.m.pos.x if st < 0.25 else home.x
	if state != "sleep":
		fall(dt, vx)
		pos.x = clampf(pos.x, left, right)
	gait += absf(vx) * dt * 0.035
	if not state in ["raise", "smash", "hurl", "stagger", "fall"]:
		swing = lerpf(swing, -0.5, dt * 6.0)
	position = pos
	if not state in ["sleep", "stagger", "fall"] and hurts().intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func _choose(to: Vector2) -> void:
	did = false
	face = 1 if to.x > 0 else -1
	var picks: Array[String] = ["paw", "raise", "hurl"]
	if angry(): picks.append("crouch")
	if absf(to.x) > 330: picks.erase("raise")
	else: picks.erase("hurl")
	picks.erase(last)
	last = picks[randi() % picks.size()]
	go(last)
	if last == "raise": Sfx.play("ready", 0.8, 0.6)


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 0.85)
	main.fx.burst(main.player.m.pos.lerp(middle(), 0.6), 8, 320, Color("c98a5a"), 0, 5, 0.4)
	main.fx.streak(main.player.m.pos.lerp(middle(), 0.6) + Vector2(0, -20), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		Sfx.play("roar", 1.0, 0.75)
		main.boss_dying()
	elif taken >= 75.0 and vel.y == 0.0 and state != "gallop":
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return Color("c98a5a")


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, state):
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var hide := body(Color("5b3a35"))
	var dark := hide.darkened(0.35)
	var skin := body(Color("8b6157"))
	var down := 0.0
	if state in ["stagger", "sleep"]: down = 26.0
	if state == "crouch": down = 18.0
	if state == "fall": down = minf(44.0, st * 60.0)
	var br := sin(t * 2.2) * 1.6
	var fast := state == "gallop"
	# Legs: hips at the back, shoulders at the front
	var tops: Array[Vector2] = [Vector2(-40, -58 + down), Vector2(26, -58 + down), Vector2(-46, -58 + down), Vector2(32, -58 + down)]
	for k in 4:
		var ph: float = gait * (1.0 if not fast else 1.4) + float([0.0, PI, PI * 0.5, PI * 1.5][k])
		var foot := tops[k] + Vector2(cos(ph) * (13 if not fast else 32), 0)
		foot.y = minf(0.0, -maxf(0.0, sin(ph)) * (14 if not fast else 30))
		if state == "paw" and k == 3:
			foot = tops[k] + Vector2(16, 30 + 14 * sin(t * 16))
		if state == "leap":
			foot = tops[k] + Vector2(18 if k % 2 else -18, 34)
		if state in ["idle", "raise", "smash", "hurl", "daze", "roar"] or absf(cos(ph)) > 2:
			foot = Vector2(tops[k].x + (4 if k % 2 else -4), 0)
		var c := dark if k < 2 else hide
		var knee := Ink.joint(tops[k], foot, 31, 30, -1.0 if k % 2 == 0 else 1.0)
		Ink.limb(self, tops[k], knee, 11, 6.5, c, LINE)
		Ink.limb(self, knee, foot + Vector2(0, -6), 6, 4.5, c, LINE)
		Ink.blob(self, PackedVector2Array([foot + Vector2(-6, 0), foot + Vector2(-4, -9), foot + Vector2(4, -9), foot + Vector2(9, 0)]), Color("1c1216"), LINE)
	# Tail
	var tail := Ink.curve(Vector2(-58, -76 + down), Vector2(-86, -80 + down), Vector2(-84, -46 + down + 6 * sin(t * 3)), Vector2(-98, -26 + down + 8 * sin(t * 2.3)), 12)
	draw_polyline(tail, LINE, 17, true)
	draw_polyline(tail, body(Color("2a1a22")), 12, true)
	# Barrel
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-62, -78 + down), Vector2(-36, -92 + down + br), Vector2(8, -86 + down), Vector2(40, -94 + down), Vector2(46, -66 + down), Vector2(30, -44 + down), Vector2(-14, -48 + down), Vector2(-46, -42 + down), Vector2(-64, -56 + down)]), 2), hide, LINE, 3.0)
	# Man's half
	var lean := 0.0
	if fast: lean = 16.0
	if state in ["stagger", "sleep", "fall"]: lean = 22.0
	var waist := Vector2(32, -84 + down)
	var chest := waist + Vector2(4 + lean, -42 + br + lean * 0.5)
	var back_hand := chest + Vector2(22, 26)
	Ink.limb(self, chest + Vector2(-8, 2), back_hand, 10, 6, skin.darkened(0.3), LINE)
	Ink.blob(self, Ink.smooth(PackedVector2Array([waist + Vector2(-19, 6), waist + Vector2(-13, -16), chest + Vector2(-24, -4), chest + Vector2(-9, -15), chest + Vector2(11, -15), chest + Vector2(23, -3), waist + Vector2(15, -16), waist + Vector2(16, 8)]), 2), skin, LINE, 3.0)
	draw_line(chest + Vector2(0, -8), waist + Vector2(0, -4), skin.darkened(0.25), 2.0, true)
	draw_arc(chest + Vector2(-8, -2), 9, 0.3, PI - 0.4, 10, skin.darkened(0.25), 2.0, true)
	draw_arc(chest + Vector2(9, -2), 9, 0.4, PI - 0.3, 10, skin.darkened(0.25), 2.0, true)
	# Head: mane, beard, one bright eye
	var hc := chest + Vector2(6 + lean * 0.3, -29)
	var mane := body(Color("2a1a22"))
	for k in 6:
		var a := PI * 0.62 + k * 0.33
		Ink.blob(self, Ink.oval(hc + Vector2.from_angle(a) * 15, 13, 7, a + 0.4 + 0.1 * sin(t * 3 + k), 12), mane, LINE, 1.6)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-12, -9), hc + Vector2(2, -15), hc + Vector2(13, -7), hc + Vector2(17, 1), hc + Vector2(11, 10), hc + Vector2(-8, 10)]), 2), skin, LINE, 2.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-9, 3), hc + Vector2(4, 5), hc + Vector2(16, 4), hc + Vector2(12, 21), hc + Vector2(2, 25), hc + Vector2(-8, 14)]), 1), mane, LINE, 1.6)
	var eye := body(Color("ff9a4a") if angry() else Color("ffd98a"))
	if state in ["stagger", "fall", "sleep"]:
		draw_line(hc + Vector2(5, -3), hc + Vector2(12, -3), LINE, 2.6, true)
	else:
		Ink.blob(self, PackedVector2Array([hc + Vector2(4, -6), hc + Vector2(13, -2), hc + Vector2(6, 0)]), eye, LINE, 1.4)
	for k: int in [-1, 1]:
		Ink.blob(self, PackedVector2Array([hc + Vector2(-6 + k * 4, -12), hc + Vector2(-12 + k * 5, -27), hc + Vector2(-1 + k * 4, -14)]), skin.darkened(0.15), LINE, 1.6)
	# The pine trunk
	var hand := chest + Vector2(24, 12).rotated(swing * 0.55)
	var d := Vector2.from_angle(swing)
	var n := d.orthogonal()
	var a0 := hand - d * 30
	var b0 := hand + d * 112
	Ink.blob(self, PackedVector2Array([a0 - n * 8, b0 - n * 15, b0 + d * 5, b0 + n * 15, a0 + n * 8]), body(Color("6b4a32")), LINE, 3.0)
	Ink.blob(self, Ink.oval(b0, 5, 14, d.angle(), 16), body(Color("c79a63")), LINE, 1.6)
	for k in 4:
		var p := a0.lerp(b0, 0.35 + k * 0.17) + n * (13 if k % 2 else -13)
		Ink.blob(self, PackedVector2Array([p - d * 5, p + n * (15 if k % 2 else -15) + d * 9, p + d * 5]), body(Color("4d3524")), LINE, 1.4)
		Ink.blob(self, Ink.oval(p + n * (17 if k % 2 else -17) + d * 8, 12, 5, d.angle() + 0.7, 10), body(Color("2f5a48")), LINE, 1.2)
	Ink.limb(self, chest + Vector2(12, 0), hand, 11, 7, skin, LINE)
	draw_circle(hand, 8, skin, true, -1.0, true)
	if state == "stagger":
		for k in 4:
			var a := t * 4.0 + TAU * k / 4
			draw_circle(hc + Vector2(cos(a) * 26, -26 + sin(a) * 7), 3.5, Color("ffe9a0"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
