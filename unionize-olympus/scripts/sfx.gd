class_name Sfx
extends Node
## All sound. Stand-ins are made from sine waves and noise when the game starts. A file at
## sounds/<name>.ogg (.wav, .mp3) replaces the stand-in of the same name; <name>_2, <name>_3 are
## variants picked at random. docs/SOUND_GUIDE.md lists every name.
## The band: beat() is called on every half beat, so the music always matches the fight.

const RATE := 22050
const NAMES := ["click", "recruit", "promote", "place", "coin", "deny", "hit", "shot", "cast", "heal",
	"shield", "stun", "out", "revive", "thunder", "mark", "chant", "chant_miss", "verse", "victory",
	"defeat", "sign", "page", "stomp", "clap", "tick"]
const LYRE := [220.0, 261.6, 293.7, 329.6, 392.0, 440.0, 523.3, 587.3]   # A minor pentatonic-ish

## Half-beat patterns, 16 steps. A number is an index into LYRE, -1 is a rest.
const CAMP := [0, -1, 3, -1, 5, -1, 3, 2, 1, -1, 3, -1, 4, -1, 3, -1]
const WORK := [0, -1, 0, 3, -1, 3, 4, -1, 5, -1, 4, 3, -1, 2, 3, -1]
const ZEUS := [5, 5, -1, 5, 4, -1, 6, -1, 5, 5, -1, 7, 6, 5, 4, 3]
const BASS := [110.0, 110.0, 87.3, 98.0]

var muted := false
var music_on := true
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _band: Array[AudioStreamPlayer] = []
var _last := {}
var _lyre: Array = []
var _bass: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in NAMES:
		_streams[n] = _load_all(n)
	for f in LYRE:
		_lyre.append(_to_wav(_pluck(f, 0.5, 0.3)))
	for f in BASS:
		_bass.append(_to_wav(_pluck(f, 0.7, 0.4)))
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		(_pool if i < 6 else _band).append(p)

