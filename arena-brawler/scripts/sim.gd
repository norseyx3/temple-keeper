class_name Sim
extends RefCounted
## The rules of the arena, on a flat plane and with no pictures: movement, casting, damage, rounds.
## What happens is also written to `ev`, which the view (or a friend's computer) turns into sights and sounds.
const DT := 1.0 / 60.0
const TO_WIN := 3
const RECOVER := 48.0           # how much of a wound can still be healed
const CLOSE_AT := 75.0          # seconds until the ring closes
const ORB_HP := 60.0
const ALTAR_R := 1.7           # stand this near a side altar to claim it
const ALTAR_TAKES := 2.0        # for this many seconds, with no foe beside it
const ALTAR_GIVES := 25.0       # energy, to the one who stood there: a quarter of the bar
const ALTAR_FIRST := 4.0; const ALTAR_BACK := 25.0
const MARK := 1 << 9            # the bit in `press` for a call-out, after the nine abilities
enum {BOON, READY, FIGHT, OVER, DONE}
var map: MapData
var bodies: Array[Body] = []
var shots: Array = []
var zones: Array = []
var cups: Array = []            # {pos, t}: small healing cups
var altars: Array = []          # {pos, t, by, k}: seconds until it burns, whose side is claiming it, how far they are
var orb := {"pos": Vector2.ZERO, "hp": 0.0, "t": 10.0}
var ring := 99.0
var state := READY
var clock := 3.0
var round_n := 1
var score := [0, 0]
var last_win := -1
var ev: Array = []
var next_id := 1
var rng := RandomNumberGenerator.new()
var practice := false
var use_boons := true
var shared := false             # friends see for each other
var time := 0.0
var close_at := CLOSE_AT
var marks := [{}, {}]           # each side's newest call-out: {by, foe, pos, t}
var time_round := 0.0           # how long the last round lasted

func _init(map_id := "", seed_ := -1) -> void:
	if seed_ >= 0: rng.seed = seed_
	else: rng.randomize()
	map = MapData.new(map_id if map_id else MapData.ALL.keys()[0])
	for p in map.cups: cups.append({"pos": p, "t": 0.0})
	for p in map.altars: altars.append({"pos": p, "t": ALTAR_FIRST, "by": -1, "k": 0.0})
	orb.pos = map.orb; ring = map.reach

func add(hero: String, team: int, name := "") -> Body:
	var b := Body.new(); b.id = bodies.size(); b.team = team; b.setup(hero); b.name = name if name else b.d.name
	bodies.append(b); return b

func begin() -> void:
	round_n = 1; score = [0, 0]
	for b in bodies: b.energy = 0.0
	_to_boons()

func _to_boons() -> void:
	_place()
	if use_boons:
		state = BOON; clock = 15.0
		for b in bodies: b.offer = Heroes.offer(b, rng)
	else: state = READY; clock = 3.0
	ev.append(["round", round_n])

func _place() -> void:
	marks = [{}, {}]; shots.clear(); zones.clear(); ring = map.reach; orb.hp = 0.0; orb.t = 10.0
	for c in cups: c.t = 0.0
	for a in altars: a.t = ALTAR_FIRST; a.by = -1; a.k = 0.0
	var n := [0, 0]
	for b in bodies:
		b.fresh(); var l: Array = map.spawns[b.team]
		b.pos = l[n[b.team] % l.size()]; b.was = b.pos; n[b.team] += 1
		b.face = (map.orb - b.pos).normalized(); b.cmd.aim = b.pos + b.face * 4.0; b.cmd.move = Vector2.ZERO; b.cmd.press = 0

func choose(b: Body, i: int) -> void:
	if state != BOON or b.offer.is_empty(): return
	var x: Dictionary = b.offer[clampi(i, 0, b.offer.size() - 1)]
	b.boons.append(x.name); b.offer = []; Heroes.apply(b, x); b.hp = b.max_hp; b.cap = b.max_hp

func say(what: String, at: Vector2, more = null) -> void: ev.append(["fx", what, at, more])
func snd(n: String, at: Vector2) -> void: ev.append(["snd", n, at])
func foes(b: Body) -> Array[Body]:
	return bodies.filter(func(o): return o.team != b.team and o.alive)
func friends(b: Body) -> Array[Body]:
	return bodies.filter(func(o): return o.team == b.team and o.alive)

# ------------------------------------------------------------------ who sees whom
const CONE := deg_to_rad(150.0)  # eyes face the way you aim
const BLIND := 2.4              # as far as someone blindfolded can see
const NEAR := 3.0                # and you notice whoever is right beside you
func eyes(b: Body) -> Array[Body]:   # whose eyes b looks through: the fallen watch through a friend
	var l := friends(b)
	return l if shared or l.is_empty() else ([b] as Array[Body] if b.alive else [watched(b)] as Array[Body])
func watched(b: Body) -> Body:   # the friend whose eyes a fallen champion borrows; null when nobody is left
	var l := friends(b); if l.is_empty(): return null
	for o in l: if o.id == b.watch: return o
	return l[0]
func _next(b: Body) -> void:   # on to the next friend
	var l := friends(b); if l: b.watch = l[(l.find(watched(b)) + 1) % l.size()].id
func _sees(e: Body, p: Vector2, r: float, more: float) -> bool:   # more: a wider look for guests, whose own screen decides in the end
	var v := p - e.pos; var d := v.length()
	if e.has("blind") and d > BLIND + r: return false
	if d > NEAR + r + more * 5.0 and absf(e.face.angle_to(v)) > CONE * 0.5 + more + asin(minf(1.0, r / d)): return false
	if map.sight(e.pos, p): return true
	var o := v.orthogonal().normalized() * r
	if r > 0.0 and (map.sight(e.pos, p + o) or map.sight(e.pos, p - o)): return true
	return more > 0.0 and (map.sight(e.pos + e.vel * 0.25, p + o) or map.sight(e.pos + e.vel * 0.25, p - o))
func lit(b: Body, p: Vector2, r := 0.0, more := 0.0) -> bool:
	for e in eyes(b): if _sees(e, p, r, more): return true
	return false
