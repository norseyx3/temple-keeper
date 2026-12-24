class_name ArenaView
extends Node3D
## Builds what you see of an arena from its MapData: floor, walls, water, stands full of worshippers, light.
const T := MapData.T
const GROUND := -0.08             # the land around lies level with the arena
const WALL := 3.0                 # a little taller than the tallest champion
const THEMES := {
	"olympus": {"goal": 0.15, "floor": ["gate_marble"], "ring": "room_statue_fill", "tint": Color(0.74, 0.72, 0.7), "mark": ["zeus_floor"], "home": "room_dormitory", "side": "zeus_wall_side", "top": "zeus_wall_top", "edge": "rock_side", "ground": "dirt", "sky": Color(0.42, 0.55, 0.75), "sun": Color(1, 0.95, 0.84), "amb": Color(0.7, 0.75, 0.9), "power": 1.02,
		"crowd": [Color(0.86, 0.82, 0.72), Color(0.45, 0.55, 0.8), Color(0.8, 0.68, 0.38)]},
	"xibalba": {"goal": 0.11, "floor": ["room_prison_fill", "room_prison_fill", "rock_top_3"], "mark": ["room_treasury"], "home": "room_barracks_fill", "side": "orichalcum_side", "top": "orichalcum_top", "edge": "bedrock_side", "ground": "bedrock_top", "sky": Color(0.13, 0.12, 0.2), "sun": Color(1, 0.76, 0.55), "amb": Color(0.6, 0.52, 0.72), "power": 1.3,
		"crowd": [Color(0.75, 0.7, 0.58), Color(0.3, 0.5, 0.42), Color(0.6, 0.28, 0.25)]},
	"asphodel": {"goal": 0.1, "floor": ["room_grove_fill", "dirt_2", "room_grove_fill", "dirt"], "mark": ["room_shrine"], "home": "room_grove", "side": "rock_side", "top": "rock_top", "edge": "rock_side_2", "ground": "dirt_3", "sky": Color(0.26, 0.3, 0.4), "sun": Color(0.9, 0.94, 1.0), "amb": Color(0.78, 0.84, 1.0), "power": 1.35,
		"crowd": [Color(0.62, 0.7, 0.78), Color(0.75, 0.78, 0.85), Color(0.5, 0.45, 0.65)]},
	"kunlun": {"goal": 0.105, "floor": ["rock_top_3", "dirt_2", "rock_top_3"], "mark": ["room_shrine"], "home": "room_dormitory", "side": "rock_side", "top": "rock_top", "edge": "rock_side_2", "ground": "dirt_2", "sky": Color(0.45, 0.6, 0.6), "sun": Color(1, 0.93, 0.8), "amb": Color(0.72, 0.85, 0.86), "power": 1.15,
		"crowd": [Color(0.8, 0.4, 0.34), Color(0.4, 0.62, 0.52), Color(0.85, 0.75, 0.5)]},
}
var map: MapData
var th: Dictionary
var crowd: MultiMeshInstance3D
var cheer := 0.0
var tools := {}
static var mats := {}

func build(m: MapData) -> void:
	map = m; th = THEMES[MapData.ALL[m.id].theme]
	for r in map.rows: for c in map.cols:
		var ch := map.at(c, r)
		if ch == " ": continue
		var p := map.pos(c, r)
		if ch == "#": _box(c, r, p)
		elif ch == "~": _quad("poseidon_floor", p, -0.05)
		else: _quad(_floor(c, r, ch), p, 0.0)
		if ch == "o": _column(p)
		_edges(c, r, p)
	for n in tools:
		var st: SurfaceTool = tools[n]; var block := int(n.get_slice(":", 1)) if ":" in n else -1; n = n.get_slice(":", 0); st.generate_normals(); st.generate_tangents()
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mat(n)
		if block >= 0:   # bright sides and a dark top, so nobody takes it for a floor
			var top: bool = n == th.top
			_tall(mi, blocks[block].node, calm(n, 0.38 if top else 0.7, 0.6, th.goal * (1.3 if top else 1.9)) if Settings.calm else calm(n, 1.0, 1.0, 0.0 if not top else th.goal)); continue
		add_child(mi)
		if Settings.calm: mi.material_override = calm(n, 0.38, 0.6, th.goal * (0.7 if n == th.edge else 2.0)) if n in [th.side, th.top, th.edge] else calm(n, 0.3, 0.55, th.goal)
		elif th.has("tint") and not n in [th.side, th.top, th.edge]: mi.material_override = mat(n).duplicate(); mi.material_override.albedo_color = th.tint
	tools.clear()
	_water(); _ground(); _stands(); _light()

