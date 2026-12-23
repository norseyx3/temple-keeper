extends Node2D
## Runs the game: rooms, camera, fights, deaths and rest.

const T := Grid.T
const VIEW := Vector2(1280, 720)

var room := {}
var room_id := ""
var grid: Grid
var pal: Dictionary = Regions.of("asphodel")
var player: Player
var terrain: Terrain
var backdrop: Backdrop
var fx: Fx
var actors: Node2D
var over: Node2D             # in front of the ground
var shots_node: Node2D
var cam: Camera2D
var ui: UI
var foes: Array[Foe] = []
var props: Array[Prop] = []
var shots: Array[Dictionary] = []
var waves: Array[Dictionary] = []
var coins: Array[Dictionary] = []
var puddles: Array[Dictionary] = []
var strokes: Array[Dictionary] = []   # lines that warn, then cut
var boss: Foe
var arena := Rect2()
var fighting := false
var playing := false
var stop_t := 0.0            # hit-stop
var shake_v := 0.0
var cam_pos := Vector2.ZERO
var look := 0.0
var look_hold := 0.0
var fade := 1.0
var fade_to := 0.0
var fade_speed := 3.0
var busy := false            # changing rooms or dying
var near: Prop
var fallen := {}             # foes beaten since the last rest
var clock := 0.0
var winds: Array[Vector3i] = []   # columns of rising air: tile x, top, bottom
var wind_show := 0.0       # the sideways wind of a fight, for drawing
var murk := 0.0            # how far the river has covered the screen
var on_drum := false        # the last blow landed on a drum, which throws you high
var slow := 1.0


func _ready() -> void:
	randomize()
	World.load_all()
	backdrop = Backdrop.new()
	add_child(backdrop)
	actors = Node2D.new()
	add_child(actors)
	terrain = Terrain.new()
	terrain.z_index = 3
	add_child(terrain)
	player = Player.new()
	player.main = self
	add_child(player)
	shots_node = Node2D.new()
	shots_node.z_index = 6
	shots_node.draw.connect(_draw_shots)
	add_child(shots_node)
	fx = Fx.new()
	fx.z_index = 7
	add_child(fx)
	over = Node2D.new()
	over.z_index = 8
	add_child(over)
	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()
	ui = UI.new()
	ui.main = self
	add_child(ui)
	player.visible = false
	enter_room(G.START_ROOM, Vector2(9, 13))
	ui.open_title()
	Sfx.music("title")


func start_game(from_save: bool) -> void:
	if not (from_save and G.load_game()):
		G.fresh()
	fallen = {}
	playing = true
	player.visible = true
	player.dead = false
	var new_game := not G.flag("begun")
	wake_at_bench()
	if new_game:
		G.set_flag("begun")
		player.locked = true
		player.resting = true
		await get_tree().create_timer(1.6).timeout
		ui.talk("hyacinth", [
			"Hyacinth: ...the sun was in my eyes. He called out. Then...",
			"Hyacinth: He had such warm hands. What was his name?",
			"Hyacinth: No. No, I know this. I know this."], func() -> void:
				player.locked = false
				player.resting = false)


## Benches Hyacinth can go to by the roots, from any other bench.
func benches() -> Array[String]:
	var out: Array[String] = []
	for id: String in World.rooms:
		if G.visited.has(id) and _bench_in(id).x >= 0:
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool: return World.rooms[a].x < World.rooms[b].x)
	return out


func _bench_in(id: String) -> Vector2:
	for th: Dictionary in World.rooms[id].things:
		if th.k == "bench":
			return Vector2(th.x, th.y)
	return Vector2(-1, -1)


## The last conversation is over: up through the water, and the pages.
func finale() -> void:
	player.locked = true
	G.set_flag("ended")
	G.save_game()
	Sfx.play("power")
	fx.burst(player.m.pos + Vector2(0, -30), 90, 520, Color("ffd98a"), 1, 8, 2.0, -120)
	fx.ring(player.m.pos + Vector2(0, -30), 420, Color("fff1d6"), 1.4)
	ui.white = 1.0
	await get_tree().create_timer(1.6).timeout
	ui.white = 1.0
	ui.end_page = 0
	ui.set_mode("ending")


func after_ending() -> void:
	player.locked = false
	playing = false
	player.visible = false
	enter_room(G.START_ROOM, Vector2(9, 13))
	Sfx.music("title")
	ui.open_title()


## A hint about something not yet found, in a room already seen if there is one.
func rumour() -> String:
	var seen: Array[String] = []
	var far: Array[String] = []
	const WHAT := {"petal": "a torn petal", "charm": "a keepsake some lover left", "notch": "a loop of red thread", "fragment": "a scrap of a poem"}
	for id: String in World.rooms:
		for th: Dictionary in World.rooms[id].things:
			if not WHAT.has(th.k) or G.flag("%s:%s:%s:%d:%d" % [id, th.k, th.v, int(th.x), int(th.y)]):
				continue
			var line := "There's %s in %s, or I'm no child of Hermes." % [WHAT[th.k], World.rooms[id].name]
			if G.visited.has(id): seen.append(line)
			else: far.append(line)
	if not seen.is_empty(): return seen.pick_random()
	if not far.is_empty(): return far.pick_random()
	return "Truly? You've found the lot. I ought to be buying from you."


func travel(id: String) -> void:
	if busy or not player.resting or id == room_id:
		return
	busy = true
	fade_to = 1.0
	fade_speed = 2.4
	Sfx.play("secret", 0.7, 0.7)
	fx.burst(player.m.pos + Vector2(0, -20), 40, 260, Color("a98bff"), 1, 7, 1.0, 200)
	await get_tree().create_timer(0.55).timeout
	G.bench_room = id
	G.bench_pos = _bench_in(id)
	wake_at_bench()
	player.resting = true
	player.locked = true
	busy = false
	fx.burst(player.m.pos + Vector2(0, -10), 40, 300, Color("a98bff"), 1, 7, 1.0, -100)
	G.save_game()


func wake_at_bench() -> void:
	jar_used = false
	G.hp = G.max_hp
	var id := G.bench_room if World.rooms.has(G.bench_room) else G.START_ROOM
	var at := G.bench_pos
	if at.x < 0:
		at = Vector2(9, 13)
	enter_room(id, at)
	fade = 1.0
	fade_to = 0.0
	fade_speed = 1.4


## Loads a room. at = the tile the player's feet stand in.
func enter_room(id: String, at: Vector2) -> void:
	room = World.rooms[id]
	room_id = id
	grid = World.make_grid(id)
	pal = Regions.of(room.region)
	G.bare = room.region == "kur"
	for n in actors.get_children():
		n.queue_free()
	foes.clear()
	props.clear()
	shots.clear()
	waves.clear()
	coins.clear()
	strokes.clear()
	fx.bits.clear()
	boss = null
	fighting = false
	near = null
	ui.boss = null
	for y in grid.h:
		for x in grid.w:
			var c := grid.at(x, y)
			if (c == Grid.CRACK or c == Grid.WEAK) and G.flag("open:%s:%d:%d" % [id, x, y]):
				grid.put(x, y, Grid.EMPTY)
	winds.clear()
	wind_show = 0.0
	murk = 0.0
	player.m.wind = 0.0
	for x in grid.w:
		for y in grid.h:
			if grid.at(x, y) == Grid.WIND and (y == 0 or grid.at(x, y - 1) != Grid.WIND):
				var y1 := y
				while y1 + 1 < grid.h and grid.at(x, y1 + 1) == Grid.WIND: y1 += 1
				winds.append(Vector3i(x, y, y1))
	terrain.setup(grid, pal, hash(id) & 1023)
	backdrop.setup(pal, Vector2(grid.w, grid.h) * T, over)
	for th: Dictionary in room.things:
		_place(th, _uid(th))
	if G.lost_obols > 0 and G.lost_room == id:
		_prop("bloom", "", G.lost_pos, "")
	player.place(Vector2((at.x + 0.5) * T, (at.y + 1) * T))
	cam_pos = _cam_goal()
	_move_cam(0.0)
	var was: bool = G.visited.has(id)
	G.visited[id] = true
	if playing:
		Sfx.music(pal.music)
		if not was and not G.flag("seen_region:" + room.region):
			G.set_flag("seen_region:" + room.region)
			ui.region_card(pal.name)


