class_name FighterModel
extends Node3D
## The look of a fighter: a Temple Keeper style .glb, its clips, team rim colour and status tints.

var tree: AnimationTree
var ap: AnimationPlayer
var root: Node3D
var meshes: Array[MeshInstance3D] = []
var mats: Array[StandardMaterial3D] = []
var edges: Array[MeshInstance3D] = []    # each part again in one piece, for the coloured outline
var shades: Array[MeshInstance3D] = []   # and for the shadow it throws
static var hulls := {}                   # those pieces, by model
var rim: ShaderMaterial
var walk := 0.0
var flash_t := -1.0
var tint := {}
var dead := false
var falling: Topple
var struck_from := Vector3.ZERO   # which way the last blow drove them
var friendly := true
signal acted(kind: String, secs: float, hit_at: float)
static var EASE: Curve = _ease()
var who: Fighter
var joints: Array[Node3D] = []
var seen: Array[Quaternion] = []
var chest: Node3D; var head: Node3D; var arm_r: Node3D; var arm_l: Node3D; var held: Node3D; var cape: Node3D; var cape_tip: Node3D
var cloak: Cloak
var elbows: Array[Elbow] = []; var folds := [0.4, 0.4]; var blow_t := 9.0; var blow_at := 0.1; var blow_long := 0.5; var blow_both := false   # how the arms are folded, and the blow they are striking
var legs := true
const ROBED := ["hades", "zeus", "chang_e", "persephone"]
var knees: Array = []           # rounded fighters bend them: [thigh, shin, last swing, bend now]
var fresh := true                # take the first pose as it is
var full := Vector3.ONE
var flow := Vector3.ZERO; var was_flow := Vector3.ZERO; var lean := Vector3.ZERO
var aloft := 0.0; var pace := 1.0; var hips := 0.0; var feet := 0.0; var aim := 0.0; var draw := 0.0; var guard := 0.0; var busy := 0.0
var spin := 0.0; var dance := 0.0; var fall := 0.0
var own := false      # these are the eyes you look through
var shell: MeshInstance3D; var warded := 0.0; var struck := 0.0   # the shimmer round a fighter with a ward
var backwards := false; var stepping := false; var was_air := false
var habit_t := randf_range(2.0, 6.0)
var bump := Hands.Spring.new(3, 210.0, 0.42)   # struck forward or back, struck sideways, squash

static func _ease() -> Curve:
	var c := Curve.new(); c.add_point(Vector2(0, 0), 0, 0); c.add_point(Vector2(1, 1), 0, 0); return c
# A body keeps its own colours, so a friend never turns the colour of a foe. Only what changes the body itself shows on it; icons over the head tell the rest (hud.gd).
const TINTS := {"stone": [Color(0.55, 0.55, 0.52), 0.7], "sleep": [Color(0.6, 0.5, 0.9), 0.3], "ink": [Color(0.25, 0.25, 0.4), 0.45], "rot": [Color(0.6, 0.75, 0.35), 0.3]}
const RIM := "shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_front, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0,0.2,0.15,1.0);
uniform float w = 0.04;
void vertex(){ vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec4 c = PROJECTION_MATRIX * v; vec4 far = PROJECTION_MATRIX * (v - vec4(0.0, 0.0, 0.45, 0.0)); c.z = far.z / far.w * c.w;   // pushed back, so only the outer edge shows and not every joint
 vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec2 o = normalize(n.xy + vec2(0.0001)); c.xy += o * w * clamp(c.w * 0.11, 0.3, 4.5) * vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]) ; POSITION = c; VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; }
uniform bool thin = false;
void fragment(){ if (thin) discard; ALBEDO = col.rgb; }"
static var rim_shader: Shader

func setup(model: String, height: float, top: float) -> void:
	root = Art.model(model)
	add_child(root)
	if not Fx.off: elbows = Elbow.on(root)
	var mine := {}   # one copy of each material for this fighter, shared by all their pieces
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		meshes.append(m); m.lod_bias = (4.0 if m.get_parent().name == "head" else 2.5) if not Settings.soft else 1.3   # faces and folds stay whole at the distances people fight at
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i) as StandardMaterial3D
			if mine.has(src): m.set_surface_override_material(i, mine[src]); continue
			var mat := src.duplicate() as StandardMaterial3D; mine[src] = mat
			Art.dress(mat)
			m.set_surface_override_material(i, mat)
			mats.append(mat)
			_own_light(mat)
	_hulls(model)
	root.scale = Vector3.ONE * (height / maxf(top, 0.1))
	ap = root.find_child("AnimationPlayer", true, false)
	_build_tree()
	if not Fx.off: charge = Charge.make(root, edges + shades, 0.02, 0.022); add_child(charge); add_child(Underfoot.under(self, height))
	if model == "zeus": var bolt := root.find_child("weapon", true, false) as Node3D; if bolt: arcs = Crackle.fire(bolt, bolt.find_children("*", "MeshInstance3D", true, false), 1.0, false)
var charge: Charge
var arcs: Crackle               # Zeus's bolt spits

## A fighter is about fifty pieces of many materials. Shadow and outline need no materials, so they use one piece for each part that moves: far fewer to draw.
func _hulls(model: String) -> void:
	if Fx.off: return
	var baked := "res://art/hulls/%s.res" % model   # made by tools/hulls.gd; worked out here for a model the player brought
	if not hulls.has(model) and not Art.mine("models", model) and ResourceLoader.exists(baked):
		var lib: MeshLibrary = load(baked)
		for i in lib.get_item_list(): hulls["%s:%s" % [model, lib.get_item_name(i)]] = lib.get_item_mesh(i)
	hulls[model] = true
	var parts := {}; var held_box: MeshInstance3D = null
	var cloth: Array[MeshInstance3D] = []
	for m in meshes:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.mesh is ArrayMesh and m.mesh.get_blend_shape_count() > 0:   # cloth that gives way to the legs: its shadow and outline have to move with it
			cloth.append(m)
			for l: Array[MeshInstance3D] in [edges, shades]:
				var x := MeshInstance3D.new(); x.mesh = m.mesh; x.transform = m.transform; m.get_parent().add_child(x); l.append(x); cloth.append(x)
		var on := Elbow.gather(m.get_parent())
		if not parts.has(on): parts[on] = []
		parts[on].append(m)
	for on: Node3D in parts:
		var key := "%s:%s" % [model, root.get_path_to(on)]
		if not hulls.has(key): hulls[key] = _hull(parts[on], on)
		for l: Array[MeshInstance3D] in [edges, shades]:
			var x := MeshInstance3D.new(); x.mesh = hulls[key]; on.add_child(x); l.append(x)
			if on is Skeleton3D: x.skin = (on.get_child(0) as MeshInstance3D).skin; x.skeleton = NodePath("..")
			if on.name == "weapon": held_box = x
	if not cloth.is_empty(): var sway := Sway.new(); sway.setup(root, cloth); add_child(sway)
	if held_box: var b := held_box.mesh.get_aabb(); staff = b.end.y if b.size.y > 1.3 * maxf(b.size.x, b.size.z) and b.end.y > b.size.y * 0.35 else 0.0
	for x in edges: x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.visible = false
	for x in shades: x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