func shown(b: Body, o: Body, more := 0.0) -> bool: return o.team == b.team or b.has("watch") or lit(b, o.pos, o.r * 0.8, more)   # a watchman's friends see through walls
## What b would notice of an event: null if nothing. Blows on the ground are always shown, and sounds carry, though not exactly.
const LANDS := ["boom", "strike", "roots", "frost", "glyph", "written", "sunfall", "pillar", "nova", "slag", "tapestry", "noon", "sunrise", "abyss", "wine", "peak", "stars", "quake", "blood", "splashdown", "gate", "starfall", "ribs", "eruption", "newfire", "glassfall", "copal", "tail", "clockfall", "dawn", "swans", "vintage", "vines", "hands", "coils", "net", "brick", "inksplash", "thunderwall", "heat", "whirl", "molten", "omen", "oldskin", "shards", "trick", "steam", "etna", "drumfall", "whetstone", "goldapple", "winter", "blackfrost", "stonefall", "siege", "greenchapel", "starfallen", "hawthorn", "glamour", "mantlefire", "gauntlet", "winejar", "pinefall", "cedarfall", "newstar", "embrace", "fountain", "sevenyears", "dazzle"]
func mark(b: Body, at: Vector2) -> void:
	var foe: Body = null
	for o in foes(b): if o.pos.distance_to(at) < 1.6 and shown(b, o) and not o.has("hide") and (foe == null or o.pos.distance_to(at) < foe.pos.distance_to(at)): foe = o
	b.mark_t = 1.2; marks[b.team] = {"by": b.id, "foe": foe.id if foe else -1, "pos": foe.pos if foe else at, "t": time}
	ev.append(["mark", b.id, marks[b.team].foe, marks[b.team].pos])

func noticed(b: Body, e: Array, more := 0.0):
	match e[0]:
		"mark": return e if bodies[e[1]].team == b.team else null
		"cast", "swing", "num": return e if shown(b, bodies[e[1]], more) else null
		"loose": return e if e[2] == "f" or shown(b, bodies[e[1]], more) else null
		"snd": return e if lit(b, e[2], 1.0, more) else ["snd", e[1], (Vector2(e[2]) / 3.0).round() * 3.0]
		"fx":
			if e[1] in LANDS or lit(b, e[2], 0.3, more) or friends(b).any(func(f): return f.pos.distance_to(e[2]) < 1.2): return e
			if e[1] in ["beam", "zap"] and lit(b, e[3][0] if e[3] is Array else e[3], 0.3, more): return e
			return null
	return e
## Foes' things that stand there, rather than ground that hurts: only seen by looking.
func secret(b: Body, z: Dictionary) -> bool: return z.team != b.team and z.a.get("look", "") in ["decoy", "turret", "nest", "jorm", "blade", "scorpion", "doll"]

# ------------------------------------------------------------------ one tick
func step() -> void:
	var dt := DT; time += dt
	for b in bodies:
		b.was = b.pos
		if b.turn: b.change(b.turn); ev.append(["change", b.id, b.hero])
	for s in shots: s.was = s.pos
	match state:
		BOON:
			clock -= dt
			for b in bodies: if b.offer and ((not b.human and clock < 13.5) or clock <= 0.0): choose(b, rng.randi() % b.offer.size())
			if clock <= 0.0 or bodies.all(func(b): return b.offer.is_empty()): state = READY; clock = 3.0
		READY:
			if clock >= 3.0: ev.append(["count", 3])
			var c0 := ceili(clock); clock -= dt
			for b in bodies: b.face = b.aim_dir()
			if ceili(clock) != c0 and clock > 0: ev.append(["count", ceili(clock)])
			if clock <= 0.0:
				state = FIGHT; clock = 0.0; ev.append(["count", 0])
				for b in bodies: status(b, "haste", 2.0, 0.25, b)
		FIGHT:
			clock += dt; _live(dt); _ring(dt); _orb(dt); _altars(dt)
			_judge()
		OVER:
			clock -= dt; _live(dt)
			if clock <= 0.0:
				if score.max() >= TO_WIN: state = DONE; clock = 0.0; ev.append(["done", 0 if score[0] > score[1] else 1])
				else: round_n += 1; _to_boons()
		DONE: pass

func _live(dt: float) -> void:
	for b in bodies:
		if b.alive: _body(b, dt)
		elif int(b.cmd.press) & 511: b.cmd.press = 0; _next(b)
	for b in bodies:   # two who belong together
		if b.alive and b.d.has("pair"):
			for o in bodies: if o.alive and o.team == b.team and o.hero == b.d.pair and o.pos.distance_to(b.pos) < 6.5: status(b, "pair", 0.25, 0.0, o)
	_apart()
	_shots(dt)
	_zones(dt)

func _judge() -> void:
	if practice:
		for b in bodies:
			if not b.alive:
				b.rest -= DT
				if b.rest <= 0.0: b.fresh(); b.pos = map.spot(b.pos, b.r); b.was = b.pos; ev.append(["rise", b.id])
		return
	var up := [0, 0]
	for b in bodies: if b.alive: up[b.team] += 1
	if up[0] and up[1]: return
	_won(-1 if up[0] == up[1] else (0 if up[0] else 1))

func _won(w: int) -> void:
	last_win = w
	if last_win >= 0: score[last_win] += 1
	time_round = clock; state = OVER; clock = 3.5; ev.append(["won", last_win])

func _ring(dt: float) -> void:   # late in a round the waters rise and leave ever less ground
	if practice: return
	if clock < close_at: return
	if clock - dt < close_at: ev.append(["closing"])
	ring = maxf(2.5, lerpf(map.reach, 2.5, (clock - close_at) / 25.0))
	for b in bodies:
		if b.alive and b.pos.distance_to(map.orb) > ring: b.last_via = "ring"; hurt(b, dt * (12.0 + (clock - close_at) * 0.6), null, "ring")

func _orb(dt: float) -> void:
	if orb.hp <= 0.0:
		orb.t -= dt
		if orb.t <= 0.0: orb.hp = ORB_HP; ev.append(["orb", -1]); snd("chime", orb.pos)
	for c in cups:
		c.t = maxf(0.0, c.t - dt)
		if c.t > 0.0: continue
		for b in bodies:
			if b.alive and b.hp < b.cap - 0.5 and not b.aloft() and b.pos.distance_to(c.pos) < 0.9:
				c.t = 18.0; heal(b, 12.0, b); gain(b, 5.0); snd("heal", c.pos); break

