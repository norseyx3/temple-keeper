class_name RivalLines
extends RefCounted
## What Poseidon says at big moments (v0.4.250). Shown in the message log in his colour,
## and over his head when he's in view. All original lines.

const LINES := {
	"raid": [
		"The tide comes for you, little sky-god.",
		"My Tidecallers are thirsty. Let them drink your temple.",
		"Count your pilgrims while you still can.",
		"Every wall crumbles, given enough waves.",
	],
	"raid_repelled": [
		"A ripple. Nothing more.",
		"The sea is patient. It always returns.",
		"Enjoy the low tide, Zeus.",
	],
	"zeus_down": [
		"Down you go, brother. Mind the depths.",
		"Thunder fades. The sea remains.",
	],
	"poseidon_down": [
		"You have only stilled the surface...",
		"I will rise again. The sea always does.",
	],
	"throne_hurt": [
		"Your seat is cracking, brother.",
		"Hear that? That is your Throne, breaking.",
	],
	"last_stand": [
		"You dare strike my Throne? Every soul to me!",
	],
}

static var _last := {}

static func say(game: Node, event: String) -> void:
	if not LINES.has(event) or game == null or Settings.rival_lines == false:
		return
	var list: Array = LINES[event]
	var i := randi() % list.size()
	if list.size() > 1 and _last.get(event, -1) == i:
		i = (i + 1) % list.size()
	_last[event] = i
	var line: String = list[i]
	var color := Color(0.45, 0.75, 1.0)
	if game.has_method("announce"):
		game.announce("Poseidon: \"%s\"" % line, color)
	# Hya's recording, if there is one: art/voice/poseidon_<event>_<n>.ogg (n counts from 1).
	var v := Sfx.load_file("res://art/voice/poseidon_%s_%d" % [event, i + 1])
	if v:
		var player := AudioStreamPlayer.new()
		player.stream = v
		player.volume_db = Settings.volume_db() - Config.SFX_VOLUME_DB
		game.add_child(player)
		player.finished.connect(player.queue_free)
		player.play()
	var p = game.get("poseidon")
	if p != null and is_instance_valid(p) and p.visible and not p.dead:
		Effects.pop(game, p.position + Vector3(0, 1.4, 0), line, color, false)
