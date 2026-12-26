extends Node
## Stands in for Epic's plugin, so that scripts/epic.gd can be tried without an account: rooms are files in a folder, and the way through is
## ENet on this machine. Same names, arguments and results as version 3.1.0 of the plugin. One script plays all of its parts.
const PARTS := ["EOSGRuntime", "HPlatform", "HAuth", "HP2P", "HLobbies"]
const DOOR := 24655
static var folder := ""
static var trouble := ""               # what should go wrong: start, login, relays, create, search, join, full, dead
static var who := ""
static var log_ := []                  # what was asked, in order
var last_result := 0
var flags := 0
var on := false
var product_user_id := ""

static func install(root: Node, where: String, me: String) -> void:
	folder = where; who = me; Epic.file = where + "/epic.cfg"; Epic.knock = _door
	var f := ConfigFile.new(); for k in Epic.IDS: f.set_value("epic", k, "x" + k)
	f.save(Epic.file)
	for p in PARTS: var n: Node = load("res://tests/epic/stand_in.gd").new(); n.name = p; root.add_child.call_deferred(n)
static func _door(_game: String, host_id: String) -> MultiplayerPeer:
	log_.append("host" if host_id == "" else "to " + host_id); var p := ENetMultiplayerPeer.new(); var at := OS.get_environment("HUBRIS_AT").get_slice(":", 1)
	return p if (p.create_server(DOOR, 5) if host_id == "" else p.create_client("127.0.0.1", 1 if trouble == "dead" else int(at) if at else DOOR)) == OK else null
func _end(what: String, code: int) -> bool:
	await get_tree().create_timer(0.05).timeout; log_.append(what); last_result = code if trouble == what else 0; return last_result == 0

func is_ready() -> bool: return on
func setup_eos_async(c = null) -> bool: on = await _end("start", 10) and c.client_secret == "xclient_secret" and c.product_name != "" and flags == 6; return on
func is_logged_in() -> bool: return product_user_id != ""
func login_anonymous_async(called: String) -> bool:
	if not await _end("login", 1) or called == "": return false
	product_user_id = who; return true
func set_relay_control(how: int) -> bool: last_result = 0 if trouble != "relays" else 10; return last_result == 0 and how == 2
func create_lobby_async(o = {}) -> RefCounted:
	if not await _end("create", 2): return null
	var l := Room.new(); l.log_ = log_; l.path = "%s/%s_%s.room" % [folder, o.bucket_id, o.attributes.CODE]; l.owner_product_user_id = who; l.mine = true
	l.queue = o.attributes.get("QUEUE", ""); l.keep(); return l
func search_by_attribute_async(a) -> Array:
	if not await _end("search", 2): return []
	if a[1].key == "QUEUE":            # every room that waits for players
		var l_ := []
		for f in DirAccess.get_files_at(folder):
			if not f.ends_with(".room") or not f.begins_with(a[0].value + "_"): continue
			var q := Room.new(); q.log_ = log_; q.path = folder + "/" + f; q.read()
			if q.queue == a[1].value: l_.append(q)
		return l_
	var l := Room.new(); l.log_ = log_; l.path = "%s/%s_%s.room" % [folder, a[0].value, a[1].value]
	if a[0].key != "bucket" or a[1].key != "CODE" or not FileAccess.file_exists(l.path): return []
	l.read(); return [l]
func join_async(l: RefCounted) -> RefCounted:
	if trouble == "full": await _end("full", 9004); return null
	return l if await _end("join", 2) else null

class Room extends RefCounted:
	var log_ := []; var path := ""; var owner_product_user_id := ""; var mine := false; var queue := ""; var available_slots := 5
	var lobby_id: String:
		get: return path.get_file()
	func keep() -> void: var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(owner_product_user_id + "|" + queue); f.close()
	func read() -> void: var x := FileAccess.get_file_as_string(path).split("|"); owner_product_user_id = x[0]; queue = x[1] if x.size() > 1 else ""
	func get_attribute_value(key: String, other = null): return queue if key == "QUEUE" else other
	func set_attribute(key: String, v) -> bool: queue = v if key == "QUEUE" else queue; return true
	func update_async() -> bool: log_.append("shut"); keep(); return true
	func leave_async() -> bool: log_.append("left"); return not mine
	func destroy_async() -> bool: log_.append("destroyed"); DirAccess.remove_absolute(path); return mine
