class_name MoreKits
## The fighters of 23 December: China, Egypt, the North and more Greeks. Numbers in heroes.gd, shared rules in kits.gd.
const WHO := ["hou_yi", "horus", "chang_e", "patroclus", "hephaestus", "ne_zha", "set", "ra", "freya", "loki", "thor", "khepri", "arachne", "xochipilli", "charon", "heimdall", "sun_wukong", "quetzalcoatl", "xiuhtecuhtli"]
# how thrown attacks look and sound: [look, sound, loudness, pitch, seconds of the attack clip]
const SHOTS := {"hou_yi": ["sunarrow", "arrow", -2, 0.75, 0.6], "horus": ["quill", "arrow", -7, 1.3, 0.45], "chang_e": ["moon", "discus", -7, 1.5, 0.4], "patroclus": ["javelin", "swing", -2, 0.9, 0.5],
	"hephaestus": ["slag", "splash", -6, 0.6, 0.5], "set": ["sand", "wind", -3, 1.5, 0.5], "freya": ["dart", "chisel", -8, 1.5, 0.5], "khepri": ["dawn", "soul", -9, 1.7, 0.3],
	"arachne": ["silk", "thorn", -10, 1.4, 0.45], "xochipilli": ["blossom", "bloom", -9, 1.3, 0.35], "charon": ["coin", "chime", -9, 1.3, 0.3], "quetzalcoatl": ["plume", "arrow", -9, 1.5, 0.35]}
const BOND := 18.0               # metres within which the lovers feel each other
# when a bot presses what: any line that holds is enough. on = aiming at a foe, r = closer than, min = further than, weak = own health below,
# near / foes / low = foes within 6 m, foes within 12 m, friends hurt, hurt = a friend to look after, far = away from the altar with nobody about
const BOT := {
	"chang_e": {"alt": [{"petals": 3, "r": 16}], "shift": [{"weak": 0.6, "near": 1}, {"far": true}], "e": [{"on": true, "r": 16}], "q": [{"foes": 2, "r": 14}]},
	"hou_yi": {"alt": [{"foes": 1, "weak": 0.75}, {"foes": 1, "low": 1}], "shift": [{"on": true, "r": 11, "min": 4}, {"far": true}], "e": [{"on": true, "r": 20}], "q": [{"on": true, "foes": 2, "r": 18}]},
	"patroclus": {"alt": [{"on": true, "r": 3.4}], "shift": [{"on": true, "r": 12, "min": 6, "health": 0.6}, {"weak": 0.35, "near": 1}, {"far": true}], "e": [{"weak": 0.6}, {"low": 1}], "q": [{"on": true, "foes": 1, "r": 18}]},
	"hephaestus": {"alt": [{"r": 4.0}], "shift": [{"weak": 0.6, "foes": 1}, {"far": true}], "e": [{"altar": true, "no_sentry": true}], "q": [{"on": true, "foes": 2, "r": 18}]},
	"ne_zha": {"alt": [{"on": true, "r": 15}], "shift": [{"on": true, "r": 14, "min": 5}, {"weak": 0.35, "near": 1}, {"far": true}], "e": [{"on": true, "r": 14}], "q": [{"near": 1, "foes": 2}]},
	"set": {"alt": [{"on": true, "r": 15, "min": 5, "health": 0.5}], "shift": [{"weak": 0.5, "near": 1}], "e": [{"on": true, "r": 16}], "q": [{"foes": 2, "r": 16}]},
	"ra": {"alt": [{"on": true, "r": 9}], "shift": [{"weak": 0.6, "near": 1}, {"far": true}], "e": [{"on": true, "r": 24}], "q": [{"on": true, "foes": 2, "r": 20}]},
	"freya": {"alt": [{"on": true, "r": 18}], "shift": [{"weak": 0.7, "near": 1}, {"far": true}], "e": [{"on": true, "r": 15}], "q": [{"on": true, "foes": 1, "r": 18}]},
	"loki": {"alt": [{"on": true, "r": 16}], "shift": [{"on": true, "r": 14, "min": 5}, {"weak": 0.4, "near": 1}], "e": [{"on": true, "r": 12, "min": 4}, {"weak": 0.4, "near": 1}], "q": [{"foes": 2, "r": 10}]},
	"thor": {"alt": [{"on": true, "r": 17, "min": 3.5}], "shift": [{"on": true, "r": 15, "min": 5, "health": 0.4}, {"far": true}], "e": [{"near": 1, "r": 5}], "q": [{"near": 1, "foes": 2}]},
	"horus": {"shift": [{"on": true, "r": 10, "min": 3}, {"far": true}], "e": [{"foes": 1, "weak": 0.7}, {"foes": 2}], "q": [{"on": true, "foes": 2, "r": 14}]},
	"khepri": {"alt": [{"hurt": true}], "shift": [{"weak": 0.6, "near": 1}], "e": [{"on": true, "r": 16}, {"low": 1, "hurt": true}], "q": [{"foes": 1, "low": 2}, {"foes": 3}]},
	"arachne": {"alt": [{"hurt": true}], "shift": [{"weak": 0.55, "near": 1}], "e": [{"low": 1, "foes": 1}, {"on": true, "r": 12}], "q": [{"foes": 2, "low": 1}]},
	"xochipilli": {"alt": [{"low": 1}, {"weak": 0.6}], "shift": [{"weak": 0.6, "near": 1}, {"far": true}], "e": [{"on": true, "r": 16}], "q": [{"foes": 2, "low": 1}, {"foes": 3}]},
	"charon": {"shift": [{"weak": 0.6, "near": 1}, {"far": true}], "e": [{"low": 1}, {"on": true, "r": 11}], "q": [{"foes": 2, "low": 1}]},
	"heimdall": {"alt": [{"foes": 1, "weak": 0.75}, {"foes": 2, "low": 1}], "e": [{"on": true, "r": 8}], "q": [{"foes": 2, "r": 16}]},
	"xiuhtecuhtli": {"alt": [{"on": true, "r": 20}], "shift": [{"on": true, "r": 13, "min": 5, "health": 0.4}, {"weak": 0.3, "near": 1}, {"far": true}], "e": [{"foes": 1, "weak": 0.8, "r": 9}, {"low": 1, "foes": 1}], "q": [{"foes": 2, "r": 9}]},
	"sun_wukong": {"alt": [{"on": true, "r": 11, "min": 5}, {"far": true}], "shift": [{"weak": 0.5, "near": 1}], "e": [{"near": 1, "r": 4}], "q": [{"near": 1, "foes": 2}]},
	"quetzalcoatl": {"alt": [{"hurt": true, "low": 1}], "shift": [{"weak": 0.6, "near": 1}], "e": [{"low": 1, "foes": 1}], "q": [{"foes": 2, "low": 1, "on": true}]}}

