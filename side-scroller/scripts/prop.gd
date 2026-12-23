class_name Prop
extends Node2D
## Things in a room that aren't foes: benches, people, tablets, pick-ups.

const LINE := Color("0c0712")
var main: Node
var kind := ""
var arg := ""
var uid := ""
var pos := Vector2.ZERO
var t := 0.0
var gone := false
var face := -1.0
var glow: Node2D
var mirror: Node2D          # someone seen in the water
var said := false
var hits := 3
var beat := 0.0              # how hard a drum was just struck


func setup(k: String, a: String, p: Vector2, id: String) -> void:
	kind = k
	arg = a
	pos = p
	uid = id
	position = p
	t = Ink.h(int(p.x), int(p.y)) * 9.0
	glow = Node2D.new()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = m
	glow.draw.connect(_draw_glow)
	add_child(glow)
	if arg == "apollo" and k == "person":
		mirror = Node2D.new()
		mirror.draw.connect(func() -> void: Figure.stand(mirror, "apollo", t, face, main.ui.speaker == "apollo"))
		add_child(mirror)
	z_index = 1 if kind in ["person", "bench"] else 2
	if kind == "arch": z_index = 0


## What pressing up here does, or "" for nothing.
func prompt() -> String:
	match kind:
		"bench": return "Rest"
		"person": return "Talk"
		"tablet": return "Read"
		"power", "charm", "petal", "notch", "fragment": return "Take"
	return ""


func reach() -> float:
	return 62.0 if kind == "person" else 46.0


func can_use(p: Vector2) -> bool:
	return prompt() != "" and absf(p.x - pos.x) < reach() and absf(p.y - pos.y) < 52.0


func hit_rect() -> Rect2:
	if kind == "drum":
		return Rect2(pos.x - 30, pos.y - 52, 60, 52)
	if kind == "urn":
		return Rect2(pos.x - 18, pos.y - 42, 36, 42)
	return Rect2()


func hit(dir: Vector2) -> bool:
	if kind == "drum":
		beat = 1.0
		main.on_drum = dir == Vector2.DOWN
		Sfx.play("drum", 1.0, 1.0 if dir == Vector2.DOWN else 1.3)
		main.fx.ring(pos + Vector2(0, -52), 70, Color("ffd23f"))
		return true
	if kind != "urn" or gone:
		return false
	hits -= 1
	Sfx.play("clink", 0.7, 0.8)
	main.fx.burst(pos + Vector2(0, -24), 6, 240, Color("d8963c"), 0, 4, 0.4)
	main.drop_obols(pos + Vector2(0, -26), 4)
	if hits <= 0:
		gone = true
		G.set_flag(uid)
		Sfx.play("shatter")
		main.fx.burst(pos + Vector2(0, -20), 16, 320 + absf(dir.x) * 40, Color("a8603a"), 0, 6, 0.6)
	return true


func tick(dt: float) -> void:
	t += dt
	beat = maxf(0.0, beat - dt * 4.0)
	if kind == "person":
		face = 1.0 if main.player.m.pos.x > pos.x else -1.0
	if kind == "arch" and not said and main.playing and absf(main.player.m.pos.x - pos.x) < 40 and absf(main.player.m.pos.y - pos.y) < 90:
		said = true
		main.ui.say_small(Story.GATES[int(arg) - 1])
		Sfx.play("gate", 0.35, 0.8 - 0.05 * int(arg))
	if kind == "bloom" and main.player.m.pos.distance_to(pos) < 60.0:
		gone = true
		G.obols += G.lost_obols
		G.lost_obols = 0
		G.lost_room = ""
		main.ui.say_small("You gathered what you dropped")
		main.fx.burst(pos + Vector2(0, -30), 22, 260, Color("c9a4ff"), 1, 6, 0.9, -40)
		Sfx.play("heal")
	queue_redraw()
	glow.queue_redraw()


