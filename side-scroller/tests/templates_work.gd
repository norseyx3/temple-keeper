extends Node
## Saves every drawing the game makes as a PNG, in the size and place the art
## folder wants, to paint over.  tools/templates.sh runs it.
## -- OUT_FOLDER

var main: Node
var g: Node
var out := ""
var vp: SubViewport
var stage: Node2D
var count := 0

func _ready() -> void:
	_run.call_deferred()

func _shoot(name: String, box: Vector2, add: Array, frames := 1, each := Callable(), zoom := 2.0) -> void:
	vp.size = Vector2i(box * zoom)
	stage.scale = Vector2(zoom, zoom)
	for n: Node in add:
		if n.get_parent(): n.reparent(stage, false)
		else: stage.add_child(n)
	var sheet := Image.create(int(box.x * zoom) * frames, int(box.y * zoom), false, Image.FORMAT_RGBA8)
	for i in frames:
		if each.is_valid(): each.call(i)
		for n: Node in add: n.queue_redraw()
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await get_tree().process_frame
		await get_tree().process_frame
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(i * img.get_width(), 0))
	DirAccess.make_dir_recursive_absolute((out + "/" + name).get_base_dir())
	sheet.save_png(out + "/" + name + ".png")
	count += 1

func _clear() -> void:
	for n in stage.get_children(): n.free()

