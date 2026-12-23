extends Node
## Reads the plain text story files in res://story/ and turns every scene into a flat list of steps.
## The format is described in docs/WRITING.md, so people and scenes can be added without code.

const MOODS := ["neutral", "smile", "laugh", "sad", "angry", "shy", "surprised"]
const PLACES := {
	"gate": "Pilgrim Gate", "hall": "Feast Hall", "market": "Market", "dorm": "Dormitory",
	"grove": "Olive Grove", "shrine": "Shrine", "forge": "Forge", "gallery": "Gallery",
	"labyrinth": "Labyrinth", "cove": "Cove", "throne": "Throne Room", "rooftop": "Rooftop",
}
const EFFECTS := ["love", "trust", "spite"]
const VIRTUES := ["courage", "wit", "warmth", "mischief"]

var people := {}   ## id -> header of their file (name, title, pronouns, place, spot, ...)
var scenes := {}   ## scene id -> {owner, steps}
var errors: Array[String] = []

var _say := RegEx.create_from_string("^([a-z_]+)(?: ([a-z]+))?: (.+)$")
var _cond := RegEx.create_from_string("\\s*\\[if (.+?)\\]\\s*$")


func _ready() -> void:
	load_all()


func load_all() -> void:
	people.clear()
	scenes.clear()
	errors.clear()
	var files: Array[String] = []
	_find("res://story", files)
	files.sort()
	var texts := {}
	for f in files:
		texts[f] = FileAccess.get_file_as_string(f).replace("\r", "").replace("\t", "    ")
		_read_header(f, texts[f])
	for f in files:
		_read_scenes(f, texts[f])


func _find(dir: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".txt"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_find(dir + "/" + d, out)


## Everything above the first "== scene" line is "key: value" pairs about a person.
func _read_header(file: String, text: String) -> void:
	var head := {}
	for line in text.split("\n"):
		if line.begins_with("=="):
			break
		if line.strip_edges() == "" or line.begins_with("#"):
			continue
		var cut := line.find(":")
		if cut < 0:
			errors.append("%s: header line needs 'key: value': %s" % [file, line])
			continue
		head[line.left(cut).strip_edges()] = line.substr(cut + 1).strip_edges()
	if head.has("name"):
		var id := file.get_file().get_basename()
		head["id"] = id
		people[id] = head


func _read_scenes(file: String, text: String) -> void:
	var owner := file.get_file().get_basename()
	if not people.has(owner):
		owner = ""
	var id := ""
	var block: Array = []
	var n := 0
	for raw in text.split("\n"):
		n += 1
		if raw.begins_with("=="):
			_finish(id, owner, block, file)
			id = raw.trim_prefix("==").strip_edges()
			block = []
			continue
		if id == "" or raw.strip_edges() == "" or raw.strip_edges().begins_with("#"):
			continue
		var body := raw.strip_edges(false, true)
		block.append({"depth": (body.length() - body.strip_edges().length()) / 4, "text": body.strip_edges(), "at": "%s:%d" % [file, n]})
	_finish(id, owner, block, file)


func _finish(id: String, owner: String, block: Array, file: String) -> void:
	if id == "":
		return
	if scenes.has(id):
		errors.append("%s: scene '%s' exists twice" % [file, id])
	var steps: Array = []
	var end := _compile(block, 0, 0, steps, owner)
	if end < block.size():
		errors.append("%s: unexpected indent" % block[end].at)
	scenes[id] = {"owner": owner, "steps": steps}


## Compiles lines at `depth` into steps; returns the index of the first line not used.
func _compile(b: Array, i: int, depth: int, out: Array, owner: String) -> int:
	while i < b.size():
		var line: Dictionary = b[i]
		if line.depth < depth:
			return i
		if line.depth > depth:
			errors.append("%s: unexpected indent" % line.at)
			return _skip(b, i, depth)
		var t: String = line.text
		if t.begins_with("* "):
			var menu := {"op": "menu", "options": [], "at": line.at}
			out.append(menu)
			var exits: Array = []
			while i < b.size() and b[i].depth == depth and b[i].text.begins_with("* "):
				var label: String = b[i].text.substr(2)
				var need := ""
				var m := _cond.search(label)
				if m:
					need = m.get_string(1)
					label = label.left(m.get_start())
				menu.options.append({"text": label, "need": need, "goto": out.size()})
				i = _compile(b, i + 1, depth + 1, out, owner)
				var jump := {"op": "jump", "to": 0, "at": line.at}
				out.append(jump)
				exits.append(jump)
			for j in exits:
				j.to = out.size()
			continue
		if t.begins_with("@if "):
			var ends: Array = []
			while true:
				var test := {"op": "unless", "cond": "true", "to": 0, "at": b[i].at}
				if b[i].text != "@else":
					test.cond = b[i].text.substr(b[i].text.find(" ") + 1)
				out.append(test)
				var was_else: bool = b[i].text == "@else"
				i = _compile(b, i + 1, depth + 1, out, owner)
				var j := {"op": "jump", "to": 0, "at": line.at}
				out.append(j)
				ends.append(j)
				test.to = out.size()
				if was_else or i >= b.size() or b[i].depth != depth or not (b[i].text == "@else" or b[i].text.begins_with("@elif ")):
					break
			for j in ends:
				j.to = out.size()
			continue
		if t.begins_with("@"):
			var words := t.substr(1).split(" ", false)
			out.append({"op": words[0], "args": Array(words).slice(1), "at": line.at})
		else:
			var m := _say.search(t)
			if m and (m.get_string(1) == "you" or people.has(m.get_string(1))):
				var mood := m.get_string(2)
				if mood != "" and not mood in MOODS:
					errors.append("%s: no such mood '%s'" % [line.at, mood])
				out.append({"op": "say", "who": m.get_string(1), "mood": mood, "text": m.get_string(3), "at": line.at})
			else:
				if m and m.get_string(3) != "" and not " " in t.left(t.find(":")):
					errors.append("%s: unknown speaker '%s'" % [line.at, m.get_string(1)])
				out.append({"op": "say", "who": "", "mood": "", "text": t, "at": line.at})
		i += 1
	return i


func _skip(b: Array, i: int, depth: int) -> int:
	while i < b.size() and b[i].depth > depth:
		i += 1
	return i


## People who can be met in a place, in file order.
func at_place(place: String) -> Array:
	return people.values().filter(func(p): return p.get("place", "") == place)


func daters() -> Array:
	return people.values().filter(func(p): return p.has("place") and p.get("date", "yes") == "yes")


func portrait(id: String, mood: String) -> Texture2D:
	for m in [mood, "neutral"]:
		var path := "res://art/portraits/%s_%s.png" % [id, m]
		if ResourceLoader.exists(path):
			return load(path)
	return null
