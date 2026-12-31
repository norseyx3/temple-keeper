extends SceneTree
## Saves the Godot game's portraits and ability signs for tools/pictures.py.
## In arena-brawler/: xvfb-run -a godot --rendering-driver opengl3 --script ABSOLUTE/pictures.gd -- OUT hades,achilles,...
func _initialize() -> void: go()
func go() -> void:
	await process_frame   # a node only knows where it stands once the tree runs
	var a := OS.get_cmdline_user_args(); var out := a[0]; var who := a[1].split(",")
	Look.ready(); Look.portraits(root)
	for n in 4: await process_frame
	var signs := {}; var kinds := {"tile": 1}; var tiles := {}
	for h in who:
		Look.faces[h].get_image().save_png(out.path_join("face_%s.png" % h)); tiles[h] = {}
		for s in Body.SLOTS:
			var n: String = h + "_" + s if s in ["m1", "f"] else "do_" + Icons.sense(h, s)
			var k := Icons.how(s, Heroes.DATA[h][s]); var c := Icons.hue(h, s); signs[n] = 1; kinds[k] = 1
			tiles[h][s] = [n, k, [c.r, c.g, c.b], "" if s == "m1" else Icons.says(h, s)]
	for n in signs: Signs.picture(n).save_png(out.path_join("sign_%s.png" % n))
	var cuts := {}
	for k in kinds: if k != "ground": cuts[k] = Icons._cuts(k).map(func(p): return Array(p).map(func(v): return [v.x, v.y]))
	FileAccess.open(out.path_join("tiles.json"), FileAccess.WRITE).store_string(JSON.stringify({"tiles": tiles, "cuts": cuts, "signs": signs.keys()}))
	quit()
