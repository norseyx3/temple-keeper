class_name Achievements
extends RefCounted
## Achievements (v0.4.196). Saved in user://achievements.json. The ids are stable, so they can
## map one-to-one onto Steam achievements later. main.gd calls tick() every few seconds
## and finished() at the end of a level.

const PATH := "user://achievements.json"

## id: [name, how to earn it]
const LIST := {
	"first_win": ["The First Stone", "Win a level."],
	"tutorial": ["Initiate", "Finish the tutorial."],
	"level_6": ["Halfway to the Sea", "Win campaign level 6."],
	"level_12": ["Master of the Deep", "Win campaign level 12, in Poseidon's own waters."],
	"wrathful": ["Wrath of Olympus", "Win a level on Wrathful."],
	"swift": ["Swift as Hermes", "Win a level in under 10 minutes."],
	"unbowed": ["Unbowed", "Win a level without Zeus falling."],
	"spotless": ["Not a Scratch", "Win with the Throne at full health."],
	"crowd": ["A Great Congregation", "Have 20 followers at once."],
	"veteran": ["Veteran", "Raise a follower to the highest level."],
	"convert": ["Change of Heart", "Convert a captive in the Penitentiary."],
	"enslave": ["Bound to Serve", "Break a captive into a Bound Acolyte."],
	"petrify": ["Stone Cold", "Petrify an enemy with the Gorgon's Gaze."],
	"wyrm": ["Wyrmslayer", "Slay the Tidewyrm."],
	"rich": ["Golden Age", "Hold 5000 offerings at once."],
	"storm": ["Weathered", "Win a level during a weather event."],
	"biomes": ["Well Travelled", "Win in 6 different biomes."],
	"custom": ["Builder's Pride", "Win on a custom map."],
	"strike": ["Strike!", "Knock down 3 Tidecallers with one flung body."],
	"far_flung": ["Far Flung", "Send a Tidecaller flying 6 tiles."],
	"challenger": ["Tested by the Gods", "Win a challenge."],
	"all_challenges": ["Favoured of Olympus", "Win all five challenges."],
	"wishes": ["Answered Prayers", "Answer 3 prayers in one level."],
	"friends": ["Kindred Spirits", "Have 3 pairs of friends at once."],
	"sacrifice": ["Nothing Personal", "Sacrifice 5 of your own followers in one level."],
}

static var unlocked := {}   # id -> unix time
static var biomes_won := []
static var totals := {}     # lifetime numbers for the Achievements screen (v0.4.198)
const TOTALS := [["played", "Levels played"], ["won", "Levels won"], ["slain", "Foes slain"],
	["converted", "Captives turned"], ["gold", "Gold mined"], ["minutes", "Minutes played"]]
static var _loaded := false
static var path := PATH     # tests use another file

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	unlocked = {}
	biomes_won = []
	totals = {}
	if FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			unlocked = d.get("unlocked", {})
			biomes_won = d.get("biomes_won", [])
			totals = d.get("totals", {})

static func reset_for_tests(p: String) -> void:
	path = p
	_loaded = false
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	ensure_loaded()

static func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"unlocked": unlocked, "biomes_won": biomes_won, "totals": totals}))

static func has(id: String) -> bool:
	ensure_loaded()
	return unlocked.has(id)

## Unlocks one, with a message in the game. Returns true the first time.
static func unlock(id: String, game: Node = null) -> bool:
	ensure_loaded()
	if unlocked.has(id) or not LIST.has(id):
		return false
	unlocked[id] = int(Time.get_unix_time_from_system())
	save()
	if game and game.has_method("announce"):
		game.announce("Achievement: %s. %s" % [LIST[id][0], LIST[id][1]], Color(1.0, 0.85, 0.3))
		Toast.pop(game, "Achievement: " + LIST[id][0], LIST[id][1], UiArt.icon("achievement_" + id))   # (v0.4.242)
		Sfx.ui("level_up")
	return true

static func count() -> int:
	ensure_loaded()
	return unlocked.size()

## Things that can happen any time during play.
static func tick(g: Node) -> void:
	if g.followers.size() >= 20:
		unlock("crowd", g)
	if g.offerings >= 5000:
		unlock("rich", g)
	if int(g.stats.get("sacrificed", 0)) >= 5:
		unlock("sacrifice", g)
	if int(g.stats.get("wishes", 0)) >= 3:
		unlock("wishes", g)
	var pairs := 0
	for f in g.followers:
		if is_instance_valid(f) and is_instance_valid(f.friend):
			pairs += 1
	if pairs >= 6:   # each pair counts twice
		unlock("friends", g)
	if int(g.stats.get("converted_hearts", 0)) > 0:
		unlock("convert", g)
	if int(g.stats.get("enslaved", 0)) > 0:
		unlock("enslave", g)
	if int(g.stats.get("petrified", 0)) > 0:
		unlock("petrify", g)
	if int(g.stats.get("wyrm", 0)) > 0:
		unlock("wyrm", g)
	for f in g.followers:
		if is_instance_valid(f) and f.level >= Config.LEVEL_XP.size():
			unlock("veteran", g)
			break

## The end of a level.
static func finished(g: Node, won: bool) -> void:
	tick(g)
	ensure_loaded()
	for k in [["played", 1], ["won", int(won)], ["slain", int(g.stats.get("slain", 0))],
			["converted", int(g.stats.get("converted", 0))], ["gold", int(g.stats.get("gold", 0))],
			["minutes", int(float(g.stats.get("time", 0.0)) / 60.0)]]:
		totals[k[0]] = int(totals.get(k[0], 0)) + int(k[1])
	save()
	if not won:
		return
	unlock("first_win", g)
	if not g.custom_map.is_empty():
		unlock("custom", g)
	elif g.level >= 6:
		unlock("level_6", g)
		if g.level >= 12:
			unlock("level_12", g)
	if Settings.difficulty == 2:
		unlock("wrathful", g)
	if float(g.stats["time"]) < 600.0:
		unlock("swift", g)
	if g.zeus_deaths == 0:
		unlock("unbowed", g)
	if g.throne_hp >= g.throne_max():
		unlock("spotless", g)
	if Biomes.weather != "":
		unlock("storm", g)
	if not biomes_won.has(Biomes.current):
		biomes_won.append(Biomes.current)
		save()
	if biomes_won.size() >= 6:
		unlock("biomes", g)
