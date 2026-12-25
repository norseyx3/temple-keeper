class_name Sway extends Node
## Skirts and robes give way to the legs under them. The shapes for a leg swung 45 degrees forward, back, out, and a kicked-back shin
## are made with the model (tools/models/sculpt.py, sways); this mixes them by how the legs really stand.
var bones := {}
var pieces: Array[MeshInstance3D] = []
var order := []        # for each piece: which of its shapes answers to which movement
var last := {}
var skirts: Array[MeshInstance3D] = []      # what hangs from the belt and nothing above it
var long := false     # a robe, down to the shins
var gathered := 0.0; var tilted := 0.0
var body: Node3D
var home := {}         # where each leg hangs from, seen from the hips

static func wear(x: Node3D) -> void:   # for figures that are not in a match
	var of: Array[MeshInstance3D] = []
	for m: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh and m.mesh.get_blend_shape_count() > 0: of.append(m)
	if not of.is_empty(): var s := Sway.new(); s.setup(x, of); x.add_child(s)

func setup(root: Node3D, of: Array[MeshInstance3D]) -> void:
	process_priority = 60   # after the clips and the stances
	for g in ["right", "left"]:
		bones["leg_" + g] = root.find_child("leg_" + g, true, false); bones["shin_" + g] = root.find_child("shin_" + g, true, false)
	body = root.find_child("body", true, false)
	for g in ["right", "left"]: if bones["leg_" + g]: home[g] = _seen(bones["leg_" + g]).origin
	pieces = of
	for g in ["right", "left"]:   # a thigh keeps a finger's breadth away from the cloth over it
		if bones["leg_" + g]: for x in bones["leg_" + g].get_children(): if x is MeshInstance3D: x.scale = Vector3(0.88, 1, 0.88)
	for m in of: if m.mesh.get_aabb().end.y < 0.1 and m.get_parent() == body: skirts.append(m); long = long or m.mesh.get_aabb().position.y < -0.27
	for m in of:
		var by := {}
		for i in m.mesh.get_blend_shape_count(): by[String(m.mesh.get_blend_shape_name(i))] = i
		order.append(by)

func _seen(leg: Node3D) -> Transform3D:   # the cloth hangs on the hips, which turn and lean apart from the legs
	return leg.transform if body == null or leg.get_parent() == body else body.transform.affine_inverse() * leg.transform

func _process(_dt: float) -> void:
	if pieces.is_empty() or not pieces[0].is_visible_in_tree(): return
	var swung := {}; var over := {}   # how far each leg swings, and how far its knee has come over to the other half of the cloth
	for g: String in ["right", "left"]:
		var leg: Node3D = bones["leg_" + g]; if leg == null: continue
		var rel := _seen(leg); var off: Vector3 = (rel.origin - home[g]) / 0.2   # a hip that has moved counts like a leg that has swung
		var down := (rel.basis * Vector3.DOWN).normalized() + Vector3(off.x, 0, off.z); var side := 1.0 if g == "right" else -1.0
		var shin: Node3D = bones["shin_" + g]; var low := rel.basis * (shin.transform.basis * Vector3.DOWN) if shin else down
		var swing := atan2(-down.z, -down.y) / (PI * 0.25)
		var knee := rel.origin + rel.basis.orthonormalized() * Vector3(0, -0.2, 0); swung[g] = swing; over[g] = clampf(1.0 - knee.x * side / maxf(absf(home[g].x), 0.03), 0.0, 1.0)
		_mix("out_" + g, clampf(down.x * side / 0.7, 0.0, 1.6))
		_mix("kick_" + g, clampf((_back(low) - _back(rel.basis * Vector3.DOWN)) / (PI * 0.25), 0.0, 2.0) * clampf(1.0 - swing * 0.6, 0.2, 1.0))
	var fore := {}
	for g: String in swung:
		var o := "left" if g == "right" else "right"; var on: float = swung[g]; var also: float = swung.get(o, 0.0) * over.get(o, 0.0)
		fore[g] = clampf(maxf(on, also) * 1.22, 0.0, 2.0); _mix("back_" + g, clampf(maxf(-on, -also), 0.0, 2.0))
	var sat := smoothstep(0.75, 1.7, minf(fore.get("right", 0.0), fore.get("left", 0.0)))   # both thighs up, as in a crouch: the cloth gathers over them, it cannot grow longer
	for g: String in fore:
		var k: float = fore[g]; if k > 0.9: k = 0.9 + (k - 0.9) * lerpf(0.3, 1.0, sat)   # one knee up in a stride: past the knee the cloth hangs again, it does not stand out like a board
		_mix("fore_" + g, minf(k, 2.0 - (1.3 if long else 0.9) * sat))
	var back := asin(clampf((body.global_basis * Vector3.FORWARD).normalized().y, -1.0, 1.0)) if body and sat > 0.004 else 0.0   # whoever leans back, as in a slide, tilts the cloth already
	var tilt := (0.62 - 1.5 * maxf(back, 0.0)) * sat
	if absf(sat - gathered) + absf(tilt - tilted) > 0.004:
		gathered = sat; tilted = tilt
		for x in skirts: x.basis = Basis(Vector3.RIGHT, tilt) * Basis.from_scale(Vector3(1.0, 1.0 - 0.3 * sat, 1.0))   # lies along the thighs, and covers the back

func _mix(what: String, k: float) -> void:
	if absf(float(last.get(what, 0.0)) - k) < 0.004: return
	last[what] = k
	for i in pieces.size():
		if order[i].has(what): pieces[i].set_blend_shape_value(order[i][what], k)

static func _back(v: Vector3) -> float: return atan2(v.z, -v.y)