func _altars(dt: float) -> void:   # the side objectives: worth less than the ambrosia, and only to whoever claims one
	for i in altars.size():
		var a: Dictionary = altars[i]
		if a.t > 0.0:
			a.t -= dt
			if a.t <= 0.0: a.t = 0.0; ev.append(["altar", i, -1]); snd("chime", a.pos)
			continue
		var near := [null, null]
		for b in bodies: if b.alive and not b.aloft() and b.pos.distance_to(a.pos) < ALTAR_R and (near[b.team] == null or b.pos.distance_to(a.pos) < near[b.team].pos.distance_to(a.pos)): near[b.team] = b
		if near[0] and near[1]: continue   # both sides want it: nobody gets any further
		var b: Body = near[0] if near[0] else near[1]
		if b == null or b.team != a.by:
			a.k = maxf(0.0, a.k - dt / ALTAR_TAKES * (1.0 if b == null else 2.0))
			if a.k <= 0.0: a.by = b.team if b else -1
			continue
		a.k += dt / ALTAR_TAKES
		if a.k >= 1.0: a.k = 0.0; a.by = -1; a.t = ALTAR_BACK; gain(b, ALTAR_GIVES); ev.append(["altar", i, b.id]); snd("altar_good", a.pos)

func hit_orb(by: Body, dmg: float) -> void:
	if orb.hp <= 0.0 or dmg <= 0.0: return
	orb.hp -= dmg; snd("clang", orb.pos); say("spark", orb.pos, Color(1, 0.85, 0.4))
	if orb.hp > 0.0: return
	orb.hp = 0.0; orb.t = 20.0; by.tally.orbs += 1; ev.append(["orb", by.team]); say("boom", orb.pos, [2.0, Color(1, 0.85, 0.4)]); snd("altar_good", orb.pos)
	var l := friends(by)
	for b in l:
		b.cap = minf(b.max_hp, b.cap + 10.0); heal(b, 20.0, b); gain(b, 50.0 if l.size() == 1 and bodies.size() > 2 else 25.0)

# ------------------------------------------------------------------ a champion's tick
func _body(b: Body, dt: float) -> void:
	if b.abil.space.has("undo") and (b.trace.is_empty() or time - b.trace[-1][3] >= 0.1):
		b.trace.append([b.pos, b.hp, b.cap, time])
		while time - b.trace[0][3] > b.abil.space.undo: b.trace.pop_front()
	b.hard_t += dt; b.poke_t -= dt; b.combo_t -= dt
	if b.combo_t <= 0.0 and b.combo > 0 and b.cast.get("slot", "") != "m1": b.combo = 0
	for s in Body.SLOTS: b.cd[s] = maxf(0.0, b.cd[s] - dt)
	for n in b.st.keys():
		if not b.st.has(n): continue
		var x: Dictionary = b.st[n]
		x.t -= dt
		if n in ["burn", "rot", "venom", "bleed"]:
			var by: Body = bodies[x.by]
			b.last_via = x.get("via", ""); hurt(b, x.p * dt, by, n)
			if n == "rot":
				for o in friends(by): if o.pos.distance_to(by.pos) < 7.0: heal(o, x.p * dt * 0.5, by)
		elif n == "regen": heal(b, x.p * dt, bodies[x.by])
		if not b.alive: return
		if x.t <= 0.0:
			b.st.erase(n)
			if n == "pact" and x.get("owed", 0.0) >= 1.0:   # the bill
				b.last_via = x.get("via", ""); say("paid", b.pos, Color(1, 0.3, 0.3)); snd("mephisto_paid", b.pos); hurt(b, minf(x.owed, 45.0), bodies[x.by], "pact")
				if not b.alive: return
	b.rest = maxf(0.0, b.rest - dt)
	var helpless := b.helpless()
	if not helpless and not (b.move and not b.aloft()): b.face = b.face.slerp(b.aim_dir(), minf(1.0, dt * 22.0)).normalized()
	# --- wishes: a press is remembered for a moment, so nothing is lost while another cast ends
	if int(b.cmd.press) & MARK and b.mark_t <= dt: mark(b, b.cmd.aim)
	b.mark_t -= dt; wish(b, dt)
	if helpless: b.cast = {}; b.swipe = {}; b.stream = {}   # a press in the last moment of a stun still counts
	elif b.cast:
		if b.cast.slot == "m1" and b.want != "" and b.want != "m1" and can(b, b.want): b.cast = {}; _start(b)
		else:
			b.cast.t -= dt
			if b.cast.t <= 0.0: _loose(b, b.cast.slot)
	elif b.want != "" and b.rest <= 0.0 and b.move.is_empty() and can(b, b.want): _start(b)
	if not b.alive: return
	if b.stream: Kits.stream(self, b, dt)
	if b.swipe: Kits.linger(self, b, dt)
	# --- moving
	if b.move: Kits.carry(self, b, dt)
	else: _walk(b, dt)

func wish(b: Body, dt: float) -> void:
	for i in Body.SLOTS.size():
		if int(b.cmd.press) & (1 << i): b.want = Body.SLOTS[i]; b.want_t = 0.3
	b.cmd.press = 0; b.want_t -= dt * (0.25 if b.cast or b.rest > 0.0 or b.move else 1.0)   # it hardly fades while the hands are full: a cast can last longer than the memory
	if b.want_t <= 0.0: b.want = ""
	if b.want == "":
		for i in [1, 0]: if int(b.cmd.hold) & ~b.let_go & (1 << i) and b.ready(Body.SLOTS[i]): b.want = Body.SLOTS[i]; b.want_t = 0.02
	b.let_go &= int(b.cmd.hold)
	if b.cmd.cancel: call_off(b)
	b.cmd.cancel = false

