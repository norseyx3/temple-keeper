class_name State
## The whole game as data and rules, with no graphics, so tests can play it at full speed.
## Actions return {"ok": bool, "msg": String, "sfx": String, ...} for the view to show.

var rng := RandomNumberGenerator.new()
var maps := {}            # "farm", "under" -> FarmMap
var here := "farm"
var day := 1              # counts up forever; season and year come from it
var minute := float(Data.WAKE)
var weather := "clear"
var tomorrow := "clear"
var coins := 120
var energy := 100.0
var water := 20
var slots: Array = []     # {"id", "n"} or null; the first 10 are the hotbar
var chest: Array = []     # things given to Hermes today: {"id", "n"}
var favour := {}          # god -> points
var offered_today := {}   # god -> true
var known := {}           # "god/item" -> true, once offered (first fruits count triple)
var sown: Array = []      # Sown Men: {"name", "days"}
var count := {}           # lifetime totals, used by tasks
var task := 0
var won := false
var log_lines: Array = [] # what happened overnight

const SOWN_NAMES := ["Echion", "Udaeus", "Chthonius", "Hyperenor", "Pelorus"]


static func fresh(seed_ := 0) -> State:
	var s := State.new()
	if seed_: s.rng.seed = seed_
	else: s.rng.randomize()
	s.maps = {"farm": FarmMap.make_farm(s.rng), "under": FarmMap.make_under(s.rng)}
	s.slots.resize(Data.SLOTS)
	for t in ["hoe", "jug", "sickle", "axe", "pick"]: s.give(t, 1)
	s.give("seed_barley", 12)
	s.give("bread", 2)
	for g in Data.GODS: s.favour[g] = 0
	s.tomorrow = "clear"
	return s

func map() -> FarmMap: return maps[here]
func season() -> int: return ((day - 1) / Data.SEASON_DAYS) % 4
func day_of_season() -> int: return (day - 1) % Data.SEASON_DAYS + 1
func year() -> int: return (day - 1) / (Data.SEASON_DAYS * 4) + 1
func clock() -> String:
	var m := int(minute) / 10 * 10
	return "%02d:%02d" % [m / 60 % 24, m % 60]
func rank(god: String) -> int:
	var r := 0
	for t in Data.RANKS:
		if favour[god] >= t: r += 1
	return r
func add_count(k: String, n := 1) -> void: count[k] = int(count.get(k, 0)) + n
func gate_open() -> bool: return season() == 3 or day_of_season() == Data.SEASON_DAYS or rank("hades") >= 1
func jug_size() -> int: return 40 if rank("poseidon") >= 1 else 20


# ---------- the bag ----------

func give(id: String, n: int) -> int:
	## Returns how many did not fit.
	for s in slots:
		if s and s.id == id and not Data.TOOLS.has(id):
			var k := mini(n, Data.STACK - s.n)
			s.n += k
			n -= k
	for i in slots.size():
		if n <= 0: break
		if slots[i] == null:
			slots[i] = {"id": id, "n": mini(n, Data.STACK)}
			n -= slots[i].n
	return maxi(n, 0)

func has_room(id: String, n := 1) -> bool:
	for s in slots:
		if s == null: return true
		if s.id == id and not Data.TOOLS.has(id) and s.n + n <= Data.STACK: return true
	return false

func amount(id: String) -> int:
	var n := 0
	for s in slots:
		if s and s.id == id: n += s.n
	return n

func take(id: String, n: int) -> bool:
	if amount(id) < n: return false
	for i in slots.size():
		if n > 0 and slots[i] and slots[i].id == id: n -= take_slot(i, n)
	return true

func take_slot(i: int, n: int) -> int:
	if slots[i] == null: return 0
	var k := mini(n, slots[i].n)
	slots[i].n -= k
	if slots[i].n <= 0: slots[i] = null
	return k

func swap(a: int, b: int) -> void:
	var t = slots[a]
	if t and slots[b] and t.id == slots[b].id and not Data.TOOLS.has(t.id):
		var k := mini(t.n, Data.STACK - slots[b].n)
		slots[b].n += k
		take_slot(a, k)
		return
	slots[a] = slots[b]
	slots[b] = t


