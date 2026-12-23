class_name Main
extends Node3D
## Runs a farm: input, the player's Acolyte, their queue of jobs, helpers and the clock.
## All rules live in State; this only asks State to do things and shows what came back.

const REACH := 1.45
const SPEED := 4.2
const SOLID := .28

var s: State
var world := World.new()
var sky := Sky3.new()
var hud: Hud
var cam := Camera3D.new()
var me: Folk
var pos := Vector2.ZERO        # the Acolyte, in tiles
var yaw := 0.0
var zoom := 13.0
var held := 0                  # hotbar slot
var hover := Vector2i(-1, -1)
var cursor := Node3D.new()
var marks := MultiMeshInstance3D.new()
var jobs: Array = []           # {"c": cell, "slot": n, "id": item, "go": Callable or null}
var path: Array[Vector2] = []
var painting := false
var _painted := {}
var busy := 0.0
var astar := AStarGrid2D.new()
var men: Array = []            # Folk of the Sown Men
var tool_nodes := {}
var lantern := OmniLight3D.new()
var paused_by_test := false

func _ready() -> void:
	Prefs.load_once()
	if s == null: s = Prefs.load_game(Prefs.slot)
	if s == null: s = State.fresh()
	add_child(Sfx.new())
	add_child(sky)
	add_child(world)
	world.setup(s)
	cam.fov = 38
	add_child(cam)
	me = Folk.make("acolyte")
	me.scale = Vector3.ONE * 1.15
	add_child(me)
	_make_tools()
	lantern.light_color = Color("ffd9a0")
	lantern.omni_range = 5.5
	lantern.light_specular = 0
	add_child(lantern)
	_make_cursor()
	arrive(false)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Hud.new()
	hud.main = self
	layer.add_child(hud)
	select(0)
	get_tree().auto_accept_quit = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Prefs.save_game(s)
		get_tree().quit()


# ---------- places ----------

func arrive(rebuild := true) -> void:
	## Puts the Acolyte at the door of whichever area State says we're in.
	if rebuild: world.rebuild()
	var m := s.map()
	pos = Vector2(m.start) + Vector2(.5, .5)
	jobs.clear()
	path.clear()
	astar.region = Rect2i(0, 0, m.w, m.h)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for y in m.h:
		for x in m.w: astar.set_point_solid(Vector2i(x, y), m.blocked(Vector2i(x, y)))
	_men()
	if Sfx.current: Sfx.current.mode = "under" if s.here == "under" else Data.SEASONS[s.season()]
	_place_camera(1.0)

func changed(c: Vector2i) -> void:
	if s.map().inside(c): astar.set_point_solid(c, s.map().blocked(c))
	world.refresh()


# ---------- the Acolyte ----------

func _make_tools() -> void:
	var arm: Node3D = me.limbs.get("arm_right")
	if arm == null: return
	var wood := Art.mat("", Color("8a5a33"))
	var bronze := Art.mat("", Color("d39a44"))
	var steel := Art.mat("", Color("c3cdd4"))
	for t in ["hoe", "axe", "sickle", "jug", "bag"]:
		var n := Node3D.new()
		arm.add_child(n)
		n.position = Vector3(0, -.156, 0)
		tool_nodes[t] = n
		if t in ["hoe", "axe"]: Art.box(n, Vector3(.032, .032, .4), Vector3(0, 0, -.13), wood)
	Art.box(tool_nodes.hoe, Vector3(.13, .15, .03), Vector3(0, -.07, -.32), bronze, Vector3(-20, 0, 0))
	Art.box(tool_nodes.axe, Vector3(.03, .17, .12), Vector3(0, -.07, -.27), bronze)
	Art.box(tool_nodes.sickle, Vector3(.035, .035, .14), Vector3(0, 0, -.06), wood)
	for i in 5: Art.box(tool_nodes.sickle, Vector3(.02, .04, .09), Vector3(0, -.02 - sin(i * .7) * .1, -.15 - i * .035), steel, Vector3(i * 38 - 40, 0, 0))
	Art.box(tool_nodes.jug, Vector3(.17, .2, .17), Vector3(0, -.06, -.1), Art.mat("", Color("c4693a")))
	Art.box(tool_nodes.jug, Vector3(.08, .08, .08), Vector3(0, .07, -.1), Art.mat("", Color("a8552c")))
	Art.box(tool_nodes.jug, Vector3(.175, .04, .175), Vector3(0, -.04, -.1), Art.mat("", Color("2b1b12")))
	Art.box(tool_nodes.bag, Vector3(.13, .13, .13), Vector3(0, -.05, -.06), Art.mat("", Color("cbb083")))