## A picture from the art folder, if there is one for this thing.
func _from_file() -> bool:
	if kind == "person":
		if arg in ["orpheus", "coyote"]:
			return Art.person(self, arg, t, face, main.ui.speaker == arg)
		return false      # everyone else comes through Figure.stand
	var tex: Texture2D = null
	if kind == "power": tex = Art.get_tex("props/power_" + arg)
	elif kind == "charm": return Art.icon(self, "keepsakes/" + arg, Vector2(0, -30 + sin(t * 2) * 4), 48.0)
	else: tex = Art.get_tex("props/" + kind)
	if tex == null:
		return false
	var bob := sin(t * 2) * 4 if kind in ["petal", "notch", "fragment"] else 0.0
	Art.put(self, tex, Art.PROPS.get(kind, Vector2(128, 128)), Vector2(0, bob))
	return true


func _draw() -> void:
	if _from_file():
		return
	match kind:
		"bench": _bench()
		"fragment": _fragment()
		"person" when arg == "orpheus": _orpheus()
		"person" when arg == "coyote": _coyote()
		"drum": _drum(Vector2.ZERO, beat)
		"person" when arg == "apollo": _apollo()
		"person" when arg == "narcissus":
			Figure.stand(self, arg, t, 1.0, main.ui.speaker == arg)
			_ripples(Vector2(48, 2), 46)
		"person": Figure.stand(self, arg, t, face, main.ui.speaker == arg)
		"tablet": _tablet()
		"power": _power()
		"charm": _charm()
		"petal": _petal(Vector2(0, -34 + sin(t * 2) * 4), 1.0)
		"notch": _knot()
		"urn": _urn()
		"arch": _arch()
		"bloom": _bloom()
		"pile": _pile()


## One of the seven gates: lapis brick, a dark way through, rows of rosettes.
func _arch() -> void:
	var blue := Color("22407e")
	Ink.blob(self, PackedVector2Array([Vector2(-92, 0), Vector2(-92, -176), Vector2(92, -176), Vector2(92, 0), Vector2(46, 0), Vector2(46, -92), Vector2(32, -122), Vector2(0, -136), Vector2(-32, -122), Vector2(-46, -92), Vector2(-46, 0)]), blue, LINE, 2.6)
	for y in 11:
		for k: int in [-1, 1]:
			draw_line(Vector2(k * 48, -8 - y * 15), Vector2(k * 91, -8 - y * 15), blue.darkened(0.3), 1.2)
	draw_polyline(PackedVector2Array([Vector2(-46, 0), Vector2(-46, -92), Vector2(-32, -122), Vector2(0, -136), Vector2(32, -122), Vector2(46, -92), Vector2(46, 0)]), Color("e0b050"), 4.0, true)
	for k in 9:
		var p := Vector2(-80 + k * 20, -162)
		for q in 6: draw_circle(p + Vector2.from_angle(TAU * q / 6) * 4.4, 2.6, Color("f4ead0"), true, -1.0, true)
		draw_circle(p, 2.4, Color("e0b050"), true, -1.0, true)
	for k: int in [-1, 1]:      # as many wedges as gates so far
		for q in int(arg):
			var w := Vector2(k * 69 - 4, -140 + q * 18)
			draw_colored_polygon(PackedVector2Array([w, w + Vector2(11, 3), w + Vector2(3, 12)]), Color("e0b050"))


func _bench() -> void:
	# A stone garden seat with a hyacinth growing through it
	var c := Color("39405f")
	for k: int in [-1, 1]:
		Ink.blob(self, PackedVector2Array([Vector2(k * 30 - 7, 0), Vector2(k * 28 - 5, -18), Vector2(k * 28 + 5, -18), Vector2(k * 30 + 7, 0)]), c.darkened(0.2), LINE, 2.0)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-46, -20), Vector2(46, -20), Vector2(43, -28), Vector2(-43, -28)]), 1), c, LINE, 2.2)
	draw_line(Vector2(-42, -28), Vector2(42, -28), Color("aab8e6"), 2.0, true)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-42, -28), Vector2(-46, -58), Vector2(-30, -66), Vector2(-26, -52), Vector2(26, -52), Vector2(30, -66), Vector2(46, -58), Vector2(42, -28), Vector2(36, -28), Vector2(34, -44), Vector2(-34, -44), Vector2(-36, -28)]), 1), c.darkened(0.1), LINE, 2.0)
	_hyacinth(Vector2(-54, 0), 38)
	_hyacinth(Vector2(56, 0), 28)


