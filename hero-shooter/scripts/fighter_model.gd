class_name FighterModel
extends Node3D
## The look of a fighter: a Temple Keeper style .glb, its clips, team rim colour and status tints.

var tree: AnimationTree
var ap: AnimationPlayer
var root: Node3D
var meshes: Array[MeshInstance3D] = []
var mats: Array[StandardMaterial3D] = []
var rim: ShaderMaterial
var walk := 0.0
var flash_t := 0.0
var tint := {}
var dead := false
var friendly := true
const TINTS := {"stone": Color(0.55, 0.55, 0.52), "sleep": Color(0.6, 0.5, 0.9), "charm": Color(1, 0.5, 0.8), "slow": Color(0.5, 0.8, 0.95),
	"fury": Color(1, 0.4, 0.25), "invuln": Color(0.6, 0.8, 1), "immortal": Color(1, 0.95, 0.6), "stun": Color(0.9, 0.9, 0.5), "lure": Color(1, 0.85, 0.3), "ink": Color(0.25, 0.25, 0.4), "rot": Color(0.6, 0.75, 0.35), "root": Color(0.55, 0.75, 0.4)}
const RIM := "shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0,0.2,0.15,1.0);
uniform float w = 0.02;
void vertex(){ vec4 c = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec2 o = normalize(n.xy + vec2(0.0001)); c.xy += o * w * clamp(c.w * 0.11, 0.35, 2.4) * vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]) ; POSITION = c; }
void fragment(){ ALBEDO = col.rgb; }"
static var rim_shader: Shader

func setup(model: String, height: float, top: float) -> void:
	root = (load("res://art/models/%s.glb" % model) as PackedScene).instantiate()
	add_child(root)
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		meshes.append(m)
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i) as StandardMaterial3D
			var mat := src.duplicate() as StandardMaterial3D
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat.roughness = 1.0; mat.metallic_specular = 0.1
			m.set_surface_override_material(i, mat)
			mats.append(mat)
	root.scale = Vector3.ONE * (height / maxf(top, 0.1))
	ap = root.find_child("AnimationPlayer", true, false)
	_build_tree()

func clip(part: String) -> String:
	for a in ap.get_animation_list():
		if part in a: return a
	return ""

func _build_tree() -> void:
	for c in ["idle", "walk"]: ap.get_animation(clip(c)).loop_mode = Animation.LOOP_LINEAR
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	var bt := AnimationNodeBlendTree.new()
	for c in ["idle", "walk", "attack"]:
		var n := AnimationNodeAnimation.new()
		n.animation = clip(c)
		bt.add_node(c, n)
	bt.add_node("pace", AnimationNodeTimeScale.new())
	bt.add_node("move", AnimationNodeBlend2.new())
	bt.add_node("rate", AnimationNodeTimeScale.new())
	var shot := AnimationNodeOneShot.new()
	shot.filter_enabled = true
	shot.fadein_time = 0.04; shot.fadeout_time = 0.12
	var an := ap.get_animation(clip("attack"))
	for i in an.get_track_count():
		var p := an.track_get_path(i)
		var leaf := String(p.get_name(p.get_name_count() - 1))
		if not leaf.begins_with("leg") and p.get_name_count() > 1: shot.set_filter_path(p, true)
	bt.add_node("shot", shot)
	bt.connect_node("pace", 0, "walk")
	bt.connect_node("move", 0, "idle"); bt.connect_node("move", 1, "pace")
	bt.connect_node("rate", 0, "attack")
	bt.connect_node("shot", 0, "move"); bt.connect_node("shot", 1, "rate")
	bt.connect_node("output", 0, "shot")
	tree = AnimationTree.new()
	tree.tree_root = bt
	add_child(tree)
	tree.anim_player = tree.get_path_to(ap)
	tree.active = true

func set_rim(c: Color) -> void:
	if rim_shader == null:
		rim_shader = Shader.new(); rim_shader.code = RIM
	rim = ShaderMaterial.new()
	rim.shader = rim_shader
	rim.set_shader_parameter("col", c)
	for m in mats: m.next_pass = rim

func first_person(on: bool) -> void:   # you see your hands, not your own back
	for m in meshes: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func set_see_through(on: bool) -> void:   # the Great Hunt shows foes through walls
	for m in mats:
		m.no_depth_test = on
		m.render_priority = 5 if on else 0

func attack(secs: float) -> void:
	Net.tell("attack", [get_parent(), secs])
	if dead or Fx.off: return
	var len := ap.get_animation(clip("attack")).length
	tree.set("parameters/rate/scale", len / maxf(secs, 0.05))
	tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func animate(f: Fighter, dt: float) -> void:
	if Fx.off: tree.active = false; return
	rotation.y = lerp_angle(rotation.y, f.cmd.yaw, 1.0 - exp(-dt * 25.0))
	var v := Vector2(f.velocity.x, f.velocity.z).length()
	var frozen := f.has("stone") or f.has("stun")
	walk = move_toward(walk, clampf(v / 3.0, 0, 1) if f.grounded and not frozen else 0.15, dt * 8.0)
	tree.set("parameters/move/blend_amount", walk)
	tree.set("parameters/pace/scale", clampf(v / 4.2, 0.6, 2.2))
	tree.active = not frozen
	# lean into the movement, lie down when asleep
	var local := f.velocity.rotated(Vector3.UP, -f.cmd.yaw)
	var lean := Vector3(clampf(local.z, -9, 9) * 0.016, 0, clampf(-local.x, -9, 9) * 0.014)
	if f.has("sleep"): lean = Vector3(0.5, 0, 0.2)
	root.rotation = root.rotation.lerp(lean, 1.0 - exp(-dt * 10.0))
	if flash_t > 0.0:
		flash_t -= dt
		if flash_t <= 0.0: _tints()

func flash() -> void:
	if Fx.off: return
	if flash_t <= 0.0:
		for m in mats:
			m.emission_enabled = true; m.emission = Color(1, 0.35, 0.25); m.emission_energy_multiplier = 0.55
	flash_t = 0.09

func status(n: String, on: bool) -> void:
	if n == "hidden":
		for m in meshes: m.transparency = 0.0
		root.visible = not on or friendly
	if not TINTS.has(n): return
	if on: tint[n] = true
	else: tint.erase(n)
	_tints()

func _tints() -> void:
	var c = null
	for n in TINTS:
		if tint.has(n): c = TINTS[n]; break
	for m in mats:
		m.albedo_color = Color.WHITE if c == null else Color.WHITE.lerp(c, 0.65)
		m.emission_enabled = c != null
		if c != null: m.emission = c; m.emission_energy_multiplier = 0.25

func die(push: Vector3) -> void:
	dead = true
	tint.clear(); _tints()
	tree.active = false
	ap.play(clip("die"), 0.05, 1.3)
	var tw := create_tween()
	tw.tween_property(self, "position", Vector3(push.x, 0, push.z).limit_length(3.0) * 0.3, 0.5).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.6)
	tw.tween_property(self, "scale", Vector3(1, 0.02, 1), 0.4)
	tw.tween_callback(func(): visible = false)
	set_meta("tw", tw)

func revive() -> void:
	if has_meta("tw") and get_meta("tw") is Tween: (get_meta("tw") as Tween).kill()
	dead = false; visible = true; scale = Vector3.ONE; position = Vector3.ZERO
	ap.stop()
	tree.active = true
