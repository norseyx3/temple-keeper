class_name Follower
extends Unit
## A devotee who joined your faith: picks up olives to eat, sleeps in the Dormitory,
## trains (Hoplite) or prays (Oracle), expects wages, and leaves if unhappy.

enum Kind { HOPLITE, ORACLE, ARCHER, SUPPLICANT, CYCLOPS, CENTAUR }
const KINDS := {
	Kind.HOPLITE: {"name": "Hoplite", "color": Color(0.72, 0.36, 0.22), "speed": 2.6, "wage": 30, "work_room": Rooms.BARRACKS, "stats": Config.HOPLITE_STATS},
	Kind.ORACLE:  {"name": "Oracle",  "color": Color(0.62, 0.52, 0.88), "speed": 2.2, "wage": 40, "work_room": Rooms.SHRINE, "stats": Config.ORACLE_STATS},
	Kind.ARCHER:  {"name": "Archer",  "color": Color(0.36, 0.52, 0.30), "speed": 2.8, "wage": 35, "work_room": Rooms.RANGE, "stats": Config.ARCHER_STATS},
	# Supplicants come when you have none of the rooms the others need, only temple floor.
	# They need no bed and pray beside the Throne.
	Kind.SUPPLICANT: {"name": "Supplicant", "color": Color(0.66, 0.6, 0.5), "speed": 2.4, "wage": 10, "work_room": -1, "stats": Config.SUPPLICANT_STATS},
	# Cyclopes come for a big Forge and hammer out Bronze Arms for your other followers.
	Kind.CYCLOPS: {"name": "Cyclops", "color": Color(0.55, 0.5, 0.42), "speed": 2.0, "wage": 50, "work_room": Rooms.FORGE, "stats": Config.CYCLOPS_STATS},
	# Centaurs come for a big Olive Grove, tend its trees and charge into battle (v0.4.119).
	Kind.CENTAUR: {"name": "Centaur", "color": Color(0.7, 0.55, 0.42), "speed": 3.6, "wage": 45, "work_room": Rooms.GROVE, "stats": Config.CENTAUR_STATS},
}
const NONE := Vector2i(-1, -1)

enum State { IDLE, MOVING, EATING, SLEEPING, WORKING, LEAVING, FIGHTING }

var kind := Kind.HOPLITE
var game: Node            # main: faith, zeus, follower_left()
var state := State.IDLE
var hunger := 0.0
var _zz := 0.0   # time to the next floating z while asleep (v0.4.375)
var energy := 100.0
var mood := Config.START_MOOD
var bed := NONE
var _train_debt := 0.0
var unpaid_training := false   # Offerings ran out: training teaches nothing
var armed := false             # wears Bronze Arms from the Forge (v0.4.72)
var _arms_part: MeshInstance3D
var _body_y := 0.475
var _mend_t := 0.0
var _kite_cd := 0.0
var post := NONE          # Sentry Post tile this follower was dropped on (v0.4.78)
var guarding := false
var hero_name := ""
var friend: Follower = null   # best friend in the temple, if any (v0.4.299)
var _near_friend := false
var wage_due := 0.0   # seconds left to collect this payday's wage at the Treasury (v0.4.322)
var kills := 0   # foes this follower finished off (v0.4.263)
## A little personality (v0.4.281): about half of followers get one quirk.
const QUIRKS := {
	"brave": ["Brave", "hits 10% harder"],
	"swift": ["Swift", "walks 10% faster"],
	"hardy": ["Hardy", "tires 30% slower"],
	"cheerful": ["Cheerful", "loses mood 40% slower"],
	"glutton": ["Glutton", "gets hungry 40% faster"],
	"grumpy": ["Grumpy", "loses mood 40% faster"],
}
static var quirk_chance := 0.5   # tests set 0 so numbers stay exact
var quirk := "none"   # "none" until rolled; "" = no quirk
var _need: Label3D        # a word over their head when something is wrong (v0.4.90)       # set when they reach the top level (v0.4.80)
var xp := 0.0
var level := 1
var follow_zeus := 0.0   # seconds left following Zeus
var muster_cell := Vector2i(-1, -1)   # Call to Arms: where to gather
var muster_left := 0.0
var fleeing := 0.0
var _near_statue := false
var _statue_check := 0.0     # seconds left running from a lost fight
var _goal := ""
var _spot := NONE
var _olive: Olive = null
var foe: Unit = null
var _throne_foe := Vector2i(-1, -1)
var _fight_think := 0.0
var _repath := 0.0
var _timer := 0.0
var _think := 0.0
var _rng := RandomNumberGenerator.new()
var _body: MeshInstance3D
var _orb_mat: StandardMaterial3D
var _crest: MeshInstance3D
const CREST_COLORS := [Color(0.75, 0.15, 0.12), Color(0.85, 0.4, 0.1), Color(0.9, 0.75, 0.15), Color(0.3, 0.7, 0.9), Color(0.6, 0.35, 0.85), Color(1.0, 1.0, 1.0)]


