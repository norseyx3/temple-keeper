class_name Unit
extends Node3D
## Anything that walks the grid: Acolytes, Zeus, and later followers and enemies.

signal died(unit: Unit)

var map: GameMap
var speed := 3.0
var path: Array[Vector3] = []

# Combat
var faction := 0          # 0 = yours, 1 = the rival faith
var max_hp := 100.0
var hp := 100.0
var damage := 10.0        # per hit
var attack_range := 1.3   # tiles
var attack_cooldown := 1.0
var dead := false
var stunned := 0.0        # seconds left
var favor := 0.0          # seconds of Divine Favor left
var prodded := 0.0        # seconds of Divine Prod left
var possessed := false    # the player is steering this unit (Possess power)
var _walk_t := 0.0        # waddle phase while walking
var _walked := false      # moved since the last tick_status
var _lunge := 0.0         # 1 -> 0 after an attack: a quick forward lean
var _attack_timer := 0.0
var _hp_bar: MeshInstance3D
static var show_all_bars := false   # held Alt, or the option (v0.4.249)
var last_blow := 0.0
var last_hit_from := Vector3.INF
var _knock := Vector3.ZERO   # sideways shove from a heavy blow, fades fast
var _hp_mat: StandardMaterial3D
var _bar_height := 1.2
# Hya's 3D model, when art/models/<model_name()>.glb exists (v0.4.179)
var model: Node3D = null
var _anim: AnimationPlayer = null
var _rest := {}   # model part -> its transform at load (Skeleton3D -> "skeleton")
var _clips := {}          # idle/walk/work/attack/die -> clip name in the file
var _clip := ""
var _shapes: Node3D = null   # the code-built shapes, hidden while a model shows
var _model_base := Transform3D.IDENTITY   # the model's own transform, for work poses laid on top (v0.4.345)


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE   # freezes when the game is paused
	ready.connect(apply_model, CONNECT_ONE_SHOT)   # after the subclass built its shapes
	ready.connect(_make_blob_shadow, CONNECT_ONE_SHOT)

## A soft dark blob on the floor under every unit (v0.4.385). Torchlight casts no shadows,
## so this keeps units standing on the ground; under a held unit it marks where it will land.
static var _blob_mesh: PlaneMesh = null
var _blob: MeshInstance3D = null

func _make_blob_shadow() -> void:
	if _blob_mesh == null:
		var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
		for y in 12:
			for x in 12:
				var d := Vector2(x - 5.5, y - 5.5).length() / 6.0
				img.set_pixel(x, y, Color(0, 0, 0, 0.72 if d < 0.6 else (0.5 if d < 0.9 else 0.0)))   # stepped, pixel-art edge
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.albedo_color = Color(1, 1, 1, 1)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_blob_mesh = PlaneMesh.new()
		_blob_mesh.size = Vector2(0.85, 0.85)
		_blob_mesh.material = m
	_blob = MeshInstance3D.new()
	_blob.mesh = _blob_mesh
	_blob.top_level = true
	_blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_blob)
	set_physics_process(true)
	_physics_process(0.0)

func _physics_process(_delta: float) -> void:
	if _blob == null:
		return
	var p := global_position
	var lift := maxf(0.0, p.y)
	_blob.visible = visible and lift < 4.0
	_blob.global_position = Vector3(p.x, 0.03, p.z)
	var k := clampf(1.0 - lift * 0.18, 0.45, 1.0) * scale.x
	_blob.scale = Vector3(k, 1.0, k)

func model_name() -> String:
	## The file this unit looks for in art/models/. Subclasses name their kind.
	return ""

func is_working() -> bool:
	## Plays the model's "work" clip. Subclasses say when they dig, pray, drill...
	return false

func apply_model() -> void:
	## Swaps the code-built shapes for Hya's model. Health bars, the mood orb, carried gold
	## and selection rings (meta "keep") stay.
	var n := model_name()
	if n == "" or not Models.has(n):
		return
	model = Models.instance(n)
	_shapes = Node3D.new()
	_shapes.name = "CodeShapes"
	_shapes.visible = false
	add_child(_shapes)
	for c in get_children():
		if c is MeshInstance3D and c != _hp_bar and not c.has_meta("keep"):
			c.reparent(_shapes, false)
	add_child(model)
	_model_base = model.transform
	_anim = Models.find_player(model)
	_clips = Models.anim_names(_anim)
	# glTF has no loop flag: idle, walk and work loop; attack and die play once (v0.4.220).
	for a in ["idle", "walk", "work"]:
		if _clips.has(a):
			_anim.get_animation(_clips[a]).loop_mode = Animation.LOOP_LINEAR
	# Each part's rest pose, so a clip that doesn't move a part puts it back (v0.4.220).
	_rest.clear()
	var todo: Array = model.get_children()
	while not todo.is_empty():
		var part: Node = todo.pop_back()
		if part is Node3D:
			_rest[part] = part.transform
		if part is Skeleton3D:
			_rest[part] = "skeleton"
		todo.append_array(part.get_children())
	_add_reset_clip()
	_play("idle")

