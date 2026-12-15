extends SceneTree
## Prints the level as text (G gold, # bedrock, ~ water, T Throne, P gate, R/r Poseidon, O orichalcum).
##   godot --headless --script res://tests/map_dump.gd
func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	var m := GameMap.new()
	root.add_child(m)
	m.generate()
	var home := m.throne_cells[4]
	var ch := {Tiles.ROCK: ".", Tiles.BEDROCK: "#", Tiles.GOLD: "G", Tiles.DIRT: "d", Tiles.CLAIMED: "c", Tiles.WATER: "~", Tiles.THRONE: "T", Tiles.GATE: "P", Tiles.RIVAL_FLOOR: "r", Tiles.RIVAL_THRONE: "R", Tiles.ORICHALCUM: "O"}
	for y in m.height:
		var line := ""
		for x in m.width:
			line += ch[m.get_tile(Vector2i(x, y))]
		print(line)
	quit()
