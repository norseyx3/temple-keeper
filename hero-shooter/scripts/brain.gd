class_name Brain
extends Node
## A bot. Picks a place to be and a foe to fight, then fills in its fighter's Cmd like a player would.
const REACT := [0.45, 0.26, 0.14]     # seconds before it answers what it sees: Easy, Normal, Hard
const WOBBLE := [0.085, 0.045, 0.02]  # aim error in radians
const TURN := [4.5, 7.5, 12.0]        # how fast it can turn its aim
const SKILL := [0.35, 0.7, 0.95]      # chance to use an ability when it would help

var f: Fighter
var m: Match
var lvl := 1
var rng := RandomNumberGenerator.new()
var foe: Fighter = null
var hurt_friend: Fighter = null
var bait: Node3D = null                # a double it takes for real, or a sentry or nest worth breaking
var fooled := {}
var seen_for := 0.0
var think := 0.0
var goal := Vector3.ZERO
var way := PackedVector3Array()
var wi := 0
var repath := 0.0
var strafe := 1.0
var strafe_t := 0.0
var err := Vector2.ZERO
var err_t := 0.0
var aim := Vector3.ZERO
var tap := {}
var stuck := 0.0
var last_at := Vector3.ZERO
var slide_for := 0.0
var post := Vector3.ZERO              # its own spot on the altar
var gather := 0.0
var perch := Vector3.INF             # a high place to shoot from, for those who fight at range
var perch_for := -1
var watch := Vector3.FORWARD; var watch_t := 0.0   # where it looks while it waits
var danger: Node3D = null            # a foe's zone it is standing in

func setup(who: Fighter, diff: int) -> void:
	f = who; m = who.match_; lvl = clampi(diff, 0, 2)
	rng.seed = hash(f.label) + Time.get_ticks_usec()
	think = rng.randf() * 0.3
	process_physics_priority = -1
	m.mended_by.connect(func(who, by, x):
		if who != f or by == f or not by.human: return
		owed += x
		if owed > 140.0: owed = 0.0; m.words.hint(f, "thanks"))
var owed := 0.0                      # what a person has healed me for since I last thanked them

func eyes() -> Vector3: return f.head_pos()

func _physics_process(dt: float) -> void:
	if not f.alive: foe = null; way = PackedVector3Array(); way_for = -1; return
	if not f.alive: gather = 0.0
	think -= dt
	if think <= 0.0:
		think = 0.18 + rng.randf() * 0.08
		_look(); _choose()
	if is_instance_valid(foe) and foe.alive: seen_for += dt
	_steer(dt)
	_aim(dt)
	_fight(dt)

func spots(o: Fighter) -> bool:
	if o.has("hidden") and o.global_position.distance_to(f.global_position) > 4.0: return false
	var v := o.center() - eyes()
	if v.length() > 45.0: return false
	if v.length() > 10.0 and f.since_hurt > 1.5 and f.facing().dot(v.normalized()) < 0.15: return false
	return m.sees(eyes(), o.center()) or m.sees(eyes(), o.head_pos())

func _look() -> void:
	var best: Fighter = null; var bs := -1e9
	for o in m.foes(f.team):
		if not spots(o): continue
		var r: float = o.global_position.distance_to(f.global_position)
		var s: float = -r * 1.2 - o.hp * 0.05
		if lvl > 0 and o.since_hurt < 1.2: s += 3.0 * lvl      # finish what friends have started
		if o.hp < 70.0: s += 4.0
		if o == foe: s += 6.0
		if m.pings and m.called(f.team, o): s += 14.0
		if o.d.role == "Support": s += 1.5
		if o.has("invuln") or o.has("immortal"): s -= 30.0
		if o.has("sleep"): s -= 12.0
		if m.arena.on_point(o.global_position, m.point): s += 5.0
		if s > bs: bs = s; best = o
	if best != foe: foe = best; seen_for = 0.0
	bait = null
	for t in m.things:
		if t.team == f.team or t.center().distance_to(eyes()) > 20.0 or not m.sees(eyes(), t.center()): continue
		var two: bool = t is Gadget and t.kind == "double"
		if two and not fooled.has(t.get_instance_id()): fooled[t.get_instance_id()] = rng.randf() < [0.8, 0.6, 0.4][lvl]
		if fooled.get(t.get_instance_id(), false) if two else foe == null or foe.global_position.distance_to(f.global_position) > 15.0: bait = t
	danger = null
	if lvl > 0:
		for z in m.get_children():
			if z is Zone and z.owner_.team != f.team and not z.has_meta("bulb") and z.inside(f): danger = z; break
	hurt_friend = null
	if f.d.role == "Support":
		var low := 0.92
		for o in m.friends(f.team):
			if o == f: continue
			var k: float = o.hp / o.max_hp
			if o.d.role == "Tank": k += 0.05
			var calls := m.words.heard(f.team, "heal", o) != null
			if calls: k -= 0.4   # whoever asks comes first
			if k < low and o.hp < o.max_hp and o.global_position.distance_to(f.global_position) < (36.0 if calls else 26.0) and m.sees(eyes(), o.center()): low = k; hurt_friend = o