## A RESET clip holding every part's rest pose (v0.4.222). Godot uses it for any part the
## playing clip doesn't animate, so parts blend back to rest smoothly instead of snapping,
## and a part a clip doesn't move never jumps to zero.
func _add_reset_clip() -> void:
	if _anim != null: _anim.deterministic = true
	if _anim == null or _anim.has_animation("RESET"):
		return
	var root: Node = _anim.get_node(_anim.root_node)
	var reset := Animation.new()
	reset.length = 0.001
	for part in _rest:
		if not (part is Node3D) or part is Skeleton3D or not is_instance_valid(part):
			continue
		var path := NodePath(String(root.get_path_to(part)))
		var t: Transform3D = _rest[part]
		var i := reset.add_track(Animation.TYPE_POSITION_3D)
		reset.track_set_path(i, path)
		reset.position_track_insert_key(i, 0.0, t.origin)
		i = reset.add_track(Animation.TYPE_ROTATION_3D)
		reset.track_set_path(i, path)
		reset.rotation_track_insert_key(i, 0.0, t.basis.get_rotation_quaternion())
		i = reset.add_track(Animation.TYPE_SCALE_3D)
		reset.track_set_path(i, path)
		reset.scale_track_insert_key(i, 0.0, t.basis.get_scale())
	var lib: AnimationLibrary
	if _anim.has_animation_library(""):
		lib = _anim.get_animation_library("")
	else:
		lib = AnimationLibrary.new()
		_anim.add_animation_library("", lib)
	lib.add_animation("RESET", reset)
	_anim.deterministic = true

func _play(a: String, restart := false) -> void:
	if _anim == null or not _clips.has(a):
		return
	if _clip == a and not restart:
		return
	_clip = a
	for n in _rest:
		if n is Skeleton3D and is_instance_valid(n):
			n.reset_bone_poses()   # bones: the RESET clip covers plain parts
	_anim.play(_clips[a], 0.25)   # a quarter-second blend between clips (v0.4.222, smoother)

func _tick_model() -> void:
	if _anim == null:
		return
	if dead:
		_play("die")
	elif _lunge > 0.6 and _clips.has("attack"):
		if _clip != "attack":
			_play("attack", true)
	elif _clip == "attack" and _anim.is_playing() and not _walked:
		pass   # let the whole swing play out unless the unit walks off (v0.4.222)
	elif _walked:
		_play("walk")
	elif is_working():
		var wc := work_clip()
		_play(wc if _clips.has(wc) else fallback_clip(wc))
	else:
		_play("idle")

## Which clip shows the current job: "work" by default. Acolytes ask for claim/steal/fortify (v0.4.345).
func work_clip() -> String:
	return "work"

## The clip to play when the model has no clip of that name.
func fallback_clip(_wanted: String) -> String:
	return "work"

func set_stats(hp_: float, damage_: float, range_: float, cooldown_: float) -> void:
	# Calmer fights (v0.4.316): everyone is a bit tougher and swings a bit slower, so fights
	# last longer and are easier to follow, like Dungeon Keeper.
	max_hp = hp_ * Config.HP_PACE
	hp = max_hp
	damage = damage_
	attack_range = range_
	attack_cooldown = cooldown_ * Config.SWING_PACE

