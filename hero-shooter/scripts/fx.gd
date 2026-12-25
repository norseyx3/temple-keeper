class_name Fx
## Every visual effect, built from blocks, rings and particles. Skipped when nobody is watching (tests).
const LOOK_COL := {"bolt": Color(1, 0.88, 0.45), "water": Color(0.45, 0.85, 0.9), "wave": Color(0.45, 0.85, 0.9), "arrow": Color(1, 0.9, 0.7), "spear": Color(1, 0.8, 0.5), "orb": Color(0.55, 0.95, 0.78),
	"venom": Color(0.7, 0.95, 0.35), "note": Color(0.5, 0.95, 0.8), "lullaby": Color(0.75, 0.65, 1), "rock": Color(0.75, 0.68, 0.55), "apple": Color(1, 0.82, 0.3), "soul": Color(0.75, 0.5, 1), "chain": Color(0.7, 0.65, 0.85),
	"discus": Color(1, 0.8, 0.45), "sun": Color(1, 0.75, 0.3), "chisel": Color(0.4, 0.9, 0.7), "ink": Color(0.2, 0.2, 0.35), "monkey": Color(0.4, 0.95, 0.65), "thorn": Color(1, 0.55, 0.75), "rot": Color(0.68, 0.88, 0.38), "flint": Color(1, 0.72, 0.5),
	"sunarrow": Color(1, 0.65, 0.35), "quill": Color(1, 0.85, 0.4), "moon": Color(0.85, 0.9, 1), "javelin": Color(0.6, 0.8, 1), "slag": Color(1, 0.5, 0.2), "sand": Color(0.95, 0.75, 0.45), "dart": Color(1, 0.8, 0.5), "dawn": Color(1, 0.8, 0.5),
	"silk": Color(0.92, 0.86, 1), "blossom": Color(1, 0.55, 0.75), "coin": Color(1, 0.84, 0.4), "ember": Color(1, 0.6, 0.25), "flame": Color(1, 0.55, 0.2), "coatl": Color(0.25, 0.9, 0.85), "hoop": Color(1, 0.8, 0.35), "sash": Color(0.95, 0.25, 0.3), "spark": Color(1, 0.75, 0.35), "cat": Color(0.75, 0.85, 1),
	"knife": Color(0.8, 1, 0.75), "hammer": Color(0.6, 0.88, 1), "sunball": Color(1, 0.72, 0.35), "spore": Color(0.85, 0.55, 0.95), "plume": Color(0.3, 0.95, 0.65), "serpent": Color(0.3, 0.9, 0.7)}
static var off := false          # headless tests
static var mats := {}
static var numbers: Callable     # the HUD takes over floating text

static func glow(c: Color, alpha := 1.0) -> StandardMaterial3D:
	var k := [c, alpha]
	if not mats.has(k):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(c.r, c.g, c.b, alpha)
		if alpha < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		mats[k] = m
	return mats[k]

static func wet(c: Color) -> StandardMaterial3D:   # paint, ink and sea: a thing with a shine on it
	var k := "wet" + c.to_html(); if mats.has(k): return mats[k]
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 0.22; m.roughness = 0.14; m.metallic_specular = 0.95; m.rim_enabled = true; m.rim = 0.7; m.rim_tint = 0.4; mats[k] = m; return m
static func plain(c: Color) -> StandardMaterial3D:
	var k := ["p", c]
	if not mats.has(k):
		var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 1.0; m.metallic_specular = 0.1
		mats[k] = m
	return mats[k]

static func block(size: Vector3, c: Color, at := Vector3.ZERO, lit := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Round.box(size, minf(minf(size.x, minf(size.y, size.z)) * 0.46, 0.2)); mi.material_override = glow(c) if lit else plain(c); mi.position = at
	return mi

static func water(c: Color, a: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _shader("water", "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix;
uniform vec4 col : source_color; uniform float a;
varying vec3 p; void vertex(){ p = VERTEX; }
void fragment(){ vec2 q = vec2(p.x + p.z, p.y); float w = sin(q.x * 3.0 + TIME * 2.0) + sin(q.y * 4.0 - TIME * 4.0 + q.x); ALBEDO = col.rgb * (0.85 + 0.2 * smoothstep(0.6, 1.3, w)); ALPHA = a * (1.0 + 0.45 * smoothstep(0.6, 1.3, w)); }")
	m.set_shader_parameter("col", c); m.set_shader_parameter("a", a)
	return m

static var shaders := {}
static func _shader(n: String, code: String) -> Shader:
	if not shaders.has(n):
		var s := Shader.new(); s.code = code; shaders[n] = s
	return shaders[n]

static func thing(what: String, high: float, size := 1.0) -> Node3D:   # a drawn thing standing where an ability left it
	var n := Node3D.new(); var x := Art.prop(what)
	if x: x.position.y = high; x.scale = Vector3.ONE * size; n.add_child(x)
	return n

static func build(l: Array) -> Node3D:   # marks and dressing for a Zone, by name so guests can build them too
	if not l[0] in ["disc", "drop", "cloud", "vapour", "flowers", "thorns", "block", "web", "thing", "lava", "blaze", "chaos"]: return Node3D.new()
	return Fx.new().callv(l[0], l.slice(1))

## Everything a fight may show, drawn once too small to see while the match opens. Otherwise the first use of each would make the picture stutter.
static func warm(f: Fighter, cam: Camera3D) -> void:
	if off: return
	var n := Node3D.new(); cam.add_child(n); n.position.z = -1.0; n.scale = Vector3.ONE * 0.0008; Art.find("models", "achilles"); Art.find("models", "medusa")   # his shade stands behind Patroclus, and her head looks out over her
	for look in Art.SHOTS: n.add_child(shot(look))
	for k in ["owl", "owl_wing", "scarab", "scarab_wing", "hound", "hound_body", "hound_head", "hound_leg", "shard", "briar", "shade", "handmaid"]:
		var x := Art.prop(k); if x: n.add_child(x)
	for k in ["fx_hit", "fx_ring", "fx_slash", "fx_bolt", "fx_bubble", "fx_spark", "fx_petal", "fx_leaf", "fx_drop", "fx_glow", "fx_plus"]: n.add_child(Effect.one(k, Vector2.ONE, Color.WHITE)); n.add_child(Effect.one(k, Vector2.ONE, Color.WHITE, true))
	n.add_child(fire()); n.add_child(Effect.smoke(1.0, Color.WHITE, 4, false)); n.add_child(Effect.burst("fx_spark", Color.WHITE, 4, 0.1))
	for kind in ["dome", "column"]: volume(n, f, kind, 1.0, 1.0)
	n.add_child(block(Vector3.ONE, Color.WHITE, Vector3.ZERO, true)); n.add_child(block(Vector3.ONE, Color.WHITE)); n.add_child(vapour(1.0, Color.WHITE)); n.add_child(web(1.0)); var wb := MeshInstance3D.new(); wb.mesh = QuadMesh.new(); var wm := ShaderMaterial.new(); wm.shader = _shader("webbing", WEBBING); wb.material_override = wm; n.add_child(wb); n.add_child(lava(1.0, Color.WHITE)); var sw := MeshInstance3D.new(); sw.mesh = PlaneMesh.new(); var sx := ShaderMaterial.new(); sx.shader = _shader("splat", SPLAT); sw.material_override = sx; n.add_child(sw)
	var gy := MeshInstance3D.new(); gy.mesh = CylinderMesh.new(); var gm := ShaderMaterial.new(); gm.shader = _shader("geyser", GEYSER); gy.material_override = gm; n.add_child(gy)
	for k in Heroes.SLOTS + ["q"]: n.add_child(sigil("%s_%s" % [f.hero, k], Color.WHITE))
	var sh := MeshInstance3D.new(); sh.mesh = CylinderMesh.new(); var sm := ShaderMaterial.new(); sm.shader = _shader("shaft", SHAFT); sh.material_override = sm; n.add_child(sh); n.add_child(_ray(Color.WHITE, 0.2, 1.0))
	var dn := MeshInstance3D.new(); dn.mesh = QuadMesh.new(); var dm := ShaderMaterial.new(); dm.shader = _shader("dawn", DAWN); dn.material_override = dm; n.add_child(dn)
	n.add_child(chaos(1.0, 0.0))
	for k: String in Regalia.CODES: var rg := MeshInstance3D.new(); rg.mesh = QuadMesh.new(); var rm := ShaderMaterial.new(); rm.shader = _shader(k, Regalia.CODES[k]); rg.material_override = rm; n.add_child(rg)
	n.add_child(Jet.cone(Color.WHITE, Color.WHITE, 0.1, 1.0, 0.0)); var nt := MeshInstance3D.new(); nt.mesh = QuadMesh.new(); var nm := ShaderMaterial.new(); nm.shader = _shader("night", NIGHT); nt.material_override = nm; n.add_child(nt)
	for x: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false): x.extra_cull_margin = 4.0
	for x: CPUParticles3D in n.find_children("*", "CPUParticles3D", true, false): x.local_coords = true   # or they ignore how small this is made, and a white star fills the screen for a moment
	var tw := n.create_tween(); tw.tween_interval(0.25); tw.tween_callback(n.queue_free)

# --- the look of thrown things ---
static var _leaper: Mesh
static func _monkey() -> Node3D:   # a spirit of the troupe in the middle of its leap: arms out ahead, legs behind. All one piece, for eight of them fly at once
	var n := Node3D.new()
	if _leaper == null:
		var x := Art.model("hun_batz")
		if x == null: return n
		for k: Array in [["arm_right", -2.5, 0.35], ["arm_left", -2.2, -0.35], ["leg_right", 0.9, 0.25], ["leg_left", 0.45, -0.25]]:
			var y := x.find_child(k[0], true, false) as Node3D
			if y: y.rotation = Vector3(k[1], 0, k[2])
		var st := SurfaceTool.new(); var some := []
		for y: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
			var at := Transform3D(); var up: Node = y; var spare := false
			while up and up != x:
				if up is Node3D: at = up.transform * at; spare = spare or String(up.name).begins_with("weapon")
				up = up.get_parent()
			if spare or y.mesh == null: continue
			for i in y.mesh.get_surface_count(): some.append([y.mesh, i, at])
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in some: st.append_from(k[0], k[1], k[2])
		_leaper = st.commit(); x.free()
	var b := _leaper.get_aabb(); var s := 1.25 / b.size.y; var m := MeshInstance3D.new(); m.mesh = _leaper; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var g := ShaderMaterial.new(); g.shader = _shader("regal_ghost", Regalia.GHOST); g.set_shader_parameter("col", LOOK_COL.monkey); g.set_shader_parameter("here", 1.4); m.material_override = g
	var lean := Basis(Vector3.RIGHT, -0.95).scaled(Vector3.ONE * s); m.transform = Transform3D(lean, -(lean * b.get_center())); n.add_child(m); return n

static func shot(look: String) -> Node3D:
	var n := Node3D.new()
	if off: return n
	if look == "monkey" and not Art.mine("models", "shot_monkey"): return _monkey()
	var c: Color = LOOK_COL.get(look, Color.WHITE)
	match look:
		"bolt":
			for i in 3: n.add_child(block(Vector3(0.1, 0.1, 0.42), c.lightened(0.3), Vector3(0.09 * (i % 2) - 0.045, 0.07 * (1 - i % 2), (i - 1) * 0.36), true))
		"water": n.add_child(block(Vector3(0.18, 0.18, 0.8), c, Vector3.ZERO, true))
		"wave":
			n.add_child(block(Vector3(1.1, 0.5, 0.4), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.7, 0.8, 0.3), c.lightened(0.3), Vector3(0, 0.1, 0.25), true))
		"arrow":
			n.add_child(block(Vector3(0.05, 0.05, 1.0), Color(0.6, 0.45, 0.3))); n.add_child(block(Vector3(0.1, 0.1, 0.2), Color(0.9, 0.9, 0.85), Vector3(0, 0, -0.55), true)); n.add_child(block(Vector3(0.18, 0.03, 0.22), c, Vector3(0, 0, 0.42), true))
		"spear":
			n.add_child(block(Vector3(0.08, 0.08, 2.4), Color(0.55, 0.4, 0.28))); n.add_child(block(Vector3(0.2, 0.08, 0.5), Color(0.95, 0.9, 0.8), Vector3(0, 0, -1.35), true))
		"rock": n.add_child(block(Vector3(0.9, 0.8, 0.9), Color(0.5, 0.46, 0.4))); n.add_child(block(Vector3(0.6, 1.0, 0.7), Color(0.42, 0.39, 0.34), Vector3(0.12, 0, 0.1)))
		"note":
			n.add_child(block(Vector3(0.2, 0.15, 0.12), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.05, 0.42, 0.05), c, Vector3(0.09, 0.2, 0), true)); n.add_child(block(Vector3(0.17, 0.07, 0.05), c, Vector3(0.16, 0.4, 0), true))
		"lullaby":
			n.add_child(block(Vector3(0.4, 0.3, 0.2), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.09, 0.8, 0.09), c, Vector3(0.17, 0.4, 0), true)); n.add_child(block(Vector3(0.34, 0.13, 0.09), c, Vector3(0.32, 0.75, 0), true))
		"apple": n.add_child(block(Vector3(0.34, 0.34, 0.34), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.06, 0.14, 0.06), Color(0.4, 0.3, 0.2), Vector3(0, 0.22, 0)))
		"discus", "sun":
			n.add_child(block(Vector3(0.62, 0.08, 0.3), c, Vector3.ZERO, look == "sun")); n.add_child(block(Vector3(0.3, 0.08, 0.62), c, Vector3.ZERO, look == "sun")); n.add_child(block(Vector3(0.5, 0.08, 0.5), c.darkened(0.12), Vector3.ZERO, look == "sun")); n.add_child(block(Vector3(0.2, 0.13, 0.2), Color(0.6, 0.42, 0.25)))
			if look == "sun": n.scale = Vector3.ONE * 1.5
			var s := Node3D.new(); s.add_child(n); n = s
			n.get_child(0).rotation.x = 0.0
		"chisel": n.add_child(block(Vector3(0.09, 0.05, 0.5), Color(0.2, 0.2, 0.28))); n.add_child(block(Vector3(0.05, 0.06, 0.3), c, Vector3(0, 0, -0.25), true))
		"chain":
			for i in 5: n.add_child(block(Vector3(0.22 if i % 2 else 0.08, 0.08 if i % 2 else 0.22, 0.24), c, Vector3(0, 0, i * 0.26), true))
		"monkey":
			n.add_child(block(Vector3(0.36, 0.34, 0.36), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.24, 0.2, 0.12), c.lightened(0.5), Vector3(0, -0.03, -0.2), true)); n.add_child(block(Vector3(0.08, 0.08, 0.6), c, Vector3(0, 0.12, 0.42), true))
			for s in [-1, 1]: n.add_child(block(Vector3(0.12, 0.14, 0.06), c.lightened(0.3), Vector3(0.23 * s, 0.05, 0), true))
		"thorn": n.add_child(block(Vector3(0.07, 0.07, 0.42), c, Vector3.ZERO, true))
		"flint":
			n.add_child(block(Vector3(0.05, 0.16, 0.36), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.07, 0.08, 0.16), Color(0.75, 0.2, 0.2), Vector3(0, 0, 0.24), true))
		"venom": n.add_child(block(Vector3(0.1, 0.1, 0.34), c, Vector3.ZERO, true))
		"sunarrow":
			n.add_child(block(Vector3(0.08, 0.08, 1.4), Color(0.5, 0.25, 0.2))); n.add_child(block(Vector3(0.16, 0.16, 0.34), c, Vector3(0, 0, -0.75), true)); n.add_child(block(Vector3(0.3, 0.04, 0.3), Color(0.75, 0.2, 0.2), Vector3(0, 0, 0.6)))
		"javelin": n.add_child(block(Vector3(0.07, 0.07, 1.7), Color(0.55, 0.4, 0.28))); n.add_child(block(Vector3(0.14, 0.06, 0.4), c, Vector3(0, 0, -0.95), true))
		"quill": n.add_child(block(Vector3(0.16, 0.03, 0.55), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.05, 0.05, 0.8), Color(1, 1, 0.9), Vector3.ZERO, true))
		"dart": n.add_child(block(Vector3(0.06, 0.06, 0.6), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.18, 0.02, 0.2), Color(0.95, 0.9, 0.8), Vector3(0, 0, 0.25)))
		"moon":
			for i in 5: var a := (i - 2) * 0.55; n.add_child(block(Vector3(0.24, 0.07, 0.2 - absf(i - 2) * 0.05), c, Vector3(sin(a) * 0.4, 0, 0.4 - cos(a) * 0.4), true))
			var s := Node3D.new(); s.add_child(n); n.scale = Vector3.ONE * 0.7; n = s
		"slag": n.add_child(block(Vector3(0.34, 0.3, 0.34), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.2, 0.2, 0.3), Color(0.35, 0.2, 0.18), Vector3(0.05, 0.08, 0.2)))
		"sand": n.add_child(block(Vector3(0.1, 0.1, 0.4), c, Vector3.ZERO, true))
		"dawn", "sunball":
			n.add_child(block(Vector3(0.3, 0.3, 0.3), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.42, 0.18, 0.18), c.lightened(0.3), Vector3.ZERO, true)); n.add_child(block(Vector3(0.18, 0.42, 0.18), c.lightened(0.3), Vector3.ZERO, true))
			if look == "sunball": n.scale = Vector3.ONE * 4.6; var s := Node3D.new(); s.add_child(n); n = s
		"silk": n.add_child(block(Vector3(0.04, 0.04, 0.5), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.015, 0.015, 1.2), c, Vector3(0, 0, 0.8), true))
		"blossom", "spore":
			for i in 5: var a := TAU * i / 5.0; n.add_child(block(Vector3(0.17, 0.17, 0.08), c, Vector3(cos(a) * 0.14, sin(a) * 0.14, 0), true))
			n.add_child(block(Vector3(0.13, 0.13, 0.13), Color(1, 0.88, 0.45), Vector3.ZERO, true))
			if look == "spore": n.add_child(block(Vector3(0.12, 0.12, 0.4), Color(0.9, 0.85, 0.75), Vector3(0, 0, 0.2)))
		"coin": n.add_child(block(Vector3(0.05, 0.24, 0.24), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.07, 0.1, 0.1), c.darkened(0.3)))
		"ember": n.add_child(block(Vector3(0.1, 0.1, 0.4), c, Vector3.ZERO, true))
		"flame": n.add_child(block(Vector3(0.24, 0.24, 0.5), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.14, 0.14, 0.6), Color(1, 0.85, 0.45), Vector3(0, 0, 0.3), true))
		"hoop":
			for i in 10: var a := TAU * i / 10.0; var b := block(Vector3(0.36, 0.09, 0.09), c, Vector3(cos(a) * 0.55, 0, sin(a) * 0.55), true); b.rotation.y = -a + PI * 0.5; n.add_child(b)
			var s := Node3D.new(); s.add_child(n); n = s
		"sash":
			for i in 6: n.add_child(block(Vector3(0.3, 0.06, 0.34), c, Vector3(sin(i * 1.1) * 0.12, cos(i * 1.1) * 0.08, i * 0.3), true))
		"cat":
			n.add_child(block(Vector3(0.34, 0.34, 0.8), c.darkened(0.15))); n.add_child(block(Vector3(0.36, 0.34, 0.32), c, Vector3(0, 0.18, -0.52))); n.add_child(block(Vector3(0.08, 0.08, 0.6), c, Vector3(0, 0.25, 0.65)))
			for s in [-1, 1]:
				n.add_child(block(Vector3(0.1, 0.16, 0.06), c, Vector3(0.12 * s, 0.42, -0.5))); n.add_child(block(Vector3(0.07, 0.07, 0.03), Color(1, 0.8, 0.3), Vector3(0.09 * s, 0.2, -0.69), true))
				for z in [-0.28, 0.28]: n.add_child(block(Vector3(0.1, 0.3, 0.1), c.darkened(0.2), Vector3(0.12 * s, -0.28, z)))
		"plume": n.add_child(block(Vector3(0.18, 0.03, 0.5), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.1, 0.035, 0.16), Color(0.95, 0.35, 0.35), Vector3(0, 0, -0.24), true)); n.add_child(block(Vector3(0.04, 0.04, 0.8), Color(1, 0.95, 0.75), Vector3(0, 0, 0.08)))
		"serpent":   # a head with open jaws and a crest, and a long winding body
			for s in [-1, 1]:
				n.add_child(block(Vector3(0.18, 0.2, 0.1), Color(1, 0.85, 0.3), Vector3(0.5 * s, 0.42, -0.75), true)); n.add_child(block(Vector3(0.12, 0.34, 0.12), Color(1, 0.98, 0.9), Vector3(0.34 * s, -0.02, -1.55)))
			n.add_child(block(Vector3(1.0, 0.5, 1.7), c, Vector3(0, 0.3, -0.9))); n.add_child(block(Vector3(0.8, 0.22, 1.3), c.darkened(0.25), Vector3(0, -0.4, -0.7))); n.add_child(block(Vector3(0.4, 0.08, 1.1), Color(0.95, 0.3, 0.35), Vector3(0, -0.22, -0.9), true))
			for i in 7:
				var a := (i - 3) * 0.42; var p := block(Vector3(0.24, 1.2, 0.12), [c, Color(0.95, 0.35, 0.35), Color(1, 0.85, 0.35)][i % 3], Vector3(sin(a) * 0.95, 0.2 + cos(a) * 0.95, 0.1), true); p.rotation.z = -a; n.add_child(p)
			for i in 11:
				var w := 0.95 - i * 0.065; var at := Vector3(sin(i * 0.8) * 0.6, cos(i * 0.65) * 0.4 - 0.2, 0.5 + i * 0.72)
				n.add_child(block(Vector3(w, w, 0.8), c if i % 2 else c.darkened(0.2), at)); n.add_child(block(Vector3(0.12, 0.4, 0.5), Color(0.95, 0.35, 0.35) if i % 2 else Color(1, 0.85, 0.35), at + Vector3.UP * (w * 0.5 + 0.15), true))
			var s := Node3D.new(); s.add_child(n); n = s
		"knife": n.add_child(block(Vector3(0.05, 0.12, 0.42), c, Vector3.ZERO, true)); n.add_child(block(Vector3(0.07, 0.07, 0.2), Color(0.25, 0.2, 0.25), Vector3(0, 0, 0.3)))
		"hammer":
			n.add_child(block(Vector3(0.34, 0.34, 0.66), Color(0.6, 0.65, 0.72))); n.add_child(block(Vector3(0.37, 0.37, 0.12), Color(0.9, 0.75, 0.4), Vector3(0, 0, -0.2))); n.add_child(block(Vector3(0.37, 0.37, 0.12), Color(0.9, 0.75, 0.4), Vector3(0, 0, 0.2))); n.add_child(block(Vector3(0.1, 0.7, 0.1), Color(0.5, 0.34, 0.22), Vector3(0, -0.45, 0))); n.add_child(block(Vector3(0.4, 0.1, 0.1), c, Vector3.ZERO, true))
			var s := Node3D.new(); s.add_child(n); n = s
		_: # orbs of soul, rot, omen, ink
			n.add_child(block(Vector3.ONE * 0.26, c, Vector3.ZERO, true)); n.add_child(block(Vector3.ONE * 0.16, c.lightened(0.4), Vector3(0, 0, 0.26), true)); n.add_child(block(Vector3.ONE * 0.1, c, Vector3(0, 0, 0.46), true))
	var done := Art.swap(n, "shot_" + look)
	if look == "bolt": Crackle.fire(n, done.get_child(-1).find_children("*", "MeshInstance3D", true, false), 1.4, false)   # the drawn bolt, not the blocks it stands for
	if look == "sunball":   # it boils, white in the middle and deep orange at the rim, and the light stands off it in rays
		var ball: MeshInstance3D
		for x: MeshInstance3D in done.find_children("*", "MeshInstance3D", true, false):
			if String(x.name).begins_with("ball"): ball = x
			else: x.hide()
		if ball:
			var g := ShaderMaterial.new(); g.shader = _shader("sun", SUN); var b := ball.get_aabb(); g.set_shader_parameter("wide", maxf(b.size.x, 0.01)); ball.material_override = g
			var light := corona(1.0, Color(1, 0.66, 0.22)); light.position = b.get_center(); light.material_override.set_shader_parameter("size", b.size.x * 1.25); light.set_meta("corona", true); ball.add_child(light)
	if look == "moon":   # turned aslant: edge on, as whoever it flies at would see it, a crescent looks like nothing
		var k := Node3D.new(); k.add_child(done); done.rotation = Vector3(0.0, 0.95, 0.35); return k
	return done

