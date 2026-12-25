class_name Sfx
extends Node
## Placeholder sound effects, made from sine waves and noise when the game starts
## (no audio files needed). A file at res://art/sounds/<name>.wav, .ogg or .mp3 replaces
## the generated sound of the same name. <name>_2, <name>_3 ... are variants: one is picked
## at random each time, so repeated sounds (dig, hit) don't sound copy-pasted (v0.4.178).
## Files that Godot hasn't imported yet are read straight from disk, so a new sound works
## without opening the editor. docs/SOUND_SPEC.md lists every sound.
## play(name, at) plays it in the world (quieter far from the camera);
## play_ui(name) plays it flat, for alerts.

const RATE := 22050
const NAMES := ["dig", "rock_break", "gold", "claim", "hit", "lightning", "thunderclap", "summon",
	"favor", "chime", "alarm", "death", "pickup", "drop", "victory", "defeat", "lock",
	"song", "roar", "fire", "forge", "click", "build", "sell", "convert", "level_up", "spawn",
	"trap", "heal", "petrify", "raid_horn", "drip", "step", "chant", "rustle", "drill", "thwack"]
## What each sound is for: shown in the Sound Test screen and docs/SOUND_SPEC.md.
const ABOUT := {
	"dig": "pickaxe on rock, one swing", "rock_break": "a dug block falls apart",
	"gold": "gold or offerings picked up", "claim": "a floor tile turns yours",
	"hit": "a melee blow lands", "lightning": "Zeus's lightning bolt power",
	"thunderclap": "big thunder (Smite, Lightning Leap)", "summon": "Summon Acolyte",
	"favor": "favor gained or a blessing cast", "chime": "good news: new follower, level up",
	"alarm": "bad news: raid, Throne attacked", "death": "a unit dies",
	"pickup": "the hand picks a unit up", "drop": "the hand drops a unit",
	"victory": "level won (short jingle)", "defeat": "level lost (short jingle)",
	"lock": "a prisoner locked up", "song": "a Siren sings", "roar": "the Tidewyrm roars",
	"fire": "Greek Fire bursts", "forge": "hammer on anvil in the Forge",
	"click": "UI button press", "build": "a room tile placed", "sell": "a room tile sold",
	"convert": "a captive converted to your side", "level_up": "a unit gains a level",
	"spawn": "a follower rises from the Pilgrim Gate",
	"trap": "a trap goes off", "heal": "a unit healed (olive, Oracle)",
	"petrify": "a Gorgon turns someone to stone", "raid_horn": "a raid begins (horn)",
	"drip": "a water drop somewhere in the cave (quiet, every few seconds)",
	"step": "a footstep on stone (very quiet, only units near the camera)",
	"chant": "an Oracle murmuring at the Shrine (quiet, near the camera)",
	"rustle": "leaves and a snip as someone tends the Grove (quiet, near the camera)",
	"drill": "wooden practice blows in the Barracks (quiet, near the camera)",
	"thwack": "an arrow hitting a Range target (quiet, near the camera)",
}

static var current: Sfx = null   # the game's sound player, for units to call

var muted := false
var _streams := {}     # name -> Array of streams (variants)
var custom := {}       # name -> how many of its variants came from Hya's files
var _pool3d: Array[AudioStreamPlayer3D] = []
var _pool2d: Array[AudioStreamPlayer] = []
var _last := {}   # name -> time it last played, so crowds don't stack the same sound


## Unit sounds (v0.4.185): art/sounds/<unit>_<event>.ogg, e.g. hoplite_attack, tide_raider_die,
## acolyte_hurt. Unit names are the model names (docs/ART_SPEC.md). Without a file the
## general sound plays (or nothing, for hurt).
const UNIT_EVENTS := ["attack", "hurt", "die"]

static func unit(u: Node, event: String, fallback: String, volume_db := 0.0) -> void:
	if not is_instance_valid(current) or not is_instance_valid(u):
		return
	var n := str(u.call("model_name")) + "_" + event if u.has_method("model_name") else ""
	if n != "_" + event and current._has_unit_sound(n):
		current.play(n, u.position, volume_db)
	elif fallback != "":
		current.play(fallback, u.position, volume_db)