## A name for a thing that stays the same when rooms gain or lose others,
## so old saves still know what was taken.
func _uid(th: Dictionary) -> String:
	return "%s:%s:%s:%d:%d" % [room_id, th.k, th.v, int(th.x), int(th.y)]


func _place(th: Dictionary, uid: String) -> void:
	if not song.is_empty() and th.k != "boss":
		return
	var p := Vector2((float(th.x) + 0.5) * T, (float(th.y) + 1) * T)
	if th.get("if", "") != "" and not G.flag(th["if"]):
		return
	if th.get("unless", "") != "" and G.flag(th["unless"]):
		return
	match String(th.k):
		"foe":
			if fallen.has(uid):
				return
			_foe(th.v, p, uid)
		"boss":
			arena = Rect2(float(th.ax) * T, float(th.ay) * T, float(th.aw) * T, float(th.ah) * T)
			if song.is_empty() and G.flag("boss_" + String(th.v)):
				return
			boss = _make_boss(th.v)
			boss.main = self
			boss.grid = grid
			boss.setup(th.v, p)
			actors.add_child(boss)
			foes.append(boss)
		_:
			if G.flag(uid) or (String(th.k) == "power" and G.flag("power:" + String(th.v))):
				return
			_prop(th.k, th.get("v", ""), p, uid)


func _make_boss(id: String) -> Foe:
	match id:
		"monychus": return BossMonychus.new()
		"inspector": return BossInspector.new()
		"scholiast": return BossScholiast.new()
		"macuil": return BossMacuil.new()
		"zephyrus": return BossZephyrus.new()
		"lethe": return BossLethe.new()
		"namtar": return BossNamtar.new()
	return Foe.new()


func _foe(k: String, p: Vector2, uid := "") -> Foe:
	var f := Foe.new()
	f.main = self
	f.grid = grid
	f.uid = uid
	f.setup(k, p)
	actors.add_child(f)
	foes.append(f)
	return f


func _prop(k: String, a: String, p: Vector2, uid: String) -> Prop:
	var o := Prop.new()
	o.main = self
	o.setup(k, a, p, uid)
	actors.add_child(o)
	props.append(o)
	return o


# ---- Every frame -------------------------------------------------------------

func _physics_process(dt: float) -> void:
	clock += dt
	fade = move_toward(fade, fade_to, dt * fade_speed)
	ui.tick(dt)
	if ui.paused():
		return
	if stop_t > 0.0:
		stop_t -= dt
		return
	if playing:
		G.play_time += dt
		player.tick(dt, grid)
		if not busy:
			_leave_check()
	for f in foes.duplicate():
		if is_instance_valid(f) and not f.dead:
			f.tick(dt)
	foes = foes.filter(func(f: Foe) -> bool: return not f.dead)
	for n in actors.get_children():
		if n is Foe and n.dead:
			n.queue_free()
	for o in props:
		o.tick(dt)
		if o.gone:
			o.queue_free()
	props = props.filter(func(o: Prop) -> bool: return not o.gone)
	_tick_shots(dt)
	_tick_coins(dt)
	fx.tick(dt)
	if not song.is_empty() and boss != null and boss.awake and boss.state != "fall":
		song.time += dt
	if playing:
		_boss_check()
		_find_near()
	_move_cam(dt)
	shots_node.queue_redraw()


func _process(dt: float) -> void:
	backdrop.tick(dt, cam.position)


func _cam_goal() -> Vector2:
	var g := player.m.pos + Vector2(player.m.face * 46.0, -80.0 + look)
	var size := Vector2(grid.w, grid.h) * T
	var r := Rect2(Vector2.ZERO, size)
	if fighting:
		r = arena
	var half := VIEW * 0.5
	for a in 2:
		if r.size[a] <= VIEW[a]:
			g[a] = r.get_center()[a]
		else:
			g[a] = clampf(g[a], r.position[a] + half[a], r.end[a] - half[a])
	return g


func _move_cam(dt: float) -> void:
	# Hold up or down while standing still to look around
	var want := 0.0
	if playing and player.m.grounded and not player.locked and absf(player.m.vel.x) < 5.0 and near == null:
		if Input.is_action_pressed("up"): want = -1.0
		elif Input.is_action_pressed("down"): want = 1.0
	look_hold = look_hold + dt if want != 0.0 else 0.0
	look = lerpf(look, want * 190.0 if look_hold > 0.55 else 0.0, minf(1.0, dt * 6.0))
	var goal := _cam_goal()
	cam_pos.x = lerpf(cam_pos.x, goal.x, minf(1.0, dt * 6.5))
	cam_pos.y = lerpf(cam_pos.y, goal.y, minf(1.0, dt * (9.0 if player.m.vel.y > 500 else 6.0)))
	shake_v = move_toward(shake_v, 0.0, dt * 26.0)
	var j := Vector2.ZERO
	if G.settings.shake:
		j = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_v
	cam.position = cam_pos + j


func shake(v: float) -> void:
	shake_v = maxf(shake_v, v)


func _leave_check() -> void:
	var p := player.m.pos
	var w := grid.w * T
	var h := grid.h * T
	var c := p + Vector2(0, -28)
	if c.x >= 0 and c.x < w and c.y >= 0 and c.y < h:
		return
	var gx := floori(c.x / T) + int(room.x)
	var gy := floori(c.y / T) + int(room.y)
	var to := World.room_at(gx, gy)
	if to == "" or to == room_id:
		# A hole in the world's edge should not exist; be safe about it.
		player.m.pos = Vector2(clampf(p.x, 14, w - 14), clampf(p.y, 56, h - 1))
		return
	_go(to, gx, gy, c)


func _go(to: String, gx: int, gy: int, c: Vector2) -> void:
	busy = true
	var dir := Vector2i(0, 0)
	if c.x < 0: dir.x = -1
	elif c.x >= grid.w * T: dir.x = 1
	elif c.y < 0: dir.y = -1
	else: dir.y = 1
	fade_to = 1.0
	fade_speed = 6.0
	player.auto_dir = dir.x
	player.auto_t = 0.35 if dir.x != 0 else 0.0
	var vel := player.m.vel
	var feet_y := player.m.pos.y + float(room.y) * T
	await get_tree().create_timer(0.2, true, true).timeout
	var r: Dictionary = World.rooms[to]
	enter_room(to, Vector2(gx - int(r.x), gy - int(r.y)))
	if dir.x != 0:
		player.m.pos.y = feet_y - float(r.y) * T
		player.m.vel = Vector2(0, minf(vel.y, 200.0))
		player.auto_dir = dir.x
		player.auto_t = 0.24
	elif dir.y > 0:
		player.m.pos.y = 56.0
		player.m.vel = Vector2(0, 300)
	else:
		player.m.pos.y = r.h * T - 4.0
		player.m.vel = Vector2(0, -900.0)
		player.m.air_dash = true
		player.m.air_jump = true
	player.safe = player.m.pos
	player.position = player.m.pos
	cam_pos = _cam_goal()
	_move_cam(0.0)
	fade = 1.0
	fade_to = 0.0
	fade_speed = 4.5
	busy = false


