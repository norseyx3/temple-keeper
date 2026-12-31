class_name FighterModel
extends Node3D
## The look of a fighter: a Temple Keeper style .glb, its clips, team rim colour and status tints.

var tree: AnimationTree
var ap: AnimationPlayer
var root: Node3D
var meshes: Array[MeshInstance3D] = []
var mats: Array[StandardMaterial3D] = []
var rim: ShaderMaterial
var rim_col := Color.WHITE
var walk := 0.0
var flash_t := 0.0
var tint := {}
var dead := false
var friendly := true
var chain: Array = []            # the blows of the main attack, by name (chains.gd)
signal acted(kind: String, secs: float, hit_at: float)
static var EASE: Curve = _ease()
var who: Fighter
var joints: Array[Node3D] = []
var seen: Array[Quaternion] = []; var quick: Array[Vector3] = []; var rest: Array[Quaternion] = []
var palms: Array[Node3D] = []; var spell := 0.0
var chest: Node3D; var head: Node3D; var arm_r: Node3D; var arm_l: Node3D; var held: Node3D
var legs := true
var hold_t := 0.0
var tall_ := 1.8
var fresh := true                # take the first pose as it is
var full := Vector3.ONE
var flow := Vector3.ZERO; var was_flow := Vector3.ZERO; var lean := Vector3.ZERO
var aloft := 0.0; var pace := 1.0; var hips := 0.0; var feet := 0.0; var aim := 0.0; var draw := 0.0; var guard := 0.0; var busy := 0.0
var spin := 0.0; var dance := 0.0; var fall := 0.0
var backwards := false; var stepping := false; var was_air := false
var gait: Gait; var stance: Stance; var hero := ""; var busy_blow := 0.0   # how they carry themselves (gait.gd); seconds left of a blow
var plight := {}; var plight_t := randf() * 9.0  # how much each trouble shows on them (_plight)
var coming := ""; var come_t := 0.0; const COME := 0.75   # an entrance under way
var habit_t := randf_range(2.0, 6.0)
var shins := {}   # under a long robe: each leg and where it hangs
var limbs := {}; var act_i := 0; var act_g := ""; var act_t := 9.0; var act_cast := 0.0; var act_hold := 0.0; var act_on := false   # the gesture under way
var drive := Spring.new(1, 260.0, 0.5); var drive_t := 9.0; var drive_hit := 0.0; var drive_big := 0.0; var strikes := true   # the whole body behind a blow: back before it, into it as it lands
var waist := Spring.new(1, 290.0, 1.0)   # the hips turn with weight when they step off, stop or walk back
var loose: Loose               # capes, hair, ears: what comes a moment late
var bump := Spring.new(3, 210.0, 0.42)   # struck forward or back, struck sideways, squash

static func _ease() -> Curve:
	var c := Curve.new(); c.add_point(Vector2(0, 0), 0, 0); c.add_point(Vector2(1, 1), 0, 0); return c
const TINTS := {"ghost": Color(0.8, 0.9, 1.0), "stone": Color(0.55, 0.55, 0.52), "sleep": Color(0.6, 0.5, 0.9), "charm": Color(1, 0.5, 0.8), "slow": Color(0.5, 0.8, 0.95),
	"fury": Color(1, 0.4, 0.25), "invuln": Color(0.6, 0.8, 1), "immortal": Color(1, 0.95, 0.6), "stun": Color(0.9, 0.9, 0.5), "lift": Color(0.85, 0.95, 1.0), "lure": Color(1, 0.85, 0.3), "ink": Color(0.5, 0.48, 0.74), "brittle": Color(1, 0.55, 0.2), "pact": Color(0.95, 0.25, 0.3), "blind": Color(0.52, 0.54, 0.7), "rot": Color(0.6, 0.75, 0.35), "root": Color(0.55, 0.75, 0.4)}
const FAINT := {"fury": 0.2, "invuln": 0.3, "immortal": 0.35, "pact": 0.3, "brittle": 0.4}   # these have a sign of their own round the body, and a champion painted red looks like a foe
const RIM := "shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_front, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0,0.2,0.15,1.0);
uniform float w = 0.028;
void vertex(){ vec4 c = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec2 o = normalize(n.xy + vec2(0.0001)); c.xy += o * w * clamp(c.w * 0.11, 0.35, 2.4) * vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]) ; POSITION = c; VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; }
uniform bool thin = false;
void fragment(){ if (thin) { ivec2 q = ivec2(FRAGCOORD.xy) & ivec2(1); if (-VERTEX.z < 1.3 + 1.9 * (float(q.x ^ q.y) * 0.5 + float(q.y) * 0.25 + 0.12)) discard; } ALBEDO = col.rgb; }"
static var rim_shaders := {}       # one for each number: a body marks its own pixels with it, and the outline stays off them
static var next_ref := 0
var ref := 1
var solid := 0                      # when in the picture this body is drawn
var hidden_look: Material   # how my own champion shows through what covers them
var eyes: Eyes   # null for art without them

