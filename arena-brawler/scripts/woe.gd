class_name Woe
extends Node3D
## What is wrong with a champion, to be seen on them and not only read: stars round a stunned head, hearts round a charmed one, a sleeper's breath,
## the shakes of somebody afraid, a bar across a silenced mouth, and round the feet whatever it is that holds them.
const HEAD := ["stun", "sleep", "charm", "lure", "fear", "silence", "blind", "wither", "brittle", "pact"]   # one at a time, the worst first
const GOLD := Color(1.0, 0.85, 0.25)
## who holds them by the feet -> with what; anybody else does it with vines
const HOLDS := {"hermaphroditus": "water", "tiresias": "scale", "riastrad": "bronze", "guinevere": "bronze", "mordred": "stone", "arachne": "silk", "hephaestus": "bronze", "khione": "ice", "morana": "ice", "skadi": "ice", "itztlacoliuhqui": "ice", "geb": "bone", "asag": "stone", "poseidon": "water", "siren": "water", "tiamat": "water", "sequana": "water", "pythia": "scale", "medusa": "stone", "ah_puch": "bone", "hades": "bone"}
const HUSKS := {"ne_zha": ["petal", Color("ff8fb8"), Color("ffe3ee")], "zeus": ["feather", Color("ffffff"), Color("ffd257")]}   # said so in the text: petals, and a swan
const TONES := {"silk": Color(0.96, 0.96, 1.0), "bronze": Color(0.95, 0.72, 0.32), "ice": Color(0.62, 0.86, 1.0), "bone": Color(0.92, 0.88, 0.76), "stone": Color(0.55, 0.52, 0.5), "water": Color(0.3, 0.75, 0.95), "scale": Color(0.3, 0.6, 0.3), "vine": Color(0.4, 0.58, 0.28)}
var made := {}                     # sign -> node
var k := {}                        # sign -> how much of it is there
var t := 0.0
var lift := 0.0                   # how far the name and the health bar step up to leave room
static func _quiet(o: Node3D) -> Node3D:
	for g in o.find_children("*", "GeometryInstance3D", true, false): g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o
static func _z(s: float) -> Node3D:   # the letter, standing up and facing the camera
	var o := Node3D.new(); for y in [0.5, -0.5]: o.add_child(Fx.block(Vector3(0.8, 0.2, 0.16) * s, Color(0.8, 0.74, 1), Vector3(0, y * 0.8 * s, 0), true))
	var d := Fx.block(Vector3(0.95, 0.2, 0.16) * s, Color(0.8, 0.74, 1), Vector3.ZERO, true); d.rotation.z = 0.8; o.add_child(d); return o
static func _sign(n: String) -> Node3D:
	var o := Node3D.new()
	match n:
		"stun": for i in 4: o.add_child(Gifts.piece("star", GOLD, Color(1, 1, 0.85)))
		"charm": for i in 4: o.add_child(Gifts.piece("heart", Color(1.0, 0.36, 0.62), Color(1, 0.85, 0.92)))
		"lure": for i in 4: o.add_child(Gifts.piece("note", GOLD, Color(1, 0.6, 0.35)))
		"sleep": for i in 3: o.add_child(_z(0.42))
		"fear":
			for i in 3: var b := Fx.cut("bolt", Vector3(0.52, 0.16, 0.95), Color(0.72, 0.42, 1.0)); b.rotation.x = PI / 2 - 0.35; var h := Node3D.new(); h.add_child(b); o.add_child(h)
		"silence":   # a mouth, shut: a ring with a bar through it
			var h := Node3D.new(); h.rotation.x = PI / 2 - 0.5; o.add_child(h); h.add_child(Fx.hoop(0.36, 0.1, Color(0.95, 0.35, 0.35))); var b := Fx.block(Vector3(0.72, 0.1, 0.12), Color(0.95, 0.35, 0.35), Vector3.ZERO, true); b.rotation.y = 0.785; h.add_child(b)
			for i in 3: h.add_child(Fx.ball(Vector3.ONE * 0.13, Color(1, 1, 1), Vector3((i - 1) * 0.19, 0, 0)))
		"blind":   # an eye, bandaged
			var h := Node3D.new(); h.rotation.x = PI / 2 - 0.5; o.add_child(h); h.add_child(Fx.cut("leaf", Vector3(0.5, 0.1, 1.0), Color(0.93, 0.94, 1.0))); h.get_child(0).rotation.y = PI / 2; h.add_child(Fx.ball(Vector3(0.44, 0.2, 0.44), Color(0.2, 0.24, 0.5)))
			var b := Fx.block(Vector3(1.15, 0.12, 0.11), Color(0.95, 0.35, 0.35), Vector3(0, 0.16, 0), true); b.rotation.y = 0.785; h.add_child(b)
		"wither":   # a heart gone grey, struck through: nothing mends them
			var h := Node3D.new(); h.rotation.x = PI / 2 - 0.5; o.add_child(h); var w := Gifts.piece("heart", Color(0.5, 0.62, 0.42), Color(0.75, 0.84, 0.62)); w.scale = Vector3.ONE * 1.9; w.rotation.y = PI; h.add_child(w)
			var b := Fx.block(Vector3(1.0, 0.12, 0.11), Color(0.95, 0.35, 0.35), Vector3(0, 0.16, 0), true); b.rotation.y = 0.785; h.add_child(b)
		"brittle": for i in 4: o.add_child(Gifts.piece("shard", Color(1.0, 0.5, 0.15), Color(1, 0.86, 0.45)))   # red-hot and ready to crack
		"pact":   # a contract with a seal on it
			var h := Node3D.new(); h.rotation.x = PI / 2 - 0.5; o.add_child(h); h.add_child(Fx.block(Vector3(0.6, 0.06, 0.74), Color(0.96, 0.9, 0.74), Vector3.ZERO, true))
			for i in 3: h.add_child(Fx.block(Vector3(0.4, 0.08, 0.05), Color(0.35, 0.24, 0.24), Vector3(0, 0.02, -0.24 + 0.14 * i), true))
			h.add_child(Fx.ball(Vector3(0.24, 0.16, 0.24), Color(0.92, 0.16, 0.2), Vector3(0.16, 0.04, 0.24)))
	return _quiet(o)