static func _hull(of: Array, on: Node = null) -> Mesh:
	var at := PackedVector3Array(); var out := PackedVector3Array(); var order := PackedInt32Array(); var who_ := PackedInt32Array(); var much := PackedFloat32Array()
	var bend: Vector3 = (on as Skeleton3D).get_bone_rest(1).origin if on is Skeleton3D else Vector3.ZERO
	for m: MeshInstance3D in of:
		if m.mesh is ArrayMesh and m.mesh.get_blend_shape_count() > 0: continue   # moves by itself
		for i in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(i); var n := at.size()
			var hangs := on is Skeleton3D and m.get_parent().name.begins_with("fore_")
			at.append_array(Transform3D(Basis(), bend if hangs else Vector3.ZERO) * m.transform * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)); out.append_array(a[Mesh.ARRAY_NORMAL])   # parts are not turned against the joint they hang on
			if on is Skeleton3D:
				for k in range(n, at.size()): var w := 1.0 if hangs else Elbow.weight(at[k].y, bend.y) if m.get_parent() == on else 0.0; who_.append_array([0, 1, 0, 0]); much.append_array([1.0 - w, w, 0.0, 0.0])
			if a[Mesh.ARRAY_INDEX] == null: for k in at.size() - n: order.append(n + k)
			else: for k: int in a[Mesh.ARRAY_INDEX]: order.append(n + k)
	var all := []; all.resize(Mesh.ARRAY_MAX); all[Mesh.ARRAY_VERTEX] = at; all[Mesh.ARRAY_NORMAL] = out; all[Mesh.ARRAY_INDEX] = order
	if on is Skeleton3D: all[Mesh.ARRAY_BONES] = who_; all[Mesh.ARRAY_WEIGHTS] = much
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, all); im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

func clip(part: String) -> String:
	for a in ap.get_animation_list():
		if part in a: return a
	return ""

func _build_tree() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF   # posed every frame here, so nothing may smooth it a second time
	joints = []; seen = []
	for n: Node3D in root.find_children("*", "Node3D", true, false):
		if not n is MeshInstance3D and not n is Skeleton3D and not n.name.begins_with("shin") and not n.name.begins_with("fore_"): joints.append(n); seen.append(n.quaternion)
	chest = root.find_child("body", true, false); head = root.find_child("head", true, false)
	arm_r = root.find_child("arm_right", true, false); arm_l = root.find_child("arm_left", true, false); held = root.find_child("weapon", true, false); cape = root.find_child("cape", true, false); cape_tip = root.find_child("cape_tip", true, false)
	legs = root.find_child("leg_right", true, false) != null
	cloak = Cloak.on(cape) if cape and not Fx.off else null
	knees = []
	for g in ["right", "left"]:
		var sh := root.find_child("shin_" + g, true, false) as Node3D
		if sh: knees.append([sh.get_parent(), sh, 0.0, 0.0])
	full = root.scale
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
	for c: String in ["habit", "attack", "cast", "melee"]:
		var shot := AnimationNodeOneShot.new()
		shot.fadein_time = 0.35 if c == "habit" else 0.07; shot.fadeout_time = 0.4 if c == "habit" else 0.2
		shot.fadein_curve = EASE; shot.fadeout_curve = EASE
		if c != "habit":   # legs keep walking under a blow
			shot.filter_enabled = true
			var an := ap.get_animation((bt.get_node(c) as AnimationNodeAnimation).animation)
			for i in an.get_track_count():
				var p := an.track_get_path(i)
				var leaf := String(p.get_name(p.get_name_count() - 1))
				if not leaf.begins_with("leg") and (p.get_name_count() > 1 or c == "melee"): shot.set_filter_path(p, true)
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

func set_rim(c: Color, thick := 1.0) -> void:
	if rim_shader == null:
		rim_shader = Shader.new(); rim_shader.code = RIM
	rim = ShaderMaterial.new()
	rim.shader = rim_shader
	rim.set_shader_parameter("col", c); rim.set_shader_parameter("w", 0.04 * thick)
	for x in edges: x.material_override = rim; x.visible = not dead

var reach_ := Vector3.INF          # where the weapon ends, seen from its grip
var thins := false                # a friend: gives way when they stand right before your eyes
var clear := 1.0                  # 1 solid, 0 gone
func thin_out(on: bool) -> void:
	thins = on
	if not on: _clear(1.0)

func _clear(k: float) -> void:   # the whole body alike. Fading by the distance of each spot left hands and eyebrows hanging in the air
	if k == clear: return
	clear = k; if rim: rim.set_shader_parameter("thin", k < 0.7)
	for m in mats:
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER if k < 1.0 else BaseMaterial3D.DISTANCE_FADE_DISABLED
		m.distance_fade_min_distance = -500.0 * k if k > 0.0 else 900.0; m.distance_fade_max_distance = 500.0 * (1.0 - k) + 1.0 if k > 0.0 else 901.0

func _give_way(dt: float) -> void:
	var eye := get_viewport().get_camera_3d(); if eye == null or own: return
	var at := eye.global_position; var on := who.get_global_transform_interpolated().origin
	var far: float = Vector3(at.x - on.x, maxf(0.0, maxf(on.y - at.y, at.y - on.y - who.d.h)), at.z - on.z).length() - who.d.r
	if thins and far > 0.9 and far < 4.0 and is_instance_valid(held) and held.is_visible_in_tree():   # a friend's club or staff swung past your eyes counts as much as they do
		if reach_ == Vector3.INF: var end = Hands.point(held); reach_ = end if end != null else Vector3.ZERO
		var a := held.global_position; var b := held.global_transform * reach_; far = minf(far, at.distance_to(Geometry3D.get_closest_point_to_segment(at, a, b)) - 0.1)
	_clear(move_toward(clear, 0.0 if (thins or not who.match_.me.alive) and far < (0.95 if clear > 0.5 else 1.3) else 1.0, dt * 7.0))

