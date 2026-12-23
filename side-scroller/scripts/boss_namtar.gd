class_name BossNamtar
extends Foe
## Namtar, vizier of Ereshkigal, who was told to let out the sixty diseases.
## He keeps his distance and fills the hall with them, always with a way through.

const MAX := 330.0
const SICK := Color("c9d85a")
var title := "Namtar"
var sub := "who keeps the sixty diseases"
var last := ""
var did := 0
var taken := 0.0
var floor_y := 0.0
var left := 0.0
var right := 0.0
var goal := Vector2.ZERO
var turn := 0.0


func setup(_k: String, p: Vector2) -> void:
	kind = "namtar"
	pos = p
	home = p
	hp = MAX
	hw = 26
	tall = 104
	worth = 150
	state = "sleep"
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 32, pos.y - 104, 64, 100)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x + 70
	right = main.arena.end.x - 70
	go("intro")
	Sfx.play("gavel", 0.8, 0.7)


func angry() -> bool:
	return hp < MAX * 0.5


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var pp := pl.m.pos
	var q := 1.18 if angry() else 1.0
	match state:
		"sleep": pass
		"intro":
			if st > 1.3: _choose()
		"drift":
			pos = pos.lerp(goal, minf(1.0, dt * 3.0 * q))
			face = 1 if pp.x > pos.x else -1
			if st > 0.8 / q:
				go(last)
				did = 0
				turn = (pp + Vector2(0, -28) - middle()).angle()
		"ring":       # circles with a door in them, the door never far from you
			var n := 3 if angry() else 2
			if did < n and st > 0.3 + did * 0.75 / q:
				did += 1
				var gap := turn + randf_range(-0.5, 0.5)
				for k in 18:
					var a := TAU * k / 18.0
					if absf(angle_difference(a, gap)) > 0.42:
						main.shoot(middle(), Vector2.from_angle(a) * 235.0, 0.0, "blight")
				Sfx.play("spit", 0.6, 0.6)
			if st > 0.3 + n * 0.75 / q + 0.8: _choose()
		"spiral":
			var n := 26 if angry() else 18
			if did < n and st > 0.25 + did * 0.075:
				did += 1
				for arm in 2:
					main.shoot(middle(), Vector2.from_angle(turn + did * 0.31 + arm * PI) * 250.0, 0.0, "blight")
				if did % 4 == 0: Sfx.play("spit", 0.3, 0.8)
			if st > 0.25 + n * 0.075 + 0.8: _choose()
		"wall":       # a wall of them crosses the hall; jump through the hole
			var n := 3 if angry() else 2
			if did < n and st > 0.3 + did * 1.0 / q:
				var side := 1.0 if did % 2 == 0 else -1.0
				did += 1
				var hole := randi_range(1, 3)
				for k in 9:
					if k != hole and k != hole + 1:
						main.shoot(Vector2(left - 40 if side > 0 else right + 40, floor_y - 20.0 - k * 42.0), Vector2(side * 270.0, 0), 0.0, "blight")
				Sfx.play("ready", 0.6, 0.6)
			if st > 0.3 + n * 1.0 / q + 1.4: _choose()
		"aim":
			pos.x -= face * 40.0 * dt
			if st > 0.5 / q:
				go("dash")
				Sfx.play("dash", 0.9, 0.7)
		"dash":
			pos.x += face * 820.0 * dt
			if int(st * 60) % 7 == 0:
				main.shoot(middle(), Vector2(0, -190), 260.0, "blight")
			if (face > 0 and pos.x >= right) or (face < 0 and pos.x <= left):
				pos.x = clampf(pos.x, left, right)
				go("rest")
		"rest":
			pos.y = move_toward(pos.y, floor_y, dt * 400.0)
			if st > 1.5 / q: _choose()
		"stagger":
			pos.y = move_toward(pos.y, floor_y, dt * 700.0)
			if st > 2.3: _choose()
		"fall":
			pos.y = move_toward(pos.y, floor_y, dt * 300.0)
			if fmod(st, 0.08) < dt:
				main.fx.burst(pos + Vector2(randf_range(-40, 40), randf_range(-100, 0)), 4, 240, SICK, 0, 6, 0.9, 60)
			if st > 1.7:
				dead = true
				main.boss_fell(self)
	position = pos
	if state == "dash" and Rect2(pos.x - 26, pos.y - 94, 52, 88).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func _choose() -> void:
	var picks: Array[String] = ["ring", "spiral", "wall", "aim"]
	if last in ["ring", "spiral", "wall"] and randf() < 0.4:
		go("rest")        # out of breath
		last = "rest"
		return
	picks.erase(last)
	last = picks[randi() % picks.size()]
	var side := -1.0 if main.player.m.pos.x > (left + right) * 0.5 else 1.0
	if last == "aim":
		goal = Vector2(left if side < 0 else right, floor_y)
	else:
		goal = Vector2(clampf(main.player.m.pos.x + side * randf_range(230, 360), left, right), floor_y - 12.0)
	go("drift")


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 0.9)
	main.fx.burst(middle(), 8, 280, SICK, 0, 6, 0.5)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		main.boss_dying()
	elif taken >= 90.0 and state != "dash":
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return SICK


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, state):
		return
	var down := state in ["stagger", "fall", "sleep"]
	var sag := 18.0 if down else 0.0
	draw_set_transform(Vector2.ZERO, (0.2 * face if state == "dash" else 0.0), Vector2(face, 1))
	var b := sin(t * 1.8) * 3.0
	var robe := body(Color("2b3a78"))
	var gold := body(Color("d8a24a"))
	var skin := body(Color("8d6a4c"))
	# Tiered fleece skirt, like the ones on the old seals
	for tier in 4:
		var y := -12.0 - tier * 16.0 + b * 0.5 + sag * 0.3
		var w := 34.0 - tier * 4.5
		var pts := PackedVector2Array([Vector2(-w * 0.8, y - 18), Vector2(w * 0.8, y - 18)])
		for i in 9:
			pts.append(Vector2(w - i * w * 0.25, y + (9.0 if i % 2 == 0 else 1.0)))
		Ink.blob(self, pts, robe.lightened(0.06 * tier), LINE, 2.0)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-14, -84 + b + sag), Vector2(14, -84 + b + sag), Vector2(16, -60 + b + sag * 0.6), Vector2(-16, -60 + b + sag * 0.6)]), 1), robe.lightened(0.1), LINE, 2.4)
	draw_line(Vector2(-13, -82 + b + sag), Vector2(14, -62 + b + sag * 0.6), gold, 5.0, true)
	# Tablet in one hand, reed in the other; when he reads, they come out
	var up_ := -0.9 if state in ["ring", "spiral", "wall"] else 0.3
	if down: up_ = 1.1
	var s := Vector2(9, -78 + b + sag)
	var h1 := s + Vector2.from_angle(up_) * 32
	Ink.limb(self, s, Ink.joint(s, h1, 18, 18, 1.0), 6, 4.6, skin, LINE)
	Ink.limb(self, Ink.joint(s, h1, 18, 18, 1.0), h1, 4.6, 3.6, skin, LINE)
	Ink.blob(self, PackedVector2Array([h1 + Vector2(-9, -13), h1 + Vector2(10, -13), h1 + Vector2(10, 12), h1 + Vector2(-9, 12)]), body(Color("c98d58")), LINE, 2.0)
	for k in 12:
		var p := h1 + Vector2(-5 + (k % 3) * 5, -8 + (k / 3) * 5)
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(3.4, 0.6), p + Vector2(0.6, 3.4)]), Color("5f3a22"))
	var h2 := Vector2(-22, -58 + b + sag)
	Ink.limb(self, Vector2(-10, -78 + b + sag), h2, 6, 3.6, skin, LINE)
	draw_line(h2 + Vector2(-5, 12), h2 + Vector2(5, -18), gold, 3.0, true)
	# Head: horned cap, long squared beard
	var hc := Vector2(3 + sag * 0.5, -97 + b + sag * 1.4)
	Ink.blob(self, PackedVector2Array([hc + Vector2(-7, 5), hc + Vector2(12, 5), hc + Vector2(11, 30), hc + Vector2(-3, 30)]), body(Color("1c1a2a")), LINE, 2.0)
	for k in 4:
		draw_line(hc + Vector2(-5, 11 + k * 5), hc + Vector2(11, 11 + k * 5), Color("4a4668"), 1.8, true)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-11, -8), hc + Vector2(11, -8), hc + Vector2(15, 2), hc + Vector2(8, 10), hc + Vector2(-9, 9)]), 2), skin, LINE, 2.2)
	for tier in 2:
		for k: int in [-1, 1]:
			draw_arc(hc + Vector2(k * 9, -13 - tier * 8), 8.0, PI * 0.5, PI * 0.5 - k * PI * 0.9, 10, gold, 4.0, true)
	Ink.blob(self, PackedVector2Array([hc + Vector2(-11, -8), hc + Vector2(12, -8), hc + Vector2(8, -28), hc + Vector2(0, -34), hc + Vector2(-7, -28)]), gold.darkened(0.15), LINE, 2.0)
	for k in 2:
		var e := hc + Vector2(1 + k * 8, -1)
		if down: draw_line(e + Vector2(-2, 0), e + Vector2(3, 0), LINE, 2.0, true)
		else:
			Ink.blob(self, Ink.oval(e, 3.6, 3.8, 0.0, 12), body(Color("fff6dc")), LINE, 1.6)
			draw_circle(e + Vector2(0.8, 0), 1.7, Color("d8332f") if angry() else Color("2b3a78"), true, -1.0, true)
	# A few of the sixty, waiting their turn
	if not down:
		for k in 7:
			var a := t * 1.4 + TAU * k / 7
			draw_circle(Vector2(cos(a) * 52, -58 + sin(a) * 16 + b), 5.0 + sin(t * 5 + k), LINE, true, -1.0, true)
			draw_circle(Vector2(cos(a) * 52, -58 + sin(a) * 16 + b), 3.4 + sin(t * 5 + k), SICK, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
