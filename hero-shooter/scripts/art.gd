class_name Art
## Finds every replaceable picture, model and sound. A file in the "art" folder beside the game wins over the one built in,
## so art can be swapped without opening Godot. Anything unusable is skipped, and the title screen says why.
const PROPS := ["altar", "column", "cup", "owl", "hound_body", "hound_head", "hound_leg", "nest_body", "nest_snake", "sentry_legs", "sentry_head", "owl_wing", "scarab", "scarab_wing", "statue_zeus", "statue_ah_puch", "statue_hades", "statue_persephone", "statue_hun_batz", "statue_horus", "statue_set", "statue_chang_e", "statue_hou_yi", "left_petal", "left_seed", "shade", "handmaid"]
const SHOTS := ["bolt", "water", "wave", "arrow", "spear", "rock", "note", "lullaby", "apple", "discus", "sun", "chisel", "chain", "monkey", "thorn", "venom", "soul", "rot", "orb", "ink", "flint",
	"sunarrow", "quill", "moon", "javelin", "slag", "sand", "dart", "dawn", "silk", "blossom", "coin", "ember", "flame", "hoop", "sash", "spark", "cat", "knife", "hammer", "sunball", "spore", "plume", "serpent", "coatl"]
const UI := ["panel", "button", "button_hover", "button_pressed", "button_disabled", "logo", "title_bg"]
const TRACKS := ["title", "olympus", "xibalba", "asphodel", "egypt", "moon", "norse", "overtime"]
const NEEDS := ["idle", "walk", "attack", "die"]
static var root := ""             # the folder beside the game, or "" when there is none
static var yours: Array[String] = []     # files in use
static var wrong: Array[String] = []     # files that could not be used, and why
static var cache := {}

static func ready() -> void:
	cache.clear(); yours.clear(); wrong.clear(); root = ""
	var at := OS.get_environment("AGON_ART")
	if at == "": at = OS.get_executable_path().get_base_dir().path_join("art")
	if not DirAccess.dir_exists_absolute(at): return
	root = at
	for dir in ["tiles", "surfaces", "models", "icons", "portraits", "ui", "sounds", "music"]:
		var known := names(dir)
		var path := root.path_join(dir)
		if not DirAccess.dir_exists_absolute(path): continue
		for file in DirAccess.get_files_at(path):
			var ext := file.get_extension().to_lower(); var key: String = dir + "/" + file.get_basename()
			if ext in ["txt", "md", "import", "bbmodel", "ini", "db"] or file.begins_with("."): continue
			if not ext in exts(dir): wrong.append("%s/%s: use %s here" % [dir, file, " or ".join(exts(dir))]); continue
			if not file.get_basename() in known: wrong.append("%s/%s: the game has nothing by this name" % [dir, file]); continue
			var got = _open(dir, path.path_join(file), file)
			if got: cache[key] = got; yours.append(dir + "/" + file)
	Surface.made.clear(); Surface.means.clear(); Surface.finder = (func(n): return cache.get("surfaces/" + n)) if yours.any(func(f): return f.begins_with("surfaces/")) else Callable()
	print("Your art, from %s: %d in use" % [root, yours.size()])
	for x in wrong: print("  not usable: ", x)

static func exts(dir: String) -> Array:
	return {"models": ["glb"], "sounds": ["ogg", "wav"], "music": ["ogg"]}.get(dir, ["png"])

static func names(dir: String) -> Array:
	match dir:
		"tiles", "surfaces": return _built_in(dir)
		"models": return _built_in(dir) + PROPS + SHOTS.map(func(s): return "shot_" + s)
		"icons": return Icons.ART.keys()
		"portraits": return Heroes.ORDER
		"ui": return UI
		"sounds": return Sfx.names
		"music": return TRACKS
	return []

static func _built_in(dir: String) -> Array:
	return Array(ResourceLoader.list_directory("res://art/" + dir)).map(func(f): return f.get_basename())

static func mine(dir: String, n: String) -> bool:   # did the player bring this one?
	return exts(dir).any(func(e): return "%s/%s.%s" % [dir, n, e] in yours)

static func _open(dir: String, path: String, file: String):
	match dir:
		"sounds", "music":
			var s: AudioStream = AudioStreamOggVorbis.load_from_file(path) if file.get_extension().to_lower() == "ogg" else AudioStreamWAV.load_from_file(path)
			if s == null or s.get_length() <= 0.0: wrong.append("%s/%s: could not be read" % [dir, file]); return null
			return s
		"models":
			var doc := GLTFDocument.new(); var st := GLTFState.new()
			if doc.append_from_file(path, st) != OK: wrong.append("models/%s: could not be read as a .glb" % file); return null
			var n := doc.generate_scene(st)
			if n == null: wrong.append("models/%s: there is no model inside" % file); return null
			var bad := ""
			if file.get_basename() in Heroes.ORDER: bad = missing(n, file)
			elif n.find_children("*", "MeshInstance3D", true, false).is_empty(): bad = "there is no shape inside"
			var p := PackedScene.new(); p.pack(n); n.free()
			if bad: wrong.append("models/%s: %s" % [file, bad]); return null
			return p
	var i := Image.load_from_file(path)
	if i == null or i.is_empty(): wrong.append("%s/%s: could not be read as a picture" % [dir, file]); return null
	if dir in ["tiles", "surfaces"]: i.generate_mipmaps()
	return ImageTexture.create_from_image(i)