func _has_unit_sound(n: String) -> bool:
	if not _streams.has(n):
		var list := []
		var f := load_file("res://art/sounds/" + n)
		if f:
			list.append(f)
			var i := 2
			while true:
				var v := load_file("res://art/sounds/%s_%d" % [n, i])
				if v == null:
					break
				list.append(v)
				i += 1
		_streams[n] = list
		custom[n] = list.size()
	return not (_streams[n] as Array).is_empty()

static func at(n: String, pos: Vector3, volume_db := 0.0) -> void:
	if is_instance_valid(current):
		current.play(n, pos, volume_db)

static func ui(n: String, volume_db := 0.0) -> void:
	if is_instance_valid(current):
		current.play_ui(n, volume_db)

func _ready() -> void:
	current = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in NAMES:
		_streams[n] = _load_all(n)
	_make_cave_bus()
	for i in 10:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 18.0
		p.max_distance = 90.0
		p.bus = CAVE_BUS   # sounds in the world echo a little, like a cave (v0.4.363)
		add_child(p)
		_pool3d.append(p)
	for i in 4:
		var p2 := AudioStreamPlayer.new()
		add_child(p2)
		_pool2d.append(p2)

const CAVE_BUS := "Cave"
var _ambience: AudioStreamPlayer

## A bus with a soft reverb for every sound in the world (v0.4.363). UI sounds stay dry.
func _make_cave_bus() -> void:
	if AudioServer.get_bus_index(CAVE_BUS) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, CAVE_BUS)
	AudioServer.set_bus_send(i, "Master")
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.65
	rv.damping = 0.6
	rv.wet = 0.22
	rv.dry = 0.95
	rv.predelay_msec = 40.0
	AudioServer.add_bus_effect(i, rv)

## The low hum of the earth around the temple: a quiet looping rumble under everything
## (v0.4.363), unless Hya has an art/sounds/ambient file.
func start_ambience(on: bool) -> void:
	if _ambience == null:
		_ambience = AudioStreamPlayer.new()
		_ambience.bus = CAVE_BUS
		var w := _to_wav(_rumble(8.0))
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = w.data.size() / 2
		_ambience.stream = w
		add_child(_ambience)
	# Hya's own ambient.ogg (or ambient_<biome>.ogg) plays from main instead, so stay quiet then.
	if on and (Sfx.load_file("res://art/sounds/ambient_" + Biomes.current) or Sfx.load_file("res://art/sounds/ambient")):
		on = false
	if on and not _ambience.playing:
		_ambience.volume_db = Settings.volume_db() - 24.0
		_ambience.play()
	elif not on:
		_ambience.stop()