var slip := -1                   # leaving the starting room: 1 by the way round, 0 by the great door
func _choose() -> void:
	if m.mode == "range": goal = m.me.global_position; return   # a duel on the training ground
	if f.indoors and m.open:   # some of them leave by the other door
		if slip < 0: slip = int(rng.randf() < 0.35)
		if slip == 1:
			var out := m.arena.way_round(f.global_position)
			if out != Vector3.INF: goal = out; return
	else: slip = -1
	var at := m.altar_at()
	if post == Vector3.ZERO or rng.randf() < 0.04 or post.distance_to(at) > 7.0:
		var a := rng.randf() * TAU; var r := rng.randf_range(1.8, 4.8)
		post = at + Vector3(cos(a) * r, 0, sin(a) * r)
	var weak := f.hp / f.max_hp
	if weak < 0.4 and f.since_hurt < 1.5 and f.d.role != "Support" and rng.randf() < 0.25: m.words.hint(f, "heal")
	# hurt: fall back to ambrosia or a healer
	if weak < 0.35 and f.d.role != "Tank" and not (m.overtime and m.on[f.team] <= 1):
		var best := 30.0; var to := Vector3.INF
		for k in m.arena.packs:
			var r: float = k.at.distance_to(f.global_position)
			if k.cd <= 0.0 and r < best: best = r; to = k.at
		if to == Vector3.INF or best > 16.0:
			for o in m.friends(f.team):
				if o.d.role == "Support" and o != f and o.global_position.distance_to(f.global_position) < best: to = o.global_position
		if to != Vector3.INF: goal = to; return
	var caller := m.words.heard(f.team, "back")   # a person of our side has spoken
	if caller and lvl > 0: goal = m.post(f); return
	caller = m.words.heard(f.team, "here")
	if caller and caller.global_position.distance_to(f.global_position) < 45.0:
		goal = m.arena.floor_at(caller.global_position + (f.global_position - caller.global_position).normalized() * 3.0 + Vector3.UP); return
	if m.words.heard(f.team, "go"): gather = 99.0
	# wait for friends rather than trickle in one by one
	var up := m.friends(f.team).size(); var them := m.foes(f.team).size()
	var far := f.global_position.distance_to(at)
	var near_me := 0   # friends who are with me, or further ahead
	for o in m.friends(f.team):
		if o != f and (o.global_position.distance_to(f.global_position) < 12.0 or o.global_position.distance_to(at) < far): near_me += 1
	if far > 18.0 and gather < 10.0 and not m.overtime and m.open and m.score[1 - f.team] < 90.0 and them > 1 and (near_me < 2 or up <= 2 and them >= 4):
		gather += think; goal = f.global_position; return
	# a lost fight: two or fewer against four. Walk away together instead of dying one by one
	if up <= 2 and them >= 4 and far < 18.0 and lvl > 0 and not m.overtime and m.score[1 - f.team] < 90.0 and f.cmd.fire == false: goal = m.post(f); return
	if far < 12.0: gather = 0.0
	goal = post
	if m.mode == "siege" and _siege(at, far): return
	match f.d.role:
		"Support":   # stay behind whoever leads
			var lead: Fighter = null; var close := 999.0
			for o in m.friends(f.team):
				if o == f or o.d.role == "Support": continue
				var r: float = o.global_position.distance_to(at) + (0.0 if o.d.role == "Tank" else 5.0)
				if r < close: close = r; lead = o
			if lead and m.on[f.team] > 0 and far > 5.0 or (lead and far > 14.0):
				var back := (lead.global_position - at) * Vector3(1, 0, 1)
				var home := (f.global_position - lead.global_position) * Vector3(1, 0, 1)
				goal = lead.global_position + (home.normalized() if home.length() > 0.5 else back.normalized()) * 5.0
		"Damage":   # hold the altar from a little way off when friends stand on it
			if f.d.range > 12.0 and m.on[f.team] >= 1 and m.on[f.team] >= m.on[1 - f.team] and not m.overtime:
				if perch_for != m.point: perch_for = m.point; perch = m.arena.perch(m.point, rng) if rng.randf() < 0.3 + 0.25 * lvl + (0.3 if f.d.has("high") else 0.0) else Vector3.INF
				if perch != Vector3.INF: goal = perch
				elif m.on[f.team] >= 2 and foe == null: goal = at + (post - at).normalized() * 9.0