func _ready() -> void:
	if quirk == "none":
		quirk = QUIRKS.keys()[randi() % QUIRKS.size()] if randf() < quirk_chance else ""
	speed = KINDS[kind]["speed"] * (1.1 if quirk == "swift" else 1.0)
	var st: Array = KINDS[kind]["stats"]
	set_stats(st[0], st[1], st[2], st[3])
	_rng.randomize()
	var big := kind == Kind.CYCLOPS
	_body = add_body(KINDS[kind]["color"], 0.3 if big else 0.22, 1.25 if big else 0.95)
	_body_y = _body.position.y
	var bronze := Color(0.8, 0.6, 0.3)
	if kind == Kind.HOPLITE:
		add_part(cyl(0.2, 0.2, 0.04), Vector3(-0.25, 0.55, 0.05), bronze, Vector3(0, 0, 90), true)   # round shield
		add_part(cyl(0.015, 0.015, 1.3), Vector3(0.26, 0.65, 0.05), Color(0.45, 0.32, 0.2))       # spear shaft
		add_part(prism(Vector3(0.07, 0.14, 0.02)), Vector3(0.26, 1.36, 0.05), bronze, Vector3.ZERO, true)
		_crest = add_part(box(Vector3(0.05, 0.1, 0.34)), Vector3(0, 1.0, -0.02), Color(0.75, 0.15, 0.12))  # helmet crest
	elif kind == Kind.CYCLOPS:
		add_part(sphere(0.09), Vector3(0, 1.08, 0.27), Color(0.95, 0.93, 0.85), Vector3.ZERO, true)   # the one eye
		add_part(sphere(0.045), Vector3(0, 1.08, 0.34), Color(0.15, 0.1, 0.08))
		add_part(cyl(0.025, 0.025, 0.8), Vector3(0.36, 0.55, 0.05), Color(0.42, 0.3, 0.2))          # hammer haft
		add_part(box(Vector3(0.24, 0.14, 0.14)), Vector3(0.36, 0.98, 0.05), Color(0.35, 0.35, 0.38), Vector3.ZERO, true)
		add_part(box(Vector3(0.5, 0.3, 0.06)), Vector3(0, 0.55, 0.29), Color(0.42, 0.3, 0.2))     # leather apron
	elif kind == Kind.CENTAUR:
		var hide := Color(0.5, 0.34, 0.2)
		add_part(box(Vector3(0.34, 0.32, 0.8)), Vector3(0, 0.5, -0.32), hide)                      # horse body
		for lx in [-0.1, 0.1]:
			for lz in [-0.62, 0.0]:
				add_part(cyl(0.035, 0.03, 0.38), Vector3(lx, 0.19, lz), hide.darkened(0.2))          # legs
		add_part(box(Vector3(0.05, 0.3, 0.06)), Vector3(0, 0.5, -0.76), Color(0.25, 0.18, 0.12), Vector3(-30, 0, 0))   # tail
		add_part(cyl(0.015, 0.015, 1.3), Vector3(0.26, 0.75, 0.1), Color(0.45, 0.32, 0.2), Vector3(70, 0, 0))   # couched lance
		add_part(cyl(0.21, 0.22, 0.03), Vector3(0, 0.98, 0), Color(0.35, 0.55, 0.25))             # laurel wreath
	elif kind == Kind.SUPPLICANT:
		add_part(cyl(0.015, 0.015, 1.0), Vector3(0.24, 0.5, 0.05), Color(0.5, 0.4, 0.28))          # walking stick
		add_part(cyl(0.09, 0.06, 0.05), Vector3(-0.2, 0.55, 0.12), Color(0.55, 0.4, 0.3))          # offering bowl
	elif kind == Kind.ARCHER:
		var wood := Color(0.42, 0.28, 0.15)
		add_part(box(Vector3(0.03, 0.9, 0.04)), Vector3(-0.26, 0.6, 0.06), wood)                   # bow stave
		add_part(box(Vector3(0.01, 0.8, 0.01)), Vector3(-0.22, 0.6, 0.06), Color(0.9, 0.9, 0.85))  # bowstring
		add_part(cyl(0.07, 0.06, 0.45), Vector3(0.12, 0.75, -0.2), Color(0.5, 0.35, 0.2), Vector3(20, 0, 0))   # quiver
		add_part(cyl(0.2, 0.22, 0.06), Vector3(0, 1.0, 0), Color(0.55, 0.45, 0.3))                 # wide hat
	else:
		add_part(cyl(0.02, 0.21, 0.32), Vector3(0, 0.98, 0), KINDS[kind]["color"].darkened(0.35)) # hood
		add_part(cyl(0.015, 0.015, 1.1), Vector3(0.26, 0.55, 0.05), Color(0.5, 0.4, 0.3))         # staff
	var orb := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.07
	s.height = 0.14
	_orb_mat = StandardMaterial3D.new()
	_orb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.material = _orb_mat
	orb.mesh = s
	orb.position.y = 1.25
	orb.set_meta("keep", true)
	add_child(orb)
	_need = Label3D.new()
	_need.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_need.no_depth_test = true
	_need.font_size = 32
	_need.pixel_size = 0.0024   # smaller thought words, like Dungeon Keeper's little icons (v0.4.331; was 0.0035 at 40)
	_need.outline_size = 8
	_need.position.y = _body_y * 2.0 + 0.55
	_need.visible = false
	add_child(_need)

func kind_name() -> String:
	return KINDS[kind]["name"]

func wage() -> int:
	## Veterans want more, like Dungeon Keeper: +WAGE_PER_LEVEL of the base wage per level above 1 (v0.4.332).
	var base: int = KINDS[kind]["wage"]
	return int(round(base * (1.0 + Config.WAGE_PER_LEVEL * (level - 1))))