func _hyacinth(p: Vector2, tall: float) -> void:
	draw_line(p, p + Vector2(0, -tall), Color("4e8a62"), 3.0, true)
	for k: int in [-1, 1]:
		Ink.blob(self, PackedVector2Array([p, p + Vector2(k * 12, -tall * 0.55), p + Vector2(k * 4, 0)]), Color("3d6f50"))
	for i in 12:
		var f := i / 11.0
		var q := p + Vector2((5.5 - 3 * f) * (1 if i % 2 else -1), -tall * (0.5 + 0.62 * f))
		draw_circle(q, 4.4 - 1.4 * f, Color("7a5cff").lerp(Color("c69bff"), Ink.h(i, 3)), true, -1.0, true)


func _tablet() -> void:
	var c := Color("454c6e")
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-20, 0), Vector2(-19, -58), Vector2(-8, -68), Vector2(10, -67), Vector2(20, -56), Vector2(21, 0)]), 1), c, LINE, 2.4)
	for k in 5:
		var w := 9.0 + 5.0 * Ink.h(k, int(pos.x))
		draw_line(Vector2(-w, -54 + k * 9), Vector2(w, -54 + k * 9), Color("c9d4ff", 0.55 + 0.3 * sin(t * 2 + k)), 2.0, true)


func _power() -> void:
	var y := -58 + sin(t * 1.6) * 5
	# Plinth
	Ink.blob(self, PackedVector2Array([Vector2(-26, 0), Vector2(-20, -10), Vector2(-15, -26), Vector2(-22, -32), Vector2(22, -32), Vector2(15, -26), Vector2(20, -10), Vector2(26, 0)]), Color("3a415f"), LINE, 2.2)
	match arg:
		"dash":
			for q in 5:
				var a := -1.2 + 0.16 * q
				Ink.blob(self, Ink.oval(Vector2(0, y) + Vector2.from_angle(a) * 5 * q, 24 - 2 * q, 5, a, 16), Color("dff1fb").darkened(0.06 * q), LINE)
		"throw":
			Figure.discus(self, Vector2(0, y), 17, t, 1.0)
		"climb":
			for q in 5:
				var a := TAU * q / 5 - PI / 2
				Ink.blob(self, Ink.oval(Vector2(0, y) + Vector2.from_angle(a) * 10, 11, 9, a, 14), Color("6fa8ff"), LINE, 1.4)
			draw_circle(Vector2(0, y), 6, Color("fff6d0"), true, -1.0, true)
		_:
			draw_circle(Vector2(0, y), 14, Color("ffd98a"), true, -1.0, true)


func _charm() -> void:
	var y := -30 + sin(t * 2) * 4
	charm_icon(self, arg, Vector2(0, y), 15, t)


