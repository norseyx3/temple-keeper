class_name Door
extends Node
## Playing online from a browser page, with the same words as Epic and Relay: host() -> `opened(code)`, join(code) -> `joined`, seek() for the queue.
## It knows nothing about this game and can be copied into another. Browsers talk straight to each other (WebRTC); a public PeerJS server only introduces them.
## So the people in a match can find out each other's internet address, and very strict networks can't take part.
signal opened(code: String)
signal joined
signal failed(why: String)
signal better                          # never needed here: the queue has numbered doors, and everybody knocks at the first
const ON := true                       # Hya chose this way of connecting on 2026-12-27
static var server := "wss://0.peerjs.com/peerjs"
static var ice := {"iceServers": [{"urls": ["stun:stun.l.google.com:19302"]}, {"urls": ["turn:eu-0.turn.peerjs.com:3478", "turn:us-0.turn.peerjs.com:3478"], "username": "peerjs", "credential": "peerjsp"}]}
const PATIENCE := 20.0                 # seconds to reach a host who is there
const DOORS := 8                       # how many matches of the queue may be filling at once
const BEAT := 5.0                      # seconds between signs of life to the server
var code := ""
var peer: MultiplayerPeer              # hand this to multiplayer.multiplayer_peer once opened or joined
var alone := func() -> bool: return true
var _ws: WebSocketPeer
var _me := ""                          # what the server knows us as
var _host := ""                        # whom we knock at
var _seats := 0
var _lines := {}                       # number in the match -> [their name at the server, WebRTCPeerConnection, whether they have described themselves, routes that came too early]
var _over := false
var _hosting := false
var _shut := false
var _beat := 0.0
var _said := ""                        # what the server answered last: OPEN, ID-TAKEN, EXPIRE, or "GONE" when the line to it broke

static func here() -> bool:
	if Web.ask("door").begins_with("ws://127.0.0.1"): server = Web.ask("door"); ice = {}   # tools/web_net.sh, on one computer
	return Web.here() and (ON or server.begins_with("ws://127.0.0.1")) and Web.outside()

func _knock(id: String) -> bool:       # ask for a name, and once more if the line breaks before the server has said anything
	if await _ask(id): return true
	return not _over and _said == "GONE" and await _ask(id)
func _ask(id: String) -> bool:         # ask the server for a name; false if somebody has it already or it does not answer
	_me = id; _said = ""; _ws = WebSocketPeer.new(); _ws.inbound_buffer_size = 1 << 18
	var token := str(randi())
	if _ws.connect_to_url("%s?key=peerjs&id=%s&token=%s&version=1.5.5" % [server, id.uri_encode(), token]) != OK: return false
	var until := Time.get_ticks_msec() + 9000
	while _said == "" and Time.get_ticks_msec() < until and not _over: await get_tree().process_frame
	return _said == "OPEN" and not _over
func _process(dt: float) -> void:
	if _ws == null: return
	_ws.poll(); var st := _ws.get_ready_state()
	if st == WebSocketPeer.STATE_CONNECTING: return
	while _ws and _ws.get_available_packet_count() > 0:   # before asking whether it is still open: "that name is taken" and the end of the line often come in the same moment
		var x = JSON.parse_string(_ws.get_packet().get_string_from_utf8())
		if x is Dictionary: _hear(x)
	if _ws == null: return
	if st == WebSocketPeer.STATE_CLOSED: _ws = null; _said = "GONE" if _said in ["", "OPEN"] else _said; return
	_beat -= dt; if _beat <= 0.0 and st == WebSocketPeer.STATE_OPEN: _beat = BEAT; _ws.send_text('{"type":"HEARTBEAT"}')
func _hear(x: Dictionary) -> void:     # other people's words: nothing in them is trusted to be what it should be
	var what := str(x.get("type", "")); var from := str(x.get("src", "")); var p = x.get("payload"); if not p is Dictionary: p = {}
	match what:
		"OPEN", "ID-TAKEN", "ERROR", "INVALID-KEY": _said = what
		"EXPIRE": if not _hosting and from == _host: _said = "EXPIRE"
		"OFFER":
			if not _hosting or _shut or _lines.size() >= 32: return
			var id := int(p.get("id", 0)) if p.get("id") is float else 0
			if id < 2 or _lines.has(id) or not p.get("sdp") is String: return
			if _lines.size() >= _seats - 1: _tell(from, "LEAVE", {"why": "full"}); return
			var c := _line(id, from); if c: _lines[id][2] = true; c.set_remote_description("offer", p.sdp)
		"ANSWER":
			if _hosting or from != _host or not _lines.has(1) or not p.get("sdp") is String: return
			_lines[1][1].set_remote_description("answer", p.sdp); _lines[1][2] = true
			for r in _lines[1][3]: _lines[1][1].add_ice_candidate(r[0], r[1], r[2])
			_lines[1][3] = []
		"CANDIDATE":
			for id in _lines:
				if _lines[id][0] != from or not (p.get("m") is String and p.get("i") is float and p.get("s") is String): continue
				if _lines[id][2]: _lines[id][1].add_ice_candidate(p.m, int(p.i), p.s)
				elif _lines[id][3].size() < 40: _lines[id][3].append([p.m, int(p.i), p.s])
		"LEAVE": if not _hosting and from == _host and p.get("why") == "full": _said = "FULL"
