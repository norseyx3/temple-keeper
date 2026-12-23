class_name Player
extends Node2D
## Hyacinth: reads the keys, moves through Motion, swings and throws the discus.

const ATK_CD := 0.34
const ATK_ACTIVE := 0.11
const FOCUS_WAIT := 0.22      # a shorter press throws, a longer one heals
const HEAL_TIME := 0.85

var main: Node
var m := Motion.new()
var t := 0.0
var inv_t := 0.0
var atk_t := 0.0
var atk_cd := 0.0
var atk_buf := 0.0
var atk_dir := Vector2.RIGHT
var struck := {}              # things this swing already hit
var focus_held := 0.0
var focusing := false
var hurt_t := 0.0
var dead := false
var locked := false           # talking, resting, being shown something
var resting := false
var safe := Vector2.ZERO
var run_phase := 0.0
var land_sq := 0.0
var cloak: Array[Vector2] = []
var disc: Dictionary = {}     # the thrown discus while it is out
var auto_dir := 0             # walking in from another room
var auto_t := 0.0
var glow_node: Node2D
var step_t := 0.0
var grow_t := 0.0            # for the plant of heartbeat
var beats := 0                # for the plectrum
var blows := 0                # for the bitten peach
var ghost: Array = []         # after-images of a dash
var inp_override := -1        # tests press keys through this


func _ready() -> void:
	glow_node = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow_node.material = mat
	glow_node.draw.connect(_draw_glow)
	add_child(glow_node)
	z_index = 5


func place(p: Vector2) -> void:
	m.pos = p
	safe = p
	cloak.clear()
	for i in 6:
		cloak.append(p + Vector2(0, -46 + i * 7))
	disc = {}
	position = p


func hurtbox() -> Rect2:
	return Rect2(m.pos.x - 10, m.pos.y - 50, 20, 46)


func damage() -> float:
	var d := 7.5 if G.settings.gentle else 5.0      # gentle fights: hit harder, hurt less often
	if G.wears("bow") and G.hp <= 1:
		d *= 1.6
	if G.wears("plectrum") and beats % 4 == 3:
		d *= 2.0
	if G.wears("reed") and G.wears("fruit"):
		d *= 1.2
	return d


func reach() -> float:
	return 78.0 if G.wears("javelin") else 64.0


func _input_bits() -> int:
	if inp_override >= 0:
		return inp_override
	var b := 0
	if Input.is_action_pressed("left"): b |= Motion.L
	if Input.is_action_pressed("right"): b |= Motion.R
	if Input.is_action_pressed("up"): b |= Motion.U
	if Input.is_action_pressed("down"): b |= Motion.D
	if Input.is_action_pressed("jump"): b |= Motion.J
	if Input.is_action_just_pressed("jump"): b |= Motion.JP
	if Input.is_action_just_pressed("dash"): b |= Motion.DP
	return b


