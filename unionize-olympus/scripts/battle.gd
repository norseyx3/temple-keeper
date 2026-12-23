class_name Battle
extends RefCounted
## One fight, simulated in fixed steps with no graphics, so tests can run thousands of them.
## The screen calls step(delta) and reads `units`, then drains `events` to show what happened.

const STEP := 0.05
const MOVE_TIME := 0.42       # seconds to walk one tile
const TIRED_AT := 35.0        # after this everyone starts to deal more damage, so fights end
const TIME_LIMIT := 75.0      # still going after this: the god's side holds the hall

class Fighter:
	var id := ""
	var side := 0              # 0 = yours, 1 = the god's
	var star := 1
	var hex := Vector2i.ZERO
	var from := Vector2i.ZERO  # tile it is walking from, for the screen
	var walk := 0.0            # 1 = just left `from`, 0 = arrived
	var hp := 1.0
	var max_hp := 1.0
	var shield := 0.0
	var dmg := 1.0
	var speed := 1.0
	var reach := 1
	var armor := 0.0
	var energy := 0.0
	var max_energy := 100.0
	var power := 1.0
	var lifesteal := 0.0
	var cooldown := 0.0
	var target: Fighter = null
	var alive := true
	var stun := 0.0
	var root := 0.0
	var slow := 0.0
	var haste := 0.0           # seconds left of haste_by
	var haste_by := 0.0
	var might := 0.0           # seconds left of +35% damage
	var weak := 0.0            # seconds left of taking 25% more damage
	var poison := 0.0          # damage per second
	var poison_t := 0.0
	var poison_from: Fighter = null
	var revive := 0.0          # part of max health it gets back up with, once
	var first_stun := false
	var taunt: Fighter = null
	var taunt_t := 0.0
	var dealt := 0.0           # for the end-of-fight chart
	var healed := 0.0
	var taken := 0.0

var units: Array[Fighter] = []
var events: Array[Dictionary] = []   # {"e": kind, ...}, drained by the screen
var t := 0.0
var over := false
var won := false
var rng := RandomNumberGenerator.new()
var mods := {}                # demands and today's bonuses, see run.gd battle_mods()
var tiers := {}               # trait -> tier for your side
var zeus: Fighter = null
var zeus_phase := 0
var marks: Array[Vector2i] = []      # tiles Zeus will strike next
var strike_beat := -1
var chant_combo := 0
var best_combo := 0
var chants := 0
var last_chant_beat := -1
var _acc := 0.0
var _taken := {}              # hex -> Fighter
var _second := 0.0
var _saved := false           # No Retaliation used

func setup(mine: Array, theirs: Array, p_mods := {}, seed_ := 0) -> void:
	## mine: [{"id","star","hex"}]; theirs: [{"id","hex","mult"}]
	rng.seed = seed_
	mods = p_mods
	var counts := Data.count_traits(mine.map(func(m): return m.id))
	for tr in counts:
		tiers[tr] = Data.trait_tier(tr, counts[tr])
	var active := 0
	for tr in tiers:
		if tiers[tr] > 0:
			active += 1
	for m in mine:
		var f := _make(m.id, 0, m.star, m.hex, 1.0)
		var d: Dictionary = Data.UNITS[m.id]
		if d.kin == "cyclops" and tier("cyclops") > 0:
			f.max_hp *= 1.0 + tv("cyclops") / 100.0
			f.first_stun = true
		if d.kin == "shade" and tier("shade") > 0:
			f.revive = tv("shade") / 100.0
		if d.trade == "grounds" and tier("grounds") > 0:
			f.lifesteal = tv("grounds") / 100.0
		if d.kin == "satyr":
			f.speed *= 1.0 + tv("satyr") / 100.0
		if mods.get("equal", false) and d.cost == 1:
			f.max_hp *= 1.35
			f.dmg *= 1.35
		f.dmg *= 1.0 + mods.get("damage", 0.0)
		if mods.get("cross", false):
			f.dmg *= 1.0 + 0.05 * active
		f.armor += tv("smith") + mods.get("armor", 0.0)
		f.energy = mods.get("energy", 0.0)
		if mods.get("roses", false):
			f.power *= 1.2
		f.hp = f.max_hp
	for m in theirs:
		_make(m.id, 1, 1, m.hex, m.get("mult", 1.0))
	if tier("porter") > 0:
		var covered := {}
		for f in units:
			if f.side == 0 and Data.UNITS[f.id].trade == "porter":
				covered[f] = true
				for g in units:
					if g.side == 0 and Hex.dist(f.hex, g.hex) == 1:
						covered[g] = true
		for f in covered:
			_shield(f, f.max_hp * tv("porter") / 100.0)
	for f in units:
		f.cooldown = rng.randf_range(0.1, 0.5)
		if f.id == "eagle":
			_dive(f)

