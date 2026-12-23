class_name BoardView
extends Control
## Draws the hall, the followers and the fight, and handles dragging people around.
## It never changes the rules: it asks `run` to move someone and redraws.

signal changed                          # somebody was moved or let go
signal hovered(id: String, star: int, fighter)
signal said(text: String)

const HEX_W := 100.0
const ROW_H := 63.0
const TOP_LEFT := Vector2(475, 142)     # centre of hex (0, 0)
const BENCH_Y := 676.0
const BENCH_W := 86.0
const UNIT_PX := 80.0
const LET_GO_Y := 728.0                 # dragging below this lets someone go

var run: Run
var battle: Battle = null
var foes_shown: Array = []              # preview while organizing
var drag_from = null
var drag_pos := Vector2.ZERO
var hover = null
var selected = null                     # picked up with a click instead of a drag
var clock := 0.0
var fx: Array[Dictionary] = []
var shake := 0.0
var flash := 0.0
var bubbles := {}                       # Fighter -> {"text", "t"}
var _look := {}                         # Fighter -> {"hurt", "lunge", "dir", "cast"}
var _press_pos := Vector2.ZERO
var _floor: Array[Texture2D] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

static func hex_pos(h: Vector2i) -> Vector2:
	return TOP_LEFT + Vector2(h.x * HEX_W + (HEX_W / 2.0 if h.y & 1 else 0.0), h.y * ROW_H)

static func bench_pos(i: int) -> Vector2:
	return Vector2(800 + (i - (Data.BENCH - 1) / 2.0) * BENCH_W, BENCH_Y)

static func corners(c: Vector2, k := 1.0) -> PackedVector2Array:
	var w := HEX_W / 2.0 * k
	var h := ROW_H * 0.6667 * k
	return PackedVector2Array([c + Vector2(0, -h), c + Vector2(w, -h / 2), c + Vector2(w, h / 2),
		c + Vector2(0, h), c + Vector2(-w, h / 2), c + Vector2(-w, -h / 2)])

func spot_at(p: Vector2):
	## The hex (Vector2i) or bench slot (int) under a point, or null.
	for i in Data.BENCH:
		if absf(p.x - bench_pos(i).x) < BENCH_W / 2 and absf(p.y - BENCH_Y) < 42:
			return i
	for y in Hex.ROWS:
		for x in Hex.COLS:
			if Geometry2D.is_point_in_polygon(p, corners(hex_pos(Vector2i(x, y)))):
				return Vector2i(x, y)
	return null

# ---------- mouse ----------

func can_edit() -> bool:
	return run and battle == null and run.phase == "organize"

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		drag_pos = e.position
		_hover(spot_at(e.position))
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and can_edit():
		var spot = spot_at(e.position)
		if e.pressed:
			_press_pos = e.position
			drag_pos = e.position
			if selected != null:
				_drop(selected, spot, e.position)
				selected = null
			elif spot != null and run.at(spot) != null:
				drag_from = spot
		elif drag_from != null:
			if e.position.distance_to(_press_pos) < 8:
				selected = drag_from          # a click: carry it until the next click
			else:
				_drop(drag_from, spot, e.position)
			drag_from = null
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed and can_edit():
		if selected != null or drag_from != null:
			selected = null
			drag_from = null
			return
		var spot = spot_at(e.position)
		if spot != null and run.at(spot) != null:
			_quick_move(spot)
	queue_redraw()

func _quick_move(spot) -> void:
	## Right-click: bench to the first sensible tile, or board back to the bench.
	if spot is Vector2i:
		var free := run.bench.find(null)
		if free >= 0:
			_drop(spot, free, Vector2.ZERO)
		else:
			said.emit("The bench is full.")
		return
	var rows := [4, 5, 6, 7] if Data.UNITS[run.at(spot).id].range <= 1 else [7, 6, 5, 4]
	for y in rows:
		for x in [3, 2, 4, 1, 5, 0, 6]:
			if not run.board.has(Vector2i(x, y)):
				_drop(spot, Vector2i(x, y), Vector2.ZERO)
				return

func _drop(from, to, at: Vector2) -> void:
	if at.y > LET_GO_Y:
		run.let_go(from)
		said.emit("Parted as friends. Their Trust comes back to you.")
		changed.emit()
		return
	if to == null or from == to:
		return
	if run.move(from, to):
		changed.emit()
	elif to is Vector2i and to.y < 4:
		said.emit("That's Zeus's half of the hall.")
	else:
		said.emit("Your committee is full: %d of %d seats. Grow it, or swap with someone." % [run.board.size(), run.size])

