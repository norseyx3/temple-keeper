class_name Net
extends RefCounted
## Network ids for things a command can point at (units, olives), v0.4.182. The host hands
## them out, so every player in a networked game means the same thing by "unit 37".
## Today there is one player; commands still go through main.command() so that multiplayer
## only has to send them over the wire (design doc, "Multiplayer plan").

static var _next := 1
static var _by_id := {}


static func reset() -> void:
	_next = 1
	_by_id.clear()

static func id_of(n: Object) -> int:
	if n == null or not is_instance_valid(n):
		return 0
	if n.has_meta("net_id"):
		return int(n.get_meta("net_id"))
	var id := _next
	_next += 1
	n.set_meta("net_id", id)
	_by_id[id] = n
	return id

static func find(id: int) -> Node:
	if id <= 0 or not _by_id.has(id):
		return null
	var n = _by_id[id]
	if not is_instance_valid(n):
		_by_id.erase(id)
		return null
	return n
