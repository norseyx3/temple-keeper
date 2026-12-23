extends SceneTree
## A computer player fights a boss and counts what hits it. It can't be beaten,
## so every fight runs to the end; petals lost says how hard the fight is.
## godot --headless --fixed-fps 60 --script res://tests/fight.gd -- BOSS [RUNS]

const FIGHTS := {
	"monychus": ["arena", 10, 17, 1], "inspector": ["tribunal", 10, 15, 13], "scholiast": ["margins", 14, 15, 13],
	"macuil": ["dance", 12, 15, 15], "zephyrus": ["summit", 14, 15, 15], "lethe": ["mouth", 14, 15, 15], "namtar": ["irkalla", 8, 13, 15],
}
const THINK := 5         # frames between decisions
const LAG := 9           # it acts on what it saw this many frames ago
const AHEAD := 26
var main: Node
var g: Node
var seen: Array = []
var hits := {}
var boss_was := Vector2.ZERO

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var who := args[0]
	var runs := int(args[1]) if args.size() > 1 else 4
	g = root.get_node("G")
	g.saving_on = false
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	g.set_flag("begun")
	for id: String in load("res://scripts/story.gd").NAMES: g.flags["met_" + id] = true
	main.playing = true
	main.player.visible = true
	var f: Array = FIGHTS[who]
	var lost := []
	var times := []
	for run in runs:
		seed(run * 77 + 5)
		g.abil = f[3]
		g.max_hp = 99
		g.hp = 99
		g.flags.erase("boss_" + who)
		main.busy = false
		main.fade_to = 0.0
		main.player.locked = false
		main.player.auto_t = 0.0
		main.player.m.stop()
		main.ui.set_mode("play")
		main.enter_room(f[0], Vector2(f[1], f[2]))
		seen.clear()
		var hp := 99
		var n := 0
		var plan := 0
		var held := 0
		while n < 9000 and main.boss != null and main.boss.state != "fall":
			await physics_frame
			n += 1
			if g.hp < hp:
				_blame()
			hp = g.hp
			g.hp = 99 if g.hp < 40 else g.hp
			hp = g.hp
			if main.boss == null: break
			seen.append(_look())
			if seen.size() > LAG: seen.pop_front()
			var bits := plan & ~96      # presses last one frame
			if n % THINK == 0:
				plan = _decide(seen[0])
				bits = plan
			held = bits
			main.player.inp_override = bits
			_maybe_hit()
		var total := 0
		for k: String in hits: total += hits[k]
		lost.append(total)
		times.append(n / 60)
		main.player.inp_override = 0
		for i in 60: await physics_frame
	var per := [lost[0]]
	for i in range(1, lost.size()): per.append(lost[i] - lost[i - 1])
	print("%-10s petals lost %s  seconds %s  by %s" % [who, per, times, hits])
	quit()

func _blame() -> void:
	var by: String = "touch in " + main.boss.state if main.boss else "?"
	var me: Rect2 = main.player.hurtbox().grow(14)
	for s in main.shots:
		var q: Vector2 = s.p
		var r := Rect2(q - Vector2(14, 14), Vector2(28, 28))
		match String(s.kind):
			"seal": r = Rect2(q.x - 42, q.y - 84, 84, 84) if s.t < 10.05 else Rect2(0, 0, 1, 1)
			"pen": r = Rect2(q.x - 9, q.y - 60, 18, 60) if s.t < 10.05 else Rect2(0, 0, 1, 1)
			"lane": r = Rect2(q.x - s.w * 0.5, q.y - 170, s.w, 170) if s.t >= s.wait else Rect2(0, 0, 1, 1)
			"twister", "surge": r = Rect2(q.x - 24, q.y - 104, 48, 104)
			"puddle": r = Rect2(q.x - 34, q.y - 12, 68, 14)
		if r.intersects(me): by = s.kind
	for w in main.waves:
		if absf(w.p.x - main.player.m.pos.x) < 60: by = "wave"
	if OS.has_environment("WHY"): print(by, " boss ", main.boss.state, " ", snappedf(main.boss.st, 0.01), " dx ", int(main.boss.pos.x - main.player.m.pos.x), " y ", int(main.boss.pos.y - main.player.m.pos.y), " vx ", int(main.player.m.vel.x), " plan ", main.player.inp_override)
	hits[by] = int(hits.get(by, 0)) + 1

