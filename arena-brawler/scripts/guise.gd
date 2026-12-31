class_name Guise extends Node3D
## What somebody turns into, rides or stands on while they move: Merlin's stag and hawk, a knight's horse, the ferryman's boat.
## OF: champion.slot -> how ("as": they are it; "on": they sit or stand on it; "by": it runs along on both sides), what, how high they sit, how large, how long it outlasts the move.
const OF := {
	"merlin.r": {"how": "as", "what": "stag", "big": 0.86, "while": "haste", "secs": 3.0}, "merlin.space": {"how": "as", "what": "hawk", "big": 1.45, "k": [Color(0.3, 0.38, 0.68), Color(0.8, 0.88, 1.0)]},
	"arthur.space": {"how": "on", "what": "horse", "k": [Color(0.86, 0.86, 0.9), Color(0.95, 0.75, 0.3), Color(0.16, 0.28, 0.72)]}, "arthur.ex2": {"how": "on", "what": "horse", "k": [Color(0.86, 0.86, 0.9), Color(0.95, 0.75, 0.3), Color(0.16, 0.28, 0.72)]},
	"lancelot.space": {"how": "on", "what": "horse", "k": [Color(0.24, 0.2, 0.26), Color(0.75, 0.8, 0.9), Color(0.72, 0.78, 0.9)]}, "lancelot.m2": {"how": "on", "what": "horse", "k": [Color(0.24, 0.2, 0.26), Color(0.75, 0.8, 0.9), Color(0.72, 0.78, 0.9)]},
	"gawain.space": {"how": "on", "what": "horse", "k": [Color(0.66, 0.38, 0.2), Color(0.98, 0.7, 0.3), Color(0.25, 0.6, 0.3)]}, "galahad.space": {"how": "on", "what": "horse", "k": [Color(0.97, 0.97, 1.0), Color(1.0, 1.0, 1.0), Color(0.85, 0.16, 0.18)]},
	"heimdall.space": {"how": "on", "what": "horse", "k": [Color(0.9, 0.86, 0.78), Color(1.0, 0.8, 0.25), Color(0.4, 0.5, 0.9)]}, "heimdall.ex2": {"how": "as", "what": "seal", "big": 1.2},
	"thor.space": {"how": "on", "what": "goats", "up": 0.42}, "dionysus.space": {"how": "on", "what": "leopard", "up": 0.85}, "enkidu.space": {"how": "by", "what": "gazelle", "big": 1.05},
	"caeneus.space": {"how": "by", "what": "centaur"}, "lilith.space": {"how": "as", "what": "nightowl", "big": 1.7}, "freya.space": {"how": "as", "what": "hawk", "big": 1.4, "k": [Color(0.72, 0.6, 0.45), Color(1.0, 0.95, 0.85)]}, "horus.space": {"how": "as", "what": "hawk", "big": 1.6, "k": [Color(0.15, 0.4, 0.65), Color(1.0, 0.8, 0.3)]},
	"caer_ibormeith.space": {"how": "as", "what": "swan", "big": 1.35}, "ganymede.space": {"how": "under", "what": "eagle", "big": 2.2}, "bastet.space": {"how": "as", "what": "panther", "big": 1.15}, "bastet.ex2": {"how": "as", "what": "panther", "big": 1.3},
	"ra.space": {"how": "on", "what": "barque", "up": 0.4}, "poseidon.space": {"how": "on", "what": "wavehorse", "k": [Color(0.3, 0.75, 0.95), Color(0.9, 1.0, 1.0), Color(0.15, 0.45, 0.8)]},
	"siren.space": {"how": "by", "what": "dolphin", "big": 1.0}, "camazotz.space": {"how": "as", "what": "bat", "big": 2.3}, "camazotz.m2": {"how": "as", "what": "bat", "big": 2.3}, "zephyrus.space": {"how": "on", "what": "cloudlet", "up": 0.3}, "wukong.space": {"how": "on", "what": "cloudlet", "up": 0.3}, "wukong.ex2": {"how": "on", "what": "cloudlet", "up": 0.3}}
const SEAT := 0.98
var f: Fighter; var o := {}; var t := 0.0; var gone := -1.0; var began := false
var legs: Array = []; var wings: Array = []; var inner: Node3D; var beasts: Array = []

