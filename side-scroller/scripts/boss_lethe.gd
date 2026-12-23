class_name BossLethe
extends Foe
## Lethe, the river that forgets, whom Hesiod calls a daughter of Strife.
## Halfway through she floods the place, and the people Hyacinth has met call
## out their names. Catching one hurts her and heals him.

const MAX := 460.0
const WATER := Color("9fd6e8")
var title := "Lethe"
var sub := "the river that forgets"
var tune := "lethe_fight"
var last := ""
var did := 0
var taken := 0.0
var floor_y := 0.0
var left := 0.0
var right := 0.0
var goal := Vector2.ZERO
var flooded := false
var names: Array[Dictionary] = []    # called names drifting through the flood
var veil := 0.0


func setup(_k: String, p: Vector2) -> void:
	kind = "lethe"
	pos = p
	home = p
	hp = MAX
	hw = 36
	tall = 150
	worth = 200
	state = "sleep"
	position = p


func rect() -> Rect2:
	return Rect2(pos.x - 42, pos.y - 150, 84, 146)


func wake() -> void:
	awake = true
	floor_y = pos.y
	left = main.arena.position.x + 80
	right = main.arena.end.x - 80
	go("intro")
	Sfx.play("roar", 0.5, 0.5)


func angry() -> bool:
	return flooded


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	var pl: Player = main.player
	var pp := pl.m.pos
	var q := 1.2 if angry() else 1.0
	veil = move_toward(veil, 1.0 if state == "flood" else 0.0, dt * 1.5)
	main.murk = veil
	match state:
		"sleep": pass
		"intro":
			if st > 1.4: _choose()
		"drift":
			pos = pos.lerp(goal, minf(1.0, dt * 3.0 * q))
			face = 1 if pp.x > pos.x else -1
			if st > 0.9 / q:
				go(last)
				did = 0
		"surge":      # a wall of water to jump over, from one side and then the other
			var n := 4 if angry() else 2
			if did < n and st > 0.35 + did * 0.95 / q:
				var from_left := did % 2 == 0
				did += 1
				main.surge(left - 50 if from_left else right + 50, floor_y, (430.0 if from_left else -430.0) * q)
				if angry() and did % 2 == 0:      # and something to dodge while in the air
					main.mist(middle() + Vector2(0, -30), Vector2(0, -200))
				Sfx.play("dash", 0.8, 0.5)
			if st > 0.35 + n * 0.95 / q + 0.8: _choose()
		"geyser":     # the floor comes up under your feet, again and again
			var n := 8 if angry() else 5
			if did < n and st > 0.2 + did * 0.42 / q:
				did += 1
				main.lane(pp.x + pl.m.vel.x * 0.25, floor_y, 120.0, 0.55, true)
				if angry() and did % 2 == 0:
					main.lane(randf_range(left, right), floor_y, 120.0, 0.55, true)
			if st > 0.2 + n * 0.42 / q + 0.9: _choose()
		"mist":       # slow drops that follow you; they can be struck away
			var n := 7 if angry() else 4
			if did < n and st > 0.3 + did * 0.22:
				did += 1
				var a := -PI * 0.5 + (did - (n + 1) * 0.5) * 0.36
				main.mist(middle() + Vector2(0, -30), Vector2.from_angle(a) * 260.0)
				Sfx.play("spit", 0.4, 0.7)
			if st > 2.4: _choose()
		"rain":       # drops from above with gaps to stand in
			if did == 0 and st > 0.3:
				did = 1
				var gap := randi_range(1, 8)
				for i in 11:
					if i == gap or i == gap + 1 or (not angry() and i == (gap + 5) % 11):
						continue
					main.pen(lerpf(left - 40, right + 40, i / 10.0), floor_y)
			if st > 1.9 / q: _choose()
		"rest":
			pos.y = move_toward(pos.y, floor_y, dt * 400.0)
			if st > 1.5 / q: _choose()
		"flood":
			_flood(dt)
		"stagger":
			pos.y = move_toward(pos.y, floor_y, dt * 700.0)
			if st > 2.3: _choose()
		"fall":
			pos.y = move_toward(pos.y, floor_y, dt * 200.0)
			if fmod(st, 0.06) < dt:
				main.fx.burst(pos + Vector2(randf_range(-50, 50), randf_range(-140, 0)), 4, 260, WATER, 0, 6, 1.0, 400)
			if st > 2.2:
				dead = true
				main.murk = 0.0
				main.boss_fell(self)
	position = pos
	if not state in ["sleep", "stagger", "intro", "fall", "flood", "rest", "drift"] and Rect2(pos.x - 26, pos.y - 130, 52, 120).intersects(pl.hurtbox()):
		pl.hurt(1, pos.x)
	queue_redraw()


