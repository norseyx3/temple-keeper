extends SceneTree
## Two-process LAN check: run this, then tests/net_client.gd, on the same machine.
func _init():
	Settings.ensure_loaded()
	Settings.unlock_all = true
	var net := NetSession.ensure(self)
	await process_frame
	net.my_name = "Host"
	print("host: ", net.host())
	var t := 0.0
	while net.players.size() < 2 and t < 30.0:
		await create_timer(0.25).timeout
		t += 0.25
	print("host: players ", net.players)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await create_timer(1.0).timeout
	net.say("hello from host")
	main.spawn_follower(Follower.Kind.HOPLITE, main.map.throne_cells[4] + Vector2i(0, 2))
	net.chat_received.connect(func(w, s): print("host chat: ", w, ": ", s))
	net.ping_received.connect(func(w, at): print("host ping: ", w, " ", at))
	await create_timer(30.0).timeout
	print("host: acolytes %d followers %d enemies %d offerings %d" % [main.acolytes.size(), main.followers.size(), main.enemies.size(), main.offerings])
	await create_timer(3.0).timeout
	quit()