func setup(model: String, height: float, top: float) -> void:
	tall_ = height; root = Art.model(model); next_ref = next_ref % 24 + 1; ref = next_ref
	add_child(root); eyes = Eyes.open(root)
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		meshes.append(m)
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i) as StandardMaterial3D
			var mat := src.duplicate() as StandardMaterial3D
			var painted: bool = m.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR != 0   # smooth and shaded by tools/models/sculpt.py; box art of your own keeps its pixels
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if painted else BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat.roughness = 0.74 if painted else 1.0; mat.metallic_specular = 0.35 if painted else 0.1
			if painted: mat.vertex_color_use_as_albedo = true; mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP; mat.rim_enabled = true; mat.rim = 0.35; mat.rim_tint = 0.6
			mat.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM; mat.stencil_flags = BaseMaterial3D.STENCIL_FLAG_WRITE; mat.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_ALWAYS; mat.stencil_reference = ref
			mat.emission_texture = mat.albedo_texture; mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			m.set_surface_override_material(i, mat)
			mats.append(mat)
	_tints()
	root.scale = Vector3.ONE * (height / maxf(top, 0.1))
	ap = root.find_child("AnimationPlayer", true, false)
	_build_tree(); loose = Loose.new(root)

func clip(part: String) -> String:
	for a in ap.get_animation_list():
		if part in a: return a
	return ""

func _build_tree() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF   # posed every frame here, so nothing may smooth it a second time
	joints = []; seen = []
	for n: Node3D in root.find_children("*", "Node3D", true, false):
		if not n is MeshInstance3D: joints.append(n); seen.append(n.quaternion); rest.append(n.quaternion)
	chest = root.find_child("body", true, false); head = root.find_child("head", true, false)
	arm_r = root.find_child("arm_right", true, false); arm_l = root.find_child("arm_left", true, false); held = root.find_child("weapon", true, false)
	if held and held.find_children("*", "MeshInstance3D", true, false).is_empty() and arm_r and arm_l and Heroes.DATA.has(hero) and Heroes.DATA[hero].m1.kind == "shot":   # empty hands that work magic
		var c: Color = Heroes.DATA[hero].color; var side: Node3D = held.get_parent()
		for arm: Node3D in [arm_r, arm_l]:
			var g := Fx.ball(Vector3.ONE * 0.1, c.lightened(0.55)); var halo := Fx.ball(Vector3.ONE * 1.8, c); halo.material_override = Fx.glow(c.lightened(0.2), 0.35); g.material_override = Fx.glow(c.lightened(0.6)); g.add_child(halo)
			g.position = held.position * Vector3(1 if arm == side else -1, 1, 1); g.scale = Vector3.ZERO; g.visible = false; arm.add_child(g); palms.append(g)
	legs = root.find_child("leg_right", true, false) != null
	full = root.scale; gait = Gait.new(hero, root); stance = Stance.new(hero, gait.g.beat, held != null and held.get_parent() == arm_l); if clip("walk") and not limbs.has("robe"): gait.plant(ap.get_animation(clip("walk")), root, full.y)
	for c in ["idle", "walk", "jump"]: if clip(c): ap.get_animation(clip(c)).loop_mode = Animation.LOOP_LINEAR
	var bt := AnimationNodeBlendTree.new()
	for c in ["idle", "walk", "jump", "habit", "attack", "cast", "melee"]:   # art without the newer clips borrows the nearest one
		var n := AnimationNodeAnimation.new()
		n.animation = clip(c) if clip(c) else clip({"jump": "idle", "habit": "idle"}.get(c, "attack"))
		bt.add_node(c, n)
	bt.add_node("pace", AnimationNodeTimeScale.new()); bt.connect_node("pace", 0, "walk")
	bt.add_node("move", AnimationNodeBlend2.new()); bt.connect_node("move", 0, "idle"); bt.connect_node("move", 1, "pace")
	bt.add_node("air", AnimationNodeBlend2.new()); bt.connect_node("air", 0, "move"); bt.connect_node("air", 1, "jump")
	var last := "air"
	var acts := ["habit", "attack", "cast", "melee"]
	for i in 2: acts.append("act%d" % i); var rest_clip := AnimationNodeAnimation.new(); rest_clip.animation = _gesture("gather", 0.3, 0.0, 0.0); bt.add_node("act%d" % i, rest_clip)   # two, so that one can fade into the other
	for i in chain.size(): acts.append("blow%d" % i); var n := AnimationNodeAnimation.new(); n.animation = _blow(i); bt.add_node("blow%d" % i, n)
	for c: String in acts:
		var shot := AnimationNodeOneShot.new()
		shot.fadein_time = 0.35 if c == "habit" else 0.06; shot.fadeout_time = 0.4 if c == "habit" else 0.2
		shot.fadein_curve = EASE; shot.fadeout_curve = EASE
		if c != "habit":   # legs keep walking under a blow
			shot.filter_enabled = true
			var an := ap.get_animation((bt.get_node(c) as AnimationNodeAnimation).animation)
			for i in an.get_track_count():
				var p := an.track_get_path(i)
				var leaf := String(p.get_name(p.get_name_count() - 1))
				if (not leaf.begins_with("leg") or c.begins_with("blow") or c.begins_with("act")) and (p.get_name_count() > 1 or c == "melee" or c.begins_with("blow") or c.begins_with("act")): shot.set_filter_path(p, true)
		bt.add_node("rate_" + c, AnimationNodeTimeScale.new()); bt.connect_node("rate_" + c, 0, c)
		bt.add_node("do_" + c, shot); bt.connect_node("do_" + c, 0, last); bt.connect_node("do_" + c, 1, "rate_" + c)
		last = "do_" + c
	bt.connect_node("output", 0, last)
	tree = AnimationTree.new()
	tree.tree_root = bt
	tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	add_child(tree)
	tree.anim_player = tree.get_path_to(ap)
	tree.active = true