static func interrupt(f: Fighter) -> void:
	for k in ["burst", "sun_dive", "thread", "rain", "heat", "cloud", "whirl", "peak", "coals"]: f.vars.erase(k)
	set_down(f)

static func again(f: Fighter, slot: String) -> bool:
	return f.hero == "charon" and slot == "alt" and passenger(f) != null

static func passenger(f: Fighter) -> Fighter:
	for t in f.match_.friends(f.team): if t != f and t.has("aboard") and (t.st.aboard[2] == f or f.match_.remote): return t
	return null
static func set_down(f: Fighter) -> void:
	if f.match_ == null or f.hero != "charon" or f.match_.remote: return
	var t := passenger(f)
	if t: t.drop("aboard"); t.velocity = f.velocity * 0.5 + Vector3.UP * 3.0

static func lover(f: Fighter) -> Fighter:   # the other half of the pair, on the same side
	var id: String = {"chang_e": "hou_yi", "hou_yi": "chang_e", "patroclus": "achilles"}.get(f.hero, "")
	for t in f.match_.friends(f.team): if t.hero == id: return t
	return null

static func fell(f: Fighter, by) -> void:   # someone has died
	var m := f.match_
	var t := lover(f)
	if t:
		t.give("fury", 10.0 if t.hero == "achilles" else 6.0, 1.4 if t.hero == "achilles" else 1.3)
		m.notice.emit("%s has lost %s" % [t.d.name, f.d.name], f.team); Fx.burst(m, t.center(), Color(1, 0.35, 0.25), 24, 4.0)
	if by is Fighter and by.hero == "freya" and by.vars.get("ult_t", 0.0) > 0.0:
		by.vars.ult_t += 2.0; by.heal(75.0, by)
		for n in ["fury", "haste"]: if by.has(n): by.st[n][0] += 2.0
		Fx.beam(m, f.center(), by.center(), by.d.color, 0.14, 0.4); Sfx.at(m, "chime", by.global_position, 2, 0.8)

static func floor_(m: Match, at: Vector3) -> Vector3:
	var dn := m.wall(at + Vector3.UP * 0.4, at + Vector3.DOWN * 14.0)
	return dn.position if dn else at

static func in_front(f: Fighter, reach: float, least: float) -> Array:   # foes ahead, and in the open
	return f.match_.near(f.head_pos(), reach, f.team).filter(func(t):
		var v: Vector3 = t.center() - f.head_pos()
		return v.length() < 1.6 or (f.cmd.aim_at - f.head_pos()).normalized().dot(v.normalized()) > least)

static func around(f: Fighter, r: float) -> Array:   # friends within r, me included
	return f.match_.friends(f.team).filter(func(t): return t.global_position.distance_to(f.global_position) < r)

# ---------------------------------------------------------------- petals of the moon
static func petal(f: Fighter, at: Vector3) -> void:
	if not is_instance_valid(f) or not f.alive: return
	var mine: Array = f.vars.get("petals", []).filter(func(z): return is_instance_valid(z))
	if mine.size() >= 9: mine.pop_front().queue_free()
	var z := Zone.make(f, floor_(f.match_, at), 0.4, 9.0, 99.0, func(_z): pass, [["thing", "left_petal", 0.02], ["flat", 0.45]])
	z.set_meta("bulb", true); mine.append(z); f.vars["petals"] = mine

# ---------------------------------------------------------------- primary
static func fire(f: Fighter, dt: float) -> void:
	var w: Dictionary = f.d.fire
	var m := f.match_
	if f.hero == "ra": _ray(f, dt); return
	if f.hero in FireKits.WHO: FireKits.fire(f); return
	if not f.cmd.fire or f.fire_cd > 0.0 or f.vars.get("blocking", false): return
	if w.has("reach"):
		f.fire_cd = w.rate / (1.0 + f.power("haste") * 0.3); f.vars["swing"] = 0.1 if f.hero == "loki" else 0.14
		f.body.attack(w.rate * 0.95, "attack", f.vars.swing)
		Sfx.at(m, "swing_big" if f.hero == "thor" else "swing", f.global_position, -5, 1.4 if f.hero == "loki" else 1.0)
		if f.hero == "ne_zha":
			f.vars["thrusts"] = f.vars.get("thrusts", 0) + 1
			var n := 3 if f.vars.ult_t > 0.0 else (1 if f.vars.thrusts % 3 == 0 else 0)
			for i in n: Projectile.launch(f, f.muzzle(), f.aim_dir().rotated(Vector3.UP, deg_to_rad(5.0 * (i - (n - 1) * 0.5))), {"dmg": 24.0 if n == 1 else 16.0, "speed": 52.7, "rad": 0.3, "look": "flame", "life": 0.32})
		return
	if not f.use_ammo(): return
	var quick: float = {"patroclus": 0.62, "horus": 0.7}.get(f.hero, 1.0) if f.vars.ult_t > 0.0 else 1.0
	f.fire_cd = w.rate * quick
	var s: Array = SHOTS[f.hero]
	if not f.vars.has("att") or f.time - f.vars.att > s[4] * 0.8 * quick: f.body.attack(s[4] * quick); f.vars["att"] = f.time
	Sfx.at(m, s[1], f.global_position, s[2], s[3] * m.rng.randf_range(0.96, 1.04))
	if w.has("burst"): f.vars["burst"] = [w.burst - 1, 0.07]; f.ammo = maxi(0, f.ammo - int(w.burst) + 1)
	_throw(f)

static func _throw(f: Fighter) -> void:
	var w: Dictionary = f.d.fire; var m := f.match_; var dir := f.aim_dir()
	var o := {"dmg": float(w.dmg), "look": SHOTS[f.hero][0]}
	for k in ["speed", "rad", "crit", "grav", "life", "splash", "splash_dmg", "heal", "homing"]: if w.has(k): o[k] = float(w[k])
	match f.hero:
		"chang_e": o.spin = 12.0; o.on_land = func(at): petal(f, at); o.on_end = o.on_land
		"hephaestus": o.boom = "splash"
		"khepri": o.on_hurt = func(x): _dawn(f, x)
		"arachne": o.on_hurt = func(x):
			var t = f.vars.get("thread")
			if t and is_instance_valid(t.who): t.who.heal(x * 0.85, f)
	for i in int(w.get("count", 1)):
		var d := dir
		if w.get("count", 1) == 3: d = dir.rotated(Vector3.UP, deg_to_rad(w.spread) * (i - 1))
		elif w.has("spread"): d = Kits.spread(m, dir, w.spread)
		Projectile.launch(f, f.muzzle(), d, o.duplicate())

static func _dawn(f: Fighter, x: float) -> void:   # Khepri's light goes to whoever needs it most
	var best: Fighter = null; var low := 0.995
	for t in around(f, 20.0): if t.hp / t.max_hp < low: low = t.hp / t.max_hp; best = t
	if best: best.heal(x, f); Fx.beam(f.match_, f.muzzle() + Vector3.UP * 0.3, best.center(), Color(1, 0.8, 0.45), 0.04, 0.1)

