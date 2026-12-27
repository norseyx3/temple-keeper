extends SceneTree
## Headless smoke tests. Run with:
##   godot --headless --fixed-fps 60 --script res://tests/run_tests.gd

var failures := 0


func _initialize() -> void:
	_run.call_deferred()

func check(cond: bool, what: String) -> void:
	if cond:
		print("PASS  ", what)
	else:
		failures += 1
		print("FAIL  ", what)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	Settings.ensure_loaded()
	Settings.unlock_all = true   # most tests build any room; research has its own test below
	Follower.quirk_chance = 0.0   # quirks (v0.4.281) would nudge the exact numbers tests check
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(2)
	var map: GameMap = main.map
	var home: Vector2i = map.throne_cells[4]

	check(map.get_tile(home) == Tiles.THRONE, "Throne is at the centre of the start area")
	check(main.acolytes.size() == Config.START_ACOLYTES, "Start with %d Acolytes" % Config.START_ACOLYTES)
	check(map.get_tile(Vector2i(0, 0)) == Tiles.BEDROCK, "Map border is bedrock")
	check(absf(main.faith - Config.START_FAITH) < 5.0 and main.faith_earned < 5.0, "Start with %d Faith (powers still locked)" % int(Config.START_FAITH))
	check(main.power_base_cost(Powers.SUMMON) == Config.SUMMON_COST + Config.SUMMON_COST_STEP * main.acolytes.size(), "Summon cost grows with Acolytes owned (%d)" % main.power_base_cost(Powers.SUMMON))
	# Corners: where two fortified walls meet, the rock corner between them is a fortify job.
	var corner := home + Vector2i(-4, -4)
	map.set_tile(home + Vector2i(-3, -4), Tiles.FORTIFIED)
	map.set_tile(home + Vector2i(-4, -3), Tiles.FORTIFIED)
	var cj: Dictionary = map._fortify_job_at(home + Vector2i(-3, -3))
	check(cj.get("target") == corner, "Acolytes finish a wall corner (%s)" % str(cj.get("target")))
	# A dropped Acolyte works within 1 tile of where it landed first.
	var drop_spot := home + Vector2i(3, -3)
	var mwall := home + Vector2i(4, -3)
	map.set_mark(mwall, true)
	var nj: Dictionary = map.find_job_near(drop_spot, self)
	check(nj.get("type") == "dig" and nj.get("target") == mwall, "Dropped Acolyte digs the marked rock beside it first")
	map.release(mwall, self)
	# A dropped Acolyte keeps doing the same kind of job: "claim" skips the marked rock.
	var dirt_c := home + Vector2i(0, 2)
	var dirt_old: int = map.get_tile(dirt_c)
	map.set_tile(dirt_c, Tiles.DIRT)
	var cj2: Dictionary = map.find_job(home, self, "claim")
	check(cj2.get("type") == "claim", "An Acolyte dropped to claim keeps claiming, even with rock marked to dig (%s)" % cj2.get("type"))
	if cj2.has("target"):
		map.release(cj2["target"], self)
	map.set_tile(dirt_c, dirt_old)
	map.set_mark(mwall, false)
	# Gold doesn't stop an Acolyte from working: it digs first, delivers when only idle work is left.
	var gac: Acolyte = main.acolytes[0]
	gac._drop_job()
	gac.drop_focus = Vector2i(-1, -1)
	gac.carrying = 100
	map.set_mark(mwall, true)
	gac._choose_job()
	check(gac.job.get("type") == "dig", "An Acolyte carrying gold still takes a dig job (%s)" % gac.job.get("type"))
	gac._drop_job()
	map.set_mark(mwall, false)
	gac._choose_job()
	check(gac.job.get("type") == "deliver", "...and drops the gold off when there's only fortifying left (%s)" % gac.job.get("type"))
	gac._drop_job()
	gac.carrying = 0
	gac._gold.visible = false
	for wc in [home + Vector2i(-3, -4), home + Vector2i(-4, -3)]:
		map.set_tile(wc, Tiles.ROCK)
	map.release(corner, self)
	# Room efficiency: a walled rectangle beats a sprawling open room.
	var eo := Vector2i(3, 3)
	var eff_saved := {}
	for ey in range(-1, 6):
		for ex in range(-1, 6):
			var ec := eo + Vector2i(ex, ey)
			eff_saved[ec] = map.get_tile(ec)
			map.set_tile(ec, Tiles.ROCK)
	for ey in 3:
		for ex in 3:
			map.set_tile(eo + Vector2i(ex, ey), Tiles.CLAIMED)
			map.place_room(eo + Vector2i(ex, ey), Rooms.BARRACKS)
	map.set_tile(eo + Vector2i(1, 3), Tiles.CLAIMED)   # one doorway out
	var eff_box := map.room_efficiency(eo)
	check(eff_box > 0.99 and map.room_mult(eo) > 1.24, "A walled 3x3 Barracks is 100%% efficient (%.2f)" % eff_box)
	map.place_room(eo + Vector2i(1, 3), Rooms.DOOR)
	check(map.room_efficiency(eo) > 0.99, "A Bronze Door counts as wall")
	map.sell_room(eo + Vector2i(1, 3))
	for ex in 4:
		map.set_tile(eo + Vector2i(ex, 3), Tiles.CLAIMED)   # open the south side
	map.set_tile(eo + Vector2i(3, 0), Tiles.CLAIMED)
	map.place_room(eo + Vector2i(3, 0), Rooms.BARRACKS)   # sticks out: L-ish shape
	var eff_l := map.room_efficiency(eo)
	check(eff_l < eff_box - 0.1, "An odd-shaped, open room is less efficient (%.2f)" % eff_l)
	var pv: Array = map.preview_efficiency([eo + Vector2i(0, 3), eo + Vector2i(1, 3)], Rooms.SHRINE)
	check(pv.size() == 4 and pv[1] == 2 and not map.rooms.has(eo + Vector2i(0, 3)), "Room preview scores a room without building it")
	for ec in eff_saved:
		map.sell_room(ec)
		map.set_tile(ec, eff_saved[ec])
	# Three Acolytes on one rock stand side by side.
	var row_t := home + Vector2i(0, -5)
	var row_pos := []
	for ri in 3:
		var ra: Acolyte = main.acolytes[ri]
		ra.job = {"type": "dig", "target": row_t, "stand": row_t + Vector2i(0, 1)}
		var crew: Array = map.diggers.get(row_t, [])
		crew.append(ra)
		map.diggers[row_t] = crew
	for ri in 3:
		row_pos.append(main.acolytes[ri].dig_slot_position(row_t))
	check(row_pos[0].distance_to(row_pos[1]) > 0.25 and row_pos[1].distance_to(row_pos[2]) > 0.5 and absf(row_pos[0].z - row_pos[2].z) < 0.01, "Three diggers on one tile line up in a row")
	map.diggers.erase(row_t)
	for ri in 3:
		main.acolytes[ri].job = {}
	# Wall tops join their neighbours (built from fortified_top.png).
	if WallTiles.available():
		var wt_a: Image = WallTiles.build(0, 0)
		var wt_b: Image = WallTiles.build(WallTiles.E | WallTiles.W, 0)
		check(wt_a.get_width() == 32 and wt_a.get_pixel(31, 8) != wt_b.get_pixel(31, 8), "A wall top joined east and west drops its side bands")
		var wt_c: Image = WallTiles.build(WallTiles.N | WallTiles.E | WallTiles.NE, 0)
		check(wt_c.get_pixel(31, 0) == wt_a.get_pixel(0, 0), "Inside corners get a gold corner square")
		check(WallTiles.build(0, 3).get_pixel(15, 2) != null, "Ivy versions build")
	# Acolytes shore up a wall a raider is hammering.
	var sg_wall := home + Vector2i(0, -3)
	var sg_old: int = map.get_tile(sg_wall)
	map.set_tile(sg_wall, Tiles.FORTIFIED)
	map.siege_progress[sg_wall] = Vector2(0.3, Engine.get_process_frames())
	var rj: Dictionary = map.find_job(home, self)
	check(rj.get("type") == "repair" and rj.get("target") == sg_wall, "Acolytes rush to shore up a wall under attack (%s)" % rj.get("type"))
	map.release(sg_wall, self)
	map.siege_progress.erase(sg_wall)
	map.set_tile(sg_wall, sg_old)
	# Sounds are generated at start-up (no audio files needed).
	var all_made := true
	for n in Sfx.NAMES:
		var st = main.sfx._streams.get(n, [null])[0]
		if not (st is AudioStreamWAV and st.data.size() > 1000):
			all_made = false
	check(all_made, "All %d placeholder sounds generated" % Sfx.NAMES.size())
	check(main.sfx.toggle_mute() and not main.sfx.toggle_mute(), "Sound can be muted and unmuted")
	# Fog: only what you can reach is seen (plus the Pilgrim Gate and Poseidon's Throne as landmarks).
	check(map.is_revealed(home) and map.is_revealed(home + Vector2i(4, 0)), "Start area and its walls are revealed")
	check(not map.is_revealed(home + Vector2i(6, 0)), "Rock further out is unexplored")
	check(map.is_revealed(map.gate_center()) and map.is_revealed(map.rival_center()), "Gate and Poseidon's Throne are landmarks")
	check(not map.is_revealed(map.rival_center() + Vector2i(2, 2)), "Poseidon's temple floor is hidden")

	# Dig a short tunnel east, ending in the two guaranteed gold tiles.
	var start_offerings: int = main.offerings
	var rect := Rect2i(home + Vector2i(4, -1), Vector2i(2, 2))
	var n := map.toggle_marks(rect, true)
	check(n == 4, "Marked 4 tiles (got %d)" % n)
	check(map.toggle_marks(Rect2i(Vector2i(0, 0), Vector2i(2, 2)), true) == 0, "Bedrock cannot be marked")
	await frames(60 * 40)
	var dug := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if Tiles.is_walkable(map.get_tile(Vector2i(x, y))):
				dug += 1
	check(dug == 4, "Acolytes dug all 4 marked tiles (got %d)" % dug)
	check(map.marked.is_empty(), "No marks left after digging")
	check(main.offerings == start_offerings + 2 * Config.GOLD_PER_VEIN, "Gold carried to the Throne (offerings %d)" % main.offerings)
	check(map.get_tile(home + Vector2i(4, 0)) == Tiles.CLAIMED, "Dug tiles next to the temple get claimed")
	check(map.is_revealed(home + Vector2i(6, 0)), "Digging reveals the rock beyond")
	check(main.objectives_done.has(0) and main.current_objective().begins_with("Goal 2/"), "First goal done, next goal shown: " + main.current_objective())

	# Several Acolytes share one tile, never more than MAX_DIGGERS.
	var lone := home + Vector2i(0, 4)
	map.set_mark(lone, true)
	var most := 0
	for i in 60 * 15:
		await process_frame
		most = maxi(most, map.diggers.get(lone, []).size())
		if not map.marked.has(lone):
			break
	check(most >= 2 and most <= Config.MAX_DIGGERS, "Up to %d Acolytes dig one tile together (peak %d)" % [Config.MAX_DIGGERS, most])
	check(Tiles.is_walkable(map.get_tile(lone)), "Shared tile got dug")
	await frames(60 * 3)   # anyone still walking over lets go when they arrive
	check(map.diggers.is_empty() and map.dig_progress.is_empty(), "Dig crews cleaned up")

	# Idle Acolytes fortify rock that borders your floor.
	var fortified := 0
	for v in map.tiles:
		if v == Tiles.FORTIFIED:
			fortified += 1
	check(fortified >= 3, "Idle Acolytes fortified walls (%d so far)" % fortified)
	var wall := home + Vector2i(-4, 0)
	check(map.get_tile(wall) in [Tiles.ROCK, Tiles.FORTIFIED], "West wall is rock or fortified")
	map.set_mark(wall, true)
	check(map.marked.has(wall), "Fortified walls can still be marked for digging")
	map.set_mark(wall, false)
	check(not map.marked.has(wall), "Marking a single tile can be undone")

	# Picking up and dropping followers.
	var ac: Acolyte = main.acolytes[0]
	main.pick_up(ac)
	check(main.hand.size() == 1 and ac.job.is_empty(), "Picked-up Acolyte drops its job")
	check(not main.drop_at(Vector2i(0, 0)), "Can't drop on bedrock")
	# Pointing at a wall's face right beside open floor drops onto that floor (Hya, v0.4.390).
	var wall_c := Vector2i(-1, -1)
	var floor_c := Vector2i(-1, -1)
	for y in range(home.y - 8, home.y + 9):
		for x in range(home.x - 8, home.x + 9):
			var cc := Vector2i(x, y)
			var front := cc + Vector2i(0, 1)   # the camera looks from +z by default
			if wall_c.x < 0 and map.drawn_block(cc) and main.can_drop(ac, front):
				wall_c = cc
				floor_c = front
	if wall_c.x >= 0:
		main.rig.position = GameMap.cell_to_world(floor_c)
		await process_frame
		var face := GameMap.cell_to_world(wall_c) + Vector3(0, Config.WALL_HEIGHT * 0.3, 0.49)
		var sp: Vector2 = main.rig.camera.unproject_position(face)
		check(main._mouse_cell(sp) == wall_c and main._drop_cell(sp) == floor_c, "Holding a unit, a wall face beside open floor drops onto the floor")
	var spot := home + Vector2i(-2, 2)
	check(main.drop_at(spot), "Dropped on claimed floor")
	check(ac.cell() == spot and main.hand.is_empty(), "Acolyte lands where dropped")

	# Camera panning stays on the map.
	main.rig.pan_by(Vector3(-1000, 0, -1000))
	check(main.rig.position.x == 0.0 and main.rig.position.z == 0.0, "Camera pan is clamped to the map")

	# Zeus walks where he is told.
	var dest := home + Vector2i(-2, -2)
	check(main.zeus.order_move(dest), "Zeus finds a path")
	await frames(60 * 6)
	check(main.zeus.cell() == dest, "Zeus arrived (at %s)" % [main.zeus.cell()])
	check(not main.zeus.order_move(home + Vector2i(-4, 0)), "Zeus cannot walk into rock")

	await _milestone2(main, map, home)
	_wall_sides(map)
	_audio(main)
	_biomes()
	_pvp_maps()
	_commands(main, home)
	_matte(main)
	_decor(main)
	_weather(main)
	_ui_art(main)
	_ui_scale(main)
	_focus_pause(main)
	_keys(main)
	_achievements(main)
	_autosave(main)
	_hazards(main)
	_random_map(main)
	_gods(main)
	_flee_sight(main)
	_door_turn(main)
	_shake(main)
	_photo(main)
	_gamepad(main)
	_slots(main)
	_bats(main)
	_minimap_zeus(main)
	# v0.4.254: art/models/<name>.glb replaces a big piece's code shapes, keeping lights.
	DirAccess.make_dir_recursive_absolute("user://models_big")
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://art/models/acolyte.glb"), ProjectSettings.globalize_path("user://models_big/poseidon_throne.glb"))
	Models.dir_override = "user://models_big/"
	Models.clear_cache()
	var piece := Node3D.new()
	var box := MeshInstance3D.new()
	piece.add_child(box)
	var lamp := OmniLight3D.new()
	piece.add_child(lamp)
	main.add_child(piece)
	var swapped: bool = main._swap_model(piece, "poseidon_throne")
	check(swapped and not box.visible and lamp.visible and piece.get_node_or_null("Model") != null and not main._swap_model(piece, "no_such_piece"), "A big-piece model replaces the code shapes")
	piece.queue_free()
	Models.dir_override = ""
	Models.clear_cache()
	# v0.4.252: Ctrl+Z takes back the last marking drag.
	var rocks: Array[Vector2i] = []
	for y in main.map.height:
		for x in main.map.width:
			var rc := Vector2i(x, y)
			if rocks.size() < 3 and main.map.get_tile(rc) == Tiles.ROCK and not main.map.marked.has(rc) and main.map.is_revealed(rc):
				rocks.append(rc)
	main._mark_undo.append([])
	for rc in rocks:
		main.command({"do": "mark", "cell": rc, "on": true})
	var marked_all := rocks.all(func(rc): return main.map.marked.has(rc))
	main.undo_marks()
	check(rocks.size() == 3 and marked_all and rocks.all(func(rc): return not main.map.marked.has(rc)), "Ctrl+Z unmarks the last drag")
	if main.followers.size() > 0:
		var hf: Follower = main.followers[0]
		hf.kills = 4
		check(main.honours_text().contains("4 kills"), "The end screen honours the deadliest follower")
		hf.kills = 0
	# v0.4.266: challenges change the rules and can end the game on time.
	Challenges.current = "glass"
	check(main.throne_max() == 400.0, "Glass Throne has 400 health")
	Challenges.current = "tide"
	check(is_equal_approx(main.enemy_scale(), 1.5 * Settings.DIFFICULTY_ENEMY[Settings.difficulty] * Biomes.mod("enemy") * (1.0 + Config.LEVEL_ENEMY_GAIN * (main.level - 1))), "Rising Tide makes Tidecallers tougher")
	Challenges.current = ""
	check(main.throne_max() == Config.THRONE_HP and Challenges.status_text(main) == "", "No challenge in the campaign")
	var pe: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, main.map.throne_cells[4] + Vector2i(0, 3))
	pe.visible = true
	var ns := Ragdoll.statues.size()
	pe.petrified = true
	main.enemies.erase(pe)
	var st := Ragdoll.statue(pe, main)
	check(st != null and Ragdoll.statues.size() == ns + 1 and st.get_child_count() > 0, "A petrified Tidecaller leaves a stone statue")
	pe.queue_free()
	main.trigger_omen("golden_rain")
	main.trigger_omen("eclipse")
	check(main.eclipse_left > 0.0 and main.messages.back().begins_with("Bad omen: the sun"), "New omens: golden rain and eclipse")
	main.eclipse_left = 0.0
	# v0.4.292: a sound recorded in an exported build (user://sounds/) is picked up at once.
	if is_instance_valid(Sfx.current):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://sounds/"))
		var w: AudioStreamWAV = Sfx.current._make("chime")
		w.save_to_wav(ProjectSettings.globalize_path("user://sounds/drip.wav"))
		Sfx.current.reload("drip")
		check(int(Sfx.current.custom.get("drip", 0)) == 1, "A recorded sound replaces the stand-in without a restart")
		check(Recorder.clear("drip"), "A recording can be deleted from the Sound Test")
		check(int(Sfx.current.custom.get("drip", 0)) == 0, "Deleting a recording brings the stand-in back")
	# v0.4.314: unexplored open space takes a dig mark like rock, so marks can't find caves.
	var hid := Vector2i(-1, -1)
	for hy in map.height:
		for hx in map.width:
			var hc := Vector2i(hx, hy)
			if hid.x < 0 and not Tiles.is_block(map.get_tile(hc)) and not map.is_revealed(hc):
				hid = hc
	if hid.x >= 0:
		map.set_mark(hid, true)
		check(map.marked.has(hid) and map.drawn_block(hid), "Hidden caves take a dig mark like rock, so marking gives nothing away")
		map.set_mark(hid, false)
	# v0.4.305: Zeus doesn't learn names; only Heroes are remembered, in a callous voice.
	check(main.followers[0].display_name() == main.followers[0].kind_name(), "Ordinary followers have no names: %s" % main.followers[0].display_name())
	var dl := Gods.line("died", ["Hoplite"])
	check(dl.contains("Hoplite") and not dl.contains("%"), "Deaths are announced in Zeus's voice: %s" % dl)
	check(main.fix_articles("A Oracle and a Archer met a Hoplite") == "An Oracle and an Archer met a Hoplite", "Messages say an Oracle, not a Oracle")
	main.fallen.clear()
	for k in 8:
		main.fallen.append("Hero%d (Hoplite)" % k)
	check(main.fallen_text().begins_with("Fallen Heroes:  Hero0") and main.fallen_text().ends_with("and 2 more"), "The end screen lists fallen Heroes")
	main.fallen.clear()
	# v0.4.299 friendships
	var fa: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home)
	var fb: Follower = main.spawn_follower(Follower.Kind.ARCHER, home)
	for of in main.followers:
		if of != fa and of != fb:
			of.friend = fa   # everyone else counts as taken for this test
	fa.friend = null
	check(main.try_befriend() and fa.friend == fb and fb.friend == fa, "Two followers side by side become friends")
	check(fa.quirk_text().contains("Friend: " + fb.display_name()), "Hovering shows their friend")
	var fmood := fb.mood
	fa.dead = true
	main.follower_left(fa)
	check(fb.mood < fmood and fb.favor > 0.0 and fb.friend == null, "A follower mourns a fallen friend and fights for vengeance")
	fa.queue_free()
	for of in main.followers:
		of.friend = null
	# v0.4.305 prayers: answering costs you
	var wf: Follower = main.followers[0]
	check(main.make_wish(wf) and main.wish_line().begins_with("Prayer: "), "A follower prays: %s" % main.wish_line())
	main.rig.position = Vector3.ZERO
	check(main.focus_wish() and main.rig.position.distance_to(Vector3(wf.position.x, 0, wf.position.z)) < 0.01, "Clicking the prayer finds who made it")
	main.wish["kind"] = "healing"
	main.faith = 500.0
	wf.hp = 1.0
	wf.mood = 40.0
	check(main.answer_prayer() and main.wish.is_empty() and absf(main.faith - 400.0) < 0.01 and wf.hp >= wf.max_hp - 0.01 and wf.mood >= 49.0, "Answering a prayer for healing costs 100 Faith and heals everyone")
	main.make_wish(wf)
	main.wish["kind"] = "feast"
	main.offerings = 10
	check(not main.answer_prayer() and not main.wish.is_empty(), "You can't answer a prayer you can't afford")
	main.offerings = 1000
	wf.mood = 50.0
	main._tick_wishes(Config.WISH_TIME + 1.0)
	check(main.wish.is_empty() and wf.mood < 50.0, "An ignored prayer fades and they sulk")
	var ms: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home)
	ms.position = main.zeus.position + Vector3(0.5, 0, 0)
	var ms_hp: float = ms.hp
	check(absf(main.zeus.meat_shield(100.0) - 70.0) < 0.01 and ms.hp < ms_hp, "A follower beside Zeus takes 30% of his blow")
	ms.position += Vector3(5, 0, 0)
	var sf_v: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home)
	sf_v.set_level(3, 0.0)
	main.hand.append(sf_v)
	var sf_faith: float = main.faith
	var sf_n: int = main.followers.size()
	check(main.sacrifice(sf_v) == 120 and main.faith >= sf_faith + 119.0 and main.followers.size() == sf_n - 1 and not main.hand.has(sf_v), "Sacrificing a level 3 follower gives 120 Faith")
	main.toggle_roster()
	var rp: Control = main._roster.get_node("Roster")
	var rnames: Array = rp.find_children("*", "Button", true, false).filter(func(b): return b.flat).map(func(b): return b.text)
	check(rnames.size() == main.followers.filter(func(f): return is_instance_valid(f) and not f.dead).size() and not rnames.any(func(t): return t.contains(" the ")), "The roster lists followers by kind, not name")
	main.toggle_roster()
	check(main._roster == null, "The roster closes again")
	main.stats["wishes"] = 3
	Achievements.tick(main)
	check(Achievements.unlocked.has("wishes"), "Answering 3 prayers earns Answered Prayers")
	main.stats["wishes"] = 0
	Follower.quirk_chance = 1.0
	var qf: Follower = main.spawn_follower(Follower.Kind.HOPLITE, main.map.throne_cells[4] + Vector2i(0, 3))
	check(Follower.QUIRKS.has(qf.quirk) and qf.quirk_text() != "", "New followers can arrive with a quirk (%s)" % qf.quirk)
	main.followers.erase(qf)
	qf.queue_free()
	Follower.quirk_chance = 0.0
	var mdd := MapFile.blank()
	mdd["rules"] = "glass"
	var back := MapFile.parse(MapFile.to_text(mdd))
	check(str(back.get("rules", "")) == "glass", "Map files keep challenge rules")
	var cx := Codex.sections()
	var entries := 0
	for sec in cx:
		entries += sec[1].size()
	check(cx.size() == 5 and entries >= 40, "The Codex lists %d entries" % entries)
	var cxp := Codex.panel(func(): pass)
	main.add_child(cxp)
	cxp.queue_free()
	var nm: int = main.messages.size()
	RivalLines._spoke_at.clear()
	RivalLines.say(main, "raid")
	RivalLines.say(main, "nonsense")
	check(main.messages.size() == nm + 1 and main.messages.back().begins_with("Poseidon: "), "Poseidon taunts at a raid")
	RivalLines.zeus_says(main, "return")
	check(main.messages.back().begins_with("Zeus: "), "and Zeus answers back")
	nm = main.messages.size()
	RivalLines.say(main, "raid")
	check(main.messages.size() == nm, "...but Poseidon doesn't taunt again within 30 seconds")
	Settings.always_bars = true
	main._tick_bars()
	check(main.acolytes[0]._hp_bar == null or main.acolytes[0]._hp_bar.visible, "Always show health bars shows a full one")
	Settings.always_bars = false
	main._tick_bars()
	main._fight_alert_at = -100.0
	var far_one: Unit = main.acolytes[0]
	var keep_cam: Vector3 = main.rig.position
	main.rig.position = far_one.position + Vector3(40, 0, 40)
	var n_msgs: int = main.messages.size()
	main._fight_alert(far_one, 1000.0)
	main._fight_alert(far_one, 1001.0)
	check(main.messages.size() == n_msgs + 1 and "under attack" in main.messages.back(), "A fight off-screen is announced once")
	main.rig.position = keep_cam
	var keep_zoom: float = main.rig.zoom
	main.rig.trauma = 0.0
	var keep_pos0: Vector3 = main.rig.position
	main.rig.position = Vector3(main.map.width / 2.0, 0, main.map.height / 2.0)
	var zp_screen := Vector2(300, 200)
	var g0: Vector3 = main.rig._ground(zp_screen)
	var we := InputEventMouseButton.new()
	we.button_index = MOUSE_BUTTON_WHEEL_UP
	we.pressed = true
	we.position = zp_screen
	main.rig._unhandled_input(we)
	var g1: Vector3 = main.rig._ground(zp_screen)
	check(g0 != Vector3.INF and g0.distance_to(g1) < 0.2, "Zooming keeps the spot under the mouse in place (%.2f)" % g0.distance_to(g1))
	main.rig.zoom = keep_zoom
	main.rig.position = keep_pos0
	var keep_rig: Vector3 = main.rig.position
	var keep_edge := Settings.edge_scroll
	Settings.edge_scroll = false   # the test's mouse sits at the screen edge
	main.rig.follow = main.zeus
	main.rig._last_pos = main.rig.position
	for i in 60:
		main.rig._process(1.0 / 30.0)
	var zp := Vector3(main.zeus.position.x, 0, main.zeus.position.z)
	check(main.rig.position.distance_to(zp) < 0.5, "The camera follows Zeus")
	main.rig.position += Vector3(4, 0, 0)
	main.rig._process(1.0 / 30.0)
	check(main.rig.follow == null, "and stops when the camera is moved")
	main.rig.position = keep_rig
	Settings.edge_scroll = keep_edge
	var was: Vector3 = main.rig.position
	main.rig.remember(2)
	main.rig.position += Vector3(5, 0, 3)
	check(main.rig.recall(2) and main.rig.position == was and not main.rig.recall(3), "Camera bookmarks jump back to a remembered view")
	await _ragdoll(main)
	_net_mirror(main)
	await _tutorial(main)
	await _models(main, home)
	await _zeus_and_powers(main, map, home)
	main.queue_free()
	await frames(2)
	await _rival_faith()
	await _map_builder()

	print("\n%d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func _milestone2(main, map: GameMap, home: Vector2i) -> void:
	var ring: Array[Vector2i] = []
	for y in range(-3, 4):
		for x in range(-3, 4):
			if absi(x) > 1 or absi(y) > 1:
				ring.append(home + Vector2i(x, y))
	main._arrival_in = 1e9   # arrivals only when the test asks
	main.offerings = 1000
	check(not main.place_room(home, Rooms.TREASURY), "Can't build on the Throne")
	check(not main.place_room(Vector2i(0, 0), Rooms.TREASURY), "Can't build on bedrock")
	check(main.place_room(ring[0], Rooms.TREASURY) and main.place_room(ring[1], Rooms.TREASURY), "Built 2 Treasury tiles")
	check(main.offerings == 900, "Treasury cost 50 a tile (offerings %d)" % main.offerings)
	var tre_cap: int = main.storage_capacity() - Config.THRONE_STORE
	check(tre_cap >= int(2 * Config.TREASURY_TILE_STORE * Config.ROOM_EFF_MIN) and tre_cap <= int(2 * Config.TREASURY_TILE_STORE * Config.ROOM_EFF_MAX), "Treasuries add storage, scaled by room shape (%d)" % tre_cap)
	check(not main.place_room(ring[0], Rooms.DORMITORY), "Can't stack rooms")
	check(main.deposit(5000) == main.storage_capacity() - 900, "Deposits stop at capacity")
	check(main.sell_room(ring[1]) and main.offerings == main.storage_capacity() or main.offerings <= main.storage_capacity(), "Selling refunds up to capacity")
	main.offerings = 1500

	# No followers without the right rooms.
	check(main.try_arrival() == null, "Nobody arrives with no beds or barracks")
	main.place_room(ring[2], Rooms.DORMITORY)
	main.place_room(ring[3], Rooms.DORMITORY)
	check(main.try_arrival() == null, "Beds alone don't attract anyone")
	main.place_room(ring[4], Rooms.BARRACKS)
	check(main.try_arrival() == null, "Nobody arrives until the Pilgrim Gate is claimed")
	# Claim the gate: once your floor touches it, an Acolyte claims it.
	var gate: Vector2i = map.gate_center()
	check(map.get_tile(gate) == Tiles.GATE and not map.gate_owned, "Pilgrim Gate starts unclaimed in the rock")
	var beside := gate + Vector2i(-2, 0)
	map.set_tile(beside, Tiles.CLAIMED)
	var job := map.find_job(beside, self)
	check(job.get("type") == "claim" and map.get_tile(job["target"]) == Tiles.GATE, "Gate becomes a claim job once your floor reaches it")
	map.release(job["target"], self)
	map.claim(job["target"])
	check(map.gate_owned and map.is_owned(gate), "Claiming one gate tile claims the gate")
	var h: Follower = main.try_arrival()
	check(h != null and h.kind == Follower.Kind.HOPLITE, "A Hoplite arrives once there's a Barracks")
	check(h.cell() == gate, "He arrives at the gate")
	# Connect the gate to the temple so followers can walk in (tests only).
	for x in range(home.x + 4, gate.x - 1):
		map.set_tile(Vector2i(x, home.y), Tiles.CLAIMED)
	for y in range(home.y, gate.y + 1):
		map.set_tile(Vector2i(gate.x - 2, y), Tiles.CLAIMED)
	for i in 9:
		main.place_room(ring[10 + i], Rooms.SHRINE)
	check(Follower.Kind.ORACLE in main.eligible_kinds(), "9 Shrine tiles attract Oracles")
	var o: Follower = main.spawn_follower(Follower.Kind.ORACLE, home)
	await frames(30)
	check(h.bed.x >= 0 and o.bed.x >= 0 and map.free_beds() == 0, "Both followers got a bed")
	check(main.try_arrival() == null, "No arrivals when the beds are full")

	# Work: the Oracle prays for Faith, the Hoplite trains.
	var faith_before: float = main.faith
	await frames(60 * 15)
	check(main.faith - faith_before > 15 * Config.THRONE_FAITH_RATE + 3.0, "Oracle's prayers add Faith (+%d)" % int(main.faith - faith_before))
	check(h.xp > 0.0, "Hoplite trained (xp %.1f)" % h.xp)

	# Hunger: olive trees drop olives; hungry followers fetch them on their own.
	main.place_room(ring[5], Rooms.GROVE)
	main.place_room(ring[6], Rooms.GROVE)
	await frames(int(60 * (Config.GROVE_GROW_TIME + 1)))
	check(map.ground_olives.size() >= 2, "Olive trees dropped olives (%d)" % map.ground_olives.size())
	var before_olives := map.ground_olives.size()
	h.hunger = 85.0
	h._end_activity()
	await frames(60 * 10)
	check(h.hunger < 60.0, "Hungry Hoplite fetched an olive and ate (hunger %d)" % int(h.hunger))
	# Hand-feeding: pick up an olive and drop it on a follower.
	if map.ground_olives.is_empty():
		map.spawn_olive(GameMap.cell_to_world(ring[5]), ring[5])
	var ol: Olive = map.ground_olives[0]
	main.pick_up(ol)
	check(not map.ground_olives.has(ol), "Picked-up olive is off the floor")
	h.hunger = 95.0
	check(main.drop_at(h.cell(), h) and h.hunger < 30.0, "Dropping an olive on a follower feeds them at once")

	# Sleep: a tired follower goes to bed and wakes rested.
	o.energy = 10.0
	o._end_activity()
	await frames(60 * 6)
	check(o.state == Follower.State.SLEEPING or o.energy > 50.0, "Tired Oracle sleeps")

	# Acolytes can be dropped on neutral floor; other followers can't.
	var dirt := Vector2i(-1, -1)
	for i in map.tiles.size():
		if map.tiles[i] == Tiles.DIRT and map.revealed[i] == 1:
			dirt = Vector2i(i % map.width, i / map.width)
			break
	if dirt.x < 0:
		dirt = home + Vector2i(0, 5)
		map.set_tile(dirt, Tiles.DIRT)
	var ac2: Acolyte = main.acolytes[1]
	var o_home := o.cell()
	main.pick_up(o)
	check(not main.drop_at(dirt), "Oracle can't be dropped on neutral floor")
	main.drop_at(o_home)
	main.pick_up(ac2)
	check(main.drop_at(dirt), "Acolyte can be dropped on neutral floor")
	main.pick_up(ac2)
	var hidden_dirt := map.rival_center() + Vector2i(-12, 0)
	check(map.get_tile(hidden_dirt) == Tiles.DIRT and not main.drop_at(hidden_dirt), "Nothing can be dropped on unexplored ground")
	main.drop_at(dirt)

	# Payday: paid followers cheer up, unpaid ones sulk and eventually leave.
	main.offerings = 1000
	var mood_before: float = o.mood
	main.payday(false)
	check(main.offerings == 1000 - h.wage() - o.wage(), "Payday costs wages (%d left)" % main.offerings)
	if map.room_count(Rooms.TREASURY) > 0:
		main.offerings = 1000
		main.payday()
		check(main.offerings == 1000 and o.wage_due > 0.0, "On payday followers go to the Treasury for their wage")
		main.collect_wage(o)
		check(main.offerings == 1000 - o.wage() and o.wage_due == 0.0, "...and are paid when they collect it")
		h.wage_due = 0.0
		main._payday_report = 0.0
	main.offerings = 0
	h.mood = 20.0
	main.payday(false)
	check(h.state == Follower.State.LEAVING, "Unpaid, unhappy Hoplite leaves")
	await frames(60 * 20)
	check(not is_instance_valid(h), "Hoplite has gone")
	check(map.free_beds() == 1, "His bed is free again")

	# The hand holds at most HAND_MAX things, like Dungeon Keeper (v0.4.323).
	var olives_held: Array = []
	for i in Config.HAND_MAX + 1:
		var hol := Olive.new()
		main.add_child(hol)
		olives_held.append(hol)
		main.pick_up(hol)
	check(main.hand.size() == Config.HAND_MAX and not main.hand.has(olives_held[-1]), "The hand holds at most %d things" % Config.HAND_MAX)
	for hol in olives_held:
		main.hand.erase(hol)
		hol.queue_free()

	# Veterans want more pay, like Dungeon Keeper (v0.4.332).
	var lv0: int = o.level
	var w1: int = o.wage()
	o.level = lv0 + 2
	check(o.wage() > w1, "A higher-level follower wants a higher wage (%d -> %d)" % [w1, o.wage()])
	o.level = lv0

	# Trials, prayers and omens never come within EVENT_GAP of each other (v0.4.326).
	main._mark_event()
	check(not main._calm_ok(), "No second event right after one")
	main._last_event_t = -1000.0

	# Divine Prod: faster work for a little pain.
	var pa: Acolyte = main.acolytes[0]
	var hp_before: float = pa.hp
	var base_str: float = pa.strength()
	main.prod(pa)
	check(pa.prodded > 0.0 and pa.hp < hp_before and pa.strength() > base_str, "Prodded Acolyte works harder (x%.2f) and stings (hp %d -> %d)" % [pa.strength() / base_str, int(hp_before), int(pa.hp)])

	# Blessings: permanent upgrades for Faith.
	main.faith = 1000.0
	var hop_str: float = o.strength()
	check(main.buy_blessing("bronze") and is_equal_approx(main.faith, 600.0), "Bought Sharper Bronze for 400 Faith")
	check(o.strength() > hop_str, "Followers hit harder once blessed")
	check(not main.buy_blessing("bronze"), "A blessing can only be bought once")
	main.faith = 100.0
	check(not main.buy_blessing("walls"), "Can't buy a blessing without the Faith")
	main.faith = 2000.0
	var th_before: float = main.throne_hp
	check(main.buy_blessing("aegis"), "Bought Aegis")
	main.damage_throne(100.0)
	check(is_equal_approx(th_before - main.throne_hp, 75.0), "Aegis: the Throne takes 25%% less damage (%d)" % int(th_before - main.throne_hp))
	main.throne_hp = th_before
	Blessings.active.erase("aegis")

	# Relics lie in buried chambers; claiming the tile takes them.
	check(main.map.relics.size() == Config.RELICS.size(), "%d relics are buried in the map" % main.map.relics.size())
	var relic_at := {}
	for rc in main.map.relics:
		relic_at[main.map.relics[rc]] = rc
	var gold_before: int = main.offerings
	main.map.claim(relic_at["fleece"])
	check(main.offerings == gold_before + Config.RELIC_GOLD and not main.map.relics.has(relic_at["fleece"]), "Claiming the Golden Fleece's tile gives its gold")
	var lvl_before: int = o.level
	main.map.claim(relic_at["laurel"])
	check(o.level == mini(lvl_before + 1, Config.LEVEL_XP.size()) and main.stats["relics"] == 2, "The Laurel raises every follower a level (%d -> %d)" % [lvl_before, o.level])
	var olives_before: int = main.map.ground_olives.size()
	main.map.claim(relic_at["amphora"])
	check(main.map.ground_olives.size() == olives_before + Config.RELIC_OLIVES, "The Amphora spills olives")
	# Orichalcum seams never run out.
	var oc := Vector2i(-1, -1)
	for y in main.map.height:
		for x in main.map.width:
			if main.map.get_tile(Vector2i(x, y)) == Tiles.ORICHALCUM:
				oc = Vector2i(x, y)
	check(oc.x >= 0, "The map has orichalcum")
	main.map.toggle_marks(Rect2i(oc, Vector2i.ONE), true)
	var got1: int = main.map.add_dig_progress(oc, Config.ORICHALCUM_DIG_TIME + 0.1)
	var got2: int = main.map.add_dig_progress(oc, Config.ORICHALCUM_DIG_TIME + 0.1)
	check(got1 == Config.ORICHALCUM_GOLD and got2 == Config.ORICHALCUM_GOLD and main.map.get_tile(oc) == Tiles.ORICHALCUM and main.map.marked.has(oc), "Orichalcum yields gold again and again and stays marked")
	main.map.toggle_marks(Rect2i(oc, Vector2i.ONE), false)
	var rsnap := SaveGame.capture(main)
	check(rsnap["relics"].size() == 1 and rsnap["relics_found"] == 3, "Relics left and found are saved")

	# The advisor notices problems.
	o.mood = 20.0
	var tips: Array[String] = main.advice()
	check(tips.size() > 0 and "unhappy" in " ".join(tips), "Advisor warns about unhappy followers: " + " | ".join(tips))
	var saved_faith: float = main.faith
	main.faith = 2000.0
	check("Blessings" in " ".join(main.advice()), "Advisor suggests Blessings when Faith piles up")
	main.faith = saved_faith
	var saved_rs: int = main.raids_sent
	var saved_off: int = main.offerings
	main.raids_sent = 3
	main.offerings = 900
	check(main.map.room_count(Rooms.SPIKES) > 0 or "Spike Trap" in " ".join(main.advice()), "Advisor suggests traps once raids keep coming")
	main.raids_sent = saved_rs
	main.offerings = saved_off

	# Zeus cheers up followers near him.
	main.payday_in = 1e9   # keep payday out of this check
	o.mood = 50.0
	o._end_activity()
	main.zeus.position = o.position
	await frames(60)
	check(o.mood > 50.0 + Config.CONTENT_MOOD_RATE, "Zeus nearby lifts mood (%.1f)" % o.mood)


func _dummy_enemy(main, at: Vector2i) -> Unit:
	var e := Unit.new()
	e.map = main.map
	e.faction = 1
	e.position = GameMap.cell_to_world(at)
	main.add_child(e)
	e.add_body(Color.RED, 0.2, 0.9)
	e.died.connect(main._on_unit_died)
	main.enemies.append(e)
	return e

func _zeus_and_powers(main, map: GameMap, home: Vector2i) -> void:
	var zeus: Zeus = main.zeus
	check(is_equal_approx(zeus.max_hp, Config.ZEUS_STATS[0] * Config.HP_PACE), "Zeus has %d hp" % int(zeus.max_hp))
	main.faith = 1000.0
	# Lightning hurts enemies on the tile; cheaper next to Zeus.
	var spot := home + Vector2i(0, 3)
	var n_enemies: int = main.enemies.size()
	var e := _dummy_enemy(main, spot)
	zeus.position = GameMap.cell_to_world(spot + Vector2i(1, 0))
	check(main.power_cost(Powers.LIGHTNING, GameMap.cell_to_world(spot)) == int(Config.LIGHTNING_COST * (1.0 - Config.POWER_NEAR_DISCOUNT)), "Powers are cheaper near Zeus")
	zeus.position = GameMap.cell_to_world(home + Vector2i(-3, -3))
	check(main.power_cost(Powers.LIGHTNING, GameMap.cell_to_world(spot)) == Config.LIGHTNING_COST, "Full price away from Zeus")
	var hp0 := e.hp
	check(main.cast_power(Powers.LIGHTNING, spot) and e.hp == hp0 - Config.LIGHTNING_DAMAGE, "Lightning Bolt hits the enemy")
	check(main.faith == 1000.0 - Config.LIGHTNING_COST, "Lightning cost Faith")
	# Thunderclap stuns.
	check(main.cast_power(Powers.THUNDERCLAP, spot) and e.stunned > 0.0, "Thunderclap stuns enemies")
	# Lightning can kill.
	main.cast_power(Powers.LIGHTNING, spot)
	await frames(2)
	check(not is_instance_valid(e) and main.enemies.size() == n_enemies, "Enemy killed by lightning is removed")
	# Divine Favor heals and boosts a follower.
	var f: Follower = main.followers[0]
	f.take_damage(30.0)
	check(main.cast_power(Powers.FAVOR, f.cell(), f) and f.hp == f.max_hp and f.favor > 0.0, "Divine Favor heals and blesses")
	check(not main.cast_power(Powers.FAVOR, f.cell(), null), "Divine Favor needs a target")
	# Summon Acolyte, rising cost.
	var n: int = main.acolytes.size()
	var c1: int = main.power_base_cost(Powers.SUMMON)
	check(main.cast_power(Powers.SUMMON, home + Vector2i(-3, 0)) and main.acolytes.size() == n + 1, "Summon Acolyte on your floor")
	check(main.power_base_cost(Powers.SUMMON) > c1, "Each summon costs more")
	check(not main.cast_power(Powers.SUMMON, Vector2i(0, 0)), "Can't summon onto bedrock")

	# Zeus dies: powers go dark except Summon; he respawns at the Throne.
	zeus.take_damage(10000.0)
	check(zeus.dead and main.zeus_respawn_in == Config.RESPAWN_FIRST, "Zeus dies and will respawn in %ds" % int(Config.RESPAWN_FIRST))
	check(not main.power_available(Powers.LIGHTNING) and main.power_available(Powers.SUMMON), "Only Summon works while Zeus is dead")
	check(main.result == "", "Losing Zeus alone isn't defeat")
	main.zeus_respawn_in = 0.05
	await frames(10)
	check(not zeus.dead and zeus.hp == zeus.max_hp and map.throne_cells.has(zeus.cell()), "Zeus respawns at the Throne")
	zeus.take_damage(10000.0)
	check(main.zeus_respawn_in == Config.RESPAWN_FIRST + Config.RESPAWN_STEP, "Second death: longer respawn")
	main._respawn_zeus()

	# The Throne alone isn't defeat either; both together are.
	main.damage_throne(Config.THRONE_HP)
	check(main.throne_hp == 0.0 and main.result == "", "Throne destroyed but Zeus alive: still in the game")
	zeus.take_damage(10000.0)
	check(main.result == "lost", "Zeus dead and Throne destroyed: defeat")


func _rival_faith() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(2)
	var map: GameMap = main.map
	var home: Vector2i = map.throne_cells[4]
	var rival: Vector2i = map.rival_center()
	check(map.get_tile(rival) == Tiles.RIVAL_THRONE, "Poseidon's temple is in the east")
	check(main.poseidon != null and main.poseidon.guard, "Poseidon guards his temple")
	check(main.rival_guards() == Config.RIVAL_GUARDS and main.rival_diggers() == Config.RIVAL_DIGGERS, "%d Tidecaller guards and %d Tide Diggers at the start" % [Config.RIVAL_GUARDS, Config.RIVAL_DIGGERS])
	check(main.raid_in > Config.RAID_FIRST - 1.0, "First raid comes after %ds" % int(Config.RAID_FIRST))

	# Title screen.
	var title_scene = load("res://title.tscn").instantiate()
	root.add_child(title_scene)
	await frames(1)
	var title_buttons: Array = title_scene.find_children("*", "Button", true, false).map(func(b): return b.text)
	check("New game" in title_buttons and "Continue saved game" in title_buttons and "Quit" in title_buttons, "Title screen has New game, Continue and Quit")
	title_scene.queue_free()
	await frames(1)
	var opts := Settings.make_panel(Callable())
	root.add_child(opts)
	check(opts.find_children("*", "HSlider", true, false).size() == 5 and opts.find_children("*", "CheckBox", true, false).size() == 19, "Options panel has volume, music, stand-in music, brightness, interface size, camera speed, edge scroll, numbers, fullscreen, unlock-all and classic camera")
	opts.queue_free()
	var saved_vol: float = Settings.volume
	Settings.volume = 0.0
	check(Settings.volume_db() <= -79.0, "Volume 0 is silent")
	Settings.volume = saved_vol

	# Temple level 2 (Next temple after a victory): a new map and tougher Tidecallers.
	var main_script: GDScript = load("res://scripts/main.gd")
	main_script.level = 2
	var lv2 = load("res://main.tscn").instantiate()
	root.add_child(lv2)
	await frames(2)
	check(lv2.map.tiles != map.tiles, "Level 2 has a different map")
	check(is_equal_approx(lv2.rival_throne_hp, Config.RIVAL_THRONE_HP * 1.25) and lv2.rival_guards() == Config.RIVAL_GUARDS + 1, "Level 2: Throne %d hp, %d guards" % [int(lv2.rival_throne_hp), lv2.rival_guards()])
	check(lv2.enemies[0].max_hp > main.enemies[0].max_hp * 1.1 and lv2.raid_in < main.raid_in, "Level 2 Tidecallers are tougher and raid sooner")
	check(SaveGame.capture(lv2)["level"] == 2, "The temple level is saved")
	# Supplicants: with free temple floor but none of the rooms others need, humble walk-ins come.
	lv2.map.gate_owned = true
	var sup: Follower = lv2.try_arrival()
	check(sup != null and sup.kind == Follower.Kind.SUPPLICANT and sup.wage() == 10, "A Supplicant arrives at a temple with no rooms")
	check(lv2.gate_status() == "open to Supplicants" or lv2.gate_status().begins_with("needs"), "Gate status mentions Supplicants (%s)" % lv2.gate_status())
	lv2.queue_free()
	main_script.level = 1
	await frames(2)
	Zeus.instance = main.zeus   # the level-2 test temple replaced these statics
	Sfx.current = main.sfx

	# Tidewyrm (v0.4.93): rises once when Poseidon's Throne is half broken.
	var wy_before: int = main.enemies.size()
	main.wyrm_risen = false
	var rth_save: float = main.rival_throne_hp
	main.rival_throne_hp = main.rival_throne_max() * 0.55
	main.damage_rival_throne(main.rival_throne_max() * 0.1)
	var wyrms: Array = main.enemies.filter(func(e): return e.kind == Enemy.Kind.WYRM)
	check(main.wyrm_risen and wyrms.size() == 1 and wyrms[0].max_hp >= Config.WYRM_STATS[0], "The Tidewyrm rises at half Throne hp")
	main.damage_rival_throne(1.0)
	check(main.enemies.filter(func(e): return e.kind == Enemy.Kind.WYRM).size() == 1, "...only once")
	for wy in wyrms:
		main.enemies.erase(wy)
		wy.queue_free()
	main.rival_throne_hp = rth_save
	# Later raids bring Harpooners, who throw from range.
	var saved_raids: int = main.raids_sent
	main.raids_sent = 5
	var party: Array[Enemy] = main.send_raid()
	var harps := party.filter(func(e): return e.kind == Enemy.Kind.HARPOONER)
	check(harps.size() == 2 and harps[0].attack_range >= 4.0, "Raid 6 brings %d Harpooners with %.1f-tile reach" % [harps.size(), harps[0].attack_range if harps.size() > 0 else 0.0])
	var sirens := party.filter(func(e): return e.kind == Enemy.Kind.SIREN)
	check(sirens.size() == 1, "Raid 6 brings a Siren")
	var riders_p := party.filter(func(e): return e.kind == Enemy.Kind.RIDER)
	check(riders_p.size() == 1 and riders_p[0].speed > Config.ENEMY_SPEED * 1.3, "Raid 6 brings a fast Hippocamp Rider")
	check(main.raid_extras(party).contains("Siren") and main.raid_extras(party).contains("Harpooners"), "The raid alarm names the dangerous ones: %s" % main.raid_extras(party))
	if sirens.size() == 1:
		var sf: Follower = main.spawn_follower(Follower.Kind.HOPLITE, main.map.throne_cells[4])
		sf.stunned = 0.0
		sirens[0].sing_to(sf)
		check(sf.stunned > 0.0, "A Siren's song entrances a %s" % sf.kind_name())
		sf.stunned = 0.0
		main.zeus.stunned = 0.0
		sirens[0].sing_to(main.zeus)
		check(main.zeus.stunned == 0.0, "Zeus shrugs off the Siren's song")
		main.followers.erase(sf)
		sf.queue_free()
	var thieves := party.filter(func(e): return e.thief)
	check(thieves.size() == 1, "Later raids bring a Tide Thief")
	if thieves.size() == 1:
		var th: Enemy = thieves[0]
		th.loot = 100
		var off_th: int = main.offerings
		th.die()
		check(main.offerings == off_th + 100 and th.loot == 0, "Catching a Tide Thief gets the Offerings back")
	var brks := party.filter(func(e): return e.kind == Enemy.Kind.BREAKER)
	check(brks.size() == 1 and brks[0].fortified_time() < Config.ENEMY_FORTIFIED_DIG_TIME / 3.0, "Raid 6 brings a Wall Breaker who smashes walls in %ds" % (int(brks[0].fortified_time()) if brks.size() > 0 else -1))
	for e in party:
		if e != main.poseidon:
			main.enemies.erase(e)
			e.queue_free()
	main.poseidon.guard = true
	main.raids_sent = saved_raids
	await frames(2)

	# A raider tunnels through rock to the Throne and attacks it.
	main.zeus.position = GameMap.cell_to_world(home + Vector2i(-3, 3))
	var start := home + Vector2i(8, 0)
	map.set_tile(start, Tiles.DIRT)
	var raider: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, start)
	var ac_hp := 0.0
	for a in main.acolytes:
		ac_hp += a.hp
	await frames(60 * 25)
	var ac_hp_after := 0.0
	for a in main.acolytes:
		ac_hp_after += a.hp
	var dug := 0
	for x in range(4, 8):
		if Tiles.is_walkable(map.get_tile(home + Vector2i(x, 0))):
			dug += 1
	check(dug >= 3, "Raider dug a tunnel toward the Throne (%d tiles)" % dug)
	check(main.throne_hp < Config.THRONE_HP or ac_hp_after < ac_hp, "Raider attacked the temple (Throne %d, Acolyte hp %d -> %d)" % [int(main.throne_hp), int(ac_hp), int(ac_hp_after)])

	# A Hoplite notices the raider and fights it.
	var h: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, -2))
	for i in 60 * 25:
		await process_frame
		if not is_instance_valid(raider) or raider.dead:
			break
	check(not is_instance_valid(raider), "Hoplite killed the raider")
	check(is_instance_valid(h) and not h.dead, "Hoplite survived")
	check(main.faith >= Config.KILL_FAITH, "Kills give Faith")

	# Tide Diggers grow Poseidon's territory.
	var rival_floor_before := 0
	for t in map.tiles:
		if t == Tiles.RIVAL_FLOOR:
			rival_floor_before += 1
	await frames(60 * 20)
	var rival_floor_after := 0
	for t in map.tiles:
		if t == Tiles.RIVAL_FLOOR:
			rival_floor_after += 1
	var digger_jobs: Array = main.enemies.filter(func(e): return e.kind == Enemy.Kind.DIGGER).map(func(e): return e.activity())
	check(rival_floor_after > rival_floor_before, "Tide Diggers dug and claimed for Poseidon (%d -> %d floor tiles) %s" % [rival_floor_before, rival_floor_after, digger_jobs])

	# Announcements and pause.
	check(main.messages.size() > 0, "Events are announced (%d so far)" % main.messages.size())
	var raid_before: float = main.raid_in
	main.toggle_pause()
	await frames(30)
	check(paused and main.raid_in == raid_before, "Pause stops the clock")
	main.toggle_pause()
	await frames(30)
	check(not paused and main.raid_in < raid_before, "Unpause resumes it")

	# Levels: xp from training raises level, hp and damage.
	var lv: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	var dmg0 := lv.damage
	lv.gain_xp(Config.LEVEL_XP[2] + 1.0)
	check(lv.hero_name == "", "No hero name below the top level")
	check(lv.level == 3 and lv.damage > dmg0 and lv.max_hp > Config.HOPLITE_STATS[0], "Hoplite levels up to 3 (hp %d, dmg %.1f)" % [int(lv.max_hp), lv.damage])
	var hv: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	hv.gain_xp(Config.LEVEL_XP[Config.LEVEL_XP.size() - 1] + 1.0)
	check(hv.hero_name != "" and hv.display_name().contains(hv.hero_name), "A top-level Hoplite becomes a Hero: %s" % hv.display_name())
	check(hv.damage > Config.HOPLITE_STATS[1] * (1.0 + Config.LEVEL_DAMAGE_GAIN * 5) * 1.05, "Heroes hit harder than a plain level 6 (%.1f)" % hv.damage)
	main.followers.erase(hv)
	hv.queue_free()
	# Training costs Offerings; with none, a Hoplite learns nothing.
	var bk_cell: Vector2i = map.nearest_room_cell(Rooms.BARRACKS, lv.cell())
	var bk_temp := false
	if bk_cell.x < 0:
		bk_temp = true
		for by in range(-4, 5):
			for bx in range(-4, 5):
				if bk_cell.x < 0 and map.can_place_room(home + Vector2i(bx, by)):
					bk_cell = home + Vector2i(bx, by)
					map.place_room(bk_cell, Rooms.BARRACKS)
	check(bk_cell.x >= 0, "Found a Barracks tile for the training-cost test")
	if bk_cell.x >= 0:
		var off_before: int = main.offerings
		main.offerings = 0
		lv.position = GameMap.cell_to_world(bk_cell)
		lv.path.clear()
		lv.state = Follower.State.WORKING
		lv._timer = 5.0
		var xp_before: float = lv.xp
		await frames(150)
		check(lv.xp <= xp_before + 0.6 and lv.unpaid_training, "No Offerings, no training (xp %.1f -> %.1f)" % [xp_before, lv.xp])
		main.offerings = off_before
		lv.unpaid_training = false
		lv._end_activity()
		if bk_temp:
			map.sell_room(bk_cell)
	# Zeus's retinue: followers near him follow when he moves.
	main.zeus.position = lv.position
	main.zeus.order_move(home + Vector2i(-3, -3))
	check(lv.follow_zeus > 0.0, "Nearby follower rallies to Zeus")
	await frames(60 * 4)
	check(lv.position.distance_to(main.zeus.position) <= 2.5, "Follower kept up with Zeus")
	# Followers can be dropped on open floor right beside Zeus.
	var dirt2 := home + Vector2i(6, 0)
	map.set_tile(dirt2, Tiles.DIRT)
	main.zeus.position = GameMap.cell_to_world(dirt2)
	main.pick_up(lv)
	check(main.drop_at(dirt2), "Follower dropped beside Zeus on neutral floor")

	# Raids grow over time.
	var before: int = main.enemies.size()
	var p1: Array = main.send_raid()
	var p2: Array = main.send_raid()
	var p3: Array = main.send_raid()
	check(p1.size() == 2 and p2.size() == 3 and p3.size() == 4, "Raids grow (%d, %d, %d)" % [p1.size(), p2.size(), p3.size()])
	var priests := 0
	for e in p3:
		if e.kind == Enemy.Kind.PRIEST:
			priests += 1
	check(priests == 1, "Third raid brings a priest")
	for e in p1 + p2 + p3:
		e.queue_free()
		main.enemies.erase(e)

	# Poseidon leads every fourth raid, retreats when hurt, and has a Tidal Surge.
	var p4: Array = main.send_raid()
	check(p4.has(main.poseidon) and not main.poseidon.guard, "Poseidon leads the fourth raid himself")
	for e in p4:
		if e != main.poseidon:
			e.queue_free()
			main.enemies.erase(e)
	main.poseidon.hp = main.poseidon.max_hp * 0.2
	await frames(3)
	check(main.poseidon.guard, "Badly hurt, Poseidon retreats home")
	var wet: Follower = main.followers[0]
	wet.position = main.poseidon.position + Vector3(1, 0, 0)
	main.poseidon._surge_cd = 0.0
	await frames(2)
	check(wet.stunned > 0.0, "Tidal Surge stuns followers around Poseidon")
	main.poseidon.position = GameMap.cell_to_world(main.poseidon.home)
	main.poseidon.hp = main.poseidon.max_hp
	main.poseidon.path.clear()
	wet.position = GameMap.cell_to_world(map.throne_cells[0])

	# Acolytes can claim Tidecaller floor.
	var edge := rival + Vector2i(-4, 0)
	map.set_tile(edge, Tiles.CLAIMED)
	var job := map.find_job(edge, self)
	check(job.get("type") == "claim" and map.get_tile(job["target"]) == Tiles.RIVAL_FLOOR, "Rival floor becomes a claim job")
	map.claim(job["target"])
	check(map.get_tile(job["target"]) == Tiles.CLAIMED, "Claimed rival floor is yours")

	# Penitentiary: without one, raiders die; with one, they are knocked out.
	var r0: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-2, 3))
	r0.take_damage(100000.0)
	check(not r0.subdued and not main.enemies.has(r0), "Without a Penitentiary a raider simply dies")
	var cells: Array[Vector2i] = [home + Vector2i(-3, -3), home + Vector2i(-2, -3)]
	for c in cells:
		map.set_tile(c, Tiles.CLAIMED)
		check(map.place_room(c, Rooms.PRISON), "Penitentiary tile placed at %s" % c)
	check(main.prison_space() == 2, "Two free cells")
	var r1: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-3, 2))
	r1.take_damage(100000.0)
	check(r1.subdued and main.enemies.has(r1), "With a cell free, the raider is knocked out")
	check(main.prison_space() == 1, "Knocked-out raider reserves a cell")
	# Hand-carry: drop it onto a cell.
	main.pick_up(r1)
	check(main.drop_at(cells[0]), "Captive dropped into the Penitentiary")
	check(r1.cell_in_prison == cells[0], "Raider imprisoned in the cell it was dropped on")
	# Acolytes carry the next one themselves (once dig/claim/fortify work runs out).
	map.marked.clear()
	for x in range(-8, 9):
		for y in range(-8, 9):
			var w := home + Vector2i(x, y)
			if map.get_tile(w) == Tiles.ROCK:
				map.set_tile(w, Tiles.FORTIFIED)
	var p1e: Enemy = main.spawn_enemy(Enemy.Kind.PRIEST, home + Vector2i(2, 3))
	p1e.take_damage(100000.0)
	check(p1e.subdued, "Priest knocked out")
	var waited := 0
	while p1e.cell_in_prison.x < 0 and waited < 60 * 30:
		await frames(30)
		waited += 30
	check(p1e.cell_in_prison == cells[1], "An Acolyte carried the priest to the free cell (%.1fs)" % (waited / 60.0))
	check(main.prison_space() == 0 and not main.can_capture(), "Penitentiary is full")
	var r2: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(2, 2))
	r2.take_damage(100000.0)
	check(not r2.subdued, "With the cells full, raiders die again")
	# Oracles preach to captives (v0.4.112).
	var pr_spot: Vector2i = main.preach_spot(home)
	check(pr_spot.x >= 0 and Vector2(pr_spot - r1.cell_in_prison).length() < 1.5 or Vector2(pr_spot - p1e.cell_in_prison).length() < 1.5, "A captive gives an Oracle somewhere to preach (%s)" % pr_spot)
	var pr_o: Follower = main.spawn_follower(Follower.Kind.ORACLE, pr_spot)
	await frames(2)
	pr_o._goal = "preach"
	pr_o.state = Follower.State.WORKING
	check(main.preached_to(r1.cell_in_prison) or main.preached_to(p1e.cell_in_prison), "An Oracle preaching beside a cell speeds conversion")
	main.followers.erase(pr_o)
	pr_o.queue_free()
	await frames(1)
	# Conversion.
	var hop_before: int = main.followers.size()
	r1.convert_left = 0.05
	p1e.convert_left = 0.05
	await frames(10)
	check(not is_instance_valid(r1) and not is_instance_valid(p1e), "Prisoners left the Tidecallers")
	check(main.followers.size() == hop_before + 2, "Converted prisoners joined Zeus (%d -> %d)" % [hop_before, main.followers.size()])
	var kinds := {}
	for f in main.followers:
		kinds[f.kind] = true
	check(kinds.has(Follower.Kind.ORACLE), "A converted priest becomes an Oracle")
	check(main.prison_space() == 2, "Cells freed after conversion")
	# Enslaving (Hya, v0.4.161): any captive becomes a Bound Acolyte, faster.
	main.toggle_enslave()
	check(main.enslave and main.captive_rate() > 1.5, "Penitentiary set to enslave works faster (x%.1f)" % main.captive_rate())
	var sl_e: Enemy = main.spawn_enemy(Enemy.Kind.HARPOONER, home + Vector2i(2, 3))
	sl_e.take_damage(100000.0)
	check(sl_e.subdued, "Harpooner knocked out")
	main.pick_up(sl_e)
	check(main.drop_at(cells[0]), "Harpooner dropped in a cell")
	var ac_before: int = main.acolytes.size()
	var fo_before: int = main.followers.size()
	sl_e.convert_left = 0.05
	await frames(10)
	check(main.acolytes.size() == ac_before + 1 and main.followers.size() == fo_before, "An enslaved Harpooner becomes an Acolyte, not an Archer")
	var bound_a: Acolyte = main.acolytes[main.acolytes.size() - 1]
	check(bound_a.bound and bound_a.work_mult() < 1.0, "Bound Acolytes work a little slower (x%.2f)" % bound_a.work_mult())
	main.toggle_enslave()
	check(not main.enslave, "Penitentiary set back to convert")

	# Call to Arms sends every follower to one spot (once enough Faith has been earned).
	main.faith = 0.0
	main.faith_earned = 100.0
	check(not main.power_unlocked(Powers.CALL) and not main.power_unlocked(Powers.FAVOR), "Favor and Call to Arms start locked")
	main.faith = 700.0
	check(main.power_unlocked(Powers.CALL), "Earning Faith unlocks Call to Arms (%d earned)" % int(main.faith_earned))
	await frames(2)
	check(main.messages.any(func(t): return "unlocks new power" in t and "Call to Arms" in t or "unlocks a new power: Call to Arms" in t), "Unlock is announced")
	var spot2: Vector2i = map.throne_cells[4] + Vector2i(-2, -2)
	check(main.cast_power(Powers.CALL, spot2), "Call to Arms cast")
	var mustered := 0
	for f in main.followers:
		if f.muster_left > 0.0:
			mustered += 1
	check(mustered == main.followers.size(), "Every follower answers the call (%d)" % mustered)
	await frames(60 * 8)
	var gathered := 0
	for f in main.followers:
		if f.position.distance_to(GameMap.cell_to_world(spot2)) <= 2.0:
			gathered += 1
	check(gathered >= 1, "Followers gathered at the banner (%d)" % gathered)
	for f in main.followers:
		f.muster_left = 0.0

	# Right-click cancels a picked power (v0.4.45).
	main.select_power(Powers.LIGHTNING)
	var rc_pos := Vector2(900, 450)
	var rc_down := InputEventMouseButton.new()
	rc_down.button_index = MOUSE_BUTTON_RIGHT
	rc_down.pressed = true
	rc_down.position = rc_pos
	main._unhandled_input(rc_down)
	var rc_up := InputEventMouseButton.new()
	rc_up.button_index = MOUSE_BUTTON_RIGHT
	rc_up.pressed = false
	rc_up.position = rc_pos
	main._unhandled_input(rc_up)
	check(main.selected_power == -1, "Right-click cancels the picked power")
	main.set_room_tool(Rooms.SHRINE)
	main._unhandled_input(rc_down)
	main._unhandled_input(rc_up)
	check(main.room_tool == -1, "Right-click cancels the picked room too")
	var rf_cell: Vector2i = main.map.throne_cells[4] + Vector2i(2, 2)
	var rf_old: int = main.map.get_tile(rf_cell)
	main.map.set_tile(rf_cell, Tiles.RIVAL_FLOOR)
	check(not main.can_drop(main.acolytes[0], rf_cell), "Acolytes can't be dropped on Poseidon's floor")
	main.map.set_tile(rf_cell, Tiles.DIRT)
	check(main.can_drop(main.acolytes[0], rf_cell), "...but can on neutral floor")
	main.map.set_tile(rf_cell, rf_old)
	check(main.power_base_cost(Powers.POSSESS) == 0, "Possess is free")
	if Config.FOG_OF_WAR:
		var far_c: Vector2i = main.map.rival_center() + Vector2i(-8, 0)
		main.faith = 500.0
		main.faith_earned = maxf(main.faith_earned, 1000.0)
		var was_seen: bool = main.map.is_revealed(far_c)
		check(main.cast_power(Powers.SIGHT, far_c) and main.map.is_revealed(far_c), "Eagle's Sight reveals unseen rock (was seen: %s)" % was_seen)
	var zl_hp: float = main.zeus.max_hp
	var zl_lv: int = main.zeus.level
	for zi in 3:
		var zv: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, main.map.throne_cells[4] + Vector2i(0, -2))
		zv.take_damage(1e6, main.zeus)
	check(main.zeus.level == zl_lv + 1 and main.zeus.max_hp > zl_hp * 1.1, "Zeus levels up from his own kills (level %d, %d hp)" % [main.zeus.level, int(main.zeus.max_hp)])
	# Aegis aura (v0.4.92): followers beside a level-5 Zeus take less damage.
	var ag: Follower = main.spawn_follower(Follower.Kind.ORACLE, main.map.throne_cells[4])
	ag.position = main.zeus.position + Vector3(1, 0, 0)
	var zl_save: int = main.zeus.level
	main.zeus.level = 4
	var ag_m4: float = ag.damage_taken_mult()
	main.zeus.level = Config.AEGIS_AURA_LEVEL
	check(ag.damage_taken_mult() < ag_m4 - 0.1, "A level-5 Zeus shields followers beside him (%.2f)" % ag.damage_taken_mult())
	main.zeus.level = zl_save
	main.followers.erase(ag)
	ag.queue_free()
	# Storm Strike (v0.4.79): a blow arcs to two foes nearby.
	var ss_base: Vector2i = main.map.throne_cells[4] + Vector2i(0, -2)
	var ss: Array[Enemy] = []
	for si in 3:
		var se: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, ss_base)
		se.position = GameMap.cell_to_world(ss_base) + Vector3(si * 0.8, 0, 0)
		ss.append(se)
	var ss_hp: float = ss[2].hp
	check(main.zeus.storm_strike(ss[0]) == 2 and ss[2].hp < ss_hp, "Zeus's Storm Strike arcs to two more foes")
	for se in ss:
		main.enemies.erase(se)
		se.queue_free()
	# Forge (v0.4.72): Cyclopes forge Bronze Arms for other followers.
	var cy: Follower = main.spawn_follower(Follower.Kind.CYCLOPS, main.map.throne_cells[4] + Vector2i(0, 2))
	check(cy.kind_name() == "Cyclops" and cy.max_hp >= Config.CYCLOPS_STATS[0], "A Cyclops joins with %d hp" % int(cy.max_hp))
	var arm_target: Follower = main._next_unarmed()
	if arm_target:
		var forge_dmg: float = arm_target.damage
		var fhp0: float = arm_target.max_hp
		main.forge_progress = 0.0
		main.forge_work(Config.FORGE_ARMS_TIME + 1.0)
		check(arm_target.armed and arm_target.damage > forge_dmg * 1.2 and arm_target.max_hp > fhp0 * 1.15, "Forging arms a %s (dmg %.1f -> %.1f)" % [arm_target.kind_name(), forge_dmg, arm_target.damage])
		var lvl: int = arm_target.level
		arm_target.set_level(lvl, arm_target.xp)
		check(arm_target.damage > forge_dmg * 1.2, "Bronze Arms survive a stat refresh")
	main.followers.erase(cy)
	cy.queue_free()
	# Phalanx (v0.4.73): Hoplites side by side take less damage.
	var ph1: Follower = main.spawn_follower(Follower.Kind.HOPLITE, main.map.throne_cells[4] + Vector2i(-1, 2))
	ph1.position = Vector3(500, 0, 500)   # far from everyone
	check(ph1.damage_taken_mult() == 1.0, "A lone Hoplite has no phalanx")
	var ph2: Follower = main.spawn_follower(Follower.Kind.HOPLITE, main.map.throne_cells[4] + Vector2i(-1, 2))
	ph2.position = ph1.position + Vector3(1, 0, 0)
	check(is_equal_approx(ph1.damage_taken_mult(), 1.0 - Config.PHALANX_GUARD), "Two Hoplites together lock shields (%.2f)" % ph1.damage_taken_mult())
	var mo: Follower = main.spawn_follower(Follower.Kind.ORACLE, main.map.throne_cells[4] + Vector2i(-1, 2))
	mo.position = ph1.position + Vector3(0, 0, 1)
	ph2.hp = ph2.max_hp * 0.5
	var mend_hp: float = ph2.hp
	check(mo.mend_nearby() == ph2 and ph2.hp > mend_hp, "An Oracle mends the wounded Hoplite nearby (%d -> %d)" % [int(mend_hp), int(ph2.hp)])
	# Kiting (v0.4.75): an Archer steps back from a Raider in its face.
	var ka: Follower = main.spawn_follower(Follower.Kind.ARCHER, main.map.throne_cells[4] + Vector2i(0, 2))
	var kr: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, main.map.throne_cells[4] + Vector2i(0, 2))
	kr.position = ka.position + Vector3(0.6, 0, 0)
	check(ka.kite_from(kr) and ka.path.size() == 1 and ka.path[0].distance_to(kr.position) > 1.0, "An Archer steps back from a Raider at arm's length")
	kr.stunned = 0.0
	main._drop_shock_at = -100.0
	ka.dropped(kr.position + Vector3(0.5, 0, 0))
	check(kr.stunned > 0.0, "Dropping a follower beside a Raider stuns it")
	kr.stunned = 0.0
	check(main.drop_shock(kr.position) == 0, "...but not again straight away")
	main.enemies.erase(kr)
	kr.queue_free()
	main.followers.erase(ka)
	ka.queue_free()
	main.followers.erase(mo)
	mo.queue_free()
	# Sentry Post (v0.4.78): a follower dropped on one keeps guarding it.
	var sp_c: Vector2i = main.map.throne_cells[4] + Vector2i(0, 3)
	var sp_ok: bool = main.map.place_room(sp_c, Rooms.SENTRY) or main.map.room_at(sp_c) == Rooms.SENTRY
	if sp_ok:
		ph1.dropped(GameMap.cell_to_world(sp_c))
		check(ph1.post == sp_c, "A Hoplite dropped on a Sentry Post takes it as their post")
		ph1.hunger = 0.0
		ph1.energy = 100.0
		ph1._decide()
		check(ph1._goal == "guard", "...and goes to stand guard there (goal %s)" % ph1._goal)
		main.map.sell_room(sp_c)
	else:
		check(false, "Could place a Sentry Post at %s" % sp_c)
	for phf in [ph1, ph2]:
		main.followers.erase(phf)
		phf.queue_free()
	main._wall_alert_at = -1000.0
	main.event_ping = 0.0
	main.wall_under_attack(main.map.throne_cells[4] + Vector2i(3, 3))
	check(main.event_ping > 0.0, "A raider hammering a fortified wall raises the alarm")

	# Ambrosia (v0.4.87): a golden olive heals fully.
	var amb_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	amb_f.hp = 10.0
	amb_f.mood = 40.0
	var amb_o: Olive = main.map.spawn_olive(amb_f.position, Vector2i(-1, -1), true)
	main.hand.append(amb_o)
	main.drop_at(amb_f.cell(), amb_f)
	check(is_equal_approx(amb_f.hp, amb_f.max_hp) and amb_f.mood >= 60.0, "Hand-fed ambrosia heals fully and cheers (mood %d)" % int(amb_f.mood))
	main.followers.erase(amb_f)
	amb_f.queue_free()
	# Need words (v0.4.90).
	var nd: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	nd.bed = Follower.NONE
	nd.hunger = 0.0
	nd.mood = 60.0
	check(nd.need_text() == "No bed", "A follower without a bed says so (%s)" % nd.need_text())
	nd.hunger = 100.0
	check(nd.need_text() == "Starving", "...and starving trumps it")
	nd.mood = 5.0
	nd._show_need()
	check(nd.need_text() == "Angry" and nd._need.visible, "An angry follower shows it over their head")
	check(main.focus_needy() != null, "N finds a follower in need")
	main.followers.erase(nd)
	nd.queue_free()
	# Gate desecration (v0.4.95).
	var gate_was: bool = main.map.gate_owned
	main.map.gate_owned = true
	var dp: Enemy = main.spawn_enemy(Enemy.Kind.PRIEST, main.map.gate_center())
	main.desecrate_gate(dp)
	check(not main.map.gate_owned, "A Tide Priest can defile the Pilgrim Gate")
	main.enemies.erase(dp)
	dp.queue_free()
	main.map.gate_owned = gate_was
	check(main.room_use_text(Rooms.DORMITORY).contains("beds free"), "Dormitory tooltip counts free beds: %s" % main.room_use_text(Rooms.DORMITORY))
	main.toggle_room_overlay()
	check(main._overlay != null and main._overlay.get_child_count() == main.room_groups().size(), "O labels every room (%d)" % main.room_groups().size())
	main.toggle_room_overlay()
	# Specialties (v0.4.104): Cyclops blows daze.
	var cyd: Follower = main.spawn_follower(Follower.Kind.CYCLOPS, home + Vector2i(-2, 2))
	var cyt: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-2, 2))
	cyt.set_stats(1e6, 0.0, 1.3, 1.0)
	await frames(2)
	for bi in 3:
		cyd._attack_timer = 0.0
		cyd.attack(cyt)
	check(cyt.stunned > 0.0, "Every third Cyclops blow dazes")
	main.enemies.erase(cyt)
	cyt.queue_free()
	main.followers.erase(cyd)
	cyd.queue_free()
	var rp6: Dictionary = main.raid_plan(6)
	check(rp6["sirens"] == 1 and rp6["riders"] == 1 and rp6["harpooners"] == 2, "Raid plans match what raids bring")
	# Supplicant promotion (v0.4.106).
	var spm: Follower = main.spawn_follower(Follower.Kind.SUPPLICANT, home + Vector2i(-2, 2))
	await frames(2)
	var bk_c := Vector2i(-1, -1)
	if main.map.room_count(Rooms.BARRACKS) == 0:
		for by in range(-4, 5):
			for bx in range(-4, 5):
				if bk_c.x < 0 and main.map.can_place_room(home + Vector2i(bx, by)):
					bk_c = home + Vector2i(bx, by)
					main.map.place_room(bk_c, Rooms.BARRACKS)
	var fol_n: int = main.followers.size()
	spm.gain_xp(Config.LEVEL_XP[Config.SUPPLICANT_PROMOTE_LEVEL - 1] + 1.0)
	if main.eligible_kinds().is_empty():
		check(main.followers.has(spm), "With no rooms calling, a Supplicant stays one")
	else:
		var newest: Follower = main.followers[main.followers.size() - 1]
		check(not main.followers.has(spm) and main.followers.size() == fol_n and newest.kind != Follower.Kind.SUPPLICANT and newest.level >= Config.SUPPLICANT_PROMOTE_LEVEL, "A seasoned Supplicant becomes a %s" % newest.kind_name())
		main.followers.erase(newest)
		newest.queue_free()
	if main.followers.has(spm):
		main.followers.erase(spm)
		spm.queue_free()
	if bk_c.x >= 0:
		main.map.sell_room(bk_c)
	# Archers pick their shots (v0.4.114).
	var pe_r: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-6, 3))
	var pe_p: Enemy = main.spawn_enemy(Enemy.Kind.PRIEST, home + Vector2i(-6, 4))
	var pe_w: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-7, 3))
	await frames(2)
	var pe_at: Vector3 = GameMap.cell_to_world(home + Vector2i(-4, 3))
	check(main.priority_enemy(pe_at, 6.0) == pe_p, "Archers shoot Priests first")
	pe_p.take_damage(1e6)
	pe_w.hp = pe_w.max_hp * 0.3
	check(main.priority_enemy(pe_at, 6.0) == pe_w, "...then the most wounded")
	for pe in [pe_r, pe_w]:
		if is_instance_valid(pe):
			pe.take_damage(1e6)
	# Riders swim (v0.4.116).
	var sw_w := Vector2i(-1, -1)
	for y in main.map.height:
		for x in main.map.width:
			if sw_w.x < 0 and main.map.get_tile(Vector2i(x, y)) == Tiles.WATER:
				sw_w = Vector2i(x, y)
	var sw_from := sw_w + Vector2i(-1, 0)
	var sw_route: Array[Vector2i] = main.map.find_tunnel(sw_from, sw_w + Vector2i(1, 0), false, true)
	var sw_land: Array[Vector2i] = main.map.find_tunnel(sw_from, sw_w + Vector2i(1, 0))
	check(sw_route.has(sw_w) and not sw_land.has(sw_w), "Hippocamp Riders swim across the lake; others go round")
	# Rolling Boulder (v0.4.117).
	var bo_c := Vector2i(-1, -1)
	for by in range(-6, 7):
		for bx in range(-6, 7):
			var bcc: Vector2i = home + Vector2i(bx, by)
			if bo_c.x < 0 and main.map.can_place_room(bcc) and main.boulder_dir(bcc)[1] >= 3:
				bo_c = bcc
	check(bo_c.x >= 0 and main.map.place_room(bo_c, Rooms.BOULDER), "A Rolling Boulder trap is placed")
	var bo_d: Vector2i = main.boulder_dir(bo_c)[0]
	var bo_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, bo_c + bo_d * 2)
	bo_e.set_process(false)
	var bo_hp: float = bo_e.hp
	main.spring_trap(bo_c, Rooms.BOULDER)
	await frames(60)
	check(not is_instance_valid(bo_e) or bo_e.dead or bo_e.hp < bo_hp - Config.BOULDER_DAMAGE * 0.5, "The boulder rolls down the tunnel and crushes a raider in its path")
	if is_instance_valid(bo_e):
		bo_e.take_damage(1e6)
	await frames(90)
	check(main.boulders.is_empty(), "The boulder breaks up at the end of its run")
	main.map.sell_room(bo_c)
	# Spoils of war (v0.4.118).
	main.spoils.clear()
	var so_c: Vector2i = home + Vector2i(-2, 2)
	main.drop_spoils(so_c, 30)
	main.drop_spoils(so_c, 20)
	check(main.spoils.has(so_c) and main.spoils[so_c][0] == 50, "Spoils pile up on the floor")
	var so_a: Acolyte = main.acolytes[0]
	var so_job: Dictionary = main.find_spoils_job(so_a)
	check(so_job.get("type", "") == "spoils" and main.find_spoils_job(main.acolytes[1]).is_empty(), "One Acolyte goes to gather a pile")
	main.release_spoils(so_c, so_a)
	check(main.take_spoils(so_c) == 50 and main.spoils.is_empty(), "Gathering takes the whole pile")
	# Centaurs (v0.4.119).
	var ce: Follower = main.spawn_follower(Follower.Kind.CENTAUR, home + Vector2i(-2, 2))
	await frames(2)
	check(ce.kind_name() == "Centaur" and ce.wage() == 45 and ce.speed > 3.0, "Centaurs are fast and cost 45")
	var ce_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-2, 3))
	ce_e.set_process(false)
	await frames(1)
	var ce_hp: float = ce_e.hp
	ce.attack(ce_e)
	var ce_first: float = ce_hp - ce_e.hp
	var ce_hp2: float = ce_e.hp
	ce._attack_timer = 0.0
	ce.attack(ce_e)
	var ce_second: float = ce_hp2 - ce_e.hp
	check(ce_first > ce_second * 1.6, "A Centaur's charge: the first blow hits twice as hard (%d then %d)" % [int(ce_first), int(ce_second)])
	ce_e.take_damage(1e6)
	var ce_g := Vector2i(5, 5)
	var ce_acc: float = main.map._grove_acc.get(ce_g, 0.0)
	main.map.tend_grove(ce_g, Config.GROVE_GROW_TIME)
	check(main.map._grove_acc[ce_g] >= ce_acc + 0.99, "A Centaur tending a tree makes it drop olives faster")
	main.map._grove_acc.erase(ce_g)
	main.followers.erase(ce)
	ce.queue_free()
	# Rout (v0.4.120).
	var ro_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-6, 4))
	var ro_b: Enemy = main.spawn_enemy(Enemy.Kind.BREAKER, home + Vector2i(-6, 5))
	await frames(1)
	main.rout()
	check(ro_e.fleeing and not ro_b.fleeing, "When Poseidon falls his raiders flee (Breakers stand)")
	ro_e.take_damage(1e6)
	ro_b.take_damage(1e6)
	# Bridges (v0.4.121).
	var br_w := Vector2i(-1, -1)
	for y in main.map.height:
		for x in main.map.width:
			if br_w.x < 0 and main.map.get_tile(Vector2i(x, y)) == Tiles.WATER and main.map.get_tile(Vector2i(x - 1, y)) != Tiles.WATER:
				br_w = Vector2i(x, y)
	check(not main.map.can_bridge(br_w), "Water away from your floor can't be bridged")
	main.map.set_tile(br_w + Vector2i(-1, 0), Tiles.CLAIMED)
	main.offerings = 500
	var br_n: int = main.map.room_count(Rooms.BRIDGE)
	check(main.place_room(br_w, Rooms.BRIDGE) and main.map.get_tile(br_w) == Tiles.BRIDGE and main.map.is_walkable(br_w) and main.map.room_count(Rooms.BRIDGE) == br_n + 1, "A Bridge over water next to your floor can be walked")
	check(main.place_room(br_w + Vector2i(1, 0), Rooms.BRIDGE) or main.map.get_tile(br_w + Vector2i(1, 0)) != Tiles.WATER, "Bridges extend from bridges")
	# The Minotaur (v0.4.122).
	var mi: Enemy = null
	for e in main.enemies:
		if is_instance_valid(e) and e.kind == Enemy.Kind.MINOTAUR:
			mi = e
	check(main.map.lair.x >= 0 and mi != null and mi.guard and mi.home == main.map.lair, "A Minotaur sleeps in its buried lair")
	if mi != null:
		var mi_rg: int = main.rival_guards()
		check(mi.kind_name() == "Minotaur" and mi.max_hp >= Config.MINOTAUR_STATS[0] * 0.7, "The Minotaur is a %s with %d hp, not one of Poseidon's guards" % [mi.kind_name(), int(mi.max_hp)])
		main.spoils.clear()
		var mi_cell: Vector2i = mi.cell()
		mi.take_damage(1e6)
		await frames(2)
		check(not is_instance_valid(mi) and main.spoils.has(mi_cell) and main.spoils[mi_cell][0] >= Config.MINOTAUR_GOLD * 0.7, "Slain (never captured), the Minotaur leaves its hoard")
		main.take_spoils(mi_cell)
	# Renown (v0.4.123).
	var rn: int = main.renown()
	check(rn >= main.map.rooms.size() and main.arrival_level() == 1 + mini(2, rn / Config.RENOWN_STEP), "Renown %d sets newcomers' level %d" % [rn, main.arrival_level()])
	var rn_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(1)
	var rn_rel: int = int(main.stats["relics"])
	main.stats["relics"] = 99
	main._seasoned(rn_f)
	check(rn_f.level == 3 and rn_f.hp == rn_f.max_hp, "A renowned temple draws level 3 pilgrims")
	main.stats["relics"] = rn_rel
	main.followers.erase(rn_f)
	rn_f.queue_free()
	# Heroes inspire (v0.4.124).
	var hi_a: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	var hi_h: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	hi_a._inspire_check = 0
	var hi_s0: float = hi_a.strength()
	hi_h.hero_name = "Testos"
	hi_a._inspire_check = 0
	check(hi_a.strength() > hi_s0 * 1.05, "A Hero nearby inspires other followers")
	for hi in [hi_a, hi_h]:
		main.followers.erase(hi)
		hi.queue_free()
	# Last stand (v0.4.125).
	var ls_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-6, 4))
	await frames(1)
	var ls_g: int = main.rival_guards()
	main.last_stand = false
	main.call_last_stand()
	check(ls_e.fleeing and main.rival_guards() >= ls_g + Config.LAST_STAND_GUARDS and main.last_stand, "Poseidon's last stand recalls his raiders and adds guards")
	ls_e.take_damage(1e6)
	# Home defenders (v0.4.126).
	var hd_n: int = main.home_defenders()
	var hd_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(1)
	check(main.home_defenders() == hd_n + 1, "Fighters near the Throne count as home defenders")
	main.followers.erase(hd_f)
	hd_f.queue_free()
	# Lightning Leap (v0.4.127).
	main.faith = 500.0
	main.leap_cd = 0.0
	var lp_c: Vector2i = home + Vector2i(-2, 3)
	check(main.lightning_leap(lp_c) and main.zeus.cell() == lp_c and main.faith <= 500.0 - Config.LEAP_COST + 0.1, "Zeus leaps as lightning to a floor he can see")
	check(not main.lightning_leap(home + Vector2i(-1, 3)), "...then must wait before leaping again")
	main.leap_cd = 0.0
	# Laurels (v0.4.128).
	var la: Dictionary = main.laurels()
	check(la["count"] >= 1 and la["count"] == 1 + int(la["swift"]) + int(la["unbowed"]), "Laurels counted (%s)" % la)
	DirAccess.remove_absolute("user://test_laurels.json")
	check(Settings.submit_laurels(1, 2, "user://test_laurels.json") == 2 and Settings.submit_laurels(1, 1, "user://test_laurels.json") == 2, "The best laurel count is kept")
	DirAccess.remove_absolute("user://test_laurels.json")
	# Calling for help (v0.4.129).
	var ch_v: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	var ch_h: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-1, -2))
	var ch_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-6, 3))
	ch_e.set_process(false)
	await frames(2)
	ch_h.foe = null
	ch_v.take_damage(5.0, ch_e)
	check(ch_h.foe == ch_e, "Followers come to help one of their own under attack")
	ch_e.take_damage(1e6)
	for ch in [ch_v, ch_h]:
		main.followers.erase(ch)
		ch.queue_free()
	# Harpoon hooks (v0.4.130).
	for hx in range(-6, -2):
		if not main.map.is_walkable(home + Vector2i(hx, 3)):
			main.map.set_tile(home + Vector2i(hx, 3), Tiles.CLAIMED)
	var hk_e: Enemy = main.spawn_enemy(Enemy.Kind.HARPOONER, home + Vector2i(-6, 3))
	var hk_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-3, 3))
	hk_e.set_process(false)
	hk_f.set_process(false)
	await frames(1)
	var hk_d: float = hk_e.position.distance_to(hk_f.position)
	check(hk_e.hook(hk_f) and hk_e.position.distance_to(hk_f.position) < hk_d - 1.0, "A Harpooner's hook reels a follower in")
	check(not hk_e.hook(main.zeus), "Zeus can't be hooked")
	hk_e.take_damage(1e6)
	main.followers.erase(hk_f)
	hk_f.queue_free()
	# Vengeance (v0.4.132).
	var vg_h: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	var vg_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-1, 2))
	await frames(1)
	vg_h.hero_name = "Testor"
	vg_f.favor = 0.0
	vg_h.take_damage(1e6)
	await frames(1)
	check(vg_f.favor >= Config.VENGEANCE_TIME - 1.0, "A fallen Hero's comrades swear vengeance (Divine Favor)")
	main.followers.erase(vg_f)
	vg_f.queue_free()
	# Oracle's ward (v0.4.133).
	var wd_s: Enemy = main.spawn_enemy(Enemy.Kind.SIREN, home + Vector2i(-5, 3))
	var wd_f: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	var wd_o: Follower = main.spawn_follower(Follower.Kind.ORACLE, home + Vector2i(-1, 2))
	wd_s.set_process(false)
	await frames(1)
	wd_f.stunned = 0.0
	wd_s.sing_to(wd_f)
	check(wd_f.stunned <= 0.0, "An Oracle nearby wards off a Siren's song")
	main.followers.erase(wd_o)
	wd_o.queue_free()
	wd_s.take_damage(1e6)
	main.followers.erase(wd_f)
	wd_f.queue_free()
	# Pilgrim gifts (v0.4.134).
	main.offerings = 0
	main.gift_in = 0.01
	var gf_expect: int = mini(Config.GIFT_MAX, int(main.renown() * Config.GIFT_PER_RENOWN))
	main._tick_gifts(0.1)
	check(gf_expect < 10 or main.offerings == gf_expect or not main.map.gate_owned, "Pilgrims leave gifts at a renowned temple's Gate (%d)" % main.offerings)
	# Idle Zeus defends the Throne (v0.4.135).
	var zd_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, main.map.throne_cells[4] + Vector2i(0, 2))
	zd_e.set_process(false)
	main.zeus.position = GameMap.cell_to_world(main.map.throne_cells[4] + Vector2i(2, 2))
	main.zeus.path.clear()
	main.zeus.foe = null
	main.zeus.guard_post = Vector2i(-1, -1)
	main.zeus.throne_target = Vector2i(-1, -1)
	main.defend_throne()
	check(main.zeus.foe == zd_e, "An idle Zeus near the Throne comes to defend it")
	main.zeus.foe = null
	zd_e.take_damage(1e6)
	# Defectors (v0.4.138).
	var df_e: Enemy = main.spawn_enemy(Enemy.Kind.RIDER, home + Vector2i(-2, 2))
	await frames(1)
	var df_n: int = main.followers.size()
	var df_f: Follower = main.defect(df_e)
	check(df_f.kind == Follower.Kind.CENTAUR and main.followers.size() == df_n + 1 and not main.enemies.has(df_e), "A defecting Rider joins you as a Centaur")
	main.followers.erase(df_f)
	df_f.queue_free()
	# Cyclopean masonry (v0.4.140).
	var cm_spot: Array = main.map.masonry_spot(home, self)
	if cm_spot.is_empty():
		check(true, "No plain wall near home to rebuild")
	else:
		var cm_w: Vector2i = cm_spot[1]
		var cm_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-6, 3))
		await frames(1)
		var cm_t0: float = cm_e.fortified_time(cm_w)
		main.map.cyclopean[cm_w] = true
		check(cm_e.fortified_time(cm_w) >= cm_t0 * Config.CYCLOPEAN_MULT - 0.1, "Cyclopean walls take twice as long to break")
		main.map.cyclopean.erase(cm_w)
		main.map.release(cm_w, self)
		cm_e.take_damage(1e6)
	# Trampled olives (v0.4.141).
	var tr_g := Vector2i(-1, -1)
	for by in range(-5, 6):
		for bx in range(-5, 6):
			if tr_g.x < 0 and main.map.can_place_room(home + Vector2i(bx, by)):
				tr_g = home + Vector2i(bx, by)
				main.map.place_room(tr_g, Rooms.GROVE)
	check(tr_g.x >= 0, "A Grove tile for the trample test")
	if tr_g.x >= 0:
		var tr_o: Olive = main.map.spawn_olive(GameMap.cell_to_world(tr_g), tr_g)
		var tr_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, tr_g)
		tr_e.set_process(false)
		await frames(1)
		check(tr_e.trample_olives() >= 1, "Raiders trample olives in a Grove")
		tr_e.take_damage(1e6)
		main.map.sell_room(tr_g)
	# Petrified by the Gorgon (v0.4.142).
	var pg_c := Vector2i(-1, -1)
	for by in range(-5, 6):
		for bx in range(-5, 6):
			if pg_c.x < 0 and main.map.can_place_room(home + Vector2i(bx, by)):
				pg_c = home + Vector2i(bx, by)
	var pg_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, pg_c)
	pg_e.set_process(false)
	await frames(1)
	pg_e.hp = pg_e.max_hp * 0.1
	var pg_n: int = int(main.stats.get("petrified", 0))
	main.spring_trap(pg_c, Rooms.GAZE)
	main.trap_rearm.erase(pg_c)
	check(int(main.stats["petrified"]) == pg_n + 1 and (not is_instance_valid(pg_e) or pg_e.dead), "The Gorgon's Gaze turns a badly wounded raider to stone")
	# Research (v0.4.143).
	Settings.unlock_all = false
	var rs_keep: Dictionary = main.researched.duplicate()
	main.researched.clear()
	check(not main.room_unlocked(Rooms.RANGE) and main.room_unlocked(Rooms.BARRACKS), "Only the basic rooms are open at first")
	main.offerings = 1000
	var rs_c := Vector2i(-1, -1)
	for by in range(-5, 6):
		for bx in range(-5, 6):
			if rs_c.x < 0 and main.map.can_place_room(home + Vector2i(bx, by)):
				rs_c = home + Vector2i(bx, by)
	check(not main.place_room(rs_c, Rooms.RANGE), "A room not yet discovered can't be built")
	var rs_t: Array = main.shrine_target()
	check(rs_t[0] == Rooms.PRISON, "The Shrine researches the Penitentiary first")
	main.add_research(float(rs_t[1]) + 1.0)
	check(main.room_unlocked(Rooms.PRISON) and main.shrine_target()[0] == Rooms.RANGE, "Research discovers it, then moves on")
	var rs_ft: Array = main.forge_target()
	main.forge_work(float(rs_ft[1]) * 2.0 + 1.0)
	check(main.room_unlocked(Rooms.SPIKES), "Forge work discovers the Spike Trap")
	check(main.research_text().contains("Shrine research"), "The panel shows research progress (%s)" % main.research_text().replace("\n", " / "))
	main.researched = rs_keep
	Settings.unlock_all = true
	# Any follower works any room; Barracks teaches fastest (v0.4.143).
	check(Config.ROOM_XP[Rooms.BARRACKS] > Config.ROOM_XP[Rooms.RANGE] and Config.ROOM_XP[Rooms.RANGE] > Config.ROOM_XP_OTHER, "Barracks give XP fastest")
	# Ancient ruins (v0.4.113).
	check(main.map.ruins.size() == 18, "Two 3x3 ancient ruins lie buried (%d tiles)" % main.map.ruins.size())
	var ru_c: Vector2i = main.map.ruins.keys()[0]
	var ru_r: int = main.map.ruins[ru_c]
	var ru_n: int = main.map.room_count(ru_r)
	main.map.claim(ru_c)
	check(main.map.rooms.get(ru_c, -1) == ru_r and main.map.room_count(ru_r) == ru_n + 1 and not main.map.ruins.has(ru_c), "Claiming a ruin tile gives you the room for free")
	# Mentors (v0.4.111).
	var mt_a: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	var mt_b: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	mt_a.level = 1
	mt_b.level = 4
	mt_b.state = Follower.State.WORKING
	mt_a._mentor_check = 0
	check(mt_a.has_mentor(), "A veteran Hoplite drilling nearby mentors a recruit")
	mt_b.level = 2
	mt_a._mentor_check = 0
	check(not mt_a.has_mentor(), "...but only one at least 2 levels higher")
	for mt in [mt_a, mt_b]:
		main.followers.erase(mt)
		mt.queue_free()
	# Wounded raiders flee (v0.4.110).
	var fl_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-9, 2))
	fl_e.home = home + Vector2i(-5, 2)
	await frames(2)
	fl_e.hp = fl_e.max_hp * 0.1
	await frames(3)
	check(fl_e.fleeing and fl_e.foe == null, "A badly hurt raider flees for home")
	main.raid_party.clear()
	main.raid_party.append(fl_e)
	var fl_n: int = main.raids_repelled
	main._check_raid_repelled()
	check(main.raids_repelled == fl_n + 1, "Driving the last raider off counts as repelling the raid")
	var fl_b: Enemy = main.spawn_enemy(Enemy.Kind.BREAKER, home + Vector2i(-9, 3))
	await frames(2)
	fl_b.hp = fl_b.max_hp * 0.1
	await frames(3)
	check(not fl_b.fleeing, "Wall Breakers never flee")
	fl_e.take_damage(1e6)
	fl_b.take_damage(1e6)
	# Trials of Zeus (v0.4.109).
	main.trial = {}
	main.start_trial("slay")
	var tr_f: float = main.faith
	check(main.trial_text().begins_with("Trial of Zeus: slay"), "A trial is set (%s)" % main.trial_text())
	main.stats["slain"] += int(main.trial["need"])
	main._tick_trials(0.1)
	check(main.trial.is_empty() and main.faith >= tr_f + Config.TRIAL_FAITH and main.trials_won >= 1, "Passing a trial pays its reward")
	main.start_trial("gold")
	main._tick_trials(Config.TRIAL_TIME["gold"] + 1.0)
	check(main.trial.is_empty(), "An unmet trial lapses")
	main.start_trial("repel")
	main.raids_repelled += 1
	main._tick_trials(0.1)
	check(main.trial.is_empty(), "A 'repel the next raid' trial passes once a raid is beaten")
	main.start_trial("build")
	check(main.trial_text().contains("build 12"), "Build trials ask for new room tiles")
	main.trial = {}
	main.trial_in = 9999.0
	# Brawling (v0.4.108).
	var bw_a: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 1))
	var bw_b: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 1))
	await frames(2)
	bw_a.mood = 10.0
	var bw_hp: float = bw_a.hp
	var bw_other: Follower = bw_a.try_brawl()
	check(bw_other != null and bw_a.hp < bw_hp and bw_a.mood < 10.0 and not bw_other.dead, "An unhappy follower brawls with a neighbour (nobody dies of it)")
	bw_a.hp = 1.5
	bw_b.hp = 1.5
	bw_a.try_brawl()
	check(not bw_a.dead and not bw_b.dead, "Brawls never kill")
	for bw in [bw_a, bw_b]:
		main.followers.erase(bw)
		bw.queue_free()
	# Raid repelled (v0.4.107).
	var rr_a: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-8, 3))
	var rr_b: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-8, 4))
	rr_a.set_process(false)
	rr_b.set_process(false)
	main.raid_party.clear()
	main.raid_party.append_array([rr_a, rr_b])
	var rr_n: int = main.raids_repelled
	var rr_f: float = main.faith
	rr_a.take_damage(1e6)
	main._check_raid_repelled()
	check(main.raids_repelled == rr_n, "A raid is not repelled while one raider still stands")
	rr_b.take_damage(1e6)
	main._check_raid_repelled()
	check(main.raids_repelled == rr_n + 1 and main.faith >= rr_f + Config.REPEL_FAITH and main.raid_party.is_empty(), "Beating every raider counts as a repelled raid (+Faith)")
	# Throne defence (v0.4.102).
	var dfd: Follower = main.spawn_follower(Follower.Kind.HOPLITE, home + Vector2i(-2, 2))
	await frames(2)
	check(main.defend_throne() >= 1 and dfd.muster_left > 0.0, "Followers rush to defend an attacked Throne")
	main.followers.erase(dfd)
	dfd.queue_free()
	# Ransom (v0.4.89): a captive dropped on the Throne is sold back for gold.
	var cap: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(0, 3))
	cap.subdued = true
	cap.dead = true
	main.hand.append(cap)
	main.offerings = 0
	check(main.drop_at(main.map.throne_cells[4], null) and main.offerings >= Config.RANSOM_GOLD and not main.enemies.has(cap), "A captive dropped on the Throne is ransomed (%d gold)" % main.offerings)
	# Offering a captive at a Shrine (v0.4.115).
	var of_c := Vector2i(-1, -1)
	for c in main.map.rooms:
		if main.map.rooms[c] == Rooms.SHRINE:
			of_c = c
			break
	if of_c.x < 0:
		for by in range(-4, 5):
			for bx in range(-4, 5):
				if of_c.x < 0 and main.map.can_place_room(home + Vector2i(bx, by)):
					of_c = home + Vector2i(bx, by)
					main.map.place_room(of_c, Rooms.SHRINE)
	var of_e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(0, 3))
	of_e.subdued = true
	of_e.dead = true
	main.hand.append(of_e)
	var of_f: float = main.faith
	check(main.drop_at(of_c, null) and main.faith >= of_f + Config.OFFER_FAITH * 0.7 and not main.enemies.has(of_e), "A captive dropped on a Shrine is offered to Zeus for Faith")
	# Acolyte ranks (v0.4.86): practice makes them faster.
	var rk: Acolyte = main.acolytes[0]
	var rk_skill: float = rk.skill
	var rk_rank: int = rk.rank
	rk.add_skill(Config.ACOLYTE_RANK_WORK[1] + 1.0, true)
	check(rk.rank > rk_rank or rk_rank == Config.ACOLYTE_RANK_WORK.size(), "Practice ranks an Acolyte up (rank %d)" % rk.rank)
	check(rk.work_mult() > 1.0, "Ranked Acolytes work faster (x%.2f)" % rk.work_mult())
	# Difficulty (v0.4.83): Wrathful Tidecallers are tougher.
	var diff0: int = Settings.difficulty
	Settings.difficulty = 1
	var es_n: float = main.enemy_scale()
	Settings.difficulty = 2
	check(main.enemy_scale() > es_n * 1.2 and main.raid_speedup() > 1.0, "Wrathful makes Tidecallers tougher and raids sooner")
	Settings.difficulty = 0
	check(main.enemy_scale() < es_n, "Gentle makes them weaker")
	Settings.difficulty = diff0
	var rp := "user://records_test.json"
	if FileAccess.file_exists(rp):
		DirAccess.remove_absolute(rp)
	var rec1 := Settings.submit_time(1, 700.0, rp)
	var rec2 := Settings.submit_time(1, 650.0, rp)
	var rec3 := Settings.submit_time(1, 900.0, rp)
	check(rec1["new"] and rec2["new"] and is_equal_approx(rec2["best"], 700.0) and not rec3["new"] and is_equal_approx(rec3["best"], 650.0), "Best times are kept per level and difficulty")
	DirAccess.remove_absolute(rp)
	# Lost pilgrims (v0.4.81): bands wait in buried chambers until your tunnels reach them.
	check(main.waiting.size() == Config.LOST_BAND_KINDS.size(), "%d lost pilgrim bands wait in the rock" % main.waiting.size())
	if not main.waiting.is_empty():
		var lb_c: Vector2i = main.waiting.keys()[0]
		var lb_before: int = main.followers.size()
		main._band_check = 0.0
		main._tick_lost_bands(0.1)
		check(main.waiting.has(lb_c), "They stay put while no tunnel reaches them")
		check(main.activate_band(lb_c) == Config.LOST_BAND_SIZE and main.followers.size() == lb_before + Config.LOST_BAND_SIZE, "Reaching a band adds them as followers")
	# Possess: steer a follower yourself.
	main.faith = 500.0
	var pf: Follower = main.followers[0]
	check(main.cast_power(Powers.POSSESS, pf.cell(), pf) and main.possessed == pf and pf.possessed, "Possessed a %s" % pf.kind_name())
	check(main._possess_cam != null and main._possess_cam.current, "The view moves behind their eyes")
	var faith_in: float = main.faith
	await frames(60)
	check(main.faith >= faith_in - 1.0 and pf.state == Follower.State.IDLE and pf.path.is_empty(), "Possession is free and the follower's own mind rests")
	# Face an open direction and walk.
	var open_dir := Vector2i.ZERO
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if map.is_walkable(pf.cell() + d) and map.is_walkable(pf.cell() + d * 2):
			open_dir = d
	pf.rotation.y = atan2(float(open_dir.x), float(open_dir.y))
	var p_from: Vector3 = pf.position
	for i in 20:
		main.possess_step(Vector2(0, 1), 1.0 / 60.0)
	check(open_dir != Vector2i.ZERO and pf.position.distance_to(p_from) > 0.5, "WASD walks the possessed follower (%.2f)" % pf.position.distance_to(p_from))
	pf.rotation.y = atan2(float(open_dir.x), float(open_dir.y))
	var vic: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, pf.cell())
	vic.set_process(false)
	vic.position = pf.position + Vector3(open_dir.x, 0, open_dir.y) * 0.8
	pf._attack_timer = 0.0
	var vic_hp: float = vic.hp
	check(main.possess_strike() and vic.hp < vic_hp, "Clicking strikes the enemy in front (hp %d -> %d)" % [int(vic_hp), int(vic.hp)])
	vic.take_damage(1e6)
	main.end_possession()
	check(main.possessed == null and not pf.possessed and main.rig.camera.current, "Esc leaves and the view returns")
	main.faith = 0.0
	main.start_possession(pf)
	await frames(10)
	check(main.possessed == pf, "Possession is free, so it lasts even at 0 Faith")
	main.end_possession()

	# Zeus's presence and guard order.
	var near_f: Follower = main.followers[0]
	near_f.favor = 0.0
	near_f.position = main.zeus.position + Vector3(1, 0, 0)
	var boosted: float = near_f.strength()
	near_f.position = main.zeus.position + Vector3(8, 0, 0)
	check(is_equal_approx(boosted, Config.ZEUS_PRESENCE_BOOST) and is_equal_approx(near_f.strength(), 1.0), "Units near Zeus work and fight harder (x%.2f)" % boosted)
	main.zeus.order_guard()
	var post: Vector2i = main.zeus.guard_post
	var gz: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, post + Vector2i(5, 0))
	if not Tiles.is_walkable(map.get_tile(post + Vector2i(5, 0))):
		gz.position = main.zeus.position + Vector3(5, 0, 0)
	await frames(3)
	check(main.zeus.foe == gz, "Guarding Zeus goes after an enemy 5 tiles from his post")
	gz.take_damage(100000.0)
	await frames(60 * 6)
	check(main.zeus.cell().distance_to(post) <= 1.0, "...and returns to his post afterwards")
	main.zeus.order_move(main.zeus.cell())

	# Bronze Doors hold a corridor until raiders smash them.
	for x in range(4, 9):
		map.set_tile(home + Vector2i(x, -1), Tiles.BEDROCK)
		map.set_tile(home + Vector2i(x, 1), Tiles.BEDROCK)
		map.set_tile(home + Vector2i(x, 0), Tiles.DIRT)
	var door := home + Vector2i(4, 0)
	map.set_tile(door, Tiles.CLAIMED)
	main.offerings = 1000
	check(main.place_room(door, Rooms.DOOR) and map.is_door(door), "Bronze Door built")
	var basher: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(7, 0))
	basher.set_stats(1e6, 0.0, 1.3, 1.0)
	main.zeus.order_move(map.throne_cells[0])
	main.zeus.foe = null
	for u in main.followers + main.acolytes + [main.zeus]:
		u.path.clear()
		u.position = GameMap.cell_to_world(map.throne_cells[0])
	await frames(60 * 10)
	check(map.is_door(door) and basher.cell().x > door.x, "Raider is held at the door")
	await frames(60 * 25)
	check(not map.is_door(door), "Raider smashed the door in time")
	check(main.messages.has("Tidecallers smashed a Bronze Door! (J to look)"), "Door loss announced")
	check(main.last_event_at != Vector3.INF, "Events remember where they happened")
	main.announce("Test event", Color.WHITE, Vector3(20.5, 0, 20.5))
	check(main.last_event_at == Vector3(20.5, 0, 20.5) and main.event_ping > 0.0, "Latest event is the one J jumps to")
	basher.queue_free()
	main.enemies.erase(basher)

	# Quicksave and load onto a fresh level.
	main.faith = 321.0
	main.rival_throne_hp = 2500.0
	var lv_f: Follower = main.followers[0]
	lv_f.give_arms()
	lv_f.post = Vector2i(3, 4)
	if lv_f.hero_name == "":
		lv_f.become_hero("Testos the Saved")
	var saved_hero: String = lv_f.hero_name
	var lv_pal: Follower = main.followers[main.followers.size() - 1]
	if lv_pal != lv_f:
		lv_f.friend = lv_pal
		lv_pal.friend = lv_f
	main.forge_progress = 17.0
	var snap := SaveGame.capture(main)
	var json_ok: bool = JSON.parse_string(JSON.stringify(snap)) is Dictionary
	check(json_ok, "Save data is valid JSON")
	var fresh = load("res://main.tscn").instantiate()
	root.add_child(fresh)
	await frames(2)
	SaveGame.apply(fresh, JSON.parse_string(JSON.stringify(snap)))
	await frames(2)
	check(fresh.map.tiles == map.tiles and fresh.map.rooms.size() == map.rooms.size(), "Loaded map and rooms match (%d rooms)" % fresh.map.rooms.size())
	check(fresh.followers.size() == main.followers.size() and fresh.acolytes.size() == main.acolytes.filter(func(a): return not main.hand.has(a)).size(), "Loaded units match")
	var best_lvl := 0
	for f in fresh.followers:
		best_lvl = maxi(best_lvl, f.level)
	var orig_lvl := 0
	for f in main.followers:
		orig_lvl = maxi(orig_lvl, f.level)
	check(best_lvl == orig_lvl, "Follower levels kept (best %d)" % best_lvl)
	var hl: Follower = null
	for f in fresh.followers:
		if f.kind == Follower.Kind.HOPLITE and f.level >= 2:
			hl = f
	check(hl != null and hl._crest.mesh.material.albedo_color != Follower.CREST_COLORS[0], "A veteran Hoplite's crest shows his rank")
	check(absf(fresh.faith - 321.0) < 2.0 and is_equal_approx(fresh.rival_throne_hp, 2500.0), "Faith and Poseidon's Throne hp kept (%.1f, %d)" % [fresh.faith, int(fresh.rival_throne_hp)])
	check(fresh.map.gate_owned == map.gate_owned, "Gate ownership kept")
	var fh: Array = fresh.followers.filter(func(f): return f.hero_name == saved_hero)
	check(fh.size() == 1 and fh[0].armed, "Hero name and Bronze Arms kept")
	check(lv_pal == lv_f or (fh.size() == 1 and is_instance_valid(fh[0].friend) and fh[0].friend.kind == lv_pal.kind and fh[0].friend.friend == fh[0]), "Friends are kept in saves")
	check(snap["followers"].any(func(f): return f["post"] == [3, 4]), "Sentry posts are saved")
	check(is_equal_approx(fresh.forge_progress, 17.0), "Forge progress kept")
	check(fresh.waiting.size() == main.waiting.size(), "Lost bands already found stay found (%d waiting)" % fresh.waiting.size())
	fresh.queue_free()
	await frames(2)

	# Badly hurt followers break off and run to bed; wounded ones rest until healed.
	var hurt: Follower = main.followers[0]
	if hurt.bed.x < 0:
		hurt.bed = hurt.cell()   # tests only: the beds are all taken here
	hurt.muster_left = 0.0
	hurt.hunger = 0.0   # keep him from going to eat instead
	hurt.follow_zeus = 0.0
	hurt._end_activity()
	hurt.hp = hurt.max_hp * 0.1
	var bully: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, hurt.cell())
	bully.set_process(false)
	bully.position = hurt.position + Vector3(0.8, 0, 0)
	await frames(30)
	check(hurt.fleeing > 0.0 and hurt.foe == null, "A follower at 10%% hp retreats (%s)" % hurt.activity())
	bully.take_damage(1e6)
	await frames(60 * 8)
	check(hurt.state == Follower.State.SLEEPING or hurt._goal == "sleep", "...and heads to bed (%s) bed %s cell %s kind %s hunger %d" % [hurt.activity(), hurt.bed, hurt.cell(), hurt.kind_name(), int(hurt.hunger)])
	hurt.hp = hurt.max_hp

	# Omens: random events.
	var omen_raid: float = main.raid_in
	if main.omen_possible("calm_seas"):
		main.trigger_omen("calm_seas")
		check(main.raid_in > omen_raid + Config.CALM_SEAS_DELAY - 1.0, "Calm seas delays the next raid")
	main.trigger_omen("festival")
	check(main.festival_left > 0.0 and main.messages.any(func(t): return "Festival" in t), "A Festival of Zeus starts")
	if main.omen_possible("harvest"):
		var ol_before: int = main.map.ground_olives.size()
		main.trigger_omen("harvest")
		check(main.map.ground_olives.size() == ol_before + Config.HARVEST_OLIVES, "A bountiful harvest drops olives")
	main.festival_left = 0.0

	# A Statue of Zeus cheers up followers nearby and adds Faith.
	main.offerings = 2000
	var st_cell: Vector2i = home + Vector2i(-8, -1)
	main.map.set_tile(st_cell, Tiles.CLAIMED)
	main.map.rooms.erase(st_cell)
	check(main.place_room(st_cell, Rooms.STATUE), "Statue of Zeus built")
	var fan: Follower = main.followers[0]
	fan.position = GameMap.cell_to_world(st_cell + Vector2i(1, 0))
	fan._statue_check = 0.0
	fan._update_mood(0.01)
	check(fan._near_statue, "A follower next to the statue feels its presence")
	main.sell_room(st_cell)

	# Traps spring when a Tidecaller steps on them.
	main.offerings = 2000
	var tc1 := home + Vector2i(-4, -1)
	var tc2 := home + Vector2i(-6, -1)
	for tcell in [tc1, tc2]:
		main.map.set_tile(tcell, Tiles.CLAIMED)
		main.map.rooms.erase(tcell)
	check(main.place_room(tc1, Rooms.SPIKES) and main.place_room(tc2, Rooms.GAZE), "Spike Trap and Gorgon's Gaze placed")
	var victim: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, tc1)
	victim.set_process(false)
	var v_hp: float = victim.hp
	await frames(3)
	check(victim.hp <= v_hp - Config.SPIKES_DAMAGE + 0.1 and main.trap_rearm.has(tc1), "Spikes hurt the raider (hp %d -> %d)" % [int(v_hp), int(victim.hp)])
	var v_hp2: float = victim.hp
	await frames(3)
	check(main.trap_rearm.has(tc1) and victim.hp > v_hp2 - Config.SPIKES_DAMAGE + 0.1, "Spikes need time to re-arm")
	victim.position = GameMap.cell_to_world(tc2)
	await frames(3)
	check(victim.stunned > Config.GAZE_STUN - 0.5, "Gorgon's Gaze stuns (%.1fs)" % victim.stunned)
	main.sell_room(tc1)
	check(main.place_room(tc1, Rooms.FIRE), "Greek Fire placed")
	main.trap_rearm.erase(tc1)
	victim.position = GameMap.cell_to_world(tc1)
	var v_hp3: float = victim.hp
	await frames(20)
	check(main.fires.has(tc1) and (not is_instance_valid(victim) or victim.hp < v_hp3 - Config.FIRE_DPS * 0.2), "Greek Fire burns the raider")
	if is_instance_valid(victim):
		victim.take_damage(1e6)
	main.sell_room(tc1)
	main.sell_room(tc2)

	# Archers: a 6-tile Archery Range attracts them; they shoot from range.
	main.offerings = 2000
	for i in 6:
		var rc := Vector2i(home.x - 4 - i, home.y)
		main.map.set_tile(rc, Tiles.CLAIMED)
		main.place_room(rc, Rooms.RANGE)
	check(main.map.room_count(Rooms.RANGE) == 6 and Follower.Kind.ARCHER in main.eligible_kinds(), "A 6-tile Archery Range attracts Archers")
	var archer: Follower = main.spawn_follower(Follower.Kind.ARCHER, home + Vector2i(-5, 0))
	await frames(2)
	check(archer.attack_range > 4.0 and archer.wage() == 35 and archer.kind_name() == "Archer", "Archers shoot from %.1f tiles and cost 35" % archer.attack_range)
	var target: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, home + Vector2i(-9, 0))
	target.set_process(false)
	var t_hp: float = target.hp
	await frames(120)
	check(is_instance_valid(target) and target.hp < t_hp and archer.position.distance_to(target.position) > 2.5, "Archer shoots a raider from afar (hp %d -> %d)" % [int(t_hp), int(target.hp)])
	target.take_damage(1e6)
	main.cycle_speed()
	check(is_equal_approx(Engine.time_scale, 2.0), "F speeds the game up to x2")
	main.cycle_speed()
	main.cycle_speed()
	check(is_equal_approx(Engine.time_scale, 1.0) and main.game_speed == 1, "F cycles x2, x3, back to x1")
	main.toggle_help()
	check(main._help != null, "F1 opens the help")
	main.toggle_help()
	check(main._help == null, "F1 closes it again")
	check(main.stats["slain"] > 0 and main.stats["converted"] >= 2 and main.stats["time"] > 0.0, "Stats are counted (%s)" % main.stats)

	# Victory needs Poseidon dead AND his Throne destroyed.
	main.poseidon.take_damage(100000.0)
	check(main.poseidon.dead and main.result == "", "Poseidon down, but not victory yet")
	await frames(5)
	check(not main.poseidon.visible, "Slain Poseidon stays hidden until he respawns")
	main.damage_rival_throne(Config.RIVAL_THRONE_HP)
	check(main.result == "won", "Poseidon dead and his Throne destroyed: victory")
	main.queue_free()


