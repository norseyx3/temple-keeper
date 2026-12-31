class_name Net
extends Node
## Playing together. One player hosts: their game runs the whole match, bots included. Everyone else sends what they
## press and is shown the result: where everybody is (snapshots, 30 a second) and what happened (events).
## A guest's own walking runs at once on their own screen and is put right if the host disagrees.
const PORT := 24547
const RELAY := ""                      # the address of the game's own relay (relay/server.py), once there is one: then everybody can host online with a room code
const FIND := 24548                    # hosts call out on this port so friends on the same network see them
const MOST := 6
const PICK := 45.0                     # seconds to choose a champion before a match
const FILL := 25.0                     # once two people are in the queue, how long it waits for more before bots take the empty places
const DELAY := 5.0                     # ticks that everyone else is shown late, so they move smoothly
const STATUS := ["stun", "sleep", "charm", "lure", "fear", "root", "slow", "silence", "ink", "wither", "burn", "rot", "venom", "shove", "haste", "shield", "regen", "steady", "fury", "ghost", "hide", "ambush", "aegis", "counter", "block", "styx", "hunt", "prophecy", "bleed", "pair", "watch", "brittle", "pact", "blind", "glide", "reborn", "lift", "chance"]
const INK := ["", "flowers", "ink", "vapour", "xibalba", "moon", "bulb", "decoy", "pool", "cloud", "mist", "wall", "bats", "nest", "blade", "turret", "web", "webbing", "fire", "sand", "rainbow", "slag", "flower_war", "ten_suns", "dragons", "storm", "courses", "walpurgis", "roads", "triple", "ice", "drift", "snowfall", "drip", "forest", "river", "current", "spring", "hut", "boil", "stones", "stonearmy", "barley", "hill", "hills", "ride", "scorpion", "doll", "hoard", "embers", "hearth", "packs", "market", "snare", "hours", "ages", "epic", "lake", "fold", "maelstrom", "moonpool", "styx", "towel", "venom", "grave", "wind", "thunderhead", "seidr", "inkwell", "mortar", "sandstorm", "cellar", "forge", "noonday", "firstlight", "bed", "garland", "thaw", "vapours", "tartarus", "jorm", "henge", "swordstone", "roundtable", "grail", "camlann", "avalonmist", "valley", "courtbanner", "camelot", "paddy", "fieldrain", "terraces", "ford", "vats", "ivybed", "bacchanal", "uruk", "springdraft", "flowerstorm", "antinoopolis", "salmacis", "onebody", "nectarpool", "aquarius", "seerstaff", "sevengates"]
const KINDS := ["", "dash", "leap", "blink"]
const SURE := ["cast", "loose", "cancel", "fall", "rise", "orb", "altar", "round", "count", "closing", "won", "done", "mark", "reborn", "change"]   # these must arrive; sounds, sparks and numbers may get lost
enum {OFF, HOST, GUEST}

signal changed                         # the lobby looks different
signal said(text: String)
signal left(why: String)

static var role := OFF
var main: Node
var sim: Sim
var people := {}                       # peer id -> {name, team, hero}
const PLAIN := {"size": 3, "diff": 1, "map": "", "boons": true, "shared": false}   # what the queue plays
var rules := PLAIN.duplicate()
var stage := "lobby"                   # lobby or queue, then pick (choosing champions), intro (everyone is shown) and match
var left_t := 0.0                      # seconds left of it, where it has an end
var queue := ""                        # "casual" while we are in the queue or in a match that came from it
var ticket := 0                        # two who wait alone on the same network: the lower number stays, the other comes over
var hunt := 0.0
var hopeless := false                  # the last failure was the service itself, so asking again at once is no use
var plan := []                         # the match that begins once everyone has been shown
var running := false                   # is the host in a match?
var tick := 0
# host side
var seats := {}                        # peer id -> index of their champion
var inbox := {}                        # peer id -> inputs not used yet
var heard := {}                        # peer id -> number of the newest input received
var ack := {}                          # peer id -> number of the last input used
var told := {}                         # peer id -> the round whose boons they were offered
var had: Array = []                    # how many boons each champion had
var loose: Array = []
# guest side
var me := 0
var seq := 0
var past: Array = []                   # [seq, move, aim, press, hold, cancel]
var snaps: Array = []
var due: Array = []                    # [tick, event, ticks waited]
var clock := 0.0
var shown_at := -1
var own := {}
var shown_early := {}                 # what our own champion has already begun on this screen: "cast space" -> when
var combo := 0; var combo_t := 0.0    # and which blow of the chain comes next
var off_by := 0.0                      # how far the last correction moved us, for the tests
var got := 0                           # bytes received
var line: Relay                        # the way through our own relay, when playing online
var epic: Node                         # or the way through Epic's, or straight between two browsers (Door)
var room := ""                         # its code
var call_out: PacketPeerUDP
var call_t := 0.0
var ear: PacketPeerUDP
var found := {}                        # address -> [name, people, version, seconds left]

func _ready() -> void:
	multiplayer.peer_disconnected.connect(_gone)
	multiplayer.connected_to_server.connect(func(): hello.rpc_id(1, main.VERSION, Settings.name, Settings.hero, queue); carry.rpc_id(1, Runes.fair(Settings.runes)))
	multiplayer.connection_failed.connect(func(): stop(); left.emit("Nobody answered at that address."))
	multiplayer.server_disconnected.connect(func(): stop(); left.emit("The host has left."))