var way_in: Array = []           # siege: the corners of the way this attacker has picked, or the place this defender holds
var way_for := -1
func _siege(at: Vector3, far: float) -> bool:
	var key := m.point * 4 + m.attack * 2 + int(f.team == m.attack) + m.round_no * 16
	if way_for != key or not f.alive: way_for = key; _pick_way()
	if f.team == m.attack:   # go round by the way chosen, then on to the altar
		while way_in and (((way_in[0] - f.global_position) * Vector3(1, 0, 1)).length() < 3.5 or way_in[0].distance_to(at) > far + 14.0): way_in.pop_front()
		if way_in and far > 9.0: goal = way_in[0]; return true
		return false
	if way_in and m.on[m.attack] == 0 and (foe == null or far < 24.0) and not (f.d.role == "Support" and hurt_friend): goal = way_in[0]; return true   # hold the way in until somebody gets past
	return false
func _pick_way() -> void:
	way_in = []
	if f.team == m.attack:
		var all: Array = m.arena.info.ways[m.point]
		var pick := 0 if f.d.role != "Damage" or rng.randf() < 0.4 else rng.randi_range(1, all.size() - 1)   # the tank and the healers take the gate, the others often go round
		for c in all[pick]: way_in.append(m.arena.floor_at(m.arena.pos(c[0], c[1], 9.0)))
	else:
		var all: Array = m.arena.info.hold[m.point]; var i := m.slot_of(f) % all.size()
		way_in = [m.arena.floor_at(m.arena.pos(all[i][0], all[i][1], 9.0))]

