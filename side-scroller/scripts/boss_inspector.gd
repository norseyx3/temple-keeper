class_name BossInspector
extends Foe
## The inspector who had Hu Tianbao killed (Yuan Mei, What the Master Would Not Discuss).
## The river has taken his reasons and left him only the verdict.

const MAX := 270.0
var title := "The Inspector"
var sub := "who never read the file"
var last := ""
var count := 0
var did := false
var taken := 0.0
var fade_a := 1.0            # vanishing between places
var floor_y := 0.0
var left := 0.0
var right := 0.0
var beam := 0.0              # length of the unrolled scroll
var arm := 0.0


func setup(_k: String, p: Vector2) -> void:
	kind = "inspector"
	pos = p
	home = p
	hp = MAX
	hw = 20
	tall = 92
	worth = 90
	state = "sleep"
	position = p


func rect() -> Rect2:
	if fade_a < 0.5:
		return Rect2(-9999, -9999, 1, 1)
	return Rect2(pos.x - 26, pos.y - 100, 52, 100)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x + 60
	right = main.arena.end.x - 60
	go("intro")
	Sfx.play("gavel")


func angry() -> bool:
	return hp < MAX * 0.5


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var to := pl.m.pos - pos
	var q := 1.25 if angry() else 1.0
	var solid := true
	match state:
		"sleep": pass
		"intro":
			arm = lerpf(arm, -1.0 if st < 0.8 else 0.8, dt * 12.0)
			if st > 0.95 and not did:
				did = true
				main.shake(9.0)
				Sfx.play("gavel")
			if st > 1.5: _choose()
		"idle":
			face = 1 if to.x > 0 else -1
			pos.x += face * 40.0 * dt
			if st > 0.95 / q: _choose()
		"vanish":
			solid = false
			fade_a = maxf(0.0, 1.0 - st * 6.0)
			if st > 0.42:
				# Step out behind the player, or as far off as the hall allows
				var gap := 105.0 if last == "slash" else 420.0
				var side := -float(pl.m.face)
				var x := pl.m.pos.x + side * gap
				if x < left or x > right: x = pl.m.pos.x - side * gap
				pos = Vector2(clampf(x, left, right), floor_y)
				face = 1 if pl.m.pos.x > pos.x else -1
				main.fx.burst(pos + Vector2(0, -50), 18, 260, Color("ffe9c8"), 1, 6, 0.6, 80)
				Sfx.play("page", 0.8)
				go(last)
				did = false
				count = 0
		"slash":
			fade_a = 1.0
			arm = lerpf(arm, -1.3 if st < 0.38 / q else 1.2, dt * 20.0)
			if st > 0.38 / q and not did:
				did = true
				Sfx.play("lunge")
				main.fx.slash(pos + Vector2(0, -48), Vector2(face, 0), 118, Color("ffb08a"))
			if did and st < 0.38 / q + 0.12 and Rect2(pos.x if face > 0 else pos.x - 122, pos.y - 96, 122, 92).intersects(pl.hurtbox()):
				pl.hurt(1, pos.x)
			if st > 0.95 / q: go("idle")
		"seals":
			fade_a = 1.0
			arm = -1.2
			var n := 5 if angry() else 3
			if count < n and st > 0.25 + count * (0.5 / q):
				count += 1
				main.seal(pl.m.pos.x + pl.m.vel.x * 0.25, floor_y)
			if count >= n and st > 0.25 + n * (0.5 / q) + 0.5: go("idle")
		"edicts":
			fade_a = 1.0
			arm = -0.6
			if st > 0.4 / q and not did:
				did = true
				Sfx.play("throw", 0.8, 1.3)
				var m := 7 if angry() else 5
				var aim := (pl.m.pos + Vector2(0, -30) - (pos + Vector2(0, -60))).angle()
				for k in m:
					main.shoot(pos + Vector2(face * 16, -60), Vector2.from_angle(aim + (k - (m - 1) * 0.5) * 0.21) * 400.0, 0.0, "edict")
				count += 1
			if st > 1.0 / q:
				if angry() and count < 2:
					did = false
					st = 0.0
				else:
					go("idle")
		"scroll":
			fade_a = 1.0
			arm = 0.9
			if st < 0.6 / q:
				beam = 0.0
				if fmod(st, 0.1) < dt: main.fx.dust(pos + Vector2(face * randf_range(40, 600), 0), 1, Color("ffe0b0"))
			else:
				if not did:
					did = true
					Sfx.play("unroll")
				beam = minf(1700.0, beam + dt * 2600.0)
				var r := Rect2(pos.x + 26, floor_y - 30, beam, 30)
				if face < 0: r.position.x = pos.x - 26 - beam
				if st < 0.6 / q + 0.5 and r.intersects(pl.hurtbox()):
					pl.hurt(1, pos.x)
			if st > 0.6 / q + 0.6:
				beam = 0.0
				go("idle")
		"stagger":
			fade_a = 1.0
			beam = 0.0
			if st > 2.2: _choose()
		"fall":
			solid = false
			beam = 0.0
			fade_a = 1.0
			if fmod(st, 0.1) < dt:
				main.fx.burst(pos + Vector2(randf_range(-30, 30), randf_range(-90, 0)), 5, 260, Color("ffe9c8"), 1, 6, 0.8, 60)
			if st > 1.6:
				dead = true
				main.boss_fell(self)
	position = pos
	if solid and not state in ["sleep", "stagger", "intro"] and Rect2(pos.x - 18, pos.y - 86, 36, 84).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func _choose() -> void:
	var picks: Array[String] = ["slash", "seals", "edicts", "scroll"]
	picks.erase(last)
	last = picks[randi() % picks.size()]
	did = false
	go("vanish")
	main.fx.burst(pos + Vector2(0, -50), 14, 220, Color("ffe9c8"), 1, 6, 0.5, 80)
	Sfx.play("page", 0.6, 0.8)


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall", "vanish"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9)
	main.fx.burst(middle(), 8, 300, Color("ffe9c8"), 1, 6, 0.5)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		Sfx.play("gavel", 1.0, 0.7)
		main.boss_dying()
	elif taken >= 80.0:
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return Color("ffe9c8")