func select(i: int) -> void:
	held = posmod(i, Data.HOTBAR)
	var id: String = Data.base(s.slots[held].id) if s.slots[held] else ""
	for t in tool_nodes: tool_nodes[t].visible = t == id or (t == "bag" and id != "" and not Data.TOOLS.has(id))
	for part in ["pick_handle_m", "pick_head_m"]:
		if me.limbs.has(part): me.limbs[part].visible = id == "pick"
	if hud: hud.refresh_bar()

func cell() -> Vector2i: return Vector2i(floori(pos.x), floori(pos.y))

func _move(delta: float) -> void:
	var v := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if Input.is_physical_key_pressed(KEY_A): v.x -= 1
	if Input.is_physical_key_pressed(KEY_D): v.x += 1
	if Input.is_physical_key_pressed(KEY_W): v.y -= 1
	if Input.is_physical_key_pressed(KEY_S): v.y += 1
	if v.length() > .1:
		jobs.clear()
		path.clear()
		v = v.limit_length(1).rotated(-yaw)
		_step(v * SPEED * delta)
		me.walking = true
		me.turn_to(v, delta * 14)
		return
	me.walking = false
	if busy > 0: return
	if path:
		var d := path[0] - pos
		if d.length() < SPEED * delta * 1.2: pos = path.pop_front()
		else: pos += d.normalized() * SPEED * delta
		me.walking = true
		me.turn_to(d, delta * 14)
		return
	_next_job()

func _step(d: Vector2) -> void:
	## Slides along walls: each axis is tried by itself.
	for a in [Vector2(d.x, 0), Vector2(0, d.y)]:
		var p: Vector2 = pos + a
		var free := true
		for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var q: Vector2 = p + k * SOLID
			var qc := Vector2i(floori(q.x), floori(q.y))
			if s.map().blocked(qc) and not s.map().blocked(cell()): free = false
		if free: pos = p

func _near(c: Vector2i) -> bool: return (Vector2(c) + Vector2(.5, .5) - pos).length() <= REACH

func _walk_to(c: Vector2i) -> bool:
	## A path to the closest open tile beside c (or c itself). False if there's no way.
	var best: Array[Vector2i] = []
	var score := INF
	for y in range(-1, 2):
		for x in range(-1, 2):
			var t := c + Vector2i(x, y)
			if not astar.is_in_boundsv(t) or astar.is_point_solid(t): continue
			if x and y and (astar.is_point_solid(c + Vector2i(x, 0)) and astar.is_point_solid(c + Vector2i(0, y))): continue
			var est := (Vector2(t) + Vector2(.5, .5) - pos).length() + (.4 if x and y else 0.0) + (.6 if t == c else 0.0)
			if est < score:
				var p := astar.get_id_path(cell(), t)
				if p.is_empty() and t != cell(): continue
				score = est
				best = p
	if score == INF: return false
	path.clear()
	for i in range(1, best.size()): path.append(Vector2(best[i]) + Vector2(.5, .5))
	return true

func _next_job() -> void:
	while jobs:
		var j: Dictionary = jobs[0]
		if j.has("go"):
			if _near_thing(j.c):
				jobs.pop_front()
				me.turn_to(Vector2(j.c) + Vector2(.5, .5) - pos)
				j.go.call()
				return
			if j.get("tried", false) or not _walk_to(j.c):
				jobs.pop_front()
				hud.toast("Your Acolyte can't get there.")
				return
			j["tried"] = true
			return
		var st = s.slots[j.slot]
		if st == null or st.id != j.id or not s.would_act(j.c, j.id):
			jobs.pop_front()
			continue
		if _near(j.c):
			_do(j)
			return
		if j.get("tried", 0) >= 2 or not _walk_to(j.c):
			jobs.pop_front()
			continue
		j["tried"] = j.get("tried", 0) + 1
		return
	_draw_marks()

func _near_thing(c: Vector2i) -> bool:
	return _near(c)

func _do(j: Dictionary) -> void:
	var had := s.map().soil.get(j.c)
	var r := s.use(j.c, j.slot)
	me.turn_to(Vector2(j.c) + Vector2(.5, .5) - pos)
	if not r.get("again", false) or not r.ok: jobs.pop_front()
	if not r.ok:
		jobs.clear()
		if r.msg: hud.toast(r.msg)
		if r.sfx: Sfx.play(r.sfx)
		_draw_marks()
		return
	var is_tool := Data.TOOLS.has(Data.base(j.id)) and not r.has("got")
	busy = .26 if is_tool else .14
	me.working = busy
	Sfx.play(r.sfx)
	if r.has("fx"): world.burst(world.center(j.c), r.fx)
	if r.get("again", false): world.bump(j.c)
	if r.msg: hud.toast(r.msg)
	if r.has("got"): hud.got(r.got, r.n, world.center(j.c))
	if r.get("sown", false): _men()
	changed(j.c)
	hud.refresh()
	_draw_marks()
	_tasks()

