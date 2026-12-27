class_name Ragdoll
extends Node3D
## Ragdoll deaths (v0.4.221, Hya): when a unit dies, a copy of its body is flung and tumbles,
## harder the bigger the final blow was compared to the unit's health. A light tap makes it
## crumple where it stands; a huge hit (Lightning, a Cyclops, a Tidewyrm) sends it flying,
## bouncing off walls and the floor. Blockbench models (parts named head, arm_*, leg_*) also
## flop their limbs, which then settle splayed out. The body lies still for a while, sinks
## into the floor and is removed. Simulated by hand (no physics engine), so it's cheap and
## the same on every machine.

const LIMBS := ["head", "arm_right", "arm_left", "leg_right", "leg_left"]
static var alive: Array = []

var vel := Vector3.ZERO
var tilt := 0.0          # how far the body has turned over, radians, around tilt_axis
var spin := 0.0          # radians per second
var tilt_axis := Vector3.RIGHT
var centre := 0.5        # height of the body's middle above its feet
var thick := 0.15        # half the body's thickness when lying down
var map = null
var rest_left := Config.RAGDOLL_REST
var sink := 0.0
var _body: Node3D
var _limbs := {}         # part -> [angular velocity Vector3, settle rotation Vector3]
var _yaw := 0.0
var _landed := false
var game = null
var faction := 0
var _bowled := {}       # units already knocked down by this body
var _start := Vector3.ZERO
var _far_checked := false


## Power 0..1+: the final blow over the unit's maximum health.
static func power_of(u) -> float:
	return clampf(u.last_blow / maxf(1.0, u.max_hp), 0.0, 1.5)


static func spawn(u, parent: Node) -> Ragdoll:
	if u == null or not u.visible or parent == null:
		return null
	if u.get("petrified"):
		statue(u, parent)
		return null
	if not Config.RAGDOLLS or not Settings.ragdolls:
		return _still(u, parent)
	var r := Ragdoll.new()
	r.map = u.map
	r.game = u.get("game")
	r.faction = u.faction
	var body := Node3D.new()
	body.name = "Body"
	var src: Array = []
	if u.model != null and is_instance_valid(u.model):
		src.append(u.model)
	else:
		for c in u.get_children():
			if c is MeshInstance3D and c != u._hp_bar and not c.has_meta("keep") and c.visible:
				src.append(c)
		if u._shapes != null and is_instance_valid(u._shapes):
			for c in u._shapes.get_children():
				if c is MeshInstance3D:
					src.append(c)
	if src.is_empty():
		r.free()
		return null
	var h := _height(u, src)
	r.centre = maxf(0.25, h * 0.5)
	r.thick = clampf(h * 0.14, 0.08, 0.5)
	for s in src:
		var d: Node = s.duplicate()
		for p in _find_all(d, "AnimationPlayer"):
			p.get_parent().remove_child(p)
			p.free()
		if d is Node3D:
			(d as Node3D).position = (s as Node3D).position - Vector3(0, r.centre, 0)
		body.add_child(d)
	r.add_child(body)
	r._body = body
	r.position = u.position + Vector3(0, r.centre, 0)
	r._yaw = u.rotation.y
	r.rotation.y = r._yaw
	# Thrown away from whoever struck the blow, or backwards if we don't know.
	var away := Vector3(sin(u.rotation.y), 0, cos(u.rotation.y)) * -1.0
	if u.last_hit_from != Vector3.INF:
		var d2: Vector3 = u.position - u.last_hit_from
		d2.y = 0.0
		if d2.length() > 0.01:
			away = d2.normalized()
	var k := power_of(u)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash(u.get_instance_id())
	r.vel = away * (Config.RAGDOLL_PUSH * k + rnd.randf_range(0.0, 0.3)) \
		+ Vector3(0, Config.RAGDOLL_LIFT * k, 0)
	# Tip over away from the hit: turn around the axis across the throw.
	var axis_world := Vector3.UP.cross(away).normalized()
	if axis_world == Vector3.ZERO:
		axis_world = Vector3.RIGHT
	r.tilt_axis = (Basis(Vector3.UP, r._yaw).inverse() * axis_world).normalized()
	r.spin = 2.5 + Config.RAGDOLL_SPIN * k * rnd.randf_range(0.7, 1.3)
	# Limbs flail, harder with a bigger hit, then settle splayed.
	for limb in LIMBS:
		for part in _find_named(body, limb):
			var side := -1.0 if limb.ends_with("left") else 1.0
			var settle := Vector3.ZERO
			if limb.begins_with("arm"):
				settle = Vector3(rnd.randf_range(-0.6, 0.6), 0, side * rnd.randf_range(0.9, 1.5))
			elif limb.begins_with("leg"):
				settle = Vector3(rnd.randf_range(-0.3, 0.3), 0, side * rnd.randf_range(0.15, 0.45))
			else:
				settle = Vector3(rnd.randf_range(-0.4, 0.4), rnd.randf_range(-0.6, 0.6), 0)
			var flail := Vector3(rnd.randf_range(-1, 1), rnd.randf_range(-1, 1), rnd.randf_range(-1, 1)) * (3.0 + 14.0 * k)
			r._limbs[part] = [flail, part.rotation + settle]
	r._start = r.position
	parent.add_child(r)
	alive.append(r)
	while alive.size() > Config.RAGDOLL_MAX:
		var old = alive.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	return r


