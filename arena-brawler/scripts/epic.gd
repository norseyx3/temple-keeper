class_name Epic
extends Node
## Playing online through Epic Online Services, with the same words as Relay: host() -> `opened(code)`, join(code) -> `joined`.
## It knows nothing about this game and can be copied into another. It needs two things, and without them the game simply does not offer it:
##   the EOSG plugin in addons/epic-online-services-godot (tools/epic_setup.sh puts it there), and the game's own ids in epic.cfg (see EPIC.md)
## Players need no account: Epic knows them by a random id kept on their computer. All traffic is sent through Epic's relays, so nobody sees anyone's address.
## The plugin is only spoken to by name, so that this file also loads where the plugin is missing.
signal opened(code: String)
signal joined
signal failed(why: String)
signal better                          # in the queue, alone: somebody else is waiting too, and we should go to them
const IDS := ["product_id", "sandbox_id", "deployment_id", "client_id", "client_secret"]
const FORCE_RELAYS := 2                # EOS.P2P.RelayControl.ForceRelays
const NO_OVERLAY := 6                  # EOS.Platform.PlatformFlags.DisableOverlay | DisableSocialOverlay
const FULL := [22, 9004]               # EOS.Result.LimitExceeded, LobbyTooManyPlayers
const PATIENCE := 20.0                 # seconds to reach a host who is there
const HOME := "res://addons/epic-online-services-godot/"
const PARTS := {"EOSGRuntime": "runtime.gd", "HPlatform": "heos/hplatform.gd", "HAuth": "heos/hauth.gd", "HP2P": "heos/hp2p.gd", "HLobbies": "heos/hlobbies.gd"}   # what the plugin would add as autoloads
const PEER := "EOSGMultiplayerPeer"
static var file := "res://epic.cfg"
static var knock := _knock             # (game, id of the host, or "" to be the host) -> a peer; the tests put their own here
var code := ""
var peer: MultiplayerPeer              # hand this to multiplayer.multiplayer_peer once opened or joined
var _lobby: Object
var _hosting := false
var _over := false
var _tidied := false
var alone := func() -> bool: return true   # is anybody with us in the queue yet?
var _shut := false
static var _dead := {}                 # rooms in the queue whose host never answered

static func ids() -> Dictionary:       # {} unless all five are filled in
	var f := ConfigFile.new(); var o := {}
	if f.load(file) != OK: return {}
	for k in IDS: o[k] = str(f.get_value("epic", k, "")).strip_edges(); if o[k] == "": return {}
	return o
static func _part(what: String) -> Node: return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(what)
static func here() -> bool: return (ClassDB.class_exists(PEER) or knock != _knock) and not ids().is_empty()

static func _knock(game: String, host_id: String) -> MultiplayerPeer:
	var p: MultiplayerPeer = ClassDB.instantiate(PEER)
	return p if (p.create_server(game) if host_id == "" else p.create_client(game, host_id)) == OK else null

static func fresh_code() -> String:
	var s := ""; var c := Crypto.new()
	while s.length() < 5: var b := c.generate_random_bytes(1)[0]; if b < 240: s += Relay.LETTERS[b % 20]
	return s

func _ready_up(who: String) -> bool:   # start Epic's part once, then sign in without an account
	for p in PARTS:
		if _part(p) == null: var n: Node = load(HOME + PARTS[p]).new(); n.name = p; get_tree().root.add_child.call_deferred(n)
	await get_tree().process_frame
	var plat := _part("HPlatform"); var auth := _part("HAuth")
	if not plat.is_ready():
		var creds: Object = load(plat.get_script().resource_path.get_base_dir() + "/hcredentials.gd").new(); var own := ids()
		for k in IDS: creds.set(k, own[k])
		creds.product_name = str(ProjectSettings.get_setting("application/config/name")); creds.product_version = str(ProjectSettings.get_setting("application/config/version", "1.0"))
		plat.flags = NO_OVERLAY
		if not await plat.setup_eos_async(creds): _fail("Epic's service could not be started.", plat); return false
	if not auth.is_logged_in() and not await auth.login_anonymous_async(who): _fail("Epic's service can't be reached. Are you online?", auth); return false
	if not _part("HP2P").set_relay_control(FORCE_RELAYS): _fail("Epic's relays are not available.", _part("HP2P")); return false
	return not _over

func host(game: String, who: String, seats: int) -> void:
	if await _ready_up(who): await _open(game, seats, "")
	else: _tidy()