## The keepsake's picture; the satchel screen draws it too.
static func charm_icon(ci: CanvasItem, id: String, p: Vector2, r: float, tt := 0.0) -> void:
	if Art.icon(ci, "keepsakes/" + id, p, r * 3.2):
		return
	ci.draw_circle(p, r + 3, LINE, true, -1.0, true)
	ci.draw_circle(p, r + 1, Color("2c2350"), true, -1.0, true)
	ci.draw_arc(p, r + 1, 0, TAU, 32, Color("ffcf6b"), 1.6, true)
	var s := r / 15.0
	match id:
		"reed":
			for k: int in [-1, 0, 1]:
				ci.draw_line(p + Vector2(k * 4, 11) * s, p + Vector2(k * 6 + 2, -8 - 3 * absi(k)) * s, Color("8fcf7a"), 2.4 * s, true)
				Ink.blob(ci, Ink.oval(p + Vector2(k * 6 + 2, -7 - 3 * absi(k)) * s, 2.4 * s, 4.6 * s, 0.0, 10), Color("b98a55"))
		"plectrum":
			Ink.blob(ci, Ink.smooth(PackedVector2Array([p + Vector2(0, 11) * s, p + Vector2(-8, -3) * s, p + Vector2(-5, -9) * s, p + Vector2(5, -9) * s, p + Vector2(8, -3) * s]), 2), Color("e07a9a"), LINE)
			ci.draw_arc(p + Vector2(0, -2) * s, 3.4 * s, 0, TAU, 14, Color("fff0d0"), 1.6 * s, true)
		"stars":
			var pts: Array[Vector2] = [Vector2(-9, -5), Vector2(-4, -7), Vector2(0, -4), Vector2(3, 0), Vector2(2, 6), Vector2(9, 7), Vector2(10, 0)]
			for k in 6: ci.draw_line(p + pts[k] * s, p + pts[k + 1] * s, Color("8f9fd8"), 1.0 * s, true)
			for q in pts: ci.draw_circle(p + q * s, 1.9 * s, Color("fff6c8"), true, -1.0, true)
		"plant":
			ci.draw_line(p + Vector2(0, 11) * s, p + Vector2(0, -6) * s, Color("4f9a6a"), 2.4 * s, true)
			for k in 5:
				var a := -PI * 0.5 + (k - 2) * 0.62
				Ink.blob(ci, Ink.oval(p + Vector2(0, -2) * s + Vector2.from_angle(a) * 6 * s, 6 * s, 2.2 * s, a, 10), Color("7fd8a0") if k % 2 else Color("b8f0c0"), LINE, 1.0)
			ci.draw_circle(p + Vector2(0, -3) * s, 2.6 * s, Color("ff6a7a"), true, -1.0, true)
		"skin":
			Ink.blob(ci, Ink.smooth(PackedVector2Array([p + Vector2(-9, 4) * s, p + Vector2(-5, -5) * s, p + Vector2(4, -6) * s, p + Vector2(9, 3) * s, p + Vector2(4, 10) * s, p + Vector2(-5, 10) * s]), 2), Color("b5793f"), LINE)
			ci.draw_line(p + Vector2(4, -6) * s, p + Vector2(8, -11) * s, Color("e8c890"), 3.4 * s, true)
			Ink.blob(ci, Ink.oval(p + Vector2(0, 4) * s, 2.6 * s, 3.6 * s, 0.0, 10), Color("6fd0e8"))
		"fruit":
			Ink.blob(ci, Ink.oval(p + Vector2(0, 2) * s, 8.5 * s, 9 * s, 0.0, 20), Color("e2563f"), LINE)
			Ink.blob(ci, Ink.oval(p + Vector2(4, -8) * s, 5 * s, 2.4 * s, -0.5, 10), Color("8fcf7a"))
		"myrtle":
			ci.draw_line(p + Vector2(-6, 10) * s, p + Vector2(6, -10) * s, Color("5f8f5a"), 2.0 * s, true)
			for k in 6:
				var q := p + Vector2(-6, 10).lerp(Vector2(6, -10), k / 5.0) * s
				Ink.blob(ci, Ink.oval(q + Vector2(5 if k % 2 else -5, 0) * s, 5 * s, 2.3 * s, 0.4 if k % 2 else -0.4, 10), Color("8fd08a"))
			ci.draw_circle(p + Vector2(4, -6) * s, 2.6 * s, Color.WHITE, true, -1.0, true)
		"shell":
			for k in 5:
				var a := -PI * (0.14 + 0.18 * k)
				Ink.blob(ci, Ink.oval(p + Vector2(0, 7) * s + Vector2.from_angle(a) * 8 * s, 9 * s, 3 * s, a, 12), Color("ffd2c2").darkened(0.08 * (k % 2)), LINE, 1.0)
		"bow":
			ci.draw_arc(p + Vector2(-5, 0) * s, 11 * s, -PI * 0.42, PI * 0.42, 18, Color("c98a4a"), 3.0 * s, true)
			ci.draw_line(p + Vector2(-2.3, -10.6) * s, p + Vector2(-2.3, 10.6) * s, Color("f4ecd8"), 1.2 * s, true)
			ci.draw_line(p + Vector2(-9, 0) * s, p + Vector2(10, 0) * s, Color("f4ecd8"), 1.6 * s, true)
		"javelin":
			ci.draw_line(p + Vector2(-9, 9) * s, p + Vector2(6, -6) * s, Color("9a6b46"), 2.6 * s, true)
			Ink.blob(ci, PackedVector2Array([p + Vector2(3, -7) * s, p + Vector2(11, -11) * s, p + Vector2(7, -3) * s]), Color("e8eef4"), LINE, 1.0)
		"root":
			ci.draw_line(p + Vector2(0, -10) * s, p + Vector2(0, 5) * s, Color("c98a4a"), 5.0 * s, true)
			for k: int in [-1, 0, 1]:
				ci.draw_line(p + Vector2(0, 3) * s, p + Vector2(k * 8, 11 - absi(k) * 2) * s, Color("c98a4a"), 2.4 * s, true)
		"violet":
			for k in 5:
				var q := p + Vector2.from_angle(PI * 0.1 + k * PI * 0.2 + PI) * 8 * s + Vector2(0, 4) * s
				for j in 4:
					ci.draw_circle(q + Vector2.from_angle(TAU * j / 4 + k) * 2.4 * s, 2.4 * s, Color("b98cff"), true, -1.0, true)
				ci.draw_circle(q, 1.4 * s, Color("ffe08a"), true, -1.0, true)
		"peach":
			Ink.blob(ci, Ink.smooth(PackedVector2Array([p + Vector2(0, -7) * s, p + Vector2(9, -5) * s, p + Vector2(9, 5) * s, p + Vector2(0, 11) * s, p + Vector2(-9, 5) * s, p + Vector2(-9, -5) * s]), 2), Color("ffae9a"), LINE)
			ci.draw_circle(p + Vector2(8, -2) * s, 4.4 * s, Color("2c2350"), true, -1.0, true)
			Ink.blob(ci, Ink.oval(p + Vector2(-3, -9) * s, 5 * s, 2.2 * s, 0.5, 10), Color("8fcf7a"))
		"sleeve":
			Ink.blob(ci, PackedVector2Array([p + Vector2(-10, -8) * s, p + Vector2(5, -8) * s, p + Vector2(10, 9) * s, p + Vector2(4, 6) * s, p + Vector2(0, 10) * s, p + Vector2(-5, 6) * s, p + Vector2(-10, 9) * s]), Color("c23a4b"), LINE, 1.0)
			ci.draw_line(p + Vector2(-9, -4) * s, p + Vector2(6, -4) * s, Color("ffd77a"), 1.8 * s, true)
		"jar":
			Ink.blob(ci, Ink.smooth(PackedVector2Array([p + Vector2(-4, 11) * s, p + Vector2(-9, 0) * s, p + Vector2(-4, -6) * s, p + Vector2(-6, -11) * s, p + Vector2(6, -11) * s, p + Vector2(4, -6) * s, p + Vector2(9, 0) * s, p + Vector2(4, 11) * s]), 2), Color("ffcf4a"), LINE, 1.2)
			for k: int in [-1, 1]:
				ci.draw_arc(p + Vector2(k * 7, -5) * s, 4 * s, 0, TAU, 14, Color("ffcf4a"), 1.8 * s, true)
			ci.draw_line(p + Vector2(-7, 1) * s, p + Vector2(7, 1) * s, Color("b8442f"), 2.4 * s, true)
		"votive":
			Ink.blob(ci, PackedVector2Array([p + Vector2(-9, -8) * s, p + Vector2(9, -8) * s, p + Vector2(9, 8) * s, p + Vector2(-9, 8) * s]), Color("d8b48a"), LINE, 1.2)
			for k in 3:
				ci.draw_line(p + Vector2(-6, -4 + k * 4) * s, p + Vector2(6 - k * 2, -4 + k * 4) * s, Color("7a4a34"), 1.6 * s, true)
		"mirror":
			ci.draw_line(p + Vector2(0, 3) * s, p + Vector2(0, 12) * s, Color("ffcf6b"), 3.4 * s, true)
			Ink.blob(ci, Ink.oval(p + Vector2(0, -3) * s, 9 * s, 9 * s, 0.0, 20), Color("ffcf6b"), LINE, 1.0)
			Ink.blob(ci, Ink.oval(p + Vector2(0, -3) * s, 6.6 * s, 6.6 * s, 0.0, 20), Color("bfeaf6"))
			ci.draw_arc(p + Vector2(0, -3) * s, 4 * s, PI, PI * 1.6, 8, Color.WHITE, 1.6 * s, true)
		"anklet":
			ci.draw_arc(p, 9 * s, 0, TAU, 24, Color("c8364f"), 3.0 * s, true)
			for k in 7:
				ci.draw_circle(p + Vector2.from_angle(TAU * k / 7 + sin(tt * 3) * 0.1) * 9 * s, 3.2 * s, Color("ffd23f"), true, -1.0, true)
		"feather":
			Ink.blob(ci, Ink.oval(p, 12 * s, 4.4 * s, -0.8, 16), Color("dff1fb"), LINE, 1.0)
			ci.draw_line(p + Vector2(-9, 10) * s, p + Vector2(7, -8) * s, Color("7aa0b8"), 1.4 * s, true)
		_:
			ci.draw_circle(p, 6 * s + sin(tt), Color("ffd98a"), true, -1.0, true)