func _hover(spot) -> void:
	if spot == hover and battle == null:
		return
	hover = spot
	if battle:
		for f in battle.units:
			if f.alive and fighter_pos(f).distance_to(drag_pos + Vector2(0, 20)) < 40:
				hovered.emit(f.id, f.star, f)
				return
		return
	if spot == null or run == null:
		return
	if run.at(spot) != null if not (spot is Vector2i and spot.y < 4) else false:
		var u: Dictionary = run.at(spot)
		hovered.emit(u.id, u.star, null)
	elif spot is Vector2i:
		for f in foes_shown:
			if f.hex == spot:
				hovered.emit(f.id, 1, null)

# ---------- the fight ----------

func start_fight(b: Battle) -> void:
	battle = b
	fx.clear()
	_look.clear()
	bubbles.clear()
	selected = null
	drag_from = null

func end_fight() -> void:
	battle = null
	fx.clear()
	bubbles.clear()

func fighter_pos(f) -> Vector2:
	var p := hex_pos(f.hex)
	if f.walk > 0.0:
		p = hex_pos(f.from).lerp(p, 1.0 - f.walk)
		p.y -= sin((1.0 - f.walk) * PI) * 10.0
	return p

func state_of(f) -> Dictionary:
	if not _look.has(f):
		_look[f] = {"hurt": 0.0, "lunge": 0.0, "dir": Vector2.ZERO, "cast": 0.0, "gone": 0.0}
	return _look[f]

func add_fx(kind: String, at: Vector2, life: float, more := {}) -> void:
	if fx.size() > 160:
		return
	var d := {"k": kind, "p": at, "t": 0.0, "life": life}
	d.merge(more)
	fx.append(d)

func show_event(ev: Dictionary, sfx: Sfx) -> void:
	var up := Vector2(0, -44)
	match ev.e:
		"attack":
			var a := fighter_pos(ev.who)
			var b := fighter_pos(ev.at)
			var s := state_of(ev.who)
			s.lunge = 1.0
			s.dir = (b - a).normalized()
			if ev.who.id == "zeus":
				add_fx("zap", a + Vector2(40, -90), 0.2, {"to": b + Vector2(0, -25), "c": Look.GOLD})
				sfx.play("shot", -8.0, 1.4)
			elif ev.ranged:
				add_fx("shot", a + Vector2(0, -28), 0.16, {"to": b + Vector2(0, -28), "c": tint(ev.who)})
				sfx.play("shot", -12.0)
			else:
				sfx.play("hit", -11.0)
		"hurt":
			state_of(ev.who).hurt = 1.0
			if ev.n >= 8.0:
				add_fx("text", fighter_pos(ev.who) + up + Vector2(randf_range(-16, 16), 0), 0.8,
					{"text": str(roundi(ev.n)), "c": Look.BLUE if ev.magic else Look.CREAM, "size": 24 if ev.magic else 17})
		"heal":
			add_fx("text", fighter_pos(ev.who) + up, 0.9, {"text": "+%d" % roundi(ev.n), "c": Look.GREEN, "size": 22})
			sfx.play("heal", -10.0)
		"shield":
			add_fx("ring", fighter_pos(ev.who) + Vector2(0, -24), 0.5, {"c": Look.CREAM, "r": 44.0})
			sfx.play("shield", -13.0)
		"stun":
			sfx.play("stun", -14.0)
		"dive":
			add_fx("ring", fighter_pos(ev.who), 0.5, {"c": Look.GOLD, "r": 50.0})
		"revive":
			add_fx("ring", fighter_pos(ev.who), 0.9, {"c": Look.GREEN, "r": 70.0})
			add_fx("text", fighter_pos(ev.who) + up, 1.4, {"text": "Clocked back in", "c": Look.GREEN, "size": 20})
			sfx.play("revive", -6.0)
		"out":
			add_fx("gone", fighter_pos(ev.who), 0.9, {"id": ev.who.id, "side": ev.who.side, "c": Color.WHITE})
			sfx.play("out", -9.0)
		"cast":
			_show_cast(ev, sfx)
		"mark":
			sfx.play("mark", -6.0)
		"bolt":
			for h in ev.at:
				add_fx("bolt", hex_pos(h), 0.45)
			shake = 9.0
			flash = 0.5
			sfx.play("thunder", -3.0)
		"chant":
			for f in battle.units:
				if f.alive and f.side == 0:
					add_fx("ring", fighter_pos(f), 0.3, {"c": Look.GOLD, "r": 34.0})
			sfx.play("chant", -8.0, 1.0 + mini(ev.n, 8) * 0.04)
		"chant_miss":
			sfx.play("chant_miss", -10.0)