func first_person(on: bool) -> void:   # you see your hands, not your own back
	own = on
	for m in meshes: m.visible = not on
	if arcs: arcs.visible = not on
	for x in edges: x.visible = not on and rim != null and not dead

func set_see_through(on: bool) -> void:   # the Great Hunt shows foes through walls
	for m in mats:
		m.no_depth_test = on
		m.render_priority = 5 if on else 0

## How an ability looks in the hands: offered to a friend, raised out of the ground, struck into it, or swept across. The rest are thrown.
const GESTURE := {"dash": ["zeus_shift", "poseidon_shift", "achilles_shift", "atalanta_shift", "medusa_shift", "siren_shift", "hyacinthus_shift", "patroclus_shift", "ne_zha_shift", "loki_shift", "horus_shift", "xiuhtecuhtli_shift"],
	"leap": ["hun_batz_shift", "camazotz_shift", "chang_e_shift", "hou_yi_shift", "freya_shift", "arachne_shift", "sun_wukong_shift", "thor_shift"],
	"swirl": ["set_alt", "hades_shift", "ah_puch_shift", "xochipilli_shift", "set_shift"],
	"offer": ["persephone_shift", "charon_shift", "pythia_alt", "ah_puch_alt", "patroclus_e", "khepri_alt", "arachne_alt", "charon_alt", "quetzalcoatl_alt"],
	"raise": ["pythia_shift", "hephaestus_shift", "ra_shift", "heimdall_shift", "quetzalcoatl_shift", "heimdall_alt", "hou_yi_e", "chang_e_alt"],
	"slam": ["polyphemus_shift", "thor_e", "xiuhtecuhtli_e", "hephaestus_e", "hyacinthus_e", "sun_wukong_alt"], "sweep": ["hephaestus_alt", "hun_batz_e", "zeus_alt", "sun_wukong_e"],
	"call": ["quetzalcoatl_e", "ra_e", "zeus_e"], "lift": ["pythia_e", "set_e", "poseidon_e", "persephone_e", "hades_e", "charon_e"], "reap": ["ah_puch_e"], "veil": ["ra_alt", "freya_alt", "horus_e", "hou_yi_alt", "khepri_shift"], "drink": ["polyphemus_e", "chang_e_e"], "sing": ["siren_alt", "xochipilli_alt"], "cup": ["hun_batz_alt"], "roll": ["arachne_e", "freya_e", "khepri_e"], "toss": ["medusa_e", "xiuhtecuhtli_alt", "ne_zha_e", "xochipilli_e"], "toss_right": ["atalanta_e"],
	"reel": ["poseidon_alt"], "heave": ["polyphemus_alt"], "blow": ["heimdall_e"], "pounce": ["camazotz_alt"], "shriek": ["camazotz_e"], "skim": ["ne_zha_alt"], "kiss": ["siren_e"], "hurl": ["thor_alt", "achilles_e"], "glare": ["medusa_alt"], "bash": ["patroclus_alt"]}
# arms and chest over a gesture: [when, right arm forward, right arm out, left arm forward, left arm out, chest down, chest turn], in degrees
const ULTS := {"triumph": ["achilles", "atalanta", "horus", "hou_yi", "ah_puch", "patroclus", "heimdall", "freya"], "roar": ["hephaestus", "loki", "hyacinthus", "xochipilli", "polyphemus", "medusa", "set", "camazotz"], "quake": ["xiuhtecuhtli", "hades", "poseidon", "thor", "charon", "sun_wukong"]}   # the rest raise both arms
const PEAK := {"slam": 0.44, "sweep": 0.48, "lift": 0.52, "call": 0.56, "raise": 0.48, "offer": 0.45, "veil": 0.46, "reap": 0.48, "swirl": 0.5}   # when each of these gets to the point
static func early(kind: String, t: float, secs: float, quick := 0.17) -> float:   # abilities work the moment they are pressed, so the hands hurry to the point and take their time coming back
	if not PEAK.has(kind): return t
	var soon := minf(quick / secs, PEAK[kind]); return t / soon * PEAK[kind] if t < soon else lerpf(PEAK[kind], 1.0, (t - soon) / (1.0 - soon))
