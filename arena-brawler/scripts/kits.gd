class_name Kits
## What each kind of ability does. The numbers are in heroes.gd.

const BLADE := {"kind": "zone", "blade": true, "rad": 0.35, "life": 6.0, "look": "blade", "quiet": true}   # moonlight left lying on the ground

static func reach_point(sim: Sim, b: Body, far: float) -> Vector2:
	return b.pos + (Vector2(b.cmd.aim) - b.pos).limit_length(far)

static func pick_friend(sim: Sim, b: Body, far: float) -> Body:   # the friend nearest the cursor; yourself when nobody is near it
	var best := b; var d: float = Vector2(b.cmd.aim).distance_to(b.pos)
	for o in sim.friends(b):
		var x: float = o.pos.distance_to(b.cmd.aim)
		if x < d and o.pos.distance_to(b.pos) <= far: best = o; d = x
	return best

static func set_off(sim: Sim, b: Body, slot: String, a: Dictionary) -> void:   # leaps, blinks and dashes; a guest's own screen does this before the host has answered
	if a.kind == "dash":
		var way: Vector2 = b.cmd.move if Vector2(b.cmd.move).length() > 0.1 and not a.has("dmg") else b.aim_dir()
		b.move = {"kind": "dash", "dir": way.normalized(), "left": a.range, "a": a, "hit": [], "safe": a.get("safe", false), "slot": slot}; b.face = way.normalized()
	else: b.move = {"kind": a.kind, "from": b.pos, "to": sim.map.spot(reach_point(sim, b, a.range), b.r), "t": 0.0, "all": a.get("time", 0.45 if a.kind == "leap" else 0.08), "a": a, "slot": slot}

