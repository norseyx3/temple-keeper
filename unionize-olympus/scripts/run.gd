class_name Run
extends RefCounted
## One organizing drive, from the first conversation to the strike. Rules only, no graphics:
## the screens and the test bot both play through this.

var rng := RandomNumberGenerator.new()
var day := 0
var trust := Data.START_TRUST
var solidarity := Data.START_SOLIDARITY
var wrath := 0
var size := Data.SIZE_START
var grow_cost: int = Data.GROW_COST[Data.SIZE_START]
var board := {}               # Vector2i -> {"id", "star"}
var bench: Array = []         # Data.BENCH slots, null or {"id", "star"}
var shop: Array = []          # ids, "" once recruited
var locked := false
var pool := {}                # id -> copies nobody has talked to yet
var demands: Array[String] = []
var phase := "place"          # place, demand, organize, fight, won, lost
var place := ""
var place_choices: Array = []
var demand_choices: Array = []
var foes: Array = []          # today's opposition: [{"id", "hex", "mult"}]
var streak := 0
var rerolls_today := 0
var striking := false
var fights_won := 0
var fights_lost := 0
var last_result := {}
var damage_total := {}        # id -> damage over the whole run, for the ending

func start(seed_ := 0) -> void:
	if seed_ == 0:
		rng.randomize()
	else:
		rng.seed = seed_
	bench.resize(Data.BENCH)
	for id in Data.UNITS:
		pool[id] = Data.POOL[Data.UNITS[id].cost]
	trust = Data.START_TRUST - Data.DAY_TRUST
	next_day()

# ---------- the day ----------

func has(d: String) -> bool:
	return demands.has(d)

func next_day() -> void:
	day += 1
	striking = false
	rerolls_today = 0
	place = ""
	trust += income()
	if day > 1:
		grow_cost = maxi(0, grow_cost - Data.GROW_DISCOUNT)
	foes = make_foes(day)
	place_choices = _pick_places()
	if Data.DEMAND_DAYS.has(day):
		demand_choices = _pick_demands()
		phase = "demand"
	else:
		phase = "place"

func income() -> int:
	return Data.DAY_TRUST + savings() + (2 if has("wages") else 0)

func savings() -> int:
	## Trust you keep grows: +1 for every 10, up to 3.
	return clampi(trust / 10, 0, 3)

func _pick_places() -> Array:
	var meet := []
	var rest := []
	for p in Data.PLACES:
		if Data.PLACES[p].has("meet"):
			meet.append(p)
		elif p == "statue" and wrath == 0:
			continue
		elif p == "dormitory" and solidarity >= Data.START_SOLIDARITY:
			continue
		else:
			rest.append(p)
	_shuffle(meet)
	_shuffle(rest)
	return [meet[0], meet[1], rest[0]]

func visit(p: String) -> void:
	place = p
	var d: Dictionary = Data.PLACES[p]
	trust += d.trust
	wrath = maxi(0, wrath + d.get("wrath", 0) - d.get("calm", 0))
	solidarity = mini(Data.START_SOLIDARITY, solidarity + d.get("heal", 0))
	if d.has("wrath") or d.has("calm"):
		foes = make_foes(day)
	if locked:
		locked = false
	else:
		fill_shop()
	phase = "organize"

func _pick_demands() -> Array:
	var all := Data.DEMANDS.keys().filter(func(d): return not has(d))
	_shuffle(all)
	return all.slice(0, 3)

func make_demand(d: String) -> void:
	demands.append(d)
	wrath += Data.DEMANDS[d].wrath
	if d == "seat":
		size += 1
	foes = make_foes(day)
	phase = "place"

# ---------- recruiting ----------

func fill_shop() -> void:
	for id in shop:
		if id != "":
			pool[id] += 1
	shop = []
	var meet: String = Data.PLACES[place].get("meet", "") if place != "" else ""
	for i in Data.SHOP:
		var id := _roll(meet if i < 2 else "")
		shop.append(id)
		if id != "":
			pool[id] -= 1

func _roll(meet: String) -> String:
	## meet: a trait this slot must have. Costs are rolled by committee size, and weights are
	## the copies left, so taking someone makes them rarer.
	var odds: Array = Data.ODDS[clampi(size, 3, 8)]
	var weights := {}
	var total := 0.0
	for id in Data.UNITS:
		var d: Dictionary = Data.UNITS[id]
		if meet != "" and d.kin != meet and d.trade != meet:
			continue
		var same := 0
		for o in Data.UNITS:
			if Data.UNITS[o].cost == d.cost and (meet == "" or Data.UNITS[o].kin == meet or Data.UNITS[o].trade == meet):
				same += pool[o]
		if same > 0:
			var w: float = odds[d.cost - 1] * float(pool[id]) / same
			weights[id] = w
			total += w
	var r := rng.randf() * total
	for id in weights:
		r -= weights[id]
		if r <= 0.0 and weights[id] > 0.0:
			return id
	return ""