func _show_cast(ev: Dictionary, sfx: Sfx) -> void:
	var f = ev.who
	var a := fighter_pos(f) + Vector2(0, -26)
	state_of(f).cast = 1.0
	add_fx("text", fighter_pos(f) + Vector2(0, -74), 1.1, {"text": Data.info(f.id).ability, "c": Look.GOLD if f.side == 0 else Look.CLAY, "size": 17})
	sfx.play("cast", -11.0)
	var last := a
	for u in ev.hit:
		var b := fighter_pos(u) + Vector2(0, -26)
		match f.id:
			"salmoneus": add_fx("zap", a, 0.3, {"to": b, "c": Look.BLUE})
			"echo":
				add_fx("wave", last, 0.35, {"to": b, "c": Color("cdbde8")})
				last = b
			"melia", "ida": add_fx("shot", a, 0.25, {"to": b, "c": Look.GREEN if f.id == "melia" else Look.GOLD})
			"ampelos": add_fx("vines", b, 1.5)
			"bia": add_fx("chain", a, 0.9, {"to": b})
			_: add_fx("ring", b, 0.4, {"c": tint(f), "r": 40.0})
	match f.id:
		"marsyas", "gale":
			add_fx("burst", fighter_pos(ev.at) + Vector2(0, -10), 0.5, {"c": tint(f), "r": 125.0})
		"arges", "kratos", "automaton":
			add_fx("burst", fighter_pos(f), 0.45, {"c": tint(f), "r": 130.0})
			shake = maxf(shake, 5.0)
		"brontes":
			add_fx("burst", fighter_pos(f), 0.8, {"c": Look.GOLD, "r": 700.0})
			shake = maxf(shake, 5.0)
			sfx.play("stomp", -2.0)
		"sisyphus":
			var dir := (fighter_pos(ev.at) - fighter_pos(f)).normalized()
			add_fx("boulder", fighter_pos(f), 0.9, {"to": fighter_pos(f) + dir * 620.0})
		"steropes":
			shake = maxf(shake, 4.0)

func tint(f) -> Color:
	if f.side == 1:
		return Look.CLAY
	return {"satyr": Color("d98a6a"), "nymph": Color("a4d07a"), "cyclops": Color("e6bf55"), "shade": Color("8fc4d4")}[Data.UNITS[f.id].kin]

func say(f, text: String, secs := 3.0) -> void:
	bubbles[f] = {"text": text, "t": secs}

func _process(delta: float) -> void:
	clock += delta
	shake = move_toward(shake, 0.0, delta * 30.0)
	flash = move_toward(flash, 0.0, delta * 2.5)
	for s in _look.values():
		s.hurt = move_toward(s.hurt, 0.0, delta * 5.0)
		s.lunge = move_toward(s.lunge, 0.0, delta * 6.0)
		s.cast = move_toward(s.cast, 0.0, delta * 2.5)
	for i in range(fx.size() - 1, -1, -1):
		fx[i].t += delta
		if fx[i].t >= fx[i].life:
			fx.remove_at(i)
	for f in bubbles.keys():
		bubbles[f].t -= delta
		if bubbles[f].t <= 0.0:
			bubbles.erase(f)
	if visible:
		queue_redraw()

# ---------- drawing ----------

func _draw() -> void:
	if run == null:
		return
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0.1 else Vector2.ZERO
	draw_set_transform(off)
	_draw_hall()
	_draw_hexes()
	if battle:
		_draw_battle()
	else:
		_draw_setup()
	for d in fx:
		_draw_fx(d)
	for f in bubbles:
		if f.alive:
			_draw_bubble(fighter_pos(f) + Vector2(60 if f.id == "zeus" else 0, -150 if f.id == "zeus" else -84), bubbles[f].text)
	if flash > 0.0:
		draw_rect(Rect2(0, 0, 1600, 900), Color(0.85, 0.92, 1.0, flash * 0.45))
	draw_set_transform(Vector2.ZERO)

