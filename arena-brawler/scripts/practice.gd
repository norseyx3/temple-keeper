class_name PracticeRange extends RefCounted
## The practice range: dummies that do not fight back, a count of what you did to them, and changing champion on the spot.
const REST := 2.5                # seconds without a blow before a dummy is whole again
## name, place, side, what it does: stand, walk to and fro, or spar with the one named after it
const PLACES := [["Dummy", Vector2(0, -2.6), 1, "stand"], ["Walking foe", Vector2(6.5, -1.5), 1, "walk"], ["Walking friend", Vector2(-6.5, -1.5), 0, "walk"], ["Sparring friend", Vector2(-3.4, -6.0), 0, "spar"], ["Sparring foe", Vector2(-1.8, -6.0), 1, "spar"]]
const BLOW := 14.0               # what a sparring dummy's blow takes
var free := false                # cooldowns and energy cost nothing
var spar_t := 0.0
var sim: Sim
var counts := {}                 # id -> {sum, t: since the first blow, idle: since the last}
var home := {}
var hp := {}
var spared := {}                 # what the sparring did, which is none of your doing

func setup(s: Sim) -> void:
	sim = s
	for p in PLACES:
		var b := sim.add("polyphemus", p[2], p[0]); b.d = b.d.duplicate(); b.d.merge({"model": "dummy", "h": 1.75, "top": 12.6, "color": Color(0.84, 0.7, 0.42), "speed": 3.0, "name": p[0]}, true); b.d.erase("passive"); b.r = 0.5; b.max_hp = 400.0

func place(me: Body) -> void:
	sim.state = Sim.FIGHT; sim.clock = 0.0; me.pos = sim.map.spot(sim.map.orb + Vector2(0, 5.5), me.r); me.was = me.pos; me.face = Vector2.UP; me.cmd.aim = me.pos + Vector2.UP * 4.0
	for i in PLACES.size():
		var b := sim.bodies[i + 1]; b.pos = sim.map.spot(sim.map.orb + PLACES[i][1] + Vector2(0, 3.0), b.r); b.was = b.pos; b.face = Vector2.DOWN; home[b.id] = b.pos; counts[b.id] = {"sum": 0.0, "t": 0.0, "idle": 9.0}; b.fresh(); hp[b.id] = b.hp

func before(dt: float, me: Body) -> void:
	if free: refill(me)
	else: me.energy = minf(100.0, me.energy + 6.0 * dt)
	spar_t -= dt; var strike := spar_t <= 0.0
	if strike: spar_t = 1.1
	for i in PLACES.size():
		var b := sim.bodies[i + 1]; var to: Vector2 = home[b.id]
		if PLACES[i][3] == "walk": to += Vector2(cos(sim.time * 0.6 + i) * 2.0, sin(sim.time * 0.9 + i) * 2.4)
		b.cmd.move = (to - b.pos).limit_length(1.0) if b.pos.distance_to(to) > 0.15 else Vector2.ZERO; b.cmd.press = 0; b.cmd.hold = 0; b.cmd.aim = me.pos
		if PLACES[i][3] == "spar":
			var o := sim.bodies[4 if i == 4 else 5]; b.cmd.aim = o.pos
			if strike and b.alive and o.alive and not b.helpless() and b.pos.distance_to(o.pos) < 2.6:
				sim.ev.append(["spar", b.id]); sim.snd("hit", o.pos); spared[o.id] = BLOW; sim.hurt(o, BLOW, b)

func after(dt: float) -> void:
	for i in PLACES.size():
		var b := sim.bodies[i + 1]; var c: Dictionary = counts[b.id]; var kin: bool = PLACES[i][2] == 0; var did: float = ((b.hp - hp[b.id]) if kin else (hp[b.id] - b.hp)) + spared.get(b.id, 0.0) * (1.0 if kin else -1.0); spared.erase(b.id)
		c.idle += dt; c.t += dt
		if did > 0.01:
			if c.idle > REST: c.sum = 0.0; c.t = 0.0
			c.sum += did; c.idle = 0.0
		if b.alive and c.idle > REST:
			if PLACES[i][3] == "spar":   # they wear each other down, but never out
				b.cap = b.max_hp
				if b.hp < b.max_hp * 0.2: b.hp = b.max_hp * (0.6 if kin else 1.0)
			elif kin: b.hp = minf(b.hp, b.max_hp * 0.35); b.cap = b.max_hp   # always somebody to mend
			else: b.hp = b.max_hp; b.cap = b.max_hp
		hp[b.id] = b.hp

func line(id: int) -> String:    # what stands over a dummy
	var c: Dictionary = counts.get(id, {})
	return "%d in all  ·  %d a second" % [roundi(c.sum), roundi(c.sum / maxf(1.0, c.t - c.idle))] if c and c.sum > 0.5 and c.idle < 4.0 else ""

func refill(me: Body) -> void:    # everything is ready again, at once
	me.energy = 100.0
	for s in Body.SLOTS: if s != "m1": me.cd[s] = 0.0

func swap(me: Body, hero: String) -> void:   # somebody else steps in where you stand; nothing else changes
	var at := me.pos; var way := me.face; var full := me.energy
	for l in [sim.shots, sim.zones]: for x in l: if x.by == me.id: sim.ev.append(["quit" if l == sim.shots else "gone", x.id])
	sim.shots = sim.shots.filter(func(x): return x.by != me.id); sim.zones = sim.zones.filter(func(x): return x.by != me.id)
	me.setup(hero); Runes.wear(me, Settings.runes); me.name = me.d.name; me.pos = sim.map.spot(at, me.r); me.was = me.pos; me.face = way; me.energy = full
