class_name Enemy
extends Unit
## A Tidecaller: Poseidon's raiders, priests, and the sea god himself.
## Raiders tunnel toward your Throne and attack whatever they meet on the way.

enum Kind { RAIDER, PRIEST, POSEIDON, HARPOONER }
const KINDS := {
	Kind.RAIDER:   {"name": "Tide Raider", "color": Color(0.15, 0.55, 0.55), "size": [0.22, 0.95], "stats": Config.RAIDER_STATS},
	Kind.PRIEST:   {"name": "Tide Priest", "color": Color(0.35, 0.75, 0.70), "size": [0.2, 0.9], "stats": Config.PRIEST_STATS},
	Kind.POSEIDON: {"name": "Poseidon",    "color": Color(0.20, 0.45, 0.75), "size": [0.3, 1.3], "stats": Config.POSEIDON_STATS},
	Kind.HARPOONER: {"name": "Harpooner",  "color": Color(0.10, 0.40, 0.50), "size": [0.21, 0.92], "stats": Config.HARPOONER_STATS},
}

var kind := Kind.RAIDER
var game: Node
var guard := false          # stays home and defends the rival temple
var home := Vector2i.ZERO
var foe: Unit = null
var _route: Array[Vector2i] = []
var _dig_left := 0.0
var _dig_cell := Vector2i(-1, -1)   # the tile _dig_left belongs to, so re-routing keeps progress
var _think := 0.0
var _surge_cd := 5.0

# Capture (v0.4.2)
var subdued := false        # knocked out, waiting to be carried to a Penitentiary
var captive_left := 0.0
var carrier: Node3D = null  # the Acolyte carrying it, or the player's hand
var cell_in_prison := Vector2i(-1, -1)
var convert_left := 0.0


func _ready() -> void:
	faction = 1
	speed = Config.ENEMY_SPEED
	var st: Array = KINDS[kind]["stats"]
	set_stats(st[0], st[1], st[2], st[3])
	var sz: Array = KINDS[kind]["size"]
	add_body(KINDS[kind]["color"], sz[0], sz[1])
	var top: float = sz[1]
	match kind:
		Kind.RAIDER:
			add_part(prism(Vector3(0.05, 0.22, 0.34)), Vector3(0, top + 0.05, -0.02), Color(0.1, 0.35, 0.4))   # fin crest
			add_part(cyl(0.015, 0.015, 0.9), Vector3(0.26, 0.6, 0.05), Color(0.7, 0.7, 0.65))                # harpoon
			add_part(prism(Vector3(0.08, 0.16, 0.02)), Vector3(0.26, 1.1, 0.05), Color(0.8, 0.8, 0.8), Vector3.ZERO, true)
		Kind.HARPOONER:
			add_part(cyl(0.06, 0.06, 0.5), Vector3(-0.1, 0.7, -0.2), Color(0.35, 0.3, 0.25), Vector3(25, 0, 0))   # harpoon bundle
			for dx in [-0.14, -0.06]:
				add_part(cyl(0.012, 0.012, 0.8), Vector3(dx, 0.9, -0.22), Color(0.75, 0.75, 0.7), Vector3(25, 0, 0))
			add_part(cyl(0.16, 0.2, 0.08), Vector3(0, top + 0.02, 0), Color(0.15, 0.3, 0.35))   # sea-leather cap
		Kind.PRIEST:
			add_part(cyl(0.0, 0.13, 0.34), Vector3(0, top + 0.1, 0), Color(0.95, 0.75, 0.7))                  # conch-shell mitre
		Kind.POSEIDON:
			_trident()
			for i in 5:
				var ang := TAU * i / 5.0
				add_part(box(Vector3(0.05, 0.16, 0.05)), Vector3(cos(ang) * 0.18, top + 0.05, sin(ang) * 0.18), Color(0.85, 0.75, 0.35), Vector3.ZERO, true)

func attack(target: Unit) -> void:
	if kind == Kind.HARPOONER:
		Effects.arrow(get_parent(), position + Vector3(0, 0.8, 0), target.position + Vector3(0, 0.6, 0))
	super(target)

func kind_name() -> String:
	return KINDS[kind]["name"]

func activity() -> String:
	if cell_in_prison.x >= 0:
		return "Imprisoned, converting in %ds" % int(convert_left)
	if subdued:
		return "Knocked out (%ds)" % int(captive_left)
	if _dig_left > 0.0:
		return "Tunnelling"
	if is_instance_valid(foe):
		return "Fighting"
	if guard:
		return "Guarding"
	return "Raiding"

func _process(delta: float) -> void:
	visible = (not dead or subdued) and (carrier != null or map.is_revealed(cell()))
	if subdued:
		_captive_tick(delta)
		return
	tick_status(delta)
	if dead or stunned > 0.0:
		return
	if kind == Kind.POSEIDON:
		_poseidon_tick(delta)
	_think -= delta
	if _think <= 0.0:
		_think = 0.4
		_choose_target()
		if not guard and map.is_owned(cell()):
			game.intruder_alert(position)
	if kind == Kind.PRIEST and _try_heal():
		return
	if is_instance_valid(foe) and not foe.dead:
		if can_attack(foe):
			attack(foe)
		elif position.distance_to(foe.position) > attack_range:
			_advance(delta, foe.cell())
		return
	if guard:
		if cell() != home:
			_advance(delta, home)
		return
	# Raid: tunnel to the Throne and smash it.
	var throne: Vector2i = map.nearest_throne_cell(cell())
	if game.throne_hp > 0.0 and Vector2(throne - cell()).length() <= 1.5:
		if _attack_timer <= 0.0:
			_attack_timer = attack_cooldown
			game.damage_throne(damage * strength())
		return
	_advance(delta, throne)