func _petal(p: Vector2, s: float) -> void:
	petal_icon(self, p, s, Color("c69bff"), true)


static func petal_icon(ci: CanvasItem, p: Vector2, s: float, c: Color, shard := false) -> void:
	var pts := Ink.smooth(PackedVector2Array([p + Vector2(0, -17) * s, p + Vector2(10, -5) * s, p + Vector2(8, 9) * s, p + Vector2(0, 14) * s, p + Vector2(-8, 9) * s, p + Vector2(-10, -5) * s]), 2)
	Ink.blob(ci, pts, c, LINE, 2.2)
	ci.draw_line(p + Vector2(0, -9) * s, p + Vector2(0, 9) * s, c.lightened(0.45), 1.8, true)
	if shard:
		ci.draw_line(p + Vector2(-8, 3) * s, p + Vector2(9, -3) * s, LINE, 2.0, true)


func _fragment() -> void:
	var y := -30 + sin(t * 1.8) * 5
	draw_set_transform(Vector2(0, y), sin(t) * 0.12)
	Ink.blob(self, PackedVector2Array([Vector2(-15, -13), Vector2(-3, -16), Vector2(14, -12), Vector2(11, 0), Vector2(16, 12), Vector2(1, 15), Vector2(-9, 11), Vector2(-16, 14), Vector2(-11, 1)]), Color("f3e3bd"), LINE, 2.0)
	for k in 4:
		draw_line(Vector2(-8, -8 + k * 5), Vector2(6 + 3 * Ink.h(k, 5), -8 + k * 5), Color("7a4a8a"), 1.8, true)
	draw_set_transform(Vector2.ZERO)