var still := false   # Ragdolls off: the model plays its own die clip where it fell


## With Ragdolls off, a model with a `die` clip plays it in place, lies there, then sinks.
static var statues: Array = []
const MAX_STATUES := 24

## A Tidecaller turned to stone by the Gorgon's Gaze stays where it stood, as a grey
## statue (v0.4.278). art/effects/stone.png textures it if Hya draws one.
static func statue(u, parent: Node) -> Node3D:
	var src: Array = []
	if u.model != null and is_instance_valid(u.model):
		src.append(u.model)
	else:
		for c in u.get_children():
			if c is MeshInstance3D and c != u._hp_bar and not c.has_meta("keep") and c.visible:
				src.append(c)
		if u._shapes != null and is_instance_valid(u._shapes):
			for c in u._shapes.get_children():
				if c is MeshInstance3D:
					src.append(c)
	if src.is_empty():
		return null
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.85, 0.84, 0.8)
	stone.roughness = 0.95
	var pic := Effects.fx_tex("stone")
	if pic:
		stone.albedo_texture = pic
		stone.albedo_color = Color.WHITE
		stone.uv1_triplanar = true
		stone.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	else:
		TileArt.grit(stone, true)
	var root := Node3D.new()
	root.name = "Statue"
	for s in src:
		var d: Node = s.duplicate()
		for p in _find_all(d, "AnimationPlayer"):
			p.get_parent().remove_child(p)
			p.free()
		for m in _find_all(d, "MeshInstance3D") + ([d] if d is MeshInstance3D else []):
			(m as MeshInstance3D).material_override = stone
		root.add_child(d)
	root.position = u.position
	root.rotation.y = u.rotation.y
	parent.add_child(root)
	statues.append(root)
	while statues.size() > MAX_STATUES:
		var old = statues.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	return root

static func _still(u, parent: Node) -> Ragdoll:
	if u.model == null or not is_instance_valid(u.model) or not u._clips.has("die"):
		return null
	var r := Ragdoll.new()
	r.still = true
	r.rest_left = 4.0
	var d: Node3D = u.model.duplicate()
	r.add_child(d)
	r._body = d
	r.position = u.position
	r.rotation.y = u.rotation.y
	parent.add_child(r)
	var p := Models.find_player(d)
	if p:
		p.play(u._clips["die"])
	alive.append(r)
	return r


