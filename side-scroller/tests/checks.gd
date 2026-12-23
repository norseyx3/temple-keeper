extends SceneTree
## Plays short scenes in the real game and checks what happens.
## godot --headless --fixed-fps 60 --script res://tests/checks.gd

var main: Node
var g: Node
var fails := 0
var count := 0

func _initialize() -> void:
	_run.call_deferred()

func ok(what: bool, name_: String) -> void:
	count += 1
	if not what:
		fails += 1
		print("FAIL ", name_)

func wait(n: int) -> void:
	for i in n: await physics_frame

func press(a: String, n := 2) -> void:
	Input.action_press(a)
	await wait(n)
	Input.action_release(a)
	await wait(1)

func at(room: String, x: int, y: int) -> void:
	main.fade = 0.0
	main.busy = false
	main.player.dead = false
	main.player.locked = false
	main.player.resting = false
	main.player.auto_t = 0.0
	main.player.inv_t = 0.0
	main.stop_t = 0.0
	main.player.m.stop()
	main.ui.set_mode("play")
	g.hp = g.max_hp
	main.fallen = {}
	main.enter_room(room, Vector2(x, y))
	await wait(3)

func talk_through() -> void:
	main.player.locked = false
	await press("up")
	for i in 90:
		if main.ui.mode == "play": break
		await press("jump")
		await wait(8)
	await wait(5)