## His head and his lyre, where the sea left them.
func _orpheus() -> void:
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-44, 0), Vector2(-34, -18), Vector2(-8, -26), Vector2(22, -22), Vector2(42, 0)]), 2), Color("2a2148"), LINE, 2.4)
	draw_set_transform(Vector2(-20, -40), -0.35, Vector2(2.1, 2.1))
	Figure._lyre(self, Vector2.ZERO, t)
	draw_set_transform(Vector2(12, -36 + sin(t * 1.4) * 1.2), 0.18, Vector2(face * 1.15, 1.15))
	Figure.head(self, Figure.CAST["orpheus"], Vector2.ZERO, t, main.ui.speaker == arg)
	draw_set_transform(Vector2.ZERO)


## An upright skin drum, a huehuetl.
func _drum(p: Vector2, hit_: float) -> void:
	var q := 5.0 * hit_
	for k: int in [-1, 0, 1]:
		Ink.blob(self, PackedVector2Array([p + Vector2(k * 18 - 7, -14), p + Vector2(k * 18 + 7, -14), p + Vector2(k * 20 + 4, 0), p + Vector2(k * 20 - 4, 0)]), Color("5f3322"), LINE, 2.0)
	Ink.blob(self, Ink.smooth(PackedVector2Array([p + Vector2(-27, -12), p + Vector2(-25 - q * 0.6, -30), p + Vector2(-28, -48 + q), p + Vector2(28, -48 + q), p + Vector2(25 + q * 0.6, -30), p + Vector2(27, -12)]), 1), Color("8a4a2c"), LINE, 2.4)
	for k in 5:
		var x := -20.0 + k * 10.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(x - 5, -18), p + Vector2(x, -30), p + Vector2(x + 5, -18)]), Color("ffd23f") if k % 2 else Color("19b089"))
	draw_line(p + Vector2(-26, -38), p + Vector2(26, -38), Color("ff5f8a"), 3.0, true)
	Ink.blob(self, Ink.oval(p + Vector2(0, -49 + q), 29, 6, 0.0, 24), Color("f0dcb4"), LINE, 2.2)


