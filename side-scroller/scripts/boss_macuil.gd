class_name BossMacuil
extends Foe
## Macuilxochitl, Five Flower: god of games and dancing. The fight is a dance.
## Everything happens on the beat of the tune, and the floor lights up one beat early.

const MAX := 340.0
const BEAT := 0.5            # the tune "dance" runs at 120 beats a minute
const LANES := 12
var title := "Macuilxochitl"
var sub := "Five Flower, who wants to dance"
var tune := "dance"
var floor_y := 0.0
var left := 0.0
var wide := 0.0
var beat := 0                # beats since the dance began
var heard := -1
var clock := 0.0
var move := "bow"
var step_n := 0              # beats into this move
var last := ""
var from := Vector2.ZERO
var to := Vector2.ZERO
var hop := 1.0               # 0 to 1 along a hop
var taken := 0.0


func setup(_k: String, p: Vector2) -> void:
	kind = "macuil"
	pos = p
	home = p
	hp = MAX
	hw = 28
	tall = 116
	worth = 140
	state = "sleep"
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 32, pos.y - 112, 64, 110)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x
	wide = main.arena.size.x / LANES
	from = pos
	to = pos
	go("dance")
	move = "bow"
	step_n = -3
	Sfx.play("drum", 0.9)


func angry() -> bool:
	return hp < MAX * 0.5


## Counts beats from the tune itself when it can be heard, so feet and drums agree.
func _beat_now(dt: float) -> bool:
	clock += dt
	var n := floori(clock / BEAT)
	var at := Sfx.music_at("dance")
	if at >= 0.0:
		n = floori(at / BEAT)
	if n == heard:
		return false
	heard = n
	clock = n * BEAT + (fmod(clock, BEAT) if at < 0.0 else 0.0)
	return true


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	match state:
		"dance":
			if _beat_now(dt):
				beat += 1
				step_n += 1
				_step()
			if hop < 1.0:
				hop = minf(1.0, hop + dt / (BEAT * 0.8))
				pos = from.lerp(to, smoothstep(0.0, 1.0, hop)) + Vector2(0, -sin(hop * PI) * (90.0 + absf(to.x - from.x) * 0.12))
				if hop >= 1.0:
					main.fx.dust(pos, 5, main.pal.rim)
			else:
				face = 1 if pl.m.pos.x > pos.x else -1
		"stagger":
			pos.y = move_toward(pos.y, floor_y, dt * 900.0)
			if st > 2.2:
				hop = 1.0
				move = "bow"
				step_n = 1
				go("dance")
		"fall":
			pos.y = move_toward(pos.y, floor_y, dt * 700.0)
			if fmod(st, 0.1) < dt:
				main.fx.burst(pos + Vector2(randf_range(-40, 40), randf_range(-110, 0)), 5, 240, [Color("ff5f8a"), Color("ffd23f"), Color("19b089")][randi() % 3], 1, 6, 0.9, 40)
			if st > 1.7:
				dead = true
				main.boss_fell(self)
	position = pos
	if state == "dance" and move == "stomp" and hop < 1.0 and Rect2(pos.x - 22, pos.y - 98, 44, 92).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


func lane_of(x: float) -> int:
	return clampi(floori((x - left) / wide), 0, LANES - 1)


## Lights a strip of floor now; flowers burst out of it on the next beat.
func _lane(i: int, wait := BEAT) -> void:
	if i >= 0 and i < LANES:
		main.lane(left + (i + 0.5) * wide, floor_y, wide, wait)


func _hop_to(i: int) -> void:
	from = pos
	to = Vector2(left + (clampi(i, 0, LANES - 1) + 0.5) * wide, floor_y)
	hop = 0.0
	face = 1 if to.x > from.x else -1