func _process(delta: float) -> void:
	tick_status(delta)
	if dead:
		return
	hunger = minf(100.0, hunger + Config.HUNGER_RATE * Biomes.mod("hunger") * (1.4 if quirk == "glutton" else 1.0) * delta)
	if state != State.SLEEPING:
		energy = maxf(0.0, energy - Config.TIRE_RATE * Biomes.mod("tire") * (0.7 if quirk == "hardy" else 1.0) * delta)
	_update_mood(delta)
	# The Throne is a sanctuary: followers resting beside it heal (v0.4.87).
	if state != State.FIGHTING and hp < max_hp and position.distance_to(GameMap.cell_to_world(map.throne_cells[4])) <= Config.THRONE_HEAL_RADIUS:
		heal(Config.THRONE_HEAL_RATE * delta)
	if kind == Kind.ORACLE and stunned <= 0.0:
		_mend_t -= delta
		if _mend_t <= 0.0:
			_mend_t = Config.ORACLE_MEND_EVERY
			mend_nearby()
	if kind == Kind.ARCHER:
		# Archers on a Sentry Post shoot further from the raised platform (v0.4.104).
		var base: Array = KINDS[kind]["stats"]
		attack_range = base[2] + (Config.SENTRY_ARCHER_RANGE if map.room_at(cell()) == Rooms.SENTRY else 0.0)
	if stunned > 0.0 or possessed:
		return   # possessed: the player moves and fights for them (main.gd)
	if _check_fight(delta):
		_orb_mat.albedo_color = Color(0.9, 0.2, 0.15).lerp(Color(0.3, 0.95, 0.4), mood / 100.0)
		return
	if muster_left > 0.0:
		_repath -= delta
		if _muster(delta):
			return
	if follow_zeus > 0.0:
		_repath -= delta
		if _follow(delta):
			return
	if wage_due > 0.0:
		wage_due -= delta
		if wage_due <= 0.0:
			wage_due = 0.001
			game.collect_wage(self)   # couldn't get there in time: paid where they stand
	match state:
		State.IDLE:
			_think -= delta
			if _think <= 0.0:
				_think = 0.5
				_decide()
		State.MOVING, State.LEAVING:
			step_along_path(delta)
			if not is_moving():
				_arrived()
		State.EATING:
			_timer -= delta
			if _timer <= 0.0:
				if _olive and is_instance_valid(_olive) and map.ground_olives.has(_olive):
					var gold_olive := _olive.golden
					map.remove_olive(_olive)
					feed(gold_olive)
				_olive = null
				_end_activity()
		State.SLEEPING:
			var bed_mult := map.room_mult(bed) if bed.x >= 0 and map.room_at(cell()) == Rooms.DORMITORY else 1.0
			if Blessings.has("hearth") and map.room_at(cell()) == Rooms.DORMITORY:
				bed_mult *= 1.5
			energy = minf(100.0, energy + Config.SLEEP_RATE * delta * bed_mult)
			heal(Config.SLEEP_HEAL_RATE * delta * bed_mult)
			_zz -= delta
			if _zz <= 0.0:
				_zz = randf_range(1.6, 2.4)
				_float_z()
			if (energy >= 100.0 and hp >= max_hp * 0.95) or hunger >= Config.STARVING_AT:
				_end_activity()
		State.WORKING when guarding:
			_timer -= delta
			if _timer <= 0.0 or hunger >= Config.HUNGRY_AT or energy <= Config.TIRED_AT:
				_end_activity()
		State.WORKING:
			_timer -= delta
			if kind == Kind.SUPPLICANT:
				game.faith += Config.SUPPLICANT_FAITH_RATE * delta * strength()
			# Any follower can work any room (ian, v0.4.143); in their own room they work at full
			# pace, elsewhere at OFF_ROOM_EFF. What the work does depends on the room.
			var here := map.room_at(cell())
			var room_k := map.room_mult(cell()) if here >= 0 else 1.0
			var eff := 1.0 if here == KINDS[kind]["work_room"] else Config.OFF_ROOM_EFF
			if kind == Kind.CYCLOPS and _goal == "masonry" and _mason_wall.x >= 0:
				_mason_left -= delta * strength()
				if fmod(_timer, 1.2) < delta:
					Sfx.at("hit", position, -12.0)
				if _mason_left <= 0.0:
					if map.get_tile(_mason_wall) == Tiles.FORTIFIED:
						map.cyclopean[_mason_wall] = true
						map._dirty = true
						Effects.pop(get_parent(), position + Vector3(0, 1.6, 0), "Cyclopean wall!", Color(0.95, 0.8, 0.5))
					_timer = 0.0
			var work := delta * strength() * room_k * eff
			if _goal == "work":
				match here:
					Rooms.FORGE:
						game.forge_work(work)
						if fmod(_timer, 1.2) < delta:
							Sfx.at("forge", position, -12.0)
					Rooms.GROVE:
						map.tend_grove(cell(), work)
						if fmod(_timer + float(get_instance_id() % 7), 4.5) < delta:
							Sfx.near("rustle", position, -18.0)
					Rooms.SHRINE:
						if fmod(_timer + float(get_instance_id() % 7), 5.0) < delta:
							Sfx.near("chant", position, -20.0)
						game.faith += Config.ORACLE_FAITH_RATE * Biomes.mod("faith") * work * (1.0 + Config.LEVEL_FAITH_GAIN * (level - 1)) \
							* (2.0 if game.festival_left > 0.0 else 1.0)
						game.add_research(work * Config.RESEARCH_RATE)
			# Barracks drill makes the fastest progress; other rooms teach more slowly (ian, v0.4.143).
			var learn: float = delta * strength() * room_k * float(Config.ROOM_XP.get(here, Config.ROOM_XP_OTHER))
			var drilling: bool = (here == Rooms.BARRACKS or here == Rooms.RANGE) and level < Config.LEVEL_XP.size()
			if drilling:
				# Training costs Offerings, like any good drill sergeant (v0.4.68). Broke temple: no progress.
				_train_debt += delta * Config.TRAIN_COST
				if game.offerings <= 0:
					unpaid_training = true
				elif _train_debt >= 1.0:
					if game.spend(int(_train_debt)):
						_train_debt -= int(_train_debt)
						unpaid_training = false
					else:
						_train_debt = 1.0
						unpaid_training = true
				if unpaid_training:
					learn = 0.0
				elif has_mentor():
					learn *= Config.MENTOR_BONUS
			gain_xp(learn)
			if drilling and fmod(_timer + float(get_instance_id() % 5), 2.2) < delta:
				Sfx.near("thwack" if here == Rooms.RANGE else "drill", position, -17.0)   # v0.4.377
			_body.position.y = _body_y + absf(sin(_timer * 6.0)) * 0.05
			if _timer <= 0.0 or hunger >= Config.HUNGRY_AT or energy <= Config.TIRED_AT:
				_end_activity()
	_orb_mat.albedo_color = Color(0.9, 0.2, 0.15).lerp(Color(0.3, 0.95, 0.4), mood / 100.0)