func _tasks() -> void:
	while true:
		var t := s.check_task()
		if t.is_empty(): break
		Sfx.play("task")
		hud.task_done(t)
		hud.refresh()


# ---------- pointing ----------

func _make_cursor() -> void:
	add_child(cursor)
	for i in 4:
		var a := i * PI / 2
		Art.box(cursor, Vector3(1.0, .03, .06), Vector3(sin(a) * .47, .04, cos(a) * .47), Art.glow(Color("fff0b0"), .6), Vector3(0, rad_to_deg(a), 0))
	var q := PlaneMesh.new()
	q.size = Vector2(.8, .8)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(1, .92, .55, .33)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material = mt
	marks.multimesh = MultiMesh.new()
	marks.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	marks.multimesh.mesh = q
	marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(marks)

func _draw_marks() -> void:
	marks.multimesh.instance_count = jobs.size()
	for i in jobs.size(): marks.multimesh.set_instance_transform(i, Transform3D(Basis(), world.center(jobs[i].c) + Vector3(0, .03, 0)))

func _point(at: Vector2) -> Vector2i:
	var o := cam.project_ray_origin(at)
	var d := cam.project_ray_normal(at)
	if d.y > -.01: return Vector2i(-1, -1)
	var p := o - d * (o.y / d.y)
	return Vector2i(floori(p.x), floori(p.z))

func thing_at(c: Vector2i) -> Dictionary:
	var o = s.map().obj.get(c)
	return o if o != null and o.t in ["house", "hermes", "gate", "altar"] else {}

func _hover_thing(at: Vector2) -> Vector2i:
	## Tall things are clicked on their body, not only their floor: look a little behind the ground point.
	var c := _point(at)
	for back in 3:
		var p := Vector2(c) + Vector2(0, back).rotated(-yaw)
		var t := Vector2i(roundi(p.x), roundi(p.y))
		var th := thing_at(t)
		if th and back <= {"house": 2, "gate": 2, "hermes": 1, "altar": 1}[th.t]: return t
	return c

func click_cell(c: Vector2i, first: bool) -> void:
	## Left button on a tile. The first press can open things; dragging only paints work.
	var th := thing_at(c)
	if th:
		if first: visit(c)
		return
	var it = s.slots[held]
	if it == null or _painted.has(c): 
		if first and s.map().soil.has(c) and s.crop_ripe(s.map().soil[c]): pass
		else: return
	if first: jobs.clear(); path.clear()
	_painted[c] = true
	var o = s.map().obj.get(c)
	if o != null and o.t == "well" and it and it.id == "jug": pass
	if it and s.would_act(c, it.id):
		if first and it.id != "jug" or s.map().at(c) != FarmMap.WATER or first:
			jobs.append({"c": c, "slot": held, "id": it.id})
	elif first and it and Data.eat_energy(it.id) and _near(c): _eat()
	_draw_marks()

func visit(c: Vector2i) -> void:
	var th := thing_at(c)
	if th.is_empty(): return
	jobs.clear()
	path.clear()
	jobs.append({"c": c, "go": _open.bind(th)})

func _open(th: Dictionary) -> void:
	match th.t:
		"house": hud.ask_sleep()
		"hermes": hud.open_hermes()
		"altar": hud.open_altar(th.god)
		"gate":
			var r := s.travel()
			Sfx.play(r.sfx)
			if r.ok:
				hud.fade(func():
					arrive()
					hud.banner(r.msg)
					_tasks())
			else: hud.toast(r.msg)

func _eat() -> void:
	var r := s.eat(held)
	if r.msg: hud.toast(r.msg)
	if r.sfx: Sfx.play(r.sfx)
	hud.refresh()

func _unhandled_input(e: InputEvent) -> void:
	if hud.is_open(): return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			painting = e.pressed
			_painted.clear()
			if e.pressed: click_cell(_hover_thing(e.position), true)
		elif e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			var c := _hover_thing(e.position)
			if thing_at(c): visit(c)
			elif jobs or path:
				jobs.clear()
				path.clear()
				_draw_marks()
			elif s.slots[held] and Data.eat_energy(s.slots[held].id): _eat()
			elif s.map().inside(c): _walk_to(c)
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var d := -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
			if e.shift_pressed or e.ctrl_pressed: zoom = clampf(zoom + d, 7, 22)
			else: select(held + d)
	elif e is InputEventMouseMotion and painting:
		var c := _point(e.position)
		if c != hover: click_cell(c, false)
	elif e is InputEventKey and e.pressed:
		var k: int = e.physical_keycode
		if k >= KEY_0 and k <= KEY_9: select(9 if k == KEY_0 else k - KEY_1)
		elif k == KEY_F and not e.echo: _use_nearby()
		elif k in [KEY_EQUAL, KEY_KP_ADD]: zoom = clampf(zoom - 1, 7, 22)
		elif k in [KEY_MINUS, KEY_KP_SUBTRACT]: zoom = clampf(zoom + 1, 7, 22)

