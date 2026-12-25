class_name Match
extends Node3D
## One 5v5 bout. Owns the rules of both modes and every hit test.
## King of the Hill: one altar, best of three rounds. Flashpoint: five altars in turn, first to three.

signal mended_by(who: Fighter, by: Fighter, x: float)
signal feed(killer, victim, how: String)   # how: the ability, as hero_slot, or "fall"
signal risen(friend, who, how: String)
var replaying := false              # a guest walking its last ticks again: no sounds or sparks
var steps: Array[Step] = []      # clouds, bridges and winds that hold one team up
const ABOVE := 1.8               # metres that count as high ground
static var cause := ""          # the ability at work right now, so that a blow knows what dealt it
signal notice(text: String, team: int)
signal ended(winner: int)
signal round_won(team: int)
signal unleashed(f: Fighter)                   # an ultimate
signal shaken(at: Vector3, power: float)

enum {READY, PLAY, OVER, BREAK}
const TEAM_NAMES := ["Storm", "Shade"]
const RESPAWN := 10.0
const PACE := 0.76               # all damage is multiplied by this: lower = longer fights
const TAKE := [8.0, 5.0, 4.0]    # seconds to take an altar with 1, 2, 3+ fighters
const RULES := {
	"koth": {"name": "King of the Hill", "goal": 2, "ready": 10.0, "unlock": 15.0, "rate": 1.0 / 1.2, "quick": 1.0, "text": "One altar. Hold it to 100%. Win two rounds."},
	"flash": {"name": "Flashpoint", "goal": 3, "ready": 10.0, "unlock": 15.0, "rate": 1.0 / 0.7, "quick": 1.5, "text": "Five altars, one lit at a time. Win three of them."},
	"siege": {"name": "Siege", "goal": 2, "ready": 20.0, "unlock": 180.0, "rate": 0.0, "quick": 0.3, "text": "Attack two altars in turn while the others defend. Then change sides."},
	"range": {"name": "Practice range", "goal": 1, "ready": 0.5, "unlock": 1e9, "rate": 0.0, "quick": 1.0, "text": "Try any hero on any dummy. Instant ultimates, no cooldowns, your rules."},
}
const MORE := 120.0               # seconds won by taking the first altar of a siege
const FUSE := 3.0                # how long an empty altar survives in overtime

var mode := "koth"
var rules: Dictionary
var state := READY
var clock := 0.0                 # time in the current state
var total := 0.0
var fighters: Array[Fighter] = []
var things: Array = []           # everything else that can be shot: nests
var arena: Arena
var maps: Array = []              # one per round
var round_no := 0
var me: Fighter
var winner := -1
var wins := [0, 0]
var point := 0                   # index into arena.points
var used: Array = []
var open := false                # is the altar lit?
var unlock := 0.0
var owner_team := -1
var taking := -1                 # whose capture is in progress
var take := 0.0                  # 0..1
var busy := -1                   # 0/1 = being taken by, 2 = contested, -1 = quiet
var score := [0.0, 0.0]          # percent held
var overtime := false
var attack := 0                  # siege: whose turn it is to attack
var spare := [0.0, 0.0]          # siege: seconds left when a side took everything
var fuse := FUSE
var on := [0, 0]
var difficulty := 1
var rng := RandomNumberGenerator.new()
var remote := false              # a guest's copy: shows what the host says and decides nothing
var guests := {}                 # fighter index -> true, for players on other computers

static func barrier_bit(team: int) -> int: return 8 << team

func start(roster: Array, my_index := -1, diff := 1, which := "koth", map := "") -> void:
	# roster: [[hero, team, label], ...]
	difficulty = diff; mode = which; rules = RULES[mode]
	rng.randomize()
	if map != "": maps = [map]
	elif mode == "siege": maps = [Maps.SIEGE[rng.randi() % Maps.SIEGE.size()]]
	elif mode == "koth": maps = Maps.KOTH.duplicate(); maps.shuffle()
	elif mode == "range": maps = ["training"]
	else: maps = [Maps.FLASH[rng.randi() % Maps.FLASH.size()]]
	_enter(maps[0])
	for i in roster.size():
		var f := Fighter.new()
		add_child(f)
		f.setup(self, roster[i][0], roster[i][1], roster[i][2])
		fighters.append(f)
		if i == my_index:
			me = f; f.is_player = true; f.human = true
		elif guests.has(i): f.human = true; f.pilot = []
		elif mode != "range" and not remote:
			var b := Brain.new()
			b.setup(f, diff)
			f.add_child(b)
	for f in fighters: paint(f)
	if mode == "range" and me: _open_range()
	_place_all()
	arena.light(point, -1, false)
	if mode == "siege" and not remote: _turn_round(attack)

