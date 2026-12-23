class_name Foe
extends Node2D
## The small foes. Bosses extend this too (boss_*.gd).

const LINE := Color("0c0712")

var main: Node
var grid: Grid
var kind := "mourner"
var pos := Vector2.ZERO      # feet, or centre for fliers
var home := Vector2.ZERO
var vel := Vector2.ZERO
var face := -1
var hp := 10.0
var hw := 15.0
var tall := 48.0
var t := 0.0
var state := "idle"
var st := 0.0                # time in this state
var flash := 0.0
var shove := 0.0
var dead := false
var touch := 1               # damage on touch
var worth := 3               # obols
var up := Vector2.UP         # crawlers: away from the surface
var awake := false
var uid := ""


func setup(k: String, p: Vector2) -> void:
	kind = k
	pos = p
	home = p
	t = randf() * 10.0
	face = -1 if randf() < 0.5 else 1
	match kind:
		"mourner":
			hp = 10; worth = 3
		"ker":
			hp = 10; hw = 17; tall = 30; worth = 4
			pos.y -= 24; home = pos
		"bulb":
			hp = 15; hw = 18; tall = 38; worth = 5
		"crawler":
			hp = 10; hw = 14; tall = 22; worth = 2
		"hoplite":
			hp = 25; hw = 16; tall = 62; worth = 9
		"lantern":
			hp = 15; hw = 17; tall = 40; worth = 5
			pos.y -= 24; home = pos
		"hopper":
			hp = 20; hw = 15; tall = 62; worth = 7
		"runner":
			hp = 25; hw = 15; tall = 60; worth = 9
		"inkling":
			hp = 15; hw = 18; tall = 32; worth = 5
		"droplet":
			hp = 5; hw = 10; tall = 18; worth = 1
		"page":
			hp = 5; hw = 13; tall = 26; worth = 2
			pos.y -= 24; home = pos
		"quill":
			hp = 15; hw = 13; tall = 44; worth = 6
			pos.y -= 24; home = pos
		"hummer":
			hp = 10; hw = 13; tall = 24; worth = 6
			pos.y -= 24; home = pos
		"monarch":
			hp = 10; hw = 18; tall = 30; worth = 5
			pos.y -= 24; home = pos
		"nameless":
			hp = 25; hw = 16; tall = 58; worth = 9
		"wisp":
			hp = 5; hw = 13; tall = 26; worth = 3
			pos.y -= 24; home = pos
		"gull":
			hp = 10; hw = 16; tall = 24; worth = 5
			pos.y -= 24; home = pos
		"whirl":
			hp = 15; hw = 16; tall = 62; worth = 6
		"thrower":
			hp = 30; hw = 17; tall = 70; worth = 12
		"plumed":
			hp = 25; hw = 16; tall = 56; worth = 9
		"cempa":
			hp = 20; hw = 21; tall = 50; worth = 8
	position = pos


func go(s: String) -> void:
	state = s
	st = 0.0


func rect() -> Rect2:
	if kind in ["ker", "lantern", "page", "quill", "hummer", "monarch", "gull", "wisp"]:
		return Rect2(pos.x - hw, pos.y - tall * 0.5, hw * 2, tall)
	if kind == "crawler":
		var c := pos + up * 11.0
		return Rect2(c - Vector2(15, 15), Vector2(30, 30))
	return Rect2(pos.x - hw, pos.y - tall, hw * 2, tall)


func hurts() -> Rect2:
	return rect().grow(-4.0)


func middle() -> Vector2:
	return rect().get_center()


func tick(dt: float) -> void:
	t += dt
	st += dt
	flash = maxf(0.0, flash - dt * 7.0)
	shove = move_toward(shove, 0.0, dt * 1500.0)
	var pl: Player = main.player
	var to := pl.m.pos - pos
	match kind:
		"mourner": _mourner(dt)
		"ker": _ker(dt, pl.m.pos + Vector2(0, -30) - pos)
		"bulb": _bulb(dt, to)
		"crawler": _crawler(dt)
		"hoplite": _hoplite(dt, to)
		"lantern": _lantern(dt, to)
		"hopper": _hopper(dt, to)
		"runner": _runner(dt, to)
		"inkling", "droplet": _inkling(dt, to)
		"page": _page(dt, pl.m.pos + Vector2(0, -30) - pos)
		"quill": _quill(dt, to)
		"hummer": _hummer(dt, pl.m.pos + Vector2(0, -30) - pos)
		"monarch": _monarch(dt, pl.m.pos + Vector2(0, -30) - pos)
		"cempa": _cempa(dt, to)
		"nameless": _nameless(dt, to)
		"wisp": _wisp(dt, pl.m.pos + Vector2(0, -30) - pos)
		"gull": _gull(dt, pl.m.pos + Vector2(0, -30) - pos)
		"whirl": _whirl(dt, to)
		"thrower": _thrower(dt, to)
		"plumed": _plumed(dt, to)
	position = pos
	if touch > 0 and hurts().intersects(pl.hurtbox()):
		pl.hurt(touch, pos.x)
	queue_redraw()


func fall(dt: float, vx: float) -> void:
	vel.y = minf(vel.y + 1900.0 * dt, 800.0)
	pos = grid.move_box(pos, hw, tall, Vector2(vx + shove, vel.y) * dt)
	if grid.hit_y == 1:
		vel.y = 0.0


func ledge_ahead() -> bool:
	return not grid.on_ground(pos + Vector2(face * (hw + 4), 0), 2.0)


func _mourner(dt: float) -> void:
	fall(dt, face * 62.0)
	if grid.hit_x == face or (vel.y == 0.0 and ledge_ahead() and shove == 0.0):
		face = -face


func _ker(dt: float, to: Vector2) -> void:
	match state:
		"idle":
			var want := home + Vector2(sin(t * 0.8) * 70, sin(t * 1.9) * 18)
			vel = vel.lerp((want - pos) * 2.0, dt * 3.0)
			if to.length() < 360 and grid.sees(pos, pos + to):
				go("ready")
				Sfx.play("ker", 0.4)
		"ready":
			vel = vel.lerp(Vector2(-signf(to.x) * 40, -90), dt * 5.0)
			if st > 0.5:
				go("swoop")
				vel = to.normalized() * 430.0
		"swoop":
			vel = vel.lerp(to.normalized() * 260.0, dt * 1.4)
			if st > 0.85 or grid.hit_x != 0 or grid.hit_y != 0:
				go("rest")
		"rest":
			vel = vel.lerp(Vector2(-signf(to.x) * 90, -110), dt * 3.0)
			if st > 0.8:
				go("ready" if to.length() < 460 else "idle")
	if vel.x != 0.0:
		face = int(signf(to.x)) if state != "idle" else int(signf(vel.x))
	var p := grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove, 0)) * dt, false)
	pos = p - Vector2(0, tall * 0.5)


func _bulb(dt: float, to: Vector2) -> void:
	fall(dt, 0.0)
	shove = 0.0
	if state == "idle":
		if st > 1.7 and to.length() < 520:
			go("spit")
	elif state == "spit":
		if st > 0.55:
			for k in 3:
				main.shoot(pos + Vector2(0, -38), Vector2((k - 1) * 150.0 + clampf(to.x, -260, 260) * 0.55, -560.0), 950.0, "seed")
			Sfx.play("spit", 0.5)
			go("idle")


