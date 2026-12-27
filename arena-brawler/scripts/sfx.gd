class_name Sfx
## Sounds. Each name can be replaced by a file art/sounds/<name>.ogg or .wav; until then it is made here by code.
const RATE := 22050
const names := ["cat", "count", "fight", "hover", "crowd_bed", "crowd_cheer", "crowd_gasp", "crowd_roar", "beat", "beat_big", "bolt", "zap", "thunder", "splash", "wave", "quake", "swing", "swing_big", "hit", "hit_big", "clang", "arrow", "draw", "chime", "pluck", "song", "venom", "slither", "gaze", "stone", "grunt", "sheep", "howl", "vine", "chisel", "discus", "wind", "bloom", "thorn", "roots", "spring", "rot", "owl", "bells", "soul", "chain", "cerberus", "ward", "blink", "charge", "jump", "land", "reload", "death", "ult", "heal", "tick", "crit", "kill", "horn", "altar_good", "altar_bad", "win", "lose", "click"]
## The sounds that tell champions apart are files, made by tools/sounds.py: swing_<champion>, hit_<weapon>, ult_<champion> and <champion>_<ability>.
const WEAPON := {"dionysus": "staff", "caeneus": "spear", "gilgamesh": "blade", "enkidu": "blunt", "zephyrus": "silk", "antinous": "petal", "hermaphroditus": "water", "ganymede": "water", "tiresias": "claw", "asushunamir": "light", "cu_chulainn": "spear", "riastrad": "claw", "arthur": "blade", "galahad": "blade", "lancelot": "spear", "mordred": "blade", "gawain": "blade", "bastet": "claw", "merlin": "light", "morgan": "claw", "guinevere": "petal", "lakapati": "petal", "raijin": "zap", "xochipilli": "petal", "wukong": "staff", "hades": "spear", "poseidon": "water", "achilles": "spear", "polyphemus": "stone", "camazotz": "claw", "patroclus": "spear", "hou_yi": "staff", "ne_zha": "fire", "set": "blunt", "horus": "spear", "loki": "knife", "thor": "blunt", "heimdall": "blade", "eitri": "stone", "uriel": "fire", "fafnir": "claw", "xiuhtecuhtli": "fire", "itzpapalotl": "blade", "lilith": "claw", "ek_chuah": "blade", "asag": "stone", "geb": "blunt", "dullahan": "bone", "itztlacoliuhqui": "glass",
	"hyacinthus": "light", "thoth": "ink", "persephone": "petal", "ah_puch": "bone", "tuer_shen": "silk", "zeus": "zap", "atalanta": "arrow", "medusa": "bite", "hun_batz": "ink", "pythia": "note", "siren": "note", "quetzalcoatl": "petal", "chang_e": "glass", "hephaestus": "fire", "ra": "light", "freya": "arrow", "mephisto": "fire", "barbatos": "blunt", "zurvan": "glass", "calliope": "note", "caer_ibormeith": "glass", "geshtinanna": "stone", "ishtar": "light", "tiamat": "water", "morana": "blade", "skadi": "arrow", "baba_yaga": "bone", "sequana": "water", "khepri": "light", "arachne": "silk", "hecate": "fire", "khione": "glass", "charon": "water"}
