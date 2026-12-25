class_name Enemy
extends Unit
## A Tidecaller: Poseidon's raiders, priests, and the sea god himself.
## Raiders tunnel toward your Throne and attack whatever they meet on the way.

enum Kind { RAIDER, PRIEST, POSEIDON, HARPOONER, DIGGER, BREAKER, SIREN, RIDER, WYRM, MINOTAUR }
const KINDS := {
	Kind.RAIDER:   {"name": "Tide Raider", "color": Color(0.15, 0.55, 0.55), "size": [0.22, 0.95], "stats": Config.RAIDER_STATS},
	Kind.PRIEST:   {"name": "Tide Priest", "color": Color(0.35, 0.75, 0.70), "size": [0.2, 0.9], "stats": Config.PRIEST_STATS},
	Kind.POSEIDON: {"name": "Poseidon",    "color": Color(0.20, 0.45, 0.75), "size": [0.3, 1.3], "stats": Config.POSEIDON_STATS},
	Kind.HARPOONER: {"name": "Harpooner",  "color": Color(0.10, 0.40, 0.50), "size": [0.21, 0.92], "stats": Config.HARPOONER_STATS},
	Kind.DIGGER:    {"name": "Tide Digger", "color": Color(0.30, 0.50, 0.45), "size": [0.17, 0.65], "stats": Config.DIGGER_STATS},
	Kind.BREAKER:   {"name": "Wall Breaker", "color": Color(0.18, 0.42, 0.40), "size": [0.27, 1.0], "stats": Config.BREAKER_STATS},
	Kind.RIDER:     {"name": "Hippocamp Rider", "color": Color(0.12, 0.48, 0.52), "size": [0.19, 0.8], "stats": Config.RIDER_STATS},
	Kind.WYRM:      {"name": "Tidewyrm", "color": Color(0.10, 0.38, 0.45), "size": [0.42, 1.0], "stats": Config.WYRM_STATS},
	# Not a Tidecaller at all: a beast of the old labyrinths, sleeping in its lair (v0.4.122).
	Kind.MINOTAUR:  {"name": "Minotaur",     "color": Color(0.36, 0.24, 0.16), "size": [0.32, 1.25], "stats": Config.MINOTAUR_STATS},
	Kind.SIREN:     {"name": "Siren",        "color": Color(0.55, 0.80, 0.78), "size": [0.19, 0.9], "stats": Config.SIREN_STATS},
}

var kind := Kind.RAIDER
var game: Node
var guard := false          # stays home and defends the rival temple
var home := Vector2i.ZERO
var fleeing := false
var defector := false
var petrified := false    # turned to stone by a Gorgon: never captured (v0.4.142)     # awed by your renown, it changes sides on reaching your temple (v0.4.138)       # badly hurt raiders run home to heal and join the garrison (v0.4.110)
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
var _rattle := 5.0   # seconds to a prisoner's next rattle of the bars
var convert_left := 0.0
var _desecrate := 0.0       # v0.4.95: Tide Priests defile a claimed Pilgrim Gate
var thief := false          # v0.4.69: makes for your Treasury, grabs Offerings and runs home
var loot := 0
var _sack: MeshInstance3D


