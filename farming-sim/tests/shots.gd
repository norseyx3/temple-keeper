extends SceneTree
## Pictures of the running game: xvfb-run godot --rendering-driver opengl3 --script res://tests/shots.gd -- OUTDIR [names]

var out := "/tmp"
var main: Main

func _initialize() -> void: _go.call_deferred()

func snap(n: String) -> void:
	for i in 12: await process_frame
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func field(s: State, at: Vector2i, ks: Array, rows := 3) -> void:
	for x in ks.size():
		for y in rows:
			var c := at + Vector2i(x, y)
			s.map().obj.erase(c)
			s.map().put(c, FarmMap.GRASS)
			s.map().soil[c] = {"wet": (x + y) % 3 != 0, "crop": ks[x], "age": int(Data.CROPS[ks[x]].days * [1.0, .7, 1.0, .4][y % 4]), "picks": 0, "ripe": 0, "ash": false, "dead": false}

func go(p: Vector2, m := 600.0) -> void:
	main.pos = p
	main.s.minute = m
	main._place_camera(1.0)

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	if args: out = args[0]
	var want := args.slice(1)
	var all := want.is_empty()
	seed(4)
	if all or "title" in want:
		var t = load("res://title.tscn").instantiate()
		root.add_child(t)
		await snap("title")
		t.queue_free()
		await process_frame
	main = load("res://main.tscn").instantiate()
	main.s = State.fresh(7)
	main.paused_by_test = true
	root.add_child(main)
	for i in 60: await process_frame
	var s := main.s
	if all or "start" in want: await snap("start")
	field(s, Vector2i(8, 10), ["barley", "barley", "hyacinth", "narcissus", "anemone", "grapes", "heliotrope", "gourd", "cabbage", "saffron", "pomegranate", "moly", "teeth"], 4)
	s.sown = [{"name": "Echion", "days": 6}, {"name": "Udaeus", "days": 6}]
	s.favour = {"demeter": 700, "zeus": 300, "poseidon": 90, "apollo": 0, "dionysus": 300, "hades": 90}
	s.offered_today = {"demeter": true, "apollo": true}
	for k in ["barley:1", "hyacinth", "moly:2", "grapes", "ash"]: s.give(k, 7)
	main.arrive()
	main.hud.refresh()
	if all or "farm" in want:
		go(Vector2(14, 14.5))
		await snap("farm")
	if all or "dusk" in want:
		go(Vector2(12, 9), 1230)
		await snap("dusk")
	if all or "altars" in want:
		go(Vector2(29.5, 9))
		await snap("altars")
	if all or "panels" in want:
		main.hud.open_hermes(); await snap("hermes")
		s.offered_today.clear()
		main.hud.open_altar("demeter"); await snap("altar")
		main.hud.open_almanac(1); await snap("almanac")
		main.hud.open_gods(); await snap("gods")
		main.hud.open_bag(); await snap("bag")
		main.hud.close()
	if all or "seasons" in want:
		for d in [17, 25]:
			s.day = d
			s.weather = "snow" if d == 25 else "rain"
			main.arrive()
			go(Vector2(15, 12))
			for i in 60: await process_frame
			await snap("season_%d" % d)
	if all or "under" in want:
		s.day = 25
		s.here = "under"
		field(s, Vector2i(9, 9), ["asphodel", "asphodel", "mint", "poppy", "nightshade", "mandrake", "poppy"], 4)
		main.arrive()
		go(Vector2(13.5, 11))
		await snap("under")
	quit()