# ---- Fighting ----------------------------------------------------------------

## Hits everything in the box. Returns 1 if something living was hurt, plus 2 for
## anything else solid enough to bounce off.
func strike(box: Rect2, dmg: float, dir: Vector2, struck: Dictionary, pierce: bool) -> int:
	var got := 0
	for f in foes:
		if f.dead or struck.has(f) or not f.rect().intersects(box):
			continue
		struck[f] = true
		if f.hit(dmg, dir):
			got |= 1
			stop_t = maxf(stop_t, 0.045)
			shake(3.5)
		else:
			got |= 2
	for o in props:
		if not struck.has(o) and o.hit_rect().size != Vector2.ZERO and o.hit_rect().intersects(box):
			struck[o] = true
			if o.hit(dir):
				got |= 2
	for s in shots:
		if not s.kind in ["seal", "pen", "puddle", "lane", "twister", "surge"] and not struck.has(s.id) and box.grow(8).has_point(s.p):
			struck[s.id] = true
			if s.kind == "disc" and is_instance_valid(boss):
				# This time it goes the other way
				s.mine = true
				s.v = (boss.middle() - s.p).normalized() * 1050.0
				s.t = 0.0
				stop_t = maxf(stop_t, 0.08)
				fx.ring(s.p, 60, Color("ffe2a0"))
				Sfx.play("clink", 1.0, 0.8)
				got |= 2
				continue
			s.dead = true
			fx.burst(s.p, 6, 200, Color("ffe0a0"), 0, 4, 0.3)
			Sfx.play("clink", 0.4, 1.3)
			got |= 2
	# Walls that give way, and thorns to bounce on
	var x0 := floori(box.position.x / T)
	var x1 := floori(box.end.x / T)
	for cy in range(floori(box.position.y / T), floori(box.end.y / T) + 1):
		for cx in range(x0, x1 + 1):
			var c := grid.at(cx, cy)
			if c == Grid.WEAK and not struck.has("weak"):
				struck["weak"] = true
				_hit_weak(Vector2i(cx, cy))
				got |= 2
			elif c == Grid.THORN and dir == Vector2.DOWN and not pierce and not struck.has("thorn"):
				if box.intersects(Rect2(cx * T + 6, cy * T + 14, T - 12, T - 14)):
					struck["thorn"] = true
					Sfx.play("clink", 0.7, 1.15)
					got |= 2
	return got


var weak_hits := {}
var jar_used := false      # the golden jar saves you once between rests

func _hit_weak(c: Vector2i) -> void:
	# Find the whole patch, so it breaks together
	var patch: Array[Vector2i] = []
	var todo: Array[Vector2i] = [c]
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back()
		if q in patch or q.x < 0 or q.y < 0 or q.x >= grid.w or q.y >= grid.h or grid.at(q.x, q.y) != Grid.WEAK:
			continue
		patch.append(q)
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			todo.append(q + d)
	patch.sort()
	var key := "%s:%s" % [room_id, patch[0]]
	weak_hits[key] = int(weak_hits.get(key, 0)) + 1
	shake(3.0)
	Sfx.play("crack")
	for q in patch:
		fx.burst((Vector2(q) + Vector2(0.5, 0.5)) * T, 4, 200, pal.rim, 0, 5, 0.5)
	if weak_hits[key] >= 3:
		for q in patch:
			grid.put(q.x, q.y, Grid.EMPTY)
			G.set_flag("open:%s:%d:%d" % [room_id, q.x, q.y])
			fx.burst((Vector2(q) + Vector2(0.5, 0.5)) * T, 9, 340, (pal.ink as Color).lightened(0.2), 0, 9, 0.8)
		Sfx.play("shatter")
		Sfx.play("secret")
		terrain.redraw()


func floor_broke(cells: Array[Vector2i]) -> void:
	for q in cells:
		G.set_flag("open:%s:%d:%d" % [room_id, q.x, q.y])
		fx.burst((Vector2(q) + Vector2(0.5, 0.5)) * T, 9, 340, (pal.ink as Color).lightened(0.2), 0, 9, 0.8)
	Sfx.play("shatter")
	terrain.redraw()


func hurt_player(dmg: int) -> void:
	G.hp -= dmg
	if G.hp <= 0 and G.wears("jar") and not jar_used:
		jar_used = true
		G.hp = 1
		ui.say_small("The golden jar holds")
		fx.ring(player.m.pos + Vector2(0, -30), 150, Color("ffd98a"))
		Sfx.play("heal", 1.0, 0.7)
	if G.wears("stars") and G.hp > 0:
		var c := player.m.pos + Vector2(0, -30)
		for k in 10: fx.streak(c, Vector2.from_angle(TAU * k / 10), Color("fff6c8"), 150)
		fx.ring(c, 170, Color("c8d4ff"))
		strike(Rect2(c - Vector2(165, 130), Vector2(330, 260)), player.damage() * 2.0, Vector2.UP, {}, true)
	player.inv_t = 1.25 * (1.6 if G.wears("sleeve") else 1.0) * (1.7 if G.settings.gentle else 1.0)
	stop_t = 0.13
	shake(8.0)
	ui.hurt_flash = 1.0
	Sfx.play("hurt")
	fx.burst(player.m.pos + Vector2(0, -34), 14, 340, Color("c69bff"), 1, 6, 0.7)
	if G.hp <= 0:
		_die()


## Thorns and river water: lose a petal and go back to safe ground.
func hazard() -> void:
	if busy or player.dead:
		return
	G.hp -= 1
	ui.hurt_flash = 1.0
	shake(8.0)
	Sfx.play("hurt")
	fx.burst(player.m.pos + Vector2(0, -20), 16, 300, Color("c69bff"), 1, 6, 0.7)
	if G.hp <= 0:
		_die()
		return
	busy = true
	player.locked = true
	fade_to = 1.0
	fade_speed = 5.0
	await get_tree().create_timer(0.32).timeout
	player.m.stop()
	player.place(player.safe)
	player.inv_t = 1.2
	player.locked = false
	cam_pos = _cam_goal()
	fade_to = 0.0
	fade_speed = 4.0
	busy = false


func _die() -> void:
	if player.dead:
		return
	if not song.is_empty():
		player.dead = true
		Sfx.play("death")
		fx.burst(player.m.pos + Vector2(0, -34), 60, 420, Color("b58cff"), 1, 7, 1.8, -30)
		_end_song_soon()
		return
	player.dead = true
	busy = true
	G.deaths += 1
	Sfx.play("death")
	Sfx.music("")
	fx.burst(player.m.pos + Vector2(0, -34), 60, 420, Color("b58cff"), 1, 7, 1.8, -30)
	fx.ring(player.m.pos + Vector2(0, -34), 160, Color("e0c8ff"), 0.7)
	# What you carried stays where you fell; an older loss is gone for good.
	if G.obols > 0:
		G.lost_obols = G.obols
		G.obols = 0
		G.lost_room = room_id
		G.lost_pos = player.safe
	await get_tree().create_timer(1.5).timeout
	fade_to = 1.0
	fade_speed = 1.6
	await get_tree().create_timer(0.9).timeout
	fallen = {}
	G.memory = 0.0
	player.dead = false
	player.locked = false
	player.resting = false
	player.m.stop()
	busy = false
	wake_at_bench()
	G.save_game()


func foe_died(f: Foe) -> void:
	if f.uid != "":
		fallen[f.uid] = true
	stop_t = maxf(stop_t, 0.07)


func shoot(p: Vector2, v: Vector2, g: float, kind: String) -> void:
	shots.append({"p": p, "v": v, "g": g, "kind": kind, "t": 0.0, "dead": false, "id": randi()})