## Steady low noise that loops without a seam (the end fades into the start).
func _rumble(length: float) -> PackedFloat32Array:
	var n := int(length * RATE)
	var fade := int(0.5 * RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var raw := PackedFloat32Array()
	raw.resize(n + fade)
	var lo := 0.0
	var mid := 0.0
	for i in raw.size():
		var x := rng.randf_range(-1.0, 1.0)
		lo += 0.012 * (x - lo)
		mid += 0.08 * (x - mid)
		raw[i] = lo * 3.2 + mid * 0.25
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		out[i] = raw[i]
		if i < fade:
			var k := float(i) / fade
			out[i] = raw[i] * k + raw[n + i] * (1.0 - k)
	return out

## Footsteps (v0.4.369): only for units close to the middle of the view, and at most a
## few a second in all, so a crowd patters quietly instead of drumming.
static var _steps_at := 0
static func step(pos: Vector3) -> void:
	if current == null or Engine.time_scale > 1.5:
		return
	var cam := current.get_viewport().get_camera_3d()
	if cam == null:
		return
	var rig_focus := cam.global_position + (-cam.global_transform.basis.z) * 9.0
	if Vector2(pos.x - rig_focus.x, pos.z - rig_focus.z).length() > 6.0:
		return
	var now := Time.get_ticks_msec()
	if now - _steps_at < 160:
		return
	_steps_at = now
	current.play("step", pos, -20.0 + randf_range(-2.0, 1.0))

## Room work sounds (v0.4.377): only near the middle of the view, so a busy temple hums
## around the camera instead of every room clattering at once.
static func near(n: String, pos: Vector3, volume_db: float, radius := 7.0) -> void:
	if current == null or Engine.time_scale > 1.5:
		return
	var cam := current.get_viewport().get_camera_3d()
	if cam == null:
		return
	var focus := cam.global_position + (-cam.global_transform.basis.z) * 9.0
	if Vector2(pos.x - focus.x, pos.z - focus.z).length() > radius:
		return
	current.play(n, pos, volume_db + randf_range(-2.0, 1.0))

func play(n: String, at: Vector3, volume_db := 0.0) -> void:
	if not _ready_to_play(n):
		return
	for p in _pool3d:
		if not p.playing:
			p.stream = _pick(n)
			p.position = at
			p.volume_db = volume_db + Settings.volume_db()
			p.pitch_scale = randf_range(0.93, 1.07)
			p.play()
			return

func play_ui(n: String, volume_db := 0.0) -> void:
	if not _ready_to_play(n):
		return
	for p in _pool2d:
		if not p.playing:
			p.stream = _pick(n)
			p.volume_db = volume_db + Settings.volume_db()
			p.play()
			return

func toggle_mute() -> bool:
	muted = not muted
	return muted

func _ready_to_play(n: String) -> bool:
	if muted or not _streams.has(n) or (_streams[n] as Array).is_empty():
		return false
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last.get(n, -10.0)) < 0.09:
		return false
	_last[n] = now
	return true


# ---------- sound making ----------

func _pick(n: String) -> AudioStream:
	var list: Array = _streams[n]
	return list[randi() % list.size()]

func _load_all(n: String) -> Array:
	## <name> then <name>_2, _3 ... until one is missing. None found: the generated sound.
	var out := []
	var f := load_file("user://sounds/" + n)   # recorded in an exported build (v0.4.292)
	if f == null:
		f = load_file("res://art/sounds/" + n)
	if f:
		out.append(f)
	var i := 2
	while true:
		var v := load_file("res://art/sounds/%s_%d" % [n, i])
		if v == null:
			break
		out.append(v)
		i += 1
	custom[n] = out.size()
	if out.is_empty():
		out.append(_make(n))
	return out

## Picks up a newly recorded or added file for one sound without restarting (v0.4.292).
func reload(n: String) -> void:
	_streams[n] = _load_all(n)

static func load_file(base: String) -> AudioStream:
	## base is a path without extension. Imported files load normally; a file Godot hasn't
	## imported yet (dropped in while the game wasn't opened in the editor) is read raw.
	for ext in ["ogg", "wav", "mp3"]:
		var path := "%s.%s" % [base, ext]
		if ResourceLoader.exists(path):
			var r = load(path)
			if r is AudioStream:
				return r
		if FileAccess.file_exists(path):
			var raw: AudioStream = null
			match ext:
				"ogg": raw = AudioStreamOggVorbis.load_from_file(path)
				"wav": raw = AudioStreamWAV.load_from_file(path)
				"mp3": raw = AudioStreamMP3.load_from_file(path)
			if raw:
				return raw
	return null

