class_name Recorder
extends Node
## Record a sound straight into the game with a microphone (v0.4.292), from the Sound Test.
## When the game runs from the project folder the file goes to art/sounds/<name>.wav, so
## it ships with the game; in an exported build it goes to user://sounds/ instead.
## Needs audio input on (project setting audio/driver/enable_input).

const BUS := "Record"
const MAX_SECONDS := 6.0

static var current: Recorder = null
var _effect: AudioEffectRecord
var _mic: AudioStreamPlayer
var recording := ""   # the sound name being recorded, or ""
var _left := 0.0

static func ensure(parent: Node) -> Recorder:
	if is_instance_valid(current):
		return current
	current = Recorder.new()
	current.name = "Recorder"
	parent.add_child(current)
	return current

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var idx := AudioServer.get_bus_index(BUS)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, BUS)
		AudioServer.set_bus_mute(idx, true)   # record it, don't play it back through the speakers
		AudioServer.add_bus_effect(idx, AudioEffectRecord.new())
	_effect = AudioServer.get_bus_effect(idx, 0) as AudioEffectRecord
	_mic = AudioStreamPlayer.new()
	_mic.stream = AudioStreamMicrophone.new()
	_mic.bus = BUS
	add_child(_mic)

var _kind := "sounds"

static func folder(kind := "sounds") -> String:
	return ("res://art/%s/" % kind) if not OS.has_feature("template") else ("user://%s/" % kind)

## kind: "sounds" (effects) or "voice" (spoken lines, v0.4.293).
func start(sound_name: String, kind := "sounds") -> bool:
	_kind = kind
	if recording != "" or _effect == null:
		return false
	if not _mic.playing:
		_mic.play()
	_effect.set_recording_active(true)
	recording = sound_name
	_left = MAX_SECONDS if kind == "sounds" else 20.0   # spoken lines can run longer
	return true

## Stops and saves. Returns the saved path, or "" if nothing was recorded.
func stop() -> String:
	if recording == "":
		return ""
	_effect.set_recording_active(false)
	var wav := _effect.get_recording()
	var n := recording
	recording = ""
	_mic.stop()
	if wav == null or wav.data.size() < 512 or _peak(wav) < 0.02:
		return ""   # nothing, or only silence: keep whatever was there
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder(_kind)))
	var path := folder(_kind) + n + ".wav"
	if wav.save_to_wav(ProjectSettings.globalize_path(path)) != OK:
		return ""
	if is_instance_valid(Sfx.current) and _kind == "sounds":
		Sfx.current.reload(n)
	return path

## Deletes a recording made with Rec (v0.4.294), so the stand-in or the older file plays again.
## Only .wav files: an .ogg or .mp3 dropped in by hand is never touched. Returns true if one was removed.
static func clear(n: String, kind := "sounds") -> bool:
	var gone := false
	for base in [folder(kind), "user://%s/" % kind]:
		var p := ProjectSettings.globalize_path(base + n + ".wav")
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
			if FileAccess.file_exists(p + ".import"):
				DirAccess.remove_absolute(p + ".import")
			gone = true
	if gone and kind == "sounds" and is_instance_valid(Sfx.current):
		Sfx.current.reload(n)
	return gone

static func _peak(wav: AudioStreamWAV) -> float:
	## Loudest sample (0..1) of 16-bit audio, checking every 16th sample.
	if wav.format != AudioStreamWAV.FORMAT_16_BITS:
		return 1.0
	var d := wav.data
	var best := 0
	for i in range(0, d.size() - 1, 32):
		best = maxi(best, absi(d.decode_s16(i)))
	return best / 32768.0

func _process(delta: float) -> void:
	if recording != "":
		_left -= delta
		if _left <= 0.0:
			stop()