func _floor(c: int, r: int, ch: String) -> String:
	if ch in ["1", "2"]: return th.home
	if ch == "O": return th.mark[0]
	if ch == ",": return th.mark[0] if (c + r) % 2 == 0 else "gate_marble" if th == THEMES.olympus else th.mark[0]
	if th.has("ring") and (map.at(c - 1, r) == " " or map.at(c + 1, r) == " "): return th.ring
	return th.floor[absi(c * 7 + r * 13 + c * r * 3) % th.floor.size()]

const CALM := "shader_type spatial; render_mode specular_disabled; uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable; uniform vec3 avg; uniform float keep; uniform float sat; uniform float goal; uniform vec2 grid = vec2(1.0);
void fragment(){ vec3 c = mix(avg, texture(tex, UV * grid).rgb, keep); float l = dot(c, vec3(0.21, 0.72, 0.07)); c = mix(vec3(l), c, sat); c /= max(dot(avg, vec3(0.21, 0.72, 0.07)), 0.01); ALBEDO = c * min(1.0, 1.7 / max(dot(c, vec3(0.21, 0.72, 0.07)), 0.01)) * (goal > 0.0 ? goal : dot(avg, vec3(0.21, 0.72, 0.07))); ROUGHNESS = 1.0; }"
## The same tile, quieter: less contrast, less colour, and every tile equally dark, so nothing on the floor competes with a champion.
static func calm(n: String, keep: float, sat: float, goal: float, own: Texture2D = null) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Fx._shader("calm", CALM); var t: Texture2D = own if own else mat(n).albedo_texture; var im := t.get_image(); var sum := Vector3.ZERO
	if im.is_compressed(): im.decompress()
	for y in range(0, im.get_height(), 2): for x in range(0, im.get_width(), 2): var c := im.get_pixel(x, y).srgb_to_linear(); sum += Vector3(c.r, c.g, c.b)
	m.set_shader_parameter("tex", t); m.set_shader_parameter("avg", sum / (ceilf(im.get_height() / 2.0) * ceilf(im.get_width() / 2.0))); m.set_shader_parameter("keep", keep); m.set_shader_parameter("sat", sat); m.set_shader_parameter("goal", goal); return m

## The arena is flat. A wall or column sinks into the floor while it would hide someone you can see, so nobody ever seems to stand on it.
const STUB := 0.14                 # what is left standing
var blocks: Array = []            # {node, spots, wide, high, t}: walls that touch are one block
var of_cell := {}
func _tall(mi: MeshInstance3D, to: Node3D, m: ShaderMaterial) -> void:   # the shadow stays where it was
	var sh := mi.duplicate() as MeshInstance3D; sh.material_override = null; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(sh); sh.position += to.position
	mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; to.add_child(mi)
func _block(spots: Array, wide: float, high: float) -> Node3D:
	var n := Node3D.new(); add_child(n); blocks.append({"node": n, "spots": spots, "wide": wide, "high": high, "t": 0.0}); return n
func hides(x: Dictionary, at: Vector3, eye: Vector3) -> bool:   # does it stand between the camera and any part of a champion here?
	for up: float in [0.05, 0.9, 1.9]:
		var from := at + Vector3.UP * up; var way := (eye - from).normalized()
		for k in 9:
			var p := from + way * (0.2 + k * 0.4)
			if p.y > x.high: break
			for q: Vector2 in x.spots: if absf(p.x - q.x) < x.wide + 0.4 and absf(p.z - q.y) < x.wide + 0.1: return true
	return false
func part(cam: Camera3D, men: Array, dt: float) -> void:
	for x in blocks:
		x.t = 0.25 if men.any(func(f): return hides(x, Vector3(f.global_position.x, 0, f.global_position.z), cam.global_position)) else x.t - dt
		x.node.position.y = move_toward(x.node.position.y, STUB - x.high if x.t > 0.0 else 0.0, dt * x.high * 7.0)

static func mat(n: String) -> StandardMaterial3D:
	if not mats.has(n):
		var m := StandardMaterial3D.new(); m.albedo_texture = Art.tex("tiles", n); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS; m.roughness = 1.0; m.metallic_specular = 0.05; mats[n] = m
	return mats[n]

func _st(n: String) -> SurfaceTool:
	if not tools.has(n): var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); tools[n] = st
	return tools[n]
