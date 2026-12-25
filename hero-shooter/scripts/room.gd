class_name Room
## What stands on the walls inside the rooms where the teams start: pillars, a carved frieze, beams, cloth, a god, lamps and a carpet, in the style of the place.
## Only to look at: nothing here reaches further from the wall than a fighter's own width, and nothing stops anyone.
const RUG := "shader_type spatial; render_mode diffuse_lambert, specular_disabled, shadows_disabled;
uniform vec4 base : source_color; uniform vec4 mark : source_color; uniform vec2 size = vec2(8.0, 1.6);
void fragment(){ vec2 p = (UV - 0.5) * size; vec2 in_ = size * 0.5 - abs(p); float d = min(in_.x, in_.y); float e = max(fwidth(d), 0.002);
	float line = smoothstep(0.08, 0.08 + e, d) * (1.0 - smoothstep(0.14, 0.14 + e, d)); float inner = smoothstep(0.30, 0.30 + e, d) * (1.0 - smoothstep(0.33, 0.33 + e, d));
	vec2 q = vec2(abs(fract(p.x / 0.9) - 0.5) * 0.9, abs(p.y)); float g = q.x + q.y; float gem = (1.0 - smoothstep(0.24, 0.24 + e, g)) * smoothstep(0.17, 0.17 + e, g) + (1.0 - smoothstep(0.08, 0.08 + e, g)); gem *= step(0.36, d);
	float weave = 0.93 + 0.07 * step(0.5, fract(p.x * 9.0)) * step(0.5, fract(p.y * 9.0));
	ALBEDO = mix(base.rgb, mark.rgb, clamp(line + inner + gem, 0.0, 1.0) * 0.85) * weave; }"
const HIGH := 4.9   # floor to roof

static func furnish(a: Arena, k: int) -> void:
	var before := a.get_children(); _fill(a, k); var piles := {}; var mid := Vector3.ZERO
	for p: Vector3 in a.spawns[k]: mid += p / a.spawns[k].size()
	for x in a.get_children():   # all of it becomes a few pieces, without shadows (the room has a roof) and not drawn from across the map
		if not x is MeshInstance3D or x in before: continue
		if not piles.has(x.material_override): var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); piles[x.material_override] = st
		piles[x.material_override].append_from(x.mesh, 0, Transform3D(x.basis, x.position - mid)); a.remove_child(x); x.queue_free()
	var room := Node3D.new(); room.position = mid; a.add_child(room)
	for m: Material in piles:
		var one := MeshInstance3D.new(); one.mesh = piles[m].commit(); one.material_override = m; one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; one.visibility_range_end = 38.0; room.add_child(one)