func _enter(id: String) -> void:   # build an arena, clearing the last one away
	if arena: arena.queue_free()
	for c in get_children():
		if c is Zone or c is Projectile or c is Barrier or c is Nest or c is Gadget or c is Owl or c is Hound: c.queue_free()
	things.clear()
	arena = Arena.new()
	add_child(arena)
	Net.sure("map", [id])
	arena.build(self, id)
	point = arena.first

func paint(f: Fighter) -> void:
	var foe := me != null and f.team != me.team
	f.body.friendly = not foe
	f.body.set_rim(Look.foe() if foe else Look.FRIEND, 1.0 if foe else 0.5)
	f.body.first_person(f == me)
	f.body.thin_out(me != null and f != me and not foe)

func swap(f: Fighter, id: String) -> bool:   # only at home or while dead, and only to a free hero of any role
	if f.alive and not arena.in_spawn(f.global_position, f.team) and mode != "range": return false
	if f.hero == id: return false
	for o in fighters:
		if mode != "range" and o != f and o.team == f.team and o.hero == id: return false
	var dead := not f.alive
	f.become(id); paint(f)
	if dead: f.body.visible = false; f.collision_layer = 0; f.hp = 0.0
	return true

func slot_of(f: Fighter) -> int:
	var n := 0
	for o in fighters:
		if o == f: return n
		if o.team == f.team: n += 1
	return n

func _place_all() -> void:
	for f in fighters:
		var at := post(f)
		f.revive(at, (arena.facing(at, point) if mode != "range" else 0.0))

func post(f: Fighter) -> Vector3:   # where a fighter comes back
	if mode == "range" and f != me:
		var s: Array = arena.info["foes" if f.team == 1 else "friends"][slot_of(f) - int(f.team == me.team)]
		return arena.floor_at(arena.pos(s[0], s[1], 4.0))
	return arena.spawn_point(f.team, slot_of(f), point)

func altar_at() -> Vector3: return arena.points[point]

## Pings: {f, at, foe, t}. A friend's mark on the world, for five seconds.
var pings: Array = []
var watched := false             # a recording, nobody steers it
var ping_wait := {}
func ask_ping(f: Fighter, at: Vector3, foe) -> void:
	if remote: Net.one.want_ping.rpc_id(1, at, fighters.find(foe))
	else: ping(f, at, foe)
func ping(f: Fighter, at: Vector3, foe) -> void:
	if total - ping_wait.get(f, -9.0) < 0.6: return
	ping_wait[f] = total
	Net.sure("ping", [f, at, foe]); show_ping(f, at, foe)
func show_ping(f: Fighter, at: Vector3, foe) -> void:
	pings = pings.filter(func(p): return p.f != f)
	pings.append({"f": f, "at": at, "foe": foe, "t": 5.0})
	if me and f.team == me.team: Sfx.ui("chime", -10.0, 1.4 if foe else 1.0)
func called(team: int, foe: Fighter) -> bool:   # has a friend pointed this foe out?
	return pings.any(func(p): return is_instance_valid(p.foe) and p.foe == foe and p.f.team == team)

var words := Words.new(self)

func cue(n: String, team := -1) -> void:
	Net.sure("cue", [n, team]); play_cue(n, team)
func play_cue(n: String, team: int) -> void:
	if watched: return
	Sfx.ui(n if n != "taken" else ("altar_good" if me and me.team == team else "altar_bad"))