static func coyote_head(ci: CanvasItem, h: Vector2) -> void:
	var fur := Color("b9793f")
	for k: int in [-1, 1]:
		Ink.blob(ci, PackedVector2Array([h + Vector2(k * 6 - 6, -6), h + Vector2(k * 9 - 3, -26), h + Vector2(k * 6 + 4, -8)]), fur, LINE, 1.8)
	Ink.blob(ci, Ink.smooth(PackedVector2Array([h + Vector2(-12, -5), h + Vector2(0, -12), h + Vector2(12, -5), h + Vector2(27, 3), h + Vector2(26, 8), h + Vector2(8, 11), h + Vector2(-8, 9)]), 2), fur, LINE, 2.0)
	Ink.blob(ci, Ink.smooth(PackedVector2Array([h + Vector2(6, 5), h + Vector2(24, 6), h + Vector2(22, 9), h + Vector2(6, 12), h + Vector2(-6, 9)]), 1), Color("f0dcb4"))
	ci.draw_circle(h + Vector2(27, 3), 3.0, LINE, true, -1.0, true)
	ci.draw_line(h + Vector2(5, -2), h + Vector2(11, -1), LINE, 2.4, true)


## Huehuecoyotl, the old coyote, who drums.
func _coyote() -> void:
	var b := absf(sin(t * TAU))
	draw_set_transform(Vector2(-6 * face, 0), 0.0, Vector2(face * 1.15, 1.15))
	var fur := Color("b9793f")
	# Tail, haunches, body wrapped in a dancer's cape
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-12, -8), Vector2(-34, -10 - 6 * b), Vector2(-44, -26 - 6 * b), Vector2(-36, -30 - 4 * b), Vector2(-26, -20), Vector2(-10, -18)]), 2), fur, LINE, 2.0)
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-17, 0), Vector2(-18, -22), Vector2(-9, -50), Vector2(9, -50), Vector2(15, -24), Vector2(16, 0)]), 2), Color("c8364f"), LINE, 2.2)
	for k in 4:
		draw_circle(Vector2(-11 + k * 8, -10), 3.2, Color("ffd23f"), true, -1.0, true)
	draw_arc(Vector2(0, -49), 10, 0.1, PI - 0.1, 12, Color("19b089"), 4.0, true)
	# Head: long muzzle, big ears, a little grey
	var h := Vector2(3, -64 + 2.0 * b)
	coyote_head(self, h)
	draw_set_transform(Vector2.ZERO)
	_drum(Vector2(face * 38, 0), b * 0.5)
	for k: int in [0, 1]:
		var a := absf(sin(t * TAU + k * PI * 0.5))
		Ink.limb(self, Vector2(face * 4, -50), Vector2(face * (30 + k * 14), -54 - a * 16), 5, 3.4, Color("b9793f"), LINE)


