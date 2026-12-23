extends Node
## Sounds and music. Any file in sounds/ can be replaced with one of the same name.

var pool: Array[AudioStreamPlayer] = []
var next := 0
var cache := {}
var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var now_playing := ""
var quiet := false
var last_time := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quiet = DisplayServer.get_name() == "headless"
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	music_a = AudioStreamPlayer.new()
	music_b = AudioStreamPlayer.new()
	add_child(music_a)
	add_child(music_b)


func stream(id: String) -> AudioStream:
	if not cache.has(id):
		var s: AudioStream = null
		for ext: String in ["ogg", "wav"]:
			var path := "res://sounds/%s.%s" % [id, ext]
			if ResourceLoader.exists(path):
				s = load(path)
				break
		cache[id] = s
	return cache[id]


func play(id: String, vol := 1.0, pitch := 1.0, spread := 0.06) -> void:
	if quiet:
		return
	var now := Time.get_ticks_msec()
	if now - int(last_time.get(id, -1000)) < 35:
		return
	last_time[id] = now
	var s := stream(id)
	if s == null:
		return
	var p := pool[next]
	next = (next + 1) % pool.size()
	p.stream = s
	p.volume_db = linear_to_db(maxf(0.0001, vol * float(G.settings.sound)))
	p.pitch_scale = pitch * randf_range(1.0 - spread, 1.0 + spread)
	p.play()


func music(id: String, fade := 1.6) -> void:
	if quiet or id == now_playing:
		return
	now_playing = id
	var old := music_a
	music_a = music_b
	music_b = old
	var tw := create_tween().set_parallel()
	tw.tween_property(old, "volume_db", -60.0, fade)
	var s := stream("music_" + id) if id != "" else null
	if s == null:
		tw.chain().tween_callback(old.stop)
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	music_a.stream = s
	music_a.volume_db = -40.0
	music_a.play()
	tw.tween_property(music_a, "volume_db", music_db(), fade)
	tw.chain().tween_callback(old.stop)


func music_db() -> float:
	return linear_to_db(maxf(0.0001, float(G.settings.music)))


func refresh_volume() -> void:
	music_a.volume_db = music_db()


## Seconds into a tune, or -1 if that tune can't be heard right now.
func music_at(id: String) -> float:
	if quiet or now_playing != id or not music_a.playing:
		return -1.0
	return music_a.get_playback_position() + AudioServer.get_time_since_last_mix()