func _steer(dt: float) -> void:
	var c := f.cmd
	c.move = Vector2.ZERO; c.jump = false
	if m.state == Match.OVER or m.state == Match.BREAK: return
	repath -= dt
	if repath <= 0.0:
		repath = 0.5 + rng.randf() * 0.3
		way = m.arena.path(f.global_position, goal, f.team); wi = 1
	var dir := Vector3.ZERO
	while wi < way.size() and (way[wi] - f.global_position).slide(Vector3.UP).length() < 0.8: wi += 1
	if wi < way.size() and f.global_position.distance_to(goal) > 1.2:
		dir = ((way[wi] - f.global_position) * Vector3(1, 0, 1)).normalized()
	if f.global_position.y > goal.y + 4.0 and (wi >= way.size() or f.global_position.distance_to(way[0]) > 3.0):   # up on a gate or a wall, where no path goes: step off towards the altar
		dir = ((m.arena.points[m.point] - f.global_position) * Vector3(1, 0, 1)).normalized()
	# in a fight: keep the right distance and weave
	strafe_t -= dt
	if strafe_t <= 0.0: strafe_t = rng.randf_range(0.5, 1.4); strafe = -strafe if rng.randf() < 0.75 else 0.0
	if strafe == 0.0 and rng.randf() < 0.02: strafe = 1.0
	var on_alt := m.arena.on_point(f.global_position, m.point)
	if is_instance_valid(foe) and foe.alive and (m.open or m.mode == "range"):
		var v := (foe.global_position - f.global_position) * Vector3(1, 0, 1)
		var r := v.length(); v = v.normalized()
		var side := v.cross(Vector3.UP) * strafe
		var want: float = f.d.range
		if want < 5.0:   # brawlers close in when it is worth it
			if r < 14.0 and (on_alt or r < 8.0 or m.arena.on_point(foe.global_position, m.point)):
				dir = (v if r > want * 0.75 else Vector3.ZERO) + side * 0.45
				if f.d.fire.has("back") and f.has("hidden") and lvl > 0: dir = _round(v, r)
		elif r < want * 0.45: dir = -v * 0.8 + side
		elif on_alt or r < want * 1.1:
			dir = dir * (0.35 if on_alt or m.on[f.team] > 0 else 0.9) + side * 0.8
		if rng.randf() < 0.004 * (lvl + 1) and r < 15.0: c.jump = true
	if is_instance_valid(danger):   # step out of the storm, and hop over what hugs the ground
		if danger is Zone and danger.shape == "low" and danger.h < 1.5 and f.grounded: f.cmd.jump = true
		var away := (f.global_position - danger.global_position) * Vector3(1, 0, 1)
		dir = (away.normalized() if away.length() > 0.3 else f.right()) + dir * 0.3
	if SkyKits.waits(f): dir = Vector3.ZERO
	if dir.length() > 0.05:
		dir = dir.normalized()
		# do not strafe off the path into a wall
		if m.wall(f.global_position + Vector3.UP * 0.7, f.global_position + Vector3.UP * 0.7 + dir * 1.1): strafe = -strafe if strafe != 0.0 else 1.0
		dir = _edge(dir)
		c.move = Vector2(dir.dot(f.right()), dir.dot(f.facing()))
		if f.global_position.distance_to(last_at) < dt * 1.0: stuck += dt
		else: stuck = maxf(0.0, stuck - dt * 2.0)
		if stuck > 0.5: c.jump = true; repath = 0.0
		if stuck > 1.6: stuck = 0.0; post = Vector3.ZERO; strafe = -strafe
	_over(c)
	if (f.d.has("fly") or f.has("float")) and is_instance_valid(foe) and foe.alive and not (on_alt and m.on[f.team] <= 1):   # fight from the air, unless the altar needs him
		var low := m.wall(f.global_position + Vector3.UP * 0.3, f.global_position + Vector3.DOWN * 4.0) != {}
		if low or not f.grounded and f.velocity.y < -1.0: c.jump = true
	if lvl > 0 and f.dash_t < 0.04 and f.dash_t > -0.1 and f.can_fling() and f.hp > f.max_hp * 0.4 and f.global_position.distance_to(goal) > 12.0: c.jump = true   # out of a dash with a long way to go: fling
	slide_for -= dt
	if slide_for <= 0.0 and lvl > 0 and f.grounded and f.since_hurt < 0.5 and c.move.y > 0.7 and rng.randf() < dt * 0.9: slide_for = 0.7   # under fire on the run: go low
	c.slide = slide_for > 0.0
	last_at = f.global_position

func _edge(dir: Vector3) -> Vector3:   # nobody walks off a cliff in the middle of a fight
	if not m.arena.has_pits: return dir
	var at := f.global_position; var far := 0.9 + Vector2(f.velocity.x, f.velocity.z).length() * 0.1
	for turn: float in [0.0, 0.7, -0.7, 1.4, -1.4, 2.3, -2.3, PI]:
		var way_ := dir.rotated(Vector3.UP, turn)
		if not m.arena.pit(at + way_ * 0.7) and not m.arena.pit(at + way_ * far): 
			if turn != 0.0: strafe = -strafe; f.cmd.jump = false
			return way_
	return Vector3.ZERO

func _over(c: Cmd) -> void:   # thrown out over the dark: back to the nearest ground, with whatever helps
	if not m.arena.has_pits: return
	if f.grounded:
		if c.jump and m.arena.pit(f.global_position + Vector3(f.velocity.x, 0, f.velocity.z) * 0.6): c.jump = false
		return
	if not m.arena.pit(f.global_position + Vector3(f.velocity.x, 0, f.velocity.z) * 0.15): return
	var best := Vector3.INF; var here := m.arena.cell(f.global_position)
	for y in range(-4, 5): for x in range(-4, 5):
		if m.arena.at(here.x + x, here.y + y) in ["_", "#"]: continue
		var p := m.arena.pos(here.x + x, here.y + y)
		if best == Vector3.INF or p.distance_to(f.global_position * Vector3(1, 0, 1)) < best.distance_to(f.global_position * Vector3(1, 0, 1)): best = p
	if best == Vector3.INF: best = f.footing
	var to := ((best - f.global_position) * Vector3(1, 0, 1)).normalized()
	c.move = Vector2(to.dot(f.right()), to.dot(f.facing())); c.jump = f.d.has("fly") or f.has("float") or f.d.has("climb") or not c.jump
	if lvl > 0 and f.velocity.y < -1.0 and f.facing().dot(to) > 0.5: c.shift = true