func _update_mood(delta: float) -> void:
	if state == State.LEAVING:
		return
	var rate := Config.CONTENT_MOOD_RATE
	if hunger >= Config.STARVING_AT:
		rate = Config.STARVING_MOOD_RATE
	if bed == NONE and kind != Kind.SUPPLICANT:
		rate += Config.NO_BED_MOOD_RATE
	elif state == State.SLEEPING and map.room_at(cell()) == Rooms.DORMITORY:
		# A neat, walled Dormitory is restful; a sprawling open one isn't (v0.4.70).
		rate += Config.DORM_COMFORT_MOOD * (map.room_mult(cell()) - 1.0) * 4.0
	if game and game.zeus and position.distance_to(game.zeus.position) <= Config.ZEUS_AURA_RADIUS:
		rate += Config.ZEUS_MOOD_RATE
	_statue_check -= delta
	if _statue_check <= 0.0:
		_statue_check = 1.0
		_show_need()
		if mood < Config.BRAWL_MOOD and randf() < Config.BRAWL_CHANCE:
			try_brawl()
		_near_friend = is_instance_valid(friend) and not friend.dead and position.distance_to(friend.position) <= Config.FRIEND_RADIUS
		_near_statue = false
		for c in map.room_cells(Rooms.STATUE):
			if Vector2(c - cell()).length() <= Config.STATUE_RADIUS:
				_near_statue = true
				break
	if _near_statue:
		rate += Config.STATUE_MOOD_RATE
	if _near_friend:
		rate += Config.FRIEND_MOOD
	if hero_name != "" and rate < 0.0:
		rate *= 0.5   # Heroes are steadfast
	if game and game.get("eclipse_left") != null and game.eclipse_left > 0.0 and not _near_statue:
		rate -= 0.25   # an eclipse unsettles them (v0.4.286)
	if rate < 0.0 and quirk == "cheerful":
		rate *= 0.6
	elif rate < 0.0 and quirk == "grumpy":
		rate *= 1.4
	mood = clampf(mood + rate * delta, 0.0, 100.0)
	if mood <= 0.0:
		leave()

var _inspire_check := 0.0
var _inspired := false

func strength() -> float:
	## A Hero fighting nearby lifts everyone's arm (v0.4.124).
	var s := super()
	if Engine.get_process_frames() >= _inspire_check and game:
		_inspire_check = Engine.get_process_frames() + 30
		_inspired = false
		for f in game.followers:
			if f != self and is_instance_valid(f) and f.hero_name != "" and not f.dead \
					and f.position.distance_to(position) <= Config.HERO_INSPIRE_RADIUS:
				_inspired = true
				break
	if quirk == "brave":
		s *= 1.1
	return s * (1.0 + Config.HERO_INSPIRE) if _inspired else s

var _mentor_check := 0.0
var _mentored := false

func has_mentor() -> bool:
	## A veteran of the same calling drilling nearby teaches faster (v0.4.111).
	if Engine.get_process_frames() < _mentor_check:
		return _mentored
	_mentor_check = Engine.get_process_frames() + 30
	_mentored = false
	for f in game.followers:
		if f != self and is_instance_valid(f) and f.kind == kind and f.level >= level + Config.MENTOR_GAP \
				and f.state == State.WORKING and f.position.distance_to(position) <= Config.MENTOR_RADIUS:
			_mentored = true
			break
	return _mentored

func preaching() -> bool:
	return kind == Kind.ORACLE and state == State.WORKING and _goal == "preach"

func try_brawl() -> Follower:
	## A sulking follower picks a fight with a neighbour (v0.4.108). Nobody dies of it,
	## but both come away bruised and sourer still: keep your people happy.
	if state == State.LEAVING or state == State.SLEEPING or state == State.FIGHTING or possessed or stunned > 0.0:
		return null
	if foe != null or hp < max_hp * 0.4 or not visible:
		return null
	var other: Follower = null
	for f in game.followers:
		if f != self and is_instance_valid(f) and not f.dead and f.visible and f.foe == null \
				and f.state != State.FIGHTING and f.state != State.LEAVING \
				and f.position.distance_to(position) <= Config.BRAWL_RADIUS:
			other = f
			break
	if other == null:
		return null
	for u in [self, other]:
		u.take_damage(clampf(u.hp - 1.0, 0.0, Config.BRAWL_DAMAGE))
		u.mood = maxf(0.0, u.mood - Config.BRAWL_MOOD_HIT)
		u._lunge = 1.0
	var to := other.position - position
	rotation.y = atan2(to.x, to.z)
	other.rotation.y = rotation.y + PI
	Sfx.at("hit", position, -4.0)
	game.brawl_warning(self)
	return other

func _decide() -> void:
	if bed == NONE:
		bed = map.assign_bed(self)
	if hp < max_hp * Config.WOUNDED_REST_HP and bed != NONE and hunger < Config.HUNGRY_AT:
		_go("sleep", bed)   # lick their wounds in bed
		return
	if wage_due > 0.0 and game and "followers" in game:
		var tc: Vector2i = map.nearest_room_cell(Rooms.TREASURY, cell())
		if tc != NONE and tc != cell():
			_go("wage", tc)
			if state == State.MOVING:
				return
		game.collect_wage(self)
	if hunger >= Config.HUNGRY_AT:
		_olive = map.reserve_nearest_olive(cell(), self)
		if _olive:
			_goal = "eat"
			if walk_to(_olive.cell()):
				state = State.MOVING
				return
			_olive.reserved_by = null
			_olive = null
	if energy <= Config.TIRED_AT:
		if bed != NONE:
			_go("sleep", bed)
		else:
			_lie_down()   # no bed: sleep on the floor
		return
	if post != NONE:
		if map.room_at(post) != Rooms.SENTRY:
			post = NONE
		elif map.occupied.get(post) == null or map.occupied.get(post) == self:
			map.occupied[post] = self
			_go("guard", post)
			return
	if kind == Kind.CYCLOPS and game._next_unarmed() == null and _rng.randf() < Config.MASONRY_CHANCE:
		# Everyone is armed: lay the walls in Cyclopean masonry instead (v0.4.140).
		var ms: Array = map.masonry_spot(cell(), self)
		if not ms.is_empty():
			_mason_wall = ms[1]
			_mason_left = Config.MASONRY_TIME
			_go("masonry", ms[0])
			return
	if kind == Kind.ORACLE and _rng.randf() < Config.PREACH_CHANCE:
		var pc: Vector2i = game.preach_spot(cell())
		if pc != NONE:
			_go("preach", pc)
			return
	var w := NONE
	if kind == Kind.SUPPLICANT:
		w = map.random_owned_near(map.throne_cells[4], 3, _rng)   # pray beside the Throne
		if w != NONE and map.get_tile(w) == Tiles.THRONE:
			w = NONE
	else:
		w = map.claim_spot(KINDS[kind]["work_room"], cell(), self)
		if w == NONE:
			# Own room full or missing: lend a hand in another room, less efficiently (v0.4.143).
			for r in Config.WORK_ROOMS:
				if r != KINDS[kind]["work_room"] and map.room_count(r) > 0:
					w = map.claim_spot(r, cell(), self)
					if w != NONE:
						break
	if w != NONE:
		_go("work", w)
		return
	if kind != Kind.SUPPLICANT:
		w = map.claim_spot(Rooms.SENTRY, cell(), self)   # nothing to do: stand guard
		if w != NONE:
			_go("guard", w)
			return
	var c := map.random_owned_near(cell(), 4, _rng)
	if c != NONE and walk_to(c):
		_goal = "wander"
		state = State.MOVING