func _draw_scroll() -> void:
	if state == "scroll" or beam > 0.0:
		var l := beam
		if st < 0.6:
			draw_line(Vector2(30, -14), Vector2(900, -14), Color(1, 0.7, 0.45, 0.25 + 0.2 * sin(t * 30)), 3.0, true)
		if l > 4.0:
			Ink.blob(self, PackedVector2Array([Vector2(26, -30), Vector2(26 + l, -30), Vector2(26 + l, 0), Vector2(26, 0)]), Color("f3e3bd"), LINE, 2.4)
			var k := 40.0
			while k < l - 20:
				for j in 2:
					draw_line(Vector2(26 + k, -24 + j * 11), Vector2(26 + k + 8, -18 + j * 11), Color("3a2030"), 2.4, true)
					draw_line(Vector2(26 + k + 9, -25 + j * 11), Vector2(26 + k + 3, -16 + j * 11), Color("3a2030"), 2.0, true)
				k += 34.0
			draw_circle(Vector2(26 + l, -15), 19, LINE, true, -1.0, true)
			draw_circle(Vector2(26 + l, -15), 16, Color("c23a4b"), true, -1.0, true)


func _draw() -> void:
	modulate.a = clampf(fade_a, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	if Art.get_tex("bosses/inspector") or Art.get_tex("bosses/inspector_" + state):
		_draw_scroll()
		Art.foe(self, "bosses", Art.BOSS_BOX, state)
		return
	var robe := body(Color("37406b"))
	var trim := body(Color("d8a24a"))
	var skin := body(Color("e6c3a0"))
	var hov := sin(t * 2.0) * 3.0 - 4.0
	var bow := 0.0
	if state in ["stagger", "fall"]:
		bow = 20.0
		hov = 0.0
	_draw_scroll()
	# Robe: a wide bell with wave borders
	var sway := sin(t * 1.6) * 3.0
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-14 + bow, -76 + hov + bow), Vector2(14 + bow, -76 + hov + bow), Vector2(24 + bow * 0.5, -44 + hov), Vector2(34 + sway, -4), Vector2(16 + sway, 0), Vector2(0 + sway, -4), Vector2(-16 + sway, 0), Vector2(-34 + sway, -4), Vector2(-22, -44 + hov)]), 2), robe, LINE, 3.0)
	for k in 5:
		draw_arc(Vector2(-24 + k * 12 + sway, -6), 6, PI, TAU, 10, trim, 2.0, true)
	# Square badge of rank
	var bc := Vector2(2 + bow * 0.7, -56 + hov + bow * 0.7)
	Ink.blob(self, PackedVector2Array([bc + Vector2(-11, -11), bc + Vector2(11, -11), bc + Vector2(11, 11), bc + Vector2(-11, 11)]), trim, LINE, 1.6)
	draw_arc(bc, 6, 0.4, 5.0, 14, body(Color("7a2a3a")), 2.4, true)
	# Sleeves
	var hand := bc + Vector2(24, 4).rotated(arm * 0.7) + Vector2(6, 0)
	Ink.blob(self, Ink.smooth(PackedVector2Array([bc + Vector2(4, -14), hand + Vector2(0, -9), hand + Vector2(3, 18), hand + Vector2(-9, 14), bc + Vector2(6, 4)]), 1), robe.lightened(0.07), LINE, 2.4)
	draw_circle(hand + Vector2(3, 0), 5, skin, true, -1.0, true)
	draw_line(hand + Vector2(3, 0), hand + Vector2(3, 0) + Vector2.from_angle(arm - 0.6) * 34, LINE, 7.0, true)
	draw_line(hand + Vector2(3, 0), hand + Vector2(3, 0) + Vector2.from_angle(arm - 0.6) * 34, body(Color("8a3b2e")), 4.0, true)
	# Head: gauze hat with two wings, thin beard, eyes worn blank
	var hc := Vector2(3 + bow * 1.5, -90 + hov + bow * 1.6)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-10, -8), hc + Vector2(10, -8), hc + Vector2(12, 3), hc + Vector2(4, 13), hc + Vector2(-5, 12), hc + Vector2(-11, 3)]), 2), skin, LINE, 2.2)
	Ink.blob(self, PackedVector2Array([hc + Vector2(-2, 9), hc + Vector2(8, 9), hc + Vector2(5, 27 + sin(t * 3) * 2), hc + Vector2(1, 24)]), body(Color("2a2430")), LINE, 1.2)
	if state != "fall" or st < 0.5:
		for k: int in [-1, 1]:
			Ink.blob(self, Ink.oval(hc + Vector2(k * 25, -9 + sin(t * 4) * 1.5), 15, 4.4, k * 0.06, 14), Color("191426"), Color("5b5480"), 1.4)
		Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-13, -5), hc + Vector2(-11, -17), hc + Vector2(-5, -27), hc + Vector2(6, -26), hc + Vector2(11, -16), hc + Vector2(13, -5)]), 1), Color("191426"), Color("5b5480"), 1.6)
	var lit := body(Color("ff8a5a") if angry() else Color("ffe9c8"))
	for k: float in [1.0, 8.0]:
		draw_line(hc + Vector2(k - 2, -1), hc + Vector2(k + 2, 0 if state != "stagger" else 1), lit, 2.4, true)
	draw_set_transform(Vector2.ZERO)