static func _ray(f: Fighter, dt: float) -> void:   # hotter the longer it stays on one foe
	var v := f.vars; var w: Dictionary = f.d.fire; var m := f.match_
	var heat: Array = v.get("heat", [null, 0.0])
	if not f.cmd.fire or f.reloading > 0.0: heat[1] = maxf(0.0, heat[1] - dt * 2.0); v["heat"] = heat; return
	if f.fire_cd > 0.0: return
	var open: bool = v.ult_t > 0.0
	if not open and not f.use_ammo(): return
	f.fire_cd = w.rate
	if not v.has("att") or f.time - v.att > 0.7: f.body.attack(0.8); v["att"] = f.time; Sfx.at(m, "gaze", f.global_position, -12, 1.8)
	var from := f.muzzle(); var dir := f.aim_dir(); var to: Vector3 = from + dir * (w.beam * (1.4 if open else 1.0))
	if open:
		var hit := m.wall(from, to, 1 | Arena.DOOR | Match.barrier_bit(1 - f.team))
		if hit: to = hit.position; if hit.collider is Barrier: hit.collider.hurt(23.0, f)
		for t in m.near(from.lerp(to, 0.5), from.distance_to(to) * 0.5 + 1.0, f.team, false):
			var c: Vector3 = t.center(); var p := Geometry3D.get_closest_point_to_segment(c, from, to)
			if Vector2(p.x - c.x, p.z - c.z).length() < t.d.r + 0.8 and absf(p.y - c.y) < 1.7: t.hurt(23.0, f, {"from": from})
		Fx.beam(m, from, to, Color(1, 0.9, 0.55), 0.7, 0.1); Fx.beam(m, from, to, Color(1, 1, 0.9), 0.3, 0.1); return
	var h := m.trace(from, to, 0.16, f.team, "foe", f); var t = h.target if h else null
	if h: to = h.pos
	if t == null:
		heat[1] = maxf(0.0, heat[1] - 0.15)
		if h and h.wall is Barrier: h.wall.hurt(w.dmg, f)
	else:
		if heat[0] != t: heat = [t, 0.0]
		heat[1] = minf(1.0, heat[1] + 0.06); t.hurt(lerpf(w.dmg, w.most, heat[1]), f, {"from": from})
		Fx.spark(m, to, Color(1, 0.8, 0.4))
	v["heat"] = heat
	Fx.beam(m, f.body.tip() if f != m.me and f.body.staff > 0.0 else from, to, Color(1, 0.8, 0.4).lerp(Color(1, 1, 0.9), heat[1]), 0.09 + 0.12 * heat[1], 0.1)