func tier(tr: String) -> int:
	return tiers.get(tr, 0)

func tv(tr: String) -> float:
	## The trait's number at its current tier, 0 when it isn't active.
	var n := tier(tr)
	return float(Data.TRAITS[tr].v[n - 1]) if n > 0 else 0.0

func _make(id: String, side: int, star: int, hex: Vector2i, mult: float) -> Fighter:
	var d := Data.info(id)
	var f := Fighter.new()
	f.id = id
	f.side = side
	f.star = star
	f.hex = hex
	f.from = hex
	f.max_hp = d.hp * Data.RANK_STATS[star] * mult
	f.hp = f.max_hp
	f.dmg = d.dmg * Data.RANK_STATS[star] * mult
	f.speed = d.speed
	f.reach = d.range
	f.armor = d.armor
	f.max_energy = d.energy
	f.power = d.power * Data.RANK_POWER[star] * mult
	units.append(f)
	_taken[hex] = f
	if id == "zeus":
		zeus = f
	return f

# ---------- time ----------

func step(delta: float) -> void:
	_acc += delta
	while _acc >= STEP and not over:
		_acc -= STEP
		_tick()

func run_to_end(auto_chant := true) -> bool:
	## For tests: no screen, chanting on the beat about two times in three.
	var beat := -1
	while not over:
		_tick()
		if auto_chant and beat_index() != beat:
			beat = beat_index()
			if beat % 2 == 0 and rng.randf() < 0.67:
				chant()
	return won

func beat_index() -> int:
	return int(t * Data.BPM / 60.0)

func _tick() -> void:
	t += STEP
	_second += STEP
	var whole := _second >= 1.0
	if whole:
		_second -= 1.0
	for f in units:
		if not f.alive:
			continue
		_timers(f)
		if whole:
			_each_second(f)
		if f.alive and f.stun <= 0.0:
			_act(f)
	if zeus and zeus.alive:
		_zeus_song()
	_check_over()

func _timers(f: Fighter) -> void:
	f.walk = maxf(0.0, f.walk - STEP / MOVE_TIME)
	f.stun = maxf(0.0, f.stun - STEP)
	f.root = maxf(0.0, f.root - STEP)
	f.slow = maxf(0.0, f.slow - STEP)
	f.haste = maxf(0.0, f.haste - STEP)
	f.might = maxf(0.0, f.might - STEP)
	f.weak = maxf(0.0, f.weak - STEP)
	f.taunt_t = maxf(0.0, f.taunt_t - STEP)
	if f.poison_t > 0.0:
		f.poison_t -= STEP
		_hurt(f.poison_from, f, f.poison * STEP, true, false)

func _each_second(f: Fighter) -> void:
	if f.side != 0:
		return
	var regen: float = tv("nymph") + mods.get("regen", 0.0)
	if regen > 0.0:
		_heal(f, f, f.max_hp * regen / 100.0, false)
	_gain(f, tv("choir"))

func _act(f: Fighter) -> void:
	if f.walk > 0.0 or f.root > 0.0:
		return
	f.cooldown -= STEP * _pace(f)
	if f.energy >= f.max_energy:
		var tgt := _pick_target(f)
		if tgt and _cast(f, tgt):
			f.energy = 0.0
			f.cooldown = maxf(f.cooldown, 0.4)
			return
	var tgt2 := _pick_target(f)
	if tgt2 == null:
		return
	if Hex.dist(f.hex, tgt2.hex) <= f.reach:
		if f.cooldown <= 0.0:
			f.cooldown = 1.0 / f.speed
			_attack(f, tgt2)
	elif f != zeus:
		_walk_towards(f, tgt2)

func _pace(f: Fighter) -> float:
	var p := 1.0
	if f.haste > 0.0:
		p += f.haste_by
	if f.slow > 0.0:
		p *= 0.65
	return p

# ---------- who and where ----------

func foes_of(f: Fighter) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for u in units:
		if u.alive and u.side != f.side:
			out.append(u)
	return out