# --- marks on the ground ---
static func _flat(r: float, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * r * 2.0
	mi.mesh = q; mi.material_override = m; mi.position.y = 0.07; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
const DISC := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0); uniform float fill = 0.22; uniform float px = 24.0;
void fragment(){ vec2 q = UV * 2.0 - 1.0; float d = length(q); float e = 2.6 / px; float aa = fwidth(d) + 0.002; float ring = smoothstep(1.0 - e * 1.6 - aa, 1.0 - e * 1.6 + aa, d) * smoothstep(1.0, 1.0 - aa * 2.0, d);
 float a = atan(q.y, q.x); float dash = step(0.0, sin(a * 10.0 + TIME * 0.8)); ALBEDO = col.rgb; ALPHA = max(ring * (0.55 + 0.4 * dash), step(d, 1.0) * fill) * col.a; }"
static func disc(r: float, c: Color, _team := 0) -> Node3D:
	if off: return Node3D.new()
	var m := ShaderMaterial.new(); m.shader = _shader("disc", DISC); m.set_shader_parameter("col", c); m.set_shader_parameter("px", clampf(r * 12.0, 16.0, 96.0))
	return _flat(r, m)
const SIDED := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(1.0); uniform float r = 3.0; uniform bool foe = false;
void fragment(){ vec2 q = (UV * 2.0 - 1.0) * r; float d = length(q);
 float edge = step(r - (foe ? 0.24 : 0.12), d) * step(d, r); float bars = foe ? step(0.5, fract((q.x + q.y) * 0.7 - TIME * 0.5)) : 0.0;
 ALBEDO = col.rgb; ALPHA = max(edge * (foe ? 0.95 : 0.6), step(d, r) * (foe ? 0.16 + 0.12 * bars : 0.09) * mix(foe ? 0.42 : 0.15, 1.0, pow(clamp(d / r, 0.0, 1.0), 2.4))); }"   # strongest at the rim: three on one spot must not add up to a red floor
static func sided(on: Node3D, f: Fighter, r: float, up := 0.0) -> void:   # the ground an ability covers: striped with a thick edge when it is a foe's, faint and thin when it is yours
	if off: return
	var foe := f.match_.me != null and f.team != f.match_.me.team
	var m := ShaderMaterial.new(); m.shader = _shader("sided", SIDED); m.set_shader_parameter("col", Look.foe() if foe else Look.FRIEND); m.set_shader_parameter("r", r); m.set_shader_parameter("foe", foe)
	var n := _flat(r, m); n.position.y += up; on.add_child(n)
const SHAPES := ["dome", "ball", "column", "low", "flat"]
const VOLUME := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform float tall = 3.0; uniform float power = 1.0; uniform bool foe = false; uniform bool open_top = false; uniform bool lip = false;
uniform float wide = 0.0; varying float within;   // from inside it thins out: the ground says where you stand, and you have to see who is in it with you
varying vec3 p; void vertex(){ p = VERTEX; vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; within = (1.0 - smoothstep(wide * 0.88, wide * 1.02 + 0.001, length(eye.xz))) * step(0.01, wide) * step(eye.y, tall); }
void fragment(){ float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.6); float up = clamp(p.y / tall, 0.0, 1.0);
 float a = (foe ? 0.055 : 0.016) + edge * (foe ? 0.34 : 0.11);
 float line = step(0.93, fract(p.y * 0.8 - TIME * 0.35)); a += line * (foe ? 0.10 : 0.03);
 if (open_top) a *= 1.0 - smoothstep(0.45, 1.0, up);
 if (lip) a += step(tall - 0.07, p.y) * (foe ? 0.6 : 0.26);
 if (!FRONT_FACING) a *= 0.55;
 ALBEDO = col.rgb; ALPHA = a * power * mix(1.0, 0.3, within) * mix(0.3, 1.0, smoothstep(0.4, 5.0, length(VERTEX))); }"
static func is_foe(f: Fighter) -> bool: return f.match_.me != null and f.team != f.match_.me.team
static func _glass(f: Fighter, tall: float) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = _shader("volume", VOLUME); m.set_shader_parameter("tall", tall)
	m.set_shader_parameter("foe", is_foe(f)); m.set_shader_parameter("col", Look.foe() if is_foe(f) else Look.FRIEND)
	return m
static func _solid(f: Fighter, kind: String, r: float, h: float) -> MeshInstance3D:   # the see-through body of a shape
	var mi := MeshInstance3D.new(); var m := _glass(f, h); m.set_shader_parameter("wide", r); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if kind in ["dome", "ball"]:
		var s := SphereMesh.new(); s.radius = r; s.height = r if kind == "dome" else r * 2.0; s.is_hemisphere = kind == "dome"; s.radial_segments = 28; s.rings = 10; mi.mesh = s
		if kind == "ball": mi.position.y = h
	else:
		var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.radial_segments = 32; c.rings = 1; c.cap_top = false; c.cap_bottom = false
		mi.mesh = c
		# the shader counts height from the foot
		m.shader = _shader("volume_up", VOLUME.replace("p = VERTEX;", "p = VERTEX + vec3(0.0, tall * 0.5, 0.0);"))
		m.set_shader_parameter("open_top", kind == "column"); m.set_shader_parameter("lip", kind == "low")
		mi.position.y = h * 0.5
	return mi
static func shaft(at: Vector3, r: float, h: float) -> MeshInstance3D:   # pale light that belongs to neither side: a spring
	var mi := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.radial_segments = 12; c.rings = 1; c.cap_top = false; c.cap_bottom = false; mi.mesh = c
	var m := ShaderMaterial.new(); m.shader = _shader("volume_up", VOLUME.replace("p = VERTEX;", "p = VERTEX + vec3(0.0, tall * 0.5, 0.0);")); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_shader_parameter("tall", h); m.set_shader_parameter("foe", true); m.set_shader_parameter("open_top", true); m.set_shader_parameter("power", 1.6); m.set_shader_parameter("col", Color(0.8, 1, 0.95)); mi.position = at + Vector3.UP * h * 0.5
	return mi
static func volume(on: Node3D, f: Fighter, kind: String, r: float, h: float) -> void:   # the ground it covers, and the air above it
	if off: return
	sided(on, f, r)
	if kind != "flat": on.add_child(_solid(f, kind, r, h))
