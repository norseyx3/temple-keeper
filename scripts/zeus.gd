class_name Zeus
extends Unit
## The player's deity, walking the temple. Select with left-click, move with right-click.
## Cannot be picked up.

var selected := false:
	set(v):
		selected = v
		if _ring:
			_ring.visible = v

var _ring: MeshInstance3D


static var instance: Zeus = null
var _shield_quip := 0.0

## Meat shield (v0.4.313): if one of your followers stands right beside Zeus, they take a
## share of each blow meant for him. Returns the damage Zeus still takes.
func meat_shield(n: float) -> float:
	if game == null or not "followers" in game:
		return n
	var best: Unit = null
	var best_d := Config.MEAT_SHIELD_RADIUS
	for f in game.followers:
		if is_instance_valid(f) and not f.dead and not game.hand.has(f):
			var d := position.distance_to(f.position)
			if d <= best_d:
				best_d = d
				best = f
	if best == null:
		return n
	var share := n * Config.MEAT_SHIELD_SHARE
	best.hp = maxf(0.0, best.hp - share)
	if best.hp <= 0.0:
		best.take_damage(1.0)   # let the usual death happen
	var now := Time.get_ticks_msec() / 1000.0
	if now > _shield_quip:
		_shield_quip = now + 20.0
		Effects.pop(get_parent(), best.position + Vector3(0, 1.6, 0), Gods.line("yelp_shield"), Color(1.0, 0.8, 0.6), true)
	return n - share
var guard_post := Vector2i(-1, -1)   # set with G: Zeus holds this spot
var level := 1                       # Zeus grows mightier with every foe he slays himself (v0.4.66)
var kills := 0

var _hits := 0

func attack(target: Unit) -> void:
	super(target)
	# Storm Strike (v0.4.79): from level 3, every few blows arc to foes nearby.
	if level < Config.STORM_STRIKE_LEVEL or not game:
		return
	_hits += 1
	if _hits % Config.STORM_STRIKE_EVERY != 0:
		return
	storm_strike(target)

func storm_strike(first: Unit) -> int:
	var from: Vector3 = first.position + Vector3(0, 0.7, 0)
	var hit := 0
	var done := [first]
	for i in Config.STORM_STRIKE_JUMPS:
		var best: Unit = null
		var best_d := Config.STORM_STRIKE_RANGE
		for e in game.enemies:
			if is_instance_valid(e) and not e.dead and not e.subdued and not done.has(e):
				var d: float = e.position.distance_to(from)
				if d <= best_d:
					best_d = d
					best = e
		if best == null:
			break
		var to: Vector3 = best.position + Vector3(0, 0.7, 0)
		Effects.arc(get_parent(), from, to)
		best.take_damage(damage * strength() * Config.STORM_STRIKE_SHARE, self)
		done.append(best)
		from = to
		hit += 1
	if hit > 0:
		Sfx.at("lightning", position, -10.0)
	return hit

func on_kill(victim: Unit) -> void:
	## Poseidon counts as 5 kills. Levels at 3 / 8 / 15 / 25 kills: +15% hp and damage each.
	kills += 5 if (victim is Enemy and victim.kind == Enemy.Kind.POSEIDON) else 1
	if game:
		# His followers take heart when they see him strike a foe down (v0.4.120).
		for f in game.followers:
			if is_instance_valid(f) and f.position.distance_to(position) <= Config.ZEUS_AURA_RADIUS:
				f.mood = minf(100.0, f.mood + Config.ZEUS_KILL_MOOD)
	var want := 1
	for need in Config.ZEUS_LEVEL_KILLS:
		if kills >= need:
			want += 1
	while level < want:
		level += 1
		var frac := hp / max_hp
		max_hp *= 1.0 + Config.ZEUS_LEVEL_GAIN
		damage *= 1.0 + Config.ZEUS_LEVEL_GAIN
		hp = minf(max_hp, max_hp * frac + max_hp * 0.25)
		Effects.level_up(get_parent(), position, Color(0.75, 0.9, 1.0))
		if game:
			RivalLines.zeus_says(game, "level")
		if game:
			game.announce("Zeus grows mightier: level %d (%d hp, hits for %d).%s" % [level, int(max_hp), int(damage),
				" His blows now arc to nearby foes (Storm Strike)." if level == Config.STORM_STRIKE_LEVEL else
				(" His Aegis now shields followers near him (15% less damage)." if level == Config.AEGIS_AURA_LEVEL else "")], Color(1.0, 0.85, 0.4), position)
		Sfx.at("chime", position)