# ---------------------------------------------------------------- abilities
static func cast(f: Fighter, slot: String) -> bool:
	if f.hero in SkyKits.WHO: return SkyKits.cast(f, slot)
	if f.hero in FireKits.WHO: return FireKits.cast(f, slot)
	var m := f.match_
	var dir := f.aim_dir()
	var go := f.move_dir() if f.move_dir().length() > 0.2 else f.facing()
	go = go.normalized()
	var look := (f.cmd.aim_at - f.head_pos()).normalized()
	var here := f.global_position
	match [f.hero, slot]:
		# ---- Chang'e
		["chang_e", "alt"]:
			var mine: Array = f.vars.get("petals", []).filter(func(z): return is_instance_valid(z))
			if mine.is_empty(): return false
			var cuts := {}
			for z in mine:
				var at: Vector3 = z.global_position + Vector3.UP * 0.9
				var p := Projectile.launch(f, at, (f.chest() - at).normalized(), {"dmg": 24.0, "speed": 52.7, "rad": 0.42, "look": "moon", "spin": 18.0, "life": 1.94, "pierce": true, "back": 0.0, "free": true, "on_pass": func(t):
					cuts[t] = cuts.get(t, 0) + 1
					if cuts[t] == 3 and t is Fighter: t.give("root", 1.3); Fx.ring(m, t.global_position, 1.6, f.d.color)})
				p.turn(); z.queue_free()
			f.vars.petals = []; Sfx.at(m, "wind", here, 2, 1.5)
		["chang_e", "shift"]:
			f.velocity = go * 8.0 + Vector3.UP * 11.0; f.grounded = false; f.give("float", 2.0)
			Fx.trail(f, 0.7, f.d.color); Sfx.at(m, "wind", here, -2, 1.3)
		["chang_e", "e"]:
			var him := lover(f)
			for t in [f] + ([him] if him and him.global_position.distance_to(here) < 25.0 else []):
				t.give("haste", 4.0, 0.25); t.give("fury", 4.0, 1.25); t.heal(40.0, f); Fx.burst(m, t.center(), Color(0.6, 1, 0.85), 20, 3.5); Fx.beam(m, f.chest(), t.chest(), Color(0.7, 1, 0.9), 0.08, 0.3)
			Sfx.at(m, "chime", here, 0, 1.2)
		["chang_e", "q"]:
			f.velocity = Vector3.UP * 12.0; f.grounded = false; f.give("invuln", 1.3); f.give("float", 2.6); f.vars.ult_t = 2.0; f.vars["rain"] = [0.75, 0]
			Fx.ring(m, here, 6.0, f.d.color); Fx.moonrise(m, here + (look * Vector3(1, 0, 1)).normalized() * 24.0 + Vector3.UP * 10.5, 4.6, f.d.color); Sfx.at(m, "song", here, 4, 1.4)
		# ---- Hou Yi
		["hou_yi", "alt"]:
			f.ward = maxf(f.ward, 90.0); var her := lover(f)
			for t in around(f, 9.0):
				if t == f: continue
				t.ward = maxf(t.ward, 100.0 if t == her else 45.0); f.stats.heal += 25.0; f.gain_faith(20.0); Fx.ring(m, t.global_position, 1.3, f.d.color)
			Fx.wave(f, here, 9.0); Sfx.at(m, "ward", here)
		["hou_yi", "shift"]:
			var her := lover(f)
			if her and her.global_position.distance_to(here) < 35.0 and look.dot((her.center() - f.head_pos()).normalized()) > 0.93 and m.sees(f.head_pos(), her.center()):
				var v: Vector3 = her.global_position + Vector3.UP * 1.0 - here; var secs := clampf(v.length() / 36.0, 0.12, 0.9)
				f.dash(v / secs, secs); f.vars["to_her"] = true
				for t in [f, her]: t.ward = maxf(t.ward, 60.0)
				Fx.beam(m, f.chest(), her.chest(), Color(1, 0.6, 0.7), 0.1, secs)
			else:
				f.dash(go * 23.0, 0.42); f.vars["ram"] = {"t": 0.46, "dmg": 45.0, "hit": [], "knock": 3.0, "up": 8.0, "stun": 0.35}
			Fx.trail(f, 0.5, f.d.color); Sfx.at(m, "charge", here)
		["hou_yi", "e"]:
			_sun(f, Kits.ground(f, 26.0), 0.65, 3.4, 75.0, 0.85)
		["hou_yi", "q"]:
			f.vars.ult_t = 2.8; f.vars["rain"] = [0.2, 0, Kits.ground(f, 28.0)]; f.give("guard", 2.8, 0.45)
			Sfx.at(m, "horn", here, 0, 0.8)
		# ---- Patroclus
		["patroclus", "alt"]:
			f.velocity += f.facing() * 6.0; Fx.wedge(f, 4.2, 60.0); Sfx.at(m, "clang", here, 0, 0.7)
			for t in in_front(f, 4.2, 0.45):
				t.hurt(45.0, f, {"from": here})
				if t is Fighter: t.knock((t.global_position - here).normalized() * Vector3(1, 0, 1) * 11.0 + Vector3.UP * 3.0); t.give("stun", 0.6)
		["patroclus", "shift"]:
			f.dash(f.facing() * 26.0, 0.55); f.vars["ram"] = {"t": 0.58, "dmg": 45.0, "hit": [], "knock": 8.0, "stun": 0.0}
			Fx.trail(f, 0.6, f.d.color); Sfx.at(m, "charge", here, 0, 1.2)
		["patroclus", "e"]:
			var t := Kits.aimed(f, 22.0, 0.9, f.team)
			if t == null or t.hp > t.max_hp - 10.0: t = f
			t.heal(90.0, f); Fx.heal(m, t.center()); Fx.beam(m, f.muzzle(), t.chest(), Color(0.6, 1, 0.7), 0.08, 0.25); Sfx.at(m, "heal", t.global_position)
		["patroclus", "q"]:
			f.vars.ult_t = 8.0; f.give("guard", 8.0, 0.35); f.give("fury", 8.0, 1.35); f.give("haste", 8.0, 0.25); f.ward = maxf(f.ward, 175.0); f.ammo = f.d.fire.ammo; f.reloading = 0.0
			Fx.ring(m, here, 4.0, Color(1, 0.8, 0.4)); Sfx.at(m, "clang", here, 3, 0.6)
		# ---- Hephaestus
		["hephaestus", "alt"]:
			Fx.slash(f, 4.4, 170.0, look); Sfx.at(m, "swing_big", here); var any := false
			for t in in_front(f, 4.4, 0.4):
				any = true; t.hurt(60.0, f, {"from": here})
				if t is Fighter: t.knock((t.global_position - here).normalized() * Vector3(1, 0, 1) * 10.0 + Vector3.UP * 4.0)
			for g in m.things:
				if g is Gadget and g.owner_ == f and g.global_position.distance_to(here) < 4.5: g.mend(90.0); any = true; Fx.burst(m, g.center(), Color(1, 0.75, 0.35), 12, 3.0)
			if any: Sfx.at(m, "clang", here, 0, 0.8)
		["hephaestus", "shift"]:
			f.ward = maxf(f.ward, 75.0); f.give("haste", 2.0, 0.35); f.drop("slow")
			Fx.escort(f, "handmaid", 2, 2.0)
			Sfx.at(m, "ward", here, 0, 0.8)
		["hephaestus", "e"]:
			for g in m.things.duplicate(): if g is Gadget and g.owner_ == f: g.gone()
			Gadget.make(f, "sentry", floor_(m, Kits.ground(f, 5.0)), f.cmd.yaw); Sfx.at(m, "clang", here, 0, 0.6)
		["hephaestus", "q"]:
			var at := Kits.ground(f, 22.0); f.vars.ult_t = 6.0
			for g in m.things: if g is Gadget and g.owner_ == f: g.over = 8.0; g.mend(150.0)
			Fx.quake(m, at, 7.0, Color(1, 0.5, 0.2)); Fx.wave(f, at, 7.0); Fx.geysers(m, at, 7.0, Color(1, 0.48, 0.14)); m.shaken.emit(at, 0.8); Sfx.at(m, "quake", at, 4)
			for t in m.near(at + Vector3.UP, 7.0, f.team): t.hurt(110.0, f, {"from": at}); if t is Fighter: t.knock(Vector3.UP * 7.0)
			_burn(f, at, 7.0, 6.0, 32.0, 0.4, "column", 5.0, [["lava", 7.0, Color(1, 0.5, 0.16)]])
		# ---- Ne Zha
		["ne_zha", "alt"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 42.0, "speed": 55.8, "rad": 0.5, "look": "hoop", "spin": 14.0, "life": 1.94, "pierce": true, "back": 0.32, "on_pass": func(t): if t is Fighter: t.give("slow", 1.2, 0.35)})
			Sfx.at(m, "discus", here, 0, 0.8)
		["ne_zha", "shift"]:
			f.give("haste", 2.5, 0.7); f.drop("slow"); f.drop("root"); Fx.trail(f, 2.4, Color(1, 0.6, 0.25)); Sfx.at(m, "charge", here, 0, 1.4)
		["ne_zha", "e"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 38.0, "speed": 65.1, "rad": 0.4, "look": "sash", "life": 0.29, "on_hit": func(t: Fighter, _p): t.give("root", 1.4); Fx.beam(m, f.muzzle(), t.center(), Color(0.95, 0.25, 0.3), 0.12, 0.5)})
			Sfx.at(m, "swing", here, 2, 0.8)
		["ne_zha", "q"]:
			f.vars.ult_t = 7.0; f.give("haste", 7.0, 0.35); f.give("guard", 7.0, 0.3); f.give("fury", 7.0, 1.35)
			Fx.burst(m, f.center(), Color(1, 0.6, 0.25), 50, 6.0); Sfx.at(m, "horn", here, 0, 1.4)
		# ---- Set
		["set", "alt"]:
			var t := Kits.aimed_foe(f, 17.0, 0.93)
			if t == null: return false
			var spot := here; var found := false
			for a in [PI, PI * 0.75, -PI * 0.75, PI * 0.5, -PI * 0.5]:   # behind them, or beside them if there is a wall
				var at: Vector3 = t.global_position + t.facing().rotated(Vector3.UP, a) * 1.9
				if m.wall(t.center(), at + Vector3.UP): continue
				var g := m.wall(at + Vector3.UP * 1.2, at + Vector3.DOWN * 2.5)
				if g: spot = g.position + Vector3.UP * 0.05; found = true; break
			if not found: return false
			Fx.burst(m, f.center(), Color(0.9, 0.65, 0.35), 26, 4.0)
			f.global_position = spot; f.velocity = Vector3.ZERO; f.reset_physics_interpolation(); f.fire_cd = 0.0
			if not f.human: f.cmd.yaw = m.arena.yaw_to(spot, t.global_position)
			Fx.burst(m, f.center(), Color(0.9, 0.65, 0.35), 26, 4.0); Sfx.at(m, "blink", spot, 0, 0.7)
		["set", "shift"]:
			f.give("invuln", 1.0); f.give("haste", 1.0, 0.7); f.drop("root"); f.drop("slow"); f.body.dance = 0.9
			Fx.trail(f, 1.0, Color(0.9, 0.65, 0.35)); Fx.whirl(f, "sand", 1.0); Fx.burst(m, f.center(), Color(0.9, 0.65, 0.35), 40, 5.0); Sfx.at(m, "wind", here, 3, 0.7)
		["set", "e"]:
			var at := Kits.ground(f, 18.0); Sfx.at(m, "wind", at, 3, 0.6)
			Zone.make(f, at, 4.6, 5.0, 0.3, func(z: Zone):
				for t in m.foes(f.team): if z.inside(t): t.hurt(8.0, f, {"from": z.global_position}); t.give("slow", 0.5, 0.35), [["column", 4.6, 8.0], ["vapour", 4.6, Color(0.9, 0.7, 0.4), 6.0]])
		["set", "q"]:
			var at := Kits.ground(f, 22.0); f.vars.ult_t = 3.5; Fx.quake(m, at, 8.0, Color(0.8, 0.25, 0.15)); Sfx.at(m, "thunder", at, 4, 0.6); m.shaken.emit(at, 0.7)
			Zone.make(f, at, 8.5, 3.5, 0.1, func(z: Zone):
				for t in m.foes(f.team):
					if not z.inside(t): continue
					var v: Vector3 = (z.global_position + Vector3.UP * 3.0 - t.center()) * Vector3(1, 0.0 if t.grounded else 1.0, 1)   # whoever is in the air is dragged up or down as well
					if v.length() > 1.0 and not t.has("invuln"): t.impulse = t.impulse.lerp(v.normalized() * (6.5 if t.max_hp < 450.0 else 4.0), 0.6)
					t.hurt(7.0 if v.length() > 2.5 else 11.0, f, {"from": z.global_position}), [["ball", 8.5, 3.0], ["chaos", 2.6, 3.4], ["vapour", 8.0, Color(0.6, 0.2, 0.15), 6.0]])
		# ---- Ra
		["ra", "alt"]:
			Fx.wedge(f, 11.0, 45.0); Sfx.at(m, "chime", here, 3, 0.7)
			for t in in_front(f, 11.0, 0.7): t.hurt(42.0, f, {"from": here}); if t is Fighter: t.give("slow", 1.8, 0.45)
		["ra", "shift"]:
			f.velocity = go * 7.0 + Vector3.UP * 9.0; f.grounded = false; f.give("float", 3.0); f.give("haste", 3.0, 0.35); Fx.trail(f, 2.6, f.d.color); Fx.barque(f, 3.0); Sfx.at(m, "wave", here, 0, 1.3)
		["ra", "e"]:
			var at := Kits.ground(f, 27.0)
			_sun(f, at, 0.7, 3.0, 78.0, 0.0, true)
		["ra", "q"]:
			f.vars.ult_t = 4.0; f.give("guard", 4.0, 0.25); f.heal(75.0, f); Fx.ring(m, here, 6.0, f.d.color); Sfx.at(m, "gaze", here, 5, 0.6)
		# ---- Freya
		["freya", "alt"]:
			for i in 5:
				var a := TAU * i / 5.0
				Projectile.launch(f, f.muzzle(), (dir + f.right() * cos(a) * 0.35 + Vector3.UP * (sin(a) * 0.3 + 0.12)).normalized(), {"dmg": 17.0, "speed": 37.2, "rad": 0.25, "look": "spark", "homing": 10.8, "seek": 0.4, "life": 1.16})
			Sfx.at(m, "chime", here, 0, 1.5)
		["freya", "shift"]:
			f.velocity = go * 8.0 + Vector3.UP * 10.0; f.grounded = false; f.give("float", 2.2); f.give("haste", 2.2, 0.4); Fx.trail(f, 1.8, Color(0.85, 0.78, 0.65)); Sfx.at(m, "wind", here)
		["freya", "e"]:
			for s in [-1, 1]:
				Projectile.launch(f, f.muzzle() + f.right() * 0.5 * s, dir.rotated(Vector3.UP, deg_to_rad(-9.0 * s)), {"dmg": 34.0, "speed": 21.0, "rad": 0.5, "look": "cat", "homing": 5.0, "seek": 0.6, "life": 1.5, "roll": 0.5, "on_hit": func(t: Fighter, _p): t.give("root", 1.1)})
			Sfx.at(m, "sheep", here, -2, 1.9)
		["freya", "q"]:
			f.vars.ult_t = 7.0; f.give("fury", 7.0, 1.55); f.give("haste", 7.0, 0.3); f.heal(100.0, f); f.ammo = f.d.fire.ammo; f.reloading = 0.0; Fx.ring(m, here, 7.0, f.d.color); Sfx.at(m, "horn", here, 2, 1.2)
		# ---- Loki
		["loki", "alt"]:
			_double(f, f.cmd.yaw); Sfx.at(m, "blink", here, -3, 1.4)
		["loki", "shift"]:
			f.give("hidden", 2.5); f.give("haste", 2.5, 0.4); Fx.burst(m, f.center(), Color(0.4, 0.8, 0.4), 24, 3.0); Sfx.at(m, "blink", here, 0, 1.1)
		["loki", "e"]:
			var two: Gadget = null
			for g in m.things: if g is Gadget and g.owner_ == f and (two == null or g.global_position.distance_to(here) > two.global_position.distance_to(here)): two = g
			if two:
				var at := two.global_position + Vector3.UP * 0.1
				Fx.burst(m, f.center(), f.d.color, 20, 4.0); Fx.burst(m, two.center(), f.d.color, 20, 4.0); Fx.beam(m, f.center(), two.center(), f.d.color, 0.06, 0.2)
				two.global_position = here; f.global_position = at; f.velocity = Vector3.ZERO; f.dash_t = -1.0; f.reset_physics_interpolation(); Sfx.at(m, "blink", at, 0, 1.3)
			else:
				for i in 3: Projectile.launch(f, f.muzzle(), dir.rotated(Vector3.UP, deg_to_rad(4.0 * (i - 1))), {"dmg": 26.0, "speed": 77.5, "rad": 0.16, "look": "knife", "life": 0.39, "crit": 1.5})
				Sfx.at(m, "chisel", here, -2)
		["loki", "q"]:
			for a in [-1.0, -0.35, 0.35, 1.0]: _double(f, f.cmd.yaw + a)
			f.vars.ult_t = 6.0; f.give("hidden", 2.5); f.give("haste", 6.0, 0.3); f.give("fury", 6.0, 1.6); Fx.burst(m, f.center(), f.d.color, 50, 5.0); Sfx.at(m, "blink", here, 4, 0.8)
		# ---- Thor
		["thor", "alt"]:
			Projectile.launch(f, f.muzzle(), dir, {"dmg": 52.0, "speed": 58.9, "rad": 0.45, "look": "hammer", "spin": 16.0, "life": 1.94, "pierce": true, "back": 0.32, "on_pass": func(t): Fx.spark(m, t.center(), Color(0.7, 0.9, 1)); if t is Fighter: t.give("slow", 0.8, 0.25)})
			Sfx.at(m, "swing_big", here, 0, 0.8)
		["thor", "shift"]:
			var d := look; d.y = clampf(d.y, -0.3, 0.7)
			f.dash(d.normalized() * 27.0 + Vector3.UP * 1.5, 0.42); f.vars["ram"] = {"t": 0.46, "dmg": 35.0, "hit": [], "knock": 5.0, "stun": 0.0}
			Fx.trail(f, 0.5, f.d.color); Sfx.at(m, "wind", here, 2, 0.8)
		["thor", "e"]:
			f.vars["clap"] = 0.17   # when the hammer comes down
		["thor", "q"]:
			f.vars.ult_t = 6.0; f.vars["bolt"] = 0.1; f.give("guard", 6.0, 0.3); f.give("haste", 6.0, 0.2); Fx.strike(m, here, 4.0); Sfx.at(m, "thunder", here, 5); m.shaken.emit(here, 0.7)
		# ---- Horus
		["horus", "shift"]:
			f.velocity = go * 12.0 + Vector3.UP * 9.5; f.grounded = false; f.vars["sun_dive"] = 0.15; Fx.trail(f, 0.8, f.d.color); Sfx.at(m, "wind", here, 0, 0.9)
		["horus", "e"]:
			for t in around(f, 12.0): t.ward = maxf(t.ward, 90.0 if t == f else 60.0); f.stats.heal += 25.0; f.gain_faith(18.0); Fx.ring(m, t.global_position, 1.3, f.d.color)
			f.give("hunt", 4.0); Fx.wave(f, here, 12.0); Sfx.at(m, "ward", here, 2, 0.9)
		["horus", "q"]:
			f.velocity.y = 10.0; f.grounded = false; f.vars.ult_t = 7.0
			f.give("float", 7.0); f.give("fury", 7.0, 1.6); f.give("guard", 7.0, 0.35); f.give("haste", 7.0, 0.3); f.ward = maxf(f.ward, 125.0); f.ammo = f.d.fire.ammo; f.reloading = 0.0
			Fx.ring(m, here, 8.0, f.d.color); Sfx.at(m, "horn", here, 3, 1.1)
		# ---- Khepri
		["khepri", "alt"]:
			var t := _friend(f, 30.0, 0.88)
			if t == null: return false
			var o := Owl.new(); m.add_child(o); o.setup(f, t, 100.0, "scarab"); Net.track(o, "owl", [f, t, 100.0, "scarab"]); Sfx.at(m, "slither", here, 0, 1.8)
		["khepri", "shift"]:
			f.velocity = go * 11.0 + Vector3.UP * 9.0; f.grounded = false; f.give("guard", 1.0, 0.45); f.give("float", 0.7); Fx.trail(f, 0.6, f.d.color); Sfx.at(m, "swing_big", here, -2, 1.5)
		["khepri", "e"]:
			Projectile.launch(f, here + f.facing() * 1.0 + Vector3.UP * 1.0, f.facing(), {"dmg": 62.0, "heal": 80.0, "speed": 15.0, "rad": 1.0, "look": "sunball", "life": 1.9, "pierce": true, "roll": 0.95})
			Sfx.at(m, "charge", here, 0, 0.7)
		["khepri", "q"]:
			Fx.wave(f, here, 15.0); Fx.burst(m, f.center(), Color(1, 0.85, 0.5), 70, 10.0); Sfx.at(m, "spring", here, 5, 0.9); f.vars.ult_t = 1.0
			Fx.sunrise(f, 5.5)
			for t in around(f, 15.0): t.heal(200.0, f); t.give("fury", 6.0, 1.35); Fx.heal(m, t.center()); if t != f: Fx.moonbeam(m, t.global_position, Color(1.0, 0.74, 0.3))
			for t in m.near(f.head_pos(), 15.0, f.team): t.hurt(115.0, f, {"from": here}); if t is Fighter: t.give("slow", 3.0, 0.5)
		# ---- Arachne
		["arachne", "alt"]:
			var t := _friend(f, 19.0, 0.88)
			if t == null: return false
			f.vars["thread"] = {"who": t, "t": 4.0}; Sfx.at(m, "vine", here, -4, 1.5)
		["arachne", "shift"]:
			var eye := f.head_pos(); var end := eye + look * 21.0; var w := m.wall(eye, end)
			if w: end = w.position + w.normal * 0.7
			var v := end - f.center()
			if v.length() < 3.0: return false
			var secs := clampf(v.length() / 30.0, 0.12, 0.7)
			f.dash(v / secs, secs); Fx.beam(m, f.muzzle(), end, Color(0.95, 0.92, 1), 0.05, secs); Sfx.at(m, "vine", here)
		["arachne", "e"]:
			var at := Kits.ground(f, 17.0); Sfx.at(m, "thorn", at, 2, 0.6)
			Zone.make(f, at, 4.4, 6.0, 0.25, func(z: Zone):
				for t in m.fighters:
					if not z.inside(t): continue
					if t.team == f.team: t.heal(8.0, f)
					else: t.give("slow", 0.4, 0.4); t.hurt(3.0, f, {"from": z.global_position, "quiet": true}), [["web", 4.4], ["low", 4.4, 1.0]])
		["arachne", "q"]:
			f.vars.ult_t = 6.0; f.vars["weave"] = 0.0; Fx.bubble(f, 16.0, 6.0); Fx.webbing(m, floor_(m, here), 12.0, 2.6); Sfx.at(m, "song", here, 4, 0.7)
			for t in m.near(f.head_pos(), 12.0, f.team): t.hurt(80.0, f, {"from": here}); if t is Fighter: t.give("root", 2.2); Fx.beam(m, f.center(), t.center(), Color(0.95, 0.9, 1), 0.08, 0.6)
		# ---- Xochipilli
		["xochipilli", "alt"]:
			for t in around(f, 10.5): t.heal(60.0, f); t.give("haste", 2.0, 0.2); Fx.heal(m, t.center())
			Fx.petals(m, f.center(), f.d.color, 40, 7.0); Fx.wave(f, here, 10.5); Sfx.at(m, "song", here, -2, 1.2)
		["xochipilli", "shift"]:
			f.give("guard", 1.3, 0.75); f.give("haste", 1.3, 0.5); f.drop("root"); f.drop("slow"); f.body.dance = 1.2; Fx.whirl(f, "petals", 1.3); Fx.petals(m, f.center(), f.d.color, 24); Sfx.at(m, "bells", here, 0, 1.3)
		["xochipilli", "e"]:
			Projectile.launch(f, f.muzzle(), (dir + Vector3.UP * 0.1).normalized(), {"dmg": 0.0, "speed": 32.5, "rad": 0.3, "grav": 23.7, "look": "spore", "spin": 5.0, "on_land": func(at: Vector3):
				Fx.boom(m, at, 3.8, Color(0.85, 0.55, 0.95)); Fx.petals(m, at, Color(0.85, 0.55, 0.95), 30); Fx.splat(m, at, 3.0, Color(0.55, 0.22, 0.62, 0.8)); Sfx.at(m, "bloom", at, 0, 0.7)
				for t in m.near(at + Vector3.UP * 0.2, 3.8, f.team): t.hurt(32.0, f, {"from": at}); if t is Fighter: t.give("ink", 3.5); t.give("slow", 1.6, 0.35)})
		["xochipilli", "q"]:
			f.vars.ult_t = 6.0; f.vars["weave"] = 0.0; Fx.bubble(f, 14.0, 6.0); Fx.meadow(m, here, 14.0, f.d.color); Fx.petals(m, f.center(), f.d.color, 90, 9.0); Sfx.at(m, "spring", here, 5, 1.2)
		# ---- Charon
		["charon", "alt"]:
			if passenger(f): set_down(f); return true
			var t = f.vars.get("fetch") if f.vars.has("fetch") else Kits.aimed(f, 14.0, 0.88, f.team)
			if t == null or not is_instance_valid(t) or not t.alive or t.has("aboard") or t.global_position.distance_to(here) > 15.0: return false
			t.give("aboard", 8.0, 1.0, f); t.dash_t = -1.0; t.impulse = Vector3.ZERO
			Fx.beam(m, f.muzzle(), t.center(), f.d.color, 0.08, 0.3); Sfx.at(m, "wave", here, -4, 1.2); f.cds.alt = 0.4
			return false   # the wait starts when they are set down
		["charon", "shift"]:
			f.dash(go * 25.0 + Vector3.UP * 0.5, 0.42); f.give("haste", 1.5, 0.3); f.drop("root"); Fx.trail(f, 0.8, f.d.color); Sfx.at(m, "wave", here)
		["charon", "e"]:
			var at := Kits.ground(f, 15.0); Sfx.at(m, "ward", at, 0, 0.6)
			Zone.make(f, at, 4.8, 5.5, 0.25, func(z: Zone):
				for t in m.fighters:
					if not z.inside(t): continue
					if t.team == f.team: t.heal(11.0, f)
					else: t.give("slow", 0.4, 0.3), [["low", 4.8, 2.4], ["vapour", 4.8, Color(0.6, 0.85, 0.85), 2.0], ["vapour", 3.2, Color(0.82, 0.97, 0.95), 0.1]])
		["charon", "q"]:
			f.vars.ult_t = 3.0; f.vars["passed"] = []; f.give("haste", 3.0, 0.75); f.give("guard", 3.0, 0.5); f.drop("root"); f.drop("slow"); Fx.trail(f, 3.0, f.d.color); Fx.river(f, 3.0); Sfx.at(m, "wave", here, 5, 0.6)
	return true