func _go(goal: String, c: Vector2i) -> void:
	_goal = goal
	if goal != "sleep":
		_spot = c
	if walk_to(c):
		state = State.MOVING
	else:
		_release()
		state = State.IDLE

func _arrived() -> void:
	if state == State.LEAVING:
		game.follower_left(self)
		return
	match _goal:
		"eat":
			if _olive and is_instance_valid(_olive) and map.ground_olives.has(_olive):
				_timer = Config.EAT_TIME
				state = State.EATING
			else:
				_end_activity()
		"sleep":
			_lie_down()
		"work":
			_timer = Config.WORK_SESSION
			state = State.WORKING
		"preach":
			_timer = Config.WORK_SESSION * 0.6
			state = State.WORKING
		"masonry":
			_timer = Config.MASONRY_TIME * 3.0
			state = State.WORKING
			var to_w := GameMap.cell_to_world(_mason_wall) - position
			rotation.y = atan2(to_w.x, to_w.z)
		"guard":
			_timer = Config.WORK_SESSION
			guarding = true
			state = State.WORKING
		"wage":
			game.collect_wage(self)
			state = State.IDLE
		_:
			state = State.IDLE

func _lie_down() -> void:
	state = State.SLEEPING
	_body.rotation.x = PI / 2
	_body.position.y = 0.25

func _end_activity() -> void:
	_release()
	if _mason_wall.x >= 0:
		map.release(_mason_wall, self)
		_mason_wall = NONE
	guarding = false
	_body.rotation.x = 0.0
	_body.position.y = _body_y
	state = State.IDLE
	_think = 0.2

func activity() -> String:
	match state:
		State.FIGHTING: return "Fighting"
		_ when fleeing > 0.0: return "Retreating to heal"
		State.SLEEPING when hp < max_hp * 0.95: return "Resting to heal"
		_ when muster_left > 0.0: return "Answering the call to arms"
		_ when follow_zeus > 0.0: return "Following Zeus"
		State.EATING: return "Eating"
		State.SLEEPING: return "Sleeping"
		State.WORKING when guarding: return "Standing guard" + (" (posted here)" if post != NONE else "")
		State.WORKING when kind == Kind.CYCLOPS and _goal == "masonry": return "Laying Cyclopean masonry"
		State.WORKING when _goal == "preach": return "Preaching to a captive"
		State.WORKING: return _work_text()
		State.LEAVING: return "Leaving"
		State.MOVING:
			match _goal:
				"eat": return "Fetching food"
				"sleep": return "Going to bed"
				"work": return "Going to work"
				"guard": return "Going to stand guard"
				"preach": return "Going to preach to a captive"
	return "Idle"

func _work_text() -> String:
	var here := map.room_at(cell())
	var off := "" if here == KINDS[kind]["work_room"] or kind == Kind.SUPPLICANT else " (not their own room: half pace)"
	match here:
		Rooms.FORGE: return "Forging" + off
		Rooms.GROVE: return "Tending the olive trees" + off
		Rooms.SHRINE: return "Praying and studying" + off
		Rooms.BARRACKS, Rooms.RANGE:
			return ("Training, but there are no Offerings to pay for it" if unpaid_training else "Training") + off
	return "Praying"