func _crawler(dt: float) -> void:
	var along := up.orthogonal() * face
	pos += along * 58.0 * dt
	if grid.solid_px(pos.x + along.x * 12 + up.x * 6, pos.y + along.y * 12 + up.y * 6):
		up = -along
		pos = _snap(pos + along * 12.0)
	elif not grid.solid_px(pos.x - up.x * 5, pos.y - up.y * 5):
		var old := up
		pos = pos - old * 2.0
		up = along
		pos = _snap(pos - old * 6.0)


## Put a crawler exactly on the tile edge it clings to.
func _snap(p: Vector2) -> Vector2:
	if up.x != 0.0:
		p.x = roundf(p.x / Grid.T) * Grid.T
	else:
		p.y = roundf(p.y / Grid.T) * Grid.T
	return p


func _hoplite(dt: float, to: Vector2) -> void:
	var vx := 0.0
	match state:
		"idle":
			vx = face * 45.0
			if grid.hit_x == face or ledge_ahead():
				face = -face
				vx = 0.0
			if absf(to.x) < 400 and absf(to.y) < 90 and grid.sees(middle(), middle() + to):
				go("hunt")
		"hunt":
			face = 1 if to.x > 0 else -1
			vx = face * 105.0
			if ledge_ahead():
				vx = 0.0
			if absf(to.x) < 135 and absf(to.y) < 80 and st > 0.35:
				go("ready")
				Sfx.play("ready", 0.45)
			elif absf(to.x) > 560 or absf(to.y) > 200:
				go("idle")
		"ready":
			if st > 0.45:
				go("lunge")
				Sfx.play("lunge", 0.6)
		"lunge":
			vx = face * 420.0 * (1.0 - st / 0.24)
			if ledge_ahead():
				vx = 0.0
			var tip := Rect2(pos.x if face > 0 else pos.x - 86, pos.y - 44, 86, 16)
			if tip.intersects(main.player.hurtbox()):
				main.player.hurt(1, pos.x)
			if st > 0.24:
				go("open")
		"open":
			if st > 0.85:
				go("hunt")
	fall(dt, vx)


## A paper lantern that drifts over you and drops embers.
func _lantern(dt: float, to: Vector2) -> void:
	var want := home + Vector2(sin(t * 0.6) * 60, sin(t * 1.4) * 12)
	if absf(to.x) < 380 and to.y > 0 and to.y < 420:
		want.x = clampf(pos.x + to.x, home.x - 300, home.x + 300)
		if absf(to.x) < 46 and st > 1.5:
			go("idle")
			main.shoot(pos + Vector2(0, 24), Vector2(vel.x * 0.4, 60), 700.0, "ember")
			Sfx.play("ember", 0.5)
	vel = vel.lerp(((want - pos) * 1.6).limit_length(165.0), dt * 2.4)
	var p := grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove * 0.7, 0)) * dt, false)
	pos = p - Vector2(0, tall * 0.5)


## A jiangshi: stiff arms, a paper charm on the brow, and only hops.
func _hopper(dt: float, to: Vector2) -> void:
	var near := absf(to.x) < 460 and absf(to.y) < 190
	var ground := grid.on_ground(pos, hw) and vel.y >= 0.0
	if ground:
		if state == "air":
			go("land")
			Sfx.play("land", 0.5, 0.8)
			main.fx.dust(pos, 4, main.pal.rim)
		elif st > (0.42 if near else 1.1):
			if near: face = 1 if to.x > 0 else -1
			elif ledge_ahead() or grid.hit_x == face: face = -face
			if not ledge_ahead() or near:
				vel.y = -560.0 if near else -300.0
				go("air")
	fall(dt, face * (215.0 if near else 90.0) if state == "air" else 0.0)
	if grid.hit_x == face and state == "air" and not near:
		face = -face


## A court runner with a long stave.
func _runner(dt: float, to: Vector2) -> void:
	var vx := 0.0
	match state:
		"idle":
			vx = face * 55.0
			if grid.hit_x == face or ledge_ahead():
				face = -face
				vx = 0.0
			if absf(to.x) < 430 and absf(to.y) < 100 and grid.sees(middle(), middle() + to):
				go("hunt")
				Sfx.play("ker", 0.4, 0.6)
		"hunt":
			face = 1 if to.x > 0 else -1
			vx = face * 215.0
			if ledge_ahead(): vx = 0.0
			if absf(to.x) < 105 and absf(to.y) < 100: go("ready")
			elif absf(to.x) > 640 or absf(to.y) > 240: go("idle")
		"ready":
			if st > 0.42:
				go("smash")
				Sfx.play("lunge", 0.7, 0.8)
		"smash":
			if st < 0.13 and Rect2(pos.x if face > 0 else pos.x - 104, pos.y - 70, 104, 70).intersects(main.player.hurtbox()):
				main.player.hurt(1, pos.x)
			if st > 0.7: go("hunt")
	fall(dt, vx)


## A blot with opinions. Big ones split in two.
func _inkling(dt: float, to: Vector2) -> void:
	var small := kind == "droplet"
	if grid.on_ground(pos, hw) and vel.y >= 0.0:
		if state == "air":
			go("rest")
		elif st > (0.35 if small else 0.75):
			if absf(to.x) < 420 and absf(to.y) < 200: face = 1 if to.x > 0 else -1
			elif ledge_ahead() or grid.hit_x == face: face = -face
			vel.y = -430.0 if small else -520.0
			go("air")
	fall(dt, face * (170.0 if small else 135.0) if state == "air" else 0.0)


## A torn scrap of papyrus, fluttering after you.
func _page(dt: float, to: Vector2) -> void:
	var want := (home - pos) * 0.8 + Vector2(cos(t * 1.3) * 60, sin(t * 2.6) * 50)
	if awake or (to.length() < 380 and grid.sees(pos, pos + to)):
		awake = true
		want = to.normalized() * 150.0 + Vector2(cos(t * 2.2 + home.x), sin(t * 3.1 + home.x)) * 130.0
	vel = vel.lerp(want, dt * 2.2)
	face = 1 if vel.x > 0 else -1
	pos = grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove, 0)) * dt, false) - Vector2(0, tall * 0.5)


## A pen that hangs over you, then drops point first and sticks.
func _quill(dt: float, to: Vector2) -> void:
	match state:
		"idle":
			var want := home + Vector2(sin(t) * 40, sin(t * 2.1) * 10)
			if absf(to.x) < 400 and to.y > 40 and to.y < 420:
				want.x = pos.x + to.x
				if absf(to.x) < 24 and st > 0.9:
					go("ready")
					Sfx.play("ready", 0.4, 1.4)
			vel = vel.lerp(((want - pos) * 3.0).limit_length(230.0), dt * 4.0)
		"ready":
			vel = Vector2(0, -50)
			if st > 0.38: go("drop")
		"drop":
			vel = Vector2(0, 980)
			if grid.hit_y == 1 or st > 0.8:
				go("stuck")
				Sfx.play("clink", 0.6, 0.7)
				main.fx.dust(pos + Vector2(0, 20), 4, main.pal.rim)
		"stuck":
			vel = Vector2.ZERO
			if st > 1.3: go("idle")
	pos = grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove * 0.4, 0)) * dt, state == "drop") - Vector2(0, tall * 0.5)


