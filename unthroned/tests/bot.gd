extends SceneTree
## A scripted player, for balance checks and to prove a run works start to finish.
##   godot --headless --fixed-fps 60 --script res://tests/bot.gd -- <runs> <dodge chance 0..1> <reaction seconds>
var main
var dodge := 0.8
var react := 0.25
var _seen := {}        # foe -> [time first seen winding up, will dodge?]
var _t := 0.0

func _initialize() -> void:
	_run.call_deferred()

func think() -> Dictionary:
	_t += 1.0 / 60.0
	var h: Hero = main.hero
	var out := {"move": Vector2.ZERO, "aim": h.position + h.facing, "strike": false, "bolt": false, "dash": false, "wrath": false}
	if main.state == "exit":
		var d := Vector3(0, 0, -6.0) - h.position
		out["move"] = Vector2(d.x, d.z).normalized()
		if absf(d.x) > 0.5 and d.z > -1.5: out["move"] = Vector2(signf(d.x), 0)
		return out
	var near: Foe = null
	for f in main.foes:
		if f.state != "rise" and (near == null or f.position.distance_to(h.position) < near.position.distance_to(h.position)):
			near = f
		if f.state in ["warn", "charge"]:
			if not _seen.has(f): _seen[f] = [_t, randf() < dodge]
			if _seen[f][1] and _t - _seen[f][0] > react:
				var away := Vector3.ZERO
				if f.warn_line:
					var rel: Vector3 = h.position - f.position
					var side := Vector3(-f.dir.z, 0, f.dir.x)
					var off := rel.dot(side)
					if rel.dot(f.dir) > -0.5 and absf(off) < (1.6 if f.kind == "minotaur" else 0.7):
						away = side * (1.0 if off >= 0.0 else -1.0)
				elif h.position.distance_to(f.spot) < (3.6 if f.kind == "minotaur" else 2.8) and h.position.distance_to(f.spot) < 9.0:
					away = (h.position - f.spot).normalized()
				if away != Vector3.ZERO:
					out["move"] = Vector2(away.x, away.z)
					out["dash"] = f.t < 0.25 and h.dash_cd <= 0.0
					out["aim"] = f.position
					return out
		else:
			_seen.erase(f)
	if near == null:
		return out
	var to := near.position - h.position
	out["aim"] = near.position
	if to.length() > 1.7 + near.radius:
		out["move"] = Vector2(to.x, to.z).normalized()
	out["strike"] = to.length() < 2.3 + near.radius
	out["bolt"] = to.length() > 3.0 and int(_t * 60) % 20 == 0
	out["wrath"] = main.foes.size() >= 3 or near.kind == "minotaur"
	return out

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 5
	if args.size() > 1: dodge = float(args[1])
	if args.size() > 2: react = float(args[2])
	main = load("res://main.tscn").instantiate()
	main.fast = true
	root.add_child(main)
	await process_frame
	Sfx.current.muted = true
	var won := 0
	var times := []
	var ended := {}
	var hp_at := {}
	var with := {}
	var left := []
	for r in runs:
		_seen.clear()
		main.new_run()
		main.hero.bot = think
		var ticks := 0
		var last := 0
		while main.state not in ["dead", "won"] and ticks < 60 * 1500:
			ticks += 1
			if main.state == "choose":
				hp_at[main.chamber] = hp_at.get(main.chamber, []) + [main.hero.hp]
				main.choose(randi() % main.offers.size())
			await physics_frame
		if main.state == "won":
			won += 1
			times.append(main.stats["time"])
			left.append(main.hero.hp)
		else:
			ended[main.chamber if main.state == "dead" else "STUCK in %d (%s)" % [main.chamber, main.state]] = ended.get(main.chamber, 0) + 1
		for t in main.temple:
			var w: Array = with.get(t, [0, 0])
			with[t] = [w[0] + (1 if main.state == "won" else 0), w[1] + 1]
	times.sort()
	left.sort()
	var avg := {}
	for k in hp_at: avg[k] = roundi(hp_at[k].reduce(func(a, b): return a + b, 0.0) / hp_at[k].size())
	print("RESULT dodge %.1f react %.2f: won %d/%d, median time %s, hp left %s, died in %s, hp after chambers %s" % [dodge, react, won, runs,
		times[times.size() / 2] if times else "-", left[left.size() / 2] if left else "-", ended, avg])
	print("ROOMS ", with)
	quit()
