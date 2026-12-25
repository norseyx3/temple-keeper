class_name Elbow extends RefCounted
## Arms are modelled straight. This gives them a joint: whatever lies below the elbow hangs on a forearm, and the pieces that cross it bend softly on two bones.
## The weapon stays a child of the arm, where the clips look for it, and is carried along with the forearm.
const STIFF := ["shield", "disc", "horn", "knife", "hound"]   # strapped on, never bent
const SOFT := 0.034        # how far above and below the joint the flesh gives way
static var made := {}      # mesh -> the same mesh fastened to the two bones
var arm: Node3D; var fore: Node3D; var bones: Skeleton3D; var held: Node3D
var at := Vector3.ZERO; var home := Vector3.ZERO
var straps := false        # a shield or the like is strapped to it
var bend := 0.0
var arm_q := Quaternion.IDENTITY; var held_q := Quaternion.IDENTITY; var posed := false

static func on(root: Node3D) -> Array[Elbow]:   # right, then left. Fewer for a model whose arms are not of this kind
	var all: Array[Elbow] = []
	for side in ["right", "left"]:
		var a := root.find_child("arm_" + side, true, false) as Node3D; if a == null: continue
		var hand := a.find_child("hand_%s_m" % side, false, false) as MeshInstance3D; if hand == null: continue
		var e := Elbow.new(); e.arm = a; e.held = a.find_child("weapon", false, false) as Node3D
		e.at = Vector3(0, (hand.position + hand.mesh.get_aabb().get_center()).y * 0.45, 0)
		if e.held: e.home = e.held.position
		e.fore = Node3D.new(); e.fore.name = "fore_" + side; e.fore.position = e.at
		e.bones = Skeleton3D.new(); e.bones.name = "bend_" + side
		for i in 2:
			e.bones.add_bone("b%d" % i); if i: e.bones.set_bone_parent(i, i - 1)
			var rest := Transform3D(Basis(), e.at if i else Vector3.ZERO); e.bones.set_bone_rest(i, rest); e.bones.set_bone_pose(i, rest)
		var skin := e.bones.create_skin_from_rest_transforms(); var soft := false
		for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", false, false):
			var b := m.transform * m.mesh.get_aabb(); var stiff := STIFF.any(func(s): return m.name.begins_with(s))
			if b.position.y > e.at.y - 0.012 or stiff and b.get_center().y > e.at.y: continue
			if m.name.begins_with("shield") or m.name.begins_with("disc") or m.name.begins_with("horn"): e.straps = true
			a.remove_child(m)
			if stiff or b.end.y < e.at.y + 0.012: m.position -= e.at; e.fore.add_child(m); continue
			if not made.has(m.mesh): made[m.mesh] = fasten(m.mesh, m.transform, e.at.y)
			m.mesh = made[m.mesh]; m.transform = Transform3D(); m.skin = skin; e.bones.add_child(m); soft = true; m.skeleton = NodePath("..")
		a.add_child(e.fore); a.add_child(e.bones)
		if soft: all.append(e)
	return all

static func fasten(mesh: Mesh, lies: Transform3D, y: float) -> Mesh:
	var im := ImporterMesh.new()
	for i in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(i); var v: PackedVector3Array = lies * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array); var who := PackedInt32Array(); var much := PackedFloat32Array(); who.resize(v.size() * 4); much.resize(v.size() * 4)
		for k in v.size():
			var w := weight(v[k].y, y); who[k * 4 + 1] = 1; much[k * 4] = 1.0 - w; much[k * 4 + 1] = w
		a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_BONES] = who; a[Mesh.ARRAY_WEIGHTS] = much
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, mesh.surface_get_material(i))
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

static func weight(at_y: float, y: float) -> float: return smoothstep(y + SOFT, y - SOFT, at_y)

static func gather(parent: Node) -> Node:   # shadow and outline take the whole arm as one piece, on its two bones
	if parent.name.begins_with("arm_") or parent.name.begins_with("fore_"):
		var a := parent if parent.name.begins_with("arm_") else parent.get_parent()
		for c in a.get_children(): if c is Skeleton3D: return c
	return parent

## Folds the arm by so much. The shoulder gives back a share of it, so the hand stays about where the clip wants it, and the weapon keeps its slant.
func pose(much: float, share := 0.4) -> void:
	bend = much; arm_q = arm.quaternion; arm.quaternion = arm_q * Quaternion(Vector3.RIGHT, -much * share)
	fore.quaternion = Quaternion(Vector3.RIGHT, much); bones.set_bone_pose_rotation(1, fore.quaternion)
	if held: held_q = held.quaternion; held.position = at + fore.quaternion * (home - at); held.quaternion = Quaternion(Vector3.RIGHT, much * share) * held_q
	posed = true

func undo() -> void:   # before the clips move the arm again
	if not posed: return
	posed = false; arm.quaternion = arm_q
	if held: held.quaternion = held_q

func follow() -> void: bones.set_bone_pose_rotation(1, fore.quaternion)   # when something else swings the forearm