func tick(dt: float, grid: Grid) -> void:
	t += dt
	inv_t = maxf(0.0, inv_t - dt)
	if G.wears("plant") and G.hp == 1 and G.max_hp > 1 and not dead:
		grow_t += dt
		if grow_t > 12.0:
			grow_t = 0.0
			G.hp = 2
			Sfx.play("heal", 0.7, 0.8)
			main.fx.ring(m.pos + Vector2(0, -34), 60, Color("b8f0c0"))
	else:
		grow_t = 0.0
	if G.wears("votive") and not dead:
		G.add_memory(dt * 2.2)
	atk_t = maxf(0.0, atk_t - dt)
	atk_cd = maxf(0.0, atk_cd - dt)
	atk_buf = maxf(0.0, atk_buf - dt)
	hurt_t = maxf(0.0, hurt_t - dt)
	land_sq = maxf(0.0, land_sq - dt * 6.0)
	var bits := 0
	if auto_t > 0.0:
		auto_t -= dt
		bits = Motion.R if auto_dir > 0 else (Motion.L if auto_dir < 0 else 0)
	elif not locked and not dead and hurt_t <= 0.0:
		bits = _input_bits()
		_focus(dt)
		if focusing:
			bits = 0
		elif Input.is_action_just_pressed("attack"):
			atk_buf = 0.12
	else:
		focusing = false
		focus_held = 0.0
	if atk_buf > 0.0 and atk_cd <= 0.0 and m.slam_t == 0.0 and not focusing and not locked and not dead:
		_swing(bits)
	var before := m.pos
	if not dead:
		m.step(bits, grid, G.abil)
	_react(grid, before)
	_strike()
	_move_disc(dt, grid)
	if m.grounded and grid.solid_px(m.pos.x - 10, m.pos.y + 4) and grid.solid_px(m.pos.x + 10, m.pos.y + 4) \
			and not grid.box_hits_hazard(m.pos.x, m.pos.y, 60, 60) and not _on_crack(grid):
		safe = m.pos
	if not dead and grid.box_hits_hazard(m.pos.x, m.pos.y, Motion.HW, Motion.H):
		main.hazard()
	position = m.pos
	_swing_cloak(dt)
	if absf(m.vel.x) > 20 and m.grounded:
		run_phase += dt * 11.5
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.27
			Sfx.play("step", 0.25, 1.0, 0.15)
	else:
		step_t = 0.08
	if m.dash_t > 0.0 and int(t * 60) % 2 == 0:
		ghost.append([m.pos, m.face, 0.22])
	for g: Array in ghost:
		g[2] -= dt
	ghost = ghost.filter(func(g: Array) -> bool: return g[2] > 0.0)
	queue_redraw()
	glow_node.queue_redraw()


func _on_crack(grid: Grid) -> bool:
	return grid.at(floori(m.pos.x / Grid.T), floori((m.pos.y + 2) / Grid.T)) == Grid.CRACK


func _focus(dt: float) -> void:
	if Input.is_action_pressed("focus") and inp_override < 0:
		focus_held += dt
		if focus_held > FOCUS_WAIT and m.grounded and G.hp < G.max_hp and G.memory >= G.heal_cost():
			if not focusing:
				focusing = true
				Sfx.play("focus", 0.6, 1.0, 0.0)
			if focus_held > FOCUS_WAIT + _heal_time():
				focus_held = FOCUS_WAIT
				G.add_memory(-G.heal_cost())
				G.hp = mini(G.max_hp, G.hp + (2 if G.wears("skin") else 1))
				main.fx.burst(m.pos + Vector2(0, -34), 16, 190, Color("c9a4ff"), 1, 5, 0.7, -60)
				main.fx.ring(m.pos + Vector2(0, -34), 64, Color("d8b8ff"))
				Sfx.play("heal")
				if G.wears("mirror"):
					main.fx.ring(m.pos + Vector2(0, -30), 130, Color("ffb0d8"))
					main.strike(Rect2(m.pos.x - 130, m.pos.y - 130, 260, 150), damage() * 1.6, Vector2.UP, {}, true)
		elif focusing:
			focusing = false
	else:
		if focus_held > 0.0 and focus_held <= FOCUS_WAIT and not focusing:
			throw_disc()
		focus_held = 0.0
		focusing = false


func _heal_time() -> float:
	return HEAL_TIME * (0.66 if G.wears("myrtle") else 1.0)


func throw_disc() -> void:
	if not G.can_throw or not disc.is_empty() or G.memory < G.CAST_COST or atk_t > 0.0:
		return
	G.add_memory(-G.CAST_COST)
	var d := Vector2(m.face, 0)
	if Input.is_action_pressed("up"):
		d = Vector2(m.face * 0.35, -1).normalized()
	disc = {"p": m.pos + Vector2(m.face * 18, -32), "v": d * 980.0, "t": 0.0, "hit": {}, "back": false}
	m.push(-m.face * 90, 0.08)
	Sfx.play("throw")


