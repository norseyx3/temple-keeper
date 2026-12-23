extends Node
## Music and sounds. Any file in res://audio/ named after a place (gate.ogg) or a sound
## (click.ogg) is used; anything missing is simply silent.

var music := AudioStreamPlayer.new()
var fx := AudioStreamPlayer.new()
var now := ""


func _ready() -> void:
	add_child(music)
	add_child(fx)
	refresh()


func refresh() -> void:
	music.volume_db = linear_to_db(maxf(.0001, Game.settings.music))
	fx.volume_db = linear_to_db(maxf(.0001, Game.settings.sounds))


func find(n: String) -> AudioStream:
	for ext in ["ogg", "wav", "mp3"]:
		var path := "res://audio/%s.%s" % [n, ext]
		if ResourceLoader.exists(path):
			return load(path)
	return null


func tune(n: String) -> void:
	var stream := find(n)
	if stream == null:
		stream = find("temple")
		n = "temple"
	if n == now:
		return
	now = n
	music.stop()
	if stream:
		if "loop" in stream:
			stream.loop = true
		music.stream = stream
		music.play()


func play(n: String) -> void:
	var stream := find(n)
	if stream:
		fx.stream = stream
		fx.play()