# ---------- working the land ----------

func _r(ok: bool, msg := "", sfx := "", extra := {}) -> Dictionary:
	var d := {"ok": ok, "msg": msg, "sfx": sfx}
	d.merge(extra)
	return d

func cost(e: float) -> float:
	if rank("apollo") >= 3 and minute < 12 * 60: e *= .67
	if rank("dionysus") >= 1 and minute >= 20 * 60: e *= .5
	return e

func spend(e: float) -> bool:
	e = cost(e)
	if energy < e: return false
	energy -= e
	return true

func crop_ripe(s: Dictionary) -> bool:
	return s.crop != "" and not s.dead and s.age >= Data.CROPS[s.crop].days

func frame(s: Dictionary) -> int:
	if crop_ripe(s): return 4
	return 0 if s.age <= 0 else clampi(1 + int(float(s.age) / Data.CROPS[s.crop].days * 3.0), 1, 3)

func would_act(c: Vector2i, id: String) -> bool:
	## Is there any point using this item on this tile? Used to paint only useful tiles.
	var m := map()
	var o = m.obj.get(c)
	var s = m.soil.get(c)
	if s and crop_ripe(s): return true
	match Data.base(id):
		"hoe": return m.free_for_growth(c)
		"jug": return m.at(c) == FarmMap.WATER or (o != null and o.t == "well") or (s != null and not s.wet)
		"sickle": return (o != null and o.t == "weed") or (s != null and s.dead)
		"axe": return o != null and o.t == "tree"
		"pick": return (o != null and o.t == "rock") or (s != null and s.crop == "")
		"ash": return s != null and not s.ash
	if Data.is_seed(id): return s != null and s.crop == ""
	return false

func use(c: Vector2i, slot: int) -> Dictionary:
	var m := map()
	var s = m.soil.get(c)
	var o = m.obj.get(c)
	if s and crop_ripe(s): return harvest(c)
	if slots[slot] == null: return _r(false)
	var id: String = slots[slot].id
	if not would_act(c, id): return _r(false)
	var tool := Data.base(id)
	if Data.is_seed(id): return plant(c, slot)
	if tool == "ash":
		take_slot(slot, 1)
		s.ash = true
		return _r(true, "", "plant")
	if tool == "jug" and s == null:
		water = jug_size()
		return _r(true, "The jug is full.", "splash")
	if tool == "jug" and water <= 0: return _r(false, "The jug is empty. Fill it at the river or the well.", "no")
	if not spend(Data.TOOLS[tool].energy): return _r(false, "Too tired. Eat something or go to bed.", "no", {"tired": true})
	match tool:
		"hoe":
			m.soil[c] = {"wet": weather in ["rain", "storm"] and here == "farm", "crop": "", "age": 0, "picks": 0, "ripe": 0, "ash": false, "dead": false}
			add_count("tilled")
			return _r(true, "", "till", {"fx": "dirt"})
		"jug":
			water -= 1
			s.wet = true
			if s.crop: add_count("watered")
			return _r(true, "", "water", {"fx": "water"})
		"sickle":
			if s:
				_wither_clear(c)
				return _r(true, "", "cut", {"fx": "leaf"})
			m.obj.erase(c)
			give("fibre", 1)
			if rng.randf() < .06: give(_random_seed(), 1)
			return _r(true, "", "cut", {"fx": "leaf"})
		"axe": return _chop(c, o, "wood", rng.randi_range(4, 6), "chop")
		"pick":
			if s:
				m.soil.erase(c)
				return _r(true, "", "till", {"fx": "dirt"})
			return _chop(c, o, "stone", rng.randi_range(2, 4), "pick")
	return _r(false)

func _chop(c: Vector2i, o: Dictionary, what: String, n: int, sfx: String) -> Dictionary:
	o.hp -= 1
	if o.hp > 0: return _r(true, "", sfx, {"fx": "chip", "again": true})
	map().obj.erase(c)
	give(what, n)
	if o.get("kind", "") == "olive": give("olive", 3)
	return _r(true, "+%d %s" % [n, Data.item_name(what)], "fall", {"fx": "chip"})

