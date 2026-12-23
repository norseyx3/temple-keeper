class_name MapFile
extends RefCounted
## Custom maps made in the Map Builder (v0.4.144). A map is a plain text file so it can be
## shared by email or chat and even tweaked in a text editor:
##
##   # Temple Keeper map 1
##   name: The Drowned Hall
##   author: ian
##   about: A short line shown in the map list.
##   level: 1          temple level: how tough the Tidecallers are (1-9)
##   faith: 1000       Faith in the bank at the start
##   biome: snow       any of the 12 in Biomes.LIST, e.g. temple, desert, snow, lava, jungle (v0.4.180)
##   mode: 1v1         campaign, 1v1, ffa or 2v2: how many starts the map has (v0.4.181)
##   rules: siege      optional: a challenge's rules (Challenges.LIST ids) for challenge maps (v0.4.275)
##   size: 64 64       width height, 32 to 96
##   map:
##   XXXXXXXX...       one line per row, one character per tile (see CHARS and MARKERS)
##
## Markers stand on the centre of a structure; the game builds the structure around them.

const USER_DIR := "user://maps/"
const BUILTIN_DIR := "res://maps/"
const EXT := ".tkmap"
const MIN_SIZE := 32
const MAX_SIZE := 96

const CHARS := {
	"#": Tiles.ROCK, "X": Tiles.BEDROCK, "$": Tiles.GOLD, "O": Tiles.ORICHALCUM,
	".": Tiles.DIRT, "~": Tiles.WATER, "_": Tiles.CLAIMED, "F": Tiles.FORTIFIED,
}
## Marker -> [name, footprint radius (how far the structure reaches from its centre)]
const MARKERS := {
	"Z": ["Zeus's Throne (your start)", 3],
	"P": ["Poseidon's Throne", 4],
	"3": ["Start 3 (Crimson)", 3],
	"4": ["Start 4 (Violet)", 3],
	"G": ["Pilgrim Gate", 2],
	"r": ["Relic chamber", 1],
	"h": ["Lost Hoplites", 1],
	"a": ["Lost Archers", 1],
	"s": ["Ancient Shrine", 1],
	"k": ["Ancient Barracks", 1],
	"m": ["Minotaur lair", 1],
}
const REQUIRED := {"Z": 1, "P": 1, "G": 1}
## Markers that are one each and never mirrored (thrones, gate, extra starts).
const SINGLE := ["Z", "P", "G", "3", "4"]
## PvP groundwork (v0.4.181): a map says which mode it's for. Starts: Z is 1, P is 2, then 3 and 4.
## Until multiplayer exists, starts 3 and 4 are empty temple sites when played solo.
## 2v2 teams: starts 1 and 3 against 2 and 4.
const MODES := {"campaign": [2, 2], "1v1": [2, 2], "ffa": [3, 4], "2v2": [4, 4]}
const MODE_NAMES := {"campaign": "Campaign / solo", "1v1": "1v1", "ffa": "Free-for-all (3-4)", "2v2": "2v2 (1+3 vs 2+4)"}


static func blank(w := 64, h := 64) -> Dictionary:
	## Solid rock inside a two-tile bedrock border, with the three required structures.
	var d := {"name": "New map", "author": "", "about": "", "level": 1, "biome": "temple", "mode": "campaign", "rules": "", "faith": int(Config.START_FAITH),
		"width": w, "height": h, "tiles": PackedInt32Array(), "markers": {}}
	d["tiles"].resize(w * h)
	for y in h:
		for x in w:
			d["tiles"][y * w + x] = Tiles.BEDROCK if (x < 2 or y < 2 or x >= w - 2 or y >= h - 2) else Tiles.ROCK
	d["markers"][Vector2i(12, h / 2)] = "Z"
	d["markers"][Vector2i(w - 13, h / 2)] = "P"
	d["markers"][Vector2i(22, h / 2 + 8)] = "G"
	return d