static func wear(v: Node3D, f_: Fighter, key: String) -> void:
	drop(f_)
	if Fx.off or not OF.has(key): return
	var g := Guise.new(); g.f = f_; g.o = OF[key]; f_.add_child(g); f_.guise = g; g._build()
static func drop(f_: Fighter) -> void: if f_.guise: f_.guise.end()
func end() -> void:
	if gone < 0.0: gone = 0.0; f.guise = null; _show(true)
func hides() -> bool: return o.how == "as" and gone < 0.0
func _show(on: bool) -> void:
	if o.how == "as": f.model.cloaked = not on
	f.model.seat = 0.0 if on else (o.get("up", SEAT) if o.how == "on" else 0.0)

func _build() -> void:
	inner = Node3D.new(); add_child(inner); _show(false)
	for s in ([-1.0, 1.0] if o.how == "by" else [0.0]):
		var h := Node3D.new(); inner.add_child(h); h.position = Vector3(1.15 * s, 0, 0.5 * absf(s) + 0.25 * s); beasts.append(h); _make(h, o.what, o.get("k", [])); h.scale = Vector3.ONE * o.get("big", 1.0) * (0.85 if s else 1.0)
	for m: MeshInstance3D in inner.find_children("*", "MeshInstance3D", true, false): if o.how == "as" and m.material_override == null: m.material_overlay = _edge()
	for l in inner.find_children("leg*", "Node3D", true, false): legs.append(l)
	for w in inner.find_children("wing*", "Node3D", true, false): wings.append(w)
	inner.scale = Vector3.ONE * 0.05; _step(0.0)
func _edge() -> ShaderMaterial:   # the outline of their side, as on the champion themselves
	if f.model.rim == null: return null
	var m := ShaderMaterial.new(); m.shader = Fx._shader("guise_rim", FighterModel.RIM); m.set_shader_parameter("col", f.col_); m.set_shader_parameter("w", 0.03); return m

func _process(dt: float) -> void: _step(dt)
func _step(dt: float) -> void:
	if not is_instance_valid(f): return
	t += dt; var moving := not f.b.move.is_empty(); began = began or moving
	if gone < 0.0:
		var on := moving or t < 0.12
		if o.has("while"): on = t < 0.15 or (t < o.secs and f.b.has(o.while))
		if not on or not f.b.alive or f.b.helpless() or (o.has("while") and f.b.cast): end()
	else: gone += dt
	if gone > 0.16: queue_free(); return
	var k := smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.0, 0.16, gone)); inner.scale = Vector3.ONE * maxf(k, 0.02); rotation.y = f.cmd.yaw
	var pace := clampf(f.velocity.length() / 9.0, 0.0, 1.0) if f.b.move.is_empty() else 1.0; var air: bool = f.b.move.get("kind", "") == "leap"; var beat := t * 17.0
	for i in legs.size(): var l: Node3D = legs[i]; var n: int = l.get_meta("leg", i); l.rotation.x = (0.75 * pace * sin(beat + PI * (n % 2))) if not air else (-0.9 if l.position.z < 0.0 else 0.8)   # gathered up in a jump
	for w in wings: w.rotation.z = (0.25 + 0.55 * sin(t * 15.0)) * float(w.get_meta("side", 1))
	inner.position.y = (0.13 * absf(sin(beat * 0.5)) * pace if legs else 0.05 * sin(t * 8.0)) + (0.0 if o.how != "under" else 1.7); inner.rotation.x = 0.07 * sin(beat * 0.5) * pace if legs else (-0.12 if air else 0.0)

static func _boat(h: Node3D, c: Color, trim: Color, long := 1.0, bow := 0.8) -> void:
	Beasts.flesh(h, [[0, 0.32 + bow, -1.55 * long, 0.16, 0.16], [0, 0.34, -1.15 * long, 0.62, 0.4], [0, 0.24, -0.4, 1.3, 0.46], [0, 0.24, 0.5, 1.3, 0.46], [0, 0.36, 1.15 * long, 0.6, 0.4], [0, 0.4 + bow * 0.7, 1.5 * long, 0.14, 0.14]], c)
	h.add_child(Fx.ball(Vector3(1.05, 0.12, 2.1 * long), c.darkened(0.45), Vector3(0, 0.45, 0.05), false))
	for s in [-1, 1]: Beasts.flesh(h, [[0.12 * s, 0.6, -1.2 * long, 0.08, 0.1], [0.6 * s, 0.48, -0.35, 0.1, 0.12], [0.6 * s, 0.48, 0.45, 0.1, 0.12], [0.12 * s, 0.6, 1.15 * long, 0.08, 0.1]], trim)