func _tell(to: String, what: String, p: Dictionary) -> void:
	if _ws and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN: _ws.send_text(JSON.stringify({"type": what, "dst": to, "payload": p}))
func _line(id: int, who: String) -> WebRTCPeerConnection:
	var c := WebRTCPeerConnection.new()
	if c.initialize(ice) != OK or peer.add_peer(c, id) != OK: return null
	_lines[id] = [who, c, false, []]
	c.session_description_created.connect(func(type: String, sdp: String): c.set_local_description(type, sdp); _tell(who, type.to_upper(), {"sdp": sdp, "id": peer.get_unique_id()}))
	c.ice_candidate_created.connect(func(m: String, i: int, s: String): _tell(who, "CANDIDATE", {"m": m, "i": i, "s": s}))
	return c
func _gone(id: int) -> void: _lines.erase(id)

const LANES := [MultiplayerPeer.TRANSFER_MODE_UNRELIABLE, MultiplayerPeer.TRANSFER_MODE_UNRELIABLE, MultiplayerPeer.TRANSFER_MODE_UNRELIABLE]   # channels 1 to 3; what must arrive goes over 0
func _open(seats: int, room: String) -> void:
	var p := WebRTCMultiplayerPeer.new(); _seats = seats; _hosting = true
	if p.create_server(LANES) != OK: _fail("This browser can't open a room."); return
	peer = p; p.peer_disconnected.connect(_gone); code = room; opened.emit(room)
func host(game: String, _who: String, seats: int) -> void:
	for tries in 4:
		var c := Epic.fresh_code()
		if await _knock(game + "-room-" + c): _open(seats, c); return
		if _over or _said != "ID-TAKEN": break
	_fail(LOST)
const LOST := "The server that introduces players can't be reached."

func join(game: String, _who: String, room: String) -> void:
	room = room.strip_edges().to_upper()
	if not await _knock("%s-guest-%d%d" % [game, randi(), randi()]): _fail(LOST); return
	if await _enter(game + "-room-" + room, room, PATIENCE): return
	_fail(Relay.WHY[1] if _said == "EXPIRE" else Relay.WHY[2] if _said == "FULL" else "The host does not answer.")
func _enter(at: String, room: String, patience: float) -> bool:   # knock at one door and wait until somebody is there
	_host = at; _said = ""; _lines = {}; _hosting = false; var p := WebRTCMultiplayerPeer.new()
	if p.create_client(randi_range(2, 0x7ffffffe), LANES) != OK: return false
	peer = p; var c := _line(1, at); if c == null: return false
	c.create_offer(); var until := Time.get_ticks_msec() + patience * 1000.0; var told := false
	while not _over:
		if not told: p.poll()          # until the game has it, nobody else turns its wheel
		if not told and _lines.has(1) and _lines[1][2]: told = true; code = room; joined.emit()   # they have answered: from here on the game waits for the connection itself
		var s := p.get_connection_status()
		if s == MultiplayerPeer.CONNECTION_CONNECTED: return true
		if _said in ["EXPIRE", "FULL"] or Time.get_ticks_msec() > until or (told and s == MultiplayerPeer.CONNECTION_DISCONNECTED): break
		await get_tree().process_frame
	if not _over: p.close(); peer = null
	return false

## The queue: its doors are numbered. Whoever can take the name of the first one is the host there; whoever can't knocks at it. When a match begins its door is given back.
func seek(game: String, _who: String, queue: String, seats: int) -> void:
	for n in DOORS:
		var at := "%s-%s-%d" % [game, queue.replace(".", "_"), n + 1]
		if await _knock(at): _open(seats, ""); return
		if _over: return
		if _said != "ID-TAKEN": _fail(LOST); return
		if not await _knock("%s-guest-%d%d" % [game, randi(), randi()]): _fail(LOST); return
		if await _enter(at, "", 12.0): return
		if _over: return
		if code != "" or _said not in ["EXPIRE", "FULL", ""]: break
	_fail("Every match is full just now.")
func shut() -> void:                   # the match begins: the name goes back, and nobody else knocks here
	if _hosting and code == "": _shut = true; if _ws: _ws.close(); _ws = null
func leave() -> void:
	if _over: return
	_over = true; if _ws: _ws.close(); _ws = null
	for l in _lines.values(): l[1].close.call_deferred()
	queue_free()
func _fail(why: String) -> void:
	if _over: return
	push_warning("Door: %s (%s)" % [why, _said]); failed.emit(why); leave()