func _where() -> Dictionary:   # the path of each limb
	if limbs.is_empty():
		for a in ap.get_animation_list():
			var an := ap.get_animation(a)
			for k in an.get_track_count(): if an.track_get_type(k) == Animation.TYPE_ROTATION_3D: var p := an.track_get_path(k); limbs[String(p.get_name(p.get_name_count() - 1))] = p
		if chest and limbs.has("leg_right"):
			for m in chest.get_children(): if m is MeshInstance3D and (m.position.y + m.get_aabb().position.y) < -0.3: limbs["robe"] = NodePath()   # cloth down to the ankles: Zeus, Poseidon, Hades
			if limbs.has("robe"): for l: String in ["leg_right", "leg_left"]: var n := root.find_child(l, true, false) as Node3D; shins[n] = n.position
	return limbs

func _gesture(g: String, cast: float, hold: float, beat: float) -> String:
	if not ap.has_animation_library("gesture"): ap.add_animation_library("gesture", AnimationLibrary.new())
	var lib := ap.get_animation_library("gesture"); var n := "%s_%d_%d_%d" % [g, roundi(cast * 100), roundi(hold * 100), roundi(beat * 100)]
	if not lib.has_animation(n): lib.add_animation(n, Gestures.clip(g, cast, hold, beat, _where(), held != null and held.get_parent() == arm_l))
	return "gesture/" + n