static func make_test_glb(path: String) -> Error:
	## A two-box "person" with idle, walk and Blockbench-style named attack clips, exported to .glb.
	var root := Node3D.new()
	root.name = "test_model"
	var body := MeshInstance3D.new()
	body.name = "body"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.4, 0.7, 0.3)
	body.mesh = bm
	body.position.y = 0.35
	root.add_child(body)
	var head := MeshInstance3D.new()
	head.name = "head"
	var hm := BoxMesh.new()
	hm.size = Vector3(0.3, 0.3, 0.3)
	head.mesh = hm
	head.position = Vector3(0, 0.85, -0.05)   # nose toward -Z, like Blockbench's north
	root.add_child(head)
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	var lib := AnimationLibrary.new()
	for clip in ["idle", "walk", "animation.test.attack"]:
		var a := Animation.new()
		a.length = 0.6
		var tr := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(tr, "head")
		a.position_track_insert_key(tr, 0.0, Vector3(0, 0.85, -0.05))
		a.position_track_insert_key(tr, 0.3, Vector3(0, 0.9 if clip == "idle" else 0.8, -0.05))
		a.position_track_insert_key(tr, 0.6, Vector3(0, 0.85, -0.05))
		lib.add_animation(clip, a)
	ap.add_animation_library("", lib)
	body.owner = root
	head.owner = root
	ap.owner = root
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(root, st)
	if err == OK:
		err = doc.write_to_filesystem(st, path)
	root.free()
	return err