static func _saddle(h: Node3D, c: Color) -> void:
	Beasts.flesh(h, [[0, 1.47, -0.28, 0.66, 0.5], [0, 1.5, 0.05, 0.74, 0.52], [0, 1.47, 0.36, 0.66, 0.5]], c)
	for s in [-1, 1]: h.add_child(Fx.cut("leaf", Vector3(0.5, 0.06, 0.8), c.darkened(0.1), Vector3(0.36 * s, 1.1, 0.1), false)); h.get_child(-1).rotation = Vector3(0, 0, -1.25 * s)
static func _make(h: Node3D, what: String, k: Array) -> void:   # feet on the floor, nose to -Z
	Beasts.hoofed = what in ["horse", "headless", "wavehorse", "goats", "gazelle", "centaur"]
	match what:
		"horse", "headless": Beasts.horse(h, k[0], k[1], Color(0.1, 0.08, 0.1) if what == "horse" else k[1], what == "horse"); _saddle(h, k[2])
		"wavehorse":
			Beasts.horse(h, k[0], k[1], Color.WHITE); for i in 5: h.add_child(Fx.ball(Vector3(0.7, 0.4, 0.7) * (1.0 - 0.08 * i), k[1] if i % 2 else k[2], Vector3(0.35 * sin(i * 2.4), 0.2, -0.6 + 0.45 * i), true))
		"stag":
			var b := Beasts.make("stag"); b.position.y = 0.92; h.add_child(b)
			for i in 5: h.add_child(Fx.ball(Vector3.ONE * 0.13, Color(0.6, 0.72, 1.0), Vector3(0.5 * sin(i * 2.2), 1.5 + 0.35 * cos(i * 1.7), 0.2 + 0.3 * i), true))
		"nightowl": var b := Beasts.make("nightowl"); b.position.y = 0.55; h.add_child(b)
		"swan": var b := Beasts.swan(); b.position.y = -0.2; h.add_child(b)
		"hawk", "eagle", "bat":
			var dark := {"hawk": Color(0.5, 0.33, 0.2), "eagle": Color(0.35, 0.22, 0.14), "bat": Color(0.24, 0.13, 0.2)}[what] as Color; var pale := {"hawk": Color(0.95, 0.86, 0.68), "eagle": Color(1, 0.96, 0.88), "bat": Color(0.7, 0.25, 0.3)}[what] as Color; var y := 0.75
			if k.size(): dark = k[0]; pale = k[1]
			Beasts.flesh(h, [[0, y, 0.45, 0.16, 0.12], [0, y, 0.12, 0.34, 0.3], [0, y + 0.02, -0.2, 0.38, 0.34], [0, y + 0.08, -0.42, 0.24, 0.22]], dark); h.add_child(Fx.ball(Vector3(0.26, 0.25, 0.32), pale if what == "eagle" else dark.lightened(0.12), Vector3(0, y + 0.13, -0.52), false))
			if what == "bat": for s in [-1, 1]: h.add_child(Fx.cone(Vector3(0.13, 0.3, 0.08), dark, Vector3(0.1 * s, y + 0.34, -0.48)))
			else: Beasts.flesh(h, [[0, y + 0.13, -0.66, 0.1, 0.1], [0, y + 0.05, -0.8, 0.03, 0.05]], Color(1, 0.75, 0.25)); h.add_child(Fx.cut("feather", Vector3(0.5, 0.08, 0.6), pale, Vector3(0, y, 0.62), false))
			for s in [-1, 1]:
				Beasts.orb(h, 0.07, Color(1, 0.8, 0.2) if what != "bat" else Color(1, 0.3, 0.3), Vector3(0.1 * s, y + 0.18, -0.6)); var w := Node3D.new(); w.name = "wing%d" % s; w.position = Vector3(0.14 * s, y + 0.06, -0.08); w.set_meta("side", s); h.add_child(w); var cut := "batwing" if what == "bat" else "birdwing"
				w.add_child(Fx.cut(cut, Vector3(1.25, 0.08, 0.8), dark.lightened(0.08), Vector3(0.6 * s, 0, 0.05), false, s)); w.add_child(Fx.cut(cut, Vector3(0.8, 0.12, 0.42), pale, Vector3(0.52 * s, 0, 0.0), false, s))
		"panther":
			Beasts.dog(h, Color(0.17, 0.14, 0.2), Color(0.4, 1.0, 0.8), 0.85, false, 0.7); h.add_child(Fx.hoop(0.3, 0.12, Color(1, 0.8, 0.3), Vector3(0, 1.42, -0.86), false)); h.get_child(-1).rotation.x = 0.9
		"leopard":
			var c := Color(0.95, 0.72, 0.35); Beasts.dog(h, c, Color(0.5, 1.0, 0.4), 1.05, false, 0.45)
			for i in 14: h.add_child(Fx.ball(Vector3(0.17, 0.07, 0.2), Color(0.35, 0.2, 0.12), Vector3(0.26 * sin(i * 2.4), 1.43 - 0.13 * absf(sin(i * 2.4)), -0.6 + 0.09 * i), false))
		"gazelle":
			var c := Color(0.86, 0.6, 0.34); Beasts.four(h, c, c.darkened(0.15), 1.2, 1.15, 0.38); Beasts.flesh(h, [[0, 1.05, -0.5, 0.24, 0.36], [0, 1.4, -0.72, 0.17, 0.22], [0, 1.6, -0.8, 0.15, 0.17]], c); Beasts.flesh(h, [[0, 1.68, -0.76, 0.18, 0.2], [0, 1.66, -0.9, 0.2, 0.21], [0, 1.58, -1.12, 0.1, 0.1]], c.lightened(0.12))
			for s in [-1, 1]: Beasts.flesh(h, [[0.06 * s, 1.75, -0.78, 0.06, 0.06], [0.13 * s, 2.02, -0.66, 0.05, 0.05], [0.1 * s, 2.3, -0.72, 0.02, 0.02]], Color(0.25, 0.18, 0.14)); Beasts.flesh(h, [[0.2 * s, 0.98, -0.4, 0.04, 0.12], [0.2 * s, 0.98, 0.4, 0.04, 0.12]], Color(0.3, 0.18, 0.1))
			h.add_child(Fx.ball(Vector3(0.24, 0.24, 0.12), Color(1, 0.97, 0.9), Vector3(0, 1.05, 0.64), false))
		"centaur":
			var c := Color(0.42, 0.3, 0.26); Beasts.four(h, c, c.darkened(0.2), 1.4, 1.2, 0.5); Beasts.flesh(h, [[0, 1.15, 0.7, 0.1, 0.1], [0, 1.0, 1.1, 0.2, 0.2], [0, 0.6, 1.25, 0.04, 0.05]], Color(0.16, 0.12, 0.12)); Beasts.flesh(h, [[0, 1.1, -0.55, 0.42, 0.34], [0, 1.6, -0.62, 0.56, 0.36], [0, 1.9, -0.6, 0.3, 0.26]], Color(0.8, 0.55, 0.4)); h.add_child(Fx.ball(Vector3(0.34, 0.38, 0.36), Color(0.8, 0.55, 0.4), Vector3(0, 2.12, -0.64), false)); h.add_child(Fx.ball(Vector3(0.42, 0.34, 0.42), Color(0.18, 0.13, 0.12), Vector3(0, 2.25, -0.58), false))
			for s in [-1, 1]: Beasts.flesh(h, [[0.3 * s, 1.78, -0.62, 0.16, 0.16], [0.42 * s, 1.5, -0.85, 0.13, 0.13], [0.3 * s, 1.55, -1.15, 0.12, 0.12]], Color(0.8, 0.55, 0.4))
		"goats":   # Tanngrisnir and Tanngnjostr, and what they pull
			for s in [-1, 1]:
				var g := Node3D.new(); g.position = Vector3(0.48 * s, 0, -1.7); h.add_child(g); var c := Color(0.8, 0.78, 0.74) if s < 0 else Color(0.5, 0.44, 0.4); Beasts.four(g, c, c.darkened(0.2), 1.1, 0.95, 0.44); Beasts.flesh(g, [[0, 0.95, -0.45, 0.3, 0.38], [0, 1.2, -0.66, 0.24, 0.28], [0, 1.16, -0.98, 0.14, 0.15]], c.lightened(0.08)); g.add_child(Fx.cone(Vector3(0.12, 0.26, 0.1), c.lightened(0.3), Vector3(0, 0.95, -0.9))); g.get_child(-1).rotation.x = PI
				for q in [-1, 1]: Beasts.flesh(g, [[0.08 * q, 1.34, -0.62, 0.1, 0.1], [0.2 * q, 1.55, -0.4, 0.09, 0.09], [0.3 * q, 1.42, -0.18, 0.06, 0.06], [0.32 * q, 1.25, -0.2, 0.02, 0.02]], Color(0.95, 0.85, 0.6))
				Beasts.flesh(h, [[0.3 * s, 0.75, -1.6, 0.05, 0.05], [0.3 * s, 0.5, -0.5, 0.05, 0.05]], Color(0.9, 0.7, 0.3)); var w := Fx.hoop(0.42, 0.12, Color(0.55, 0.36, 0.2), Vector3(0.68 * s, 0.42, 0.25), false); w.rotation.z = PI / 2; h.add_child(w)
			Beasts.flesh(h, [[0, 0.45, -0.5, 1.0, 0.3], [0, 0.42, 0.1, 1.15, 0.26], [0, 0.42, 0.65, 0.9, 0.22]], Color(0.35, 0.42, 0.62)); Beasts.flesh(h, [[-0.6, 0.85, 0.0, 0.1, 0.5], [0, 0.95, -0.62, 0.12, 0.6], [0.6, 0.85, 0.0, 0.1, 0.5]], Color(0.95, 0.78, 0.35))
		"barque": _boat(h, Color(0.98, 0.78, 0.32), Color(0.15, 0.5, 0.75), 1.25, 1.2); h.add_child(Fx.ball(Vector3(0.62, 0.62, 0.2), Color(1, 0.45, 0.2), Vector3(0, 1.75, -1.95), true))
		"seal":
			var c := Color(0.42, 0.46, 0.56); Beasts.flesh(h, [[0, 0.5, -0.85, 0.36, 0.36], [0, 0.48, -0.45, 0.62, 0.56], [0, 0.42, 0.1, 0.72, 0.6], [0, 0.3, 0.75, 0.42, 0.34], [0, 0.22, 1.2, 0.16, 0.14]], c); h.add_child(Fx.ball(Vector3(0.44, 0.4, 0.48), c.lightened(0.08), Vector3(0, 0.72, -0.95), false)); h.add_child(Fx.ball(Vector3(0.26, 0.2, 0.22), c.lightened(0.35), Vector3(0, 0.64, -1.18), false))
			for s in [-1, 1]: Beasts.orb(h, 0.1, Color(0.05, 0.05, 0.08), Vector3(0.15 * s, 0.8, -1.14), false); h.add_child(Fx.cut("leaf", Vector3(0.24, 0.08, 0.6), c.darkened(0.15), Vector3(0.44 * s, 0.24, -0.1), false)); h.get_child(-1).rotation.y = -0.9 * s; h.add_child(Fx.cut("leaf", Vector3(0.22, 0.07, 0.5), c.darkened(0.15), Vector3(0.14 * s, 0.22, 1.35), false)); h.get_child(-1).rotation.y = 0.35 * s
		"dolphin":
			var c := Color(0.35, 0.6, 0.9); Beasts.flesh(h, [[0, 0.7, -1.05, 0.1, 0.09], [0, 0.72, -0.8, 0.2, 0.18], [0, 0.78, -0.55, 0.42, 0.4], [0, 0.8, 0.0, 0.5, 0.48], [0, 0.72, 0.55, 0.26, 0.28], [0, 0.6, 0.95, 0.1, 0.1]], c); h.add_child(Fx.cut("leaf", Vector3(0.1, 0.5, 0.4), c.darkened(0.15), Vector3(0, 1.12, 0.1), false)); h.add_child(Fx.cut("leaf", Vector3(0.75, 0.07, 0.3), c.darkened(0.15), Vector3(0, 0.6, 1.05), false)); for s in [-1, 1]: Beasts.orb(h, 0.07, Color(0.05, 0.05, 0.1), Vector3(0.19 * s, 0.84, -0.68), false)
		"cloudlet": h.add_child(Fx.cumulus(Vector3(2.1, 0.95, 1.7), Color(1, 0.96, 0.9), Vector3(0, 0.25, 0))); for s in [-1, 1]: h.add_child(Fx.cumulus(Vector3(0.9, 0.5, 0.9), Color(1, 0.88, 0.7), Vector3(0.6 * s, 0.15, 0.85), 1))
	Beasts.hoofed = false