func _random_seed() -> String:
	var opts := []
	for k in Data.CROPS:
		if Data.CROPS[k].where == here and Data.CROPS[k].seasons.has(season()) and Data.CROPS[k].seed <= 35: opts.append("seed_" + k)
	return opts[rng.randi() % opts.size()] if opts else "seed_barley"

func plant(c: Vector2i, slot: int) -> Dictionary:
	var k: String = slots[slot].id.substr(5)
	var crop: Dictionary = Data.CROPS[k]
	if crop.where != here:
		return _r(false, "%s only grows %s." % [crop.name, "in the deep fields below" if crop.where == "under" else "under the open sky"], "no")
	if here == "farm" and not crop.seasons.has(season()):
		return _r(false, "%s won't grow in %s." % [crop.name, Data.SEASON_NAMES[season()].to_lower()], "no")
	var s: Dictionary = map().soil[c]
	s.crop = k
	s.age = 0
	s.picks = 0
	s.ripe = 0
	take_slot(slot, 1)
	add_count("planted")
	return _r(true, "", "plant")

func harvest(c: Vector2i) -> Dictionary:
	var m := map()
	var s: Dictionary = m.soil[c]
	var k: String = s.crop
	var crop: Dictionary = Data.CROPS[k]
	if k == "nightshade" and minute < 18 * 60: return _r(false, "Nightshade can only be picked after 18:00.", "no")
	if k == "teeth": return _raise_sown(c)
	var pull := 12.0 if k == "moly" else 20.0 if k == "mandrake" else 0.0
	if pull and energy < cost(pull): return _r(false, "You need %d energy to pull that up." % ceili(cost(pull)), "no", {"tired": true})
	var n := 1
	if k == "gourd": n = mini(5, 1 + int(s.picks))
	if rank("dionysus") >= 2 and crop.kind in ["vine", "gourd", "fruit"]: n += 1
	if rank("demeter") >= 3 and rng.randf() < .2: n *= 2
	var id := k + _roll_quality(c, s)
	if not has_room(id, n): return _r(false, "Your bag is full.", "no")
	if pull: spend(pull)
	give(id, n)
	add_count("got_" + k, n)
	add_count("harvested", n)
	if crop.regrow:
		s.age = crop.days - crop.regrow
		s.picks += 1
		s.ripe = 0
	else:
		_clear_soil(s)
	return _r(true, "", "scream" if k == "mandrake" else "pop", {"fx": "leaf", "got": id, "n": n})

func _clear_soil(s: Dictionary) -> void:
	s.crop = ""
	s.age = 0
	s.picks = 0
	s.ripe = 0
	s.dead = false
	s.ash = false

func _roll_quality(c: Vector2i, s: Dictionary) -> String:
	var p := .08
	if rank("demeter") >= 1: p += .15
	if s.ash: p += .45
	if s.crop == "narcissus" and map().near_water(c, 2): p += .4
	if rng.randf() >= p: return ""
	return ":2" if rng.randf() < p * .5 else ":1"

func _raise_sown(c: Vector2i) -> Dictionary:
	if sown.size() >= 5: return _r(false, "Five Sown Men already serve you. That was enough for Thebes.", "no")
	var used := []
	for m in sown: used.append(m.name)
	var free := SOWN_NAMES.filter(func(n): return not used.has(n))
	sown.append({"name": free[0], "days": 6})
	_clear_soil(map().soil[c])
	add_count("sown")
	return _r(true, "%s climbs out of the furrow, armed and very confused." % free[0], "horn", {"fx": "dirt", "sown": true})

func eat(slot: int) -> Dictionary:
	if slots[slot] == null: return _r(false)
	var e := Data.eat_energy(slots[slot].id)
	if e == 0: return _r(false)
	if energy >= max_energy(): return _r(false, "You're not hungry.", "no")
	e = int(e * [1.0, 1.3, 1.8][Data.quality(slots[slot].id)])
	energy = minf(max_energy(), energy + e)
	take_slot(slot, 1)
	return _r(true, "+%d energy" % e, "eat")

func max_energy() -> float: return Data.MAX_ENERGY + (25 if rank("apollo") >= 2 else 0)


# ---------- gods and Hermes ----------