func _ready() -> void:
	faction = 1
	speed = Config.ENEMY_SPEED
	var st: Array = KINDS[kind]["stats"]
	set_stats(st[0], st[1], st[2], st[3])
	if kind == Kind.RIDER:
		speed *= Config.RIDER_SPEED_MULT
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
		Kind.DIGGER:
			add_part(cyl(0.012, 0.012, 0.55), Vector3(0.2, 0.4, 0.05), Color(0.45, 0.35, 0.25))      # pick handle
			add_part(box(Vector3(0.24, 0.04, 0.05)), Vector3(0.2, 0.66, 0.05), Color(0.6, 0.6, 0.6), Vector3.ZERO, true)
		Kind.BREAKER:
			# A heavy coral maul over one shoulder.
			add_part(cyl(0.02, 0.02, 0.8), Vector3(0.24, 0.75, -0.1), Color(0.45, 0.35, 0.25), Vector3(-30, 0, 0))
			add_part(box(Vector3(0.2, 0.16, 0.16)), Vector3(0.24, 1.1, -0.32), Color(0.85, 0.5, 0.45), Vector3(-30, 0, 0), true)
			add_part(cyl(0.16, 0.2, 0.08), Vector3(0, top + 0.02, 0), Color(0.12, 0.3, 0.3))
		Kind.RIDER:
			# A sea-horse mount: long body, arched neck, curled fish tail. The rider sits up top.
			var mount := Color(0.2, 0.55, 0.6)
			add_part(box(Vector3(0.28, 0.3, 0.75)), Vector3(0, 0.3, 0), mount)
			add_part(cyl(0.07, 0.1, 0.5), Vector3(0, 0.6, 0.36), mount, Vector3(30, 0, 0))
			add_part(box(Vector3(0.14, 0.14, 0.26)), Vector3(0, 0.85, 0.5), mount)
			add_part(prism(Vector3(0.04, 0.3, 0.3)), Vector3(0, 0.45, -0.45), Color(0.4, 0.75, 0.7), Vector3(-40, 0, 0))
			add_part(cyl(0.015, 0.015, 0.9), Vector3(0.24, 0.9, 0.1), Color(0.7, 0.7, 0.65), Vector3(60, 0, 0))   # lance
		Kind.WYRM:
			# A sea serpent: coils behind, a raised neck and a crested head with glowing eyes.
			var scale_c := Color(0.12, 0.42, 0.48)
			for i in 4:
				add_part(cyl(0.3 - i * 0.05, 0.3 - i * 0.05, 0.22), Vector3(0, 0.12, -0.35 - i * 0.32), scale_c)
			add_part(cyl(0.16, 0.22, 0.9), Vector3(0, 1.25, 0.12), scale_c, Vector3(15, 0, 0))
			add_part(box(Vector3(0.34, 0.24, 0.5)), Vector3(0, 1.72, 0.32), scale_c)
			add_part(prism(Vector3(0.05, 0.35, 0.5)), Vector3(0, 1.95, 0.2), Color(0.3, 0.75, 0.7))
			for ex in [-0.12, 0.12]:
				add_part(box(Vector3(0.06, 0.06, 0.04)), Vector3(ex, 1.78, 0.57), Color(1.0, 0.9, 0.3), Vector3.ZERO, true)
		Kind.MINOTAUR:
			# Bull head with pale horns, and a double-headed labrys.
			add_part(box(Vector3(0.3, 0.26, 0.34)), Vector3(0, top + 0.02, 0.06), KINDS[kind]["color"].darkened(0.2))
			for hx in [-1.0, 1.0]:
				add_part(cyl(0.0, 0.05, 0.3), Vector3(hx * 0.22, top + 0.16, 0.06), Color(0.92, 0.88, 0.78), Vector3(0, 0, -hx * 55.0))
			add_part(box(Vector3(0.12, 0.08, 0.06)), Vector3(0, top - 0.02, 0.26), Color(0.25, 0.18, 0.12))   # snout
			add_part(cyl(0.025, 0.025, 1.1), Vector3(0.36, 0.6, 0.05), Color(0.4, 0.3, 0.2))
			for ax in [-1.0, 1.0]:
				add_part(prism(Vector3(0.04, 0.26, 0.2)), Vector3(0.36 + ax * 0.12, 1.08, 0.05), Color(0.72, 0.72, 0.75), Vector3(0, 0, ax * 90.0), true)
		Kind.SIREN:
			# Long sea-green hair and a shell lyre.
			add_part(box(Vector3(0.3, 0.5, 0.08)), Vector3(0, top - 0.25, -0.17), Color(0.2, 0.55, 0.45))
			add_part(cyl(0.12, 0.08, 0.06), Vector3(-0.22, 0.6, 0.12), Color(0.95, 0.8, 0.75), Vector3(90, 0, 0), true)
			add_part(box(Vector3(0.02, 0.3, 0.02)), Vector3(-0.28, 0.75, 0.12), Color(0.95, 0.85, 0.6))
			add_part(box(Vector3(0.02, 0.3, 0.02)), Vector3(-0.16, 0.75, 0.12), Color(0.95, 0.85, 0.6))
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
	if kind == Kind.SIREN and is_instance_valid(target) and not target.dead:
		sing_to(target)
	if kind == Kind.HARPOONER and is_instance_valid(target) and not target.dead:
		_throws += 1
		if _throws % Config.HOOK_EVERY == 0:
			hook(target)

