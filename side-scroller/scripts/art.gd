class_name Art
## Lets picture files stand in for the drawings made by code.
## A file in the art folder with a known name is used; anything missing keeps
## its drawn look. The names and sizes are in docs/ART_GUIDE.md.
##
## The folder is "art" beside the game, or side-scroller/art in the project.

const REGION_IDS: Array[String] = ["asphodel", "pines", "moon", "lesbos", "flower", "leuke", "lethe", "kur", "thread"]
const FLOOR := 8.0                  # feet stand this far above the bottom of a picture
const FPS := 10.0
const POSES: Array[String] = ["idle", "run", "jump", "fall", "dash", "cling", "slam", "attack", "attack_up", "attack_down", "heal", "hurt", "rest"]
const POSE_ELSE := {"attack_up": "attack", "attack_down": "attack", "slam": "fall", "cling": "fall", "fall": "jump", "dash": "run", "jump": "idle", "run": "idle", "attack": "idle", "heal": "idle", "hurt": "idle", "rest": "idle"}
const FOES := {
	"mourner": [],
	"ker": ["ready", "swoop", "rest"],
	"bulb": ["spit"],
	"crawler": [],
	"hoplite": ["hunt", "ready", "lunge", "open"],
	"lantern": [],
	"hopper": ["land", "air"],
	"runner": ["hunt", "ready", "smash"],
	"inkling": ["rest", "air"],
	"droplet": ["rest", "air"],
	"page": [],
	"quill": ["ready", "drop", "stuck"],
	"hummer": ["line", "ready", "dart", "rest"],
	"monarch": [],
	"cempa": ["open"],
	"gull": ["ready", "dive", "back"],
	"whirl": ["ready", "rush"],
	"thrower": ["ready", "thrown"],
	"nameless": ["sink", "under", "rise", "grab"],
	"wisp": [],
	"plumed": ["crouch", "rise", "hang", "drop", "eat"],
}
const FLIERS: Array[String] = ["ker", "lantern", "page", "quill", "hummer", "monarch", "gull", "wisp"]
const BOSSES := {
	"monychus": ["roar", "walk", "paw", "gallop", "daze", "raise", "smash", "hurl", "crouch", "leap", "stagger", "fall"],
	"inspector": ["slash", "seals", "edicts", "scroll", "stagger", "fall"],
	"scholiast": ["strike", "blots", "pens", "aim", "dash", "rest", "stagger", "fall"],
	"macuil": ["bow", "steps", "sweep", "stomp", "petals", "beans", "stagger", "fall"],
	"zephyrus": ["cast", "gust", "twist", "aim", "swoop", "stagger", "fall"],
	"lethe": ["surge", "geyser", "mist", "rain", "rest", "flood", "stagger", "fall"],
	"namtar": ["ring", "spiral", "wall", "aim", "dash", "rest", "stagger", "fall"],
}
const PROPS := {
	"bench": Vector2(160, 128), "tablet": Vector2(128, 128), "urn": Vector2(128, 128), "petal": Vector2(128, 128), "notch": Vector2(128, 128),
	"fragment": Vector2(128, 128), "drum": Vector2(128, 128), "bloom": Vector2(128, 128), "pile": Vector2(320, 192), "arch": Vector2(192, 192),
}
## Things thrown or dropped. [canvas, stands on the floor, turns to face where it goes]
const SHOTS := {
	"discus": [Vector2(64, 64), false, false], "ink": [Vector2(64, 64), false, false], "seed": [Vector2(64, 64), false, false],
	"ember": [Vector2(64, 64), false, false], "cone": [Vector2(64, 64), false, false], "stone": [Vector2(64, 64), false, false],
	"blight": [Vector2(64, 64), false, false], "mist": [Vector2(64, 64), false, false], "log": [Vector2(96, 96), false, false],
	"petal": [Vector2(64, 64), false, true], "plume": [Vector2(64, 64), false, true], "edict": [Vector2(64, 64), false, true],
	"seal": [Vector2(128, 128), true, false], "pen": [Vector2(64, 128), true, false],
	"twister": [Vector2(160, 176), true, false], "surge": [Vector2(224, 160), true, false],
}
const FOE_BOX := Vector2(192, 144)
const BOSS_BOX := Vector2(480, 320)
const PERSON_BOX := Vector2(160, 160)
const HERO_BOX := Vector2(128, 128)

static var folder := ""             # where files are read from; "" until looked for
static var cache := {}              # name -> Texture2D or null
static var sizes := {}