const RIPPLE := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float left = 1.0; varying float up; varying float turn;
void vertex(){ up = VERTEX.y + 0.5; turn = atan(VERTEX.x, VERTEX.z); }
void fragment(){ float crest = 0.86 + 0.045 * sin(turn * 7.0 + left * 5.0) + 0.028 * sin(turn * 19.0 - left * 9.0); float down = crest - up; float lip = smoothstep(0.11, 0.015, down) * smoothstep(-0.012, 0.0, down);
 float strands = 0.65 + 0.35 * sin(turn * 64.0 + sin(up * 7.0 + left * 6.0) * 1.6); float low = step(0.0, down) * pow(clamp(1.0 - down / 0.85, 0.0, 1.0), 1.5) * 0.55 * strands;
 ALBEDO = mix(col.rgb, vec3(1.0), lip * 0.55); ALPHA = max(low, lip * 0.85) * left; }"   # the front of a pulse, chest high: from inside, a dome cannot be seen, but this is watched as it rolls out
static func _ripple(f: Fighter, at: Vector3, r: float) -> void:
	var mi := MeshInstance3D.new(); var k := CylinderMesh.new(); k.top_radius = 1.0; k.bottom_radius = 1.0; k.height = 1.0; k.radial_segments = 72; k.rings = 1; k.cap_top = false; k.cap_bottom = false
	mi.mesh = k; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := ShaderMaterial.new(); s.shader = _shader("ripple", RIPPLE); s.set_shader_parameter("col", f.d.color.lerp(Look.foe(), 0.6) if is_foe(f) else f.d.color.lerp(Color.WHITE, 0.15)); mi.material_override = s
	put(f.match_, mi, at + Vector3.UP * 0.8); mi.scale = Vector3(0.8, 0.8, 0.8)
	var tw := mi.create_tween().set_parallel(); tw.tween_property(mi, "scale", Vector3(r, 2.2, r), 0.65).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_method(func(v): s.set_shader_parameter("left", v), 1.0, 0.0, 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); tw.chain().tween_callback(mi.queue_free)
static func whirl(f: Fighter, kind: String, secs: float) -> void:
	if Net.tell("whirl", [f, kind, secs]): _whirl(f, kind, secs)
static func _whirl(f: Fighter, kind: String, secs: float) -> void:
	if not off: Whirl.round_(f, kind, secs)
static func barque(f: Fighter, secs: float) -> void:
	if Net.tell("barque", [f, secs]): _barque(f, secs)
static func _barque(f: Fighter, secs: float) -> void:
	if not off: Barque.board(f, secs)
static func _wave(f: Fighter, at: Vector3, r: float, kind := "dome", h := 0.0) -> void:   # a pulse that swells to exactly the space it reached
	if off: return
	var eye := f.get_viewport().get_camera_3d(); if r > 5.6 and eye and eye.global_position.distance_to(at) < r and kind == "dome": _ripple(f, at, r); return   # a dome round your own eyes is only a tint over everything
	var n := Node3D.new(); put(f.match_, n, at + Vector3.UP * 0.05)
	volume(n, f, kind, r, h if h > 0.0 else r)
	n.scale = Vector3(0.12, 1.0 if kind == "low" else 0.12, 0.12)
	var tw := n.create_tween(); tw.tween_property(n, "scale", Vector3.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_interval(0.12)
	for c: MeshInstance3D in n.get_children():
		var mm: ShaderMaterial = c.material_override; var was: Color = mm.get_shader_parameter("col"); var ground := mm.shader == _shader("sided", SIDED)
		if ground: tw.parallel().tween_callback(c.queue_free).set_delay(0.12)
		else: tw.parallel().tween_method(func(a): mm.set_shader_parameter("power", a), 1.0, 0.0, 0.3)
	tw.tween_callback(n.queue_free)
static func _bubble(f: Fighter, r: float, secs: float) -> void:   # a dome that goes where its fighter goes
	if off: return
	var old := f.get_node_or_null("Bubble"); if old: old.name = "Old"; old.queue_free()
	var n := Node3D.new(); n.name = "Bubble"; f.add_child(n); volume(n, f, "dome", r, r)
	var tw := n.create_tween(); tw.tween_interval(secs); tw.tween_callback(n.queue_free)
static func _wedge(f: Fighter, reach: float, half: float) -> void:   # the cone in front of a fighter, up and down as well as sideways
	if off: return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var w := deg_to_rad(half); const N := 24; const K := 4
	var dot := func(i: int, k: int) -> Vector3: var a := TAU * i / N; var t := w * k / K; return Vector3(sin(t) * cos(a), sin(t) * sin(a), -cos(t))
	for i in N:
		for k in K:
			var q := [dot.call(i, k), dot.call(i + 1, k), dot.call(i + 1, k + 1), dot.call(i, k + 1)]
			for j in [0, 1, 2, 0, 2, 3]: st.set_normal(q[j]); st.add_vertex(q[j] * reach)
		var a: Vector3 = dot.call(i, K); var b: Vector3 = dot.call(i + 1, K)
		for v: Vector3 in [Vector3.ZERO, a, b]:
			var out := (a if v != b else b) * Vector3(1, 1, 0); st.set_normal((out.normalized() * cos(w) + Vector3(0, 0, sin(w))).normalized()); st.add_vertex(v * reach)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := _glass(f, 1000.0); mi.material_override = m; f.match_.add_child(mi)
	var d := (f.cmd.aim_at - f.head_pos()).normalized(); var from := f.head_pos() + d * 0.4
	mi.look_at_from_position(from, from + d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT); mi.scale = Vector3.ONE * 0.15; mi.reset_physics_interpolation()
	var mine := 0.5 if f == f.match_.me else 1.0
	var tw := mi.create_tween(); tw.tween_property(mi, "scale", Vector3.ONE, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_method(func(x): m.set_shader_parameter("power", x * mine), 1.0, 0.0, 0.35); tw.tween_callback(mi.queue_free); m.set_shader_parameter("power", mine)
	for i in 3:   # rings of it running outwards, so from your own eyes you see how far and how wide it goes
		var ring := TorusMesh.new(); ring.inner_radius = 0.95; ring.outer_radius = 1.0; ring.rings = 40; ring.ring_segments = 4
		var r := MeshInstance3D.new(); r.mesh = ring; var c: StandardMaterial3D = glow(Color(1.0, 0.97, 0.88), 0.75).duplicate(); r.material_override = c; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.match_.add_child(r)
		var b := Basis(Quaternion(Vector3.UP, d)) if d.y > -0.99 else Basis(); var wide := reach * tan(minf(w, 0.9)) * 0.8
		var go := func(x: float): r.transform = Transform3D(b.scaled(Vector3.ONE * lerpf(0.5, wide, x)), from + d * lerpf(1.4, reach * 0.9, x)); c.albedo_color.a = 0.75 * (1.0 - x) * (0.7 if f == f.match_.me else 1.0)
		go.call(0.0); r.visible = i == 0; var tr := r.create_tween(); tr.tween_interval(i * 0.07); tr.tween_callback(r.show); tr.tween_method(go, 0.0, 1.0, 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tr.tween_callback(r.queue_free)
static func thin(n: Node, from: float, to: float) -> void:   # see-through when it is close to whoever looks
	for x: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if x.mesh == null: continue
		for i in x.mesh.get_surface_count():
			var m := x.get_active_material(i) as BaseMaterial3D
			if m: m = m.duplicate(); m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER; m.distance_fade_min_distance = from; m.distance_fade_max_distance = to; x.set_surface_override_material(i, m)
			if m and x.material_override: x.material_override = m
const SUN := "shader_type spatial; render_mode unshaded, shadows_disabled, depth_prepass_alpha;
uniform float wide = 1.0; varying vec3 p; float h1(vec3 q){ return fract(sin(dot(q, vec3(127.1, 311.7, 74.7))) * 43758.5); }
float soft(vec3 q){ vec3 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h1(i), h1(i + vec3(1,0,0)), f.x), mix(h1(i + vec3(0,1,0)), h1(i + vec3(1,1,0)), f.x), f.y), mix(mix(h1(i + vec3(0,0,1)), h1(i + vec3(1,0,1)), f.x), mix(h1(i + vec3(0,1,1)), h1(i + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex(){ p = VERTEX / wide; }
void fragment(){ vec3 q = p * 7.0; float flow = soft(q + vec3(0.0, -TIME * 0.7, TIME * 0.4)); float cell = soft(q * 2.3 + flow * 2.4 - vec3(TIME * 0.5)); float vein = 1.0 - abs(cell * 2.0 - 1.0);
 float face = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); float heat = face * 0.78 + (flow - 0.5) * 0.42 + pow(vein, 5.0) * 0.20;
 vec3 c = mix(vec3(0.93, 0.33, 0.05), vec3(1.0, 0.60, 0.13), smoothstep(0.02, 0.34, heat)); c = mix(c, vec3(1.0, 0.82, 0.32), smoothstep(0.34, 0.62, heat)); ALBEDO = mix(c, vec3(1.0, 0.97, 0.80), smoothstep(0.62, 0.92, heat)); ALPHA = mix(0.2, 1.0, smoothstep(1.2, 4.0, length(VERTEX))); }"   # thin where it passes your own eye
const CORONA := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float size = 3.0;
void vertex(){ vec4 mid = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); float s = size * length(MODEL_MATRIX[0].xyz); vec3 away = normalize(mid.xyz); mid.xy += VERTEX.xy * s; mid.xyz += away * s * 0.2; POSITION = PROJECTION_MATRIX * mid; }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x); float ray = 0.5 + 0.5 * sin(a * 12.0 + TIME * 0.9); ray = mix(ray, 0.5 + 0.5 * sin(a * 7.0 - TIME * 1.3), 0.45);
 float reach = 0.66 + 0.34 * smoothstep(0.35, 0.95, ray); float soft = pow(clamp(1.0 - d / reach, 0.0, 1.0), 0.8); ALBEDO = mix(col.rgb, vec3(1.0, 0.97, 0.82), smoothstep(0.35, 0.75, soft)); ALPHA = soft * 0.95; }"
static func corona(size: float, c: Color) -> MeshInstance3D:   # the light that stands round a sun, with rays that turn slowly
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2, 2); mi.mesh = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = size * 2.0
	var m := ShaderMaterial.new(); m.shader = _shader("corona", CORONA); m.set_shader_parameter("size", size); m.set_shader_parameter("col", c.lerp(Color(1, 0.72, 0.25), 0.5)); mi.material_override = m; return mi
static func drop(secs: float, r: float, c: Color) -> Node3D:   # a sun on its way down, so you can see how long is left
	var n := Node3D.new()
	if off: return n
	var s := shot("sunball"); s.scale *= r / 1.5; n.add_child(s); n.position.y = 17.0
	thin(s, 2.0, 6.0)   # it may pass right by your own eye
	n.ready.connect(func(): var tw := n.create_tween(); tw.tween_property(n, "position:y", 0.4, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(n.hide))
	return n
static func _tail(c: Color) -> MeshInstance3D:   # thick behind the shot and thinning out to nothing
	var mi := MeshInstance3D.new(); var k := CylinderMesh.new(); k.top_radius = 0.0; k.bottom_radius = 0.075; k.height = 1.3; k.radial_segments = 10; k.rings = 1; k.cap_bottom = false
	mi.mesh = k; mi.material_override = glow(c, 0.85); mi.rotation.x = PI * 0.5; mi.position.z = 0.8; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi
const COMET := "shader_type spatial; render_mode unshaded, cull_back, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float power = 1.0; varying vec3 along;
void vertex(){ along = normalize((VIEW_MATRIX * vec4(MODEL_MATRIX[1].xyz, 0.0)).xyz); }
void fragment(){ vec3 look = normalize(VIEW); look = normalize(look - along * dot(look, along)); float in_ = abs(dot(normalize(NORMAL), look));
 float on = 1.0 - UV.y * 2.0; on = clamp(on, 0.0, 1.0); float run = 0.8 + 0.2 * sin(UV.y * 60.0 + TIME * 40.0 + UV.x * 12.6);
 float core = smoothstep(0.62, 1.0, in_) * (1.0 - UV.y * 2.0 * 0.8); ALBEDO = mix(col.rgb, vec3(1.0), clamp(core, 0.0, 1.0) * 0.75);
 ALPHA = clamp(smoothstep(0.0, 0.75, in_) * pow(on, 1.3) * run * power, 0.0, 1.0) * smoothstep(0.7, 2.6, -VERTEX.z); }"   # white-hot at the shot, then its colour, then nothing. Thin beside your own eye
const HALO := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float power = 1.0; uniform float size = 0.6;
void vertex(){ vec4 mid = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); float far_ = -mid.z; float s = size * (0.55 + far_ * 0.035) * smoothstep(0.6, 5.0, far_); mid.xy += VERTEX.xy * s; mid.z += 0.1; POSITION = PROJECTION_MATRIX * mid; }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float ray = max(0.0, 1.0 - abs(p.x * p.y) * 26.0) * max(0.0, 1.0 - d); float soft = pow(max(0.0, 1.0 - d), 2.0); float hot = smoothstep(0.34, 0.12, d);
 ALBEDO = mix(col.rgb, vec3(1.0), hot * 0.85); ALPHA = clamp(soft * 1.1 + hot * 0.8 + ray * 0.35, 0.0, 1.0) * power; }"   # the light round a shot. It never shrinks to nothing far away, so you can follow your own and see a foe's coming
const NO_TAIL := ["coatl", "cat", "sunball", "serpent", "rock"]
static var comets := {}
static func comet(spin: Node3D, o: Dictionary, who: Fighter) -> Node3D:   # the streak of light behind anything thrown: the faster, the longer. Its own colour, and a foe's is edged in theirs
	var look: String = o.get("look", "bolt")
	if off or look in NO_TAIL: return null
	var foe := who.match_.me != null and who.team != who.match_.me.team; var own := who == who.match_.me
	var c: Color = LOOK_COL.get(look, Color.WHITE)
	if foe: c = c.lerp(Look.foe(), 0.6)
	var n := Node3D.new(); var w := clampf(float(o.get("rad", 0.15)) * 1.0, 0.13, 0.3) * (1.0 if own or foe else 0.7)
	var key := [c, own or foe]
	if not comets.has("mesh"): var k := CylinderMesh.new(); k.top_radius = 1.0; k.bottom_radius = 0.12; k.height = 1.0; k.radial_segments = 12; k.rings = 5; k.cap_top = false; k.cap_bottom = false; comets.mesh = k
	if not comets.has(key): var q := ShaderMaterial.new(); q.shader = _shader("comet", COMET); q.set_shader_parameter("col", c); q.set_shader_parameter("power", 0.95 if key[1] else 0.55); comets[key] = q
	var mi := MeshInstance3D.new(); mi.mesh = comets.mesh; mi.material_override = comets[key]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not comets.has("quad"): var qm := QuadMesh.new(); qm.size = Vector2.ONE; comets.quad = qm
	var hk := [c, w, "halo"]
	if not comets.has(hk): var q := ShaderMaterial.new(); q.shader = _shader("halo", HALO); q.set_shader_parameter("col", c); q.set_shader_parameter("power", 1.0 if own or foe else 0.55); q.set_shader_parameter("size", w * (6.4 if own or foe else 4.6)); comets[hk] = q
	var h := MeshInstance3D.new(); h.mesh = comets.quad; h.material_override = comets[hk]; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.extra_cull_margin = 3.0; spin.add_child(h)
	mi.rotation.x = -PI * 0.5; mi.position.z = 0.5; mi.scale = Vector3(w, 1, w); n.add_child(mi); n.scale.z = 0.01; n.set_meta("long", clampf(float(o.get("speed", 40.0)) * 0.085, 1.6, 8.0)); spin.add_child(n)
	return n