## A shock wave running along the floor.
func wave(p: Vector2, dir: int, speed: float) -> void:
	waves.append({"p": p, "d": dir, "v": speed, "t": 0.0})


## A great stone seal that hangs over a spot, then drops on it.
func seal(x: float, floor_y: float) -> void:
	x = clampf(x, arena.position.x + 60, arena.end.x - 60)
	shots.append({"p": Vector2(x, floor_y - 430), "v": Vector2.ZERO, "g": 0.0, "kind": "seal", "t": 0.0, "dead": false, "id": randi(), "floor": floor_y})
	Sfx.play("ready", 0.4, 0.7)


func _tick_seal(s: Dictionary, dt: float) -> void:
	if s.t < 0.68:
		return
	if s.p.y < s.floor:
		s.p.y = minf(s.floor, s.p.y + 1900.0 * dt)
		if Rect2(s.p.x - 42, s.p.y - 84, 84, 84).intersects(player.hurtbox()):
			player.hurt(1, s.p.x)
		if s.p.y >= s.floor:
			s.t = 10.0
			shake(8.0)
			Sfx.play("slam", 0.8, 1.1)
			fx.dust(s.p, 12, pal.rim)
	elif s.t > 10.35:
		s.dead = true
		fx.burst(s.p + Vector2(0, -40), 12, 260, Color("e8553f"), 0, 7, 0.5)


## A pen dropped from the ceiling.
func pen(x: float, floor_y: float) -> void:
	shots.append({"p": Vector2(clampf(x, arena.position.x + 30, arena.end.x - 30), floor_y - 560), "v": Vector2.ZERO, "g": 0.0, "kind": "pen", "t": 0.0, "dead": false, "id": randi(), "floor": floor_y})


## A discus the wind turns after you. Strike it and it goes back.
func disc_at(p: Vector2, v: Vector2) -> void:
	shots.append({"p": p, "v": v, "g": 0.0, "kind": "disc", "t": 0.0, "dead": false, "id": randi(), "mine": false})


func _tick_disc(s: Dictionary, dt: float) -> void:
	if s.mine:
		if not is_instance_valid(boss):
			s.dead = true
		elif boss.rect().grow(12).has_point(s.p):
			s.dead = true
			boss.hit(18.0, (s.v as Vector2).normalized())
			shake(7.0)
			stop_t = maxf(stop_t, 0.08)
		else:
			s.v = (boss.middle() - s.p).normalized() * 1050.0
	else:
		var to: Vector2 = player.m.pos + Vector2(0, -28) - s.p
		if s.t > 0.28 and s.t < 1.5:
			s.v = (s.v as Vector2).move_toward(to.normalized() * 620.0, 1700.0 * dt)
		if s.t > 0.1 and Rect2(s.p - Vector2(12, 12), Vector2(24, 24)).intersects(player.hurtbox()):
			player.hurt(1, s.p.x)
			s.dead = true
	s.p += s.v * dt
	if s.t > 5.0 or (s.t > 0.2 and grid.solid_px(s.p.x, s.p.y)):
		s.dead = true
		fx.burst(s.p, 8, 240, Color("ffd98a"), 0, 4, 0.4)
		Sfx.play("clink", 0.6)


## A wall of river water that crosses the whole floor. Jump it.
func surge(x: float, floor_y: float, v: float) -> void:
	shots.append({"p": Vector2(x, floor_y), "v": Vector2(v, 0), "g": 0.0, "kind": "surge", "t": 0.0, "dead": false, "id": randi()})


## A drop of river that drifts after you until it is struck or tires.
func mist(p: Vector2, v: Vector2) -> void:
	shots.append({"p": p, "v": v, "g": 0.0, "kind": "mist", "t": 0.0, "dead": false, "id": randi()})


func clear_shots() -> void:
	shots.clear()
	waves.clear()
	strokes.clear()


## A small whirlwind that walks along the floor.
func twister(x: float, floor_y: float, v: float) -> void:
	shots.append({"p": Vector2(x, floor_y), "v": Vector2(v, 0), "g": 0.0, "kind": "twister", "t": 0.0, "dead": false, "id": randi()})


## A strip of floor that glows, then bursts into flower and flame.
func lane(x: float, floor_y: float, w: float, wait: float, wet := false) -> void:
	shots.append({"p": Vector2(x, floor_y), "v": Vector2.ZERO, "g": 0.0, "kind": "lane", "t": 0.0, "dead": false, "id": randi(), "w": w, "wait": wait, "wet": wet})


func _tick_lane(s: Dictionary, dt: float) -> void:
	if s.t >= s.wait and s.t - dt < s.wait:
		Sfx.play("bloom", 0.7)
		shake(3.0)
		fx.burst(s.p + Vector2(0, -30), 7, 420, Color("ff5f8a") if not s.wet else Color("dff6fb"), 1 if not s.wet else 0, 7, 0.6, 500)
	if s.t >= s.wait and s.t < s.wait + 0.2 and Rect2(s.p.x - s.w * 0.5 + 8, s.p.y - 170, s.w - 16, 170).intersects(player.hurtbox()):
		player.hurt(1, s.p.x)
	if s.t > s.wait + 0.4:
		s.dead = true


## A line that shows thin first, then cuts.
func stroke(a: Vector2, b: Vector2, wait: float) -> void:
	strokes.append({"a": a, "b": b, "wait": wait, "t": 0.0, "hit": false})


func _tick_strokes(dt: float) -> void:
	for s in strokes:
		var before: bool = s.t < s.wait
		s.t += dt
		if before and s.t >= s.wait:
			Sfx.play("lunge", 0.6, 1.3)
			shake(3.0)
		if s.t >= s.wait and s.t < s.wait + 0.12 and not s.hit:
			var r := player.hurtbox().grow(5.0)
			var ab: Vector2 = s.b - s.a
			# Nearest point on the line to the middle of the player
			var f := clampf((r.get_center() - s.a).dot(ab) / ab.length_squared(), 0.0, 1.0)
			if r.has_point(s.a + ab * f):
				s.hit = true
				player.hurt(1, player.m.pos.x + player.m.face)
	strokes = strokes.filter(func(s: Dictionary) -> bool: return s.t < s.wait + 0.3)