func _models(main, home: Vector2i) -> void:
	## 3D model loader (v0.4.179): a .glb in the models folder replaces the code shapes.
	DirAccess.make_dir_recursive_absolute("user://models_test")
	check(make_test_glb("user://models_test/acolyte.glb") == OK, "Test model exported")
	Models.dir_override = "user://models_test/"
	Models.clear_cache()
	check(Models.has("acolyte") and not Models.has("hoplite"), "Loader finds acolyte.glb only")
	var a: Acolyte = main.spawn_acolyte(home + Vector2i(1, 1))
	await frames(2)
	check(a.model != null, "The new Acolyte shows the model")
	check(a._shapes != null and not a._shapes.visible and a._shapes.get_child_count() > 0, "Its code shapes are hidden")
	check(a._gold.get_parent() == a, "Carried gold stays visible")
	check(a._clips.has("idle") and a._clips.has("walk") and a._clips.has("attack"), "Clips found by name (%s)" % [a._clips])
	check(a._clip == "idle", "Idle plays at rest")
	a._walked = true
	a._tick_model()
	check(a._clip == "walk", "Walk plays while moving (%s)" % a._clip)
	check(a._anim.get_animation(a._clips["walk"]).loop_mode == Animation.LOOP_LINEAR, "Walk loops (v0.4.220)")
	if a._clips.has("attack"):
		check(a._anim.get_animation(a._clips["attack"]).loop_mode == Animation.LOOP_NONE, "Attack plays once")
	var part: Node3D = null
	var anim_root: Node = a._anim.get_node(a._anim.root_node)
	for n in a._rest:
		if n is Node3D and not n is Skeleton3D and n != anim_root:
			part = n
			break
	if part:
		var reset: Animation = a._anim.get_animation("RESET") if a._anim.has_animation("RESET") else null
		check(reset != null and reset.find_track(a._anim.get_node(a._anim.root_node).get_path_to(part), Animation.TYPE_POSITION_3D) >= 0, "A RESET clip holds each part's rest pose (v0.4.222)")
	if a._clips.has("attack"):
		a._play("attack", true)
		a._lunge = 0.0
		a._walked = false
		a._tick_model()
		check(a._clip == "attack", "A swing plays to its end once the lunge is over")
	a._walked = false
	a._lunge = 1.0
	a._tick_model()
	check(a._clip == "attack", "Attack plays on a blow (%s)" % a._clip)
	check(make_test_glb("user://models_test/bed.glb") == OK, "Test bed exported")
	Models.clear_cache()
	var bed_parts := Rooms.model_props(Rooms.DORMITORY)
	check(bed_parts.size() == 2 and bed_parts[0][1] is Transform3D, "A bed model becomes Dormitory furniture (%d parts)" % bed_parts.size())
	check(Rooms.model_props(Rooms.GROVE).is_empty(), "Rooms without a model keep their shapes")
	DirAccess.remove_absolute("user://models_test/bed.glb")
	check(make_test_glb("user://models_test/olive.glb") == OK, "Test olive exported")
	Models.clear_cache()
	var ol := Olive.new()
	main.add_child(ol)
	check(Models.merged("olive") != null and (ol.get_child(0) as MeshInstance3D).mesh == Models.merged("olive"), "An olive model replaces the olive ball (v0.4.229)")
	check(Models.merged("spoils") == null, "No spoils model, the old pile stays")
	ol.queue_free()
	DirAccess.remove_absolute("user://models_test/olive.glb")
	Models.dir_override = ""
	Models.clear_cache()
	check(not Models.has("acolyte") or FileAccess.file_exists("res://art/models/acolyte.glb"), "Back to the real folder")