func _make(n: String) -> AudioStreamWAV:
	var s := PackedFloat32Array()
	match n:
		"dig":         s = _noise(0.09, 0.35, 900.0)
		"rock_break":  s = _mix(_noise(0.35, 0.6, 500.0), _sweep(140.0, 60.0, 0.3, 0.5))
		"gold":        s = _mix(_tone(1320.0, 0.25, 0.35), _delay(_tone(1980.0, 0.22, 0.3), 0.06))
		"claim":       s = _tone(660.0, 0.16, 0.25)
		"hit":         s = _mix(_noise(0.07, 0.45, 2500.0), _tone(190.0, 0.08, 0.4))
		"lightning":   s = _mix(_noise(0.7, 0.9, 6000.0, 3.0), _sweep(90.0, 40.0, 0.7, 0.6))
		"thunderclap": s = _mix(_noise(1.0, 0.8, 300.0, 2.0), _sweep(70.0, 30.0, 1.0, 0.8))
		"summon":      s = _sweep(300.0, 900.0, 0.45, 0.35)
		"favor":       s = _mix(_sweep(500.0, 1000.0, 0.4, 0.25), _sweep(750.0, 1500.0, 0.4, 0.15))
		"chime":       s = _arp([523.0, 659.0, 784.0, 1046.0], 0.1, 0.35)
		"alarm":       s = _arp([440.0, 330.0, 440.0, 330.0], 0.2, 0.35, true)
		"death":       s = _sweep(420.0, 140.0, 0.45, 0.4)
		"pickup":      s = _sweep(400.0, 700.0, 0.08, 0.25)
		"drop":        s = _sweep(500.0, 250.0, 0.1, 0.3)
		"victory":     s = _arp([523.0, 659.0, 784.0, 1046.0, 1318.0], 0.18, 0.4)
		"defeat":      s = _arp([392.0, 311.0, 261.0, 196.0], 0.3, 0.4)
		"lock":        s = _mix(_noise(0.05, 0.5, 3000.0), _delay(_tone(240.0, 0.15, 0.4), 0.04))
		"song":        s = _mix(_arp([880.0, 1046.0, 988.0, 784.0], 0.16, 0.18), _delay(_arp([660.0, 784.0, 740.0, 587.0], 0.16, 0.12), 0.03))   # Siren
		"roar":        s = _mix(_noise(1.2, 0.7, 200.0, 1.5), _sweep(110.0, 45.0, 1.2, 0.7))   # Tidewyrm
		"fire":        s = _noise(0.8, 0.5, 1200.0, 1.2)   # Greek Fire bursting
		"forge":       s = _mix(_tone(1500.0, 0.18, 0.25), _noise(0.05, 0.4, 4000.0))   # hammer on anvil
		"click":       s = _tone(1200.0, 0.04, 0.2)
		"build":       s = _mix(_noise(0.08, 0.4, 1500.0), _tone(330.0, 0.12, 0.3))
		"sell":        s = _mix(_sweep(600.0, 300.0, 0.15, 0.25), _delay(_tone(1320.0, 0.15, 0.2), 0.05))
		"convert":     s = _arp([392.0, 523.0, 659.0], 0.12, 0.3)
		"level_up":    s = _arp([659.0, 784.0, 988.0], 0.08, 0.3)
		"spawn":       s = _mix(_sweep(200.0, 700.0, 0.6, 0.25), _noise(0.6, 0.15, 800.0, 1.0))
		"trap":        s = _mix(_noise(0.1, 0.6, 3500.0), _sweep(800.0, 200.0, 0.12, 0.35))
		"heal":        s = _sweep(500.0, 800.0, 0.3, 0.2)
		"petrify":     s = _mix(_noise(0.5, 0.5, 400.0, 1.5), _sweep(300.0, 80.0, 0.5, 0.3))
		"raid_horn":   s = _mix(_square(147.0, 0.9, 0.3), _delay(_square(220.0, 0.6, 0.2), 0.3))
		"drip":        s = _mix(_sweep(1900.0, 900.0, 0.06, 0.3), _delay(_sweep(1900.0, 900.0, 0.05, 0.1), 0.18))   # cave water drop (v0.4.264)
		"chant":       s = _mix(_tone(196.0, 0.9, 0.18), _delay(_tone(233.0, 0.7, 0.12), 0.25))   # murmured prayer (v0.4.377)
		"rustle":      s = _mix(_noise(0.35, 0.25, 2500.0, 0.6), _delay(_noise(0.04, 0.3, 5000.0), 0.3))   # leaves, then a snip
		"drill":       s = _mix(_noise(0.06, 0.45, 900.0), _tone(180.0, 0.08, 0.3))   # wood on wood
		"thwack":      s = _mix(_noise(0.04, 0.5, 2000.0), _tone(120.0, 0.12, 0.35))   # arrow into straw
		"step":        s = _mix(_noise(0.07, 0.35, 260.0), _tone(90.0, 0.06, 0.18))   # soft footfall on stone (v0.4.369)
	return _to_wav(s)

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
