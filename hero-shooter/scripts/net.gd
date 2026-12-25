class_name Net
extends Node
## Playing together. One player hosts: their game runs the whole match, bots included. Everyone else sends what they
## press and is shown the result: where everybody is (snapshots, 30 a second) and what happened (events).
## A guest's own walking runs at once on their own screen and is corrected if the host disagrees.
const PORT := 24545
const FIND := 24546                    # hosts call out on this port so friends on the same network see them
const STATUS := ["stun", "sleep", "stone", "charm", "lure", "root", "slow", "ink", "wither", "rot", "hidden", "immortal", "invuln", "hunt", "sun", "fury", "haste", "guard", "aboard", "bond", "float", "watch", "burn"]
const SHOWS := ["wave", "bubble", "wedge", "ring", "quake", "burst", "spark", "petals", "heal", "mend", "boom", "beam", "zap", "strike", "clap", "barque", "whirl", "slash", "trail", "escort", "cone", "shield", "text", "stream", "unleash", "geysers", "meadow", "splat", "river", "spring", "moonrise", "moonbeam", "sunrise", "gorgon", "jet", "darken", "lick", "webbing"]
const BUTTONS := ["jump", "fire", "alt", "shift", "e", "q", "reload", "melee", "slide"]
const DELAY := 5.0                     # ticks that other fighters are shown late, so they move smoothly
enum {OFF, HOST, GUEST}

signal changed                         # the lobby looks different
signal said(text: String)
signal left(why: String)

static var role := OFF
static var one: Net = null

var main: Node
var m: Match
var people := {}                       # peer id -> {name, team, hero}
var rules := {"mode": "koth", "map": "", "diff": 1}
var running := false                   # is the host in a match?
var seats := {}                        # peer id -> index of their fighter, host only
var loose: Array = []                  # events that may get lost
var tick := 0
var next_id := 1
var nodes := {}                        # id -> projectile, zone or creature
# guest side
var seq := 0
var past: Array = []                   # [seq, Cmd, pos, vel, impulse, dash_t]
var snaps: Array = []
var fresh := {}
var clock := 0.0
var off_by := 0.0                      # how far the last correction moved us, for the tests
var fixes := 0
var got := 0                           # bytes received
var watching := false                  # this is a Reel: a recording being shown
# the recorder: the last seconds of the match, kept in the same form guests receive them
var tape: Array = []                   # [tick, snapshot, [events]]
var heard_now: Array = []
var deeds := {}                        # fighter index -> what they did in the last seconds: [tick, worth, kind, how much]
var best := {}                         # the moment worth showing again
var call_out: PacketPeerUDP
var call_t := 0.0

func _ready() -> void:
	one = self
	process_physics_priority = 10
	multiplayer.peer_disconnected.connect(_gone)
	multiplayer.connected_to_server.connect(func(): hello.rpc_id(1, main.VERSION, my_name(), Settings.hero))
	multiplayer.connection_failed.connect(func(): stop(); left.emit("Nobody answered at that address."))
	multiplayer.server_disconnected.connect(func(): stop(); left.emit("The host has left."))

# ---------------------------------------------------------------- coming and going
func host(port := PORT) -> bool:
	stop()
	var p := ENetMultiplayerPeer.new()
	if p.create_server(port, 9) != OK: return false
	multiplayer.multiplayer_peer = p; role = HOST
	people = {1: {"name": my_name(), "team": 0, "hero": Settings.hero}}
	call_out = PacketPeerUDP.new(); call_out.set_broadcast_enabled(true); call_out.set_dest_address("255.255.255.255", FIND)
	changed.emit()
	return true

func join(address: String) -> bool:
	stop()
	var port := PORT
	if address.count(":") == 1: port = int(address.get_slice(":", 1)); address = address.get_slice(":", 0)
	var p := ENetMultiplayerPeer.new()
	if p.create_client(address.strip_edges(), port) != OK: return false
	multiplayer.multiplayer_peer = p; role = GUEST
	return true

func stop() -> void:
	if role != OFF and multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	role = OFF; people.clear(); running = false; call_out = null
	detach()

static func my_name() -> String: return Settings.name if Settings.name != "You" else "Player"