static func go(sim: Sim, b: Body, slot: String, a: Dictionary) -> void:
	var dir := b.face
	if a.has("snd") and a.get("delay", 0.0) <= 0.0: sim.snd(a.snd, b.pos)
	for x in a.get("own", []): sim.status(b, x[0], x[1], x[2] if x.size() > 2 else 0.0, b)
	if a.has("leave") and not a.kind in ["leap", "blink"]: sim.zone(b, a.leave, b.pos)
	if a.has("rewind"): for k in Body.SLOTS: if k != slot: b.cd[k] = maxf(0.0, b.cd[k] - a.rewind)
	if a.has("gust"):   # friends close by share it
		sim.say("gust", b.pos, [5.0, b.team])
		for o in sim.friends(b): if o != b and o.pos.distance_to(b.pos) < 5.0: for x in a.gust: sim.status(o, x[0], x[1], x[2] if x.size() > 2 else 0.0, b)
	if a.has("stream"): b.stream = {"a": a, "left": a.stream[0], "gap": a.stream[1], "t": 0.0, "slot": slot}; return
	if a.has("undo"): _undo(sim, b, slot)
	match a.kind:
		"swing": swing(sim, b, slot, a, dir)
		"nova":
			var way := Form.turned(a, dir); sim.say("nova", b.pos, [a.rad, a.get("col", b.d.color), b.team, a.get("n", 0), way.angle(), b.id, Bursts.way(a)])
			for t in sim.bodies: if t.alive and Form.out(a, a.rad, way, t.pos - b.pos) < t.r * 0.5: sim.touch(b, t, a, (t.pos - b.pos).normalized())
			if a.get("clears", false): sim.sweep(b, func(p, r): return p.distance_to(b.pos) < a.rad + r)
			if Form.out(a, a.rad, way, sim.orb.pos - b.pos) < 0.0: sim.hit_orb(b, a.get("dmg", 0.0))
		"shot": fan(sim, b, a, dir)
		"call":   # something comes running from the far end of the lane, back to whoever called
			var far := b.pos + dir * minf(a.range, maxf(5.0, Vector2(b.cmd.aim).distance_to(b.pos) + 3.0)); var s := sim.shot(b, a, -dir, far); s.left = far.distance_to(b.pos) + 12.0; sim.say("dust", far)
		"lob": sim.zone(b, a, reach_point(sim, b, a.range))
		"zone": sim.zone(b, a, b.pos if a.get("here", false) else (b.pos + dir * 1.6 if a.get("wall", false) else reach_point(sim, b, a.range)))
		"friend":
			var t := pick_friend(sim, b, a.range)
			if t == b or not a.has("speed"): sim.touch(b, t, a, dir)
			else: sim.shot(b, a, dir, Vector2.INF, t.id)
			if a.get("both", false) and t != b: sim.touch(b, b, a, dir); sim.say("beam", t.pos, [b.pos, b.d.color, b.team])
			if a.get("everyone", false): for o in sim.friends(b): if o != t and o.pos.distance_to(b.pos) < a.range: sim.shot(b, a, dir, Vector2.INF, o.id)
		"self": sim.touch(b, b, a, dir)
		"leap", "blink":
			if a.has("leave"): go(sim, b, slot, a.leave)
			set_off(sim, b, slot, a)
			sim.say("dust", b.pos)
		"dash":
			set_off(sim, b, slot, a)
			for o in sim.friends(b):   # whoever is close enough comes along
				if o == b or not a.has("take") or o.pos.distance_to(b.pos) > a.take or not o.move.is_empty(): continue
				o.cast = {}; o.move = {"kind": "dash", "dir": b.move.dir, "left": a.range, "a": {"speed": a.speed, "rider": b.id, "seat": (o.pos - b.pos).limit_length(1.1)}, "hit": [], "safe": true, "slot": ""}; sim.say("dust", o.pos)
		"chain": chain(sim, b, a)
		"join":   # fly to a friend; further, to the one you are paired with
			var best: Body = null
			for o in sim.friends(b):
				if o == b or o.pos.distance_to(b.pos) > (a.far if o.hero == b.d.get("pair", "") else a.range): continue
				if best == null or o.pos.distance_to(b.cmd.aim) < best.pos.distance_to(b.cmd.aim): best = o
			var at := reach_point(sim, b, a.range * 0.6) if best == null else best.pos + (b.pos - best.pos).limit_length(1.0)
			b.move = {"kind": "leap", "from": b.pos, "to": sim.map.spot(at, b.r), "t": 0.0, "all": a.time, "a": a, "slot": slot}; sim.say("dust", b.pos)
		"recall":   # everything left lying about flies back through whoever is in the way
			var blade: Dictionary = a.blade.duplicate(); blade["tally"] = {}
			for i in range(sim.zones.size() - 1, -1, -1):
				var z: Dictionary = sim.zones[i]
				if z.by != b.id or not z.a.has("blade"): continue
				var back: Vector2 = b.pos - z.pos; var one := blade.duplicate(); one["range"] = back.length() + 0.5; sim.shot(b, one, back.normalized(), z.pos)
				sim.ev.append(["gone", z.id]); sim.zones.remove_at(i)
		"seed":
			if b.seed_at != Vector2.INF:
				sim.say("petals", b.pos, b.d.color); b.move = {"kind": "blink", "from": b.pos, "to": b.seed_at, "t": 0.0, "all": 0.12, "a": {"land": {"kind": "self", "heal": a.heal}}, "slot": slot}; b.seed_at = Vector2.INF
			else:
				b.seed_at = b.pos; sim.zone(b, {"kind": "zone", "life": a.life, "rad": 0.6, "seed": true, "every": 9.0}, b.pos)
				var way: Vector2 = b.cmd.move if Vector2(b.cmd.move).length() > 0.1 else dir
				b.move = {"kind": "dash", "dir": way.normalized(), "left": a.range, "a": {"speed": 17.0}, "hit": [], "safe": true, "slot": slot}
		"harvest":
			for t in sim.foes(b):
				if not t.has("rot") or t.pos.distance_to(b.pos) > a.range: continue
				sim.say("beam", t.pos, [b.pos, b.d.color, b.team]); sim.say("burst", t.pos, b.d.color); t.st.erase("rot"); sim.touch(b, t, a, (t.pos - b.pos).normalized())
				for o in sim.friends(b): if o.pos.distance_to(b.pos) < a.range: sim.heal(o, a.each, b)
		"swap":   # trade places with the foe nearest the cursor
			var t: Body = null
			for o in sim.foes(b): if o.pos.distance_to(b.pos) < a.range and not o.untouchable() and not o.has("hide") and sim.map.clear(b.pos, o.pos) and (t == null or o.pos.distance_to(b.cmd.aim) < t.pos.distance_to(b.cmd.aim)): t = o
			if t == null: b.energy = minf(b.room(), b.energy + a.get("cost", 0.0)); return   # nobody to deal with: nothing is owed
			sim.say("beam", t.pos, [b.pos, b.d.color, b.team])
			if sim.touch(b, t, a, dir) and t.alive and not t.has("steady"):
				var mine := b.pos; var theirs := t.pos; t.cast = {}
				t.move = {"kind": "blink", "from": theirs, "to": sim.map.spot(mine, t.r), "t": 0.0, "all": 0.1, "a": {}, "slot": ""}; b.move = {"kind": "blink", "from": mine, "to": sim.map.spot(theirs, b.r), "t": 0.0, "all": 0.1, "a": {}, "slot": slot}
		"stead":   # trade places with a friend; with nobody near the cursor, a step that way
			var t := pick_friend(sim, b, a.range); sim.status(b, "shield", 3.0, a.give, b)
			if t == b: b.move = {"kind": "blink", "from": b.pos, "to": sim.map.spot(reach_point(sim, b, 5.0), b.r), "t": 0.0, "all": 0.08, "a": {}, "slot": slot}; sim.say("dust", b.pos); return
			var mine := b.pos; var theirs := t.pos; sim.status(t, "shield", 3.0, a.give, b); sim.say("beam", theirs, [mine, b.d.color, b.team]); sim.cleanse(t)
			t.move = {"kind": "blink", "from": theirs, "to": mine, "t": 0.0, "all": 0.12, "a": {}, "slot": ""}; b.move = {"kind": "blink", "from": mine, "to": theirs, "t": 0.0, "all": 0.12, "a": {}, "slot": slot}
		"muster":   # from every side at once, to where you pointed
			var at := reach_point(sim, b, a.range)
			for k in int(a.calls): var way := Vector2.from_angle(TAU * k / a.calls + PI / 4); var s := sim.shot(b, a, -way, at + way * 7.0); s.left = 10.5; sim.say("dust", at + way * 7.0)
		"fetch":   # bring a friend to your side
			var t := pick_friend(sim, b, a.range)
			if t != b: t.move = {"kind": "blink", "from": t.pos, "to": sim.map.spot(b.pos - dir * 1.2, t.r), "t": 0.0, "all": 0.15, "a": {}, "slot": ""}
			sim.touch(b, t, a, dir)