func offer(god: String, slot: int) -> Dictionary:
	if offered_today.has(god): return _r(false, "%s has had an offering today." % Data.GODS[god].name, "no")
	if slots[slot] == null: return _r(false)
	var id: String = slots[slot].id
	var b := Data.base(id)
	if Data.TOOLS.has(b) or Data.is_seed(id) or b == "ash": return _r(false, "That isn't an offering.", "no")
	var before := rank(god)
	var pts := offer_value(god, id)
	var first := pts > 0 and not known.has(god + "/" + b)
	known[god + "/" + b] = true
	favour[god] = maxi(0, favour[god] + pts)
	var rival: String = Data.GODS[god].rival
	if pts > 0: favour[rival] = maxi(0, favour[rival] - int(ceil(pts * .12)))
	offered_today[god] = true
	take_slot(slot, 1)
	give("ash", 1)
	add_count("offered")
	var msg := "%s takes offence. %d favour." % [Data.GODS[god].name, pts] if pts < 0 else "%s+%d favour with %s." % ["First fruits! " if first else "", pts, Data.GODS[god].name]
	return _r(true, msg, "anger" if pts < 0 else "bless", {"pts": pts, "first": first, "ranked": rank(god) > before})

func offer_value(god: String, id: String) -> int:
	var b := Data.base(id)
	var v := float(maxi(Data.price(id), 2))
	if Data.GODS[god].hates.has(b): return -int(ceil(v))
	if Data.GODS[god].loves.has(b): v *= 2.0
	if not known.has(god + "/" + b): v *= 3.0
	return int(minf(v, 260.0))

func pray_for_rain() -> Dictionary:
	if rank("zeus") < 3: return _r(false)
	if season() == 3: return _r(false, "It will only snow.", "no")
	tomorrow = "rain"
	return _r(true, "Thunder, far off. It will rain tomorrow.", "thunder")

func sell_price(id: String) -> int:
	var p := float(Data.price(id))
	var b := Data.base(id)
	if rank("apollo") >= 1 and Data.CROPS.has(b) and Data.CROPS[b].kind == "flower": p *= 1.2
	return int(p)

func ship(slot: int, n := 9999) -> Dictionary:
	if slots[slot] == null or Data.TOOLS.has(slots[slot].id) or sell_price(slots[slot].id) <= 0: return _r(false, "Hermes won't take that.", "no")
	var id: String = slots[slot].id
	chest.append({"id": id, "n": take_slot(slot, n)})
	return _r(true, "", "coin")

func unship() -> Dictionary:
	if chest.is_empty(): return _r(false)
	var c: Dictionary = chest.pop_back()
	var left := give(c.id, c.n)
	if left: chest.append({"id": c.id, "n": left})
	return _r(true, "", "pop")

func chest_value() -> int:
	var t := 0
	for c in chest: t += sell_price(c.id) * int(c.n)
	return t

func shop() -> Array:
	## What Hermes sells today: this season's seeds, deep seeds once you've been below, bread.
	var out := []
	for k in Data.CROPS:
		var c: Dictionary = Data.CROPS[k]
		if c.where == "farm" and c.seasons.has(season()): out.append({"id": "seed_" + k, "price": c.seed})
	if count.get("went_under", 0):
		for k in Data.CROPS:
			if Data.CROPS[k].where == "under": out.append({"id": "seed_" + k, "price": Data.CROPS[k].seed})
	out.append({"id": "bread", "price": Data.GOODS.bread.buy})
	return out

func buy(id: String, price: int, n: int) -> Dictionary:
	n = mini(n, coins / price)
	if n <= 0: return _r(false, "Not enough drachmas.", "no")
	var left := give(id, n)
	if left == n: return _r(false, "Your bag is full.", "no")
	coins -= price * (n - left)
	return _r(true, "", "coin")

func travel() -> Dictionary:
	if here == "farm" and not gate_open():
		return _r(false, "The Gate is shut. It opens on the last day of the season, all winter, or for a friend of Hades.", "no")
	here = "under" if here == "farm" else "farm"
	if here == "under": add_count("went_under")
	return _r(true, "The deep fields" if here == "under" else "The farm", "gate")


# ---------- time ----------

func tick(mins: float) -> bool:
	## Moves the clock. Returns true when the player drops from exhaustion.
	minute += mins
	return minute >= Data.FAINT and rank("dionysus") < 3