static func missing(n: Node, file_: String) -> String:   # what a fighter must have: the parts the hands use and the four clips
	if n.find_child("arm_right", true, false) == null: return "needs a group called arm_right"
	var name_ := file_.get_basename()   # whoever holds something now must still hold it
	var old := (load("res://art/models/%s.glb" % name_) as PackedScene).instantiate()
	var held := old.find_child("weapon", true, false) != null; old.free()
	if held and n.find_child("weapon", true, false) == null: return "needs a group called weapon"
	var ap: AnimationPlayer = n.find_child("AnimationPlayer", true, false)
	if ap == null: return "has no animations"
	for c in NEEDS:
		if not Array(ap.get_animation_list()).any(func(a): return c in a): return "needs an animation with \"%s\" in its name" % c
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			if not m.mesh.surface_get_material(i) is StandardMaterial3D: return "%s has no texture" % m.name
	return ""

static func find(dir: String, n: String):   # yours, else the built-in one, else null
	var k := dir + "/" + n
	if not cache.has(k):
		cache[k] = null
		for e in exts(dir):
			var f := "res://art/%s.%s" % [k, e]
			if cache[k] == null and ResourceLoader.exists(f): cache[k] = load(f)
	return cache[k]

static func tex(dir: String, n: String) -> Texture2D: return find(dir, n)
static func model(n: String) -> Node3D:
	var p: PackedScene = find("models", n)
	return p.instantiate() as Node3D if p else null

## A fighter's surface. The rounded ones carry their colours in the shape itself and get soft light round the edges; drawn (pixel) ones stay flat.
static func dress(m: StandardMaterial3D) -> bool:
	if m.albedo_texture != null and m.vertex_color_use_as_albedo:   # smoothed from a drawn model
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; m.roughness = 0.8; m.metallic_specular = 0.22; m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6; return true
	if m.resource_name.begins_with("smooth_") and m.albedo_texture != null:   # painted (tools/models/paint.py): the picture carries the light and shade of each material
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.vertex_color_use_as_albedo = false
		if "glow" in m.resource_name:   # burning from within, but still a thing with a near side and a far one
			m.normal_enabled = false; m.emission_enabled = true; m.emission = Color.WHITE; m.emission_texture = m.albedo_texture; m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; m.emission_energy_multiplier = 0.68
			m.albedo_color = Color(0.42, 0.42, 0.42); m.roughness = 0.35; m.metallic_specular = 0.5; m.rim_enabled = true; m.rim = 0.5; m.rim_tint = 0.5; return true
		m.rim_enabled = true; m.rim = 0.22; m.rim_tint = 0.75; m.normal_scale = 1.0
		m.metallic_specular = 0.6 if "gloss" in m.resource_name else (0.5 if "metal" in m.resource_name else (0.3 if "hair" in m.resource_name else 0.15))
		return true
	if not m.vertex_color_use_as_albedo:
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; m.roughness = 1.0; m.metallic_specular = 0.1; return false
	m.vertex_color_is_srgb = true
	if "glow" in m.resource_name: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; return true
	m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6
	m.metallic_specular = 0.6 if "gloss" in m.resource_name else (0.5 if "metal" in m.resource_name else 0.22)
	return true

static func prop(n: String) -> Node3D:   # a model for something the game otherwise builds from blocks, or null
	if Fx.off: return null
	var x := model(n)
	if x == null: return null
	for m: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var s := m.mesh.surface_get_material(i) as BaseMaterial3D
			if s: dress(s)
			if s and "glow" in s.resource_name and s.emission_enabled: s.emission_energy_multiplier = 0.9; s.albedo_color = Color(0.2, 0.2, 0.2); s.roughness = 0.7; s.metallic_specular = 0.2   # a shot is light first and a thing second
			if s and "glow" in s.resource_name: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # light throws no shadow, and it is one thing less to draw
	var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false)
	if ap and ap.get_animation_list().size() > 0:
		var a: String = ap.get_animation_list()[0]
		for b in ap.get_animation_list(): if "idle" in b: a = b
		ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR; ap.autoplay = a
	return x

static func swap(n: Node3D, what: String) -> Node3D:   # show a drawn model in place of n's blocks
	var x := prop(what)
	if x:
		for c in n.get_children(): if c is Node3D: c.visible = false
		n.add_child(x)
	return n