static func find_folder() -> String:
	if folder == "":
		folder = OS.get_environment("BLOOM_ART")
		if folder == "":
			var beside := OS.get_executable_path().get_base_dir().path_join("art")
			folder = beside if DirAccess.dir_exists_absolute(beside) and not OS.has_feature("editor") else ProjectSettings.globalize_path("res://art")
	return folder


## Forget everything, so changed files are read again (F5 in the game).
static func reload() -> void:
	cache.clear()


## The picture with this name, or null. Small pictures are enlarged in whole
## steps first, so pixel art stays crisp.
static func get_tex(name: String) -> Texture2D:
	if cache.has(name):
		return cache[name]
	var img: Image = null
	var path := find_folder().path_join(name + ".png")
	if FileAccess.file_exists(path):
		img = Image.load_from_file(path)
	elif ResourceLoader.exists("res://art/" + name + ".png"):
		img = (load("res://art/" + name + ".png") as Texture2D).get_image()
	var tex: Texture2D = null
	if img and img.get_width() > 0:
		sizes[name] = img.get_size()
		if img.is_compressed(): img.decompress()
		if img.get_height() <= 160 and img.get_width() <= 2048:
			img.convert(Image.FORMAT_RGBA8)
			img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
		tex = ImageTexture.create_from_image(img)
	cache[name] = tex
	return tex


static func frames(tex: Texture2D, box: Vector2) -> int:
	return maxi(1, roundi((float(tex.get_width()) / tex.get_height()) / (box.x / box.y)))


## Draws one frame of a strip. at = the feet (or the middle, if centred).
static func put(ci: CanvasItem, tex: Texture2D, box: Vector2, at: Vector2, frame := 0, face := 1.0, centred := false, turn := 0.0, tint := Color.WHITE) -> void:
	var n := frames(tex, box)
	var w := float(tex.get_width()) / n
	var o := -box * 0.5 if centred else Vector2(-box.x * 0.5, FLOOR - box.y)
	ci.draw_set_transform(at, turn, Vector2(face, 1))
	ci.draw_texture_rect_region(tex, Rect2(o, box), Rect2(posmod(frame, n) * w, 0, w, tex.get_height()), tint, false, true)
	ci.draw_set_transform(Vector2.ZERO)


static func bright(flash: float) -> Color:
	var k := 1.0 + 3.0 * clampf(flash, 0, 1)
	return Color(k, k, k)


## Foes and bosses: kind_state.png if there is one, else kind.png. False = draw it by code.
static func foe(f: Foe, dir: String, box: Vector2, state: String) -> bool:
	var tex := get_tex("%s/%s_%s" % [dir, f.kind, state])
	var clock := f.st
	if tex == null:
		# These must look different or the fight can't be read
		if f.kind == "nameless" and state in ["sink", "under", "rise"]:
			return false
		tex = get_tex("%s/%s" % [dir, f.kind])
		clock = f.t
	if tex == null:
		return false
	var turn := f.up.angle() + PI * 0.5 if f.kind == "crawler" else 0.0
	put(f, tex, box, Vector2.ZERO, int(clock * FPS), float(f.face), f.kind in FLIERS, turn, bright(f.flash))
	return true


## Someone to talk to: id_talk.png while they speak, if there is one.
static func person(ci: CanvasItem, id: String, t: float, face: float, talking: bool) -> bool:
	var tex: Texture2D = get_tex("people/%s_talk" % id) if talking else null
	if tex == null: tex = get_tex("people/" + id)
	if tex == null:
		return false
	put(ci, tex, PERSON_BOX, Vector2.ZERO, int(t * FPS), face)
	return true


## Hyacinth. empty = the discus is out of his hand.
static func hero(pose: String, empty: bool) -> Texture2D:
	var p := pose
	while true:
		if empty:
			var e := get_tex("hyacinth/%s_empty" % p)
			if e: return e
		var tex := get_tex("hyacinth/" + p)
		if tex: return tex
		if not POSE_ELSE.has(p): return null
		p = POSE_ELSE[p]
	return null


## A tile picture for a region, or one shared by all. Files ending _2, _3 ... are mixed in.
static func tile(region: String, part: String, pick: float) -> Texture2D:
	for base: String in ["tiles/%s_%s" % [region, part], "tiles/" + part]:
		if get_tex(base) == null: continue
		var n := 1
		while get_tex("%s_%d" % [base, n + 1]) != null: n += 1
		var i := mini(int(pick * n), n - 1)
		return get_tex(base if i == 0 else "%s_%d" % [base, i + 1])
	return null