var _throws := 0

func hook(target: Unit) -> bool:
	## Every few throws the harpoon bites and the line drags the victim in (v0.4.130).
	## Zeus is too mighty to be reeled.
	if target == Zeus.instance or target.dead:
		return false
	var to := position - target.position
	to.y = 0.0
	var dist := to.length()
	if dist < 1.2:
		return false
	var step := to.normalized() * minf(Config.HOOK_PULL, dist - 1.0)
	var dest := target.position + step
	if not map.is_walkable(GameMap.world_to_cell(dest)):
		return false
	target.position = dest
	target.path.clear()
	target.stunned = maxf(target.stunned, 0.5)
	Effects.pop(get_parent(), target.position + Vector3(0, 1.3, 0), "Hooked!", Color(0.6, 0.9, 1.0))
	return true

func sing_to(target: Unit) -> void:
	## A Siren's song leaves a follower or Acolyte standing entranced (Zeus shrugs it off). v0.4.76
	if target.faction != 0 or target == Zeus.instance or target.stunned > 0.0:
		return
	for f in game.followers:
		# An Oracle's chant drowns out the song for anyone near her (v0.4.133).
		if is_instance_valid(f) and f != target and f.kind == Follower.Kind.ORACLE and not f.dead \
				and f.position.distance_to(target.position) <= Config.ORACLE_WARD_RADIUS:
			Effects.pop(get_parent(), target.position + Vector3(0, 1.5, 0), "Warded", Color(0.75, 0.7, 1.0))
			return
	target.stunned = Config.SIREN_TRANCE
	Sfx.at("song", position, -4.0)
	Effects.pop(get_parent(), target.position + Vector3(0, 1.5, 0), "Entranced", Color(0.6, 0.95, 0.9))

func trample_olives() -> int:
	## Raiders crossing an Olive Grove trample the olives lying there (v0.4.141).
	var n := 0
	for o in map.ground_olives.duplicate():
		if is_instance_valid(o) and o.cell() == cell() and o.reserved_by == null:
			map.remove_olive(o)
			n += 1
	if n > 0:
		Effects.pop(get_parent(), position + Vector3(0, 1.2, 0), "Trampled!", Color(0.6, 0.8, 0.4))
	return n

func fortified_time(c := Vector2i(-1, -1)) -> float:
	## Seconds this unit needs to break a fortified wall (Wall Breakers are much quicker).
	## Walls a Cyclops has laid in Cyclopean masonry take far longer (v0.4.140).
	var base := Config.BREAKER_FORTIFIED_TIME if kind == Kind.BREAKER else Config.ENEMY_FORTIFIED_DIG_TIME
	if c.x >= 0 and map.cyclopean.has(c):
		base *= Config.CYCLOPEAN_MULT
	return base * (2.0 if Blessings.has("walls") else 1.0)

func kind_name() -> String:
	return "Tide Thief" if thief or loot > 0 else KINDS[kind]["name"]

