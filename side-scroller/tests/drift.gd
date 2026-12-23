extends SceneTree
## Records random runs of the game's Motion, for tools/solve.sh drift.

func _initialize() -> void:
	var w = load("res://scripts/world.gd")
	w.load_all()
	seed(4)
	var out := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	for id: String in w.rooms:
		for run in 12:
			var g: Grid = w.make_grid(id)
			var m := Motion.new()
			for tries in 500:
				var c := Vector2i(randi() % g.w, randi() % g.h)
				m.pos = Vector2((c.x + 0.5) * 48.0, (c.y + 1) * 48.0)
				if not g.box_hits_solid(m.pos.x, m.pos.y, 13, 56):
					break
			var abil := randi() % 16
			var n := 600
			out.store_line("%s %d %d %f %f" % [id, abil, n, m.pos.x, m.pos.y])
			var hold := 0
			for i in n:
				if randf() < 0.08:
					hold = [1, 2, 1 | 16, 2 | 16, 0, 16, 8, 8 | 16][randi() % 8]
				var bits := hold
				if randf() < 0.06: bits |= 16 | 32
				if randf() < 0.03: bits |= 64
				m.step(bits, g, abil)
				out.store_line("%d %.4f %.4f" % [bits, m.pos.x, m.pos.y])
	out.close()
	quit()