func sleep(fainted := false) -> Dictionary:
	var out := {"sold": [], "earned": 0, "lines": [], "fainted": fainted, "from": season()}
	log_lines = out.lines
	var stayed_late := minute > 24 * 60
	for c in chest:
		var v := sell_price(c.id) * int(c.n)
		out.sold.append({"id": c.id, "n": c.n, "value": v})
		out.earned += v
	chest.clear()
	coins += out.earned
	add_count("earned", out.earned)
	if fainted:
		var lost := mini(coins / 10, 200)
		coins -= lost
		log_lines.append("You fell asleep in the open. %s" % ("Something with small hooves took %d drachmas." % lost if lost else "Someone put a blanket on you."))
	var was := season()
	for id in maps: _grow(maps[id])
	day += 1
	weather = tomorrow if season() != 3 else "snow"
	tomorrow = _roll_weather()
	here = "farm"
	if season() != was: _turn_season()
	for id in maps: _morning_water(maps[id])
	_sown_work()
	_wild_growth()
	minute = Data.WAKE
	energy = max_energy() * (.55 if fainted else .8 if stayed_late else 1.0)
	offered_today.clear()
	add_count("slept")
	log_lines.append(Data.WEATHER_TEXT[weather])
	if day_of_season() == Data.SEASON_DAYS and season() != 3 and rank("hades") < 1: log_lines.append("No moon tonight. The Gate in the cliff stands open.")
	return out

func _grow(m: FarmMap) -> void:
	var rain := weather in ["rain", "storm"] and m.id == "farm"
	for c in m.soil:
		var s: Dictionary = m.soil[c]
		if s.crop == "" or s.dead: continue
		var crop: Dictionary = Data.CROPS[s.crop]
		if crop_ripe(s):
			s.ripe += 1
			if s.crop == "anemone" and s.ripe >= 2:
				_clear_soil(s)
				log_lines.append("The wind took a ripe anemone.")
			continue
		if not s.wet: continue
		if m.id == "under" and season() != 3 and rank("hades") < 2 and day % 2 == 0: continue
		if s.crop == "grapes" and _beside(m, c, "cabbage"): continue
		var step := 1
		if rank("demeter") >= 2 and rng.randf() < .125: step += 1
		if rain and rank("zeus") >= 2: step += 1
		if weather == "heat" and s.crop == "heliotrope": step += 1
		s.age += step
	# mint creeps, but only one step a night
	var creep := []
	for c in m.soil:
		if m.soil[c].crop == "mint" and crop_ripe(m.soil[c]):
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var t = m.soil.get(c + d)
				if t and t.crop == "" and rng.randf() < .5: creep.append(t)
	for t in creep: t.crop = "mint"
	for c in m.soil:
		var s: Dictionary = m.soil[c]
		if not s.wet: continue
		if rank("poseidon") >= 3 and m.near_water(c, 4): continue
		if rank("poseidon") >= 2 and rng.randf() < .34: continue
		s.wet = false

func _beside(m: FarmMap, c: Vector2i, k: String) -> bool:
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if m.soil.has(c + d) and m.soil[c + d].crop == k and not m.soil[c + d].dead: return true
	return false

func _roll_weather() -> String:
	var r := rng.randf()
	var rain := .2 * (2.0 if rank("zeus") >= 1 else 1.0)
	if r < rain: return "rain"
	if r < rain + .05: return "storm"
	if r > (.82 if (day / Data.SEASON_DAYS) % 4 == 1 else .95): return "heat"
	return "clear"

func _turn_season() -> void:
	var n := 0
	for c in maps.farm.soil:
		var s: Dictionary = maps.farm.soil[c]
		if s.crop and not Data.CROPS[s.crop].seasons.has(season()):
			s.dead = true
			n += 1
	log_lines.append(["Persephone walks up into the light, and everything grows at once.", "Summer. The cicadas are Helios's fault.",
		"Autumn. Dionysus is insufferable about it.", "Persephone has gone below. Above, nothing grows until spring. The Gate stands open: follow her."][season()])
	if n:
		if rank("hades") >= 3:
			for c in maps.farm.soil:
				if maps.farm.soil[c].dead: _clear_soil(maps.farm.soil[c])
			give("ash", n)
			log_lines.append("Hades returns %d withered crops as Altar Ash." % n)
		else: log_lines.append("%d crops withered with the turn of the season." % n)