func take_damage(n: float, _from: Unit = null) -> void:
	if dead:
		return
	if faction == 0 and map and map.is_owned(cell()):
		n *= Config.HOME_DEFENSE
	if self == Zeus.instance and Blessings.has("aegis"):
		n *= 0.75
	if self == Zeus.instance and n > 0.0:
		n = Zeus.instance.meat_shield(n)   # a follower beside Zeus takes part of the blow (v0.4.313)
	n *= damage_taken_mult()
	hp = maxf(0.0, hp - n)
	last_blow = n   # for the ragdoll: how hard the final blow was (v0.4.221)
	last_hit_from = _from.position if _from != null and is_instance_valid(_from) else Vector3.INF
	# Hit reaction (v0.4.228): a heavy blow shoves the unit back a little.
	if last_hit_from != Vector3.INF and hp > 0.0 and Settings.ragdolls:
		var away := position - last_hit_from
		away.y = 0.0
		var k := clampf(n / maxf(1.0, max_hp), 0.0, 0.5)
		if away.length() > 0.01 and k > 0.08:
			_knock = away.normalized() * Config.KNOCKBACK * k
	if faction == 0 and _from != null and is_instance_valid(_from) and _from.faction != 0 and not _from.dead:
		var g = get("game")
		if g != null and g.has_method("call_for_help"):
			g.call_for_help(self, _from)
	_update_hp_bar()
	if visible and n >= 1.0 and hp > 0.0:
		Sfx.unit(self, "hurt", "", -8.0)
	if visible and n >= 1.0 and last_hit_from != Vector3.INF:
		var dir := position - last_hit_from
		dir.y = 0.0
		Effects.hit(get_parent(), position + Vector3(0, 0.55, 0), clampf(n / maxf(1.0, max_hp), 0.0, 1.0), dir.normalized() if dir.length() > 0.01 else Vector3.ZERO)
	if visible and n >= 1.0 and not get("petrified"):   # no "1000000" over a Gorgon's statue (v0.4.278)
		var col := Color(1.0, 0.35, 0.3) if faction == 0 else Color(1.0, 0.95, 0.85)
		Effects.pop(get_parent(), position + Vector3(0, 1.2, 0), str(roundi(n)), col)
	if hp <= 0.0:
		die()
		if _from != null and _from == Zeus.instance and faction != 0:
			Zeus.instance.on_kill(self)
		elif _from is Follower and is_instance_valid(_from) and faction != 0:
			_from.kills += 1

func damage_taken_mult() -> float:
	return 1.0   # followers override this (Hoplite phalanx)

func heal(n: float) -> void:
	if dead:
		return
	var before := hp
	hp = minf(max_hp, hp + n)
	_update_hp_bar()
	if visible and hp - before >= 5.0:
		Effects.pop(get_parent(), position + Vector3(0, 1.2, 0), "+%d" % roundi(hp - before), Color(0.5, 1.0, 0.5))

func die() -> void:
	dead = true
	path.clear()
	died.emit(self)

func strength() -> float:
	## Damage and work multiplier: Divine Favor, and Zeus's presence nearby.
	var s := Config.FAVOR_BOOST if favor > 0.0 else 1.0
	if prodded > 0.0:
		s *= Config.PROD_BOOST
	if possessed:
		s *= Config.POSSESS_BOOST
	if self is Follower and Blessings.has("bronze"):
		s *= 1.15
	var z := Zeus.instance
	if faction == 0 and z != null and z != self and is_instance_valid(z) and not z.dead \
			and position.distance_to(z.position) <= Config.ZEUS_AURA_RADIUS:
		s *= Config.ZEUS_PRESENCE_BOOST
	return s

func tick_status(delta: float) -> void:
	# Simple life: a side-to-side waddle when walking and a lean into each blow.
	_tick_model()
	if _knock != Vector3.ZERO:
		var next := position + _knock * delta
		if map == null or Tiles.is_walkable(map.get_tile(GameMap.world_to_cell(next))):
			position = next
		_knock = _knock.move_toward(Vector3.ZERO, delta * Config.KNOCKBACK * 4.0)
	if not _walked or _clips.has("walk"):
		rotation.z = move_toward(rotation.z, 0.0, delta * 1.5)
	_walked = false
	if _lunge > 0.0:
		_lunge = maxf(0.0, _lunge - delta * 5.0)
		rotation.x = 0.0 if _clips.has("attack") else 0.32 * sin(_lunge * PI)
	stunned = maxf(0.0, stunned - delta)
	favor = maxf(0.0, favor - delta)
	prodded = maxf(0.0, prodded - delta)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_tick_hazard(delta)

var _hazard_t := 0.0

## Biome hazards (v0.4.199): standing beside lava scorches anyone, a little each second.
func _tick_hazard(delta: float) -> void:
	if map == null or dead or not Biomes.no_swim():
		return
	_hazard_t += delta
	if _hazard_t < 1.0:
		return
	_hazard_t -= 1.0
	if near_lava():
		take_damage(max_hp * Config.LAVA_BURN)

func near_lava() -> bool:
	var c := cell()
	for d in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if map.get_tile(c + d) == Tiles.WATER:
			return true
	return false

## On frozen lakes everyone slides along faster.
func _ice_boost() -> float:
	if map != null and Biomes.frozen() and map.get_tile(cell()) == Tiles.WATER:
		return Config.ICE_SLIDE
	return 1.0

func can_attack(target: Unit) -> bool:
	return target != null and is_instance_valid(target) and not target.dead and _attack_timer <= 0.0 \
		and stunned <= 0.0 and position.distance_to(target.position) <= attack_range