func _pick_target(f: Fighter) -> Fighter:
	if f.taunt_t > 0.0 and f.taunt and f.taunt.alive:
		return f.taunt
	if f.target and f.target.alive and (Hex.dist(f.hex, f.target.hex) <= f.reach and f != zeus):
		return f.target
	var best: Fighter = null
	var best_d := 999
	for u in foes_of(f):
		var d := Hex.dist(f.hex, u.hex)
		if d < best_d:
			best = u
			best_d = d
	f.target = best
	return best

func _walk_towards(f: Fighter, tgt: Fighter) -> void:
	## Breadth-first search to the nearest free tile in reach of the target.
	var seen := {f.hex: f.hex}
	var line: Array[Vector2i] = [f.hex]
	var goal := Vector2i(-1, -1)
	var closest := f.hex
	var i := 0
	while i < line.size():
		var h := line[i]
		i += 1
		if h != f.hex and Hex.dist(h, tgt.hex) <= f.reach:
			goal = h
			break
		if Hex.dist(h, tgt.hex) < Hex.dist(closest, tgt.hex):
			closest = h
		for n in Hex.neighbours(h):
			if not seen.has(n) and not _taken.has(n):
				seen[n] = h
				line.append(n)
	if goal.x < 0:
		goal = closest      # fully blocked: get as near as possible
	if goal == f.hex:
		# Nothing better. Look for anyone else in reach instead of standing idle.
		for u in foes_of(f):
			if Hex.dist(f.hex, u.hex) <= f.reach:
				f.target = u
		return
	while seen[goal] != f.hex:
		goal = seen[goal]
	_move(f, goal, 1.0)

func _move(f: Fighter, to: Vector2i, walk: float) -> void:
	_taken.erase(f.hex)
	f.from = f.hex
	f.hex = to
	f.walk = walk
	_taken[to] = f

func _dive(f: Fighter) -> void:
	## Eagles start by flying at the follower farthest from them.
	var far: Fighter = null
	for u in foes_of(f):
		if far == null or Hex.dist(f.hex, u.hex) > Hex.dist(f.hex, far.hex):
			far = u
	if far == null:
		return
	for n in Hex.neighbours(far.hex):
		if not _taken.has(n):
			_move(f, n, 1.0)
			f.target = far
			events.append({"e": "dive", "who": f})
			return

# ---------- blows ----------

func _attack(f: Fighter, tgt: Fighter) -> void:
	events.append({"e": "attack", "who": f, "at": tgt, "ranged": f.reach > 1})
	_hurt(f, tgt, f.dmg, false)
	if f.first_stun:
		f.first_stun = false
		_stun(tgt, 1.0)
	_gain(f, 10.0)

func _hurt(from: Fighter, tgt: Fighter, amount: float, magic: bool, show := true) -> void:
	## Abilities (magic) ignore armour.
	if not tgt.alive:
		return
	if from and from.might > 0.0:
		amount *= 1.35
	if not magic:
		amount *= 100.0 / (100.0 + tgt.armor)
	if tgt.weak > 0.0:
		amount *= 1.25
	if t > TIRED_AT:
		amount *= 1.0 + (t - TIRED_AT) * 0.08
	if from:
		from.dealt += minf(amount, tgt.hp + tgt.shield)
	tgt.taken += amount
	var soaked := minf(tgt.shield, amount)
	tgt.shield -= soaked
	tgt.hp -= amount - soaked
	if show:
		events.append({"e": "hurt", "who": tgt, "n": amount, "magic": magic})
		_gain(tgt, 4.0)
	if from and from.lifesteal > 0.0 and from.alive:
		_heal(from, from, amount * from.lifesteal, false)
	if tgt.hp <= 0.0:
		_worn_out(tgt)

func _worn_out(f: Fighter) -> void:
	if f.revive > 0.0:
		f.hp = f.max_hp * f.revive
		f.revive = 0.0
		f.poison_t = 0.0
		events.append({"e": "revive", "who": f})
		return
	if f.side == 0 and mods.get("retaliation", false) and not _saved:
		_saved = true
		f.hp = f.max_hp * 0.5
		f.poison_t = 0.0
		events.append({"e": "revive", "who": f})
		return
	f.hp = 0.0
	f.alive = false
	_taken.erase(f.hex)
	events.append({"e": "out", "who": f})

func _heal(from: Fighter, f: Fighter, amount: float, show := true) -> void:
	if not f.alive:
		return
	if f.side == 0 and mods.get("roses", false):
		amount *= 1.15
	var got := minf(amount, f.max_hp - f.hp)
	f.hp += got
	from.healed += got
	if show:
		events.append({"e": "heal", "who": f, "n": amount})