static func _undo(sim: Sim, b: Body, slot: String) -> void:   # where you were, and how well, a few seconds ago
	if b.trace.is_empty(): return
	var then: Array = b.trace[0]; b.cap = maxf(b.cap, then[2]); sim.heal(b, maxf(0.0, then[1] - b.hp) / b.heal_mul, b); sim.cleanse(b)
	for k in range(b.trace.size() - 1, -1, -3): sim.say("dust", b.trace[k][0])
	b.move = {"kind": "blink", "from": b.pos, "to": sim.map.spot(then[0], b.r), "t": 0.0, "all": 0.25, "a": {}, "slot": slot}; b.trace = []

static func swing(sim: Sim, b: Body, slot: String, a: Dictionary, dir: Vector2) -> void:
	var hit := a; var step := -1
	if slot == "m1" and Chains.fights(b.hero):   # one blow of a chain; the last is the heavy one
		step = b.combo; hit = Chains.shape(b.hero, step, a); b.combo = (step + 1) % Chains.size(b.hero); b.combo_t = Chains.WAIT
	var last := step >= 0 and b.combo == 0
	if hit.get("silent", false): pass
	elif hit.get("puff", false): sim.say("flame", b.pos, [hit.reach, hit.cone, dir.angle(), b.id])
	else: sim.ev.append(["swing", b.id, hit.reach, hit.cone, last, step, slot])
	if step >= 0: sim.snd("swing_" + b.hero + ("_end" if last else ""), b.pos)
	var done := []; strike(sim, b, a, hit, dir, done)
	if not a.has("stream") and not hit.get("beam", false) and not hit.get("puff", false): b.swipe = {"a": a, "hit": hit, "t": LINGER, "done": done}
	if hit.get("clears", false): sim.sweep(b, func(p, r): return in_cone(b, dir, p, r, hit))
	if in_cone(b, dir, sim.orb.pos, 0.7, hit): sim.hit_orb(b, hit.get("dmg", 0.0))
	if hit.get("beam", false): sim.say("beam", b.pos + dir * hit.reach, [b.pos + dir * 0.6, b.d.color, b.team, hit.get("thick", 0.0)])
	if hit.has("with"): fan(sim, b, hit.with, dir)

