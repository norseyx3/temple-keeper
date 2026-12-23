class_name Music
extends Node
## One track at a time, fading into the next. Files: art/music/<name>.ogg. Replace any of them with your own.
static var one: Music
var now: AudioStreamPlayer
var playing := ""

static func play(n: String) -> void:
	if one == null or one.playing == n or Sfx.off: return
	one.playing = n
	if one.now:
		var old := one.now; var tw := one.create_tween(); tw.tween_property(old, "volume_db", -50.0, 1.2); tw.tween_callback(old.queue_free); one.now = null
	var path := "res://art/music/%s.ogg" % n
	if n == "" or not ResourceLoader.exists(path): return
	var s: AudioStreamOggVorbis = load(path); s.loop = true
	var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -40.0; one.add_child(p); p.play(); one.now = p
	one.create_tween().tween_property(p, "volume_db", loud(), 0.8 if n == "overtime" else 2.0)

static func loud() -> float: return linear_to_db(maxf(Settings.volume * Settings.music * Settings.music, 0.0005))
static func level() -> void:
	if one and one.now: one.now.volume_db = loud()