const POSES := {
	"refill": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.2, 44, -14, 40, -6, 12, -8, 1.2, 1.2], [0.5, 52, -18, 78, -14, 15, -12, 1.4, 1.5], [0.72, 56, -14, 96, -10, 10, -6, 1.3, 1.2], [0.86, 72, 0, 34, 8, 4, 8, 0.4, 0.8], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"triumph": [[0, 0, 0, 0, 0, 0, 0], [0.2, -24, 10, -10, 14, 18, 10], [0.4, 168, 6, -14, 30, -15, -8], [0.78, 162, 8, -14, 30, -13, -6], [1, 0, 0, 0, 0, 0, 0]],
	"roar": [[0, 0, 0, 0, 0, 0, 0], [0.2, 52, -22, 52, -22, 32, 0], [0.4, 28, 94, 28, 94, -24, 0], [0.78, 22, 86, 22, 86, -21, 0], [1, 0, 0, 0, 0, 0, 0]],
	"quake": [[0, 0, 0, 0, 0, 0, 0], [0.26, 162, 6, 150, 8, -18, 0], [0.38, 34, 0, 34, 0, 40, 0], [0.8, 30, 4, 30, 4, 35, 0], [1, 0, 0, 0, 0, 0, 0]],
	"land": [[0, 0, 0, 0, 0, 0, 0], [0.2, -24, 68, -24, 68, 38, 0], [0.5, 6, 44, 6, 44, 24, 0], [1, 0, 0, 0, 0, 0, 0]],
	"dash": [[0, 0, 0, 0, 0, 0, 0], [0.16, -46, 16, -52, 16, 30, 6], [0.5, -56, 20, -60, 20, 26, 3], [0.72, -26, 12, -28, 12, 10, 0], [1, 0, 0, 0, 0, 0, 0]],
	"leap": [[0, 0, 0, 0, 0, 0, 0], [0.16, -38, 18, -38, 18, 22, 0], [0.4, 158, 18, 146, 24, -12, 0], [0.7, 60, 46, 56, 46, -4, 0], [1, 0, 0, 0, 0, 0, 0]],
	"swirl": [[0, 0, 0, 0, 0, 0, 0], [0.22, 48, -30, 40, -28, 14, -40], [0.5, 66, 74, 58, 74, -6, 42], [0.72, 46, 58, 40, 58, -3, 20], [1, 0, 0, 0, 0, 0, 0]],
	"offer": [[0, 0, 0, 0, 0, 0, 0], [0.18, -14, 10, -14, 10, -6, 8], [0.45, 74, -10, 82, -14, 9, -4], [0.68, 66, -4, 74, -8, 7, -3], [1, 0, 0, 0, 0, 0, 0]],
	"raise": [[0, 0, 0, 0, 0, 0, 0], [0.2, 22, 14, 22, 14, 18, 0], [0.48, 142, 22, 142, 22, -12, 0], [0.7, 128, 26, 128, 26, -9, 0], [1, 0, 0, 0, 0, 0, 0]],
	"slam": [[0, 0, 0, 0, 0, 0, 0], [0.26, 152, 6, 140, 6, -14, 0], [0.44, 34, 0, 34, 0, 30, 0], [0.68, 30, 4, 30, 4, 25, 0], [1, 0, 0, 0, 0, 0, 0]],
	"sweep": [[0, 0, 0, 0, 0, 0, 0], [0.24, 62, 52, 14, 8, 2, -34], [0.48, 78, -34, 20, 14, 8, 38], [0.68, 62, -40, 16, 12, 6, 32], [1, 0, 0, 0, 0, 0, 0]],
	# these also say how far each elbow folds, right and left
	"call": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.28, 172, 4, -26, 34, -20, -14, 0.1, 0.7], [0.42, 174, 4, -28, 36, -22, -16, 0.05, 0.7], [0.56, 72, -6, -34, 24, 22, 20, 0.1, 0.9], [0.78, 64, -4, -28, 22, 18, 16, 0.2, 0.9], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"lift": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.24, 34, 16, 34, 18, 40, 0, 0.15, 0.15], [0.52, 96, 30, 100, 34, -16, 0, 0.75, 0.75], [0.74, 90, 34, 94, 38, -14, 0, 0.65, 0.65], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"reap": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.24, 86, 26, 92, 30, 20, 0, 0.0, 0.0], [0.48, 6, 34, 4, 38, -18, 0, 2.0, 2.1], [0.74, 6, 32, 4, 36, -15, 0, 1.9, 2.0], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"veil": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.24, 58, -34, 58, -36, 24, 0, 1.6, 1.7], [0.46, 58, 86, 58, 88, -16, 0, 0.1, 0.1], [0.74, 48, 80, 48, 82, -13, 0, 0.2, 0.2], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"drink": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.22, 10, 14, 60, -8, 6, 0, 0.8, 1.2], [0.42, 8, 18, 92, -16, -16, 0, 0.8, 2.15], [0.76, 8, 18, 98, -16, -20, 0, 0.8, 2.15], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"sing": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.22, 26, -20, 30, -26, 12, -10, 1.6, 1.9], [0.48, 30, -18, 78, 62, -14, 16, 1.9, 0.2], [0.78, 30, -18, 70, 74, -12, 20, 1.9, 0.25], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"cup": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.18, 64, -4, 64, -4, -20, 0, 1.6, 1.6], [0.38, 88, -14, 88, -14, 20, 0, 2.0, 2.0], [0.78, 84, -13, 84, -13, 17, 0, 2.0, 2.0], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"roll": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.09, -34, 14, -34, 14, 34, 0, 0.9, 0.9], [0.27, 74, 4, 78, 4, 26, 0, 0.05, 0.05], [0.52, 82, 8, 86, 8, 14, 0, 0.1, 0.1], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"toss": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 14, 12, -56, 12, 14, -22, 0.9, 0.3], [0.27, -8, 16, 96, 2, -4, 20, 0.7, 0.15], [0.52, -6, 14, 112, 2, -7, 22, 0.7, 0.3], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"toss_right": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, -56, 12, 14, 12, 14, 22, 0.3, 0.9], [0.27, 96, 2, -8, 16, -4, -20, 0.15, 0.7], [0.52, 112, 2, -6, 14, -7, -22, 0.3, 0.7], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"reel": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, -30, 14, 40, 10, 8, 24, 1.2, 0.5], [0.25, 92, 0, 30, 14, 14, -20, 0.05, 0.6], [0.42, 88, 2, 60, 0, 12, -16, 0.1, 0.4], [0.68, -20, 16, 6, 14, -14, 24, 1.8, 1.4], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"heave": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 158, 10, 158, 10, -24, 0, 1.0, 1.0], [0.27, 96, -4, 96, -4, 26, 0, 0.1, 0.1], [0.52, 44, 0, 44, 0, 34, 0, 0.2, 0.2], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"blow": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.12, 4, 14, 74, -14, -12, 0, 0.7, 2.1], [0.26, -14, 26, 88, -18, 8, 0, 0.7, 2.15], [0.72, -10, 24, 92, -18, 12, 0, 0.7, 2.15], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"pounce": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.12, -40, 30, -40, 30, 34, 0, 0.6, 0.6], [0.3, 104, 34, 104, 34, 30, 0, 0.3, 0.3], [0.52, 72, -14, 72, -14, 34, 0, 1.4, 1.4], [0.7, 60, -14, 60, -14, 22, 0, 1.6, 1.6], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"shriek": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 40, -20, 40, -20, -20, 0, 1.9, 1.9], [0.27, -34, 78, -34, 78, 32, 0, 0.15, 0.15], [0.72, -30, 72, -30, 72, 28, 0, 0.2, 0.2], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"skim": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 0, 14, 60, -46, 8, 34, 0.7, 1.3], [0.27, -14, 18, 86, 26, 6, -24, 0.7, 0.05], [0.52, -10, 16, 66, 62, 4, -34, 0.7, 0.2], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"kiss": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.14, 8, 12, 82, -20, -4, 0, 0.8, 2.2], [0.3, 6, 14, 78, -6, 10, -8, 0.8, 0.9], [0.62, 6, 16, 88, 26, 8, -12, 0.8, 0.1], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"hurl": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 164, 14, 40, 12, -16, -30, 1.7, 0.4], [0.25, 98, -6, -20, 20, 22, 30, 0.0, 0.8], [0.5, 34, -22, -34, 24, 30, 40, 0.2, 0.8], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"glare": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.18, 30, -16, 30, -16, -14, 0, 1.8, 1.8], [0.36, 58, 48, 58, 48, 24, 0, 1.9, 1.9], [0.74, 54, 54, 54, 54, 22, 0, 1.8, 1.8], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]],
	"bash": [[0, 0, 0, 0, 0, 0, 0, 0.6, 0.6], [0.1, 6, 18, 34, -8, 10, -34, 0.8, 2.0], [0.24, -24, 22, 92, -6, 24, 30, 0.8, 0.35], [0.5, -18, 20, 86, -4, 20, 24, 0.8, 0.5], [1, 0, 0, 0, 0, 0, 0, 0.6, 0.6]]}