const LINGER := 0.2          # how long a blow stays live after it lands: whoever steps into it in that time is hit too, and once only
static func strike(sim: Sim, b: Body, a: Dictionary, hit: Dictionary, dir: Vector2, done: Array) -> void:
	for t in sim.bodies:
		if t == b or t.id in done or not t.alive or (t.team == b.team and not a.has("heal")): continue
		if in_cone(b, dir, t.pos, t.r, hit) and sim.map.clear(b.pos, t.pos): done.append(t.id); sim.touch(b, t, hit, dir, 1.0, true)
static func linger(sim: Sim, b: Body, dt: float) -> void:
	b.swipe.t -= dt
	if b.swipe.t <= 0.0: b.swipe = {}; return
	strike(sim, b, b.swipe.a, b.swipe.hit, b.face, b.swipe.done)

static func in_cone(b: Body, dir: Vector2, p: Vector2, r: float, a: Dictionary) -> bool:
	var v := p - b.pos; var d := v.length()
	if d > a.reach + r: return false
	return d < 0.8 or absf(dir.angle_to(v)) <= deg_to_rad(a.cone * 0.5) + asin(clampf(r / d, 0.0, 1.0))

static func fan(sim: Sim, b: Body, a: Dictionary, dir: Vector2) -> void:
	var n: int = a.get("count", 1)
	for i in n: sim.shot(b, a, dir.rotated(deg_to_rad(a.get("spread", 0.0) * (i - (n - 1) * 0.5))))

static func chain(sim: Sim, b: Body, a: Dictionary) -> void:
	var at := b.pos; var seen := []; var far: float = a.range; var first := true
	for k in int(a.jumps):
		var best: Body = null
		for t in sim.foes(b):
			if t.id in seen or t.has("hide") or not sim.map.clear(at, t.pos) or t.pos.distance_to(at) > far: continue
			if first and absf(b.face.angle_to(t.pos - b.pos)) > 0.5: continue
			if best == null or t.pos.distance_to(at) < best.pos.distance_to(at): best = t
		if best == null: break
		sim.say("zap", at, best.pos); sim.touch(b, best, a, (best.pos - at).normalized()); seen.append(best.id); at = best.pos; far = 5.0; first = false
	if seen.is_empty(): sim.say("zap", b.pos, b.pos + b.face * a.range * 0.8)