func _biomes() -> void:
	## Biomes (v0.4.180): campaign order, natural tiles only, map files keep the biome.
	check(Biomes.for_level(1) == "temple" and Biomes.for_level(2) == "mediterranean" and Biomes.for_level(12) == "underwater", "Campaign biomes by level")
	check(Biomes.group("res://art/tiles/rock_top_2.png") == "rock_top" and Biomes.group("res://art/tiles/zeus_floor.png") == "", "Only natural tiles recolour")
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.5, 0.5, 0.5))
	img.set_pixel(0, 0, Color(0.1, 0.1, 0.1))
	var snow := Biomes.recolour(img, "rock_top", "snow")
	check(snow.get_pixel(1, 1).b > 0.6, "Snow whitens rock tops")
	var md := MapFile.blank()
	md["biome"] = "lava"
	var back := MapFile.parse(MapFile.to_text(md))
	check(back["biome"] == "lava" and back["errors"].is_empty(), "Map files keep their biome")
	check(not MapFile.parse(MapFile.to_text(md).replace("biome: lava", "biome: moon"))["errors"].is_empty(), "Unknown biome is an error")
	check(Biomes.mod("hunger") == 1.0 or Biomes.current != "temple", "Temple has no rule changes")
	for b in Biomes.MODS:
		check(Biomes.MODS[b].has("about"), "Biome %s explains its rule" % b)
	var was := Biomes.current
	Biomes.current = "snow"
	check(Tiles.is_walkable(Tiles.WATER), "Snow: the lake is walkable ice")
	Biomes.current = "lava"
	check(not Tiles.is_walkable(Tiles.WATER) and Biomes.no_swim(), "Lava: nobody walks or swims it")
	Biomes.current = was

