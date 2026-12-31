class_name Spectacle extends Node3D
## The scene each ultimate makes, so that no two are taken for each other and what they do can be read from what stands there.
## Three ways in: use() when it is let go, around whoever did it; ground() for what stays on the floor; land() where something comes down.
const LONG := {"persephone": 1.6, "tuer_shen": 1.8, "medusa": 2.0, "pythia": 4.0, "siren": 2.4, "poseidon": 1.5, "horus": 1.3, "heimdall": 1.3, "achilles": 5.0, "polyphemus": 7.0, "atalanta": 5.5, "patroclus": 6.0,
	"raijin": 4.3, "zeus": 4.4, "set": 3.7, "chang_e": 1.6, "hephaestus": 3.6, "ra": 3.4, "charon": 1.0, "uriel": 3.65, "itztlacoliuhqui": 3.2, "morana": 6.0, "fafnir": 3.1, "xiuhtecuhtli": 1.5, "itzpapalotl": 2.3, "lilith": 3.2, "caer_ibormeith": 1.6, "geshtinanna": 2.2, "arthur": 6.0, "galahad": 2.2, "lancelot": 2.7, "gawain": 2.3, "bastet": 2.6, "cu_chulainn": 1.9, "caeneus": 3.2, "enkidu": 1.5, "riastrad": 1.2}   # as long as it lasts
const FOLLOW := ["pythia", "achilles", "polyphemus", "atalanta", "patroclus", "raijin", "zeus", "set", "chang_e", "hephaestus", "ra", "charon", "uriel", "itztlacoliuhqui", "fafnir", "itzpapalotl", "lilith", "arthur", "lancelot", "gawain", "bastet", "cu_chulainn", "caeneus", "enkidu"]
const GROUND := ["flower_war", "xibalba", "ten_suns", "dragons", "bats", "storm", "courses", "walpurgis", "roads", "triple", "snowfall", "drip", "river", "current", "spring", "hut", "boil", "stonearmy", "barley", "hills", "ride", "hoard", "embers", "hearth", "market", "hours", "ages", "epic", "lake", "fold", "maelstrom", "moonpool", "styx", "towel", "venom", "grave", "wind", "thunderhead", "seidr", "inkwell", "mortar", "sandstorm", "cellar", "forge", "noonday", "firstlight", "bed", "garland", "thaw", "vapours", "tartarus"] + Court.GROUND
const CELLS := "vec2 u = q * %.1f; vec2 iu = floor(u); vec2 fu = fract(u); float m1 = 9.0; float m2 = 9.0; float id = 0.0; vec2 to = vec2(0.0); for (int i = 0; i < 9; i++) { vec2 g = vec2(float(i - 3 * (i / 3)) - 1.0, float(i / 3) - 1.0); vec2 z = iu + g; vec2 o = fract(sin(vec2(dot(z, vec2(127.1, 311.7)), dot(z, vec2(269.5, 183.3)))) * 43758.5); vec2 r = g + o - fu; float l = length(r); if (l < m1) { m2 = m1; m1 = l; id = o.x; to = r; } else if (l < m2) m2 = l; } float edge = m2 - m1; "   # uneven tiles for paint(): edge is how far it is to the next one, id a number of its own, to the way to its middle
const LANDS := ["written", "tapestry", "noon", "sunrise", "peak", "newfire"]
var kind := ""
var life := 1.0
var t := 0.0
var rad := 3.0
var man: Fighter
var parts: Array = []                           # [node, where it belongs in the pattern]
var heads: Array = []                           # [node, the fighter it hangs over]
var next := 0.0
var count := 0
var made := false                              # Court built it, and moves it

func wind_down() -> void: life = minf(life, t + 0.35)   # called off
static func use(v: Node3D, f: Fighter, men: Array, mighty := false) -> void:
	if Fx.off or not LONG.has(f.b.hero): return
	var s := Spectacle.new(); s.kind = f.b.hero; s.life = LONG[s.kind]; s.rad = f.b.abil.f.get("rad", 2.0); s.man = f; v.add_child(s); s.position = Vector3(f.position.x, 0, f.position.z); s.rotation.y = Fighter.yaw_of(f.b.face) if s.kind in ["itztlacoliuhqui", "achilles", "hephaestus", "patroclus", "ra", "charon", "uriel", "fafnir", "lancelot", "gawain"] else 0.0; if mighty: s.scale = Vector3.ONE * 1.2; s.life *= 1.15   # as far as it really reaches from both bars
	s._build(men)
	if s.get_meta("wide", 0.0) >= 2.0 and v is View: s.add_child(Fx.edge_of(s.get_meta("wide"), v.team_col(f.b.team), not v.kin(f.b.team), {}))   # whose it is, as with every other patch of ground
static func ground(look: String, r: float) -> Node3D:
	var s := Spectacle.new(); s.kind = look; s.rad = r; s.life = INF
	if not Fx.off: s._build([])
	return s
static func land(m: Node3D, at: Vector3, r: float, what: String) -> void:
	if Fx.off: return
	var s := Spectacle.new(); s.kind = what; s.rad = r; s.life = {"written": 1.6, "tapestry": 2.1, "noon": 1.3, "sunrise": 1.8, "peak": 1.35, "newfire": 1.5}[what]; m.add_child(s); s.global_position = at; s._build([])

static func bill(m: Node3D, at: Vector3) -> void:   # a contract falls due: the sheet over their head burns up
	if Fx.off: return
	var n := Fx.shot("deed"); m.add_child(n); n.position = at + Vector3.UP * 2.6; n.rotation.x = 1.2; n.scale = Vector3.ONE * 1.7; var tw := n.create_tween(); tw.tween_property(n, "position:y", at.y + 0.9, 0.22).set_ease(Tween.EASE_IN); tw.tween_callback(func(): Fx.burst(m, at + Vector3.UP, Color(1, 0.3, 0.2), 22, 7.0, 0.18); n.queue_free())

# ---- small things to build with
func bit(size: Vector3, c: Color, at := Vector3.ZERO, lit := true, to: Node3D = null) -> MeshInstance3D:
	var b := Fx.block(size, c, at, lit); (to if to else self).add_child(b); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return b
func own(m: MeshInstance3D, to: Node3D = null) -> MeshInstance3D:   # the same for a thing with a shape of its own (Fx.cut, ball, cone, drip, hoop)
	(to if to else self).add_child(m); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
func fire(size: Vector3, c: Color, to: Node3D = null) -> Node3D:   # a tongue of flame, point up
	var h := Node3D.new(); (to if to else self).add_child(h); own(Fx.drip(Vector3(size.x, size.z, size.y), c), h).rotation.x = PI / 2; own(Fx.drip(Vector3(size.x, size.z, size.y) * 0.55, c.lightened(0.5), Vector3(0, -size.y * 0.14, size.z * 0.24)), h).rotation.x = PI / 2; return h
func put(n: Node3D, k: Variant = 0) -> Node3D:
	if n is MeshInstance3D and not n.scale.is_equal_approx(Vector3.ONE):
		var h := hub()
		if n.get_parent(): n.get_parent().remove_child(n)
		h.add_child(n); n = h                      # such a shape keeps its size in its scale, which step() is about to use
	if n.get_parent() == null: add_child(n)
	parts.append([n, k]); return n
func lump(d: float, c: Color, at := Vector3.ZERO, lit := true) -> Node3D: var n := hub(at); own(Fx.ball(Vector3.ONE * d, c, Vector3.ZERO, lit), n); return n   # a ball whose holder may be stretched
func hub(at := Vector3.ZERO) -> Node3D: var n := Node3D.new(); add_child(n); n.position = at; return n
func about(i: int, n: int, r: float, y := 0.0) -> Vector3: var a := TAU * i / n; return Vector3(cos(a) * r, y, sin(a) * r)
func paint(r: float, code: String, a := Color.WHITE, b := Color.WHITE) -> MeshInstance3D:   # a picture on the floor, in pixels; code sets c (colour) and k (how solid) from q, d and w
	var m := ShaderMaterial.new(); m.shader = Fx._shader("floor_" + kind, "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never; uniform vec4 a : source_color; uniform vec4 b : source_color; uniform float t = 0.0; uniform float left = 1.0;
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float w = atan(q.y, q.x); vec3 c = a.rgb; float k = 0.0; " + code + " ALBEDO = c; ALPHA = clamp(k * min(1.0, left * 4.0), 0.0, 1.0); }")
	m.set_shader_parameter("a", a); m.set_shader_parameter("b", b); var n := Fx._flat(r, m); n.position.y = 0.09; add_child(n); set_meta("floor", m); set_meta("wide", r); return n
func rad_of() -> float: return man.b.abil.f.get("reach", 5.0) if is_instance_valid(man) else 5.0
func swim() -> Node3D:   # a swan on the water, wings shut
	var h := hub(); var w0 := Color(0.82, 0.88, 0.98)
	own(Fx.limb([[0, 0.24, -0.42, 0.24, 0.24], [0, 0.26, -0.1, 0.52, 0.4], [0, 0.3, 0.3, 0.46, 0.36], [0, 0.42, 0.66, 0.08, 0.06]], w0), h)
	for s in [-1, 1]: own(Fx.limb([[0.2 * s, 0.4, -0.22, 0.1, 0.18], [0.27 * s, 0.46, 0.12, 0.12, 0.3], [0.16 * s, 0.56, 0.56, 0.04, 0.06]], Color(0.92, 0.96, 1)), h)
	own(Fx.limb([[0, 0.3, -0.36, 0.2, 0.2], [0, 0.55, -0.52, 0.13, 0.13], [0, 0.82, -0.42, 0.11, 0.11], [0, 0.98, -0.5, 0.18, 0.17], [0, 0.95, -0.62, 0.1, 0.1]], w0), h); own(Fx.limb([[0, 0.95, -0.62, 0.1, 0.07], [0, 0.91, -0.78, 0.04, 0.03]], Color(1, 0.6, 0.2), true), h); return h
func flower(c: Color, s := 1.0) -> Node3D:
	var n := Node3D.new(); n.scale = Vector3.ONE * s
	for i in 5: var p := own(Fx.cut("petal", Vector3(0.34, 0.12, 0.42), c if i % 2 else c.lightened(0.2), about(i, 5, 0.25, 0.42)), n); p.rotation = Vector3(0, -TAU * i / 5 - PI / 2, 0)
	own(Fx.ball(Vector3(0.22, 0.16, 0.22), Color(1, 0.85, 0.35), Vector3(0, 0.46, 0)), n); bit(Vector3(0.07, 0.42, 0.07), Color(0.35, 0.62, 0.3), Vector3(0, 0.2, 0), false, n); return n
func sun(r: float, c := Color(1, 0.72, 0.25)) -> Node3D:
	var n := Node3D.new()
	own(Fx.ball(Vector3.ONE * r * 1.8, c), n); own(Fx.ball(Vector3(1.4, 0.5, 1.4) * r, c.lightened(0.4), Vector3(0, r * 0.68, 0)), n)
	for i in 10: var a := TAU * i / 10; var y := own(Fx.cut("leaf", Vector3(r * (0.42 if i % 2 else 0.3), r * 0.25, r * (0.95 if i % 2 else 0.6)), c.lightened(0.35), Vector3(cos(a), 0, sin(a)) * r * (1.45 if i % 2 else 1.3)), n); y.rotation.y = -a - PI / 2
	return n
func hang(men: Array, foes: bool, make: Callable) -> void:   # something over the head of everyone it reached
	for f: Fighter in men:
		if f.b.alive and f.visible and (f.b.team != man.b.team) == foes and f.b.pos.distance_to(man.b.pos) < rad + f.b.r and f != man: var n: Node3D = make.call(f); add_child(n); n.top_level = true; heads.append([n, f])
func ghost(model: String, high: float, c: Color) -> Node3D:   # someone else's shape, see-through
	var x := Art.model(model); if x == null: return Node3D.new()
	x.scale = Vector3.ONE * high / (Heroes.DATA[model].top / 16.0)
	for i: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false): i.material_override = Fx.spirit(Color(c, minf(1.0, c.a * 1.45)), i.mesh); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return x