func _physics_process(dt: float) -> void:
	for p in pings: p.t -= dt
	words.run(dt)
	pings = pings.filter(func(p): return p.t > 0.0 and not (p.foe and (not is_instance_valid(p.foe) or not p.foe.alive)))
	if remote: return
	clock += dt; total += dt
	match state:
		READY:
			if clock >= rules.ready:
				state = PLAY; clock = 0.0; unlock = rules.unlock
				if mode == "range": return
				if mode == "siege":
					open = true; arena.light(point, 1 - attack, true); notice.emit("The gates are open. %s attacks %s" % [TEAM_NAMES[attack], arena.point_name(point).replace("The ", "the ")], attack); cue("horn"); return
				notice.emit("The gates are open. The altar lights in %d." % int(rules.unlock), -1)
				cue("horn")
		PLAY:
			if mode == "siege": _siege(dt)
			elif not open:
				unlock -= dt
				if unlock <= 0.0:
					open = true
					arena.light(point, -1, true)
					notice.emit("%s is lit. Take it!" % arena.point_name(point), -1); cue("horn")
			else: _altar(dt)
			_respawns(dt)
			if mode == "range": _range(dt)
		BREAK:
			if clock >= 5.0:
				state = READY; clock = 0.0
				round_no += 1
				if mode == "siege":
					for f in fighters: f.faith = 0.0
					point = arena.first; _turn_round(1 - attack); _place_all()
					notice.emit("%s attacks now" % TEAM_NAMES[attack], attack); return
				if maps.size() > 1: _enter(maps[round_no % maps.size()])
				_reset_altar()
				_place_all()
				notice.emit("Round %d: %s" % [round_no + 1, arena.info.name], -1)

func _reset_altar() -> void:
	open = false; owner_team = -1; taking = -1; take = 0.0; busy = -1; score = [0.0, 0.0]; overtime = false; fuse = FUSE; unlock = rules.unlock
	arena.light(point, -1, false)

func _count_on(dt: float) -> void:
	on = [0, 0]
	for f in fighters:
		if f.alive and arena.on_point(f.global_position, point) and not f.has("stone") and not f.has("hidden"):
			on[f.team] += 1; f.stats.point += dt

# --- siege: two altars taken in order. A taken third is kept. Both sides attack once; whoever gets further wins
func _turn_round(team: int) -> void:
	attack = team; open = false; owner_team = 1 - team; taking = team; take = 0.0; busy = -1; overtime = false; fuse = FUSE; unlock = rules.unlock
	for i in arena.points.size(): arena.light(i, -1, false)

func _siege(dt: float) -> void:
	_count_on(dt)
	var a: int = on[attack]; var d: int = on[1 - attack]; busy = -1; unlock = maxf(0.0, unlock - dt)
	if a > 0 and d > 0: busy = 2
	elif a > 0: busy = attack; take += dt * rules.quick / TAKE[mini(a, 3) - 1]
	else: take = maxf(floorf(take * 3.0 + 0.001) / 3.0, take - dt * 0.06)
	score[attack] = minf(take, 1.0) * 100.0
	if take >= 1.0: _gate_falls(); return
	if round_no > 0 and _ahead(): finish(attack); return
	if unlock > 0.0: overtime = false; fuse = FUSE; return
	if a > 0:
		if not overtime: overtime = true; notice.emit("Overtime!", -1); cue("horn")
		fuse = FUSE
	else: fuse = fuse - dt if overtime else 0.0
	if fuse <= 0.0: _siege_over()

func _ahead() -> bool:   # the second side to attack has already got further than the first did
	var o := 1 - attack
	return wins[attack] > wins[o] or wins[attack] == wins[o] and wins[o] < 2 and score[attack] > maxf(33.0, score[o] + 0.5)   # never on a mere touch

func _gate_falls() -> void:
	wins[attack] += 1; cue("taken", attack); round_won.emit(attack)
	for f in fighters: if f.team == attack and f.alive and arena.on_point(f.global_position, point): f.gain_faith(120)
	if wins[attack] >= 2: spare[attack] = unlock; score[attack] = 100.0; notice.emit("%s has taken everything" % TEAM_NAMES[attack], attack); _siege_over(); return
	arena.light(point, attack, false); point = 1; take = 0.0; score[attack] = 0.0; overtime = false; fuse = FUSE; unlock += MORE
	arena.light(point, 1 - attack, true)
	notice.emit("The first altar has fallen. Next: %s" % arena.point_name(point).replace("The ", "the "), attack)
	if round_no > 0 and _ahead(): finish(attack)

func _siege_over() -> void:
	if round_no == 0: notice.emit("The sides change places", -1); state = BREAK; clock = 0.0; cue("horn"); return
	var o := 1 - attack
	var a := [wins[attack], score[attack] if wins[attack] < 2 else 0.0, spare[attack], _falls(attack)]; var b := [wins[o], score[o] if wins[o] < 2 else 0.0, spare[o], _falls(o)]   # altars, then ground gained, then time to spare, then foes felled
	for i in 4: if absf(a[i] - b[i]) > 0.5: finish(attack if a[i] > b[i] else o); return
	finish(o)
func _falls(team: int) -> int: return fighters.reduce(func(s, f): return s + (f.stats.kills if f.team == team else 0), 0)

