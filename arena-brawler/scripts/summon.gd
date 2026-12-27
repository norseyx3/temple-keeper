class_name Summon extends Node3D
## Creatures that run at people: each kind has its own body, its own way of moving and its own mark where it bites.
const KINDS := {
	"hound": {}, "wolf": {}, "ghosthound": {}, "rider_night": {}, "rider_sun": {}, "poodle": {}, "boar": {},
	"king": {"high": 1.0},                         # Sun Wukong's little kings run on the floor, one after another
	"troupe": {"high": 1.3},                       # Hun Batz's howlers bound through the air and leap from foe to foe
	"spider": {}, "scarab": {}, "bat": {}, "eagle": {}, "butterfly": {}, "cat": {}, "rabbit": {},
	"stoneling": {}, "goose": {}, "coach": {}, "lion": {}, "mushussu": {}, "scorp": {}, "bullman": {}, "fishman": {}, "bull": {}, "viper": {}, "stormcrow": {}, "xiuhcoatl": {}, "doe": {}, "nightowl": {}, "imp": {}, "pointer": {}, "stag": {}, "trumpeter": {}, "magpie": {}, "swanpair": {},
	"mau": {}, "raven": {}, "redwyrm": {}, "whitewyrm": {}}
const FLOOR := -0.95                            # thrown things fly this high above the ground
var kind := ""
var t := 0.0
var legs: Array[Node3D] = []
var wings: Array[Node3D] = []
var flaps: Array = []                           # wings that hang from a shoulder
var ball: Node3D
var silk: MeshInstance3D
var from := Vector3.INF                         # where it set out
var drip := 0.0

static func make(look: String) -> Node3D:
	if not KINDS.has(look): return Fx.shot(look)
	var s := Summon.new(); s.kind = look; s._build(); return s

func _build() -> void:
	t = randf() * 2.0
	if Fx.off: return
	var own := Art.prop("shot_" + kind)
	match kind:
		"king", "troupe":
			if own: add_child(own); return
			var hero := "wukong" if kind == "king" else "hun_batz"; var x := Art.model(hero); if x == null: return
			add_child(x); var d: Dictionary = Heroes.DATA[hero]; x.scale = Vector3.ONE * KINDS[kind].high / (d.top / 16.0)
			var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false)
			if ap:
				for c in ap.get_animation_list():
					if String(c).ends_with("walk" if kind == "king" else "jump"): ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR; ap.play(c, -1, 2.4)
		"spider":
			if own: add_child(own)
			else: _spider()
			silk = Fx.block(Vector3(0.05, 0.03, 1.0), Color(0.95, 0.92, 1), Vector3.ZERO, true); silk.top_level = true; add_child(silk)
		"scarab":
			if own: add_child(own)
			else:
				var b := Fx.shot("scarab"); b.scale = Vector3.ONE * 1.25; b.position = Vector3(0, -0.62, 0.3); add_child(b)
				ball = Node3D.new(); ball.position = Vector3(0, -0.55, -0.38); add_child(ball)
				ball.add_child(Fx.ball(Vector3.ONE * 0.58, Color(1, 0.66, 0.28))); for q in [[0.2, 0.9], [1.9, -0.5], [3.4, 0.6], [4.8, -0.9]]: ball.add_child(Fx.ball(Vector3.ONE * 0.2, Color(1, 0.86, 0.45), Vector3(cos(q[0]) * cos(q[1]), sin(q[1]), sin(q[0]) * cos(q[1])) * 0.23))   # rolled sun, lumpy
		_:
			var b := Fx.shot(kind); add_child(b)
			for w in b.find_children("wing*", "Node3D", true, false): flaps.append(w)
			if kind in Beasts.RUNS: for l in b.find_children("leg*", "Node3D", true, false): legs.append(l)
			if kind in ["bat", "eagle", "butterfly"]: b.scale = Vector3.ONE * (1.35 if kind == "bat" else 1.15); wings = _pairs(b)

func _pairs(b: Node3D) -> Array[Node3D]:   # everything well off the middle is wing
	var out: Array[Node3D] = []
	for c in b.get_children(): if c is Node3D and absf(c.position.x) > 0.15: c.set_meta("at", c.position); c.set_meta("tilt", c.rotation.z); out.append(c)
	return out

