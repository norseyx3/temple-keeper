extends SceneTree
func _init():
	var net := NetSession.ensure(self)
	await process_frame
	net.my_name = "Watcher"
	net.chat_received.connect(func(w, s): print("client chat: ", w, ": ", s))
	print("client: ", net.join("127.0.0.1"))
	var t := 0.0
	while not (current_scene and current_scene.get("watching")) and t < 40.0:
		await create_timer(0.25).timeout
		t += 0.25
	print("client: watching=", current_scene != null and current_scene.get("watching"))
	await create_timer(8.0).timeout
	var g = current_scene
	net.say("hi from the watcher")
	net.ping(Vector3(3, 0, 4))
	await create_timer(1.0).timeout
	if g:
		print("client: acolytes %d followers %d enemies %d offerings %d mirror %d" % [g.acolytes.size(), g.followers.size(), g.enemies.size(), g.offerings, g.mirror.size()])
		var args := OS.get_cmdline_user_args()
		if args.size() > 0:
			g.rig.zoom = 12.0
			await create_timer(2.0).timeout
			root.get_viewport().get_texture().get_image().save_png(args[0])
	quit()