## A hummingbird. Fallen warriors come back as these, and still like a straight charge.
func _hummer(dt: float, to: Vector2) -> void:
	match state:
		"idle":
			vel = vel.lerp((home + Vector2(sin(t * 1.1) * 60, cos(t * 1.7) * 22) - pos) * 2.5, dt * 4.0)
			if to.length() < 430 and grid.sees(pos, pos + to): go("line")
		"line":       # get level with you, off to one side
			var want := Vector2(-signf(to.x) * 210.0, 0) + to
			vel = vel.lerp((want * 3.0).limit_length(300.0), dt * 6.0)
			if st > 0.7 and absf(to.y) < 26.0 or st > 1.8:
				go("ready")
				Sfx.play("ready", 0.4, 1.7)
		"ready":
			vel = Vector2(-signf(to.x) * 60.0, 0)
			if st > 0.36:
				go("dart")
				vel = Vector2(signf(to.x) * 760.0, clampf(to.y * 1.2, -120, 120))
				Sfx.play("lunge", 0.5, 1.5)
		"dart":
			if st > 0.62 or grid.hit_x != 0: go("rest")
		"rest":
			vel = vel.lerp(Vector2(0, -50), dt * 5.0)
			if st > 1.0: go("line" if to.length() < 560 else "idle")
	face = (1 if to.x > 0 else -1) if state in ["line", "ready"] else (1 if vel.x > 0 else -1)
	pos = grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove, 0)) * dt, false) - Vector2(0, tall * 0.5)


## A butterfly with obsidian edges to its wings. It lets petals fall toward you.
func _monarch(dt: float, to: Vector2) -> void:
	vel = vel.lerp((home + Vector2(sin(t * 0.7) * 130, sin(t * 1.4) * 55) - pos) * 1.6, dt * 3.0)
	face = 1 if vel.x > 0 else -1
	if st > 2.3 and to.length() < 520 and grid.sees(pos, pos + to):
		st = 0.0
		for k: int in [-1, 1]:
			main.shoot(pos, to.normalized().rotated(k * 0.2) * 230.0, 0.0, "petal")
		Sfx.play("spit", 0.4, 1.5)
	pos = grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove, 0)) * dt, false) - Vector2(0, tall * 0.5)


## Someone who drank. It sinks into the floor and comes up behind you.
func _nameless(dt: float, to: Vector2) -> void:
	var vx := 0.0
	touch = 0 if state in ["sink", "under", "rise"] else 1
	match state:
		"idle":
			vx = face * 42.0
			if ledge_ahead() or grid.hit_x == face: face = -face; vx = 0.0
			if to.length() < 380 and absf(to.y) < 110 and st > 0.9: go("sink")
		"sink":
			if st > 0.4: go("under")
		"under":
			# Swim along the floor to just past the player
			var aim := to.x + signf(to.x) * 70.0
			face = 1 if aim > 0 else -1
			vx = face * 330.0
			if ledge_ahead() or grid.hit_x == face or absf(aim) < 14.0 or st > 1.3: vx = 0.0; go("rise")
		"rise":
			face = 1 if to.x > 0 else -1
			if st > 0.45: go("grab"); Sfx.play("lunge", 0.5, 0.8)
		"grab":
			vx = face * 260.0 * maxf(0.0, 1.0 - st / 0.25)
			if ledge_ahead(): vx = 0.0
			if st < 0.2 and Rect2(pos.x if face > 0 else pos.x - 62, pos.y - 46, 62, 30).intersects(main.player.hurtbox()):
				main.player.hurt(1, pos.x)
			if st > 1.1: go("idle")
	fall(dt, vx)


## The dead of Kurnugi, dressed in feathers. They leap, hang in the air, come
## down on you, and then stop to eat the dust.
func _plumed(dt: float, to: Vector2) -> void:
	var vx := 0.0
	match state:
		"idle":
			vx = face * 46.0
			if ledge_ahead() or grid.hit_x == face: face = -face; vx = 0.0
			if absf(to.x) < 360 and absf(to.y) < 150 and st > 0.5: go("crouch")
		"crouch":
			face = 1 if to.x > 0 else -1
			if st > 0.42:
				vel.y = -780.0
				go("rise")
				Sfx.play("ker", 0.5, 0.6)
		"rise":
			vx = face * 120.0
			if vel.y >= 0.0: go("hang")
		"hang":       # wings out, drifting over you
			vx = clampf(to.x * 3.0, -190.0, 190.0)
			vel.y = minf(vel.y, 30.0)
			if absf(to.x) > 20: face = 1 if to.x > 0 else -1
			if absf(to.x) < 16 or st > 0.8: go("drop")
		"drop":
			if st > 0.22: vel.y = 760.0
			else: vel.y = minf(vel.y, 0.0)
			if st > 0.22 and grid.on_ground(pos, hw):
				go("eat")
				Sfx.play("land", 0.6, 0.7)
				main.fx.dust(pos, 9, main.pal.rim)
		"eat":
			if st > 1.3: go("idle")
	fall(dt, vx)


## A lost word. It goes through walls, slowly, looking for somebody to belong to.
func _wisp(dt: float, to: Vector2) -> void:
	var want := (home - pos) * 0.8 + Vector2(cos(t) * 40, sin(t * 1.7) * 30)
	if to.length() < 420: want = to.normalized() * (105.0 + 35.0 * sin(t * 3.0))
	vel = vel.lerp(want, dt * 1.8)
	face = 1 if vel.x > 0 else -1
	pos += (vel + Vector2(shove, 0)) * dt


## A sea bird. They keep the island clean, and you are not clean.
func _gull(dt: float, to: Vector2) -> void:
	match state:
		"idle":
			vel = vel.lerp(Vector2(face * 150.0, (home.y + sin(t * 1.6) * 24 - pos.y) * 3.0), dt * 3.0)
			if absf(pos.x - home.x) > 230 and signf(pos.x - home.x) == face or grid.hit_x == face: face = -face
			if absf(to.x) < 330 and to.y > 30 and to.y < 420 and st > 1.2 and grid.sees(pos, pos + to):
				face = 1 if to.x > 0 else -1
				go("ready")
				Sfx.play("ker", 0.4, 1.5)
		"ready":
			vel = vel.lerp(Vector2(-face * 40.0, -110), dt * 6.0)
			if st > 0.42:
				go("dive")
				vel = to.normalized() * 560.0
		"dive":       # down, then curving up and away
			vel.y -= 640.0 * dt
			if st > 1.1 or (grid.hit_y != 0 and st > 0.1): go("back")
		"back":
			vel = vel.lerp((home - pos).limit_length(200.0), dt * 3.0)
			if st > 1.2: go("idle")
	if state == "dive": face = 1 if vel.x > 0 else -1
	pos = grid.move_box(pos + Vector2(0, tall * 0.5), hw, tall, (vel + Vector2(shove, 0)) * dt, false) - Vector2(0, tall * 0.5)


## A knot of wind that spins up, charges, and tires.
func _whirl(dt: float, to: Vector2) -> void:
	var vx := face * 50.0
	match state:
		"idle":
			if absf(to.x) < 380 and absf(to.y) < 110 and st > 0.8:
				face = 1 if to.x > 0 else -1
				go("ready")
				Sfx.play("dash", 0.4, 0.7)
		"ready":
			vx = 0.0
			if st > 0.5: go("rush")
		"rush":
			vx = face * 390.0
			if st > 1.0 or grid.hit_x == face: go("idle")
	if ledge_ahead():
		vx = 0.0
		if state == "idle": face = -face
	elif grid.hit_x == face and state == "idle": face = -face
	fall(dt, vx)