var gest_fold: Array[float] = [0.6, 0.6]
var gest := ""; var gest_t := 0.0; var gest_long := 1.0; var gest_now: Array[float] = [0, 0, 0, 0, 0, 0]
var come := 1.0; var twist := 0.0; var low := 0.0; var lowered := false; var flip := 0.0; var flipped := false
var staff := 0.0                       # how far a staff reaches above the hand; 0 for anything else
func tip() -> Vector3: return held.global_transform * Vector3(0, staff * 0.94, 0) if staff > 0.0 and held else Vector3.INF
var away: Projectile; var gone := false   # the weapon itself was thrown: the hand is empty until it is back
var pour := 0.0; var poured := 0.0     # holding a thread to someone: a heal, a chain

func gesture(hero: String, slot: String) -> void:
	if slot == "fling": attack(0.75, "cast:leap", 0.3); return   # and a somersault, see attack
	if hero == "atalanta" and slot == "alt": attack(0.4, "attack", 0.1); return   # five arrows, off the same string
	if slot == "kick": attack(0.55, "cast:leap", 0.3); return
	for g in GESTURE: if "%s_%s" % [hero, slot] in GESTURE[g]: attack({"sweep": 0.62, "dash": 0.55, "leap": 0.7, "toss": 0.6, "toss_right": 0.6, "roll": 0.65, "call": 0.9, "drink": 1.0, "reel": 0.75, "heave": 0.7, "blow": 1.1, "pounce": 0.65, "shriek": 0.9, "skim": 0.6, "hurl": 0.6, "bash": 0.55}.get(g, 0.8), "cast:" + g, 0.3); return
	attack(0.55, "cast")

var ulting := false; var filling := false
func _gestures(dt: float) -> void:   # laid over whatever the body is doing, and eased towards, so one can cut into another
	var goal := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	if gest:
		gest_t += dt / gest_long
		if gest_t >= 1.0: gest = ""
		else:
			var ks: Array = POSES[gest]; var i := 0; var at := early(gest, gest_t, gest_long, 0.27) if not ulting else gest_t
			while i < ks.size() - 2 and at > ks[i + 1][0]: i += 1
			var u := smoothstep(float(ks[i][0]), float(ks[i + 1][0]), at)
			for j in 6: goal[j] = lerpf(ks[i][j + 1], ks[i + 1][j + 1], u)
			if ks[0].size() > 7: for j in 2: gest_fold[j] = lerpf(ks[i][j + 7], ks[i + 1][j + 7], u)
	pour = maxf(0.0, pour - dt); poured = lerpf(poured, 1.0 if pour > 0.0 else 0.0, 1.0 - exp(-dt * 8.0))
	if poured > 0.01 and gest == "": var s := sin(Time.get_ticks_msec() * 0.0032); goal = [(78 + 5 * s) * poured, -8 * poured, (58 - 7 * s) * poured, 16 * poured, 5 * poured, -6 * poured]
	var k := 1.0 - exp(-dt * 24.0); var any := 0.0
	for j in 6: gest_now[j] = lerpf(gest_now[j], goal[j], k); any = maxf(any, absf(gest_now[j]))
	if any < 0.3: return
	var g := gest_now; var hold := clampf(maxf(absf(g[0]), absf(g[2])) / 40.0, 0.0, 1.0)
	for a in [[arm_r, g[0], g[1]], [arm_l, g[2], -g[3]]]:
		if a[0]: a[0].quaternion = a[0].quaternion.slerp(Quaternion.from_euler(Vector3(deg_to_rad(a[1]), 0, deg_to_rad(a[2]))), hold)
	_turn(chest, Vector3(-deg_to_rad(g[4]), deg_to_rad(g[5]), 0))
	if staff > 0.0 and g[0] > 0.0: _turn(held, Vector3(-deg_to_rad(minf(g[0], 90.0) * 1.7), 0, 0))   # the head of a staff leads, it never points backwards

