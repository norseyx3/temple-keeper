class_name Sfx
extends Node
## Placeholder sounds made from tones and noise at start-up, and a lyre that improvises.
## A file at res://sounds/<name>.wav, .ogg or .mp3 replaces the sound of that name;
## res://sounds/music_<season>.ogg (or music_under) replaces the lyre.

const RATE := 22050
## name: [start Hz, end Hz, seconds, noise share 0..1, loudness, second note ratio or 0]
const RECIPES := {
	"till": [120, 60, .16, .8, .5, 0], "water": [900, 500, .28, .9, .25, 0], "plant": [300, 200, .09, .5, .35, 0],
	"cut": [1400, 600, .1, .9, .3, 0], "chop": [220, 90, .14, .55, .6, 0], "pick": [900, 700, .1, .4, .4, 1.5],
	"fall": [140, 40, .5, .7, .6, 0], "pop": [420, 840, .1, .05, .4, 0], "coin": [1300, 1300, .25, 0, .3, 1.5],
	"splash": [500, 200, .4, .95, .35, 0], "no": [180, 140, .16, .1, .3, 0], "eat": [260, 180, .16, .7, .35, 0],
	"bless": [523, 523, 1.2, 0, .35, 1.5], "anger": [90, 60, .9, .4, .6, 1.06], "gate": [70, 110, 1.3, .35, .5, 1.5],
	"thunder": [60, 35, 1.8, .85, .8, 0], "horn": [196, 220, .9, .06, .4, 1.5], "scream": [900, 1500, .7, .25, .4, 1.07],
	"task": [659, 659, .7, 0, .35, 1.334], "click": [700, 700, .04, .1, .25, 0], "rooster": [500, 900, .5, .05, .25, 1.01],
}
static var current: Sfx
static var volume := 1.0
static var music := 1.0
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _lyre: Array[AudioStreamPlayer] = []
var _notes: Array[AudioStream] = []
var _wait := 2.0
var _step := 4
var mode := "farm"
var _track := AudioStreamPlayer.new()
var _track_name := ""

static func play(n: String, db := 0.0) -> void:
	if is_instance_valid(current): current._play(n, db)

func _ready() -> void:
	current = self
	process_mode = PROCESS_MODE_ALWAYS
	add_child(_track)
	for n in RECIPES:
		var f := _file(n)
		_streams[n] = f if f else _make(RECIPES[n])
	for i in 8:
		var p := AudioStreamPlayer.new(); add_child(p); _pool.append(p)
	for i in 6:
		var p := AudioStreamPlayer.new(); add_child(p); _lyre.append(p)
	for semi in [-12, -9, -7, -5, -2, 0, 3, 5, 7, 10, 12, 15]: _notes.append(_pluck(293.66 * pow(2, semi / 12.0)))

func _file(n: String) -> AudioStream:
	for ext in ["ogg", "wav", "mp3"]:
		var p := "res://sounds/%s.%s" % [n, ext]
		if ResourceLoader.exists(p): return load(p)
	return null

func _play(n: String, db: float) -> void:
	if volume <= 0 or not _streams.has(n): return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[n]
			p.volume_db = db + linear_to_db(volume)
			p.pitch_scale = randf_range(.94, 1.06)
			p.play()
			return

func _process(delta: float) -> void:
	_play_track()
	if _track.playing or music <= 0: return
	_wait -= delta
	if _wait > 0: return
	# a wandering melody in D minor pentatonic: small steps, rests, now and then a low string under it
	_step = clampi(_step + [-2, -1, -1, 1, 1, 2, 3, -3][randi() % 8], 2, _notes.size() - 1)
	_string(_step, -13)
	if randf() < .3: _string(randi() % 3, -16)
	_wait = [.32, .32, .64, .64, .96, 1.9, 3.2][randi() % 7] * (1.6 if mode == "under" else 1.0)

func _string(i: int, db: float) -> void:
	for p in _lyre:
		if not p.playing:
			p.stream = _notes[i]
			p.pitch_scale = .75 if mode == "under" else 1.0
			p.volume_db = db + linear_to_db(music)
			p.play()
			return

func _play_track() -> void:
	if _track_name != mode:
		_track_name = mode
		_track.stream = _file("music_" + mode)
		if _track.stream: _track.play()
		else: _track.stop()
	if _track.stream:
		_track.volume_db = linear_to_db(maxf(music, .0001))
		if not _track.playing: _track.play()

func _make(r: Array) -> AudioStreamWAV:
	var n := int(RATE * r[2])
	var data := PackedByteArray(); data.resize(n * 2)
	var ph := 0.0; var ph2 := 0.0; var low := 0.0
	var rng := RandomNumberGenerator.new(); rng.seed = int(r[0]) * 7
	for i in n:
		var t := float(i) / n
		var f: float = lerpf(r[0], r[1], t)
		ph += TAU * f / RATE; ph2 += TAU * f * r[5] / RATE
		low = lerpf(low, rng.randf_range(-1, 1), clampf(f / 1500.0, .08, .8))
		var s := sin(ph) + .3 * sin(ph * 2) + (.7 * sin(ph2) if r[5] else 0.0)
		var env := minf(1, t * 40) * pow(1 - t, 2)
		data.encode_s16(i * 2, int(clampf(lerpf(s * .5, low * 1.6, r[3]) * env * r[4], -1, 1) * 32000))
	return _wav(data)

func _pluck(f: float) -> AudioStreamWAV:
	## Karplus-Strong: a burst of noise going round a short loop, like a string.
	var n := int(RATE * 1.8); var size := int(RATE / f)
	var ring := PackedFloat32Array(); ring.resize(size)
	var rng := RandomNumberGenerator.new(); rng.seed = int(f)
	for i in size: ring[i] = rng.randf_range(-1, 1)
	var data := PackedByteArray(); data.resize(n * 2)
	for i in n:
		var a := i % size
		ring[a] = (ring[a] + ring[(a + 1) % size]) * .498
		data.encode_s16(i * 2, int(ring[a] * 20000 * minf(1, (n - i) / 2000.0)))
	return _wav(data)

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