func _step() -> void:
	var pl: Player = main.player
	var here := lane_of(pl.m.pos.x)
	var me := lane_of(pos.x)
	var mad := angry()
	match move:
		"bow":
			# A rest: the one time it is safe to stand close
			if step_n >= (3 if mad else 4):
				_choose()
		"steps":      # every other strip, then the ones between
			if step_n % 2 == 1:
				var odd := (step_n / 2) % 2
				for i in range(odd, LANES, 2): _lane(i)
				Sfx.play("drum", 0.6, 1.4)
			else:
				_hop_to(me + (1 if here > me else -1) * 2)
				if mad: _petals(3)
			if step_n >= 8: _rest()
		"sweep":      # from both ends inward, or from the middle outward
			var k := step_n - 1
			if k < LANES / 2:
				var q: int = k if last == "sweep" and beat % 2 == 0 else LANES / 2 - 1 - k
				_lane(q)
				_lane(LANES - 1 - q)
				Sfx.play("drum", 0.5, 1.0 + k * 0.08)
			if k == 1: _hop_to(LANES / 2 if absi(here - LANES / 2) > 2 else (1 if here > LANES / 2 else LANES - 2))
			if k >= LANES / 2 + 1: _rest()
		"stomp":      # jumps after you, and the floor answers
			if step_n % 2 == 1:
				_hop_to(here)
				Sfx.play("jump", 0.5, 0.7)
			else:
				main.shake(9.0)
				Sfx.play("drum", 1.0, 0.7)
				main.wave(pos + Vector2(20, 0), 1, 420.0)
				main.wave(pos + Vector2(-20, 0), -1, 420.0)
			if step_n >= (8 if mad else 6): _rest()
		"petals":
			_petals(5 if mad else 4)
			if step_n % 2 == 0: _hop_to(clampi(me + randi_range(-3, 3), 1, LANES - 2))
			if step_n >= 5: _rest()
		"beans":      # patolli: five marked beans, and where they land matters
			if step_n == 1:
				var picks := range(LANES)
				picks.shuffle()
				picks.erase(here)
				picks = [here] + picks.slice(0, 6 if mad else 4)
				for i: int in picks: _lane(i, BEAT * 2.0)
				Sfx.play("beans", 0.9)
			elif step_n == 3:
				_hop_to(here - 3 if here > 5 else here + 3)
			if step_n >= 4:
				if mad and step_n < 9:
					if step_n == 5: step_n = 0; last = "beans2"; move = "beans2"
				else:
					_rest()
		"beans2":
			if step_n == 1:
				for i in LANES:
					if absi(i - here) != 1: _lane(i, BEAT * 2.0)
				Sfx.play("beans", 0.9, 1.2)
			if step_n >= 4: _rest()


func _petals(n: int) -> void:
	var a: float = (main.player.m.pos + Vector2(0, -30) - middle()).angle()
	for k in n:
		main.shoot(middle(), Vector2.from_angle(a + (k - (n - 1) * 0.5) * 0.3) * 390.0, 0.0, "petal")
	Sfx.play("spit", 0.5, 1.4)


func _rest() -> void:
	move = "bow"
	step_n = 0