func free_rerolls() -> int:
	return maxi(0, 2 - rerolls_today) if has("grievance") else 0

func reroll() -> bool:
	if free_rerolls() == 0:
		if trust < Data.REROLL_COST:
			return false
		trust -= Data.REROLL_COST
	rerolls_today += 1
	fill_shop()
	return true

func grow() -> bool:
	if size >= size_cap() or trust < grow_cost:
		return false
	trust -= grow_cost
	size += 1
	grow_cost = Data.GROW_COST.get(size - (1 if has("seat") else 0), 0)
	return true

func size_cap() -> int:
	return Data.SIZE_MAX + (1 if has("seat") else 0)

func recruit(slot: int) -> bool:
	var id: String = shop[slot]
	if id == "" or trust < Data.UNITS[id].cost:
		return false
	var free := bench.find(null)
	if free < 0 and _copies(id, 1) < Data.COPIES - 1:
		return false
	trust -= Data.UNITS[id].cost
	shop[slot] = ""
	if free >= 0:
		bench[free] = {"id": id, "star": 1}
	else:
		bench.append({"id": id, "star": 1})   # full bench, but it combines right away
	_combine(id)
	while bench.size() > Data.BENCH:
		bench.erase(null)
	return true

func _copies(id: String, star: int) -> int:
	var n := 0
	for u in bench + board.values():
		if u and u.id == id and u.star == star:
			n += 1
	return n

func _combine(id: String) -> void:
	for star in [1, 2]:
		if _copies(id, star) < Data.COPIES:
			continue
		var spots := []           # board first, so a promoted follower keeps its place
		for h in board:
			if board[h].id == id and board[h].star == star:
				spots.append(h)
		for i in bench.size():
			if bench[i] and bench[i].id == id and bench[i].star == star:
				spots.append(i)
		for k in Data.COPIES:
			_put(spots[k], null)
		_put(spots[0], {"id": id, "star": star + 1})
		last_promoted = {"id": id, "star": star + 1, "spot": spots[0]}

var last_promoted := {}

func _put(spot, u) -> void:
	## spot: a Vector2i on the board or an int on the bench.
	if spot is Vector2i:
		if u == null:
			board.erase(spot)
		else:
			board[spot] = u
	else:
		bench[spot] = u

func at(spot):
	return board.get(spot) if spot is Vector2i else bench[spot]

func move(from, to) -> bool:
	## Moves or swaps. Moving up from the bench needs a free seat.
	var a = at(from)
	var b = at(to)
	if a == null or from == to:
		return false
	if to is Vector2i:
		if to.y < Hex.ROWS / 2 or not Hex.inside(to):
			return false
		if not (from is Vector2i) and b == null and board.size() >= size:
			return false
	_put(from, b)
	_put(to, a)
	return true

func sell_value(u: Dictionary) -> int:
	return Data.UNITS[u.id].cost * int(pow(Data.COPIES, u.star - 1)) - (1 if u.star > 1 else 0)

func let_go(spot) -> void:
	var u = at(spot)
	if u == null:
		return
	trust += sell_value(u)
	pool[u.id] += int(pow(Data.COPIES, u.star - 1))
	_put(spot, null)

# ---------- opposition ----------

func foe_mult(d: int) -> float:
	var base: float = Data.DAY_PLAN[mini(d, Data.DAY_PLAN.size() - 1)].get("mult", 1.0)
	return base * (1.0 + Data.DAY_STATS * (d - 1)) * (1.0 + Data.WRATH_STATS * wrath)

func make_foes(d: int) -> Array:
	## Same day, same drive: same line-up, whatever happens to Wrath in between.
	var r := RandomNumberGenerator.new()
	r.seed = hash([rng.seed, d])
	var plan: Dictionary = Data.DAY_PLAN[mini(d, Data.DAY_PLAN.size() - 1)]
	var ids: Array = plan.get("with", []).duplicate()
	var left: int = plan.budget
	for id in ids:
		left -= Data.FOES[id].budget
	while ids.size() < 11:
		var can: Array = plan.from.filter(func(x): return Data.FOES[x].budget <= left)
		if can.is_empty():
			break
		var id: String = can[r.randi() % can.size()]
		ids.append(id)
		left -= Data.FOES[id].budget
	return _line_up(ids, foe_mult(d), r)

func zeus_mult() -> float:
	return (1.0 + Data.ZEUS_DAY * (day - Data.STRIKE_FROM)) * (1.0 + Data.ZEUS_WRATH * wrath)

