class_name Leash
extends Node3D
## The line between whoever threw something that pulls and what it caught. It pays out behind the throw, holds while the catch is reeled in, and runs back when there is nothing on it.
const OF := {"bulltail": ["cord", Color(0.72, 0.46, 0.28), 0.08], "lilyarm": ["cord", Color(0.4, 0.75, 1.0), 0.15], "fishnet": ["cord", Color(0.85, 0.75, 0.52), 0.06], "chain": ["links", Color(0.42, 0.36, 0.62), Color(0.24, 0.85, 0.78)], "goldring": ["links", Color(0.9, 0.68, 0.24), Color(1, 0.9, 0.55)], "harpoon": ["cord", Color(0.85, 0.75, 0.55), 0.045],
	"thread": ["cord", Color(1.0, 0.22, 0.32), 0.05], "sash": ["cord", Color(1.0, 0.2, 0.25), 0.11], "water": ["cord", Color(0.35, 0.75, 0.95), 0.15], "palm": ["cord", Color(1.0, 0.5, 0.15), 0.08]}
const STEP := 0.3            # from one link to the next
var by := -1; var held := -1; var tip := Vector3.ZERO; var loose := 0.0; var parts: Array[MeshInstance3D] = []; var how: Array = []
static var rod: CylinderMesh

static func make(look: String, who: int, at: Vector3) -> Leash:
	var o := Leash.new(); o.how = OF[look]; o.by = who; o.tip = at
	if o.how[0] == "cord":
		if rod == null: rod = CylinderMesh.new(); rod.top_radius = 1.0; rod.bottom_radius = 1.0; rod.height = 1.0; rod.radial_segments = 8; rod.rings = 1
		var mi := MeshInstance3D.new(); mi.mesh = rod; mi.material_override = Fx.glow(o.how[1]); o.parts.append(mi); o.add_child(mi)
	return o

func lay(from: Vector3) -> void:
	var way := tip - from; var far := way.length()
	if far < 0.05: visible = false; return
	visible = true; var dir := way / far; var side := dir.cross(Vector3.UP).normalized() if absf(dir.y) < 0.98 else Vector3.RIGHT; var up := side.cross(dir)
	if how[0] == "cord": parts[0].transform = Transform3D(Basis(side * how[2], dir * far, up * how[2]), from + way * 0.5); return
	var n := mini(int(far / STEP) + 1, 40)
	while parts.size() < n:   # every fourth link has the dead's light in it
		var q := Fx.hoop(0.15, 0.09, how[2] if parts.size() % 4 == 3 else how[1], Vector3.ZERO, parts.size() % 4 == 3); parts.append(q); add_child(q)
	for i in parts.size():
		var q := parts[i]; q.visible = i < n; if i >= n: continue
		var turn := PI * 0.5 * (i % 2) + 0.4; var flat := side * cos(turn) + up * sin(turn)   # paid out from the hook's end, so the links run with it
		q.transform = Transform3D(Basis(flat, flat.cross(dir), dir * 1.4), tip - dir * i * STEP)