## A marble athlete, still throwing. The discus comes back to him too.
func _thrower(dt: float, to: Vector2) -> void:
	fall(dt, 0.0)
	match state:
		"idle":
			if absf(to.x) < 560 and absf(to.y) < 150 and st > 1.0:
				face = 1 if to.x > 0 else -1
				go("ready")
				Sfx.play("ready", 0.5, 0.8)
		"ready":
			if st > 0.6:
				go("thrown")
				main.shoot(pos + Vector2(face * 26, -40), Vector2(face * 520.0, clampf(to.y * 0.5, -90, 90)), 0.0, "stone")
				Sfx.play("throw", 0.7, 0.7)
		"thrown":
			if st > 1.3: go("idle")


## A marigold as big as a shield. Shut, nothing hurts it; open, it throws petals.
func _cempa(dt: float, to: Vector2) -> void:
	shove = 0.0
	fall(dt, 0.0)
	match state:
		"idle":
			if st > 1.3 and to.length() < 560:
				go("open")
				Sfx.play("ready", 0.4, 0.8)
		"open":
			if st > 0.5 and not awake:
				awake = true
				for k in 5:
					main.shoot(pos + Vector2(0, -34), Vector2.from_angle(-PI * (0.12 + 0.19 * k)) * 330.0, 260.0, "petal")
				Sfx.play("spit", 0.5, 1.2)
			if st > 2.0:
				awake = false
				go("idle")


## Returns true if the blow did damage.
func hit(dmg: float, dir: Vector2) -> bool:
	if dead:
		return false
	if kind == "hoplite" and (state == "idle" or state == "hunt") and dir.x == -face and dir.y == 0.0:
		# Bronze turns the discus aside; hit it from behind, from above, or after a lunge.
		Sfx.play("clink")
		main.fx.burst(pos + Vector2(face * 18, -36), 7, 260, Color("ffe0a0"), 0, 3, 0.25)
		shove = dir.x * 120.0
		go("hunt")
		return false
	if kind == "nameless" and state == "under":
		return false
	if kind == "cempa" and state == "idle":
		Sfx.play("clink", 0.7, 0.9)
		main.fx.burst(middle(), 6, 220, Color("ffb03a"), 0, 4, 0.3)
		return false
	hp -= dmg
	flash = 1.0
	if dir.x != 0.0:
		shove = signf(dir.x) * (330.0 if not kind in ["bulb", "cempa", "thrower"] else 0.0)
	Sfx.play("hit", 0.8)
	main.fx.burst(middle(), 8, 300, blood(), 0, 5, 0.4)
	main.fx.streak(middle(), dir if dir.x != 0 else Vector2(0.3, 1).normalized(), Color("fff0d0"), 60)
	if hp <= 0.0:
		die(dir)
	return true


func blood() -> Color:
	return {"mourner": Color("aab4dd"), "ker": Color("d0b0ff"), "bulb": Color("b6e08a"), "crawler": Color("ffb870"), "hoplite": Color("9fd0c8"), "lantern": Color("ffb067"), "hopper": Color("9fd8c0"), "runner": Color("ff9a8a"), "inkling": Color("6a55b0"), "droplet": Color("6a55b0"), "page": Color("f3e3bd"), "quill": Color("e6dcff"), "hummer": Color("3fe0a8"), "monarch": Color("ff9a3a"), "cempa": Color("ffb03a"), "gull": Color("ffffff"), "nameless": Color("9fd6e8"), "wisp": Color("dff6fb"), "whirl": Color("dff1fb"), "plumed": Color("d8a878"), "thrower": Color("e8e4dc")}.get(kind, Color("aab4dd"))


func die(_dir: Vector2) -> void:
	dead = true
	Sfx.play("die", 0.7)
	main.fx.burst(middle(), 20, 360, blood(), 0, 7, 0.6, 300)
	main.fx.ring(middle(), 60, blood())
	main.drop_obols(middle(), worth)
	if kind == "inkling":
		for k: int in [-1, 1]:
			var d: Foe = main._foe("droplet", pos + Vector2(k * 10, 0))
			d.vel.y = -380.0
			d.face = k
			d.state = "air"
	main.foe_died(self)


# ---- Drawing -----------------------------------------------------------------

func body(c: Color) -> Color:
	return c.lerp(Color.WHITE, clampf(flash, 0, 1) * 0.85)


func _draw() -> void:
	if Art.foe(self, "foes", Art.FOE_BOX, state):
		return
	match kind:
		"mourner": _draw_mourner()
		"ker": _draw_ker()
		"bulb": _draw_bulb()
		"crawler": _draw_crawler()
		"hoplite": _draw_hoplite()
		"lantern": _draw_lantern()
		"hopper": _draw_hopper()
		"runner": _draw_runner()
		"inkling": _draw_inkling(1.0)
		"droplet": _draw_inkling(0.55)
		"page": _draw_page()
		"quill": _draw_quill()
		"hummer": _draw_hummer()
		"monarch": _draw_monarch()
		"cempa": _draw_cempa()
		"gull": _draw_gull()
		"nameless": _draw_nameless()
		"wisp": _draw_wisp()
		"whirl": _draw_whirl()
		"thrower": _draw_thrower()
		"plumed": _draw_plumed()


func _draw_mourner() -> void:
	# A shade under a veil, with no face left
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var w := sin(t * 5.0)
	var c := body(Color("59648f"))
	var pts := PackedVector2Array([Vector2(-7, -44), Vector2(3, -50 + w * 0.6), Vector2(13, -43), Vector2(15, -26), Vector2(18 + w * 2, -4), Vector2(10 + w * 2, 0), Vector2(4 + w * 2, -5), Vector2(-4 + w, 0), Vector2(-11 + w, -4), Vector2(-19 + w * 2, 0), Vector2(-14, -24)])
	Ink.blob(self, Ink.smooth(pts, 2), c, LINE, 2.4)
	Ink.blob(self, Ink.oval(Vector2(8, -37), 6.4, 8, 0.0, 14), LINE)
	draw_circle(Vector2(9, -38), 1.8 + 0.4 * w, body(Color("dfe6ff")), true, -1.0, true)
	draw_line(Vector2(-4, -26), Vector2(-9 + w, -6), c.darkened(0.3), 1.6, true)
	draw_line(Vector2(4, -22), Vector2(3 + w, -7), c.darkened(0.3), 1.6, true)
	Ink.limb(self, Vector2(6, -25), Vector2(19, -21 + w * 2), 4, 2.4, c.lightened(0.08), LINE)
	draw_set_transform(Vector2.ZERO)