func _altar(dt: float) -> void:
	_count_on(dt)
	busy = -1
	if on[0] > 0 and on[1] > 0: busy = 2
	elif on[0] + on[1] > 0:
		var t := 0 if on[0] > 0 else 1
		if owner_team != t:
			busy = t
			if taking != t:   # wipe the other side's progress first
				take -= dt * 0.6
				if take <= 0.0: taking = t; take = 0.0
			else:
				take += dt * rules.quick / TAKE[mini(on[t], 3) - 1]
				if take >= 1.0: _taken(t)
		elif take > 0.0: take = maxf(0.0, take - dt * 0.6)
	else: take = maxf(0.0, take - dt * 0.15)
	if owner_team >= 0:
		var o := owner_team
		var fight: bool = on[1 - o] > 0
		var next: float = score[o] + dt * rules.rate
		if next >= 99.0 and (fight or overtime):
			if not overtime and fight:
				overtime = true; fuse = FUSE; notice.emit("Overtime!", -1); cue("horn")
			if overtime:
				fuse = FUSE if fight else fuse - dt
				if fuse > 0.0: next = minf(next, 99.0)
				else: next = 100.0
		score[o] = minf(100.0, next)
		if score[o] >= 100.0: _point_won(o)

func _taken(t: int) -> void:
	owner_team = t; take = 0.0; taking = -1; overtime = false; fuse = FUSE
	arena.light(point, t, true)
	notice.emit("%s has taken the altar" % TEAM_NAMES[t], t)
	cue("taken", t)
	for f in fighters:
		if f.team == t and f.alive and arena.on_point(f.global_position, point): f.gain_faith(120)

func _point_won(t: int) -> void:
	wins[t] += 1
	round_won.emit(t)
	if wins[t] >= rules.goal: finish(t); return
	if mode == "koth":
		notice.emit("%s wins the round" % TEAM_NAMES[t], t)
		state = BREAK; clock = 0.0
		return
	notice.emit("%s claims %s" % [TEAM_NAMES[t], arena.point_name(point).replace("The ", "the ")], t)
	arena.light(point, t, false)
	used.append(point)
	var rest := range(arena.points.size()).filter(func(i): return not i in used)
	point = rest[rng.randi() % rest.size()]
	_reset_altar(); unlock = 22.0
	notice.emit("Next: %s" % arena.point_name(point), -1)

# --- the training ground. Everything the training menu can change is kept here
var drill := {"ult": false, "cool": false, "ammo": false, "safe": true, "tough": false, "slow": false}
const DUTIES := {"still": "Stand still", "strafe": "Step side to side", "roam": "Run and jump about", "shoot": "Shoot at me", "duel": "Fight me"}
var taps := {}                   # dummy -> [button, seconds left]
var struck: Array = []           # my hits: [time, amount, critical]
var mended: Array = []           # my healing: [time, amount]
var last_hit := {}

func _open_range() -> void:
	for f in fighters:
		if f != me: f.set_meta("duty", "strafe" if fighters.find(f) == 3 else "still")
	me.dealt.connect(func(x, crit, kill, who):
		if x > 0.0: struck.append([total, x, crit]); last_hit = {"x": x, "crit": crit, "kill": kill, "m": me.global_position.distance_to(who.global_position)})
	me.healed_other.connect(func(x): mended.append([total, x]))

func dummies(team := -1) -> Array: return fighters.filter(func(f): return f != me and (team < 0 or f.team == team))
func set_dummy(f: Fighter, id: String) -> void:   # any hero, even one that is already there
	var at := f.global_position if f.alive else post(f)
	f.become(id); paint(f); f.revive(at, arena.yaw_to(at, me.global_position)); f.label = "Dummy"
func set_duty(f: Fighter, what: String) -> void:
	f.set_meta("duty", what)
	for c in f.get_children(): if c is Brain: c.queue_free()
	f.cmd = Cmd.new(); f.human = false
	if what == "duel": var b := Brain.new(); b.setup(f, difficulty); f.add_child(b)
func use(f: Fighter, slot: String) -> void:   # make a dummy do something now
	if not f.alive: return
	if slot == "q": f.faith = 100.0
	elif slot != "fire": f.cds[slot] = 0.0
	taps[f] = [slot, 2.0 if f.d[slot].get("hold", false) or slot == "fire" else 0.12]
func tidy() -> void:   # everyone back to their places
	for f: Fighter in dummies(): f.revive(post(f), arena.yaw_to(post(f), me.global_position))
	struck.clear(); mended.clear(); last_hit = {}