var cloaked := false: set = _cloak   # something else stands here in their place: guise.gd
var seat := 0.0; var seated := 0.0      # how high they sit on what carries them
func _cloak(on: bool) -> void: cloaked = on; _seen()
func _seen() -> void: if root: root.visible = not cloaked and (not veiled or friendly)
func quit() -> void:   # called off half way: the arms come down
	act_on = false; act_t = 99.0; busy_blow = 0.0; dance = 0.0; if tree: tree.set("parameters/do_act%d/request" % act_i, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
const THEN := {"leap": "vault", "dash": "dive", "lob": "call_down", "swing": "sweep"}
func act(slot: String, a: Dictionary, cast: float, how := 0) -> void:   # an ability, let go after `cast` seconds; art of your own may bring clips called skill_q, skill_f and so on
	if dead or Fx.off: return
	for n in ap.get_animation_list(): if n.get_file() == "skill_" + slot: act_g = ""; _play_act(n, 1.0 if cast <= 0.0 else ap.get_animation(n).length * Chains.HIT / cast); return
	var g: String = THEN.get(a.kind, "burst") if how == 1 else Gestures.of(hero, slot); if not Gestures.knows(g): g = "whirl"
	var beat := float(a.stream[1]) if a.has("stream") else 0.0; var hold := beat * float(a.stream[0]) if a.has("stream") else 0.0
	if a.kind == "dash" and a.has("speed"): hold = float(a.range) / float(a.speed); beat = hold * 4.0      # stretched out for as long as they fly
	elif a.kind == "leap": hold = maxf(0.0, float(a.get("time", 0.45)) - 0.12); beat = hold * 4.0
	if how == 0: for x in a.get("own", []) + a.get("gift", []): if x[0] == "counter" and a.kind != "friend": hold = maxf(hold, float(x[1]) - 0.15); beat = 1.1   # held until the blow comes, or does not
	if eyes and slot == "f": eyes.wide = cast + 0.5
	act_g = g; _play_act(_gesture(g, cast, hold, maxf(beat, 0.2)), 1.0)
	act_on = false; act_t = 0.0; act_cast = cast; act_hold = hold; busy_blow = cast + hold + Gestures.BACK; acted.emit(g, busy_blow, cast); loose.burst(0.9)
func _play_act(n: String, rate: float) -> void:
	for k in chain.size(): tree.set("parameters/do_blow%d/request" % k, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	tree.set("parameters/do_act%d/request" % act_i, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT); act_i = 1 - act_i
	(tree.tree_root.get_node("act%d" % act_i) as AnimationNodeAnimation).animation = n
	var shot: AnimationNodeOneShot = tree.tree_root.get_node("do_act%d" % act_i); var step := (walk < 0.4 or act_g in ["ride", "couch", "stand"]) and Gestures.weight(act_g).has("legs")
	for l in ["leg_right", "leg_left"]: if limbs.has(l): shot.set_filter_path(limbs[l], step)   # feet that are walking go on walking
	tree.set("parameters/rate_act%d/scale" % act_i, rate); tree.set("parameters/do_act%d/request" % act_i, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE); _rest()

func _blow(i: int) -> String:   # one blow of the chain: art of your own may bring clips called attack_1, attack_2 and so on; otherwise it is posed by chains.gd
	for a in ap.get_animation_list(): if a.get_file() == "attack_%d" % (i + 1): return a
	if not ap.has_animation_library("chain"): ap.add_animation_library("chain", AnimationLibrary.new())
	var lib := ap.get_animation_library("chain")
	if not lib.has_animation(chain[i]): lib.add_animation(chain[i], Chains.clip(chain[i], _where(), held != null and held.get_parent() == arm_l))
	return "chain/" + chain[i]

func blow(i: int, hit_in: float) -> void:   # it lands after hit_in seconds
	if chain.is_empty(): attack(maxf(0.42, hit_in * 1.9)); return
	for k in chain.size(): if k != i % chain.size(): tree.set("parameters/do_blow%d/request" % k, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	tree.set("parameters/do_act%d/request" % act_i, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	attack(maxf(0.36, hit_in / Chains.HIT), "blow%d" % (i % chain.size()))
	loose.burst(0.6); drive_t = 0.0; drive_hit = hit_in; drive_big = 1.0 if i % chain.size() == chain.size() - 1 else 0.65; strikes = not chain[i % chain.size()].begins_with("draw") and not chain[i % chain.size()].begins_with("rivet")
	if Heroes.DATA.has(hero) and Heroes.DATA[hero].m1.kind != "swing": drive_big = 0.6

func set_rim(c: Color) -> void:
	if not rim_shaders.has(ref): var s := Shader.new(); s.code = RIM.replace("shadows_disabled;", "shadows_disabled, blend_mix, depth_draw_never;\nstencil_mode read, compare_not_equal, %d;" % ref).replace("ALBEDO = col.rgb;", "ALBEDO = col.rgb; ALPHA = 1.0;"); rim_shaders[ref] = s
	rim = ShaderMaterial.new(); rim.shader = rim_shaders[ref]; rim.render_priority = 1
	rim.set_shader_parameter("col", c)
	for m in mats: m.next_pass = rim

const GHOST := "shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_inverted, shadows_disabled, fog_disabled;
stencil_mode read, write, compare_greater, %d;
uniform vec4 col : source_color; varying float up;
void vertex(){ up = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment(){ if (up < 0.14) discard; ALBEDO = col.rgb; ALPHA = 0.32; }"
const MINE := 100   # above every other champion, below Fx.PASSING: the ghost is drawn over whoever counts less
func show_through() -> void:   # my own champion is never lost: what covers them lets a soft shape and their outline through
	var old := rim; ref = MINE; set_rim(old.get_shader_parameter("col")); rim.set_shader_parameter("w", old.get_shader_parameter("w"))
	for m in mats: m.stencil_reference = ref
	var inside := ShaderMaterial.new(); inside.shader = Fx._shader("ghost_%d" % ref, GHOST % ref); inside.render_priority = 3; inside.set_shader_parameter("col", (rim.get_shader_parameter("col") as Color).darkened(0.25))
	var edge := ShaderMaterial.new(); edge.shader = Fx._shader("edge_%d" % ref, rim.shader.code.replace("compare_not_equal", "compare_greater").replace("depth_draw_never;", "depth_draw_never, depth_test_inverted, fog_disabled;").replace("void vertex(){", "varying float up;\nvoid vertex(){ up = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;").replace("void fragment(){", "void fragment(){ if (up < 0.14) discard;")); edge.render_priority = 4
	for k in ["col", "w"]: edge.set_shader_parameter(k, rim.get_shader_parameter(k))
	inside.next_pass = edge; rim.next_pass = inside; hidden_look = inside
	solid = 1
	for m in mats: m.render_priority = 1   # drawn after everything solid, so their own number is not wiped out
func thin_out(on: bool) -> void:   # a friend right in front of your eyes fades, so they never block your view
	rim.set_shader_parameter("thin", on)
	for m in mats:
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER if on else BaseMaterial3D.DISTANCE_FADE_DISABLED
		m.distance_fade_min_distance = 1.3; m.distance_fade_max_distance = 3.2

func first_person(on: bool) -> void:   # you see your hands, not your own back
	for m in meshes: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func set_see_through(on: bool) -> void:   # the Great Hunt shows foes through walls
	for m in mats:
		m.no_depth_test = on
		m.render_priority = 5 if on else solid

func attack(secs: float, kind := "attack", hit_at := 0.13) -> void:   # kind: attack, cast or melee
	acted.emit(kind, secs, hit_at); busy_blow = secs
	if dead or Fx.off: return
	var len := ap.get_animation((tree.tree_root.get_node(kind) as AnimationNodeAnimation).animation).length
	tree.set("parameters/rate_%s/scale" % kind, len / maxf(secs, 0.05))
	tree.set("parameters/do_%s/request" % kind, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	_rest()

func _rest() -> void:   # too busy for habits
	if habit_t < 0.0: tree.set("parameters/do_habit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	habit_t = randf_range(3.5, 8.0)

func arrive(late := 0.0) -> void:
	if dead or Fx.off: return
	coming = Gait.entrance(hero); come_t = COME + late; if late > 0.0: visible = false
func _come(dt: float) -> void:   # laid over the pose while they arrive
	come_t -= dt; visible = come_t <= COME; var k := clampf(1.0 - come_t / COME, 0, 1); var back := Vector3(0, 0, 1); var tall := 2.6
	match coming:
		"rise": root.position.y -= tall * (1.0 - k) * (1.0 - k)
		"drop": root.position.y += 7.0 * (1.0 - k * k)
		"flash": root.scale *= Vector3(clampf(k * 3.0 - 0.6, 0.02, 1.0), 1.0 + maxf(0.0, 1.0 - k * 2.2), clampf(k * 3.0 - 0.6, 0.02, 1.0))
		_: root.position += back * 3.6 * (1.0 - k)
	if come_t <= 0.0:
		if coming == "drop": bump.v[2] -= 3.0
		coming = ""; show_off()

func show_off() -> void:   # their own little habit, on purpose: after a round won
	if dead or Fx.off or not clip("habit"): return
	tree.set("parameters/rate_habit/scale", 1.15); tree.set("parameters/do_habit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE); habit_t = -0.01; bump.v[2] += 2.0

func animate(f: Fighter, _dt: float) -> void: who = f   # the posing itself happens once a frame, however fast the screen is

func flinch(from: Vector3, hard: float) -> void:
	if dead or Fx.off or who == null: return
	var d := (global_position - from).rotated(Vector3.UP, -rotation.y); d.y = 0.0
	if d.length() < 0.1: return
	d = d.normalized() * clampf(hard / 40.0, 0.3, 1.6)
	if eyes: eyes.wince = 0.2
	bump.v[0] -= d.z * -2.2; bump.v[1] -= d.x * 2.2

func _process(dt: float) -> void:
	if dead or Fx.off or who == null or not is_instance_valid(who): return
	if hold_t > 0.0: hold_t -= dt; return
	if eyes: eyes.still = who.has("stone")
	if who.has("stone"): return   # held exactly as they were
	var f := who; var soft := func(rate: float) -> float: return 1.0 - exp(-dt * rate)
	rotation.y = lerp_angle(rotation.y, f.cmd.yaw, soft.call(22.0))
	# --- how fast, and which way against where they face
	var vel := f.velocity if not coming in ["run", "glide"] else f.facing_yaw() * 5.0
	flow = flow.lerp(vel.rotated(Vector3.UP, -f.cmd.yaw), soft.call(12.0))
	var v := Vector2(flow.x, flow.z).length()
	var asleep := f.has("sleep")
	aloft = lerpf(aloft, 0.0 if f.grounded or asleep else 1.0, soft.call(9.0 if f.grounded else 13.0))
	var go := clampf(v / 3.0, 0, 1)
	var heading := atan2(-flow.x, -flow.z) if v > 0.7 else 0.0
	if absf(heading) > (1.4 if backwards else 1.75): backwards = true; heading = wrapf(heading + PI, -PI, PI)
	else: backwards = false
	if v <= 0.7: backwards = false
	heading = clampf(heading, -1.05, 1.05)
	# --- standing still, the feet stay planted until the body has turned too far, then step round
	if v > 0.7: feet = lerp_angle(feet, rotation.y, soft.call(12.0)); stepping = false
	else:
		var off := wrapf(rotation.y - feet, -PI, PI)
		if absf(off) > 0.75: stepping = true
		if stepping:
			feet = lerp_angle(feet, rotation.y, soft.call(9.0)); go = maxf(go, clampf(absf(off) * 1.2, 0, 0.6))
			if absf(off) < 0.08: stepping = false
		feet = rotation.y - clampf(wrapf(rotation.y - feet, -PI, PI), -1.1, 1.1)
	waist.goal[0] = (heading if legs else heading * 0.35) + wrapf(feet - rotation.y, -PI, PI); waist.run(dt); hips = waist.x[0]
	walk = lerpf(walk, go, soft.call(11.0)); pace = lerpf(pace, clampf(v / 4.2, 0.75, 2.2) * float(gait.g.pace) * (-1.0 if backwards else 1.0), soft.call(10.0))
	tree.set("parameters/move/blend_amount", walk); tree.set("parameters/pace/scale", pace); tree.set("parameters/air/blend_amount", aloft)
	# --- a habit, now and then, when nothing is happening
	if v > 0.3 or not f.grounded or asleep or f.fire_cd > 0.0 or f.reloading > 0.0:
		if habit_t < 2.0: _rest()
	else:
		habit_t -= dt
		if habit_t <= 0.0 and habit_t + dt > 0.0 and clip("habit"): tree.set("parameters/rate_habit/scale", 1.0); tree.set("parameters/do_habit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		if habit_t < -4.0: habit_t = randf_range(4.0, 9.0)
	for i in joints.size(): joints[i].quaternion = rest[i]   # a joint no clip moves must not gather yesterday's turns
	tree.advance(dt)
	# --- the last pose chases the new one, so no change of clip can ever snap
	var q := soft.call(34.0) as float
	if fresh:
		fresh = false
		quick.resize(joints.size()); quick.fill(Vector3.ZERO)
		for i in joints.size(): seen[i] = joints[i].quaternion
	for i in joints.size():
		var far := seen[i].angle_to(joints[i].quaternion)
		var way := (seen[i].inverse() * joints[i].quaternion).normalized(); if way.w < 0.0: way = -way
		var want := way.get_axis() * minf(far * q / maxf(dt, 0.001), 26.0) if far > 0.0005 else Vector3.ZERO   # no limb outruns 1500 degrees a second,
		quick[i] = quick[i].move_toward(want, 700.0 * dt); var go_ := quick[i].length() * dt   # and none starts, stops or turns round from one picture to the next
		if go_ > 0.00001: seen[i] = (seen[i] * Quaternion(quick[i].normalized(), go_)).normalized()
		joints[i].quaternion = seen[i]
	# --- then the parts no clip can know: aim, bowstring, shield, hits, weight
	draw = lerpf(draw, f.draw, soft.call(18.0)); guard = lerpf(guard, 1.0 if f.vars.get("blocking", false) else 0.0, soft.call(16.0))
	busy = lerpf(busy, sin(clampf(f.reloading / f.d.fire.get("reload", 1.0), 0, 1) * PI) if f.reloading > 0.0 else 0.0, soft.call(12.0))
	if draw > 0.02: _hold(arm_l, 86, draw); _hold(arm_r, 84 - 30 * draw, draw); _hold(held, -86, draw)
	braced = lerpf(braced, 1.0 if f.vars.get("braced", false) and act_t >= act_cast + act_hold else 0.0, soft.call(14.0))
	if guard > 0.02: _pose(arm_l, SHIELD, guard); _turn(chest, Vector3(-0.16, 0, 0) * guard)
	if braced > 0.02: _pose(arm_l, Vector3(96, -34, 0), braced); _pose(arm_r, Vector3(88, 34, 0), braced)
	if palms:   # what they are about to throw gathers in the hands
		var on := f is Fighter and f.b != null and f.b.alive and not f.b.cast.is_empty(); spell = lerpf(spell, 1.0 if on else 0.0, soft.call(22.0 if on else 9.0))
		for g: Node3D in palms: g.visible = spell > 0.04; g.scale = Vector3.ONE * 0.09 * maxf(spell, 0.01) * (1.0 + 0.12 * sin(Time.get_ticks_msec() * 0.03))
	if busy > 0.02 and draw < 0.02: _turn(arm_r, Vector3(0.45 * busy, 0, -0.25 * busy)); _turn(arm_l, Vector3(0.7 * busy, 0, 0.3 * busy)); _turn(held, Vector3(-0.45 * busy, 0, 0)); _turn(head, Vector3(-0.2 * busy, 0, 0))
	aim = lerpf(aim, clampf(f.cmd.pitch, -1.1, 1.1) if not asleep else -0.5, soft.call(16.0))
	_plight(dt, f)
	if eyes: eyes.shut = asleep; eyes.narrow = maxf(plight.get("fear", 0.0), maxf(plight.get("blind", 0.0), plight.get("stun", 0.0) * 0.8))
	for i in 2: bump.goal[i] = 0.0
	bump.run(dt)
	if f.grounded and was_air: bump.v[2] -= clampf(-fall * 0.22, 0.4, 3.0)
	elif not f.grounded and not was_air and f.velocity.y > 3.0: bump.v[2] += 1.3
	was_air = not f.grounded
	if was_air: fall = f.velocity.y
	_turn(chest, Vector3(aim * 0.4 + bump.x[0], -hips * 0.85, bump.x[1])); _turn(head, Vector3(aim * 0.45 + bump.x[0] * 0.5, -hips * 0.15, 0))
	if limbs.has("robe"):   # shins go where the cloth goes, or they would come through the front of it
		for n: Node3D in shins: n.position = chest.position + chest.quaternion * (shins[n] - chest.position); n.quaternion = chest.quaternion * Quaternion.IDENTITY.slerp(n.quaternion, 0.7)
	# --- lean into speed and into the change of speed
	var push := (flow - was_flow) / maxf(dt, 0.001); was_flow = flow
	var to := Vector3(clampf(flow.z, -9, 9) * 0.013 + clampf(push.z, -40, 40) * 0.0032, 0, clampf(-flow.x, -9, 9) * 0.011 + clampf(-push.x, -40, 40) * 0.0028) if not asleep else Vector3(0.5, 0, 0.2)
	lean = lean.lerp(to, soft.call(9.0))
	if dance > 0.0: dance -= dt; spin += dt * 22.0
	else: spin = lerp_angle(spin, 0.0, soft.call(12.0))
	busy_blow = maxf(0.0, busy_blow - dt)
	var acting := act_t < act_cast + act_hold; var ruled := asleep or not coming.is_empty() or habit_t < 0.0 or plight.keys().any(func(n): return not n in ["slow", "root"])   # by something that wants the whole body
	var hands := ruled or acting or busy_blow > 0.0 or draw > 0.1 or guard > 0.1 or braced > 0.1 or busy > 0.1
	stance.lay(self, dt, (1.0 - walk) * (1.0 - aloft), 0.0 if hands else 1.0 - 0.6 * aloft, 0.0 if ruled or acting and Gestures.weight(act_g).has("legs") else 0.6 if hands else 1.0)
	gait.lay(self, dt, walk if not asleep else 0.0, aloft)
	root.position = Vector3(gait.side, gait.up, 0.0).rotated(Vector3.UP, hips) if not asleep else Vector3.ZERO
	root.basis = Basis.from_euler(Vector3(lean.x, 0, lean.z)) * Basis(Vector3.UP, hips + spin) * Basis.from_euler(gait.tip)
	drive_t += dt; drive.goal[0] = 0.0 if drive_t > drive_hit + 0.14 else drive_big * ((-0.7 if drive_t < drive_hit - 0.03 else 1.5) if strikes else (0.35 if drive_t < drive_hit - 0.03 else -0.8)); drive.run(dt)   # archers and Hephaestus are pushed back by it instead
	var dv := drive.x[0]; root.position.z -= dv * 0.13; root.basis = Basis(Vector3.RIGHT, -dv * 0.12) * root.basis
	var crouch := -absf(dv) * 0.035
	if act_t < act_cast + act_hold + 0.6:
		if act_t < act_cast - 0.08 and who.b:   # called off before it was let go: the arms come down again
			if who.b.cast: act_on = true
			elif act_on: act_on = false; act_t = 99.0; busy_blow = 0.0; tree.set("parameters/do_act%d/request" % act_i, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
		act_t += dt; var w := Gestures.sway(act_g, act_t, act_cast, act_hold); var kneel := walk < 0.4 and limbs.has("leg_right") and Gestures.weight(act_g).has("legs")
		root.position += Vector3(0, w.x if w.x > 0.0 or kneel else 0.0, -w.y); if w.x < 0.0 and not kneel: crouch = w.x * 0.55   # with straight legs they press together instead of sinking in
		if Gestures.TURNS.has(act_g) and act_hold > 0.05:   # over and round, about their middle
			var way_ := clampf((act_t - maxf(act_cast, 0.09)) / act_hold, 0.0, 1.0); var much: Vector2 = Gestures.TURNS[act_g]; var turn := smoothstep(0.0, 1.0, way_) if absf(much.x) != 0.24 else sin(way_ * PI)
			var over := Basis(Vector3.RIGHT, much.x * TAU * turn) * Basis(Vector3.UP, much.y * TAU * turn); var mid: Vector3 = Vector3.UP * who.b.d.h * Fighter.BIG * 0.5 if who.b else Vector3.UP; root.position += mid - over * mid; root.basis = over * root.basis
	seated = lerpf(seated, seat, 1.0 - exp(-dt * 26.0)); root.position.y += seated
	crouch = minf(crouch, -0.12 * maxf(guard, braced * 0.7))   # low behind the shield
	var sq := clampf(bump.x[2] + crouch, -0.28, 0.2)
	root.scale = full * Vector3(1.0 - sq * 0.5, 1.0 + sq, 1.0 - sq * 0.5)
	if not Fx.off: loose.run(dt, flow if not asleep else Vector3.ZERO, push if not asleep else Vector3.ZERO, f.velocity.y, rotation.y, walk)
	if coming: _come(dt)
	if flash_t > 0.0:
		flash_t -= dt
		if flash_t <= 0.0: _tints()

## Whoever is not master of themselves looks it: each kind of trouble has a bearing of its own, laid over whatever the clips do.
func _plight(dt: float, f: Fighter) -> void:
	plight_t += dt; var t := plight_t
	for n in ["stun", "lift", "fear", "charm", "lure", "blind", "root", "slow"]:
		var on := f.has(n); if not on and not plight.has(n): continue
		var k := lerpf(plight.get(n, 0.0), 1.0 if on else 0.0, 1.0 - exp(-dt * (16.0 if on else 9.0)))
		if k < 0.02 and not on: plight.erase(n); continue
		plight[n] = k
		match n:
			"stun":    # knees gone, arms hanging, the head goes round
				_turn(chest, Vector3(-0.28 + 0.12 * sin(t * 4.2), 0, 0.2 * cos(t * 4.2)) * k); _turn(head, Vector3(-0.32 + 0.25 * sin(t * 4.2 - 0.7), 0, 0.42 * cos(t * 4.2 - 0.7)) * k)
				_hold(arm_l, 14 + 14 * sin(t * 4.2 - 1.2), k * 0.6); _hold(arm_r, 14 + 14 * cos(t * 4.2 - 1.2), k * 0.6)
			"lift":    # on their back in the air, arms and legs left behind
				_turn(chest, Vector3(0.75, 0.3 * sin(t * 3.0), 0.2) * k); _turn(head, Vector3(0.4, 0, 0.2 * sin(t * 6.0)) * k); _hold(arm_l, 128 + 16 * sin(t * 13.0), k); _hold(arm_r, 112 + 16 * cos(t * 11.0), k)
			"fear":    # shoulders up, hands before the face, shaking, a look over the shoulder
				var shake := sin(t * 47.0) * 0.07; _turn(chest, Vector3(-0.3, shake, shake) * k); _turn(head, Vector3(0.15, 0.7 * sin(t * 5.0), 0) * k)
				_hold(arm_l, 128 + 14 * sin(t * 39.0), k); _hold(arm_r, 128 + 14 * cos(t * 41.0), k)
			"charm", "lure":   # drawn along by the chest, head on one side, arms out to whoever it is
				_turn(chest, Vector3(0.16, 0.12 * sin(t * 2.6), 0.14 * sin(t * 2.6)) * k); _turn(head, Vector3(0.22, 0, 0.36 * sin(t * 2.6 + 0.5)) * k)
				_hold(arm_l, 74 + 10 * sin(t * 2.6), k); _hold(arm_r, 74 - 10 * sin(t * 2.6), k)
			"blind":   # feeling the way, first one hand and then the other
				_turn(chest, Vector3(-0.12, 0.2 * sin(t * 3.4), 0) * k); _turn(head, Vector3(0.12, -0.55 * sin(t * 3.4), 0) * k)
				_hold(arm_l, 82 + 24 * sin(t * 3.4), k); _hold(arm_r, 82 - 24 * sin(t * 3.4), k)
			"root":    # the feet are held and the rest pulls
				var pull := sin(t * 8.0); _turn(chest, Vector3(-0.16 + 0.14 * absf(pull), 0.34 * pull, 0.12 * pull) * k); _turn(head, Vector3(-0.35, 0.2 * pull, 0) * k)
			"slow": _turn(chest, Vector3(-0.17, 0, 0.07 * sin(t * 3.0)) * k); _turn(head, Vector3(0.1, 0, 0) * k)
	var dizzy: float = plight.get("stun", 0.0)

static func _turn(n: Node3D, by: Vector3) -> void:
	if n: n.quaternion = Quaternion.from_euler(by) * n.quaternion
const SHIELD := Vector3(24, -86, -34)   # the flat of it to the front, up before the chest
var braced := 0.0
static func _pose(n: Node3D, by: Vector3, much: float) -> void:   # lift, turn inward, away from the side
	if n: n.quaternion = n.quaternion.slerp(Quaternion(Vector3.UP, deg_to_rad(by.y)) * Quaternion(Vector3.BACK, deg_to_rad(by.z)) * Quaternion(Vector3.RIGHT, deg_to_rad(by.x)), clampf(much, 0, 1))
static func _hold(n: Node3D, tilt: float, much: float) -> void:
	if n: n.quaternion = n.quaternion.slerp(Quaternion(Vector3.RIGHT, deg_to_rad(tilt)), clampf(much * 1.6, 0, 1))

func ghost(into: Node3D, c: Color, secs: float) -> void:   # where they were a moment ago, for a moment longer
	if Fx.off or dead or not root.visible or not is_visible_in_tree(): return
	var o := Node3D.new(); into.add_child(o); var mat := Fx.spirit(Color(c, 0.42))
	for m in meshes: var x := MeshInstance3D.new(); x.mesh = m.mesh; x.material_override = mat; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(x); x.global_transform = m.global_transform
	var tw := o.create_tween(); tw.tween_method(func(a: float) -> void: mat.set_shader_parameter("col", Color(c, a)), 0.42, 0.0, secs); tw.tween_callback(o.queue_free)

func hold(secs: float) -> void: hold_t = maxf(hold_t, secs)   # not a limb moves while a heavy blow lands
func flash() -> void:
	if Fx.off: return
	if flash_t <= 0.0:
		for m in mats:
			m.emission_enabled = true; m.emission = Color(1, 0.35, 0.25); m.emission_energy_multiplier = 0.55
	flash_t = 0.09

const PLAIN := Color(0.84, 0.84, 0.86)   # so that white cloth keeps its folds in the light of the arena
const GLOW := 0.2   # a little of their own light, so shadow never hides them

func status(n: String, on: bool) -> void:
	if n == "hidden":
		veiled = on; _seen(); _tints()   # you and your friends see a pale shape; foes see nothing
	if not TINTS.has(n): return
	if on: tint[n] = true
	else: tint.erase(n)
	_tints()

var veiled := false
var gone := 0.0              # how far the colour has left the fallen
const DUSK := Color(0.56, 0.6, 0.76)
const VEIL := Color(0.55, 0.72, 1.0)
func _tints() -> void:
	var c = null; var much := 0.65
	for n in TINTS:
		if tint.has(n): c = TINTS[n]; much = FAINT.get(n, 0.65); break
	for m in mats:
		m.albedo_color = PLAIN if c == null else PLAIN.lerp(c, much)
		if dead: m.albedo_color = Color.WHITE.lerp(DUSK, gone)
		m.emission_enabled = not dead; m.emission = Color.WHITE if c == null else Color.WHITE.lerp(c, much / 0.65); m.emission_energy_multiplier = GLOW
		var ghost: bool = tint.has("ghost"); var thin := (veiled or ghost) and not dead; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if thin else BaseMaterial3D.TRANSPARENCY_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS if thin else BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		if thin and rim and m.next_pass == rim:   # in one piece, not every limb seen through every other
			var bare := ShaderMaterial.new(); bare.shader = Fx._shader("bare", Fx.BARE); bare.render_priority = 1; bare.next_pass = rim; m.next_pass = bare; m.render_priority = 2; rim.render_priority = 3
		elif not thin and m.next_pass != rim and rim: m.next_pass = rim; m.render_priority = solid; rim.render_priority = 1
		if thin: m.albedo_color = Color(m.albedo_color.lerp(VEIL, 0.6), 0.38) if veiled else Color(m.albedo_color, 0.34)   # nothing there to hit

func die(push: Vector3) -> void:
	if hidden_look: rim.next_pass = null
	dead = true; gone = 0.0
	if eyes: eyes.shut = true; eyes.still = false
	tint.clear(); _tints()
	if rim: rim_col = rim.get_shader_parameter("col"); rim.set_shader_parameter("col", Color(0.26, 0.28, 0.38))   # nobody should mistake the fallen for the standing
	plight = {}
	tree.active = false; root.scale = full; root.rotation = Vector3.ZERO
	var way := atan2(push.x, push.z); var ahead := absf(wrapf(way - rotation.y, -PI, PI)) > 1.9 and hero != "medusa"   # struck from behind they go down on their face; a serpent has no feet to go over
	var tw := create_tween(); set_meta("tw", tw)
	tw.tween_property(self, "position", Vector3(push.x, 0, push.z).limit_length(3.0) * 0.4, 0.5).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "rotation:y", rotation.y + wrapf(way + (PI if ahead else 0.0) - rotation.y, -PI, PI), 0.22).set_ease(Tween.EASE_OUT)
	if ahead:
		tw.parallel().tween_property(root, "rotation:x", -PI / 2, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(root, "position", Vector3(0, tall_ * 0.13, 0), 0.4).set_ease(Tween.EASE_IN)
		for arm in [arm_r, arm_l]: if arm: tw.parallel().tween_property(arm, "quaternion", Quaternion.from_euler(Vector3(2.5, 0, 0.35 if arm == arm_r else -0.35)), 0.3)
	else: root.position = Vector3.ZERO; ap.play(clip("die"), 0.12, 1.3)
	create_tween().tween_method(func(x: float): gone = x; if dead: _tints(), 0.0, 1.0, 0.7)
	tw.tween_interval(0.8)
	tw.tween_property(self, "position:y", -tall_ * 0.45, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)   # and the floor takes them in
	tw.tween_callback(func(): visible = false)

func revive() -> void:
	if has_meta("tw") and get_meta("tw") is Tween: (get_meta("tw") as Tween).kill()
	if dead and rim: rim.set_shader_parameter("col", rim_col)
	if eyes: eyes.shut = false; eyes.narrow = 0.0
	if hidden_look: rim.next_pass = hidden_look
	dead = false; _tints(); visible = true; scale = Vector3.ONE; position = Vector3.ZERO; root.rotation = Vector3.ZERO; root.position = Vector3.ZERO
	ap.stop(); coming = ""; flow = Vector3.ZERO; was_flow = Vector3.ZERO; aloft = 0.0; dance = 0.0; spin = 0.0; bump = Spring.new(3, 210.0, 0.42)
	if who: rotation.y = who.cmd.yaw
	feet = rotation.y; fresh = true; _rest()
	tree.active = true