func _shield(f: Fighter, amount: float) -> void:
	if f.side == 0 and mods.get("roses", false):
		amount *= 1.15
	f.shield = maxf(f.shield, 0.0) + amount
	events.append({"e": "shield", "who": f})

func _stun(f: Fighter, secs: float) -> void:
	if f == zeus:
		secs *= 0.25         # gods shake it off
	f.stun = maxf(f.stun, secs)
	events.append({"e": "stun", "who": f, "n": secs})

func _gain(f: Fighter, amount: float) -> void:
	if f.stun <= 0.0:
		f.energy = minf(f.max_energy, f.energy + amount)

# ---------- abilities ----------

func _near(h: Vector2i, side: int, r: int) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for u in units:
		if u.alive and u.side == side and Hex.dist(u.hex, h) <= r:
			out.append(u)
	return out

func _by_distance(h: Vector2i, list: Array[Fighter]) -> Array[Fighter]:
	var out := list.duplicate()
	out.sort_custom(func(a, b): return Hex.dist(a.hex, h) < Hex.dist(b.hex, h))
	return out

func _cast(f: Fighter, tgt: Fighter) -> bool:
	## Returns false when there is nothing to use it on yet (the energy is kept).
	var p := f.power
	var other := 1 - f.side
	var hit: Array[Fighter] = []
	match f.id:
		"ampelos":
			if Hex.dist(f.hex, tgt.hex) > 2: return false
			hit = [tgt]
			_hurt(f, tgt, p, true)
			_stun(tgt, 1.5)
		"skirtos":
			_shield(f, p)
			for u in _near(f.hex, other, 2):
				u.taunt = f
				u.taunt_t = 3.0
		"melia":
			var low := f
			for u in _near(f.hex, f.side, 99):
				if u.hp / u.max_hp < low.hp / low.max_hp:
					low = u
			if low.hp / low.max_hp > 0.92: return false
			hit = [low]
			_heal(f, low, p)
		"salmoneus":
			hit = _by_distance(f.hex, foes_of(f)).slice(0, 2)
			for u in hit: _hurt(f, u, p, true)
		"echo":
			var at := tgt
			var left := _by_distance(tgt.hex, foes_of(f)).slice(0, 3)
			hit = left
			var n := p
			for u in left:
				_hurt(f, u, n, true)
				n *= 0.75
			f.target = at if at.alive else null
		"arges", "automaton", "kratos":
			hit = _near(f.hex, other, 1)
			if hit.is_empty(): return false
			for u in hit:
				_hurt(f, u, p, true)
				if f.id == "arges": _stun(u, 1.25)
				if f.id == "kratos": _stun(u, 1.5)
		"ida":
			var pals := _near(f.hex, f.side, 99)
			pals.sort_custom(func(a, b): return a.dmg * a.speed > b.dmg * b.speed)
			hit = pals.slice(0, 2)
			for u in hit:
				u.might = 5.0
				_shield(u, p)
		"ascalaphus":
			if Hex.dist(f.hex, tgt.hex) > 2: return false
			hit = [tgt]
			tgt.poison = p / 4.0
			tgt.poison_t = 4.0
			tgt.poison_from = f
			tgt.weak = 4.0
		"marsyas":
			if Hex.dist(f.hex, tgt.hex) > f.reach + 1: return false
			hit = _near(tgt.hex, other, 1)
			for u in hit: _hurt(f, u, p, true)
		"steropes":
			if Hex.dist(f.hex, tgt.hex) > 1: return false
			hit = [tgt]
			_hurt(f, tgt, p, true)
			tgt.armor *= 0.5
		"sisyphus":
			hit = _in_line(f, tgt, 4)
			for u in hit:
				_hurt(f, u, p, true)
				_stun(u, 0.75)
		"brontes":
			hit = foes_of(f)
			for u in hit: _hurt(f, u, p, true)
			for u in _near(f.hex, f.side, 99):
				u.haste = 5.0
				u.haste_by = 0.4
		"guard":
			_shield(f, p)
		"overseer":
			for u in _near(f.hex, f.side, 2):
				u.haste = 4.0
				u.haste_by = 0.4
		"eagle":
			if Hex.dist(f.hex, tgt.hex) > 1: return false
			hit = [tgt]
			_hurt(f, tgt, p, true)
		"gale":
			if Hex.dist(f.hex, tgt.hex) > f.reach: return false
			hit = _near(tgt.hex, other, 1)
			for u in hit:
				_hurt(f, u, p, true)
				u.slow = 3.0
		"bia":
			var strong := tgt
			for u in foes_of(f):
				if u.dmg * u.speed + u.max_hp * 0.05 > strong.dmg * strong.speed + strong.max_hp * 0.05:
					strong = u
			hit = [strong]
			_hurt(f, strong, p, true)
			_stun(strong, 2.5)
		_:
			return false
	events.append({"e": "cast", "who": f, "at": tgt, "hit": hit})
	return true