## Everyone Hyacinth has met, as the player will have met them.
func _friends() -> Array[String]:
	var out: Array[String] = []
	for id: String in Story.NAMES:
		if id != "hyacinth" and G.flag("met_" + id):
			out.append(Story.NAMES[id])
	out.shuffle()
	return out


func _flood(dt: float) -> void:
	pos = pos.lerp(Vector2((left + right) * 0.5, floor_y - 40), minf(1.0, dt * 2.0))
	if did == 0 and st > 0.8:
		did = 1
		var who := _friends()
		if who.is_empty():
			who = ["Hyacinth"]
		who = who.slice(0, 6)
		for i in who.size():
			var x := lerpf(left + 20, right - 20, (i + 0.5) / who.size())
			names.append({"n": who[i], "p": Vector2(x, floor_y - 110 - 90 * (i % 2)), "t": 0.0, "got": false})
		main.ui.say_small("They remember you. Catch their names.")
		Sfx.play("secret", 0.8)
	var pl: Player = main.player
	for n in names:
		n.t += dt
		if not n.got and Rect2(n.p - Vector2(60, 34), Vector2(120, 60)).intersects(pl.hurtbox()):
			n.got = true
			G.hp = mini(G.max_hp, G.hp + 1)
			G.add_memory(18.0)
			hp = maxf(60.0, hp - 14.0)
			flash = 1.0
			main.shake(5.0)
			main.fx.ring(n.p, 90, Color("ffd98a"))
			main.fx.burst(n.p, 22, 300, Color("ffd98a"), 1, 6, 0.9, -40)
			Sfx.play("heal", 0.9, 0.9 + 0.08 * did)
			did += 1
	names = names.filter(func(n: Dictionary) -> bool: return not n.got)
	if did > 0 and st > 1.2 and (names.is_empty() or st > 11.0):
		names.clear()
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")


func _choose() -> void:
	if not flooded and hp < MAX * 0.5:
		flooded = true
		did = 0
		main.clear_shots()
		go("flood")
		return
	var picks: Array[String] = ["surge", "geyser", "mist", "rain", "rest"]
	picks.erase(last)
	last = picks[randi() % picks.size()]
	var side := -1.0 if main.player.m.pos.x > (left + right) * 0.5 else 1.0
	goal = Vector2(clampf(main.player.m.pos.x + side * randf_range(260, 420), left, right), floor_y - (0.0 if last == "rest" else 60.0))
	if last == "surge": goal = Vector2((left + right) * 0.5, floor_y - 210.0)
	go("drift")


func hit(dmg: float, dir: Vector2) -> bool:
	if state in ["sleep", "fall", "flood"]:
		return false
	hp -= dmg
	taken += dmg
	flash = 1.0
	Sfx.play("hit", 0.9, 0.9)
	main.fx.burst(middle(), 9, 300, WATER, 0, 6, 0.6, 500)
	main.fx.streak(middle(), dir, Color("fff0d0"), 70)
	if hp <= 0.0 and not flooded:
		hp = 1.0        # she always gets to try to drown him first
	if hp <= 0.0:
		go("fall")
		main.boss_dying()
	elif taken >= 110.0 and state != "drift":
		taken = 0.0
		go("stagger")
		Sfx.play("stagger")
	return true


func blood() -> Color:
	return WATER


