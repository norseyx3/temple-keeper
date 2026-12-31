class_name Ward
extends Node3D
## What protects or drives a champion, to be seen on them: a pale bubble for a shield, golden scales that throw shots back,
## amber bands that close in on whoever is about to answer a blow, red flames for fury, wind for haste, leaves for slow mending, a bronze wall on the side that is guarded, stone stakes round whoever cannot be moved.
const SHELL := "shader_type spatial; render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled; uniform vec4 col : source_color; uniform int kind = 0; uniform float k = 0.0; uniform float hit = 0.0;
varying vec3 v; void vertex(){ v = VERTEX; }
float comb(vec2 p){ p.x *= 1.1547; p.y += mod(floor(p.x), 2.0) * 0.5; p = abs(mod(p, 1.0) - 0.5); return abs(max(p.x * 1.5 + p.y, p.y * 2.0) - 1.0); }
void fragment(){ float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.4); vec3 c = col.rgb; float edge = smoothstep(0.3, 0.5, f); float a = f * 1.0 + edge * 0.6 + 0.2; c = mix(c, vec3(1.0), edge * 0.3);
 if (kind == 0) { float s = sin(UV.y * 7.0 + UV.x * 6.2832 - TIME * 1.3); a += smoothstep(0.6, 0.95, s) * 0.3; }
 else if (kind == 1) { float e = 1.0 - smoothstep(0.04, 0.16, comb(UV * vec2(15.0, 7.0) + vec2(TIME * 0.35, 0.0))); a += e * 0.7 * (0.5 + f) + 0.05; c = mix(c, vec3(1.0, 0.97, 0.82), e * 0.6); }
 else if (kind == 2) { float y = UV.y - 0.5; float b = fract(abs(y) * 5.0 + TIME * 1.7); float e = smoothstep(0.0, 0.08, b) * (1.0 - smoothstep(0.3, 0.42, b)); a = f * 1.1 + edge * 0.6 + e * 1.0 * (0.65 + 0.35 * f) + 0.16; c = mix(c, vec3(1.0, 0.93, 0.7), e * 0.35); }
 if (kind == 3) { float front = smoothstep(-0.16, -0.26, v.z); float rim = smoothstep(-0.44, -0.24, v.z); float e = 1.0 - smoothstep(0.04, 0.14, comb(UV * vec2(12.0, 5.0))); a = front * (0.42 + rim * 0.6 + e * 0.45); c = mix(col.rgb, vec3(1.0, 0.93, 0.75), max(rim, e) * 0.6); }
 else if (kind == 4) { float low = smoothstep(-0.2, -0.26, v.y); float bar = smoothstep(0.25, 0.4, abs(fract(UV.x * 9.0) - 0.5)); a = low * (0.12 + 0.7 * bar); }
 a += hit * (0.25 + 0.4 * f); ALBEDO = mix(c, vec3(1.0), hit * 0.5); ALPHA = clamp(a * k, 0.0, 0.92); }"
const FLAME := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; uniform float k = 0.0;
void fragment(){ float y = 1.0 - UV.y * 2.0; float a = UV.x * 6.2832; float n = sin(a * 5.0 + TIME * 3.1) * 0.5 + sin(a * 8.0 - TIME * 4.3) * 0.3 + sin(a * 13.0 + TIME * 6.0) * 0.2; float top = 0.66 + n * 0.34 + 0.08 * sin(TIME * 9.0 + a * 3.0);
 float body = 1.0 - smoothstep(top - 0.05, top, y); float core = 1.0 - smoothstep(top * 0.55 - 0.08, top * 0.55, y); ALBEDO = mix(vec3(0.95, 0.2, 0.12), vec3(1.0, 0.66, 0.22), core); ALPHA = body * k * mix(0.8, 0.4, y) * (FRONT_FACING ? 0.6 : 1.0); }"