## Taking back what is under way: a cast costs no energy, a channel, dash or leap ends there and then, and something that has yet to come down does not.
## A button still held down has to be let go first. All but the main attack then rest for a moment.
const CALLED_OFF := 3.0
func call_off(b: Body) -> void:
	var s := ""; var what := ""
	if b.cast: s = b.cast.slot; what = "cast"; b.cast = {}
	elif b.stream:
		s = b.stream.slot; what = "stream"
		for x in b.stream.a.get("own", []): if b.st.has(x[0]) and b.st[x[0]].by == b.id: b.st.erase(x[0])   # what they were given for its length goes with it
		b.stream = {}
	elif b.move.get("slot", "") != "" and b.move.kind in ["dash", "leap"]: s = b.move.slot; what = b.move.kind; b.move = {}; b.pos = map.spot(b.pos, b.r)
	var via: String = b.hero + "." + s
	if what in ["", "stream"] and not guessing:
		for i in range(zones.size() - 1, -1, -1):
			var z: Dictionary = zones[i]
			if z.by != b.id or z.delay <= 0.0 or (s != "" and z.a.get("via", "") != via): continue
			if s == "": via = z.a.get("via", ""); s = via.get_slice(".", 1); what = "coming"
			ev.append(["gone", z.id]); zones.remove_at(i)
	if s != "":
		if not guessing: ev.append(["cancel", b.id, s, what])
		b.rest = 0.1; b.swipe = {}
		if s != "m1" and b.cd.has(s): b.cd[s] = maxf(b.cd[s], CALLED_OFF)
	if s != "" or b.want != "": b.let_go = int(b.cmd.hold)
	b.want = ""

func _walk(b: Body, dt: float) -> void:
	var v: Vector2 = Vector2(b.cmd.move).limit_length(1.0) * b.speed()
	if b.has("charm") or b.has("fear"):
		var by: Body = bodies[(b.st.charm if b.has("charm") else b.st.fear).by]
		var to := by.pos - b.pos
		v = Vector2.ZERO if b.has("charm") and to.length() < 1.3 else to.normalized() * b.d.speed * (0.6 if b.has("charm") else -0.8)
		if v: b.face = v.normalized()
	elif b.has("lure"):
		var to: Vector2 = b.st.lure.at - b.pos
		v = to.normalized() * b.d.speed * 0.7 if to.length() > 0.3 else Vector2.ZERO
		if v: b.face = v.normalized()
	if b.has("shove"): v = b.st.shove.at * b.st.shove.t / b.st.shove.all * 2.0
	else: v += _elbows(b)
	b.vel = b.vel.lerp(v, minf(1.0, dt * 18.0)) if not b.has("shove") else v
	b.pos = map.slide(_barred(b, b.pos, b.pos + b.vel * dt), b.r)

## Walls raised by the other side stop feet as well as shots; whoever raised them and their friends pass.
const THICK := 0.3
func bar(b: Body, at: Vector2) -> Dictionary:
	for z in zones: if z.team != b.team and z.a.get("wall", false) and z.delay <= 0.0 and MapData.near_seg(at, z.pos - z.side, z.pos + z.side) < b.r + THICK: return z
	return {}
func _barred(b: Body, from: Vector2, to: Vector2) -> Vector2:
	if b.has("ghost") or b.aloft(): return to
	var z := bar(b, to); if z.is_empty(): return to
	var on := Geometry2D.get_closest_point_to_segment(to, z.pos - z.side, z.pos + z.side); var out := from - on; var way := out.normalized() if out.length() > 0.02 else -b.face
	return to.move_toward(on + way * (b.r + THICK), 0.5)   # it comes up under somebody: they are put aside, not thrown

## Whoever stands almost on top of somebody else drifts aside, so that a scuffle stays readable. Weaker than walking: one can still press in.
const ROOM := 1.5
func _elbows(b: Body) -> Vector2:
	var out := Vector2.ZERO
	if b.speed() <= 0.0 or b.untouchable(): return out
	for o in bodies:
		if o == b or not o.alive or o.untouchable(): continue
		var v := b.pos - o.pos; var far := v.length()
		if far < ROOM: out += (v / far if far > 0.01 else Vector2.from_angle(b.id * 2.4)) * minf(1.0, (ROOM - far) / 0.6) * 2.4
	return out.limit_length(2.6)

## A guest's own champion moves at once on their screen, without waiting for the host: the same walking, but nothing is hurt.
## So do its own casts, leaps and dashes, by the same wishes as on the host.
var guessed := []                     # what began in the last guess: ["cast", slot] or ["loose", slot]
var guessing := false
func guess(b: Body, dt: float) -> void:
	guessing = true; _guess(b, dt); guessing = false
func _guess(b: Body, dt: float) -> void:
	guessed.clear()
	for x in Body.SLOTS: b.cd[x] = maxf(0.0, b.cd[x] - dt)
	for n in b.st.keys(): b.st[n].t -= dt; if b.st[n].t <= 0.0: b.st.erase(n)
	if not b.alive or not state in [FIGHT, OVER]: b.cast = {}; b.cmd.press = 0; return
	b.rest = maxf(0.0, b.rest - dt); wish(b, dt)
	if b.helpless(): b.cast = {}
	elif b.cast and not (b.cast.slot == "m1" and b.want != "" and b.want != "m1" and can(b, b.want)):
		b.cast.t -= dt
		if b.cast.t <= 0.0: _guess_loose(b, b.cast.slot)
	elif b.want != "" and (b.cast or b.rest <= 0.0 and b.move.is_empty()) and can(b, b.want):
		var s := b.want; b.want = ""; var secs := b.cast_time(s); guessed.append(["cast", s, b.flag(s)])
		if secs <= 0.0: _guess_loose(b, s)
		else: b.cast = {"slot": s, "t": secs, "all": secs}
	if b.move.is_empty(): _walk(b, dt); return
	var m := b.move
	if m.kind == "dash":
		var to: Vector2 = b.pos + m.dir * m.a.speed * dt; b.vel = m.dir * m.a.speed * 0.5; m.left -= m.a.speed * dt
		if map.solid(to, b.r * 0.8) or bar(b, to): m.left = 0.0
		else: b.pos = to
		if m.left <= 0.0: b.move = {}; b.pos = map.spot(b.pos, b.r)
	else:
		m.t += dt; b.pos = Vector2(m.from).lerp(m.to, minf(1.0, m.t / m.all)); b.vel = Vector2.ZERO
		if m.t >= m.all: b.pos = m.to; b.move = {}

func _guess_loose(b: Body, s: String) -> void:
	var a := b.now(s); var how := b.flag(s); var again: bool = b.seed_at != Vector2.INF and a.kind == "seed"; b.cast = {}; b.rest = a.get("rest", 0.15); guessed.append(["loose", s, how])
	if how == 1: b.st.erase("chance")
	elif not again: b.energy = maxf(0.0, b.energy - a.get("cost", 0.0)); b.cd[s] = a.get("cd", 0.0)
	if a.kind in ["leap", "blink", "dash"]: Kits.set_off(self, b, s, a)

