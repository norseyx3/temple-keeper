class_name Cloak extends RefCounted
## A cloak bends along its whole length instead of folding at one hinge. The model's two halves become one cloth on a chain of five bones,
## and each bone is drawn towards where the wind would hold it: the top follows the shoulders, the hem comes late.
const BONES := 5
static var made := {}      # mesh -> the same mesh fastened to the bones, by [mesh, how it lies]
var bones: Skeleton3D
var long := 1.0
var pitch := Hands.Spring.new(BONES, 70.0, 0.42)
var roll := Hands.Spring.new(BONES, 60.0, 0.45)

static func on(cape: Node3D) -> Cloak:   # null when there is nothing to bend
	var of: Array[MeshInstance3D] = []; var low := 0.0; var back := 0.0
	for m: MeshInstance3D in cape.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.mesh is ArrayMesh and m.mesh.get_blend_shape_count() > 0: continue
		of.append(m); var b := _lies(m, cape) * m.mesh.get_aabb(); low = minf(low, b.position.y); back = maxf(back, b.get_center().z)
	if of.is_empty() or low > -0.1: return null
	var c := Cloak.new(); c.long = -low; var s := Skeleton3D.new(); c.bones = s; cape.add_child(s)
	for i in BONES:
		s.add_bone("b%d" % i); if i: s.set_bone_parent(i, i - 1)
		var at := Transform3D(Basis(), Vector3(0, low / BONES, back / BONES) if i else Vector3.ZERO); s.set_bone_rest(i, at); s.set_bone_pose(i, at)
	var skin := s.create_skin_from_rest_transforms()
	for m in of:
		var lies := _lies(m, cape); var key := [m.mesh, lies]
		if not made.has(key): made[key] = _fasten(m.mesh, lies, c.long)
		var paint := []
		for i in m.get_surface_override_material_count(): paint.append(m.get_surface_override_material(i))
		m.get_parent().remove_child(m); s.add_child(m); m.transform = Transform3D(); m.mesh = made[key]; m.skin = skin; m.skeleton = m.get_path_to(s)
		for i in paint.size(): m.set_surface_override_material(i, paint[i])
	return c

static func _lies(m: Node3D, cape: Node3D) -> Transform3D:
	var t := Transform3D(); var n := m
	while n != cape: t = Transform3D(Basis(), n.position) * t if n != m else n.transform; n = n.get_parent()   # the tip hangs straight when it is made
	return t

static func _fasten(mesh: Mesh, lies: Transform3D, long_: float) -> Mesh:
	var im := ImporterMesh.new()
	for i in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(i); var at: PackedVector3Array = lies * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array); var who := PackedInt32Array(); var much := PackedFloat32Array(); who.resize(at.size() * 4); much.resize(at.size() * 4)
		for k in at.size():
			var t := clampf(-at[k].y / long_ * BONES - 0.5, 0.0, BONES - 1.0); var j := mini(int(t), BONES - 2); var w := t - j; w = w * w * (3.0 - 2.0 * w)
			who[k * 4] = j; who[k * 4 + 1] = j + 1; much[k * 4] = 1.0 - w; much[k * 4 + 1] = w
		a[Mesh.ARRAY_VERTEX] = at; a[Mesh.ARRAY_BONES] = who; a[Mesh.ARRAY_WEIGHTS] = much
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, mesh.surface_get_material(i))
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

func run(dt: float, flow: Vector3, stride: float, walk: float, t: float) -> void:   # flow: how fast the body moves, seen from itself
	var wind := clampf(-flow.z / 6.0, -0.35, 2.2); var fall := clampf(-flow.y / 9.0, -0.35, 1.3); var speed := clampf(Vector2(flow.x, flow.z).length() / 6.0, 0.0, 1.6)
	for i in BONES:
		var u := float(i) / (BONES - 1)
		var hold := 0.05 + 0.35 * (1.0 - exp(-maxf(wind, 0.0) * 1.1)) * (0.62 + 0.75 * u - 0.55 * u * u) * 1.35 + minf(wind, 0.0) * 0.12 + maxf(fall, 0.0) * (0.45 + 0.75 * u) + minf(fall, 0.0) * 0.12
		hold += sin(t * 8.5 - u * 3.4) * (0.012 + 0.10 * minf(speed, 1.0) * u) + sin(t * 1.7 - u * 1.8) * 0.02   # ripples run down the cloth
		pitch.goal[i] = clampf(hold, -0.06, 1.5); roll.goal[i] = clampf(-flow.x * 0.045, -0.4, 0.4) * (0.7 + 0.5 * u) + stride * 0.10 * (1.0 + u) + sin(t * 6.0 - u * 2.6) * 0.05 * minf(speed, 1.0) * u * walk
	pitch.run(dt); roll.run(dt)
	var was_p := 0.0; var was_r := 0.0
	for i in BONES:
		var p := clampf(pitch.x[i], -0.08, 1.6); bones.set_bone_pose_rotation(i, Quaternion.from_euler(Vector3(-(p - was_p), 0, roll.x[i] - was_r))); was_p = p; was_r = roll.x[i]
