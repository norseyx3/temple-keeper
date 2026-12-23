extends Node
## Everything that gets saved: the player, the day, and how things stand with each person.

signal changed
signal toast(text: String)

const NECTAR := 5
const LAMPS_TO_FINISH := 8
const PRONOUNS := {
	"they/them": ["they", "them", "their", "theirs", "themself", true],
	"she/her": ["she", "her", "her", "hers", "herself", false],
	"he/him": ["he", "him", "his", "his", "himself", false],
	"it/its": ["it", "it", "its", "its", "itself", false],
	"xe/xem": ["xe", "xem", "xyr", "xyrs", "xemself", false],
}

var s := {}
var settings := {"text_speed": 45.0, "music": 0.6, "sounds": 0.8, "big_text": false, "calm": false, "fullscreen": false}
var slot := 1


func _ready() -> void:
	reset()
	settings.big_text = OS.has_feature("web_ios") or OS.has_feature("web_android")
	var f := FileAccess.open("user://settings.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			settings.merge(d, true)


func reset() -> void:
	s = {
		"name": "Acolyte", "pronouns": "they/them", "day": 1, "nectar": NECTAR, "place": "gate",
		"courage": 0, "wit": 0, "warmth": 0, "mischief": 0,
		"people": {}, "flags": {}, "finished": false,
	}


func person(id: String) -> Dictionary:
	if not s.people.has(id):
		s.people[id] = {"love": 0, "trust": 0, "spite": 0, "step": 1, "talked": 0, "ending": "", "after": 0}
	return s.people[id]


func lamps() -> int:
	return s.people.values().filter(func(p): return p.ending in ["love", "friend"]).size()


func count_endings(kind: String) -> int:
	return s.people.values().filter(func(p): return p.ending == kind).size()


# ---------------------------------------------------------------- talking
func can_talk(id: String) -> bool:
	return int(person(id).talked) < int(s.day)


## The scene that plays next with this person.
func next_scene(id: String) -> String:
	var p := person(id)
	if p.ending != "":
		var tags: Array = []
		var n := 1
		while Story.scenes.has("%s.%s_%d" % [id, p.ending, n]):
			tags.append("%s.%s_%d" % [id, p.ending, n])
			n += 1
		return "" if tags.is_empty() else tags[int(p.after) % tags.size()]
	var scene := "%s.%d" % [id, int(p.step)]
	return scene if Story.scenes.has(scene) else ""


## The first unseen scene whose name starts with `prefix` and whose @needs line is true.
func waiting(prefix: String) -> String:
	for id in Story.scenes:
		if id.begins_with(prefix) and not s.flags.has("seen " + id):
			var first: Dictionary = Story.scenes[id].steps[0]
			if first.op != "needs" or test(" ".join(first.args), ""):
				return id
	return ""


## Something to listen in on here, if you haven't already today.
func overheard(place: String) -> String:
	return "" if int(s.flags.get("listened", 0)) >= int(s.day) else waiting("heard.%s." % place)


## The next evening out with someone you love or call a friend: x.date_1, x.date_2 and so on, round again.
func next_date(id: String) -> String:
	if not person(id).ending in ["love", "friend"]:
		return ""
	var n := 0
	while Story.scenes.has("%s.date_%d" % [id, n + 1]):
		n += 1
	return "" if n == 0 else "%s.date_%d" % [id, int(s.flags.get("dates " + id, 0)) % n + 1]


func begin_talk(id: String) -> void:
	var p := person(id)
	p.talked = s.day
	if p.ending == "":
		s.nectar = maxi(0, int(s.nectar) - 1)
	changed.emit()


func end_talk(id: String) -> void:
	var p := person(id)
	if p.ending == "":
		p.step = int(p.step) + 1
	else:
		p.after = int(p.after) + 1
	save()


func sleep() -> void:
	s.day = int(s.day) + 1
	s.nectar = NECTAR
	save()
	changed.emit()


# ---------------------------------------------------------------- effects and conditions
func apply(op: String, args: Array, owner: String) -> void:
	if op in Story.EFFECTS:
		var who: String = args[1] if args.size() > 1 else owner
		var p := person(who)
		p[op] = int(p[op]) + int(args[0] if args.size() > 0 else 1)
	elif op in Story.VIRTUES:
		s[op] = int(s[op]) + int(args[0] if args.size() > 0 else 1)
		toast.emit("%s +%s" % [op.capitalize(), args[0] if args.size() > 0 else "1"])
	elif op == "set":
		s.flags[args[0]] = int(args[1]) if args.size() > 1 else 1
	elif op == "ending":
		person(owner).ending = args[0]
		person(owner).after = -1
	changed.emit()


func value(key: String, owner: String) -> Variant:
	if key in Story.EFFECTS and owner != "":
		return int(person(owner)[key])
	if key in Story.VIRTUES or key in ["day", "nectar"]:
		return int(s[key])
	match key:
		"lamps": return lamps()
		"loves": return count_endings("love")
		"friends": return count_endings("friend")
	if key in ["loved", "friended"] and owner != "":
		return person(owner).ending == ("love" if key == "loved" else "friend")
	if "." in key:
		var id := key.get_slice(".", 0)
		var what := key.get_slice(".", 1)
		if Story.people.has(id):
			var p: Dictionary = s.people.get(id, {})
			match what:
				"met": return not p.is_empty() and int(p.talked) > 0
				"loved": return p.get("ending", "") == "love"
				"friend": return p.get("ending", "") == "friend"
				"close": return p.get("ending", "") in ["love", "friend"]
				"spurned": return p.get("ending", "") == "spurned"
				"love", "trust", "spite", "step": return int(p.get(what, 0))
	return int(s.flags.get(key, 0))


var _word := RegEx.create_from_string("[a-z_][a-z_0-9]*(\\.[a-z_]+)?")


func test(cond: String, owner: String) -> bool:
	var names: PackedStringArray = []
	var values: Array = []
	for m in _word.search_all(cond):
		var w := m.get_string()
		if w in ["and", "or", "not", "true", "false"] or w.replace(".", "__") in names:
			continue
		names.append(w.replace(".", "__"))
		values.append(value(w, owner))
	var ex := Expression.new()
	if ex.parse(cond.replace(".", "__"), names) != OK:
		push_error("Bad condition: " + cond)
		return false
	return true if ex.execute(values) else false


## Fills in {name}, {they}, {them}, {their}, {theirs}, {themself}, {are}, {have}, {s} and {friend}.
func fill(text: String) -> String:
	if not "{" in text:
		return text
	var p: Array = PRONOUNS.get(s.pronouns, PRONOUNS["they/them"])
	var words := {
		"name": s.name, "they": p[0], "them": p[1], "their": p[2], "theirs": p[3], "themself": p[4],
		"are": "are" if p[5] else "is", "were": "were" if p[5] else "was", "have": "have" if p[5] else "has",
		"s": "" if p[5] else "s", "es": "" if p[5] else "es", "day": str(int(s.day)), "lamps": str(lamps()),
	}
	for k in words:
		text = text.replace("{%s}" % k, words[k]).replace("{%s}" % k.capitalize(), String(words[k]).left(1).to_upper() + String(words[k]).substr(1))
	return text


# ---------------------------------------------------------------- saves
func path(n: int) -> String:
	return "user://save_%d.json" % n


func save() -> void:
	var f := FileAccess.open(path(slot), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(s))


func peek(n: int) -> Dictionary:
	if not FileAccess.file_exists(path(n)):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(path(n)))
	return d if d is Dictionary else {}


func load_slot(n: int) -> bool:
	var d := peek(n)
	if d.is_empty():
		return false
	slot = n
	reset()
	s.merge(d, true)
	return true


func save_settings() -> void:
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))