func _draw_ker() -> void:
	draw_set_transform(Vector2.ZERO, clampf(vel.x / 1400.0, -0.4, 0.4), Vector2(face, 1))
	var beat := sin(t * (26.0 if state == "ready" else 15.0))
	var c := body(Color("4a2f6e"))
	for k: int in [-1, 1]:
		var a := -0.5 + beat * 0.55
		var tip := Vector2(k * 30, -14 + 26 * a)
		var pts := PackedVector2Array([Vector2(k * 3, -5), tip + Vector2(0, -8), tip + Vector2(k * 7, 3), Vector2(k * 19, 9 + 8 * a), Vector2(k * 13, 16), Vector2(k * 3, 6)])
		Ink.blob(self, Ink.smooth(pts, 1), c, LINE, 2.0)
		draw_circle(tip * 0.72 + Vector2(0, 3), 3.6, body(Color("d0a5ff")), true, -1.0, true)
	Ink.blob(self, Ink.oval(Vector2(0, 0), 8, 13, 0.0, 16), c.lightened(0.12), LINE, 2.0)
	for k: float in [-1.0, 5.0]:
		draw_circle(Vector2(k + 1, -6), 2.4, body(Color("ffcf6b") if state != "idle" else Color("e8dcff")), true, -1.0, true)
	draw_polyline(PackedVector2Array([Vector2(-1, -12), Vector2(-4, -19), Vector2(-10, -22)]), LINE, 1.8, true)
	draw_polyline(PackedVector2Array([Vector2(4, -12), Vector2(8, -19), Vector2(14, -20)]), LINE, 1.8, true)
	draw_set_transform(Vector2.ZERO)


func _draw_bulb() -> void:
	var sw := sin(t * 2.0) * 1.5
	var puff := 0.0
	if state == "spit":
		puff = clampf(st / 0.55, 0, 1)
	var c := body(Color("4f7a5a"))
	for k: int in [-2, -1, 1, 2]:
		Ink.blob(self, PackedVector2Array([Vector2(k * 3, 0), Vector2(k * 13, -16 - 5 * absf(k)), Vector2(k * 7, 0)]), c.darkened(0.25), LINE)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-15 - 4 * puff, -6), Vector2(-15 - 6 * puff, -24), Vector2(-5 + sw, -40 + 6 * puff), Vector2(5 + sw, -40 + 6 * puff), Vector2(15 + 6 * puff, -24), Vector2(15 + 4 * puff, -6), Vector2(0, 0)]), 2), c, LINE, 2.4)
	for k: int in [-1, 0, 1]:
		draw_line(Vector2(k * 9, -7), Vector2(k * 4 + sw, -36), c.darkened(0.28), 1.6, true)
	Ink.blob(self, Ink.oval(Vector2(sw, -39 + 6 * puff), 7 + 3 * puff, 3.5, 0.0, 14), LINE)
	draw_circle(Vector2(sw, -39 + 6 * puff), 2.0 + 3 * puff, body(Color("e9ffb0")), true, -1.0, true)


func _draw_crawler() -> void:
	draw_set_transform(Vector2.ZERO, up.angle() + PI / 2, Vector2(face, 1))
	var c := body(Color("7a4630"))
	for k in 3:
		var s := sin(t * 14.0 + k * 2.0) * 3.0
		draw_polyline(PackedVector2Array([Vector2(-8 + k * 8, -7), Vector2(-11 + k * 9 + s, -5), Vector2(-12 + k * 10 + s, 0)]), LINE, 2.4, true)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-16, -4), Vector2(-13, -16), Vector2(0, -23), Vector2(12, -16), Vector2(15, -4)]), 2), c, LINE, 2.4)
	draw_arc(Vector2(-1, -5), 11, PI * 1.12, PI * 1.85, 12, body(Color("ffbe78")), 1.8, true)
	draw_line(Vector2(-1, -20), Vector2(-2, -5), LINE, 1.6, true)
	draw_circle(Vector2(14, -8), 5, LINE, true, -1.0, true)
	draw_circle(Vector2(15.5, -9), 1.8, body(Color("ffd98a")), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_hoplite() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var c := body(Color("4b6b70"))
	var bronze := body(Color("b08040"))
	var w := sin(t * 7.0) if absf(vel.x) + 1.0 > 0.0 and state != "ready" else 0.0
	var back := 0.0
	var spear := Vector2(4, -34)
	var tip := 62.0
	if state == "ready":
		back = -8.0 * clampf(st / 0.3, 0, 1)
		spear.x += back * 2
	elif state == "lunge":
		back = 8.0
		spear.x += 22
	for k: int in [-1, 1]:
		Ink.limb(self, Vector2(k * 3 + back * 0.4, -24), Vector2(k * 7 + w * 4 * k, 0), 5, 3.4, c.darkened(0.2), LINE)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-10 + back, -47), Vector2(9 + back, -47), Vector2(12, -24), Vector2(13, -15), Vector2(-13, -15), Vector2(-11, -24)]), 1), c, LINE, 2.2)
	# Helmet with a crest
	var hc := Vector2(1 + back * 1.2, -57)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-16, 2), hc + Vector2(-14, -12), hc + Vector2(-2, -20), hc + Vector2(10, -16), hc + Vector2(6, -11), hc + Vector2(-8, -7)]), 1), body(Color("8a3550")), LINE)
	Ink.blob(self, Ink.smooth(PackedVector2Array([hc + Vector2(-10, 9), hc + Vector2(-11, -6), hc + Vector2(0, -12), hc + Vector2(11, -6), hc + Vector2(11, 9), hc + Vector2(5, 10), hc + Vector2(4, 2), hc + Vector2(1, 10)]), 1), bronze, LINE)
	draw_circle(hc + Vector2(6, -1), 2.2, body(Color("c8fff0")), true, -1.0, true)
	# Spear, then shield
	draw_line(spear + Vector2(-26, 0), spear + Vector2(tip, 0), LINE, 5.0, true)
	draw_line(spear + Vector2(-26, 0), spear + Vector2(tip, 0), body(Color("6b5440")), 2.8, true)
	Ink.blob(self, PackedVector2Array([spear + Vector2(tip, -5), spear + Vector2(tip + 17, 0), spear + Vector2(tip, 5)]), body(Color("d8e4e8")), LINE)
	if state == "open" or state == "lunge":
		Ink.blob(self, Ink.oval(Vector2(-13, -30), 6, 17, 0.15, 20), bronze, LINE, 2.4)
	else:
		Ink.blob(self, Ink.oval(Vector2(15 + back, -32), 8, 18, 0.0, 22), bronze, LINE, 2.4)
		draw_arc(Vector2(15 + back, -32), 5, 0, TAU, 16, bronze.darkened(0.35), 1.8, true)
	draw_set_transform(Vector2.ZERO)