static func _fill(a: Arena, k: int) -> void:
	var c: Array = Arena.COVER.get(a.look, Arena.COVER.olympus); var how: Array = Arena.HANGS[a.look]; var dye: Color = c[1]; var trim := dye.darkened(0.12)
	var cloth := ShaderMaterial.new(); cloth.shader = Fx._shader("cloth", Arena.CLOTH); cloth.set_shader_parameter("base", how[0]); cloth.set_shader_parameter("mark", how[1]); cloth.set_shader_parameter("kind", how[2])
	var band := Surface.mat(c[0], dye, {"band": c[4], "band_top": 4.36, "band_tall": 0.56, "band_tint": c[5]}); var god := false
	for run: Array in _walls(a, k):
		var x: Vector2i = run[0]; var d: Vector2i = run[1]; var n: int = run[2]; var out := -Vector3(d.x, 0, d.y); var along := Vector3(absi(d.y), 0, absi(d.x)); var turn := a.yaw_to(Vector3.ZERO, out)
		var first := a.pos(x.x + d.x * 0.5, x.y + d.y * 0.5) - along * Arena.T * 0.5; var long := n * Arena.T; var mid := first + along * long * 0.5
		var bar := func(l: float, h: float, deep: float, at: Vector3, tint: Color) -> MeshInstance3D: return a._box(along * l + Vector3.UP * h + out.abs() * deep, c[0], at + out * deep * 0.5, tint)
		bar.call(long, 0.46, 0.16, mid + Vector3.UP * 0.23, trim); bar.call(long, 0.12, 0.24, mid + Vector3.UP * 3.68, trim); bar.call(long, 0.4, 0.34, mid + Vector3.UP * (HIGH - 0.2), trim)
		bar.call(long, 0.72, 0.08, mid + Vector3.UP * 4.08, dye).material_override = band
		var many := maxi(1, roundi(n / 2.0)); var wide := long / many
		for i in many + 1:
			var p := first + along * clampf(i * wide, 0.26, long - 0.26)
			bar.call(0.46, 3.3, 0.22, p + Vector3.UP * 1.95, dye); bar.call(0.62, 0.34, 0.3, p + Vector3.UP * 0.17, trim); bar.call(0.62, 0.2, 0.3, p + Vector3.UP * 3.52, trim)
			if i % 2 == 0 and long > 3.0: _lamp(a, p + out * 0.24 + Vector3.UP * 2.5, out)
		if a.at(x.x, x.y) != "S" or wide < 3.0: continue
		for i in many:
			var p := first + along * (i + 0.5) * wide
			if not god and i == many / 2: a._relief(p + out * 0.02, 4.3, turn, how[3][k % how[3].size()]); god = true
			else: _cloth(a, p, out, turn, cloth)
	var lo := Vector3.INF; var hi := -Vector3.INF
	for p: Vector3 in a.spawns[k]: lo = lo.min(p); hi = hi.max(p)
	var size := hi - lo + Vector3(Arena.T, 0, Arena.T); var mid_ := (lo + hi) * 0.5; var lying := size.x > size.z; var far := maxf(size.x, size.z); var near := minf(size.x, size.z)
	for i in int(far / 4.0) + 1:   # beams across, one over every other pillar
		var off := (i - int(far / 4.0) * 0.5) * 4.0; if absf(off) > far * 0.5 - 0.3: continue
		a._box(Vector3(0.34, 0.36, near) if lying else Vector3(near, 0.36, 0.34), c[0], mid_ + (Vector3(off, 0, 0) if lying else Vector3(0, 0, off)) + Vector3.UP * (HIGH - 0.18), trim)
	var rug := PlaneMesh.new(); rug.size = Vector2(far - 1.6, near * 0.46); var rm := ShaderMaterial.new(); rm.shader = Fx._shader("rug", RUG); var pale: bool = how[0].get_luminance() > 0.5; rm.set_shader_parameter("base", how[1 if pale else 0].darkened(0.22)); rm.set_shader_parameter("mark", how[0 if pale else 1].darkened(0.12)); rm.set_shader_parameter("size", rug.size)
	var ri := MeshInstance3D.new(); ri.mesh = rug; ri.material_override = rm; ri.position = mid_ + Vector3.UP * 0.02; ri.rotation.y = 0.0 if lying else PI * 0.5; a.add_child(ri)

static func _walls(a: Arena, k: int) -> Array:   # [first square, which way its wall is, how many squares long]
	var out := []
	for d: Vector2i in Arena.DIR.values():
		var step := Vector2i(absi(d.y), absi(d.x)); var is_ := func(x: Vector2i, kind: String) -> bool: return a.room_at.get(x, -1) == k and a.at(x.x, x.y) == kind and a.at(x.x + d.x, x.y + d.y) == "#"
		for x: Vector2i in a.room_at:
			var kind := a.at(x.x, x.y)
			if not is_.call(x, kind) or is_.call(x - step, kind): continue
			var n := 1
			while is_.call(x + step * n, kind): n += 1
			out.append([x, d, n])
	return out

static func _cloth(a: Arena, p: Vector3, out: Vector3, turn: float, m: Material) -> void:
	var q := PlaneMesh.new(); q.size = Vector2(1.25, 2.4); q.orientation = PlaneMesh.FACE_Z; q.subdivide_depth = 6; var x := MeshInstance3D.new(); x.mesh = q; x.material_override = m
	x.basis = Basis(Vector3.UP, turn + PI); x.position = p + out * 0.1 + Vector3.UP * 2.1; a.add_child(x)
	a._box(Vector3(1.6, 0.1, 0.1), "gate_marble", p + out * 0.12 + Vector3.UP * 3.32, Color(0.5, 0.34, 0.2)).basis = Basis(Vector3.UP, turn)

static func _lamp(a: Arena, p: Vector3, out: Vector3) -> void:   # a bronze cup with a small steady flame. The light itself comes from the room's own lamps
	var cup := CylinderMesh.new(); cup.top_radius = 0.17; cup.bottom_radius = 0.05; cup.height = 0.2; cup.radial_segments = 10; cup.rings = 1
	a._solid(cup, "gate_marble", p + out * 0.12, Color(0.55, 0.38, 0.2))
	for i in 2:
		var s := SphereMesh.new(); s.radius = [0.12, 0.07][i]; s.height = [0.36, 0.2][i]; s.radial_segments = 10; s.rings = 6
		var x := MeshInstance3D.new(); x.mesh = s; x.material_override = Fx.glow([Color(1.0, 0.66, 0.25), Color(1.0, 0.94, 0.7)][i]); x.position = p + out * [0.12, 0.18][i] + Vector3.UP * [0.22, 0.18][i]; a.add_child(x)