# ---------------------------------------------------------------- coming and going
static func far() -> bool: return Epic.here() or Door.here()       # by a service, with nothing to set up
static func online() -> bool: return far() or relay() != ""   # can this copy play over the internet with a room code?
static func relay() -> String: return Settings.relay.strip_edges() if Settings.relay.strip_edges() else RELAY

func seek() -> void:                   # the casual queue: into a game that waits for players, or open one and wait in it
	stop(); queue = "casual"; stage = "queue"; hopeless = false; ticket = 1 + randi() % 1000000000
	if far(): _by_epic(""); return
	listen(true); hunt = 1.6; changed.emit()
func _hunt(dt: float) -> void:         # the same without Epic: on this network only
	var others := found.keys().filter(func(a): return found[a][4] > 0 and found[a][2] == main.VERSION and found[a][1] < MOST and found[a][4] != ticket)
	if role == HOST:
		others = others.filter(func(a): return found[a][4] < ticket)
		if people.size() == 1 and others: _over_to(others[0])
		return
	hunt -= dt
	if others: _over_to(others[0])
	elif hunt <= 0.0:
		var t := ticket
		if host(): queue = "casual"; stage = "queue"; ticket = t; rules = PLAIN.duplicate(); left_t = FILL; listen(true); changed.emit()
		else: _over_to("127.0.0.1")    # another copy on this computer has the door: it may be waiting too
func _over_to(address: String) -> void:
	if join(address): queue = "casual"; stage = "queue"

func host(port := PORT, online := false) -> bool:
	stop()
	if online and far(): _by_epic(""); return true
	var p := ENetMultiplayerPeer.new()
	if p.create_server(port, MOST - 1) != OK: return false
	multiplayer.multiplayer_peer = p; role = HOST; listen(false)
	_first()
	call_out = PacketPeerUDP.new(); call_out.set_broadcast_enabled(true); call_out.set_dest_address("255.255.255.255", FIND)
	if online:
		line = Relay.new(); add_child(line); line.opened.connect(func(c): room = c; changed.emit()); line.host(relay(), "hubris", port, MOST - 1)
		line.failed.connect(func(why): room = "-"; line = null; said.emit(why + " Friends on your own network can still join.")); line.closed.connect(func(why): room = "-"; line = null; said.emit(why))
	changed.emit(); return true

func join(address: String) -> bool:
	stop()
	var port := PORT; address = address.strip_edges()
	if address.count(":") == 1: port = int(address.get_slice(":", 1)); address = address.get_slice(":", 0)
	if address == "": return false
	if Relay.is_code(address):
		if far(): _by_epic(address); return true
		if relay() == "": return false
		line = Relay.new(); add_child(line); role = GUEST; listen(false)
		line.failed.connect(func(why): stop(); left.emit(why)); line.closed.connect(func(why): stop(); left.emit(why))
		line.joined.connect(_through)
		line.join(relay(), "hubris", address); return true
	var p := ENetMultiplayerPeer.new()
	if p.create_client(address, port) != OK: return false
	multiplayer.multiplayer_peer = p; role = GUEST; listen(false); return true

func _through(port: int) -> void:      # we are in the room: the host is now reached at a door on this computer
	room = line.code; var p := ENetMultiplayerPeer.new()
	if p.create_client("127.0.0.1", port) == OK: multiplayer.multiplayer_peer = p
	else: stop(); left.emit("The connection could not be opened.")

func _by_epic(code: String) -> void:   # everything goes through Epic's relay: "" opens a room or goes into the queue, a code enters a room
	epic = Epic.new() if Epic.here() else Door.new(); add_child(epic); listen(false); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); role = GUEST if code else OFF if queue else HOST
	var it := epic
	epic.failed.connect(func(why): if it == epic: hopeless = it.peer == null; stop(); left.emit(why))
	epic.joined.connect(func(): role = GUEST; room = epic.code; multiplayer.multiplayer_peer = epic.peer)
	epic.opened.connect(func(c): role = HOST; room = c; _first(); left_t = FILL; multiplayer.multiplayer_peer = epic.peer; changed.emit())
	epic.better.connect(func(): if it == epic and _alone(): seek())
	if code: epic.join("hubris", clean(Settings.name), code)
	elif queue: rules = PLAIN.duplicate(); epic.alone = _alone; epic.seek("hubris", clean(Settings.name), "%s-%s" % [queue, main.VERSION], MOST); changed.emit()
	else: _first(); epic.host("hubris", clean(Settings.name), MOST); changed.emit()
func _alone() -> bool: return people.size() == 1 and stage == "queue"
func _first() -> void: people = {1: {"name": clean(Settings.name), "team": 0, "hero": Settings.hero, "runes": Runes.fair(Settings.runes), "locked": false}}

func stop() -> void:
	if role != OFF and multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	if line: line.leave(); line = null
	if epic: epic.leave(); epic = null
	room = ""; role = OFF; people = {}; running = false; call_out = null; stage = "lobby"; left_t = 0.0; queue = ""; plan = []; detach()