const WIND := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled; uniform float k = 0.0; uniform float at = 0.0;
void fragment(){ float x = UV.x; float run = fract(TIME * 1.9 + at); float w = 1.0 - abs(UV.y - 0.5) * 2.0; float a = smoothstep(run - 0.55, run, x) * (1.0 - smoothstep(run, run + 0.08, x)) * smoothstep(1.0, 0.7, x); ALBEDO = vec3(0.93, 0.98, 1.0); ALPHA = a * smoothstep(0.0, 0.5, w) * 0.7 * k; }"
const LOOK := {"shield": [0, Color(0.36, 0.7, 1.0)], "aegis": [1, Color(1.0, 0.8, 0.35)], "counter": [2, Color(1.0, 0.5, 0.1)], "block": [3, Color(0.86, 0.6, 0.28)], "steady": [4, Color(0.86, 0.8, 0.68)], "styx": [0, Color(0.36, 0.5, 0.95)], "prophecy": [0, Color(1.0, 0.86, 0.45)]}   # the river that hardened Achilles is dark blue; whoever cannot fall is golden
## What circles inside a shield, so one can tell whose gift it is: [shape, size, colour]. Whoever is missing gives a plain one.
const SIGNS := {
	"xochipilli": ["petal", 0.38, Color(1.0, 0.45, 0.6)], "lilith": ["feather", 0.46, Color(0.45, 0.2, 0.3)], "mephisto": ["drop", 0.3, Color(1.0, 0.35, 0.2)], "zurvan": ["coin", 0.24, Color(0.95, 0.85, 0.6)], "camazotz": ["leaf", 0.4, Color(0.45, 0.1, 0.2)], "atalanta": ["leaf", 0.4, Color(0.6, 0.78, 0.35)],
	"medusa": ["rock", 0.32, Color(0.66, 0.7, 0.66)], "ne_zha": ["petal", 0.42, Color(1.0, 0.6, 0.75)], "loki": ["plate", 0.32, Color(0.35, 0.9, 0.5)],
	"asag": ["rock", 0.34, Color(0.36, 0.36, 0.38)], "geb": ["leaf", 0.4, Color(0.45, 0.75, 0.3)], "fafnir": ["coin", 0.19, Color(1.0, 0.8, 0.25)], "xiuhtecuhtli": ["drop", 0.3, Color(0.1, 0.8, 0.78)],
	"raijin": ["bolt", 0.46, Color(1.0, 0.92, 0.35)], "wukong": ["rock", 0.32, Color(0.55, 0.42, 0.25)], "eitri": ["plate", 0.36, Color(0.95, 0.62, 0.3)], "uriel": ["feather", 0.5, Color(1.0, 0.95, 0.8)],
	"itztlacoliuhqui": ["rock", 0.32, Color(0.75, 0.88, 0.95)], "dullahan": ["drop", 0.3, Color(0.55, 1.0, 0.45)], "ek_chuah": ["bean", 0.27, Color(0.5, 0.28, 0.16)], "thoth": ["moon", 0.42, Color(0.95, 0.93, 0.75)],
	"tiamat": ["plate", 0.38, Color(0.85, 0.68, 0.45)], "barbatos": ["leaf", 0.4, Color(0.4, 0.68, 0.32)], "persephone": ["petal", 0.38, Color(1.0, 0.55, 0.75)], "tuer_shen": ["petal", 0.38, Color(1.0, 0.35, 0.4)],
	"hades": ["drop", 0.32, Color(0.5, 0.6, 1.0)], "poseidon": ["drop", 0.32, Color(0.25, 0.75, 1.0)], "polyphemus": ["ball", 0.3, Color(0.97, 0.95, 0.9)], "hun_batz": ["leaf", 0.4, Color(0.35, 0.7, 0.35)],
	"pythia": ["leaf", 0.4, Color(0.6, 0.8, 0.35)], "siren": ["feather", 0.44, Color(0.45, 0.85, 0.9)], "patroclus": ["coin", 0.22, Color(0.85, 0.55, 0.28)], "hou_yi": ["ball", 0.27, Color(1.0, 0.62, 0.2)],
	"set": ["rock", 0.28, Color(0.88, 0.62, 0.35)], "horus": ["feather", 0.5, Color(0.95, 0.75, 0.3)], "thor": ["bolt", 0.46, Color(0.55, 0.85, 1.0)], "heimdall": ["plate", 0.34, Color(1.0, 0.85, 0.4)],
	"chang_e": ["moon", 0.42, Color(0.9, 0.93, 1.0)], "hephaestus": ["plate", 0.34, Color(1.0, 0.78, 0.3)], "freya": ["feather", 0.46, Color(0.75, 0.65, 0.5)], "khepri": ["ball", 0.27, Color(0.2, 0.6, 0.75)],
	"arachne": ["ball", 0.22, Color(0.95, 0.95, 1.0)], "hecate": ["drop", 0.3, Color(0.75, 0.45, 1.0)], "khione": ["snow", 0.4, Color(0.95, 0.99, 1.0)], "baba_yaga": ["drop", 0.3, Color(1.0, 0.7, 0.3)],
	"sequana": ["drop", 0.3, Color(0.4, 0.85, 0.9)], "morana": ["petal", 0.36, Color(0.95, 0.9, 0.95)], "caer_ibormeith": ["feather", 0.5, Color(1.0, 1.0, 1.0)], "geshtinanna": ["leaf", 0.42, Color(0.6, 0.4, 0.8)], "charon": ["drop", 0.32, Color(1.0, 0.82, 0.4)],
	"arthur": ["plate", 0.38, Color(1.0, 0.84, 0.4)], "galahad": ["plate", 0.38, Color(0.98, 0.95, 0.9)], "gawain": ["leaf", 0.42, Color(0.45, 0.8, 0.35)], "merlin": ["ball", 0.24, Color(0.6, 0.75, 1.0)], "morgan": ["feather", 0.46, Color(0.25, 0.4, 0.36)],
	"guinevere": ["petal", 0.38, Color(1.0, 0.4, 0.48)], "lakapati": ["leaf", 0.42, Color(0.65, 0.88, 0.35)], "lancelot": ["plate", 0.34, Color(0.6, 0.8, 1.0)], "mordred": ["rock", 0.3, Color(0.5, 0.12, 0.18)], "bastet": ["coin", 0.21, Color(0.25, 0.85, 0.8)],
	"cu_chulainn": ["plate", 0.36, Color(0.95, 0.6, 0.3)], "riastrad": ["rock", 0.34, Color(0.85, 0.14, 0.18)],
	"dionysus": ["leaf", 0.42, Color(0.45, 0.72, 0.32)], "caeneus": ["plate", 0.38, Color(0.35, 0.85, 0.9)], "gilgamesh": ["plate", 0.38, Color(0.35, 0.5, 1.0)], "enkidu": ["rock", 0.34, Color(0.78, 0.45, 0.28)], "zephyrus": ["petal", 0.38, Color(0.7, 1.0, 0.85)],
	"antinous": ["petal", 0.4, Color(1.0, 0.42, 0.52)], "hermaphroditus": ["drop", 0.34, Color(0.45, 0.78, 1.0)], "ganymede": ["feather", 0.46, Color(1.0, 0.82, 0.4)], "tiresias": ["feather", 0.46, Color(0.5, 0.9, 0.68)], "asushunamir": ["coin", 0.21, Color(1.0, 0.6, 0.88)],
}
const SIGN_N := 5
static func _sign(who: String) -> Node3D:
	var o := Node3D.new()
	for i in SIGN_N:
		var l: Array = SIGNS[who]; var s: float = l[1] * 1.6; var c: Color = l[2]; var one: Node3D
		match l[0]:
			"rock": one = Fx.chip(Vector3(s, s * 0.8, s * 0.9), c, Vector3.ZERO, i); one.rotation = Vector3(i, i * 1.7, i * 0.6)
			"ball", "bean": one = Fx.ball(Vector3(s, s * (1.0 if l[0] == "ball" else 0.6), s), c, Vector3.ZERO, l[0] == "ball")
			"coin": one = Fx.disc_of(s * 0.8, 0.07, c)
			"drop": one = Fx.drip(Vector3(s * 0.7, s * 0.7, s * 1.3), c)
			"plate": one = Fx.cut("blade", Vector3(s, 0.09, s), c)
			"snow": one = Fx.cut("star", Vector3(s, 0.06, s), c)
			_: one = Fx.cut(l[0], Vector3(s * (0.45 if l[0] == "feather" else 0.7), 0.07, s), c)
		if l[0] in ["coin", "plate", "snow"]: one.rotation.x = PI / 2   # their faces outward
		var arm := Node3D.new(); arm.rotation.y = TAU * i / SIGN_N; o.add_child(arm); one.position = Vector3(0, 0.12 * (i % 2 * 2 - 1), 0); arm.add_child(one)
	for mi in o.find_children("*", "GeometryInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return Fx.passing(o)
static var ball: SphereMesh; static var tube: CylinderMesh; static var ribbon: QuadMesh
var parts := {}          # what is shown -> [node, material, how much of it is there]
var leaves: CPUParticles3D
var sign_: Node3D; var sign_of := ""
const SHIELDED := ["patroclus", "galahad"]   # who counters behind a shield of their own
var bronze: Node3D; var lift := 0.0   # the great round shield of whoever blocks from the front
static func _shield() -> Node3D:
	var o := Node3D.new(); var c := Color(0.93, 0.66, 0.24)
	var face := Fx.disc_of(0.98, 0.08, Color(0.72, 0.2, 0.16)); o.add_child(face); o.add_child(Fx.hoop(0.98, 0.17, c)); o.add_child(Fx.hoop(0.62, 0.07, c)); o.add_child(Fx.ball(Vector3(0.46, 0.26, 0.46), c, Vector3(0, 0.06, 0)))
	for i in 8: var a := TAU * i / 8.0; var ray := Fx.cut("blade", Vector3(0.16, 0.05, 0.44), c, Vector3(sin(a) * 0.4, 0.07, -cos(a) * 0.4)); ray.rotation.y = -a; o.add_child(ray)
	for mi in o.find_children("*", "GeometryInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return o
var had := 0.0; var left := 0.0; var hit := 0.0

func _part(n: String) -> Array:
	if parts.has(n): return parts[n]
	var o: Node3D; var m := ShaderMaterial.new()
	if LOOK.has(n):
		if ball == null: ball = SphereMesh.new(); ball.radius = 1.0; ball.height = 2.0; ball.radial_segments = 40; ball.rings = 20
		var mi := MeshInstance3D.new(); mi.mesh = ball; m.shader = Fx._shader("ward", SHELL) if LOOK[n][0] < 3 else Fx._shader("wall", SHELL.replace("unshaded,", "unshaded, cull_disabled,")); m.set_shader_parameter("kind", LOOK[n][0]); m.set_shader_parameter("col", LOOK[n][1]); mi.material_override = m; o = mi
	elif n == "fury":
		if tube == null: tube = CylinderMesh.new(); tube.top_radius = 1.12; tube.bottom_radius = 0.86; tube.height = 1.0; tube.cap_top = false; tube.cap_bottom = false; tube.radial_segments = 32; tube.rings = 1
		var mi := MeshInstance3D.new(); mi.mesh = tube; m.shader = Fx._shader("fury", FLAME); mi.material_override = m; o = mi
	else:
		if ribbon == null: ribbon = QuadMesh.new(); ribbon.size = Vector2(1.7, 0.1)
		o = Node3D.new(); m.shader = Fx._shader("wind", WIND)
		for i in 4: var mi := MeshInstance3D.new(); mi.mesh = ribbon; var own := m.duplicate() as ShaderMaterial; own.set_shader_parameter("at", i * 0.27); mi.material_override = own; mi.position = Vector3([-0.42, 0.38, -0.2, 0.5][i], [0.45, 0.8, 1.35, 1.6][i], 1.25); mi.rotation = Vector3(-0.9, PI / 2, 0); o.add_child(mi)
	for mi in [o] + o.get_children(): if mi is MeshInstance3D: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(o); parts[n] = [o, m, 0.0]; return parts[n]

func tick(f: Fighter, dt: float) -> void:
	var b := f.b; var out := not b.alive or f.foe and b.has("hide"); var tall: float = b.d.h * Fighter.BIG; hit = maxf(0.0, hit - dt * 5.0)
	var now := b.amount("shield")
	if now < had - 0.5 and b.has("shield"): hit = 1.0
	elif had > 0.5 and not b.has("shield") and b.alive and left > 0.15 and not out: Fx.burst(f.match_, f.position + Vector3.UP * tall * 0.55, Color(0.8, 0.93, 1.0), 14, 5.0, 0.16)   # broken, not run out
	had = now; left = b.st.shield.t if b.has("shield") else 0.0
	for n: String in ["shield", "styx", "prophecy", "aegis", "counter", "block", "steady", "fury", "haste"]:
		var on: bool = b.has(n) and not out and not (n in ["shield", "styx", "prophecy"] and (b.has("aegis") or b.has("counter"))) and not (n == "steady" and b.has("styx")) and not (n == "shield" and (b.has("styx") or b.has("prophecy")))   # one shell at a time: the one that matters most
		if n == "haste" and on: on = f.velocity.length() > 2.0
		if not on and not parts.has(n): continue
		var p := _part(n); var was: float = p[2]; p[2] = move_toward(was, 1.0 if on else 0.0, dt * (9.0 if on else 6.0)); var k: float = p[2]; var o: Node3D = p[0]; o.visible = k > 0.01 and not out
		if not o.visible: continue
		var much := clampf(0.6 + now / 90.0, 0.6, 1.0) if n == "shield" else 1.0
		if n in LOOK and b.has(n) and b.st[n].t < 0.45: much *= 0.65 + 0.35 * sin(b.st[n].t * 40.0)   # about to end
		if n == "haste": for mi in o.get_children(): (mi.material_override as ShaderMaterial).set_shader_parameter("k", k)
		else: (p[1] as ShaderMaterial).set_shader_parameter("k", k * much)
		if LOOK.has(n):
			var wide := maxf(b.r + 0.62, tall * 0.53); var pop := 1.0 + 0.22 * sin(minf(k, 1.0) * PI) if on else 1.0 + 0.12 * (1.0 - k); o.scale = Vector3(wide, tall * 0.66, wide) * pop * (0.7 + 0.3 * k); o.position.y = tall * 0.52; o.rotation.y = f.cmd.yaw if n == "block" else o.rotation.y + dt * 0.5
			(p[1] as ShaderMaterial).set_shader_parameter("hit", hit if n == "shield" else 0.0)
			if n == "shield" and f.foe: (p[1] as ShaderMaterial).set_shader_parameter("col", Color(0.97, 0.95, 0.96).lerp(View.FOE, 0.3))   # blue is for allies: an enemy's shield is pearl with a breath of their colour
		elif n == "fury": var wide := maxf(b.r + 0.42, tall * 0.36); o.scale = Vector3(wide, tall * 0.8, wide); o.position.y = tall * 0.4 - f.height
		else: o.rotation.y = lerp_angle(o.rotation.y, atan2(-f.velocity.x, -f.velocity.z), 1.0 - exp(-dt * 14.0))
	var blocks: bool = (b.has("block") or b.hero in SHIELDED and b.has("counter")) and not out; lift = move_toward(lift, 1.0 if blocks else 0.0, dt * (9.0 if blocks else 6.0))
	if blocks and bronze == null: bronze = _shield(); add_child(bronze)
	if bronze:
		bronze.visible = lift > 0.02
		var ease_ := 1.0 - pow(1.0 - lift, 3.0) + 0.18 * sin(lift * PI); var yaw: float = f.cmd.yaw; bronze.rotation = Vector3(-PI * 0.5 + 0.12, yaw, 0); bronze.position = Vector3(-sin(yaw), 0, -cos(yaw)) * (0.55 + 0.4 * lift) + Vector3.UP * (tall * 0.42); bronze.scale = Vector3.ONE * maxf(0.01, ease_) * tall * 0.44
	var shell: Array = parts.get("shield", []); var up: bool = not shell.is_empty() and shell[0].visible
	if parts.has("counter") and parts.counter[0].visible and (not up or b.has("counter")) and parts.counter[0].visible: shell = parts.counter; up = true   # what the shield is made of already goes round while its owner waits for a blow
	if up and (b.has("shield") or b.has("counter")):
		var by: int = b.st[("counter" if b.has("counter") else "shield")].get("by", b.id); var who: String = f.match_.sim.bodies[by].hero if by >= 0 and by < f.match_.sim.bodies.size() else ""
		if who != sign_of:
			if sign_: sign_.queue_free()
			sign_of = who; sign_ = _sign(who) if SIGNS.has(who) else null
			if sign_: add_child(sign_)
	if sign_:
		sign_.visible = up
		if up: var wide: float = shell[0].scale.x * 0.98; sign_.position.y = tall * 0.42; sign_.rotation.y += dt * (1.5 + 5.0 * hit); for arm in sign_.get_children(): arm.position = Vector3.FORWARD.rotated(Vector3.UP, arm.rotation.y) * wide; arm.scale = Vector3.ONE * maxf(shell[2], 0.01)
	var heals := b.has("regen") and not out
	if heals and leaves == null:
		leaves = Effect.burst("fx_leaf", Color(0.55, 0.95, 0.5), 6, 0.5, 0.3, 1.1); leaves.one_shot = false; leaves.explosiveness = 0.0; leaves.gravity = Vector3(0, 1.1, 0); leaves.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; leaves.emission_box_extents = Vector3(0.55, 0.3, 0.55); leaves.position.y = 0.5; add_child(leaves)
	if leaves: leaves.emitting = heals