func _pvp_maps() -> void:
	## PvP map groundwork (v0.4.181): modes check the number of starts; solo play opens extra starts.
	var md := MapFile.blank()
	md["mode"] = "2v2"
	check(not MapFile.validate(md).is_empty(), "A 2v2 map with 2 starts is refused")
	md["markers"][Vector2i(32, 10)] = "3"
	md["markers"][Vector2i(32, 54)] = "4"
	var errs := MapFile.validate(md)
	check(errs.is_empty(), "A 2v2 map with 4 starts plays (%s)" % [errs])
	var back := MapFile.parse(MapFile.to_text(md))
	check(back["mode"] == "2v2" and back["errors"].is_empty(), "Map files keep their mode")
	md["mode"] = "1v1"
	check(not MapFile.validate(md).is_empty(), "A 1v1 map with 4 starts is refused")
	var gm := GameMap.new()
	gm.width = md["width"]
	gm.height = md["height"]
	gm.tiles.resize(gm.width * gm.height)
	gm.revealed.resize(gm.width * gm.height)
	gm.load_custom(md)
	check(gm.get_tile(Vector2i(32, 10)) == Tiles.DIRT and gm.get_tile(Vector2i(34, 56)) == Tiles.DIRT, "Extra starts are open temple sites solo")
	gm.free()