func attack(secs: float, kind := "attack", hit_at := 0.13) -> void:   # kind: attack, cast or melee
	Net.tell("attack", [get_parent(), secs, kind, hit_at])
	acted.emit(kind, secs, hit_at); ulting = kind == "ult"
	if kind == "ult":
		gest = "raise"; for k in ULTS: if who and who.hero in ULTS[k]: gest = k
		gest_t = 0.0; gest_long = secs * 1.15; bump.v[2] += 2.4; _rest(); return
	if kind == "cast:leap" and secs == 0.75: flip = 1.0
	if kind.begins_with("cast:"): gest = kind.trim_prefix("cast:"); gest_t = 0.0; gest_long = secs; _rest(); return
	gest = ""
	if dead or Fx.off: return
	blow_t = 0.0; blow_at = maxf(hit_at, 0.05); blow_long = maxf(secs, blow_at + 0.12); blow_both = kind == "cast"
	var len := ap.get_animation((tree.tree_root.get_node(kind) as AnimationNodeAnimation).animation).length
	tree.set("parameters/rate_%s/scale" % kind, len / maxf(secs, 0.05))
	tree.set("parameters/do_%s/request" % kind, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	_rest()

func _rest() -> void:   # too busy for habits
	if habit_t < 0.0: tree.set("parameters/do_habit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	habit_t = randf_range(3.5, 8.0)

func animate(f: Fighter, _dt: float) -> void: who = f   # the posing itself happens once a frame, however fast the screen is

func flinch(from: Vector3, hard: float) -> void:
	if dead or Fx.off or who == null: return
	var d := (global_position - from).rotated(Vector3.UP, -rotation.y); d.y = 0.0
	if d.length() < 0.1: return
	struck_from = d.normalized().rotated(Vector3.UP, rotation.y) * clampf(hard / 40.0, 0.5, 1.6)
	d = d.normalized() * clampf(hard / 40.0, 0.3, 1.6)
	bump.v[0] = clampf(bump.v[0] + d.z * 6.5, -11.0, 11.0); bump.v[1] = clampf(bump.v[1] - d.x * 6.5, -11.0, 11.0)
	if hard > 45.0: bump.v[2] -= 1.6; twist = clampf(twist + d.x * 0.5, -0.6, 0.6)   # a heavy blow turns the shoulders and buckles the knees

func arrive() -> void:   # a fighter steps in: turning into place out of a flash of their own colour
	if Fx.off or who == null: return
	come = 0.0; flip = 0.0
	Fx._ring(who.match_, who.global_position, 1.5, who.d.color); Fx._dust(who.match_, who.global_position, 1.3, 8)
	Sfx.at(who.match_, "chime", who.global_position, -14, 1.3)

func _process(dt: float) -> void:
	if dead and falling and visible and is_instance_valid(who): falling.run(dt); return
	if dead or Fx.off or who == null or not is_instance_valid(who): return
	if thins or clear < 1.0 or is_instance_valid(who) and who.match_.me and not who.match_.me.alive: _give_way(dt)   # whoever has fallen looks on from close by
	if held and (gone or is_instance_valid(away)): gone = is_instance_valid(away) and not away.is_queued_for_deletion(); held.visible = not gone
	if charge: charge.run(dt, who.has("fury"))
	if who.has("stone") or who.has("stun"): return   # held exactly as they were
	var f := who; var soft := func(rate: float) -> float: return 1.0 - exp(-dt * rate)
	rotation.y = lerp_angle(rotation.y, f.cmd.yaw, soft.call(22.0))
	# --- how fast, and which way against where they face
	flow = flow.lerp(f.velocity.rotated(Vector3.UP, -f.cmd.yaw), soft.call(12.0))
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
	hips = lerpf(hips, (heading if legs else heading * 0.35) + wrapf(feet - rotation.y, -PI, PI), soft.call(11.0))
	walk = lerpf(walk, go, soft.call(11.0)); pace = lerpf(pace, clampf(v / 4.2, 0.75, 2.2) * (-1.0 if backwards else 1.0), soft.call(10.0))
	tree.set("parameters/move/blend_amount", walk); tree.set("parameters/pace/scale", pace); tree.set("parameters/air/blend_amount", aloft)
	# --- a habit, now and then, when nothing is happening
	if v > 0.3 or not f.grounded or asleep or f.fire_cd > 0.0 or f.reloading > 0.0:
		if habit_t < 2.0: _rest()
	else:
		habit_t -= dt
		if habit_t <= 0.0 and habit_t + dt > 0.0 and clip("habit"): tree.set("parameters/rate_habit/scale", 1.0); tree.set("parameters/do_habit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		if habit_t < -4.0: habit_t = randf_range(4.0, 9.0)
	for e in elbows: e.undo()
	tree.advance(dt)
	# --- the last pose chases the new one, so no change of clip can ever snap
	var q := soft.call(34.0) as float
	if fresh:
		fresh = false
		for i in joints.size(): seen[i] = joints[i].quaternion
	for i in joints.size():
		var far := seen[i].angle_to(joints[i].quaternion)
		seen[i] = seen[i].slerp(joints[i].quaternion, minf(q, 26.0 * dt / maxf(far, 0.001))); joints[i].quaternion = seen[i]   # and no limb outruns 1500 degrees a second
	# --- then the parts no clip can know: aim, bowstring, shield, hits, weight
	draw = lerpf(draw, f.draw, soft.call(18.0)); guard = lerpf(guard, 1.0 if f.vars.get("blocking", false) else 0.0, soft.call(16.0))
	if f.reloading > 0.0 and not filling and f.alive: gest = "refill"; gest_t = 0.0; gest_long = f.reloading; ulting = false
	filling = f.reloading > 0.0
	busy = lerpf(busy, sin(clampf(f.reloading / f.d.fire.get("reload", 1.0), 0, 1) * PI) if f.reloading > 0.0 else 0.0, soft.call(12.0))
	crouched = move_toward(lerpf(crouched, float(f.crouch), soft.call(15.0)), float(f.crouch), dt * 0.3)
	_knees(dt)
	if who: _ward(dt)
	_gestures(dt)
	if draw > 0.02: _hold(arm_l, 86, draw); _hold(arm_r, 84 - 30 * draw, draw); _hold(held, -86, draw)
	if guard > 0.02: _hold(arm_l, 82, guard)
	if busy > 0.02 and draw < 0.02: _turn(arm_r, Vector3(0.45 * busy, 0, -0.25 * busy)); _turn(arm_l, Vector3(0.7 * busy, 0, 0.3 * busy)); _turn(held, Vector3(-0.45 * busy, 0, 0)); _turn(head, Vector3(-0.2 * busy, 0, 0))
	aim = lerpf(aim, clampf(f.cmd.pitch, -1.1, 1.1) if not asleep else -0.5, soft.call(16.0))
	for i in 2: bump.goal[i] = 0.0
	bump.run(dt)
	if f.grounded and was_air:
		bump.v[2] -= clampf(-fall * 0.22, 0.4, 3.0)
		if fall < -8.0:   # a real drop: dust, and arms thrown out to catch the weight
			Fx._dust(f.match_, f.global_position, clampf(-fall * 0.13, 1.1, 2.4), clampi(int(-fall), 8, 16))
			if gest == "" and not f.sliding(): gest = "land"; gest_t = 0.0; gest_long = clampf(-fall * 0.045, 0.38, 0.7)
	elif not f.grounded and not was_air and f.velocity.y > 3.0: bump.v[2] += 1.3
	was_air = not f.grounded
	if was_air: fall = f.velocity.y
	twist = lerpf(twist, 0.0, soft.call(7.0)); come = minf(1.0, come + dt / 0.45)
	_turn(chest, Vector3(aim * 0.4 + bump.x[0], -hips * 0.85 + twist, bump.x[1])); _turn(head, Vector3(aim * 0.45 + bump.x[0] * 0.5, -hips * 0.15, 0))
	if low > 0.01: _turn(chest, Vector3(-0.38 * low, 0, 0)); _turn(head, Vector3(-0.5 * low, 0, 0))   # leaning back into a slide, eyes ahead
	# --- running: arms swing against the legs, the shoulders follow, and a cloak streams behind
	var stride: float = knees[0][2] * walk * (1.0 - aloft) if knees else 0.0
	if gest == "" and draw < 0.02 and guard < 0.02 and poured < 0.02:
		var free := 1.0 - busy - (0.6 if f.fire_cd > 0.0 else 0.0)
		_turn(arm_r, Vector3(-stride * 0.55 * maxf(free, 0.0), 0, 0)); _turn(arm_l, Vector3(stride * 1.0 * maxf(free, 0.0), 0, 0))
		if held: _turn(held, Vector3(stride * 0.4 * maxf(free, 0.0), 0, 0))
	_turn(chest, Vector3(0, stride * 0.3, 0)); _turn(head, Vector3(0, -stride * 0.3, 0))
	_gather_speed(dt)
	_elbows(dt, stride, asleep)
	if cape:
		cape.quaternion = Quaternion.IDENTITY; if cape_tip: cape_tip.quaternion = Quaternion.IDENTITY
		if cloak: cloak.run(dt, flow, stride, walk, Time.get_ticks_msec() * 0.001)
	# --- lean into speed and into the change of speed
	var push := (flow - was_flow) / maxf(dt, 0.001); was_flow = flow
	var to := Vector3(clampf(flow.z, -9, 9) * 0.034 + clampf(push.z, -40, 40) * 0.0032, 0, clampf(-flow.x, -9, 9) * 0.011 + clampf(-push.x, -40, 40) * 0.0028) if not asleep else Vector3(0.5, 0, 0.2)
	lean = lean.lerp(to, soft.call(9.0))
	if dance > 0.0: dance -= dt; spin += dt * 22.0
	else: spin = lerp_angle(spin, 0.0, soft.call(12.0))
	root.basis = Basis.from_euler(Vector3(lean.x + bump.x[0] * 0.35, 0, lean.z + bump.x[1] * 0.35)) * Basis(Vector3.UP, hips + spin - (1.0 - come) * (1.0 - come) * 4.0)
	if crouched > 0.01 and flip <= 0.0: root.basis = Basis(Vector3.RIGHT, -0.16 * crouched) * root.basis
	low = lerpf(low, 1.0 if f.sliding() else 0.0, soft.call(16.0))
	if low > 0.01:   # leaning back into a slide, feet first
		var back := Basis(Vector3.RIGHT, 0.95 * low) * Basis(Vector3.BACK, 0.22 * low); root.basis = back * root.basis; root.position = Vector3(0, -0.1 * f.d.h * low, -0.36 * f.d.h * low)
		if f.sliding() and randf() < dt * 18.0: Fx._dust(who.match_, who.global_position, 0.7, 2)
	elif lowered or crouched > 0.0: root.position = Vector3(0, -f.d.h * CROUCH * crouched, 0)
	lowered = low > 0.01
	if flip > 0.0:   # head over heels, round the middle of the body
		flip = maxf(0.0, flip - dt / 0.6); var turn := Basis(Vector3.RIGHT, -TAU * smoothstep(0.0, 1.0, 1.0 - flip)); var mid: Vector3 = Vector3.UP * f.d.h * 0.5
		root.basis = turn * root.basis; root.position = mid - turn * mid
	elif flipped: root.position = Vector3.ZERO
	flipped = flip > 0.0
	var sq := clampf(bump.x[2], -0.28, 0.2)
	var grow := 1.0 if come >= 1.0 else maxf(0.05, 1.0 + 2.2 * pow(come - 1.0, 3) + 1.2 * pow(come - 1.0, 2))
	root.scale = full * grow * Vector3(1.0 - sq * 0.5, 1.0 + sq, 1.0 - sq * 0.5)
	if flash_t > 0.0:
		flash_t -= dt
		if flash_t <= 0.0: _tints()
	else: flash_t = maxf(flash_t - dt, -1.0)

const WARD := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float power = 0.0; uniform float hit = 0.0; varying vec3 p; void vertex(){ p = VERTEX; }
void fragment(){ float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
 float sheen = smoothstep(0.75, 1.0, sin(p.y * 2.2 + p.x * 1.4 - TIME * 2.4)); ALBEDO = mix(vec3(0.62, 0.5, 1.0), vec3(1.0), hit * 0.6); ALPHA = clamp(edge * 0.55 + sheen * 0.05 + hit * 0.25, 0.0, 1.0) * power; }"
func _ward(dt: float) -> void:   # so everyone sees who has a ward, and when it takes a blow
	var w: float = who.ward if who.alive else 0.0
	if w < warded - 1.0: struck = 1.0
	warded = w; struck = maxf(0.0, struck - dt * 5.0)
	if shell == null:
		if w <= 0.0 or Fx.off: return
		shell = MeshInstance3D.new(); var c := CapsuleMesh.new(); c.radius = 0.72; c.height = who.d.h + 0.45; c.radial_segments = 24; c.rings = 6; shell.mesh = c
		var m := ShaderMaterial.new(); m.shader = Fx._shader("ward", WARD); shell.material_override = m; shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; shell.position.y = who.d.h * 0.5; who.add_child(shell)
	var mat := shell.material_override as ShaderMaterial; var power: float = move_toward(float(mat.get_shader_parameter("power") if mat.get_shader_parameter("power") != null else 0.0), 0.35 + 0.65 * clampf(w / 150.0, 0, 1) if w > 0.0 else 0.0, dt * 4.0)
	mat.set_shader_parameter("power", power); mat.set_shader_parameter("hit", struck); shell.visible = power > 0.01 and not own

const HASTE := 700.0   # radians a second, gained in a second
var shown: Array[Quaternion] = []; var rush: Array[Vector3] = []   # where each joint was last seen, and how fast it was turning
func _gather_speed(dt: float) -> void:   # whatever has posed them, no limb starts at full speed: it gathers it over a few frames, as something with weight does
	if shown.size() != joints.size():
		shown.clear(); rush.clear()
		for j in joints: shown.append(j.quaternion); rush.append(Vector3.ZERO)
		return
	if dt <= 0.0: return
	for i in joints.size():
		var d := joints[i].quaternion * shown[i].inverse()
		if d.w < 0.0: d = -d
		var far := d.get_angle(); var want := Vector3.ZERO
		if far > 0.0005: want = d.get_axis() * minf(far / dt, sqrt(2.0 * HASTE * far))   # never faster than it can still stop
		rush[i] = rush[i].move_toward(want, HASTE * dt); var v := rush[i].length() * dt
		if v > 0.0005: shown[i] = (Quaternion(rush[i].normalized(), v) * shown[i]).normalized()
		joints[i].quaternion = shown[i]

func _elbows(dt: float, stride: float, asleep: bool) -> void:   # folded at rest and on the run, drawn back before a blow, straight as it lands
	if elbows.is_empty(): return
	blow_t += dt
	var hit := -1.0   # what the blow asks for: wound up, then straight, then nothing
	if gest: hit = lerpf(1.15, 0.1, smoothstep(0.2, 0.42, gest_t)) if gest_t < 0.75 else -1.0
	elif blow_t < blow_long: hit = 1.35 if blow_t < blow_at * 0.75 else 0.08 if blow_t < blow_at + 0.12 else -1.0
	for e in elbows:
		var i := 0 if e.arm == arm_r else 1; var way := -1.0 if i == 0 else 1.0
		var want := 0.42 if not e.held else 0.62
		want = lerpf(want, 1.1 + way * stride * 0.45, walk * (1.0 - aloft)); want = lerpf(want, 0.85, aloft); want += 0.2 * crouched
		if e.straps: want = minf(want, 0.75)
		want = lerpf(want, 1.25, busy); want = lerpf(want, 0.45, poured)
		if hit >= 0.0 and (i == 0 or gest != "" or blow_both): want = hit
		if gest and POSES[gest][0].size() > 7: want = gest_fold[i]
		want = lerpf(want, 0.0 if e.held else 2.0, draw) if draw > 0.02 else want
		if i == 1: want = lerpf(want, 0.15, guard)
		if asleep: want = 0.25
		folds[i] = lerpf(folds[i], want, 1.0 - exp(-dt * (26.0 if hit >= 0.0 else 13.0))); e.pose(clampf(folds[i], 0.0, 2.2), 0.36)

const CROUCH := 0.2                  # how far the hips sink, in body heights
var crouched := 0.0
func _knees(dt: float) -> void:   # a leg swinging forward folds, so the foot clears the ground; in the air both tuck up; a landing sinks into them
	var sink := clampf(-bump.x[2], 0.0, 0.28); var bend := crouched * (0.5 if who.hero in ROBED else 1.02)
	for k in knees:
		if who.hero in ROBED: (k[0] as Node3D).quaternion = Quaternion.IDENTITY.slerp((k[0] as Node3D).quaternion, 0.42)   # short steps under a long robe
		var at: float = (k[0] as Node3D).quaternion.get_euler().x; var speed := (at - float(k[2])) / maxf(dt, 0.001); k[2] = at
		var want := clampf(speed * 0.2, 0.0, 1.15) * walk + 0.08 + aloft * (0.85 if k == knees[0] else 0.5) + sink * 3.0
		if who.hero in ROBED: want *= 0.3
		k[3] = lerpf(k[3], want, 1.0 - exp(-dt * 20.0))
		var fold: float = k[3] * 0.42 + bend; (k[1] as Node3D).rotation.x = -k[3] - bend * 1.85; (k[0] as Node3D).quaternion = Quaternion(Vector3.RIGHT, fold) * (k[0] as Node3D).quaternion
		if low > 0.01:   # a slide: one leg out in front, the other tucked under
			var out: bool = k[0] == knees[0][0]; (k[0] as Node3D).quaternion = (k[0] as Node3D).quaternion.slerp(Quaternion.from_euler(Vector3(0.42 if out else 0.95, 0, 0.06 if out else -0.22)), low); (k[1] as Node3D).rotation.x = lerpf((k[1] as Node3D).rotation.x, -0.1 if out else -1.75, low)

static func _turn(n: Node3D, by: Vector3) -> void:
	if n: n.quaternion = Quaternion.from_euler(by) * n.quaternion
static func _hold(n: Node3D, tilt: float, much: float) -> void:
	if n: n.quaternion = n.quaternion.slerp(Quaternion(Vector3.RIGHT, deg_to_rad(tilt)), clampf(much * 1.6, 0, 1))

func _own_light(m: StandardMaterial3D) -> void:   # a little light of their own, so nobody is lost in the shade
	if "glow" in m.resource_name: return   # has its own already (Art.dress)
	if m.albedo_texture == null: m.emission_enabled = false; return
	m.emission_enabled = true; m.emission = Color.WHITE; m.emission_texture = m.albedo_texture; m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; m.emission_energy_multiplier = 0.28

func flash() -> void:   # a blink, never a steady glow: under a stream of hits the fighter must still be readable
	if Fx.off or flash_t > -0.14: return
	for m in mats:
		m.emission_enabled = true; m.emission_texture = null; m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; m.emission = Color(1, 0.85, 0.8); m.emission_energy_multiplier = 0.35
	flash_t = 0.07

func status(n: String, on: bool) -> void:
	if n == "hidden":
		for m in meshes: m.transparency = 0.0
		root.visible = not on or friendly
	if not TINTS.has(n): return
	if on: tint[n] = true
	else: tint.erase(n)
	_tints()

static var marble: StandardMaterial3D
var statue := false
func _petrify(on: bool) -> void:   # all of one grey stone, eyes and cloth and gold alike
	if on == statue: return
	statue = on
	if marble == null:
		marble = StandardMaterial3D.new(); marble.albedo_texture = load("res://art/surfaces/marble_plain.png"); marble.albedo_color = Color(0.60, 0.61, 0.58); marble.roughness = 0.95
		marble.uv1_triplanar = true; marble.uv1_scale = Vector3.ONE * 0.12
	for m in meshes: m.material_override = marble if on else null
	if arcs: arcs.visible = not on and not own

func _tints() -> void:
	_petrify(tint.has("stone"))
	var c = null
	for n in TINTS:
		if tint.has(n): c = TINTS[n]; break
	for m in mats:
		if "glow" in m.resource_name: continue   # what burns goes on burning
		m.albedo_color = Color.WHITE if c == null else Color.WHITE.lerp(c[0], c[1]); _own_light(m)
		if c and c[1] > 0.6: m.emission_texture = null; m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; m.emission = c[0]; m.emission_energy_multiplier = 0.2

func die(push: Vector3) -> void:
	dead = true
	tint.clear(); _tints()
	tree.active = false; ap.stop(true); root.scale = full; root.position = Vector3.ZERO; flip = 0.0; position = Vector3.ZERO
	if shell: shell.visible = false
	if Fx.off or who == null: visible = false; return
	for m in meshes: m.visible = true   # you watch your own fall from outside
	falling = Topple.new(self, push + struck_from * 2.0)

func revive() -> void:
	if falling: falling.undo(); falling = null
	root.transform = Transform3D(Basis.from_scale(full), Vector3.ZERO); dead = false; first_person(own); visible = true; scale = Vector3.ONE; position = Vector3.ZERO
	ap.stop(); flow = Vector3.ZERO; was_flow = Vector3.ZERO; aloft = 0.0; dance = 0.0; spin = 0.0; bump = Hands.Spring.new(3, 210.0, 0.42)
	if who: rotation.y = who.cmd.yaw
	feet = rotation.y; fresh = true; _rest(); arrive()
	tree.active = true
