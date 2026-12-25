class_name Labours extends RefCounted
## The Twelve Labours: fights against the computer, one round each, with a rule of their own. The sim asks this object who stands
## where, who comes next and when it is over; everything else is the ordinary fight.
## foes: [champion, name]. friends: how many stand with you. start: how many foes are there at first; when one falls, `more` of the
## others come. hp, dmg, big, quick: against a normal champion. limit: seconds you have. rule: see below.
const LIST := [
	{"id": "lion", "name": "The Nemean Lion", "map": "olympus", "friends": 1, "foes": [["achilles", "The Lion"]], "hp": 1.9, "dmg": 1.1, "big": 1.2, "rule": "hide",
		"about": "Nothing gets through his hide from the front, so get behind him.", "aside": "The lion was busy. Achilles is standing in."},
	{"id": "hydra", "name": "The Lernaean Hydra", "map": "asphodel", "friends": 1, "foes": [["tiamat", "Head"], ["tiamat", "Head"], ["tiamat", "Head"], ["tiamat", "Head"], ["tiamat", "Head"], ["tiamat", "Head"], ["tiamat", "Head"]], "hp": 0.42, "dmg": 0.5, "start": 1, "more": 2, "count": "heads left",
		"about": "For each head that falls, two more come. There are seven in all.", "aside": "Tiamat has the heads for it."},
	{"id": "hind", "short": "Follow the marks", "name": "The Ceryneian Hind", "map": "kunlun", "friends": 0, "foes": [["tuer_shen", "The Hind"]], "hp": 0.6, "quick": 1.06, "limit": 90.0, "rule": "runs",
		"about": "She never fights back. She runs. Follow the marks and bring her down in time.", "aside": "Nobody could find the deer, so chase the rabbit."},
	{"id": "boar", "name": "The Erymanthian Boar", "map": "yggdrasil", "friends": 1, "foes": [["set", "The Boar"]], "hp": 2.7, "dmg": 1.05, "big": 1.35, "rule": "anger",
		"about": "One very large boar. The more he is hurt, the faster he gets.", "aside": "Set has been a boar before."},
	{"id": "stables", "name": "The Augean Stables", "map": "asphodel", "friends": 1, "foes": [["khepri", "Khepri"], ["khepri", "Khepri"], ["khepri", "Khepri"], ["khepri", "Khepri"], ["khepri", "Khepri"], ["khepri", "Khepri"], ["khepri", "Khepri"]], "hp": 0.3, "dmg": 0.35, "start": 3, "more": 1, "limit": 100.0, "count": "to clear out",
		"about": "Clear out all seven before the time is up.", "aside": "Nobody knows more about dung than Khepri."},
	{"id": "birds", "name": "The Stymphalian Birds", "map": "xibalba", "friends": 1, "foes": [["quetzalcoatl", "Bird"], ["itzpapalotl", "Bird"], ["horus", "Bird"], ["caer_ibormeith", "Bird"], ["camazotz", "Bird"]], "hp": 0.36, "dmg": 0.36, "count": "still flying",
		"about": "Five at once, and none of them can take much.", "aside": "One is a bat and one is a butterfly. It was short notice."},
	{"id": "bull", "name": "The Cretan Bull", "map": "xibalba", "friends": 1, "foes": [["poseidon", "The Bull"]], "hp": 2.4, "dmg": 1.05, "big": 1.3, "rule": "steady",
		"about": "He can't be stunned, slowed, held or pushed.", "aside": "Poseidon sent the bull. Poseidon can answer for it."},
	{"id": "mares", "short": "Every blow mends them", "name": "The Mares of Diomedes", "map": "kunlun", "friends": 2, "foes": [["lilith", "Mare"], ["dullahan", "Mare"], ["ne_zha", "Mare"]], "hp": 0.8, "rule": "bite",
		"about": "They eat people. Whatever they do to you mends them.", "aside": "The Dullahan at least brought a horse."},
	{"id": "belt", "short": "One against one", "name": "The Belt of Hippolyta", "map": "duat", "friends": 0, "foes": [["atalanta", "Hippolyta"]], "hp": 0.8, "ring": 20.0,
		"about": "One against one, and the ground closes in after twenty seconds.", "aside": "Atalanta is looking after the belt."},
	{"id": "cattle", "name": "The Cattle of Geryon", "map": "olympus", "friends": 1, "foes": [["hecate", "Geryon"], ["hecate", "Geryon"], ["hecate", "Geryon"]], "hp": 1.1, "dmg": 0.42, "rule": "one",
		"about": "Three bodies and one life. Hurt any of them and you hurt them all.", "aside": "Hecate has always been three people."},
	{"id": "apples", "name": "The Apples of the Hesperides", "map": "duat", "friends": 1, "foes": [["fafnir", "Ladon"], ["geshtinanna", "Hesperid"]], "rule": "apples",
		"about": "The first side to take the ambrosia three times wins. The fallen are back in four seconds.", "aside": "Fafnir is used to guarding gold."},
	{"id": "hound", "name": "The Hound of Hades", "map": "asphodel", "friends": 2, "foes": [["hades", "Left head"], ["ah_puch", "Middle head"], ["charon", "Right head"]], "dmg": 0.8, "hp": 0.75, "rule": "rise",
		"about": "Whoever falls gets up again after ten seconds, unless all three are down.", "aside": "Good boy."},
]
const APPLES := 3
const BACK := {"rise": 10.0, "apples": 4.0}
var x: Dictionary
var sim: Sim
var foes_: Array[Body] = []
var next := 0                    # which of the foes comes next
var pool := 0.0                  # the one life of three bodies