func strike_foes() -> Array:
	var out := _line_up(["guard", "guard", "guard", "overseer"] if day < 10 else ["guard", "automaton", "guard", "overseer"],
		foe_mult(day), rng)
	out = out.filter(func(f): return f.hex != Vector2i(3, 0))
	out.append({"id": "zeus", "hex": Vector2i(3, 0), "mult": zeus_mult()})
	return out

func _line_up(ids: Array, mult: float, r: RandomNumberGenerator) -> Array:
	## Melee to the front row (3), ranged and eagles to the back.
	var out := []
	var used := {}
	for id in ids:
		var row := 3 if Data.FOES[id].range == 1 else (1 if Data.FOES[id].range >= 3 else 2)
		if id == "eagle":
			row = 0
		var h := Vector2i(r.randi() % Hex.COLS, row)
		for tries in 60:
			if not used.has(h):
				break
			h = Vector2i(r.randi() % Hex.COLS, row if tries < 25 else r.randi() % 4)
		used[h] = true
		out.append({"id": id, "hex": h, "mult": mult})
	return out

func fight_name() -> String:
	return Data.DAY_PLAN[mini(day, Data.DAY_PLAN.size() - 1)].get("name", "")

# ---------- the fight ----------

func can_strike() -> bool:
	return day >= Data.STRIKE_FROM

func must_strike() -> bool:
	return day >= Data.DAYS

func call_strike() -> void:
	striking = true
	foes = strike_foes()

func call_off() -> void:
	if not must_strike():
		striking = false
		foes = make_foes(day)

func battle_mods() -> Dictionary:
	var damage: float = Data.PLACES[place].get("drill", 0) / 100.0 if place != "" else 0.0
	return {"damage": damage, "energy": 30.0 if has("hours") else 0.0, "armor": 20.0 if has("rails") else 0.0,
		"regen": 1.5 if has("olives") else 0.0, "retaliation": has("retaliation"), "equal": has("equal"),
		"cross": has("cross"), "roses": has("roses")}

func make_battle() -> Battle:
	var b := Battle.new()
	var mine := []
	for h in board:
		mine.append({"id": board[h].id, "star": board[h].star, "hex": h})
	b.setup(mine, foes, battle_mods(), rng.randi())
	phase = "fight"
	return b

func finish_battle(b: Battle) -> Dictionary:
	## Applies the result. Returns what happened, for the result screen.
	var res := {"won": b.won, "strike": striking, "loss": 0, "rest": 0, "trust": 0}
	for f in b.units:
		if f.side == 0:
			damage_total[f.id] = damage_total.get(f.id, 0.0) + f.dealt
	if b.won:
		fights_won += 1
		streak = maxi(1, streak + 1)
		res.trust = 1 + (1 if streak >= 3 else 0)
		if has("rest"):
			res.rest = mini(2, Data.START_SOLIDARITY - solidarity)
			solidarity += res.rest
	else:
		fights_lost += 1
		streak = 0
		res.loss = 1 + day / 3 + mini(b.left_standing(1), 5)
		if not striking:
			solidarity = maxi(0, solidarity - res.loss)
	if has("hazard"):
		res.trust += 1 if b.won else 4
	trust += res.trust
	if striking:
		phase = "won" if b.won else "lost"
	elif solidarity <= 0:
		phase = "lost"
	else:
		next_day()
	last_result = res
	return res

func score() -> int:
	## An early, bold contract is worth the most.
	if phase != "won":
		return day * 100 + demands.size() * 50
	return 2000 + (Data.DAYS - day) * 300 + wrath * 100 + solidarity * 25

# ---------- helpers, saving ----------

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var x = a[i]
		a[i] = a[j]
		a[j] = x

const SAVED := ["day", "trust", "solidarity", "wrath", "size", "grow_cost", "bench", "shop", "locked",
	"pool", "phase", "place", "place_choices", "demand_choices", "streak", "rerolls_today",
	"fights_won", "fights_lost", "damage_total"]

func save_text() -> String:
	var d := {"v": 1, "seed": rng.seed, "state": rng.state, "striking": striking, "demands": Array(demands), "board": []}
	for k in SAVED:
		d[k] = get(k)
	for h in board:
		d.board.append([h, board[h]])
	return var_to_str(d)

func load_text(s: String) -> bool:
	var d = str_to_var(s)
	if not (d is Dictionary) or d.get("v", 0) != 1:
		return false
	for k in SAVED:
		set(k, d[k])
	for id in Data.UNITS:          # followers added since the save was made
		if not pool.has(id):
			pool[id] = Data.POOL[Data.UNITS[id].cost]
	rng.seed = d.seed
	rng.state = d.state
	demands.assign(d.demands)
	board = {}
	for e in d.board:
		board[e[0]] = e[1]
	foes = make_foes(day)
	if d.striking:
		call_strike()
	return true
