class_name Art
## Finds every replaceable picture, model and sound. A file in the "art" folder beside the game wins over the one built in,
## so art can be swapped without opening Godot. Anything unusable is skipped, and the title screen says why.
const PROPS := ["column", "wall", "orb", "cup", "decoy", "bulb", "seed", "nest", "turret", "web", "blade", "altar"]
const SHOTS := ["dolphin", "brokenspear", "pinetrunk", "bulltail", "bullleg", "heavenbull", "breeze", "windcoil", "windhorse", "turneddisc", "redlotus", "huntspear", "waterlamp", "huntlion", "twindrop", "lilyarm", "dovepair", "nectar", "zeuseagle", "omenbird", "twinsnake", "brightdisc", "cursebowl", "sliotar", "scythes", "gaebolg", "swordlight", "graillight", "lance", "oath", "greenaxe", "mau", "wisp", "redwyrm", "whitewyrm", "raven", "mantle", "courtrose", "ricegrain", "fishnet", "javelin", "valkyrie", "tomoe", "bolt", "drum", "petal", "butterfly", "discus", "sun", "ink", "glyph", "thorn", "rot", "owl", "needle", "cake", "thread", "water", "wave", "arrow", "spear", "rock", "note", "lullaby", "apple", "chisel", "soul", "chain", "venom", "orb", "hound", "eagle", "bat", "moon", "rabbit", "ember", "ray", "sunball", "scarab", "hammer", "ring", "knife", "coffin", "wolf", "coin", "web", "spider", "feather", "cat", "plume", "serpent", "king", "troupe", "boar", "palm", "quill", "deed", "poodle", "brand", "ghosthound", "snowball", "avalanche", "icearrow", "harpoon", "blindfold", "sunarrow", "skull", "dumpling", "rider_night", "rider_sun", "duck", "stoneling", "goose", "egg", "basin", "name", "coach", "star8", "lion", "brine", "viper", "sting", "mushussu", "scorp", "bullman", "stormcrow", "fishman", "bull", "sickle", "ropes", "goldring", "xiuhcoatl", "glassknife", "doe", "nightowl", "nightwind", "imp", "cacao", "ball", "pointer", "stag", "trumpeter", "moment", "twins", "dust", "syllable", "scroll", "ships", "magpie", "silver", "swanpair", "dreamer", "wedge", "grapes", "tablet", "flood", "seawall", "songwave", "flintknife", "morningstar", "firearrow", "wingedsun", "necklace", "universering", "sash", "falcon", "heavyarrow", "dawnball", "slab", "goldnet", "copal", "adder"]
const UI := ["panel", "button", "button_hover", "button_pressed", "button_disabled", "logo", "title_bg", "arena_olympus", "arena_xibalba", "arena_asphodel", "arena_kunlun", "arena_duat", "arena_yggdrasil"]
const TRACKS := ["title", "olympus", "xibalba", "asphodel", "kunlun", "duat", "yggdrasil", "overtime"]
const NEEDS := ["idle", "walk", "attack", "die"]
static var root := ""             # the folder beside the game, or "" when there is none
static var yours: Array[String] = []     # files in use
static var wrong: Array[String] = []     # files that could not be used, and why
static var cache := {}

static func ready() -> void:
	cache.clear(); yours.clear(); wrong.clear(); root = ""
	var at := OS.get_environment("HUBRIS_ART")
	if at == "": at = OS.get_executable_path().get_base_dir().path_join("art")
	if not DirAccess.dir_exists_absolute(at): return
	root = at
	for dir in ["surfaces", "models", "icons", "portraits", "ui", "sounds", "music"]:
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
	Surface.made.clear(); Surface.means.clear(); Surface.finder = func(n): return cache.get("surfaces/" + n)
	if not yours.any(func(f): return f.begins_with("surfaces/")): Surface.finder = Callable()
	print("Your art, from %s: %d in use" % [root, yours.size()])
	for x in wrong: print("  not usable: ", x)

static func exts(dir: String) -> Array:
	return {"models": ["glb"], "sounds": ["ogg", "wav"], "music": ["ogg"]}.get(dir, ["png"])

static func names(dir: String) -> Array:
	match dir:
		"surfaces":
			var out := []
			for f in ResourceLoader.list_directory("res://art/surfaces"): if f.ends_with(".png"): out.append(f.get_basename())
			return out
		"models": return Heroes.every().map(func(h): return Heroes.DATA[h].model) + ["dummy"] + PROPS + SHOTS.map(func(s): return "shot_" + s)
		"icons":
			var out := []
			for h in Heroes.every(): for s in Body.SLOTS: out.append(h + "_" + s)
			return out
		"portraits": return Heroes.every()
		"ui": return UI
		"sounds": return Sfx.names
		"music": return TRACKS
	return []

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
			if file.get_basename() in Heroes.every(): bad = missing(n, file)
			elif n.find_children("*", "MeshInstance3D", true, false).is_empty(): bad = "there is no shape inside"
			var p := PackedScene.new(); p.pack(n); n.free()
			if bad: wrong.append("models/%s: %s" % [file, bad]); return null
			return p
	var i := Image.load_from_file(path)
	if i == null or i.is_empty(): wrong.append("%s/%s: could not be read as a picture" % [dir, file]); return null
	if dir == "surfaces": i.generate_mipmaps()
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
	if p == null: return null
	if p.resource_path.begins_with("res://art/"): _lately(n)
	return p.instantiate() as Node3D
const ROOM := 24                       # a champion takes about seven megabytes, and a browser has few to spare
static var lately: Array[String] = []  # the models used last, the newest at the end
static func _lately(n: String) -> void:   # whoever has not been seen for longest is put away until they are needed again; those on stage keep theirs
	lately.erase(n); lately.append(n)
	if lately.size() > ROOM: cache.erase("models/" + lately.pop_front()); Eyes.forget()

static func prop(n: String) -> Node3D:   # a model for something the game otherwise builds from blocks, or null
	if Fx.off: return null
	var x := model(n)
	if x == null: return null
	for m: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var s := m.mesh.surface_get_material(i) as BaseMaterial3D
			if s: s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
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
