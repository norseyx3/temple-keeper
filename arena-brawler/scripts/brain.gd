class_name Brain
extends RefCounted
## Plays one champion. It only fills in what a person would: where to walk, where to point, what to press.
var b: Body
var sim: Sim
var skill := 1                   # 0 gentle, 1 fair, 2 fierce
var think := 0.0
var target: Body
var spotted: Array[Body] = []       # the foes in sight: it knows no more than a person would
var mind := {}                   # id -> [where they were last seen, when]
var trail := Vector2.INF         # where to go looking
var roam := Vector2.INF
var walk := Vector2.ZERO
var hasty := false               # getting out of the way of something
var side := 1.0
var side_t := 0.0
var err := Vector2.ZERO
var focus := -1                  # the foe a friend called out
var runs := false                # never fights, only flees
var stay := false                # practice: stand still
var aim_at := Vector2.ZERO
var saving := true               # spend on small things, or wait for the ultimate
const REACT := [0.42, 0.22, 0.11]
const MISS := [1.5, 0.65, 0.22]
const DODGE := [0.15, 0.5, 0.85]

func _init(who: Body, s: Sim, level: int) -> void: b = who; sim = s; skill = level; think = randf() * 0.2

func tick(dt: float) -> void:
	if stay or not b.alive or sim.state in [Sim.BOON, Sim.DONE]: b.cmd.move = Vector2.ZERO; return
	think -= dt; side_t -= dt
	if side_t <= 0.0: side = -side if sim.rng.randf() < 0.7 else side; side_t = sim.rng.randf_range(0.9, 2.2)
	if think <= 0.0:
		think = REACT[skill] * sim.rng.randf_range(0.7, 1.3)
		_look(); _pick()
		if runs: target = null; _run(); b.cmd.move = walk; return
		_walk()
		err = Vector2.from_angle(sim.rng.randf() * TAU) * sim.rng.randf() * MISS[skill]
		if sim.state == Sim.FIGHT: _act()
	b.cmd.move = _step(b.cmd.move, dt)
	if target and target.alive: _point(b.cast.get("slot", "m1"))
	elif sim.state == Sim.READY: b.cmd.aim = sim.map.orb
	elif b.poke_t > 0.0: b.cmd.aim = b.poke                                  # struck from out of sight: turn to it
	elif b.cast or int(b.cmd.press): pass
	elif trail != Vector2.INF and b.pos.distance_to(trail) > 1.0: b.cmd.aim = trail
	else: b.cmd.aim = b.pos + (walk if walk else b.face).rotated(sin(sim.time * 2.3 + b.id * 1.7) * 1.1) * 6.0   # look about while walking

func _step(was: Vector2, dt: float) -> Vector2:   # feet turn in a curve, not on the spot; quicker when something is about to land
	if walk.length() < 0.1 or was.length() < 0.1: return walk
	return Vector2.from_angle(rotate_toward(was.angle(), walk.angle(), dt * (22.0 if hasty else 11.0))) * walk.length()

func _look() -> void:
	spotted.assign(sim.foes(b).filter(func(o): return sim.shown(b, o) and not (o.has("hide") and o.pos.distance_to(b.pos) > 2.5)))
	for o in spotted: mind[o.id] = [o.pos + o.vel * 0.5, sim.time]
	var word: Dictionary = sim.marks[b.team]; var fresh: bool = not word.is_empty() and word.by != b.id and sim.time - word.t < 5.0   # a friend called something out
	if fresh and word.foe >= 0 and not sim.bodies[word.foe] in spotted: mind[word.foe] = [word.pos, word.t]
	focus = word.foe if fresh else -1; trail = Vector2.INF; var best := 1e9
	for id in mind.keys():
		var o := sim.bodies[id]; var m: Array = mind[id]
		if not o.alive or sim.time - m[1] > 6.0 or m[1] > sim.time or (not o in spotted and sim.lit(b, m[0])): mind.erase(id); continue
		if m[0].distance_to(b.pos) < best: best = m[0].distance_to(b.pos); trail = m[0]
	if fresh and sim.bodies[word.by].human and word.pos.distance_to(b.pos) > 2.0: trail = word.pos
	if trail == Vector2.INF and b.poke_t > 0.0: trail = b.poke
	if trail == Vector2.INF:   # go and help a friend who is in it
		for f in sim.friends(b): if f != b and (f.cast or f.poke_t > 0.0) and f.pos.distance_to(b.pos) > 5.0: trail = f.pos + f.face * 2.5
	if trail != Vector2.INF: roam = Vector2.INF
	_warn()
	if roam == Vector2.INF or b.pos.distance_to(roam) < 2.0:
		var l: Array = sim.map.cups + sim.map.altars + ([sim.map.orb] as Array[Vector2]); l.append(sim.map.spawns[1 - b.team][0]); l.append(sim.map.spawns[1 - b.team][-1]); roam = l[sim.rng.randi() % l.size()]