func _run() -> void:
	g = root.get_node("G")
	g.saving_on = false
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await wait(3)
	ok(main.ui.mode == "title", "opens on the title")
	g.set_flag("begun")
	main.playing = true
	main.player.visible = true
	var story = load("res://scripts/story.gd")
	var world = load("res://scripts/world.gd")
	var fig = load("res://scripts/figure.gd")

	# Every room loads, and everything in it is known to the game
	for id: String in world.rooms:
		await at(id, 2, 2)
		main.set_physics_process(false)
		for th: Dictionary in world.rooms[id].things:
			match th.k:
				"person":
					ok(fig.CAST.has(th.v) and story.NAMES.has(th.v), "person drawn and named: " + th.v)
					var script: Array = story.talk(th.v)
					ok(script.size() > 0 and script[0] != "...", "has lines: " + th.v)
				"tablet": ok(story.TABLETS.has(th.v), "tablet text: " + th.v)
				"charm": ok(story.CHARMS.has(th.v), "keepsake: " + th.v)
				"power": ok(story.POWERS.has(th.v), "power: " + th.v)
				"boss": ok(main._make_boss(th.v).get_script() != load("res://scripts/foe.gd"), "boss: " + th.v)
		main.set_physics_process(true)

	# After the ending, people have one new thing to say, then go back to themselves
	g.set_flag("ended")
	for id: String in story.LATER:
		ok(story.NAMES.has(id), "named: " + id)
		g.set_flag("met_" + id)
		ok(story.after(id)[0] == "!flag later_" + id, "something new to say: " + id)
		g.set_flag("later_" + id)
		ok(story.after(id) == story.talk(id), "and then the usual: " + id)
	g.flags = {"begun": true}

	# The art folder: a picture replaces a drawing, frames are counted, odd files are named
	var art = load("res://scripts/art.gd")
	var dir := OS.get_temp_dir().path_join("bloom_art_test")
	for d in ["foes", "tiles", "hyacinth"]: DirAccess.make_dir_recursive_absolute(dir.path_join(d))
	for e: Array in [["foes/mourner", 768, 144], ["foes/mourner_typo", 192, 144], ["tiles/ground", 48, 48], ["tiles/ground_2", 48, 48], ["tiles/top", 48, 48], ["hyacinth/idle", 128, 128]]:
		Image.create(e[1], e[2], false, Image.FORMAT_RGBA8).save_png(dir.path_join(e[0] + ".png"))
	art.folder = dir
	art.reload()
	ok(art.frames(art.get_tex("foes/mourner"), art.FOE_BOX) == 4, "a strip of four frames")
	ok(art.hero("dash", true) != null, "one picture of him does for every pose")
	ok(art.tile("moon", "ground", 0.9) == art.get_tex("tiles/ground_2"), "tile variants are mixed in")
	var said: String = "\n".join(art.report())
	ok(said.contains("NOT USED  foes/mourner_typo") and said.contains("STRETCHED tiles/top") and said.count("ok  ") == 4, "the check names what's wrong")
	await at("meadow", 23, 25)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F5
	key.pressed = true
	main.ui._input(key)
	ok(FileAccess.file_exists(dir.path_join("_check.txt")) and main.ui.small.begins_with("Art read again: 4 fine, 2"), "F5 reads the folder again (%s)" % main.ui.small)
	await wait(20)
	art.folder = "/nowhere"
	art.reload()

	# Striking: damage, memory, death, obols
	await at("wake", 34, 13)
	main.foes.clear()
	var f = main._foe("mourner", main.player.m.pos + Vector2(50, 0))
	main.player.m.face = 1
	g.memory = 0.0
	await press("attack")
	await wait(4)
	ok(f.hp < 10.0, "a swing hurts")
	ok(g.memory > 0.0, "a swing fills memory")
	main.player.inv_t = 9.0
	await wait(20)
	f.pos = main.player.m.pos + Vector2(45 * main.player.m.face, 0)
	await press("attack")
	await wait(12)
	ok(not is_instance_valid(f) or f.dead, "two swings end a mourner")
	ok(main.coins.size() > 0 or g.obols > 0, "it drops obols")

	# Bouncing off a foe
	await at("wake", 34, 13)
	f = main._foe("mourner", main.player.m.pos + Vector2(0, 0))
	f.touch = 0
	main.player.m.pos.y -= 110
	Input.action_press("down")
	await wait(2)
	await press("attack")
	var up := false
	for i in 14:
		await wait(1)
		up = up or main.player.m.vel.y < -200
	Input.action_release("down")
	ok(up, "striking down bounces")

	# Healing
	await at("wake", 34, 13)
	g.hp = 3
	g.memory = 99.0
	Input.action_press("focus")
	await wait(75)
	Input.action_release("focus")
	ok(g.hp == 4, "holding focus heals one petal (%d)" % g.hp)

	# Throwing
	g.can_throw = true
	g.memory = 99.0
	await wait(5)
	await press("focus", 3)
	await wait(2)
	ok(not main.player.disc.is_empty(), "tapping focus throws")
	await wait(90)
	ok(main.player.disc.is_empty(), "the discus comes back")

	# Walking between rooms
	await at("wake", 41, 13)
	Input.action_press("right")
	await wait(80)
	Input.action_release("right")
	ok(main.room_id == "meadow", "walking right leads to the meadow (%s)" % main.room_id)
	await wait(60)
	Input.action_press("left")
	await wait(110)
	Input.action_release("left")
	ok(main.room_id == "wake", "and back")

	# Thorns
	await at("meadow", 23, 25)
	Input.action_press("right")
	await wait(50)
	Input.action_release("right")
	await wait(60)
	ok(g.hp == g.max_hp - 1, "thorns cost one petal")
	ok(main.player.m.pos.x < 25 * 48.0 and not main.busy, "and send you back")

	# Dying: obols stay behind, you wake at the bench
	await at("wake", 34, 13)
	g.obols = 50
	g.hp = 1
	main.player.hurt(1, 0.0)
	await wait(260)
	ok(g.obols == 0 and g.lost_obols == 50, "dying drops obols")
	ok(not main.player.dead and g.hp == g.max_hp, "you wake again")
	await at("wake", 34, 13)
	for o in main.props:
		if o.kind == "bloom":
			main.player.m.pos = o.pos
	await wait(4)
	ok(g.obols == 50, "and can pick them up")

	# Resting
	await at("grove", 19, 12)
	g.hp = 2
	await press("up")
	await wait(4)
	ok(g.hp == g.max_hp and g.bench_room == "grove", "benches heal and save")
	await wait(10)
	await press("jump")
	ok(not main.player.locked, "you can stand up")

	# The boss: gate shuts, he can be beaten, and what follows happens
	for b: Array in [["irkalla", 8, 13, "namtar"], ["mouth", 14, 15, "lethe"], ["summit", 14, 15, "zephyrus"], ["dance", 12, 15, "macuil"], ["margins", 14, 15, "scholiast"], ["tribunal", 10, 15, "inspector"], ["arena", 10, 17, "monychus"]]:
		await at(b[0], b[1], b[2])
		await wait(10)
		ok(main.fighting and main.grid.gate_shut, "the gate shuts: " + b[3])
		main.player.inv_t = 9999.0
		for i in 2400:
			if main.boss == null or main.boss.state == "fall":
				break
			main.boss.hit(5.0, Vector2.RIGHT)
			if main.boss.state == "flood" and not main.boss.names.is_empty():
				main.player.m.pos = main.boss.names[0].p
			await wait(12)
		await wait(400)
		ok(g.flag("boss_" + b[3]) and not main.fighting, "beaten: " + b[3])
	# Enkidu and Gilgamesh find each other; two keepsakes do what they say
	await at("dust", 35, 21)
	await talk_through()
	ok(g.flag("met_enkidu"), "Enkidu talks")
	await at("gates", 19, 39)
	await talk_through()
	ok(g.flag("reunited"), "Gilgamesh hears where he is")
	await wait(10)
	ok(not main.props.any(func(o) -> bool: return o.arg == "gilgamesh"), "and runs")
	await at("dust", 38, 21)
	ok(main.props.any(func(o) -> bool: return o.arg == "gilgamesh"), "and gets there")
	await talk_through()
	ok("plant" in g.charms, "the plant of heartbeat")
	await at("den", 9, 12)
	g.worn = ["plant", "stars"]
	g.hp = 1
	await wait(760)
	ok(g.hp == 2, "a last petal grows back")
	f = main._foe("mourner", main.player.m.pos + Vector2(90, 0))
	main.player.hurt(1, 0)
	ok(f.hp < 10.0, "starlight strikes back")
	g.worn = []

	# Thamyris: fight one again, lose one, sing all six
	ok(main.songs().size() == 8, "seven fights and the long one (%d)" % main.songs().size())
	await at("grove", 28, 12)
	g.obols = 40
	main.start_song(["inspector"])
	await wait(30)
	ok(main.fighting and main.boss != null and main.boss.kind == "inspector", "the song begins")
	g.hp = 1
	main.player.inv_t = 0.0
	main.hurt_player(1)
	await wait(130)
	ok(main.room_id == "grove" and g.obols == 40 and g.hp == g.max_hp and main.song.is_empty(), "falling in a song costs nothing")
	for ids: Array in [["namtar"], ["monychus", "inspector"]]:
		main.start_song(ids)
		for i in 2400:
			await wait(4)
			if main.song.is_empty(): break
			main.player.inv_t = 9999.0
			if main.boss and main.boss.awake and main.boss.state != "fall":
				main.boss.hit(30.0, Vector2.RIGHT)
				if main.boss.state == "flood" and not main.boss.names.is_empty():
					main.player.m.pos = main.boss.names[0].p
		ok(main.song.is_empty() and main.room_id == "grove", "sung to the end: %d (%s)" % [ids.size(), main.song])
	ok(g.flag("sung_all") and float(g.flags.get("best:all", 0)) > 0.0, "a time is kept")
	await at("arena", 29, 17)
	var found := false
	for o in main.props:
		found = found or (o.kind == "person" and o.arg == "caeneus")
	ok(found, "Caeneus climbs out")
	await at("arena", 29, 17)
	await press("up")
	for i in 60:
		if main.ui.mode == "play": break
		await press("jump")
		await wait(8)
	await wait(5)
	ok(g.abil & 8, "Caeneus teaches the slam")

	# Rising air carries you up
	await at("landing", 18, 22)
	await wait(75)
	ok(main.player.m.pos.y < 11 * 48.0, "wind lifts (%d)" % main.player.m.pos.y)

	# The discus Zephyrus throws can be sent back
	await at("summit", 14, 15)
	g.flags.erase("boss_zephyrus")
	await at("summit", 14, 15)
	await wait(5)
	var hp0: float = main.boss.hp
	main.boss.state = "intro"
	main.boss.st = -9.0
	main.player.inv_t = 999.0
	main.player.m.face = 1
	main.disc_at(main.player.m.pos + Vector2(60, -30), Vector2(-1, 0))
	await press("attack")
	await wait(70)
	ok(main.boss.hp < hp0 - 10.0, "striking the discus sends it back")
	g.set_flag("boss_zephyrus")

	# The golden jar saves you once
	await at("wake", 34, 13)
	main.jar_used = false
	g.worn = ["jar"]
	g.hp = 1
	main.player.hurt(1, 0.0)
	ok(g.hp == 1 and not main.player.dead, "the jar holds once")
	g.worn = []

	# The shop
	await at("grove", 14, 13)
	g.obols = 500
	await press("up")
	for i in 60:
		if main.ui.mode == "shop": break
		await press("jump")
		await wait(8)
	ok(main.ui.mode == "shop", "the tray opens after talking")
	await wait(20)
	var cost := g.obols as int
	await press("jump")
	ok(g.obols == cost - 80 and g.petals == 1, "buying a petal")
	main.ui.set_mode("play")
	main.player.locked = false

	# Travelling by the roots
	g.has_map = true
	await at("grove", 19, 12)
	await press("up")
	await wait(10)
	await press("map")
	ok(main.ui.mode == "map", "the map opens while resting")
	main.ui.pick = main.benches().find("wake")
	await wait(12)
	await press("jump")
	await wait(80)
	ok(main.room_id == "wake" and main.player.resting and not main.busy, "roots carry you to another bench (%s)" % main.room_id)
	main.player.resting = false
	main.player.locked = false

	# The end, and back to the title with the road still open
	await at("thin", 26, 15)
	await press("up")
	for i in 90:
		if main.ui.mode == "ending": break
		await press("jump")
		await wait(6)
	ok(main.ui.mode == "ending" and g.flag("ended"), "Apollo's words lead to the ending")
	for i in 12:
		if main.ui.mode == "title": break
		await wait(100)
		await press("jump")
	ok(main.ui.mode == "title" and not main.playing, "the pages lead back to the title")
	main.playing = true
	main.player.visible = true

	# Save and load
	g.saving_on = true
	g.save_path = "user://check_save.json"
	g.obols = 77
	g.save_game()
	g.obols = 0
	ok(g.load_game() and g.obols == 77 and g.flag("met_caeneus"), "saving and loading")
	DirAccess.remove_absolute(g.save_path)
	g.saving_on = false
	print("%d checks, %d failed" % [count, fails])
	quit(1 if fails else 0)