func _face(n: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, v := 1.0) -> void:   # clockwise from the top left, seen from outside
	var st := _st(n); var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, v), Vector2(0, v)]; var p := [a, b, c, d]
	for i in [0, 1, 2, 0, 2, 3]: st.set_uv(uv[i]); st.add_vertex(p[i])
func _quad(n: String, p: Vector2, y: float) -> void:
	var h := T * 0.5; _face(n, Vector3(p.x - h, y, p.y - h), Vector3(p.x + h, y, p.y - h), Vector3(p.x + h, y, p.y + h), Vector3(p.x - h, y, p.y + h))
const SIDES := [[Vector2i(0, 1), Vector2(-1, 1), Vector2(1, 1)], [Vector2i(0, -1), Vector2(1, -1), Vector2(-1, -1)], [Vector2i(1, 0), Vector2(1, 1), Vector2(1, -1)], [Vector2i(-1, 0), Vector2(-1, -1), Vector2(-1, 1)]]
func _wall(n: String, p: Vector2, s: Array, y0: float, y1: float, v := 1.0) -> void:
	var a: Vector2 = p + s[1] * T * 0.5; var b: Vector2 = p + s[2] * T * 0.5
	_face(n, Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(b.x, y0, b.y), Vector3(a.x, y0, a.y), v)
func _box(c: int, r: int, p: Vector2) -> void:
	if not of_cell.has(Vector2i(c, r)):   # find every wall that touches this one
		var l := [Vector2i(c, r)]; var spots := []; of_cell[l[0]] = blocks.size()
		while l:
			var q: Vector2i = l.pop_back(); spots.append(map.pos(q.x, q.y))
			for s in SIDES: if map.at(q.x + s[0].x, q.y + s[0].y) == "#" and not of_cell.has(q + s[0]): of_cell[q + s[0]] = blocks.size(); l.append(q + s[0])
		_block(spots, T * 0.5, WALL)
	var id: int = of_cell[Vector2i(c, r)]; var own := Art.prop("wall")
	if own: own.position = Vector3(p.x, 0, p.y); blocks[id].node.add_child(own); return
	_quad("%s:%d:top" % [th.top, id], p, WALL)
	for s in SIDES: if map.at(c + s[0].x, r + s[0].y) != "#": _wall("%s:%d" % [th.side, id], p, s, 0.0, WALL, ceilf(WALL) / 2.0)
func _edges(c: int, r: int, p: Vector2) -> void:
	for s in SIDES: if map.at(c + s[0].x, r + s[0].y) == " ": _wall(th.edge, p, s, GROUND, 0.0)
func _column(p: Vector2) -> void:
	var o := _block([p], 0.9, 3.3); o.position = Vector3(p.x, 0, p.y); var own := Art.prop("column")
	if own: o.add_child(own); return
	for l in [[0.0, 0.35, 0.96, 8], [0.35, 2.85, 0.68, 10], [2.85, 3.05, 0.81, 8], [3.05, 3.3, 0.94, 8]]:
		var mi := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.height = l[1] - l[0]; cy.top_radius = l[2]; cy.bottom_radius = l[2] * 1.04; cy.radial_segments = l[3]; mi.mesh = cy; mi.position.y = (l[0] + l[1]) * 0.5
		var m := calm("gate_marble", 0.7, 0.8, (0.26 if th == THEMES.olympus else 0.14) * (1.0 if Settings.calm else 1.6)); m.set_shader_parameter("grid", Vector2(3, 1)); _tall(mi, o, m)

func _water() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var any := false
	for r in map.rows: for c in map.cols:
		if map.at(c, r) != "~": continue
		any = true; var p := map.pos(c, r); var h := T * 0.5; var y := -0.02
		for v in [Vector3(p.x - h, y, p.y - h), Vector3(p.x + h, y, p.y - h), Vector3(p.x + h, y, p.y + h), Vector3(p.x - h, y, p.y - h), Vector3(p.x + h, y, p.y + h), Vector3(p.x - h, y, p.y + h)]: st.add_vertex(v)
	if not any: return
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); var m := Fx.water(Color(0.35, 0.6, 0.75), 0.55).duplicate() as Material; m.render_priority = -9; mi.material_override = m; add_child(mi)   # under the darkness of Fog

func _ground() -> void:
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(160, 160); mi.mesh = q; mi.position.y = GROUND
	var m := mat(th.ground).duplicate() as StandardMaterial3D; m.uv1_scale = Vector3(80, 80, 1); m.albedo_color = Color(0.62, 0.6, 0.62); mi.material_override = m; add_child(mi)