func _spider() -> void:   # as wide as a shield, low, violet, with the red hourglass on her back
	var dark := Color(0.2, 0.12, 0.27); var y := -0.58
	add_child(Fx.ball(Vector3(0.34, 0.27, 0.34), dark.lightened(0.12), Vector3(0, y, -0.18), false))
	add_child(Fx.ball(Vector3(0.6, 0.52, 0.66), dark, Vector3(0, y + 0.1, 0.26), false))
	for s in [0, 1]: var g := Fx.cut("petal", Vector3(0.24, 0.06, 0.2), Color(1, 0.25, 0.35), Vector3(0, y + 0.345, 0.18 + 0.16 * s)); g.rotation = Vector3(0.12 - 0.24 * s, PI * (1 - s), 0); add_child(g)
	for s in [-1, 1]:
		add_child(Fx.ball(Vector3(0.09, 0.09, 0.07), Color(0.95, 0.75, 1), Vector3(0.08 * s, y + 0.05, -0.34), true))
		for i in 4:
			var leg := Node3D.new(); leg.position = Vector3(0.12 * s, y + 0.04, -0.2 + i * 0.13); leg.rotation.y = s * (0.75 - i * 0.5); leg.set_meta("turn", leg.rotation.y); leg.set_meta("way", s); add_child(leg); legs.append(leg)
			var up := Fx.rod(Vector3(0.08, 0.46, 0.08), Color(0.72, 0.42, 0.95), Vector3(0.2 * s, 0.13, 0), true); up.rotation.z = (0.62 - PI * 0.5) * s; leg.add_child(up)
			var down := Fx.rod(Vector3(0.07, 0.5, 0.07), dark.lightened(0.25), Vector3(0.44 * s, 0.03, 0)); down.rotation.z = 0.3 * s; leg.add_child(down)

func step(dt: float, id: int) -> void:
	t += dt; var beat := t + id * 0.37
	match kind:
		"king": position = Vector3(sin(beat * 9.0) * 0.12, FLOOR, 0)
		"troupe":
			var k := fmod(beat * 1.9, 1.0); position.y = FLOOR + 4.0 * k * (1.0 - k) * 1.15; rotation.x = lerpf(0.45, -0.45, k)
			drip -= dt
			if drip <= 0.0 and is_visible_in_tree(): drip = 0.12; Fx.blot(get_parent().get_parent(), global_position * Vector3(1, 0, 1) + Vector3(0, 0.08, 0), 0.22, Color(0.1, 0.5, 0.42), 0.6)
		"spider":
			position.x = signf(sin(beat * 13.0)) * minf(1.0, absf(sin(beat * 13.0)) * 1.6) * 0.16
			for i in legs.size(): var l := legs[i]; var s := sin(beat * 34.0 + (i % 2) * PI); l.rotation.y = l.get_meta("turn") + s * 0.3; l.rotation.z = maxf(0.0, s * float(l.get_meta("way"))) * 0.35
			if silk and is_inside_tree():
				var here := global_position + Vector3(0, FLOOR + 0.35, 0)
				if from == Vector3.INF: from = here
				var by := here - from; silk.visible = by.length() > 0.3 and is_visible_in_tree()
				if silk.visible: silk.global_transform = Transform3D(Basis.looking_at(by, Vector3.UP).scaled_local(Vector3(1, 1, by.length())), (here + from) * 0.5)
		"scarab": if ball: ball.rotation.x -= dt * 14.0
		"bat": position.y = 0.45 + sin(beat * 7.0) * 0.3
		"eagle": position.y = 0.35 + sin(beat * 3.0) * 0.1
		"butterfly": position.y = 0.2 + sin(beat * 12.0) * 0.25
		"cat", "rabbit": var h := absf(sin(beat * (7.0 if kind == "rabbit" else 9.0))); position.y = (0.8 if kind == "rabbit" else 0.35) * h - (0.5 if kind == "rabbit" else 0.0)
		"xiuhcoatl": rotation.y = 0.3 * sin(beat * 11.0); position = Vector3(0.14 * sin(beat * 11.0 + 1.0), 0.12 * sin(beat * 7.0), 0)
		"mau": var h := absf(sin(beat * 9.0)); position.y = 0.3 * h - 0.35; rotation.x = 0.3 * cos(beat * 9.0)
		"redwyrm", "whitewyrm": position.y = 0.55 + 0.18 * sin(beat * 4.0); rotation.z = 0.12 * sin(beat * 3.0)
		"nightowl", "imp", "magpie", "swanpair", "raven": position.y = (0.25 if kind != "imp" else 0.1) + 0.12 * sin(beat * 8.0); rotation.z = 0.1 * sin(beat * 5.0)
		"viper": rotation.y = 0.35 * sin(beat * 13.0); position.x = 0.12 * sin(beat * 13.0 + 1.0)
		"stormcrow": position.y = 0.3 + 0.15 * sin(beat * 6.0); rotation.z = 0.2 * sin(beat * 5.0)
	if kind != "spider" and legs:   # they run: opposite legs together, the body bounding over them
		var pace := 9.0 if kind in ["bull", "coach", "stag", "trumpeter", "boar", "hound", "wolf", "rider_night", "rider_sun"] else 14.0; position.y = absf(sin(beat * pace)) * (0.16 if kind != "coach" else 0.04); rotation.x = 0.06 * sin(beat * pace * 2.0)
		for l in legs: l.rotation.x = sin(beat * pace + (PI if int(l.get_meta("leg", 0)) % 2 else 0.0)) * 0.75
	for w in flaps: w.rotation.z = sin(beat * {"imp": 34.0, "magpie": 24.0, "swanpair": 9.0, "raven": 17.0, "redwyrm": 8.0, "whitewyrm": 8.0}.get(kind, 13.0)) * 0.7 * float(w.get_meta("side"))
	for w in wings:
		var a := sin(beat * (24.0 if kind != "eagle" else 9.0)) * 0.6; var at: Vector3 = w.get_meta("at"); var s := signf(at.x)
		w.position.y = at.y + absf(at.x) * a; w.rotation.z = w.get_meta("tilt") + a * s