func _in_line(f: Fighter, tgt: Fighter, most: int) -> Array[Fighter]:
	## The boulder's path: everyone close to the straight line from f through tgt.
	var a := _flat(f.hex)
	var dir := (_flat(tgt.hex) - a).normalized()
	var out: Array[Fighter] = []
	for u in _by_distance(f.hex, foes_of(f)):
		var v := _flat(u.hex) - a
		if v.dot(dir) > 0.0 and absf(v.cross(dir)) < 0.75 and out.size() < most:
			out.append(u)
	return out

static func _flat(h: Vector2i) -> Vector2:
	return Vector2(h.x + (0.5 if h.y & 1 else 0.0), h.y * 0.87)

# ---------- the chant ----------

func chant() -> bool:
	## The player claps along. On the beat (every second beat): the whole team gains energy.
	## Off the beat: the combo is lost. One try per beat.
	if over:
		return false
	var pos := t * Data.BPM / 60.0 / 2.0
	var near := roundi(pos)
	if near == last_chant_beat:
		return false
	if absf(pos - near) > 0.17:
		chant_combo = 0
		events.append({"e": "chant_miss"})
		return false
	last_chant_beat = near
	chant_combo += 1
	chants += 1
	best_combo = maxi(best_combo, chant_combo)
	var give := 2.0 + minf(chant_combo, 8) * 0.25
	for f in units:
		if f.alive and f.side == 0:
			_gain(f, give)
	events.append({"e": "chant", "n": chant_combo})
	return true

# ---------- Zeus's number ----------

func _zeus_song() -> void:
	## Zeus marks tiles, then strikes them four beats later. Each verse is bigger.
	var phase := 0
	if zeus.hp < zeus.max_hp * 0.33:
		phase = 2
	elif zeus.hp < zeus.max_hp * 0.66:
		phase = 1
	if phase > zeus_phase:
		zeus_phase = phase
		events.append({"e": "verse", "n": phase})
		_call_eagles(phase + 1)
	var beat := beat_index()
	if strike_beat < 0:
		strike_beat = 8
		return
	if marks.is_empty() and beat >= strike_beat - 4:
		_mark_tiles([3, 4, 6][zeus_phase])
	if beat >= strike_beat:
		strike_beat = beat + 8 - (4 if zeus_phase == 2 else 0)
		events.append({"e": "bolt", "at": marks.duplicate()})
		for h in marks:
			var u: Fighter = _taken.get(h)
			if u and u.alive and u.side == 0:
				_hurt(zeus, u, zeus.power, true)
		marks = []

func _mark_tiles(n: int) -> void:
	var mine := foes_of(zeus)
	for i in mini(n, mine.size()):
		var u: Fighter = mine[rng.randi() % mine.size()]
		mine.erase(u)
		if not marks.has(u.hex):
			marks.append(u.hex)
	# one near miss, so the pattern isn't only on top of people
	var free := Vector2i(rng.randi() % Hex.COLS, 3 + rng.randi() % 5)
	if not marks.has(free):
		marks.append(free)
	events.append({"e": "mark", "at": marks.duplicate()})

func _call_eagles(n: int) -> void:
	var mult := zeus.max_hp / Data.FOES.zeus.hp
	for i in n:
		for tries in 20:
			var h := Vector2i(rng.randi() % Hex.COLS, rng.randi() % 3)
			if not _taken.has(h):
				var e := _make("eagle", 1, 1, h, mult)
				_dive(e)
				break

func _check_over() -> void:
	var sides := [0, 0]
	for f in units:
		if f.alive:
			sides[f.side] += 1
	if zeus and not zeus.alive:
		sides[1] = 0         # when Zeus signs, the eagles go home
	if sides[1] == 0:
		over = true
		won = sides[0] > 0 or zeus != null
	elif sides[0] == 0 or t >= TIME_LIMIT:
		over = true
		won = false

func left_standing(side: int) -> int:
	var n := 0
	for f in units:
		if f.alive and f.side == side:
			n += 1
	return n