func _stands() -> void:   # steps of stone round the arena, and those who came to watch
	var at: Array[Vector3] = []; var rng := RandomNumberGenerator.new(); rng.seed = 5
	var rx := map.cols * T * 0.5 + 2.2; var ry := map.rows * T * 0.5 + 2.2; var n := 40
	var stone := mat("room_statue_fill" if th == THEMES.olympus else "rock_top_3").duplicate() as StandardMaterial3D; stone.uv1_triplanar = true; stone.uv1_scale = Vector3.ONE * 0.5; stone.uv1_triplanar_sharpness = 8.0; stone.albedo_color = Color(0.36, 0.35, 0.38) if Settings.calm else Color(0.74, 0.72, 0.72)
	for tier in 4:
		var a := rx + tier * 1.7; var b := ry + tier * 1.7; var y := 0.45 + tier * 0.75
		for i in n:
			var t0 := TAU * i / n; if i % 10 == 0: continue        # stairs
			if sin(t0) > 0.35 and tier > 1: continue               # low on the near side, so nothing hides the fight
			y = (0.2 + tier * 0.3) if sin(t0) > 0.35 else 0.45 + tier * 0.75
			var p := Vector3(cos(t0) * a, y, sin(t0) * b); var p2 := Vector3(cos(t0 + TAU / n) * a, y, sin(t0 + TAU / n) * b)
			var mi := MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(p.distance_to(p2) + 0.25, 1.6, 1.8); mi.mesh = bx; mi.material_override = stone; add_child(mi)
			mi.look_at_from_position((p + p2) * 0.5 - Vector3(0, 0.8, 0), Vector3(0, y - 0.8, 0))
			for k in 3: if rng.randf() < 0.75: at.append(p.lerp(p2, (k + 0.5) / 3.0 + rng.randf_range(-0.06, 0.06)) + Vector3(0, 0, rng.randf_range(-0.3, 0.3)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.instance_count = at.size() * 2
	var box := BoxMesh.new(); box.size = Vector3(0.5, 0.75, 0.4); mm.mesh = box
	for i in at.size():
		var face := Basis(Vector3.UP, atan2(at[i].x, at[i].z)); var c: Color = th.crowd[rng.randi() % 3].darkened(rng.randf() * 0.25 + (0.5 if Settings.calm else 0.0)); var ph := Color(rng.randf(), rng.randf(), 0, 0)
		mm.set_instance_transform(i * 2, Transform3D(face, at[i] + Vector3.UP * 0.38)); mm.set_instance_color(i * 2, c); mm.set_instance_custom_data(i * 2, ph)
		mm.set_instance_transform(i * 2 + 1, Transform3D(face.scaled(Vector3(0.62, 0.45, 0.8)), at[i] + Vector3.UP * 0.94)); mm.set_instance_color(i * 2 + 1, [Color(0.82, 0.66, 0.5), Color(0.6, 0.42, 0.3), Color(0.4, 0.28, 0.22)][rng.randi() % 3].darkened(0.5 if Settings.calm else 0.0)); mm.set_instance_custom_data(i * 2 + 1, ph)
	crowd = MultiMeshInstance3D.new(); crowd.multimesh = mm; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sm.shader.code = "shader_type spatial; render_mode specular_disabled; uniform float cheer = 0.0; varying vec4 c; void vertex(){ c = COLOR; float h = abs(sin(TIME * (5.0 + INSTANCE_CUSTOM.y * 4.0) + INSTANCE_CUSTOM.x * 6.28)); VERTEX.y += h * (0.03 + cheer * (0.35 + INSTANCE_CUSTOM.y * 0.4)); } void fragment(){ ALBEDO = c.rgb; ROUGHNESS = 1.0; }"
	crowd.material_override = sm; add_child(crowd)

func _process(dt: float) -> void:
	cheer = maxf(0.0, cheer - dt * 0.5)
	if crowd: (crowd.material_override as ShaderMaterial).set_shader_parameter("cheer", minf(1.0, cheer))

func _light() -> void:
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-1.0, -0.55, 0); l.light_color = th.sun; l.light_energy = th.power; l.shadow_enabled = true; l.directional_shadow_max_distance = 60.0; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; add_child(l)
	var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = th.sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = th.amb; e.ambient_light_energy = 0.62
	w.environment = e; add_child(w)