func _draw_hall() -> void:
	# marble floor from Temple Keeper's own tiles, darker outside the lit middle
	var strike := battle != null and battle.zeus != null or run.striking
	draw_rect(Rect2(0, 0, 1600, 900), Look.INK)
	var tile := Look.tex("tiles/gate_marble")
	for y in range(9):
		for x in range(14):
			draw_texture_rect(tile, Rect2(352 + x * 64, 104 + y * 64, 64, 64), false,
				Color(0.62, 0.58, 0.54) if y < 9 else Color(0.3, 0.3, 0.3))
	var emblem := Look.tex("tiles/zeus_floor")
	for h in [Vector2(3, 2), Vector2(7, 2), Vector2(11, 2)]:
		draw_texture_rect(emblem, Rect2(352 + (h.x - 1) * 64 + 32, 104 + h.y * 64, 64, 64), false, Color(0.62, 0.58, 0.54, 0.9))
	for x in range(14):
		var wall := Look.tex("tiles/zeus_wall_side" + ["", "_2", "_3", "_2", "_4", "", "_2"][x % 7])
		draw_texture_rect(wall, Rect2(352 + x * 64, 56, 64, 64), false, Color(0.85, 0.82, 0.8))
	draw_rect(Rect2(352, 120, 896, 5), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(352, 125, 896, 7), Color(0, 0, 0, 0.18))
	if strike:
		draw_texture_rect(Look.tex("tiles/zeus_throne"), Rect2(710, 62, 180, 130), false)
	# the followers' end of the hall is warmer
	for i in 6:
		draw_rect(Rect2(352, 374 + i * 44, 896, 44), Color(0.85, 0.42, 0.2, 0.012 * (i + 1)))

func _draw_hexes() -> void:
	var carrying = drag_from if drag_from != null else selected
	for y in Hex.ROWS:
		for x in Hex.COLS:
			var h := Vector2i(x, y)
			var pts := corners(hex_pos(h), 0.95)
			var mine := y >= 4
			var fill := Color(0.10, 0.07, 0.06, 0.30) if mine else Color(0.10, 0.10, 0.16, 0.36)
			if carrying != null and mine:
				fill = Color(0.85, 0.50, 0.25, 0.28)
				if hover is Vector2i and hover == h:
					fill = Color(0.95, 0.70, 0.35, 0.55)
			draw_colored_polygon(pts, fill)
			pts.append(pts[0])
			draw_polyline(pts, Color(Look.CLAY if mine else Look.BLUE, 0.35 if battle == null else 0.18), 1.5, true)
	if battle and not battle.marks.is_empty():
		var beat := battle.t * Data.BPM / 60.0
		var pulse := 1.0 - fposmod(beat, 1.0)
		var near := clampf(1.0 - (battle.strike_beat - beat) / 4.0, 0.0, 1.0)
		for h in battle.marks:
			draw_colored_polygon(corners(hex_pos(h), 0.95), Color(1.0, 0.85, 0.3, 0.18 + 0.3 * pulse))
			var ring := corners(hex_pos(h), 1.9 - 0.95 * near)
			ring.append(ring[0])
			draw_polyline(ring, Color(1.0, 0.9, 0.45, 0.9), 3.0, true)

func _draw_setup() -> void:
	for i in Data.BENCH:
		var r := Rect2(bench_pos(i) - Vector2(BENCH_W / 2 - 3, 38), Vector2(BENCH_W - 6, 76))
		var lit: bool = (drag_from != null or selected != null) and hover is int and hover == i
		draw_rect(r, Color("3a2a21") if lit else Look.INK2)
		draw_rect(r, Look.CLAY_DIM, false, 1.5)
	var order := foes_shown.duplicate()
	order.sort_custom(func(a, b): return a.hex.y < b.hex.y)
	for f in order:
		draw_unit(f.id, 1, hex_pos(f.hex), 1.0, 1)
	var carrying = drag_from if drag_from != null else selected
	var spots := run.board.keys()
	spots.sort_custom(func(a, b): return a.y < b.y)
	for h in spots:
		if h is Vector2i and h != carrying:
			draw_unit(run.board[h].id, run.board[h].star, hex_pos(h))
		elif carrying == null:
			draw_unit(run.board[h].id, run.board[h].star, hex_pos(h))
	for i in Data.BENCH:
		if run.bench[i] and not (carrying is int and carrying == i):
			draw_unit(run.bench[i].id, run.bench[i].star, bench_pos(i) + Vector2(0, 26), 0.85)
	if carrying != null and run.at(carrying) != null:
		var u: Dictionary = run.at(carrying)
		draw_unit(u.id, u.star, drag_pos + Vector2(0, 26), 1.1)