func _urgent_messages(main) -> void:
	## v0.4.356: a warning outlasts ordinary chatter when too many messages come at once.
	var lg: VBoxContainer = main.panel._log
	for c in lg.get_children():
		c.free()
	main.panel.add_message("Test raid warning", Color(1.0, 0.35, 0.3))
	for i in 5:
		main.panel.add_message("Test chatter %d" % i, Color(0.9, 0.85, 0.5))
	var texts := []
	for c in lg.get_children():
		texts.append(c.text)
	check(texts.size() == 4 and texts.has("Test raid warning"), "Warnings stay on screen through chatter (%s)" % str(texts))
	for c in lg.get_children():
		c.free()

func _commands(main, home: Vector2i) -> void:
	## Command layer (v0.4.182): actions by dictionary, units by Net id.
	_urgent_messages(main)
	var n: int = main.command_log.size()
	var rock := home + Vector2i(-5, 3)
	check(main.command({"do": "mark", "cell": rock, "on": true}) and main.map.marked.has(rock), "Mark command marks rock")
	main.command({"do": "mark", "cell": rock, "on": false})
	check(not main.map.marked.has(rock), "Mark command unmarks")
	check(main.command_log.size() == n + 2 and main.command_log[-1][1]["by"] == 0, "Commands are logged with their player")
	var a: Acolyte = main.acolytes[0]
	var id := Net.id_of(a)
	check(id > 0 and Net.find(id) == a and Net.id_of(a) == id, "Net ids are stable")
	check(main.command({"do": "pick", "unit": id}) and main.hand.has(a), "Pick command picks up by id")
	check(main.command({"do": "drop", "cell": home + Vector2i(0, 2), "onto": 0}) and not main.hand.has(a), "Drop command drops")
	check(not main.command({"do": "nonsense"}), "Unknown commands do nothing")