func _morning_water(m: FarmMap) -> void:
	if m.id != "farm" or not weather in ["rain", "storm"]: return
	for c in m.soil: m.soil[c].wet = true
	if weather == "storm":
		var trees := []
		for c in m.obj:
			if m.obj[c].t == "tree": trees.append(c)
		if trees:
			m.obj.erase(trees[rng.randi() % trees.size()])
			give("wood", 6)
			log_lines.append("Lightning split a tree. You gathered 6 wood.")

func _sown_work() -> void:
	if sown.size() >= 2 and rng.randf() < .3:
		var gone: Dictionary = sown.pop_at(rng.randi() % sown.size())
		log_lines.append("The Sown Men quarrelled over nothing. %s has gone back to the earth." % gone.name)
	var done := 0
	for man in sown:
		var left := 10
		for id in ["farm", "under"]:
			for c in maps[id].soil:
				var s: Dictionary = maps[id].soil[c]
				if left > 0 and s.crop and not s.dead and not s.wet:
					s.wet = true
					left -= 1
					done += 1
		man.days -= 1
	if done: log_lines.append("Your Sown Men watered %d crops at dawn." % done)
	for man in sown:
		if man.days <= 0: log_lines.append("%s has done his service, and lies down in the field." % man.name)
	sown = sown.filter(func(x): return x.days > 0)

func _wild_growth() -> void:
	for id in maps:
		var m: FarmMap = maps[id]
		if id == "farm" and season() == 3: continue
		var weeds := 0
		for c in m.obj:
			if m.obj[c].t == "weed": weeds += 1
		for i in 6:
			if weeds >= 90: break
			var c := Vector2i(rng.randi_range(1, m.w - 2), rng.randi_range(1, m.h - 2))
			if m.free_for_growth(c): m.obj[c] = {"t": "weed", "kind": "weed", "hp": 1, "at": c, "v": rng.randi() % 1000}

func _wither_clear(c: Vector2i) -> void: _clear_soil(map().soil[c])


# ---------- tasks ----------

func task_progress() -> int:
	if task >= Data.TASKS.size(): return 0
	match Data.TASKS[task].test:
		"ranks":
			var t := 0
			for g in Data.GODS: t += rank(g)
			return t
		"gods_ranked": return Data.GOD_ORDER.filter(func(g): return rank(g) >= 1).size()
		"gods_full": return Data.GOD_ORDER.filter(func(g): return rank(g) >= 3).size()
		var k: return int(count.get(k, 0))
	return 0

func check_task() -> Dictionary:
	## Finishes the current task if it's done. Returns the finished task, or {}.
	if task >= Data.TASKS.size() or task_progress() < Data.TASKS[task].need: return {}
	var t: Dictionary = Data.TASKS[task]
	coins += t.get("coins", 0)
	for id in t.get("gift", {}): give(id, t.gift[id])
	task += 1
	if task == Data.TASKS.size(): won = true
	return t


# ---------- saving ----------

const FIELDS := ["here", "day", "minute", "weather", "tomorrow", "coins", "energy", "water", "slots", "chest", "favour",
	"offered_today", "known", "sown", "count", "task", "won"]

func to_text() -> String:
	var d := {"v": 1, "rng": [rng.seed, rng.state]}
	for f in FIELDS: d[f] = get(f)
	d["maps"] = {}
	for id in maps: d.maps[id] = maps[id].to_dict()
	return var_to_str(d)

static func from_text(t: String) -> State:
	var d = str_to_var(t)
	if not d is Dictionary or not d.has("maps"): return null
	var s := State.new()
	s.rng.seed = d.rng[0]
	s.rng.state = d.rng[1]
	for f in FIELDS:
		if d.has(f): s.set(f, d[f])
	for g in Data.GODS:
		if not s.favour.has(g): s.favour[g] = 0
	for id in d.maps: s.maps[id] = FarmMap.from_dict(d.maps[id])
	return s