func _warn() -> void:   # tell a person about a foe near them whom they can't see
	if sim.shared or sim.state != Sim.FIGHT or b.mark_t > 0.0: return
	var last: Dictionary = sim.marks[b.team]
	for o in spotted:
		if last and sim.time - last.t < (9.0 if last.foe == o.id else 4.0): continue
		if sim.friends(b).any(func(f): return f.human and f != b and f.pos.distance_to(o.pos) < 9.0 and not sim.shown(f, o)): sim.mark(b, o.pos); return

func _point(slot: String) -> void:
	if aim_at != Vector2.ZERO and slot != "m1": b.cmd.aim = aim_at; return
	b.cmd.aim = _lead(target, b.abil[slot])

func _lead(t: Body, a: Dictionary) -> Vector2:
	var v: float = a.get("speed", 0.0); var wait: float = b.cast.get("t", a.get("cast", 0.0)) + a.get("delay", 0.0)
	if a.kind == "shot" and v > 0.0: wait += b.pos.distance_to(t.pos) / v
	var at: Vector2 = t.pos + t.vel * wait * [0.3, 0.7, 0.95][skill] + err * minf(1.0, b.pos.distance_to(t.pos) / 6.0)
	if a.get("shape", "") == "ring": at -= (t.pos - b.pos).normalized() * (a.rad + a.hole) * 0.5   # a ring is empty in the middle
	return at

func _pick() -> void:
	var best: Body = null; var score := 1e9
	for o in spotted:
		var s := o.pos.distance_to(b.pos) + o.hp * 0.025 + (0.0 if sim.map.clear(b.pos, o.pos) else 4.0) + (6.0 if o.untouchable() else 0.0) + (3.0 if o.has("counter") else 0.0) - (1.5 if o == target else 0.0) - (3.0 if o.id == focus else 0.0)
		if o.d.role == "Support": s -= 1.0
		if s < score: score = s; best = o
	target = best

func _danger() -> Vector2:   # step out of marked ground and out of the way of shots
	var out := Vector2.ZERO
	if sim.rng.randf() > DODGE[skill]: return out
	for z in sim.zones:
		if z.team == b.team or z.a.get("trap", false) or z.a.get("wall", false) or z.a.get("look", "") in ["nest", "jorm", "turret", "blade", "scorpion"]: continue
		var v: Vector2 = b.pos - z.pos
		if Form.out(z.a, z.rad, z.side, v) < b.r + 0.3:
			var way := Form.away(z.a, z.rad, z.side, v); out += (way if way else Vector2.RIGHT.rotated(b.id)) * 2.0
	for s in sim.shots:
		if s.team == b.team or s.a.get("dmg", 0.0) <= 0.0 or not sim.lit(b, s.pos, 0.4): continue
		var v: Vector2 = b.pos - s.pos; var ahead: float = v.dot(s.dir)
		if ahead < 0.0 or ahead > s.a.speed * 0.55: continue
		var off: Vector2 = v - s.dir * ahead
		if off.length() < s.rad + b.r + 0.35: out += (off.normalized() if off.length() > 0.05 else s.dir.orthogonal() * side) * 1.6
	return out