func _gap_ahead() -> bool:   # would a dash end in the dark?
	if not m.arena.has_pits: return false
	var ways := [f.facing()]; var go := f.right() * f.cmd.move.x + f.facing() * f.cmd.move.y
	if go.length() > 0.3: ways.append(go.normalized())
	for w: Vector3 in ways: for r in 7: if m.arena.pit(f.global_position + w * (2.0 + r * 1.6)): return true
	return false

func _round(v: Vector3, r: float) -> Vector3:   # knives cut deeper from behind: walk round the foe instead of into its face
	var face := (foe.facing() * Vector3(1, 0, 1)).normalized()
	var spot := foe.global_position - face * 1.8
	if face.dot(v) > 0.6: return (spot - f.global_position) * Vector3(1, 0, 1) * (1.0 if r > 1.6 else 0.0)
	var turn := v.cross(Vector3.UP); turn *= signf(turn.dot(-face)) if absf(turn.dot(face)) > 0.05 else 1.0   # the shorter way round
	return v * clampf((r - 2.4) / 3.0, -0.3, 1.0) + turn * (0.9 if r < 7.0 else 0.35)

func _watch(dt: float) -> Vector3:   # with nobody in sight: look over the ways the others come by, one after another
	watch_t -= dt
	if watch_t <= 0.0:
		watch_t = rng.randf_range(1.2, 2.8)
		var home := m.arena.spawn_point(1 - f.team, 2, m.point) - eyes(); var far := atan2(-home.x, -home.z); var best := -1.0
		for i in 4:   # of a few glances the one that sees furthest
			var a := far + rng.randf_range(-1.3, 1.3); var d := Vector3(-sin(a), 0, -cos(a)); var hit := m.wall(eyes(), eyes() + d * 40.0); var long: float = 40.0 if hit.is_empty() else eyes().distance_to(hit.position)
			if long > best: best = long; watch = d
	return eyes() + watch * 10.0

func _aim(dt: float) -> void:
	err_t -= dt
	if err_t <= 0.0:
		err_t = rng.randf_range(0.18, 0.45)
		var w: float = WOBBLE[lvl]
		err = Vector2(rng.randfn(0, w), rng.randfn(0, w * 0.7))
	var c := f.cmd
	var to: Vector3; var resting := false
	var mark: Fighter = foe
	if is_instance_valid(bait): mark = null
	if hurt_friend and is_instance_valid(hurt_friend) and hurt_friend.alive and _mends(): mark = hurt_friend
	if mark and is_instance_valid(mark) and mark.alive:
		var w: Dictionary = f.d.fire
		var r := mark.center().distance_to(eyes())
		to = mark.head_pos() if w.has("crit") and lvl == 2 and r < 18.0 and f.hero in ["atalanta", "hyacinthus"] else mark.chest()
		if w.has("speed") and mark.team != f.team:
			var t: float = r / w.speed
			to += mark.velocity * Vector3(1, 0.3, 1) * t * [0.5, 0.8, 1.0][lvl]
			if w.get("grav", 0.0) > 0.0: to.y += 0.5 * w.grav * t * t
			if f.hero == "atalanta": to.y += 0.5 * 5.0 * t * t
	elif is_instance_valid(bait): to = bait.center()
	elif wi < way.size() and ((way[wi] - f.global_position) * Vector3(1, 0, 1)).length() > 1.0: to = Vector3(way[wi].x, eyes().y, way[wi].z) + ((way[wi] - f.global_position) * Vector3(1, 0, 1)).normalized() * 6.0; watch_t = 0.0
	else: resting = true; to = _watch(dt)
	var v := to - eyes()
	var yaw := atan2(-v.x, -v.z) + (err.x if mark else 0.0)
	var pitch := atan2(v.y, Vector2(v.x, v.z).length()) + (err.y if mark else 0.0)
	var k: float = TURN[lvl] * dt * (0.4 if resting else 1.0)   # nobody whips round to look at nothing
	var dy := wrapf(yaw - c.yaw, -PI, PI)
	c.yaw = wrapf(c.yaw + clampf(dy * minf(1.0, k * 1.6), -k, k), -PI, PI)
	c.pitch += clampf((pitch - c.pitch) * minf(1.0, k * 1.6), -k, k)
	var dir := Vector3(-sin(c.yaw) * cos(c.pitch), sin(c.pitch), -cos(c.yaw) * cos(c.pitch))
	c.aim_at = eyes() + dir * maxf(v.length(), 3.0)