func _tick_shots(dt: float) -> void:
	_tick_strokes(dt)
	var pl := player
	for s in shots:
		s.t += dt
		if s.kind == "seal":
			_tick_seal(s, dt)
			continue
		if s.kind == "disc":
			_tick_disc(s, dt)
			continue
		if s.kind == "surge":
			s.p += s.v * dt
			if Rect2(s.p.x - 24, s.p.y - 92, 48, 92).intersects(pl.hurtbox()):
				pl.hurt(1, s.p.x)
			if s.p.x < arena.position.x - 60 or s.p.x > arena.end.x + 60: s.dead = true
			continue
		if s.kind == "mist":
			var to: Vector2 = pl.m.pos + Vector2(0, -28) - s.p
			if s.t > 0.5: s.v = (s.v as Vector2).move_toward(to.normalized() * 215.0, 330.0 * dt)
			s.p += s.v * dt
			if s.t > 5.5:
				s.dead = true
				fx.burst(s.p, 5, 120, Color("dff6fb"), 0, 4, 0.4)
			elif Rect2(s.p - Vector2(11, 11), Vector2(22, 22)).intersects(pl.hurtbox()):
				pl.hurt(1, s.p.x)
				s.dead = true
			continue
		if s.kind == "twister":
			s.p += s.v * dt
			if s.t > 0.35 and Rect2(s.p.x - 20, s.p.y - 104, 40, 104).intersects(pl.hurtbox()):
				pl.hurt(1, s.p.x)
			if s.t > 7.0 or grid.solid_px(s.p.x + signf(s.v.x) * 24, s.p.y - 20): s.dead = true
			continue
		if s.kind == "lane":
			_tick_lane(s, dt)
			continue
		if s.kind == "pen":
			if s.t > 0.5 and s.p.y < s.floor:
				s.p.y = minf(s.floor, s.p.y + 1500.0 * dt)
				if Rect2(s.p.x - 9, s.p.y - 60, 18, 60).intersects(pl.hurtbox()):
					pl.hurt(1, s.p.x)
				if s.p.y >= s.floor:
					s.t = 10.0
					Sfx.play("clink", 0.4, 0.8)
			elif s.t > 10.5:
				s.dead = true
			continue
		if s.kind == "puddle":
			if s.t > 3.2:
				s.dead = true
			elif Rect2(s.p.x - 34, s.p.y - 12, 68, 14).intersects(Rect2(pl.m.pos.x - 10, pl.m.pos.y - 20, 20, 21)):
				pl.hurt(1, s.p.x)
			continue
		s.v.y += s.g * dt
		s.p += s.v * dt
		var r := 12.0
		if s.kind == "log": r = 22.0
		if s.kind == "cone": r = 15.0
		if s.kind == "blight": r = 11.0
		if grid.solid_px(s.p.x, s.p.y) and s.t > 0.08:
			s.dead = true
			fx.burst(s.p, 7, 200, Color("d8b070") if s.kind != "seed" else Color("c8f09a"), 0, 4, 0.4)
			if s.kind == "log": Sfx.play("clink", 0.5, 0.5)
			if s.kind == "ink" and s.v.y > 0.0:
				puddles.append({"p": Vector2(s.p.x, floorf(s.p.y / T) * T), "v": Vector2.ZERO, "g": 0.0, "kind": "puddle", "t": 0.0, "dead": false, "id": randi()})
		elif s.t > 8.0:
			s.dead = true
		elif Rect2(s.p - Vector2(r, r), Vector2(r, r) * 2).grow(-3).intersects(pl.hurtbox()):
			pl.hurt(1, s.p.x)
			s.dead = true
	shots = shots.filter(func(s: Dictionary) -> bool: return not s.dead)
	shots.append_array(puddles)
	puddles.clear()
	for w in waves:
		w.t += dt
		w.p.x += w.d * w.v * dt
		if int(w.t * 60) % 3 == 0:
			fx.dust(w.p, 1, pal.rim)
		if w.t > 0.14 and Rect2(w.p.x - 15, w.p.y - 34, 30, 34).intersects(pl.hurtbox()):
			pl.hurt(1, w.p.x - w.d * 10)
	waves = waves.filter(func(w: Dictionary) -> bool: return w.t < 2.2 and not grid.solid_px(w.p.x, w.p.y - 10) and grid.solid_px(w.p.x, w.p.y + 10))


func drop_obols(p: Vector2, n: int) -> void:
	if G.wears("fruit"):
		n = ceili(n * 1.4)
	while n > 0:
		var v := 5 if n >= 10 else 1
		n -= v
		coins.append({"p": p, "v": Vector2(randf_range(-170, 170), randf_range(-420, -180)), "n": v, "t": 0.0, "spin": randf() * 6})


func _tick_coins(dt: float) -> void:
	var c := player.m.pos + Vector2(0, -28)
	for q in coins:
		q.t += dt
		q.v.y += 1300.0 * dt
		var old: Vector2 = q.p
		q.p = grid.move_box(q.p + Vector2(0, 6), 5, 10, q.v * dt) - Vector2(0, 6)
		if grid.hit_y == 1:
			q.v = Vector2(q.v.x * 0.55, -q.v.y * 0.4 if q.v.y > 90 else 0.0)
		if grid.hit_x != 0:
			q.v.x *= -0.5
		if q.t > 0.35 and old.distance_to(c) < 46.0 and playing and not player.dead:
			q.t = 999.0
			G.obols += q.n
			Sfx.play("coin", 0.35, 1.0, 0.14)
	coins = coins.filter(func(q: Dictionary) -> bool: return q.t < 25.0)


func _draw_geyser(n: Node2D, s: Dictionary, hw: float) -> void:
	var p: Vector2 = s.p
	if s.t < s.wait:
		var k: float = s.t / s.wait
		Ink.blob(n, Ink.oval(p, hw * (0.4 + 0.6 * k), 7, 0.0, 20), Color(0.75, 0.95, 1.0, 0.35 + 0.5 * k))
		for q in 4:
			n.draw_circle(p + Vector2((q - 1.5) * hw * 0.4, -10.0 * k * (1 + q % 2) - 4), 3.0 + 3.0 * k, Color(0.87, 0.97, 1.0, k), true, -1.0, true)
		return
	var f: float = clampf((s.t - s.wait) / 0.4, 0.0, 1.0)
	var up := 185.0 * minf(1.0, f * 6.0) * (1.0 - f * f * 0.5)
	for q in 3:
		var w := hw * (1.0 - 0.27 * q)
		n.draw_colored_polygon(PackedVector2Array([p + Vector2(-w, 0), p + Vector2(-w * 0.55 + 4 * sin(s.t * 40 + q), -up * 0.8), p + Vector2(0, -up - 8), p + Vector2(w * 0.55 + 4 * cos(s.t * 40 + q), -up * 0.8), p + Vector2(w, 0)]), [Color(0.2, 0.5, 0.62, 0.8 * (1 - f)), Color(0.5, 0.8, 0.9, 0.8 * (1 - f)), Color(0.93, 1, 1, 0.9 * (1 - f))][q])


func _draw_lane(n: Node2D, s: Dictionary) -> void:
	var p: Vector2 = s.p
	var hw: float = s.w * 0.5 - 4.0
	if s.wet:
		_draw_geyser(n, s, hw)
		return
	if s.t < s.wait:
		var k: float = s.t / s.wait
		n.draw_rect(Rect2(p.x - hw, p.y - 170, hw * 2, 170), Color(1.0, 0.75, 0.3, 0.05 + 0.10 * k))
		n.draw_rect(Rect2(p.x - hw, p.y - 5, hw * 2, 9), Color(1.0, 0.82, 0.35, 0.5 + 0.5 * k))
		for q in 3:
			n.draw_circle(p + Vector2((q - 1) * hw * 0.62, -8), 3.0 + 6.0 * k, Color("ffd23f"), true, -1.0, true)
		return
	var f: float = clampf((s.t - s.wait) / 0.4, 0.0, 1.0)
	var up := 170.0 * minf(1.0, f * 6.0) * (1.0 - f * f * 0.6)
	for q in 5:
		var x := p.x + (q - 2) * hw * 0.4
		var top := up * (1.0 - 0.16 * absi(q - 2)) + 8.0 * sin(s.t * 40.0 + q)
		var c := Color("ff8a3a") if q % 2 else Color("ffd23f")
		n.draw_colored_polygon(PackedVector2Array([Vector2(x - hw * 0.26, p.y), Vector2(x, p.y - top), Vector2(x + hw * 0.26, p.y)]), Color(c, 0.85 * (1.0 - f)))
		for k in 5:
			var a: float = TAU * k / 5 + s.t * 5.0 + q
			n.draw_circle(Vector2(x, p.y - top * 0.8) + Vector2.from_angle(a) * 8.0, 5.0, Color(1.0, 0.37, 0.54, 1.0 - f), true, -1.0, true)