## What can hurt, as [rect, velocity, from second, to second]
func _look() -> Array:
	var out := []
	var b = main.boss
	if b:
		var v: Vector2 = (b.pos - boss_was) * 60.0
		boss_was = b.pos
		if v.length() > 1500: v = Vector2.ZERO
		if not b.state in ["stagger", "sleep", "intro"] and b.rect().size.x > 20:
			out.append([b.rect().grow(-6), v, 0.0, 9.0])
			if b.kind == "monychus" and b.state in ["raise", "smash"]: out.append([Rect2(b.pos.x + (20 if b.face > 0 else -165), b.pos.y - 96, 145, 96), Vector2.ZERO, 0.0, 9.0])
			if b.kind == "inspector" and b.state == "slash": out.append([Rect2(b.pos.x if b.face > 0 else b.pos.x - 122, b.pos.y - 96, 122, 92), Vector2.ZERO, 0.0, 9.0])
			if b.kind == "inspector" and b.state == "scroll": out.append([Rect2(b.pos.x if b.face > 0 else b.pos.x - 1700, b.pos.y - 32, 1700, 32), Vector2.ZERO, maxf(0.0, 0.5 - b.st), 9.0])
			if b.kind == "monychus" and b.state == "paw": out.append([b.rect(), Vector2(b.face * 600.0, 0), 0.3, 9.0])
	for s in main.shots:
		var p: Vector2 = s.p
		match String(s.kind):
			"lane": out.append([Rect2(p.x - s.w * 0.5, p.y - 175, s.w, 175), Vector2.ZERO, s.wait - s.t - 0.05, s.wait - s.t + 0.25])
			"seal": out.append([Rect2(p.x - 46, s.floor - 430, 92, 430), Vector2.ZERO, 0.6 - s.t, 1.1 - s.t])
			"pen": out.append([Rect2(p.x - 13, s.floor - 90, 26, 90), Vector2.ZERO, 0.45 - s.t, 1.0 - s.t])
			"twister": out.append([Rect2(p.x - 24, p.y - 108, 48, 108), s.v, 0.0, 9.0])
			"surge": out.append([Rect2(p.x - 28, p.y - 96, 56, 96), s.v, 0.0, 9.0])
			"puddle": out.append([Rect2(p.x - 36, p.y - 14, 72, 14), Vector2.ZERO, 0.0, 9.0])
			_: out.append([Rect2(p - Vector2(15, 15), Vector2(30, 30)), s.v + Vector2(0, s.g * 0.15), 0.0, 9.0])
	for w in main.waves:
		out.append([Rect2(w.p.x - 18, w.p.y - 38, 36, 38), Vector2(w.d * w.v, 0), 0.0, 9.0])
	for s in main.strokes:
		for i in 25:
			var q: Vector2 = s.a.lerp(s.b, i / 24.0)
			if q.distance_to(main.player.m.pos) < 260: out.append([Rect2(q - Vector2(20, 20), Vector2(40, 40)), Vector2.ZERO, s.wait - s.t - 0.03, s.wait - s.t + 0.13])
	return out

func _decide(threats: Array) -> int:
	var m0: Motion = main.player.m
	var b = main.boss
	var acts := [0, 1, 2, 16 | 32, 1 | 16 | 32, 2 | 16 | 32, 16, 1 | 16, 2 | 16]
	if g.abil & 1: acts.append_array([1 | 64, 2 | 64])
	var best := -1e9
	var pick := 0
	for a: int in acts:
		var m: Motion = m0.copy()
		var score := 0.0
		for f in AHEAD:
			m.step(a if f == 0 else a & ~96, main.grid, g.abil)
			if f % 2 == 1: continue
			var at := (f + LAG) / 60.0
			var me := Rect2(m.pos.x - 14, m.pos.y - 53, 28, 52)
			for h: Array in threats:
				if at >= h[2] and at <= h[3] and Rect2(h[0].position + h[1] * at, h[0].size).intersects(me):
					score -= 60.0 * (1.0 - 0.6 * f / AHEAD)
					break
		if b:
			var want := 46.0 + (b.rect() as Rect2).size.x * 0.5
			score -= absf(absf(b.pos.x - m.pos.x) - want) * 0.06
			if b.pos.y - 60 < m.pos.y - 150 and a & 32: score += 3.0
		score -= 1.0 if a & 32 else 0.0
		score -= 2.0 if a & 64 else 0.0
		var mid: float = main.arena.get_center().x
		score -= absf(m.pos.x - mid) * 0.004
		if score > best: best = score; pick = a
	return pick

func _maybe_hit() -> void:
	var p = main.player
	if p.atk_cd > 0.0 or main.boss == null: return
	var r: Rect2 = main.boss.rect()
	var c: Vector2 = p.m.pos + Vector2(0, -30)
	var side := 1 if r.get_center().x > c.x else -1
	if Rect2(c.x if side > 0 else c.x - 72, c.y - 30, 72, 56).intersects(r):
		p.m.face = side
		p.atk_buf = 0.05
	elif Rect2(c.x - 32, c.y - 76, 64, 72).intersects(r):
		p.inp_override |= 4
		p.atk_buf = 0.05
	elif not p.m.grounded and Rect2(c.x - 32, c.y + 4, 64, 76).intersects(r):
		p.inp_override |= 8
		p.atk_buf = 0.05
