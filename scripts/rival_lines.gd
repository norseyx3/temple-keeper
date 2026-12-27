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

## Zeus answers back (v0.4.255): art/voice/zeus_<event>_<n>.ogg for recordings.
const ZEUS := {
	"return": [
		"Olympus does not stay fallen.",
		"Did you miss me, brother?",
	],
	"level": [
		"The storm grows.",
		"Feel that? The sky is listening.",
	],
	"poseidon_down": [
		"Back to the shallows with you.",
		"Even the sea bows to thunder.",
	],
	"win": [
		"Let the heavens ring. This temple stands.",
	],
	"fodder": [   # now and then when a follower dies (v0.4.311)
		"Plenty more where that came from.",
		"Was that one important? No? Good.",
		"Mortals. So brief. So replaceable.",
	],
	"sacrifice": [
		"Your service is noted. Briefly.",
		"Thank you for your contribution.",
		"Up you go.",
	],
}

static var _last := {}
static var _spoke_at := {}   # who -> game time of their last line (v0.4.327)
const GAP := 30.0   # each god taunts at most every 30 s, so fights don't fill up with chatter
const ALWAYS := ["last_stand", "poseidon_down", "victory", "defeat"]

static func say(game: Node, event: String) -> void:
	_speak(game, "poseidon", LINES, event, Color(0.45, 0.75, 1.0))

static func zeus_says(game: Node, event: String) -> void:
	_speak(game, "zeus", ZEUS, event, Color(1.0, 0.9, 0.55))

static func _speak(game: Node, who: String, table: Dictionary, event: String, color: Color) -> void:
	if not table.has(event) or game == null or Settings.rival_lines == false:
		return
	var now: float = float(game.stats.get("time", 0.0)) if "stats" in game else 0.0
	var last: float = float(_spoke_at.get(who, -1000.0))
	if not event in ALWAYS and now - last < GAP and now >= last:
		return
	_spoke_at[who] = now
	var list: Array = table[event]
	var i := randi() % list.size()
	var key := who + "_" + event
	if list.size() > 1 and _last.get(key, -1) == i:
		i = (i + 1) % list.size()
	_last[key] = i
	var line: String = list[i]
	if game.has_method("announce"):
		game.announce("%s: \"%s\"" % [who.capitalize(), line], color)
	# Hya's recording, if there is one: art/voice/<who>_<event>_<n>.ogg (n counts from 1).
	var v := Sfx.load_file("user://voice/%s_%s_%d" % [who, event, i + 1])
	if v == null:
		v = Sfx.load_file("res://art/voice/%s_%s_%d" % [who, event, i + 1])
	if v:
		var player := AudioStreamPlayer.new()
		player.stream = v
		player.volume_db = Settings.volume_db() - Config.SFX_VOLUME_DB
		game.add_child(player)
		player.finished.connect(player.queue_free)
		player.play()
	var p = game.get(who)
	if p != null and is_instance_valid(p) and p.visible and not p.dead:
		Effects.pop(game, p.position + Vector3(0, 1.4, 0), line, color, false)