func _check_fight(delta: float) -> bool:
	## Notice enemies (or Poseidon's Throne) nearby and fight. Returns true while fighting.
	if state == State.LEAVING or not game:
		return false
	if fleeing > 0.0:
		fleeing -= delta
		return false
	_fight_think -= delta
	_repath -= delta
	if foe and (not is_instance_valid(foe) or foe.dead):
		foe = null
	if _throne_foe.x >= 0 and game.rival_throne_hp <= 0.0:
		_throne_foe = Vector2i(-1, -1)
	if _fight_think <= 0.0:
		_fight_think = 0.3
		if foe != null and position.distance_to(foe.position) > Config.CHASE_LEASH:
			foe = null   # it got away: don't chase it across the map (v0.4.129)
		if foe == null:
			var r := Config.AGGRO_RANGE if kind == Kind.HOPLITE or kind == Kind.SUPPLICANT or kind == Kind.CYCLOPS or kind == Kind.CENTAUR else Config.ORACLE_AGGRO_RANGE
			if guarding or map.room_at(cell()) == Rooms.SENTRY:
				r *= Config.SENTRY_AGGRO_MULT   # sentries watch further
			foe = game.nearest_enemy(position, r)
			if foe == null:   # every follower now attacks Poseidon's Throne when close (ian, v0.4.54)
				_throne_foe = game.rival_throne_near(position, r)
		if kind == Kind.ARCHER and foe != null and foe != game.poseidon:
			var pick: Unit = game.priority_enemy(position, attack_range)
			if pick != null:
				foe = pick   # Archers pick their shots: Priests and Sirens first, then the wounded (v0.4.114)
	if foe == null and _throne_foe.x < 0:
		if state == State.FIGHTING:
			state = State.IDLE
			path.clear()
		return false
	if hp < max_hp * Config.FLEE_HP[kind] and muster_left <= 0.0 and bed != NONE and follow_zeus <= 0.0:
		# Losing: break off and run home to heal.
		foe = null
		_throne_foe = Vector2i(-1, -1)
		fleeing = Config.FLEE_TIME
		_end_activity()
		path.clear()
		_go("sleep", bed)
		Effects.pop(get_parent(), position + Vector3(0, 1.4, 0), "Retreat!", Color(1.0, 0.75, 0.4))
		return false
	if state != State.FIGHTING:
		_end_activity()
		state = State.FIGHTING
		_charged = false
	_kite_cd -= delta
	if foe and _kite_cd <= 0.0 and kite_from(foe):
		pass   # stepping back out of reach; shoot again from there
	elif foe:
		if can_attack(foe):
			attack(foe)
			path.clear()
		elif position.distance_to(foe.position) > attack_range and (path.is_empty() or _repath <= 0.0):
			_repath = 0.5
			walk_to(foe.cell())
	else:
		if GameMap.cell_to_world(_throne_foe).distance_to(position) <= attack_range + 0.2:
			path.clear()
			if _attack_timer <= 0.0:
				_attack_timer = attack_cooldown
				var siege := Config.CYCLOPS_THRONE_FACTOR if kind == Kind.CYCLOPS else (1.0 if kind == Kind.HOPLITE else Config.NON_HOPLITE_THRONE_FACTOR)   # Hoplites are the siege troops
				game.damage_rival_throne(damage * strength() * Config.FOLLOWER_THRONE_FACTOR * siege)
		elif path.is_empty() or _repath <= 0.0:
			_repath = 1.0
			walk_to(_throne_foe)
	step_along_path(delta)
	_separate(delta)
	return true

func _separate(delta: float) -> void:
	## Fighters spread out instead of piling onto one spot (v0.4.94).
	if not path.is_empty() or foe == null:
		return   # only while standing and trading blows
	var push := Vector3.ZERO
	for f in game.followers:
		if f == self or not is_instance_valid(f) or f.dead:
			continue
		var d := Vector3(position.x - f.position.x, 0, position.z - f.position.z)
		var l := d.length()
		if l < Config.SEPARATION_DIST:
			if l < 0.01:
				d = Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1))
				l = maxf(d.length(), 0.01)
			push += d / l * (Config.SEPARATION_DIST - l)
	if push == Vector3.ZERO:
		return
	var np := position + push.limit_length(1.0) * Config.SEPARATION_SPEED * delta
	var nc := GameMap.world_to_cell(np)
	if map.is_walkable(nc) and not map.is_door(nc) and (nc == cell() or not map.is_door(cell())):
		position = np

func _color_crest() -> void:
	## Hoplite crests show rank: red, orange, gold, blue, purple, white at level 6.
	if _crest:
		var m: StandardMaterial3D = _crest.mesh.material
		m.albedo_color = CREST_COLORS[clampi(level - 1, 0, CREST_COLORS.size() - 1)]

func set_level(new_level: int, new_xp: float) -> void:
	## Quiet version of levelling up, for loading a saved game.
	level = clampi(new_level, 1, Config.LEVEL_XP.size())
	xp = new_xp
	_apply_stats()
	_color_crest()

func mend_nearby() -> Unit:
	## Oracles lay hands on the most wounded friend nearby, Zeus included (v0.4.74).
	if not game or state == State.LEAVING or state == State.SLEEPING:
		return null
	var best: Unit = null
	var worst := 0.999
	var pool: Array = []
	pool.append_array(game.followers)
	if game.zeus and not game.zeus.dead:
		pool.append(game.zeus)
	for u in pool:
		if is_instance_valid(u) and not u.dead and u.position.distance_to(position) <= Config.ORACLE_MEND_RADIUS:
			var share: float = u.hp / u.max_hp
			if share < worst:
				worst = share
				best = u
	if best:
		best.heal(Config.ORACLE_MEND * (1.0 + Config.LEVEL_FAITH_GAIN * (level - 1)) * strength())
	return best

func kite_from(f: Unit) -> bool:
	## Archers and Oracles step back from a melee foe that gets too close (v0.4.75).
	if (kind != Kind.ARCHER and kind != Kind.ORACLE) or f.attack_range >= 2.0 or f.stunned > 0.0:
		return false
	var d := position.distance_to(f.position)
	if d > Config.KITE_DISTANCE:
		return false
	var best := NONE
	var best_d := d + 0.4
	for dir in GameMap.DIRS + GameMap.DIAGONALS:
		var c: Vector2i = cell() + dir
		if not map.is_walkable(c):
			continue
		if dir.x != 0 and dir.y != 0 and not (map.is_walkable(cell() + Vector2i(dir.x, 0)) and map.is_walkable(cell() + Vector2i(0, dir.y))):
			continue   # don't cut corners through rock
		var nd := GameMap.cell_to_world(c).distance_to(f.position)
		if nd > best_d and nd <= attack_range:
			best_d = nd
			best = c
	if best == NONE:
		return false
	_kite_cd = Config.KITE_COOLDOWN
	path.clear()
	path.append(GameMap.cell_to_world(best))
	return true

func need_text() -> String:
	## The most pressing unmet need, shown over their head like a thought.
	if state == State.LEAVING:
		return "Leaving!"
	if mood < Config.NEED_ANGRY_MOOD:
		return "Angry"
	if hunger >= Config.STARVING_AT:
		return "Starving"
	if bed == NONE and kind != Kind.SUPPLICANT:
		return "No bed"
	if unpaid_training:
		return "No Offerings"
	if game and "wish" in game and not game.wish.is_empty() and game.wish.get("who") == self:
		return "Begging"   # a prayer for you to answer (v0.4.305)
	if wage_due > 0.0:
		return "Wages!"   # off to the Treasury (v0.4.336)
	return ""

