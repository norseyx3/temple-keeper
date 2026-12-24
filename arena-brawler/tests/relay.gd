extends SceneTree
## What a player is told when something goes wrong with the relay. Run by tools/relay_test.sh fails: it needs a relay at 127.0.0.1:24650.
var bad := 0
func _initialize() -> void: _go()
func line() -> Relay: var r := Relay.new(); root.add_child(r); return r
func expect(what: String, got, want) -> void: bad += int(got != want); print("ok    " if got == want else "WRONG ", what, "" if got == want else ": %s, not %s" % [got, want])
func _go() -> void:
	await process_frame; var at := "127.0.0.1:24650"
	var a := line(); a.join(at, "hubris", "zzzzz"); expect("wrong code", await a.failed, Relay.WHY[1])
	var h := line(); h.host(at, "hubris", 24547, 1); var code: String = await h.opened; expect("a code", Relay.is_code(code), true)
	var o := line(); o.join(at, "other", code); expect("another game's code", await o.failed, Relay.WHY[1])
	var g := line(); g.join("localhost:24650", "hubris", code.to_lower()); expect("in, by name and in small letters", (await g.joined) > 0, true)
	var f := line(); f.join(at, "hubris", code); expect("full", await f.failed, Relay.WHY[2])
	h.leave(); expect("the host leaves", await g.closed, "The host has left.")
	var n := line(); n.host("127.0.0.1:1", "hubris", 24547, 1); expect("no relay there", await n.failed, "The relay does not answer.")
	var h2 := line(); h2.host(at, "hubris", 24547, 1); await h2.opened; OS.execute("pkill", ["-f", "relay/server.py --port 24650"]); expect("the relay goes away", await h2.closed, "The connection to the relay was lost.")
	await create_timer(0.5).timeout; expect("nothing left behind", root.get_child_count() <= 1, true); print("relay fails: ", bad); quit()
