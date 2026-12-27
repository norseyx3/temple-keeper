class_name Rooms
extends RefCounted
## Room types. Rooms are painted onto claimed floor. Floor art: res://art/tiles/<art>.png

enum { TREASURY, DORMITORY, GROVE, SHRINE, BARRACKS, PRISON, DOOR, RANGE, SPIKES, GAZE, STATUE, FORGE, SENTRY, FIRE, BOULDER, BRIDGE }
const SELL := -2

# Research (v0.4.143, ian): only the basic rooms to start with. Followers working in a Shrine
# discover the rest in this order; Cyclopes at the Forge work out the traps. [room, points]
const BASE := [TREASURY, DORMITORY, GROVE, SHRINE, BARRACKS]
const SHRINE_RESEARCH := [[PRISON, 120], [RANGE, 160], [DOOR, 160], [SENTRY, 180], [FORGE, 240], [BRIDGE, 200], [STATUE, 320]]
const FORGE_RESEARCH := [[SPIKES, 60], [FIRE, 90], [GAZE, 120], [BOULDER, 150]]

const INFO := {
	TREASURY:  {"label": "Treasury",    "art": "room_treasury",  "cost": 50,  "color": Color(0.45, 0.36, 0.16), "key": "1"},
	DORMITORY: {"label": "Dormitory",   "art": "room_dormitory", "cost": 50,  "color": Color(0.42, 0.30, 0.34), "key": "2", "short": "Dormitory"},
	GROVE:     {"label": "Olive Grove", "art": "room_grove",     "cost": 75,  "color": Color(0.30, 0.40, 0.20), "key": "3", "short": "Grove"},
	SHRINE:    {"label": "Shrine",      "art": "room_shrine",    "cost": 100, "color": Color(0.32, 0.38, 0.55), "key": "4"},
	BARRACKS:  {"label": "Barracks",    "art": "room_barracks",  "cost": 100, "color": Color(0.48, 0.28, 0.22), "key": "5"},
	PRISON:    {"label": "Penitentiary", "art": "room_prison",   "cost": 125, "color": Color(0.25, 0.26, 0.32), "key": "0", "short": "Prison"},
	DOOR:      {"label": "Bronze Door",  "art": "room_door",     "cost": 150, "color": Color(0.40, 0.33, 0.22), "key": "-", "short": "Door"},
	RANGE:     {"label": "Archery Range", "art": "room_range",   "cost": 100, "color": Color(0.44, 0.40, 0.24), "key": "=", "short": "Range"},
	FORGE:     {"label": "Forge",        "art": "room_forge",    "cost": 125, "color": Color(0.50, 0.26, 0.14), "key": "K"},
	SENTRY:    {"label": "Sentry Post",  "art": "room_sentry",   "cost": 40,  "color": Color(0.40, 0.36, 0.30), "key": "L", "short": "Sentry"},
	BRIDGE:    {"label": "Bridge",       "art": "bridge",        "cost": 60,  "color": Color(0.52, 0.38, 0.24), "key": "]", "bridge": true},
	STATUE:    {"label": "Statue of Zeus", "art": "room_statue", "cost": 250, "color": Color(0.55, 0.53, 0.48), "key": "U", "short": "Statue"},
	# Traps: painted like rooms, one per tile, sprung by Tidecallers who step on them.
	SPIKES:    {"label": "Spike Trap",    "art": "trap_spikes",  "cost": 120, "color": Color(0.50, 0.48, 0.43), "trap": true, "key": "T", "short": "Spikes"},
	FIRE:      {"label": "Greek Fire",    "art": "trap_fire",    "cost": 180, "color": Color(0.45, 0.32, 0.22), "trap": true, "key": "I", "short": "Fire"},
	BOULDER:   {"label": "Rolling Boulder", "art": "trap_boulder", "cost": 220, "color": Color(0.46, 0.42, 0.36), "trap": true, "key": "[", "short": "Boulder"},
	GAZE:      {"label": "Gorgon's Gaze", "art": "trap_gaze",    "cost": 200, "color": Color(0.42, 0.48, 0.40), "trap": true, "key": "Y", "short": "Gorgon"},
}

## Hya's furniture models (v0.4.185): art/models/<name>.glb replaces the placeholder
## shapes on every tile of that room. One model per tile, centred, facing north like units.
const PROP_MODELS := {
	DORMITORY: "bed", GROVE: "olive_tree", SHRINE: "altar", BARRACKS: "training_dummy",
	PRISON: "cage", DOOR: "bronze_door", FORGE: "anvil", RANGE: "archery_target",
	SENTRY: "sentry_post", STATUE: "statue_of_zeus", SPIKES: "trap_spikes", FIRE: "trap_fire",
	BOULDER: "trap_boulder", GAZE: "trap_gorgon",
}