static func addresses() -> Array:
	return Array(IP.get_local_addresses()).filter(func(a): return a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("100.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)))

func _process(dt: float) -> void:
	call_t -= dt
	if role == HOST and call_out and call_t <= 0.0:
		call_t = 1.0
		call_out.put_packet(var_to_bytes(["agon", main.VERSION, my_name(), people.size()]))

func _gone(id: int) -> void:
	if role != HOST: return
	var who: Dictionary = people.get(id, {})
	people.erase(id)
	if m and seats.has(id):   # a bot takes over
		var f: Fighter = m.fighters[seats[id]]
		f.pilot = null; f.human = false; f.cmd = Cmd.new()
		var b := Brain.new(); b.setup(f, m.difficulty); f.add_child(b)
		seats.erase(id)
		m.notice.emit("%s has left. A bot takes over" % who.get("name", "Someone"), -1)
	_tell_lobby()

@rpc("any_peer", "call_remote", "reliable")
func hello(version: String, who: String, hero: String) -> void:
	if role != HOST: return
	var id := multiplayer.get_remote_sender_id()
	if version != main.VERSION: say.rpc_id(id, "The host plays version %s and you have %s. Both need the same one." % [main.VERSION, version.left(12)]); return
	if people.has(id) or people.size() >= 10: return
	who = who.strip_edges().left(16)
	if who == "": who = "Player"
	var n := [0, 0]
	for p in people.values(): n[p.team] += 1
	for t in ([0, 1] if n[0] <= n[1] else [1, 0]):
		var kind: String = Heroes.DATA[hero].role if Heroes.DATA.has(hero) else "Damage"
		for h in [hero] + Heroes.pool().filter(func(x): return Heroes.DATA[x].role == kind) + Heroes.ORDER:
			if not people.has(id) and Heroes.DATA.has(h) and fits(id, t, h): people[id] = {"name": who, "team": t, "hero": h}
	_tell_lobby()

func fits(id: int, team: int, hero: String) -> bool:   # one of each hero, and the 1-2-2 rule, on each side
	var n := 0; var r: String = Heroes.DATA[hero].role
	for p in people:
		if p == id or people[p].team != team: continue
		if people[p].hero == hero: return false
		if Heroes.DATA[people[p].hero].role == r: n += 1
	return n < Heroes.NEED[r]

func ask(team: int, hero: String) -> void:   # from this player's own buttons
	if role == HOST: _seat(1, team, hero)
	else: asked.rpc_id(1, team, hero)

@rpc("any_peer", "call_remote", "reliable")
func asked(team: int, hero: String) -> void:
	if role == HOST: _seat(multiplayer.get_remote_sender_id(), team, hero)

func _seat(id: int, team: int, hero: String) -> void:
	if not people.has(id) or not Heroes.DATA.has(hero) or not team in [0, 1]: return
	if not fits(id, team, hero):
		var t := "That side already has enough %s heroes, or someone has taken that one." % Heroes.DATA[hero].role.to_lower()
		if id == 1: said.emit(t)
		else: say.rpc_id(id, t)
		return
	people[id].team = team; people[id].hero = hero
	_tell_lobby()

func _tell_lobby() -> void:
	if role != HOST: return
	lobby.rpc(people, rules, running)
	changed.emit()

@rpc("authority", "call_remote", "reliable")
func lobby(p: Dictionary, r: Dictionary, on: bool) -> void:
	people = p; rules = r; running = on
	changed.emit()

@rpc("authority", "call_remote", "reliable")
func say(t: String) -> void: said.emit(t)

# ---------------------------------------------------------------- a match begins
func start() -> void:   # host only
	var roster := []; seats.clear()
	var names: Array = main.BOTS.duplicate(); names.shuffle()
	for t in 2:
		var extra := []
		for role_ in Heroes.ROLES:
			var here := people.keys().filter(func(p): return people[p].team == t and Heroes.DATA[people[p].hero].role == role_)
			var taken := people.values().filter(func(p): return p.team == t).map(func(p): return p.hero) + extra
			for p in here:
				seats[p] = roster.size(); roster.append([people[p].hero, t, people[p].name])
			for id in Heroes.draw(role_, Heroes.NEED[role_] - here.size(), taken): extra.append(id); roster.append([id, t, names.pop_back()])
	running = true; m = null; nodes.clear(); loose.clear()
	main.begin_net(roster, seats[1], rules.mode, rules.map, rules.diff, seats)
	for p in seats:
		if p != 1: go.rpc_id(p, roster, seats[p], rules.mode, m.arena.id, rules.diff)
	_tell_lobby()

func enter() -> void: want_in.rpc_id(1)

@rpc("any_peer", "call_remote", "reliable")
func want_in() -> void:   # joining a match that is already running: take over a bot of the same kind
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or m == null or not people.has(id) or seats.has(id): return
	var p: Dictionary = people[id]; var best: Fighter = null
	for f in m.fighters:
		if f.team != p.team or f.human or f.d.role != Heroes.DATA[p.hero].role: continue
		if best == null or f.hero == p.hero: best = f
	if best == null: say.rpc_id(id, "There is no free place on that side."); return
	for c in best.get_children():
		if c is Brain: c.queue_free()
	seats[id] = m.fighters.find(best)
	best.label = p.name; best.human = true; best.pilot = []
	if best.hero != p.hero and not m.fighters.any(func(o): return o.team == p.team and o.hero == p.hero): best.become(p.hero); m.paint(best)
	if best.alive: best.revive(m.post(best), best.cmd.yaw)
	_hear(best, id)
	var roster := m.fighters.map(func(f): return [f.hero, f.team, f.label])
	go.rpc_id(id, roster, seats[id], m.mode, m.arena.id, m.difficulty)
	happened.rpc(_pack(["who", seats[id], p.name]))
	m.notice.emit("%s joins the fight" % p.name, p.team)

@rpc("authority", "call_remote", "reliable")
func go(roster: Array, mine: int, mode: String, map: String, diff: int) -> void:
	seq = 0; past.clear(); snaps.clear(); fresh = {}; nodes.clear(); clock = 0.0
	main.begin_net(roster, mine, mode, map, diff, {})

func attach(match_: Match) -> void:
	m = match_; tick = 0
	tape.clear(); heard_now.clear(); deeds.clear(); best = {}
	m.feed.connect(func(by, who, _info): if by and by != who: _deed(by, 1.0, "felled"))
	m.risen.connect(func(by, who, _cause): if by and by != who: _deed(by, 1.3, "raised"))
	m.mended_by.connect(func(who, by, x): if by and by != who: _deed(by, x / 450.0, "mended", x))
	if role != HOST: return
	m.notice.connect(func(t, team): sure("notice", [t, team]))
	m.unleashed.connect(func(f): sure("unleashed", [f]))
	m.feed.connect(func(k, v, how): sure("feed", [k, v, how]))
	m.risen.connect(func(k, v, how): sure("risen", [k, v, how]))
	m.ended.connect(func(t): sure("ended", [t]))
	m.round_won.connect(func(t): sure("round_won", [t]))
	m.shaken.connect(func(at, p): tell("shaken", [at, p]))
	for p in seats: if p != 1: _hear(m.fighters[seats[p]], p)

func _hear(f: Fighter, id: int) -> void:   # things only that player needs to know
	f.hurt_by.connect(func(x, from, c): _only(id, f, ["hurt", x, from, c]))
	f.dealt.connect(func(x, c, k, who): _only(id, f, ["dealt", x, c, k, who]))
	f.healed_other.connect(func(x): _only(id, f, ["healed", x]))
func _only(id: int, f: Fighter, e: Array) -> void:
	if people.has(id) and seats.get(id, -1) == m.fighters.find(f): happened.rpc_id(id, _pack(e))

func detach() -> void:
	m = null; seats.clear(); nodes.clear(); loose.clear(); past.clear(); snaps.clear(); fresh = {}

func finish() -> void:   # the host takes everyone back to the lobby
	running = false
	for p in people: if p != 1: back.rpc_id(p)
	detach(); _tell_lobby()
@rpc("authority", "call_remote", "reliable")
func back() -> void:
	detach(); main.to_lobby()

func swap(id: String) -> void: want_swap.rpc_id(1, id)
@rpc("any_peer", "call_remote", "reliable")
func want_swap(hero: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or m == null or not seats.has(id) or not Heroes.DATA.has(hero): return
	var f: Fighter = m.fighters[seats[id]]
	if Heroes.DATA[hero].role == f.d.role and m.swap(f, hero): people[id].hero = hero
	else: say.rpc_id(id, "You can only change hero at home or while fallen")

@rpc("any_peer", "call_remote", "reliable")
func want_ping(at: Vector3, foe: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or m == null or not seats.has(id) or not at.is_finite(): return
	var f: Fighter = m.fighters[seats[id]]
	var who: Fighter = m.fighters[foe] if foe in range(m.fighters.size()) else null
	if who and who.team == f.team: who = null
	m.ping(f, at.limit_length(200.0), who)

@rpc("any_peer", "call_remote", "reliable")
func want_word(i: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or m == null or not seats.has(id) or not i in range(Words.ALL.size()): return
	m.words.speak(m.fighters[seats[id]], Words.ALL[i])

# ---------------------------------------------------------------- events
## Called by every effect and sound. True: go ahead and show it here. The host also passes it on.
static func tell(n: String, args: Array) -> bool:
	if role == GUEST or (args[0] is Match and args[0].remote) or (args[0] is Fighter and args[0].match_.remote): return false
	if one == null or one.m == null: return true
	if one.seats.size() > 1 and one.loose.size() < 400: one.loose.append([n] + args)
	if not Fx.off and one.heard_now.size() < 300: one.heard_now.append(one._pack([n] + args))
	return true

static func sure(n: String, args: Array) -> void:   # one that must arrive
	if role == GUEST or one == null or one.m == null: return
	if role == HOST and one.seats.size() > 1: one._all([n] + args)
	if not Fx.off and one.heard_now.size() < 300 and n in ["shot", "gone", "zone", "wall", "nest", "owl", "hound", "light", "gadget", "step"]: one.heard_now.append(one._pack([n] + args))
func _all(e: Array) -> void:
	var b := _pack(e)
	for p in seats: if p != 1 and people.has(p): happened.rpc_id(p, b)

static func track(n: Node3D, kind: String, args: Array) -> void:   # a thing that guests must see too
	if role == GUEST or one == null or one.m == null: return
	var id := one.next_id; one.next_id += 1
	n.set_meta("nid", id); one.nodes[id] = n
	sure(kind, [id] + args)
	n.tree_exiting.connect(func(): one.nodes.erase(id); sure("gone", [id]))
static func bend(n: Node3D, vel: Vector3) -> void:   # it changed course
	if role != GUEST and n.has_meta("nid"): tell("bend", [n.get_meta("nid"), n.global_position, vel])

func _pack(e: Array) -> PackedByteArray:
	return var_to_bytes(e.map(func(x):
		if x is Match: return null
		if x is Fighter: return {"f": m.fighters.find(x)}
		if x is Node: return {"n": x.get_meta("nid", 0)}
		if typeof(x) == TYPE_OBJECT: return null
		return x))
func _open(e: Array) -> Array:
	return e.map(func(x):
		if x is Dictionary and x.has("f"): return m.fighters[x.f] if x.f in range(m.fighters.size()) else null
		if x is Dictionary and x.has("n"): return nodes.get(x.n)
		return x)

@rpc("authority", "call_remote", "reliable")
func happened(b: PackedByteArray) -> void:
	got += b.size()
	if m == null: return
	if heard_now.size() < 300: heard_now.append(b)
	_do(_open(bytes_to_var(b)))
@rpc("authority", "call_remote", "unreliable", 2)
func shown(b: PackedByteArray) -> void:
	got += b.size()
	if m == null: return
	for e in bytes_to_var(b):
		if heard_now.size() < 300: heard_now.append(e)
		_do(_open(bytes_to_var(e)))

func _do(a: Array) -> void:
	var n: String = a.pop_front()
	if n in SHOWS:
		if a[0] == null: a[0] = m
		if a[0] is Fighter and not a[0].is_inside_tree(): return
		Fx.new().callv("_" + n, a); return
	match n:
		"sound": Sfx.play(m, a[1], a[2], a[3], a[4])
		"attack": if a[0]: a[0].body.attack(a[1], a[2], a[3]); if a[0] == m.me and m.me.fire_cd <= 0.0: m.me.fire_cd = 0.05
		"shaken": m.shaken.emit(a[0], a[1])
		"notice": m.notice.emit(a[0], a[1])
		"unleashed": if a[0]: m.unleashed.emit(a[0])
		"risen": m.risen.emit(a[0], a[1], a[2])
		"feed":
			m.feed.emit(a[0], a[1], a[2])
			if a[1] == m.me: m.me.died.emit(a[0])
		"ended": m.state = Match.OVER; m.winner = a[0]; m.ended.emit(a[0])
		"round_won": m.round_won.emit(a[0])
		"cue": m.play_cue(a[0], a[1])
		"map": nodes.clear(); past.clear(); m._enter(a[0])
		"light": m.point = a[0]; m.arena.light(a[1], a[2], a[3])
		"ping": if a[0]: m.show_ping(a[0], a[1], a[2])
		"word": if a[0]: m.words.show(a[0], a[1], a[2])
		"pack": if a[0] < m.arena.packs.size(): m.arena.packs[a[0]].cd = 10.0; m.arena.packs[a[0]].cup.visible = false
		"who": m.fighters[a[0]].label = a[1]
		"flinch": if a[0]: a[0].body.flinch(a[1], a[2])
		"hurt": m.me.hurt_by.emit(a[0], a[1], a[2])
		"dealt": m.me.dealt.emit(a[0], a[1], a[2], a[3])
		"healed": m.me.healed_other.emit(a[0])
		"shot": if a[1]: nodes[a[0]] = Projectile.ghost(m, a[1], a[2], a[3], a[4])
		"bend":
			var p = nodes.get(a[0])
			if is_instance_valid(p): p.global_position = a[1]; p.vel = a[2]; p.visible = true
		"zone":
			if a[1]:
				var z := Zone.make(a[1], a[2], a[3], a[4], 9999.0, func(_z): pass, a[5]); nodes[a[0]] = z; z.set_meta("nid", a[0])
		"wall": if a[1]: var b := Barrier.new(); m.add_child(b); b.setup(a[1], a[2], a[3]); nodes[a[0]] = b
		"nest": if a[1]: var x := Nest.new(); m.add_child(x); x.setup(a[1], a[2]); m.things.append(x); nodes[a[0]] = x
		"owl": if a[1] and a[2]: var o := Owl.new(); m.add_child(o); o.setup(a[1], a[2], a[3], a[4]); nodes[a[0]] = o
		"step": if a[1]: var st := Step.new(); m.add_child(st); st.setup(a[1], a[2], a[3], a[4]); nodes[a[0]] = st
		"gadget": if a[1]: var g := Gadget.new(); m.add_child(g); g.setup(a[1], a[2], a[3], a[4]); m.things.append(g); nodes[a[0]] = g
		"hound": if a[1]: var h := Hound.new(); m.add_child(h); h.setup(a[1]); h.dir = a[3]; h.global_position = a[2]; h.rotation.y = atan2(-a[3].x, -a[3].z); nodes[a[0]] = h
		"gone":
			var x = nodes.get(a[0]); nodes.erase(a[0])
			if is_instance_valid(x): m.things.erase(x); x.queue_free()
		"stats":
			for i in mini(a[0].size(), m.fighters.size()):
				var s: Dictionary = m.fighters[i].stats; var j := 0
				for k in s: s[k] = a[0][i][j]; j += 1

# ---------------------------------------------------------------- every tick
func _physics_process(dt: float) -> void:
	if m == null: return
	tick += 1
	if role != GUEST and not Fx.off and tick % 2 == 0 and m.state != Match.OVER: _keep(tick, _snap())
	if role == OFF: return
	if role == HOST: _host_tick()
	elif m.me: _guest_tick(dt)

func _host_tick() -> void:
	if seats.size() < 2: loose.clear(); return
	if tick % 2: return
	if loose:
		var few: Array = []; var size := 0   # packets small enough to travel in one piece
		for e in loose:
			var b := _pack(e)
			if size + b.size() > 1150: _show(few); few = []; size = 0
			few.append(b); size += b.size() + 12
		_show(few); loose.clear()
	var common := _snap()
	for p in seats: if p != 1: snap.rpc_id(p, common, _own(m.fighters[seats[p]]))
	if tick % 40 == 0: tell("stats", [m.fighters.map(func(f): return f.stats.values().map(func(x): return int(x)))])

func _show(few: Array) -> void:
	var b := var_to_bytes(few)
	for p in seats: if p != 1: shown.rpc_id(p, b)

func _snap() -> PackedByteArray:
	var s := StreamPeerBuffer.new()
	s.put_u32(tick)
	s.put_u8(m.state); s.put_u8(int(m.open) | int(m.overtime) << 1 | m.attack << 2); s.put_float(m.clock); s.put_float(m.total); s.put_half(m.unlock); s.put_u8(m.point)
	s.put_8(m.owner_team); s.put_8(m.taking); s.put_8(m.busy); s.put_half(m.take); s.put_half(m.score[0]); s.put_half(m.score[1]); s.put_half(m.fuse); s.put_u8(m.wins[0]); s.put_u8(m.wins[1]); s.put_u8(m.round_no)
	for f in m.fighters:
		var mask := 0
		for i in STATUS.size(): if f.has(STATUS[i]): mask |= 1 << i
		s.put_u8(Heroes.ORDER.find(f.hero)); s.put_u8(int(f.alive) | int(f.grounded) << 1 | int(f.vars.get("blocking", false)) << 2 | int(f.sliding()) << 3 | int(f.crouch) << 4)
		_v3(s, f.global_position); s.put_half(f.cmd.yaw); s.put_half(f.cmd.pitch); _h3(s, f.velocity)
		s.put_u16(int(ceilf(f.hp * 10.0))); s.put_u16(int(f.ward * 10.0)); s.put_u32(mask); s.put_half(f.respawn_in); s.put_u8(int(f.faith))
	return s.data_array

func _own(f: Fighter) -> PackedByteArray:
	var s := StreamPeerBuffer.new()
	s.put_u32(f.ack)
	_v3(s, f.global_position); _v3(s, f.velocity); _h3(s, f.impulse); _h3(s, f.dash_v); s.put_half(f.dash_t); s.put_half(f.slide_t)
	s.put_u8(int(f.vars.get("air", 3))); s.put_half(f.vars.get("climb", f.stamina())); s.put_u8(int(f.off_floor * 100.0)); s.put_u8(int(f.eager * 200.0))
	s.put_u8(f.ammo); s.put_half(f.reloading); s.put_half(f.draw); s.put_half(f.fire_cd); s.put_half(f.faith)
	for k in ["alt", "shift", "e"]: s.put_half(f.cds[k])
	s.put_half(f.vars.get("ult_t", 0.0)); s.put_half(f.vars.get("shield", 300.0)); s.put_half(f.vars.get("broken", 0.0))
	s.put_u32(f.vars.seed.get_meta("nid", 0) if is_instance_valid(f.vars.get("seed")) else 0)
	for n in STATUS: if f.has(n): s.put_half(f.st[n][0]); s.put_half(f.st[n][1])
	return s.data_array

static func _v3(s: StreamPeerBuffer, v: Vector3) -> void: s.put_float(v.x); s.put_float(v.y); s.put_float(v.z)
static func _h3(s: StreamPeerBuffer, v: Vector3) -> void: s.put_half(v.x); s.put_half(v.y); s.put_half(v.z)
static func _gv(s: StreamPeerBuffer) -> Vector3:
	var x := s.get_float(); var y := s.get_float(); return Vector3(x, y, s.get_float())
static func _gh(s: StreamPeerBuffer) -> Vector3:
	var x := s.get_half(); var y := s.get_half(); return Vector3(x, y, s.get_half())

@rpc("authority", "call_remote", "unreliable_ordered", 1)
func snap(b: PackedByteArray, own: PackedByteArray) -> void:
	got += b.size() + own.size()
	if m == null or m.me == null: return
	var s := StreamPeerBuffer.new()
	_keep(_read(b), b)
	# my own
	s.data_array = own; var f := m.me
	fresh = {"ack": s.get_u32(), "pos": _gv(s), "vel": _gv(s), "imp": _gh(s), "dv": _gh(s), "dt": s.get_half(), "sl": s.get_half(), "air": s.get_u8(), "climb": s.get_half(), "off": s.get_u8() / 100.0, "eager": s.get_u8() / 200.0}
	f.ammo = s.get_u8(); f.reloading = s.get_half(); f.draw = s.get_half(); f.fire_cd = s.get_half(); f.faith = s.get_half()
	for k in ["alt", "shift", "e"]: f.cds[k] = s.get_half()
	f.vars["ult_t"] = s.get_half(); f.vars["shield"] = s.get_half(); f.vars["broken"] = s.get_half(); f.vars["blocking"] = m.fighters.find(f) >= 0 and f.d.alt.has("block") and f.cmd.alt and f.vars.broken <= 0.0
	var seed_ := s.get_u32()
	if nodes.has(seed_) and is_instance_valid(nodes[seed_]): f.vars["seed"] = nodes[seed_]
	else: f.vars.erase("seed")
	for n in STATUS: if f.has(n): f.st[n] = [s.get_half(), s.get_half(), null]

func _read(b: PackedByteArray) -> int:   # where everybody is and how the match stands
	var s := StreamPeerBuffer.new(); s.data_array = b
	var t := s.get_u32()
	m.state = s.get_u8(); var fl := s.get_u8(); m.open = fl & 1; m.overtime = fl & 2 != 0; m.attack = int(fl & 4 != 0); m.clock = s.get_float(); m.total = s.get_float(); m.unlock = s.get_half(); m.point = mini(s.get_u8(), m.arena.points.size() - 1)
	m.owner_team = s.get_8(); m.taking = s.get_8(); m.busy = s.get_8(); m.take = s.get_half(); m.score = [s.get_half(), s.get_half()]; m.fuse = s.get_half(); m.wins = [s.get_u8(), s.get_u8()]; m.round_no = s.get_u8()
	var where := []
	m.on = [0, 0]
	for f in m.fighters:
		var h: String = Heroes.ORDER[s.get_u8()]
		if f.hero != h: f.become(h); m.paint(f); past.clear()
		var bits := s.get_u8(); var pos := _gv(s); var yaw := s.get_half(); var pitch := s.get_half(); var vel := _gh(s)
		var hp := s.get_u16() / 10.0; var ward := s.get_u16() / 10.0; var mask := s.get_u32()
		f.respawn_in = s.get_half(); var faith := s.get_u8()
		if hp < f.hp - 1.0 and f.alive: f.body.flash()
		f.hp = hp; f.ward = ward
		if f != m.me or watching: f.faith = faith; f.grounded = bits & 2 != 0; f.vars["blocking"] = bits & 4 != 0; f.slide_t = 0.3 if bits & 8 else -1.0; f.crouch = bits & 16 != 0
		var alive := bits & 1 != 0
		if alive and not f.alive:
			f.revive(pos, m.arena.facing(pos, m.point)); f.hp = hp
			if f == m.me: past.clear()
		elif not alive and f.alive:
			f.alive = false; f.time_dead = 0.0; f.fell_at = pos; f.collision_layer = 0; f.dash_t = -1.0
			for n in f.st.keys(): f.drop(n)
			f.body.die(vel)
		for i in STATUS.size():
			var n: String = STATUS[i]; var on := mask & (1 << i) != 0
			if on and not f.st.has(n): f.st[n] = [0.5, 1.0, null]; f.body.status(n, true)
			elif not on and f.st.has(n): f.drop(n)
		if alive and m.arena.on_point(pos, m.point): m.on[f.team] += 1
		where.append([pos, yaw, pitch, vel])
	snaps.append([t, where])
	if snaps.size() > 20: snaps.pop_front()
	return t

func _guest_tick(_dt: float) -> void:
	# say what I am doing. The last three ticks go along in case one gets lost
	seq += 1
	var f := m.me; var c := f.cmd.copy()
	past.append([seq, c, f.global_position, f.velocity, f.impulse, f.dash_t])
	if past.size() > 120: past.pop_front()
	var s := StreamPeerBuffer.new()
	var few := past.slice(-3); s.put_u8(few.size())
	for e in few:
		var x: Cmd = e[1]; var b := 0
		for i in BUTTONS.size(): if x.get(BUTTONS[i]): b |= 1 << i
		s.put_u32(e[0]); s.put_u16(b); s.put_half(x.move.x); s.put_half(x.move.y); s.put_float(x.yaw); s.put_float(x.pitch); _v3(s, x.aim_at)
	press.rpc_id(1, s.data_array)
	_settle(f)
	_others(f)

func _others(f: Fighter) -> void:   # everyone else, a moment late
	if snaps.is_empty(): return
	var want: float = snaps[-1][0] - DELAY
	if absf(want - clock) > 30.0: clock = want
	clock += 1.0 + clampf((want - clock) * 0.06, -0.3, 0.3)
	while snaps.size() > 2 and snaps[1][0] <= clock: snaps.pop_front()
	var a: Array = snaps[0]; var z: Array = snaps[1] if snaps.size() > 1 else a
	var k := clampf((clock - a[0]) / maxf(z[0] - a[0], 1.0), 0.0, 1.0)
	for i in m.fighters.size():
		var o := m.fighters[i]
		if o == f and not led(f) and not watching or not o.alive or i >= a[1].size(): continue
		var p: Array = a[1][i]; var q: Array = z[1][i]
		var jump: bool = p[0].distance_to(q[0]) > 3.5
		var at: Vector3 = q[0] if jump else p[0].lerp(q[0], k)
		var far := at.distance_to(o.global_position) > 3.0
		o.global_position = at; o.velocity = p[3].lerp(q[3], k)
		if far: o.reset_physics_interpolation()
		if o != f or watching: o.cmd.yaw = lerp_angle(p[1], q[1], k); o.cmd.pitch = lerpf(p[2], q[2], k)

static func led(f: Fighter) -> bool: return f.has("charm") or f.has("lure") or f.has("aboard")   # someone else is moving me

func _settle(f: Fighter) -> void:   # compare where I thought I was with where the host says I was
	if fresh.is_empty(): return
	var h := fresh; fresh = {}
	if not f.alive or led(f): past.clear(); return
	while past and past[0][0] < h.ack: past.pop_front()
	if past.is_empty() or past[0][0] != h.ack: return
	var e: Array = past[0]
	off_by = e[2].distance_to(h.pos)
	if off_by < 0.03 and e[3].distance_to(h.vel) < 0.4 and e[4].distance_to(h.imp) < 0.4 and absf(e[5] - h.dt) < 0.05: return
	fixes += 1
	var was := f.global_position
	f.global_position = h.pos; f.velocity = h.vel; f.impulse = h.imp; f.dash_v = h.dv; f.dash_t = h.dt; f.slide_t = h.sl; f.vars["air"] = h.air; f.vars["climb"] = h.climb; f.off_floor = h.off; f.eager = h.eager
	var now := f.cmd; past.pop_front(); f.last["jump"] = e[1].jump; f.last["slide"] = e[1].slide; m.replaying = true
	for x in past:   # and walk the ticks it has not seen yet again
		f.cmd = x[1]; f._move(1.0 / 60.0); f.last["jump"] = f.cmd.jump; f.last["slide"] = f.cmd.slide
		x[2] = f.global_position; x[3] = f.velocity; x[4] = f.impulse; x[5] = f.dash_t
	f.cmd = now; m.replaying = false
	f.slip += was - f.global_position
	if f.slip.length() > 2.5: f.slip = Vector3.ZERO; f.reset_physics_interpolation()

@rpc("any_peer", "call_remote", "unreliable", 3)
func press(b: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	if role != HOST or m == null or not seats.has(id) or b.size() < 1 or b.size() > 220: return
	var f: Fighter = m.fighters[seats[id]]
	if f.pilot == null: return
	var s := StreamPeerBuffer.new(); s.data_array = b
	var n := s.get_u8()
	if b.size() != 1 + n * 30: return
	for i in n:
		var q := s.get_u32(); var bits := s.get_u16(); var c := Cmd.new()
		for j in BUTTONS.size(): c.set(BUTTONS[j], bits & (1 << j) != 0)
		c.move = Vector2(s.get_half(), s.get_half()).limit_length(1.0); c.yaw = s.get_float(); c.pitch = clampf(s.get_float(), -1.55, 1.55); c.aim_at = _gv(s)
		if not c.move.is_finite() or not is_finite(c.yaw) or not is_finite(c.pitch) or not c.aim_at.is_finite(): return
		c.seq = q
		if q > f.heard and f.pilot.size() < 20: f.heard = q; f.pilot.append(c)

# ---------------------------------------------------------------- the highlight
func _keep(t: int, b: PackedByteArray) -> void:
	tape.append([t, b, heard_now]); heard_now = []
	if tape.size() > 420: tape.pop_front()
	if best and not best.has("tape") and t >= best.to: _cut()

func _deed(by: Fighter, worth: float, kind: String, much := 1.0) -> void:   # the most done within seven seconds wins: foes felled, friends raised or mended. A tie goes to the later one
	if m == null or tape.is_empty(): return   # a last bit of healing can land after the match is closed
	var i := m.fighters.find(by); var now: int = tape[-1][0]
	if i < 0: return
	var k: Array = deeds.get(i, []); k.append([now, worth, kind, much]); k = k.filter(func(x): return now - x[0] < 60 * 7); deeds[i] = k
	var sum := 0.0; var did := {"felled": 0.0, "raised": 0.0, "mended": 0.0}
	for x in k: sum += x[1]; did[x[2]] += x[3]
	if best and best.score > sum: return
	best = {"who": i, "score": sum, "n": int(did.felled), "raised": int(did.raised), "mended": int(did.mended), "from": k[0][0] - 150, "to": now + 80, "at": now, "map": m.arena.id}

func _cut() -> void: best["tape"] = tape.filter(func(x): return x[0] >= best.from and x[0] <= best.to)

func highlight() -> Dictionary:   # call when the match is over
	if best and not best.has("tape"): _cut()
	return best if best and best.score >= 2.0 and best.tape.size() > 60 else {}