func spared(f: Fighter) -> bool:   # hurt, but never felled
	return mode == "range" and (drill.safe if f == me else drill.tough or f.team == me.team)

func _range(dt: float) -> void:
	if me == null: return
	if drill.cool: for k in me.cds: me.cds[k] = 0.0
	if drill.ult and me.vars.get("ult_t", 0.0) <= 0.0: me.faith = 100.0
	if drill.ammo and me.ammo > 0: me.ammo = me.d.fire.get("ammo", 0)
	struck = struck.filter(func(h): return total - h[0] < 5.0); mended = mended.filter(func(h): return total - h[0] < 5.0)
	for f: Fighter in dummies():
		f.respawn_in = minf(f.respawn_in, 2.0)
		if not f.alive: continue
		var duty: String = f.get_meta("duty", "still")
		if f.team == me.team:
			if f.hp > f.max_hp * 0.35: f.hp -= dt * 12.0
		elif drill.tough and f.since_hurt > 1.5: f.hp = f.max_hp
		if duty == "duel" and not taps.has(f): continue
		var c := f.cmd; var home := post(f); var goal := home
		c.yaw = arena.yaw_to(f.global_position, me.global_position); c.aim_at = me.chest() if me.alive else home
		var v := c.aim_at - f.head_pos(); c.pitch = atan2(v.y, Vector2(v.x, v.z).length())
		match duty:
			"strafe": goal = home + Vector3(sin(total * 1.1) * 5.0, 0, 0)
			"roam":
				if not f.has_meta("spot") or rng.randf() < dt * 0.9: f.set_meta("spot", Vector3(rng.randf_range(-5, 5), 0, rng.randf_range(-4, 4)))
				goal = home + f.get_meta("spot")
			_: if f.since_hurt < 1.0: goal = f.global_position   # shoved: wait a moment before walking back
		var way := (goal - f.global_position) * Vector3(1, 0, 1)
		var dir := way.limit_length(1.0) if way.length() > (0.15 if duty == "strafe" else 0.6) else Vector3.ZERO
		c.move = Vector2(dir.dot(f.right()), dir.dot(f.facing()))
		c.jump = duty == "roam" and rng.randf() < dt * 0.8
		for k in Heroes.SLOTS + ["q", "fire", "melee"]: c.set(k, false)
		if duty == "shoot" and me.alive: c.fire = f.hero != "atalanta" or f.draw < 1.0
		if taps.has(f):
			taps[f][1] -= dt
			if taps[f][1] > 0.0: c.set(taps[f][0], true)
			else: taps.erase(f)

func _respawns(dt: float) -> void:
	for f in fighters:
		if f.alive: continue
		f.respawn_in -= dt
		if f.respawn_in <= 0.0:
			var at := post(f)
			f.revive(at, (arena.facing(at, point) if mode != "range" else 0.0))
			Fx.ring(self, f.global_position, 1.6, f.d.color)

func finish(t: int) -> void:
	state = OVER; clock = 0.0; winner = t
	ended.emit(t)

func on_death(f: Fighter, killer, info: Dictionary) -> void:
	f.respawn_in = RESPAWN if mode != "siege" else (9.0 if f.team == attack else [5.0, 7.0][point])   # defenders of the first altar have the longest walk
	var best = killer if killer is Fighter and killer != f else null
	if best == null:   # fell: credit whoever hurt them last
		for a in f.assists:
			if is_instance_valid(a) and f.time - f.assists[a] < 6.0: best = a
	if best:
		best.stats.kills += 1; best.streak += 1; best.last_kill = best.time
	for a in f.assists:
		if a != best and is_instance_valid(a) and f.time - f.assists[a] < 8.0: a.stats.assists += 1
	feed.emit(best, f, info.get("cause", "fall"))
	MoreKits.fell(f, best)
	Fx.burst(self, f.center(), f.d.color, 26, 5.0)
	if f.hero == "hyacinthus":   # from the blood, a flower
		cause = "hyacinthus_e"; Zone.make(f, arena.floor_at(f.global_position), 3.5, 6.0, 0.25, func(z: Zone):
			for t in friends(f.team):
				if z.inside(t): t.heal(6.0, f), [["low", 3.5, 1.5], ["flowers", 3.2, 22, f.d.color]])
		Fx.petals(self, f.center(), f.d.color, 30)