func crop(b: Body, s: String) -> int:   # for an ability that gathers something up: how much there is to gather. -1 for every other ability
	var a: Dictionary = b.abil[s]
	if a.kind == "harvest": return foes(b).filter(func(o): return o.has("rot") and o.pos.distance_to(b.pos) <= a.range).size()
	if a.kind == "recall": return zones.filter(func(z): return z.by == b.id and z.a.get("look", "") == "blade").size()
	return -1
func can(b: Body, s: String) -> bool:
	if not b.ready(s) or crop(b, s) == 0: return false   # nothing to gather: nothing is spent
	if s != "m1" and b.has("silence"): return false
	if s == "m1" and b.stream and b.stream.a.get("puff", false): return false   # the mouth is full; any other ability ends the breath
	if b.has("root") and b.now(s).kind in ["leap", "dash", "blink"]: return false
	return state == FIGHT or state == OVER

func _start(b: Body) -> void:
	var s := b.want; b.want = ""
	var t := b.cast_time(s); var a := b.now(s)
	if s != "space" and s != "ex2" and b.has("hide") and a.kind != "self": b.st.erase("hide")
	if b.stream and b.stream.a.get("puff", false): b.stream = {}
	ev.append(["cast", b.id, s, t, b.combo, b.flag(s)])
	if t <= 0.0: _loose(b, s); return
	b.cast = {"slot": s, "t": t, "all": t}

func _loose(b: Body, s: String) -> void:
	var a := b.now(s); var how := b.flag(s); b.cast = {}; b.rest = a.get("rest", 0.15)
	b.face = b.aim_dir()
	var again: bool = b.seed_at != Vector2.INF and b.abil[s].kind == "seed"
	if how == 1: b.st.erase("chance")
	elif not again: b.energy -= a.get("cost", 0.0); b.cd[s] = a.get("cd", 0.0)
	if how == 2: for k in Body.SLOTS: if k != "f": b.cd[k] = 0.0   # with both bars behind it, everything else is ready again too
	ev.append(["loose", b.id, s, how])
	Kits.go(self, b, s, a)
	if a.has("change"): b.turn = a.change
	if s == "m1" and Chains.OF.has(b.hero) and not Chains.fights(b.hero): b.combo = (b.combo + 1) % Chains.size(b.hero); b.combo_t = Chains.WAIT

func _apart() -> void:
	for i in bodies.size():
		var a := bodies[i]
		if not a.alive or a.untouchable(): continue
		for j in range(i + 1, bodies.size()):
			var b := bodies[j]
			if not b.alive or b.untouchable(): continue
			var v := b.pos - a.pos; var gap := a.r + b.r - v.length()
			if gap <= 0.0: continue
			var n := v.normalized() if v.length() > 0.01 else Vector2.RIGHT
			var by := minf(gap * 0.5, 0.11)   # whoever lands on somebody is shouldered aside within a few ticks, not from one to the next
			a.pos = map.slide(a.pos - n * by, a.r); b.pos = map.slide(b.pos + n * by, b.r)
		if orb.hp > 0.0 and a.pos.distance_to(orb.pos) < a.r + 0.7 and not a.move: a.pos = map.slide(orb.pos + (a.pos - orb.pos).normalized() * (a.r + 0.7), a.r)

# ------------------------------------------------------------------ hurting and healing
func status(b: Body, n: String, secs: float, p := 0.0, by: Body = null, at := Vector2.ZERO) -> void:
	if not b.alive or secs <= 0.0: return
	if n in Body.BAD:
		if b.untouchable(): return
		if b.has("steady") and not n in ["burn", "rot", "venom", "bleed", "ink", "wither", "brittle", "pact"]: return
	if n in Body.HARD:
		if b.hard_t < 2.0: secs *= 0.5
		b.hard_t = -secs; b.move = {}; snd({"stun": "stone", "lift": "wind"}.get(n, "gaze"), b.pos)
	if b.st.has(n) and n != "shield":
		var o: Dictionary = b.st[n]
		o.t = maxf(o.t, secs); o.all = maxf(o.all, o.t); o.p = maxf(o.p, p); o.at = at
		if by: o.by = by.id
		return
	if n == "shield" and b.st.has(n): p += b.st[n].p
	b.st[n] = {"t": secs, "p": p, "by": by.id if by else b.id, "all": secs, "at": at}
	if n == "ghost": for x in Body.BAD: b.st.erase(x)

func cleanse(b: Body) -> void: for n in Body.BAD: b.st.erase(n)

func hurt(t: Body, dmg: float, src: Body, kind := "", from := Vector2.ZERO, tall := false) -> float:
	if not t.alive or dmg <= 0.0 or state == OVER and kind == "ring": return 0.0
	if kind != "ring":
		if t.untouchable() and not (tall and t.leaping()): return 0.0
		if src and src != t: dmg *= src.dmg_mul * (1.3 if src.has("fury") else 1.0)
		if t.has("ink"): dmg *= 1.25
		if t.has("fury"): dmg *= 0.8
		if t.has("styx") and from != Vector2.ZERO and from.dot(t.face) < 0.35:   # only a blow from behind finds the heel
			snd("clang", t.pos); ev.append(["num", t.id, 0.0, "block"]); return 0.0
	if t.has("shield"):
		var eat := minf(dmg, t.st.shield.p); t.st.shield.p -= eat; dmg -= eat
		if t.st.shield.p <= 0.01: t.st.erase("shield")
		if eat >= 1.0: ev.append(["num", t.id, eat, "ward", src.id if src else -1])
		if dmg <= 0.0: return eat
	if t.has("pact") and kind != "pact": t.st.pact["owed"] = t.st.pact.get("owed", 0.0) + dmg * t.st.pact.p
	t.hp -= dmg
	if t.has("prophecy") and t.hp < 1.0: t.hp = 1.0
	t.cap = clampf(minf(t.cap, t.hp + RECOVER), 0.0, t.max_hp); t.tally.taken += dmg
	if kind == "": t.st.erase("sleep")
	if src and src != t: src.tally.dmg += dmg; t.last_hit = src.id; t.sore[src.id] = time + 6.0
	if src and src.team != t.team and kind == "": t.poke = t.pos - from.normalized() * 6.0 if from else src.pos; t.poke_t = 1.2
	if src and kind == "" and src.drain > 0.0: heal(src, dmg * src.drain, src)
	ev.append(["num", t.id, dmg, kind if kind else "hit", src.id if src else -1])
	if t.hp <= 0.0: _fall(t)
	return dmg