## A counter that worked. Besides what it does to whoever struck, each has something of its own:
## owe (the blow goes back, multiplied), drink (its strength heals you), bank (your next blow carries it), then (the same key does something new for a moment),
## trade (the two of you change places), back (you are gone a few metres), throw (toward your cursor), spray (shots all round, or `ahead`), leave (something stays on the floor),
## energy, sap (taken from them), hold_up (their cooldowns grow), rush (yours shrink), ready (these are ready again), dull (no main attack for them), keep (the guard stays up for more blows), ring (friends close by share it).
static func riposte(sim: Sim, b: Body, by: Body, from: Body = null, blow := 0.0, guard := {}) -> void:   # `from` put the guard up: yourself, or a friend on you
	var who := from if from else b
	for s in Body.SLOTS:
		var a: Dictionary = who.abil[s]
		if not a.has("riposte"): continue
		var x: Dictionary = a.riposte; var via: String = s if who == b else ""; var near := by.pos.distance_to(b.pos) < 12.0; sim.ev.append(["riposte", b.id, by.id, who.id])
		if x.get("jump", false) and near:
			sim.say("dust", b.pos); b.pos = sim.map.spot(by.pos - by.face * 1.1, b.r); b.was = b.pos; b.face = (by.pos - b.pos).normalized(); sim.say("dust", b.pos)
		if x.has("blast"): var n: Dictionary = x.blast.duplicate(); n.merge({"kind": "nova", "gain": 0.0, "via": s}); go(sim, b, s, n)
		else:
			var n: Dictionary = x.duplicate(); n["via"] = via; n["kind"] = "riposte"
			if x.has("owe"): n["dmg"] = x.get("dmg", 0.0) + blow * x.owe
			sim.touch(b, by, n, (by.pos - b.pos).normalized()); sim.say("beam", by.pos, [b.pos, who.d.color, b.team])
			if x.has("throw") and by.alive and not by.untouchable() and not by.has("steady"): sim.shove(by, (Vector2(b.cmd.aim) - by.pos).limit_length(x.throw) if b.human else (by.pos - b.pos).normalized() * x.throw)
		if x.has("drink"): sim.heal(b, blow * x.drink, who)
		if x.has("bank"): sim.status(b, "ambush", 5.0, minf(30.0, x.bank + blow), b)
		if x.has("sap"): var n := minf(by.energy, x.sap); sim.gain(by, -n); sim.gain(b, n)
		if x.has("energy"): sim.gain(b, x.energy)
		if x.has("hold_up"): for k in Body.SLOTS: if k != "m1" and by.cd[k] > 0.0: by.cd[k] += x.hold_up
		if x.has("dull"): by.cd["m1"] = maxf(by.cd.m1, x.dull); by.cast = {}; sim.ev.append(["num", by.id, 0.0, "dull"])
		if x.has("rush"): for k in Body.SLOTS: if k != s: b.cd[k] = maxf(0.0, b.cd[k] - x.rush)
		for k in x.get("ready", []): b.cd[k] = 0.0
		if x.has("ring"): for o in sim.friends(b): if o.pos.distance_to(b.pos) < 6.0: for y in x.ring: sim.status(o, y[0], y[1], y[2] if y.size() > 2 else 0.0, b)
		if x.has("spray"):
			var n: int = x.spray.get("n", 8); var way := (by.pos - b.pos).normalized(); var one: Dictionary = x.spray.duplicate(); one["via"] = who.hero + "." + s; one["gain"] = 0.0
			for i in n: sim.shot(b, one, way.rotated(deg_to_rad(x.spray.ahead) * (i - (n - 1) * 0.5) if x.spray.has("ahead") else TAU * i / n))
		if x.has("leave"): var n: Dictionary = x.leave.duplicate(); n["via"] = who.hero + "." + s; sim.zone(b, n, b.pos)
		if x.has("trade") and near and by.alive and not by.has("steady"):
			var mine := b.pos; b.pos = sim.map.spot(by.pos, b.r); by.pos = sim.map.spot(mine, by.r); by.was = by.pos; b.was = b.pos; sim.say("dust", b.pos); sim.say("dust", by.pos)
		if x.has("back"): var to := sim.map.spot(b.pos + (b.pos - by.pos).normalized() * x.back, b.r); sim.say("dust", b.pos); b.move = {"kind": "blink", "from": b.pos, "to": to, "t": 0.0, "all": 0.12, "a": {}, "slot": ""}
		for y in x.get("own", []): sim.status(b, y[0], y[1], y[2] if y.size() > 2 else 0.0, b)
		if x.has("then") and who == b: b.st["chance"] = {"t": x.then.get("wait", 2.0), "all": x.then.get("wait", 2.0), "p": float(Body.SLOTS.find(s)), "by": b.id, "at": Vector2.ZERO}
		if x.has("keep") and guard.get("t", 0.0) > 0.0 and guard.get("kept", 1) < x.keep: var n := guard.duplicate(); n["kept"] = guard.get("kept", 1) + 1; b.st["counter"] = n
		return