func _move_disc(dt: float, grid: Grid) -> void:
	if disc.is_empty():
		return
	disc.t += dt
	var home := m.pos + Vector2(0, -32)
	if not disc.back:
		disc.v *= 1.0 - 2.2 * dt
		var far := 0.6 if G.flag("power:debt") else 0.42
		if disc.t > far or grid.solid_px(disc.p.x, disc.p.y):
			if disc.t < far:
				Sfx.play("clink", 0.6)
				main.fx.burst(disc.p, 6, 220, Color("ffd98a"), 0, 3, 0.3)
			disc.back = true
			disc.hit = {}
	else:
		var to: Vector2 = home - disc.p
		disc.v = to.normalized() * minf(1250.0, 500.0 + disc.t * 900.0)
		if to.length() < 30.0:
			disc = {}
			Sfx.play("catch", 0.5)
			return
	disc.p += disc.v * dt
	var r := Rect2(disc.p - Vector2(20, 20), Vector2(40, 40))
	main.strike(r, damage() * (2.6 if G.wears("reed") else 2.0) * (1.35 if G.flag("power:debt") else 1.0), (disc.v as Vector2).normalized(), disc.hit, true)


func _swing(bits: int) -> void:
	atk_buf = 0.0
	atk_cd = ATK_CD * (0.78 if G.wears("anklet") else 1.0)
	atk_t = ATK_ACTIVE
	struck = {}
	if bits & Motion.U:
		atk_dir = Vector2.UP
	elif (bits & Motion.D) and not m.grounded:
		atk_dir = Vector2.DOWN
	else:
		if bits & Motion.L: m.face = -1
		if bits & Motion.R: m.face = 1
		if m.wall != 0: m.face = -m.wall
		atk_dir = Vector2(m.face, 0)
	Sfx.play("swing", 0.6, 1.0, 0.12)
	main.fx.slash(m.pos + Vector2(0, -32) + atk_dir * 8, atk_dir, reach() + 6, Color("ffe2a0"))


func swing_box() -> Rect2:
	var c := m.pos + Vector2(0, -30)
	var r := reach()
	if atk_dir == Vector2.UP:
		return Rect2(c.x - 32, c.y - r - 12, 64, r + 8)
	if atk_dir == Vector2.DOWN:
		return Rect2(c.x - 32, c.y + 4, 64, r + 12)
	return Rect2(c.x if atk_dir.x > 0 else c.x - r - 8, c.y - 30, r + 8, 56)


func _strike() -> void:
	if atk_t <= 0.0:
		return
	var got: int = main.strike(swing_box(), damage(), atk_dir, struck, false)
	if got & 1:      # hit something that lives
		blows += 1
		beats += 1
		if G.wears("peach") and blows >= 14:
			blows = 0
			if G.hp < G.max_hp:
				G.hp += 1
				Sfx.play("heal", 0.7)
				main.fx.burst(m.pos + Vector2(0, -34), 12, 180, Color("ffb0a0"), 1, 5, 0.7, -60)
		G.add_memory(11.0 * (1.35 if G.wears("shell") else 1.0))
	if got:
		if atk_dir == Vector2.DOWN:
			m.bounce(1080.0 if main.on_drum else 640.0)
			main.on_drum = false
			atk_t = 0.0
			main.fx.ring(m.pos, 34, Color("ffe2a0"))
		elif atk_dir.x != 0.0 and not G.wears("root"):
			m.push(-atk_dir.x * 210.0, 0.07)