func heal(t: Body, amt: float, by: Body) -> float:
	if not t.alive or t.has("wither"): return 0.0
	if by: amt *= by.heal_mul
	var got := minf(amt, t.cap - t.hp)
	if got <= 0.0: return 0.0
	t.hp += got
	if by: by.tally.heal += got
	if by and by != t: t.kept[by.id] = time + 5.0
	ev.append(["num", t.id, got, "heal", by.id if by else -1]); return got

func _fall(t: Body) -> void:
	if t.has("reborn"):   # down, and up again
		var x: Dictionary = t.st.reborn; t.st = {}; t.hp = minf(x.p, t.max_hp); t.cap = maxf(t.cap, minf(t.max_hp, t.hp + RECOVER)); t.st["ghost"] = {"t": 0.8, "p": 0.0, "by": t.id, "all": 0.8, "at": Vector2.ZERO}
		t.cast = {}; t.stream = {}; ev.append(["reborn", t.id, x.by, x.get("via", "")]); snd("bloom", t.pos); return
	t.alive = false; t.hp = 0.0; t.cast = {}; t.move = {}; t.stream = {}; t.st = {}; t.tally.falls += 1; t.vel = Vector2.ZERO
	if practice: t.rest = 2.0
	if t.last_hit >= 0: bodies[t.last_hit].tally.kills += 1
	for i in t.sore: if t.sore[i] > time and i != t.last_hit and bodies[i].team != t.team: bodies[i].tally.helps += 1
	if t.last_hit >= 0: for o in bodies: if o.team != t.team and o.id != t.last_hit and not t.sore.get(o.id, 0.0) > time and bodies[t.last_hit].kept.get(o.id, 0.0) > time: o.tally.helps += 1   # whoever kept the winner of that fight on their feet
	ev.append(["fall", t.id, t.last_hit, t.last_via]); snd("death", t.pos)
	for o in bodies: if o.alive and o.team == t.team and o.d.get("pair", "") == t.hero: for x in o.d.get("pair_fall", []): status(o, x[0], x[1], x[2] if x.size() > 2 else 0.0, o); say("burst", o.pos, o.d.color)
	if t.d.has("on_fall"): Kits.go(self, t, "", t.d.on_fall)

static func _which(b: Body, a: Dictionary) -> String:   # the key it sits on, so that what flies across is the thing it is named after
	for s in b.abil: if b.abil[s].get("name", "") == a.get("name", "?"): return s
	return ""

## Everything one champion does to another passes through here. Returns false when it was avoided.
func touch(src: Body, t: Body, a: Dictionary, dir: Vector2, mul := 1.0, melee := false) -> bool:
	if not t.alive: return false
	if t.team == src.team:
		var did := false
		if a.get("full", false): t.cap = minf(t.max_hp, t.cap + a.heal)
		if a.get("heal", 0.0) > 0.0: heal(t, a.heal, src); did = true
		if a.get("cleanse", false): cleanse(t); did = true
		if a.has("hurry"): did = true; for s in Body.SLOTS: t.cd[s] = maxf(0.0, t.cd[s] - a.hurry)
		if a.get("refresh", false): did = true; for s in Body.SLOTS: if s != "f": t.cd[s] = 0.0
		for x in a.get("gift", []):
			status(t, x[0], x[1], x[2] if x.size() > 2 else 0.0, src); did = true
			if x[0] == "reborn" and t.has("reborn"): t.st.reborn["via"] = a.get("via", "")
		if did: say("mend", t.pos, [src.pos, src.id, a.get("heal", 0.0) > 0.0, _which(src, a)] if src != t and a.get("kind", "") in ["friend", "nova"] and not a.has("speed") else src.id if src == t and a.get("kind", "") == "self" and a.get("heal", 0.0) > 0.0 else null); snd("heal", t.pos); gain(src, a.get("gain", 4.0))
		return did
	var tall: bool = a.get("tall", false) and t.leaping()   # storms reach up to whoever jumps over them
	if t.untouchable() and not tall: return false
	if t.has("counter") and not a.get("quiet", false):
		var x: Dictionary = t.st.counter; t.st.erase("counter"); ev.append(["num", t.id, 0.0, "counter"]); snd("clang", t.pos); Kits.riposte(self, t, src, bodies[x.by] if x.get("by", -1) >= 0 else t, a.get("dmg", 0.0) * mul, x); return false
	if t.has("block") and dir.dot(t.face) < -0.3:
		snd("clang", t.pos); say("spark", t.pos + t.face * 0.7, Color(1, 0.85, 0.5)); ev.append(["num", t.id, 0.0, "block"]); gain(t, 6.0); return false
	var dmg: float = a.get("dmg", 0.0) * mul; var crack := false
	if t.has("brittle") and (a.has("crack") or a.get("push", 0.0) > 0.0 or a.get("fx", []).any(func(x): return x[0] in ["stun", "lift"])):   # heated, then struck: anyone's heavy blow will do
		crack = true; t.st.erase("brittle"); dmg += 14.0; say("crack", t.pos, Color(1, 0.65, 0.3)); ev.append(["num", t.id, 0.0, "cracked"])
	if melee and src.has("ambush"): dmg += src.amount("ambush"); src.st.erase("ambush"); say("burst", t.pos, Color(0.7, 0.4, 1))
	if a.has("back") and dir.dot(t.face) > 0.35: dmg += a.back
	if dmg > 0.0: t.last_via = a.get("via", "")
	var did_dmg := hurt(t, dmg, src, "", dir, tall)
	if dmg > 0.0 and did_dmg <= 0.0: return false
	if not a.get("quiet", false): say("hit", t.pos, [dir, dmg, Sfx.impact(src.hero, a).trim_prefix("hit_").trim_suffix("+")]); snd(Sfx.impact(src.hero, a), t.pos)
	for x in a.get("fx", []): status(t, x[0], x[1] * (1.5 if crack and x[0] == "stun" else 1.0), x[2] if x.size() > 2 else 0.0, src, t.pos); if t.st.has(x[0]): t.st[x[0]]["via"] = a.get("via", "")
	if t.alive and not t.has("steady") and not tall:
		if a.get("push", 0.0) > 0.0: shove(t, dir * a.push)
		if a.get("pull", 0.0) > 0.0: var v := src.pos - t.pos; shove(t, v.normalized() * minf(a.pull, maxf(0.0, v.length() - 1.3)))
	if a.has("tally"):   # the third blade to the same foe pins them
		a.tally[t.id] = a.tally.get(t.id, 0) + 1
		if a.tally[t.id] == a.pin[0]: status(t, a.pin[1], a.pin[2], 0.0, src, t.pos)
	if a.get("drain", 0.0) > 0.0: heal(src, a.drain, src)
	gain(src, a.get("gain", 6.0)); return true