static func icon(ci: CanvasItem, name: String, p: Vector2, size: float, tint := Color.WHITE) -> bool:
	var tex := get_tex(name)
	if tex == null:
		return false
	ci.draw_texture_rect(tex, Rect2(p - Vector2(size, size) * 0.5, Vector2(size, size)), false, tint)
	return true


## Every name the game looks for, and the size of one frame in game pixels.
static func slots() -> Dictionary:
	var out := {}
	for p in POSES:
		out["hyacinth/" + p] = HERO_BOX
		out["hyacinth/%s_empty" % p] = HERO_BOX
	for id: String in Figure.CAST:
		if id != "hyacinth" and id != "macuil" and id != "inspector" and id != "zephyrus":
			out["people/" + id] = PERSON_BOX
			out["people/%s_talk" % id] = PERSON_BOX
		out["portraits/" + id] = Vector2(192, 192)
	for id: String in ["macuil", "inspector", "zephyrus"]:
		out["people/" + id] = PERSON_BOX
		out["people/%s_talk" % id] = PERSON_BOX
	for k: String in FOES:
		out["foes/" + k] = FOE_BOX
		for s: String in FOES[k]: out["foes/%s_%s" % [k, s]] = FOE_BOX
	for k: String in BOSSES:
		out["bosses/" + k] = BOSS_BOX
		for s: String in BOSSES[k]: out["bosses/%s_%s" % [k, s]] = BOSS_BOX
	for k: String in PROPS: out["props/" + k] = PROPS[k]
	for k: String in Story.POWERS:
		if k != "slam" and k != "double" and k != "debt" and k != "climb": out["props/power_" + k] = Vector2(128, 128)
	for k: String in Story.CHARMS: out["keepsakes/" + k] = Vector2(48, 48)
	for k: String in SHOTS: out["shots/" + k] = SHOTS[k][0]
	for r: String in [""] + REGION_IDS:
		var pre := "tiles/" + (r + "_" if r != "" else "")
		out[pre + "ground"] = Vector2(48, 48)
		out[pre + "top"] = Vector2(48, 72)
		out[pre + "side"] = Vector2(48, 48)
		out[pre + "under"] = Vector2(48, 72)
		out[pre + "plank"] = Vector2(48, 48)
		out[pre + "thorn"] = Vector2(48, 48)
		out[pre + "crack"] = Vector2(48, 48)
		out[pre + "weak"] = Vector2(48, 48)
	for r in REGION_IDS:
		out["backdrops/%s_sky" % r] = Vector2(1280, 720)
		for l: String in ["far", "mid", "near"]: out["backdrops/%s_%s" % [r, l]] = Vector2(1280, 900)
	out["ui/logo"] = Vector2(800, 200)
	out["ui/title_bg"] = Vector2(1280, 720)
	out["ui/panel"] = Vector2(48, 48)
	out["ui/petal"] = Vector2(48, 48)
	out["ui/petal_empty"] = Vector2(48, 48)
	out["ui/obol"] = Vector2(32, 32)
	return out


## What's in the folder and whether the game understands it, one line per file.
static func report() -> PackedStringArray:
	var known := slots()
	var out := PackedStringArray()
	for dir in DirAccess.get_directories_at(find_folder()):
		for file in DirAccess.get_files_at(find_folder().path_join(dir)):
			if file.get_extension().to_lower() == "import": continue
			var name := dir.path_join(file.get_basename())
			if file.get_extension() != "png":
				out.append("NOT USED  %s: only .png files are read" % dir.path_join(file))
				continue
			var base := name
			var cut := name.rfind("_")
			if not known.has(base) and dir == "tiles" and cut > 0 and name.substr(cut + 1).is_valid_int(): base = name.substr(0, cut)
			if not known.has(base):
				out.append("NOT USED  %s: no picture has this name" % name)
				continue
			var tex := get_tex(name)
			if tex == null:
				out.append("NOT USED  %s: could not be opened" % name)
				continue
			var box: Vector2 = known[base]
			var n := frames(tex, box)
			var want := box.x / box.y * n
			var off := absf(float(tex.get_width()) / tex.get_height() / want - 1.0)
			var size: Vector2i = sizes.get(name, Vector2i(tex.get_size()))
			var one := dir in ["tiles", "backdrops", "ui", "portraits", "keepsakes", "props", "shots"]
			if off > 0.02 or (one and n > 1):
				out.append("STRETCHED %s: is %dx%d, the shape should be %dx%d%s" % [name, size.x, size.y, box.x, box.y, "" if one else " per frame"])
			else:
				out.append("ok        %s: %dx%d%s" % [name, size.x, size.y, ", %d frames" % n if n > 1 else ""])
	return out