func _run() -> void:   # someone who only wants to get away: to whichever place they are furthest from
	var best := -1e9; var to := sim.map.orb; hasty = false
	for p: Vector2 in (sim.map.cups + sim.map.altars + sim.map.spawns[0] + sim.map.spawns[1]):
		var s := -0.45 * b.pos.distance_to(p); var way := sim.map.toward(b.pos, p)
		for f in sim.foes(b): s += minf(f.pos.distance_to(p), 16.0); s -= 14.0 * maxf(0.0, way.dot((f.pos - b.pos).normalized())) if f.pos.distance_to(b.pos) < 7.0 else 0.0
		if s > best: best = s; to = p
	walk = sim.map.toward(b.pos, to); aim_at = Vector2.ZERO
	if walk: b.cmd.aim = b.pos + walk * 5.0
	for f in sim.foes(b):
		if f.pos.distance_to(b.pos) < 4.0 and sim.rng.randf() < [0.1, 0.25, 0.5][skill] and b.cast.is_empty() and not b.helpless() and sim.state == Sim.FIGHT: aim_at = b.pos + (walk if walk else (b.pos - f.pos).normalized()) * 5.0; _press("space", aim_at)

func _walk() -> void:
	var go := Vector2.ZERO; var map := sim.map
	var out := _danger(); hasty = out != Vector2.ZERO
	var late := sim.state == Sim.FIGHT and sim.clock > sim.close_at - 6.0
	if late and b.pos.distance_to(map.orb) > maxf(2.0, sim.ring - 3.0): go = map.toward(b.pos, map.orb)
	else:
		var hurt := b.hp / b.max_hp
		var cup := Vector2.INF
		if b.hp < b.cap - 10.0:
			for c in sim.cups: if c.t <= 0.0 and c.pos.distance_to(b.pos) < (9.0 if hurt < 0.5 else 4.0) and (cup == Vector2.INF or c.pos.distance_to(b.pos) < cup.distance_to(b.pos)): cup = c.pos
		var altar := Vector2.INF   # a side altar is worth a walk when nobody is near, and worth staying at once it is nearly won
		if b.energy <= b.full - 15.0 and skill > 0:
			for a in sim.altars:
				var d := b.pos.distance_to(a.pos); var foe := target.pos.distance_to(a.pos) if target else 99.0
				var rival := sim.friends(b).any(func(f): return f != b and f.pos.distance_to(a.pos) < d)   # a friend is nearer
				if a.t < 1.5 and not rival and d < (7.0 if target else 13.0) and foe > (3.0 if a.by == b.team and a.k > 0.5 else 8.0) and (sim.orb.hp <= 0.0 or b.pos.distance_to(sim.orb.pos) > d) and (altar == Vector2.INF or d < b.pos.distance_to(altar)): altar = a.pos
		if cup != Vector2.INF: go = map.toward(b.pos, cup)
		elif altar != Vector2.INF: go = map.toward(b.pos, altar) if b.pos.distance_to(altar) > Sim.ALTAR_R * 0.45 else Vector2.ZERO
		elif target:
			var v := target.pos - b.pos; var d := v.length(); var seen := map.clear(b.pos, target.pos)
			var near: float = b.d.near
			if map.blocked(b.pos + v.orthogonal().normalized() * side * 0.9, b.r): side = -side; side_t = maxf(side_t, 0.8)   # a wall that way: go round the other way
			if b.d.role in ["Tank", "Fighter"]:
				var spent: bool = hurt < 0.3 and target.hp > b.hp and skill > 0
				go = map.toward(b.pos, target.pos) if d > near * 0.8 or not seen else v.orthogonal().normalized() * side * 0.8
				if spent and d < 5.0: go = _away(v)
			elif not seen: go = map.toward(b.pos, target.pos)
			elif d > near + 1.5: go = map.toward(b.pos, target.pos) + v.orthogonal().normalized() * side * 0.4
			elif d < near * 0.62: go = _away(v) + v.orthogonal().normalized() * side * 0.5
			else: go = v.orthogonal().normalized() * side
			if target.has("styx") and (target.face.dot(-v.normalized()) > -0.3): go = map.toward(b.pos, map.spot(target.pos + (-target.face).rotated(side * 0.5) * clampf(near, 1.5, 4.0), b.r))   # nothing gets through from the front: round to the back
			if sim.orb.hp > 0.0 and d > 4.0 and b.pos.distance_to(sim.orb.pos) < 7.0 and b.d.role in ["Tank", "Fighter"] and hurt > 0.4: go = map.toward(b.pos, sim.orb.pos)
			if b.d.role == "Support":   # stay by friends
				for f in sim.friends(b): if f != b and f.pos.distance_to(b.pos) > 8.0: go += (f.pos - b.pos).normalized() * 0.7
		elif trail != Vector2.INF and hurt > 0.25: go = map.toward(b.pos, trail)
		elif sim.orb.hp > 0.0: go = map.toward(b.pos, sim.orb.pos)
		elif hurt < 0.4 and b.d.role != "Support": go = Vector2.ZERO
		else: go = map.toward(b.pos, roam)
	walk = (go + out).limit_length(1.0)
	if walk and (map.blocked(b.pos + walk.normalized() * 0.7, b.r * 0.8) or sim.bar(b, b.pos + walk.normalized() * 0.7)):   # slide along what is in the way
		for a in [0.6, -0.6, 1.2, -1.2, 1.9, -1.9]:
			if not map.blocked(b.pos + walk.normalized().rotated(a) * 0.7, b.r * 0.8) and not sim.bar(b, b.pos + walk.normalized().rotated(a) * 0.7): walk = walk.rotated(a); break