func _show_need() -> void:
	if not _need:
		return
	var t := need_text()
	_need.visible = t != "" and not possessed
	if t != "":
		_need.text = t
		_need.modulate = {"Leaving!": Color(1.0, 0.3, 0.25), "Angry": Color(1.0, 0.35, 0.25), "Starving": Color(1.0, 0.6, 0.2),
			"No bed": Color(0.6, 0.8, 1.0), "No Offerings": Color(1.0, 0.85, 0.3), "Begging": Color(1.0, 0.8, 1.0), "Wages!": Color(1.0, 0.85, 0.35)}.get(t, Color.WHITE)

func phalanx_allies() -> int:
	## Hoplites shoulder to shoulder lock shields (v0.4.73).
	if kind != Kind.HOPLITE or not game:
		return 0
	var n := 0
	for f in game.followers:
		if f != self and is_instance_valid(f) and not f.dead and f.kind == Kind.HOPLITE \
				and f.position.distance_to(position) <= Config.PHALANX_RADIUS:
			n += 1
			if n >= Config.PHALANX_MAX:
				break
	return n

func damage_taken_mult() -> float:
	var m := 1.0 - Config.PHALANX_GUARD * phalanx_allies()
	# Zeus's Aegis (v0.4.92): from level 5 his presence shields followers close by.
	if game and game.zeus and not game.zeus.dead and game.zeus.level >= Config.AEGIS_AURA_LEVEL \
			and position.distance_to(game.zeus.position) <= Config.AEGIS_AURA_RADIUS:
		m *= 1.0 - Config.AEGIS_AURA_GUARD
	return m

func _apply_stats() -> void:
	## Base stats, scaled by level and Bronze Arms.
	var base: Array = KINDS[kind]["stats"]
	var arms_hp := 1.0 + (Config.ARMS_HP if armed else 0.0)
	var arms_dmg := 1.0 + (Config.ARMS_DAMAGE if armed else 0.0)
	var hero := 1.0 + (Config.HERO_BONUS if hero_name != "" else 0.0)
	max_hp = base[0] * (1.0 + Config.LEVEL_HP_GAIN * (level - 1)) * arms_hp * hero
	damage = base[1] * (1.0 + Config.LEVEL_DAMAGE_GAIN * (level - 1)) * arms_dmg * hero

func give_arms() -> void:
	## A Cyclops finished a set of Bronze Arms for this follower.
	if armed:
		return
	armed = true
	var old_max := max_hp
	_apply_stats()
	hp = minf(max_hp, hp + (max_hp - old_max))
	_update_hp_bar()
	if _arms_part == null:
		_arms_part = add_part(box(Vector3(0.34, 0.26, 0.08)), Vector3(0, 0.68, 0.21 if kind != Kind.CYCLOPS else 0.3), Color(0.82, 0.6, 0.28), Vector3.ZERO, true)   # bronze breastplate

func gain_xp(n: float) -> void:
	xp += n
	while level < Config.LEVEL_XP.size() and xp >= Config.LEVEL_XP[level]:
		level += 1
		_apply_stats()
		hp = max_hp
		_update_hp_bar()
		_color_crest()
		Sfx.at("level_up", position, -3.0)
		Effects.pop(get_parent(), position + Vector3(0, 1.5, 0), "Level %d!" % level, Color(1.0, 0.9, 0.45), true)
		if visible:
			Effects.level_up(get_parent(), position)
		if kind == Kind.SUPPLICANT and level >= Config.SUPPLICANT_PROMOTE_LEVEL and game and game.promote_supplicant(self):
			return
		if level >= Config.LEVEL_XP.size() and hero_name == "":
			become_hero()
		elif game:
			game.note(Gods.line("level", [kind_name(), level]), Color(0.9, 0.85, 0.5))

func become_hero(given := "") -> void:
	## Top level: they earn a name, a halo and a little more might (v0.4.80).
	if given != "":
		hero_name = given
	else:
		var taken := {}
		if game:
			for f in game.followers:
				if is_instance_valid(f) and f.hero_name != "":
					taken[f.hero_name] = true
		for i in 20:
			var n: String = Config.HERO_NAMES[_rng.randi() % Config.HERO_NAMES.size()] + " " + Config.HERO_EPITHETS[_rng.randi() % Config.HERO_EPITHETS.size()]
			hero_name = n
			if not taken.has(n):
				break
	_apply_stats()
	hp = max_hp
	_update_hp_bar()
	var halo := add_part(Unit.cyl(0.2, 0.2, 0.025), Vector3(0, _body_y * 2.0 + 0.2, 0), Color(1.0, 0.85, 0.35), Vector3.ZERO, true)
	(halo.mesh.material as StandardMaterial3D).emission_enabled = true
	(halo.mesh.material as StandardMaterial3D).emission = Color(1.0, 0.8, 0.3)
	if given == "" and game:
		Sfx.at("victory", position, -6.0)
		game.announce("%s has become a Hero of Zeus: %s!" % ["A " + kind_name(), hero_name], Color(1.0, 0.85, 0.35), position)
		Toast.pop(game, "A new Hero: " + hero_name, "Your %s reached the top level. Followers near a Hero fight and work 10%% harder." % kind_name().to_lower(), UiArt.icon("hero"))   # (v0.4.265)
		if visible:
			Effects.ring(get_parent(), position, 3.0, Color(1.0, 0.85, 0.35, 0.9))

func quirk_text() -> String:
	var t := "" if quirk == "" or quirk == "none" else "%s: %s" % QUIRKS[quirk]
	if is_instance_valid(friend) and not friend.dead:
		t += ("   " if t != "" else "") + "Friend: " + friend.display_name()
	return t

func display_name() -> String:
	if hero_name != "":
		return hero_name + " (" + kind_name() + ")"
	return kind_name()   # ordinary followers have no names: Zeus can't be bothered (v0.4.305)


var _blows := 0