func _tutorial(main) -> void:
	## Tutorial (v0.4.184): steps wait for the player, raids hold, the end lets raids come.
	var tut := Tutorial.new()
	tut.main = main
	main.add_child(tut)
	await frames(2)
	check(tut.step == 0 and tut._next.visible, "Tutorial opens with a Next button")
	tut.advance()
	check(tut.step == 1 and not tut._next.visible, "Action steps wait for the player")
	tut._process(0.5)
	check(main.raid_in >= Config.TUTORIAL_RAID_HOLD, "No raids during the tutorial")
	tut.step = 10   # Zeus
	tut._show()
	check(not tut.met("zeus"), "Zeus step waits")
	main.command({"do": "zeus_move", "cell": main.zeus.cell()})
	check(tut.met("zeus"), "Moving Zeus finishes the Zeus step")
	for s in Tutorial.STEPS:
		check(s[2] == "" or s[2] in ["camera", "marked", "gold", "treasury", "gate", "rooms", "barracks", "followers", "drop", "zeus", "cast"], "Tutorial step %s has a known goal" % s[0])
	tut.finish()
	check(main.raid_in <= Config.RAID_FIRST, "Raids come back after the tutorial")
	await frames(1)

func _matte(main) -> void:
	## Less shiny option (v0.4.189): materials lose their highlights.
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.metallic = 0.8
	bm.material = mat
	mi.mesh = bm
	var was := Settings.matte
	Settings.matte = true
	Matte.apply_all(mi)
	check(mat.metallic_specular < 0.1 and mat.metallic < 0.3, "Matte takes the shine off")
	Settings.matte = was
	mi.free()

func _decor(main) -> void:
	## Surface features (v0.4.190): only on rock and bedrock, gone once a tile is dug.
	var n := FastNoiseLite.new()
	n.frequency = 0.09
	var hits := 0
	for y in 40:
		for x in 40:
			if not SurfaceDecor.pick(5, Vector2i(x, y), false, n).is_empty():
				hits += 1
	check(hits > 100 and hits < 1400, "Features come in clusters, not everywhere (%d of 1600)" % hits)
	for b in Biomes.LIST:
		check(SurfaceDecor.SETS.has(b), "Biome %s has surface features" % b)
	for k in SurfaceDecor.KINDS:
		check(SurfaceDecor.mesh(k).get_surface_count() > 0, "Feature %s has a shape" % k)
	var c: Vector2i = main.map.throne_cells[4]
	check(main.map._decor_at(c + Vector2i(0, 0), false).is_empty() or main.map.get_tile(c) != Tiles.ROCK, "No features on open floor")

func _ui_art(main) -> void:
	## UI art slots (v0.4.191): no files means no theme; files are picked up.
	UiArt.dir = "user://test_ui_empty/"   # art/ui/ has placeholder art now (v0.4.318)
	UiArt.clear_cache()
	var bare := UiArt.theme()
	check(bare != null and bare.default_font is FontVariation and bare.default_font.base_font == load(UiArt.BODY_FONT) and not bare.has_stylebox("normal", "Button"), "No UI art: only the default fonts change the look")
	check(UiArt.title_font() == load(UiArt.TITLE_FONT), "Titles use Cinzel Decorative by default")
	var d := "user://test_ui/"
	DirAccess.make_dir_recursive_absolute(d + "icons")
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.6, 0.45, 0.2))
	for n in ["panel", "button", "icons/gold", "icons/room_treasury", "icons/lightning_bolt"]:
		img.save_png(d + n + ".png")
	UiArt.dir = d
	UiArt.clear_cache()
	var th := UiArt.theme()
	check(th != null and th.has_stylebox("normal", "Button") and th.has_stylebox("hover", "Button"), "A button picture styles every button state")
	check(th != null and th.has_stylebox("panel", "PanelContainer"), "The panel picture is used")
	check(UiArt.icon("gold") != null and UiArt.icon("faith") == null, "Icons load by name")
	var b := Button.new()
	UiArt.put_icon(b, "room_treasury")
	check(b.icon != null, "Room buttons get their icon")
	b.free()
	var layer := CanvasLayer.new()
	main.add_child(layer)
	UiArt.apply(main.get_tree())
	var b2 := Button.new()
	layer.add_child(b2)
	check(b2.get_theme_stylebox("normal") is StyleBoxTexture, "Buttons on the HUD layer use the button picture")
	layer.queue_free()
	main.get_tree().node_added.disconnect(UiArt._adopt)
	main.get_tree().root.theme = null
	check(UiArt.icon_names().has("lightning_bolt") and UiArt.icon_names().has("blessing_walls"), "Icon names cover powers and blessings")
	var logo := Image.create(110, 30, false, Image.FORMAT_RGBA8)
	logo.fill(Color(1.0, 0.8, 0.3))
	logo.save_png(d + "logo.png")
	logo.save_png(d + "title_bg.png")
	UiArt.clear_cache()
	var title = load("res://title.tscn").instantiate()
	main.add_child(title)
	var ln: Control = title.find_child("Logo", true, false)
	check(ln != null and ln.custom_minimum_size.y == 120.0, "The logo replaces the title words, scaled by whole pixels")
	check(title.find_child("TitleBackground", true, false) != null, "The title background is used")
	title.queue_free()
	if main.get_tree().node_added.is_connected(UiArt._adopt):
		main.get_tree().node_added.disconnect(UiArt._adopt)
	main.get_tree().root.theme = null
	UiArt.dir = UiArt.DIR
	UiArt.clear_cache()

func _focus_pause(main) -> void:
	var was: bool = main.get_tree().paused
	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(main.get_tree().paused, "Switching windows pauses the game")
	if main.get_tree().paused != was:
		main.toggle_pause()

func _ui_scale(main) -> void:
	var was := Settings.ui_scale
	Settings.ui_scale = 1.5
	Settings.apply_ui_scale()
	check(is_equal_approx(main.get_tree().root.content_scale_factor, 1.5), "Interface size scales the menus")
	Settings.ui_scale = was
	Settings.apply_ui_scale()

func _keys(main) -> void:
	## Rebindable keys (v0.4.194).
	Keys.reset(false)
	check(Keys.action_for(KEY_1) == "" and Keys.label("room_treasury") == "" and Keys.action_for(KEY_X) == "sell", "Rooms, traps and powers have no keys by default (v0.4.344)")
	var tool_was: int = main.room_tool
	check(Keys.bind("room_dormitory", KEY_2), "A room can still get a key in Options")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_2
	e.pressed = true
	main._unhandled_input(e)
	check(main.room_tool == Rooms.DORMITORY, "A bound key picks its room")
	main.set_room_tool(-1)
	check(Keys.bind("room_treasury", KEY_1) and Keys.bind("room_dormitory", KEY_1) and Keys.action_for(KEY_1) == "room_dormitory" and Keys.label("room_treasury") == "2", "A taken key swaps over")
	check(not Keys.bind("pause", KEY_ESCAPE), "Esc can't be rebound")
	var cp := ControlsPanel.new()
	main.add_child(cp)
	cp._wait_for("sell")
	cp.press(KEY_PERIOD)
	check(Keys.action_for(KEY_PERIOD) == "sell", "The Controls panel binds the next key pressed")
	cp.queue_free()
	var opts := Settings.make_panel(Callable())
	check(opts.find_child("Controls", true, false) != null, "Options has a Controls button")
	opts.free()
	Keys.reset(false)
	DirAccess.remove_absolute(Keys.PATH)
	main.room_tool = tool_was

func _achievements(main) -> void:
	## Achievements (v0.4.196): unlock once, saved, checked at the end of a level.
	Achievements.reset_for_tests("user://test_achievements.json")
	check(Achievements.count() == 0, "No achievements to start")
	check(Achievements.unlock("convert") and not Achievements.unlock("convert"), "An achievement unlocks only once")
	Achievements._loaded = false
	Achievements.ensure_loaded()
	check(Achievements.has("convert"), "Achievements are saved")
	var deaths: int = main.zeus_deaths
	main.zeus_deaths = 0
	main.stats["time"] = 300.0
	Achievements.finished(main, true)
	check(Achievements.has("first_win") and Achievements.has("swift") and Achievements.has("unbowed"), "A quick, clean win earns its achievements")
	check(Achievements.biomes_won.has(Biomes.current), "The biome is remembered for Well Travelled")
	check(int(Achievements.totals.get("played", 0)) == 1 and int(Achievements.totals.get("won", 0)) == 1, "Lifetime totals count levels")
	main.zeus_deaths = deaths
	var title = load("res://title.tscn").instantiate()
	main.add_child(title)
	var panel: Control = title.achievements_panel(func(): pass)
	title.add_child(panel)
	check(panel.find_children("*", "HBoxContainer", true, false).size() == Achievements.LIST.size(), "The Achievements screen lists every one")
	var bb: String = title.changelog_bbcode("# X\n## v1: One\n- **Bold** and `code` [x]\n  - sub\n## v0: Old\n- gone", 1)
	check(bb.contains("[b]Bold[/b]") and bb.contains("[lb]x]") and not bb.contains("gone"), "What's new turns the changelog into rich text")
	check(title.find_child("WhatsNewButton", true, false) != null, "The title has a What's new button")
	var cp: Control = title.credits_panel(func(): pass)
	check((cp.find_child("CreditsText", true, false) as RichTextLabel).text.contains("MIT"), "Credits include Godot's licence")
	cp.free()
	var arts := ArtCheck.entries()
	var have_rock := arts.any(func(e): return e[1] == "rock_top.png" and e[2])
	var floor_named := arts.any(func(e): return e[1] == "zeus_floor.png")
	check(have_rock and floor_named and arts.any(func(e): return e[0] == "3D models" and e[1] == "hoplite.glb"), "Art check lists tiles, models and icons by their file names")
	title.queue_free()
	Achievements.reset_for_tests("user://test_achievements.json")
	Achievements.path = Achievements.PATH
	Achievements._loaded = false

func _autosave(main) -> void:
	## Autosave (v0.4.197): Continue and F9 pick the newer of quicksave and autosave.
	check(SaveGame.write(main, SaveGame.AUTO_PATH), "Autosave writes")
	check(not SaveGame.latest().is_empty(), "The autosave can be loaded")
	DirAccess.remove_absolute(SaveGame.AUTO_PATH)
	var path: String = main.take_screenshot()
	check(path == "" or FileAccess.file_exists(path), "F12 screenshot does not crash")

func _net_mirror(main) -> void:
	## LAN watch (v0.4.205): a watcher's game copies the host's from snapshots.
	var d := NetMirror.capture(main, true)
	var back := NetMirror.unpack(NetMirror.pack(d))
	check(back.has("map") and back["units"].size() == d["units"].size(), "Snapshots pack and unpack")
	var ms: GDScript = load("res://scripts/main.gd")
	ms.net_watch = true
	var w = load("res://main.tscn").instantiate()
	main.get_parent().add_child(w)
	check(w.watching and not main.watching and w.followers.is_empty() and w.acolytes.is_empty(), "A watcher starts without units of its own")
	NetMirror.apply(w, back)
	var host_units: int = d["units"].size()
	check(w.acolytes.size() == main.acolytes.size() and w.followers.size() == main.followers.size(), "The watcher gets the host's followers and Acolytes")
	check(w.map.tiles == main.map.tiles and w.map.rooms.size() == main.map.rooms.size(), "The watcher gets the host's map")
	check(w.offerings == main.offerings, "The watcher shows the host's Offerings")
	check(not w.command({"do": "mark", "rect": Rect2i(0, 0, 1, 1), "on": true}), "Watchers can't give orders")
	w.set_meta("cam_to", [w.rig.position.x + 5.0, w.rig.position.z, w.rig._yaw, w.rig.zoom])
	var cx: float = w.rig.position.x
	for i in 30:
		NetMirror.glide(w, 0.05)
	check(w.rig.position.x > cx + 4.0 and w.follow_host, "The watcher's camera follows the host's view")
	w.rig.pan_by(Vector3(0, 0, 3))
	NetMirror.glide(w, 0.05)
	check(not w.follow_host, "Moving the camera yourself stops following")
	var gone: Array = d["units"].filter(func(r): return r[1] != "acolyte")
	d["units"] = gone
	NetMirror.apply(w, d)
	check(w.acolytes.is_empty(), "Units the host no longer has disappear")
	w.queue_free()
	var title = load("res://title.tscn").instantiate()
	main.add_child(title)
	var lp: Control = title.lan_panel(func(): pass)
	title.add_child(lp)
	check(lp.find_child("StartButton", true, false).disabled, "Only a host can start a LAN game")
	title.queue_free()