static func from_game_map(m: GameMap) -> Dictionary:
	## Turns a generated temple into an editable map, as a starting point.
	var d := blank(m.width, m.height)
	d["name"] = "Temple level %d" % m.temple_level
	d["level"] = m.temple_level
	d["markers"] = {}
	for i in m.tiles.size():
		var t := m.tiles[i]
		match t:
			Tiles.THRONE: t = Tiles.CLAIMED
			Tiles.GATE: t = Tiles.ROCK
			Tiles.RIVAL_FLOOR, Tiles.RIVAL_THRONE, Tiles.BRIDGE: t = Tiles.DIRT
		d["tiles"][i] = t
	d["markers"][m.throne_cells[4]] = "Z"
	d["markers"][m.rival_throne_cells[4]] = "P"
	d["markers"][m.gate_center()] = "G"
	for c in m.relics:
		d["markers"][c] = "r"
	for c in m.lost_bands:
		d["markers"][c] = "a" if int(m.lost_bands[c]) == Follower.Kind.ARCHER else "h"
	for c in m.ruins:
		if m.ruins.get(c + Vector2i(-1, -1), -1) == m.ruins[c] and m.ruins.get(c + Vector2i(1, 1), -1) == m.ruins[c]:
			d["markers"][c] = "s" if int(m.ruins[c]) == Rooms.SHRINE else "k"
	for c in m.lairs:
		d["markers"][c] = "m"
	return d


static func to_text(d: Dictionary) -> String:
	var lines: Array[String] = ["# Temple Keeper map 1",
		"name: " + str(d["name"]).replace("\n", " "),
		"author: " + str(d["author"]).replace("\n", " "),
		"about: " + str(d["about"]).replace("\n", " "),
		"level: %d" % int(d["level"]),
		"biome: " + str(d.get("biome", "temple")),
		"mode: " + str(d.get("mode", "campaign")),
		"rules: " + str(d.get("rules", "")),
		"faith: %d" % int(d["faith"]),
		"size: %d %d" % [d["width"], d["height"]],
		"map:"]
	var rev := {}
	for k in CHARS:
		rev[CHARS[k]] = k
	var w: int = d["width"]
	for y in int(d["height"]):
		var row := ""
		for x in w:
			var c := Vector2i(x, y)
			row += d["markers"][c] if d["markers"].has(c) else rev.get(d["tiles"][y * w + x], "#")
		lines.append(row)
	return "\n".join(lines) + "\n"


static func parse(text: String) -> Dictionary:
	## Returns the map, with "errors" listing anything wrong (empty when it is playable).
	var d := blank()
	d["markers"] = {}
	var errors: Array[String] = []
	var rows: Array[String] = []
	var in_map := false
	for raw in text.split("\n"):
		var line := raw.strip_edges(false, true)
		if in_map:
			if line != "":
				rows.append(line)
			continue
		if line.begins_with("#") or line.strip_edges() == "":
			continue
		var i := line.find(":")
		if i < 0:
			errors.append("I don't understand the line \"%s\"." % line)
			continue
		var key := line.substr(0, i).strip_edges().to_lower()
		var val := line.substr(i + 1).strip_edges()
		match key:
			"name", "author", "about":
				d[key] = val
			"level":
				d["level"] = clampi(val.to_int(), 1, 9)
			"faith":
				d["faith"] = maxi(0, val.to_int())
			"mode":
				if MODES.has(val):
					d["mode"] = val
				else:
					errors.append("Unknown mode \"%s\" (try %s)." % [val, ", ".join(MODES.keys())])
			"rules":
				if val == "" or Challenges.LIST.has(val):
					d["rules"] = val
				else:
					errors.append("Unknown rules \"%s\" (try %s)." % [val, ", ".join(Challenges.LIST.keys())])
			"biome":
				if val in Biomes.LIST:
					d["biome"] = val
				else:
					errors.append("Unknown biome \"%s\" (try %s)." % [val, ", ".join(Biomes.LIST)])
			"size":
				var p := val.split(" ", false)
				if p.size() == 2:
					d["width"] = p[0].to_int()
					d["height"] = p[1].to_int()
			"map":
				in_map = true
	var w: int = d["width"]
	var h: int = d["height"]
	if w < MIN_SIZE or h < MIN_SIZE or w > MAX_SIZE or h > MAX_SIZE:
		errors.append("The size must be between %d and %d tiles each way." % [MIN_SIZE, MAX_SIZE])
		d["errors"] = errors
		return d
	d["tiles"] = PackedInt32Array()
	d["tiles"].resize(w * h)
	d["tiles"].fill(Tiles.ROCK)
	if rows.size() != h:
		errors.append("The map has %d rows but its size says %d." % [rows.size(), h])
	var bad := {}
	for y in mini(h, rows.size()):
		var row := rows[y]
		if row.length() != w:
			errors.append("Row %d is %d tiles long, not %d." % [y + 1, row.length(), w])
		for x in mini(w, row.length()):
			var ch := row[x]
			if CHARS.has(ch):
				d["tiles"][y * w + x] = CHARS[ch]
			elif MARKERS.has(ch):
				d["markers"][Vector2i(x, y)] = ch
			else:
				bad[ch] = true
	if not bad.is_empty():
		errors.append("Unknown tile letters: %s" % " ".join(bad.keys()))
	errors.append_array(validate(d))
	d["errors"] = errors
	return d


