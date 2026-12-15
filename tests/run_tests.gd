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
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames(2)
	var map: GameMap = main.map
	var home: Vector2i = map.throne_cells[4]

	check(map.get_tile(home) == Tiles.THRONE, "Throne is at the centre of the start area")
	check(main.acolytes.size() == Config.START_ACOLYTES, "Start with %d Acolytes" % Config.START_ACOLYTES)
	check(map.get_tile(Vector2i(0, 0)) == Tiles.BEDROCK, "Map border is bedrock")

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

	print("\n%d failure(s)" % failures)
	quit(1 if failures > 0 else 0)