func _use_nearby() -> void:
	## F: open the closest thing in reach, or eat what's in hand.
	var best := Vector2i(-1, -1)
	var d := 2.2
	for c in s.map().obj:
		if thing_at(c) and (Vector2(c) + Vector2(.5, .5) - pos).length() < d:
			d = (Vector2(c) + Vector2(.5, .5) - pos).length()
			best = c
	if best.x >= 0: visit(best)
	elif s.slots[held] and Data.eat_energy(s.slots[held].id): _eat()


# ---------- every frame ----------

func _process(delta: float) -> void:
	busy = maxf(0, busy - delta)
	if not hud.is_open():
		_move(delta)
		if not paused_by_test and s.tick(delta / Data.SECONDS_PER_MINUTE * Prefs.day_speed): sleep_now(true)
		if Input.is_physical_key_pressed(KEY_Q): yaw += delta * 1.8
		if Input.is_physical_key_pressed(KEY_E): yaw -= delta * 1.8
		hover = _hover_thing(get_viewport().get_mouse_position())
	else: me.walking = false
	me.position = Vector3(pos.x, 0, pos.y)
	_place_camera(delta * 7)
	sky.set_time(s.minute, s.weather, s.here)
	sky.rain.position = Vector3(pos.x, 9, pos.y)
	for l in world.lamps: l.light_energy = sky.night * 1.6
	lantern.position = me.position + Vector3(0, 1.6, .3)
	lantern.light_energy = sky.night * .9
	cursor.visible = s.map().inside(hover) and not hud.is_open()
	cursor.position = world.center(hover)
	var it = s.slots[held]
	var useful: bool = not thing_at(hover).is_empty() or (it != null and s.would_act(hover, it.id))
	cursor.scale = Vector3.ONE * (1.0 if useful else .55)
	_men_walk(delta)
	hud.tick()

func _place_camera(k: float) -> void:
	var at := Vector3(pos.x, .4, pos.y)
	var want := at + Vector3(sin(yaw) * .72, .95, cos(yaw) * .72) * zoom
	cam.position = cam.position.lerp(want, minf(1, k)) if k < 1 else want
	cam.look_at(cam.position - Vector3(sin(yaw) * .72, .95, cos(yaw) * .72))
	world.set_yaw(yaw)

func sleep_now(fainted := false) -> void:
	if hud.is_open() and fainted: return
	jobs.clear()
	path.clear()
	var r := s.sleep(fainted)
	Prefs.save_game(s)
	hud.fade(func():
		arrive()
		hud.morning(r)
		_tasks()
		hud.refresh())


# ---------- Sown Men ----------

func _men() -> void:
	for f in men: f.node.queue_free()
	men.clear()
	if s.here != "farm": return
	for i in s.sown.size():
		var f := Folk.make("sown")
		add_child(f)
		var m := {"node": f, "pos": Vector2(s.map().start) + Vector2(2.5 + i, 2.5), "path": [], "wait": randf() * 3}
		f.position = Vector3(m.pos.x, 0, m.pos.y)
		men.append(m)

func _men_walk(delta: float) -> void:
	for m in men:
		var f: Folk = m.node
		f.walking = false
		if m.path:
			var d: Vector2 = m.path[0] - m.pos
			if d.length() < delta * 3: m.pos = m.path.pop_front()
			else: m.pos += d.normalized() * delta * 1.8
			f.walking = true
			f.turn_to(d, delta * 10)
			if m.path.is_empty():
				f.working = 1.2
				m.wait = randf_range(2, 6)
		else:
			m.wait -= delta
			if m.wait <= 0:
				m.wait = 3
				var goals: Array = s.map().soil.keys()
				var c := Vector2i(floori(m.pos.x), floori(m.pos.y))
				var g: Vector2i = goals[randi() % goals.size()] if goals else c + Vector2i(randi_range(-4, 4), randi_range(-4, 4))
				if astar.is_in_boundsv(g) and astar.is_in_boundsv(c) and not astar.is_point_solid(g):
					for q in astar.get_id_path(c, g): m.path.append(Vector2(q) + Vector2(.5, .5))
		f.position = Vector3(m.pos.x, 0, m.pos.y)