func activity() -> String:
	if cell_in_prison.x >= 0:
		return "Imprisoned, converting in %ds" % int(convert_left)
	if subdued:
		return "Knocked out (%ds)" % int(captive_left)
	if kind == Kind.DIGGER:
		return "Digging for Poseidon" if _job_kind == "dig" else ("Claiming for Poseidon" if _job_kind == "claim" else "Looking for work")
	if _dig_left > 0.0:
		return "Tunnelling"
	if loot > 0:
		return "Running home with %d stolen Offerings" % loot
	if thief:
		return "Sneaking toward your Treasury"
	if is_instance_valid(foe):
		return "Fighting"
	if kind == Kind.MINOTAUR:
		return "Asleep in its lair"
	if fleeing:
		return "Fleeing home"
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
	if kind == Kind.DIGGER:
		_digger_tick(delta)
		return
	if not guard and not fleeing and not thief and kind in Config.ENEMY_FLEE_KINDS and hp < max_hp * Config.ENEMY_FLEE_HP:
		fleeing = true
		foe = null
		_route.clear()
		Effects.pop(get_parent(), position + Vector3(0, 1.5, 0), "Flees!", Color(0.7, 0.9, 1.0))
	if fleeing:
		if Vector2(home - cell()).length() <= 1.5:
			fleeing = false
			guard = true   # safe home: it heals and stands guard with the garrison
		else:
			_advance(delta, home)
		return
	if guard and foe == null and kind != Kind.POSEIDON and hp < max_hp and Vector2(home - cell()).length() <= 1.5:
		heal(Config.ENEMY_HOME_REGEN * delta)
	_think -= delta
	if _think <= 0.0:
		_think = 0.4
		_choose_target()
		if not guard and map.is_owned(cell()):
			if defector and not fleeing:
				game.defect(self)
				return
			game.intruder_alert(position)
	if kind == Kind.PRIEST and _try_heal():
		return
	if is_instance_valid(foe) and not foe.dead:
		if can_attack(foe):
			attack(foe)
		elif position.distance_to(foe.position) > attack_range:
			_advance(delta, foe.cell())
		if position.distance_to(foe.position) <= attack_range + 0.2:
			_separate(delta)
		return
	if guard:
		if cell() != home:
			_advance(delta, home)
		return
	if thief and _thief_tick(delta):
		return
	if kind == Kind.PRIEST and map.gate_owned and _gate_tick(delta):
		return
	if map.room_at(cell()) == Rooms.GROVE:
		trample_olives()
	# Raid: tunnel to the Throne and smash it.
	var throne: Vector2i = map.nearest_throne_cell(cell())
	if game.throne_hp > 0.0 and Vector2(throne - cell()).length() <= 1.5:
		if _attack_timer <= 0.0:
			_attack_timer = attack_cooldown
			game.damage_throne(damage * strength())
		return
	_advance(delta, throne)

func _separate(delta: float) -> void:
	## Tidecallers in a melee spread out a little too (v0.4.96).
	var push := Vector3.ZERO
	for e in game.enemies:
		if e == self or not is_instance_valid(e) or e.dead:
			continue
		var d := Vector3(position.x - e.position.x, 0, position.z - e.position.z)
		var l := d.length()
		if l < Config.SEPARATION_DIST and l > 0.01:
			push += d / l * (Config.SEPARATION_DIST - l)
	if push == Vector3.ZERO:
		return
	var np := position + push.limit_length(1.0) * Config.SEPARATION_SPEED * delta
	var nc := GameMap.world_to_cell(np)
	if (nc == cell() or map.is_walkable(nc)) and not map.is_door(nc):
		position = np

func _gate_tick(delta: float) -> bool:
	## Priests make for your Pilgrim Gate and defile it, so no more followers arrive until it's reclaimed.
	var g: Vector2i = map.gate_center()
	if Vector2(g - cell()).length() > 1.5:
		_advance(delta, g)
		return true
	if _desecrate <= 0.0:
		game.gate_warning(self)
	_desecrate += delta * strength()
	var to_g := GameMap.cell_to_world(g) - position
	if to_g.length() > 0.05:
		rotation.y = atan2(to_g.x, to_g.z)
	if _desecrate >= Config.DESECRATE_TIME:
		_desecrate = 0.0
		game.desecrate_gate(self)
	return true

# ---------- Tide Thieves ----------

