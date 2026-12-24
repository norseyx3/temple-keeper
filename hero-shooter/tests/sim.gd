extends SceneTree
## Bot matches without a picture. godot --headless --fixed-fps 60 --script res://tests/sim.gd -- [matches] [mode] [difficulty]
var m: Match
var n := 0
var total := 6
var mode := "koth"
var diff := 1
var map := ""
var wins := {}
var stats := {}
var sides := [0, 0]
var tick := 0
var budget := float(OS.get_environment("SIM_SECS")) if OS.has_environment("SIM_SECS") else 55.0               # real seconds; a match cut short still counts for the averages
var times: Array = []

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: total = int(a[0])
	if a.size() > 1: mode = a[1]
	if a.size() > 2: diff = int(a[2])
	if a.size() > 3: map = a[3]
	Fx.off = true; Sfx.off = true
	seed(Time.get_ticks_usec())

func roster() -> Array:
	var out := []
	for t in 2:
		for role in Heroes.NEED:
			var pool := Heroes.pool().filter(func(h): return Heroes.DATA[h].role == role)
			pool.shuffle()
			for h in OS.get_environment("SIM_WITH").split(",", false):   # these play in every match, on both sides
				if h in pool: pool.erase(h); pool.push_front(h)
			for i in Heroes.NEED[role]: out.append([pool[i], t, Heroes.DATA[pool[i]].name + str(t)])
	return out

func next() -> void:
	if m: m.queue_free()
	m = Match.new(); root.add_child(m)
	m.start(roster(), -1, diff, mode, map)

func _physics_process(_dt: float) -> bool:
	if m == null: next(); return false
	tick += 1
	if OS.has_environment("LOUD") and tick % 1800 == 0: print("%4.0f s  state %d open %s owner %d score %.0f/%.0f wins %s on %s  kills %d  real %d ms" % [m.total, m.state, m.open, m.owner_team, m.score[0], m.score[1], m.wins, m.on, m.fighters.reduce(func(a, f): return a + f.stats.kills, 0), Time.get_ticks_msec()])
	var late := Time.get_ticks_msec() > budget * 1000
	if m.state != Match.OVER and m.total < 1500.0 and not late: return false
	if m.state == Match.OVER: n += 1; times.append(m.total)
	else: n = maxi(n, 0)
	if m.winner >= 0: sides[m.winner] += 1
	for f in m.fighters:
		var w: Array = wins.get(f.hero, [0, 0]); w[1] += int(m.winner >= 0)
		if f.team == m.winner: w[0] += 1
		wins[f.hero] = w
		var s: Dictionary = stats.get(f.hero, {})
		for k in f.stats: s[k] = s.get(k, 0.0) + f.stats[k]
		s["mins"] = s.get("mins", 0.0) + m.total / 60.0
		stats[f.hero] = s
	print("match %d  %s  winner %s  %s  %.0f s" % [n, mode, m.winner, m.wins, m.total] + ("  round %d reached %s  time %.0f  left over %s" % [m.round_no + 1, m.score.map(func(x): return int(x)), m.unlock, m.spare] if mode == "siege" else ""))
	if n >= total or late:
		if OS.has_environment("SIM_OUT"): FileAccess.open(OS.get_environment("SIM_OUT"), FileAccess.WRITE).store_string(JSON.stringify({"wins": wins, "stats": stats, "sides": sides, "times": times, "mode": mode}))
		print("sides ", sides, "  mean %.0f s" % (times.reduce(func(a, b): return a + b, 0.0) / maxi(n, 1)))
		for h in Heroes.ORDER:
			if not stats.has(h): continue
			var s: Dictionary = stats[h]; var k: float = s.mins
			print("%-11s win %d/%d  per min: dmg %4.0f heal %4.0f block %4.0f  k %.2f d %.2f a %.2f" % [h, wins[h][0], wins[h][1], s.dmg / k, s.heal / k, s.blocked / k, s.kills / k, s.deaths / k, s.assists / k])
		return true
	next()
	return false
