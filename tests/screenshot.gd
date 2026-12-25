extends SceneTree
## Saves a screenshot of the level after some digging. Needs a display (not --headless):
##   godot --rendering-driver opengl3 --fixed-fps 60 --script res://tests/screenshot.gd -- out.png

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var out := "user://screenshot.png"
	Settings.ensure_loaded()
	Settings.unlock_all = true
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var main_script = load("res://scripts/main.gd")
	main_script.biome_override = args[2] if args.size() > 2 and args[1] == "biome" else ""
	main_script.tutorial = args.size() > 1 and args[1] == "tutorial"
	Settings.matte = args.size() > 1 and args[1] == "matte"
	Settings.classic_view = OS.get_environment("CLASSIC") == "1"   # before/after pictures of the camera (v0.4.363)
	if args.size() > 1 and args[1] == "uiscale":
		Settings.ui_scale = 1.25
		Settings.apply_ui_scale()
	if args.size() > 1 and args[1] == "uiart":   # the starter UI templates, as if Hya dropped them in
		UiArt.dir = "res://docs/ui_templates/"
		UiArt.clear_cache()
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	var home: Vector2i = main.map.throne_cells[4]
	main.map.toggle_marks(Rect2i(home + Vector2i(4, -1), Vector2i(6, 2)), true)
	main.map.toggle_marks(Rect2i(home + Vector2i(-1, -8), Vector2i(2, 5)), true)
	main.zeus.selected = true
	# Milestone 2: some rooms and followers.
	var ring := []
	for y in range(-3, 4):
		for x in range(-3, 4):
			if absi(x) > 1 or absi(y) > 1:
				ring.append(home + Vector2i(x, y))
	main.offerings = 3000
	for i in 3: main.place_room(ring[i], Rooms.TREASURY)
	for i in range(3, 7): main.place_room(ring[i], Rooms.DORMITORY)
	for i in range(7, 10): main.place_room(ring[i], Rooms.GROVE)
	for i in range(10, 19): main.place_room(ring[i], Rooms.SHRINE)
	for i in range(19, 22): main.place_room(ring[i], Rooms.BARRACKS)
	main.place_room(ring[22], Rooms.DOOR)
	main.offerings = 2000
	main.spawn_follower(Follower.Kind.HOPLITE, home)
	main.spawn_follower(Follower.Kind.ORACLE, home)
	main.spawn_follower(Follower.Kind.ORACLE, home)
	for i in 60 * 12:
		await process_frame
	main.rig.position = GameMap.cell_to_world(home) + Vector3(2, 0, 1)
	if args.size() > 1 and args[1] == "walls":
		# Fortify every rock wall touching the temple to show off wall art.
		for y in range(-8, 9):
			for x in range(-8, 9):
				var wc: Vector2i = home + Vector2i(x, y)
				if main.map.get_tile(wc) != Tiles.ROCK:
					continue
				for d in GameMap.DIRS + GameMap.DIAGONALS:
					if Tiles.is_owned_floor(main.map.get_tile(wc + d)):
						main.map.set_tile(wc, Tiles.FORTIFIED)
						if args.size() > 2 and args[2] == "cyc" and x < 0:
							main.map.cyclopean[wc] = true
						if args.size() > 2 and args[2] == "sides" and wc.y < home.y - 2:
							main.map.wall_owner[wc] = 2 if wc.x < home.x else 3   # spare sides' recoloured walls
						break
		main.map._dirty = true
		main.rig.position = GameMap.cell_to_world(home) + Vector3(0, 0, -1)
		main.rig.rotation.y = PI
	if args.size() > 1 and args[1] == "fight":
		for x in range(4, 9):
			main.map.dig(home + Vector2i(x, 0))
		main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(7, 0))
		main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(8, 0))
		main.spawn_enemy(Enemy.Kind.PRIEST, home + Vector2i(8, 0))
		main.spawn_enemy(Enemy.Kind.BREAKER, home + Vector2i(8, 0))
		main.spawn_enemy(Enemy.Kind.SIREN, home + Vector2i(8, 0))
		main.zeus.position = GameMap.cell_to_world(home + Vector2i(3, 0))
		main.faith = 500
		for i in 50:
			await process_frame
		main.cast_power(Powers.LIGHTNING, home + Vector2i(7, 0))
		for i in 3:
			await process_frame
		main.rig.position = GameMap.cell_to_world(home + Vector2i(5, 0))
		main.rig.zoom = 10.0
		main.announce("Tidecallers have broken into your temple!", Color(1.0, 0.35, 0.3))
		main.announce("A Hoplite has come through the Pilgrim Gate.", Color(0.7, 0.9, 1.0))
	if args.size() > 1 and args[1] == "rival":
		main.map.reveal_all()
		if args.size() > 2:
			main.raise_wyrm()
		main.rig.position = GameMap.cell_to_world(main.map.rival_center())
		for x in range(-6, 4):
			main.map.dig(main.map.rival_center() + Vector2i(x, -4))
		main.rig.zoom = 12.0
	if args.size() > 1 and args[1] == "controls":
		var cl := CanvasLayer.new()
		cl.layer = 20
		main.add_child(cl)
		cl.add_child(ControlsPanel.new())
	if args.size() > 1 and args[1] == "options":
		var ol := CanvasLayer.new()
		ol.layer = 20
		main.add_child(ol)
		ol.add_child(Settings.make_panel(Callable()))
	if args.size() > 1 and args[1] == "overlay":
		main.toggle_room_overlay()
		main.rig.zoom = 14.0
	if args.size() > 1 and args[1] == "band":
		var bc: Vector2i = main.waiting.keys()[0]
		main.rig.position = GameMap.cell_to_world(bc)
		main.rig.zoom = 9.0
		if args.size() > 2:
			main.map.reveal_circle(bc, 5.0)
	if args.size() > 1 and args[1] == "bridge":
		var by: int = main.map.height / 2 - 5
		var x0 := 26
		while main.map.get_tile(Vector2i(x0 + 1, by)) != Tiles.WATER:
			x0 += 1
		main.map.set_tile(Vector2i(x0, by), Tiles.CLAIMED)
		main.map.set_tile(Vector2i(x0 - 1, by), Tiles.CLAIMED)
		main.offerings = 2000
		var bx := x0 + 1
		while main.map.get_tile(Vector2i(bx, by)) == Tiles.WATER:
			main.place_room(Vector2i(bx, by), Rooms.BRIDGE)
			bx += 1
		if args.size() > 2 and args[2] == "turn":
			# A branch going south from the bridge (a T), which then turns east (an L).
			for wy in range(1, 6):
				for wx in range(1, 9):
					main.map.set_tile(Vector2i(x0 + wx, by + wy), Tiles.WATER)
			for k in range(1, 4):
				if main.map.get_tile(Vector2i(x0 + 3, by + k)) == Tiles.WATER:
					main.map.set_tile(Vector2i(x0 + 3, by + k), Tiles.BRIDGE)
			for k in range(4, 6):
				if main.map.get_tile(Vector2i(x0 + k, by + 3)) == Tiles.WATER:
					main.map.set_tile(Vector2i(x0 + k, by + 3), Tiles.BRIDGE)
		main.map.reveal_circle(Vector2i(x0 + 4, by), 7.0)
		main.rig.position = GameMap.cell_to_world(Vector2i(x0 + 4, by + (2 if args.size() > 2 else 0)))
		main.rig.zoom = 10.0
	if args.size() > 1 and args[1] == "raidarrow":
		main.raid_party.append_array(main.send_raid())
	if args.size() > 1 and args[1] == "blend":
		# A small dug room with a rock pillar, an inner corner and gold beside rock, to check block shading.
		var bh2: Vector2i = main.map.throne_cells[4]
		var bc2: Vector2i = bh2 + Vector2i(0, -12)
		for y in range(-2, 3):
			for x in range(-3, 4):
				main.map.set_tile(bc2 + Vector2i(x, y), Tiles.DIRT)
		for x in range(-3, 0):
			main.map.set_tile(bc2 + Vector2i(x, -2), Tiles.ROCK)   # a step in the wall: inner and outer corners
		main.map.set_tile(bc2, Tiles.ROCK)                       # a pillar
		for x in range(1, 4):
			main.map.set_tile(bc2 + Vector2i(x, -3), Tiles.GOLD)  # gold beside rock on the top
			main.map.set_tile(bc2 + Vector2i(x, -4), Tiles.GOLD)
		main.map.reveal_circle(bc2, 7.0)
		main.rig.position = GameMap.cell_to_world(bc2)
		main.rig.zoom = 9.0
	if args.size() > 1 and args[1] == "ores":
		# A dug pocket between a gold seam (south) and an orichalcum seam (north).
		var oh: Vector2i = main.map.throne_cells[4]
		for y in range(-13, -9):
			for x in range(-2, 10):
				var oc: Vector2i = oh + Vector2i(x, y)
				if main.map.get_tile(oc) == Tiles.ROCK:
					main.map.dig(oc)
		main.map.reveal_circle(oh + Vector2i(4, -11), 8.0)
		main.rig.position = GameMap.cell_to_world(oh + Vector2i(4, -11))
		main.rig.zoom = 12.0
		if args.size() > 2:
			main.rig.zoom = float(args[2])
	if args.size() > 1 and args[1] == "bedrock":
		# A dug pocket against the bedrock border, near home, to see bedrock beside rock.
		var bh: Vector2i = main.map.throne_cells[4]
		var bc := Vector2i(2, bh.y - 6)
		main.map.reveal_circle(bc, 6.0)
		for y in range(-2, 3):
			for x in range(0, 4):
				main.map.dig(bc + Vector2i(x, y))
				main.map.claim(bc + Vector2i(x, y))
		main.rig.position = GameMap.cell_to_world(bc + Vector2i(2, 0))
		main.rig.zoom = 12.0
	if args.size() > 1 and args[1] == "ruins":
		var rk: Array = main.map.ruins.keys()
		var rc: Vector2i = rk[4]
		main.map.reveal_circle(rc, 4.0)
		for i in 3:
			main.map.claim(rk[i])
		main.rig.position = GameMap.cell_to_world(rc)
		main.rig.zoom = 8.0
	if args.size() > 1 and args[1] == "rooms":
		# Each starting room as a block, some touching, to show floors and outline borders.
		var o: Vector2i = home + Vector2i(-13, -5)
		main.offerings = 20000
		for y in range(-1, 10):
			for x in range(-1, 14):
				main.map.set_tile(o + Vector2i(x, y), Tiles.CLAIMED)
		main.map.reveal_all()
		var blocks := [[Rooms.TREASURY, Vector2i(0, 0), Vector2i(3, 3)], [Rooms.GROVE, Vector2i(3, 0), Vector2i(3, 4)],
			[Rooms.SHRINE, Vector2i(7, 0), Vector2i(3, 3)], [Rooms.BARRACKS, Vector2i(0, 5), Vector2i(4, 3)],
			[Rooms.BARRACKS, Vector2i(4, 7), Vector2i(2, 1)], [Rooms.DORMITORY, Vector2i(7, 4), Vector2i(4, 4)]]
		for bl in blocks:
			for y in bl[2].y:
				for x in bl[2].x:
					main.place_room(o + bl[1] + Vector2i(x, y), bl[0])
		await process_frame
		main.rig.position = GameMap.cell_to_world(o + Vector2i(5, 4))
		main.rig.zoom = 12.0
	if args.size() > 1 and args[1] in ["prison", "statue", "range", "forge", "sentry"]:
		# A 4x3 Penitentiary and an L-shaped one: cobbles line up, frame only round the outline.
		var o: Vector2i = home + Vector2i(-12, -4)
		main.offerings = 5000
		for y in range(-1, 9):
			for x in range(-1, 11):
				main.map.set_tile(o + Vector2i(x, y), Tiles.CLAIMED)
		main.map.reveal_all()
		for y in 3:
			for x in 4:
				main.place_room(o + Vector2i(x, y), {"prison": Rooms.PRISON, "statue": Rooms.STATUE, "range": Rooms.RANGE, "forge": Rooms.FORGE, "sentry": Rooms.SENTRY}[args[1]])
		for y in 5:
			for x in 4:
				if x < 2 or y >= 3:
					main.place_room(o + Vector2i(5 + x, y + 2), {"prison": Rooms.PRISON, "statue": Rooms.STATUE, "range": Rooms.RANGE, "forge": Rooms.FORGE, "sentry": Rooms.SENTRY}[args[1]])
		await process_frame
		main.rig.position = GameMap.cell_to_world(o + Vector2i(4, 3))
		main.rig.zoom = 10.0
	if args.size() > 1 and args[1] == "door":
		# A cross of corridors in rock with a door in a north-south and an east-west passage.
		var o: Vector2i = home + Vector2i(-10, -4)
		main.offerings = 5000
		for y in range(-3, 4):
			for x in range(-4, 5):
				var cc := o + Vector2i(x, y)
				main.map.set_tile(cc, Tiles.CLAIMED if (x == 0 or y == 0) else Tiles.FORTIFIED)
		main.map.reveal_all()
		main.place_room(o + Vector2i(0, -2), Rooms.DOOR)
		main.place_room(o + Vector2i(3, 0), Rooms.DOOR)
		main.place_room(o + Vector2i(-3, 0), Rooms.DOOR)
		await process_frame
		main.rig.position = GameMap.cell_to_world(o)
		main.rig.zoom = 7.0
	if args.size() > 1 and args[1] == "rug":
		# A 3x4 Dormitory and an L-shaped one, side by side, to show rug edges and medallions.
		var o: Vector2i = home + Vector2i(-12, -4)
		main.offerings = 5000
		for y in range(-1, 9):
			for x in range(-1, 10):
				main.map.set_tile(o + Vector2i(x, y), Tiles.CLAIMED)
		main.map.reveal_all()
		for y in 4:
			for x in 3:
				main.place_room(o + Vector2i(x, y), Rooms.DORMITORY)
		for y in 5:
			for x in 4:
				if x < 2 or y >= 3:
					main.place_room(o + Vector2i(5 + x, y), Rooms.DORMITORY)
		await process_frame
		main.rig.position = GameMap.cell_to_world(o + Vector2i(4, 2))
		main.rig.zoom = 10.0
	if args.size() > 1 and args[1] == "gate":
		main.map.claim(main.map.gate_center())
		for x in range(-2, 3):
			main.map.dig(main.map.gate_center() + Vector2i(x, -2))
		main.rig.position = GameMap.cell_to_world(main.map.gate_center()) + Vector3(0, 0, -2.5)   # keep the cursor off the pit
		main.rig.zoom = 9.0
	if args.size() > 1 and args[1] == "units":
		# A line-up of every unit, close up.
		var row := home + Vector2i(-2, -3)
		for c in [row, row + Vector2i(1, 0), row + Vector2i(2, 0), row + Vector2i(3, 0), row + Vector2i(4, 0)]:
			main.map.set_tile(c, Tiles.CLAIMED)
		main.map.reveal_all()
		var line := [main.spawn_acolyte(row), main.spawn_follower(Follower.Kind.HOPLITE, row + Vector2i(1, 0)),
			main.spawn_follower(Follower.Kind.ORACLE, row + Vector2i(2, 0)),
			main.spawn_enemy(Enemy.Kind.RIDER, row + Vector2i(3, 0), true), main.spawn_enemy(Enemy.Kind.SIREN, row + Vector2i(4, 0), true)]
		for c in [row + Vector2i(0, 1), row + Vector2i(1, 1), row + Vector2i(2, 1)]:
			main.map.set_tile(c, Tiles.CLAIMED)
			main.map.place_room(c, Rooms.FORGE)
		main.map._dirty = true
		var cy: Follower = main.spawn_follower(Follower.Kind.CYCLOPS, row + Vector2i(0, 1))
		var ah: Follower = main.spawn_follower(Follower.Kind.HOPLITE, row + Vector2i(2, 1))
		ah.give_arms()
		line.append(cy)
		line.append(ah)
		main.map.set_tile(row + Vector2i(3, 1), Tiles.CLAIMED)
		var cen: Follower = main.spawn_follower(Follower.Kind.CENTAUR, row + Vector2i(3, 1))
		line.append(cen)
		ah.hunger = 100.0
		ah._show_need()
		cy.mood = 5.0
		cy._show_need()
		for u in line:
			u.set_process(false)
			u.rotation.y = 0.0
		cen.rotation.y = 0.8
		main.zeus.position = GameMap.cell_to_world(row + Vector2i(-1, 0))
		main.zeus.set_process(false)
		main.rig.position = GameMap.cell_to_world(row + Vector2i(1, 0))
		main.rig.zoom = 5.0
	if args.size() > 1 and args[1] == "models":
		# Zeus, Poseidon, a Siren and a Cyclops side by side (v0.4.316).
		var row := home + Vector2i(-2, -3)
		for x in 6:
			main.map.set_tile(row + Vector2i(x, 0), Tiles.CLAIMED)
		main.map.reveal_all()
		main.map._dirty = true
		main.zeus.position = GameMap.cell_to_world(row)
		main.zeus.set_process(false)
		main.zeus.rotation.y = 0.0
		var ln := [main.spawn_enemy(Enemy.Kind.SIREN, row + Vector2i(2, 0), true), main.spawn_follower(Follower.Kind.CYCLOPS, row + Vector2i(3, 0)), main.spawn_acolyte(row + Vector2i(4, 0))]
		if main.poseidon:
			main.poseidon.position = GameMap.cell_to_world(row + Vector2i(1, 0))
			main.poseidon.set_process(false)
			main.poseidon.rotation.y = 0.0
		for u in ln:
			u.set_process(false)
			u.rotation.y = 0.0
		main.rig.position = GameMap.cell_to_world(row + Vector2i(2, 0))
		main.rig.zoom = 4.0
	if args.size() > 1 and args[1] == "models3":
		# Zeus's side: every follower kind (v0.4.346).
		var row4 := home + Vector2i(-2, 9)
		main.map.reveal_all()
		for yy4 in range(-1, 2):
			for xx4 in range(-1, 8):
				main.map.set_tile(row4 + Vector2i(xx4, yy4), Tiles.ROCK if yy4 == -1 else Tiles.CLAIMED)
		main.map._dirty = true
		var i4 := 0
		for k4 in [Follower.Kind.HOPLITE, Follower.Kind.ORACLE, Follower.Kind.ARCHER, Follower.Kind.SUPPLICANT, Follower.Kind.CYCLOPS, Follower.Kind.CENTAUR]:
			var u4: Node3D = main.spawn_follower(k4, row4 + Vector2i(i4, 0))
			u4.set_process(false)
			u4.rotation.y = 0.0
			i4 += 1
		main.zeus.position = GameMap.cell_to_world(row4 + Vector2i(6, 0))
		main.zeus.set_process(false)
		main.zeus.rotation.y = 0.0
		main.rig.position = GameMap.cell_to_world(row4 + Vector2i(3, 0))
		main.rig.zoom = 4.5
	if args.size() > 1 and args[1] == "models2":
		# Poseidon's stand-in models: Tide Priest, Harpooner, Wall Breaker, Tidewyrm (v0.4.328).
		var row2 := home + Vector2i(-2, 9)
		for x in 6:
			main.map.set_tile(row2 + Vector2i(x, 0), Tiles.CLAIMED)
		main.map.reveal_all()
		main.map._dirty = true
		var i2 := 0
		for yy2 in range(0, 2):
			for xx2 in range(-1, 6):
				main.map.set_tile(row2 + Vector2i(xx2, yy2), Tiles.CLAIMED)
		for k in [Enemy.Kind.RAIDER, Enemy.Kind.PRIEST, Enemy.Kind.HARPOONER, Enemy.Kind.DIGGER, Enemy.Kind.BREAKER, Enemy.Kind.RIDER, Enemy.Kind.WYRM, Enemy.Kind.SIREN, Enemy.Kind.MINOTAUR]:
			var u2: Node3D = main.spawn_enemy(k, row2 + Vector2i(i2 % 5, i2 / 5), true)
			u2.set_process(false)
			u2.rotation.y = 0.0
			i2 += 1
		main.rig.position = GameMap.cell_to_world(row2 + Vector2i(2, 0))
		main.rig.zoom = 4.0
	if args.size() > 1 and args[1] == "farzoom":   # the camera at its furthest (v0.4.364)
		main.rig.zoom = Config.CAMERA_ZOOM_MAX
	if args.size() > 1 and args[1] == "cracks":   # blocks part-dug, for the crack pattern (v0.4.371)
		var k5 := 0
		for x5 in range(-8, 8):
			var w5: Vector2i = home + Vector2i(x5, 5)
			if Tiles.is_block(main.map.get_tile(w5)):
				main.map.dig_progress[w5] = Config.DIG_TIME * (0.15 + 0.12 * (k5 % 8))
				k5 += 1
		main.map._dirty = true
		main.rig.position = GameMap.cell_to_world(home + Vector2i(0, 4))
		main.rig.zoom = 6.0
	if args.size() > 1 and args[1] == "torches":
		for y in range(-4, 5):
			for x in range(-4, 5):
				var w: Vector2i = home + Vector2i(x, y)
				if main.map.get_tile(w) == Tiles.ROCK:
					main.map.set_tile(w, Tiles.FORTIFIED)
	if args.size() > 1 and args[1] == "jobs":
		# Acolytes digging, claiming, stealing Poseidon's floor and fortifying, side by side (v0.4.345).
		var row3 := home + Vector2i(-4, 9)
		main.map.reveal_all()
		for yy in range(-1, 3):
			for xx in range(-1, 9):
				main.map.set_tile(row3 + Vector2i(xx, yy), Tiles.ROCK if yy == -1 else Tiles.CLAIMED)
		var kinds := ["dig", "claim", "steal", "fortify"]
		for i3 in 4:
			var at3: Vector2i = row3 + Vector2i(i3 * 2, 0)
			main.map.set_tile(at3, Tiles.DIRT if kinds[i3] == "claim" else (Tiles.RIVAL_FLOOR if kinds[i3] == "steal" else Tiles.CLAIMED))
			var wall3: Vector2i = at3 + Vector2i(0, -1)
			main.map.set_tile(wall3, Tiles.ROCK)
			var a3: Acolyte = main.spawn_acolyte(at3)
			a3.set_meta("shot", true)
			if kinds[i3] == "dig":
				main.map.marked[wall3] = true
				a3.job = {"type": "dig", "target": wall3, "stand": at3}
			elif kinds[i3] == "fortify":
				a3.job = {"type": "fortify", "target": wall3, "stand": at3}
				a3.work_left = 999.0
			else:
				a3.job = {"type": "claim", "target": at3, "stand": at3}
				a3.work_left = 999.0
			a3.look_at_cell(wall3) if kinds[i3] != "claim" and kinds[i3] != "steal" else a3.look_at_cell(at3 + Vector2i(0, 1))
			a3.state = Acolyte.State.WORKING
			a3._flee_check = 999.0
			a3._bob = 0.3 + i3 * 0.2
		main.map._dirty = true
		main.rig.position = GameMap.cell_to_world(row3 + Vector2i(3, 0))
		main.rig.zoom = 5.0
	if args.size() > 1 and args[1] in ["temple", "traps", "followers"]:
		var tc2: TabContainer = main.panel.find_children("*", "TabContainer", true, false)[0]
		tc2.current_tab = {"temple": 0, "traps": 2, "followers": 4}[args[1]]
	if args.size() > 1 and args[1] == "powers":
		main.faith = 450.0
		var tc: TabContainer = main.panel.find_children("*", "TabContainer", true, false)[0]
		tc.current_tab = 3
	if args.size() > 1 and args[1] == "archers":
		for i in 3:
			main.spawn_follower(Follower.Kind.ARCHER, home + Vector2i(2, 2))
		main.rig.zoom = 12.0
	if args.size() > 1 and args[1] == "possess":
		main.faith = 400.0
		var pf: Follower = main.followers[0]
		pf.position = GameMap.cell_to_world(home + Vector2i(-2, 3))
		pf.rotation.y = 0.0
		main.start_possession(pf)
		main.faith = 400.0
	if args.size() > 1 and args[1] == "traps":
		main.offerings = 2000
		for i in 3:
			var tcl: Vector2i = home + Vector2i(i, 4)
			main.map.set_tile(tcl, Tiles.CLAIMED)
			main.place_room(tcl, [Rooms.SPIKES, Rooms.GAZE, Rooms.STATUE][i])
		for i in 3:
			main.map.set_tile(home + Vector2i(i, 5), Tiles.CLAIMED)
		main.rig.position = GameMap.cell_to_world(home + Vector2i(1, 5))
		main.rig.zoom = 5.0
	if args.size() > 1 and args[1] == "ragdoll":
		# Five raiders struck by Zeus with blows from a tap to twice their health, mid-flight.
		var o: Vector2i = home + Vector2i(-12, -6)
		for y in range(-3, 8):
			for x in range(-2, 9):
				main.map.set_tile(o + Vector2i(x, y), Tiles.CLAIMED)
		main.map.reveal_all()
		main.zeus.position = GameMap.cell_to_world(o + Vector2i(-1, 2))
		var foes := []
		for i in 5:
			var e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o + Vector2i(0, i))
			e.process_mode = Node.PROCESS_MODE_DISABLED
			foes.append(e)
		main.rig.position = GameMap.cell_to_world(o + Vector2i(3, 2))
		main.rig.zoom = 9.0
		for i in 5:
			await process_frame
		var blows := [0.1, 0.4, 0.8, 1.2, 1.5]
		for i in 5:
			foes[i].hp = foes[i].max_hp * blows[i] * 0.99
			foes[i].take_damage(foes[i].max_hp * blows[i] + 0.001, main.zeus)
		for i in int(OS.get_environment("RAGDOLL_FRAMES") if OS.get_environment("RAGDOLL_FRAMES") != "" else "24"):
			await process_frame
	if args.size() > 1 and args[1] in ["paused", "slots"]:
		main.toggle_pause()
		if args[1] == "slots":
			main.save_slot(1)
			await process_frame
			main.panel._open_slots(false)
	if args.size() > 1 and args[1] == "relic":
		main.map.reveal_all()
		var rc: Vector2i = main.map.relics.keys()[0]
		main.rig.position = GameMap.cell_to_world(rc)
		main.rig.zoom = 6.0
		main.cycle_speed()
	if args.size() > 1 and args[1] == "glint":
		var best := Vector2i(-1, -1)
		for y in main.map.height:
			for x in main.map.width:
				if main.map.get_tile(Vector2i(x, y)) == Tiles.GOLD and main.map.is_revealed(Vector2i(x, y)) and best.x < 0:
					best = Vector2i(x, y)
		if best.x >= 0:
			main.rig.position = GameMap.cell_to_world(best)
			main.rig.zoom = 6.0
			for i in 6:
				Effects.glint(main, GameMap.cell_to_world(best) + Vector3(randf_range(-0.5, 0.5), Config.WALL_HEIGHT + 0.05, randf_range(-0.5, 0.5)))
		for i in 8:
			await process_frame
	if args.size() > 1 and args[1] == "statue":
		for i in 3:
			var e = main.spawn_enemy(Enemy.Kind.RAIDER, GameMap.world_to_cell(main.rig.position) + Vector2i(i - 1, 1))
			e.petrified = true
			e.take_damage(1e6)
		for i in 10:
			await process_frame
	if args.size() > 1 and args[1] == "bolt":
		var at: Vector3 = main.rig.position
		Effects.lightning(main, at)
		for i in 4:
			await process_frame
	if args.size() > 1 and args[1] == "hover":
		var a = main.acolytes[0]
		main.rig.position = Vector3(a.position.x, 0, a.position.z)
		a.process_mode = Node.PROCESS_MODE_DISABLED
		for i in 5:
			await process_frame
		Input.warp_mouse(main.rig.camera.unproject_position(a.position + Vector3(0, 0.4, 0)))
		for i in 10:
			await process_frame
	if args.size() > 1 and args[1] == "history":
		for i in 30:
			main.announce("Test message number %d, a little longer so it wraps now and then." % i, Color(0.9, 0.85, 0.6))
		main.toggle_pause()
		main.panel._open_history()
		for i in 10:
			await process_frame
	if args.size() > 1 and args[1] == "levelup":
		var f = main.followers[0] if main.followers.size() > 0 else null
		if f:
			main.rig.position = Vector3(f.position.x, 0, f.position.z)
			f.gain_xp(99999.0)
		for i in 25:
			await process_frame
	if args.size() > 1 and args[1] == "danger":
		main.throne_hp = 150.0
		for i in 90:
			await process_frame
	if args.size() > 1 and args[1] == "roster":
		for k in [Follower.Kind.HOPLITE, Follower.Kind.ORACLE, Follower.Kind.ARCHER, Follower.Kind.HOPLITE]:
			main.spawn_follower(k, main.map.throne_cells[4])
		main.followers[0].kills = 5
		main.try_befriend()
		main.toggle_roster()
		for i in 30:
			await process_frame
	if args.size() > 1 and args[1] == "wish":
		main.make_wish(main.followers[0] if main.followers.size() > 0 else null)
		for i in 30:
			await process_frame
	if args.size() > 1 and args[1] == "toast":
		Toast.pop(main, "Achievement: Strike!", "Knock down 3 Tidecallers with one flung body.", null)
		for i in 30:
			await process_frame
	if args.size() > 1 and args[1] == "bats":
		var c1: Vector2i = home + Vector2i(-6, -4)
		for y in range(-1, 2):
			for x in range(-3, 4):
				main.map.set_tile(c1 + Vector2i(x, y), Tiles.DIRT)
		main.map.reveal_all()
		main.rig.position = GameMap.cell_to_world(c1)
		main.rig.zoom = 5.0
		var bats = main.get_node("Bats")
		for x in [-2, 0, 2]:
			bats._add(c1 + Vector2i(x, 0))
		for i in 20:
			await process_frame
	if args.size() > 1 and args[1] == "rubble":
		var c0: Vector2i = home + Vector2i(-4, -3)
		main.rig.position = GameMap.cell_to_world(c0)
		main.rig.zoom = 6.0
		for i in 3:
			main.map.dig(c0 + Vector2i(i * 2 - 2, 0))
			Effects.rubble(main, GameMap.cell_to_world(c0 + Vector2i(i * 2 - 2, 0)), [Tiles.INFO[Tiles.ROCK]["color"], Tiles.INFO[Tiles.GOLD]["color"], Color(0.45, 0.32, 0.22)][i])
		for i in 9:
			await process_frame
	if args.size() > 1 and args[1] == "puff":   # room tiles just built: dust puffs (v0.4.374)
		var n6 := 0
		for y6 in range(-6, 7):
			for x6 in range(-6, 7):
				var c6: Vector2i = home + Vector2i(x6, y6)
				if n6 < 5 and main.map.can_place_room(c6):
					main.place_room(c6, Rooms.TREASURY)
					n6 += 1
					main.rig.position = GameMap.cell_to_world(c6)
		main.rig.zoom = 6.0
		for i in 2:
			await process_frame
	if args.size() > 1 and args[1] == "zz":   # sleepers with floating z's (v0.4.375)
		var k7 := 0
		for f7 in main.followers:
			f7.state = Follower.State.SLEEPING
			f7.energy = 10.0
			f7._zz = 0.1 * k7
			k7 += 1
		if not main.followers.is_empty():
			main.rig.position = main.followers[0].position
		main.rig.zoom = 6.0
		for i in 70:
			await process_frame
	if args.size() > 1 and args[1] == "claiming":   # Acolytes part-way through claiming (v0.4.379)
		var k8 := 0
		Engine.time_scale = 4.0
		for i in 900:
			await process_frame
			var any8 := false
			for a9 in main.acolytes:
				if a9._claim_glow and a9._claim_glow.scale.x * a9._claim_glow.scale.z > 0.4 and a9._claim_glow.scale.x * a9._claim_glow.scale.z < 0.7:
					any8 = true
			if any8:
				break
		for a8 in main.acolytes:
			if a8.state == Acolyte.State.WORKING and a8.job.get("type") == "claim" and a8._claim_glow:
				main.rig.position = a8.position
				k8 += 1
		print("CLAIMING ", k8)
		Engine.time_scale = 1.0
		main.rig.zoom = 6.0
	if args.size() > 1 and args[1] == "fortify":   # rock part-way fortified (v0.4.386)
		await process_frame
		var k9 := 0
		for x9 in range(-8, 8):
			var w9: Vector2i = home + Vector2i(x9, 5)
			if main.map.get_tile(w9) == Tiles.ROCK:
				main.map._set_crack(w9, -(0.15 + 0.12 * (k9 % 8)))
				k9 += 1
		main.rig.position = GameMap.cell_to_world(home + Vector2i(0, 4))
		main.rig.zoom = 6.0
	if args.size() > 1 and args[1] == "photo":
		main.toggle_photo_mode()
	if args.size() > 1 and args[1] == "help":
		main.toggle_help()
	if args.size() > 1 and args[1] == "won":
		main.poseidon.take_damage(1e6)
		main.damage_rival_throne(1e6)
	if OS.get_environment("BLOBDBG") == "1":
		for u in main.followers:
			print("BLOB ", u._blob, " ", u._blob.global_position if u._blob else Vector3.ZERO, " vis ", u._blob.visible if u._blob else false, " u ", u.global_position)
	for i in 10:
		await process_frame
	root.get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()