func _poseidon_tick(delta: float) -> void:
	## The sea god's extras: Tidal Surge, retreating when badly hurt, healing at home.
	_surge_cd -= delta
	if _surge_cd <= 0.0 and game.nearest_player_unit(position, Config.SURGE_RADIUS) != null:
		_surge_cd = Config.SURGE_COOLDOWN
		for u in game.player_units_near(position, Config.SURGE_RADIUS):
			u.take_damage(Config.SURGE_DAMAGE, self)
			u.stunned = maxf(u.stunned, Config.SURGE_STUN)
		Effects.ring(get_parent(), position, Config.SURGE_RADIUS, Color(0.3, 0.75, 0.9, 0.9))
		Sfx.at("thunderclap", position, -2.0)
	if not guard and hp < max_hp * Config.POSEIDON_RETREAT_HP:
		guard = true
		foe = null
		game.announce("Poseidon is wounded and retreats to his temple!", Color(0.5, 1.0, 0.6))
	if guard and cell() == home and hp < max_hp:
		heal(Config.POSEIDON_HOME_REGEN * delta)

func die() -> void:
	## With a free Penitentiary cell, raiders and priests are knocked out instead of killed.
	if not subdued and kind != Kind.POSEIDON and game and game.can_capture():
		subdued = true
		dead = true
		path.clear()
		_route.clear()
		foe = null
		captive_left = Config.CAPTIVE_TIME
		_lunge = 0.0
		rotation = Vector3(PI / 2, rotation.y, 0.0)
		position.y = 0.2
		game.on_subdued(self)
		return
	subdued = false
	super()

func _captive_tick(delta: float) -> void:
	if cell_in_prison.x >= 0:
		convert_left -= delta
		if convert_left <= 0.0:
			game.convert_prisoner(self)
	elif carrier == null or not is_instance_valid(carrier):
		carrier = null
		captive_left -= delta
		if captive_left <= 0.0:
			subdued = false
			game.captive_lost(self)
			super.die()

func imprison(c: Vector2i) -> void:
	carrier = null
	cell_in_prison = c
	convert_left = Config.CONVERT_TIME
	position = GameMap.cell_to_world(c) + Vector3(0, 0.2, 0)

func picked_up() -> void:
	carrier = game.zeus   # anything non-null: "being carried"
	super()

func dropped(at: Vector3) -> void:
	super(at)
	carrier = null
	position.y = 0.2
	captive_left = maxf(captive_left, 10.0)
	if map.room_at(cell()) == Rooms.PRISON and not map.occupied.has(cell()):
		map.occupied[cell()] = self
		imprison(cell())

func _choose_target() -> void:
	var r := Config.GUARD_AGGRO_RANGE if guard else Config.ENEMY_AGGRO_RANGE
	var best: Unit = game.nearest_player_unit(position, r)
	foe = best

func _try_heal() -> bool:
	## Priests mend wounded Tidecallers instead of fighting.
	if _attack_timer > 0.0:
		return false
	for e in game.enemies:
		if is_instance_valid(e) and not e.dead and e != self and e.hp < e.max_hp - 1.0 \
				and position.distance_to(e.position) <= Config.PRIEST_HEAL_RANGE:
			e.heal(Config.PRIEST_HEAL)
			_attack_timer = attack_cooldown
			return true
	return false

func _advance(delta: float, goal: Vector2i) -> void:
	## Move one step along a tunnel route toward the goal, digging rock in the way.
	if _route.is_empty() or _route.back() != goal:
		_route = map.find_tunnel(cell(), goal)
		if _route.is_empty():
			if is_instance_valid(foe) and foe.cell() == goal:
				foe = null   # can't reach them: go back to raiding
			return
	var next: Vector2i = _route[0]
	if next != _dig_cell:
		_dig_cell = next
		_dig_left = 0.0
	var t := map.get_tile(next)
	if map.is_door(next):
		# A Bronze Door: hammer at it until it gives way.
		if _dig_left <= 0.0:
			_dig_left = Config.ENEMY_DOOR_BREAK_TIME
		_dig_left -= delta * strength()
		var to_door := GameMap.cell_to_world(next) - position
		rotation.y = atan2(to_door.x, to_door.z)
		if _attack_timer <= 0.0:
			_attack_timer = attack_cooldown
			Sfx.at("hit", GameMap.cell_to_world(next), -8.0)
		if _dig_left <= 0.0:
			game.door_broken(next)
		return
	if Tiles.is_block(t):
		if _dig_left <= 0.0:
			_dig_left = Config.ENEMY_FORTIFIED_DIG_TIME * (2.0 if Blessings.has("walls") else 1.0) if t == Tiles.FORTIFIED else Config.ENEMY_DIG_TIME
		_dig_left -= delta * strength()
		var to := GameMap.cell_to_world(next) - position
		rotation.y = atan2(to.x, to.z)
		if _dig_left <= 0.0:
			map.dig(next)
		return
	if not Tiles.is_walkable(t):
		_route.clear()
		return
	path.clear()
	path.append(GameMap.cell_to_world(next))
	step_along_path(delta)
	if path.is_empty():
		_route.pop_front()

func _trident() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.75, 0.35)
	m.metallic = 0.8
	var shaft := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.025
	c.bottom_radius = 0.025
	c.height = 1.6
	c.material = m
	shaft.mesh = c
	shaft.position = Vector3(0.35, 0.8, 0)
	add_child(shaft)
	for dx in [-0.1, 0.0, 0.1]:
		var prong := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.03, 0.25, 0.03)
		b.material = m
		prong.mesh = b
		prong.position = Vector3(0.35 + dx, 1.7, 0)
		add_child(prong)
