extends SceneTree
## Plays whole drives with a simple, sensible bot and prints how it went.
##   godot --headless --script res://tests/bot.gd -- 200 [strike day, 0 = when ready]
## The bot buys pairs and shared traits, puts melee in front, and grows when it can afford to.

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 100
	var strike_day := int(args[1]) if args.size() > 1 else 0
	var base := int(args[2]) if args.size() > 2 else 1
	var wins := 0
	var lost_day := {}
	var day_win := {}
	var strikes := {}
	var with_unit := {}
	var with_demand := {}
	var with_trait := {}
	var len_sum := 0.0
	var fights := 0
	for i in n:
		var r := Run.new()
		r.start(base * 1000 + i)
		while r.phase != "won" and r.phase != "lost":
			var d := r.day
			play_day(r, strike_day)
			var b := r.make_battle()
			var strike := r.striking
			var board_ids := r.board.values().map(func(u): return u.id)
			b.run_to_end()
			len_sum += b.t
			fights += 1
			r.finish_battle(b)
			if not strike:
				var w: Array = day_win.get_or_add(d, [0, 0])
				w[0] += 1 if b.won else 0
				w[1] += 1
			else:
				var s: Array = strikes.get_or_add(d, [0, 0])
				s[0] += 1 if b.won else 0
				s[1] += 1
			if r.phase == "won" or r.phase == "lost":
				var won := r.phase == "won"
				if won: wins += 1
				elif not strike: lost_day[d] = lost_day.get(d, 0) + 1
				for id in _unique(board_ids): _tally(with_unit, id, won)
				for dm in r.demands: _tally(with_demand, dm, won)
				var c := Data.count_traits(board_ids)
				for t in c:
					if Data.trait_tier(t, c[t]) > 0:
						_tally(with_trait, "%s %d" % [t, Data.trait_tier(t, c[t])], won)
	print("drives %d  won %d%%  average fight %.1fs" % [n, 100 * wins / n, len_sum / fights])
	print("fights won by day: ", _show(day_win))
	print("strikes won by day: ", _show(strikes))
	print("drives broken before a strike, by day: ", lost_day)
	print("win rate with... ", _show(with_unit))
	print("demands: ", _show(with_demand))
	print("traits: ", _show(with_trait))
	quit()

static func _unique(a: Array) -> Array:
	var s := {}
	for x in a: s[x] = true
	return s.keys()

static func _tally(d: Dictionary, k, won: bool) -> void:
	var e: Array = d.get_or_add(k, [0, 0])
	e[0] += 1 if won else 0
	e[1] += 1

static func _show(d: Dictionary) -> String:
	var out := []
	var keys := d.keys()
	keys.sort()
	for k in keys:
		out.append("%s %d%%(%d)" % [k, 100 * d[k][0] / d[k][1], d[k][1]])
	return ", ".join(out)

static func value(r: Run, id: String) -> float:
	## How much the bot wants this follower: copies it already has, then shared traits.
	var v: float = Data.UNITS[id].cost * 0.6
	var have := {}
	for u in r.bench + r.board.values():
		if u:
			have[u.id] = have.get(u.id, 0) + int(pow(3, u.star - 1))
	v += have.get(id, 0) * 1.5
	for o in have:
		if o != id:
			if Data.UNITS[o].kin == Data.UNITS[id].kin: v += 0.8
			if Data.UNITS[o].trade == Data.UNITS[id].trade: v += 0.8
	return v

static func strength(r: Run, u: Dictionary) -> float:
	return Data.RANK_STATS[u.star] * (3.0 + Data.UNITS[u.id].cost) + value(r, u.id) * 0.15

static func arrange(r: Run) -> void:
	## Strongest followers on the board, melee in the front row, the rest behind.
	var all := []
	for h in r.board: all.append(r.board[h])
	for u in r.bench:
		if u: all.append(u)
	all.sort_custom(func(a, b): return strength(r, a) > strength(r, b))
	var team := []
	var ids := {}
	for u in all:                       # different followers first: copies don't add traits
		if team.size() < r.size and not ids.has(u.id):
			team.append(u)
			ids[u.id] = true
	for u in all:
		if team.size() < r.size and not team.has(u):
			team.append(u)
	r.board = {}
	r.bench = []
	var cols := [3, 2, 4, 1, 5, 0, 6]
	var front := 0
	var back := 0
	for u in team:
		if Data.UNITS[u.id].range <= 1:
			r.board[Vector2i(cols[front % 7], 4 + front / 7)] = u
			front += 1
		else:
			r.board[Vector2i(cols[back % 7], 6 + back / 7)] = u
			back += 1
	for u in all:
		if not team.has(u): r.bench.append(u)
	r.bench.resize(maxi(Data.BENCH, r.bench.size()))

static func play_day(r: Run, strike_day: int) -> void:
	if r.phase == "demand":
		r.make_demand(r.demand_choices[r.rng.randi() % r.demand_choices.size()])
	if r.phase == "place":
		r.visit(r.place_choices[r.rng.randi() % r.place_choices.size()])
	for round_ in 12:
		var buying := true
		while buying:
			buying = false
			var best := -1
			for i in r.shop.size():
				if r.shop[i] != "" and (best < 0 or value(r, r.shop[i]) > value(r, r.shop[best])):
					best = i
			var few: bool = r.bench.count(null) > 3
			if best >= 0 and (value(r, r.shop[best]) >= 2.4 or few and value(r, r.shop[best]) > 1.5 or r.day <= 2):
				buying = r.recruit(best)
				if not buying and r.bench.find(null) < 0:
					var worst := 0
					for i in r.bench.size():
						if strength(r, r.bench[i]) < strength(r, r.bench[worst]): worst = i
					r.let_go(worst)
					buying = r.trust >= Data.UNITS[r.shop[best]].cost and r.recruit(best)
		if r.trust >= r.grow_cost and r.size < r.size_cap():
			r.grow()
		if r.trust < 3 or (r.grow_cost - r.trust <= 4 and r.size < 6 and r.day > 2):
			break
		r.reroll()
	arrange(r)
	if r.must_strike() or (strike_day > 0 and r.day >= strike_day) or (strike_day == 0 and r.can_strike() and (r.solidarity <= 6)):
		r.call_strike()