static func _bond(what: String) -> Node3D:   # made for a champion one step across; stretched to fit
	var o := Node3D.new(); var c: Color = TONES[what]
	match what:
		"ice", "stone": for i in 8: var a := TAU * i / 8.0; var h := 0.62 + 0.28 * (i % 3); var s := Fx.cone(Vector3(0.46, h, 0.46), c.darkened(0.1 * (i % 2)), Vector3(cos(a) * 1.15, h * 0.4, sin(a) * 1.15), what == "ice"); s.rotation = Vector3(-0.3 * sin(a), 0, 0.3 * cos(a)); o.add_child(s)
		"silk", "bronze", "water":   # wound round and round
			for i in 3:
				var line := []
				for q in 9: var a := TAU * q / 8.0 + i; line.append([cos(a) * (1.0 - 0.1 * i), 0.16 + 0.24 * i + 0.09 * sin(a * 2.0 + i), sin(a) * (1.0 - 0.1 * i), 0.15, 0.15])
				o.add_child(Fx.limb(line, c.lightened(0.12 * (i % 2)), true, true))
			if what != "water": for i in 5: var a := TAU * i / 5.0; o.add_child(Fx.limb([[cos(a) * 0.9, 0.55, sin(a) * 0.9, 0.09, 0.09], [cos(a) * 1.25, 0.2, sin(a) * 1.25, 0.09, 0.09], [cos(a) * 1.7, 0.03, sin(a) * 1.7, 0.09, 0.09]], c, true))
		_:
			for i in 7:
				var a := TAU * i / 7.0; var h := Node3D.new(); o.add_child(h); h.position = Vector3(cos(a), 0, sin(a)) * 1.12; h.rotation.y = -a; var s := 0.85 + 0.2 * (i % 3)
				h.add_child(Fx.limb([[0.12, -0.1, 0, 0.24, 0.24], [0.1, 0.4 * s, 0.05, 0.19, 0.19], [-0.14, 0.78 * s, 0.14, 0.13, 0.13], [-0.3, 0.62 * s, 0.24, 0.06, 0.06]], c.darkened(0.12 * (i % 2))))
				if what == "vine": var l := Fx.cut("leaf", Vector3(0.24, 0.06, 0.4), Color(0.5, 0.78, 0.35), Vector3(0.1, 0.5 * s, 0.2), false); l.rotation.y = i; h.add_child(l)
	return _quiet(o)
static func _husk(hero: String) -> Node3D:   # nobody there to hit, only what they are made of, whirling where they stood
	var o := Node3D.new(); var w: Array = HUSKS[hero] if HUSKS.has(hero) else Bursts._own(hero); for i in 12: o.add_child(Gifts.piece(w[0], w[1], w[2]))
	return _quiet(o)
func _get_sign(n: String, make: Callable) -> Node3D:
	if not made.has(n): made[n] = make.call(); add_child(made[n]); k[n] = 0.0
	return made[n]
