class_name Music
extends Node
## Background music with moods that crossfade (v0.4.178).
## Moods: title, calm, tense (a raid is near or rivals are on your floor), battle, victory, defeat.
## A file at res://art/music/<mood>.ogg (or .wav / .mp3) plays for that mood; <mood>_2, _3 ...
## are alternatives, picked at random and rotated when a track ends. With no file, a quiet
## generated lyre loop stands in, so the system can be heard before any real music exists.
## Victory and defeat play once; every other mood loops. docs/SOUND_SPEC.md has the list.
## One player lives on the scene tree's root, so the music carries over between scenes.

const MOODS := ["title", "calm", "tense", "battle", "victory", "defeat"]
const ABOUT := {
	"title": "title screen and menus",
	"calm": "building your temple, nothing threatening",
	"tense": "a raid is coming soon, or rivals are on your floor",
	"battle": "fighting on your floor or near your Throne",
	"victory": "level won (plays once, then silence)",
	"defeat": "level lost (plays once, then silence)",
}
const FADE := 2.5           # seconds to crossfade between moods
const PLACEHOLDER_DB := -9.0   # the generated stand-in is kept quiet
const ONCE := ["victory", "defeat"]
const RATE := 22050

static var current: Music = null

var mood := ""
var _a: AudioStreamPlayer   # playing
var _b: AudioStreamPlayer   # fading out
var _files := {}            # mood -> Array of streams from Hya's files
var _made := {}             # mood -> generated stand-in
var _last_pick := {}        # mood -> index, so alternatives rotate
var _hold := 0.0            # keeps a mood a little while, so it doesn't flicker


static func ensure(tree: SceneTree) -> Music:
	if is_instance_valid(current):
		return current
	var m := Music.new()
	m.name = "Music"
	tree.root.add_child.call_deferred(m)
	current = m
	return m

static func play_mood(m: String, force := false) -> void:
	if is_instance_valid(current):
		current.set_mood(m, force)

static func has_file(m: String) -> bool:
	return is_instance_valid(current) and not current._files.get(m, []).is_empty()

func _ready() -> void:
	current = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_a = AudioStreamPlayer.new()
	_b = AudioStreamPlayer.new()
	add_child(_a)
	add_child(_b)
	_a.finished.connect(_on_finished)
	for m in MOODS:
		_list(m)
	if mood != "":
		var want := mood
		mood = ""
		set_mood(want, true)

func set_mood(m: String, force := false) -> void:
	## Asks for a mood. Moving to a calmer mood waits a few seconds, so a short lull in a
	## fight doesn't drop the battle music at once.
	if m == mood:
		return
	if not is_inside_tree():
		mood = m
		return
	if not force and _hold > 0.0 and _rank(m) < _rank(mood):
		return
	mood = m
	_hold = 8.0 if m in ["battle", "tense"] else 0.0
	var s := _stream_for(m)
	# Swap players: the old one fades out, the new one fades in.
	var old := _a
	_a = _b
	_b = old
	_b.finished.disconnect(_on_finished)
	_a.finished.connect(_on_finished)
	var fade_out := create_tween()
	fade_out.tween_property(_b, "volume_db", -60.0, FADE)
	fade_out.tween_callback(_b.stop)
	if s == null:
		return
	_a.stream = s
	_a.volume_db = -60.0
	_a.play()
	var fade_in := create_tween()
	fade_in.tween_property(_a, "volume_db", _target_db(), FADE * 0.6)

func _process(delta: float) -> void:
	_hold = maxf(0.0, _hold - delta)
	# Follow the volume slider while playing (tweens finish within FADE).
	if _a.playing and get_tree() and not _is_fading():
		_a.volume_db = _target_db()

func _is_fading() -> bool:
	return _b.playing

func _target_db() -> float:
	var db := Settings.music_db()
	if is_instance_valid(Sfx.current) and Sfx.current.muted:
		return -80.0
	if mood != "" and _list(_key(mood)).is_empty():
		db += PLACEHOLDER_DB
	return db

func _rank(m: String) -> int:
	return {"battle": 3, "tense": 2}.get(m, 1)

func _on_finished() -> void:
	## A track ended: loop moods pick the next alternative; victory and defeat stay silent.
	if mood in ONCE or mood == "":
		return
	var s := _stream_for(mood)
	if s:
		_a.stream = s
		_a.play()

func _list(key: String) -> Array:
	## Tracks for a mood ("calm") or a biome's mood ("snow_calm"), loaded once.
	if not _files.has(key):
		var list := []
		var f := Sfx.load_file("res://art/music/" + key)
		if f:
			list.append(f)
		var i := 2
		while true:
			var v := Sfx.load_file("res://art/music/%s_%d" % [key, i])
			if v == null:
				break
			list.append(v)
			i += 1
		_files[key] = list
	return _files[key]