func attack(target: Unit) -> void:
	if kind == Kind.CYCLOPS:
		# Every few swings the hammer lands hard enough to daze (v0.4.104).
		_blows += 1
		if _blows % Config.CYCLOPS_DAZE_EVERY == 0 and target.faction != 0 and target != game.poseidon:
			target.stunned = maxf(target.stunned, Config.CYCLOPS_DAZE)
			Effects.pop(get_parent(), target.position + Vector3(0, 1.3, 0), "Dazed", Color(1.0, 0.85, 0.5))
	if kind == Kind.CENTAUR and not _charged and target.faction != 0 and not target.dead:
		# The charge: a Centaur's first blow in a fight lands twice as hard (v0.4.119).
		_charged = true
		target.take_damage(damage * strength() * (Config.CENTAUR_CHARGE - 1.0), self)
		Effects.pop(get_parent(), target.position + Vector3(0, 1.5, 0), "Charge!", Color(1.0, 0.85, 0.5))
	if kind == Kind.ARCHER:
		Effects.arrow(get_parent(), position + Vector3(0, 0.8, 0), target.position + Vector3(0, 0.6, 0))
	super(target)
	if target.dead:
		gain_xp(Config.KILL_XP)

var _charged := false
var _mason_wall := Vector2i(-1, -1)
var _mason_left := 0.0

func rally() -> void:
	## Zeus is on the move: fall in behind him.
	if state == State.LEAVING:
		return
	_end_activity()
	follow_zeus = Config.RALLY_TIME

func muster(c: Vector2i) -> void:
	## Answer a Call to Arms: drop what you're doing and go there.
	if state == State.LEAVING:
		return
	_end_activity()
	state = State.IDLE
	follow_zeus = 0.0
	muster_cell = c
	muster_left = Config.CALL_TIME
	path.clear()

func _muster(delta: float) -> bool:
	muster_left -= delta
	if muster_left <= 0.0 or hunger >= Config.STARVING_AT or energy <= 5.0:
		muster_left = 0.0
		return false
	if position.distance_to(GameMap.cell_to_world(muster_cell)) > 1.5:
		if path.is_empty() or _repath <= 0.0:
			_repath = 0.8
			if not walk_to(muster_cell):
				muster_left = 0.0
				return false
		step_along_path(delta)
	else:
		path.clear()
	return true

func _follow(delta: float) -> bool:
	## Following Zeus beats everything except starving or collapsing.
	follow_zeus -= delta
	if follow_zeus <= 0.0 or game.zeus.dead or hunger >= Config.STARVING_AT or energy <= 5.0:
		follow_zeus = 0.0
		return false
	if position.distance_to(game.zeus.position) > 1.8:
		if path.is_empty() or _repath <= 0.0:
			_repath = 0.6
			walk_to(game.zeus.cell())
		step_along_path(delta)
	else:
		path.clear()
	return true

func feed(ambrosia := false) -> void:
	if ambrosia:
		heal(max_hp)
		mood = minf(100.0, mood + Config.AMBROSIA_MOOD)
		energy = 100.0
		Effects.pop(get_parent(), position + Vector3(0, 1.5, 0), "Ambrosia!", Color(1.0, 0.85, 0.35), true)
	## Eating an olive: fills the belly (and heals, once there's combat).
	hunger = maxf(0.0, hunger - Config.MEAL_FILL)
	heal(Config.FEED_HEAL)
	if hp < max_hp:
		Sfx.at("heal", position, -8.0)

func olive_taken(o: Olive) -> void:
	## The player snatched the olive we were walking to.
	if _olive == o:
		_olive = null
		if state == State.MOVING or state == State.EATING:
			_end_activity()

func _release() -> void:
	if _olive and is_instance_valid(_olive) and _olive.reserved_by == self:
		_olive.reserved_by = null
	_olive = null
	if _spot != NONE:
		map.release_spot(_spot, self)
		_spot = NONE

func pay(paid: bool) -> void:
	mood = clampf(mood + (Config.PAID_MOOD_BOOST if paid else -Config.UNPAID_MOOD_HIT), 0.0, 100.0)
	if mood <= 0.0:
		leave()

func leave() -> void:
	## Gives up on your faith and walks out through the Pilgrim Gate.
	if state == State.LEAVING:
		return
	_end_activity()
	map.free_bed(self)
	bed = NONE
	state = State.LEAVING
	_show_need()
	if not walk_to(_exit()):
		game.follower_left(self)

func _exit() -> Vector2i:
	return map.gate_center() if map.gate_owned else map.nearest_throne_cell(cell())

func picked_up() -> void:
	if state != State.LEAVING:
		_end_activity()
	super()

func dropped(at: Vector3) -> void:
	super(at)
	if state == State.LEAVING:
		walk_to(_exit())
	else:
		_think = 0.5
		if game:
			game.drop_shock(position)
		# Dropped on a Sentry Post: that's their post now. Dropped anywhere else: free again.
		post = cell() if map.room_at(cell()) == Rooms.SENTRY else NONE
		if post != NONE:
			Effects.pop(get_parent(), position + Vector3(0, 1.5, 0), "On guard", Color(0.9, 0.85, 0.6))

func model_name() -> String:
	return Models.snake(KINDS[kind]["name"])

func is_working() -> bool:
	return state == State.WORKING


## A small "z" drifting up and fading from a sleeper's head (v0.4.375), like Dungeon Keeper's lair.
func _float_z() -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var l := Label3D.new()
	l.text = "z"
	l.font_size = 40
	l.pixel_size = 0.006
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	l.modulate = Color(0.85, 0.9, 1.0, 0.0)
	l.outline_modulate = Color(0.05, 0.05, 0.1, 0.0)
	l.outline_size = 6
	get_parent().add_child(l)
	var start := position + Vector3(randf_range(-0.1, 0.1), 0.9, randf_range(-0.1, 0.1))
	l.position = start
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "position", start + Vector3(0.25, 0.7, 0), 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_property(l, "modulate:a", 0.9, 0.4)
	t.tween_property(l, "outline_modulate:a", 0.8, 0.4)
	t.tween_property(l, "font_size", 56, 2.0)
	var t2 := l.create_tween()
	t2.tween_interval(1.2)
	t2.tween_property(l, "modulate:a", 0.0, 0.8)
	t2.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.8)
	t2.tween_callback(l.queue_free)