## F5: read the art folder again and write down what was found in it.
func reload_art() -> void:
	Art.reload()
	terrain.redraw()
	backdrop.setup(pal, Vector2(grid.w, grid.h) * T, over)
	if not DirAccess.dir_exists_absolute(Art.find_folder()):
		ui.say_small("There is no art folder beside the game")
		return
	var lines := Art.report()
	var bad := 0
	for l in lines:
		if not l.begins_with("ok"): bad += 1
	var f := FileAccess.open(Art.find_folder().path_join("_check.txt"), FileAccess.WRITE)
	if f:
		f.store_string("Bloom Below art check, %d pictures\n\n%s\n" % [lines.size(), "\n".join(lines)])
	ui.say_small("Art read again: %d fine%s" % [lines.size() - bad, ", %d to look at in art/_check.txt" % bad if bad else ""])


func _shot_from_file(n: Node2D, s: Dictionary) -> bool:
	if not Art.SHOTS.has(s.kind):
		return false
	var tex := Art.get_tex("shots/" + s.kind)
	if tex == null:
		return false
	var how: Array = Art.SHOTS[s.kind]
	var p: Vector2 = s.p
	var turn := 0.0
	var face := 1.0
	var tint := Color.WHITE
	if how[2]: turn = (s.v as Vector2).angle()
	match s.kind:
		"log": turn = s.t * 7.0
		"surge": face = signf(s.v.x)
		"pen":
			if s.t < 10.0: n.draw_line(p, Vector2(p.x, s.floor), Color(1.0, 0.4, 0.5, 0.4), 2.0)
			tint.a = minf(1.0, s.t * 4.0) if s.t < 10.0 else maxf(0.0, 1.0 - (s.t - 10.0) * 2.0)
		"seal":
			if s.t < 10.0:
				n.draw_line(p, Vector2(p.x, s.floor), Color(1.0, 0.45, 0.35, 0.25), 3.0)
				Ink.blob(n, Ink.oval(Vector2(p.x, s.floor), 46 * minf(1.0, s.t * 2.2), 7, 0.0, 20), Color(1.0, 0.35, 0.3, 0.5))
			if s.t < 0.68: p.x += sin(s.t * 50) * 2.0
	Art.put(n, tex, how[0], p, int(s.t * Art.FPS), face, not how[1], turn, tint)
	return true


func _draw_shots() -> void:
	var n := shots_node
	for c in winds:
		var x := (c.x + 0.5) * T
		var h := (c.z - c.y + 1) * T
		n.draw_rect(Rect2(c.x * T, c.y * T, T, h), Color(1, 1, 1, 0.09))
		for k in 6:
			var f := fposmod(clock * (0.5 + 0.12 * k) + Ink.h(c.x, k), 1.0)
			var y := (c.z + 1) * T - f * h
			var sx := x + (Ink.h(c.x, k, 3) - 0.5) * T
			var a := sin(f * PI) * 0.85
			var l := 46.0 + 40.0 * Ink.h(k, c.x, 8)
			n.draw_polyline(PackedVector2Array([Vector2(sx, minf(y + l, (c.z + 1) * T)), Vector2(sx + 4 * sin(clock * 5 + k), y + l * 0.5), Vector2(sx, y)]), Color(1, 1, 1, a), 2.6, true)
	if absf(wind_show) > 8.0:
		for k in 26:
			var f := fposmod(Ink.h(k, 1) + clock * (0.7 + 0.5 * Ink.h(k, 2)) * signf(wind_show), 1.0)
			var q := cam.position + Vector2((f - 0.5) * 1500.0, (Ink.h(k, 3) - 0.5) * 640.0 + 12 * sin(clock * 3 + k))
			n.draw_line(q, q + Vector2(120.0, 0), Color(1, 1, 1, 0.35 * minf(1.0, absf(wind_show) / 140.0)), 2.2, true)
	for w in waves:
		var k := minf(1.0, w.t * 8.0)
		var p: Vector2 = w.p
		var d := float(w.d)
		Ink.blob(n, Ink.smooth(PackedVector2Array([p + Vector2(-20 * d, 0), p + Vector2(-8 * d, -22 * k), p + Vector2(6 * d, -40 * k), p + Vector2(9 * d, -20 * k), p + Vector2(20 * d, 0)]), 1), Color("ffcf8a", 0.9), Foe.LINE, 2.0)
	for s in strokes:
		var on: bool = s.t >= s.wait
		if on:
			var k: float = 1.0 - (s.t - s.wait) / 0.3
			n.draw_line(s.a, s.b, Color("8f7be0", k), 26.0 * k + 2.0, true)
			n.draw_line(s.a, s.b, Color(0.07, 0.04, 0.14, k), 18.0 * k + 1.0, true)
		else:
			n.draw_line(s.a, s.b, Color(1.0, 0.35, 0.45, 0.35 + 0.4 * s.t / s.wait), 2.0 + 1.5 * s.t / s.wait, true)
	for s in shots:
		var p: Vector2 = s.p
		if _shot_from_file(n, s):
			continue
		match s.kind:
			"ink":
				Ink.blob(n, Ink.oval(p, 12, 12 + 5 * sin(s.t * 14), (s.v as Vector2).angle(), 16), Color("2a1f55"), Color("8f7be0"), 2.4)
			"puddle":
				var k: float = minf(1.0, s.t * 6.0) * minf(1.0, (3.2 - s.t) * 3.0)
				Ink.blob(n, Ink.oval(p + Vector2(0, -2), 38 * k + 1, 7, 0.0, 20), Color("2a1f55"), Color("8f7be0"), 2.2)
			"pen":
				if s.t < 10.0:
					n.draw_line(p, Vector2(p.x, s.floor), Color(1.0, 0.4, 0.5, 0.4), 2.0)
				var al: float = minf(1.0, s.t * 4.0) if s.t < 10.0 else 1.0 - (s.t - 10.0) * 2.0
				n.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -16), p + Vector2(-9, -44), p + Vector2(-6, -84), p + Vector2(5, -100), p + Vector2(9, -60)]), Color(0.85, 0.81, 0.95, al))
				n.draw_line(p + Vector2(1, -90), p + Vector2(0, -10), Color(0.35, 0.28, 0.5, al), 2.4, true)
				n.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -18), p, p + Vector2(4, -18)]), Color(0.8, 0.25, 0.32, al))
			"lane":
				_draw_lane(n, s)
			"disc":
				n.draw_line(p, p - (s.v as Vector2) * 0.07, Color(1.0, 0.85, 0.5, 0.45), 14.0, true)
				Figure.discus(n, p, 15, s.t * 16.0, 1.0)
			"surge":
				var d := signf(s.v.x)
				for q in 3:
					var h := 112.0 - q * 26.0
					var w := 62.0 - q * 12.0
					Ink.blob(n, Ink.smooth(PackedVector2Array([p + Vector2(-w * 1.5 * d, 0), p + Vector2(-w * 0.5 * d, -h * 0.55), p + Vector2(0, -h * 0.95), p + Vector2(w * 0.75 * d, -h + 6 * sin(s.t * 12)), p + Vector2(w * 0.55 * d, -h * 0.7), p + Vector2(w * 0.35 * d, -h * 0.35), p + Vector2(w * 0.6 * d, 0)]), 2), [Color("1d4a5e"), Color("4f9db4"), Color("cdeef6")][q], Foe.LINE if q == 0 else Color(0, 0, 0, 0), 2.4)
			"mist":
				n.draw_circle(p, 21 + 2 * sin(s.t * 7), Color(0.8, 0.95, 1.0, 0.2), true, -1.0, true)
				Ink.blob(n, Ink.oval(p, 11, 13, 0.0, 16), Color("bfe6ee"), Color("1d4a5e"), 2.4)
				n.draw_circle(p + Vector2(-3, -4), 3, Color.WHITE, true, -1.0, true)
			"twister":
				var k: float = minf(1.0, s.t / 0.35)
				for q in 9:
					var y := p.y - 8.0 - q * 13.0 * k
					var w := (9.0 + q * 4.6) * k
					var ox := sin(s.t * 13.0 + q * 0.8) * 6.0
					n.draw_arc(Vector2(p.x + ox, y), w, s.t * 15.0 + q, s.t * 15.0 + q + 4.3, 14, Color(0.93, 0.98, 1.0, 0.9 - 0.05 * q), 4.0, true)
			"blight":
				n.draw_circle(p, 17 + 2 * sin(s.t * 9), Color(0.79, 0.85, 0.35, 0.22), true, -1.0, true)
				n.draw_circle(p, 10.5, Foe.LINE, true, -1.0, true)
				n.draw_circle(p, 8.0, Color("c9d85a"), true, -1.0, true)
				n.draw_circle(p + Vector2(-2, -2), 3.4, Color("5f3a6a"), true, -1.0, true)
			"stone":
				Ink.blob(n, Ink.oval(p, 15, 6, 0.0, 18), Color("cfcac2"), Foe.LINE, 2.2)
				n.draw_line(p - Vector2(8, 0), p + Vector2(8, 0), Color("8a867e"), 2.0, true)
			"plume":
				var a: float = (s.v as Vector2).angle()
				Ink.blob(n, Ink.oval(p, 22, 6.5, a, 16), Color("eef8ff"), Foe.LINE, 2.0)
				n.draw_line(p - Vector2.from_angle(a) * 20, p + Vector2.from_angle(a) * 17, Color("7aa0b8"), 1.6, true)
			"petal":
				var a: float = (s.v as Vector2).angle()
				Ink.blob(n, Ink.oval(p, 15, 7.5, a, 14), Color("ff5f8a"), Foe.LINE, 2.0)
				n.draw_line(p - Vector2.from_angle(a) * 9, p + Vector2.from_angle(a) * 9, Color("ffe08a"), 2.0, true)
			"seed":
				n.draw_circle(p, 9, Foe.LINE, true, -1.0, true)
				n.draw_circle(p, 6.5, Color("d6ff9a"), true, -1.0, true)
			"ember":
				n.draw_circle(p, 15, Color(1.0, 0.5, 0.2, 0.25), true, -1.0, true)
				Ink.blob(n, PackedVector2Array([p + Vector2(0, -20), p + Vector2(7, -2), p + Vector2(0, 8), p + Vector2(-7, -2)]), Color("ffb84a"), Color("c23a2a"), 2.0)
			"edict":
				var d: Vector2 = (s.v as Vector2).normalized()
				var o := d.orthogonal()
				Ink.blob(n, PackedVector2Array([p - d * 17 - o * 6, p + d * 17 - o * 6, p + d * 17 + o * 6, p - d * 17 + o * 6]), Color("f3e3bd"), Foe.LINE, 2.0)
				n.draw_line(p - d * 11, p + d * 9, Color("c23a4b"), 2.6, true)
			"seal":
				if s.t < 10.0:
					n.draw_line(Vector2(p.x, p.y), Vector2(p.x, s.floor), Color(1.0, 0.45, 0.35, 0.25), 3.0)
					Ink.blob(n, Ink.oval(Vector2(p.x, s.floor), 46 * minf(1.0, s.t * 2.2), 7, 0.0, 20), Color(1.0, 0.35, 0.3, 0.5))
				var j := sin(s.t * 50) * 2.0 if s.t < 0.68 else 0.0
				Ink.blob(n, PackedVector2Array([p + Vector2(-42 + j, 0), p + Vector2(-42 + j, -38), p + Vector2(-20 + j, -48), p + Vector2(-16 + j, -84), p + Vector2(16 + j, -84), p + Vector2(20 + j, -48), p + Vector2(42 + j, -38), p + Vector2(42 + j, 0)]), Color("b0343f"), Foe.LINE, 3.0)
				n.draw_rect(Rect2(p.x - 34 + j, p.y - 30, 68, 24), Color("ffd0a0"), false, 3.0)
				for k in 4:
					n.draw_line(p + Vector2(-26 + k * 16 + j, -25), p + Vector2(-22 + k * 16 + j, -11), Color("ffd0a0"), 3.0, true)
			"cone":
				Ink.blob(n, Ink.oval(p, 11, 17, sin(s.t * 5) * 0.3, 16), Color("7a5236"), Foe.LINE, 2.4)
				for k in 3:
					n.draw_arc(p + Vector2(0, -9 + k * 8), 8, 0.3, PI - 0.3, 8, Color("c49a68"), 1.8, true)
			"log":
				var d := Vector2.from_angle(s.t * 7.0) * 30
				n.draw_line(p - d, p + d, Foe.LINE, 27, true)
				n.draw_line(p - d, p + d, Color("6b4a32"), 21, true)
				n.draw_circle(p + d, 10, Color("c79a63"), true, -1.0, true)
				n.draw_circle(p - d, 10, Color("a87e52"), true, -1.0, true)
	for q in coins:
		var w := absf(sin(q.t * 7 + q.spin)) * 0.8 + 0.2
		if q.v.length() < 30: w = 0.9
		var r := 6.0 if q.n == 1 else 8.5
		Ink.blob(n, Ink.oval(q.p, r * w, r, 0.0, 14), Color("e8c66a") if q.n == 1 else Color("fff0b8"), Foe.LINE, 1.8)