func _thief_tick(delta: float) -> bool:
	## Returns true while the thief is busy stealing or running home with the loot.
	if loot > 0:
		if cell() == home or Vector2(cell() - home).length() <= 1.5:
			game.announce("A Tide Thief got away with %d Offerings." % loot, Color(1.0, 0.6, 0.4))
			loot = 0
			thief = false
			guard = true   # stays home with the spoils
			_sack.visible = false
			return true
		_advance(delta, home)
		return true
	var vault: Vector2i = map.nearest_room_cell(Rooms.TREASURY, cell())
	if vault.x < 0 or game.offerings <= 0:
		return false   # nothing worth stealing: raid like the others
	if cell() == vault:
		loot = mini(Config.THIEF_LOOT, game.offerings)
		game.spend(loot)
		if _sack == null:
			_sack = add_part(box(Vector3(0.22, 0.24, 0.2)), Vector3(-0.15, 0.75, -0.18), Color(0.95, 0.75, 0.25), Vector3.ZERO, true)
		_sack.visible = true
		Sfx.at("gold", position)
		game.announce("A Tide Thief stole %d Offerings from your Treasury! Catch it before it gets home." % loot, Color(1.0, 0.5, 0.3), position)
		return true
	_advance(delta, vault)
	return true

# ---------- Tide Diggers: grow Poseidon's territory ----------

var _job_kind := ""            # "dig" or "claim"
var _job_cell := Vector2i(-1, -1)
var _job_time := 0.0

func _digger_tick(delta: float) -> void:
	if game.rival_throne_hp <= 0.0:
		return
	if not guard and map.is_owned(cell()):
		game.intruder_alert(position)
	if _job_kind == "":
		_think -= delta
		if _think <= 0.0:
			_think = 1.0
			_find_digger_job()
		return
	if is_moving():
		step_along_path(delta)
		return
	# Arrived next to the job: work it.
	var t := map.get_tile(_job_cell)
	if (_job_kind == "dig" and not _digger_can_dig(t)) or (_job_kind == "claim" and t != Tiles.DIRT):
		_job_kind = ""
		return
	var to := GameMap.cell_to_world(_job_cell) - position
	rotation.y = atan2(to.x, to.z)
	_job_time -= delta
	if randf() < delta * 2.0:
		_lunge = 1.0
	if _job_time > 0.0:
		return
	if _job_kind == "dig":
		map.dig(_job_cell)
	else:
		map.set_tile(_job_cell, Tiles.RIVAL_FLOOR)
	_job_kind = ""

static func _digger_can_dig(t: int) -> bool:
	return t == Tiles.ROCK or t == Tiles.GOLD

func _find_digger_job() -> void:
	## Breadth-first over walkable floor from here: claim loose dirt next to Poseidon's floor
	## first, else dig rock touching it, within reach of his Throne.
	var center: Vector2i = map.rival_center()
	var seen := {cell(): true}
	var queue: Array[Vector2i] = [cell()]
	var dig_pick := Vector2i(-1, -1)
	var dig_stand := Vector2i(-1, -1)
	var steps := 0
	while not queue.is_empty() and steps < 900:
		steps += 1
		var c: Vector2i = queue.pop_front()
		for d in GameMap.DIRS:
			var n: Vector2i = c + d
			if seen.has(n) or not map.in_bounds(n):
				continue
			seen[n] = true
			var t := map.get_tile(n)
			var in_reach := Vector2(n - center).length() <= Config.RIVAL_GROWTH_RADIUS
			if t == Tiles.DIRT and in_reach and _touches_rival(n):
				_start_job("claim", n, c)
				return
			if dig_pick.x < 0 and in_reach and _digger_can_dig(t) and map.get_tile(c) == Tiles.RIVAL_FLOOR:
				dig_pick = n
				dig_stand = c
			if Tiles.is_walkable(t) and (t == Tiles.RIVAL_FLOOR or t == Tiles.RIVAL_THRONE or t == Tiles.DIRT):
				queue.append(n)
	if dig_pick.x >= 0:
		_start_job("dig", dig_pick, dig_stand)

func _touches_rival(c: Vector2i) -> bool:
	for d in GameMap.DIRS:
		var t := map.get_tile(c + d)
		if t == Tiles.RIVAL_FLOOR or t == Tiles.RIVAL_THRONE:
			return true
	return false