static func validate(d: Dictionary) -> Array[String]:
	## Things that would stop the map from playing.
	var errors: Array[String] = []
	var counts := {}
	for c in d["markers"]:
		var k: String = d["markers"][c]
		counts[k] = counts.get(k, 0) + 1
		var r: int = MARKERS[k][1]
		if c.x - r < 2 or c.y - r < 2 or c.x + r >= int(d["width"]) - 2 or c.y + r >= int(d["height"]) - 2:
			errors.append("%s at %d,%d is too close to the edge." % [MARKERS[k][0], c.x, c.y])
	for k in REQUIRED:
		if counts.get(k, 0) != REQUIRED[k]:
			errors.append("The map needs exactly one %s (it has %d)." % [MARKERS[k][0], counts.get(k, 0)])
	for k in ["3", "4"]:
		if counts.get(k, 0) > 1:
			errors.append("The map can have only one %s." % MARKERS[k][0])
	var starts: int = 2 + int(counts.get("3", 0)) + int(counts.get("4", 0))
	var mode := str(d.get("mode", "campaign"))
	var want: Array = MODES.get(mode, [2, 2])
	if starts < want[0] or starts > want[1]:
		errors.append("A %s map needs %s starts (it has %d)." % [MODE_NAMES.get(mode, mode),
			str(want[0]) if want[0] == want[1] else "%d to %d" % want, starts])
	if counts.get("4", 0) > 0 and counts.get("3", 0) == 0:
		errors.append("Place Start 3 before Start 4.")
	if counts.get("r", 0) > Config.RELICS.size():
		errors.append("There are only %d relics, so at most %d relic chambers." % [Config.RELICS.size(), Config.RELICS.size()])
	# Big structures mustn't overlap each other.
	var big: Array = []
	for c in d["markers"]:
		if d["markers"][c] in SINGLE:
			big.append(c)
	for i in big.size():
		for j in range(i + 1, big.size()):
			var a: Vector2i = big[i]
			var b: Vector2i = big[j]
			var reach: int = MARKERS[d["markers"][a]][1] + MARKERS[d["markers"][b]][1]
			if absi(a.x - b.x) <= reach and absi(a.y - b.y) <= reach:
				errors.append("%s and %s overlap." % [MARKERS[d["markers"][a]][0], MARKERS[d["markers"][b]][0]])
	return errors


static func file_name_for(map_name: String) -> String:
	var s := ""
	for ch in map_name.to_lower():
		s += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
	s = s.strip_edges()
	while s.contains("__"):
		s = s.replace("__", "_")
	return (s.trim_prefix("_").trim_suffix("_") if s.trim_prefix("_").trim_suffix("_") != "" else "map") + EXT


static func save(d: Dictionary, dir := USER_DIR) -> String:
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir + file_name_for(str(d["name"]))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(to_text(d))
	return path


static func load_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d := parse(FileAccess.get_file_as_string(path))
	d["path"] = path
	return d


static func list(dirs: Array = [BUILTIN_DIR, USER_DIR]) -> Array[String]:
	## Every map file, the ones shipped with the game first.
	var out: Array[String] = []
	for dir in dirs:
		var da := DirAccess.open(dir)
		if da == null:
			continue
		var names: Array = []
		for fn in da.get_files():
			if fn.ends_with(EXT):
				names.append(fn)
		names.sort()
		for fn in names:
			out.append(dir + fn)
	return out
