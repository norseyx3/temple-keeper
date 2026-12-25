class_name Round
## Boxes with soft edges. Everything built from blocks uses these, so nothing in the world has a hard corner.
static var made := {}

static func box(size: Vector3, r := -1.0) -> Mesh:
	var least := minf(size.x, minf(size.y, size.z))
	if r < 0.0: r = clampf(least * 0.24, 0.0, 0.16)
	if least < 0.012 or r < 0.004: var b := BoxMesh.new(); b.size = size; return b
	var key := [size.snapped(Vector3.ONE * 0.001), snappedf(r, 0.001)]
	if made.has(key): return made[key]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var h := size * 0.5; var inner := h - Vector3.ONE * r
	var steps: Array[float] = [-1.0, -0.71, -0.38, 0.0]   # where the curve is cut
	if r <= 0.2: steps = [-1.0, -0.5, 0.0]   # on a small edge the eye can't tell, and it halves what there is to draw
	var n := steps.size() * 2
	for ax in 3:
		var u := (ax + 1) % 3; var v := (ax + 2) % 3
		for side: float in [-1.0, 1.0]:
			var row := func(k: int) -> Array:   # lines across a face: the curve, the flat, the curve
				var out := []
				for s in steps: out.append([-inner[k], s])
				for s in range(steps.size() - 1, -1, -1): out.append([inner[k], -steps[s]])
				return out
			var us: Array = row.call(u); var vs: Array = row.call(v); var pts := []
			for a in us:
				for b in vs:
					var c := Vector3.ZERO; c[ax] = inner[ax] * side; c[u] = a[0]; c[v] = b[0]
					var d := Vector3.ZERO; d[ax] = side; d[u] = tan(a[1] * PI * 0.25); d[v] = tan(b[1] * PI * 0.25); d = d.normalized(); pts.append([c + d * r, d])
			for i in us.size() - 1:
				for j in vs.size() - 1:
					var q := [i * n + j, i * n + j + 1, i * n + j + n + 1, i * n + j + n]
					if side < 0.0: q.reverse()
					for k in [0, 1, 2, 0, 2, 3]: st.set_color(Color.WHITE); st.set_normal(pts[q[k]][1]); st.add_vertex(pts[q[k]][0])
	st.index(); var m := st.commit(); made[key] = m
	return m

## A round pillar: half width at the foot and at the top, with flutes if wanted, standing on the ground.
static func pillar(tall: float, r0: float, r1: float, flutes := 0) -> Mesh:
	var key := ["pillar", tall, r0, r1, flutes]
	if made.has(key): return made[key]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := maxi(24, flutes * 4); var rows := 6; var pts := []
	for y in rows + 1:
		var t := float(y) / rows; var r := lerpf(r0, r1, t * t * 0.6 + t * 0.4)
		for i in n:
			var a := TAU * i / n; var wave := cos(a * flutes) if flutes > 0 else 0.0; var rr := r * (1.0 + 0.035 * wave)
			var slope := -r * 0.035 * flutes * sin(a * flutes) if flutes > 0 else 0.0
			var out := Vector3(sin(a), 0, cos(a)); var along := Vector3(cos(a), 0, -sin(a))
			pts.append([out * rr + Vector3.UP * tall * t, (out * rr - along * slope).normalized(), 0.86 + 0.14 * (wave * 0.5 + 0.5)])
	for y in rows:
		for i in n:
			var j := (i + 1) % n; var q := [y * n + i, y * n + j, (y + 1) * n + j, (y + 1) * n + i]
			for k in [0, 2, 1, 0, 3, 2]: var p: Array = pts[q[k]]; st.set_color(Color(p[2], p[2], p[2])); st.set_normal(p[1]); st.add_vertex(p[0])
	st.index(); var m := st.commit(); made[key] = m
	return m

## A turned shape, like a bowl or the head of a column: [half width, height] from the bottom up.
static func turned(line: Array, n := 28) -> Mesh:
	var key := ["turned", line, n]
	if made.has(key): return made[key]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var fine: Array[Vector2] = []
	for i in line.size() - 1:
		var p0 := Vector2(line[maxi(i - 1, 0)][0], line[maxi(i - 1, 0)][1]); var a := Vector2(line[i][0], line[i][1]); var b := Vector2(line[i + 1][0], line[i + 1][1]); var p3 := Vector2(line[mini(i + 2, line.size() - 1)][0], line[mini(i + 2, line.size() - 1)][1])
		for k in 4: fine.append(a.cubic_interpolate(b, p0, p3, k / 4.0))
	fine.append(Vector2(line[-1][0], line[-1][1]))
	var nr: Array[Vector2] = []
	for i in fine.size(): var d := fine[mini(i + 1, fine.size() - 1)] - fine[maxi(i - 1, 0)]; nr.append(Vector2(d.y, -d.x).normalized())
	for i in fine.size() - 1:
		for k in n:
			var a0 := TAU * k / n; var a1 := TAU * (k + 1) / n; var q := [[i, a0], [i, a1], [i + 1, a1], [i + 1, a0]]
			for e in [0, 2, 1, 0, 3, 2]:
				var p := fine[q[e][0]]; var m := nr[q[e][0]]; var a: float = q[e][1]
				st.set_color(Color.WHITE); st.set_normal(Vector3(sin(a) * m.x, m.y, cos(a) * m.x)); st.add_vertex(Vector3(sin(a) * maxf(p.x, 0.0), p.y, cos(a) * maxf(p.x, 0.0)))
	st.index(); var out := st.commit(); made[key] = out
	return out
