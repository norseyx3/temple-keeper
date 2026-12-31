class_name Eyes
extends MeshInstance3D
## The eyes tools/models/sculpt.py gives a champion, taken off the head so that they can blink, squeeze shut and open wide.
const STRIP := 8.0            # rows of paint under the picture that belong to the eyes (sculpt.py)
static var cut := {}          # head mesh -> [head without eyes, eyes, their middle]
var next := randf_range(0.5, 4.0); var t := 9.0; var lid := 1.0; var wince := 0.0; var wide := 0.0
var still := false; var shut := false; var narrow := 0.0   # fallen or asleep; 0 to 1, how much they are screwed up

static func open(root: Node) -> Eyes:   # finds them on whichever part carries the face; null for art without them
	for n in ["face_m", "head_m", "own_head_m", "skull_m"]:
		var m := root.find_child(n, true, false) as MeshInstance3D
		if m == null: continue
		var src := m.mesh
		if not cut.has(src): cut[src] = _part(src)
		if cut[src].is_empty(): continue
		var e := Eyes.new(); e.name = "eyes"; e.mesh = cut[src][1]; e.position = cut[src][2]; m.mesh = cut[src][0]; m.add_child(e); return e
	return null

static func _part(src: Mesh) -> Array:
	if src.get_surface_count() != 1 or src.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR == 0: return []
	var mat := src.surface_get_material(0) as StandardMaterial3D
	if mat == null or mat.albedo_texture == null: return []
	var from := 1.0 - (STRIP - 1.0) / mat.albedo_texture.get_height(); var a := src.surface_get_arrays(0); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var skin := PackedInt32Array(); var eye := PackedInt32Array(); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var box := AABB(); var first := true
	for i in range(0, ix.size(), 3):
		if uv[ix[i]].y < from or uv[ix[i + 1]].y < from or uv[ix[i + 2]].y < from or uv[ix[i]].x > 0.625:   # brows and mouth stay on the face
			skin.append_array([ix[i], ix[i + 1], ix[i + 2]]); continue
		for k in 3:
			eye.append(ix[i + k])
			if first: box = AABB(at[ix[i]], Vector3.ZERO); first = false
			box = box.expand(at[ix[i + k]])
	if eye.is_empty() or skin.is_empty(): return []
	var mid := box.get_center(); var out := []
	for part in 2:
		var b := a.duplicate(); b[Mesh.ARRAY_INDEX] = [skin, eye][part]
		if part: b[Mesh.ARRAY_VERTEX] = _less(at, mid)
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b); m.surface_set_material(0, mat); out.append(m)
	return out + [mid]
static func _less(at: PackedVector3Array, mid: Vector3) -> PackedVector3Array:
	var o := PackedVector3Array(); for v in at: o.append(v - mid)
	return o

func _process(dt: float) -> void:
	if still or not is_visible_in_tree(): return
	next -= dt; t += dt; wince = maxf(0.0, wince - dt); wide = maxf(0.0, wide - dt)
	if next < 0.0: next = randf_range(1.8, 5.5) if randf() > 0.18 else 0.22; t = 0.0   # now and then twice in a row
	var to := 1.0 - narrow * 0.6
	if wide > 0.0: to = 1.16
	if wince > 0.0: to = 0.3
	if shut or t < 0.09: to = 0.1
	lid = lerpf(lid, to, 1.0 - exp(-dt * (45.0 if to < lid else 26.0))); scale = Vector3(1.0 + (1.0 - lid) * 0.08, lid, 1.0)
static func forget() -> void:   # heads nobody else holds any more (three hold them here: the table, the list and the loop)
	for src: Mesh in cut.keys(): if src.get_reference_count() <= 3: cut.erase(src)