func _physics_process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	if still and sink <= 0.0:
		rest_left -= delta
		if rest_left > 0.0:
			return
	if sink > 0.0 or rest_left <= 0.0:
		sink += delta
		position.y -= delta * 0.4
		if sink > 1.6:
			alive.erase(self)
			queue_free()
		return
	vel.y -= 9.8 * delta
	var next := position + vel * delta
	# Walls and rock stop the flight; the body bounces back off them.
	if map != null:
		var c: Vector2i = GameMap.world_to_cell(Vector3(next.x, 0, next.z))
		if not Tiles.is_walkable(map.get_tile(c)):
			var here: Vector2i = GameMap.world_to_cell(position)
			if c.x != here.x:
				vel.x *= -0.35
			if c.y != here.y:
				vel.z *= -0.35
			spin *= 0.6
			next = position + Vector3(0, vel.y * delta, 0)
	position = next
	_bowl()
	tilt += spin * delta
	var floor_y := thick + (centre - thick) * absf(cos(tilt))
	if position.y <= floor_y:
		position.y = floor_y
		if vel.y < -1.2:
			vel.y *= -0.3   # bounce
			vel.x *= 0.6
			vel.z *= 0.6
			spin *= 0.6
		else:
			vel.y = 0.0
			vel.x = move_toward(vel.x, 0.0, delta * 6.0)
			vel.z = move_toward(vel.z, 0.0, delta * 6.0)
			_landed = true
			if not _far_checked:
				_far_checked = true
				var flown := Vector2(position.x - _start.x, position.z - _start.z).length()
				if faction != 0 and game != null and flown >= 6.0:
					Achievements.unlock("far_flung", game)
	if _landed:
		# Roll to rest flat on the back or front, whichever is nearer.
		var target := PI / 2.0 + roundf((tilt - PI / 2.0) / PI) * PI
		spin = lerpf(spin, (target - tilt) * 6.0, minf(1.0, delta * 5.0))
		if absf(target - tilt) < 0.02 and Vector2(vel.x, vel.z).length() < 0.05:
			rest_left -= delta
	_body.transform.basis = Basis(tilt_axis, tilt)
	for part in _limbs:
		if not is_instance_valid(part):
			continue
		var l: Array = _limbs[part]
		part.rotation += l[0] * delta
		l[0] = l[0] * maxf(0.0, 1.0 - delta * 3.0)
		if _landed:
			part.rotation = part.rotation.lerp(l[1], minf(1.0, delta * 4.0))


## How tall the body is, from its meshes' boxes in the unit's own space.
## A body flying fast knocks over its own side's units in its path (v0.4.226): they're
## stunned for a moment and take a little damage, more the faster it's going.
func _bowl() -> void:
	var speed := Vector2(vel.x, vel.z).length()
	if game == null or speed < Config.RAGDOLL_BOWL_SPEED:
		return
	var pool: Array = []
	if faction == 0:
		pool = game.followers + game.acolytes
	else:
		pool = game.enemies.duplicate()
	for v in pool:
		if not is_instance_valid(v) or v.dead or _bowled.has(v):
			continue
		var d: Vector3 = v.position - position
		d.y = 0.0
		if d.length() < 0.6:
			_bowled[v] = true
			v.stunned = maxf(v.stunned, Config.RAGDOLL_BOWL_STUN)
			v.take_damage(Config.RAGDOLL_BOWL_DAMAGE * speed)
			vel *= 0.7
			if faction != 0 and _bowled.size() >= 3:
				Achievements.unlock("strike", game)


static func _height(u: Node3D, src: Array) -> float:
	var top := 0.4
	var inv := u.global_transform.affine_inverse()
	var todo := src.duplicate()
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		if n is MeshInstance3D and n.mesh != null:
			var box: AABB = (inv * (n as MeshInstance3D).global_transform) * (n as MeshInstance3D).get_aabb()
			top = maxf(top, box.end.y)
		todo.append_array(n.get_children())
	return minf(top, 4.0)


static func _find_named(n: Node, part_name: String) -> Array:
	var out := []
	for c in n.get_children():
		if String(c.name).to_lower() == part_name and c is Node3D:
			out.append(c)
		out.append_array(_find_named(c, part_name))
	return out


static func _find_all(n: Node, cls: String) -> Array:
	var out := []
	for c in n.get_children():
		if c.is_class(cls):
			out.append(c)
		out.append_array(_find_all(c, cls))
	return out