func _mends() -> bool:   # does this healer need to look at friends to heal them?
	if f.d.fire.has("heal") or f.hero == "persephone": return true
	return f.hero in ["ah_puch", "khepri", "arachne"] and f.cds.alt <= 0.0

func _press(k: String) -> void:
	if k == "shift" and _gap_ahead(): return
	if tap.get(k, 0.0) <= 0.0 and rng.randf() < SKILL[lvl]: f.cmd.set(k, true)
	if tap.get(k, 0.0) <= 0.0: tap[k] = 0.35 + rng.randf() * 0.4

var lull := 0.0
func _fight(dt: float) -> void:
	var c := f.cmd
	for k in ["fire", "alt", "shift", "e", "q", "reload", "melee"]:
		c.set(k, false); tap[k] = tap.get(k, 0.0) - dt
	if m.state != Match.PLAY or not m.open and foe == null: return
	var up: bool = foe != null and is_instance_valid(foe) and foe.alive
	var r := foe.center().distance_to(eyes()) if up else 999.0
	var dir := (c.aim_at - eyes()).normalized()
	var on_it := up and dir.dot((foe.center() - eyes()).normalized()) > cos(atan2(foe.d.r + 0.45, maxf(r, 1.0)))
	var ready: bool = seen_for > REACT[lvl]
	var weak := f.hp / f.max_hp
	var w: Dictionary = f.d.fire
	var near_foes := 0; var foes_10 := 0
	for o in m.foes(f.team):
		var q: float = o.global_position.distance_to(f.global_position)
		if q < 6.0: near_foes += 1
		if q < 12.0 and m.sees(eyes(), o.center()): foes_10 += 1
	var friends_low := 0; var friends_10 := 0
	for o in m.friends(f.team):
		if o.global_position.distance_to(f.global_position) < 12.0:
			friends_10 += 1
			if o.hp / o.max_hp < 0.65: friends_low += 1
	if is_instance_valid(bait) and not (hurt_friend and _mends()):
		var v: Vector3 = bait.center() - eyes()
		c.fire = dir.dot(v.normalized()) > 0.985 and v.length() < w.get("reach", 20.0) + 0.6 and (f.hero != "atalanta" or f.draw < 0.95)
		return
	# primary
	var reach: float = w.get("reach", w.get("beam", 0.0) if w.has("beam") else w.get("speed", 40.0) * w.get("life", 1.0))
	if up and ready and on_it and r < minf(reach + 0.6, 40.0): c.fire = true
	if f.has("hidden") and w.has("back") and up and r < 9.0 and foe.facing().dot((foe.global_position - f.global_position).normalized()) < 0.45 and f.since_hurt > 0.5: c.fire = false   # unseen: get behind first
	if f.hero == "atalanta": c.fire = up and ready and not (f.draw > (0.98 if r > 9.0 else 0.6) and on_it) or (f.draw > 0.0 and not on_it)
	if w.has("heal") and hurt_friend and dir.dot((hurt_friend.center() - eyes()).normalized()) > 0.97: c.fire = true
	lull = 0.0 if up else lull + dt   # nobody about: fill up before the next fight, as anyone would
	if not up and f.ammo < w.get("ammo", 0) * (0.4 if lull < 1.6 else 0.85): c.reload = true
	if on_it and ready and r < 2.5 + foe.d.r and f.melee_cd <= 0.0 and (not w.has("reach") or f.reloading > 0.0): _press("melee")
	var far_from_altar := f.global_position.distance_to(m.altar_at()) > 22.0
	var full := f.faith >= 100.0
	if f.hero in MoreKits.WHO:
		MoreKits.think(self, {"up": up, "r": r, "on_it": on_it, "ready": ready, "weak": weak, "near": near_foes, "foes": foes_10, "low": friends_low, "far": far_from_altar, "full": full})
		return
	match f.hero:
		"hades":
			if on_it and ready and r < 16.0: _press("alt")
			if foes_10 >= 2 or (weak < 0.5 and foes_10 >= 1): _press("e")
			if weak < 0.3 and up: _press("shift")
			if full and on_it and r < 14.0 and foes_10 >= 2: _press("q")
		"poseidon":
			if on_it and ready and r > 4.0 and r < 17.0: _press("alt")
			if up and (weak < 0.6 or friends_low >= 1) and r > 5.0: _press("e")
			if up and r < 9.0 and r > 3.0 or far_from_altar and not up: _press("shift")
			if full and foes_10 >= 2 and near_foes >= 1: _press("q")
		"achilles":
			c.alt = up and r > 5.0 and f.since_hurt < 1.5 and f.vars.shield > 40.0
			if up and on_it and r > 5.0 and r < 13.0 and ready: _press("shift")
			if up and on_it and r > 4.0 and ready: _press("e")
			if full and near_foes >= 1 and (weak < 0.55 or foes_10 >= 3): _press("q")
		"polyphemus":
			if up and on_it and r > 5.0 and ready: _press("alt")
			if up and r < 9.0 and r > 2.5: _press("shift")
			if weak < 0.6: _press("e")
			if full and near_foes >= 1 and foes_10 >= 2: _press("q")
		"hyacinthus":
			if on_it and ready and r < 20.0: _press("alt")
			if weak < 0.45 and near_foes >= 1 or far_from_altar and not up and f.cmd.move.y > 0.5: _press("shift")
			if up and r < 14.0: _press("e")
			if full and on_it and foes_10 >= 1: _press("q")
		"hun_batz":
			if up and r < 6.5 and on_it: _press("alt")
			if up and r > 9.0 and r < 20.0 and weak > 0.6 and on_it: _press("shift")
			if up and on_it and r < 16.0 and ready: _press("e")
			if full and foes_10 >= 2: _press("q")
		"zeus":
			if on_it and ready and r < 19.0: _press("alt")
			if weak < 0.45 and near_foes >= 1: _press("shift")
			if up and r < 21.0: _press("e")
			if full and on_it and foes_10 >= 2 or (full and up and m.overtime): _press("q")
			if f.vars.ult_t > 0.0: c.fire = false
		"atalanta":
			if on_it and r < 9.0: _press("alt")
			if near_foes >= 1 and weak < 0.8: _press("shift")
			if up and r < 16.0 and foes_10 >= 2: _press("e")
			if full and on_it: _press("q")
		"medusa":
			if on_it and ready and r < 17.0: _press("alt")
			if weak < 0.5 and near_foes >= 1 or far_from_altar and not up: _press("shift")
			if m.arena.on_point(f.global_position, m.point) and (up or m.owner_team == f.team): _press("e")
			if full and on_it and foes_10 >= 2: _press("q")
		"camazotz":
			if on_it and ready and r < 11.0 and (weak < 0.75 or foe.hp < 90.0): _press("alt")
			if near_foes >= 1 and weak < 0.55 or far_from_altar and not up: _press("shift")
			if up and r < 13.0 and on_it: _press("e")
			if full and up and r < 9.0 and foes_10 >= 2: _press("q")
		"persephone":
			c.alt = hurt_friend != null and (weak > 0.35 or not up)
			if up and near_foes >= 1 and weak < 0.5: _press("shift")
			if up and on_it and r < 16.0 and ready: _press("e")
			if full:
				var fallen := 0
				for o in m.fighters:
					if o.team == f.team and not o.alive and o.time_dead < 8.0 and o.footing.distance_to(f.global_position) < 17.0: fallen += 1
				if fallen >= 2 or (fallen >= 1 and (m.friends(f.team).size() <= 3 or m.overtime)): _press("q")
		"ah_puch":
			if hurt_friend: _press("alt")
			if near_foes >= 1 and f.since_hurt < 0.7: _press("shift")
			var rotting := 0
			for o in m.foes(f.team):
				if o.has("rot") and o.st.rot[0] < 2.6: rotting += 1
			if rotting >= 2 or (rotting >= 1 and friends_low >= 1): _press("e")
			if full and up and r < 18.0 and (foes_10 >= 2 or friends_low >= 2): _press("q")
		"pythia":
			if (hurt_friend and hurt_friend.since_hurt < 1.0) or weak < 0.5: _press("alt")
			if near_foes >= 1 and weak < 0.6: _press("shift")
			if friends_low >= 2 or (friends_low >= 1 and foes_10 >= 1): _press("e")
			if full and friends_low >= 2 and foes_10 >= 1: _press("q")
		"siren":
			if friends_low >= 1: _press("alt")
			if near_foes >= 1 and weak < 0.6 or far_from_altar and not up: _press("shift")
			if on_it and ready and r < 18.0 and foe.hp > 120.0: _press("e")
			if full and foes_10 >= 2: _press("q")
