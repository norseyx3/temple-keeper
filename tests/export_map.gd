extends SceneTree
## Writes the standard temple of a level as an example map: --script res://tests/export_map.gd -- LEVEL out.tkmap

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var m := GameMap.new()
	m.temple_level = int(args[0])
	m.tiles.resize(m.width * m.height)
	m.revealed.resize(m.width * m.height)
	m.generate(Config.LEVEL_SEED + (m.temple_level - 1) * 7919)
	var d := MapFile.from_game_map(m)
	d["name"] = "Classic temple, level %d" % m.temple_level
	d["author"] = "Temple Keeper"
	d["about"] = "The standard level %d temple, to copy and change." % m.temple_level
	var f := FileAccess.open(args[1], FileAccess.WRITE)
	f.store_string(MapFile.to_text(d))
	f.close()
	m.free()
	quit()