func draw_unit(id: String, star: int, at: Vector2, k := 1.0, side := 0, mod := Color.WHITE) -> void:
	## at = where the feet stand (roughly the middle of the tile).
	var px := UNIT_PX * k * (1.0 + 0.10 * (star - 1))
	if id == "zeus":
		px = 190.0
	elif id == "kratos" or id == "automaton":
		px *= 1.18
	var bob := sin(clock * 3.0 + at.x * 0.05) * 1.5
	var feet := at + Vector2(0, 14)
	draw_set_transform(feet, 0.0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, px * 0.32, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	var tx := Look.tex("units/" + id)
	if tx:
		var r := Rect2(feet + Vector2(-px / 2, -px + 4 + bob), Vector2(px, px))
		if side == 1 and id != "zeus":
			r.size.x = -r.size.x        # the god's side faces the other way
		draw_texture_rect(tx, r, false, mod)
	if star > 1:
		_stars(at + Vector2(0, 24), star)

func _stars(at: Vector2, star: int) -> void:
	for i in star:
		var c := at + Vector2((i - (star - 1) / 2.0) * 15.0, 0)
		var pts := PackedVector2Array()
		for k in 10:
			pts.append(c + Vector2.from_angle(-PI / 2 + k * PI / 5) * (8.0 if k % 2 == 0 else 3.6))
		draw_colored_polygon(pts, Look.GOLD if star == 3 else Color("dfe5ec"))
		pts.append(pts[0])
		draw_polyline(pts, Look.INK, 1.5)

func _draw_battle() -> void:
	var order := battle.units.filter(func(f): return f.alive)
	order.sort_custom(func(a, b): return fighter_pos(a).y < fighter_pos(b).y)
	for f in order:
		var s := state_of(f)
		var p := fighter_pos(f)
		if s.lunge > 0.0 and f.reach == 1:
			p += s.dir * sin(s.lunge * PI) * 16.0
		if f.stun > 0.0:
			p.x += sin(clock * 40.0) * 1.5
		var mod := Color.WHITE.lerp(Color(1.0, 0.45, 0.4), s.hurt * 0.7)
		if f.poison_t > 0.0:
			mod = mod.lerp(Color(0.6, 0.9, 0.4), 0.35)
		if f.slow > 0.0:
			mod = mod.lerp(Color(0.6, 0.8, 1.0), 0.4)
		if f.might > 0.0 or f.haste > 0.0:
			draw_set_transform(p + Vector2(0, 14), 0.0, Vector2(1, 0.42))
			draw_arc(Vector2.ZERO, 40.0 + sin(clock * 8.0) * 3.0, 0, TAU, 24, Color(Look.GOLD, 0.8), 3.0)
			draw_set_transform(Vector2.ZERO)
		draw_unit(f.id, f.star, p, 1.0 + 0.12 * sin(s.cast * PI), f.side, mod)
		if f.id != "zeus":
			_bars(f, p + Vector2(0, -70 - 5 * (f.star - 1)))
		if f.stun > 0.0:
			for k in 3:
				var a: float = clock * 5.0 + k * TAU / 3
				draw_circle(p + Vector2(cos(a) * 20.0, -66 + sin(a) * 6.0), 3.5, Look.GOLD)

func _bars(f, at: Vector2) -> void:
	var w := 58.0
	var r := Rect2(at - Vector2(w / 2, 0), Vector2(w, 7))
	draw_rect(r.grow(1.5), Look.INK)
	var full: float = maxf(f.max_hp, f.hp + f.shield)
	draw_rect(Rect2(r.position, Vector2(w * f.hp / full, 7)), Look.GREEN if f.side == 0 else Color("d6533f"))
	draw_rect(Rect2(r.position + Vector2(w * f.hp / full, 0), Vector2(w * f.shield / full, 7)), Look.CREAM)
	draw_rect(Rect2(r.position + Vector2(0, 8), Vector2(w, 3)), Look.INK)
	draw_rect(Rect2(r.position + Vector2(0, 8), Vector2(w * f.energy / f.max_energy, 3)), Look.BLUE)

func _draw_fx(d: Dictionary) -> void:
	var k: float = d.t / d.life
	var p: Vector2 = d.p
	match d.k:
		"text":
			var at := p + Vector2(0, -34.0 * k)
			var c := Color(d.c, 1.0 - k * k)
			var w := Look.bold.get_string_size(d.text, HORIZONTAL_ALIGNMENT_LEFT, -1, d.size).x
			draw_string_outline(Look.bold, at - Vector2(w / 2, 0), d.text, HORIZONTAL_ALIGNMENT_LEFT, -1, d.size, 6, Color(Look.INK, c.a))
			draw_string(Look.bold, at - Vector2(w / 2, 0), d.text, HORIZONTAL_ALIGNMENT_LEFT, -1, d.size, c)
		"ring":
			draw_set_transform(p, 0.0, Vector2(1, 0.6))
			draw_arc(Vector2.ZERO, d.r * (0.5 + 0.5 * k), 0, TAU, 28, Color(d.c, 1.0 - k), 4.0)
			draw_set_transform(Vector2.ZERO)
		"burst":
			draw_set_transform(p, 0.0, Vector2(1, 0.65))
			draw_circle(Vector2.ZERO, d.r * sqrt(k), Color(d.c, 0.3 * (1.0 - k)))
			draw_arc(Vector2.ZERO, d.r * sqrt(k), 0, TAU, 40, Color(d.c, 1.0 - k), 5.0)
			draw_set_transform(Vector2.ZERO)
		"shot":
			var at := p.lerp(d.to, k)
			draw_circle(at, 7.0, Look.INK)
			draw_circle(at, 5.0, d.c)
		"wave":
			var at := p.lerp(d.to, k)
			for i in 3:
				draw_arc(at, 8.0 + i * 8.0, (d.to - p).angle() - 0.8, (d.to - p).angle() + 0.8, 10, Color(d.c, 1.0 - k * 0.5), 3.0)
		"zap":
			_zap(p, d.to, Color(d.c, 1.0 - k))
		"bolt":
			_zap(p + Vector2(randf_range(-20, 20), -430), p, Color(1, 0.95, 0.6, 1.0 - k), 7.0)
			draw_set_transform(p, 0.0, Vector2(1, 0.6))
			draw_circle(Vector2.ZERO, 60.0 * k, Color(1, 0.9, 0.5, 0.6 * (1.0 - k)))
			draw_set_transform(Vector2.ZERO)
		"vines":
			for i in 5:
				var a := i * TAU / 5.0
				draw_arc(p + Vector2(cos(a) * 18, 14 + sin(a) * 10), 13.0, a, a + 4.0, 10, Color(0.35, 0.6, 0.3, 1.0 - k * k), 4.0)
		"chain":
			for i in 12:
				draw_arc(p.lerp(d.to, i / 11.0), 6.0, 0, TAU, 8, Color(0.62, 0.65, 0.7, 1.0 - k * k), 3.0)
		"boulder":
			var at := p.lerp(d.to, k) + Vector2(0, -20)
			draw_circle(at, 30.0, Look.INK)
			draw_circle(at, 27.0, Color("8d877a"))
			for i in 3:
				var a := d.t * 9.0 + i * TAU / 3
				draw_circle(at + Vector2.from_angle(a) * 14.0, 4.0, Color("6c665b"))
		"gone":
			draw_unit(d.id, 1, p + Vector2(0, -24.0 * k), 1.0 - 0.25 * k, d.side, Color(1, 1, 1, 1.0 - k))

func _zap(a: Vector2, b: Vector2, c: Color, width := 4.0) -> void:
	var pts := PackedVector2Array([a])
	var side := (b - a).normalized().orthogonal()
	for i in range(1, 7):
		pts.append(a.lerp(b, i / 7.0) + side * randf_range(-14, 14))
	pts.append(b)
	draw_polyline(pts, Color(Look.INK, c.a * 0.6), width + 5.0)
	draw_polyline(pts, c, width)

func _draw_bubble(at: Vector2, text: String) -> void:
	var size_ := Look.bold.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, 300, 19)
	var r := Rect2(at - Vector2(size_.x / 2 + 14, size_.y + 10), size_ + Vector2(28, 20))
	r.position.x = clampf(r.position.x, 360, 1240 - r.size.x)
	r.position.y = maxf(r.position.y, 64)
	draw_rect(r.grow(2), Look.INK)
	draw_rect(r, Look.CREAM)
	draw_multiline_string(Look.bold, r.position + Vector2(14, 10 + Look.bold.get_ascent(19)), text, HORIZONTAL_ALIGNMENT_LEFT, 300, 19, -1, Look.INK)