func tick(f: Fighter, dt: float) -> void:
	t += dt; var b := f.b; var ok := b.alive and not (f.foe and b.has("hide")); var top := ""; var bond := ""
	if ok:
		for n in HEAD: if b.has(n): top = n; break
		if b.has("root"):
			var by: int = b.st.root.by; bond = "bond_" + str(HOLDS.get(f.view.sim.bodies[by].hero, "vine") if by >= 0 and by < f.view.sim.bodies.size() else "vine")
	var husk := ""
	if ok and b.has("ghost"):
		var by: int = b.st.ghost.by; husk = "husk_" + (f.view.sim.bodies[by].hero if by >= 0 and by < f.view.sim.bodies.size() else b.hero); _get_sign(husk, _husk.bind(husk.trim_prefix("husk_")))
	if top: _get_sign(top, _sign.bind(top))
	if bond: _get_sign(bond, _bond.bind(bond.trim_prefix("bond_")))
	lift = lerpf(lift, 0.0 if top == "" else 0.95 if top in ["fear", "silence", "sleep", "blind", "wither", "pact"] else 0.75, minf(1.0, dt * 10.0))
	for n: String in made:
		var on := n == top or n == bond or n == husk; var o: Node3D = made[n]; k[n] = move_toward(k[n], 1.0 if on else 0.0, dt * (8.0 if on else 6.0)); o.visible = k[n] > 0.01
		if not o.visible: continue
		var much: float = k[n] * (1.0 + 0.25 * sin(minf(k[n], 1.0) * PI)); var st: Dictionary = b.st.get("root" if n == bond else "ghost" if n == husk else n, {})
		if st and st.t < 0.35: much *= 0.8 + 0.2 * sin(st.t * 45.0)   # about to let go
		if n.begins_with("bond_"):
			var wide := b.r + 0.16; o.scale = Vector3(wide, 0.9, wide) * maxf(much, 0.01); o.position.y = -f.height; continue
		if n.begins_with("husk_"):
			o.position.y = -f.height; o.scale = Vector3.ONE; var tall: float = b.d.h * Fighter.BIG
			for i in o.get_child_count():
				var h: Node3D = o.get_child(i); var a := t * (5.0 + 0.5 * (i % 3)) + TAU * i * 0.382; var up := fmod(i * 0.29 + t * 0.35, 1.0); var r := (b.r + 0.5) * (0.75 + 0.35 * sin(up * PI)) * (2.0 - minf(k[n], 1.0))
				h.position = Vector3(cos(a) * r, 0.15 + up * tall * 1.05, sin(a) * r); h.rotation = Vector3(0.6, -a, t * 3.0 + i); h.scale = Vector3.ONE * maxf(0.01, k[n]) * (0.55 + 0.55 * sin(up * PI))
			continue
		o.position.y = _crown(f) + (0.28 if n in ["fear", "silence", "blind", "wither", "pact"] else 0.0); o.scale = Vector3.ONE * maxf(much, 0.01) * 0.85
		for i in o.get_child_count():
			var h: Node3D = o.get_child(i); var a := t * 3.2 + TAU * i / o.get_child_count()
			match n:
				"brittle": h.position = Vector3(cos(a) * 0.55, 0.05 * sin(t * 9.0 + i), sin(a) * 0.55); h.rotation = Vector3(-PI / 2, -a, 0); h.scale = Vector3.ONE * (0.8 + 0.12 * sin(t * 11.0 + i * 2.0))
				"stun", "charm", "lure":
					h.position = Vector3(cos(a) * 0.62, 0.1 * sin(a * 2.0 + t) + (0.12 * sin(t * 5.0 + i) if n != "stun" else 0.0), sin(a) * 0.62); h.rotation = Vector3(-0.7 if n == "charm" else 0.7, (PI if n == "charm" else 0.0) + 0.2 * sin(t * 4.0 + i), 0) if n != "stun" else Vector3(0.6, t * 3.0, 0)
				"sleep": var q := fmod(t * 0.45 + i / 3.0, 1.0); h.position = Vector3(0.25 + 0.55 * q, 1.1 * q, -0.1); h.rotation = Vector3(-0.6, 0, 0.2 * sin(t * 2.0 + i)); h.scale = Vector3.ONE * (0.55 + 0.75 * q) * minf(1.0, (1.0 - q) * 5.0) * minf(1.0, q * 6.0 + 0.02)
				"fear": h.position = Vector3((i - 1) * 0.5 + 0.05 * sin(t * 43.0 + i * 2.0), 0.12 * (1 - absi(i - 1)) + 0.05 * sin(t * 37.0 + i), 0); h.rotation.z = (1 - i) * 0.35
				_: h.position.y = 0.05 * sin(t * 4.0)
static func _crown(f: Fighter) -> float: return f.crown if f.crown > 0.0 else f.b.d.h * Fighter.BIG