func _away(v: Vector2) -> Vector2:   # backwards, but toward the middle rather than into a corner
	var back := -v.normalized()
	return (back + (sim.map.orb - b.pos).normalized() * (0.7 if b.pos.distance_to(sim.map.orb) > 9.0 else 0.0)).normalized()

func _press(s: String, at := Vector2.ZERO) -> void:
	if b.cost(s) > 0.0: saving = sim.rng.randf() < 0.6
	b.cmd.press |= 1 << Body.SLOTS.find(s); aim_at = at
	if at != Vector2.ZERO: b.cmd.aim = at

func _act() -> void:
	if b.helpless() or b.move: return
	aim_at = Vector2.ZERO if b.cast.is_empty() else aim_at
	if b.cast and b.cast.slot != "m1": return
	if target and target.has("counter") and b.cast and skill > 0 and sim.rng.randf() < 0.5: b.cmd.cancel = true; return
	var hurt := b.max_hp - b.hp; var d := target.pos.distance_to(b.pos) if target else 99.0
	var seen := target != null and sim.map.clear(b.pos, target.pos)
	var safe := target != null and not target.untouchable() and not target.has("aegis") and not target.has("block")
	var close := 0
	for o in spotted: if o.pos.distance_to(b.pos) < 3.0: close += 1
	var order := ["f", "ex1", "ex2", "r", "e", "m2", "q", "space"]
	if skill == 0: order.shuffle()
	for s: String in order:
		if not sim.can(b, s): continue
		var a: Dictionary = b.abil[s]
		if s in ["ex1", "ex2", "r"] and skill > 0 and saving and b.hp > b.max_hp * 0.3: continue   # keeping it for the ultimate
		if skill == 0 and sim.rng.randf() < 0.5: continue
		match a.get("use", ""):
			"hit":
				if not (target and safe): continue
				var far: float = a.range * (0.92 if a.kind == "shot" else 1.0) + (a.get("rad", 0.0) * 0.5 if a.kind != "shot" else 0.0)
				if a.has("far"): far = a.far
				if d > far or (a.kind == "shot" and not seen): continue
				if s == "f" and target.hp < 25.0: continue
				_press(s, _lead(target, a)); return
			"hit_close":   # a sweep: a foe in reach, or something of theirs on the floor
				if (target and safe and d < a.reach) or (a.get("clears", false) and sim.zones.any(func(z): return z.team != b.team and z.delay <= 0.0 and not z.a.get("follow", false) and z.pos.distance_to(b.pos) < a.reach)): _press(s, target.pos if target and d < a.reach else b.cmd.aim); return
			"line":
				if d < a.reach and seen and safe and d > 1.0: _press(s, _lead(target, a)); return
			"engage_self":
				if target and d > 3.0 and d < 8.0: _press(s); return
			"near":
				if d < a.get("rad", a.get("reach", 3.0)) * 0.8 and safe: _press(s); return
			"close":
				if d < a.range + 0.8 and seen and safe: _press(s, target.pos); return
			"engage":
				if d > 2.6 and d < a.range + 1.5 and safe and (b.hp > b.max_hp * 0.3 or target.hp < 40): _press(s, _lead(target, {"kind": "", "cast": 0.3})); return
				if hurt > b.max_hp * 0.7 and d < 3.0: _press(s, b.pos + _away(target.pos - b.pos) * 7.0); return
			"escape":
				if close > 0 and (hurt > 40.0 or not b.d.role in ["Tank", "Fighter"]) and sim.rng.randf() < 0.7:
					var way := _away(target.pos - b.pos) if target else Vector2.UP
					walk = way; b.cmd.move = way; _press(s, b.pos + way * 7.0); return
			"peel":
				if b.d.role in ["Tank", "Fighter"] and a.get("push", 0.0) >= 3.0 and b.hp > b.max_hp * 0.4: continue   # no sense throwing away what you came for
				if target and d < a.get("rad", a.get("reach", 3.0)) and safe: _press(s, target.pos); return
			"guard", "counter":
				if (close > 0 or _incoming()) and hurt > 8.0 and sim.rng.randf() < 0.6: _press(s); return
			"trade":   # someone hurt, and friends of mine to receive them
				if target and safe and seen and d > 3.5 and d < a.range and sim.friends(b).any(func(f): return f != b and f.pos.distance_to(b.pos) < 4.0) and close == 0: _press(s, target.pos); return
			"harvest":
				var n := 0
				for o in spotted: if o.has("rot") and o.st.rot.t < 2.2 and o.pos.distance_to(b.pos) < a.range: n += 1
				if n: _press(s); return
			"mend", "guard_friend":
				var best: Body = null
				for f in sim.friends(b):
					if f.pos.distance_to(b.pos) > a.range: continue
					var need: float = f.cap - f.hp if a.use == "mend" else (f.max_hp - f.hp) * (1.0 if f.st.keys().any(func(k): return k in Body.HARD or k in ["root", "burn"]) or f.hp < f.max_hp * 0.6 else 0.0)
					if need > (a.heal * 0.7 if a.use == "mend" else 20.0) and (best == null or need > best.cap - best.hp): best = f
				if best: _press(s, best.pos); return
			"watch":   # worth knowing where they are when some are out of sight and the fight is near
				if spotted.size() < sim.foes(b).size() and (target or trail != Vector2.INF) and sim.rng.randf() < 0.4: _press(s); return
			"recall":   # worth it when the blades would fly through somebody
				var n := 0
				for z in sim.zones: if z.by == b.id and z.a.has("blade"): for o in spotted: if MapData.near_seg(o.pos, z.pos, b.pos) < 0.7: n += 1
				if n >= 2 + skill: _press(s); return
			"join":
				for f in sim.friends(b):
					var gap := f.pos.distance_to(b.pos)
					if f == b or gap > (a.far if f.hero == b.d.get("pair", "") else a.range) or gap < 3.0: continue
					var fight := spotted.any(func(o): return o.pos.distance_to(f.pos) < 3.5)
					if fight and (f.hp < f.max_hp * 0.7 or close == 0): _press(s, f.pos); return
			"undo":   # when the last three seconds went badly
				if not b.trace.is_empty() and b.trace[0][1] > b.hp + 35.0 and (close > 0 or hurt > 90.0 or skill == 0): _press(s); return
			"rescue":
				for f in sim.friends(b): if f != b and f.hp < f.max_hp * 0.45 and f.pos.distance_to(b.pos) < a.range and f.pos.distance_to(b.pos) > 4.0 and close == 0: _press(s, f.pos); return
			"mend_all":
				var need := 0.0; var at := Vector2.ZERO; var n := 0
				for f in sim.friends(b): if f.pos.distance_to(b.pos) < a.get("range", a.get("rad", 6.0)): need += (f.max_hp - f.hp if a.get("full", false) else f.cap - f.hp); at += f.pos; n += 1
				if need > (110.0 if s == "f" else 26.0) or s == "f" and b.hp < 60.0: _press(s, at / n if n else b.pos); return
	# --- the main attack
	var m: Dictionary = b.abil.m1
	var reach: float = m.get("reach", m.get("range", 9.0) * 0.95)
	if sim.orb.hp > 0.0 and b.pos.distance_to(sim.orb.pos) < reach and (d > reach or not seen or (sim.orb.hp < 30.0 and skill > 0)) and sim.map.clear(b.pos, sim.orb.pos): _press("m1", sim.orb.pos)
	elif target and seen and safe and d < reach + (0.7 if m.kind == "swing" else 0.0): _press("m1")

func _incoming() -> bool:
	for s in sim.shots: if s.team != b.team and sim.lit(b, s.pos, 0.4) and s.pos.distance_to(b.pos) < 4.0 and (b.pos - s.pos).normalized().dot(s.dir) > 0.9: return true
	return false