func _key(m: String) -> String:
	## A biome can have its own music (v0.4.188): art/music/<biome>_<mood>.ogg wins over <mood>.ogg.
	var bk := Biomes.current + "_" + m
	return bk if m != "title" and not _list(bk).is_empty() else m

func _stream_for(m: String) -> AudioStream:
	var key := _key(m)
	var list: Array = _list(key)
	m = key
	if not list.is_empty():
		var i := (int(_last_pick.get(m, -1)) + 1) % list.size()
		if list.size() > 2:
			i = (int(_last_pick.get(m, 0)) + 1 + randi() % (list.size() - 1)) % list.size()
		_last_pick[m] = i
		var s: AudioStream = list[i]
		_set_loop(s, false)   # rotate alternatives on 'finished' instead of looping one
		return s
	if Settings.placeholder_music:
		if not _made.has(m):
			_made[m] = _make(m)
		return _made[m]
	return null

func _set_loop(s: AudioStream, on: bool) -> void:
	if s is AudioStreamOggVorbis or s is AudioStreamMP3:
		s.loop = on
	elif s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD if on else AudioStreamWAV.LOOP_DISABLED


# ---------- the generated stand-in: a slow plucked lyre in a Dorian mode ----------

func _make(m: String) -> AudioStreamWAV:
	var root := 146.83   # D3
	var scale := [0, 2, 3, 5, 7, 9, 10, 12, 14, 15]   # D Dorian
	var step := 0.5
	var pattern := [0, 4, 2, 4, 1, 4, 2, 5]
	var bars := 4
	var bass := [0, -4, -2, -5]   # i, VI-ish, VII, v (in scale steps below root)
	match m:
		"title": step = 0.6
		"calm": step = 0.55
		"tense":
			step = 0.32
			pattern = [0, 2, 0, 3, 0, 2, 0, 1]
			bass = [0, 0, -1, -1]
		"battle":
			step = 0.2
			pattern = [0, 2, 4, 2, 0, 3, 5, 3]
			bass = [0, -2, -1, 0]
		"victory":
			step = 0.22
			pattern = [0, 2, 4, 7, 4, 7, 9, 7]
			bars = 1
		"defeat":
			step = 0.6
			pattern = [7, 5, 4, 2, 1, 0, -1, 0]
			bars = 1
	var length := step * pattern.size() * bars
	var n := int(length * RATE) + (RATE * 2 if m in ONCE else 0)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for bar in bars:
		var b0: int = bass[bar % bass.size()]
		_pluck(buf, (bar * pattern.size()) * step, _freq(root * 0.5, scale, b0), step * pattern.size(), 0.22)
		for i in pattern.size():
			var t0 := (bar * pattern.size() + i) * step
			var deg: int = pattern[i] + (b0 if m == "battle" or m == "tense" else 0)
			_pluck(buf, t0, _freq(root, scale, deg), step * 3.0, 0.16)
			if m == "battle" and i % 2 == 0:
				_drum(buf, t0, 0.3)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	if not (m in ONCE):
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = int(length * RATE)
	return w

func _freq(root: float, scale: Array, deg: int) -> float:
	var octave := floori(float(deg) / scale.size())
	var idx := deg - octave * scale.size()
	return root * pow(2.0, (scale[idx] + 12 * octave) / 12.0)

func _pluck(buf: PackedFloat32Array, t0: float, f: float, dur: float, amp: float) -> void:
	## A soft plucked string: a few harmonics with a fast attack and a long fade.
	var s0 := int(t0 * RATE)
	var count := mini(int(dur * RATE), buf.size() - s0)
	for i in count:
		var t := float(i) / RATE
		var env := minf(1.0, t / 0.004) * exp(-t * 3.2 / dur * 2.0)
		var v := sin(TAU * f * t) + 0.35 * sin(TAU * f * 2.0 * t) * exp(-t * 6.0) + 0.12 * sin(TAU * f * 3.0 * t) * exp(-t * 9.0)
		buf[s0 + i] += v * amp * env

func _drum(buf: PackedFloat32Array, t0: float, amp: float) -> void:
	var s0 := int(t0 * RATE)
	var count := mini(int(0.18 * RATE), buf.size() - s0)
	for i in count:
		var t := float(i) / RATE
		buf[s0 + i] += sin(TAU * (90.0 - 200.0 * t) * t) * amp * exp(-t * 22.0)
