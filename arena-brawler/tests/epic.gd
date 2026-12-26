extends SceneTree
## What a player is told when something goes wrong with Epic's service, with a stand-in for the plugin: tools/epic_test.sh fails
const Plug := preload("res://tests/epic/stand_in.gd")
var bad := 0
func _initialize() -> void: _go()
func expect(what: String, got, want) -> void: bad += int(got != want); print("ok    " if got == want else "WRONG ", what, "" if got == want else ": %s, not %s" % [got, want])
func line() -> Epic: var e := Epic.new(); root.add_child(e); return e
func part(p: String) -> Node: return root.get_node(p)
func _go() -> void:
	await process_frame; var dir := OS.get_environment("HOME"); expect("not offered without the plugin", Epic.here(), false)
	Plug.install(root, dir, "me"); await process_frame; expect("offered with it", Epic.here(), true)
	var f := ConfigFile.new(); f.load(Epic.file); f.set_value("epic", "client_id", " "); f.save(Epic.file); expect("not with an id missing", Epic.here(), false)
	f.set_value("epic", "client_id", "x"); f.save(Epic.file)
	for t in [["start", "Epic's service could not be started."], ["login", "Epic's service can't be reached. Are you online?"], ["relays", "Epic's relays are not available."], ["create", "Epic could not open a room."]]:
		part("HPlatform").on = false; part("HAuth").product_user_id = ""; Plug.trouble = t[0]; var x := line(); x.host("hubris", "Hya", 6); expect("trouble with " + t[0], await x.failed, t[1])
	Plug.trouble = ""; var h := line(); h.host("hubris", "Hya", 6); var code: String = await h.opened; expect("a code", Relay.is_code(code), true); expect("a way in", h.peer != null, true)
	var own := line(); own.join("hubris", "Hya", code); expect("own room", await own.failed, "That room was opened on this computer. Epic needs a second one to join it.")
	Plug.who = "you"; part("HAuth").product_user_id = "you"
	for t in [["", "zzzzz", Relay.WHY[1]], ["search", code, "Epic's service does not answer."], ["join", code, "Epic would not let you into that room."], ["full", code, Relay.WHY[2]]]:
		Plug.trouble = t[0]; var x := line(); x.join("hubris", "Bo", t[1]); expect("joining, " + (t[0] if t[0] else "wrong code"), await x.failed, t[2])
	Plug.trouble = ""; var o := line(); o.join("other", "Bo", code); expect("another game's code", await o.failed, Relay.WHY[1])
	var g := line(); g.join("hubris", "Bo", " " + code.to_lower()); await g.joined; expect("in, in small letters", g.peer != null, true); expect("knocks at the host", Plug.log_.back(), "to me")
	g.leave(); await process_frame; expect("a guest leaves the room", Plug.log_.back(), "left")
	var q := line(); q.host("hubris", "Bo", 6); await create_timer(0.03).timeout; q.leave(); await create_timer(0.4).timeout; expect("changed their mind", Plug.log_.back(), "destroyed"); expect("and it is gone", is_instance_valid(q), false)
	h.leave(); await create_timer(0.1).timeout; expect("the host's room is gone", DirAccess.get_files_at(dir).has("hubris_%s.room" % code), false)
	# the queue: the first opens a room, the second finds it, a match that has begun can't be found, and of two rooms the later gives way
	Plug.who = "me"; part("HAuth").product_user_id = "me"; var w := line(); w.seek("hubris", "Hya", "casual-1", 6); await w.opened; expect("a room in the queue", FileAccess.get_file_as_string("%s/hubris_%s.room" % [dir, w.code]), "me|casual-1")
	Plug.who = "you"; part("HAuth").product_user_id = "you"; var v := line(); v.seek("hubris", "Bo", "casual-1", 6); await v.joined; expect("the second goes to the first", Plug.log_.back(), "to me"); v.leave()
	w.shut(); w.peer.close(); await create_timer(0.1).timeout; var y := line(); y.seek("hubris", "Bo", "casual-1", 6); await y.opened; expect("a match under way is not found", y.peer != null, true); y.peer.close(); y.leave(); w.leave(); await create_timer(0.2).timeout
	var o2 := line(); o2.seek("hubris", "Bo", "casual-1", 6); await o2.opened; var f2 := FileAccess.open(dir + "/hubris_AAAAA.room", FileAccess.WRITE); f2.store_string("me|casual-1"); f2.close()
	var moved := [false]; o2.better.connect(func(): moved[0] = true); await create_timer(8.0).timeout; expect("the later room gives way", moved[0], true); o2.leave(); DirAccess.remove_absolute(dir + "/hubris_AAAAA.room")
	o2.peer.close(); Plug.trouble = "search"; var z := line(); z.seek("hubris", "Bo", "casual-1", 6); expect("the queue when the service is silent", await z.failed, "Epic's service does not answer."); Plug.trouble = ""; await create_timer(0.2).timeout
	expect("nothing left behind", root.get_children().filter(func(n): return n is Epic).size(), 0); print("epic fails: ", bad); quit()