static func of(id: String) -> Dictionary:
	for l in LIST: if l.id == id: return l
	return {}
static func after(id: String) -> String:   # the one that follows, or nothing
	for i in LIST.size() - 1: if LIST[i].id == id: return LIST[i + 1].id
	return ""

static func company(hero: String, id: String) -> Array:   # you, and whoever goes with you: a healer first, then somebody who does what you don't
	var l_ := of(id); var there: Array = l_.foes.map(func(f): return f[0]); var out := [hero]; var plan := ["Support", "Tank"] if Heroes.DATA[hero].role != "Support" else ["Tank", "Ranged"]
	if Heroes.DATA[hero].role == "Tank": plan = ["Support", "Ranged"]
	for i in l_.friends: var l := Heroes.ORDER.filter(func(h): return Heroes.DATA[h].role == plan[i] and not h in out and not h in there); out.append(l[randi() % l.size()])
	return out

func _init(id: String) -> void: x = of(id)

func enter(s: Sim) -> void:      # you and your friends are in already
	sim = s; s.labour = self; s.use_boons = false; s.close_at = x.get("ring", INF if x.has("limit") or x.get("rule", "") == "apples" else 110.0)
	for f in x.foes:
		var b := s.add(f[0], 1, f[1]); var big: float = x.get("big", 1.0); foes_.append(b)
		b.max_hp = roundf(b.max_hp * x.get("hp", 1.0)); b.dmg_mul = x.get("dmg", 1.0); b.speed_mul = x.get("quick", 1.0); b.r *= sqrt(big)
		if big != 1.0: b.d = b.d.duplicate(); b.d.h *= big
		if x.get("rule", "") == "bite": b.drain = 0.3

func place() -> void:            # after everyone has been put in their room: some of the foes are still on their way
	next = x.get("start", foes_.size()); pool = foes_[0].max_hp if foes_ else 0.0
	for i in foes_.size():
		var b := foes_[i]; b.away = i >= next; b.alive = not b.away; b.pos = sim.map.spot(b.pos + Vector2.from_angle(i * 2.4) * (0.0 if i < 3 else 1.1), b.r); b.was = b.pos
	if x.get("rule", "") == "apples": sim.orb.t = 4.0
	if x.get("rule", "") == "runs": pool = 3.0

func _come(n: int, near: Vector2) -> void:
	for k in n:
		if next >= foes_.size(): return
		var b := foes_[next]; next += 1; b.away = false; b.fresh()
		b.pos = sim.map.spot(near + Vector2.from_angle(TAU * k / maxi(n, 1) + 0.7) * 1.3 if x.get("more", 0) == 2 else sim.map.spawns[1][next % sim.map.spawns[1].size()], b.r); b.was = b.pos; b.face = (sim.map.orb - b.pos).normalized()
		sim.status(b, "ghost", 0.8, 0.0, b); sim.ev.append(["come", b.id]); sim.snd("bloom", b.pos)

