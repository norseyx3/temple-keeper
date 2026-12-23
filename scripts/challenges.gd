class_name Challenges
extends RefCounted
## One-off challenges on the first temple with a twist (v0.4.266). Hya asked for one-off
## challenge maps alongside the campaign; these change the rules rather than the map.
## Pick one on the title screen; your best result for each is kept.

const LIST := {
	"siege": {"name": "Hold the Line", "text": "Raids come every 75 seconds from the start. Keep your Throne standing for 12 minutes to win.",
		"raid_first": 90.0, "raid_every": 75.0, "survive": 720.0},
	"pauper": {"name": "Empty Coffers", "text": "Start with no gold and only 200 Faith. Win as usual.",
		"offerings": 0, "faith": 200.0},
	"blitz": {"name": "Thunder Run", "text": "Slay Poseidon and break his Throne within 15 minutes, or lose.",
		"time_limit": 900.0},
	"glass": {"name": "Glass Throne", "text": "Your Throne has only 400 health. Win as usual.",
		"throne_hp": 400.0},
	"tide": {"name": "Rising Tide", "text": "Every Tidecaller is 50% tougher and hits 50% harder. Win as usual.",
		"enemy": 1.5},
}

const PATH := "user://challenges.json"

static var current := ""   # set by the title screen; "" in the campaign

## "day" is Today's temple: no rule changes, but a win records under the day's seed.
static func record_key(game) -> String:
	if current == "day":
		return "day_%d" % int(game.map_seed)
	return current

static func rule(key: String, fallback = null):
	if current == "" or not LIST.has(current):
		return fallback
	return LIST[current].get(key, fallback)

static func records() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return d if d is Dictionary else {}

static func record_win(id: String, seconds: float) -> void:
	var d := records()
	var best: float = float(d.get(id, 0.0))
	if best <= 0.0 or seconds < best:
		d[id] = seconds
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

## Called every frame from main.gd: a survival win or a time-limit loss.
static func tick(game) -> void:
	if current == "" or game.result != "":
		return
	var t: float = game.stats["time"]
	var survive = rule("survive")
	if survive != null and t >= float(survive) and game.throne_hp > 0.0:
		game.announce("You held the line for %d minutes!" % int(float(survive) / 60.0), Color(0.6, 1.0, 0.6))
		game._finish("won")
		return
	var limit = rule("time_limit")
	if limit != null and t >= float(limit):
		game.announce("Time is up. Poseidon's Throne still stands.", Color(1.0, 0.5, 0.4))
		game._finish("lost")

static func status_text(game) -> String:
	if current == "":
		return ""
	var t: float = game.stats["time"]
	var survive = rule("survive")
	if survive != null:
		return "%s: hold %d:%02d more" % [LIST[current]["name"], int(maxf(0.0, float(survive) - t)) / 60, int(maxf(0.0, float(survive) - t)) % 60]
	var limit = rule("time_limit")
	if limit != null:
		return "%s: %d:%02d left" % [LIST[current]["name"], int(maxf(0.0, float(limit) - t)) / 60, int(maxf(0.0, float(limit) - t)) % 60]
	return "Challenge: " + (LIST[current]["name"] if LIST.has(current) else "Today's temple")