# ---- each scene
func _build(men: Array) -> void:
	if Court.scene(self, men): made = true; _process(0.0); return
	match kind:
		# --- around you, for a while
		"flower_war":   # two rings of petals run against each other, and flowers stand where they pass
			for i in 44: put(own(Fx.cut("petal", Vector3(0.28, 0.12, 0.44), [Color(1, 0.45, 0.6), Color(1, 0.68, 0.35), Color(1, 0.85, 0.9)][i % 3])), i)
			for i in 9: add_child(flower([Color(1, 0.4, 0.55), Color(1, 0.62, 0.3), Color(0.95, 0.5, 0.95)][i % 3], 1.5)); get_child(-1).position = about(i, 9, rad * 0.9)
		"ten_suns":
			for i in 10: put(sun(0.42, Color(1, 0.66 + 0.02 * i, 0.22)), i)
			paint(rad, "k = step(0.86, d) * step(d, 0.98) * step(0.0, sin(w * 30.0 + t * 4.0)) * 0.8 + step(d, 0.86) * 0.16 * step(0.6, sin(d * 24.0 - t * 6.0)); c = mix(a.rgb, b.rgb, step(0.0, sin(w * 10.0)));", Color(1, 0.6, 0.2), Color(1, 0.9, 0.5))
		"storm":
			for i in 18: var p := hub(about(i, 18, rad * (0.92 + 0.1 * (i % 2)), 2.0)); p.rotation.y = i * 1.3; own(Fx.cumulus(Vector3(2.1, 1.75, 1.8) * (0.9 + 0.1 * (i % 3)), Color(0.27, 0.29, 0.42).lightened(0.08 * (i % 3)), Vector3.ZERO, i), p)
			for i in 18: put(get_child(i), i)
			paint(rad, "k = step(0.8, sin(q.x * 9.0 + t) * sin(q.y * 9.0 - t * 1.4)) * 0.4 * step(d, 0.95);", Color(0.6, 0.8, 1))
		"bats":
			for i in 26: var b := Fx.shot("bat"); b.scale = Vector3.ONE * (1.1 + 0.5 * fmod(i * 0.37, 1.0)); put(b, i)
			paint(rad, "k = step(0.62, fract(w / 6.2832 * 3.0 + d * 1.3 - t * 0.7)) * 0.4 * step(d, 0.95) * step(0.25, d);", Color(0.45, 0.06, 0.12))
		# --- on the floor
		"xibalba":   # ribs close over it, and the skull looks out of the middle
			for i in 10:
				var r := hub(about(i, 10, rad * 0.92)); r.rotation.y = -TAU * i / 10
				own(Fx.limb([[0, -0.1, 0, 0.42, 0.42], [0.12, 0.8, 0, 0.34, 0.3], [-0.12, 1.6, 0, 0.3, 0.26], [-0.7, 2.15, 0, 0.2, 0.18], [-1.15, 2.2, 0, 0.05, 0.05]], Color(0.92, 0.88, 0.75)), r); put(r, i)
			var h := hub(); put(h, -1); own(Fx.ball(Vector3(1.6, 1.3, 1.5), Color(0.9, 0.87, 0.74), Vector3(0, 0.8, 0), false), h); own(Fx.ball(Vector3(1.0, 0.62, 0.9), Color(0.82, 0.78, 0.64), Vector3(0, 0.25, 0.4), false), h); for s in [-1, 1]: own(Fx.ball(Vector3(0.44, 0.46, 0.3), Color(0.12, 0.08, 0.1), Vector3(0.33 * s, 0.82, 0.62), false), h); own(Fx.ball(Vector3(0.24, 0.24, 0.2), Color(0.55, 1, 0.35), Vector3(0.33 * s, 0.82, 0.74)), h)
			paint(rad, "float j = step(0.55, sin(w * 5.0 + d * 6.0 - t * 1.5)); c = mix(a.rgb, b.rgb, j); k = step(d, 0.95) * (0.62 + 0.15 * j);", Color(0.07, 0.03, 0.1), Color(0.22, 0.3, 0.1))
		"dragons":   # nine of them, heads to the middle, breathing in
			for i in 9:
				var dr := hub(about(i, 9, rad * 0.88)); dr.rotation.y = -TAU * i / 9 + PI / 2; put(dr, i)   # its nose points north, which is now the middle
				var spine := []; for k in 6: spine.append([0.24 * sin(k * 1.4), 0.75 + 0.3 * cos(k * 1.1), 0.42 * k - 0.12, 0.46 - 0.07 * k, 0.42 - 0.065 * k])
				own(Fx.limb(spine, Color(0.92, 0.25, 0.15)), dr); for k in 5: own(Fx.cut("leaf", Vector3(0.16, 0.1, 0.36), Color(1, 0.75, 0.25), Vector3(0.24 * sin(k * 1.4), 0.98 + 0.3 * cos(k * 1.1) - 0.03 * k, 0.42 * k)), dr).rotation.x = -0.9
				own(Fx.ball(Vector3(0.6, 0.48, 0.66), Color(1, 0.72, 0.24), Vector3(0, 1.1, -0.4), false), dr); own(Fx.ball(Vector3(0.4, 0.26, 0.5), Color(1, 0.82, 0.4), Vector3(0, 1.02, -0.74), false), dr); own(Fx.ball(Vector3(0.34, 0.12, 0.44), Color(1, 0.4, 0.15), Vector3(0, 0.86, -0.66)), dr)
				for x in [-1, 1]: own(Fx.limb([[0.16 * x, 1.26, -0.3, 0.12, 0.12], [0.26 * x, 1.52, -0.12, 0.09, 0.09], [0.24 * x, 1.7, 0.12, 0.03, 0.03]], Color(1, 0.95, 0.7)), dr); own(Fx.ball(Vector3.ONE * 0.12, Color(0.12, 0.06, 0.08), Vector3(0.2 * x, 1.2, -0.62)), dr)
			paint(rad, "float j = fract(d * 3.0 + t * 1.2 + 0.12 * sin(w * 9.0)); c = mix(a.rgb, b.rgb, step(0.6, j)); k = step(d, 0.8) * (0.3 + 0.4 * step(0.6, j));", Color(0.75, 0.16, 0.05), Color(1, 0.75, 0.2))
		"courses":   # the sun, the moon and seven stars, each on a road of its own
			put(sun(0.36), 0); put(Fx.shot("moon"), 1); for i in 7: var s := hub(); for z in 3: own(Fx.cut("leaf", Vector3(0.16, 0.14, 0.52), Color(1, 0.96, 0.8)), s).rotation.y = z * PI / 3; put(s, i + 2)
			paint(rad, "float r1 = step(abs(d - 0.93), 0.02) + step(abs(d - 0.66), 0.02) + step(abs(d - 0.42), 0.02); k = r1 * step(-0.3, sin(w * 20.0)) * 0.7;", Color(1, 0.85, 0.55))
		"roads":   # three paved roads, a lantern post at the end of each, a flame where they meet
			for i in 3:
				var a := TAU * i / 3; var h := hub(); h.rotation.y = -a; bit(Vector3(0.18, 1.5, 0.18), Color(0.35, 0.28, 0.4), Vector3(rad * 0.93, 0.75, 0), false, h); bit(Vector3(0.36, 0.42, 0.36), Color(0.85, 0.45, 1), Vector3(rad * 0.93, 1.6, 0), true, h); bit(Vector3(0.18, 0.24, 0.4), Color(1, 0.88, 0.5), Vector3(rad * 0.93, 1.58, 0), true, h)
			put(Fx.shot("brand"), 0)
			paint(rad, "float o = 9.0; float along = 0.0; for (int i = 0; i < 3; i++) { float z = 2.0944 * float(i); vec2 u = vec2(cos(z), sin(z)); float x = dot(q, u); float y = abs(q.x * u.y - q.y * u.x); float e = max(max(-x, x - 0.98), y - 0.19); if (e < o) { o = e; along = x; } } float tile = step(0.12, fract(along * 7.0 - t * 1.2)); float side = step(-0.045, o); k = step(o, 0.0) * (0.35 + 0.2 * tile + 0.35 * side); c = mix(a.rgb * (0.7 + 0.3 * tile), b.rgb, side);", Color(0.45, 0.3, 0.6), Color(0.95, 0.75, 1))
		"triple":   # two more of her, looking down the other roads, and the dark moon under all three
			for i in 2: put(ghost("hecate", 2.3, Color(0.8, 0.5, 1, 0.5)), i)
			paint(2.6, "float m = step(d, 0.94) * step(0.62, length(q - vec2(0.24, 0.0))); float r1 = step(0.94, d) * step(d, 0.99); k = m * 0.7 + r1 * step(0.0, sin(w * 18.0 + t * 3.0)) * 0.9; c = mix(a.rgb, b.rgb, m * step(0.8, d));", Color(0.55, 0.3, 0.85), Color(0.95, 0.85, 1))
		"snowfall":   # the floor turns white, snow comes down, and the pines are already there
			for i in 60: put(bit(Vector3.ONE * (0.1 + 0.05 * (i % 3)), Color(1, 1, 1)), i)
			for i in 9:
				var p := hub(about(i, 9, rad * 0.96)); p.scale = Vector3.ONE * (0.85 + 0.2 * (i % 3)); bit(Vector3(0.2, 0.5, 0.2), Color(0.4, 0.3, 0.25), Vector3(0, 0.25, 0), false, p)
				for z in 3: own(Fx.cone(Vector3(1.2 - 0.28 * z, 0.8, 1.2 - 0.28 * z), Color(0.27, 0.52, 0.5), Vector3(0, 0.75 + 0.42 * z, 0)), p); own(Fx.cone(Vector3(0.98 - 0.23 * z, 0.5, 0.98 - 0.23 * z), Color(0.95, 0.99, 1), Vector3(0, 0.95 + 0.42 * z, 0)), p)
			paint(rad, "float n = sin(q.x * 9.0 + 2.0 * sin(q.y * 7.0)) * sin(q.y * 11.0); float g = min(1.0, t * 1.5); k = step(d, g * 0.97) * (0.42 + 0.14 * step(0.3, n)); vec2 h = abs(q); float w6 = abs(mod(w, 1.0472) - 0.5236); float flake = step(d * sin(w6), 0.012) + step(abs(d * cos(w6) - 0.45), 0.012); k += flake * 0.3 * step(d, 0.8); c = mix(a.rgb, b.rgb, step(0.3, n) + flake);", Color(0.72, 0.87, 0.98), Color(1, 1, 1))
		"drip":   # the snake, slung between two posts, and what falls from it
			for s in [-1, 1]: bit(Vector3(0.2, 2.6, 0.2), Color(0.42, 0.34, 0.3), Vector3(rad * 0.8 * s, 1.3, 0), false); bit(Vector3(0.36, 0.24, 0.36), Color(0.9, 0.95, 1), Vector3(rad * 0.8 * s, 2.65, 0))
			for i in 11: var x := -1.0 + i * 0.2; bit(Vector3(rad * 0.18, 0.3, 0.34), Color(0.3, 0.75, 0.35) if i % 2 else Color(0.85, 0.95, 0.35), Vector3(x * rad * 0.8, 2.5 - 0.75 * (1.0 - x * x) + 0.12 * sin(i * 2.0), 0.14 * sin(i * 1.6)), i % 2 == 0)
			var h := hub(Vector3(0.1, 1.55, 0)); put(h, -1); bit(Vector3(0.56, 0.36, 0.72), Color(0.35, 0.85, 0.4), Vector3.ZERO, false, h); for s in [-1, 1]: bit(Vector3(0.12, 0.12, 0.1), Color(1, 0.85, 0.2), Vector3(0.18 * s, 0.12, 0.36), true, h); bit(Vector3(0.07, 0.26, 0.07), Color(1, 1, 0.95), Vector3(0.14 * s, -0.26, 0.28), true, h)
			for i in 9: put(fire(Vector3(0.18, 0.36, 0.18), Color(0.6, 0.95, 0.2)), i)
			paint(rad, "float r1 = fract(d * 2.0 - t * 0.9); k = step(d, 0.95) * (0.32 + 0.4 * step(0.8, r1)) ; c = mix(a.rgb, b.rgb, step(0.8, r1));", Color(0.2, 0.4, 0.12), Color(0.75, 1, 0.3))
		"river":   # the whole Seine, and her boat on it; downstream is +x
			paint(rad, "float y = abs(q.y) / 0.267; float bend = 0.07 * sin(q.x * 9.0 - t * 3.0); float in_ = step(y + bend, 1.0) * step(abs(q.x), 0.99); float lane = q.y * 26.0 + 0.9 * sin(q.x * 7.0 - t * 3.0); float ln = floor(lane); float run = fract(q.x * 1.6 - t * 0.75 + fract(sin(ln * 91.7) * 43.7)); float s = run; float streak = step(abs(fract(lane) - 0.5), 0.16 * smoothstep(0.0, 0.12, run) * smoothstep(0.42, 0.2, run)) * step(run, 0.42) * step(0.35, fract(sin(ln * 17.3) * 91.1)); float foam = min(1.0, step(0.86, y + bend) + streak); vec3 deep = mix(a.rgb * 1.15, a.rgb * 0.72, smoothstep(1.0, 0.1, y)); k = in_ * (0.8 + 0.15 * foam); c = mix(deep, b.rgb, foam);", Color(0.14, 0.5, 0.66), Color(0.86, 1, 1))
			for i in 26: var h := hub(); own(Fx.cut("leaf", Vector3(0.26, 0.14, 0.72), Color(0.88, 1, 1)), h).rotation.y = -PI / 2; put(h, i)
			var d := hub(); put(d, -1)   # the boat is a duck: hull, gilt rail, neck, green head, a wreath in the beak
			own(Fx.ball(Vector3(3.0, 1.1, 1.5), Color(0.62, 0.42, 0.24), Vector3(0, 0.35, 0), false), d); var rail := own(Fx.hoop(0.72, 0.13, Color(1, 0.82, 0.35), Vector3(0, 0.62, 0)), d); rail.scale.x = 1.9; own(Fx.ball(Vector3(2.4, 0.2, 1.2), Color(0.4, 0.26, 0.15), Vector3(0, 0.68, 0), false), d)
			var nk := own(Fx.rod(Vector3(0.42, 1.5, 0.42), Color(0.72, 0.5, 0.28), Vector3(1.4, 1.1, 0)), d); nk.rotation.z = -0.2; own(Fx.hoop(0.22, 0.12, Color(1, 0.95, 0.85), Vector3(1.5, 1.42, 0)), d); own(Fx.ball(Vector3(0.85, 0.66, 0.68), Color(0.2, 0.62, 0.42), Vector3(1.6, 1.85, 0), false), d); own(Fx.ball(Vector3(0.7, 0.18, 0.44), Color(1, 0.72, 0.2), Vector3(2.1, 1.74, 0)), d)
			for s in [-1, 1]: own(Fx.ball(Vector3(0.12, 0.14, 0.1), Color(0.08, 0.07, 0.1), Vector3(1.8, 1.98, 0.27 * s), false), d); var wi := own(Fx.cut("petal", Vector3(0.7, 0.16, 1.5), Color(0.72, 0.5, 0.28), Vector3(-0.1, 0.55, 0.72 * s), false), d); wi.rotation = Vector3(1.2 * s, PI / 2, 0)
			var tl := own(Fx.cone(Vector3(0.6, 1.0, 0.4), Color(0.72, 0.5, 0.28), Vector3(-1.45, 0.95, 0)), d); tl.rotation.z = 0.7
			for i in 5: var u := Fx.shot("duck"); u.scale = Vector3.ONE * 1.3; u.rotation.y = -PI / 2; put(u, -2 - i)
		"current":
			paint(rad, "float y = abs(q.y) / 0.3125; float s = fract(q.x * 2.2 - t * 1.4 + y * 0.35); float ar = step(0.72, s); k = step(y, 1.0) * step(abs(q.x), 0.98) * (0.45 + 0.4 * ar + 0.3 * step(0.88, y)); c = mix(a.rgb, b.rgb, max(ar, step(0.88, y)));", Color(0.16, 0.5, 0.62), Color(0.75, 0.98, 1))
			for i in 9: var h := hub(); own(Fx.cut("leaf", Vector3(0.2, 0.12, 0.6), Color(0.85, 1, 1)), h).rotation.y = -PI / 2; put(h, i)
		"spring":   # a stone basin with water rising in it, and what people left there
			paint(rad, "float r1 = fract(d * 3.0 - t * 0.7); k = step(d, 0.93) * (0.5 + 0.35 * step(0.82, r1)); c = mix(a.rgb, b.rgb, step(0.82, r1));", Color(0.2, 0.62, 0.68), Color(0.85, 1, 0.98))
			for i in 14: var a := TAU * i / 14; var s := bit(Vector3(0.5, 0.36 + 0.1 * (i % 3), rad * 0.4), Color(0.72, 0.7, 0.62).darkened(0.07 * (i % 2)), Vector3(cos(a) * rad, 0.15, sin(a) * rad), false); s.rotation.y = -a
			for i in 5: var a := TAU * (i + 0.5) / 5; var v := hub(Vector3(cos(a) * rad, 0.55, sin(a) * rad)); v.rotation.y = -a; bit(Vector3(0.2, 0.4, 0.2), Color(0.85, 0.55, 0.25), Vector3.ZERO, false, v); bit(Vector3(0.2, 0.2, 0.2), Color(0.95, 0.68, 0.35), Vector3(0, 0.3, 0), true, v)
			for i in 12: put(bit(Vector3(0.16, 0.3, 0.16), Color(0.7, 1, 1)), i)
		"maelstrom":   # it turns, and everything in it goes round and down
			paint(rad, "float s = sin(w * 3.0 + log(d + 0.06) * 6.0 + t * 5.0); float foam = step(0.7, s) * step(0.14, d) + step(0.9, d + 0.03 * sin(w * 9.0 - t * 6.0)); k = step(d, 0.97) * (0.78 + 0.18 * min(1.0, foam)); c = mix(a.rgb * mix(0.25, 1.0, smoothstep(0.0, 0.75, d)), b.rgb, min(1.0, foam));", Color(0.1, 0.48, 0.72), Color(0.88, 0.99, 1))
			for i in 16: var h := hub(); own(Fx.drip(Vector3(0.2, 0.2, 0.5), Color(0.85, 0.98, 1)), h); put(h, i)
			for i in 2: put(own(Fx.limb([[-0.5, 0, 0, 0.1, 0.1], [0.5, 0, 0, 0.14, 0.14]], Color(0.55, 0.38, 0.24), false)), -1 - i)   # planks of somebody's ship
		"moonpool":   # still water with the moon in it
			paint(rad, "vec2 m = q - vec2(0.08, -0.06); m.x += 0.035 * sin(q.y * 22.0 + t * 3.0); float r = length(m); float moon = step(r, 0.42); float dark = step(length(m - vec2(0.12, 0.05)), 0.09) + step(length(m + vec2(0.15, -0.12)), 0.06) + step(length(m + vec2(0.05, 0.17)), 0.05); float ring = step(0.93, fract(d * 2.6 - t * 0.35)) * step(0.45, d); k = step(d, 0.96) * (0.74 + 0.2 * moon); c = mix(a.rgb, b.rgb, max(moon * (1.0 - 0.28 * min(dark, 1.0)), 0.55 * ring)); c += 0.12 * step(r, 0.52) * (1.0 - moon);", Color(0.12, 0.14, 0.4), Color(1, 0.97, 0.82))
			for i in 4: var f := hub(about(i, 4, rad * 0.8, 0.04)); own(Fx.disc_of(0.34, 0.08, Color(0.3, 0.55, 0.42)), f); var fl := flower(Color(0.88, 0.84, 1), 0.8); fl.position.y = -0.22; f.add_child(fl); put(f, -1 - i)
			for i in 9: put(lump(0.13, Color(1, 0.98, 0.85)), i)
		"styx":   # those who could not pay are still in it
			paint(rad, "float y = abs(q.y) / 0.3125; float bend = 0.06 * sin(q.x * 8.0 - t * 2.0); float in_ = step(y + bend, 1.0) * step(abs(q.x), 0.985); float s = step(0.86, sin(q.x * 14.0 - t * 3.0 + 3.0 * sin(q.y * 16.0 + q.x * 3.0))); float bank = step(0.86, y + bend); k = in_ * (0.84 + 0.12 * bank); c = mix(a.rgb * (0.7 + 0.3 * step(0.5, y)), b.rgb, max(0.55 * s, bank));", Color(0.07, 0.24, 0.25), Color(0.45, 0.95, 0.8))
			for i in 7:
				var g := hub(); var c0 := Color(0.62, 0.95, 0.86); own(Fx.ball(Vector3(0.5, 0.56, 0.5), c0, Vector3(0, 0.3, 0)), g); for s in [-1, 1]: own(Fx.ball(Vector3(0.12, 0.17, 0.1), Color(0.04, 0.14, 0.16), Vector3(0.11 * s, 0.36, 0.21), false), g)
				own(Fx.ball(Vector3(0.13, 0.18, 0.1), Color(0.04, 0.14, 0.16), Vector3(0, 0.15, 0.22), false), g); own(Fx.limb([[0.3, -0.1, 0.1, 0.15, 0.15], [0.5, 0.35, 0.16, 0.12, 0.12], [0.44, 0.72, 0.2, 0.14, 0.1]], c0, true), g); put(g, i)
		"towel":   # linen at both ends, with her red stitching; a river in between
			paint(rad, "float y = abs(q.y) / 0.278; float x = abs(q.x); float in_ = step(y, 1.0) * step(x, 0.98); float cloth = step(0.7 + 0.03 * sin(q.y * 30.0 + t * 4.0), x); float zig = step(abs(fract(q.y * 11.0) - 0.5) * 0.12, abs(x - 0.86) - 0.02) ; float red = cloth * (1.0 - zig) + cloth * step(0.94, x) * step(x, 0.965) + cloth * step(0.755, x) * step(x, 0.775); float foam = step(0.82, sin(q.x * 16.0 - t * 5.0 + 2.0 * sin(q.y * 20.0))) + step(0.88, y); k = in_ * 0.92; c = mix(mix(a.rgb, vec3(0.85, 0.97, 1.0), min(1.0, foam) * 0.8), mix(vec3(0.96, 0.92, 0.82), b.rgb, min(1.0, red)), cloth);", Color(0.2, 0.5, 0.75), Color(0.85, 0.16, 0.16))
			for s in [-1, 1]: for i in 9: own(Fx.limb([[rad * 0.97 * s, 0.1, (i - 4) * rad * 0.066, 0.09, 0.09], [(rad * 0.97 + 0.42) * s, 0.05, (i - 4) * rad * 0.07, 0.11, 0.09]], Color(0.95, 0.9, 0.78)))
			for i in 9: var h := hub(); own(Fx.ball(Vector3(0.7, 0.3, 0.24), Color(0.85, 0.97, 1)), h); put(h, i)
		"venom":   # it creeps, it spits, and it has friends in it
			paint(rad, "float n = sin(q.x * 7.0 + t * 1.3 + 2.0 * sin(q.y * 5.0)) * sin(q.y * 8.0 - t); float e = 0.9 + 0.055 * sin(w * 6.0 + t * 1.5) + 0.03 * sin(w * 11.0 - t * 2.0); float rim = step(e - 0.09, d); float hot = step(0.42, n); k = step(d, e) * 0.88; c = mix(mix(a.rgb, b.rgb, hot * 0.75), a.rgb * 0.45, rim);", Color(0.25, 0.62, 0.16), Color(0.82, 1, 0.3))
			for i in 9: put(lump(0.2 + 0.09 * (i % 3), Color(0.72, 1, 0.3)), i)
			for i in 3:
				var h := hub(); put(h, -1 - i); var line := []; for j in 9: line.append([0.2 * sin(j * 1.1), 0.12 + (0.3 if j == 0 else 0.0), j * 0.24 - 0.9, 0.2 - 0.015 * j, 0.18 - 0.014 * j])
				own(Fx.limb(line, Color(0.36, 0.42, 0.2), false), h); own(Fx.ball(Vector3(0.32, 0.22, 0.42), Color(0.5, 0.58, 0.24), Vector3(0, 0.44, -1.0), false), h); for s in [-1, 1]: own(Fx.ball(Vector3.ONE * 0.09, Color(1, 0.9, 0.2), Vector3(0.12 * s, 0.52, -1.08)), h)
		"grave":   # the floor has gone, and they reach for whoever stands on it
			paint(rad, "float e = 0.8 + 0.05 * sin(w * 7.0) + 0.035 * sin(w * 13.0 + 1.0); float earth = step(e, d); float deep = step(d, e - 0.2 + 0.03 * sin(w * 9.0)); k = step(d, 0.97) * 0.95; c = mix(mix(a.rgb * 1.9, a.rgb * 0.5, deep), b.rgb * (0.8 + 0.2 * step(0.0, sin(w * 17.0 + d * 30.0))), earth); c += vec3(0.25, 0.12, 0.4) * smoothstep(0.55, 0.0, d) * (0.6 + 0.4 * sin(t * 3.0));", Color(0.1, 0.06, 0.13), Color(0.36, 0.26, 0.2))
			for i in 15: var s := own(Fx.chip(Vector3(0.62 + 0.2 * (i % 3), 0.5 + 0.14 * (i % 2), 0.58), Color(0.47, 0.35, 0.27).darkened(0.09 * (i % 3)), about(i, 15, rad * 0.94, 0.08), i)); s.rotation.y = i * 1.9
			for i in 6:
				var h := hub(about(i, 6, rad * 0.52)); h.rotation.y = -TAU * i / 6.0 + 0.5; put(h, i); var c0 := Color(0.93, 0.89, 0.76)
				own(Fx.limb([[0, -0.6, 0, 0.17, 0.17], [0.03, 0.3, 0, 0.12, 0.12], [0, 0.75, 0, 0.17, 0.15]], c0, false), h); for j in 4: own(Fx.limb([[0, 0.76, 0, 0.09, 0.09], [-0.1, 1.04, (j - 1.5) * 0.17, 0.08, 0.08], [-0.34, 1.14, (j - 1.5) * 0.2, 0.06, 0.06]], c0, false), h)
		"wind":   # a pillar of it, and his feathers going up inside
			paint(rad, "float s = sin(w * 4.0 - d * 9.0 + t * 6.0); k = step(d, 0.96) * (0.24 + 0.3 * step(0.66, s) + 0.3 * step(0.9, d)); c = mix(a.rgb, b.rgb, step(0.66, s));", Color(0.3, 0.8, 0.62), Color(0.92, 1, 0.96))
			for i in 5:
				var r := rad * (0.46 + 0.12 * i); var h := hub(); put(h, -1 - i)
				for j in 2:
					var line := []; for q in 8: var a := PI * j + q * 0.33; line.append([cos(a) * r, 0.04 * q, sin(a) * r, 0.03 + 0.07 * sin(PI * q / 7.0), 0.02 + 0.06 * sin(PI * q / 7.0)])
					own(Fx.limb(line, Color(0.9, 1, 0.96, 0.5), true, true), h)
			for i in 12: put(own(Fx.cut("feather", Vector3(0.26, 0.08, 0.8), [Color("2fd08a"), Color("f04a4a"), Color("38b8d8")][i % 3])), i)
		"thunderhead":   # one cloud, broken open in the middle so that you see who is under it
			paint(rad, "float z = abs(q.y * 0.9 + 0.12 * sin(floor(q.x * 7.0) * 2.4) + (fract(q.x * 3.5) - 0.5) * 0.35); float on = step(0.6, sin(t * 7.8)); k = step(d, 0.96) * (0.45 + 0.5 * step(z, 0.035) * on + 0.25 * step(0.9, d)); c = mix(a.rgb, b.rgb, max(step(z, 0.035) * on, step(0.9, d)));", Color(0.16, 0.18, 0.34), Color(1, 0.88, 0.4))
			for i in 9:
				var p := hub(about(i, 9, rad * 0.95, 1.7)); put(p, i); var c0 := Color(0.86, 0.87, 0.95).darkened(0.13 * (i % 3))
				p.rotation.y = i * 1.3; own(Fx.cumulus(Vector3(1.9, 1.5, 1.6), c0, Vector3.ZERO, i), p)
		"seidr":   # staves cut into the air, and the thread she spins between them
			paint(rad, "float n = 9.0; float seg = floor(mod((w + t * 0.25) / 6.2832 * n + n, n)); float f = fract((w + t * 0.25) / 6.2832 * n + n) - 0.5; float ringed = step(abs(d - 0.93), 0.025) + step(abs(d - 0.62), 0.015); float r0 = (d - 0.775) / 0.13; float stave = step(abs(f), 0.05) * step(abs(r0), 0.75); float arm = step(abs(f - 0.16 - 0.16 * r0 * (mod(seg, 2.0) * 2.0 - 1.0)), 0.05) * step(abs(r0), 0.6) * step(0.0, f); float star = step(abs(sin(w * 4.0 - t * 0.8)) * d, 0.03) * step(d, 0.6); k = step(d, 0.96) * (0.62 + 0.35 * min(1.0, ringed + stave + arm + star)); c = mix(a.rgb, b.rgb, min(1.0, ringed + stave + arm + star));", Color(0.3, 0.12, 0.45), Color(1, 0.84, 0.4))
			for i in 9:
				var h := hub(); put(h, i); own(Fx.limb([[0, -0.42, 0, 0.12, 0.12], [0, 0.42, 0, 0.12, 0.12]], Color(1, 0.86, 0.42)), h); var up_ := 0.3 if i % 2 else -0.1
				own(Fx.limb([[0, up_, 0, 0.1, 0.1], [0.28, up_ + (0.2 if i % 3 else -0.2), 0, 0.1, 0.1]], Color(1, 0.86, 0.42)), h); if i % 3 != 1: own(Fx.limb([[0, up_ - 0.22, 0, 0.1, 0.1], [0.28 if i % 3 else -0.28, up_ - 0.04, 0, 0.1, 0.1]], Color(1, 0.86, 0.42)), h)
		"inkwell":   # it runs, and what was going to be written floats up out of it
			paint(rad, "float e = 0.82 + 0.07 * sin(w * 5.0 + 1.0) + 0.05 * sin(w * 9.0) + 0.02 * sin(w * 4.0 + t * 2.0); vec2 z = q * mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)); float drops = step(length(q - vec2(0.86, 0.3)), 0.07) + step(length(q - vec2(-0.7, 0.62)), 0.08) + step(length(q - vec2(-0.3, -0.92)), 0.05); float sheen = step(0.8, sin(z.x * 6.0 + 2.0 * sin(z.y * 4.0 + t))) * step(d, e - 0.12); k = min(1.0, step(d, e) + drops) * 0.92; c = mix(a.rgb, b.rgb, sheen * 0.7);", Color(0.05, 0.06, 0.2), Color(0.25, 0.42, 0.85))
			for i in 8:   # reed, eye, water, bread, sun
				var h := hub(); put(h, i); var g := Color(1, 0.84, 0.4)
				match i % 4:
					0: own(Fx.limb([[0, -0.3, 0, 0.09, 0.09], [0, 0.34, 0, 0.09, 0.09]], g), h); own(Fx.cut("leaf", Vector3(0.2, 0.08, 0.4), g, Vector3(0.12, 0.2, 0)), h).rotation.x = PI / 2
					1: own(Fx.hoop(0.2, 0.08, g), h).rotation.x = PI / 2; own(Fx.ball(Vector3.ONE * 0.14, g), h)
					2: for y in 2: own(Fx.limb([[-0.3, 0.12 * (y * 2 - 1), 0, 0.08, 0.08], [-0.15, 0.12 * (y * 2 - 1) + 0.1, 0, 0.08, 0.08], [0, 0.12 * (y * 2 - 1), 0, 0.08, 0.08], [0.15, 0.12 * (y * 2 - 1) + 0.1, 0, 0.08, 0.08], [0.3, 0.12 * (y * 2 - 1), 0, 0.08, 0.08]], g), h)
					3: own(Fx.limb([[-0.22, -0.1, 0, 0.09, 0.09], [-0.12, 0.14, 0, 0.09, 0.09], [0.12, 0.14, 0, 0.09, 0.09], [0.22, -0.1, 0, 0.09, 0.09], [-0.22, -0.1, 0, 0.09, 0.09]], g), h)
		"mortar":   # the full moon laid on the floor, and what the rabbit pounds comes off it
			paint(rad, "float beat = fract(t * 2.0); float ring = step(abs(d - beat * 0.95), 0.03) * (1.0 - beat); vec3 moon = a.rgb * (1.0 - 0.16 * smoothstep(0.3, 1.0, d)); vec3 pits[7] = vec3[7](vec3(0.3, -0.25, 0.2), vec3(-0.42, -0.32, 0.14), vec3(0.36, 0.44, 0.12), vec3(-0.34, 0.38, 0.17), vec3(0.68, 0.08, 0.09), vec3(-0.7, 0.06, 0.08), vec3(0.0, 0.7, 0.08)); for (int i = 0; i < 7; i++) { vec2 z = q - pits[i].xy; float l = length(z) / pits[i].z; moon = mix(moon, a.rgb * vec3(0.8, 0.79, 0.86), step(l, 1.0)); moon = mix(moon, a.rgb * vec3(0.68, 0.68, 0.8), step(l, 1.0) * step(0.78, length(z / pits[i].z - vec2(0.3)))) ; moon = mix(moon, vec3(1.0, 0.99, 0.9), step(abs(l - 1.03), 0.07) * step(0.2, dot(z / pits[i].z, vec2(0.7)))); } c = mix(moon, b.rgb, max(ring, step(0.92, d))); k = step(d, 0.96) * 0.86;", Color(1, 0.94, 0.7), Color(1, 1, 1))
			for i in 7: var h := hub(); put(h, i); own(Fx.cut("leaf", Vector3(0.26, 0.08, 0.5), Color(0.5, 0.8, 0.45)), h); own(Fx.ball(Vector3.ONE * 0.18, Color(1, 0.8, 0.35), Vector3(0, 0.06, 0)), h)
		"sandstorm":   # it turns about you: a wall of it, low, with an open middle
			paint(rad, "float s = sin(w * 5.0 - d * 7.0 + t * 7.0); k = step(d, 0.97) * step(0.2, d) * (0.24 + 0.4 * step(0.4, s) * step(0.4, d) + 0.3 * step(0.9, d)); c = mix(a.rgb, b.rgb, step(0.4, s));", Color(0.72, 0.5, 0.24), Color(0.96, 0.8, 0.5))
			for i in 13:
				var h := hub(); put(h, -1 - i); var line := []; for j in 8: var a := j * (0.13 + 0.03 * (i % 3)); var fat := 0.03 + 0.15 * sin(PI * j / 7.0); line.append([cos(a), 0.05 * j, sin(a), fat * 0.4, fat])
				own(Fx.limb(line, Color(0.88, 0.68, 0.38).lightened(0.1 * (i % 3)), true, true), h)
			for i in 14: put(lump(0.12 + 0.07 * (i % 3), Color(0.62, 0.42, 0.22), Vector3.ZERO, false), i)
		"cellar":   # red wine, and it burns
			paint(rad, "float e = 0.84 + 0.06 * sin(w * 6.0 + 2.0) + 0.04 * sin(w * 11.0); float lick = step(e - 0.16 - 0.08 * sin(w * 13.0 + t * 9.0), d); k = step(d, e) * 0.9; c = mix(a.rgb * (1.0 + 0.5 * step(0.7, sin(q.x * 8.0 + 2.0 * sin(q.y * 6.0 + t * 2.0)))), b.rgb, lick);", Color(0.45, 0.03, 0.12), Color(1, 0.5, 0.12))
			for i in 8: put(fire(Vector3(0.34, 0.8, 0.34), Color(1, 0.42, 0.1)), i)
			var bt := hub(Vector3(0.1, 0.16, 0)); own(Fx.limb([[-0.5, 0, 0, 0.3, 0.3], [0.1, 0, 0, 0.32, 0.32], [0.3, 0, 0, 0.13, 0.13], [0.6, 0, 0, 0.12, 0.12]], Color(0.16, 0.36, 0.2), false), bt); bt.rotation.y = 0.7
		"forge":   # cracks, and what is under them
			paint(rad, "float y = abs(q.y) / 0.289; float in_ = step(y, 0.98) * step(abs(q.x), 0.985); vec2 g = vec2(q.x * 5.0, q.y * 9.0); float v = abs(sin(g.x + 1.7 * sin(g.y * 1.3) + 0.6 * sin(g.y * 3.1)) * cos(g.y + 1.2 * sin(g.x * 1.1))); float crack = step(v, 0.2); float hot = step(v, 0.09); k = in_ * 0.93; c = mix(vec3(0.2, 0.13, 0.12) * (0.85 + 0.3 * step(0.55, v)), mix(a.rgb, b.rgb, hot), crack * (0.8 + 0.2 * sin(t * 4.0 + q.x * 6.0))); c = mix(c, a.rgb, step(0.92, y) * 0.8);", Color(1, 0.36, 0.06), Color(1, 0.88, 0.4))
			for i in 12: put(fire(Vector3(0.36, 0.95, 0.36), Color(1, 0.45, 0.1) if i % 3 else Color(1, 0.7, 0.2)), i)
		"noonday":   # the sun stands straight overhead: no shadow anywhere, and gold rays on the floor
			paint(rad, "float ray = step(0.0, sin(w * 12.0 + t * 0.6)) * step(0.36, d) * step(d, 0.88); float disc = step(d, 0.32); float rim = step(0.9, d) + step(abs(d - 0.36), 0.018); k = step(d, 0.96) * (0.45 + 0.35 * ray + 0.4 * disc + 0.4 * min(rim, 1.0)); c = mix(a.rgb, b.rgb, clamp(ray * 0.75 + disc + rim, 0.0, 1.0));", Color(0.95, 0.52, 0.12), Color(1, 0.9, 0.42))
			for i in 12: var h := hub(); put(h, i); own(Fx.cone(Vector3(0.34, 1.1, 0.34), Color(1, 0.8, 0.3), Vector3(0, 0.5, 0)), h)
		"firstlight":   # half a sun coming over the edge, sky colours going out from it
			paint(rad, "vec2 z = q - vec2(0.0, -0.62); float r = length(z); float band = floor(r * 5.0) / 5.0; float sunny = step(r, 0.34); float ray = step(0.55, sin(atan(z.y, z.x) * 14.0 + t * 0.8)) * step(0.38, r); k = step(d, 0.96) * (0.72 + 0.2 * sunny); c = mix(mix(vec3(1.0, 0.72, 0.4), vec3(0.45, 0.34, 0.7), clamp(band, 0.0, 1.0)), a.rgb, 0.12) + 0.13 * ray; c = mix(c, b.rgb, sunny); c = mix(c, vec3(1.0, 0.9, 0.7), step(0.92, d));", Color(1, 0.5, 0.4), Color(1, 0.93, 0.55))
			var b := Fx.shot("scarab"); b.scale = Vector3.ONE * 2.2; put(b, -1); for i in 9: put(lump(0.16, Color(1, 0.85, 0.5)), i)
		"bed":   # hyacinths, thick, in spikes, in all the blues there are
			paint(rad, "float n = sin(q.x * 17.0 + 3.0 * sin(q.y * 6.0)) * sin(q.y * 15.0); float e = 0.92 + 0.03 * sin(w * 14.0); k = step(d, e) * (0.72 + 0.2 * step(0.3, n)); c = mix(a.rgb, b.rgb, step(0.3, n));", Color(0.2, 0.42, 0.24), Color(0.36, 0.62, 0.32))
			for i in int(rad * rad * 4.5):
				var r := rad * 0.9 * sqrt((i + 0.5) / (rad * rad * 4.5)); var h := hub(Vector3(cos(i * 2.4) * r, 0, sin(i * 2.4) * r)); put(h, i); var c0: Color = [Color(0.5, 0.36, 1), Color(0.72, 0.56, 1), Color(0.4, 0.5, 1), Color(0.86, 0.6, 1)][i % 4]
				own(Fx.limb([[0, 0.12, 0, 0.12, 0.12], [0, 0.3, 0, 0.3, 0.3], [0, 0.5, 0, 0.27, 0.27], [0, 0.7, 0, 0.1, 0.1]], c0), h); for s in [-1, 1]: var l := own(Fx.cut("leaf", Vector3(0.13, 0.05, 0.42), Color(0.36, 0.66, 0.34), Vector3(0.14 * s, 0.12, 0), false), h); l.rotation = Vector3(0, PI / 2 * s, 0)
		"garland":   # a ring of them, the middle left clear to stand in
			paint(rad, "float vine = step(abs(d - 0.86 - 0.04 * sin(w * 8.0)), 0.035) + step(abs(d - 0.86 + 0.04 * sin(w * 8.0)), 0.03); float spiral = step(0.82, sin(w * 3.0 + d * 8.0 - t * 1.4)); k = step(d, 0.97) * (0.3 + 0.35 * spiral + 0.7 * min(vine, 1.0)); c = mix(mix(a.rgb, b.rgb, spiral), vec3(0.3, 0.6, 0.3), min(vine, 1.0));", Color(0.45, 0.8, 0.5), Color(1, 0.76, 0.88))
			for i in 14: var f := flower([Color(1, 0.5, 0.72), Color(1, 0.8, 0.9), Color(1, 0.42, 0.45)][i % 3], 1.25 if i % 2 else 0.95); add_child(f); f.position = about(i, 14, rad * 0.87); put(f, i)
			for i in 8: put(own(Fx.cut("petal", Vector3(0.24, 0.08, 0.32), Color(1, 0.72, 0.85))), 100 + i)
		"thaw":   # snow going back to the edge, green under it, snowdrops
			paint(rad, "float melt = max(0.35, 0.95 - t * 0.5) ; float e = 0.55 + 0.35 * (1.0 - melt) + 0.06 * sin(w * 7.0) + 0.04 * sin(w * 12.0 + 1.0); float snow = step(e, d); k = step(d, 0.95 + 0.02 * sin(w * 16.0)) * 0.85; c = mix(mix(a.rgb, a.rgb * 1.35, step(0.4, sin(q.x * 14.0) * sin(q.y * 16.0))), b.rgb, snow);", Color(0.3, 0.56, 0.28), Color(0.92, 0.97, 1))
			for i in 16:
				var h := hub(about(i, 16, rad * (0.28 + 0.2 * (i % 3)))); put(h, i); own(Fx.limb([[0, 0, 0, 0.07, 0.07], [0.02, 0.4, 0, 0.06, 0.06], [0.14, 0.5, 0, 0.05, 0.05]], Color(0.4, 0.72, 0.34)), h); own(Fx.drip(Vector3(0.22, 0.22, 0.32), Color(1, 1, 1), Vector3(0.18, 0.38, 0)), h).rotation.x = PI / 2; own(Fx.cut("leaf", Vector3(0.12, 0.05, 0.4), Color(0.45, 0.78, 0.38), Vector3(-0.1, 0.12, 0.08)), h)
		"vapours":   # the crack in the floor at Delphi, the tripod over it, and what comes up
			paint(rad, "float z = abs(q.y - 0.12 * sin(q.x * 6.0) - 0.05 * sin(q.x * 15.0)); float crack = step(z, 0.075 * (1.0 - abs(q.x) * 1.15)); float curl = step(0.5, sin(w * 2.0 + d * 8.0 + 1.5 * sin(w * 3.0) - t * 1.2)); k = step(d, 0.96) * (0.36 + 0.26 * curl) + crack; c = mix(mix(a.rgb, b.rgb, curl), vec3(0.08, 0.16, 0.14), crack);", Color(0.36, 0.7, 0.6), Color(0.76, 0.96, 0.84))
			for s in 3: own(Fx.limb([[0.42 * cos(s * TAU / 3), 0, 0.42 * sin(s * TAU / 3), 0.09, 0.09], [0.26 * cos(s * TAU / 3), 0.95, 0.26 * sin(s * TAU / 3), 0.09, 0.09]], Color(0.86, 0.66, 0.3), false))
			own(Fx.hoop(0.3, 0.12, Color(1, 0.82, 0.4), Vector3(0, 0.95, 0), false)); own(Fx.ball(Vector3(0.52, 0.22, 0.52), Color(0.66, 0.46, 0.2), Vector3(0, 0.88, 0), false))
			for i in 9: var h := hub(); put(h, i); own(Fx.limb([[0, 0, 0, 0.1, 0.1], [0.2, 0.06, 0.12, 0.24, 0.2], [0.44, 0.1, 0.05, 0.28, 0.24], [0.58, 0.16, -0.18, 0.2, 0.18], [0.42, 0.22, -0.32, 0.1, 0.1]], Color(0.74, 0.96, 0.84)), h)
		"tartarus":   # no floor. Chains go down into it
			paint(rad, "float e = 0.9 + 0.03 * sin(w * 12.0) + 0.02 * sin(w * 23.0); float step_ = floor((1.0 - d) * 6.0) / 6.0; float fire_ = step(0.75, sin(w * 3.0 - log(d + 0.05) * 5.0 - t * 4.0)); k = step(d, e) * 0.96; c = a.rgb * (1.0 - step_ * 1.1); c = mix(c, b.rgb, fire_ * step(d, 0.8) * (0.25 + 0.6 * step_)); c = mix(c, b.rgb * 0.8, step(e - 0.05, d));", Color(0.17, 0.16, 0.26), Color(0.2, 0.85, 0.75))
			for i in 6:
				var h := hub(about(i, 6, rad * 0.95)); h.rotation.y = -TAU * i / 6.0; put(h, i); own(Fx.cone(Vector3(0.36, 0.6, 0.36), Color(0.3, 0.28, 0.36), Vector3(0, 0.2, 0), false), h)
				for j in 6: var l := own(Fx.hoop(0.13, 0.07, Color(0.62, 0.62, 0.72), Vector3(-0.24 - rad * 0.105 * j, 0.42 - 0.02 * j * j, 0), false), h); l.rotation = Vector3(PI / 2 * (j % 2), 0, -0.12 * j); l.scale.x = 1.5
		"boil":
			paint(rad, "float n = sin(q.x * 9.0 + t * 3.0) * sin(q.y * 8.0 - t * 2.3); float edge = 0.93 + 0.04 * sin(w * 7.0 + t * 4.0); k = step(d, edge) * (0.6 + 0.35 * step(0.45, n)) + step(edge - 0.07, d) * step(d, edge) * 0.4; c = mix(a.rgb, b.rgb, step(0.45, n) + step(edge - 0.07, d));", Color(0.55, 0.62, 0.12), Color(0.95, 1, 0.55))
			for i in 16: put(lump(0.18 + 0.07 * (i % 3), Color(0.9, 1, 0.5)), i)
			for i in 3: var f := hub(); put(f, -1 - i); bit(Vector3(0.24, 0.2, 0.56), Color(0.8, 0.85, 0.8), Vector3.ZERO, false, f); bit(Vector3(0.08, 0.3, 0.2), Color(0.7, 0.75, 0.7), Vector3(0, 0, 0.36), false, f)   # the fish
		"stonearmy":   # ten of his sons, in step
			for i in 10: var b := Beasts.make("stoneling"); b.scale = Vector3.ONE * (1.25 + 0.2 * (i % 2)); put(b, i)
			paint(rad, "float beat = fract(t * 1.33); float r1 = step(abs(d - beat), 0.03); float cr = step(abs(sin(w * 5.0 + 3.0 * sin(d * 9.0))), 0.07); k = step(d, 0.98) * (0.3 + 0.5 * r1 + 0.45 * cr) + step(0.94, d) * step(d, 0.99) * 0.6; c = mix(a.rgb, b.rgb, max(r1, cr));", Color(0.36, 0.33, 0.28), Color(0.8, 1, 0.3))
		"barley":
			paint(rad, "float row = step(0.5, fract(q.x * 5.0)); k = step(d, 0.95) * (0.42 + 0.14 * row) + step(0.9, d) * step(d, 0.96) * 0.5; c = mix(a.rgb, b.rgb, row * 0.4 + step(0.9, d));", Color(0.4, 0.27, 0.15), Color(0.65, 0.95, 0.4))
			for i in 46: var a := i * 2.4; var r := rad * 0.93 * sqrt((i + 0.5) / 46.0); var h := hub(Vector3(cos(a) * r, 0, sin(a) * r)); put(h, i); bit(Vector3(0.05, 0.75, 0.05), Color(0.75, 0.7, 0.3), Vector3(0, 0.37, 0), false, h); bit(Vector3(0.14, 0.34, 0.14), Color(1, 0.85, 0.4), Vector3(0, 0.85, 0), true, h)
		"hills":   # he heaves in green rings, and Nut bends over him from one side to the other, full of stars
			paint(rad, "float beat = fract(t); float r1 = step(abs(d - beat), 0.05); float band = step(0.5, fract(d * 4.0 - t * 0.5)); k = step(d, 0.985) * (0.34 + 0.12 * band + 0.5 * r1); c = mix(a.rgb, b.rgb, r1 + step(0.95, d));", Color(0.2, 0.46, 0.2), Color(0.8, 1, 0.45))
			for i in 24: var a := TAU * i / 24.0; var h := hub(Vector3(cos(a), 0, sin(a))); put(h, i); bit(Vector3(0.62, 0.9, 0.55), Color(0.3, 0.21, 0.13), Vector3.ZERO, false, h); own(Fx.ball(Vector3(0.84, 0.5, 0.8), Color(0.22, 0.4, 0.18), Vector3(0, 0.44, 0), false), h); h.rotation.y = -a
			var nut := []; var wide := [0.16, 0.26, 0.34, 0.42, 0.62, 0.66, 0.56, 0.5, 0.66, 0.4, 0.28, 0.24, 0.16]   # feet on one side, hands on the other; high and thin, at the back, out of the way of the fight
			for i in 13: var a := PI * i / 12.0; nut.append([-cos(a) * rad * 0.98, sin(a) * 4.4 + 0.1, -rad * 0.55, wide[i], wide[i]])
			own(Fx.limb(nut, Color(0.09, 0.1, 0.27)))
			var at := Vector3(nut[9][0] + 0.25, nut[9][1] - 0.1, -rad * 0.55 + 0.15); own(Fx.ball(Vector3(0.62, 0.66, 0.6), Color(0.14, 0.15, 0.36), at, false)); own(Fx.ball(Vector3(0.5, 0.9, 0.5), Color(0.05, 0.05, 0.14), at + Vector3(0.1, 0.12, -0.2), false))
			for i in 19: var a := PI * (i + 0.5) / 19.0; put(lump(0.13 + 0.06 * (i % 3), Color(1, 0.95, 0.65), Vector3(-cos(a) * rad * 0.98, sin(a) * 4.4 + 0.1 + 0.12 * sin(i * 2.0), -rad * 0.55 + 0.24)), -1 - i)
		"ride":   # five dead riders, going round and round him
			for i in 5: put(ghost("dullahan", 2.35, Color(0.55, 1, 0.5, 0.42)), i)
			for i in 5: put(bit(Vector3(0.2, 0.3, 0.2), Color(1, 0.9, 0.45)), 10 + i)
			paint(rad, "float s = fract(w * 2.387 - t * 2.2 + d * 1.2); float tr = step(0.55, d) * step(d, 0.97) * step(0.5, s); k = tr * (0.3 + 0.5 * s) + step(0.95, d) * step(d, 0.99) * 0.7; c = mix(a.rgb, b.rgb, step(0.85, s) + step(0.95, d));", Color(0.2, 0.42, 0.26), Color(0.72, 1, 0.55))
		"hoard":   # coins, cups, a ring, and a dead man's helmet
			paint(rad, "float n = step(0.1, sin(q.x * 31.0) * sin(q.y * 29.0)); k = step(d, 0.95) * (0.5 + 0.3 * n) + step(0.9, d) * step(d, 0.96) * 0.4; c = mix(a.rgb, b.rgb, n * step(0.6, fract(t * 0.6 + q.x * 3.0 + q.y * 5.0)));", Color(0.72, 0.5, 0.14), Color(1, 0.92, 0.5))
			for i in 60: var a := i * 2.4; var r := rad * 0.9 * sqrt((i + 0.5) / 60.0); own(Fx.disc_of(0.17, 0.08, Color(1, 0.8, 0.3).darkened(0.1 * (i % 3)), Vector3(cos(a) * r, 0.08 + 0.35 * maxf(0.0, 1.0 - r / rad) * (i % 3), sin(a) * r), i % 4 == 0)).rotation = Vector3(0.4 * sin(i), a, 0.3 * cos(i * 2.0))
			for i in 4: var h := hub(about(i, 4, rad * 0.66)); bit(Vector3(0.14, 0.3, 0.14), Color(1, 0.85, 0.4), Vector3(0, 0.25, 0), false, h); bit(Vector3(0.4, 0.3, 0.4), [Color(1, 0.82, 0.35), Color(0.75, 0.8, 0.88)][i % 2], Vector3(0, 0.52, 0), i % 2 == 0, h); bit(Vector3(0.2, 0.2, 0.2), [Color(0.9, 0.2, 0.3), Color(0.25, 0.75, 1)][i % 2], Vector3(0.4, 0.2, 0.3), true, h)
		"embers":
			paint(rad, CELLS % 4.2 + "float hot = 0.5 + 0.5 * sin(t * 2.4 + id * 17.0); float coal = step(0.13, edge); vec3 body = mix(vec3(0.2, 0.1, 0.1), vec3(0.62, 0.2, 0.1), hot * smoothstep(0.55, 0.1, edge)) * (1.0 + 0.35 * step(0.0, -to.x - to.y - 0.12)); float lip = 0.93 + 0.03 * sin(w * 7.0) + 0.02 * sin(w * 11.0 + 1.0); c = mix(mix(b.rgb, vec3(1.0, 0.86, 0.42), hot), body, coal); k = step(d, lip) * 0.95;", Color(0.32, 0.12, 0.1), Color(1, 0.55, 0.2)); for i in 9: put(fire(Vector3(0.24, 0.55, 0.24), Color(1, 0.55, 0.2)), i)
		"hearth":   # three stones, and the fire between them
			paint(rad, "float r1 = step(0.9, d) * step(d, 0.97); float g = 1.0 - d; k = step(d, 0.95) * (0.22 + 0.5 * g) + r1 * 0.6; c = mix(a.rgb, b.rgb, step(0.55, g) + r1);", Color(0.75, 0.3, 0.12), Color(1, 0.78, 0.35))
			for i in 3: own(Fx.chip(Vector3(0.72, 0.62, 0.7), Color(0.45, 0.4, 0.38), about(i, 3, 0.72, 0.26), i)).rotation.y = i
			for i in 7: put(fire(Vector3(0.42, 0.95, 0.42), [Color(1, 0.45, 0.12), Color(1, 0.8, 0.35), Color(0.25, 0.95, 0.9)][i % 3]), i)
		"market":   # a cloth on the ground, and everything on it in rows
			paint(rad, "float in_ = step(d, 0.97); float band = floor(q.y * 5.0 + 0.5); float v = fract(q.y * 5.0 + 0.5) - 0.5; float u = fract(q.x * 5.0 + 0.5 * mod(band, 2.0)) - 0.5; float dia = abs(u) + abs(v); float odd = mod(abs(band), 2.0); vec3 cloth = mix(a.rgb, vec3(0.16, 0.42, 0.42), odd); vec3 mark = mix(b.rgb, vec3(0.96, 0.9, 0.76), odd); c = mix(cloth, mark, step(dia, 0.36)); c = mix(c, cloth * 0.7, step(dia, 0.22)); c = mix(c, mark, step(dia, 0.1)); c = mix(c, vec3(0.3, 0.1, 0.12), step(0.455, abs(v))); c *= 0.95 + 0.05 * sin(q.y * 160.0); c = mix(c, b.rgb, step(0.84, d)); c = mix(c, a.rgb * 0.75, step(0.87, d) * step(abs(fract(w * 3.8197) - 0.5), 0.27)); c = mix(c, vec3(0.3, 0.1, 0.12), step(0.94, d)); k = in_ * 0.92;", Color(0.72, 0.2, 0.18), Color(1, 0.85, 0.45))
			for i in 14: var p := about(i, 14, rad * (0.8 if i % 2 else 0.55)); match i % 4:
				0: bit(Vector3(0.36, 0.42, 0.36), Color(0.8, 0.4, 0.24), p + Vector3.UP * 0.21, false)
				1: for k in 3: bit(Vector3(0.14, 0.12, 0.2), Color(0.5, 0.3, 0.18), p + Vector3(0.16 * (k - 1), 0.08, 0), false)
				2: bit(Vector3(0.1, 0.7, 0.16), Color(0.15, 0.85, 0.55), p + Vector3.UP * 0.35)
				_: bit(Vector3(0.3, 0.24, 0.3), Color(0.3, 0.8, 0.65), p + Vector3.UP * 0.12)
		"hours":   # a sundial nobody can hurry
			paint(rad, "float tick = step(0.8, d) * step(d, 0.94) * step(abs(fract(w * 1.90986 + 0.5) - 0.5), 0.1); float h1 = step(d, 0.75) * step(abs(sin(w - t * 0.5)) * d, 0.045) * step(0.0, cos(w - t * 0.5)); float rim = step(0.94, d) * step(d, 0.99); float slow = step(0.5, fract(d * 4.0 - t * 0.15)); k = step(d, 0.98) * (0.3 + 0.1 * slow) + tick * 0.7 + h1 * 0.8 + rim * 0.7; c = mix(a.rgb, b.rgb, min(1.0, tick + h1 + rim));", Color(0.4, 0.34, 0.55), Color(1, 0.9, 0.6))
			for i in 12: var h := bit(Vector3(0.14, 0.7 if i % 3 == 0 else 0.4, 0.14), Color(1, 0.88, 0.55), about(i, 12, rad * 0.95, 0.25)); h.rotation.y = -TAU * i / 12
			own(Fx.disc_of(0.42, 0.16, Color(0.86, 0.74, 0.5), Vector3(0, 0.08, 0), false)); own(Fx.ball(Vector3.ONE * 0.3, Color(1, 0.85, 0.45), Vector3(0, 0.36, 0)))
			var hand := put(hub(), 0); own(Fx.limb([[0, 0, 0, 0.2, 0.14], [rad * 0.55, 0, 0, 0.14, 0.12]], Color(1, 0.86, 0.5), true), hand); var tip := own(Fx.cut("blade", Vector3(0.5, 0.14, 0.6), Color(1, 0.86, 0.5)), hand); tip.position = Vector3(rad * 0.66, 0, 0); tip.rotation.y = -PI / 2   # its tip outward
			for i in 14: put(lump(0.15 + 0.05 * (i % 3), Color(1, 0.88, 0.55) if i % 3 else Color(0.78, 0.65, 1)), 1 + i)   # sand that hardly falls
		"ages":   # twelve marks for twelve thousand years, half of them bright and half dark, and a ring within a ring going the other way
			paint(rad, "float hf = step(0.0, sin(w - t * 0.4)); float rim = step(0.955, d) * step(d, 0.99); float band = step(0.7, d) * step(d, 0.9) * step(0.12, fract(w * 1.90986 + t * 0.35)); float inn = step(0.42, d) * step(d, 0.56) * step(0.3, fract(w * 3.8197 - t * 0.8)); k = step(d, 0.985) * 0.34 + rim * 0.6 + band * 0.3 + inn * 0.4; c = mix(a.rgb, b.rgb, hf) ;", Color(0.24, 0.16, 0.42), Color(1, 0.88, 0.58))
			for i in 12: var h := hub(); put(h, i); var br := i < 6; var st := Color(0.96, 0.9, 0.72) if br else Color(0.2, 0.15, 0.32); own(Fx.disc_of(0.32, 0.2, st, Vector3(0, 0.1, 0), false), h); own(Fx.limb([[0, 0.1, 0, 0.4, 0.4], [0, 0.6, 0, 0.3, 0.3], [0, 1.25, 0, 0.34, 0.34]], st), h); own(Fx.ball(Vector3.ONE * 0.46, Color(1, 0.8, 0.35) if br else Color(0.65, 0.4, 1), Vector3(0, 1.6, 0)), h)
			for i in 24: put(bit(Vector3(0.62, 0.14, 0.16), Color(1, 0.9, 0.6) if i % 4 else Color(0.75, 0.55, 1)), 100 + i)
		"epic":   # one long scroll unrolled into a ring, with the people in it walking on it
			paint(rad, "float an = w / 6.28319 + 0.5; float row = floor((d - 0.665) / 0.082); float n = 44.0 + row * 7.0; vec2 f = vec2(fract(an * n) - 0.5, fract((d - 0.665) / 0.082) - 0.5) * 2.7; f.x *= 0.95; float h = floor(fract(sin(floor(an * n) * 12.9 + row * 78.2) * 43758.5) * 8.0); float on = step(0.0, row) * step(row, 2.0); float l = length(f); float s = 0.0;
if (h < 1.0) s = step(abs(l - 0.72), 0.17); else if (h < 2.0) s = max(step(abs(f.y - 0.72), 0.17), step(abs(f.x), 0.17)) * step(abs(f.x), 0.8) * step(abs(f.y), 0.9);
else if (h < 3.0) s = step(abs(abs(f.x) - (0.9 - f.y) * 0.42), 0.17) * step(abs(f.y), 0.9); else if (h < 4.0) s = max(step(abs(abs(f.x) - 0.62), 0.16), step(abs(f.y), 0.15) * step(abs(f.x), 0.7)) * step(abs(f.y), 0.9);
else if (h < 5.0) s = max(step(abs(f.x + 0.5), 0.16), step(0.0, 0.16 - abs(abs(f.y) - 0.74)) * step(abs(f.x), 0.62)) * step(abs(f.y), 0.9) + step(abs(f.y), 0.14) * step(abs(f.x + 0.1), 0.5); else if (h < 6.0) s = step(abs(f.x), 0.17) * step(abs(f.y), 0.9) + step(abs(length(f - vec2(0.0, 0.2)) - 0.5), 0.15) * step(f.y, 0.7); else if (h < 7.0) s = max(step(abs(abs(f.x) - 0.62), 0.16), step(abs(f.y - 0.74), 0.16) * step(abs(f.x), 0.7)) * step(abs(f.y), 0.9);
float line = min(1.0, s) * on; float roll = step(0.62, d) * step(d, 0.96); float rim = step(abs(d - 0.95), 0.012) + step(abs(d - 0.63), 0.012); k = roll * 0.88; c = mix(mix(a.rgb * (0.94 + 0.05 * sin(w * 60.0)), vec3(0.36, 0.2, 0.13), line), b.rgb, min(1.0, rim));", Color(0.97, 0.88, 0.66), Color(1, 0.7, 0.3))
			var who := ["achilles", "polyphemus", "patroclus", "atalanta"]; for i in 4: put(ghost(who[i], 2.2 if i != 1 else 2.9, Color(1, 0.85, 0.5, 0.5)), i)
			for i in 14: put(Fx.shot("syllable"), 10 + i)
		"lake":
			paint(rad, "float r1 = step(abs(fract(d * 3.0 - t * 0.3) - 0.5), 0.05); float moon = step(length(q - vec2(0.25, -0.2)), 0.2 + 0.015 * sin(t * 2.0 + q.y * 30.0)); k = step(d, 0.95) * 0.62 + r1 * 0.2; c = mix(a.rgb, b.rgb, moon + r1 * 0.5);", Color(0.12, 0.22, 0.42), Color(0.9, 0.96, 1))
			for i in 3: put(swim(), i)
			for i in 12: var a := TAU * i / 12.0 + 0.2; for k in 2: bit(Vector3(0.07, 0.8 + 0.2 * k, 0.07), Color(0.45, 0.55, 0.35), Vector3(cos(a + 0.06 * k), 0.4, sin(a + 0.06 * k)) * Vector3(rad * 0.97, 1, rad * 0.97), false)
		"fold":   # hurdles in a ring, straw, and two sheep
			paint(rad, "vec3 straw = a.rgb; float hay = 0.0; for (int i = 0; i < 4; i++) { float an = float(i) * 0.83 + 0.35; vec2 u = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * q * vec2(3.2, 13.0) + float(i) * 3.7; float row = floor(u.y); u.x += fract(sin(row * 91.7 + float(i)) * 437.5); float hh = fract(sin(dot(vec2(floor(u.x), row), vec2(12.9, 78.2))) * 437.5); vec2 f = fract(u) - 0.5; float one = step(length(vec2(max(abs(f.x) - 0.3, 0.0) * 4.0, f.y)), 0.2) * step(0.5, hh); straw = mix(straw, b.rgb * (0.72 + 0.34 * hh), one); hay = max(hay, one); } float lip = 0.94 + 0.02 * sin(w * 9.0) + 0.015 * sin(w * 17.0); c = straw; k = step(d, lip) * (0.62 + 0.3 * hay);", Color(0.6, 0.46, 0.22), Color(1, 0.86, 0.5))
			for i in 14: var a := TAU * i / 14.0; var h := hub(Vector3(cos(a), 0, sin(a)) * rad); h.rotation.y = -a; bit(Vector3(0.12, 0.8, 0.12), Color(0.45, 0.3, 0.2), Vector3(0, 0.4, 0), false, h); for y in [0.3, 0.6]: bit(Vector3(0.09, 0.09, rad * 0.44), Color(0.62, 0.44, 0.28), Vector3(0, y, 0), false, h)
			for i in 2: var h := hub(); put(h, i); own(Fx.cumulus(Vector3(0.78, 0.95, 1.0), Color(1.0, 0.97, 0.9), Vector3(0, 0.5, 0), i), h); bit(Vector3(0.24, 0.24, 0.26), Color(0.25, 0.2, 0.2), Vector3(0, 0.62, -0.4), false, h); for x in [-0.14, 0.14]: for z in [-0.2, 0.2]: bit(Vector3(0.09, 0.3, 0.09), Color(0.25, 0.2, 0.2), Vector3(x, 0.15, z), false, h)
		"fafnir":   # it pours out in front of him, and gold goes with it
			paint(7.2, "float an = abs(atan(q.x, -q.y)); float n = sin(d * 17.0 - t * 15.0 + 2.2 * sin(w * 13.0) + 1.5 * sin(w * 29.0 + t * 4.0)); float lick = 0.36 + 0.035 * sin(d * 21.0 - t * 14.0) + 0.02 * sin(d * 47.0 - t * 19.0); k = step(an, lick) * step(d, 0.93 + 0.04 * sin(w * 31.0 + t * 9.0)) * (0.62 + 0.2 * step(0.3, n)) * smoothstep(0.04, 0.16, d); c = mix(a.rgb * (1.0 + 0.5 * step(-0.45, n)), b.rgb, step(0.3, n)); c = mix(c, vec3(1.0, 0.95, 0.6), step(0.88, n) * step(an, 0.2));", Color(0.3, 0.45, 0.08), Color(0.8, 1, 0.35))
			var gas := [Fx.spirit(Color(0.55, 0.85, 0.16, 0.62)), Fx.spirit(Color(0.78, 1.0, 0.36, 0.55)), Fx.spirit(Color(0.36, 0.58, 0.1, 0.62))]
			for i in 34: var n := lump(0.5 + 0.16 * (i % 3), Color.WHITE); n.get_child(0).material_override = gas[i % 3]; put(n, i)
		"xiuhtecuhtli":   # every light goes out; one small one is being made
			paint(rad, "float g = min(1.0, t * 5.0); k = step(d, g) * (0.78 - 0.12 * step(0.5, fract(d * 6.0 + t))); float spark = step(d, 0.1 + 0.05 * sin(t * 30.0)); c = mix(a.rgb, b.rgb, spark); k += spark;", Color(0.03, 0.03, 0.08), Color(1, 0.6, 0.2))
			for i in 4: put(bit(Vector3(0.2, 1.5, 0.2), Color(0.3, 0.22, 0.2), Vector3.ZERO, false), i)
			for i in 12: put(bit(Vector3.ONE * 0.16, Color(1, 0.7, 0.3)), 10 + i)
		"newfire":   # four roads of flame and a turquoise heart
			for i in 32: put(fire(Vector3(0.7, 1.6, 0.7), [Color(1, 0.42, 0.12), Color(1, 0.75, 0.3), Color(0.2, 0.95, 0.9)][i % 3]), i)
			paint(rad, "float x = min(abs(q.x), abs(q.y)); float arm = step(x, 0.13); float r1 = step(abs(d - min(1.0, t * 2.2)), 0.05); k = step(d, 0.98) * (0.3 + 0.45 * arm + 0.6 * r1); c = mix(a.rgb, b.rgb, max(arm, r1));", Color(0.85, 0.32, 0.1), Color(1, 0.85, 0.4))
		"itzpapalotl":   # two wings edged with knives, as wide as she can reach
			for s in [-1, 1]:
				var h := hub(Vector3(0, 0.75, 0)); put(h, s)
				for i in 9:
					var q := i / 8.0; var far := rad_of() * (0.35 + 0.65 * sin(PI * (0.25 + 0.6 * q))); var a := lerpf(-1.05, 0.95, q); var way := Vector3(cos(a) * s, 0, sin(a)); var f := own(Fx.cut("petal", Vector3(0.95, 0.12, far * 1.15), Color(0.34, 0.22, 0.56).lightened(0.08 * (i % 3)), way * far * 0.5, false), h); f.rotation.y = atan2(-way.x, -way.z); own(Fx.cut("leaf", Vector3(0.42, 0.14, 1.1), Color(0.85, 0.75, 1), way * far), h).rotation.y = f.rotation.y
					if i % 3 == 1: own(Fx.disc_of(0.34, 0.2, Color(1, 0.45, 0.35), way * far * 0.68), h); own(Fx.disc_of(0.17, 0.26, Color(1, 0.8, 0.45), way * far * 0.68), h)
			paint(5.0, "float r1 = step(0.95, d) * step(d, 0.99); k = r1 * 0.7;", Color(0.75, 0.6, 1))
		"lilith":   # the dark goes outward with owls in it
			paint(rad, "float g = min(1.0, t * 3.0); float n = sin(w * 7.0 + 4.0 * sin(d * 8.0 - t * 2.0)); k = step(d, g * (0.94 + 0.04 * n)) * (0.66 + 0.1 * step(0.2, n)); float st = step(0.985, fract(sin(dot(floor(q * 24.0), vec2(12.9, 78.2))) * 437.5)) * step(length(fract(q * 24.0) - 0.5), 0.34); c = mix(a.rgb, b.rgb, st + step(abs(d - g), 0.02)); k += st * 0.3;", Color(0.07, 0.03, 0.12), Color(1, 0.35, 0.5))
			for i in 7: put(Beasts.make("nightowl"), i)
			var mo := hub(Vector3(0, 0, 0)); put(mo, -1); own(Fx.cut("moon", Vector3(2.4, 0.4, 2.4), Color(1, 0.88, 0.75)), mo)
		"caer_ibormeith":   # swans, two by two, a chain between each pair, round the lake
			for i in 12: var s := Beasts.swan(); s.scale = Vector3.ONE * 1.15; put(s, i)
			for i in 6: put(bit(Vector3(0.09, 0.09, 1.0), Color(0.88, 0.95, 1)), 100 + i)
			paint(rad, "float r1 = step(abs(fract(d * 4.0 - t * 1.2) - 0.5), 0.07); k = step(d, 0.99) * (0.4 + 0.35 * r1) + step(0.95, d) * step(d, 0.99) * 0.5; c = mix(a.rgb, b.rgb, r1 + step(0.95, d));", Color(0.14, 0.22, 0.45), Color(0.88, 0.95, 1))
		"geshtinanna":   # the tablet itself, face up, and a line drawn through every name on it
			paint(rad, "\n#define WEDGE(p) max(step(abs((p).x), (0.02 - (p).y) * 0.62) * step(-0.55, (p).y), step(abs((p).x), 0.07) * step(abs((p).y), 0.6))\n vec2 z = q / vec2(0.76, 0.9); vec2 cor = max(abs(z) - vec2(0.84), 0.0); float e = length(cor) / 0.16; float in_ = step(e, 1.0); vec2 g0 = vec2(9.0, 7.0); vec2 u = (z / 1.72 + 0.5) * g0; vec2 g = floor(u); vec2 f = (fract(u) - 0.5) * 2.2; float body = step(max(abs(z.x), abs(z.y)), 0.86); float h = floor(fract(sin(dot(g, vec2(12.9, 78.2))) * 43758.5) * 5.0); float s = 0.0; vec2 side = vec2(f.y, f.x);
if (h < 1.0) s = max(WEDGE(f + vec2(0.35, 0.0)), WEDGE(f - vec2(0.35, 0.0)));
else if (h < 2.0) s = max(WEDGE(side + vec2(0.4, 0.0)), max(WEDGE(side - vec2(0.4, 0.0)), WEDGE(f - vec2(0.45, 0.0))));
else if (h < 3.0) s = max(WEDGE(side), WEDGE(f + vec2(0.1, 0.0)));
else if (h < 4.0) s = max(WEDGE(f + vec2(0.55, 0.1)), max(WEDGE(f + vec2(0.0, 0.1)), WEDGE(f - vec2(0.55, -0.1))));
s *= body; float rule = step(abs(fract(u.y + 0.5) - 0.5), 0.025) * body; float cut = step(abs(f.y - 0.12 * sin(u.x * 2.0)), 0.13) * body * step(u.x, (t * 1.6 - g.y * 0.11) * 22.0); vec3 clay = a.rgb * (0.94 + 0.05 * sin(q.x * 9.0 + 2.0 * sin(q.y * 7.0))) * mix(1.0, 0.8, smoothstep(0.5, 1.0, e)); clay = mix(clay, a.rgb * 1.2, smoothstep(0.35, 0.5, e) * smoothstep(0.75, 0.6, e)); c = mix(mix(clay, a.rgb * 0.45, max(s, rule * 0.5)), b.rgb, cut); k = in_ * 0.9;", Color(0.76, 0.54, 0.38), Color(1, 0.35, 0.7))
			put(Fx.shot("wedge"), 0); hang(men, true, func(_f): var x := Node3D.new(); for s in [-1, 1]: var b := Fx.cut("blade", Vector3(0.16, 0.12, 0.95), Color(1, 0.35, 0.6)); b.rotation = Vector3(0, 0.78 * s, 0); x.add_child(b); return x)
		"hut":   # it turns to look at you, and it stamps
			paint(rad, "float r1 = step(0.93, d) * step(d, 0.99); float wave = fract(t); float ring = step(abs(d - wave), 0.035); float path = step(abs(q.x), 0.06 + 0.03 * sin(q.y * 14.0)) * step(0.0, q.y); k = step(d, 0.99) * (0.38 + 0.4 * r1 + 0.45 * ring + 0.2 * path); c = mix(mix(a.rgb, vec3(0.5, 0.4, 0.25), path), b.rgb, min(1.0, ring + r1));", Color(0.14, 0.24, 0.12), Color(0.85, 1, 0.4))
			var h := hub(); put(h, 0); h.scale = Vector3.ONE * 0.72; bit(Vector3(2.3, 1.5, 2.0), Color(0.45, 0.31, 0.2), Vector3(0, 2.35, 0), false, h); for i in 4: bit(Vector3(2.42, 0.1, 2.12), Color(0.32, 0.21, 0.14), Vector3(0, 1.8 + 0.38 * i, 0), false, h)
			for s in [-1, 1]: var r := bit(Vector3(1.75, 0.26, 2.7), Color(0.75, 0.6, 0.3), Vector3(0.68 * s, 3.55, 0), false, h); r.rotation.z = -0.75 * s; bit(Vector3(0.42, 0.44, 0.1), Color(1, 0.85, 0.3), Vector3(0.68 * s, 2.55, 1.02), true, h); bit(Vector3(0.2, 0.5, 0.2), Color(0.3, 0.2, 0.14), Vector3(0.3 * s, 4.5, 1.2), false, h).rotation.z = -0.5 * s
			bit(Vector3(0.52, 0.85, 0.1), Color(0.95, 0.45, 0.15), Vector3(0, 2.05, 1.02), true, h); bit(Vector3(0.4, 0.8, 0.4), Color(0.4, 0.36, 0.36), Vector3(-0.7, 4.0, -0.5), false, h)
			for s in [-1, 1]:
				var l := hub(); put(l, s); l.scale = Vector3.ONE * 0.72; bit(Vector3(0.34, 1.0, 0.34), Color(0.95, 0.7, 0.2), Vector3(0, 1.25, 0.15), false, l).rotation.x = 0.4; bit(Vector3(0.26, 0.95, 0.26), Color(0.95, 0.7, 0.2), Vector3(0, 0.5, 0.12), false, l).rotation.x = -0.35
				for z in [-0.5, 0.0, 0.5]: bit(Vector3(0.17, 0.15, 0.85), Color(1, 0.78, 0.25), Vector3(0.6 * sin(z) , 0.1, 0.55), false, l).rotation.y = z
				bit(Vector3(0.17, 0.15, 0.45), Color(1, 0.78, 0.25), Vector3(0, 0.1, -0.2), false, l)
			for i in 14: var p := hub(about(i, 14, rad * 0.97)); bit(Vector3(0.14, 1.0, 0.14), Color(0.88, 0.84, 0.72), Vector3(0, 0.5, 0), false, p); if i % 2: bit(Vector3(0.34, 0.32, 0.34), Color(0.95, 0.92, 0.8), Vector3(0, 1.15, 0), false, p); bit(Vector3(0.36, 0.1, 0.36), Color(0.7, 1, 0.3), Vector3(0, 1.17, 0), true, p)
		"itztlacoliuhqui":   # one hooked blade of black glass on a long arm, reaching out of him, back and forth; the field freezes under it
			var s := hub(Vector3(0, 1.0, 0)); put(s, 0); own(Fx.limb([[0, 0, -0.8, 0.2, 0.2], [0.08, 0, -rad * 0.5, 0.26, 0.24], [0, 0, -rad + 0.5, 0.22, 0.22]], Color(0.42, 0.3, 0.24)), s); own(Fx.ball(Vector3(0.6, 0.46, 0.5), Color(0.95, 0.93, 0.85), Vector3(0, 0, -rad + 0.7)), s)
			var back := []; var keen := []; for i in 9: var a := i * 0.19; var w := 1.2 * (1.0 - i * 0.115); var at := Vector3(2.9 * sin(a), 0, -rad + 0.35 + 2.4 * (1.0 - cos(a))); back.append([at.x, 0.0, at.z, 0.3 * (1.0 - i * 0.09), w]); var out_ := Vector3(-sin(a), 0, cos(a)) * w * 0.46; keen.append([at.x + out_.x, 0.02, at.z + out_.z, 0.34 * (1.0 - i * 0.09), 0.26 * (1.0 - i * 0.09)])
			own(Fx.limb(back, Color(0.1, 0.13, 0.2), false, true), s); own(Fx.limb(keen, Color(0.6, 0.98, 1), true, true), s)
			for i in 20: var a := PI + PI * (i + 0.5) / 20.0; var r := rad * (0.55 + 0.4 * fmod(i * 0.618, 1.0)); var st := own(Fx.cone(Vector3(0.26, 0.6 + 0.12 * (i % 4), 0.26), Color(0.8, 0.95, 1), Vector3(cos(a) * r, 0.3, sin(a) * r), true)); st.rotation.z = 0.35 * sin(i * 2.0)
			paint(rad, CELLS % 5.0 + "float line = step(edge, 0.05); float glint = step(0.0, -to.x - to.y - 0.25); float lip = 0.95 + 0.03 * sin(w * 13.0); k = step(d, lip) * step(q.y, 0.1 + 0.05 * sin(q.x * 14.0)) * (0.5 + 0.12 * id + 0.35 * line + 0.15 * glint); c = mix(a.rgb * (0.85 + 0.4 * id), b.rgb, max(line, glint * 0.5));", Color(0.36, 0.6, 0.7), Color(0.88, 0.99, 1))
		"peak":   # Thrymheim: grey rock, white shoulders, and a hall with its lights on
			var h := hub(); put(h, 0)
			for q in [[0.0, 0.0, 1.15, 4.3, 0], [-0.52, 0.2, 0.78, 2.7, 1], [0.55, 0.1, 0.8, 3.0, 2], [0.12, 0.5, 0.86, 2.0, 3], [-0.2, -0.5, 0.8, 2.6, 4]]:   # across, deep, width, height, which break: each a rock with the same rock in white laid over its top
				var at := Vector3(q[0] * rad * 0.8, q[3] * 0.4, q[1] * rad * 0.8); var big := Vector3(q[2] * rad, q[3], q[2] * rad * 0.95)
				var a := own(Fx.chip(big, Color(0.46, 0.51, 0.63), at, q[4]), h); var b := own(Fx.chip(big * Vector3(0.88, 0.42, 0.88), Color(0.86, 0.93, 1), at + Vector3.UP * q[3] * 0.315, q[4]), h); a.rotation.y = q[4] * 1.3; b.rotation.y = a.rotation.y
			for i in 9: var a := TAU * i / 9; var tall := 1.5 + 0.5 * (i % 3); var c := own(Fx.cone(Vector3(0.62, tall, 0.62), Color(0.6, 0.85, 1), Vector3(cos(a) * rad * 0.82, tall * 0.4, sin(a) * rad * 0.82)), h); c.rotation = Vector3(0.4 * sin(a), 0, -0.4 * cos(a))
			own(Fx.made(Vector3(1.4, 0.8, 0.95), Color(0.5, 0.32, 0.2), Vector3(0, 4.05, 0.1)), h)
			for s in [-1, 1]: own(Fx.made(Vector3(1.05, 0.16, 1.25), Color(0.95, 0.98, 1), Vector3(0.38 * s, 4.68, 0.1)), h).rotation.z = -0.7 * s; own(Fx.made(Vector3(0.24, 0.32, 0.06), Color(1, 0.82, 0.38), Vector3(0.38 * s, 4.05, 0.59), true), h)
			paint(rad, "k = step(d, min(1.0, t * 7.0)) * 0.6; c = mix(a.rgb, b.rgb, step(0.3, sin(w * 9.0 + d * 8.0)));", Color(0.6, 0.72, 0.85), Color(0.95, 0.98, 1))
		"walpurgis":   # a bonfire, and the witches going round it
			for i in 5: var l := bit(Vector3(0.24, 1.7, 0.24), Color(0.32, 0.2, 0.15), about(i, 5, 0.45, 0.65), false); l.rotation = Vector3(0.45 * sin(TAU * i / 5), 0, -0.45 * cos(TAU * i / 5)) * -1.0
			for i in 4: put(bit(Vector3(0.95 - 0.2 * i, 0.8, 0.95 - 0.2 * i), Color(1, 0.35 + 0.17 * i, 0.12 + 0.1 * i), Vector3(0, 0.8 + 0.6 * i, 0)), -1 - i)
			for i in 8:
				var h := hub(); own(Fx.limb([[0, 0.2, 0.1, 0.62, 0.62], [0, 0.65, 0, 0.5, 0.46], [0, 1.05, 0, 0.4, 0.34]], Color(0.2, 0.1, 0.24)), h); own(Fx.ball(Vector3(0.4, 0.42, 0.4), Color(0.55, 0.8, 0.45), Vector3(0, 1.26, 0), false), h); own(Fx.disc_of(0.42, 0.08, Color(0.14, 0.07, 0.18), Vector3(0, 1.45, 0), false), h); own(Fx.limb([[0, 1.45, 0, 0.44, 0.44], [0, 1.8, 0, 0.24, 0.24], [0.06, 2.05, 0.14, 0.05, 0.05]], Color(0.14, 0.07, 0.18)), h)
				bit(Vector3(0.1, 0.1, 2.0), Color(0.6, 0.42, 0.25), Vector3(0, 0.45, 0), false, h); bit(Vector3(0.34, 0.3, 0.55), Color(0.95, 0.7, 0.3), Vector3(0, 0.45, 1.15), false, h); put(h, i)
			paint(rad, "float a5 = mod(w + t * 0.4, 1.25664) - 0.62832; float star = step(abs(d * cos(a5) - 0.36 + 0.0), 0.02) * step(d, 0.95); float r1 = step(0.9, d) * step(d, 0.96); c = mix(a.rgb, b.rgb, star + r1); k = max(step(d, 0.96) * 0.45, (star + r1) * 0.85);", Color(0.2, 0.05, 0.12), Color(1, 0.35, 0.2))
		"uriel":   # the sword of Eden, as long as it reaches; it lies along the blow that is being struck
			var s := hub(Vector3(0, 1.0, 0)); put(s, 0); own(Fx.limb([[0, 0, -1.1, 0.5, 0.26], [0, 0, -rad * 0.5, 0.74, 0.32], [0, 0, -rad * 0.82, 0.6, 0.28], [0, 0, -rad, 0.06, 0.06]], Color(1, 0.55, 0.18), true), s); own(Fx.limb([[0, 0.05, -1.1, 0.24, 0.34], [0, 0.05, -rad * 0.55, 0.34, 0.4], [0, 0.05, -rad + 0.35, 0.05, 0.08]], Color(1, 0.97, 0.75), true), s)
			own(Fx.limb([[-0.85, 0, -1.14, 0.22, 0.22], [-0.35, 0, -0.98, 0.3, 0.32], [0.35, 0, -0.98, 0.3, 0.32], [0.85, 0, -1.14, 0.22, 0.22]], Color(1, 0.8, 0.35), true), s); own(Fx.limb([[0, 0, -0.95, 0.2, 0.2], [0, 0, -0.35, 0.18, 0.18]], Color(0.75, 0.55, 0.3)), s)
			for i in 9: put(fire(Vector3(0.5, 1.15, 0.4), Color(1, 0.4 + 0.05 * (i % 4), 0.12), s), i + 1)
			paint(rad, "float h = mod(-w - 1.5708 + 0.4 - t * 5.236, 6.28319); float lick = 0.5 + 0.5 * sin(d * 26.0 + 5.0 * sin(h * 3.0) - t * 9.0); k = step(d, 0.98) * step(0.2, d) * smoothstep(2.6, 0.0, h + lick * 0.7) * 0.8; c = mix(a.rgb, b.rgb, step(0.62, lick + 0.35 * (1.0 - h / 2.6)));", Color(1, 0.5, 0.13), Color(1, 0.86, 0.42))
		# --- let go at once
		"persephone":   # flowers run outward over the floor and stay while the roots hold
			for i in 48: var r := rad * sqrt((i + 0.5) / 48.0); var a := i * 2.4; var f := flower([Color(1, 0.55, 0.75), Color(1, 0.82, 0.9), Color(0.8, 0.55, 1)][i % 3], 1.3); add_child(f); f.position = Vector3(cos(a) * r, 0, sin(a) * r); put(f, r / rad)
			paint(rad, "float e = min(1.0, t * 3.2); k = step(d, e) * (0.3 + 0.25 * step(0.4, sin(q.x * 17.0) * sin(q.y * 17.0)));", Color(0.3, 0.65, 0.28))
			hang(men, true, func(_f): var n := Node3D.new(); for k in 6: var v := bit(Vector3(0.14, 1.3, 0.14), Color(0.3, 0.55, 0.25), about(k, 6, 0.6, -1.5), false, n); v.rotation = Vector3(0.35 * sin(k), 0, 0.35 * cos(k)); return n)
		"tuer_shen":   # a red thread from the Rabbit God to every heart it pulls
			hang(men, true, func(f): var n := Node3D.new(); for x in [-1, 1]: var hf := own(Fx.ball(Vector3(0.42, 0.68, 0.26), Color(1, 0.25, 0.4), Vector3(0.13 * x, 0, 0)), n); hf.rotation.z = -0.65 * x; put(bit(Vector3(0.09, 0.09, 1.0), Color(1, 0.22, 0.3)), f); return n)
			paint(rad, "vec2 h = vec2(abs(q.x), 0.86 - q.y) / (1.5 - 0.06 * sin(t * 9.0)); vec2 h1 = h - vec2(0.25, 0.75); vec2 h2 = h - vec2(0.0, 1.0); vec2 h3 = h - 0.5 * max(h.x + h.y, 0.0); float e = h.x + h.y > 1.0 ? length(h1) - 0.35355 : sqrt(min(dot(h2, h2), dot(h3, h3))) * sign(h.x - h.y); k = step(e, 0.0) * 0.32 + step(e, 0.0) * step(-0.035, e) * 0.5;", Color(1, 0.3, 0.42))
		"medusa":   # an eye opens under her, and the floor turns to stone
			paint(rad, CELLS % 6.0 + "float o = min(1.0, t * 5.0); float lid = 0.6 * o * (1.0 - q.x * q.x); float e = step(abs(q.y), lid) * step(abs(q.x), 1.0); float iris = step(d, 0.5) * e; float slit = step(abs(q.x), 0.1 * (1.0 - q.y * q.y * 4.2)) * iris; float fib = 0.5 + 0.5 * sin(w * 34.0 + 3.0 * sin(w * 7.0) + d * 9.0); vec3 eye = mix(a.rgb * mix(0.55, 1.0, smoothstep(0.5, 0.1, d)), vec3(1.0, 0.95, 0.45), fib * smoothstep(0.42, 0.12, d) * 0.7); eye = mix(eye, a.rgb * 0.3, step(0.45, d)); vec3 stone = b.rgb * (0.78 + 0.3 * id) * mix(0.55, 1.0, step(0.05, edge)); vec3 white = vec3(0.93, 0.95, 0.84) * mix(0.72, 1.0, smoothstep(0.0, 0.16, lid - abs(q.y))); c = mix(stone, mix(white, eye, iris), e); c = mix(c, vec3(0.03, 0.06, 0.03), max(slit, e * step(lid - abs(q.y), 0.025))); c = mix(c, vec3(1.0), step(length(q - vec2(-0.16, -0.17)), 0.06) * e); float grown = min(1.0, t * 3.0) * (0.95 + 0.03 * sin(w * 9.0)); k = max(e * 0.84, step(d, grown) * 0.68);", Color(0.5, 0.95, 0.22), Color(0.6, 0.6, 0.57))
			hang(men, true, func(_f): var n := Node3D.new(); for k in 7: var z := own(Fx.cone(Vector3(0.55, 1.0 + 0.3 * (k % 2), 0.5), Color(0.6, 0.6, 0.57), about(k, 7, 0.62, -1.6)), n); z.rotation = Vector3(0.12 * sin(k), k, 0.12 * cos(k)); return n)
			for i in 18: var st := own(Fx.cone(Vector3(0.55, 0.75 + 0.25 * (i % 3), 0.55), Color(0.56, 0.56, 0.54), about(i, 18, rad * 0.96))); st.rotation = Vector3(0.3 * sin(TAU * i / 18), 0, -0.3 * cos(TAU * i / 18)); put(st, i)
		"poseidon":   # the floor breaks along eight cracks and the sea comes up through them
			for i in 6: for k in 4:
				var a := TAU * i / 6 + 0.3 + 0.1 * sin(k * 2.1 + i); var r := rad * (k + 1.0) / 4.3
				if k % 2 == 0: var s := bit(Vector3(0.55, 1.1, 0.5), Color(0.48, 0.44, 0.4), Vector3(cos(a) * r, 0, sin(a) * r), false); s.rotation = Vector3(0.4 * sin(i), a, 0.4); put(s, r / rad)
				else: var jet := fire(Vector3(0.6, 2.8, 0.6), Color(0.35, 0.8, 0.95)); jet.position = Vector3(cos(a) * r, 0, sin(a) * r); put(jet, r / rad)
			paint(rad, "float z = abs(sin((w - 0.3) * 3.0 + 0.4 * sin(d * 14.0))); k = step(z, 0.16 * (1.15 - d) + 0.03) * step(d, min(1.0, t * 5.0)); c = mix(a.rgb, b.rgb, step(z, 0.05));", Color(0.05, 0.14, 0.18), Color(0.4, 0.9, 1))
		"horus":   # the sun rises on his right, the moon on his left
			put(sun(0.95), 1); var m := hub(); own(Fx.cut("moon", Vector3(2.2, 0.45, 2.2), Color(0.8, 0.88, 1)), m)
			put(m, -1); paint(rad, "float ray = step(0.35, sin(w * 14.0)); c = mix(a.rgb, b.rgb, step(q.x, 0.0)); k = step(d, min(1.0, t * 5.0)) * (0.2 + 0.45 * ray);", Color(1, 0.78, 0.25), Color(0.72, 0.82, 1))
		"morana":   # winter goes out from her, and spring comes after it over the same ground; those who will get up again wear a wreath
			for i in 48: put(flower([Color(1, 0.55, 0.7), Color(1, 0.88, 0.45), Color(1, 0.98, 0.95)][i % 3], 0.8), i)
			for i in 20: put(own(Fx.cone(Vector3(0.42, 1.3, 0.42), Color(0.72, 0.9, 1), Vector3.ZERO, true)), -1 - i)
			paint(rad, CELLS % 6.0 + "float win = step(d, t * 2.6) * step(t * 1.6 - 0.75 + 0.04 * sin(w * 9.0) + 0.03 * sin(w * 15.0), d); float spr = step(d, t * 1.6 - 0.75); float line = smoothstep(0.1, 0.02, edge); float tuft = step(0.62, id) * step(length(to), 0.3); float out_ = clamp(2.4 - t, 0.0, 1.0); k = step(d, 0.99) * out_ * (win * 0.78 + (1.0 - win) * spr * (0.5 + 0.2 * tuft)); vec3 snow = a.rgb * (0.9 + 0.14 * id) + 0.12 * line; vec3 green = mix(b.rgb * 0.75, b.rgb * 1.25, tuft); c = mix(green, snow, win);", Color(0.88, 0.96, 1), Color(0.4, 0.75, 0.32))
			var crown := func(_f): var o := Node3D.new(); for i in 10: var a := TAU * i / 10.0; var lf := Fx.cut("leaf" if i % 2 else "petal", Vector3(0.28, 0.16, 0.42), [Color(1, 0.5, 0.65), Color(0.45, 0.85, 0.4)][i % 2], Vector3(cos(a), 0, sin(a)) * 0.58); lf.rotation.y = -a + 0.5; o.add_child(lf); return o
			hang(men, false, crown); var mine: Node3D = crown.call(man); add_child(mine); mine.top_level = true; heads.append([mine, man])
		"heimdall":   # the sound goes out as rainbows
			for i in 7: put(own(Fx.hoop(1.0, 0.042, Color.from_hsv(i * 0.13, 0.62, 1.0, 0.72), Vector3(0, 0.25, 0))), i)
		"siren":   # rings and notes close in on her: that is the way everyone is going
			paint(rad, "float j = fract(d * 5.0 + t * 1.6); k = step(j, 0.24) * step(d, 0.98) * (0.35 + 0.4 * step(0.0, sin(w * 24.0))); c = mix(a.rgb, b.rgb, d);", Color(0.62, 1, 0.82), Color(0.12, 0.72, 0.66))
			for i in 16: var n := Fx.shot("note"); n.scale = Vector3.ONE * 1.9; put(n, i)
			hang(men, true, func(_f): var n := Fx.shot("lullaby"); n.scale = Vector3.ONE * 0.9; return n)
		"pythia":   # a laurel of light over everyone who can't fall
			for f: Fighter in men:
				if f.b.alive and f.b.team == man.b.team and f.b.pos.distance_to(man.b.pos) < rad + f.b.r:
					var n := Node3D.new(); add_child(n); n.top_level = true; heads.append([n, f])
					for k in 12: var l := own(Fx.cut("leaf", Vector3(0.22, 0.09, 0.44), Color(1, 0.88, 0.45) if k % 2 else Color(0.5, 0.95, 0.6), about(k, 12, 0.72)), n); l.rotation.y = -TAU * k / 12 + 0.5
			paint(2.6, "float ring = step(0.88, d) * step(d, 0.98) + step(0.52, d) * step(d, 0.58); float key = step(0.0, sin(w * 12.0 + t)) * step(0.62, d) * step(d, 0.82); k = (ring + key * 0.7) * 0.6;", Color(0.65, 1, 0.75))
		# --- on yourself: seen by everyone for as long as it holds
		"achilles":   # black water all round, except behind the heel, where a red mark says so
			paint(1.75, "float back = step(0.72, q.y / max(d, 0.01)); float sw = sin(w * 5.0 - d * 9.0 + t * 4.0 + 1.2 * sin(w * 2.0)); float inn = 0.5 + 0.03 * sin(w * 9.0 - t * 3.0); float r1 = step(inn, d) * step(d, 0.94 + 0.025 * sin(w * 11.0 + t * 4.0)); float crest = step(0.72, sw); float rim = step(0.88, d) + step(d, inn + 0.05); c = mix(a.rgb * (1.0 + 1.2 * smoothstep(-0.4, 0.7, sw)), b.rgb, max(crest, min(1.0, rim) * 0.8)); c = mix(c, vec3(1.0, 0.24, 0.16), back); k = r1 * mix(0.92, 0.9 * step(0.0, sin(t * 10.0)), back);", Color(0.07, 0.1, 0.24), Color(0.4, 0.5, 1))
			for i in 12: if absf(i - 3.0) > 1.2: put(fire(Vector3(0.4, 0.8, 0.4), Color(0.25, 0.33, 0.85)), i)
		"polyphemus":
			var e := hub(); put(e, -1); var lid := own(Fx.cut("leaf", Vector3(0.8, 0.2, 1.35), Color(1, 0.95, 0.85)), e); lid.rotation.y = PI / 2; own(Fx.disc_of(0.29, 0.26, Color(1, 0.2, 0.1)), e); own(Fx.disc_of(0.13, 0.32, Color(0.1, 0, 0)), e)
			for i in 9: put(bit(Vector3(0.45, 0.4, 0.45), Color(0.5, 0.42, 0.34), Vector3.ZERO, false), i)
			paint(2.0, "float j = fract(d * 1.5 - t * 1.8); k = step(0.7, j) * step(d, 0.95) * 0.7 * step(-0.4, sin(w * 9.0));", Color(1, 0.22, 0.12))
		"atalanta":   # a ring of arrows, already drawn
			for i in 6: var n := Fx.shot("arrow"); n.scale = Vector3.ONE * 1.25; put(n, i)
			paint(1.7, "float r1 = step(0.86, d) * step(d, 0.97); float tick = step(0.6, d) * step(d, 0.86) * step(0.985, abs(cos(w * 2.0))); k = (r1 * step(-0.2, sin(w * 4.0 - t * 5.0)) + tick) * 0.85;", Color(0.8, 1, 0.35))
		"patroclus":   # Achilles stands round him, in gold light
			var g := ghost("achilles", 3.0, Color(1, 0.8, 0.35, 0.34)); put(g, 0);
			paint(1.7, "k = step(0.8, d) * step(d, 0.96) * (0.45 + 0.4 * step(0.0, sin(w * 16.0 + t * 3.0)));", Color(1, 0.82, 0.35))
		"raijin":   # his eight drums, out in the open, beaten in turn
			for i in 8: var n := Fx.shot("drum"); n.scale = Vector3.ONE * 0.62; put(n, i)
		"zeus":   # the crown of the storm
			for i in 9:
				var p := hub()
				own(Fx.cumulus(Vector3(1.05, 0.9, 0.85), Color(0.44, 0.48, 0.66), Vector3.ZERO, i), p); var q := own(Fx.cut("bolt", Vector3(0.5, 0.16, 1.15), Color(1, 0.9, 0.4), Vector3(0, 0.75, 0)), p); q.rotation.x = PI / 2
				put(p, i)
		"set":   # fourteen shards of red stone; one goes with every blow
			for i in 14: var n := hub(); own(Fx.cut("leaf", Vector3(0.4, 0.2, 1.1), Color(1, 0.35, 0.2) if i % 2 else Color(1, 0.7, 0.35)), n).rotation.x = PI / 2; put(n, i)
			paint(rad, "k = step(0.4, fract(w / 6.2832 * 2.0 + d * 0.8 + t * 1.5)) * 0.32 * step(d, 0.95) * step(0.2, d);", Color(0.85, 0.35, 0.15))
		"chang_e": paint(2.7, "vec3 moon = a.rgb * (1.0 - 0.16 * smoothstep(0.3, 1.0, d)); vec3 pits[7] = vec3[7](vec3(0.3, -0.25, 0.2), vec3(-0.42, -0.32, 0.14), vec3(0.36, 0.44, 0.12), vec3(-0.34, 0.38, 0.17), vec3(0.68, 0.08, 0.09), vec3(-0.7, 0.06, 0.08), vec3(0.0, 0.7, 0.08)); for (int i = 0; i < 7; i++) { vec2 z = q - pits[i].xy; float l = length(z) / pits[i].z; moon = mix(moon, a.rgb * vec3(0.8, 0.79, 0.86), step(l, 1.0)); moon = mix(moon, a.rgb * vec3(0.68, 0.68, 0.8), step(l, 1.0) * step(0.78, length(z / pits[i].z - vec2(0.3)))) ; moon = mix(moon, vec3(1.0, 0.99, 0.9), step(abs(l - 1.03), 0.07) * step(0.2, dot(z / pits[i].z, vec2(0.7)))); } c = mix(moon, vec3(1.0), step(0.86, d)); k = step(d, 0.92) * 0.85;", Color(1, 0.98, 0.86), Color(0.82, 0.84, 0.92))
		"hephaestus":   # the mountain stands behind him and throws
			own(Fx.cone(Vector3(3.4, 2.0, 3.2), Color(0.32, 0.27, 0.3), Vector3(0, 0.95, 2.1))); own(Fx.ball(Vector3(1.1, 0.7, 1.05), Color(0.36, 0.3, 0.33), Vector3(0, 1.72, 2.1), false)); own(Fx.ball(Vector3(0.78, 0.3, 0.74), Color(1, 0.62, 0.18), Vector3(0, 2.0, 2.1)))
			for x in [-1, 0, 1]: own(Fx.limb([[0.2 * x, 2.0, 1.85, 0.26, 0.2], [0.42 * x, 1.35, 1.25 - 0.12 * absf(x), 0.18, 0.16], [0.6 * x + 0.12, 0.8, 0.95, 0.22, 0.18], [0.72 * x, 0.12, 0.55, 0.36, 0.16]], Color(1, 0.45, 0.1), true))
			for i in 5: put(fire(Vector3(0.5, 0.95, 0.5), Color(1, 0.5, 0.15)), i)
		"ra":   # twelve marks for twelve hours; they go out one by one
			for i in 12: put(bit(Vector3(0.22, 0.14, 0.55), Color(1, 0.85, 0.35)), i)
			put(sun(0.55), -1)
		"charon":   # the big boat
			own(Fx.limb([[0, 0.95, -3.5, 0.3, 0.2], [0, 0.55, -2.7, 0.7, 1.5], [0, 0.35, -1.4, 0.95, 2.6], [0, 0.32, 0, 1.0, 3.0], [0, 0.35, 1.4, 0.95, 2.6], [0, 0.55, 2.7, 0.7, 1.5], [0, 0.95, 3.5, 0.3, 0.2]], Color(0.4, 0.28, 0.21), false, true)); own(Fx.ball(Vector3(2.35, 0.2, 5.0), Color(0.24, 0.16, 0.14), Vector3(0, 0.78, 0), false)); var rail := own(Fx.hoop(1.3, 0.17, Color(0.6, 0.43, 0.28), Vector3(0, 0.76, 0), false)); rail.scale.z = 1.95
			for z in [-1, 1]: own(Fx.limb([[0, 0.7, 3.0 * z, 0.4, 0.4], [0, 1.4, 3.6 * z, 0.32, 0.32], [0, 2.0, 3.5 * z, 0.24, 0.24]], Color(0.6, 0.42, 0.28))); own(Fx.ball(Vector3.ONE * 0.62, Color(0.5, 1, 0.9), Vector3(0, 2.15, 3.3 * z)))
			for z in [-1.4, 0.0, 1.4]: own(Fx.limb([[-1.1, 0.82, z, 0.34, 0.12], [1.1, 0.82, z, 0.34, 0.12]], Color(0.52, 0.37, 0.25)))
		# --- coming down
		"written":   # a page: rows of signs, and a gold frame
			paint(rad, "vec2 n = vec2(8.0, 6.0); vec2 z = (q * 0.5 / 0.9 + 0.5) * n; vec2 g = floor(z); vec2 f = (fract(z) - 0.5) * 2.0; f.y *= 1.12; float h = floor(fract(sin(dot(g, vec2(12.9, 78.2))) * 43758.5) * 7.0); float on = step(max(abs(q.x), abs(q.y)), 0.9); float l = length(f); float s;
if (h < 1.0) s = max(step(abs(length(f * vec2(0.8, 1.5)) - 0.5), 0.085), step(length(f), 0.19));
else if (h < 2.0) s = step(min(abs(f.y - 0.28 - 0.13 * sin(f.x * 11.0)), abs(f.y + 0.28 - 0.13 * sin(f.x * 11.0))), 0.09) * step(abs(f.x), 0.72);
else if (h < 3.0) s = max(step(abs(l - 0.52), 0.09), step(l, 0.17));
else if (h < 4.0) s = max(step(abs(length((f + vec2(0.0, 0.36)) * vec2(1.15, 1.0)) - 0.24), 0.085), max(step(abs(f.x), 0.09) * step(-0.15, f.y) * step(f.y, 0.72), step(abs(f.y - 0.05), 0.09) * step(abs(f.x), 0.42)));
else if (h < 5.0) s = max(step(length(f + vec2(0.0, -0.3)), 0.62) * step(f.y, 0.22), step(abs(f.y - 0.5), 0.08) * step(abs(f.x), 0.62));
else if (h < 6.0) s = max(step(length((f + vec2(0.16, 0.12)) * vec2(2.3, 1.0)), 0.56), step(abs(f.x + 0.16), 0.07) * step(abs(f.y), 0.72)) + step(length((f - vec2(0.42, 0.0)) * vec2(2.8, 1.0)), 0.46);
else s = max(step(length((f + vec2(-0.12, -0.12)) * vec2(1.0, 1.7)), 0.5), max(step(length(f + vec2(0.36, 0.38)), 0.19), max(step(abs(f.x + 0.32 - f.y * 0.1), 0.09) * step(abs(f.y + 0.08), 0.28), step(abs(abs(f.x - 0.1) - 0.14), 0.045) * step(0.3, f.y) * step(f.y, 0.72))));
s = min(s, 1.0) * on * step((g.x * n.y + g.y) / (n.x * n.y), t * 4.0); float rule = step(abs(fract(z.x + 0.5) - 0.5), 0.03) * on; float grain = 0.03 * sin(q.x * 140.0) + 0.03 * sin(q.y * 95.0 + q.x * 6.0); vec3 paper = vec3(0.95, 0.87, 0.67) * (1.0 + grain) * mix(1.0, 0.86, smoothstep(0.55, 1.0, max(abs(q.x), abs(q.y)))); vec3 inked = mod(g.x * 3.0 + g.y * 5.0, 11.0) < 1.0 ? vec3(0.72, 0.2, 0.12) : a.rgb; c = mix(mix(paper, vec3(0.72, 0.52, 0.3), rule), inked, s); float e = max(abs(q.x), abs(q.y)); c = mix(c, vec3(1.0, 0.76, 0.28), step(0.925, e) * step(e, 0.985)); c = mix(c, a.rgb, step(0.895, e) * step(e, 0.91)); k = 0.94;", Color(0.1, 0.17, 0.42))
			for i in 2: var r := hub(); bit(Vector3(rad * 2.1, 0.36, 0.36), Color(0.85, 0.72, 0.45), Vector3.ZERO, false, r); for s in [-1, 1]: bit(Vector3(0.3, 0.55, 0.55), Color(0.3, 0.5, 1), Vector3(rad * 1.08 * s, 0, 0), true, r); put(r, i * 2 - 1)
		"tapestry":   # woven outward from the middle, on eight spokes
			paint(rad, "float s = floor(mod(w / 0.7854 + 8.0, 8.0)); float seg = fract(w / 0.7854); float e = d * mix(1.0, 0.93, 1.0 - abs(seg * 2.0 - 1.0)); float row = floor(e * 9.0); vec3 z = mod(row + s, 4.0) < 1.0 ? vec3(0.85, 0.25, 0.45) : (mod(row + s, 4.0) < 2.0 ? vec3(0.98, 0.82, 0.5) : (mod(row + s, 4.0) < 3.0 ? vec3(0.45, 0.3, 0.75) : vec3(0.3, 0.7, 0.75))); float spoke = step(min(seg, 1.0 - seg) * d, 0.02); c = mix(z * (0.75 + 0.25 * step(0.5, fract((q.x + q.y) * 18.0))), vec3(1.0), spoke); k = step(e, min(0.97, t * 5.0)) * 0.88;")
			for i in 8: var p := hub(about(i, 8, rad * 0.97)); bit(Vector3(0.26, 1.2, 0.26), Color(0.6, 0.45, 0.35), Vector3(0, 0.5, 0), false, p); bit(Vector3(0.5, 0.4, 0.5), [Color(0.95, 0.3, 0.5), Color(1, 0.85, 0.5), Color(0.6, 0.4, 0.95), Color(0.4, 0.85, 0.9)][i % 4], Vector3(0, 0.6, 0), true, p); put(p, i)
			for i in 8: var a := about(i, 8, rad * 0.97, 1.05); var b := about(i + 1, 8, rad * 0.97, 1.05); var l := bit(Vector3(0.06, 0.06, a.distance_to(b)), Color(0.95, 0.9, 1), (a + b) * 0.5); l.rotation.y = -TAU * (i + 0.5) / 8
		"noon":   # Apollo's light falls straight down, and hyacinths come up in it
			put(bit(Vector3(rad * 0.45, 6, rad * 0.45), Color(1, 0.9, 0.5, 0.25)), -1); for i in 16: var f := flower(Color(0.62, 0.45, 1), 1.4); add_child(f); f.position = about(i, 16, rad * (0.55 + 0.35 * (i % 2))); put(f, 0.3 + 0.05 * i)
			paint(rad, "float ray = step(0.2, sin(w * 12.0)); k = step(d, min(1.0, t * 6.0)) * (0.3 + 0.35 * ray * (1.0 - d));", Color(1, 0.8, 0.3))
		"sunrise":   # it does not fall: it comes up, and the scarab pushes
			var s := sun(rad * 0.36, Color(1, 0.5, 0.25)); put(s, 0); var b := Fx.shot("scarab"); b.scale = Vector3.ONE * 4.2; add_child(b); put(b, 1)
			paint(rad, "float j = floor(d * 5.0) / 5.0; c = mix(b.rgb, a.rgb, j); k = step(d, min(1.0, t * 3.0)) * 0.6 * step(-0.6, sin(d * 30.0 - t * 5.0));", Color(0.9, 0.25, 0.4), Color(1, 0.85, 0.4))
	_process(0.0)

func _process(dt: float) -> void:
	t += dt; var left := 1.0 - t / life if life < INF else 1.0
	if left <= 0.0 or (man and (not is_instance_valid(man) or (not man.b.alive and kind in FOLLOW))): queue_free(); return
	if man and kind in FOLLOW:
		position = Vector3(man.position.x, 0, man.position.z); visible = man.visible
		if kind in ["achilles", "hephaestus", "patroclus", "ra", "charon", "itztlacoliuhqui", "fafnir", "lancelot", "gawain"]: rotation.y = lerp_angle(rotation.y, Fighter.yaw_of(man.b.face), 1.0 if kind == "patroclus" else minf(1.0, dt * 14.0))
	if has_meta("floor"): var m: ShaderMaterial = get_meta("floor"); m.set_shader_parameter("t", t); m.set_shader_parameter("left", left)
	for h in heads:
		if is_instance_valid(h[1]): h[0].visible = h[1].b.alive and h[1].visible and (kind != "morana" or h[1].b.has("reborn")); h[0].global_position = h[1].head_pos() + Vector3.UP * ((0.5 + 0.1 * sin(t * 6.0)) if not kind in ["persephone", "medusa"] else 0.0); if kind in ["pythia", "tuer_shen"]: h[0].rotation.y = t * 2.5
	var out := clampf(left * 5.0, 0.0, 1.0); var up := clampf(t * 5.0, 0.0, 1.0)
	for p in parts:
		var n: Node3D = p[0]; var k = p[1]
		if not is_instance_valid(n): continue
		if made: Court.step(self, n, k, out, up); continue
		match kind:
			"flower_war": var w := 1 if k % 2 else -1; var a: float = k * 2.4 + t * 2.6 * w; var r: float = rad * (0.5 if w > 0 else 0.82) + 0.25 * sin(k + t * 3.0); n.position = Vector3(cos(a) * r, 0.5 + 0.9 * fmod(k * 0.31 + t * 0.4, 1.0), sin(a) * r); n.rotation = Vector3(t * 3.0 + k, a, 0.5)
			"ten_suns": var a: float = TAU * k / 10 + t * 1.5; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.86 + Vector3.UP * (1.0 + 0.3 * sin(t * 3.0 + k)); n.rotation.y = t * 3.0
			"storm": n.position.y = 1.9 + 0.3 * (k % 3) + 0.12 * sin(t * 3.0 + k)
			"bats": var a: float = k * 2.4 + t * (3.2 + 0.6 * (k % 3)); var r: float = rad * (0.4 + 0.55 * fmod(k * 0.37, 1.0)); n.position = Vector3(cos(a) * r, 0.7 + 1.5 * fmod(k * 0.53, 1.0) + 0.2 * sin(t * 9.0 + k), sin(a) * r); n.rotation = Vector3(0, PI - a, 0.5 * sin(t * 22.0 + k))
			"courses":
				var r: float = rad * [0.42, 0.66][k] if k < 2 else rad * 0.93; var a: float = t * [3.4, -2.6][k] if k < 2 else TAU * (k - 2) / 7 + t * 1.7
				n.position = Vector3(cos(a) * r, 1.0, sin(a) * r); n.rotation.y = -a + t
			"roads": n.position = Vector3(0, 1.0 + 0.12 * sin(t * 8.0), 0); n.rotation.x = PI / 2; n.scale = Vector3.ONE * (2.0 + 0.2 * sin(t * 13.0))
			"triple": var a: float = TAU * k / 2 + t * 0.9; n.position = Vector3(cos(a), 0, sin(a)) * 1.7 * minf(1.0, t * 3.0); n.rotation.y = -a - PI / 2
			"snowfall": var q := fmod(k * 0.137 + t * 0.28, 1.0); var a: float = k * 2.4; var r := rad * sqrt((k + 0.5) / 60.0) * 0.98; n.position = Vector3(cos(a) * r + 0.35 * sin(t * 2.0 + k), 4.5 * (1.0 - q), sin(a) * r)
			"drip":
				if k < 0: n.rotation.x = 0.25 + 0.15 * sin(t * 2.0); n.position.y = 1.6 + 0.08 * sin(t * 3.0)
				else: var q := fmod(k * 0.37 + t * 1.3, 1.0); n.position = Vector3(sin(k * 2.4) * rad * 0.55, 1.5 * (1.0 - q * q), 0.3 + cos(k * 1.7) * rad * 0.35)
			"river":
				if k == -1: var q := fmod(t * 0.42 + 0.1, 1.0); n.position = Vector3(lerpf(-rad, rad, q), 0.1 + 0.08 * sin(t * 5.0), 0); n.scale = Vector3.ONE * clampf(minf(q, 1.0 - q) * 9.0, 0.01, 1.0); n.rotation.z = 0.06 * sin(t * 4.0)
				elif k < 0: var q := fmod(t * 0.5 + k * 0.23 + 3.0, 1.0); n.position = Vector3(lerpf(-rad, rad, q), 0.35 + 0.1 * sin(t * 8.0 + k), 1.3 * sin(k * 2.3)); n.scale = Vector3.ONE * 1.3 * clampf(minf(q, 1.0 - q) * 9.0, 0.01, 1.0)
				else: var q := fmod(t * 0.62 + k * 0.137, 1.0); n.position = Vector3(lerpf(-rad, rad, q), 0.2 + 0.18 * absf(sin(q * 14.0 + k)), rad * 0.267 * (0.95 if k % 2 else -0.95) * (1.0 if k < 14 else 0.45)); n.rotation.y = 0.2 * sin(k + t * 3.0)
			"current": var q := fmod(t * 0.8 + k * 0.137, 1.0); n.position = Vector3(lerpf(-rad, rad, q), 0.15 + 0.1 * absf(sin(q * 12.0)), rad * 0.29 * sin(k * 2.4))
			"spring": var q := fmod(t * 0.7 + k * 0.29, 1.0); var a: float = k * 2.4; n.position = Vector3(cos(a) * rad * 0.35 * (0.3 + q), 0.2 + 5.2 * q * (1.0 - q), sin(a) * rad * 0.35 * (0.3 + q))
			"maelstrom":
				var q := fmod(t * 0.5 + (k * 0.137 if k >= 0 else k * 0.41 + 2.0), 1.0); var r := rad * 0.92 * (1.0 - q * 0.88); var a: float = k * 2.4 + 9.0 * q + t * 1.6
				n.position = Vector3(cos(a) * r, 0.24 - 0.14 * q, sin(a) * r); n.rotation = Vector3(0, -a + (PI if k >= 0 else PI / 2), 0); n.scale = Vector3.ONE * maxf(0.01, minf(q * 6.0, 1.0) * (1.0 - q * 0.6))
			"moonpool":
				if k < 0: n.position.y = 0.05 + 0.03 * sin(t * 2.0 + k); n.rotation.y = t * 0.3 + k
				else: var q := fmod(t * 0.45 + k * 0.31, 1.0); var a: float = k * 2.4; var r := rad * 0.8 * sqrt(fmod(k * 0.377 + 0.1, 1.0)); n.position = Vector3(cos(a) * r, 0.1 + 1.5 * q, sin(a) * r); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
			"styx": var q := fmod(t * 0.16 + k * 0.143, 1.0); n.position = Vector3(lerpf(-rad, rad, q) * 0.94, -0.62 + 0.62 * clampf(sin(q * PI) * 3.0, 0.0, 1.0) * (0.75 + 0.25 * sin(t * 2.4 + k * 1.7)), rad * 0.2 * sin(k * 2.6)); n.rotation = Vector3(-0.35, 0.3 * sin(t + k), 0.16 * sin(t * 2.0 + k))
			"towel": var q := fmod(t * 0.55 + k * 0.137, 1.0); n.position = Vector3(lerpf(-0.66, 0.66, q) * rad, 0.1 + 0.14 * absf(sin(q * 12.0 + k)), rad * 0.22 * sin(k * 2.4)); n.scale = Vector3.ONE * maxf(0.01, minf(1.0, minf(q, 1.0 - q) * 8.0))
			"venom":
				if k >= 0: var q := fmod(t * 1.1 + k * 0.31, 1.0); var a: float = k * 2.4 + floorf(t * 1.1 + k * 0.31) * 1.3; var r := rad * 0.75 * sqrt(fmod(k * 0.377 + 0.05, 1.0)); n.position = Vector3(cos(a) * r, 0.05 + 0.3 * q, sin(a) * r); n.scale = Vector3.ONE * (0.3 + 1.1 * q if q < 0.88 else 1.7 * (1.0 - q) * 5.0)
				else: var a: float = TAU * k / 3.0 + t * 0.9; n.position = Vector3(cos(a), 0, sin(a)) * rad * (0.62 + 0.06 * sin(t * 5.0 + k)); n.rotation.y = -a + PI + 0.25 * sin(t * 6.0 + k)
			"grave": n.position.y = -1.3 + 1.4 * clampf(t * 3.0 - k * 0.15, 0.0, 1.0) + 0.16 * sin(t * 4.0 + k * 1.9); n.rotation.z = 0.3 * sin(t * 3.2 + k * 2.1); n.rotation.x = 0.2 * sin(t * 2.6 + k)
			"wind":
				if k < 0: var j: int = -1 - k; n.position = Vector3(0.16 * sin(t * 4.0 + j), 0.25 + 0.75 * j, 0.16 * cos(t * 4.0 + j)); n.rotation.y = -t * (7.5 - 0.8 * j)
				else: var q := fmod(t * 0.55 + k * 0.137, 1.0); var a: float = k * 2.4 - t * 5.0; var r := rad * (0.42 + 0.45 * q); n.position = Vector3(cos(a) * r, 0.2 + 3.2 * q, sin(a) * r); n.rotation = Vector3(0.3, -a + PI, 0.5); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
			"thunderhead": var a: float = TAU * k / 9.0 + t * 0.35; n.position = Vector3(cos(a) * rad * 0.95, 1.7 + 0.1 * sin(t * 2.0 + k), sin(a) * rad * 0.95); n.scale = Vector3.ONE * (0.92 + 0.07 * sin(t * 3.0 + k * 1.3)) * up
			"seidr": var a: float = TAU * k / 9.0 - t * 0.6; n.position = Vector3(cos(a) * rad * 0.9, 1.0 + 0.16 * sin(t * 2.2 + k * 1.4), sin(a) * rad * 0.9); n.rotation = Vector3(-0.6, 0.2 * sin(t + k), 0); n.scale = Vector3.ONE * up
			"inkwell": var q := fmod(t * 0.32 + k * 0.137, 1.0); var a: float = k * 2.4; var r := rad * 0.72 * sqrt(fmod(k * 0.377 + 0.1, 1.0)); n.position = Vector3(cos(a) * r, 0.1 + 1.5 * q, sin(a) * r); n.rotation = Vector3(-0.7, 0.4 * sin(t + k), 0); n.scale = Vector3.ONE * maxf(0.01, 1.2 * sin(minf(q * 1.3, 1.0) * PI))
			"mortar": var q := fmod(t * 1.0 + k * 0.143, 1.0); var a: float = k * 2.4 + 0.5 * t; var r := rad * (0.2 + 0.68 * q); n.position = Vector3(cos(a) * r, 0.15 + 3.4 * q * (1.0 - q), sin(a) * r); n.rotation = Vector3(t * 4.0 + k, a, 0); n.scale = Vector3.ONE * maxf(0.01, sin(minf(q * 1.4, 1.0) * PI) * 1.1)
			"sandstorm":
				if k < 0: var j: int = -1 - k; var r := rad * (0.62 + 0.08 * (j % 5)); n.position.y = 0.2 + 0.27 * (j % 6); n.rotation.y = -t * (4.6 + 0.5 * (j % 3)) + j * 0.95; n.scale = Vector3(r, 1.0, r)
				else: var a: float = k * 2.4 + t * (5.0 + 0.4 * (k % 4)); var r := rad * (0.55 + 0.4 * fmod(k * 0.37, 1.0)); n.position = Vector3(cos(a) * r, 0.25 + 1.3 * fmod(k * 0.53, 1.0) + 0.12 * sin(t * 7.0 + k), sin(a) * r)
			"cellar": n.position = about(k, 8, rad * (0.74 if k % 2 else 0.5)); n.scale = Vector3(1, 0.75 + 0.35 * sin(t * 9.0 + k * 1.9), 1) * up; n.rotation.z = 0.16 * sin(t * 7.0 + k)
			"forge": n.position = Vector3(rad * 0.94 * (fmod(k * 0.382 + 0.09, 1.0) * 2.0 - 1.0), 0, rad * 0.24 * (1.0 if k % 2 else -1.0) * (0.5 + 0.5 * fmod(k * 0.7, 1.0))); n.scale = Vector3(1, 0.7 + 0.4 * sin(t * 8.0 + k * 2.3), 1) * up; n.rotation.z = 0.15 * sin(t * 6.0 + k)
			"noonday": var a: float = TAU * k / 12.0 + t * 0.05; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.94; n.scale = Vector3(1, 0.55 + 0.35 * sin(t * 4.0 + k * 2.0), 1) * up
			"firstlight":
				if k < 0: n.position = Vector3(0, 0.12, -rad * 0.14 - 0.06 * sin(t * 6.0)); n.rotation.y = 0.1 * sin(t * 9.0)
				else: var q := fmod(t * 0.5 + k * 0.111, 1.0); var a: float = PI * (0.06 + 0.88 * fmod(k * 0.382, 1.0)); n.position = Vector3(cos(a) * rad * 0.9 * q, 0.2 + 0.7 * q, -rad * 0.6 + sin(a) * rad * 1.3 * q); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
			"bed": n.scale = Vector3.ONE * clampf(t * 5.0 - n.position.length() * 0.5, 0.01, 1.0) * (1.0 + 0.16 * (k % 3)); n.rotation = Vector3(0.1 * sin(t * 2.2 + n.position.x), 0, 0.14 * sin(t * 2.0 + n.position.z * 1.4))
			"garland":
				if k < 100: n.scale = Vector3.ONE * (1.25 if k % 2 else 0.95) * clampf(t * 5.0 - k * 0.12, 0.01, 1.0); n.rotation = Vector3(0.12 * sin(t * 2.0 + k), 0, 0.12 * cos(t * 1.8 + k))
				else: var q := fmod(t * 0.4 + k * 0.137, 1.0); var a: float = k * 2.4 + t * 1.2; var r := rad * (0.85 - 0.5 * q); n.position = Vector3(cos(a) * r, 0.2 + 1.5 * q, sin(a) * r); n.rotation = Vector3(t * 2.0 + k, a, 0.4); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI))
			"thaw": n.scale = Vector3.ONE * clampf(t * 2.2 - k * 0.09, 0.01, 1.15); n.rotation = Vector3(0.08 * sin(t * 2.0 + k), k * 1.7, 0.1 * sin(t * 1.7 + k))
			"vapours": var q := fmod(t * 0.34 + k * 0.111, 1.0); var a: float = k * 2.4 + 1.4 * q; var r := rad * (0.12 + 0.72 * q) * (0.6 + 0.4 * fmod(k * 0.37, 1.0)); n.position = Vector3(cos(a) * r, 0.1 + 1.1 * q, sin(a) * r); n.rotation = Vector3(0, -a + t * 0.8, 0); n.scale = Vector3.ONE * maxf(0.01, sin(q * PI) * 1.35)
			"tartarus": n.scale = Vector3.ONE * up; n.rotation.x = 0.05 * sin(t * 9.0 + k * 2.0)
			"boil":
				if k >= 0: var q := fmod(t * 1.5 + k * 0.31, 1.0); var a: float = k * 2.4; var r := rad * 0.88 * sqrt(fmod(k * 0.377, 1.0)); n.position = Vector3(cos(a) * r, 0.1 + 0.75 * q, sin(a) * r); n.scale = Vector3.ONE * (0.4 + q if q < 0.92 else 0.01)
				else: var q := fmod(t * 0.7 - k * 0.33, 1.0); var a: float = k * 2.1; n.position = Vector3(cos(a) * rad * 0.5 + (q - 0.5) * 1.1, 4.2 * q * (1.0 - q), sin(a) * rad * 0.5); n.rotation = Vector3(0, -PI / 2, 0) + Vector3(2.4 * (q - 0.5), 0, 0)
			"stonearmy":
				var a: float = TAU * k / 10.0 + t * 0.75; var q := fmod(t / 0.75 + (0.5 if int(k) % 2 else 0.0), 1.0); n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.86 * up + Vector3.UP * (1.2 + 0.42 * absf(sin(PI * q)) - 2.2 * (1.0 - up)); n.rotation = Vector3(0, -a + PI, 0.1 * sin(t * 8.4 + k * PI))
			"barley": n.scale = Vector3(1, clampf((t * 2.2 - k * 0.018) * 2.0, 0.01, 1.0), 1); n.rotation = Vector3(0.12 * sin(t * 2.0 + n.position.x), 0, 0.16 * sin(t * 2.4 + n.position.z * 1.3))
			"hills":
				if k >= 0: var q := fmod(t, 1.0); var a: float = TAU * k / 24.0; var r := rad * (0.2 + 0.78 * q); n.position = Vector3(cos(a) * r, -0.62 + 0.95 * sin(PI * q), sin(a) * r); n.scale = Vector3(0.7, 1.0, 0.45 + 1.5 * q)
				else: n.scale = Vector3.ONE * (0.75 + 0.45 * sin(t * 5.0 + k * 2.0))
			"ride":
				var i := int(k) % 10; var a := -(TAU * i / 5.0 + t * 2.6); var y := 0.18 * absf(sin(t * 9.0 + i)); n.position = Vector3(cos(a) * rad * 0.82, y if k < 10 else 2.1 + y, sin(a) * rad * 0.82) * Vector3(up, 1, up); n.rotation = Vector3(0.12 * sin(t * 9.0 + i), -a, 0)
			"embers", "hearth": var w: float = 0.62 if kind == "embers" else 0.2; var a: float = k * 2.4; n.position = Vector3(cos(a) * rad * w * fmod(k * 0.37 + 0.3, 1.0), 0.35 + 0.1 * sin(t * 9.0 + k), sin(a) * rad * w * fmod(k * 0.37 + 0.3, 1.0)); n.scale = Vector3(1, 0.8 + 0.5 * sin(t * 12.0 + k * 2.0), 1)
			"hours":
				if k < 1: var beat := floorf(t) + smoothstep(0.55, 1.0, fmod(t, 1.0)); n.position.y = 0.32; n.rotation.y = -beat * TAU / 12.0; n.scale = Vector3.ONE * maxf(up, 0.01)   # it drags itself from mark to mark
				else: var q := fmod(k * 0.37 + t * 0.09, 1.0); var a: float = k * 2.4 - t * 0.12; var far: float = rad * (0.25 + 0.65 * fmod(k * 0.29, 1.0)); n.position = Vector3(cos(a) * far, lerpf(2.3, 0.15, q), sin(a) * far); n.scale = Vector3(1, 1.5, 1) * maxf(up * minf(1.0, 5.0 * q) * minf(1.0, 6.0 * (1.0 - q)), 0.01)
			"ages":
				if k < 100: var a: float = TAU * k / 12.0 + t * 0.4; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.97 + Vector3.UP * lerpf(-1.6, 0.0, up); n.rotation.y = -a
				else: var a: float = TAU * (k - 100) / 24.0 - t * 1.1; n.position = Vector3(cos(a) * rad * 0.5, 2.6 + 0.3 * sin(a * 2.0), sin(a) * rad * 0.5) + Vector3(0, 0, 0); n.rotation.y = -a + PI / 2
			"epic":
				if k < 10: var a: float = TAU * k / 4.0 + t * 1.1; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.79 + Vector3.UP * 0.14 * absf(sin(t * 9.0 + k)); n.rotation = Vector3(0, -a + PI, 0.08 * sin(t * 9.0 + k))
				else: var a: float = TAU * k / 14.0 - t * 0.7; n.position = Vector3(cos(a) * rad * 0.6, 0.6 + 0.25 * sin(t * 3.0 + k), sin(a) * rad * 0.6); n.rotation.y = -a
			"lake": var a: float = TAU * k / 3.0 + t * 0.35; n.position = Vector3(cos(a) * rad * 0.62, 0.0, sin(a) * rad * 0.62); n.rotation.y = -a + PI
			"fold": var a: float = k * 2.8 + 0.4 * sin(t * 0.7 + k); n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.72; n.rotation.y = 1.2 * sin(t * 0.5 + k * 2.0)
			"fafnir": var q := fmod(k * 0.137 + t * 1.5, 1.0); var a := 0.62 * (fmod(k * 0.618, 1.0) - 0.5) ; n.position = Vector3(sin(a) * q * 6.8, 1.1 - 0.7 * q + 0.15 * sin(t * 9.0 + k), -cos(a) * q * 6.8 - 0.8); n.scale = Vector3.ONE * (0.5 + 1.6 * q) * out
			"xiuhtecuhtli":
				if k < 4: n.position = Vector3(0.5 * cos(k * PI / 2), 0.9, 0.5 * sin(k * PI / 2)); n.rotation = Vector3(0, t * 22.0, 0.3 if k % 2 else -0.3)
				else: var q := fmod(k * 0.29 + t * 2.4, 1.0); n.position = Vector3(cos(k * 2.4) * q * 0.9, 0.2 + 2.2 * q, sin(k * 2.4) * q * 0.9); n.scale = Vector3.ONE * (1.2 - q) * minf(1.0, t * 0.9)
			"newfire": var i: int = k; var w: float = TAU * (i % 4) / 4.0; var r: float = rad * (0.1 + 0.88 * (i / 4) / 7.0); var q := clampf(t * 5.0 - r / rad * 1.6, 0.0, 1.0) * out; n.position = Vector3(cos(w) * r, 0.65 * q, sin(w) * r); n.scale = Vector3.ONE * maxf(0.01, q * (0.9 + 0.35 * sin(t * 17.0 + k)))
			"itzpapalotl": var beat := absf(sin(t / 0.45 * PI)); n.rotation = Vector3(0, (0.9 - 1.5 * beat) * k, 0.28 * k * (1.0 - beat)); n.scale = Vector3.ONE * maxf(0.01, minf(up, out)) * (0.8 + 0.2 * beat)
			"lilith":
				if k < 0: n.position = Vector3(0, 5.0, -1.0) * up; n.scale = Vector3.ONE * maxf(0.01, minf(up, out)); n.rotation.y = t * 0.3
				else: var a: float = TAU * k / 7.0 + t * 1.7; n.position = Vector3(cos(a), 0, sin(a)) * rad * 0.8 * minf(1.0, t * 2.5) + Vector3.UP * (1.7 + 0.3 * sin(t * 4.0 + k)); n.rotation.y = -a + PI; n.scale = Vector3.ONE * maxf(0.01, out); for s in [-1, 1]: var wi := n.find_child("wing%d" % s, true, false); if wi: wi.rotation.z = 0.7 * s * sin(t * 13.0 + k)
			"caer_ibormeith":
				if k < 100: var i: int = k; var a: float = TAU * (i / 2) / 6.0 + t * 2.0; var r: float = rad * (0.88 if i % 2 else 0.66) * (1.0 - 0.3 * clampf(t - 0.9, 0.0, 1.0)); n.position = Vector3(cos(a) * r, 0.7 + 0.25 * sin(t * 5.0 + i) + 5.0 * (1.0 - up), sin(a) * r); n.rotation.y = -a + PI; for s in [-1, 1]: var wi := n.find_child("wing%d" % s, true, false); if wi: wi.rotation.z = 0.6 * s * sin(t * 10.0 + i)
				if k >= 100: var ang: float = TAU * (k - 100) / 6.0 + t * 2.0; var rr: float = rad * 0.77 * (1.0 - 0.3 * clampf(t - 0.9, 0.0, 1.0)); n.position = Vector3(cos(ang) * rr, 2.0, sin(ang) * rr); n.rotation.y = -ang + PI / 2
			"geshtinanna": var q := clampf(t * 0.95, 0.0, 1.0); n.position = Vector3(lerpf(-0.6, 0.6, fmod(q * 6.0, 1.0)) * rad, 1.4, lerpf(-0.8, 0.8, q) * rad); n.scale = Vector3.ONE * 2.6 * maxf(out, 0.01); n.rotation = Vector3(-0.9, 0.5, 0)
			"hut":
				var q := fmod(t, 1.0); var up2 := absf(sin(PI * q)) * 0.55 
				if k == 0: n.position = Vector3(0, up2 * 0.8 - 0.1 * maxf(0.0, 1.0 - q * 8.0), -rad * 0.62); n.rotation.y = 0.35 * sin(t * 1.3); n.rotation.z = 0.05 * sin(t * PI)
				else: n.position = Vector3(0.44 * k, up2 * (1.6 if (int(t) % 2 == 0) == (k > 0) else 0.7), -rad * 0.62);   # at the back, so that whoever stands inside can be seen
				if k != 0: n.rotation.x = -0.4 * up2; n.rotation.y = 0.35 * sin(t * 1.3)
			"itztlacoliuhqui": n.rotation.y = 1.65 * cos(t / 0.6 * PI); n.scale = Vector3(-1.0 if sin(t / 0.6 * PI) < 0.0 else 1.0, 1, 1) * maxf(0.01, minf(up, out))   # the hook leads
			"peak": n.position.y = lerpf(-5.0, 0.0, clampf(t * 6.0, 0.0, 1.0)) - 5.0 * (1.0 - clampf(left * 5.0, 0.0, 1.0))
			"walpurgis":
				if k < 0: n.rotation.y = t * (2.0 + k); n.scale = Vector3(1.0 + 0.15 * sin(t * 11.0 + k * 2.0), 1.0 + 0.3 * sin(t * 9.0 + k), 1.0)
				else: var a: float = TAU * k / 8 - t * 1.9; n.position = Vector3(cos(a) * rad * 0.76, 0.35 + 0.35 * absf(sin(t * 6.0 + k * 1.7)), sin(a) * rad * 0.76); n.rotation = Vector3(0.12, -a, 0.15)
			"uriel":
				if k == 0: n.rotation.y = -t * 5.236; n.scale = Vector3.ONE * maxf(0.01, minf(up, out))
				else: n.rotation = Vector3(-1.15, 0.45 * (1 if int(k) % 2 else -1), 0); n.position = Vector3(0.34 * (1 if int(k) % 2 else -1), 0.16 * sin(t * 15.0 + k), -1.3 - (rad - 1.6) * (k - 1.0) / 8.0); n.scale = Vector3.ONE * (0.8 + 0.4 * sin(t * 17.0 + k * 2.1))
			"xibalba":
				if k >= 0: n.position.y = lerpf(-2.0, 0.0, up)
				else: n.position.y = lerpf(-1.6, 0.0, up) + 0.08 * sin(t * 4.0)
			"dragons": n.position.y = lerpf(-1.8, 0.0, up) + 0.15 * sin(t * 5.0 + k * 2.0)
			"persephone": n.scale = Vector3.ONE * 1.3 * clampf((t * 3.2 - k) * 5.0, 0.0, 1.0) * out
			"tuer_shen":
				if is_instance_valid(k) and is_instance_valid(man): var a: Vector3 = man.position + Vector3.UP * 1.1; var b: Vector3 = k.position + Vector3.UP * 1.1; n.top_level = true; n.visible = k.b.alive and k.visible and a.distance_to(b) > 0.6; if n.visible: n.global_transform = Transform3D(Basis.looking_at(b - a, Vector3.UP).scaled_local(Vector3(1, 1, a.distance_to(b))), (a + b) * 0.5)
			"medusa": n.position.y = 0.25 * out - 0.3
			"poseidon": var q := clampf((t * 5.0 - k * 1.0) * 3.0, 0.0, 1.0) * out; n.scale = Vector3(1, maxf(q, 0.01), 1); n.position.y = 0.5 * q
			"horus": n.position = Vector3(2.2 * k * up, 1.2 + 1.6 * up, 0); n.rotation.y = t * 2.0; n.scale = Vector3.ONE * maxf(out, 0.01)
			"morana":
				if k >= 0: var q: float = (k + 0.5) / 48.0; var a: float = k * 2.4; var r: float = rad * 0.95 * sqrt(q); n.position = Vector3(cos(a) * r, 0, sin(a) * r); n.scale = Vector3.ONE * maxf(0.01, clampf((t * 1.6 - 0.75 - sqrt(q)) * 4.0, 0.0, 1.0) * clampf((2.3 - t) * 3.0, 0.0, 1.0))
				else: var i: int = -1 - k; var r: float = rad * minf(0.95, t * 2.4); var a := TAU * i / 20.0; n.position = Vector3(cos(a) * r, 0.3, sin(a) * r); n.rotation = Vector3(0.4, -a + PI / 2, 0); n.scale = Vector3.ONE * maxf(0.01, clampf((0.75 - t) * 4.0, 0.0, 1.0))
			"heimdall": var r := rad * clampf(t * 1.7 - k * 0.09, 0.02, 1.0); n.scale = Vector3(r, maxf(out, 0.01), r)
			"siren": var q := fmod(k * 0.0625 * 5.0 + t * 0.55, 1.0); var a: float = k * 2.4 - q * 2.5; n.position = Vector3(cos(a), 0, sin(a)) * rad * (1.0 - q) + Vector3.UP * (0.7 + 0.3 * sin(t * 6.0 + k))
			"achilles": var a: float = TAU * k / 12; n.position = Vector3(cos(a) * 1.35, 0.12 + 0.2 * absf(sin(t * 5.0 + k * 1.3)), sin(a) * 1.35); n.rotation = Vector3(0, -a, 0); n.rotate_object_local(Vector3.RIGHT, 0.95)
			"polyphemus":
				if k < 0: n.position = Vector3(0, 3.4 + 0.1 * sin(t * 12.0), 0.2); n.scale = Vector3.ONE * (1.0 + 0.12 * sin(t * 12.0))
				else: var a: float = TAU * k / 9 + t * 2.2; n.position = Vector3(cos(a) * 1.7, 0.4 + 0.35 * sin(t * 4.0 + k), sin(a) * 1.7); n.rotation = Vector3(t, k, t)
			"atalanta": var a: float = TAU * k / 6 + t * 2.4; n.position = Vector3(cos(a) * 1.4, 1.0, sin(a) * 1.4); n.rotation.y = -a + (rotation.y * 0.0) + PI / 2 * 0.0 - PI / 2
			"patroclus": n.position.y = 0.0; n.scale = n.scale.normalized() * sqrt(3.0) * 3.0 / (Heroes.DATA.achilles.top / 16.0)
			"raijin": var a: float = TAU * k / 8 + t * 0.7; var hit := maxf(0.0, 1.0 - absf(fmod(t / 0.42, 8.0) - k - 0.5) * 1.6); n.position = Vector3(cos(a) * 1.9, 1.3 + 0.35 * hit, sin(a) * 1.9); n.rotation.y = -a + PI / 2; n.scale = Vector3.ONE * (0.5 + 0.3 * hit)
			"zeus": var a: float = TAU * k / 9 + t * 1.3; n.position = Vector3(cos(a) * 1.5, 2.9 + 0.12 * sin(t * 7.0 + k), sin(a) * 1.5)
			"set": var gone: bool = t > (k + 1) * 0.25; n.visible = not gone or t < (k + 1) * 0.25 + 0.2; var a: float = TAU * k / 14; var r := 1.5 + (maxf(0.0, t - (k + 1) * 0.25) * 12.0 if gone else 0.0); n.position = Vector3(cos(a) * r, 0.9, sin(a) * r); n.rotation = Vector3(0, -a, 0.3)
			"hephaestus": var q := fmod(t / 0.7 + k * 0.2, 1.0); n.rotation.x = 0.5; n.scale = Vector3.ONE * minf(1.0, 5.0 * q); n.position = Vector3(sin(k * 2.4) * q * 1.6, 2.1 + 5.0 * q, 2.0 - q * 2.5)
			"ra":
				if k < 0: n.position = Vector3(0, 3.0, 0.2); n.rotation.y = t * 2.0
				else: var a: float = TAU * k / 12 - PI / 2; n.position = Vector3(cos(a) * 1.7, 0.2, sin(a) * 1.7); n.rotation.y = -a + PI / 2; n.scale = Vector3.ONE * (1.0 if t < (k + 1) * 0.27 else 0.45)
			"written": n.position = Vector3(0, 0.3, k * rad * clampf(t * 5.0, 0.05, 1.0)); n.rotation.x = n.position.z * 2.0
			"tapestry": n.scale = Vector3.ONE * maxf(out, 0.01)
			"noon":
				if k is int: n.position.y = 3.0; n.scale = Vector3(maxf(0.01, 1.0 - t * 2.6), 1, maxf(0.01, 1.0 - t * 2.6)); n.visible = t < 0.38
				else: n.scale = Vector3.ONE * 1.4 * clampf((t - k * 0.3) * 6.0, 0.0, 1.0) * out
			"sunrise":
				var y := lerpf(-rad * 0.35, 1.5, clampf(t * 1.6, 0.0, 1.0))
				if k == 0: n.position = Vector3(0, y, 0); n.rotation.y = t * 2.0; n.scale = Vector3.ONE * maxf(out, 0.01)
				else: n.position = Vector3(0, maxf(y - 0.7, -1.0), rad * 0.55); n.rotation.x = -0.35; n.scale = Vector3.ONE * 4.2 * maxf(out, 0.01)
	next -= dt
	if next <= 0.0 and dt > 0.0:
		next = 0.22; count += 1
		if kind == "thunderhead" and count % 3 == 1: var a := randf() * TAU; var r := rad * sqrt(randf()) * 0.75; Fx.zap(get_parent(), global_position + Vector3(cos(a) * rad * 0.9, 1.8, sin(a) * rad * 0.9), global_position + Vector3(cos(a) * r * 0.5, 0.1, sin(a) * r * 0.5))
		if kind == "storm": var a := randf() * TAU; var r := rad * sqrt(randf()) * 0.9; Fx.zap(get_parent(), global_position + Vector3(cos(a) * r, 5.0, sin(a) * r), global_position + Vector3(cos(a) * r, 0.1, sin(a) * r))