static func side_shot(spin: Node3D, who: Fighter) -> void:   # a friend's shot is smaller and quieter than your own
	if off or who.match_.me == null or who == who.match_.me: return
	if who.team == who.match_.me.team: spin.scale *= 0.8
static func point_ring(r: float) -> MeshInstance3D:
	var m := ShaderMaterial.new(); m.shader = _shader("disc", DISC); m.set_shader_parameter("fill", 0.1); m.set_shader_parameter("px", 96.0)
	return _flat(r, m)
static func pillar() -> MeshInstance3D:   # a shaft of light over the lit altar, seen across the map
	var mi := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.7; c.bottom_radius = 0.7; c.height = 40.0; c.radial_segments = 8; c.cap_top = false; c.cap_bottom = false
	mi.mesh = c; mi.position.y = 21.5; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = _shader("pillar", "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform float power = 0.4;
void fragment(){ ALBEDO = col.rgb; float near = smoothstep(9.0, 26.0, length(VERTEX)); ALPHA = near * power * pow(UV.y * 2.0, 0.7) * 0.7 * (0.85 + 0.15 * sin(TIME * 2.0 + UV.y * 30.0)); }")
	mi.material_override = m
	return mi

static func _fade(n: Node3D, secs: float, grow := Vector3.ZERO) -> void:
	var tw := n.create_tween()
	if grow != Vector3.ZERO: tw.tween_property(n, "scale", grow, secs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else: tw.tween_interval(secs)
	tw.tween_callback(n.queue_free)

static func _ring(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	var n := disc(r, c); put(m, n, at + Vector3.UP * 0.12); n.scale = Vector3.ONE * 0.15
	_fade(n, 0.45, Vector3.ONE)
	var mm: ShaderMaterial = n.material_override
	n.create_tween().tween_method(func(a): mm.set_shader_parameter("col", Color(c, a)), 1.0, 0.0, 0.45).set_ease(Tween.EASE_IN)

static func _shard(at: Vector3, size: float) -> Node3D:
	var b := Art.prop("shard"); if b == null: b = Node3D.new()
	b.position = at; b.scale = Vector3.ONE * size; return b
static func _quake(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	_ring(m, at, r, c)
	var eye := m.get_viewport().get_camera_3d()
	for i in 14:   # slabs tip outwards along the edge, low enough to see everybody's feet, and none in front of your own nose
		var a := TAU * i / 14.0 + randf() * 0.3; var d := randf_range(0.5, 0.95) * r
		var p := at + Vector3(cos(a) * d, -0.7, sin(a) * d)
		if eye and Vector2(p.x - eye.global_position.x, p.z - eye.global_position.z).length() < 2.6: continue
		var b := _shard(p, randf_range(0.35, 0.72)); m.add_child(b); b.rotation = Vector3(sin(a) * 0.5, randf() * TAU, -cos(a) * 0.5)
		var tw := b.create_tween()
		tw.tween_property(b, "position:y", at.y + 0.04, 0.1).set_delay(d / r * 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(0.22 + randf() * 0.12); tw.tween_property(b, "position:y", at.y - 1.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(b.queue_free)

# --- particles ---
static func put(m: Node3D, n: Node3D, at: Vector3) -> void:   # into the world, where it belongs from its very first frame. The engine's smoothing would drag it in from the middle of the map
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; m.add_child(n); n.global_position = at
static func _burst(m: Node3D, at: Vector3, c: Color, n := 16, speed := 4.0, size := 0.13, pic := "fx_spark") -> void:
	if off: return
	var eye := m.get_viewport().get_camera_3d()
	if eye and eye.global_position.distance_to(at) < 1.3: return   # never in my own face
	var p := Effect.burst(pic, c, maxi(4, int(n * 0.6)), speed, size * 2.6, 0.6)
	put(m, p, at); p.emitting = true
	p.finished.connect(p.queue_free)
static func _dust(m: Node3D, at: Vector3, r: float, n := 14) -> void:   # kicked up off the floor, outwards. Every screen makes its own
	if off: return
	var p := Effect.smoke(0.9, Color(0.84, 0.79, 0.69, 0.85), n); p.direction = Vector3.RIGHT; p.flatness = 1.0; p.spread = 180.0; p.initial_velocity_min = r * 1.2; p.initial_velocity_max = r * 2.4; p.damping_min = r * 2.0; p.damping_max = r * 2.5; put(m, p, at + Vector3.UP * 0.3); p.finished.connect(p.queue_free)
static var struck_at := 0        # when the last star was shown: claws and quills land three at once, and one star is enough
static func _spark(m: Node3D, at: Vector3, c: Color) -> void:   # something lands: a star where it touched, a little larger from far off so you can tell you hit, and chips of light
	if off: return
	var eye := m.get_viewport().get_camera_3d(); var far := eye.global_position.distance_to(at) if eye else 10.0
	_burst(m, at, c, 13, 6.5, 0.1 * clampf(far / 7.0, 0.35, 1.2))
	if far < 1.0 or Time.get_ticks_msec() - struck_at < 50: return
	struck_at = Time.get_ticks_msec()
	var hit := Effect.one("fx_hit", Vector2.ONE * clampf(0.3 + far * 0.07, 0.4, 1.9), c.lightened(0.3)); put(m, hit, at + (eye.global_position - at).normalized() * 0.25 if eye else at); hit.scale = Vector3.ONE * 0.5; _fade(hit, 0.15, Vector3.ONE)
static func _petals(m: Node3D, at: Vector3, c: Color, n := 24, speed := 5.0) -> void:
	_burst(m, at, c, n, speed, 0.16, "fx_petal"); _burst(m, at, c.lightened(0.35), n / 2, speed * 0.7, 0.12, "fx_petal")
static func _heal(m: Node3D, at: Vector3) -> void: _burst(m, at, Color(0.55, 1, 0.6), 8, 2.5, 0.1)
static func _mend(f: Fighter, by: Fighter, x: float) -> void:   # green crosses that rise off whoever is being healed, more for more
	if not is_instance_valid(f): return
	f.match_.mended_by.emit(f, by, x)
	if off or f.body == null or f.body.own or f.has("hidden"): return
	var n := clampi(int(x / 14.0) + 1, 1, 7); var p := Effect.burst("fx_plus", Color(0.45, 1, 0.55), n, 0.5, 0.26, 0.75); p.explosiveness = 0.55; p.direction = Vector3.UP; p.spread = 12.0; p.initial_velocity_min = 0.9; p.initial_velocity_max = 1.7; p.gravity = Vector3(0, 0.3, 0); p.angle_max = 0.0; p.angular_velocity_min = 0.0; p.angular_velocity_max = 0.0; p.local_coords = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; p.emission_ring_axis = Vector3.UP; p.emission_ring_radius = f.d.r + 0.25; p.emission_ring_inner_radius = f.d.r + 0.1; p.emission_ring_height = f.d.h * 0.5
	f.add_child(p); p.position.y = f.d.h * 0.55; p.emitting = true; p.finished.connect(p.queue_free)
static func _boom(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	var eye := m.get_viewport().get_camera_3d(); var far := eye.global_position.distance_to(at) if eye else 20.0; var near := clampf(far / 14.0, 0.4, 1.0)   # close by it is drawn smaller: you must still see who you are fighting
	_burst(m, at, c, 14, r * 3.0, 0.16 * near)
	if far < r + 1.5: return   # from inside, a blast would only cover your eyes
	var hit := Effect.one("fx_hit", Vector2.ONE * 2.0, c); put(m, hit, at); hit.scale = Vector3.ONE * 0.3; _fade(hit, 0.14, Vector3.ONE * minf(r, 1.4 + r * 0.25) * 0.68 * near)   # a big blast shows its size on the floor; the flash itself stays small enough to see past
	var puff := Effect.smoke(minf(r * 0.42, 1.3) * near, Color(c.lerp(Color(0.8, 0.78, 0.76), 0.5), 0.6), 5); puff.lifetime = 0.5   # gone before it can hide anyone
	put(m, puff, at); puff.finished.connect(puff.queue_free)
static func fire() -> Node3D:   # tongues of flame in three flat tones that lick upwards, and a few sparks. Half a metre wide, a little over one tall
	var n := Node3D.new(); if off: return n
	var x := MeshInstance3D.new(); x.name = "Blaze"; var q := QuadMesh.new(); q.size = Vector2(1.5, 1.7); q.center_offset = Vector3(0, 0.62, 0); x.mesh = q; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := ShaderMaterial.new(); k.shader = _shader("blaze", BLAZE); k.set_shader_parameter("seed", randf() * 40.0); x.material_override = k; n.add_child(x)
	var up := Effect.burst("fx_glow", Color.WHITE, 5, 0.9, 0.09, 1.1); up.name = "Sparks"; up.one_shot = false; up.explosiveness = 0.0; up.spread = 14.0; up.gravity = Vector3(0, 0.9, 0); up.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; up.emission_box_extents = Vector3(0.25, 0.1, 0.25); up.position.y = 0.3; n.add_child(up)
	fire_col(n, Color(1, 0.6, 0.25)); return n
static func fire_col(p: Node3D, c: Color) -> void:
	var deep := c; if c.s > 0.12: deep = Color.from_hsv(c.h, maxf(c.s, 0.66), minf(c.v, 0.96))   # a pale flame has no shape against pale stone
	if p.has_node("Blaze"): p.get_node("Blaze").material_override.set_shader_parameter("col", deep)
	if p.has_node("Sparks"): p.get_node("Sparks").color = c.lightened(0.35)
static func vapour(r: float, c: Color, tall := 1.2) -> Node3D:
	if off: return Node3D.new()
	var p := Effect.smoke(1.5, Color(c, 0.3), int(r * 4), false); p.lifetime = 1.9; p.explosiveness = 0.0; p.spread = 25.0; p.initial_velocity_min = 0.2; p.initial_velocity_max = 0.7; p.gravity = Vector3.ZERO
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(r * 0.65, tall * 0.4, r * 0.65); p.position.y = tall * 0.4
	return p
static func cloud(at: Vector3, c: Color) -> Node3D:
	var n := Node3D.new(); n.position = at
	if not off:
		for i in 3: var x := Effect.one("fx_cloud_%d" % (i + 1), Vector2(6.5, 3.2) * randf_range(0.7, 1.0), c.lightened(0.2)); x.position = Vector3(randf_range(-2, 2), randf_range(-0.4, 0.4), randf_range(-1, 1)); n.add_child(x)
	return n
static func _bloom(c: Color) -> String:   # the flower nearest to a colour
	if c.s < 0.2: return "bloom_white"
	return "bloom_gold" if c.h > 0.06 and c.h < 0.4 else ("bloom_violet" if c.h > 0.55 and c.h < 0.85 else "bloom_pink")
static func flowers(r: float, n: int, c: Color, lit := true) -> Node3D:   # the ones that only dress the map are not lit, so they never outshine a fighter
	var o := Node3D.new()
	if off: return o
	for i in n:
		var a := randf() * TAU; var d := sqrt(randf()) * r; var h := randf_range(0.25, 0.6); var at := Vector3(cos(a) * d, 0, sin(a) * d)
		var x := Art.prop(_bloom(c) if lit else ["bloom_white", "bloom_violet", "bloom_pink", "bloom_gold"][randi() % 4]); if x == null: continue
		x.position = at; x.rotation.y = a * 3.0; x.scale = Vector3.ONE * h * 2.0; o.add_child(x)
		if not lit: for g_: GeometryInstance3D in x.find_children("*", "GeometryInstance3D", true, false): g_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g_.visibility_range_end = 40.0
	return o
const WEBBING := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float here = 0.0; uniform float fade = 1.0;
void fragment(){ if (UV.x > here) discard; float lit = smoothstep(here - 0.14, here, UV.x) * step(here, 0.999); ALBEDO = mix(vec3(0.34, 0.20, 0.56), vec3(0.96, 0.93, 1.0), max(lit, step(abs(UV.y - 0.5), 0.27))); ALPHA = 0.92 * fade; }"
static func _webbing(m: Node3D, at: Vector3, r: float, secs: float) -> void:   # a web spun outward over whatever ground there is, up steps and down again
	if off or not m is Match: return
	var spokes := 14; var turns := 7; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var knots := []
	for i in spokes:
		var a := TAU * i / spokes + sin(i * 4.1) * 0.07; var line := []
		for k in turns + 1:
			var p := at + Vector3(cos(a), 0, sin(a)) * r * k / turns; var hit := (m as Match).wall(p + Vector3.UP * 1.6, p + Vector3.DOWN * 5.0); line.append((hit.position if hit else p) - at + Vector3.UP * 0.10)
		knots.append(line)
	var thread := func(a: Vector3, b: Vector3, u0: float, u1: float, w: float) -> void:
		if absf(a.y - b.y) > 1.3: return   # not down into a pit
		var s := (b - a).cross(Vector3.UP).normalized() * w
		for v: Array in [[a - s, u0, 0.0], [a + s, u0, 1.0], [b + s, u1, 1.0], [a - s, u0, 0.0], [b + s, u1, 1.0], [b - s, u1, 0.0]]: st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
	for i in spokes:
		for k in turns:
			var u0 := float(k) / turns; var u1 := float(k + 1) / turns; thread.call(knots[i][k], knots[i][k + 1], u0, u1, 0.08)
			if k > 0:   # between the spokes it hangs in a little
				var a: Vector3 = knots[i][k]; var b: Vector3 = knots[(i + 1) % spokes][k]; var mid := (a + b) * 0.5; mid -= Vector3(mid.x, 0, mid.z) * 0.07
				thread.call(a, mid, u0, u0 - 0.02, 0.075); thread.call(mid, b, u0 - 0.02, u0, 0.075)
	var x := MeshInstance3D.new(); x.mesh = st.commit(); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var q := ShaderMaterial.new(); q.shader = _shader("webbing", WEBBING); x.material_override = q; put(m, x, at)
	var tw := x.create_tween(); tw.tween_method(func(v: float): q.set_shader_parameter("here", v), 0.0, 1.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_interval(maxf(0.1, secs - 0.95))
	tw.tween_method(func(v: float): q.set_shader_parameter("fade", v), 1.0, 0.0, 0.5); tw.tween_callback(x.queue_free)
static func web(r: float) -> Node3D:
	var o := Node3D.new()
	if off: return o
	var c := Color(0.66, 0.62, 0.74)
	for i in 8:
		var a := TAU * i / 8.0; var b := block(Vector3(r, 0.04, 0.06), c, Vector3(cos(a), 0, -sin(a)) * r * 0.5 + Vector3.UP * 0.1, true); b.rotation.y = a; o.add_child(b)
		for k in 3:
			var d := r * (k + 1) / 3.2; var p := Vector3(cos(a), 0, -sin(a)) * d; var q := Vector3(cos(a + TAU / 8.0), 0, -sin(a + TAU / 8.0)) * d
			var s := block(Vector3(p.distance_to(q), 0.03, 0.05), c, (p + q) * 0.5 + Vector3.UP * 0.1, true); s.rotation.y = a + TAU / 16.0 + PI * 0.5; o.add_child(s)
	return o
static func thorns(r: float) -> Node3D:
	var o := Node3D.new()
	if off: return o
	for i in 16:
		var a := randf() * TAU; var d := sqrt(randf()) * r; var h := randf_range(0.5, 1.3)
		var b := Art.prop("briar"); if b == null: return o
		b.position = Vector3(cos(a) * d, 0, sin(a) * d); b.rotation = Vector3(randf_range(-0.25, 0.25), randf() * TAU, randf_range(-0.25, 0.25)); b.scale = Vector3(1.0, h, 1.0); o.add_child(b)
	return o

# --- lines ---
static func _beam(m: Node3D, a: Vector3, b: Vector3, c: Color, w := 0.08, secs := 0.06) -> void:
	if off or a.distance_to(b) < 0.1: return
	var eye := m.get_viewport().get_camera_3d()   # a line that starts at your own hand begins a little way out and thinner
	if eye and a.distance_to(b) > 2.5 and a.distance_to(eye.global_position) < 2.0:
		var hands := Projectile.view; w *= 0.7
		if w < 0.16 and is_instance_valid(hands) and hands.is_visible_in_tree(): a = hands.tip(); blink(hands.held if is_instance_valid(hands.held) else hands, a, c, 0.3)
		else: a += (b - a).normalized() * 1.3
	var n := _ray(c, w, a.distance_to(b)); m.add_child(n); n.look_at_from_position((a + b) * 0.5, b, Vector3.UP if absf((b - a).normalized().y) < 0.98 else Vector3.RIGHT); n.reset_physics_interpolation()
	_fade(n, secs, Vector3(0.15, 0.15, 1))   # it thins out rather than blinking off
static var _rays := {}
static func _ray(c: Color, w: float, long: float) -> Node3D:   # a round streak of light along Z: white-hot in the middle, soft at its edges and ends
	var n := Node3D.new(); var mi := MeshInstance3D.new(); n.add_child(mi)
	if not _rays.has("mesh"): var k := CylinderMesh.new(); k.top_radius = 1.0; k.bottom_radius = 1.0; k.height = 1.0; k.radial_segments = 14; k.rings = 1; k.cap_top = false; k.cap_bottom = false; _rays.mesh = k
	if not _rays.has(c): var q := ShaderMaterial.new(); q.shader = _shader("ray", RAY); q.set_shader_parameter("col", c); _rays[c] = q
	mi.mesh = _rays.mesh; mi.material_override = _rays[c]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.rotation.x = PI * 0.5; mi.scale = Vector3(w * 0.8, long, w * 0.8); return n
const ARC := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled; uniform float left = 1.0; uniform float down = 1.0; uniform vec3 col : source_color = vec3(1.0, 0.60, 0.04);
void fragment(){ float d = abs(UV.y * 2.0 - 1.0); float thick = COLOR.r; float core = 1.0 - smoothstep(0.20 * left, 0.20 * left + 0.10, d); float halo = 1.0 - smoothstep(0.30, 1.0, d);
 float shiver = 0.85 + 0.15 * sin(UV.x * 60.0 - TIME * 90.0); vec3 c = mix(col, vec3(1.0, 0.86, 0.36), smoothstep(0.55, 1.0, halo)); ALBEDO = mix(c, vec3(1.0, 1.0, 0.97), core); float head = 1.0 - smoothstep(down - 0.05, down, UV.x);
 ALPHA = clamp(max(core, halo * 0.95 * shiver) * smoothstep(0.0, 0.35, left) * mix(0.8, 1.0, thick), 0.0, 1.0) * head; }"
static func _crook(a: Vector3, b: Vector3, fine: float, wild: float) -> Array:   # a path that breaks, and whose pieces break again, as lightning does
	var out := [a, b]; var size := a.distance_to(b)
	while size > fine:
		var more_ := [out[0]]
		for i in out.size() - 1:
			var p: Vector3 = out[i]; var q: Vector3 = out[i + 1]; var on := (q - p).normalized(); var side := on.cross(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)).normalized()
			more_.append(p.lerp(q, randf_range(0.36, 0.64)) + side * size * wild * randf_range(0.45, 1.0)); more_.append(q)
		out = more_; size *= 0.5
	return out
static func thread(im: ImmediateMesh, path: Array, w: float, eye: Vector3) -> void:   # one thin line of light through these points, turned to the eye and pointed at both ends
	var n := path.size() - 1; var rims := []
	for i in n + 1:
		var on: Vector3 = (path[mini(i + 1, n)] - path[maxi(i - 1, 0)]).normalized(); rims.append(on.cross(eye - path[i]).normalized() * w * 2.4 * sin(PI * clampf((i + 0.35) / (n + 0.7), 0.0, 1.0)))
	for i in n:
		var o: Vector3 = path[i]; var p: Vector3 = path[i + 1]; var x: Vector3 = rims[i]; var y: Vector3 = rims[i + 1]
		for q: Array in [[o - x, i, 0.0], [o + x, i, 1.0], [p + y, i + 1, 1.0], [o - x, i, 0.0], [p + y, i + 1, 1.0], [p - y, i + 1, 0.0]]:
			im.surface_set_color(Color.WHITE); im.surface_set_uv(Vector2(q[1] / float(n), q[2])); im.surface_add_vertex(q[0])
static func _jag(m: Node3D, a: Vector3, b: Vector3, w0: float, w1: float, step: float, forks := 0) -> void:   # lightning, from a down to b: a white-hot thread in a golden glow, with forks that thin out to nothing
	if off or a.distance_to(b) < 0.1: return
	var cam := m.get_viewport().get_camera_3d(); var eye: Vector3 = cam.global_position if cam else a + Vector3.BACK; var along := (b - a).normalized(); var long := a.distance_to(b); var fine := step * 0.36
	var main_ := _crook(a, b, fine, 0.19); var lines := [[main_, w0, w1, 0.0, 1.0, 1.0]]
	for k in forks * 2:
		var u := randf_range(0.15, 0.8); var i := clampi(int(u * main_.size()), 1, main_.size() - 2); var o: Vector3 = main_[i]; var away := along.cross(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)).normalized()
		var far := long * randf_range(0.14, 0.30) * (1.0 if k < forks else 0.55); lines.append([_crook(o, o + (along * 0.8 + away).normalized() * far, fine, 0.2), lerpf(w0, w1, u) * (0.6 if k < forks else 0.4), 0.0, u, minf(u + far / long, 1.0), 0.0])
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Array in lines:
		var path: Array = l[0]; var rims := []; var n: int = path.size() - 1
		for i in n + 1:
			var u := float(i) / n; var here: Vector3 = path[i]; var on: Vector3 = (path[mini(i + 1, n)] - path[maxi(i - 1, 0)]).normalized()
			var w: float = lerpf(l[1], l[2], u) * 2.2 * clampf(eye.distance_to(here) / 7.0, 0.08, 1.6); rims.append([on.cross(eye - here).normalized() * w, lerpf(l[3], l[4], u)])
		for i in n:
			var c := Color(l[5], 0, 0); var o: Vector3 = path[i]; var p: Vector3 = path[i + 1]; var x: Array = rims[i]; var y: Array = rims[i + 1]
			for q: Array in [[o - x[0], x[1], 0.0], [o + x[0], x[1], 1.0], [p + y[0], y[1], 1.0], [o - x[0], x[1], 0.0], [p + y[0], y[1], 1.0], [p - y[0], y[1], 0.0]]:
				im.surface_set_color(c); im.surface_set_uv(Vector2(q[1], q[2])); im.surface_add_vertex(q[0])
	im.surface_end(); var mi := MeshInstance3D.new(); mi.mesh = im; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(mi)
	var mat_ := ShaderMaterial.new(); mat_.shader = _shader("arc", ARC); mi.material_override = mat_; mat_.set_shader_parameter("down", 0.35)
	var set_ := func(v: float, what: String) -> void: mat_.set_shader_parameter(what, v)
	var tw := mi.create_tween(); tw.tween_method(set_.bind("down"), 0.35, 1.06, 0.035); tw.tween_interval(0.055); tw.tween_method(set_.bind("left"), 1.0, 0.35, 0.03); tw.tween_method(set_.bind("left"), 0.35, 1.0, 0.02); tw.tween_method(set_.bind("left"), 1.0, 0.0, 0.2); tw.tween_callback(mi.queue_free)
static func _zap(m: Node3D, a: Vector3, b: Vector3) -> void:
	if off: return
	var eye := m.get_viewport().get_camera_3d(); var hands := Projectile.view   # your own leaps from your weapon, not from under your chin
	if eye and a.distance_to(b) > 2.5 and a.distance_to(eye.global_position) < 2.0:
		if is_instance_valid(hands) and hands.is_visible_in_tree(): a = hands.tip(); blink(hands.held if is_instance_valid(hands.held) else hands, a, Color(1, 0.9, 0.55), 0.3)
		else: a += (b - a).normalized() * 1.3
	_jag(m, a, b, 0.17, 0.11, 0.8, 1); _spark(m, b, Color(1, 0.9, 0.55))
static func _clap(m: Node3D, at: Vector3, r: float) -> void:   # thunder struck into the ground: it splits, and lightning runs out along it to the very edge
	if off: return
	for i in 9: var a := TAU * (i + randf() * 0.5) / 9.0; var way := Vector3(cos(a), 0, sin(a)); _jag(m, at + way * 1.4 + Vector3.UP * 0.25, at + way * r + Vector3.UP * 0.2, 0.2, 0.06, 0.8, 1)
	for i in 5: var a := TAU * (i + randf() * 0.4) / 5.0; var on := at + Vector3(cos(a), 0, sin(a)) * r * 0.8; _jag(m, on + Vector3(randf_range(-1.5, 1.5), 14, randf_range(-1.5, 1.5)), on, 0.3, 0.09, 1.5, 2); _burst(m, on, Color(1, 0.9, 0.6), 6, 4.0)
	_split(m, at, r * 0.95)
static func _split(m: Node3D, at: Vector3, r: float) -> void:   # the ground glows through its cracks for a moment
	var burnt := lava(r, Color(1, 0.78, 0.25)); for f in burnt.get_children().slice(1): f.free()
	m.add_child(burnt); burnt.position = at; var s2: ShaderMaterial = burnt.get_child(0).material_override; var fade := burnt.create_tween(); fade.tween_interval(0.35); fade.tween_method(func(v): s2.set_shader_parameter("open", v), 1.0, 0.0, 0.4); fade.tween_callback(burnt.queue_free)
static func _strike(m: Node3D, at: Vector3, r: float) -> void:   # a thunderbolt out of the sky
	if off: return
	_jag(m, at + Vector3(randf_range(-2, 2), 18, randf_range(-2, 2)), at, 0.35, 0.09, 1.6, 3)
	_split(m, at, r * 0.75)
	_ring(m, at, r, Color(1, 0.86, 0.45)); _burst(m, at, Color(1, 0.9, 0.6), 14, 6.0)
const SPLAT := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float open = 0.0; uniform float seed = 0.0;
void fragment(){ vec2 p = (UV - 0.5) * 2.0; float d = length(p), a = atan(p.x, p.y); float arms = 0.60 + 0.13 * sin(a * 5.0 + seed) + 0.11 * sin(a * 8.0 - seed * 2.0) + 0.08 * sin(a * 13.0 + seed * 3.0);
 float body = arms * open - d; vec2 q = p * 3.4 + seed; vec2 i = floor(q), f = fract(q) - 0.5; vec2 h = fract(sin(vec2(dot(i, vec2(127.1, 311.7)), dot(i, vec2(269.5, 183.3)))) * 43758.5); float drop = (0.05 + 0.17 * h.x) * step(d, 0.95 * open) - length(f - (h - 0.5) * 0.5);
 float on = max(body, drop * 0.5); float e = max(fwidth(on), 0.006); float shine = smoothstep(0.10, 0.11 + e, body) * smoothstep(0.55, 0.62, sin(a * 3.0 + d * 9.0 + seed)); ALBEDO = mix(col.rgb, col.rgb * 2.4 + 0.08, shine * 0.6); ALPHA = smoothstep(0.0, e, on) * col.a; }"   # something wet thrown on the ground
static func splat(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("splat", [m, at, r, c]): _splat(m, at, r, c)
static func _splat(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	if m is Match: var below: Dictionary = m.wall(at + Vector3.UP * 0.2, at + Vector3.DOWN * 6.0, 1); at = below.position if below else at   # off a body it drips down to the floor
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(r, r) * 2.0; mi.mesh = q; var s := ShaderMaterial.new(); s.shader = _shader("splat", SPLAT); s.set_shader_parameter("col", Color(c, 0.92)); s.set_shader_parameter("seed", randf() * 6.0); mi.material_override = s; put(m, mi, at + Vector3.UP * 0.06)
	var tw := mi.create_tween(); tw.tween_method(func(x): s.set_shader_parameter("open", x), 0.1, 1.0, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); tw.tween_interval(1.6)
	tw.tween_method(func(x): s.set_shader_parameter("open", x), 1.0, 0.0, 0.9).set_ease(Tween.EASE_IN); tw.tween_callback(mi.queue_free)
	for i in 9:   # and gouts of it that leap up and fall back
		var b := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = randf_range(0.09, 0.22); sp.height = sp.radius * 2.6; sp.radial_segments = 14; sp.rings = 7; b.mesh = sp; b.material_override = wet(c); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; put(m, b, at)
		var a := randf() * TAU; var out := Vector3(cos(a), 0, sin(a)) * randf_range(0.4, 0.9) * r; var up := randf_range(1.2, 2.6); var fly := b.create_tween(); fly.tween_method(func(u: float) -> void: b.position = at + out * u + Vector3.UP * up * 4.0 * u * (1.0 - u); var go: Vector3 = out + Vector3.UP * up * 4.0 * (1.0 - 2.0 * u); b.quaternion = Quaternion(Vector3.UP, go.normalized()); b.scale = Vector3(1, 1.0 + go.length() * 0.07, 1) * lerpf(1.0, 0.55, u), 0.0, 1.0, randf_range(0.4, 0.6)); fly.tween_callback(b.queue_free)
static func _slash(f: Fighter, reach: float, cone: float, dir: Vector3) -> void:
	if off: return
	var hands := Projectile.view
	if is_instance_valid(hands) and hands.f == f and hands.jabbing > 0.0 and cone < 165.0 and hands.is_visible_in_tree(): return   # Streak draws that one
	# a crescent swept through the air: thin at both ends, brightest where the blade is
	var im := ImmediateMesh.new(); var mi := MeshInstance3D.new(); mi.mesh = im; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not mats.has("slash"):
		var g := StandardMaterial3D.new(); g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.vertex_color_use_as_albedo = true; g.cull_mode = BaseMaterial3D.CULL_DISABLED; mats["slash"] = g
	mi.material_override = mats["slash"]; put(f.match_, mi, f.chest())
	if cone < 35.0:   # a thrust: a sliver of light that runs out along the blade
		var side := dir.cross(Vector3.UP).normalized() * 0.09
		var thrust := func(t: float) -> void:
			im.clear_surfaces(); var a := lerpf(0.5, reach * 0.75, t); var b := lerpf(reach * 0.6, reach, minf(t * 2.0, 1.0))
			for across: Vector3 in [side, side.cross(dir)]:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
				for i in 13:
					var u := i / 12.0; var w := sin(u ** 1.6 * PI) * (1.0 - t * 0.7); var at := dir * lerpf(a, b, u) + Vector3.DOWN * 0.1
					im.surface_set_color(Color(f.d.color.lerp(Color.WHITE, 0.5), 0.9 * u * (1.0 - t))); im.surface_add_vertex(at + across * w); im.surface_add_vertex(at - across * w)
				im.surface_end()
		thrust.call(0.0); var go := mi.create_tween(); go.tween_method(thrust, 0.0, 1.0, 0.16); go.tween_callback(mi.queue_free); return
	var tone: Color = f.d.color.lerp(Look.foe(), 0.35) if is_foe(f) else f.d.color; var pale := tone.lerp(Color.WHITE, 0.75); var wide := maxf(cone * 0.8, 95.0); var lift := 0.48 if f == f.match_.me else 0.0; var near := 0.62 if f == f.match_.me else 0.8
	var sweep := func(t: float) -> void:   # from the right shoulder down across to the left, the way the weapon goes
		im.clear_surfaces(); var tip := minf(t * 1.7, 1.0); var tail := clampf(t * 1.7 - 0.6, 0.0, 0.97); var left := 1.0 - smoothstep(0.6, 1.0, t)
		for band in 2:   # a soft wake in the fighter's colour, and in front of it the bright line the edge has drawn
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in 25:
				var k := i / 24.0; var u := lerpf(tail, tip, k); var d := dir.rotated(Vector3.UP, deg_to_rad(wide * (u - 0.45))); var fat := pow(k, 0.8) * (1.0 - smoothstep(0.9, 1.0, k) * 0.9)
				var at := d * reach * near + Vector3.UP * (lift + 0.35 - u * 0.75 - 0.2 * sin(u * PI)); var back := Vector3.UP * 0.85 - d * 0.5
				im.surface_set_color(Color(pale if band else tone, (0.95 if band else 0.62) * minf(k * 2.0, 1.0) * left)); im.surface_add_vertex(at)
				im.surface_set_color(Color(pale if band else tone, (0.95 if band else 0.0) * minf(k * 2.0, 1.0) * left)); im.surface_add_vertex(at + back * fat * (0.06 if band else 0.5))
			im.surface_end()
	sweep.call(0.2); var tw := mi.create_tween(); tw.tween_method(sweep, 0.2, 1.0, 0.24); tw.tween_callback(mi.queue_free)
const DUST := {"hyacinthus": "fx_petal", "persephone": "fx_petal", "xochipilli": "fx_petal", "hun_batz": "fx_leaf", "atalanta": "fx_leaf", "charon": "fx_drop", "poseidon": "fx_drop", "siren": "fx_drop"}
const CAST := {"bolt": Color(1, 0.92, 0.6), "soul": Color(0.78, 0.55, 1), "orb": Color(0.55, 1, 0.8), "rot": Color(0.75, 0.95, 0.4), "dawn": Color(1, 0.85, 0.45), "blossom": Color(1, 0.6, 0.85), "slag": Color(1, 0.6, 0.25), "ember": Color(1, 0.65, 0.3), "quill": Color(1, 0.85, 0.45), "moon": Color(0.8, 0.88, 1), "thorn": Color(1, 0.65, 0.85), "coin": Color(0.55, 1, 0.9), "flame": Color(1, 0.6, 0.25), "sunball": Color(1, 0.75, 0.35), "spore": Color(0.9, 0.55, 1),
	"sun": Color(1, 0.85, 0.4), "sunarrow": Color(1, 0.8, 0.4), "dart": Color(0.7, 0.9, 1), "sand": Color(1, 0.8, 0.5), "silk": Color(0.93, 0.88, 1), "plume": Color(0.5, 1, 0.7), "water": Color(0.6, 0.9, 1), "wave": Color(0.6, 0.9, 1),
	"venom": Color(0.7, 1, 0.4), "note": Color(1, 0.7, 0.95), "lullaby": Color(1, 0.7, 0.95), "spark": Color(0.6, 0.85, 1), "ink": Color(0.75, 0.6, 1), "chain": Color(0.78, 0.55, 1)}
static func blink(on: Node3D, at: Vector3, c: Color, size: float) -> void:   # opens at once, hangs for a moment, gone in a sixth of a second
	var n := Node3D.new(); n.add_child(Effect.one("fx_glow", Vector2.ONE * size, Color(c, 0.9))); var star := Effect.one("fx_hit", Vector2.ONE * size * 0.62, c.lightened(0.6)); n.add_child(star)
	on.add_child(n); n.position = on.to_local(at); var whole := Vector3.ONE / maxf(on.global_basis.get_scale().x, 0.01); n.scale = whole * 0.6
	var tw := n.create_tween(); tw.tween_property(n, "scale", whole, 0.04).set_ease(Tween.EASE_OUT); tw.tween_interval(0.03); tw.tween_property(n, "scale", whole * 0.05, 0.1); tw.tween_callback(n.queue_free)
static func _trail(f: Fighter, secs: float, c: Color) -> void:
	if off: return
	if not f.body.own: Wake.after(f, secs, c)
	var p := Effect.burst(DUST.get(f.hero, "fx_spark"), c.lightened(0.2), 14, 1.2, 0.22, 0.45); p.one_shot = false; p.explosiveness = 0.0; p.local_coords = false; p.gravity = Vector3(0, -1.0, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.35, 0.7, 0.35); p.position.y = 0.9
	f.add_child(p)
	var tw := p.create_tween(); tw.tween_interval(secs); tw.tween_callback(p.set_emitting.bind(false)); tw.tween_interval(0.8); tw.tween_callback(p.queue_free)
static func _escort(f: Fighter, what: String, n: int, secs: float, ward: bool, circling: float) -> void:
	if not off: Escort.gather(f, what, n, secs, ward, circling)
static func _cone(f: Fighter, reach: float, c: Color) -> void:
	if off: return
	for k in 4:
		var d := reach * (k + 1) / 4.0
		for i in 9:
			var a := deg_to_rad(-55 + i * 13.75); var p := f.head_pos() + f.facing().rotated(Vector3.UP, a) * d
			_spark(f.match_, p, c) if i % 3 == k % 3 else _beam(f.match_, p, p + f.facing().rotated(Vector3.UP, a) * 0.9, c, 0.09, 0.12 + k * 0.05)

static func _shield(f: Fighter, on: bool) -> void:   # Achilles' raised shield
	if off: return
	var s: Aegis = f.get_node_or_null("Shield")
	if s == null: s = Aegis.new(f); f.add_child(s)
	s.on = on

static func _text(m: Node3D, at: Vector3, t: String, c: Color) -> void:
	if off or not numbers.is_valid(): return
	numbers.call(at, t, c)

# --- ultimates ---
static func sigil(k: String, c: Color, px := 0.3) -> Node3D:   # an ability's icon standing in the air, light at the front and dark behind it
	var n := Node3D.new(); var pic := Art.tex("icons", k); if pic == null: pic = Art.tex("icons", "fall")
	for i in 4:
		var q := QuadMesh.new(); q.size = Vector2.ONE * px * 11.0; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = pic; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = c.lightened(0.25) if i == 0 else c.darkened(0.55); q.material = m
		var mi := MeshInstance3D.new(); mi.mesh = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = Vector3(0.07, -0.07, 0.12) * px * i; n.add_child(mi)
	return n
const SHAFT := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color;
void fragment(){ float in_ = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 2.0); float run = 0.75 + 0.25 * sin(UV.x * 44.0 + sin(UV.y * 9.0 - TIME * 14.0) * 1.5);
 ALBEDO = mix(col.rgb, vec3(1.0), 0.35 * in_); ALPHA = in_ * run * 0.34 * smoothstep(0.0, 0.5, UV.y) * smoothstep(1.0, 0.93, UV.y); }"   # brightest through the middle, soft at the edges, gone towards the sky
const RAY := "shader_type spatial; render_mode unshaded, cull_back, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; varying float far_; varying vec3 along;
void vertex(){ far_ = length(MODEL_MATRIX[1].xyz); along = normalize((VIEW_MATRIX * vec4(MODEL_MATRIX[1].xyz, 0.0)).xyz); }   // how long it is: the ends are soft for a hand's breadth, whatever the length
void fragment(){ vec3 look = normalize(VIEW); look = normalize(look - along * dot(look, along));   // across the ray, so it is as bright seen along its length, from your own hand
 float in_ = abs(dot(normalize(NORMAL), look)); float run = sin(UV.x * 50.3 + sin(UV.y * 13.0 - TIME * 30.0) * 2.0) * 0.5 + 0.5;
 float core = smoothstep(0.80, 1.05, in_ + run * 0.10); ALBEDO = mix(col.rgb, vec3(1.0), core * 0.7); ALPHA = max(core, smoothstep(0.05, 0.7, in_) * (0.45 + 0.25 * run)) * smoothstep(0.0, 0.25, UV.y * far_) * smoothstep(0.0, 0.25, (1.0 - UV.y) * far_);
 float fat = length(MODEL_MATRIX[0].xyz) / max(-VERTEX.z, 0.01); ALPHA *= max(1.0 - smoothstep(0.06, 0.13, fat), smoothstep(1.5, 4.0, -VERTEX.z)); }   // one that passes right by your eye thins out instead of hiding the fight"
const BLAZE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.6, 0.25, 1.0); uniform float seed = 0.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ vec3 at = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - at; to.y = 0.0; to = normalize(to + vec3(0.0001)); vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to)); float s = length(MODEL_MATRIX[1].xyz);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + right * VERTEX.x * s + vec3(0.0, VERTEX.y * s, 0.0), 1.0); }
float tongue(vec2 p, float at, float wide, float tall, float sd){   // 1 in the heart, 0 at the edge: round below, drawn out to a point that sways
	float h = p.y / tall; float t = TIME * 1.0 + sd; float sway = (soft(vec2(h * 1.8 - t * 2.4, sd)) - 0.5) * 0.55 * h; float beat = 0.86 + 0.28 * soft(vec2(t * 2.7, sd + 7.0));
	h /= beat; if (h < 0.0 || h > 1.0) return -1.0;
	float w = wide * pow(max(h, 0.0001), 0.42) * pow(1.0 - h, 0.85) * 1.75; return (1.0 - abs(p.x - at - sway) / max(w, 0.001)) * min(1.0, (1.0 - h) * 2.2); }
void fragment(){
	vec2 p = vec2((UV.x - 0.5) * 1.5, (1.0 - UV.y) * 1.7); float s = seed;
	p.x += (soft(vec2(p.y * 3.2 - TIME * 2.6, s)) - 0.5) * 0.16 * p.y; float d1 = tongue(p, 0.0, 0.40, 1.45, s); float d2 = tongue(p, -0.25, 0.26, 0.95, s + 11.0); float d3 = tongue(p, 0.24, 0.27, 1.06, s + 23.0);
	float d = log(exp(d1 * 7.0) + exp(d2 * 7.0) + exp(d3 * 7.0)) / 7.0;   // the tongues run into one another
	float lick = tongue(p - vec2(0.10 * sin(s + floor(TIME * 1.1 + s)), 0.75 + 0.75 * fract(TIME * 1.1 + s)), 0.0, 0.09, 0.30, s + 5.0) * (1.0 - fract(TIME * 1.1 + s)); if (d < 0.0) d = max(d, lick);   // now and then one tears loose
	float e = clamp(fwidth(d), 0.01, 0.06) * 1.2; float a = smoothstep(0.02, 0.14 + e, d);
	float curl = soft(vec2(p.x * 5.0 + s, p.y * 3.4 - TIME * 3.1)) - 0.5; float k = clamp(d * 0.95 + curl * 0.42 - p.y * 0.16 + 0.05, 0.0, 1.0);   // the heat inside rolls upwards
	float warm = smoothstep(0.0, 0.3, col.r - col.b); vec3 heart = mix(vec3(0.86, 0.97, 1.0), vec3(1.0, 0.90, 0.60), warm); vec3 mid = mix(col.rgb, mix(vec3(0.45, 0.85, 1.0), vec3(1.0, 0.66, 0.22), warm), 0.45);
	vec3 c = mix(col.rgb * 0.92, mid, smoothstep(0.12, 0.5, k)); c = mix(c, heart, smoothstep(0.42, 0.78, k));
	float haze = pow(max(1.0 - length((p - vec2(0.0, 0.62)) / vec2(0.75, 0.85)), 0.0), 1.6) * 0.30; c = mix(mid, c, a); a = max(a, haze);
	ALBEDO = c; ALPHA = a * 0.95 * mix(0.12, 1.0, smoothstep(0.9, 3.4, length((VIEW_MATRIX * MODEL_MATRIX[3]).xyz) / max(length(MODEL_MATRIX[1].xyz), 0.2))) * smoothstep(0.35, 1.1, -(VIEW_MATRIX * MODEL_MATRIX[3]).z);
}"
const AURA := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 col : source_color = vec4(1.0); uniform float power = 1.0; uniform float back = 0.7; uniform float seed = 0.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex(){   // turns to face you, upright, and stands a step behind its fighter: the fire is round them, never over them
	vec3 at = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - at; to.y = 0.0; to = normalize(to + vec3(0.0001)); vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + right * VERTEX.x + vec3(0.0, VERTEX.y, 0.0) - to * back, 1.0);
}
void fragment(){
	float x = UV.x * 2.0 - 1.0; float h = 1.0 - UV.y; float t = TIME + seed; x *= 1.0 + 0.55 * pow(1.0 - smoothstep(0.0, 0.3, h), 2.0);
	x += (soft(vec2(h * 3.0 - t * 1.6, 3.0)) - 0.5) * 0.3 * h;
	float lick = soft(vec2(x * 4.5 + 9.0, h * 2.2 - t * 2.6)) * 0.65 + soft(vec2(x * 9.0, h * 4.5 - t * 4.2)) * 0.35;
	float e = pow(abs(x) / 0.8, 2.0) * (1.0 + 0.5 * h) + pow(h / max(power, 0.01), 2.6) * 1.1 + (lick - 0.42) * 1.5 * smoothstep(0.05, 0.6, h);
	float d = 1.0 - e; if (d < 0.0) discard;
	float lip = 1.0 - smoothstep(0.13, 0.17, d); float core = smoothstep(0.5, 0.56, d);
	ALBEDO = mix(pow(col.rgb, vec3(1.7)), vec3(1.0), lip * 0.45 + core * 0.12);
	ALPHA = (0.55 + lip * 0.3 + core * 0.08) * smoothstep(0.0, 0.07, h) * power;
}"
static func _aura(f: Fighter, c: Color) -> MeshInstance3D:
	var x := MeshInstance3D.new(); var q := QuadMesh.new(); var tall: float = f.d.h * 1.45; q.size = Vector2(f.d.r * 2.0 + 1.5, tall); q.center_offset = Vector3(0, tall * 0.5, 0); x.mesh = q; x.extra_cull_margin = 2.0
	var m := ShaderMaterial.new(); m.shader = _shader("aura", AURA); m.set_shader_parameter("col", c); m.set_shader_parameter("back", f.d.r + 0.35); m.set_shader_parameter("seed", randf() * 40.0); x.material_override = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	x.create_tween().tween_method(func(k): m.set_shader_parameter("power", k), 0.0, 1.0, 0.3); return x
static func _might(f: Fighter, secs: float, c: Color) -> void:   # for as long as an ultimate lasts its fighter burns with it: flames at the feet and sparks rising, never over the body
	var old := f.get_node_or_null("Might"); if old: old.name = "Old"; old.queue_free()
	var n := Node3D.new(); n.name = "Might"; f.add_child(n)
	var tone := c.lerp(Look.foe(), 0.45) if is_foe(f) else c
	var worn := Regalia.on(f, secs)
	if worn: n.add_child(worn)
	n.add_child(_aura(f, tone))
	var bit: String = DUST.get(f.hero, "fx_glow"); var up := Effect.burst(bit, tone.lightened(0.35), 14, 1.6, 0.16 if bit == "fx_glow" else 0.24, 1.0); up.one_shot = false; up.explosiveness = 0.0; up.gravity = Vector3(0, 2.4, 0); up.spread = 25.0; up.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; up.emission_ring_axis = Vector3.UP; up.emission_ring_radius = f.d.r + 0.45; up.emission_ring_inner_radius = f.d.r + 0.25; up.emission_ring_height = 0.2; n.add_child(up)
	f.died.connect(func(_k): if is_instance_valid(n): n.queue_free(), CONNECT_ONE_SHOT)
	var tw := f.create_tween(); tw.tween_interval(secs); tw.tween_callback(func(): if is_instance_valid(n): n.queue_free())
static func _unleash(f: Fighter, secs := 0.0) -> void:   # the moment of an ultimate: a pillar of light, the ground gives way, and its sign stands over the caster
	if off: return
	var m := f.match_; var at := f.global_position; var foe := is_foe(f); var c: Color = f.d.color; var mine := f == m.me
	_ring(m, at, 7.0, c); _burst(m, at + Vector3.UP, c.lightened(0.3), 60, 11.0, 0.2)
	for i in 10:   # slabs thrown up in a ring, away from the caster's own eyes
		var a := TAU * i / 10.0; var d := Vector3(cos(a), 0, sin(a)); var s := _shard(at + d * (3.6 if mine else 2.2), randf_range(0.25, 0.5))
		m.add_child(s); s.rotation = Vector3(randf(), a, randf()); var up := randf_range(0.7, 1.6)
		var ts := s.create_tween(); ts.tween_property(s, "position", at + d * (4.8 if mine else 3.4) + Vector3.UP * up, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		ts.tween_property(s, "position", at + d * (5.3 if mine else 3.9) + Vector3.DOWN * 0.6, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); ts.tween_callback(s.queue_free)
	if secs > 0.0 and not mine: _might(f, secs, c)
	elif secs > 0.0:   # my own: only what would reach into my sight
		var worn := Regalia.on(f, secs)
		if worn: worn.mine = true; f.add_child(worn)
	if mine or f.hero == "medusa": return   # your own sign is shown on the screen instead
	var p := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1.5; cy.bottom_radius = 1.5; cy.height = 26.0; cy.radial_segments = 28; cy.cap_top = false; cy.cap_bottom = false; p.mesh = cy
	var pm := ShaderMaterial.new(); pm.shader = _shader("shaft", SHAFT); pm.set_shader_parameter("col", c.lerp(Look.foe(), 0.55) if foe else c)
	p.material_override = pm; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; put(m, p, at + Vector3.UP * 13.0); p.scale = Vector3(0.1, 1, 0.1)
	var tp := p.create_tween(); tp.tween_property(p, "scale", Vector3.ONE, 0.14).set_ease(Tween.EASE_OUT); tp.tween_property(p, "scale", Vector3(0.02, 1, 0.02), 0.55).set_ease(Tween.EASE_IN); tp.tween_callback(p.queue_free)
	var s := sigil(f.hero + "_q", c.lerp(Look.foe(), 0.6) if foe else c.lightened(0.15), 0.3 if foe else 0.2); f.add_child(s); s.position.y = f.d.h + 0.9
	s.scale = Vector3.ONE * 0.05
	var face := func(_x): var eye := m.get_viewport().get_camera_3d(); if eye and eye.global_position.distance_to(s.global_position) > 0.5: s.look_at(2.0 * s.global_position - eye.global_position, Vector3.UP); s.rotate_object_local(Vector3.UP, PI)
	var ts := s.create_tween(); ts.set_parallel()
	ts.tween_method(func(x): var k: float = s.scale.x; face.call(x); s.scale = Vector3.ONE * k, 0.0, 1.0, 1.7)
	ts.tween_property(s, "position:y", f.d.h + 2.3, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	ts.tween_method(func(k): s.scale = Vector3.ONE * k, 0.05, 1.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	ts.tween_method(func(k): s.scale = Vector3.ONE * k, 1.0, 0.02, 0.25).set_delay(1.45).set_ease(Tween.EASE_IN)
	ts.chain().tween_callback(s.queue_free)

const GEYSER := "shader_type spatial; render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float up = 0.0; uniform float seed = 0.0; varying vec3 at_;
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ float h = 1.0 - UV.y * 2.0; h = clamp(h, 0.0, 1.0); VERTEX.xz *= 0.62 + 0.5 * pow(1.0 - h, 6.0) + 0.75 * h * h + 0.12 * sin(h * 9.0 - TIME * 14.0 + seed); }
void fragment(){ float h = clamp(1.0 - UV.y * 2.0, 0.0, 1.0); float a = UV.x * 6.2832; vec2 p = vec2(cos(a), sin(a)) * 1.6;
 float n = soft(vec2(p.x * 1.7 + seed, h * 2.6 - TIME * 5.0 + p.y)) * 0.65 + soft(vec2(p.x * 4.0 - seed, h * 6.0 - TIME * 8.0 + p.y * 3.0)) * 0.35;
 float on = up * 1.25 - h - (1.0 - n) * 0.55; float e = max(fwidth(on), 0.012); float body = smoothstep(0.0, e, on);
 vec3 c = mix(pow(col.rgb, vec3(1.8)), col.rgb, smoothstep(0.10, 0.10 + e, on)); c = mix(c, mix(col.rgb, vec3(1.0, 0.98, 0.9), 0.75), smoothstep(0.60, 0.60 + max(fwidth(n), 0.02), n + (1.0 - h) * 0.12) * step(0.2, on));
 ALBEDO = c; ALPHA = body * 0.92 * mix(0.08, 1.0, smoothstep(1.5, 5.0, -VERTEX.z)); }"   # a spout of water or fire in flat bands of light, torn at the top. Nearly gone when it stands right before your eye
static func _geysers(m: Node3D, at: Vector3, r: float, c: Color) -> void:   # columns that shoot up one ring after another
	if off: return
	for k in 3:
		var d := r * (0.32 + 0.3 * k)
		for i in 4 + k * 2:
			var a := TAU * i / (4.0 + k * 2) + k * 0.4; var tall_ := randf_range(3.2, 5.2) - k * 0.5; var b := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.75; cy.bottom_radius = 0.75; cy.height = tall_; cy.radial_segments = 18; cy.rings = 10; cy.cap_top = false; cy.cap_bottom = false; b.mesh = cy
			var s := ShaderMaterial.new(); s.shader = _shader("geyser", GEYSER); s.set_shader_parameter("col", c); s.set_shader_parameter("seed", randf() * 30.0); b.material_override = s; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b.position = at + Vector3(cos(a) * d, tall_ * 0.5 - 0.1, sin(a) * d); b.rotation.y = a; m.add_child(b)
			var tw := b.create_tween(); tw.tween_interval(k * 0.10 + randf() * 0.05); tw.tween_method(func(x): s.set_shader_parameter("up", x), 0.0, 1.3, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tw.tween_method(func(x): s.set_shader_parameter("up", x), 1.3, 0.0, 0.62).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(b.queue_free)
const LAVA := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float open = 0.0;
vec2 h2(vec2 p){ return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5); }
void fragment(){ vec2 p = (UV - 0.5) * 2.0; float d = length(p); vec2 q = p * 4.2; vec2 i = floor(q), f = fract(q); float a = 9.0, b = 9.0;
 for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); float l = length(g + 0.15 + 0.7 * h2(i + g) - f); if (l < a) { b = a; a = l; } else if (l < b) b = l; }
 float beat = 0.8 + 0.2 * sin(TIME * 3.0 + d * 7.0); float wide = 0.17 * beat * (1.15 - d); float crack = 1.0 - smoothstep(wide, wide + 0.02, b - a); float hot = 1.0 - smoothstep(wide * 0.45, wide * 0.45 + 0.02, b - a);
 float in_ = 1.0 - smoothstep(open - 0.10, open, d); ALBEDO = mix(vec3(0.13, 0.07, 0.07), mix(col.rgb, vec3(1.0, 0.93, 0.6), hot), crack); ALPHA = in_ * mix(0.42, 1.0, crack); }"   # the ground split open: dark crust, glowing cracks. Low and flat, so who stands on it stays plain to see
static func lava(r: float, c: Color) -> Node3D:
	if off: return Node3D.new()
	var n := Node3D.new(); var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(r, r) * 2.0; mi.mesh = q; var s := ShaderMaterial.new(); s.shader = _shader("lava", LAVA); s.set_shader_parameter("col", c); mi.material_override = s
	mi.position.y = 0.05; n.add_child(mi); mi.ready.connect(func(): mi.create_tween().tween_method(func(x): s.set_shader_parameter("open", x), 0.0, 1.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC))
	var small := r < 2.0   # a narrow patch burns knee high, so a row of them is no wall before the eyes
	for i in 3 if small else 5: var f := fire(); fire_col(f, c); f.scale = Vector3.ONE * (randf_range(0.42, 0.62) if small else randf_range(0.8, 1.2)); f.position = Vector3(cos(i * 2.4 + 0.6), 0, sin(i * 2.4 + 0.6)) * r * [0.35, 0.8, 0.55, 0.88, 0.7][i]; n.add_child(f)
	return n

static func _meadow(m: Node3D, at: Vector3, r: float, c: Color) -> void:   # flowers open outward over the ground, stand a while, and close
	if off: return
	var n := Node3D.new(); put(m, n, at)
	for i in 80:
		var a := i * 2.4; var d := r * sqrt((i + 0.5) / 80.0) * 0.95; var fl := Node3D.new(); fl.position = Vector3(cos(a) * d, 0.03, sin(a) * d); fl.rotation.y = a; n.add_child(fl)
		var hit := (m as Match).wall(at + fl.position + Vector3.UP * 1.5, at + fl.position + Vector3.DOWN * 4.0) if m is Match else {}
		if hit: fl.position.y = hit.position.y - at.y
		var s := randf_range(1.2, 2.3); var pc := c.lerp(Color.WHITE, 0.35 * (i % 2))
		var bl := Art.prop(_bloom(pc) if i % 3 else "bloom_white"); if bl: bl.scale = Vector3.ONE * 1.1; fl.add_child(bl)
		fl.scale = Vector3.ONE * 0.01; var tw := fl.create_tween(); tw.tween_interval(d * 0.035)
		tw.tween_property(fl, "scale", Vector3.ONE * s, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); tw.tween_interval(2.6); tw.tween_property(fl, "scale", Vector3.ONE * 0.01, 0.5).set_ease(Tween.EASE_IN)
	var te := n.create_tween(); te.tween_interval(4.6); te.tween_callback(n.queue_free)

static func _river(f: Fighter, secs: float) -> void:
	if not off: River.with(f, secs)

const SPRING := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec4 col : source_color; uniform float open = 0.0; uniform float left = 1.0;
float h1(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float soft(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment(){ vec2 p = (UV - 0.5) * 2.0; float d = length(p); float n = soft(p * 7.0) * 0.55 + soft(p * 19.0) * 0.45; float edge = open + (n - 0.5) * 0.16;
 float in_ = smoothstep(edge, edge - 0.015, d) * smoothstep(1.0, 0.985, d); float rim = in_ * smoothstep(edge - 0.10, edge - 0.02, d) * step(open, 1.05); vec2 g = p * 95.0; float tuft = smoothstep(0.55, 0.7, soft(vec2(g.x * 1.6, g.y * 0.8)));
 vec3 c = mix(vec3(0.22, 0.46, 0.22), vec3(0.40, 0.66, 0.30), smoothstep(0.3, 0.7, soft(p * 5.0)) * 0.7); c = mix(c, vec3(0.58, 0.80, 0.40), tuft * 0.55); c = mix(c, mix(col.rgb, vec3(1.0), 0.35), rim); ALBEDO = c; ALPHA = in_ * left * mix(0.62, 1.0, rim); }"   # grass racing outward over bare stone, with blossom along its edge
static func _spring(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if off: return
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(r, r) * 2.0; mi.mesh = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = _shader("spring", SPRING); s.set_shader_parameter("col", c); mi.material_override = s; put(m, mi, at + Vector3.UP * 0.06)
	var tw := mi.create_tween(); tw.tween_method(func(x): s.set_shader_parameter("open", x), 0.0, 1.2, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_interval(2.4)
	tw.tween_method(func(x): s.set_shader_parameter("left", x), 1.0, 0.0, 0.7); tw.tween_callback(mi.queue_free)

const MOON := "shader_type spatial; render_mode unshaded, fog_disabled, blend_mix, cull_back, depth_draw_never, shadows_disabled;
uniform vec4 col : source_color; uniform float left = 1.0; varying vec3 o;
float h1(vec3 p){ p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float soft(vec3 p){ vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h1(i), h1(i + vec3(1,0,0)), f.x), mix(h1(i + vec3(0,1,0)), h1(i + vec3(1,1,0)), f.x), f.y), mix(mix(h1(i + vec3(0,0,1)), h1(i + vec3(1,0,1)), f.x), mix(h1(i + vec3(0,1,1)), h1(i + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex(){ o = normalize(VERTEX); }
void fragment(){ float face = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float n = soft(o * 3.1 + 4.0) * 0.65 + soft(o * 7.0) * 0.35; vec3 c = mix(vec3(1.0, 0.98, 0.90), vec3(0.62, 0.64, 0.88), smoothstep(0.50, 0.56, n) * 0.75);
 c = mix(vec3(0.38, 0.36, 0.80), c, smoothstep(0.12, 0.40, face)); ALBEDO = c; ALPHA = left * smoothstep(0.0, 0.18, face); }"
static func _moonrise(m: Node3D, at: Vector3, r: float, c: Color) -> void:   # the full moon stands over the place her crescents fall on
	if off: return
	var mi := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; mi.mesh = sp; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = _shader("fullmoon", MOON); s.set_shader_parameter("col", c); mi.material_override = s; put(m, mi, at + Vector3.DOWN * 3.0); mi.scale = Vector3.ONE * r * 0.2
	var tw := mi.create_tween().set_parallel(); tw.tween_property(mi, "scale", Vector3.ONE * r, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); tw.tween_property(mi, "position", at, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_method(func(x): s.set_shader_parameter("left", x), 1.0, 0.0, 0.7).set_delay(2.1); tw.chain().tween_callback(mi.queue_free)
const DAWN := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float left = 1.0;
void vertex(){ vec3 at = MODEL_MATRIX[3].xyz; vec3 to = normalize(CAMERA_POSITION_WORLD - at); vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to)); vec3 up = cross(to, right); float s = length(MODEL_MATRIX[1].xyz);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + (right * VERTEX.x + up * VERTEX.y) * s, 1.0); }
float ray(float a, float n, float turn){ return abs(fract(a * n / 6.28318 + turn) - 0.5) * 2.0; }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x); float e = max(fwidth(d), 0.004) * 1.5;
	float longs = 0.98 - ray(a, 16.0, TIME * 0.05) * 0.55; float shorts = 0.78 - ray(a, 16.0, 0.5 - TIME * 0.08) * 0.36;
	float body = 1.0 - smoothstep(0.42 - e, 0.42, d); float heart = 1.0 - smoothstep(0.33 - e, 0.33, d); float rays = max(1.0 - smoothstep(longs - e, longs, d), 1.0 - smoothstep(shorts - e, shorts, d)) * smoothstep(0.46 - e, 0.46, d);
	vec3 c = mix(vec3(1.0, 0.66, 0.20), vec3(1.0, 0.82, 0.36), body); c = mix(c, vec3(1.0, 0.96, 0.78), heart); ALBEDO = c; ALPHA = max(rays * 0.75 * (1.15 - d), body * 0.95) * left; }"
const CHAOS := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float open = 1.0;
void vertex(){ vec3 at = MODEL_MATRIX[3].xyz; vec3 to = normalize(CAMERA_POSITION_WORLD - at); vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to)); vec3 up = cross(to, right); float s = length(MODEL_MATRIX[1].xyz);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at + (right * VERTEX.x + up * VERTEX.y) * s, 1.0); }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x); float e = max(fwidth(d), 0.004) * 1.5;
	float turn = a + 2.6 / (d + 0.25) + TIME * 3.2; float arm = abs(fract(turn * 5.0 / 6.28318) - 0.5) * 2.0; float wide = mix(0.62, 0.02, smoothstep(0.36, 1.0, d)); float q = max(fwidth(arm), 0.01);
	if (q > 0.5) q = 0.03; float on = smoothstep(1.0 - wide - q, 1.0 - wide, arm) * (1.0 - smoothstep(0.9, 1.0, d)); float hot = smoothstep(1.0 - wide * 0.4 - q, 1.0 - wide * 0.4, arm);   // arms of sand drawn into it
	float hole = 1.0 - smoothstep(0.34 - e, 0.34, d); float rim = (1.0 - smoothstep(0.40 - e, 0.40, d)) * (1.0 - hole);
	vec3 c = mix(vec3(0.62, 0.16, 0.08), vec3(0.98, 0.62, 0.26), hot); c = mix(c, vec3(1.0, 0.90, 0.62), rim); c = mix(c, vec3(0.05, 0.015, 0.04), hole); ALBEDO = c; ALPHA = max(max(on * 0.9, rim), hole * 0.97) * open; }"