static func model_props(r: int) -> Array:
	## [mesh, Transform3D] pairs from the room's model, or [] when there's no model file.
	if not PROP_MODELS.has(r) or not Models.has(PROP_MODELS[r]):
		return []
	var root := Models.instance(PROP_MODELS[r])
	var out := []
	_collect(root, Transform3D.IDENTITY, out)
	root.free()
	return out

static func _collect(n: Node, xf: Transform3D, out: Array) -> void:
	var here := xf
	if n is Node3D:
		here = xf * (n as Node3D).transform
	if n is MeshInstance3D and n.mesh:
		var mesh: Mesh = n.mesh.duplicate()
		# Bake material overrides into the copy, since multimesh layers draw the mesh alone.
		for i in mesh.get_surface_count():
			var mo: Material = n.get_surface_override_material(i)
			if mo == null and n.material_override:
				mo = n.material_override
			if mo:
				mesh.surface_set_material(i, mo)
		out.append([mesh, here])
	for c in n.get_children():
		_collect(c, here, out)

static func props(r: int) -> Array:
	## Simple placeholder furniture: [mesh, offset] pairs drawn on every tile of the room.
	var out := []
	match r:
		DORMITORY:
			out.append([_box(Vector3(0.55, 0.18, 0.8), Color(0.55, 0.42, 0.3)), Vector3(0, 0.09, 0)])
			out.append([_box(Vector3(0.5, 0.06, 0.55), Color(0.85, 0.82, 0.75)), Vector3(0, 0.21, 0.1)])
			out.append([_box(Vector3(0.4, 0.08, 0.16), Color(0.95, 0.95, 0.9)), Vector3(0, 0.22, -0.28)])
		GROVE:
			out.append([_cyl(0.05, 0.6, Color(0.4, 0.3, 0.2)), Vector3(0, 0.3, 0)])
			var canopy := _sphere(0.3, Color(0.35, 0.5, 0.25))
			var sway := ShaderMaterial.new()   # the canopy sways (v0.4.382)
			sway.shader = preload("res://shaders/sway.gdshader")
			canopy.material = sway
			out.append([canopy, Vector3(0, 0.75, 0)])
		SHRINE:
			out.append([_box(Vector3(0.36, 0.5, 0.36), Color(0.85, 0.85, 0.8)), Vector3(0, 0.25, 0)])
			var orb := _sphere(0.1, Color(0.6, 0.8, 1.0), true)
			var om := ShaderMaterial.new()   # floats and pulses (v0.4.383)
			om.shader = preload("res://shaders/orb.gdshader")
			orb.material = om
			out.append([orb, Vector3(0, 0.6, 0)])
		PRISON:
			for dx in [-0.35, -0.12, 0.12, 0.35]:
				out.append([_cyl(0.025, 0.9, Color(0.55, 0.5, 0.4)), Vector3(dx, 0.45, -0.42)])
			out.append([_box(Vector3(0.9, 0.05, 0.05), Color(0.55, 0.5, 0.4)), Vector3(0, 0.9, -0.42)])
		DOOR:
			# A bronze gateway: two posts, a lintel and a barred grille.
			var bronze := Color(0.75, 0.55, 0.25)
			for d in [-0.42, 0.42]:
				out.append([_box(Vector3(0.12, 1.3, 0.12), bronze), Vector3(d, 0.65, d)])
				out.append([_box(Vector3(0.12, 1.3, 0.12), bronze), Vector3(d, 0.65, -d)])
			out.append([_box(Vector3(0.96, 0.1, 0.96), bronze), Vector3(0, 1.3, 0)])
			out.append([_box(Vector3(0.9, 0.04, 0.9), Color(0.5, 0.38, 0.2)), Vector3(0, 0.02, 0)])
		FORGE:
			# Anvil on a stump, and a glowing hearth.
			out.append([_cyl(0.16, 0.3, Color(0.4, 0.28, 0.18)), Vector3(-0.15, 0.15, 0.1)])
			out.append([_box(Vector3(0.36, 0.12, 0.18), Color(0.3, 0.3, 0.33)), Vector3(-0.15, 0.36, 0.1)])
			out.append([_box(Vector3(0.3, 0.3, 0.3), Color(0.35, 0.3, 0.28)), Vector3(0.22, 0.15, -0.22)])
			out.append([_sphere(0.1, Color(1.0, 0.5, 0.15), true), Vector3(0.22, 0.34, -0.22)])
		SENTRY:
			# A brazier on a tripod and a planted spear.
			out.append([_cyl(0.03, 0.6, Color(0.3, 0.28, 0.25)), Vector3(0.25, 0.3, 0.25)])
			out.append([_cyl(0.14, 0.12, Color(0.75, 0.55, 0.25)), Vector3(0.25, 0.64, 0.25)])
			out.append([_sphere(0.08, Color(1.0, 0.55, 0.2), true), Vector3(0.25, 0.74, 0.25)])
			out.append([_cyl(0.015, 1.2, Color(0.45, 0.32, 0.2)), Vector3(-0.28, 0.6, -0.28)])
		STATUE:
			# Plinth, robed figure, raised arm with a golden thunderbolt.
			var marble := Color(0.92, 0.9, 0.85)
			out.append([_box(Vector3(0.6, 0.25, 0.6), Color(0.7, 0.68, 0.62)), Vector3(0, 0.125, 0)])
			out.append([_cyl(0.16, 0.7, marble), Vector3(0, 0.6, 0)])
			out.append([_sphere(0.12, marble), Vector3(0, 1.03, 0)])
			out.append([_box(Vector3(0.06, 0.35, 0.06), marble), Vector3(0.18, 1.0, 0)])
			out.append([_box(Vector3(0.05, 0.22, 0.05), Color(1.0, 0.8, 0.3)), Vector3(0.18, 1.27, 0)])
		SPIKES:
			out.append([_box(Vector3(0.7, 0.04, 0.7), Color(0.45, 0.42, 0.38)), Vector3(0, 0.02, 0)])
			for sx in [-0.2, 0.0, 0.2]:
				for sz in [-0.2, 0.0, 0.2]:
					out.append([_cone(0.04, 0.16, Color(0.75, 0.6, 0.35)), Vector3(sx, 0.12, sz)])
		FIRE:
			# A sealed clay jar of Greek fire on a grate.
			out.append([_box(Vector3(0.6, 0.04, 0.6), Color(0.3, 0.28, 0.26)), Vector3(0, 0.02, 0)])
			out.append([_sphere(0.18, Color(0.6, 0.35, 0.2)), Vector3(0, 0.2, 0)])
			out.append([_cyl(0.06, 0.1, Color(0.5, 0.3, 0.18)), Vector3(0, 0.4, 0)])
		BOULDER:
			# A great round stone resting in a shallow cradle.
			out.append([_box(Vector3(0.7, 0.05, 0.7), Color(0.38, 0.35, 0.3)), Vector3(0, 0.025, 0)])
			out.append([_sphere(0.3, Color(0.62, 0.58, 0.5)), Vector3(0, 0.33, 0)])
		GAZE:
			# A stone head with glowing green eyes.
			out.append([_box(Vector3(0.3, 0.25, 0.3), Color(0.6, 0.6, 0.55)), Vector3(0, 0.125, 0)])
			out.append([_sphere(0.17, Color(0.55, 0.62, 0.5)), Vector3(0, 0.4, 0)])
			out.append([_sphere(0.04, Color(0.4, 1.0, 0.4), true), Vector3(-0.07, 0.44, 0.15)])
			out.append([_sphere(0.04, Color(0.4, 1.0, 0.4), true), Vector3(0.07, 0.44, 0.15)])
		RANGE:
			# A straw target on a stand.
			out.append([_box(Vector3(0.06, 0.5, 0.06), Color(0.45, 0.32, 0.2)), Vector3(0, 0.25, -0.2)])
			out.append([_box(Vector3(0.5, 0.5, 0.08), Color(0.85, 0.75, 0.45)), Vector3(0, 0.6, -0.2)])
			out.append([_box(Vector3(0.3, 0.3, 0.09), Color(0.95, 0.95, 0.9)), Vector3(0, 0.6, -0.2)])
			out.append([_box(Vector3(0.12, 0.12, 0.1), Color(0.8, 0.15, 0.1)), Vector3(0, 0.6, -0.2)])
		BARRACKS:
			out.append([_cyl(0.06, 0.7, Color(0.45, 0.32, 0.2)), Vector3(0, 0.35, 0)])
			out.append([_box(Vector3(0.5, 0.08, 0.08), Color(0.45, 0.32, 0.2)), Vector3(0, 0.55, 0)])
			out.append([_sphere(0.11, Color(0.7, 0.6, 0.4)), Vector3(0, 0.78, 0)])
	return out

static func _mat(c: Color, glow := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if glow:
		m.emission_enabled = true
		m.emission = c
	else:
		TileArt.grit(m)
	return m

static func _box(size: Vector3, c: Color) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	b.material = _mat(c)
	return b

static func is_trap(r: int) -> bool:
	return INFO.has(r) and INFO[r].get("trap", false)

static func _cone(r: float, h: float, c: Color) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = 0.0
	m.bottom_radius = r
	m.height = h
	m.material = _mat(c)
	return m

static func _cyl(r: float, h: float, c: Color) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.material = _mat(c)
	return m

static func _sphere(r: float, c: Color, glow := false) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	s.material = _mat(c, glow)
	return s
