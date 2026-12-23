class_name World
## All rooms, placed on one big grid. Rooms join wherever their openings touch,
## so exits never need listing. Built by tools/build_rooms.py.

static var rooms := {}


static func load_all() -> void:
	if not rooms.is_empty():
		return
	for f in DirAccess.get_files_at("res://rooms"):
		if f.ends_with(".json"):
			var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://rooms/" + f))
			for k: String in ["x", "y", "w", "h"]:
				d[k] = int(d[k])
			rooms[d.id] = d


## The room holding this world tile, or "".
static func room_at(gx: int, gy: int) -> String:
	for id: String in rooms:
		var r: Dictionary = rooms[id]
		if gx >= r.x and gy >= r.y and gx < r.x + r.w and gy < r.y + r.h:
			return id
	return ""


static func make_grid(id: String) -> Grid:
	var r: Dictionary = rooms[id]
	var g := Grid.new()
	g.setup(r.w, r.h)
	const KEY := {"#": Grid.SOLID, "-": Grid.PLANK, "^": Grid.THORN, "X": Grid.CRACK, "%": Grid.WEAK, "~": Grid.LETHE, "|": Grid.GATE, "w": Grid.WIND}
	for y: int in r.h:
		var row: String = r.rows[y]
		for x: int in r.w:
			var c := row[x]
			if KEY.has(c):
				g.put(x, y, KEY[c])
	return g