func _draw_lantern() -> void:
	draw_set_transform(Vector2.ZERO, clampf(vel.x / 700.0, -0.3, 0.3))
	draw_circle(Vector2.ZERO, 62, Color(1.0, 0.6, 0.3, 0.07 + 0.02 * sin(t * 7)), true, -1.0, true)
	var c := body(Color("e8553f"))
	Ink.blob(self, Ink.oval(Vector2.ZERO, 19, 21, 0.0, 22), c, LINE, 2.4)
	for k: float in [-0.55, 0.0, 0.55]:
		draw_line(Vector2(k * 18, -19 + absf(k) * 5), Vector2(k * 26, 0), c.darkened(0.25), 1.6, true)
		draw_line(Vector2(k * 26, 0), Vector2(k * 18, 19 - absf(k) * 5), c.darkened(0.25), 1.6, true)
	draw_rect(Rect2(-9, -25, 18, 6), body(Color("d8a24a")))
	draw_rect(Rect2(-9, 19, 18, 5), body(Color("d8a24a")))
	for k: float in [-6.0, 7.0]:
		Ink.blob(self, Ink.oval(Vector2(k, -2), 3.4, 5.0, 0.0, 12), Color("fff0b0"))
		draw_circle(Vector2(k, -1), 1.8, LINE, true, -1.0, true)
	draw_arc(Vector2(0, 5), 6, 0.2, PI - 0.2, 10, Color("fff0b0"), 2.4, true)
	for k in 3:
		draw_line(Vector2(-5 + k * 5, 24), Vector2(-5 + k * 5 + 3 * sin(t * 4 + k), 38), body(Color("ffd98a")), 2.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_hopper() -> void:
	var sq := 1.0 - (0.12 if state == "land" and st < 0.12 else 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, sq))
	var c := body(Color("2f5a62"))
	var skin := body(Color("a9c9b4"))
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-11, -46), Vector2(10, -46), Vector2(13, -22), Vector2(13, 0), Vector2(-13, 0), Vector2(-13, -22)]), 1), c, LINE, 2.4)
	draw_line(Vector2(0, -44), Vector2(1, -2), body(Color("d8a24a")), 2.4, true)
	Ink.limb(self, Vector2(-1, -42), Vector2(26, -43 + sin(t * 3)), 5, 4, c.lightened(0.07), LINE)
	draw_circle(Vector2(29, -43 + sin(t * 3)), 4, skin, true, -1.0, true)
	Ink.blob(self, Ink.oval(Vector2(2, -56), 11, 11.5, 0.0, 18), skin, LINE, 2.2)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-13, -60), Vector2(-9, -71), Vector2(2, -76), Vector2(12, -71), Vector2(16, -60)]), 1), body(Color("1f2233")), LINE, 2.0)
	draw_circle(Vector2(2, -76), 3.2, body(Color("e8553f")), true, -1.0, true)
	draw_circle(Vector2(-1, -55), 2.0, LINE, true, -1.0, true)
	var flap := sin(t * 6.0) * 2.0
	Ink.blob(self, PackedVector2Array([Vector2(3, -65), Vector2(11, -65), Vector2(12 + flap, -45), Vector2(4 + flap, -45)]), body(Color("ffe08a")), LINE, 1.4)
	draw_line(Vector2(7, -62), Vector2(8 + flap * 0.6, -48), body(Color("c23a4b")), 2.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_runner() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var c := body(Color("7a2a3a"))
	var skin := body(Color("cfa98a"))
	var w := sin(t * 16.0) if state == "hunt" else sin(t * 6.0) * 0.5
	for k: int in [-1, 1]:
		Ink.limb(self, Vector2(k * 3, -24), Vector2(k * 6 + w * 9 * k, 0), 5, 3.4, body(Color("2a2438")), LINE)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-10, -46), Vector2(10, -46), Vector2(13, -18), Vector2(-13, -18)]), 1), c, LINE, 2.2)
	draw_circle(Vector2(1, -34), 6.5, body(Color("f3e3bd")), true, -1.0, true)
	draw_line(Vector2(-11, -24), Vector2(12, -24), LINE, 3.0, true)
	Ink.blob(self, Ink.oval(Vector2(2, -54), 9.5, 10, 0.0, 16), skin, LINE, 2.0)
	Ink.blob(self, PackedVector2Array([Vector2(-14, -58), Vector2(2, -74), Vector2(18, -58)]), body(Color("2a2438")), LINE, 2.0)
	draw_line(Vector2(5, -54), Vector2(10, -53), body(Color("ffd98a")), 2.4, true)
	var a := -1.15
	if state == "ready": a = lerpf(-1.15, -2.3, clampf(st / 0.25, 0, 1))
	if state == "smash": a = lerpf(-2.3, 0.35, clampf(st / 0.1, 0, 1))
	var hand := Vector2(11, -38)
	var d := Vector2.from_angle(a)
	draw_line(hand - d * 24, hand + d * 88, LINE, 9.0, true)
	draw_line(hand - d * 24, hand + d * 88, body(Color("1f1a2a")), 6.0, true)
	draw_line(hand + d * 40, hand + d * 88, body(Color("c23a4b")), 6.0, true)
	Ink.limb(self, Vector2(2, -42), hand, 5, 4, c.lightened(0.08), LINE)
	draw_set_transform(Vector2.ZERO)