func fell(b: Body) -> void:
	b.rest = BACK.get(x.get("rule", ""), 0.0)
	if b.team == 1 and x.has("more"): _come(x.more, b.pos)
	if x.get("rule", "") == "apples" and b.team == 0: b.rest = BACK.apples

func tick(dt: float) -> void:
	match x.get("rule", ""):
		"hide":   # he is slow to turn, which is the whole trick
			var b := foes_[0]; sim.status(b, "styx", 0.5, 0.0, b); var v: Vector2 = b.cmd.aim - b.pos
			b.cmd.aim = b.pos + Vector2.from_angle(rotate_toward(b.face.angle(), v.angle(), dt * 2.1)) * maxf(v.length(), 1.0)
		"runs":   # her tracks: every so often you are told where she is
			var b := foes_[0]; var you := sim.bodies[0]; pool -= dt
			if pool > 0.0 or not b.alive or not you.alive: return
			pool = 4.0; if not sim.shown(you, b): sim.marks[0] = {"by": you.id, "foe": b.id, "pos": b.pos, "t": sim.time}; sim.ev.append(["mark", you.id, b.id, b.pos])
		"steady": sim.status(foes_[0], "steady", 0.5, 0.0, foes_[0])
		"anger": foes_[0].speed_mul = 1.0 + 0.4 * (1.0 - foes_[0].hp / foes_[0].max_hp)
		"bite": for b in foes_: b.cap = b.max_hp
		"one":
			var was := pool
			for b in foes_: pool = pool + b.hp - was if b.alive else -99999.0
			pool = minf(pool, foes_[0].max_hp)
			for b in foes_:
				if not b.alive: continue
				if pool <= 0.0: b.hp = 0.0; sim._fall(b)
				else: b.hp = pool; b.cap = minf(b.max_hp, pool + Sim.RECOVER)
		"rise", "apples":
			for b in sim.bodies:
				if b.alive or (b.team == 0 and x.rule == "rise"): continue
				b.rest -= dt
				if b.rest > 0.0: continue
				b.fresh()
				if x.rule == "apples": b.pos = sim.map.spawns[b.team][b.id % sim.map.spawns[b.team].size()]
				else: b.hp = b.max_hp * 0.4
				b.pos = sim.map.spot(b.pos, b.r); b.was = b.pos; sim.ev.append(["come", b.id]); sim.snd("bloom", b.pos)

func verdict() -> int:           # 0 you did it, 1 you did not, -1 not over
	if x.get("rule", "") == "apples":
		for t in 2: if apples(t) >= APPLES: return t
		return -1
	if not foes_.any(func(b): return b.alive or b.away): return 0
	if not sim.bodies.any(func(b): return b.team == 0 and b.alive): return 1
	return 1 if x.has("limit") and sim.clock >= x.limit else -1

func apples(t: int) -> int:
	var n := 0
	for b in sim.bodies: if b.team == t: n += b.tally.orbs
	return n

func stands() -> String:         # one line under the clock
	if x.get("rule", "") == "apples": return "Ambrosia: %d to %d, first to %d" % [apples(0), apples(1), APPLES]
	if x.get("rule", "") == "rise":
		var down := foes_.filter(func(b): return not b.alive)
		if down: down.sort_custom(func(a, b): return a.rest < b.rest); return "%s is up again in %d" % [down[0].name, ceili(down[0].rest)]
		return "Three heads up"
	if x.has("count"): var n := foes_.filter(func(b): return b.alive or b.away).size(); return "%d %s" % [n, x.count]
	return x.get("short", x.name)

# ---- what you have done: Settings.labours holds, for each, [the hardest bots you did it against, your quickest time there]
const LAUREL := [Color(0.80, 0.52, 0.30), Color(0.78, 0.84, 0.92), Color(1.0, 0.80, 0.32)]
static func done(id: String) -> int: return Settings.labours[id][0] if Settings.labours.has(id) else -1
static func keep(id: String, hard: int, secs: float) -> bool:   # true when it is better than before
	var o: Array = Settings.labours.get(id, [-1, 9999.0])
	if hard < o[0] or (hard == o[0] and secs >= o[1]): return false
	Settings.labours[id] = [hard, snappedf(secs, 0.1)]; Settings.save(); return true