func _ready() -> void:
	instance = self
	speed = Config.ZEUS_SPEED
	var st := Config.ZEUS_STATS
	set_stats(st[0], st[1], st[2], st[3])
	add_body(Color(0.95, 0.93, 0.86), 0.3, 1.3)
	# Golden laurel crown.
	var crown := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.16
	tm.outer_radius = 0.24
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(1.0, 0.8, 0.25)
	gm.metallic = 0.8
	gm.roughness = 0.3
	tm.material = gm
	crown.mesh = tm
	crown.position.y = 1.32
	add_child(crown)
	# Selection ring on the floor.
	_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.42
	rm.outer_radius = 0.5
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.5, 0.85, 1.0)
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.material = sm
	_ring.mesh = rm
	_ring.position.y = 0.03
	_ring.set_meta("keep", true)
	_bar_height = 1.8
	_ring.scale = Vector3(1, 0.2, 1)
	_ring.visible = false
	add_child(_ring)
	# A faint glow so he stands out in dark corridors.
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.75, 0.85, 1.0)
	glow.light_energy = 0.8
	glow.omni_range = 3.0
	glow.position.y = 1.6
	add_child(glow)

var game: Node
var foe: Unit = null          # who he's been told to fight, or noticed nearby
var throne_target := Vector2i(-1, -1)
var _repath := 0.0


func _process(delta: float) -> void:
	tick_status(delta)
	if dead or stunned > 0.0:
		return
	_repath -= delta
	if foe and (not is_instance_valid(foe) or foe.dead):
		foe = null
	# Defend himself and anyone nearby when he isn't walking somewhere on orders.
	if foe == null and game and guard_post.x >= 0:
		foe = game.nearest_enemy(GameMap.cell_to_world(guard_post), Config.ZEUS_GUARD_RANGE)
		if foe == null and path.is_empty() and cell() != guard_post:
			walk_to(guard_post)   # back to his post after a fight
	if foe == null and path.is_empty() and game:
		foe = game.nearest_enemy(position, Config.ZEUS_AGGRO_RANGE)
	if foe:
		if can_attack(foe):
			attack(foe)
			path.clear()
		elif position.distance_to(foe.position) > attack_range and (path.is_empty() or _repath <= 0.0):
			_repath = 0.5
			walk_to(foe.cell())
		step_along_path(delta)
		return
	if throne_target.x >= 0:
		if game.rival_throne_hp <= 0.0:
			throne_target = Vector2i(-1, -1)
		elif GameMap.cell_to_world(throne_target).distance_to(position) <= attack_range + 0.2:
			path.clear()
			if _attack_timer <= 0.0:
				_attack_timer = attack_cooldown
				game.damage_rival_throne(damage * strength())
			return
	step_along_path(delta)

func order_guard() -> void:
	## Hold the current spot and fight anything within ZEUS_GUARD_RANGE of it.
	guard_post = cell()
	foe = null
	throne_target = Vector2i(-1, -1)
	path.clear()

func order_move(c: Vector2i) -> bool:
	guard_post = Vector2i(-1, -1)
	foe = null
	throne_target = Vector2i(-1, -1)
	_rally()
	return walk_to(c)

func _rally() -> void:
	## Followers close to Zeus fall in behind him when he marches.
	if not game:
		return
	for f in game.followers:
		if is_instance_valid(f) and not game.hand.has(f) and f.position.distance_to(position) <= Config.RALLY_RADIUS:
			f.rally()

func order_attack(target: Unit) -> void:
	guard_post = Vector2i(-1, -1)
	throne_target = Vector2i(-1, -1)
	_rally()
	foe = target
	walk_to(target.cell())

func order_attack_throne(c: Vector2i) -> void:
	guard_post = Vector2i(-1, -1)
	foe = null
	_rally()
	throne_target = c
	walk_to(c)

func model_name() -> String:
	return "zeus"