func _open(game: String, seats: int, queue: String) -> void:
	_hosting = true; var lobbies := _part("HLobbies"); var c := fresh_code(); var marks := {"CODE": c}
	if queue: marks["QUEUE"] = queue
	_lobby = await lobbies.create_lobby_async({"bucket_id": game, "max_players": seats, "presence_enabled": false, "allow_host_migration": false, "allow_invites": false, "attributes": marks})
	if _lobby == null: _fail("Epic could not open a room.", lobbies); return
	if _over: _tidy(); return
	var p: MultiplayerPeer = knock.call(game, "")
	if p == null: _fail("Epic could not open a room."); return
	peer = p; code = c; opened.emit(c)

func join(game: String, who: String, room: String) -> void:
	room = room.strip_edges().to_upper()
	if not await _ready_up(who): _tidy(); return
	var lobbies := _part("HLobbies")
	var all: Array = await lobbies.search_by_attribute_async([{"key": "bucket", "value": game}, {"key": "CODE", "value": room}])
	if _over: _tidy(); return
	if int(lobbies.last_result) != 0: _fail("Epic's service does not answer.", lobbies); return
	all = all.filter(func(l): return l.owner_product_user_id != "")
	if all.is_empty(): _fail(Relay.WHY[1]); return
	var mine: String = _part("HAuth").product_user_id
	if all[0].owner_product_user_id == mine: _fail("That room was opened on this computer. Epic needs a second one to join it."); return
	await _enter(all[0], game, room)
func _enter(l: Object, game: String, room: String, patience := PATIENCE) -> void:
	var lobbies := _part("HLobbies"); var until := Time.get_ticks_msec() + patience * 1000.0
	_lobby = await lobbies.join_async(l)
	if _lobby == null: _fail(Relay.WHY[2] if int(lobbies.last_result) in FULL else "Epic would not let you into that room.", lobbies); return
	if _over: _tidy(); return
	var p: MultiplayerPeer = knock.call(game, _lobby.owner_product_user_id)
	if p == null: _fail("The connection could not be opened."); return
	peer = p; code = room; joined.emit()
	while p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING:
		if _over: return
		if Time.get_ticks_msec() > until: _dead[_lobby.lobby_id] = true; _fail("The host does not answer."); return
		await get_tree().create_timer(0.25).timeout

## The queue: into the oldest room that waits for players, or open one. `queue` names what is played and by which version.
func seek(game: String, who: String, queue: String, seats: int) -> void:
	if not await _ready_up(who): _tidy(); return
	var all: Array = await _waiting(game, queue)
	if _over: _tidy(); return
	if int(_part("HLobbies").last_result) != 0: _fail("Epic's service does not answer.", _part("HLobbies")); return
	if all: await _enter(all[0], game, "", 9.0); return
	await _open(game, seats, queue)
	while not _over and not _shut:     # two may have opened a room at the same moment: the later one goes over to the other
		await get_tree().create_timer(randf_range(4.0, 7.0)).timeout
		if _over or _shut or not alone.call(): continue
		all = await _waiting(game, queue)
		if _over or _shut or _lobby == null: return
		if all and all[0].lobby_id < _lobby.lobby_id and alone.call(): better.emit(); return
func _waiting(game: String, queue: String) -> Array:
	var mine: String = _part("HAuth").product_user_id
	var l: Array = await _part("HLobbies").search_by_attribute_async([{"key": "bucket", "value": game}, {"key": "QUEUE", "value": queue}])
	l = l.filter(func(x): return x.owner_product_user_id != "" and x.owner_product_user_id != mine and x.available_slots > 0 and not _dead.has(x.lobby_id))
	l.sort_custom(func(a, b): return a.lobby_id < b.lobby_id); return l
func shut() -> void:                   # the match begins: nobody else may find this room in the queue
	if _shut or not _hosting or _lobby == null: return
	_shut = true
	if _lobby.get_attribute_value("QUEUE", "") != "": _lobby.set_attribute("QUEUE", "-"); await _lobby.update_async()

func leave() -> void: _over = true; if _lobby or code: _tidy()   # the peer is closed by whoever uses it; a step still under way tidies up when it ends
func _fail(why: String, by: Object = null) -> void:
	if by: push_warning("Epic: %s (result %d)" % [why, int(by.last_result)])
	if not _over: _over = true; failed.emit(why)
	_tidy()
func _tidy() -> void:
	if _tidied: return
	_tidied = true; var l := _lobby; _lobby = null
	if l and is_instance_valid(l): await (l.destroy_async() if _hosting else l.leave_async())
	queue_free()