static func clean(who: String) -> String: who = who.strip_edges().left(16); return who if who and who != "You" else "Player"
static func addresses() -> Array:
	return Array(IP.get_local_addresses()).filter(func(a): return a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("100.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)))

func listen(on: bool) -> void:         # hear hosts on this network
	found = {}
	if ear: ear.close()
	ear = null
	if on: ear = PacketPeerUDP.new(); if ear.bind(FIND) != OK: ear = null

func _process(dt: float) -> void:
	call_t -= dt; left_t = maxf(0.0, left_t - dt)
	if role == HOST: _run(dt)
	if role == HOST and call_out and call_t <= 0.0 and (queue == "" or stage == "queue"): call_t = 1.0; call_out.put_packet(var_to_bytes(["hubris", main.VERSION, people[1].name, people.size()] + ([ticket] if queue else [])))
	if queue and stage == "queue" and epic == null and role != GUEST and ticket: _hunt(dt)
	if ear == null: return
	var was := found.size()
	for a in found.keys(): found[a][3] -= dt; if found[a][3] <= 0.0: found.erase(a)
	while ear.get_available_packet_count() > 0:
		var b := ear.get_packet(); if b.size() > 400: continue
		var x = bytes_to_var(b)
		if x is Array and x.size() in [4, 5] and x[0] is String and x[0] == "hubris" and found.size() < 8: found[ear.get_packet_ip()] = [clean(str(x[2])), int(x[3]) if x[3] is int else 1, str(x[1]).left(12), 4.0, int(x[4]) if x.size() == 5 and x[4] is int else 0]
	if found.size() != was: changed.emit()

func _run(dt: float) -> void:          # the host's clock, from the queue to the first round
	if stage == "queue":
		if people.size() < 2: left_t = FILL
		elif people.size() >= MOST or left_t <= 0.0: pick()
	elif stage == "pick" and left_t <= 0.0: start()
	elif stage == "intro" and left_t <= 0.0: _begin()

func _gone(id: int) -> void:
	if role != HOST: return
	if stage == "intro" and seats.has(id): plan[0][seats[id]][2] = Heroes.DATA[plan[0][seats[id]][0]].name; seats.erase(id)
	var who: Dictionary = people.get(id, {}); people.erase(id)
	if sim and seats.has(id):          # a bot takes over
		var b := sim.bodies[seats[id]]; seats.erase(id); b.human = false; b.cmd.hold = 0; b.cmd.move = Vector2.ZERO
		main.brains.append(Brain.new(b, sim, rules.diff)); _note.call_deferred("%s has left. A bot takes over" % who.get("name", "Someone"))
	_tell_lobby.call_deferred()

func _note(t: String) -> void:
	if main.hud: main.hud.notice(t, Look.CREAM)
	for p in seats: if p != 1: say.rpc_id(p, t)

@rpc("any_peer", "call_remote", "reliable")
func hello(version: String, who: String, hero: String, wants := "") -> void:
	if role != HOST: return
	var id := multiplayer.get_remote_sender_id()
	if version != main.VERSION: refuse.rpc_id(id, "The host plays version %s and you have %s. Both need the same one." % [main.VERSION, version.left(12)]); return
	if wants != queue or queue and stage != "queue": refuse.rpc_id(id, "That match has already begun." if queue else "That game is only for friends."); return
	if people.has(id): return
	if people.size() >= MOST: refuse.rpc_id(id, "That game is full."); return
	var n := [0, 0]
	for p in people.values(): n[p.team] += 1
	for t in ([1, 0] if n[1] <= n[0] else [0, 1]):
		for h in [hero] + Heroes.ORDER: if not people.has(id) and fits(id, t, h): people[id] = {"name": clean(who), "team": t, "hero": h, "locked": false}
	if stage == "queue": left_t = FILL if people.size() == 2 else maxf(left_t, 10.0)
	_tell_lobby()
@rpc("any_peer", "call_remote", "reliable")
func carry(runes: Array) -> void:   # which runes they wear
	var id := multiplayer.get_remote_sender_id()
	if role == HOST and people.has(id): people[id].runes = Runes.fair(runes)
func wear() -> void:                # from this player's own rune page
	if role == HOST: people[1].runes = Runes.fair(Settings.runes)
	elif role != OFF: carry.rpc_id(1, Runes.fair(Settings.runes))
@rpc("authority", "call_remote", "reliable")
func refuse(why: String) -> void: stop.call_deferred(); left.emit.call_deferred(why)

func fits(id: int, team: int, hero: String) -> bool:   # three to a side, and what a friend has locked in is taken
	if not Heroes.DATA.has(hero) or not team in [0, 1]: return false
	var on := people.keys().filter(func(p): return p != id and people[p].team == team)
	return on.size() < 3 and not on.any(func(p): return people[p].hero == hero and people[p].get("locked", false))

func ask(team: int, hero: String) -> void:   # from this player's own buttons
	if role == HOST: _seat(1, team, hero)
	else: asked.rpc_id(1, team, hero)
@rpc("any_peer", "call_remote", "reliable")
func asked(team: int, hero: String) -> void: if role == HOST: _seat(multiplayer.get_remote_sender_id(), team, hero)
func _seat(id: int, team: int, hero: String) -> void:
	if not people.has(id) or stage != "lobby": return
	if not fits(id, team, hero):
		var t := "That side is full."
		if id == 1: said.emit(t)
		else: say.rpc_id(id, t)
		return
	people[id].team = team; people[id].hero = hero; _tell_lobby()
func set_rule(k: String, v) -> void: rules[k] = v; _tell_lobby()

func pick() -> void:                   # host only: everyone chooses a champion now
	stage = "pick"; left_t = PICK
	if epic: epic.shut()
	for p in people.values(): p.locked = false
	_tell_lobby()
func choose_hero(hero: String, lock: bool) -> void:   # from this player's own buttons
	if role == HOST: _chosen(1, hero, lock)
	else: chosen.rpc_id(1, hero, lock)
@rpc("any_peer", "call_remote", "reliable")
func chosen(hero: String, lock: bool) -> void: if role == HOST: _chosen(multiplayer.get_remote_sender_id(), hero, lock)
func _chosen(id: int, hero: String, lock: bool) -> void:
	if stage != "pick" or not people.has(id) or people[id].locked or not fits(id, people[id].team, hero): return
	people[id].hero = hero; people[id].locked = lock
	if people.values().all(func(p): return p.locked): left_t = minf(left_t, 1.6)
	_tell_lobby()

func _tell_lobby() -> void:
	if role != HOST: return
	for p in people: if p != 1: lobby.rpc_id(p, seen_by(p), rules, running, stage, left_t)
	changed.emit()
func seen_by(id: int) -> Dictionary:   # nobody learns what the other side is choosing before the match shows it
	if stage != "pick": return people
	var o := people.duplicate(true); for p in o: if o[p].team != people[id].team: o[p].hero = ""; o[p].erase("runes")
	return o
@rpc("authority", "call_remote", "reliable")
func lobby(p: Dictionary, r: Dictionary, on: bool, st: String, secs: float) -> void: people = p; rules = r; running = on; stage = st; left_t = secs; changed.emit()
@rpc("authority", "call_remote", "reliable")
func say(t: String) -> void: said.emit(t)

# ---------------------------------------------------------------- a match begins
func start() -> void:   # host only: who plays whom, then everybody is shown it
	for p in people:    # whoever was still thinking gets what they were looking at, or somebody like it
		if not people[p].locked and not fits(p, people[p].team, people[p].hero): var l := Heroes.ORDER.filter(func(h): return Heroes.part(h) == Heroes.part(people[p].hero) and fits(p, people[p].team, h)); people[p].hero = l.pick_random()
		people[p].locked = true
	var roster := []; seats = {}; var size: int = rules.size
	for t in 2: size = maxi(size, people.values().filter(func(p): return p.team == t).size())
	for t in 2:
		var used := []; var roles: Array = Heroes.PLAN.duplicate(); roles.shuffle()
		for p in people:
			if people[p].team == t: seats[p] = roster.size(); roster.append([people[p].hero, t, people[p].name, people[p].get("runes", [])]); used.append(people[p].hero); roles.erase(Heroes.part(people[p].hero))
		for i in size - used.size():
			var pool := Heroes.ORDER.filter(func(h): return not h in used and (roles.is_empty() or Heroes.part(h) == roles[0])); roles.pop_front()
			var h: String = pool.pick_random(); used.append(h); roster.append([h, t, Heroes.DATA[h].name])
	var maps := MapData.ALL.keys(); var map: String = rules.map if rules.map in maps else maps.pick_random()
	plan = [roster, map]; stage = "intro"; left_t = Versus.LASTS; _tell_lobby()
	main.muster(roster, seats[1], map)
	for p in seats: if p != 1: shown_all.rpc_id(p, roster, seats[p], map)
@rpc("authority", "call_remote", "reliable")
func shown_all(roster: Array, mine: int, map: String) -> void: main.muster(roster, mine, map)
func _begin() -> void:
	running = true; stage = "match"; var roster: Array = plan[0]; var map: String = plan[1]
	main.begin_net(roster, seats[1], map, rules.boons, rules.diff, seats.values(), rules.shared)
	for p in seats: if p != 1: go.rpc_id(p, roster, seats[p], map, [], rules.shared)
	_tell_lobby()

func enter() -> void: want_in.rpc_id(1)
@rpc("any_peer", "call_remote", "reliable")
func want_in() -> void:   # joining a match already under way: take over a bot
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or sim == null or not people.has(id) or seats.has(id): return
	var free := sim.bodies.filter(func(b): return not b.human)
	if free.is_empty(): say.rpc_id(id, "Every place in this match is taken. Wait for the next one."); return
	free.sort_custom(func(a, _b): return a.team == people[id].team)
	var b: Body = free[0]; seats[id] = b.id; b.human = true; b.name = people[id].name; _fresh_seat(id)
	main.brains = main.brains.filter(func(x): return x.b != b)
	go.rpc_id(id, sim.bodies.map(func(o): return [o.hero, o.team, o.name, o.runes]), b.id, sim.map.id, sim.bodies.map(func(o): return o.boons), sim.shared)
	for p in seats: if p != 1: happened.rpc_id(p, tick, var_to_bytes([["who", b.id, b.name]]))
	_note("%s joins the fight as %s" % [b.name, b.d.name])

@rpc("authority", "call_remote", "reliable")
func go(roster: Array, mine: int, map: String, boons: Array, shared: bool) -> void:
	main.begin_net(roster, mine, map, true, 1, [], shared)
	for i in boons.size(): for n in boons[i]: _boon(sim.bodies[i], n)

func attach(s: Sim, mine: int) -> void:
	sim = s; me = mine; tick = 0; loose = []; had = s.bodies.map(func(_b): return 0); told = {}
	for p in seats: _fresh_seat(p)
	seq = 0; past = []; snaps = []; due = []; clock = 0.0; shown_at = -1; own = {}; got = 0
func _fresh_seat(p: int) -> void: inbox[p] = []; heard[p] = 0; ack[p] = 0; told.erase(p)
func detach() -> void: sim = null; seats = {}; snaps = []; past = []; due = []

func finish() -> void:   # the host takes everyone back to the lobby
	running = false; stage = "lobby"; detach(); back.rpc(); for p in people.values(): p.locked = false
	_tell_lobby()
@rpc("authority", "call_remote", "reliable")
func back() -> void: detach(); main.lobby()

# ---------------------------------------------------------------- the host, before and after each tick of the rules
func host_before() -> void:
	for p in seats:
		if p == 1: continue
		var q: Array = inbox[p]; var c: Dictionary = sim.bodies[seats[p]].cmd
		for i in (2 if q.size() > 4 else 1):   # catch up when they pile up
			if q.is_empty(): break
			var x: Array = q.pop_front(); ack[p] = x[0]; c.move = x[1]; c.aim = x[2]; c.press = int(c.press) | x[3]; c.hold = x[4]; c.cancel = c.cancel or x[5]

func host_after() -> void:
	tick += 1
	var sure := []
	for e in sim.ev:
		if e[0] == "done": sure.append(["tally", _tallies()])
		if e[0] in SURE: sure.append(e)
		elif e[0] in ["snd", "fx", "num", "swing"] and loose.size() < 160: loose.append(e)
	for b in sim.bodies: while had[b.id] < b.boons.size(): sure.append(["boon", b.id, b.boons[had[b.id]]]); had[b.id] += 1
	if seats.size() < 2: loose.clear(); return
	if sure: for p in seats: if p != 1: var l := _for(p, sure); if l: happened.rpc_id(p, tick, var_to_bytes(l))
	if sim.state == Sim.BOON:
		for p in seats:
			var b := sim.bodies[seats[p]]
			if p != 1 and b.offer and told.get(p, -1) != sim.round_n: told[p] = sim.round_n; happened.rpc_id(p, tick, var_to_bytes([["offer", b.offer.map(func(x): return x.name)]]))
	if tick % 2: return
	var few := []; var size := 0       # packets small enough to travel in one piece
	for e in loose:
		var n := var_to_bytes(e).size()
		if size + n > 1100: _show(few); few = []; size = 0
		few.append(e); size += n
	if few: _show(few)
	loose.clear()
	for p in seats: if p != 1: snap.rpc_id(p, _snap(sim.bodies[seats[p]]), _own(sim.bodies[seats[p]], ack[p]))
	if tick % 40 == 0: _show([["tally", _tallies()]])
const WIDE := 0.45                     # guests are told a little more than they see, or foes would pop up late when they turn
func _for(p: int, l: Array) -> Array: return l.map(func(e): return sim.noticed(sim.bodies[seats[p]], e, WIDE)).filter(func(e): return e != null)
func _show(few: Array) -> void: for p in seats: if p != 1: var l := _for(p, few); if l: shown.rpc_id(p, tick, var_to_bytes(l))
func _tallies() -> Array: return sim.bodies.map(func(b): return b.tally.values())

static func _put2(s: StreamPeerBuffer, v: Vector2) -> void: s.put_half(v.x); s.put_half(v.y)
static func _get2(s: StreamPeerBuffer) -> Vector2: var x := s.get_half(); return Vector2(x, s.get_half())

static func _put_body(s: StreamPeerBuffer, b: Body) -> void:
	s.put_float(b.pos.x); s.put_float(b.pos.y); s.put_half(b.face.angle()); _put2(s, b.vel); s.put_half(b.hp); s.put_half(b.cap); s.put_half(b.max_hp); s.put_half(b.energy); s.put_u8(int(b.alive))
	s.put_8(Body.SLOTS.find(b.cast.get("slot", "")))
	if b.cast: s.put_half(b.cast.t); s.put_half(b.cast.all)
	var k: int = maxi(0, KINDS.find(b.move.get("kind", ""))); s.put_u8(k)
	if k == 1: s.put_half(b.move.dir.angle()); s.put_half(b.move.left); s.put_half(b.move.a.get("speed", 16.0)); s.put_u8(int(b.move.get("safe", false)))
	elif k > 1: _put2(s, b.move.from); _put2(s, b.move.to); s.put_half(b.move.t); s.put_half(b.move.all)
	var mask := 0
	for i in STATUS.size(): if b.st.has(STATUS[i]): mask |= 1 << i
	s.put_u64(mask)
	for n in STATUS: if b.st.has(n): var x: Dictionary = b.st[n]; s.put_half(x.t); s.put_half(x.p); s.put_half(x.all); s.put_u8(x.by); _put2(s, x.at)
static func _get_body(s: StreamPeerBuffer) -> Dictionary:
	var x := s.get_float(); var o := {"pos": Vector2(x, s.get_float()), "face": Vector2.from_angle(s.get_half()), "vel": _get2(s), "hp": s.get_half(), "cap": s.get_half(), "max_hp": s.get_half(), "energy": s.get_half(), "alive": s.get_u8() > 0, "cast": {}, "move": {}, "st": {}}
	var c := s.get_8()
	if c >= 0: o.cast = {"slot": Body.SLOTS[c], "t": s.get_half(), "all": s.get_half()}
	var k := s.get_u8()
	if k == 1: o.move = {"kind": "dash", "dir": Vector2.from_angle(s.get_half()), "left": s.get_half(), "a": {"speed": s.get_half()}, "safe": s.get_u8() > 0}
	elif k > 1: o.move = {"kind": KINDS[k], "from": _get2(s), "to": _get2(s), "t": s.get_half(), "all": s.get_half(), "a": {}}
	var mask := s.get_u64()
	for i in STATUS.size(): if mask & (1 << i): o.st[STATUS[i]] = {"t": s.get_half(), "p": s.get_half(), "all": s.get_half(), "by": s.get_u8(), "at": _get2(s)}
	return o

func _snap(who: Body) -> PackedByteArray:   # what this one may know: foes out of sight are left out
	var s := StreamPeerBuffer.new()
	s.put_u32(tick); s.put_u8(sim.state); s.put_float(sim.clock); s.put_u8(sim.round_n); s.put_u8(sim.score[0]); s.put_u8(sim.score[1]); s.put_half(sim.ring); s.put_half(sim.orb.hp); s.put_half(sim.orb.t)
	for c in sim.cups: s.put_half(c.t)
	for a in sim.altars: s.put_half(a.t); s.put_half(a.k); s.put_8(a.by)
	for b in sim.bodies:
		var on := sim.shown(who, b, WIDE); s.put_u8(int(on))
		if on: _put_body(s, b)
		else: s.put_u8(int(b.alive))
	var l := sim.shots.filter(func(x): return x.team == who.team or sim.lit(who, x.pos, 0.6, WIDE)).slice(0, 60); s.put_u8(l.size())
	for x in l: s.put_u32(x.id); s.put_u8(maxi(0, Art.SHOTS.find(x.look))); _put2(s, x.pos); s.put_half(x.dir.angle()); s.put_u8(x.team); s.put_u8(x.by); s.put_half(x.rad)
	var g := sim.zones.filter(func(z): return not sim.secret(who, z) or sim.lit(who, z.pos, 0.6, WIDE)).slice(0, 40); s.put_u8(g.size())
	for z in g: s.put_u32(z.id); s.put_u8(z.by); s.put_u8(z.team); _put2(s, z.pos); s.put_half(z.rad); s.put_half(z.delay); s.put_half(z.wait); s.put_half(z.side.angle()); s.put_u8(maxi(0, INK.find(z.a.get("look", "")))); s.put_u8(int(z.a.get("trap", false)) | int(z.a.get("seed", false)) << 1); s.put_u16(z.a.get("n", 0))
	return s.data_array
func _own(b: Body, last: int) -> PackedByteArray:
	var s := StreamPeerBuffer.new(); s.put_u32(last)
	for x in Body.SLOTS: s.put_half(b.cd[x])
	s.put_u8(int(b.seed_at != Vector2.INF)); s.put_half((b.poke - b.pos).angle()); s.put_half(b.poke_t); s.put_8(b.watch)
	s.put_half(b.rest); s.put_8(Body.SLOTS.find(b.want)); s.put_half(maxf(b.want_t, 0.0))
	return s.data_array

@rpc("any_peer", "call_remote", "unreliable", 3)
func press(b: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or sim == null or not seats.has(id) or b.size() < 1 or b.size() > 200: return
	var s := StreamPeerBuffer.new(); s.data_array = b; var n := s.get_u8()
	if b.size() != 1 + n * 17: return
	for i in n:
		var q := s.get_u32(); var mv := _get2(s); var aim := _get2(s); var pr := s.get_u16(); var ho := s.get_u16(); var ca := s.get_u8() > 0
		if not mv.is_finite() or not aim.is_finite(): return
		if q > heard[id] and inbox[id].size() < 20: heard[id] = q; inbox[id].append([q, mv.limit_length(1.0), aim.limit_length(200.0), pr & 1023, ho & 511, ca])
@rpc("any_peer", "call_remote", "reliable")
func took(i: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role == HOST and sim and seats.has(id): sim.choose(sim.bodies[seats[id]], i)

# ---------------------------------------------------------------- a guest
func choose(i: int) -> void:
	if role != GUEST: sim.choose(sim.bodies[me], i); return
	sim.bodies[me].offer = []; took.rpc_id(1, i)

@rpc("authority", "call_remote", "reliable")
func happened(t: int, b: PackedByteArray) -> void:
	got += b.size()
	for e in bytes_to_var(b): due.append([0 if e[0] in ["cast", "loose", "cancel"] and e[1] == me or e[0] in ["offer", "who"] else t, e, 0])
@rpc("authority", "call_remote", "unreliable", 2)
func shown(t: int, b: PackedByteArray) -> void:
	got += b.size()
	for e in bytes_to_var(b): due.append([t, e, 0])
@rpc("authority", "call_remote", "unreliable", 1)
func snap(b: PackedByteArray, mine: PackedByteArray) -> void:
	got += b.size() + mine.size()
	if sim == null: return
	if snaps:                          # one that was overtaken on the way is no use, but one from far back means that the host has begun again
		var late: int = snaps[-1].tick - b.decode_u32(0)
		if late >= 0 and late < 120: return
		if late > 0: snaps = []
	var s := StreamPeerBuffer.new(); s.data_array = b; var o := {"tick": s.get_u32(), "state": s.get_u8(), "clock": s.get_float(), "round": s.get_u8(), "score": [s.get_u8(), s.get_u8()], "ring": s.get_half(), "orb": s.get_half(), "orb_t": s.get_half(), "cups": [], "altars": [], "bodies": [], "shots": {}, "zones": {}}
	for c in sim.cups: o.cups.append(s.get_half())
	for a in sim.altars: o.altars.append([s.get_half(), s.get_half(), s.get_8()])
	for x in sim.bodies: o.bodies.append(_get_body(s) if s.get_u8() else {"hid": true, "alive": s.get_u8() > 0})
	for i in s.get_u8():
		var id := s.get_u32(); var look: String = Art.SHOTS[s.get_u8()]; var pos := _get2(s)
		o.shots[id] = {"id": id, "look": look, "pos": pos, "was": pos, "dir": Vector2.from_angle(s.get_half()), "team": s.get_u8(), "by": s.get_u8(), "rad": s.get_half(), "a": {"dmg": 1.0, "speed": 16.0}}
	for i in s.get_u8():
		var id := s.get_u32(); var z := {"id": id, "by": s.get_u8(), "team": s.get_u8(), "pos": _get2(s), "rad": s.get_half(), "delay": s.get_half(), "wait": s.get_half(), "side": Vector2.from_angle(s.get_half())}
		var look: String = INK[s.get_u8()]; var fl := s.get_u8(); z["a"] = {"look": look, "trap": fl & 1 > 0, "seed": fl & 2 > 0, "wall": look in ["wall", "slag", "drift", "forest", "hill", "stones", "packs", "henge"]}
		var full := Form.of(s.get_u16()); for k in ["shape", "hole", "thin", "tall", "throw", "big", "boom"]: if full.has(k): z.a[k] = full[k]
		o.zones[id] = z
	snaps.append(o)
	if snaps.size() > 20: snaps.pop_front()
	s = StreamPeerBuffer.new(); s.data_array = mine; own = {"ack": s.get_u32(), "cd": {}, "body": o.bodies[me], "state": o.state}
	for x in Body.SLOTS: own.cd[x] = s.get_half()
	own["seed"] = s.get_u8() > 0; own["poke"] = s.get_half(); own["poke_t"] = s.get_half(); own["watch"] = s.get_8(); own["rest"] = s.get_half(); var w := s.get_8(); own["want"] = Body.SLOTS[w] if w >= 0 else ""; own["want_t"] = s.get_half()

func guest_tick() -> void:   # in place of the rules
	for o in sim.bodies:
		o.combo_t -= Sim.DT
		if o.combo_t <= 0.0: o.combo = 0
	sim.time += Sim.DT; seq += 1
	var b := sim.bodies[me]; var c: Dictionary = b.cmd
	past.append([seq, c.move, c.aim, int(c.press) & 1023, int(c.hold) & 511, c.cancel])
	if past.size() > 120: past.pop_front()
	var s := StreamPeerBuffer.new(); var few := past.slice(-4); s.put_u8(few.size())   # the last few go along in case one gets lost
	for x in few: s.put_u32(x[0]); _put2(s, x[1]); _put2(s, x[2]); s.put_u16(x[3]); s.put_u16(x[4]); s.put_u8(int(x[5]))
	press.rpc_id(1, s.data_array)
	b.was = b.pos
	combo_t -= Sim.DT
	if combo_t <= 0.0: combo = 0
	if own: _settle(b)
	else: sim.guess(b, Sim.DT)
	b.cmd.press = 0; b.cmd.cancel = false
	for x in sim.guessed: _early(x[0], x[1], b, x[2])
	if not b.helpless() and b.move.is_empty(): b.face = b.face.slerp(b.aim_dir(), 0.36).normalized()
	_others()
	var wait := []
	for x in due:
		x[2] += 1
		if x[0] <= clock or x[2] > 20: _do(x[1])
		else: wait.append(x)
	due = wait

func _early(what: String, s: String, b: Body, how: int) -> void:   # seen at once here; the host's own word on it, when it comes, is then old news
	var key := what + " " + s
	if what == "loose" and sim.time - shown_early.get(key, -9.0) < 0.2: return
	shown_early[key] = sim.time
	if what == "cast": sim.ev.append(["cast", me, s, b.cast_time(s), combo, how])
	else:
		sim.ev.append(["loose", me, s, how])
		if s == "m1" and Chains.OF.has(b.hero): combo = (combo + 1) % Chains.size(b.hero); combo_t = Chains.WAIT
func _old_news(e: Array) -> bool:
	if role != GUEST or not e[0] in ["cast", "loose"] or e[1] != me: return false
	var key: String = e[0] + " " + e[2]; var old: bool = sim.time - shown_early.get(key, -9.0) < 0.9; return old

func _settle(b: Body) -> void:   # start from what the host says, and walk again what it has not seen yet
	var o: Dictionary = own.body; var before := b.pos; var alive := b.alive
	for k in ["pos", "vel", "hp", "cap", "max_hp", "energy", "alive", "cast", "move", "st"]: b.set(k, o[k])
	if o.move or b.helpless(): b.face = o.face
	for x in Body.SLOTS: b.cd[x] = own.cd[x]
	b.rest = own.rest; b.want = own.want; b.want_t = own.want_t; b.seed_at = b.pos if own.seed else Vector2.INF; b.poke = b.pos + Vector2.from_angle(own.poke) * 6.0; b.poke_t = own.poke_t; b.watch = own.watch
	while past and past[0][0] <= own.ack: past.pop_front()
	var now: Dictionary = b.cmd.duplicate(); own = {}
	for x in past.slice(0, -1): b.cmd.move = x[1]; b.cmd.aim = x[2]; b.cmd.press = x[3]; b.cmd.hold = x[4]; b.cmd.cancel = x[5]; sim.guess(b, Sim.DT)
	var gap := before - b.pos          # where the same moment was drawn before
	b.cmd = now; sim.guess(b, Sim.DT)
	off_by = gap.length()
	if off_by > 1.6 or not alive: b.was = b.pos; b.slip = Vector2.ZERO
	else: b.was = before - gap; b.slip += gap; b.slip = b.slip.limit_length(1.6)

func _others() -> void:   # everyone else, a moment late
	if snaps.is_empty(): return
	var want: float = snaps[-1].tick - DELAY
	if absf(want - clock) > 30.0: clock = want
	clock += 1.0 + clampf((want - clock) * 0.06, -0.3, 0.3)
	while snaps.size() > 2 and snaps[1].tick <= clock: snaps.pop_front()
	var a: Dictionary = snaps[0]; var z: Dictionary = snaps[1] if snaps.size() > 1 else a
	var k := clampf((clock - a.tick) / maxf(z.tick - a.tick, 1.0), 0.0, 1.0)
	if a.tick != shown_at:
		shown_at = a.tick; sim.state = a.state; sim.clock = a.clock; sim.round_n = a.round; sim.score = a.score; sim.ring = a.ring; sim.orb.hp = a.orb; sim.orb.t = a.orb_t
		for i in sim.cups.size(): sim.cups[i].t = a.cups[i]
		for i in sim.altars.size(): sim.altars[i].t = a.altars[i][0]; sim.altars[i].k = a.altars[i][1]; sim.altars[i].by = a.altars[i][2]
		for o in sim.bodies:
			if o.id == me: continue
			var x: Dictionary = a.bodies[o.id]
			if x.has("hid"): o.alive = x.alive; o.cast = {}; continue
			for f in ["face", "vel", "hp", "cap", "max_hp", "energy", "alive", "cast", "move", "st"]: o.set(f, x[f])
		for x in sim.shots: if not a.shots.has(x.id): sim.ev.append(["pop" if x.team == sim.bodies[me].team or sim.lit(sim.bodies[me], x.pos) else "quit", x.id, x.pos])
		var were := {}; for x in sim.shots: were[x.id] = x.pos
		sim.shots = a.shots.values(); for x in sim.shots: x["at"] = x.pos; x.pos = were.get(x.id, x.pos)
		for x in sim.zones: if not a.zones.has(x.id): sim.ev.append(["gone", x.id])
		sim.zones = a.zones.values()
	for o in sim.bodies:
		if o.id == me: continue
		var pa = a.bodies[o.id].get("pos"); var pz = z.bodies[o.id].get("pos"); var first := o.hid; o.hid = pa == null
		if pa == null and pz == null: continue
		var p: Vector2 = pa if pa != null else pz; var q: Vector2 = pz if pz != null else pa; o.was = o.pos; o.pos = q if p.distance_to(q) > 2.5 else p.lerp(q, k)
		if first: o.was = o.pos
		if o.was.distance_to(o.pos) > 2.5: o.was = o.pos
	for x in sim.shots: x.was = x.pos; x.pos = x.at.lerp(z.shots[x.id].pos, k) if z.shots.has(x.id) else x.at

func _boon(b: Body, n: String) -> void:
	for x in Heroes.DATA[b.hero].boons + Heroes.COMMON: if x[0] == n: b.boons.append(n); Heroes.apply(b, {"name": x[0], "text": x[1], "do": x[2]}); return

func _do(e: Array) -> void:
	match e[0]:
		"boon": _boon(sim.bodies[e[1]], e[2]); if e[1] == me: sim.bodies[me].offer = []
		"offer":
			var l := []
			for n in e[1]: for x in Heroes.DATA[sim.bodies[me].hero].boons + Heroes.COMMON: if x[0] == n: l.append({"name": x[0], "text": x[1], "do": x[2]}); break
			sim.bodies[me].offer = l
		"who": sim.bodies[e[1]].name = e[2]
		"change": if sim.bodies[e[1]].hero != e[2]: sim.bodies[e[1]].change(e[2]); sim.ev.append(e)
		"tally":
			for i in sim.bodies.size(): var j := 0; for q in sim.bodies[i].tally: sim.bodies[i].tally[q] = e[1][i][j]; j += 1
		"swing":
			if e[5] >= 0: sim.bodies[e[1]].combo = (e[5] + 1) % Chains.size(sim.bodies[e[1]].hero); sim.bodies[e[1]].combo_t = Chains.WAIT
			sim.ev.append(e)
		_: if not _old_news(e): sim.ev.append(e)