static func stream(sim: Sim, b: Body, dt: float) -> void:
	var s := b.stream; s.t -= dt
	if s.t > 0.0: return
	s.t += s.gap; s.left -= 1
	var a: Dictionary = s.a
	if a.has("snd"): sim.snd(a.snd, b.pos)
	match a.kind:
		"swing": swing(sim, b, s.slot, a, b.aim_dir())
		"sweep":   # one blade, going round: it starts where you looked
			s["turn"] = s.get("turn", b.face.angle() - deg_to_rad(a.turn)) + deg_to_rad(a.turn); swing(sim, b, s.slot, a, Vector2.from_angle(s.turn))
		"lob": sim.zone(b, a, reach_point(sim, b, a.range))
		"shot" when a.has("looks"): var y := a.duplicate(); y.erase("looks"); y.look = a.looks[(s.left + 1) % a.looks.size()]; sim.shot(b, y, b.aim_dir().rotated(sim.rng.randf_range(-1, 1) * deg_to_rad(a.get("spread", 0.0))))   # each one is somebody else
		"shot": sim.shot(b, a, b.aim_dir().rotated(sim.rng.randf_range(-1, 1) * deg_to_rad(a.get("spread", 0.0))))
		"nova":
			sim.say("nova", b.pos, [a.rad, a.get("col", b.d.color), b.team, a.get("n", 0), b.face.angle(), b.id, Bursts.way(a) + 100])
			for t in sim.bodies: if t != b and t.alive and t.pos.distance_to(b.pos) < a.rad: sim.touch(b, t, a, (t.pos - b.pos).normalized())
		"self": sim.touch(b, b, a, b.face)
	if s.left <= 0: b.stream = {}

static func carry(sim: Sim, b: Body, dt: float) -> void:   # leaps, blinks and dashes under way
	var m := b.move; var a: Dictionary = m.a
	if m.kind == "dash":
		var v: float = a.get("speed", 16.0) * dt
		var to: Vector2 = b.pos + m.dir * v
		b.vel = m.dir * a.get("speed", 16.0) * 0.5
		if a.has("rider"):   # passengers crowd round the ferryman, and get off when the boat stops
			b.pos = b.pos.lerp(sim.bodies[a.rider].pos + a.seat, 0.35); m.left = m.left - v if sim.bodies[a.rider].move.get("kind", "") == "dash" else 0.0
		elif sim.map.solid(to, b.r * 0.8) or sim.bar(b, to): m.left = 0.0; _crash(sim, b, m)
		elif a.has("crash") and _own_pillar(sim, b, to): m.left = 0.0; _crash(sim, b, m)
		else: b.pos = to; m.left -= v
		if a.has("dmg") or a.has("fx"):
			for t in sim.foes(b):
				if t.id in m.hit or t.pos.distance_to(b.pos) > t.r + b.r + 0.25: continue
				m.hit.append(t.id)
				if t.untouchable(): continue
				sim.touch(b, t, a, m.dir, 1.0, true)
				if a.get("stop", false): m.left = 0.0
		if m.left <= 0.0: b.move = {}; b.pos = sim.map.spot(b.pos, b.r); _land(sim, b, m)
		return
	m.t += dt
	b.pos = Vector2(m.from).lerp(m.to, minf(1.0, m.t / m.all)); b.vel = Vector2.ZERO
	if m.t >= m.all: b.pos = m.to; b.move = {}; _land(sim, b, m)

static func _crash(sim: Sim, b: Body, m: Dictionary) -> void: if m.a.has("crash"): go(sim, b, m.slot, m.a.crash)
static func _own_pillar(sim: Sim, b: Body, at: Vector2) -> bool:   # charging into it breaks it
	for z in sim.zones: if z.by == b.id and z.a.get("look", "") == "slag" and z.pos.distance_to(at) < z.rad + b.r: z.life = 0.0; sim.say("burst", z.pos, Color(1, 0.6, 0.25)); return true
	return false
static func _land(sim: Sim, b: Body, m: Dictionary) -> void:
	if m.a.has("land"): go(sim, b, m.slot, m.a.land)