func _react(_grid: Grid, _before: Vector2) -> void:
	var e := m.events
	if e == 0:
		return
	var fx: Fx = main.fx
	var foot := m.pos
	var dustc: Color = main.pal.rim
	if e & Motion.E_JUMP:
		Sfx.play("jump", 0.4)
		fx.dust(foot, 5, dustc)
	if e & Motion.E_WALLJUMP:
		Sfx.play("jump", 0.45, 1.12)
		fx.dust(foot + Vector2(-m.face * 12, -20), 6, dustc)
	if e & Motion.E_DOUBLE:
		Sfx.play("double", 0.6)
		fx.ring(foot, 40, Color("ffc0d0"))
		fx.burst(foot, 10, 150, Color("ffd9e2"), 1, 4, 0.5, 200)
	if e & Motion.E_LAND:
		Sfx.play("land", 0.45)
		land_sq = 1.0
		fx.dust(foot, 6, dustc)
	if e & Motion.E_DASH:
		Sfx.play("dash", 0.6)
		fx.streak(foot + Vector2(0, -30), Vector2(-m.face, 0), Color("cfe9ff"), 60)
		if G.wears("feather"):
			inv_t = maxf(inv_t, Motion.DASH_T)
	if e & Motion.E_SLAM:
		Sfx.play("slam_up", 0.6)
	if e & Motion.E_SLAM_LAND or not m.broke.is_empty():
		Sfx.play("slam")
		main.shake(9.0)
		fx.ring(foot, 120, Color("ffcf8a"))
		fx.dust(foot, 16, dustc)
		inv_t = maxf(inv_t, 0.25)
		main.strike(Rect2(foot.x - 110, foot.y - 60, 220, 74), damage() * 2.0, Vector2.DOWN, {}, true)
	if not m.broke.is_empty():
		main.floor_broke(m.broke)


func hurt(dmg: int, from_x: float) -> void:
	if inv_t > 0.0 or dead or locked or auto_t > 0.0:
		return
	main.hurt_player(dmg)
	m.push((1.0 if m.pos.x > from_x else -1.0) * 380.0, 0.16)
	m.vel.y = -330.0
	m.dash_t = 0.0
	m.slam_t = 0.0
	hurt_t = 0.16


# ---- Drawing -----------------------------------------------------------------

func _swing_cloak(dt: float) -> void:
	if cloak.size() < 6:
		return
	cloak[0] = m.pos + Vector2(-m.face * 5, -46)
	for i in range(1, 6):
		var p := cloak[i]
		var want := cloak[i - 1] + Vector2(-m.face * 2.0, 6.5)
		want.x += sin(t * 3.0 + i * 0.8) * 0.8 * i
		p = p.lerp(want, minf(1.0, dt * (21.0 - i * 1.7)))
		var d := p - cloak[i - 1]
		if d.length() > 9.5:
			p = cloak[i - 1] + d.normalized() * 9.5
		cloak[i] = p


## The pose he's in, by the name its picture has.
func pose() -> String:
	if resting: return "rest"
	if hurt_t > 0.0: return "hurt"
	if m.dash_t > 0.0: return "dash"
	if m.slam_t != 0.0: return "slam"
	if atk_cd / ATK_CD > 0.45: return "attack_up" if atk_dir.y < 0 else ("attack_down" if atk_dir.y > 0 else "attack")
	if focusing: return "heal"
	if m.wall != 0 and not m.grounded: return "cling"
	if not m.grounded: return "jump" if m.vel.y < 0 else "fall"
	return "run" if absf(m.vel.x) > Motion.RUN * 0.1 or auto_t > 0.0 else "idle"


func _draw_from_file() -> bool:
	var p := pose()
	var tex := Art.hero(p, not disc.is_empty())
	if tex == null:
		return false
	var n := Art.frames(tex, Art.HERO_BOX)
	var i := int(t * Art.FPS)
	if p == "run": i = int(run_phase / TAU * n)                      # one strip = two steps
	elif p.begins_with("attack"): i = mini(n - 1, int((1.0 - atk_cd / ATK_CD) / 0.55 * n))
	Art.put(self, tex, Art.HERO_BOX, Vector2.ZERO, i, float(m.face))
	if not disc.is_empty():
		Figure.discus(self, disc.p - m.pos, 15.0, t * 26.0, 0.75)
	return true


