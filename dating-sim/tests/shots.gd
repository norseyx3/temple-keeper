extends SceneTree
## Saves pictures of the screens.
##   xvfb-run -a godot --rendering-driver opengl3 --script res://tests/shots.gd -- /tmp/shots [name ...]

var main: Control
var out := "/tmp/shots"
var only: Array = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size():
		out = args[0]
		only = Array(args).slice(1)
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	var game := root.get_node("Game")
	game.settings.calm = true
	game.settings.big_text = OS.has_environment("BIG")   # how it looks on a phone
	game.settings.text_speed = 99999.0
	game.settings.music = 0.0
	game.settings.sounds = 0.0
	game.settings.fullscreen = false
	game.slot = 98
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await shot("title")
	main.go("create")
	await shot("create")
	game.reset()
	game.s.name = "Hya"
	for p in ["pyle", "manto", "kline", "asterion", "arges", "thronos", "mene"]:
		game.person(p).talked = 1
	for e in [["manto", "love"], ["kline", "friend"], ["arges", "love"], ["thronos", "spurned"], ["asterion", "friend"]]:
		game.person(e[0]).ending = e[1]
	game.s.day = 2
	for place in root.get_node("Story").PLACES:
		if wanted("place_" + place):
			game.s.place = place
			main.go("place")
			await shot("place_" + place)
	if wanted("gift"):
		game.s.place = "hall"
		game.s.finds = {"hall": "cheese"}
		game.s.bag = {"fig": 1, "ribbon": 2, "shell": 1, "bell": 1, "lily": 1, "stick": 1}
		game.s.flags["tried pyle bell"] = 2
		game.s.flags["tried pyle fig"] = 1
		main.go("place")
		await shot("gift_find")
		main.screen._ask(root.get_node("Story").people.pyle)
		await shot("gift_ask")
		main.go("place")
		await process_frame
		main.screen._give(root.get_node("Story").people.pyle)
		await shot("gift_give")
	main.go("frieze")
	await shot("frieze")
	main.go("settings", "place")
	await shot("settings")
	for t in [["manto", "manto.1", "shrine", 2], ["mitos", "mitos.2", "labyrinth", 3], ["thronos", "thronos.3", "throne", 2], ["aithe", "aithe.5", "hall", 1], ["masks", "masks.1", "hall", 5], ["talos", "talos.1", "cove", 4], ["", "prologue", "gate", 9], ["", "heard.throne.sisters", "throne", 4], ["", "letter.keraunos", "dorm", 1], ["", "event.poseidon", "dorm", 5]]:
		if wanted("talk_" + t[1].get_slice(".", 0)):
			game.s.place = t[2]
			main.talk(t[0], t[1])
			for i in t[3]:
				await process_frame
				await process_frame
				main.screen.tap()
			await shot("talk_" + t[1].get_slice(".", 0))
	for g in ["bones", "stars", "maze", "orange", "lyre", "nothing"]:
		if wanted("game_" + g):
			game.s.place = "hall"
			main.talk("arges", "arges.love_1")
			await process_frame
			main.screen._play(g)
			for i in 150:
				await process_frame
				if g != "nothing" and i % 9 == 0:
					main.screen.bot()
			await shot("game_" + g)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.path(98)))
	quit()


func wanted(n: String) -> bool:
	return only.is_empty() or only.any(func(o): return n.begins_with(o))


func shot(n: String) -> void:
	if not wanted(n):
		return
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