static func chaos(r: float, high: float) -> Node3D:   # the dark thing in the middle of Set's storm, which everything falls towards
	var n := Node3D.new(); if off: return n
	var x := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 2.0; x.mesh = q; x.extra_cull_margin = r; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = _shader("chaos", CHAOS); x.material_override = m
	n.add_child(x); x.position.y = high; x.scale = Vector3.ONE * 0.05; x.ready.connect(func(): x.create_tween().tween_property(x, "scale", Vector3.ONE * r, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)); return n
static func _gorgon(f: Fighter, reach: float) -> void:   # a face as tall as a house looks out over her, and light falls from its eyes. She herself sees only the light
	if off: return
	var m := f.match_; var own := f == m.me; var n := Node3D.new(); put(m, n, f.global_position); n.rotation.y = f.cmd.yaw
	var eyes := Vector3(0, f.d.h * 0.8, -0.6) if own else Vector3(0, 4.12, -0.3)
	if not own:
		var x := Art.model("medusa"); n.add_child(x)
		var head: Node3D = x.find_child("head", true, false); var size: float = 7.5 * f.d.h / 2.0 / (float(Heroes.DATA.medusa.top) / 16.0); var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false); if ap: ap.stop()
		for y: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
			y.visible = head.is_ancestor_of(y); y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if y.visible: for s in y.mesh.get_surface_count(): Art.dress(y.mesh.surface_get_material(s))
		x.scale = Vector3.ONE * size; var low: Vector3 = (x.global_transform.affine_inverse() * head.global_position) * size; var pivot := Node3D.new(); n.add_child(pivot); x.reparent(pivot, false); x.position = -low; pivot.position = Vector3(0, 3.5, 0.9); pivot.scale = Vector3.ONE * 0.05; pivot.rotation.x = -0.12
		var tw := pivot.create_tween(); tw.tween_property(pivot, "scale", Vector3.ONE, 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); tw.tween_interval(1.2); tw.tween_property(pivot, "scale", Vector3.ONE * 0.02, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		for s in [-1, 1]: var g := Effect.one("fx_glow", Vector2.ONE * 0.6, Color(0.6, 1.0, 0.35)); n.add_child(g); g.position = eyes + Vector3(0.34 * s, 0, 0); g.scale = Vector3.ONE * 0.05; var gw := g.create_tween(); gw.tween_interval(0.12); gw.tween_property(g, "scale", Vector3.ONE, 0.15); gw.tween_interval(1.1); gw.tween_property(g, "scale", Vector3.ONE * 0.02, 0.15)
	for i in 14:   # the look itself: narrow shafts across the cone it turns to stone
		var a := TAU * i / 14.0; var w := deg_to_rad(12.0 + 40.0 * absf(sin(i * 2.4))); var way := Vector3(sin(w) * cos(a), sin(w) * sin(a) * 0.45 - (0.0 if own else 0.24), -cos(w)).normalized()
		_beam(m, n.to_global(eyes + Vector3((0.34 if not own else 0.25) * (1 if i % 2 else -1), 0, 0)), n.to_global(eyes + way * reach), Color(0.66, 1.0, 0.55), 0.07, 0.55)
	var end := n.create_tween(); end.tween_interval(2.3); end.tween_callback(n.queue_free)
static func _sunrise(f: Fighter, r: float) -> void:   # the first morning: a sun comes up out of the ground and stands a while. Khepri sees it rise ahead, everyone else over him
	if off: return
	var m := f.match_; var high := 7.0 if f == m.me else 4.4; r *= 1.0 if f == m.me else 0.72; var at := f.global_position + (f.facing() * 15.0 if f == m.me else -f.facing() * 1.5)
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 2.0; mi.mesh = q; mi.extra_cull_margin = r; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = _shader("dawn", DAWN); mi.material_override = s; put(m, mi, at + Vector3.DOWN * 5.0); mi.scale = Vector3.ONE * r * 0.45
	var tw := mi.create_tween().set_parallel(); tw.tween_property(mi, "scale", Vector3.ONE * r, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); tw.tween_property(mi, "position", at + Vector3.UP * high, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_method(func(x): s.set_shader_parameter("left", x), 1.0, 0.0, 0.8).set_delay(2.4); tw.chain().tween_callback(mi.queue_free)
static func _moonbeam(m: Node3D, at: Vector3, c: Color) -> void:   # a shaft of moonlight where a crescent came down
	if off: return
	var p := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.75; cy.bottom_radius = 0.75; cy.height = 12.0; cy.radial_segments = 20; cy.cap_top = false; cy.cap_bottom = false; p.mesh = cy
	var pm := ShaderMaterial.new(); pm.shader = _shader("shaft", SHAFT); pm.set_shader_parameter("col", c.lightened(0.4)); p.material_override = pm; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; put(m, p, at + Vector3.UP * 6.0); p.scale = Vector3(1.5, 1, 1.5)
	var tw := p.create_tween(); tw.tween_property(p, "scale", Vector3(0.7, 1, 0.7), 0.3).set_ease(Tween.EASE_OUT); tw.tween_property(p, "scale", Vector3(0.02, 1, 0.02), 0.5).set_ease(Tween.EASE_IN); tw.tween_callback(p.queue_free)
	_ring(m, at, 1.8, c.lightened(0.3)); _burst(m, at + Vector3.UP * 0.3, c.lightened(0.5), 12, 4.0, 0.12)

static func blaze(c: Color, size := 1.0) -> Node3D:   # a fire that stands where an ability lit it
	var n := fire(); fire_col(n, c); n.scale = Vector3.ONE * size; return n
static func _lick(f: Fighter) -> void:   # someone is burning: a tongue of flame runs up them
	if off or f.body == null or f == f.match_.me and f.body.own: return
	var a := randf() * TAU; var n := blaze(Color(0.35, 0.9, 0.82), 0.42); f.add_child(n); n.position = Vector3(cos(a) * f.d.r * 0.7, f.d.h * randf_range(0.2, 0.45), sin(a) * f.d.r * 0.7)
	var tw := n.create_tween(); tw.tween_property(n, "position:y", f.d.h * 0.72, 0.55); tw.parallel().tween_property(n, "scale", Vector3.ONE * 0.05, 0.25).set_delay(0.3); tw.tween_callback(n.queue_free)
static func _jet(f: Fighter, reach: float) -> void:
	if not off: Jet.hold(f, reach)
const NIGHT := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float here = 0.0; uniform float inside = 0.0;
void fragment(){ float h = 1.0 - UV.y * 2.0; float edge = 1.0 - smoothstep(0.0, 0.012, abs(h)); float n = fract(sin(dot(floor(vec2(UV.x * 90.0, UV.y * 60.0)), vec2(12.9, 78.2))) * 43758.5);
	vec2 q = fract(vec2(UV.x * 90.0, UV.y * 60.0)) - 0.5; float star = step(0.985, n) * step(length(q), 0.22); ALBEDO = mix(vec3(0.02, 0.05, 0.13), vec3(0.6, 1.0, 0.95), max(star, edge)); ALPHA = here * mix(mix(0.62, 0.42, inside), 1.0, max(star, edge)); }"
static func _darken(f: Fighter, r: float, secs: float) -> void:   # every fire goes out: night closes in on the one who will light the next
	if off: return
	var x := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 40; s.rings = 20; x.mesh = s; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := ShaderMaterial.new(); k.shader = _shader("night", NIGHT); k.set_shader_parameter("inside", 1.0 if f == f.match_.me else 0.0); x.material_override = k; f.add_child(x); x.position.y = 0.05; x.scale = Vector3.ONE * r
	var tw := x.create_tween(); tw.tween_method(func(a): k.set_shader_parameter("here", a), 0.0, 1.0, 0.25); tw.parallel().tween_property(x, "scale", Vector3.ONE * 0.4, secs - 0.05).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); tw.parallel().tween_property(x, "position:y", f.d.h * 0.5, secs - 0.05).set_ease(Tween.EASE_IN); tw.tween_callback(x.queue_free)
static func _stream(f: Fighter, t: Fighter, kind: String) -> void:
	if not off and t: Stream.hold(f, t, kind)

# --- what the rest of the game calls: each is also shown on every other player's screen ---
static func ring(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("ring", [m, at, r, c]): _ring(m, at, r, c)
static func wave(f: Fighter, at: Vector3, r: float, kind := "dome", h := 0.0) -> void:
	if Net.tell("wave", [f, at, r, kind, h]): _wave(f, at, r, kind, h)
static func bubble(f: Fighter, r: float, secs: float) -> void:
	if Net.tell("bubble", [f, r, secs]): _bubble(f, r, secs)
static func wedge(f: Fighter, reach: float, half: float) -> void:
	if Net.tell("wedge", [f, reach, half]): _wedge(f, reach, half)
static func stream(f: Fighter, t: Fighter, kind: String) -> void:   # call it every tick for as long as it holds
	if Net.tell("stream", [f, t, kind]): _stream(f, t, kind)
static func jet(f: Fighter, reach: float) -> void:   # the same, for a flame that is poured
	if Net.tell("jet", [f, reach]): _jet(f, reach)
static func lick(f: Fighter) -> void:
	if Net.tell("lick", [f]): _lick(f)
static func darken(f: Fighter, r: float, secs: float) -> void:
	if Net.tell("darken", [f, r, secs]): _darken(f, r, secs)
static func unleash(f: Fighter) -> void:
	var secs: float = f.vars.get("ult_t", 0.0)
	if Net.tell("unleash", [f, secs]): _unleash(f, secs)
static func geysers(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("geysers", [m, at, r, c]): _geysers(m, at, r, c)
static func meadow(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("meadow", [m, at, r, c]): _meadow(m, at, r, c)
static func webbing(m: Node3D, at: Vector3, r: float, secs: float) -> void:
	if Net.tell("webbing", [m, at, r, secs]): _webbing(m, at, r, secs)
static func river(f: Fighter, secs: float) -> void:
	if Net.tell("river", [f, secs]): _river(f, secs)
static func spring(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("spring", [m, at, r, c]): _spring(m, at, r, c)
static func moonrise(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("moonrise", [m, at, r, c]): _moonrise(m, at, r, c)
static func gorgon(f: Fighter, reach: float) -> void:
	if Net.tell("gorgon", [f, reach]): _gorgon(f, reach)
static func sunrise(f: Fighter, r: float) -> void:
	if Net.tell("sunrise", [f, r]): _sunrise(f, r)
static func moonbeam(m: Node3D, at: Vector3, c: Color) -> void:
	if Net.tell("moonbeam", [m, at, c]): _moonbeam(m, at, c)
static func quake(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("quake", [m, at, r, c]): _quake(m, at, r, c)
static func burst(m: Node3D, at: Vector3, c: Color, n := 16, speed := 4.0, size := 0.13) -> void:
	if Net.tell("burst", [m, at, c, n, speed, size]): _burst(m, at, c, n, speed, size)
static func spark(m: Node3D, at: Vector3, c: Color) -> void:
	if Net.tell("spark", [m, at, c]): _spark(m, at, c)
static func petals(m: Node3D, at: Vector3, c: Color, n := 24, speed := 5.0) -> void:
	if Net.tell("petals", [m, at, c, n, speed]): _petals(m, at, c, n, speed)
static func heal(m: Node3D, at: Vector3) -> void:
	if Net.tell("heal", [m, at]): _heal(m, at)
static func mend(f: Fighter, by: Fighter, x: float) -> void:
	if Net.tell("mend", [f, by, x]): _mend(f, by, x)
static func boom(m: Node3D, at: Vector3, r: float, c: Color) -> void:
	if Net.tell("boom", [m, at, r, c]): _boom(m, at, r, c)
static func beam(m: Node3D, a: Vector3, b: Vector3, c: Color, w := 0.08, secs := 0.06) -> void:
	if Net.tell("beam", [m, a, b, c, w, secs]): _beam(m, a, b, c, w, secs)
static func zap(m: Node3D, a: Vector3, b: Vector3) -> void:
	if Net.tell("zap", [m, a, b]): _zap(m, a, b)
static func clap(m: Node3D, at: Vector3, r: float) -> void:
	if Net.tell("clap", [m, at, r]): _clap(m, at, r)
static func strike(m: Node3D, at: Vector3, r: float) -> void:
	if Net.tell("strike", [m, at, r]): _strike(m, at, r)
static func slash(f: Fighter, reach: float, cone: float, dir: Vector3) -> void:
	if Net.tell("slash", [f, reach, cone, dir]): _slash(f, reach, cone, dir)
static func trail(f: Fighter, secs: float, c: Color) -> void:
	if Net.tell("trail", [f, secs, c]): _trail(f, secs, c)
static func escort(f: Fighter, what: String, n: int, secs: float, ward := false, circling := 0.0) -> void:
	if Net.tell("escort", [f, what, n, secs, ward, circling]): _escort(f, what, n, secs, ward, circling)
static func cone(f: Fighter, reach: float, c: Color) -> void:
	if Net.tell("cone", [f, reach, c]): _cone(f, reach, c)
static func shield(f: Fighter, on: bool) -> void:
	if Net.tell("shield", [f, on]): _shield(f, on)
static func text(m: Node3D, at: Vector3, t: String, c: Color) -> void:
	if Net.tell("text", [m, at, t, c]): _text(m, at, t, c)
