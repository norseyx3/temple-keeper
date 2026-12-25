class_name NetSession
extends Node
## The network connection for LAN play (v0.4.205). One lives at /root/NetSession for the whole
## run, so it survives scene changes. The host runs the game; watchers get snapshots.
## Port and timings are in Config (NET_PORT, NET_SNAPSHOT, NET_MAP_EVERY).

signal roster_changed
signal chat_received(who: String, text: String)
signal status_changed(text: String)
signal ping_received(who: String, at: Vector3)

static var current: NetSession

var players := {}        # peer id -> name
var my_name := "Player"
var role := ""           # "", "host" or "watch"
var _snap_t := 0.0
var _map_t := 0.0
var _game: Node          # the game being sent (host) or copied (watcher)

static func ensure(tree: SceneTree) -> NetSession:
	if current == null or not is_instance_valid(current):
		current = NetSession.new()
		current.name = "NetSession"
		tree.root.add_child.call_deferred(current)
	return current

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(func():
		status_changed.emit("Connected. Waiting for the host to start.")
		_hello.rpc_id(1, my_name))
	multiplayer.connection_failed.connect(func():
		leave()
		status_changed.emit("Couldn't connect. Check the address and that the host is waiting."))
	multiplayer.server_disconnected.connect(func():
		leave()
		status_changed.emit("The host left."))

func is_online() -> bool:
	return role != ""

func host(port := Config.NET_PORT) -> Error:
	leave()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, Config.NET_MAX_PLAYERS - 1)
	if err != OK:
		status_changed.emit("Couldn't host on port %d (is another game using it?)." % port)
		return err
	multiplayer.multiplayer_peer = peer
	role = "host"
	players = {1: my_name}
	roster_changed.emit()
	status_changed.emit("Hosting on port %d. Friends on your network join with your address: %s" % [port, ", ".join(local_addresses())])
	return OK

func join(address: String, port := Config.NET_PORT) -> Error:
	leave()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		status_changed.emit("Couldn't start connecting to %s." % address)
		return err
	multiplayer.multiplayer_peer = peer
	role = "watch"
	status_changed.emit("Connecting to %s ..." % address)
	return OK

func leave() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	role = ""
	players.clear()
	_game = null
	roster_changed.emit()

static func local_addresses() -> Array:
	return Array(IP.get_local_addresses()).filter(func(a: String):
		return a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."))

func _on_peer_connected(_id: int) -> void:
	pass   # a watcher says hello with its name

func _on_peer_disconnected(id: int) -> void:
	if multiplayer.is_server() and players.has(id):
		var who: String = players[id]
		players.erase(id)
		_roster.rpc(players)
		roster_changed.emit()
		_say_local("", "%s left." % who)

@rpc("any_peer", "reliable")
func _hello(who: String) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	players[id] = who.left(24) if who.strip_edges() != "" else "Player %d" % players.size()
	_roster.rpc(players)
	roster_changed.emit()
	_say_local("", "%s joined." % players[id])
	if _game:   # joining a game already running: go straight in
		_start.rpc_id(id, _start_params(_game))

@rpc("authority", "reliable")
func _roster(p: Dictionary) -> void:
	players = p
	roster_changed.emit()

func say(text: String) -> void:
	if text.strip_edges() == "" or not is_online():
		return
	if multiplayer.is_server():
		_chat.rpc(my_name, text)
		chat_received.emit(my_name, text)
	else:
		_chat_up.rpc_id(1, text)

@rpc("any_peer", "reliable")
func _chat_up(text: String) -> void:
	if multiplayer.is_server():
		var who: String = players.get(multiplayer.get_remote_sender_id(), "?")
		_chat.rpc(who, text.left(200))
		chat_received.emit(who, text.left(200))

@rpc("authority", "reliable")
func _chat(who: String, text: String) -> void:
	chat_received.emit(who, text)

## Alt+click (or a watcher's middle click): everyone sees a ring there (v0.4.207).
func ping(at: Vector3) -> void:
	if not is_online():
		return
	if multiplayer.is_server():
		_ping.rpc(my_name, at.x, at.z)
		ping_received.emit(my_name, Vector3(at.x, 0, at.z))
	else:
		_ping_up.rpc_id(1, at.x, at.z)

@rpc("any_peer", "reliable")
func _ping_up(x: float, z: float) -> void:
	if multiplayer.is_server():
		var who: String = players.get(multiplayer.get_remote_sender_id(), "?")
		_ping.rpc(who, x, z)
		ping_received.emit(who, Vector3(x, 0, z))

@rpc("authority", "reliable")
func _ping(who: String, x: float, z: float) -> void:
	ping_received.emit(who, Vector3(x, 0, z))

func _say_local(who: String, text: String) -> void:
	chat_received.emit(who, text)
	if multiplayer.is_server():
		_chat.rpc(who, text)

# ---------- starting and watching ----------

func _start_params(g: Node) -> Dictionary:
	var ms: GDScript = load("res://scripts/main.gd")
	return {"level": ms.level, "seed": ms.map_seed, "biome": Biomes.current, "custom": ms.custom_map}

## Host: the game has started (main.gd calls this); watchers load the same map.
func host_started(g: Node) -> void:
	_game = g
	_snap_t = 0.0
	_map_t = 0.0
	if multiplayer.multiplayer_peer and multiplayer.is_server():
		_start.rpc(_start_params(g))

@rpc("authority", "reliable")
func _start(p: Dictionary) -> void:
	var ms: GDScript = load("res://scripts/main.gd")
	ms.level = int(p["level"])
	ms.map_seed = int(p["seed"])
	ms.biome_override = str(p["biome"])
	ms.custom_map = p["custom"]
	ms.tutorial = false
	ms.net_watch = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main.tscn")

func watch_started(g: Node) -> void:
	_game = g

func _process(delta: float) -> void:
	if role != "host" or _game == null or not is_instance_valid(_game) or players.size() < 2:
		return
	_snap_t -= delta
	_map_t -= delta
	if _snap_t > 0.0:
		return
	_snap_t = Config.NET_SNAPSHOT
	var with_map := _map_t <= 0.0
	if with_map:
		_map_t = Config.NET_MAP_EVERY
	var b := NetMirror.pack(NetMirror.capture(_game, with_map))
	if with_map:
		_snapshot_reliable.rpc(b)
	else:
		_snapshot.rpc(b)

@rpc("authority", "unreliable_ordered")
func _snapshot(b: PackedByteArray) -> void:
	_take(b)

@rpc("authority", "reliable")
func _snapshot_reliable(b: PackedByteArray) -> void:
	_take(b)

func _take(b: PackedByteArray) -> void:
	if _game and is_instance_valid(_game):
		NetMirror.apply(_game, NetMirror.unpack(b))
