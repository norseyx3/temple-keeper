extends SceneTree
## A scripted player for balance checks. It plays a simple, sensible game: digs out
## gold, tunnels to the Pilgrim Gate, builds rooms, zaps intruders, summons Acolytes,
## builds a Penitentiary, and finally marches Zeus and his Hoplites on Poseidon.
## Prints a status line every minute.
##   godot --headless --fixed-fps 60 --script res://tests/bot.gd -- 30

var main
var map: GameMap
var home: Vector2i
var attack_at_hoplites := 6
var _marched := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var minutes := 30
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		minutes = int(args[0])
	if args.size() > 1:
		attack_at_hoplites = int(args[1])
	if args.size() > 2:
		var ms: GDScript = load("res://scripts/main.gd")
		ms.level = int(args[2])
	if OS.get_environment("BOT_DIFF") != "":
		Settings.ensure_loaded()
		Settings.difficulty = int(OS.get_environment("BOT_DIFF"))
	Challenges.current = OS.get_environment("BOT_CHALLENGE")   # (v0.4.266)
	if OS.get_environment("BOT_BIOME") != "":
		load("res://scripts/main.gd").biome_override = OS.get_environment("BOT_BIOME")
	Settings.ensure_loaded()
	Settings.unlock_all = OS.get_environment("BOT_RESEARCH") != "1"   # the bot's build order assumes every room
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	map = main.map
	home = map.throne_cells[4]
	_opening()
	var t0 := Time.get_ticks_msec()
	for m in minutes:
		var tm := Time.get_ticks_usec()
		for s in 60:
			for i in 60:
				await process_frame
			_think(m * 60 + s)
			if main.result != "":
				break
		var hop := 0
		var ora := 0
		for f in main.followers:
			if f.kind == Follower.Kind.HOPLITE: hop += 1
			else: ora += 1
		var ms_frame := float(Time.get_ticks_usec() - tm) / 3600.0 / 1000.0
		print("min %2d  %.2f ms/frame  offerings %4d  faith %4d  throne %4d  zeus %s  rival %4d  raids %d  enemies %d  ac %d  hop %d  ora %d  rooms %d  result '%s'" % [
			m + 1, ms_frame, main.offerings, int(main.faith), int(main.throne_hp), "dead" if main.zeus.dead else "%3d" % int(main.zeus.hp),
			int(main.rival_throne_hp), main.raids_sent, main.enemies.size(), main.acolytes.size(), hop, ora, map.rooms.size(), main.result])
		if OS.get_environment("BOT_ENEMIES") != "":
			for e in main.enemies:
				print("    kind ", e.kind, " thief ", e.thief, " loot ", e.loot, " guard ", e.guard, " at ", e.cell(), " subdued ", e.subdued, " route ", e._route.size(), " dig ", e._dig_cell)
		if OS.get_environment("BOT_CAPTIVES") != "":
			for e in main.enemies:
				if e.subdued and e.cell_in_prison.x < 0:
					print("    captive ", e.kind_name(), " at ", e.cell(), " left ", int(e.captive_left), " carrier ", e.carrier, " walk ", map.is_walkable(e.cell()), " prison ", main.prison_space(), " cell ", map.nearest_room_cell(Rooms.PRISON, e.cell(), true), " tile ", map.get_tile(e.cell()))
		if main.result != "":
			break
	if OS.get_environment("BOT_MESSAGES") != "":   # every on-screen message, to judge how busy it feels
		for e in main.message_log:
			print("  msg %5.0fs  %s" % [e[0], e[1]])
	print("real time %.1fs" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()

func _opening() -> void:
	# Gold to the east, a big room area west and north, and a tunnel to the gate.
	map.toggle_marks(Rect2i(home + Vector2i(4, -1), Vector2i(2, 2)), true)
	var gate := map.gate_center()
	map.toggle_marks(Rect2i(home + Vector2i(0, 4), Vector2i(1, gate.y - home.y - 4 + 1)), true)
	map.toggle_marks(Rect2i(Vector2i(home.x, gate.y), Vector2i(gate.x - home.x - 1, 1)), true)

var _expanded := false

func _think(sec: int) -> void:
	if map.gate_owned and not _expanded:
		_expanded = true
		print("  [bot] gate claimed at %ds" % sec)
		map.toggle_marks(Rect2i(home + Vector2i(-9, -3), Vector2i(6, 7)), true)
		map.toggle_marks(Rect2i(home + Vector2i(-3, -9), Vector2i(7, 6)), true)
	if sec == 600:
		map.toggle_marks(Rect2i(home + Vector2i(-9, 4), Vector2i(6, 5)), true)   # room for a bigger army
	# Mark gold we can see within reach.
	if sec % 15 == 0 and map.marked.size() < 6:
		# Tunnel to the nearest unmarked gold (a player would see it through the dark).
		var best := Vector2i(-1, -1)
		var best_d := 1e9
		for y in range(home.y - 16, home.y + 17):
			for x in range(home.x - 10, home.x + 22):
				var c := Vector2i(x, y)
				var t := map.get_tile(c)
				if (t == Tiles.GOLD or (t == Tiles.ORICHALCUM and sec > 480)) and not map.marked.has(c):
					var d := c.distance_to(home)
					if d < best_d:
						best_d = d
						best = c
		if best.x >= 0:
			var p := home
			while p != best:
				if absi(best.x - p.x) > absi(best.y - p.y):
					p.x += signi(best.x - p.x)
				else:
					p.y += signi(best.y - p.y)
				if Tiles.is_diggable(map.get_tile(p)):
					map.set_mark(p, true)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if map.get_tile(best + d) == map.get_tile(best):
					map.set_mark(best + d, true)
	_build()
	# Zap intruders on our floor; summon Acolytes while we have few.
	for e in main.enemies:
		if is_instance_valid(e) and not e.dead and e.visible and not e.guard and main.power_available(Powers.LIGHTNING):
			if main.cast_power(Powers.LIGHTNING, e.cell()):
				break
	if main.acolytes.size() < 6 and main.faith >= main.power_cost(Powers.SUMMON, GameMap.cell_to_world(home)):
		main.cast_power(Powers.SUMMON, home + Vector2i(0, 2))
	# Endgame: march on Poseidon with an escort.
	var hop := 0
	for f in main.followers:
		if f.kind == Follower.Kind.HOPLITE and f.level >= 2:
			hop += 1
	# After 15 minutes, settle for half the escort (bigger maps cap the army lower).
	var need: int = attack_at_hoplites if sec < 900 else maxi(4, attack_at_hoplites / 2)
	if not main.zeus.dead and hop >= need and sec % 20 == 0:
		if not _marched:
			print("  [bot] marching on Poseidon at %ds with %d trained Hoplites" % [sec, hop])
			_marched = true
		# Fortified walls now stop raiders for 90s, so raids rarely open a road: dig our own.
		var rc: Vector2i = map.rival_center()
		if map.find_path(main.zeus.cell(), rc + Vector2i(-2, 0)).is_empty():
			var x0 := mini(home.x, rc.x)
			var x1 := maxi(home.x, rc.x)
			for x in range(x0, x1 + 1):
				var tc := Vector2i(x, home.y)
				if Tiles.is_diggable(map.get_tile(tc)) and not map.marked.has(tc):
					map.set_mark(tc, true)
			var y0 := mini(home.y, rc.y)
			var y1 := maxi(home.y, rc.y)
			for y in range(y0, y1 + 1):
				var tc2 := Vector2i(rc.x - 2, y)
				if Tiles.is_diggable(map.get_tile(tc2)) and not map.marked.has(tc2):
					map.set_mark(tc2, true)
		for f in main.followers:
			if f.kind == Follower.Kind.HOPLITE and not main.hand.has(f):
				main.pick_up(f)
		var near: Vector2i = main.zeus.cell()
		for i in main.hand.size():
			main.drop_at(near)
		main.zeus.order_attack_throne(map.rival_center())

const PLAN := [[Rooms.DORMITORY, 4], [Rooms.BARRACKS, 4], [Rooms.GROVE, 3], [Rooms.DORMITORY, 6], [Rooms.BARRACKS, 6], [Rooms.TREASURY, 4],
	[Rooms.SHRINE, 9], [Rooms.PRISON, 3], [Rooms.DORMITORY, 12], [Rooms.GROVE, 8], [Rooms.BARRACKS, 10],
	[Rooms.DORMITORY, 16], [Rooms.GROVE, 10]]

func _build() -> void:
	for step in PLAN:
		var r: int = step[0]
		if map.room_count(r) >= step[1]:
			continue
		if main.offerings < Rooms.INFO[r]["cost"] + 150:
			return
		for y in range(home.y - 10, home.y + 11):
			for x in range(home.x - 10, home.x + 6):
				var c := Vector2i(x, y)
				if map.get_tile(c) == Tiles.CLAIMED and not map.rooms.has(c) and absi(x - home.x) + absi(y - home.y) > 3:
					if main.place_room(c, r):
						return
		return