const THROWN := {"dolphin": "water", "brokenspear": "spear", "pinetrunk": "blunt", "bulltail": "silk", "bullleg": "blunt", "heavenbull": "stone", "breeze": "silk", "windcoil": "silk", "windhorse": "blunt", "turneddisc": "ring", "redlotus": "petal", "huntspear": "spear", "waterlamp": "fire", "huntlion": "bite", "twindrop": "water", "lilyarm": "water", "dovepair": "petal", "nectar": "water", "zeuseagle": "claw", "omenbird": "claw", "twinsnake": "bite", "brightdisc": "light", "cursebowl": "ink", "sliotar": "blunt", "scythes": "blade", "gaebolg": "spear", "swordlight": "blade", "graillight": "light", "lance": "spear", "oath": "knife", "greenaxe": "blade", "mau": "claw", "wisp": "light", "redwyrm": "fire", "whitewyrm": "glass", "raven": "claw", "mantle": "fire", "courtrose": "petal", "ricegrain": "petal", "fishnet": "silk", "javelin": "spear", "valkyrie": "spear", "tomoe": "zap", "firearrow": "arrow", "wingedsun": "light", "necklace": "ring", "universering": "ring", "sash": "silk", "falcon": "claw", "heavyarrow": "spear", "dawnball": "fire", "flintknife": "glass", "flood": "water", "seawall": "water", "songwave": "water", "morningstar": "light", "chisel": "glass", "moon": "glass", "thorn": "petal", "petal": "petal", "feather": "petal", "plume": "petal", "butterfly": "petal", "rot": "bone", "soul": "bone", "chain": "ring", "owl": "claw", "eagle": "claw", "bat": "claw", "cat": "claw", "hound": "claw", "wolf": "claw", "spider": "bite", "scarab": "bite", "venom": "bite", "needle": "knife", "knife": "knife", "thread": "silk", "web": "silk",
	"arrow": "arrow", "spear": "spear", "rock": "stone", "slab": "stone", "coffin": "stone", "drum": "blunt", "hammer": "blunt", "boar": "blunt", "palm": "fire", "quill": "arrow", "deed": "knife", "poodle": "bite", "brand": "fire", "ghosthound": "bite", "snowball": "glass", "avalanche": "stone", "goldring": "glass", "xiuhcoatl": "fire", "glassknife": "blade", "doe": "blunt", "nightowl": "claw", "nightwind": "silk", "imp": "bite", "cacao": "blunt", "ball": "blunt", "pointer": "bite", "stag": "blunt", "trumpeter": "blunt", "moment": "glass", "twins": "light", "dust": "bone", "syllable": "note", "scroll": "silk", "ships": "water", "magpie": "claw", "silver": "glass", "swanpair": "silk", "dreamer": "note", "wedge": "stone", "grapes": "petal", "tablet": "stone", "stoneling": "stone", "goose": "bite", "egg": "blunt", "basin": "blunt", "name": "note", "coach": "blunt", "star8": "light", "lion": "claw", "brine": "water", "viper": "bite", "sting": "arrow", "mushussu": "claw", "scorp": "bite", "bullman": "blunt", "stormcrow": "zap", "fishman": "water", "bull": "blunt", "sickle": "blade", "ropes": "silk", "icearrow": "arrow", "harpoon": "spear", "blindfold": "silk", "sunarrow": "light", "skull": "bone", "dumpling": "blunt", "rider_night": "blunt", "rider_sun": "blunt", "duck": "water", "cake": "blunt", "rabbit": "blunt", "king": "staff", "troupe": "ink", "ink": "ink", "glyph": "ink", "note": "note", "lullaby": "note", "orb": "note", "bolt": "zap", "discus": "ring", "ring": "ring", "coin": "ring", "ember": "fire", "ray": "light", "sun": "light", "sunball": "light", "water": "water", "wave": "water", "serpent": "water"}
static func impact(hero: String, a: Dictionary) -> String:
	return "hit_" + String(THROWN.get(a.get("look", ""), WEAPON.get(hero, "blunt"))) + ("+" if a.get("dmg", 0.0) >= 20.0 else "")   # a heavy one is the same, but deeper
static func name_all(d: Dictionary, n: String) -> void:   # every ability asks for its own sound instead of the kind of sound it is
	if d.has("snd"):
		if d.snd == "ult": d.erase("snd")               # the theme of the ultimate says it already
		else: kinds[n] = d.snd; d["snd"] = n
	for k in ["land", "spit", "crash"]: if d.get(k) is Dictionary: name_all(d[k], n + "_" + k)
static var kinds := {}           # own sound -> the common one, for when there is no file
static var lib := {}
static var off := false
static var root: Node
static var last := {}
static var vol := 0.8

