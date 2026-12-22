class_name Hero
extends Body
## Zeus, driven by the player (or by the test bot, which fills `bot`).

var game: Node
var bot := Callable()          # returns {move, aim, strike, bolt, dash, wrath} instead of the keyboard
var facing := Vector3(0, 0, -1)
var combo := 0
var strike_left := 0.0
var combo_gap := 0.0
var bolts := Tune.BOLT_CHARGES
var bolt_in := 0.0
var dash_left := 0.0
var dash_cd := 0.0
var dash_dir := Vector3.ZERO
var safe := 0.0
var slow := 0.0
var wrath := 0.0
var reborn := false            # Second Dawn already used
var _dash_hit := {}
var _was := {}                 # buttons held last tick, so one press is one action
var _buffer := {}              # action -> seconds a press is remembered, so early presses still count

func _ready() -> void:
	max_hp = Tune.HP
	hp = max_hp
	build(Color(0.95, 0.93, 0.86), 0.34, 1.5)
	var gold := Color(1.0, 0.8, 0.25)
	var crown := TorusMesh.new()
	crown.inner_radius = 0.18
	crown.outer_radius = 0.27
	part(crown, Vector3(0, 1.5, 0), gold, Vector3.ZERO, true)
	part(box(Vector3(0.24, 0.32, 0.12)), Vector3(0, 1.12, 0.27), Color(0.86, 0.86, 0.9))    # beard
	part(box(Vector3(0.5, 0.95, 0.06)), Vector3(0, 0.75, -0.33), Color(0.25, 0.35, 0.75))   # cloak
	part(cyl(0.025, 0.025, 1.7), Vector3(0.45, 0.85, 0.1), gold, Vector3(12, 0, 0), true)   # sceptre
	part(prism(Vector3(0.22, 0.4, 0.05)), Vector3(0.45, 1.8, 0.28), Color(0.7, 0.88, 1.0), Vector3(12, 0, 0), true)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.9, 0.7)
	l.light_energy = 1.2
	l.omni_range = 7.0
	l.position.y = 2.2
	add_child(l)

func bolt_max() -> int:
	return Tune.BOLT_CHARGES + (1 if "shrine" in game.temple else 0)

func bolt_time() -> float:
	return Tune.BOLT_RECHARGE * (0.65 if "shrine" in game.temple else 1.0)

func _read() -> Dictionary:
	if bot.is_valid():
		return bot.call()
	var k := func(a: int, b := KEY_NONE): return Input.is_physical_key_pressed(a) or (b != KEY_NONE and Input.is_physical_key_pressed(b))
	var m := Vector2.ZERO
	if k.call(KEY_A, KEY_LEFT): m.x -= 1
	if k.call(KEY_D, KEY_RIGHT): m.x += 1
	if k.call(KEY_W, KEY_UP): m.y -= 1
	if k.call(KEY_S, KEY_DOWN): m.y += 1
	return {"move": m, "aim": game.mouse_point(), "strike": Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),
		"bolt": Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT), "dash": k.call(KEY_SPACE, KEY_SHIFT), "wrath": k.call(KEY_Q)}