func play(n: String, volume_db := 0.0, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if muted or now - float(_last.get(n, -10.0)) < 0.07:
		return
	_last[n] = now
	var list: Array = _streams[n]
	_start(_pool, list[randi() % list.size()], volume_db, pitch * randf_range(0.96, 1.04))

func _start(from: Array[AudioStreamPlayer], s: AudioStream, volume_db: float, pitch := 1.0) -> void:
	for p in from:
		if not p.playing:
			p.stream = s
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			return

func beat(half: int, mood: String, verse := 0) -> void:
	## half counts half beats from the start. mood: camp, work or zeus.
	if muted or not music_on:
		return
	var i := half % 16
	var bar := (half / 8) % 4
	var tune: Array = {"camp": CAMP, "work": WORK, "zeus": ZEUS}[mood]
	var quiet := -14.0 if mood == "camp" else -10.0
	if tune[i] >= 0:
		_start(_band, _lyre[tune[i]], quiet, 1.0 if (half / 16) % 4 != 3 else 1.122)
	if i % 4 == 0:
		_start(_band, _bass[bar], quiet + 2.0)
	if mood == "camp":
		return
	# stomp, clap: the work song. Zeus's band adds more every verse.
	if i % 4 == 0:
		_start(_band, _streams.stomp[0], -5.0)
	elif i % 4 == 2:
		_start(_band, _streams.clap[0], -9.0)
	if verse > 0 and i % 2 == 1:
		_start(_band, _streams.tick[0], -14.0)
	if verse > 1 and i % 8 == 7:
		_start(_band, _streams.stomp[0], -7.0, 1.3)

func _load_all(n: String) -> Array:
	var out := []
	for i in range(1, 9):
		var base := "res://sounds/" + n + ("" if i == 1 else "_%d" % i)
		for ext in ["ogg", "wav", "mp3"]:
			if ResourceLoader.exists("%s.%s" % [base, ext]):
				out.append(load("%s.%s" % [base, ext]))
				break
	if out.is_empty():
		out.append(_to_wav(_make(n)))
	return out

func _make(n: String) -> PackedFloat32Array:
	match n:
		"click": return _tone(900.0, 0.04, 0.2)
		"recruit": return _arp([392.0, 523.0], 0.07, 0.3)
		"promote": return _arp([523.0, 659.0, 784.0, 1046.0], 0.08, 0.35)
		"place": return _mix(_noise(0.06, 0.3, 1200.0), _tone(240.0, 0.08, 0.3))
		"coin": return _mix(_tone(1320.0, 0.2, 0.25), _delay(_tone(1760.0, 0.2, 0.2), 0.05))
		"deny": return _arp([220.0, 185.0], 0.08, 0.3, true)
		"hit": return _mix(_noise(0.06, 0.4, 2200.0), _tone(170.0, 0.07, 0.35))
		"shot": return _sweep(900.0, 500.0, 0.1, 0.18)
		"cast": return _sweep(400.0, 1000.0, 0.25, 0.25)
		"heal": return _sweep(500.0, 800.0, 0.3, 0.18)
		"shield": return _mix(_tone(440.0, 0.2, 0.2), _tone(660.0, 0.2, 0.15))
		"stun": return _arp([880.0, 740.0, 880.0], 0.05, 0.2)
		"out": return _sweep(360.0, 120.0, 0.4, 0.35)
		"revive": return _arp([330.0, 440.0, 660.0], 0.07, 0.3)
		"thunder": return _mix(_noise(0.8, 0.8, 1500.0, 3.0), _sweep(90.0, 35.0, 0.8, 0.7))
		"mark": return _tone(1100.0, 0.08, 0.2)
		"chant": return _mix(_square(220.0, 0.16, 0.16), _square(330.0, 0.16, 0.1))
		"chant_miss": return _tone(150.0, 0.1, 0.2)
		"verse": return _mix(_square(147.0, 0.9, 0.3), _delay(_square(220.0, 0.6, 0.2), 0.3))
		"victory": return _arp([523.0, 659.0, 784.0, 1046.0, 1318.0], 0.16, 0.4)
		"defeat": return _arp([392.0, 311.0, 261.0, 196.0], 0.26, 0.4)
		"sign": return _noise(0.35, 0.25, 5000.0)
		"page": return _noise(0.14, 0.2, 3500.0)
		"stomp": return _mix(_sweep(120.0, 50.0, 0.2, 0.9), _noise(0.05, 0.3, 700.0))
		"clap": return _mix(_noise(0.09, 0.5, 3800.0), _delay(_noise(0.07, 0.3, 3000.0), 0.015))
		"tick": return _noise(0.03, 0.3, 7000.0)
	return _tone(440.0, 0.1, 0.2)

func _pluck(freq: float, length: float, amp: float) -> PackedFloat32Array:
	## A plucked string: bright at first, then only the low partials ring on.
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	for i in out.size():
		var s := float(i) / RATE
		var v := 0.0
		for k in range(1, 6):
			v += sin(TAU * freq * k * s) / k * exp(-s * (4.0 + 5.0 * k))
		out[i] = v * amp * minf(1.0, s / 0.003) * minf(1.0, (length - s) / 0.05)
	return out

func _env(t: float, length: float) -> float:
	## Fast attack, smooth decay.
	var attack := minf(1.0, t / 0.005)
	return attack * pow(1.0 - t / length, 2.0)

func _tone(freq: float, length: float, amp: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	for i in out.size():
		var t := float(i) / RATE
		out[i] = sin(TAU * freq * t) * amp * _env(t, length)
	return out

func _square(freq: float, length: float, amp: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	for i in out.size():
		var t := float(i) / RATE
		var v := sin(TAU * freq * t) + sin(TAU * freq * 3.0 * t) / 3.0 + sin(TAU * freq * 5.0 * t) / 5.0
		out[i] = v * amp * 0.6 * minf(1.0, (length - t) / 0.03) * minf(1.0, t / 0.01)
	return out

func _sweep(f0: float, f1: float, length: float, amp: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		phase += TAU * lerpf(f0, f1, t / length) / RATE
		out[i] = sin(phase) * amp * _env(t, length)
	return out

func _noise(length: float, amp: float, cutoff: float, crackle := 0.0) -> PackedFloat32Array:
	## Low-passed noise; crackle > 0 adds random loud spikes (for lightning).
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(length + cutoff)
	var a := clampf(TAU * cutoff / RATE, 0.0, 1.0)
	var y := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var x := rng.randf_range(-1.0, 1.0)
		if crackle > 0.0 and rng.randf() < 0.002:
			x *= crackle * 4.0
		y += a * (x - y)
		out[i] = y * amp * _env(t, length) * (1.0 / sqrt(maxf(a, 0.05)))
	return out

func _arp(freqs: Array, step: float, amp: float, square := false) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in freqs.size():
		var note := _square(freqs[i], step, amp) if square else _tone(freqs[i], step * 2.0, amp)
		out = _mix(out, _delay(note, step * i))
	return out

func _delay(s: PackedFloat32Array, seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	out.append_array(s)
	return out

func _mix(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate()
	if b.size() > out.size():
		out.resize(b.size())
	for i in b.size():
		out[i] += b[i]
	return out

func _to_wav(s: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(s.size() * 2)
	for i in s.size():
		data.encode_s16(i * 2, int(clampf(s[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