func gain(b: Body, n: float) -> void: b.energy = clampf(b.energy + n, 0.0, b.room())

func shove(t: Body, by: Vector2) -> void:   # carry someone this far in a third of a second
	t.move = {}; t.st.erase("shove"); t.st["shove"] = {"t": 0.32, "all": 0.32, "p": 0.0, "by": t.id, "at": by / 0.32}

# ------------------------------------------------------------------ shots
func shot(b: Body, a: Dictionary, dir: Vector2, from := Vector2.INF, target := -1) -> Dictionary:
	var s := {"id": next_id, "team": b.team, "by": b.id, "pos": from if from != Vector2.INF else b.pos + dir * 0.5, "was": b.pos, "dir": dir, "a": a, "rad": a.get("rad", 0.3), "left": a.get("range", 9.0), "mul": 1.0,
		"hit": [], "bounce": a.get("bounce", 0), "home": false, "hops": a.get("hops", 0), "target": target, "orb": false, "look": a.get("look", "orb")}
	s.was = s.pos; next_id += 1; shots.append(s); return s

func _shots(dt: float) -> void:
	var i := 0
	while i < shots.size():
		if _fly(shots[i], dt): i += 1
		else:
			var s: Dictionary = shots[i]; ev.append(["pop", s.id, s.pos]); shots.remove_at(i)
			if s.a.get("drop", false) and bodies[s.by].d.get("blades", false): zone(bodies[s.by], Kits.BLADE, map.spot(s.pos, 0.2))

func _fly(s: Dictionary, dt: float) -> bool:
	var a: Dictionary = s.a; var src: Body = bodies[s.by]; var v: float = a.speed * dt
	if s.home:   # coming back to the hand
		var to: Vector2 = src.pos - s.pos
		if not src.alive or to.length() < 0.6: return false
		s.dir = to.normalized()
	elif s.target >= 0:
		var t := bodies[s.target]
		if not t.alive: return false
		s.dir = (t.pos - s.pos).normalized()
		if s.pos.distance_to(t.pos) < t.r + 0.3: touch(src, t, a, s.dir); return false
	elif a.has("homing"):
		var best: Body = null
		for o in bodies: if o.alive and o.team != s.team and not o.has("hide") and not o.id in s.hit and s.pos.distance_to(o.pos) < 6.0 and (best == null or s.pos.distance_to(o.pos) < s.pos.distance_to(best.pos)): best = o
		if best: s.dir = s.dir.slerp((best.pos - s.pos).normalized(), minf(1.0, dt * a.homing)).normalized()
	var to: Vector2 = s.pos + s.dir * v
	if not a.get("ghostly", false) and not s.home and s.target < 0:
		if map.solid(to, minf(s.rad, 0.25)):
			if s.bounce > 0:
				s.bounce -= 1; s.mul *= 1.4; s.hit.clear(); snd("discus", s.pos)
				var nx := map.solid(Vector2(to.x, s.pos.y), 0.2); var ny := map.solid(Vector2(s.pos.x, to.y), 0.2)
				if nx or not ny: s.dir.x = -s.dir.x
				if ny or not nx: s.dir.y = -s.dir.y
				to = s.pos + s.dir * v
			elif a.get("back_again", false): s.home = true; s.hit.clear(); return true
			else: _burst(s, src); return false
		for z in zones:   # walls of water stop enemy shots
			if z.a.get("wall", false) and z.team != s.team and z.delay <= 0.0 and MapData.near_seg(to, z.pos - z.side, z.pos + z.side) < 0.35 + s.rad * 0.5: say("spark", s.pos, Color(0.5, 0.9, 1)); return false
	s.pos = to; s.left -= v
	if a.has("strike") and (s.pos.distance_to(src.pos) < s.rad + 0.4 or s.left <= 0.0):   # the boar is here: hit him
		if not src.alive or s.pos.distance_to(src.pos) > 3.0: return false
		var st: Dictionary = a.strike; s.a = st; s.dir = src.aim_dir(); s.pos = src.pos + s.dir * 0.6; s.was = s.pos; s.left = st.range; s.rad = st.rad; s.hit.clear(); s.orb = false; src.face = s.dir; ev.append(["spar", src.id]); say("boom", src.pos, [2.0, Color(1, 0.8, 0.35), src.team]); snd("eitri_ex2", src.pos); return true
	elif a.has("strike"): s.dir = (src.pos - s.pos).normalized()
	if orb.hp > 0.0 and not s.orb and a.get("dmg", 0.0) > 0.0 and s.pos.distance_to(orb.pos) < 0.75 + s.rad:
		s.orb = true; hit_orb(src, a.dmg * s.mul)
		if not a.get("pierce", false): _burst(s, src); return false
	for t in bodies:
		if not t.alive or t.id == s.by or t.id in s.hit or s.target >= 0: continue
		var kin: bool = t.team == s.team
		if kin and not (a.get("heal", 0.0) > 0.0 or a.has("gift")): continue
		if s.pos.distance_to(t.pos) > t.r + s.rad or t.untouchable(): continue
		if not kin and (t.has("aegis") or (t.has("block") and s.dir.dot(t.face) < -0.3)):   # thrown back at them
			s.team = t.team; s.by = t.id; s.dir = -s.dir; s.left = a.get("range", 9.0); s.hit.clear(); s.home = false; snd("clang", t.pos); gain(t, 6.0); say("spark", s.pos, Color(1, 0.9, 0.5)); return true
		s.hit.append(t.id)
		touch(src, t, a, s.dir, s.mul)
		if not kin and s.hops > 0:   # on to the next one, if there is a next one
			for o in bodies: if o.alive and o.team != s.team and not o.has("hide") and not o.id in s.hit and s.pos.distance_to(o.pos) < 6.0: s.hops -= 1; s.dir = (o.pos - s.pos).normalized(); s.left = maxf(s.left, 7.0); ev.append(["hop", s.id]); return true
		if not kin and not a.get("pierce", false): _burst(s, src, t); return false
	if s.left <= 0.0:
		if a.get("back_again", false) and not s.home: s.home = true; s.hit.clear(); s.left = 99.0; return true
		_burst(s, src); return false
	return true