static func ready(host: Node) -> void:
	root = host
	if lib: return
	var make := {
		"beat": func(t): return _s(t, 130 - 90 * t) * exp(-t * 13) + _n(0.5) * exp(-t * 60) * 0.5,
		"beat_big": func(t): return _s(t, 82 - 40 * t) * exp(-t * 6) * 1.1 + _s(t, 164 - 80 * t) * exp(-t * 9) * 0.4 + _n(0.4) * exp(-t * 40) * 0.5,
		"bolt": func(t): return _n() * exp(-t * 14) * 0.5 + _sq(t, 900 - 2600 * t) * exp(-t * 16) * 0.3,
		"zap": func(t): return _n() * exp(-t * 7) * 0.5 * (0.5 + 0.5 * _sq(t, 60)) + _sq(t, 1800 - 5000 * t) * exp(-t * 18) * 0.25,
		"thunder": func(t): return _n(0.25) * exp(-t * 3.2) * 1.5 + _n() * exp(-t * 22) * 0.6,
		"splash": func(t): return _n(0.5) * exp(-t * 9) * 0.7 + _s(t, 300 - 500 * t) * exp(-t * 12) * 0.3,
		"quake": func(t): return _s(t, 70 - 40 * t) * exp(-t * 4) * 0.8 + _n(0.15) * exp(-t * 4) * 1.3,
		"swing": func(t): return _n(0.4) * sin(minf(1, t * 6) * PI) * 0.5,
		"swing_big": func(t): return _n(0.2) * sin(minf(1, t * 3.5) * PI) * 0.9,
		"hit": func(t): return _s(t, 190 - 300 * t) * exp(-t * 18) * 0.8 + _n() * exp(-t * 40) * 0.4,
		"hit_big": func(t): return _s(t, 110 - 120 * t) * exp(-t * 11) + _n(0.5) * exp(-t * 24) * 0.6,
		"clang": func(t): return (_s(t, 620) + _s(t, 1130) * 0.7 + _s(t, 1790) * 0.5) * exp(-t * 9) * 0.35 + _n() * exp(-t * 60) * 0.3,
		"arrow": func(t): return _n(0.7) * exp(-t * 16) * 0.5 + _s(t, 240 - 300 * t) * exp(-t * 22) * 0.6,
		"chime": func(t): return (_s(t, 880) + _s(t, 1320) * 0.6 + _s(t, 1760) * 0.3) * exp(-t * 5) * 0.32,
		"pluck": func(t): return (_s(t, 520) + _s(t, 1040) * 0.5 + _s(t, 1560) * 0.25) * exp(-t * 7) * 0.45,
		"song": func(t): return (_s(t, 523 + 5 * sin(t * 32)) + _s(t, 659 + 5 * sin(t * 30)) * 0.8 + _s(t, 784) * 0.5) * sin(minf(1, t / 1.1) * PI) * 0.3,
		"venom": func(t): return _n(0.9) * exp(-t * 30) * 0.4 + _s(t, 700 - 1500 * t) * exp(-t * 30) * 0.2,
		"gaze": func(t): return (_s(t, 180 + 420 * t) + _s(t, 187 + 440 * t)) * sin(minf(1, t * 1.6) * PI) * 0.35,
		"stone": func(t): return _n(0.35) * exp(-t * 10) + _s(t, 120) * exp(-t * 14) * 0.6,
		"vine": func(t): return _n(0.6) * sin(minf(1, t * 3) * PI) * 0.35 + _s(t, 300 + 500 * t) * exp(-t * 7) * 0.2,
		"chisel": func(t): return (_s(t, 1900) + _s(t, 2750) * 0.6) * exp(-t * 34) * 0.4 + _n() * exp(-t * 45) * 0.25,
		"discus": func(t): return _s(t, 420 + 60 * sin(t * 90)) * exp(-t * 7) * 0.35 + _n(0.4) * sin(minf(1, t * 4) * PI) * 0.35,
		"wind": func(t): return _n(0.3) * sin(minf(1, t * 2) * PI) * 0.9,
		"bloom": func(t): return (_s(t, 660 + 300 * t) + _s(t, 990 + 450 * t) * 0.5) * sin(minf(1, t * 2.2) * PI) * 0.3,
		"thorn": func(t): return _n(0.8) * exp(-t * 34) * 0.35 + _s(t, 820 - 900 * t) * exp(-t * 26) * 0.25,
		"roots": func(t): return _n(0.25) * (0.5 + 0.5 * _sq(t, 24)) * exp(-t * 3.5) * 1.1,
		"spring": func(t): return (_s(t, 523) + _s(t - 0.12, 659) * float(t > 0.12) + _s(t - 0.24, 784) * float(t > 0.24) + _s(t - 0.36, 1046) * float(t > 0.36)) * exp(-t * 2.4) * 0.28,
		"rot": func(t): return _s(t, 150 + 40 * sin(t * 70)) * exp(-t * 7) * 0.5 + _n(0.3) * exp(-t * 9) * 0.5,
		"cat": func(t): return _s(t, 520 + 260 * sin(minf(1, t * 3) * PI)) * sin(minf(1, t * 3) * PI) * 0.5,
		"owl": func(t): return _s(t, 392 - 20 * t) * (sin(minf(1, t * 5) * PI) + (sin(minf(1, (t - 0.28) * 2.6) * PI) if t > 0.28 else 0.0)) * 0.5,
		"bells": func(t): return (_s(t, 1480) + _s(t, 2210) * 0.6 + _s(t, 3320) * 0.3) * exp(-fmod(t, 0.16) * 18) * exp(-t * 1.8) * 0.3,
		"soul": func(t): return (_s(t, 220 + 90 * sin(t * 11)) + _s(t, 331) * 0.5) * exp(-t * 6) * 0.4 + _n(0.3) * exp(-t * 14) * 0.4,
		"chain": func(t): return (_s(t, 980) + _s(t, 1470)) * exp(-fmod(t, 0.07) * 50) * exp(-t * 4) * 0.25 + _n() * exp(-fmod(t, 0.07) * 60) * 0.2 * exp(-t * 4),
		"ward": func(t): return (_s(t, 440 + 220 * t) + _s(t, 660 + 330 * t) * 0.6) * sin(minf(1, t * 2) * PI) * 0.32,
		"blink": func(t): return _s(t, 500 + 2200 * t) * exp(-t * 9) * 0.35 + _n(0.5) * exp(-t * 18) * 0.25,
		"jump": func(t): return _n(0.3) * exp(-t * 16) * 0.5,
		"land": func(t): return _s(t, 90) * exp(-t * 26) * 0.6 + _n(0.3) * exp(-t * 28) * 0.4,
		"death": func(t): return _s(t, 260 - 260 * t) * exp(-t * 5) * 0.4 + _n(0.3) * exp(-t * 8) * 0.5,
		"ult": func(t): return (_s(t, 196) + _s(t, 294) + _s(t, 392) * 0.7 + _sq(t, 98) * 0.3) * sin(minf(1, t * 0.95) * PI) * 0.34,
		"heal": func(t): return (_s(t, 700 + 500 * t) + _s(t, 1050 + 700 * t) * 0.4) * exp(-t * 7) * 0.3,
		"tick": func(t): return _s(t, 1500) * exp(-t * 70) * 0.6,
		"kill": func(t): return (_s(t, 880) * exp(-t * 14) + (_s(t, 1320) * exp(-(t - 0.07) * 12) if t > 0.07 else 0.0)) * 0.45,
		"horn": func(t): return (_sq(t, 220) + _sq(t, 330) * 0.7 + _s(t, 440)) * sin(minf(1, t * 0.95) * PI) * 0.22,
		"altar_good": func(t): return (_s(t, 523) + (_s(t, 784) if t > 0.16 else 0.0) + (_s(t, 1046) if t > 0.32 else 0.0)) * exp(-t * 2.6) * 0.28,
		"altar_bad": func(t): return (_s(t, 392) + (_s(t, 311) if t > 0.16 else 0.0) + (_s(t, 233) if t > 0.32 else 0.0)) * exp(-t * 2.6) * 0.32,
		"win": func(t): return (_s(t, 523) + (_s(t, 659) if t > 0.18 else 0.0) + (_s(t, 784) if t > 0.36 else 0.0) + (_s(t, 1046) if t > 0.54 else 0.0)) * exp(-t * 1.5) * 0.24,
		"lose": func(t): return (_s(t, 311) + (_s(t, 261) if t > 0.25 else 0.0) + (_s(t, 196) if t > 0.5 else 0.0)) * exp(-t * 1.5) * 0.3,
		"wave": func(t): return _n(0.18) * sin(minf(1, t * 2.2) * PI) * 1.4,
		"slither": func(t): return _n(0.9) * (0.5 + 0.5 * sin(t * 50)) * sin(minf(1, t * 1.8) * PI) * 0.4,
		"sheep": func(t): return _sq(t, 340 + 28 * sin(t * 58)) * sin(minf(1, t * 1.7) * PI) * 0.3,
		"howl": func(t): return (_sq(t, 210 + 190 * sin(minf(1, t * 1.3) * PI) + 14 * sin(t * 45)) * 0.35 + _n(0.3) * 0.35) * sin(minf(1, t * 1.25) * PI),
		"cerberus": func(t): return (_sq(t, 82 + 30 * sin(minf(1, t) * PI)) * 0.3 + _n(0.25) * 0.8) * sin(minf(1, t * 0.95) * PI),
		"charge": func(t): return _n(0.25) * sin(minf(1, t * 1.8) * PI) * 0.8 + _s(t, 90 + 60 * t) * exp(-t * 4) * 0.4,
		"click": func(t): return _s(t, 900) * exp(-t * 80) * 0.4,
	}
	var long := {"howl": 0.8, "cerberus": 1.05, "slither": 0.55, "sheep": 0.58, "beat_big": 0.8, "thunder": 1.2, "quake": 1.0, "song": 1.1, "horn": 1.05, "altar_good": 1.2, "altar_bad": 1.2, "win": 2.0, "lose": 2.0, "ult": 1.05, "spring": 1.4, "bells": 0.9, "chime": 0.8, "gaze": 0.62, "roots": 0.8, "owl": 0.66}
	for k in make:
		var own: AudioStream = Art.find("sounds", k)
		lib[k] = own if own else _bake(make[k], long.get(k, 0.5))
	for f in ResourceLoader.list_directory("res://sounds"):
		var k := f.get_basename(); var own: AudioStream = Art.find("sounds", k); lib[k] = own if own else load("res://sounds/" + f)