static func _friend(f: Fighter, reach: float, least: float) -> Fighter:   # the friend under the crosshair, else whoever is worst off
	var t := Kits.aimed(f, reach, least, f.team)
	if t: return t
	var low := 1.0
	for x in f.match_.friends(f.team):
		if x != f and x.hp / x.max_hp < low and x.global_position.distance_to(f.global_position) < reach and f.match_.sees(f.head_pos(), x.center()): low = x.hp / x.max_hp; t = x
	return t

static func _double(f: Fighter, yaw: float) -> void:
	Gadget.make(f, "double", f.global_position, yaw)

static func _sun(f: Fighter, at: Vector3, wait: float, r: float, dmg: float, stun: float, burns := false) -> void:   # falls on a marked place after a moment
	var m := f.match_
	Sfx.at(m, "soul", at, 0, 0.5)
	Zone.make(f, at, r, wait + 0.05, wait, func(z: Zone):
		var c := Color(1, 0.75, 0.35)
		Fx.beam(m, at + Vector3.UP * 22.0, at, c, 1.1 if not burns else 2.0, 0.2); Fx.boom(m, at + Vector3.UP * 0.5, r, c); Fx.quake(m, at, r, c); Sfx.at(m, "thunder", at, -2, 1.3)
		for t in z.caught(f.team):
			t.hurt(dmg, f, {"from": z.global_position})
			if t is Fighter and stun > 0.0: t.give("stun", stun)
		if burns: _burn(f, at, r, 3.0, 14.0, 0.4), [["column", r, 9.0], ["drop", wait, r, Color(1, 0.75, 0.35)]])