func attack(target: Unit) -> void:
	_attack_timer = attack_cooldown
	_lunge = 1.0
	var to := target.position - position
	rotation.y = atan2(to.x, to.z)
	target.take_damage(damage * strength(), self)
	Sfx.unit(self, "attack", "hit", -6.0)

func _update_hp_bar() -> void:
	if not _hp_bar:
		return
	var f := hp / max_hp
	_hp_bar.visible = (f < 0.999 or show_all_bars) and not dead
	_hp_bar.scale.x = maxf(0.02, f)
	if Settings.colorblind:   # orange (hurt) to blue (healthy), no red/green (v0.4.259)
		_hp_mat.albedo_color = Color(1.0, 0.55, 0.0).lerp(Color(0.25, 0.6, 1.0), f)
	else:
		_hp_mat.albedo_color = Color(0.9, 0.2, 0.15).lerp(Color(0.3, 0.9, 0.3), f)

func _make_hp_bar(height: float) -> void:
	_hp_bar = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.6, 0.07)
	_hp_mat = StandardMaterial3D.new()
	_hp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hp_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_mat.no_depth_test = true
	q.material = _hp_mat
	_hp_bar.mesh = q
	_hp_bar.position.y = height
	_hp_bar.visible = show_all_bars
	add_child(_hp_bar)


## A happy little hop or three, when you win (v0.4.272).
func cheer() -> void:
	var n: Node3D = model if model != null and model.visible else _shapes
	if n == null or dead or not is_inside_tree():
		return
	var base := n.position.y
	var tw := create_tween()
	tw.tween_interval(randf_range(0.0, 0.5))
	for i in 3:
		tw.tween_property(n, "position:y", base + 0.35, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(n, "position:y", base, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_interval(randf_range(0.15, 0.5))

func cell() -> Vector2i:
	return GameMap.world_to_cell(position)

func walk_to(c: Vector2i) -> bool:
	## Returns false when there is no route.
	if c == cell():
		path.clear()
		return true
	path = map.find_path(cell(), c)
	return not path.is_empty()

func is_moving() -> bool:
	return not path.is_empty()

func step_along_path(delta: float) -> void:
	if path.is_empty() or stunned > 0.0:
		return
	var target: Vector3 = path[0]
	var to := Vector3(target.x - position.x, 0, target.z - position.z)
	var dist := to.length()
	var travel := speed * Config.MOVE_PACE * delta * Biomes.mod("move") * _ice_boost() * (Config.FAVOR_SPEED if favor > 0.0 else 1.0) * (Config.PROD_SPEED if prodded > 0.0 else 1.0)
	if dist > 0.001:
		rotation.y = atan2(to.x, to.z)
	walk_anim(delta)
	if dist <= travel:
		position = Vector3(target.x, position.y, target.z)
		path.pop_front()
	else:
		position += to / dist * travel

func walk_anim(delta: float) -> void:
	_walked = true
	var before := floori(_walk_t / PI)
	_walk_t += delta * speed * 4.5
	if floori(_walk_t / PI) != before and visible:
		Sfx.step(position)   # a footfall every half stride (v0.4.369)
	if not _clips.has("walk"):   # a model with a walk clip walks properly instead
		rotation.z = sin(_walk_t) * 0.09

func picked_up() -> void:
	path.clear()
	set_process(false)

func dropped(at: Vector3) -> void:
	position = at
	rotation.x = 0.0   # stop dangling (v0.4.365)
	rotation.z = 0.0
	set_process(true)

func add_body(color: Color, radius: float, body_height: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = radius
	cap.height = body_height
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	cap.material = m
	mi.mesh = cap
	mi.position.y = body_height * 0.5
	add_child(mi)
	# A small nose so you can see which way it faces.
	var nose := MeshInstance3D.new()
	var nb := BoxMesh.new()
	nb.size = Vector3(radius * 0.6, radius * 0.4, radius * 0.6)
	nb.material = m
	nose.mesh = nb
	nose.position = Vector3(0, body_height * 0.75, radius)
	add_child(nose)
	_make_hp_bar(body_height + 0.35)
	return mi

# ---------- simple gear on top of the capsule bodies (v0.4.14) ----------

func add_part(mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO, metal := false) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if metal:
		m.metallic = 0.7
		m.roughness = 0.35
	mesh.set("material", m)   # all the primitive meshes used here have a material slot
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot
	add_child(mi)
	return mi

static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

static func cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	return c

static func sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	return m

static func prism(size: Vector3) -> PrismMesh:
	var p := PrismMesh.new()
	p.size = size
	return p