func _draw() -> void:
	for g: Array in ghost:
		var gp: Vector2 = g[0] - m.pos
		Ink.blob(self, Ink.oval(gp + Vector2(0, -32), 15, 31, 0.12 * g[1], 16), Color(0.62, 0.5, 1.0, g[2] * 1.6))
	if inv_t > 0.0 and not dead and hurt_t <= 0.0 and m.dash_t <= 0.0 and int(t * 18) % 2 == 0:
		self_modulate = Color(1, 1, 1, 0.45)
	else:
		self_modulate = Color.WHITE
	if dead:
		return
	if _draw_from_file():
		return
	var who: Dictionary = Figure.CAST["hyacinth"]
	var skin := Figure.col(who, "skin")
	var robe := Figure.col(who, "robe")
	var trim := Figure.col(who, "trim")
	var f := float(m.face)
	var line := Figure.LINE
	var air := not m.grounded
	var speed := absf(m.vel.x) / Motion.RUN if auto_t <= 0.0 else 1.0
	var running := speed > 0.1 and m.grounded
	var dashing := m.dash_t > 0.0
	var lean := 0.0
	if running: lean = 0.13
	if dashing: lean = 0.95
	if m.slam_t < 0.0: lean = 0.0
	if hurt_t > 0.0: lean = -0.35
	var bob := absf(sin(run_phase)) * 2.6 if running else sin(t * 2.0) * 0.8
	if resting: bob = -11.0 + sin(t * 1.5) * 0.6
	var sq := Vector2(1.0 + 0.14 * land_sq, 1.0 - 0.16 * land_sq)
	if air and m.slam_t == 0.0:
		var st := clampf(absf(m.vel.y) / 2600.0, 0.0, 0.16)
		sq = Vector2(1.0 - st * 0.6, 1.0 + st)
	# Cloak, behind
	draw_set_transform(Vector2.ZERO)
	if cloak.size() == 6:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 6:
			var p := cloak[i] - m.pos
			var along := (cloak[mini(i + 1, 5)] - cloak[maxi(i - 1, 0)]).normalized()
			var n := along.orthogonal() * (4.5 + i * 2.0)
			left.append(p + n)
			right.append(p - n)
		right.reverse()
		left.append(cloak[5] - m.pos + (cloak[5] - cloak[4]) * 0.5)
		left.append_array(right)
		var cc := Figure.col(who, "cloak")
		Ink.blob(self, left, cc, line, 2.0)
	draw_set_transform(Vector2(0, 0), 0.0, Vector2(f * sq.x, sq.y))
	var hip := Vector2(0, -23 + bob * 0.5)
	var neck := hip + Vector2(sin(lean) * 25, -cos(lean) * 25)
	# Legs
	var feet: Array[Vector2] = [Vector2(-5, 0), Vector2(6, 0)]
	if resting:
		feet = [Vector2(13, 0), Vector2(17, -1)]
	elif dashing:
		feet = [hip + Vector2(-22, 8), hip + Vector2(-17, 14)]
	elif air:
		if m.vel.y < 0:
			feet = [Vector2(-7, -3), Vector2(8, -12)]
		else:
			feet = [Vector2(-9, -8), Vector2(7, -3)]
		if m.wall != 0:
			feet = [Vector2(10, -4), Vector2(11, -18)]
	elif running:
		for k in 2:
			var ph := run_phase + PI * k
			feet[k] = Vector2(cos(ph) * 14.0, minf(0.0, -sin(ph) * 9.0))
	for k in 2:
		var tone := skin.darkened(0.22 if k == 0 else 0.0)
		var knee := Ink.joint(hip, feet[k], 12.5, 12.5, -1.0)
		Ink.limb(self, hip, knee, 4.6, 3.8, tone, line)
		Ink.limb(self, knee, feet[k], 3.8, 2.8, tone, line)
		Ink.limb(self, feet[k] + Vector2(-1, -1.5), feet[k] + Vector2(5.5, -1), 2.6, 2.0, trim.darkened(0.35 if k == 0 else 0.15), line)
	# Back arm
	var swing := clampf(atk_t / ATK_ACTIVE, 0.0, 1.0)
	var after := clampf(atk_cd / ATK_CD, 0.0, 1.0)
	Ink.limb(self, neck + Vector2(-3, 4), neck + Vector2(-8 - 5 * sin(run_phase) * speed, 17), 3.6, 2.8, skin.darkened(0.22), line)
	# Tunic
	var skirt := sin(run_phase * 2.0) * 2.0 if running else sin(t * 2.0) * 0.8
	Ink.blob(self, Ink.smooth(PackedVector2Array([
		neck + Vector2(-7, 0), neck + Vector2(7, 0), hip + Vector2(8, -4), hip + Vector2(12 + skirt, 9),
		hip + Vector2(3, 7), hip + Vector2(-6, 9), hip + Vector2(-12 - skirt, 8), hip + Vector2(-8, -4)]), 2), robe, line, 2.0)
	draw_line(hip + Vector2(-8, -3), hip + Vector2(8, -3), trim, 3.0, true)
	draw_line(neck + Vector2(-6, 1), hip + Vector2(7, -4), Figure.col(who, "cloak"), 3.4, true)
	# Head
	var hc := neck + Vector2(1.5 + lean * 6, -12)
	Figure.head(self, {"skin": who.skin, "eyes": who.eyes if not resting else "", "hair_kind": "none", "hair": who.hair}, hc, t)
	if resting:
		for k: float in [0.0, 8.0]:
			draw_arc(hc + Vector2(k, 0), 2.2, 0.2, PI - 0.2, 8, line, 1.6, true)
	Figure.hyacinth_hair(self, hc, Figure.col(who, "hair"), t, clampf(speed * 4.0 + (10.0 if dashing else 0.0), 0, 12))
	# The old wound: a gold mark at the temple
	draw_line(hc + Vector2(10, -6), hc + Vector2(12, -1), Color("ffd98a"), 1.8, true)
	# Front arm and discus
	var hand := neck + Vector2(9 + 5 * sin(run_phase) * speed, 17)
	if atk_dir.y < 0 and after > 0.45:
		hand = neck + Vector2(8 + 14 * (1 - swing), -19 + 8 * (1 - swing))
	elif atk_dir.y > 0 and after > 0.45:
		hand = neck + Vector2(8, 26)
	elif after > 0.45:
		hand = neck + Vector2(21 - 6 * (1 - swing), 5 + 12 * (1 - swing))
	if focusing:
		hand = neck + Vector2(8, 8)
	if m.slam_t != 0.0:
		hand = neck + Vector2(6, 25)
	var elbow := Ink.joint(neck + Vector2(4, 4), hand, 10, 10, 1.0)
	Ink.limb(self, neck + Vector2(4, 4), elbow, 3.8, 3.2, skin, line)
	Ink.limb(self, elbow, hand, 3.2, 2.8, skin, line)
	if disc.is_empty():
		Figure.discus(self, hand + Vector2(3, 1), 9.0, t * (14.0 if after > 0.3 else 0.6), 1.0)
	draw_set_transform(Vector2.ZERO)
	if not disc.is_empty():
		Figure.discus(self, disc.p - m.pos, 15.0, t * 26.0, 0.75)


func _draw_glow() -> void:
	if dead:
		return
	Ink.glow(glow_node, Vector2(0, -34), 170, Color(0.55, 0.45, 0.95, 0.20))
	if not disc.is_empty():
		Ink.glow(glow_node, disc.p - m.pos, 70, Color(1.0, 0.75, 0.3, 0.6))
	if focusing:
		var k := clampf((focus_held - FOCUS_WAIT) / _heal_time(), 0.0, 1.0)
		Ink.glow(glow_node, Vector2(0, -34), 60 + 60 * k, Color(0.8, 0.6, 1.0, 0.35 + 0.4 * k))
		for i in 6:
			var a := t * 3.0 + TAU * i / 6
			Ink.glow(glow_node, Vector2(0, -34) + Vector2.from_angle(a) * (56 * (1 - k) + 10), 12, Color(0.9, 0.75, 1.0, 0.8))