func _choose() -> void:
	var picks: Array[String] = ["steps", "sweep", "stomp", "petals", "beans"]
	picks.erase(last)
	last = picks[randi() % picks.size()]
	move = last
	step_n = 0


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 1.1)
	main.fx.burst(middle(), 9, 300, Color("ffd23f"), 1, 6, 0.6)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0:
		go("fall")
		main.boss_dying()
	elif taken >= 95.0:
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return Color("ff5f8a")


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, move if state == "dance" else state):
		return
	var air := hop < 1.0 and state == "dance"
	var down := state in ["stagger", "fall", "sleep"]
	var bow := move == "bow" and not air and not down
	var ph := fmod(clock, BEAT) / BEAT
	var dip := 0.0
	if state == "dance" and not air: dip = sin(ph * PI) * 6.0
	if down: dip = 26.0
	draw_set_transform(Vector2.ZERO, (0.16 * face if air else 0.0), Vector2(face, 1))
	var skin := body(Color("c4472f"))
	var gold := body(Color("ffd23f"))
	var jade := body(Color("19b089"))
	var white := body(Color("f7f0e2"))
	var hip := Vector2(0, -48 + dip)
	var chest := Vector2(3, -80 + dip * 1.3)
	var hc := Vector2(7 + (9.0 if down else 0.0), -101 + dip * (1.9 if down else 1.4))
	# Fan of long feathers on the back
	for k in 11:
		var a := -PI * 0.5 + (k - 5) * 0.24 + sin(t * 2.0 + k) * 0.03 - 0.12
		var tint: Color = [jade, gold, body(Color("ff5f8a"))][k % 3]
		Ink.blob(self, Ink.oval(hc + Vector2(-6, 4) + Vector2.from_angle(a) * 36, 25, 6.4, a, 14), tint, LINE, 1.6)
		draw_circle(hc + Vector2(-6, 4) + Vector2.from_angle(a) * 55, 3.0, white, true, -1.0, true)
	# Legs, with shells at the ankles
	var feet: Array[Vector2] = [Vector2(-15, 0), Vector2(17, 0)]
	if air: feet = [Vector2(-22, -14), Vector2(18, -26)]
	elif state == "dance" and not bow:
		feet[beat % 2].y = -16.0 * sin(ph * PI)
	for k in 2:
		var knee := Ink.joint(hip, feet[k], 27, 27, -1.0)
		Ink.limb(self, hip + Vector2(-5 + k * 10, 0), knee, 8, 6, skin.darkened(0.14 * (1 - k)), LINE)
		Ink.limb(self, knee, feet[k], 6, 4.4, skin.darkened(0.14 * (1 - k)), LINE)
		for q in 4:
			draw_circle(feet[k] + Vector2(-6 + q * 4, -8), 2.7, gold, true, -1.0, true)
	# Body, hip cloth with a flower knot
	Ink.blob(self, Ink.smooth(PackedVector2Array([chest + Vector2(-14, -7), chest + Vector2(14, -7), chest + Vector2(12, 12), hip + Vector2(11, 2), hip + Vector2(-11, 2), chest + Vector2(-12, 12)]), 2), skin, LINE, 2.4)
	var sw := sin(t * 5.0) * 4.0
	Ink.blob(self, PackedVector2Array([hip + Vector2(-14, -7), hip + Vector2(14, -7), hip + Vector2(18, 12), hip + Vector2(8 + sw * 0.4, 20), hip + Vector2(5 + sw, 36), hip + Vector2(-5 + sw, 36), hip + Vector2(-8 + sw * 0.4, 20), hip + Vector2(-18, 12)]), jade, LINE, 2.0)
	draw_line(hip + Vector2(-14, -5), hip + Vector2(14, -5), gold, 4.4, true)
	draw_line(hip + Vector2(-4 + sw, 32), hip + Vector2(4 + sw, 32), gold, 3.4, true)
	draw_arc(chest + Vector2(0, -7), 13, 0.15, PI - 0.15, 16, gold, 5.0, true)
	Ink.blob(self, PackedVector2Array([chest + Vector2(0, 5), chest + Vector2(5, 14), chest + Vector2(0, 19), chest + Vector2(-5, 14)]), white, LINE, 1.4)
	# Arms: a rattle in one hand, a flower in the other
	for k in 2:
		var a := (0.5 if k == 0 else -0.5) + sin(t * 6.28 + k * PI) * 0.35
		if bow: a = 0.85 - k * 1.4
		if air: a = -0.95 + k * 0.4
		if down: a = 1.2
		var s := chest + Vector2(-9 + k * 19, -3)
		var hand := s + Vector2.from_angle(a if k == 1 else PI - a) * 33
		var elbow := Ink.joint(s, hand, 20, 20, 1.0 if k == 1 else -1.0)
		Ink.limb(self, s, elbow, 6, 4.6, skin, LINE)
		Ink.limb(self, elbow, hand, 4.6, 3.6, skin, LINE)
		draw_circle(hand.lerp(elbow, 0.25), 4.6, gold, true, -1.0, true)
		if k == 1:
			Ink.blob(self, Ink.oval(hand + Vector2(3, -12), 8, 10, 0.2, 16), body(Color("b9743a")), LINE, 1.8)
			draw_arc(hand + Vector2(3, -12), 6, 0.2, PI - 0.2, 10, gold, 1.8, true)
		else:
			for q in 5:
				Ink.blob(self, Ink.oval(hand + Vector2.from_angle(TAU * q / 5 + t) * 7, 6, 4, TAU * q / 5 + t, 10), body(Color("ff5f8a")), LINE, 1.0)
			draw_circle(hand, 3.6, gold, true, -1.0, true)
	# Head: the open white hand painted across the mouth is his mark
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-13, -10), hc + Vector2(1, -16), hc + Vector2(13, -9), hc + Vector2(15, 3), hc + Vector2(6, 14), hc + Vector2(-5, 14), hc + Vector2(-13, 5)]), 2), skin, LINE, 2.4)
	Ink.blob(self, Ink.oval(hc + Vector2(6, 7), 5.4, 5.0, 0.0, 14), white)
	for q in 4:
		var a := -2.5 + q * 0.42
		draw_line(hc + Vector2(6, 6), hc + Vector2(6, 6) + Vector2.from_angle(a) * 11, white, 2.6, true)
	draw_line(hc + Vector2(3, 8), hc + Vector2(10, 7.4), LINE, 1.6, true)
	for q: float in [1.0, 10.0]:
		if down:
			draw_line(hc + Vector2(q - 2, -3), hc + Vector2(q + 2, -3), LINE, 2.0, true)
		else:
			Ink.blob(self, Ink.oval(hc + Vector2(q, -3), 3.0, 4.2, 0.0, 12), white, LINE, 1.2)
			draw_circle(hc + Vector2(q + 0.8, -3), 1.7, Color("e0341f") if angry() else LINE, true, -1.0, true)
	draw_line(hc + Vector2(-13, -10), hc + Vector2(14, -10), gold, 6.0, true)
	for q in 4:
		draw_circle(hc + Vector2(-9 + q * 7, -10), 2.4, jade, true, -1.0, true)
	draw_circle(hc + Vector2(-9, 5), 5.0, LINE, true, -1.0, true)
	draw_circle(hc + Vector2(-9, 5), 3.6, jade, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