## A node that draws with a function.
func _pen(at: Vector2, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.position = at
	n.draw.connect(func() -> void: f.call(n))
	return n

func _feet(box: Vector2) -> Vector2:
	return Vector2(box.x * 0.5, box.y - Art.FLOOR)

func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	Art.folder = "/nowhere"
	g = get_tree().root.get_node("G")
	g.saving_on = false
	main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	main.set_physics_process(false)
	main.set_process(false)
	main.ui.set_mode("play")
	vp = SubViewport.new()
	vp.transparent_bg = true
	vp.msaa_2d = Viewport.MSAA_4X
	get_tree().root.add_child(vp)
	stage = Node2D.new()
	vp.add_child(stage)

	# Foes and bosses
	for k: String in Art.FOES:
		for s: String in ["idle"] + Art.FOES[k]:
			var f := Foe.new()
			f.main = main
			f.grid = main.grid
			f.setup(k, Vector2.ZERO)
			f.state = s
			f.st = 0.2
			f.t = 1.0
			f.face = 1
			f.position = Art.FOE_BOX * 0.5 if k in Art.FLIERS else _feet(Art.FOE_BOX)
			await _shoot("foes/" + k + ("" if s == "idle" else "_" + s), Art.FOE_BOX, [f])
			_clear()
	for k: String in Art.BOSSES:
		for s: String in ["idle"] + Art.BOSSES[k]:
			var f: Foe = main._make_boss(k)
			f.main = main
			f.grid = main.grid
			f.setup(k, Vector2.ZERO)
			f.state = s
			if k == "macuil" and not s in ["stagger", "fall"]:
				f.state = "dance"
				f.move = "steps" if s == "idle" else s
				f.hop = 0.5 if s == "stomp" else 1.0
			f.st = 1.0
			f.t = 1.0
			f.face = 1
			f.modulate.a = 1.0
			if "fade_a" in f: f.fade_a = 1.0
			f.position = _feet(Art.BOSS_BOX)
			await _shoot("bosses/" + k + ("" if s == "idle" else "_" + s), Art.BOSS_BOX, [f])
			_clear()

	# People and their faces
	for id: String in Figure.CAST:
		if id != "hyacinth":
			var n: Node2D
			if id in ["orpheus", "coyote"]:
				var o := Prop.new()
				o.main = main
				o.setup("person", id, Vector2.ZERO, "")
				o.t = 1.0
				o.face = 1.0
				o.glow.visible = false
				n = o
			else:
				n = _pen(Vector2.ZERO, func(c: Node2D) -> void: Figure.stand(c, id, 1.0, 1.0))
			n.position = _feet(Art.PERSON_BOX)
			await _shoot("people/" + id, Art.PERSON_BOX, [n])
			_clear()
		var who: Dictionary = Figure.CAST[id]
		var head := _pen(Vector2(94, 102), func(c: Node2D) -> void:
			if id == "coyote": Prop.coyote_head(c, Vector2(-5, 2))
			else: Figure.head(c, who, Vector2.ZERO, 1.0))
		head.scale = Vector2(2.35, 2.35)
		await _shoot("portraits/" + id, Vector2(192, 192), [head])
		_clear()

	# Things
	var things := []
	for k: String in Art.PROPS: things.append(["props/" + k, k, "1", Art.PROPS[k]])
	for k: String in ["dash", "throw"]: things.append(["props/power_" + k, "power", k, Vector2(128, 128)])
	for th: Array in things:
		var o := Prop.new()
		o.main = main
		o.setup(th[1], th[2], Vector2.ZERO, "")
		o.t = 0.0
		o.glow.visible = false
		o.position = _feet(th[3])
		await _shoot(th[0], th[3], [o])
		_clear()
	for k: String in Story.CHARMS:
		await _shoot("keepsakes/" + k, Vector2(48, 48), [_pen(Vector2(24, 24), func(c: Node2D) -> void: Prop.charm_icon(c, k, Vector2.ZERO, 15.0, 0.0))], 1, Callable(), 4.0)
		_clear()

	# Shots, through the game's own drawing
	await _shoot("shots/discus", Vector2(64, 64), [_pen(Vector2(32, 32), func(c: Node2D) -> void: Figure.discus(c, Vector2.ZERO, 15.0, 0.0))])
	_clear()
	main.winds.clear()
	var sn: Node2D = main.shots_node
	for k: String in Art.SHOTS:
		if k == "discus": continue
		var how: Array = Art.SHOTS[k]
		var p: Vector2 = _feet(how[0]) if how[1] else how[0] * 0.5
		main.shots.clear()
		main.shots.append({"p": p, "v": Vector2(1, 0), "g": 0.0, "kind": k, "t": 10.0 if k in ["pen", "seal"] else (1.0 if k == "twister" else 0.0), "dead": false, "id": 1, "floor": p.y})
		await _shoot("shots/" + k, how[0], [sn])
	main.shots.clear()
	sn.reparent(main)

	# The ground of each region, cut from a small island of it
	for r in Art.REGION_IDS:
		var gr := Grid.new()
		gr.w = 14
		gr.h = 12
		gr.cells = PackedByteArray()
		gr.cells.resize(14 * 12)
		for y in range(4, 8):
			for x in range(4, 8): gr.put(x, y, Grid.SOLID)
		for x in range(9, 12): gr.put(x, 3, Grid.PLANK)
		for x in range(9, 12): gr.put(x, 7, Grid.SOLID)
		gr.put(10, 6, Grid.THORN)
		var te := Terrain.new()
		var hold := Node2D.new()
		hold.add_child(te)
		te.setup(gr, Regions.of(r), 5)
		await _shoot("cut", Vector2(14, 12) * 48.0, [hold])
		var grown := Image.load_from_file(out + "/cut.png")
		te.plants.visible = false
		await _shoot("cut", Vector2(14, 12) * 48.0, [hold])
		var bare := Image.load_from_file(out + "/cut.png")
		for c: Array in [["ground", 5, 5, 0, 0, 48, 48], ["top", 5, 4, 0, -24, 48, 72], ["under", 5, 7, 0, 0, 48, 72], ["side", 4, 5, -24, 0, 48, 48], ["plank", 10, 3, 0, 0, 48, 48], ["thorn", 10, 6, 0, 0, 48, 48]]:
			DirAccess.make_dir_recursive_absolute(out + "/tiles")
			(grown if c[0] == "top" else bare).get_region(Rect2i((c[1] * 48 + c[3]) * 2, (c[2] * 48 + c[4]) * 2, c[5] * 2, c[6] * 2)).save_png("%s/tiles/%s_%s.png" % [out, r, c[0]])
			count += 1
		_clear()
		var pal := Regions.of(r)
		var sky := ColorRect.new()
		sky.size = Vector2(1280, 720)
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/sky.gdshader")
		m.set_shader_parameter("top", pal.sky_top)
		m.set_shader_parameter("low", pal.sky_low)
		m.set_shader_parameter("fog", pal.fog)
		sky.material = m
		await _shoot("backdrops/%s_sky" % r, Vector2(1280, 720), [sky], 1, Callable(), 1.0)
		_clear()
		for i in 3:
			var l := Backdrop.Layer.new()
			l.index = i
			l.pal = pal
			l.span = 1280.0
			l.position = Vector2(0, 600)
			await _shoot("backdrops/%s_%s" % [r, ["near", "mid", "far"][i]], Vector2(1280, 900), [l], 1, Callable(), 1.0)
			_clear()
	var te2 := Terrain.new()
	te2.pal = Regions.of("asphodel")
	var one := _pen(Vector2.ZERO, func(_c: Node2D) -> void: pass)
	for part: String in ["crack", "weak"]:
		var gr := Grid.new()
		gr.w = 3
		gr.h = 3
		gr.cells = PackedByteArray()
		gr.cells.resize(9)
		for i in 9: gr.cells[i] = Grid.SOLID
		gr.put(1, 1, Grid.CRACK if part == "crack" else Grid.WEAK)
		var te := Terrain.new()
		var hold := Node2D.new()
		hold.position = Vector2(-48, -48)
		hold.add_child(te)
		var pal: Dictionary = Regions.of("asphodel").duplicate()
		pal.ink = Color(0, 0, 0, 0)
		te.setup(gr, pal, 5)
		await _shoot("tiles/" + part, Vector2(48, 48), [hold])
		_clear()
	one.free()
	te2.free()

	# Screens
	await _shoot("ui/petal", Vector2(48, 48), [_pen(Vector2(24, 24), func(c: Node2D) -> void: Prop.petal_icon(c, Vector2.ZERO, 0.92, Color("b28cff")))])
	_clear()
	await _shoot("ui/petal_empty", Vector2(48, 48), [_pen(Vector2(24, 24), func(c: Node2D) -> void: Prop.petal_icon(c, Vector2.ZERO, 0.8, Color("2b2446")))])
	_clear()
	await _shoot("ui/obol", Vector2(32, 32), [_pen(Vector2(16, 16), func(c: Node2D) -> void: Ink.blob(c, Ink.oval(Vector2.ZERO, 7, 7, 0, 16), Color("e8c66a"), Foe.LINE, 1.6))])
	_clear()
	await _shoot("ui/panel", Vector2(48, 48), [_pen(Vector2.ZERO, func(c: Node2D) -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = main.ui.PANEL
		sb.set_corner_radius_all(10)
		sb.set_border_width_all(2)
		sb.border_color = Color(main.ui.GOLD, 0.55)
		c.draw_style_box(sb, Rect2(0, 0, 48, 48)))])
	_clear()
	await _shoot("ui/logo", Vector2(800, 200), [_pen(Vector2.ZERO, func(c: Node2D) -> void: c.draw_string(main.ui.title_font, Vector2(0, 172), "Bloom Below", HORIZONTAL_ALIGNMENT_CENTER, 800, 92, main.ui.PALE))])
	_clear()

	# Hyacinth, last, because he has to leave the game for it
	var pl: Player = main.player
	pl.glow_node.visible = false
	pl.visible = true
	pl.dead = false
	pl.inv_t = 0.0
	pl.position = _feet(Art.HERO_BOX)
	pl.m.pos = Vector2.ZERO
	pl.m.face = 1
	for pose: String in Art.POSES:
		pl.resting = pose == "rest"
		pl.hurt_t = 0.1 if pose == "hurt" else 0.0
		pl.m.dash_t = 0.1 if pose == "dash" else 0.0
		pl.m.slam_t = -1.0 if pose == "slam" else 0.0
		pl.focusing = pose == "heal"
		pl.m.wall = 1 if pose == "cling" else 0
		pl.m.grounded = not pose in ["jump", "fall", "cling", "dash", "slam", "attack_down"]
		pl.m.vel = Vector2(300 if pose == "run" else 0, -300 if pose == "jump" else (300 if pose in ["fall", "cling", "slam"] else 0))
		pl.atk_dir = Vector2.UP if pose == "attack_up" else (Vector2.DOWN if pose == "attack_down" else Vector2.RIGHT)
		pl.atk_cd = 0.0
		pl.atk_t = 0.0
		pl.t = 1.0
		pl.run_phase = 0.0
		pl.cloak.clear()
		for i in 6: pl.cloak.append(Vector2(-5 - i * (7.0 if pose in ["run", "dash"] else 2.0), -46 + i * (3.0 if pose in ["run", "dash"] else 6.5)))
		if pl.pose() != pose and not pose.begins_with("attack"): print("pose ", pose, " came out as ", pl.pose())
		var n := 8 if pose == "run" else (3 if pose.begins_with("attack") else 1)
		await _shoot("hyacinth/" + pose, Art.HERO_BOX, [pl], n, func(i: int) -> void:
			if pose == "run": pl.run_phase = TAU * i / 8.0
			if pose.begins_with("attack"):
				pl.atk_cd = pl.ATK_CD * (1.0 - 0.55 * i / 3.0)
				pl.atk_t = pl.ATK_ACTIVE * maxf(0.0, 1.0 - i / 2.0))
	DirAccess.remove_absolute(out + "/cut.png")
	print(count, " templates")
	get_tree().quit()