# ---- Bosses ------------------------------------------------------------------

func _boss_check() -> void:
	if boss == null or fighting or boss.awake or player.dead or busy:
		return
	var p := player.m.pos
	if arena.grow(-90).has_point(p + Vector2(0, -20)):
		fighting = true
		grid.gate_shut = true
		Sfx.play("gate")
		Sfx.music(boss.tune if "tune" in boss else "boss", 0.5)
		boss.wake()
		ui.boss_card(boss.title, boss.sub)


func boss_dying() -> void:
	stop_t = 0.3
	shake(16.0)
	ui.white = 1.0
	shots.clear()
	waves.clear()
	strokes.clear()
	Sfx.music("")


func boss_fell(b: Foe) -> void:
	if not song.is_empty():
		_song_next(b)
		return
	var id := b.kind
	G.set_flag("boss_" + b.kind)
	fighting = false
	player.m.wind = 0.0
	wind_show = 0.0
	grid.gate_shut = false
	boss = null
	shake(12.0)
	Sfx.play("shatter")
	Sfx.play("secret")
	fx.burst(b.middle(), 60, 560, b.blood(), 0, 9, 1.1, 200)
	drop_obols(b.middle(), b.worth)
	G.save_game()
	await get_tree().create_timer(2.0).timeout
	Sfx.music(pal.music)
	# People who were waiting for this appear
	for th: Dictionary in room.things:
		if th.get("if", "") == "boss_" + id:
			var p := Vector2((float(th.x) + 0.5) * T, (float(th.y) + 1) * T)
			fx.burst(p + Vector2(0, -40), 30, 300, Color("ffd98a"), 0, 6, 0.8, 200)
			Sfx.play("slam", 0.7)
			_place(th, _uid(th))
	for o in props:
		if o.kind == "pile":
			fx.burst(o.pos + Vector2(0, -40), 40, 420, Color("6b4a32"), 0, 11, 0.9)
			o.gone = true


# ---- Thamyris's songs: beaten bosses, fought again ------------------------------

## Where you stand when each fight begins.
const STAGES := {
	"monychus": ["arena", 10, 17, "Monychus"], "inspector": ["tribunal", 10, 15, "The Inspector"],
	"scholiast": ["margins", 14, 15, "The Scholiast"], "macuil": ["dance", 12, 15, "Macuilxochitl"],
	"zephyrus": ["summit", 14, 15, "Zephyrus"], "lethe": ["mouth", 14, 15, "Lethe"], "namtar": ["irkalla", 8, 13, "Namtar"],
}
var song := {}               # the fights being sung, or empty


