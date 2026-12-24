class_name Relay
extends Node
## Playing online through a relay (relay/server.py), so nobody opens a port and nobody sees anyone's address.
## It knows nothing about this game and can be copied into another. It sits beside the ordinary ENet connection:
##   the host starts an ENet server as always, then host(relay, game, port of that server, seats) -> `opened(code)`
##   a guest calls join(relay, game, code) -> `joined(port)`, then connects ENet to 127.0.0.1 at that port
## Packets go through a thread of their own, so a slow frame does not hold them up.
signal opened(code: String)
signal joined(port: int)
signal failed(why: String)             # before it was open
signal closed(why: String)             # after it was
const PORT := 24650
const LETTERS := "BCDFGHJKLMNPQRSTVWXZ"
const WHY := {1: "There is no room with that code.", 2: "That room is full.", 3: "The relay has no room to spare right now.", 4: "Too many wrong codes. Wait a minute and try again."}
const PATIENCE := 8000                 # milliseconds without an answer
var code := ""
var ping := 0                          # milliseconds to the relay and back
var _thread: Thread
var _stop := false

static func is_code(s: String) -> bool:
	s = s.strip_edges().to_upper()
	if s.length() != 5: return false
	for c in s: if not c in LETTERS: return false
	return true

func host(relay: String, game: String, port: int, seats: int) -> void: _go(_run.bind(relay, game, true, port, seats, ""))
func join(relay: String, game: String, room: String) -> void: _go(_run.bind(relay, game, false, 0, 0, room.strip_edges().to_upper()))
func _go(what: Callable) -> void:
	assert(_thread == null, "one Relay, one room"); _thread = Thread.new(); _thread.start(what)
func leave() -> void: _stop = true     # says goodbye by itself a moment later, once ENet's own goodbye has gone through; then the node frees itself

func _process(_dt: float) -> void: if _thread and not _thread.is_alive(): _thread.wait_to_finish(); _thread = null; queue_free()
func _exit_tree() -> void: _stop = true; if _thread and _thread.is_started(): _thread.wait_to_finish(); _thread = null

func _say(what: Signal, x) -> void: if not _stop: what.emit.call_deferred(x)

func _run(relay: String, game: String, hosting: bool, port: int, seats: int, room: String) -> void:
	var at := relay.strip_edges(); var to := PORT
	if at.count(":") == 1: to = int(at.get_slice(":", 1)); at = at.get_slice(":", 0)
	var ip := at if at.is_valid_ip_address() else IP.resolve_hostname(at, IP.TYPE_IPV4)
	var out := PacketPeerUDP.new()
	if ip == "" or out.connect_to_host(ip, to) != OK: _say(failed, "The relay can't be found. Are you online?"); return
	var token := Crypto.new().generate_random_bytes(16); var cookie := PackedByteArray(); cookie.resize(8)
	var name_ := game.to_ascii_buffer(); name_.resize(12)
	var inside := false; var heard := Time.get_ticks_msec(); var asked := -1000; var pinged := 0; var ending := 0; var doors := {}   # guest -> their own socket to the host's ENet
	var door := PacketPeerUDP.new(); var known := false                                                               # the guest's one socket, that ENet talks to
	if not hosting and door.bind(0, "127.0.0.1") != OK: _say(failed, "No free port on this computer."); return
	while true:
		var now := Time.get_ticks_msec(); var quiet := true
		if _stop and ending == 0: ending = now + 250
		if ending and now > ending: break
		if not inside and now - asked > 500:
			asked = now; var b := ("H" if hosting else "J").to_ascii_buffer() + token + cookie + name_
			if hosting: b.append(seats)
			else: b.append_array(room.to_ascii_buffer())
			b.resize(64); out.put_packet(b)
		elif inside and now - pinged > 2000: pinged = now; out.put_packet("P".to_ascii_buffer() + token)
		if now - heard > PATIENCE:
			_say(closed if inside else failed, "The connection to the relay was lost." if inside else "The relay does not answer."); break
		for k in 400:                  # from the relay
			if out.get_available_packet_count() == 0: break
			var b := out.get_packet(); quiet = false
			if b.is_empty(): continue
			heard = now
			match b[0]:
				0x44:                  # D
					if hosting:
						if b.size() < 3: continue
						var g := b[1]
						if not doors.has(g): var d := PacketPeerUDP.new(); d.connect_to_host("127.0.0.1", port); doors[g] = d
						doors[g].put_packet(b.slice(2))
					elif known: door.put_packet(b.slice(1))
				0x43: if not inside: cookie = b.slice(1, 9); cookie.resize(8); asked = -1000
				0x52: if not inside: inside = true; code = b.slice(1, 6).get_string_from_ascii(); _say(opened, code)
				0x4B: if not inside: inside = true; code = room; _say(joined, door.get_local_port())
				0x4E: if not inside: _say(failed, WHY.get(b[1] if b.size() > 1 else 0, "The relay said no.")); out.close(); return
				0x50: ping = now - pinged
				0x47: if b.size() > 1 and doors.has(b[1]): doors[b[1]].close(); doors.erase(b[1])
				0x5A:
					_say(closed, "The host has left." if not hosting else "The relay was restarted. Open a new room."); out.close(); return
		if hosting:
			for g: int in doors:
				var d: PacketPeerUDP = doors[g]; var head := PackedByteArray([0x44, g])
				for k in 200:
					if d.get_available_packet_count() == 0: break
					out.put_packet(head + d.get_packet()); quiet = false
		else:
			for k in 200:
				if door.get_available_packet_count() == 0: break
				var b := door.get_packet(); quiet = false
				if not known: known = true; door.set_dest_address("127.0.0.1", door.get_packet_port())
				if inside: out.put_packet(PackedByteArray([0x44]) + b)
		if quiet: OS.delay_usec(1000)
	out.put_packet("X".to_ascii_buffer() + token); OS.delay_msec(5); out.close(); door.close()