func _draw() -> void:
	if Art.foe(self, "bosses", Art.BOSS_BOX, state):
		_draw_names()
		return
	var down := state in ["stagger", "fall", "sleep"]
	var sag := 26.0 if down else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var b := sin(t * 1.6) * 4.0
	var deep := body(Color("1d4a5e", 0.94))
	var mid := body(Color("4f9db4", 0.9))
	var pale := body(Color("dff6fb"))
	# Hair and veil that never stop pouring
	for k in 9:
		var x := -44.0 + k * 9.0
		var pts := PackedVector2Array()
		for i in 9:
			var f := i / 8.0
			pts.append(Vector2(lerpf(-6 + (k - 4) * 2.5, x * 1.35, f) + sin(t * 3.0 - f * 6.0 + k) * 5.0 * f, lerpf(-150 + b + sag, -4, f)))
		draw_polyline(pts, deep if k % 2 else mid, 11.0, true)
	# Gown
	var hem := PackedVector2Array([Vector2(-15, -112 + b + sag), Vector2(15, -112 + b + sag), Vector2(19, -78 + b + sag * 0.7)])
	for i in 9:
		hem.append(Vector2(50.0 - i * 12.5, -4.0 - 9.0 * (0.5 + 0.5 * sin(t * 5.0 + i * 1.4))))
	hem.append(Vector2(-19, -78 + b + sag * 0.7))
	Ink.blob(self, Ink.smooth(hem, 2), mid, LINE, 2.6)
	for k in 5:
		var pts := PackedVector2Array()
		for i in 7:
			var f := i / 6.0
			pts.append(Vector2(lerpf(-10 + k * 5, -34 + k * 17, f) + sin(t * 4.0 - f * 7.0 + k) * 3.0, lerpf(-104 + b + sag, -12, f)))
		draw_polyline(pts, Color(pale, 0.55), 2.2, true)
	# Long arms; what she lifts, the water does
	var lift := 0.35
	if state in ["surge", "geyser"]: lift = -0.9 + 0.3 * sin(st * 6.0)
	if state in ["mist", "rain", "flood"]: lift = -1.25
	if down: lift = 1.2
	for k: int in [-1, 1]:
		var s := Vector2(k * 13, -108 + b + sag)
		var a := lift + sin(t * 1.4 + k) * 0.1
		var hand := s + Vector2(cos(a) * k, sin(a)) * 62
		var elbow := Ink.joint(s, hand, 35, 35, float(-k))
		Ink.limb(self, s, elbow, 7, 5, mid.lightened(0.12), LINE)
		Ink.limb(self, elbow, hand, 5, 3.4, mid.lightened(0.2), LINE)
		for q in 3:
			draw_line(hand + Vector2(-4 + q * 4, 2), hand + Vector2(-4 + q * 4, 12 + 9 * fmod(t * 1.7 + q * 0.4 + k, 1.0)), Color(pale, 0.7), 2.4, true)
	# A smooth face with the features washed off
	var hc := Vector2(4 + sag * 0.4, -133 + b + sag * 1.5)
	Ink.blob(self, Ink.oval(hc, 17, 21, 0.06, 26), pale, LINE, 2.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-20, 8), hc + Vector2(-19, -14), hc + Vector2(-4, -27), hc + Vector2(14, -21), hc + Vector2(20, -6), hc + Vector2(9, -14), hc + Vector2(-6, -12), hc + Vector2(-13, 2)]), 2), deep, LINE, 2.0)
	for k in 2:
		draw_arc(hc + Vector2(1 + k * 10, -1), 4.2, 0.25, PI - 0.25, 8, Color("6a9db0"), 2.0, true)
	draw_line(hc + Vector2(4, 11), hc + Vector2(10, 11), Color("6a9db0", 0.6), 1.8, true)
	if flooded:
		draw_line(hc + Vector2(-4, -18), hc + Vector2(3, 2), Color("ffd98a", 0.9), 2.6, true)
		draw_line(hc + Vector2(3, 2), hc + Vector2(-1, 14), Color("ffd98a", 0.9), 2.2, true)
	draw_set_transform(Vector2.ZERO)
	_draw_names()


## The names she took, waiting to be caught.
func _draw_names() -> void:
	var font: Font = main.ui.title_font
	for n in names:
		var p: Vector2 = n.p - pos + Vector2(0, sin(n.t * 2.0 + n.p.x) * 8.0)
		var al: float = minf(1.0, n.t * 1.5)
		var w := font.get_string_size(n.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_circle(p + Vector2(0, -6), 46.0 + 4.0 * sin(n.t * 4.0), Color(1.0, 0.82, 0.45, 0.13 * al), true, -1.0, true)
		draw_string_outline(font, p + Vector2(-w * 0.5, 0), n.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0.05, 0.03, 0.1, al))
		draw_string(font, p + Vector2(-w * 0.5, 0), n.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.55, al))