func on_ult(f: Fighter) -> void:
	unleashed.emit(f); Fx.unleash(f)
	Sfx.at(self, "ult", f.global_position, 5); Sfx.at(self, "ult_boom", f.global_position, 5); shaken.emit(f.global_position, 0.55)

func foes(team: int) -> Array:
	return fighters.filter(func(f): return f.team != team and f.alive)
func friends(team: int) -> Array:
	return fighters.filter(func(f): return f.team == team and f.alive)

# --- hit tests ---
func wall(from: Vector3, to: Vector3, mask := 1 | Arena.DOOR) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, mask)
	return get_world_3d().direct_space_state.intersect_ray(q)

func sees(from: Vector3, to: Vector3) -> bool:
	return wall(from, to).is_empty()

## The first thing a shot of radius rad meets. hits: "foe", "friend" or "any" side relative to team.
## Returns {pos, normal, target (null = wall or barrier collider), crit, wall}
func trace(from: Vector3, to: Vector3, rad: float, team: int, hits := "foe", skip = null) -> Dictionary:
	var res := {}
	var end := to
	var w := wall(from, to, 1 | Arena.DOOR | barrier_bit(1 - team))   # nobody shoots through a door, from either side
	if w:
		end = w.position
		res = {"pos": w.position, "normal": w.normal, "target": null, "crit": false, "wall": w.collider}
	var best := from.distance_to(end)
	if best < 0.0001: return res
	for f: Fighter in fighters:
		if not f.alive or f == skip: continue
		if hits == "foe" and f.team == team: continue
		if hits == "friend" and f.team != team: continue
		var r: float = f.d.r
		var a := f.global_position + Vector3.UP * r
		var b: Vector3 = f.global_position + Vector3.UP * maxf(f.tall() - r * 0.7, r + 0.05)
		var p := Geometry3D.get_closest_points_between_segments(from, end, a, b)
		if p[0].distance_to(p[1]) > r + rad: continue
		var dist := maxf(0.0, from.distance_to(p[0]) - r * 0.6)
		if dist < best:
			best = dist
			var hp := Geometry3D.get_closest_point_to_segment(f.head_pos(), from, to)
			res = {"pos": from + (to - from).normalized() * dist, "normal": (from - to).normalized(), "target": f, "crit": hp.distance_to(f.head_pos()) < f.d.head_r + rad * 0.6, "wall": null}
	if hits != "friend":
		for t in things:
			if not is_instance_valid(t) or not t.alive or t.team == team: continue
			var a: Vector3 = t.global_position
			var p := Geometry3D.get_closest_points_between_segments(from, end, a, a + Vector3.UP * t.tall)
			if p[0].distance_to(p[1]) > t.wide + rad: continue
			var dist := maxf(0.0, from.distance_to(p[0]) - t.wide * 0.7)
			if dist < best:
				best = dist
				res = {"pos": from + (to - from).normalized() * dist, "normal": (from - to).normalized(), "target": t, "crit": false, "wall": null}
	return res

## Everyone hostile to team within r of a point and in the open.
func near(at: Vector3, r: float, team: int, los := true) -> Array:
	var res := []
	for f in fighters:
		if f.alive and f.team != team and f.center().distance_to(at) < r + f.d.r and (not los or sees(at + Vector3.UP * 0.3, f.center())): res.append(f)
	for t in things:
		if is_instance_valid(t) and t.alive and t.team != team and (t.global_position + Vector3.UP * t.tall * 0.4).distance_to(at) < r + t.wide: res.append(t)
	return res

func low(at: Vector3, r: float, h: float, team: int) -> Array:   # a blow along the ground: whoever is higher than h is over it
	return near(at + Vector3.UP, r + 1.0, team).filter(func(t):
		var v: Vector3 = t.global_position - at
		return v.y < h and v.y > -2.5 and Vector2(v.x, v.z).length() < r + (t.d.r if t is Fighter else t.wide))

func blast(at: Vector3, r: float, dmg: float, src: Fighter, info := {}, least := 0.4, skip = null) -> void:
	for t in near(at, r, src.team):
		if t == skip: continue
		var c: Vector3 = t.center()
		var k := clampf(1.0 - (c.distance_to(at) - t.d.r) / r, 0.0, 1.0) if t is Fighter else 1.0
		var i := info.duplicate()
		i["from"] = at
		t.hurt(dmg * lerpf(least, 1.0, k), src, i)
		if t is Fighter and info.has("knock"):
			var v := (c - at) * Vector3(1, 0, 1)
			t.knock(v.normalized() * info.knock + Vector3.UP * info.get("up", 0.0))