func _ripples(p: Vector2, w: float) -> void:
	for k in 3:
		var f := fposmod(t * 0.35 + k / 3.0, 1.0)
		draw_polyline(Ink.oval(p, w * f + 2, 7 * f + 1, 0.0, 30), Color(0.9, 0.98, 1.0, 0.7 * (1.0 - f)), 2.0, true)


## He is not here. He is where the water ends, on the other side of it, upside down.
func _apollo() -> void:
	z_index = 4
	var near := clampf(1.0 - absf(main.player.m.pos.x - pos.x) / 700.0, 0.0, 1.0)
	Ink.glow(self, Vector2(0, 66), 230 + 10 * sin(t), Color(1.0, 0.78, 0.4, 0.35 + 0.4 * near))
	var bob := Vector2(0, 3 + 1.5 * sin(t * 1.3))
	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, 1), bob))
	mirror.position = bob
	mirror.scale = Vector2(1, -1)
	mirror.modulate = Color(1, 1, 1, 0.55 + 0.45 * near)
	mirror.queue_redraw()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_ripples(Vector2(0, 1), 90)


func _knot() -> void:
	var p := Vector2(0, -30 + sin(t * 2) * 4)
	draw_arc(p + Vector2(-5, 0), 8, 0, TAU, 20, Color("ff5a72"), 3.4, true)
	draw_arc(p + Vector2(5, 0), 8, 0, TAU, 20, Color("ff8a9a"), 3.4, true)


func _urn() -> void:
	var c := Color("9a5636")
	Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(-8, 0), Vector2(-16, -16), Vector2(-15, -28), Vector2(-7, -35), Vector2(-9, -42), Vector2(9, -42), Vector2(7, -35), Vector2(15, -28), Vector2(16, -16), Vector2(8, 0)]), 2), c, LINE, 2.4)
	draw_line(Vector2(-14, -23), Vector2(14, -23), Color("1a0f12"), 4.0, true)
	for k in 4:
		draw_line(Vector2(-11 + k * 6, -14), Vector2(-7 + k * 6, -18), Color("1a0f12"), 2.0, true)
	draw_circle(Vector2(0, -41), 3.0, Color("ffd98a"), true, -1.0, true)


func _bloom() -> void:
	_hyacinth(Vector2.ZERO, 46 + sin(t * 2) * 2)


func _pile() -> void:
	# The pines heaped over Caeneus
	for k in 7:
		var a := Vector2(-90 + k * 14, -8 - (k % 3) * 22)
		var b := a + Vector2(105, -16 + 11 * sin(k * 2.4))
		draw_line(a, b, LINE, 27, true)
		draw_line(a, b, Color("4d3726").lightened(0.05 * (k % 3)), 21, true)
		draw_circle(b, 10, Color("a87e52"), true, -1.0, true)
		draw_arc(b, 5, 0, TAU, 14, Color("7a5636"), 1.6, true)


func _draw_glow() -> void:
	match kind:
		"bench": Ink.glow(glow, Vector2(0, -50), 190, Color(0.6, 0.55, 1.0, 0.26 + 0.04 * sin(t)))
		"tablet": Ink.glow(glow, Vector2(0, -36), 70, Color(0.6, 0.7, 1.0, 0.24))
		"power": Ink.glow(glow, Vector2(0, -58), 150, Color(1.0, 0.85, 0.5, 0.5 + 0.1 * sin(t * 2)))
		"charm", "petal", "notch", "fragment": Ink.glow(glow, Vector2(0, -30), 66, Color(0.8, 0.65, 1.0, 0.5 + 0.1 * sin(t * 3)))
		"bloom": Ink.glow(glow, Vector2(0, -34), 100, Color(0.7, 0.5, 1.0, 0.6 + 0.15 * sin(t * 3)))
		"person": Ink.glow(glow, Vector2(0, -40), 130, Color(1.0, 0.85, 0.7, 0.15))