func _draw_inkling(k: float) -> void:
	var up_ := clampf(-vel.y / 900.0, -0.25, 0.3) if state == "air" else 0.06 * sin(t * 5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face * k * (1.0 - up_), k * (1.0 + up_)))
	var c := body(Color("2a1f55"))
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-21, 0), Vector2(-20, -16), Vector2(-9, -31), Vector2(2, -37), Vector2(12, -28), Vector2(21, -14), Vector2(21, 0)]), 2), c, body(Color("8f7be0")), 2.6)
	draw_arc(Vector2(-5, -18), 11, PI * 1.05, PI * 1.4, 8, Color("b9a8ff"), 2.4, true)
	for q: float in [2.0, 11.0]:
		Ink.blob(self, Ink.oval(Vector2(q, -17), 3.0, 4.6, 0.0, 12), body(Color("fff2d0")))
		draw_circle(Vector2(q + 0.8, -16), 1.6, LINE, true, -1.0, true)
	draw_line(Vector2(0, -24), Vector2(5, -22), body(Color("8f7be0")), 2.0, true)
	draw_line(Vector2(14, -23), Vector2(9, -22), body(Color("8f7be0")), 2.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_page() -> void:
	draw_set_transform(Vector2.ZERO, sin(t * 2.4) * 0.35 + vel.x / 700.0, Vector2(face, 1))
	var w := sin(t * 7.0) * 5.0
	var c := body(Color("e8d6ac"))
	Ink.blob(self, PackedVector2Array([Vector2(-15, -13 + w), Vector2(-4, -16 - w * 0.6), Vector2(14, -13 + w), Vector2(17, -4 + w), Vector2(12, 3 + w * 0.5), Vector2(16, 13 + w * 0.5), Vector2(2, 15 - w * 0.6), Vector2(-9, 11 + w), Vector2(-16, 14 + w), Vector2(-12, 2)]), c, LINE, 2.0)
	for k in 4:
		draw_line(Vector2(-9, -8 + k * 5.4 + w * 0.6), Vector2(5 + 4 * Ink.h(k, int(home.x)), -9 + k * 5.4 - w * 0.2), body(Color("6a4a5a")), 1.8, true)
	draw_circle(Vector2(8, -4 + w * 0.4), 2.2, LINE, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_quill() -> void:
	var a := 0.12 * sin(t * 3)
	if state == "ready": a = 0.1 * sin(t * 60)
	draw_set_transform(Vector2.ZERO, a)
	var c := body(Color("d8d0f0"))
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(0, 14), Vector2(-9, 0), Vector2(-12, -18), Vector2(-5, -36), Vector2(6, -44), Vector2(10, -26), Vector2(8, -6)]), 2), c, LINE, 2.2)
	for k in 4:
		draw_line(Vector2(-1, 4 - k * 10), Vector2(-9 + k, -4 - k * 10), c.darkened(0.25), 1.6, true)
	draw_line(Vector2(2, -34), Vector2(0, 16), body(Color("8a7aa8")), 2.4, true)
	Ink.blob(self, PackedVector2Array([Vector2(-4, 12), Vector2(4, 12), Vector2(0, 28)]), body(Color("c23a4b")), LINE, 1.6)
	draw_circle(Vector2(1, -14), 4.0, LINE, true, -1.0, true)
	draw_circle(Vector2(1, -14), 2.2, body(Color("ffcf6b") if state != "idle" else Color("fff2d0")), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_hummer() -> void:
	draw_set_transform(Vector2.ZERO, clampf(vel.y / 900.0, -0.4, 0.4) * face - (0.25 * face if state != "dart" else 0.0), Vector2(face, 1))
	var c := body(Color("17a37c"))
	var beat := sin(t * 60.0)
	for k: int in [-1, 1]:
		Ink.blob(self, Ink.oval(Vector2(-4, -6 - 9 * beat * k), 20, 5, -PI * 0.5 + k * 0.5 * beat - 0.3, 14), Color(0.75, 1.0, 0.92, 0.45))
	Ink.blob(self, PackedVector2Array([Vector2(-10, 2), Vector2(-30, 12), Vector2(-25, 3), Vector2(-31, 0), Vector2(-12, -5)]), c.darkened(0.25), LINE, 1.8)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-14, 2), Vector2(-4, -9), Vector2(9, -11), Vector2(16, -5), Vector2(9, 4), Vector2(-3, 9)]), 2), c, LINE, 2.2)
	Ink.blob(self, Ink.oval(Vector2(7, 0), 7, 4.4, 0.4, 12), body(Color("ff4f7a")))
	draw_line(Vector2(15, -5), Vector2(38, -4), LINE, 4.0, true)
	draw_line(Vector2(15, -5), Vector2(37, -4), body(Color("ffd23f") if state in ["ready", "dart"] else Color("d8d0b8")), 1.8, true)
	draw_circle(Vector2(10, -6), 2.6, LINE, true, -1.0, true)
	draw_circle(Vector2(10.8, -6.6), 1.2, Color.WHITE, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_monarch() -> void:
	var f := 0.35 + 0.65 * absf(sin(t * 7.0))
	draw_set_transform(Vector2.ZERO, 0.12 * sin(t * 2.0))
	for k: int in [-1, 1]:
		var up_ := PackedVector2Array([Vector2(0, -4), Vector2(k * 16 * f, -27), Vector2(k * 35 * f, -25), Vector2(k * 31 * f, -6), Vector2(0, 3)])
		var low := PackedVector2Array([Vector2(0, 1), Vector2(k * 27 * f, 1), Vector2(k * 25 * f, 17), Vector2(k * 11 * f, 20)])
		Ink.blob(self, Ink.smooth(low, 1), body(Color("e8552f")), LINE, 3.4)
		Ink.blob(self, Ink.smooth(up_, 1), body(Color("ff9a3a")), LINE, 3.8)
		draw_line(Vector2(0, -3), Vector2(k * 28 * f, -20), LINE, 1.8, true)
		draw_line(Vector2(0, -1), Vector2(k * 28 * f, -8), LINE, 1.8, true)
		draw_circle(Vector2(k * 27 * f, -20), 2.4, body(Color("fff2d0")), true, -1.0, true)
		draw_circle(Vector2(k * 17 * f, 10), 2.4, body(Color("fff2d0")), true, -1.0, true)
	Ink.blob(self, Ink.oval(Vector2.ZERO, 3.8, 13, 0.0, 14), body(Color("2a1a30")), LINE, 1.4)
	for k: int in [-1, 1]:
		draw_line(Vector2(0, -12), Vector2(k * 8, -24), LINE, 1.6, true)
		draw_circle(Vector2(k * 2.4, -9), 1.6, body(Color("ffe08a")), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_cempa() -> void:
	var o := clampf(st / 0.4, 0, 1) if state == "open" else 1.0 - clampf(st / 0.3, 0, 1)
	var green := body(Color("2f7a4a"))
	for k: int in [-1, 1]:
		Ink.blob(self, PackedVector2Array([Vector2(0, 0), Vector2(k * 30, -17), Vector2(k * 11, -2)]), green, LINE)
	draw_line(Vector2.ZERO, Vector2(0, -16), green, 9.0, true)
	var c := Vector2(0, -28)
	# Three rings of petals fold up into a bud when it shuts
	for ring in 3:
		var n := 11 - ring * 2
		for i in n:
			var k := (i / 2 + 1) * (1 if i % 2 else -1) if i > 0 else 0   # middle first, so sides overlap it
			var a := -PI * 0.5 + k * lerpf(0.13, 0.42 + 0.06 * ring, o)
			var r := lerpf(9.0, 19.0 - ring * 5.0, o)
			Ink.blob(self, Ink.oval(c + Vector2.from_angle(a) * r, lerpf(17.0, 11.0, o), 6.4, a, 12), body(Color("f07a1a").lerp(Color("ffd23f"), ring * 0.42)), LINE, 1.4)
	Ink.blob(self, Ink.smooth(PackedVector2Array([c + Vector2(-15, 0), c + Vector2(-7, -4 + 6 * o), c + Vector2(0, 2 + 3 * o), c + Vector2(7, -4 + 6 * o), c + Vector2(15, 0), c + Vector2(8, 13), c + Vector2(-8, 13)]), 1), green, LINE, 1.8)
	if o > 0.4:
		for k: int in [-1, 1]:
			draw_circle(c + Vector2(k * 6, -6), 3.2, LINE, true, -1.0, true)
			draw_circle(c + Vector2(k * 6 + 0.8, -7), 1.3, Color.WHITE, true, -1.0, true)


func _draw_gull() -> void:
	draw_set_transform(Vector2.ZERO, clampf(vel.y / 900.0, -0.6, 0.6) * face, Vector2(face, 1))
	var beat := sin(t * (4.0 if state == "idle" else 12.0)) if state != "dive" else -0.7
	var c := body(Color("f4f6fa"))
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-22, 2), Vector2(-8, -7), Vector2(10, -8), Vector2(18, -3), Vector2(8, 7), Vector2(-9, 7)]), 2), c, LINE, 2.2)
	for k: int in [-1, 1]:
		var tip := Vector2(-10 + k * 6, -30 * beat * (1.0 if k > 0 else 0.85) - 4)
		Ink.blob(self, PackedVector2Array([Vector2(6, -4), tip * 0.6 + Vector2(4, -5), tip + Vector2(-14, 0), Vector2(-9, 0)]), c.darkened(0.12 if k < 0 else 0.0), LINE, 1.8)
		draw_circle(tip + Vector2(-9, 0), 3.0, LINE, true, -1.0, true)
	Ink.blob(self, PackedVector2Array([Vector2(16, -6), Vector2(29, -2), Vector2(16, 1)]), body(Color("f2a03a")), LINE, 1.4)
	draw_circle(Vector2(12, -5), 2.0, LINE if state == "idle" else Color("d8332f"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_whirl() -> void:
	var sp := 8.0 if state == "idle" else 20.0
	for q in 7:
		var y := -5.0 - q * 9.0
		var w := 6.0 + q * 3.6
		var ox := sin(t * sp * 0.6 + q * 0.8) * 5.0
		draw_arc(Vector2(ox, y), w, t * sp + q, t * sp + q + 4.4, 14, LINE, 6.0, true)
		draw_arc(Vector2(ox, y), w, t * sp + q, t * sp + q + 4.4, 14, body(Color("e6f4ff")), 3.4, true)
	var c := Vector2(face * 4, -44)
	for k: int in [-1, 1]:
		draw_circle(c + Vector2(k * 7, 0), 4.0, LINE, true, -1.0, true)
		draw_circle(c + Vector2(k * 7 + face, -0.6), 2.0, body(Color("7fe8ff") if state == "idle" else Color("ffcf6b")), true, -1.0, true)


func _draw_thrower() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var c := body(Color("dcd8d2"))
	var turn := 0.0
	if state == "ready": turn = clampf(st / 0.4, 0, 1)
	elif state == "thrown": turn = -clampf(st / 0.1, 0, 1) * maxf(0.0, 1.0 - st)
	Ink.blob(self, PackedVector2Array([Vector2(-22, 0), Vector2(-18, -9), Vector2(18, -9), Vector2(22, 0)]), c.darkened(0.25), LINE, 2.0)
	var hip := Vector2(-3 * turn, -36)
	for k: int in [-1, 1]:
		var foot := Vector2(k * 11, -9)
		var knee := Ink.joint(hip, foot, 15, 15, -1.0)
		Ink.limb(self, hip, knee, 6.4, 5, c.darkened(0.1), LINE)
		Ink.limb(self, knee, foot, 5, 4, c.darkened(0.1), LINE)
	var ch := hip + Vector2(4 + 5 * turn, -21 + 3 * turn)
	Ink.blob(self, Ink.smooth(PackedVector2Array([ch + Vector2(-11, -6), ch + Vector2(11, -6), hip + Vector2(9, 3), hip + Vector2(-9, 3)]), 1), c, LINE, 2.2)
	Ink.blob(self, PackedVector2Array([hip + Vector2(-10, -3), hip + Vector2(10, -3), hip + Vector2(12, 12), hip + Vector2(-12, 12)]), c.darkened(0.16), LINE, 1.6)
	var a := lerpf(0.6, 3.5, maxf(0.0, turn)) if turn >= 0.0 else lerpf(0.6, -0.4, -turn)
	var hand := ch + Vector2.from_angle(a) * 27
	Ink.limb(self, ch + Vector2(0, -3), hand, 5, 4, c, LINE)
	if state != "thrown" or st > 1.0:
		Ink.blob(self, Ink.oval(hand, 11, 11, 0.0, 18), c.darkened(0.2), LINE, 2.0)
	Ink.limb(self, ch + Vector2(0, -3), ch + Vector2(16, 12), 5, 3.6, c, LINE)
	Ink.blob(self, Ink.oval(ch + Vector2(3, -17), 8.5, 10, 0.1, 16), c, LINE, 2.0)
	for k in 5:
		draw_circle(ch + Vector2(-5 + k * 3.6, -25 + absf(k - 2) * 1.6), 3.0, c.darkened(0.14), true, -1.0, true)
	draw_line(ch + Vector2(4, -17), ch + Vector2(9, -17), Color("ff9a5a") if state == "ready" else LINE, 2.4, true)
	draw_line(Vector2(-6, -52), Vector2(1, -40), LINE, 1.4, true)
	draw_set_transform(Vector2.ZERO)


func _draw_nameless() -> void:
	var h := 1.0
	if state == "sink": h = 1.0 - clampf(st / 0.4, 0, 1)
	elif state == "under": h = 0.0
	elif state == "rise": h = clampf(st / 0.35, 0, 1)
	var c := body(Color("3f7f94"))
	if h < 0.98:
		Ink.blob(self, Ink.oval(Vector2(0, -3), 30, 6 + 2 * sin(t * 14), 0.0, 20), c, Color("bfe6ee"), 2.2)
	if h < 0.05: return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face * (1.25 - 0.25 * h), h))
	var w := sin(t * 3.0) * 2.0
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-8, -48), Vector2(8, -48), Vector2(12, -24), Vector2(17 + w, 0), Vector2(6, -5), Vector2(-3, 0), Vector2(-10, -5), Vector2(-17 + w, 0), Vector2(-12, -24)]), 2), c, LINE, 2.4)
	var reach := 34.0 if state == "grab" and st < 0.3 else 16.0
	for k in 2:
		var hand := Vector2(8 + reach, -34 + k * 9 + w)
		Ink.limb(self, Vector2(3, -43 + k * 3), hand, 4.6, 3, c.lightened(0.1 * k), LINE)
		for q in 3:
			draw_line(hand, hand + Vector2(7, -4 + q * 4), c.lightened(0.2), 2.2, true)
	Ink.blob(self, Ink.oval(Vector2(3, -56), 10, 12, 0.08, 18), body(Color("cfe9ef")), LINE, 2.2)
	for k in 2:      # features half rubbed out
		draw_line(Vector2(3 + k * 7, -57), Vector2(3 + k * 7, -48 + 3 * sin(t * 2 + k)), Color("6a9db0", 0.8), 2.4, true)
	draw_set_transform(Vector2.ZERO)