static func _burn(f: Fighter, at: Vector3, r: float, secs: float, dmg: float, every: float, kind := "low", h := 1.2, more := []) -> void:
	var m := f.match_
	Zone.make(f, at, r, secs, every, func(z: Zone):
		for t in z.caught(f.team): t.hurt(dmg, f, {"from": z.global_position}), [[kind, r, h]] + (more if more else [["vapour", r, Color(1, 0.55, 0.2), h]]))

# ---------------------------------------------------------------- things that go on
static func tick(f: Fighter, dt: float) -> void:
	var v := f.vars
	var m := f.match_
	if not f.alive: return
	if v.has("burst"):
		v.burst[1] -= dt
		if v.burst[1] <= 0.0:
			v.burst = [v.burst[0] - 1, 0.07]; Match.cause = f.hero + "_fire"; _throw(f); Match.cause = f.hero + "_q"
			if v.burst[0] <= 0: v.erase("burst")
	if f.hero in SkyKits.WHO: SkyKits.tick(f, dt); return
	if f.hero in FireKits.WHO: FireKits.tick(f, dt); return
	match f.hero:
		"chang_e", "hou_yi":
			var t := lover(f)
			if t and t.global_position.distance_to(f.global_position) < BOND:
				f.give("bond", 0.4)
				if f.hero == "chang_e": Fx.stream(f, t, "bond")
			if v.has("rain"):
				v.rain[0] -= dt
				if v.rain[0] <= 0.0:
					var i: int = v.rain[1]; v.rain[1] += 1
					if f.hero == "chang_e":
						v.rain[0] = 0.13
						for k in 3 if i % 3 == 0 else 0:
							for j in 3:
								var d := f.aim_dir().rotated(Vector3.UP, deg_to_rad((j - 1) * 7.0 + (i / 3.0 - 1.0) * 3.0)).rotated(f.right(), deg_to_rad((k - 1) * 4.0))
								if k == 0: Projectile.launch(f, f.muzzle(), d, {"dmg": 62.0, "speed": 68.2, "rad": 0.4, "look": "moon", "spin": 14.0, "life": 0.58, "pierce": false, "on_land": func(at): petal(f, at); Fx.moonbeam(m, floor_(m, at), f.d.color), "on_end": func(at): petal(f, at); Fx.moonbeam(m, floor_(m, at), f.d.color)})
						if i % 3 == 0: Sfx.at(m, "discus", f.global_position, 0, 1.4)
						if i >= 6: v.erase("rain")
					else:
						v.rain[0] = 0.27; var a := i * 2.4; var r := 0.0 if i == 0 else 2.0 + i * 0.65
						_sun(f, floor_(m, v.rain[2] + Vector3(cos(a) * r, 1.5, sin(a) * r)), 0.5, 3.8, 88.0, 0.0); m.shaken.emit(v.rain[2], 0.4)
						if i >= 8: v.erase("rain")
		"thor":
			if v.get("clap", 0.0) > 0.0:
				v.clap -= dt
				if v.clap <= 0.0:
					var here := f.global_position; Match.cause = "thor_e"
					Fx.quake(m, here, 6.0, f.d.color); Fx.clap(m, here, 6.0); Fx.wave(f, here, 6.0); m.shaken.emit(here, 0.6); Sfx.at(m, "thunder", here, 2)
					for t in m.near(here + Vector3.UP, 6.0, f.team):
						t.hurt(48.0, f, {"from": here}); Fx.zap(m, f.center(), t.center())
						if t is Fighter: t.give("stun", 0.75)
			if v.ult_t > 0.0:
				v.bolt -= dt
				if v.bolt <= 0.0:
					v.bolt = 0.4; var n := 0
					for t in m.near(f.center(), 14.0, f.team):
						if n >= 4: break
						n += 1; Fx.zap(m, f.center() + Vector3.UP * 0.8, t.center()); t.hurt(52.0, f, {"from": f.global_position})
					if n: Sfx.at(m, "zap", f.global_position, -4)
		"horus":
			Kits.guarding(f, dt)
			if v.has("sun_dive"):
				v.sun_dive -= dt
				if v.sun_dive <= 0.0 and not f.grounded and f.velocity.y < 1.0 and not f.has("float"): f.velocity.y = maxf(f.velocity.y - dt * 70.0, -26.0)
				if v.sun_dive <= 0.0 and f.grounded:
					v.erase("sun_dive"); Match.cause = "horus_shift"; Fx.quake(m, f.global_position, 5.0, f.d.color); Fx.wave(f, f.global_position, 5.0, "low", 1.4); m.shaken.emit(f.global_position, 0.5); Sfx.at(m, "quake", f.global_position)
					for t in m.low(f.global_position, 5.0, 1.4, f.team):
						t.hurt(45.0, f, {"from": f.global_position}); if t is Fighter: t.knock(((t.global_position - f.global_position) * Vector3(1, 0, 1)).normalized() * 5.0 + Vector3.UP * 6.0)
		"arachne":
			if v.has("thread"):
				var t = v.thread.who; v.thread.t -= dt
				if v.thread.t <= 0.0 or not is_instance_valid(t) or not t.alive or t.global_position.distance_to(f.global_position) > 20.0: v.erase("thread")
				else: t.heal(70.0 * dt, f); Fx.stream(f, t, "silk")
			if v.ult_t > 0.0: _aura(f, dt, 16.0, 46.0, func(t): t.give("guard", 0.5, 0.25); if t != f: Fx.beam(m, f.center(), t.center(), Color(0.9, 0.85, 1), 0.05, 0.25))
		"xochipilli":
			if v.ult_t > 0.0: f.body.dance = 0.1; _aura(f, dt, 14.0, 42.0, func(t): t.give("haste", 0.5, 0.35); t.give("fury", 0.5, 1.4))
		"charon":
			var t := passenger(f)
			if t:
				t.heal(36.0 * dt, f); t.give("guard", 0.3, 0.2)
				if t.is_player or t.st.aboard[0] > 7.9: pass
				v["ferrying"] = true
			elif v.get("ferrying", false): v["ferrying"] = false; f.cds.alt = f.d.alt.cd
			if v.ult_t > 0.0:
				for x in m.fighters:
					if x == f or not x.alive or x in v.passed or x.center().distance_to(f.center()) > (5.0 if x.team == f.team else 2.8): continue
					v.passed.append(x)
					if x.team == f.team: x.heal(180.0, f); Fx.heal(m, x.center())
					else: x.hurt(105.0, f, {"from": f.global_position}); x.give("stun", 0.9); x.knock(f.velocity.normalized() * Vector3(1, 0, 1) * 15.0 + Vector3.UP * 5.0); Sfx.at(m, "splash", x.global_position)