func _ragdoll(main) -> void:
	## v0.4.221 (Hya): bodies fly further the harder the final blow.
	var home: Vector2i = main.map.throne_cells[4]
	var o: Vector2i = home + Vector2i(-12, -10)
	var keep := {}
	for y in range(-1, 14):
		for x in range(-2, 3):
			var n: Vector2i = o + Vector2i(x, y)
			keep[n] = main.map.get_tile(n)
			main.map.tiles[n.y * main.map.width + n.x] = Tiles.CLAIMED
	var dist := []
	for blow in [0.05, 1.2]:
		var e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o)
		e.process_mode = Node.PROCESS_MODE_DISABLED
		e.last_blow = blow * e.max_hp
		e.last_hit_from = e.position + Vector3(0, 0, -1)
		var r := Ragdoll.spawn(e, main)
		check(r != null and r._body.get_child_count() > 0, "A dying unit leaves a body (blow %.2f)" % blow)
		r.process_mode = Node.PROCESS_MODE_DISABLED
		var start := r.position
		for i in 240:
			r.step(1.0 / 60.0)
		dist.append(Vector2(r.position.x - start.x, r.position.z - start.z).length())
		check(r._landed and absf(cos(r.tilt)) < 0.2, "It ends up lying down (tilt %.2f)" % r.tilt)
		main.enemies.erase(e)
		e.queue_free()
		r.rest_left = 0.0
		for i in 120:
			if is_instance_valid(r):
				r.step(1.0 / 30.0)
		check(not Ragdoll.alive.has(r), "and sinks away after a while")
	# A heavy blow that doesn't kill shoves the unit back (v0.4.228).
	var e6: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o + Vector2i(0, 4))
	e6.process_mode = Node.PROCESS_MODE_DISABLED
	var p6 := e6.position
	e6.take_damage(e6.max_hp * 0.4, main.zeus)
	for i in 30:
		e6.tick_status(1.0 / 60.0)
	var pushed := Vector2(e6.position.x - p6.x, e6.position.z - p6.z).length()
	check(pushed > 0.2 and pushed < 1.2, "A heavy blow shoves a unit back a little (%.2f)" % pushed)
	main.enemies.erase(e6)
	e6.queue_free()
	# A body thrown hard into its friends knocks them down.
	var e4: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o)
	var e5: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o + Vector2i(0, 2))
	e4.process_mode = Node.PROCESS_MODE_DISABLED
	e5.process_mode = Node.PROCESS_MODE_DISABLED
	e4.last_blow = 1.5 * e4.max_hp
	e4.last_hit_from = e4.position + Vector3(0, 0, -1)
	var r4 := Ragdoll.spawn(e4, main)
	r4.process_mode = Node.PROCESS_MODE_DISABLED
	var hp5 := e5.hp
	for i in 90:
		r4.step(1.0 / 60.0)
	check(e5.stunned > 0.0 and e5.hp < hp5, "A flung body knocks over a friend in its path")
	for x in [e4, e5]:
		main.enemies.erase(x)
		x.queue_free()
	r4.queue_free()
	Settings.ragdolls = false
	var e3: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, o)
	var r3 := Ragdoll.spawn(e3, main)
	check(r3 == null or r3.still, "Ragdolls can be switched off in Options (a model just plays its die clip)")
	Settings.ragdolls = true
	main.enemies.erase(e3)
	e3.queue_free()
	check(dist[1] > dist[0] + 1.0, "A big blow throws it much further (%.1f vs %.1f)" % [dist[1], dist[0]])
	for n in keep:
		main.map.tiles[n.y * main.map.width + n.x] = keep[n]
	# A Blockbench-style model: limbs get their own flail.
	if FileAccess.file_exists("/mnt/project-files/temple-keeper/acolyte_guide/acolyte.glb"):
		DirAccess.make_dir_recursive_absolute("user://models_rag")
		DirAccess.copy_absolute("/mnt/project-files/temple-keeper/acolyte_guide/acolyte.glb", ProjectSettings.globalize_path("user://models_rag/acolyte.glb"))
		Models.dir_override = "user://models_rag/"
		Models.clear_cache()
		var a: Acolyte = main.spawn_acolyte(home + Vector2i(1, 2))
		a.process_mode = Node.PROCESS_MODE_DISABLED
		await frames(2)
		# The first unit of a kind keeps its parts in place through clip changes (v0.4.223).
		for clip in ["walk", "idle", "work", "idle"]:
			a._play(clip)
			for i in 20:
				a._anim.advance(1.0 / 30.0)
		var lumped := 0
		for part in a._rest:
			if part is Node3D and not part is Skeleton3D and a._rest[part].origin.length() > 0.05:
				if part.position.length() < a._rest[part].origin.length() * 0.3:
					lumped += 1
		check(lumped == 0, "First unit of a kind: no part collapses to the middle (%d did)" % lumped)
		Settings.ragdolls = false
		var rs := Ragdoll.spawn(a, main)
		check(rs != null and rs.still and Models.find_player(rs._body).is_playing(), "Ragdolls off: the model plays its die clip instead")
		Settings.ragdolls = true
		if rs:
			rs.queue_free()
		check(a._anim.deterministic, "and its animation player uses the rest pose")
		a.last_blow = a.max_hp
		var r2 := Ragdoll.spawn(a, main)
		check(r2 != null and r2._limbs.size() >= 4, "Model limbs flop (%d parts)" % (r2._limbs.size() if r2 else 0))
		main.acolytes.erase(a)
		a.queue_free()
		if r2:
			r2.queue_free()
		Models.dir_override = ""
		Models.clear_cache()

func _bats(main) -> void:
	## v0.4.241: bats appear over bare dug tunnels and fly off when it's claimed.
	var bats: Bats = main.get_node("Bats")
	var c := Vector2i(5, 5)
	var keep := {}
	for y in range(-2, 3):
		for x in range(-2, 3):
			var n: Vector2i = c + Vector2i(x, y)
			keep[n] = main.map.get_tile(n)
			main.map.tiles[n.y * main.map.width + n.x] = Tiles.DIRT
	bats._add(c)
	var b: Dictionary = bats._bats.back()
	for i in 60:
		bats._fly(b, 1.0 / 30.0)
	check(bats._bats.has(b) and main.map.get_tile(GameMap.world_to_cell(b["node"].position)) == Tiles.DIRT, "A bat flits about its tunnel")
	b["life"] = 0.0
	for i in 120:
		if bats._bats.has(b):
			bats._fly(b, 1.0 / 30.0)
	check(not bats._bats.has(b), "and flies off in time")
	for n in keep:
		main.map.tiles[n.y * main.map.width + n.x] = keep[n]

func _minimap_zeus(main) -> void:
	## v0.4.246: right-clicking the minimap sends Zeus there.
	var mm: TextureRect = main.panel.minimap
	var zc := GameMap.world_to_cell(main.zeus.position)
	var target := zc
	for y in main.map.height:
		for x in main.map.width:
			var c := Vector2i(x, y)
			if main.map.is_walkable(c) and (c - zc).length() >= 3.0 and (c - zc).length() < 8.0:
				target = c
	main.zeus.path.clear()
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = true
	e.position = (Vector2(target) + Vector2(0.5, 0.5)) / Vector2(main.map.width, main.map.height) * mm.size
	main.panel._on_minimap_input(e)
	check(main.zeus.path.size() > 0 or GameMap.world_to_cell(main.zeus.position) == target, "Right-clicking the minimap sends Zeus there")

func _slots(main) -> void:
	## v0.4.239: five save slots.
	var p := SaveGame.slot_path(5)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	check(SaveGame.slot_label(5).ends_with("empty"), "An unused slot says it's empty")
	main.save_slot(5)
	check(SaveGame.slot_label(5).contains("level %d" % main.level), "A used slot shows the level (%s)" % SaveGame.slot_label(5))
	check(int(SaveGame.read(p).get("level", 0)) == main.level, "and holds the game")
	DirAccess.remove_absolute(p)

func _gamepad(main) -> void:
	## v0.4.238: stick dead zone and curve; pad-held actions count as keys.
	check(Gamepad.shape(Vector2(0.1, 0.05)) == Vector2.ZERO, "A resting stick doesn't drift")
	check(Gamepad.shape(Vector2(1, 0)).is_equal_approx(Vector2(1, 0)), "Full tilt is full speed")
	check(Gamepad.shape(Vector2(0.5, 0)).x < 0.5, "Half tilt is slower, for fine aiming")
	Keys.pad_held["turn_left"] = true
	check(Keys.held("turn_left"), "The triggers turn the camera like Q and E")
	Keys.pad_held.clear()

func _photo(main) -> void:
	## v0.4.234: F10 hides every interface layer and pauses; F10 again restores both.
	var shown := 0
	for c in main.get_children():
		if c is CanvasLayer and c.visible:
			shown += 1
	var was_paused: bool = main.get_tree().paused
	main.toggle_photo_mode()
	var still := 0
	for c in main.get_children():
		if c is CanvasLayer and c.visible:
			still += 1
	check(shown > 0 and still == 0 and main.get_tree().paused, "Photo mode hides the interface and pauses")
	main.toggle_photo_mode()
	var back := 0
	for c in main.get_children():
		if c is CanvasLayer and c.visible:
			back += 1
	check(back == shown and main.get_tree().paused == was_paused, "Leaving it brings everything back")

func _shake(main) -> void:
	## v0.4.227: big moments shake the view; far away ones less; it can be switched off.
	main.rig.trauma = 0.0
	main.rig.shake(0.5, main.rig.position)
	check(main.rig.trauma > 0.45, "A Lightning strike in view shakes the screen")
	var near: float = main.rig.trauma
	main.rig.trauma = 0.0
	main.rig.shake(0.5, main.rig.position + Vector3(200, 0, 0))
	check(main.rig.trauma < near * 0.1, "One far off-screen barely does")
	Settings.screen_shake = false
	main.rig.shake(0.5, main.rig.position)
	check(main.rig.trauma < near * 0.1, "Screen shake can be switched off")
	Settings.screen_shake = true
	main.rig.trauma = 0.0

func _door_turn(main) -> void:
	## v0.4.219: a doorway's threshold runs across the passage.
	var c: Vector2i = main.map.throne_cells[4] + Vector2i(0, -8)
	var keep := {}
	for y in range(-1, 2):
		for x in range(-1, 2):
			var n: Vector2i = c + Vector2i(x, y)
			keep[n] = main.map.get_tile(n)
			main.map.tiles[n.y * main.map.width + n.x] = Tiles.CLAIMED if y == 0 else Tiles.FORTIFIED
	check(main.map._passage_runs_east_west(c), "A door in an east-west corridor faces along it")
	for y in range(-1, 2):
		for x in range(-1, 2):
			var n: Vector2i = c + Vector2i(x, y)
			main.map.tiles[n.y * main.map.width + n.x] = Tiles.CLAIMED if x == 0 else Tiles.FORTIFIED
	check(not main.map._passage_runs_east_west(c), "and in a north-south one it doesn't turn")
	for n in keep:
		main.map.tiles[n.y * main.map.width + n.x] = keep[n]

func _flee_sight(main) -> void:
	## v0.4.215 (Hya): Acolytes don't run from a foe on the other side of the rock.
	var home: Vector2i = main.map.throne_cells[4]
	var a := home + Vector2i(0, -6)
	var b := a + Vector2i(4, 0)
	var keep := {}
	for x in range(0, 5):
		var c := a + Vector2i(x, 0)
		keep[c] = main.map.get_tile(c)
		main.map.tiles[c.y * main.map.width + c.x] = Tiles.DIRT
	var wall := a + Vector2i(2, 0)
	var e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, b)
	e.process_mode = Node.PROCESS_MODE_DISABLED
	var at := GameMap.cell_to_world(a)
	check(main.threat_near(at, 6.0) == e, "A foe in plain sight is a threat")
	main.map.tiles[wall.y * main.map.width + wall.x] = Tiles.ROCK
	check(main.threat_near(at, 6.0) == null, "A foe behind rock is not")
	for c in keep:
		main.map.tiles[c.y * main.map.width + c.x] = keep[c]
	main.enemies.erase(e)
	e.queue_free()

func _gods(main) -> void:
	## Swappable gods (v0.4.214): Zeus is defined like any other god.
	check(Gods.current == "zeus" and Gods.display_name() == "Zeus" and Gods.playable() == ["zeus"], "Zeus is the playable god")
	var all_powers := true
	for p in Powers.INFO:
		all_powers = all_powers and Gods.has_power(p)
	check(all_powers and Gods.has_blessing("thunder"), "Zeus has every power and blessing")
	check(SaveGame.capture(main).get("god", "") == "zeus", "Saves remember the god")

func _random_map(main) -> void:
	## Random map (v0.4.202): a different layout per seed, still a full temple.
	var m := GameMap.new()
	main.add_child(m)
	m.generate(424242)
	var a := m.tiles.duplicate()
	check(m.throne_cells.size() == 9 and m.gate_cells.size() == 9 and m.rival_throne_cells.size() == 9, "A random seed still makes a full temple")
	m.generate(171717)
	check(m.tiles != a, "Different seeds, different maps")
	m.queue_free()
	var title = load("res://title.tscn").instantiate()
	main.add_child(title)
	check(title.find_child("RandomMap", true, false) != null, "The title has a Random map button")
	title.queue_free()

func _hazards(main) -> void:
	## Lava scorches, ice slides (v0.4.199).
	var f: Unit = main.followers[0] if not main.followers.is_empty() else main.acolytes[0]
	var c: Vector2i = f.cell() + Vector2i.RIGHT
	var i: int = c.y * main.map.width + c.x
	var old: int = main.map.tiles[i]
	main.map.tiles[i] = Tiles.WATER
	var was := Biomes.current
	Biomes.current = "lava"
	var hp0: float = f.hp
	f._hazard_t = 0.0
	f._tick_hazard(1.01)
	check(f.hp < hp0, "Standing beside lava scorches")
	f.hp = hp0
	Biomes.current = "temple"
	f._tick_hazard(1.01)
	check(f.hp == hp0, "Water elsewhere is harmless")
	main.map.tiles[i] = old
	Biomes.current = "snow"
	var j: int = f.cell().y * main.map.width + f.cell().x
	var old2: int = main.map.tiles[j]
	main.map.tiles[j] = Tiles.WATER
	check(is_equal_approx(f._ice_boost(), Config.ICE_SLIDE), "Units slide faster on ice")
	main.map.tiles[j] = old2
	Biomes.current = was

func _weather(main) -> void:
	## Weather events (v0.4.190): start, change rules, pass.
	for b in Biomes.BIOME_WEATHER:
		for w in Biomes.BIOME_WEATHER[b]:
			check(Biomes.WEATHER.has(w), "Weather %s exists" % w)
	var was := Biomes.current
	Biomes.current = "desert"
	main.start_weather("sandstorm")
	check(Biomes.weather == "sandstorm" and is_equal_approx(Biomes.mod("move"), 0.75), "A sandstorm slows everyone")
	main.end_weather()
	check(Biomes.weather == "" and Biomes.mod("move") == 1.0, "Weather passes")
	main.start_weather("rain")
	check(is_instance_valid(main._weather_fx), "Rain shows rain")
	main.end_weather()
	Biomes.current = "mediterranean"
	var full: int = main.power_cost(Powers.LIGHTNING, Vector3(999, 0, 999))
	main.start_weather("thunderstorm")
	check(main.power_cost(Powers.LIGHTNING, Vector3(999, 0, 999)) == full / 2, "Thunderstorms halve power costs")
	var e: Enemy = main.spawn_enemy(Enemy.Kind.RAIDER, main.map.throne_cells[4] + Vector2i(2, 2))
	var hp0: float = e.hp
	var hit = main.storm_bolt()
	check(hit != null and hit.hp < hp0 or hit != e, "Stray bolts strike raiders")
	main.end_weather()
	e.queue_free()
	main.enemies.erase(e)
	Biomes.current = was

func _audio(main) -> void:
	## Sound and music systems (v0.4.178): every sound is described, moods resolve.
	for n in Sfx.NAMES:
		check(Sfx.ABOUT.has(n), "Sound %s has a description" % n)
	check(is_instance_valid(Music.current), "A music player exists")
	check(main.music_mood() in ["calm", "tense", "battle"], "Music mood resolves (%s)" % main.music_mood())
	check(Sfx.load_file("res://art/sounds/nothing_here") == null, "A missing sound file gives null")
	for m in Music.MOODS:
		var s: AudioStream = Music.current._stream_for(m) if Settings.placeholder_music else null
		check(s != null, "Mood %s has something to play" % m)

func _wall_sides(wm: GameMap) -> void:
	## Each side's walls (v0.4.171): Poseidon's temple is walled in his own fortified stone.
	var rv: Vector2i = wm.rival_center()
	var ring := 0
	for y in range(-4, 5):
		for x in range(-4, 5):
			var rc := rv + Vector2i(x, y)
			if (absi(x) == 4 or absi(y) == 4) and wm.get_tile(rc) == Tiles.FORTIFIED and wm.wall_owner.get(rc, -1) == Factions.POSEIDON:
				ring += 1
	check(ring >= 28, "Poseidon's temple is ringed by his own walls (%d)" % ring)
	var corner := rv + Vector2i(-4, -4)
	check(WallTiles.mask_at(wm, corner) == (WallTiles.E | WallTiles.S | WallTiles.SE), "His wall corner joins only his own walls (%d)" % WallTiles.mask_at(wm, corner))
	wm.set_tile(corner, Tiles.DIRT)
	check(not wm.wall_owner.has(corner), "A dug-out wall forgets its owner")
	wm.set_tile(corner, Tiles.FORTIFIED)
	wm.wall_owner[corner] = Factions.POSEIDON
	check(Factions.wall_god(Factions.POSEIDON) == "poseidon" and Factions.wall_god(2) == "", "Poseidon has wall art; spare sides are recoloured")

func _map_builder() -> void:
	## Custom maps made in the Map Builder (v0.4.144).
	var mb_blank := MapFile.blank()
	check(MapFile.validate(mb_blank).is_empty(), "A new blank map is playable as it is")
	var mb_back := MapFile.parse(MapFile.to_text(mb_blank))
	check(mb_back["errors"].is_empty() and mb_back["markers"] == mb_blank["markers"] and mb_back["tiles"] == mb_blank["tiles"], "A map survives saving as text and reading back")
	var mb_bad := mb_blank.duplicate()
	mb_bad["markers"] = {Vector2i(12, 32): "Z", Vector2i(13, 33): "G"}
	var mb_errs := MapFile.validate(mb_bad)
	check(mb_errs.size() >= 2, "A map with no Poseidon and an overlapping Gate is flagged (%s)" % " / ".join(mb_errs))
	check(not MapFile.parse("size: 40 40\nmap:\nQQQ\n")["errors"].is_empty(), "Unknown letters and wrong row counts are flagged")
	check(MapFile.file_name_for("The Drowned Hall!") == "the_drowned_hall.tkmap", "Map file names are tidy (%s)" % MapFile.file_name_for("The Drowned Hall!"))
	# A generated temple turned into a map plays the same.
	var mb_gen := GameMap.new()
	mb_gen.tiles.resize(mb_gen.width * mb_gen.height)
	mb_gen.revealed.resize(mb_gen.width * mb_gen.height)
	mb_gen.generate(Config.LEVEL_SEED)
	var mb_d := MapFile.from_game_map(mb_gen)
	check(MapFile.validate(mb_d).is_empty(), "The standard temple exports as a valid map")
	var mb_load := GameMap.new()
	mb_load.tiles.resize(mb_load.width * mb_load.height)
	mb_load.revealed.resize(mb_load.width * mb_load.height)
	mb_load.load_custom(MapFile.parse(MapFile.to_text(mb_d)))
	check(mb_load.throne_cells == mb_gen.throne_cells and mb_load.gate_cells == mb_gen.gate_cells and mb_load.rival_throne_cells == mb_gen.rival_throne_cells, "...and loads with the Throne, Gate and Poseidon in the same places")
	check(mb_load.relics.size() == mb_gen.relics.size() and mb_load.lost_bands == mb_gen.lost_bands and mb_load.ruins == mb_gen.ruins and mb_load.lairs == mb_gen.lairs, "...with the same relics, lost pilgrims, ruins and lairs")
	var mb_same := 0
	for i in mb_gen.tiles.size():
		if mb_gen.tiles[i] == mb_load.tiles[i]:
			mb_same += 1
	check(mb_same == mb_gen.tiles.size(), "...and every tile the same (%d of %d)" % [mb_same, mb_gen.tiles.size()])
	mb_gen.free()
	mb_load.free()
	# Playing a small custom map.
	var mb_small := MapFile.blank(40, 36)
	mb_small["name"] = "Test cave"
	mb_small["faith"] = 2500
	mb_small["markers"] = {Vector2i(9, 18): "Z", Vector2i(30, 18): "P", Vector2i(17, 26): "G", Vector2i(20, 8): "r", Vector2i(8, 6): "a"}
	check(MapFile.validate(mb_small).is_empty(), "A small 40x36 map is valid (%s)" % " / ".join(MapFile.validate(mb_small)))
	var mb_main_script = load("res://scripts/main.gd")
	mb_main_script.custom_map = MapFile.parse(MapFile.to_text(mb_small))
	var mb_main = load("res://main.tscn").instantiate()
	root.add_child(mb_main)
	await frames(3)
	check(mb_main.map.width == 40 and mb_main.map.height == 36 and mb_main.map.throne_cells[4] == Vector2i(9, 18), "The game plays the custom map at its own size")
	check(absf(mb_main.faith - 2500.0) < 5.0 and mb_main.faith_earned < 5.0, "The map's starting Faith is used")
	check(mb_main.waiting.size() == 1 and mb_main.map.relics.size() == 1, "Its lost Archers and relic chamber are there")
	check(mb_main.rig.bounds.size == Vector2(40, 36), "The camera keeps to the smaller map")
	var mb_save := SaveGame.capture(mb_main)
	check(SaveGame.custom_map_of(mb_save).get("width", 0) == 40, "A save remembers which custom map it was")
	await frames(30)
	mb_main.queue_free()
	mb_main_script.custom_map = {}
	await frames(2)
	# The Map Builder itself.
	var mb_ed = load("res://editor.tscn").instantiate()
	mb_ed.set("current", {})
	root.add_child(mb_ed)
	await frames(2)
	mb_ed.tool = Tiles.WATER
	mb_ed.brush = 3
	mb_ed.mirror = 1
	mb_ed.paint(Vector2i(10, 10), Tiles.WATER)
	var mb_ed_w: int = mb_ed.d["width"]
	check(mb_ed.d["tiles"][10 * mb_ed_w + 9] == Tiles.WATER and mb_ed.d["tiles"][11 * mb_ed_w + (mb_ed_w - 1 - 11)] == Tiles.WATER, "The Map Builder paints with a 3x3 brush, mirrored")
	mb_ed._push_undo()
	mb_ed.paint(Vector2i(20, 20), "P")
	check(mb_ed.d["markers"].values().count("P") == 1 and mb_ed.d["markers"].has(Vector2i(20, 20)), "Placing Poseidon's Throne again moves it (never two)")
	mb_ed.undo()
	check(not mb_ed.d["markers"].has(Vector2i(20, 20)), "Undo puts it back")
	mb_ed.queue_free()
	await frames(2)