static var _lp := 0.0
static var _ph := {}
static func _n(soft := 1.0) -> float:   # noise, softer = darker
	_lp += (randf_range(-1, 1) - _lp) * soft
	return _lp
static func _s(t: float, hz: float) -> float: return sin(TAU * hz * t)
static func _sq(t: float, hz: float) -> float: return 0.6 if fmod(absf(hz * t), 1.0) < 0.5 else -0.6

static func _bake(fn: Callable, secs: float) -> AudioStreamWAV:
	var n := int(RATE * secs); var data := PackedByteArray(); data.resize(n * 2)
	_lp = 0.0
	for i in n:
		var t := float(i) / RATE
		var v: float = fn.call(t) * minf(1.0, (secs - t) * 40.0) * minf(1.0, t * 400.0)
		data.encode_s16(i * 2, int(clampf(v, -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = RATE; w.data = data
	return w

static func at(m: Node3D, n: String, p: Vector3, db := 0.0, pitch := 1.0) -> void:
	play(m, n, p, db, pitch)

static func play(m: Node3D, n: String, p: Vector3, db := 0.0, pitch := 1.0) -> void:
	if off: return
	if n.ends_with("+"): n = n.left(-1); pitch *= 0.72; db += 3.0
	if not lib.has(n): n = kinds.get(n, "hit" if n.begins_with("hit") else "swing" if n.begins_with("swing") else "")
	if not lib.has(n): return
	var now := Time.get_ticks_msec()
	var k := n + str(Vector3i(p * 0.25))
	if now - last.get(k, 0) < 45: return   # a stack of the same sound is just noise
	last[k] = now
	var s := AudioStreamPlayer3D.new(); s.stream = lib[n]; s.volume_db = db + linear_to_db(maxf(vol, 0.001)); s.pitch_scale = pitch * randf_range(0.95, 1.05)
	s.unit_size = 22.0; s.max_distance = 90.0
	m.add_child(s); s.global_position = p; s.play(); s.finished.connect(s.queue_free)

static func ui(n: String, db := -4.0, pitch := 1.0) -> void:
	if off or not lib.has(n) or root == null: return
	var s := AudioStreamPlayer.new(); s.stream = lib[n]; s.volume_db = db + linear_to_db(maxf(vol, 0.001)); s.pitch_scale = pitch
	root.add_child(s); s.play(); s.finished.connect(s.queue_free)

## The stands. A murmur that goes round as long as `on` lives, and a voice for the great moments.
static func crowd(on: Node, n: String, db := -10.0) -> AudioStreamPlayer:
	if off or not Settings.crowd or not lib.has("crowd_" + n): return null
	var s := AudioStreamPlayer.new(); s.stream = lib["crowd_" + n]; s.volume_db = db + linear_to_db(maxf(vol, 0.001)); s.pitch_scale = randf_range(0.96, 1.05); on.add_child(s)
	if n == "bed":
		s.pitch_scale = 1.0
		if s.stream is AudioStreamOggVorbis: s.stream.loop = true
		elif s.stream is AudioStreamWAV: s.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.stream.loop_end = int(s.stream.get_length() * s.stream.mix_rate)
	else: s.finished.connect(s.queue_free)
	s.play(); return s