static func _aura(f: Fighter, dt: float, r: float, mend: float, fn: Callable) -> void:   # a pulse every quarter second
	f.vars["weave"] = f.vars.get("weave", 0.0) - dt
	if f.vars.weave > 0.0: return
	f.vars.weave = 0.25
	for t in around(f, r): t.heal(mend * 0.25, f); fn.call(t)

# ---------------------------------------------------------------- bots
static func think(b: Brain, x: Dictionary) -> void:   # x: what the bot sees; presses whatever BOT says fits
	var f := b.f
	for slot in BOT[f.hero]:
		if slot == "q" and not x.full: continue
		for c: Dictionary in BOT[f.hero][slot]:
			if c.get("on", false) and not (x.on_it and x.ready): continue
			if c.has("r") and x.r > c.r or c.has("min") and x.r < c.min: continue
			if c.has("weak") and x.weak > c.weak or c.has("health") and x.weak < c.health: continue
			if c.get("near", 0) > x.near or c.get("foes", 0) > x.foes or c.get("low", 0) > x.low: continue
			if c.has("hurt") and b.hurt_friend == null or c.has("far") and not (x.far and not x.up and f.cmd.move.y > 0.5): continue
			if c.has("altar") and not f.match_.arena.on_point(f.global_position, f.match_.point): continue
			if c.has("no_sentry") and f.match_.things.any(func(g): return g is Gadget and g.owner_ == f and g.global_position.distance_to(f.global_position) < 16.0): continue
			if c.has("petals") and f.vars.get("petals", []).size() < c.petals: continue
			b._press(slot); break
	if f.hero in SkyKits.WHO: SkyKits.think(b, x); return
	match f.hero:
		"horus": f.cmd.alt = x.up and x.r > 4.0 and f.since_hurt < 1.0 and f.vars.shield > 60.0 and x.weak < 0.8
		"charon":   # bots never lift a person off their feet
			var t := passenger(f)
			if t:
				if t.hp > t.max_hp * 0.92 or f.st.has("stun"): b._press("alt")
			elif b.hurt_friend and not b.hurt_friend.human and b.hurt_friend.hp < b.hurt_friend.max_hp * 0.55 and b.hurt_friend.global_position.distance_to(f.global_position) < 14.0: f.vars["fetch"] = b.hurt_friend; b._press("alt")
