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

	# Zeus walks where he is told.
	var dest := home + Vector2i(-2, -2)
	check(main.zeus.order_move(dest), "Zeus finds a path")
	await frames(60 * 6)
	check(main.zeus.cell() == dest, "Zeus arrived (at %s)" % [main.zeus.cell()])
	check(not main.zeus.order_move(home + Vector2i(-4, 0)), "Zeus cannot walk into rock")

	print("\n%d failure(s)" % failures)
	quit(1 if failures > 0 else 0)