func tick(delta: float) -> void:
	var i := _read()
	for a in ["bolt", "dash", "wrath"]:
		_buffer[a] = maxf(0.0, float(_buffer.get(a, 0.0)) - delta)
		if i[a] and not _was.get(a, false):
			_buffer[a] = 0.18
		_was[a] = i[a]
	safe = maxf(0.0, safe - delta)
	slow = maxf(0.0, slow - delta)
	dash_cd = maxf(0.0, dash_cd - delta)
	strike_left = maxf(0.0, strike_left - delta)
	combo_gap += delta
	if combo_gap > Tune.COMBO_RESET:
		combo = 0
	if bolts < bolt_max():
		bolt_in -= delta
		if bolt_in <= 0.0:
			bolts += 1
			bolt_in = bolt_time()
	var move := Vector3(i["move"].x, 0, i["move"].y).limit_length(1.0)
	var aim: Vector3 = i["aim"] - position
	aim.y = 0
	aim = aim.normalized() if aim.length() > 0.1 else facing
	if _buffer["dash"] > 0.0 and dash_cd <= 0.0 and dash_left <= 0.0:
		_buffer["dash"] = 0.0
		dash_dir = move.normalized() if move.length() > 0.1 else aim
		dash_left = Tune.DASH_TIME
		dash_cd = Tune.DASH_COOLDOWN
		safe = maxf(safe, Tune.DASH_SAFE)
		strike_left = 0.0      # a dash cancels a swing
		_dash_hit.clear()
		Sfx.ui("pickup", -4.0)
		Fx.ring(game.world, position, 0.9, Color(0.7, 0.85, 1.0, 0.7), 0.2)
	if dash_left > 0.0:
		var from := position
		dash_left -= delta
		position += dash_dir * (Tune.DASH_DISTANCE / Tune.DASH_TIME) * delta
		facing = dash_dir
		if "statue" in game.temple:
			Fx.beam(game.world, from + Vector3(0, 0.3, 0), position + Vector3(0, 0.3, 0), Color(0.6, 0.8, 1.0, 0.9), 0.25, 0.3)
			for f in game.foes.duplicate():
				if not _dash_hit.has(f) and f.position.distance_to(position) < 1.0 + f.radius:
					_dash_hit[f] = true
					game.hurt_foe(f, 18.0, dash_dir * 2.0)
	else:
		var sp := Tune.SPEED * (0.5 if slow > 0.0 else 1.0) * (0.35 if strike_left > 0.0 else 1.0)
		position += move * sp * delta
		if i["strike"] and strike_left <= 0.0:
			_strike(aim)
		elif strike_left <= 0.0 and move.length() > 0.1:
			facing = move.normalized()
		if _buffer["bolt"] > 0.0 and bolts > 0:
			_buffer["bolt"] = 0.0
			if bolts == bolt_max():
				bolt_in = bolt_time()
			bolts -= 1
			facing = aim
			lean()
			game.throw_bolt(position, aim)
		if _buffer["wrath"] > 0.0 and wrath >= 100.0:
			_buffer["wrath"] = 0.0
			wrath = 0.0
			safe = maxf(safe, 0.8)
			game.unleash_wrath()
	position += push * delta
	push = push.move_toward(Vector3.ZERO, 40.0 * delta)
	position = game.fit(position, radius)
	face(facing)
	animate(delta, move.length() > 0.1 and dash_left <= 0.0)
	_rig.visible = safe <= 0.0 or dash_left > 0.0 or int(safe * 24.0) % 2 == 0

func _strike(aim: Vector3) -> void:
	var n := combo
	facing = aim
	strike_left = Tune.STRIKE_TIME[n]
	combo = (combo + 1) % 3
	combo_gap = -strike_left
	lean()
	var heavy := n == 2
	push += aim * (6.0 if heavy else 4.0)   # a step into the blow
	var reach := Tune.STRIKE_RANGE * (1.2 if heavy else 1.0)
	Fx.slash(game.world, position, aim, reach, Tune.STRIKE_ARC, heavy)
	var dmg: float = Tune.STRIKE_DAMAGE[n] * (1.3 if "forge" in game.temple else 1.0)
	var hit := false
	for f in game.foes.duplicate():
		var to: Vector3 = f.position - position
		to.y = 0
		if to.length() <= reach + f.radius and (to.length() < 0.8 or rad_to_deg(aim.angle_to(to)) <= Tune.STRIKE_ARC / 2.0):
			hit = true
			if heavy and "gorgon" in game.temple:
				f.stagger(1.2 if f.kind != "minotaur" else 0.4)
			game.hurt_foe(f, dmg, to.normalized() * (9.0 if heavy else 4.0))
	if hit:
		Sfx.ui("hit", 0.0 if heavy else -4.0)
		game.shake(0.22 if heavy else 0.08)
		game.hit_stop(0.07 if heavy else 0.03)

func hurt(n: float, from: Vector3) -> bool:
	## Returns false if he dodged it.
	if dead or safe > 0.0:
		return false
	hp -= n
	game.stats["taken"] += n
	if hp <= 0.0 and Rites.has_link("rebirth", game.temple) and not reborn:
		reborn = true
		hp = 30.0
		safe = 1.5
		Fx.ring(game.world, position, 4.0, Color(1.0, 0.9, 0.5, 1.0), 0.6)
		game.say("Second Dawn! Your temple will not let you fall.")
		Sfx.ui("favor")
	safe = maxf(safe, Tune.HURT_SAFE)
	flash()
	push += (position - from).normalized() * 7.0
	Fx.pop(game.world, position, str(roundi(n)), Color(1.0, 0.35, 0.3), 72)
	Sfx.ui("trap")
	game.shake(0.35)
	if hp <= 0.0:
		hp = 0.0
		dead = true
	return true

func heal(n: float) -> void:
	hp = minf(max_hp, hp + n)
	Fx.pop(game.world, position, "+%d" % roundi(n), Color(0.5, 1.0, 0.5), 72)