func _draw_plumed() -> void:
	var eat := state == "eat"
	var open := 1.0 if state in ["hang", "drop"] else (0.55 if state == "rise" else 0.0)
	var low := 12.0 if state == "crouch" else (15.0 if eat else 0.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1))
	var c := body(Color("6a4638"))
	var clay := body(Color("c99a70"))
	for k: int in [-1, 1]:      # wings
		for q in 4:
			var a := (PI * 0.5 - k * 0.3) if open == 0.0 else lerpf(PI * 0.5 - k * 0.3, PI * 0.5 - k * (1.5 + 0.22 * q), open)
			var root := Vector2(k * 8, -42 + low)
			var l := 17.0 + 9.0 * open - q
			Ink.blob(self, Ink.oval(root + Vector2.from_angle(a) * l, l, 6.0, a, 14), c.lightened(0.05 * q), LINE, 1.8)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-10, -46 + low), Vector2(10, -46 + low), Vector2(15, -20 + low * 0.4), Vector2(11, 0), Vector2(-11, 0), Vector2(-15, -20 + low * 0.4)]), 2), c, LINE, 2.2)
	for row in 4:
		for k in 4 - row % 2:
			draw_arc(Vector2(-9 + k * 6 + 3 * (row % 2), -38 + row * 9 + low * 0.6), 4.0, 0.1, PI - 0.1, 8, c.lightened(0.28), 1.6, true)
	var h := Vector2(3, -54 + low)
	if eat: h = Vector2(15, -26 + 5.0 * absf(sin(st * 9.0)))
	Ink.blob(self, Ink.oval(h, 10, 11, 0.0, 18), clay, LINE, 2.2)
	Ink.blob(self, PackedVector2Array([h + Vector2(7, -3), h + Vector2(18, 3), h + Vector2(7, 5)]), clay.darkened(0.25), LINE, 1.6)
	draw_circle(h + Vector2(3, -2), 2.6, LINE, true, -1.0, true)
	if state in ["crouch", "hang", "drop"]: draw_circle(h + Vector2(3.4, -2.4), 1.4, Color("ffb84a"), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_wisp() -> void:
	draw_circle(Vector2.ZERO, 24 + 2 * sin(t * 5), Color(0.8, 0.95, 1.0, 0.16), true, -1.0, true)
	for k in 5:
		draw_circle(-vel * 0.03 * k + Vector2(0, 3 * sin(t * 4 + k)), 9.0 - 1.5 * k, body(Color(0.75, 0.92, 0.97, 0.9 - 0.16 * k)), true, -1.0, true)
	var f := ThemeDB.fallback_font
	var ch: String = "ΑΒΔΕΗΘΚΛΟΣΥΩ"[(int(home.x / Grid.T) + int(home.y / Grid.T)) % 12]
	draw_string(f, Vector2(-6, 7), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("16303c"))