static func bite(m: Node3D, look: String, at: Vector3) -> bool:   # what is left where it ended
	var low := Vector3(at.x, 0.08, at.z)
	match look:
		"spider": var w := Fx.web(0.85); m.add_child(w); w.position = low; var tw := w.create_tween(); tw.tween_interval(0.85); tw.tween_property(w, "scale", Vector3.ONE * 0.05, 0.25).set_ease(Tween.EASE_IN); tw.tween_callback(w.queue_free); Fx.burst(m, at, Color(0.75, 0.45, 1), 10, 3.0, 0.1)
		"troupe": Fx.blot(m, low, 0.9, Color(0.1, 0.5, 0.42), 1.4); Fx.burst(m, at, Color(0.3, 0.95, 0.7), 16, 5.0, 0.15)
		"king": Fx.burst(m, at, Color(1, 0.85, 0.4), 18, 4.0, 0.12)   # a puff of fur
		"scarab": Fx.burst(m, at, Color(1, 0.7, 0.3), 14, 4.5, 0.14)
		"bull": Fx.quake(m, low, 1.4, Color(0.5, 0.5, 0.7)); Fx.burst(m, at, Color(1, 0.85, 0.5), 30, 8.0, 0.2)
		"coach": Fx.burst(m, at, Color(0.4, 0.9, 0.4), 24, 5.0, 0.16)   # gone, as if it had never been
		"stoneling": Fx.burst(m, at, Color(0.55, 0.53, 0.48), 14, 5.0, 0.2)
		"goose": Fx.petals(m, at, Color(1, 1, 0.96), 16)
		"raven": Fx.petals(m, at, Color(0.2, 0.28, 0.3), 8)
		"swanpair", "magpie", "nightowl": Fx.petals(m, at, Color(1, 1, 1) if look != "nightowl" else Color(0.45, 0.25, 0.35), 18)
		"trumpeter": Fx.burst(m, at, Color(1, 0.82, 0.35), 22, 6.0, 0.16)
		"lion", "doe", "stag", "pointer", "imp", "xiuhcoatl", "mushussu", "scorp", "bullman", "fishman": Fx.burst(m, at, Fx.LOOK_COL.get(look), 16, 5.0, 0.15)
		_: return false
	return true