func _burst(s: Dictionary, src: Body, but: Body = null) -> void:   # some shots go off when they stop
	var a: Dictionary = s.a
	if not a.has("splash"): return
	say("boom", s.pos, [a.splash, Fx.LOOK_COL.get(s.look, Color.WHITE), s.team])
	for t in bodies: if t != but and t.team != s.team and t.alive and t.pos.distance_to(s.pos) < a.splash + t.r: touch(src, t, a, (t.pos - s.pos).normalized(), s.mul * a.get("splash_mul", 0.6))

# ------------------------------------------------------------------ marks on the ground
func zone(b: Body, a: Dictionary, at: Vector2) -> Dictionary:
	var z := {"id": next_id, "team": b.team, "by": b.id, "pos": at, "a": a, "rad": a.get("rad", 1.5), "delay": a.get("delay", 0.0), "wait": maxf(a.get("delay", 0.0), 0.01), "life": a.get("life", 0.0), "tick": 0.0, "side": Vector2.ZERO, "orb": false}
	if a.has("shape"): z.side = Form.turned(a, b.face)
	if a.get("wall", false): z.side = b.face.orthogonal() * z.rad
	next_id += 1; zones.append(z); ev.append(["zone", z.id]); return z

func _zones(dt: float) -> void:
	var i := 0
	while i < zones.size():
		if _zone(zones[i], dt): i += 1
		else: ev.append(["gone", zones[i].id]); zones.remove_at(i)

func _zone(z: Dictionary, dt: float) -> bool:
	var a: Dictionary = z.a; var src: Body = bodies[z.by]
	if a.get("follow", false):
		if not src.alive: return false
		z.pos = src.pos
	if z.delay > 0.0:
		z.delay -= dt
		if z.delay > 0.0: return true
		if a.has("snd"): snd(a.snd, z.pos)
		if z.life <= 0.0:
			say(a.get("boom", "boom"), z.pos, [z.rad, a.get("col", src.d.color), z.team, a.get("n", 0), z.side.angle()])
			_ground(z, src, a)
			if a.has("after"): zone(src, a.after, z.pos)
			return false
	z.life -= dt
	if a.has("blade"): return src.alive and z.life > 0.0
	if a.get("seed", false):
		if z.life <= 0.0: src.seed_at = Vector2.INF
		return src.alive and src.seed_at != Vector2.INF
	if z.life <= 0.0: return false
	if a.get("trap", false):
		for t in bodies:
			if t.alive and t.team != z.team and not t.untouchable() and t.pos.distance_to(z.pos) < z.rad:
				say("petals", z.pos, src.d.color); snd("bloom", z.pos); touch(src, t, a, (t.pos - z.pos).normalized()); return false
		return true
	if a.has("suck"):
		for t in bodies: if t.alive and t.team != z.team and not t.untouchable() and not t.has("steady") and t.pos.distance_to(z.pos) < z.rad: t.pos = map.slide(t.pos + (z.pos - t.pos).limit_length(1.0) * a.suck * dt, t.r)
	if a.get("hours", false):   # time itself: foes' cooldowns stand still, friends' run
		for t in bodies: if t.alive and t.pos.distance_to(z.pos) < z.rad: for s in Body.SLOTS: if t.cd[s] > 0.0: t.cd[s] = maxf(0.0, t.cd[s] + (dt if t.team != z.team else -2.0 * dt))
	if a.has("flow"):   # a river: foes are carried along it, friends run with it
		for t in bodies:
			if not t.alive or t.aloft() or t.untouchable() or Form.out(a, z.rad, z.side, t.pos - z.pos) > 0.0: continue
			if t.team == z.team: status(t, "haste", 0.3, 0.25, src)
			elif not t.has("steady"): t.pos = map.slide(t.pos + z.side * a.flow * dt, t.r)
	z.tick -= dt
	if z.tick > 0.0: return true
	z.tick += a.get("every", 0.5)
	if a.has("spit"):   # a nest: it picks a foe in reach
		var best: Body = null
		for t in bodies: if t.alive and t.team != z.team and not t.has("hide") and t.pos.distance_to(z.pos) < z.rad and map.clear(z.pos, t.pos) and (best == null or t.pos.distance_to(z.pos) < best.pos.distance_to(z.pos)): best = t
		if best: shot(src, a.spit, (best.pos - z.pos).normalized(), z.pos); snd(a.spit.get("snd", "venom"), z.pos)
	if (not a.has("spit") or a.get("both", false)) and not a.get("wall", false): _ground(z, src, a)
	return true

func sweep(b: Body, near: Callable) -> void:   # a broom: what the other side left on the floor goes, except what they carry with them
	for i in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[i]
		if z.team == b.team or z.a.get("follow", false) or not near.call(z.pos, Form.thick(z.a, z.rad) if not z.a.get("wall", false) else z.rad): continue
		if z.a.get("seed", false): bodies[z.by].seed_at = Vector2.INF
		say("dust", z.pos); ev.append(["gone", z.id]); zones.remove_at(i)

func _ground(z: Dictionary, src: Body, a: Dictionary) -> void:
	for t in bodies:
		if t.alive and Form.out(a, z.rad, z.side, t.pos - z.pos) < t.r * 0.5:
			if t.team == z.team: touch(src, t, a, Vector2.ZERO)
			else:
				touch(src, t, a, (t.pos - z.pos).normalized())
				if a.has("lure") and not t.untouchable(): status(t, "lure", a.lure, 0.0, src, z.pos)
				if a.has("gather") and t.alive and not t.untouchable() and not t.has("steady"): shove(t, (z.pos - t.pos) * 0.85)
	if a.get("dmg", 0.0) >= 4.0 and orb.hp > 0.0 and Form.out(a, z.rad, z.side, orb.pos - z.pos) < 0.6: hit_orb(src, a.dmg)