func _start_job(k: String, target: Vector2i, stand: Vector2i) -> void:
	_job_kind = k
	_job_cell = target
	_job_time = Config.DIGGER_DIG_TIME if k == "dig" else Config.DIGGER_CLAIM_TIME
	if stand != cell() and not walk_to(stand):
		_job_kind = ""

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
	if loot > 0 and game:
		game.offerings += loot   # stolen gold spills back into your coffers
		game.announce("You got back %d stolen Offerings." % loot, Color(1.0, 0.85, 0.4), position)
		loot = 0
		if _sack:
			_sack.visible = false
	if not subdued and not petrified and kind != Kind.POSEIDON and kind != Kind.WYRM and kind != Kind.MINOTAUR and game and game.can_capture():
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
		convert_left -= delta * map.room_mult(cell_in_prison) \
			* game.captive_rate() * (Config.PREACH_MULT if game.preached_to(cell_in_prison) else 1.0)   # neat, walled cells convert faster; Oracles preaching help
		if convert_left <= 0.0:
			game.convert_prisoner(self)
			return
		_rattle -= delta
		if _rattle <= 0.0:
			_rattle = randf_range(7.0, 16.0)
			Sfx.near("lock", position, -22.0, 6.0)   # rattling the bars (v0.4.389)
			var x0 := position.x
			var t := create_tween()
			for i in 4:
				t.tween_property(self, "position:x", x0 + (0.05 if i % 2 == 0 else -0.05), 0.05)
			t.tween_property(self, "position:x", x0, 0.05)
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
	if kind == Kind.MINOTAUR:
		r = Config.MINOTAUR_AGGRO
		if Vector2(cell() - home).length() > Config.MINOTAUR_LEASH:
			foe = null   # strayed too far from the lair: back to it
			return
	if thief:
		r = 1.2   # thieves only fight what blocks their way
	var best: Unit = game.nearest_player_unit(position, r)
	if kind == Kind.RIDER:
		# Riders hunt Acolytes first: they ride down your workers (v0.4.88).
		var bd := r * Config.RIDER_HUNT_MULT
		for a in game.acolytes:
			if is_instance_valid(a) and not a.dead and not game.hand.has(a):
				var d: float = a.position.distance_to(position)
				if d < bd:
					bd = d
					best = a
		if best is Acolyte and foe != best:
			game.rider_warning(self)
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
		_route = map.find_tunnel(cell(), goal, kind == Kind.BREAKER, kind == Kind.RIDER)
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
		var fort := t == Tiles.FORTIFIED and not map.wall_owner.has(next)   # your walls; their own open like rock (v0.4.171)
		if _dig_left <= 0.0:
			_dig_left = fortified_time(next) if fort else Config.ENEMY_DIG_TIME
			if fort and game.has_method("wall_under_attack"):
				game.wall_under_attack(next, fortified_time(next), kind == Kind.BREAKER)
		_dig_left -= delta * strength()
		if fort:
			var total := fortified_time(next)
			if map.repair.has(next):   # Acolytes shoring it up from inside undo the damage
				_dig_left = minf(total, _dig_left + float(map.repair[next]))
				map.repair.erase(next)
			map.siege_progress[next] = Vector2(clampf(1.0 - _dig_left / total, 0.0, 1.0), Engine.get_process_frames())
		if fort and _attack_timer <= 0.0:
			_attack_timer = attack_cooldown
			Sfx.at("hit", GameMap.cell_to_world(next), -10.0)
		var to := GameMap.cell_to_world(next) - position
		rotation.y = atan2(to.x, to.z)
		if _dig_left <= 0.0:
			map.dig(next)
		return
	if not Tiles.is_walkable(t) and not (t == Tiles.WATER and kind == Kind.RIDER and not Biomes.no_swim()):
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

func model_name() -> String:
	return Models.snake(KINDS[kind]["name"])

func is_working() -> bool:
	return _dig_left > 0.0 or (kind == Kind.DIGGER and _job_kind != "")