## Rows for his list: name, small print, which fights, and the name its best time is kept under.
func songs() -> Array:
	var out := []
	var six := []
	for id: String in STAGES:
		if G.flag("boss_" + id):
			out.append([STAGES[id][3], World.rooms[STAGES[id][0]].name, [id], id])
			if id != "namtar": six.append(id)
	if six.size() == 6:
		out.append(["All in one breath", "The six on the road to the river, with two petals back between them", six, "all"])
	return out


func start_song(ids: Array) -> void:
	if ids.is_empty() or busy:
		return
	song = {"ids": ids, "i": 0, "time": 0.0}
	G.hp = G.max_hp
	G.memory = 33.0
	player.resting = false
	_song_stage()


func _song_stage() -> void:
	var st: Array = STAGES[song.ids[song.i]]
	player.dead = false
	player.locked = false
	player.auto_t = 0.0
	player.m.stop()
	enter_room(st[0], Vector2(st[1], st[2]))
	busy = false
	fade = 1.0
	fade_to = 0.0
	fade_speed = 2.6


func _song_next(b: Foe) -> void:
	boss = null
	player.inv_t = 9.0           # whatever is still falling can't spoil it
	player.m.wind = 0.0
	wind_show = 0.0
	Sfx.play("shatter")
	Sfx.play("secret")
	fx.burst(b.middle(), 60, 560, b.blood(), 0, 9, 1.1, 200)
	var now := song
	await get_tree().create_timer(1.6).timeout
	if song != now or player.dead:
		return
	song.i += 1
	if song.i < song.ids.size():
		G.hp = mini(G.max_hp, G.hp + 2)
		_song_stage()
	else:
		end_song(true)


func _end_song_soon() -> void:
	var now := song
	busy = true
	await get_tree().create_timer(1.6).timeout
	if song == now:
		end_song(false)


func end_song(won: bool) -> void:
	var s := song
	song = {}
	busy = false
	G.hp = G.max_hp
	player.dead = false
	player.locked = false
	player.resting = false
	player.inv_t = 0.0
	player.m.stop()
	enter_room("grove", Vector2(28, 12))
	player.m.face = 1
	fade = 1.0
	fade_to = 0.0
	fade_speed = 2.0
	if not won:
		ui.say_small("The song breaks off")
		return
	var key := "best:" + ("all" if s.ids.size() > 1 else String(s.ids[0]))
	var old := float(G.flags.get(key, 0.0))
	if old <= 0.0 or s.time < old:
		G.flags[key] = snappedf(s.time, 0.1)
		ui.say_small("Sung in %s, your best yet" % ui.clock(s.time))
	else:
		ui.say_small("Sung in %s" % ui.clock(s.time))
	if s.ids.size() > 1:
		G.set_flag("sung_all")
	G.save_game()


# ---- People, benches, pick-ups -----------------------------------------------

func _find_near() -> void:
	near = null
	if player.locked or player.dead or busy or fighting:
		if not player.resting:
			return
	for o in props:
		if o.can_use(player.m.pos) and (player.m.grounded or player.resting):
			if near == null or absf(o.pos.x - player.m.pos.x) < absf(near.pos.x - player.m.pos.x):
				near = o
	if player.resting and not ui.talking():
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("left") or Input.is_action_just_pressed("right") or Input.is_action_just_pressed("attack"):
			if G.flag("begun") and not ui.lines_up():
				player.resting = false
				player.locked = false
		return
	if near and Input.is_action_just_pressed("up"):
		use(near)


func use(o: Prop) -> void:
	match o.kind:
		"bench": rest(o)
		"person":
			player.locked = true
			player.m.stop()
			player.m.face = 1 if o.pos.x > player.m.pos.x else -1
			var near_song := G.flag("met_thamyris") and (G.flag("charm_plectrum") or not G.flag("sung_all"))
			ui.talk(o.arg, Story.after(o.arg), func() -> void:
				if o.arg == "hermaphroditus": ui.set_mode("shop")
				elif o.arg == "thamyris" and near_song: ui.set_mode("songs")
				else: player.locked = false)
		"tablet":
			player.locked = true
			player.m.stop()
			var tb: Array = Story.TABLETS.get(o.arg, ["The stone is worn smooth.", ""])
			G.flags["read:" + o.arg] = true
			ui.tablet(tb[0], tb[1], func() -> void: player.locked = false)
		"power":
			o.gone = true
			gain_power(o.arg)
		"charm":
			o.gone = true
			G.set_flag(o.uid)
			gain_charm(o.arg)
		"fragment":
			o.gone = true
			G.set_flag(o.uid)
			G.flags["fragments"] = int(G.flags.get("fragments", 0)) + 1
			Sfx.play("secret", 0.8)
			player.locked = true
			ui.tablet(Story.TABLETS[o.arg][0], "a torn piece of papyrus, %d of 3" % int(G.flags["fragments"]), func() -> void: player.locked = false)
		"petal":
			o.gone = true
			G.set_flag(o.uid)
			G.petals += 1
			Sfx.play("power", 0.8)
			var txt := "%d of 3. Three make you hardier." % G.petals
			if G.petals >= 3:
				G.petals = 0
				G.max_hp += 1
				G.hp = G.max_hp
				txt = "Three together. You have one more petal to lose."
			player.locked = true
			ui.found("Torn Petal", txt, "", "petal", func() -> void: player.locked = false)
		"notch":
			o.gone = true
			G.set_flag(o.uid)
			G.notches += 1
			Sfx.play("power", 0.8)
			player.locked = true
			ui.found("Red Thread", "One more knot to tie a keepsake to.", "", "notch", func() -> void: player.locked = false)


func gain_charm(id: String) -> void:
	if id in G.charms:
		return
	G.charms.append(id)
	Sfx.play("power", 0.8)
	player.locked = true
	var c: Dictionary = Story.CHARMS[id]
	ui.found(c.name, c.text, "Wear it from the satchel ([satchel]) while resting at a bench.", id, func() -> void: player.locked = false)
	G.save_game()


func gain_power(id: String) -> void:
	G.set_flag("power:" + id)
	match id:
		"dash": G.abil |= Motion.A_DASH
		"climb": G.abil |= Motion.A_CLIMB
		"double": G.abil |= Motion.A_DOUBLE
		"slam": G.abil |= Motion.A_SLAM
		"throw":
			G.can_throw = true
			G.memory = G.MEMORY_MAX
	var d: Dictionary = Story.POWERS[id]
	Sfx.play("power")
	shake(6.0)
	fx.burst(player.m.pos + Vector2(0, -40), 40, 360, Color("ffe0a0"), 0, 6, 1.0, -60)
	fx.ring(player.m.pos + Vector2(0, -34), 180, Color("ffe0a0"), 0.6)
	player.locked = true
	player.m.stop()
	ui.found(d.name, d.text, d.how, "", func() -> void: player.locked = false)
	G.save_game()


func rest(o: Prop) -> void:
	player.m.stop()
	player.m.pos.x = o.pos.x
	player.resting = true
	player.locked = true
	G.hp = G.max_hp
	G.bench_room = room_id
	G.bench_pos = Vector2(floorf(o.pos.x / T), roundf(o.pos.y / T) - 1)
	fallen = {}
	jar_used = false
	Sfx.play("bench")
	fx.burst(o.pos + Vector2(0, -40), 18, 160, Color("c9a4ff"), 1, 5, 1.2, -40)
	G.save_game()
	ui.say_small("Rested. Your progress is saved.")
