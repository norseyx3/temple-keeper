extends Node3D
## Level 1 prototype: builds the world and handles the player's mouse.
##
## Left-drag: paint dig marks under the cursor (Shift-drag: rectangle). Start on a
## marked tile to unmark instead. Left-click Zeus: select. Right-click: move Zeus.
## Left-click an Acolyte: pick it up. Right-click your floor: drop it. Right-drag: pan.

var map: GameMap
var sfx: Sfx
var rig: CameraRig
var zeus: Zeus
var acolytes: Array[Acolyte] = []
var followers: Array[Follower] = []
var offerings := Config.START_OFFERINGS
var faith := Config.START_FAITH:   # the default skips the setter, so it isn't "earned"
	set(v):
		if v > faith:
			faith_earned += v - faith   # lifetime Faith unlocks powers
		faith = v
var faith_earned := 0.0
var _unlocked := {}
var room_tool := -1          # -1 = digging; a Rooms type; or Rooms.SELL
var payday_in := Config.PAYDAY_INTERVAL
var _arrival_in := Config.ARRIVAL_INTERVAL
var _rng := RandomNumberGenerator.new()

# Zeus, the Throne, powers, and the end of the game
var enemies: Array[Unit] = []
var throne_hp := Config.THRONE_HP
var zeus_respawn_in := -1.0  # seconds; -1 while Zeus is alive
var zeus_deaths := 0
var summons := 0
var selected_power := -1
var result := ""             # "", "won" or "lost"
var _throne_node: Node3D

# The rival faith
var poseidon: Enemy
var _digger_in := Config.RIVAL_DIGGER_RESPAWN
static var level := 1   # which temple: goes up with "Next temple" after a victory
static var custom_map := {}
static var net_watch := false   # LAN watch (v0.4.205): this game copies the host's instead of running
var mirror := {}                 # watcher: host net id -> puppet unit
var watching := false
var follow_host := true          # watcher: the camera follows the host's view            # this game is a LAN watcher's copy (set from net_watch at start)
static var map_seed := 0   # Random map (v0.4.202): a fresh layout instead of the campaign's; 0 = campaign
static var tutorial := false   # the title screen's Tutorial button (v0.4.184)
static var biome_override := ""   # the title screen's biome pick, for trying them out (v0.4.180)
static var editor_return := false   # Title screen goes back to the Map Builder after a test play   # a Map Builder map to play instead of the generated temple (MapFile)
var rival_throne_hp := Config.RIVAL_THRONE_HP
var poseidon_respawn_in := -1.0
var raid_in := Config.RAID_FIRST
var raids_sent := 0
var raid_party: Array = []   # the raid on its way; when all are beaten it counts as repelled (v0.4.107)
var raids_repelled := 0
var stats := {"time": 0.0, "gold": 0, "slain": 0, "converted": 0, "acolytes_lost": 0, "followers_lost": 0, "most_followers": 0, "relics": 0}
var _help: CanvasLayer
var objectives_done := {}   # objective index -> true (stays done)
var _objective_check := 0.0
var _advice_in := 20.0
var _advice_given := {}   # tip -> time it was last shown
var _garrison_in := Config.GARRISON_INTERVAL
var _rival_throne_node: Node3D
var messages: Array[String] = []
var fallen: Array[String] = []   # names of followers who died this level, for the end screen (v0.4.296)
var message_log: Array = []   # [game seconds, text, colour], the newest 300
var _throne_alarm := 0.0
var _intruder_alarm := 0.0

enum Drag { NONE, PAINT, RECT }
var _drag := Drag.NONE
var _drag_start := Vector2i.ZERO
var _drag_mark := true
var _last_paint := Vector2i.ZERO
var _hover := Vector2i(-1, -1)
var hand: Array[Node3D] = []   # picked-up Acolytes, followers and olives; last in = first out
var _right_down := false
var _right_press_pos := Vector2.ZERO
var _right_dragging := false
var _grab_point := Vector3.ZERO
var _cursor_light: OmniLight3D
const TORCH_LIGHTS := 12
const GLOW_LIGHTS := 6
var _glow_lights: Array[OmniLight3D] = []
const DARK_AMBIENT := 0.45
const DARK_SUN := 0.55
var _torch_lights: Array[OmniLight3D] = []
var _torch_pick_at := 0
var _sun: DirectionalLight3D
var _env: Environment
var _gate_light: OmniLight3D
var panel: SidePanel
var _tooltip: Label
var _focus_index := -1


func _ready() -> void:
	UiArt.apply(get_tree())
	process_mode = Node.PROCESS_MODE_ALWAYS   # keeps input and the panel alive while paused
	Blessings.active.clear()
	Engine.time_scale = 1.0   # a quickload or Play again starts at normal speed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE   # in case we left while possessing a follower
	Settings.ensure_loaded()
	Biomes.set_biome(biome_now())
	Net.reset()
	Matte.watch(get_tree())
	_build_environment()
	if Sfx.current:   # the earth hums around an underground temple (v0.4.363)
		Sfx.current.start_ambience(not Biomes.info().get("daylight", false))
	sfx = Sfx.new()
	add_child(sfx)
	Music.ensure(get_tree())
	Music.play_mood("calm", true)
	map = GameMap.new()
	if not custom_map.is_empty():
		level = int(custom_map["level"])
		map.width = int(custom_map["width"])
		map.height = int(custom_map["height"])
	add_child(map)
	map.process_mode = Node.PROCESS_MODE_PAUSABLE
	map.temple_level = level
	if custom_map.is_empty():
		if map_seed != 0:
			announce.call_deferred("Random map, seed %d (strength of temple level %d)." % [map_seed, level], Color(0.85, 0.85, 1.0))
		map.generate(map_seed if map_seed != 0 else Config.LEVEL_SEED + (level - 1) * 7919)
	else:
		map.load_custom(custom_map)
		faith = float(custom_map["faith"])
		faith_earned = 0.0
	rival_throne_hp = rival_throne_max()
	raid_in = Config.RAID_FIRST / raid_speedup()
	_apply_challenge()
	_build_throne()
	_build_gate()
	var home := map.throne_cells[4]
	rig = CameraRig.new()
	rig.bounds = Rect2(0, 0, map.width, map.height)
	add_child(rig)
	rig.process_mode = Node.PROCESS_MODE_ALWAYS
	if not Biomes.info().get("daylight", false):
		Effects.air_dust(rig)   # motes drifting near the middle of the view (v0.4.370)
	if not Biomes.info().get("daylight", false) and not Settings.classic_view:
		_add_edge_shade()
	var bats := Bats.new()   # cave bats in the bare tunnels, for looks (v0.4.241)
	bats.name = "Bats"
	bats.map = map
	bats.game = self
	add_child(bats)
	rig.position = GameMap.cell_to_world(home) + Vector3(3, 0, 0)
	_build_biome_particles()
	zeus = Zeus.new()
	zeus.map = map
	zeus.game = self
	zeus.position = GameMap.cell_to_world(home + Vector2i(2, 0))
	add_child(zeus)
	zeus.died.connect(_on_unit_died)
	for i in Config.START_ACOLYTES:
		spawn_acolyte(home + Vector2i(-2 + i, 2))
	_build_rival()
	_spawn_lost_bands()
	for lc in map.lairs:
		spawn_enemy(Enemy.Kind.MINOTAUR, lc, true)
	_build_hud()
	if not custom_map.is_empty():
		announce("%s%s" % [custom_map["name"], (" by " + str(custom_map["author"])) if str(custom_map["author"]) != "" else ""], Color(1.0, 0.85, 0.5))
	elif level > 1:
		announce("Temple level %d: the Tidecallers are tougher and raid sooner. Poseidon's Throne has %d hp." % [level, int(rival_throne_max())], Color(0.6, 0.85, 1.0))
	if tutorial and pending_load.is_empty():
		var tut := Tutorial.new()
		tut.main = self
		add_child(tut)
	if Biomes.about() != "":
		announce("%s: %s" % [Biomes.NAMES[Biomes.current], Biomes.about()], Color(0.85, 0.8, 0.6))
	if not pending_load.is_empty():
		var d := pending_load
		pending_load = {}
		SaveGame.apply(self, d)
		announce("Game loaded.", Color(0.8, 0.9, 1.0))
	watching = net_watch
	net_watch = false
	_setup_net_chat()
	if watching:
		_begin_watching()
	elif NetSession.current and NetSession.current.role == "host":
		NetSession.current.host_started(self)

var _chat_box: LineEdit

## LAN chat in game (v0.4.206): Enter opens a line, Enter sends, Esc closes. Messages show as announcements.
func _setup_net_chat() -> void:
	var net := NetSession.current
	if net == null or not net.is_online():
		return
	net.chat_received.connect(_on_net_chat)
	net.ping_received.connect(_on_net_ping)
	_chat_box = LineEdit.new()
	_chat_box.placeholder_text = "Say something to everyone (Enter sends, Esc closes)"
	_chat_box.anchor_left = 0.5
	_chat_box.anchor_right = 0.5
	_chat_box.anchor_top = 1.0
	_chat_box.anchor_bottom = 1.0
	_chat_box.position = Vector2(-250, -90)
	_chat_box.custom_minimum_size = Vector2(500, 0)
	_chat_box.visible = false
	_chat_box.text_submitted.connect(func(s):
		net.say(s)
		_chat_box.text = ""
		_chat_box.visible = false
		_chat_box.release_focus())
	_chat_box.gui_input.connect(func(e):
		if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
			_chat_box.visible = false
			_chat_box.release_focus()
			_chat_box.accept_event())
	panel.get_parent().add_child(_chat_box)

func _on_net_ping(who: String, at: Vector3) -> void:
	if not is_inside_tree():
		return
	Effects.ring(self, at + Vector3(0, 0.05, 0), 1.2, Color(0.5, 1.0, 0.7, 0.95))
	Sfx.ui("chime", -6.0)
	announce("%s points here (J to look)." % who, Color(0.6, 1.0, 0.75), at)

func _on_net_chat(who: String, text: String) -> void:
	if is_inside_tree():
		announce(("%s: %s" % [who, text]) if who != "" else text, Color(0.75, 1.0, 0.85))

func open_chat() -> bool:
	if _chat_box == null:
		return false
	_chat_box.visible = true
	_chat_box.grab_focus()
	return true

func _save_on_leave() -> void:
	## Leaving mid-game (closing the window or going to the title) autosaves first, so
	## Continue picks up where you were (v0.4.288).
	if result == "" and not watching and possessed == null and get_tree() and get_tree().current_scene == self \
			and not (NetSession.current and NetSession.current.is_online()) and stats["time"] > 10.0:
		SaveGame.write(self, SaveGame.AUTO_PATH)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_on_leave()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and Settings.pause_unfocused and not watching \
			and result == "" and is_inside_tree() and not get_tree().paused \
			and not (NetSession.current and NetSession.current.is_online()):
		toggle_pause()   # alt-tabbed away: the temple waits for you (not in LAN games)

func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		Input.set_custom_mouse_cursor(null)   # the title screen gets the normal arrow back
	if Sfx.current:
		Sfx.current.start_ambience(false)
	if NetSession.current and NetSession.current.chat_received.is_connected(_on_net_chat):
		NetSession.current.chat_received.disconnect(_on_net_chat)
		NetSession.current.ping_received.disconnect(_on_net_ping)

func _begin_watching() -> void:
	## LAN watch (v0.4.205): drop our own units; the host's arrive with the first snapshot.
	NetMirror.clear_units(self)
	for band in waiting.values():
		for f in band:
			if is_instance_valid(f):
				f.queue_free()
	waiting.clear()
	map.puppet = true
	if NetSession.current:
		NetSession.current.watch_started(self)
	announce("Watching the host's game live. Co-op, where you build your own temple beside theirs, comes next.", Color(0.8, 0.9, 1.0))

# ---------- lost pilgrims (v0.4.81) ----------

var waiting := {}   # chamber centre -> Array of Followers asleep there, not yet yours
var _band_check := 1.0

func _spawn_lost_bands() -> void:
	for c in map.lost_bands:
		var band: Array = []
		for i in Config.LOST_BAND_SIZE:
			var f := spawn_follower(int(map.lost_bands[c]), c + Vector2i(i * 2 - 1, 0))
			followers.erase(f)
			f.set_process(false)
			f._lie_down()
			band.append(f)
		# A little campfire of embers between them.
		var fire := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.16
		fm.height = 0.2
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.45, 0.15)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.4, 0.1)
		mat.emission_energy_multiplier = 2.0
		fm.material = mat
		fire.mesh = fm
		fire.position = GameMap.cell_to_world(c) + Vector3(0, 0.06, 0)
		add_child(fire)
		band.append(fire)
		waiting[c] = band

func _tick_lost_bands(delta: float) -> void:
	_band_check -= delta
	if _band_check > 0.0 or waiting.is_empty():
		return
	_band_check = 1.0
	for c in waiting.keys():
		if not map.find_path(map.throne_cells[4] + Vector2i(0, 2), c).is_empty():
			activate_band(c)

func activate_band(c: Vector2i) -> int:
	## Your tunnels reached them: they wake and take up Zeus's cause.
	var band: Array = waiting.get(c, [])
	waiting.erase(c)
	map.lost_bands.erase(c)
	var n := 0
	for f in band:
		if not f is Follower:
			f.queue_free()   # the campfire
			continue
		if is_instance_valid(f) and not f.dead:
			followers.append(f)
			f.set_process(true)
			f.mood = 90.0
			f._end_activity()
			n += 1
	if n > 0:
		Sfx.ui("chime")
		announce("You found %d lost pilgrims! %d %ss join Zeus." % [n, n, followers[followers.size() - 1].kind_name()], Color(0.6, 1.0, 0.6), GameMap.cell_to_world(c))
		event_ping = 3.0
	return n

func spawn_acolyte(c: Vector2i) -> Acolyte:
	var a := Acolyte.new()
	a.map = map
	a.position = GameMap.cell_to_world(c)
	a.game = self
	add_child(a)
	a.died.connect(_on_unit_died)
	acolytes.append(a)
	return a

func spawn_follower(kind: int, c: Vector2i) -> Follower:
	var f := Follower.new()
	f.kind = kind
	f.map = map
	f.game = self
	f.position = GameMap.cell_to_world(c)
	add_child(f)
	f.died.connect(_on_unit_died)
	followers.append(f)
	if c == map.gate_center() and map.gate_cells.size() == 9:
		rise_from_pit(f)
	return f

func _on_unit_died(u: Unit) -> void:
	Sfx.unit(u, "die", "death", -3.0)
	Ragdoll.spawn(u, self)
	if Ragdoll.power_of(u) > 0.6:
		rig.shake(0.2 * Ragdoll.power_of(u), u.position)   # a big finishing blow lands with a thump
	hand.erase(u)
	if u == zeus:
		_zeus_died()
	elif u is Acolyte:
		stats["acolytes_lost"] += 1
		acolytes.erase(u)
		u._drop_job()
		u.queue_free()
	elif u is Follower:
		stats["followers_lost"] += 1
		if u.hero_name != "":
			var avengers := 0
			for f in followers:
				if is_instance_valid(f) and f != u and not f.dead and f.position.distance_to(u.position) <= Config.VENGEANCE_RADIUS:
					f.favor = maxf(f.favor, Config.VENGEANCE_TIME)
					avengers += 1
			Effects.ring(self, u.position, Config.VENGEANCE_RADIUS, Color(1.0, 0.6, 0.3, 0.9))
			announce("%s%s" % [Gods.line("hero_fell", [u.hero_name]), (" %d follower%s swear vengeance!" % [avengers, "" if avengers == 1 else "s"]) if avengers > 0 else ""], Color(0.9, 0.6, 0.4), u.position)
		follower_left(u)
	elif u == poseidon:
		announce("Poseidon is slain!" + ("" if rival_throne_hp <= 0.0 else " He will return while his Throne stands."), Color(0.5, 1.0, 0.6))
		faith += Config.KILL_FAITH * 5
		stats["slain"] += 1
		poseidon.visible = false
		poseidon_respawn_in = Config.RESPAWN_FIRST
		if rival_throne_hp > 0.0:
			RivalLines.say(self, "poseidon_down")
		elif randf() < 0.6:
			RivalLines.zeus_says(self, "poseidon_down")
		rout()
		check_end()
	else:
		enemies.erase(u)
		faith += Config.KILL_FAITH
		if u is Enemy and u.kind == Enemy.Kind.MINOTAUR:
			drop_spoils(u.cell(), int(Config.MINOTAUR_GOLD * enemy_scale()))
			faith += Config.MINOTAUR_FAITH
			announce("The Minotaur is slain! Its hoard of %d gold lies in the lair. +%d Faith." % [int(Config.MINOTAUR_GOLD * enemy_scale()), Config.MINOTAUR_FAITH], Color(0.5, 1.0, 0.6), u.position)
		elif u is Enemy and (not u.guard or u.kind == Enemy.Kind.WYRM):
			drop_spoils(u.cell(), int(Config.SPOILS_GOLD * enemy_scale() * (5.0 if u.kind == Enemy.Kind.WYRM else 1.0)))
		if u is Enemy and u.kind == Enemy.Kind.WYRM:
			faith += Config.WYRM_FAITH
			stats["wyrm"] = 1
			announce("The Tidewyrm is slain! +%d Faith." % Config.WYRM_FAITH, Color(0.5, 1.0, 0.6), u.position)
		stats["slain"] += 1
		u.queue_free()


# ---------- the rival faith ----------

func spawn_enemy(kind: int, c: Vector2i, is_guard := false) -> Enemy:
	var e := Enemy.new()
	e.kind = kind
	e.map = map
	e.game = self
	e.guard = is_guard
	e.home = c
	e.position = GameMap.cell_to_world(c)
	add_child(e)
	e.died.connect(_on_unit_died)
	_scale_enemy(e)
	enemies.append(e)
	return e

# ---------- temple levels ----------

func enemy_scale() -> float:
	return (1.0 + Config.LEVEL_ENEMY_GAIN * (level - 1)) * Settings.DIFFICULTY_ENEMY[Settings.difficulty] * Biomes.mod("enemy") * float(Challenges.rule("enemy", 1.0))

func rival_throne_max() -> float:
	return Config.RIVAL_THRONE_HP * (1.0 + Config.LEVEL_THRONE_GAIN * (level - 1)) * Settings.DIFFICULTY_THRONE[Settings.difficulty]

func raid_speedup() -> float:
	return (1.0 + Config.LEVEL_RAID_SPEEDUP * (level - 1)) * Settings.DIFFICULTY_RAIDS[Settings.difficulty]

func _scale_enemy(e: Enemy) -> void:
	var s := enemy_scale()
	e.max_hp *= s
	e.hp = e.max_hp
	e.damage *= s

func next_temple() -> void:
	level += 1
	Challenges.current = ""
	if map_seed != 0:
		map_seed = randi_range(1, 999999)   # random maps stay random
	get_tree().reload_current_scene()

func raid_plan(n: int) -> Dictionary:
	## How many of each Tidecaller raid number n brings.
	var plan := {"raiders": mini(2 + n / 2, Config.RAID_MAX_RAIDERS), "priests": mini(n / 3, Config.RAID_MAX_PRIESTS),
		"breakers": 0, "harpooners": 0, "sirens": 0, "riders": 0}
	if n >= Config.RAID_BREAKERS_FROM:
		plan["breakers"] = mini(1 + (n - Config.RAID_BREAKERS_FROM) / 3, Config.RAID_MAX_BREAKERS)
	if n >= Config.RAID_HARPOONERS_FROM:
		plan["harpooners"] = mini(1 + (n - Config.RAID_HARPOONERS_FROM) / 2, Config.RAID_MAX_HARPOONERS)
	if n >= Config.RAID_SIRENS_FROM:
		plan["sirens"] = mini(1 + (n - Config.RAID_SIRENS_FROM) / 4, Config.RAID_MAX_SIRENS)
	if n >= Config.RAID_RIDERS_FROM:
		plan["riders"] = mini(1 + (n - Config.RAID_RIDERS_FROM) / 3, Config.RAID_MAX_RIDERS)
	return plan

func oracle_foresight() -> String:
	## With an Oracle at prayer, the panel tells you what the next raid brings (v0.4.105).
	var seer := false
	for f in followers:
		if is_instance_valid(f) and f.kind == Follower.Kind.ORACLE and f.state == Follower.State.WORKING and not f.guarding:
			seer = true
			break
	if not seer:
		return ""
	var plan := raid_plan(raids_sent + 1)
	var total := 0
	for k in plan:
		total += plan[k]
	var extras: Array[String] = []
	for pair in [["priests", "Priest"], ["harpooners", "Harpooner"], ["breakers", "Breaker"], ["sirens", "Siren"], ["riders", "Rider"]]:
		if plan[pair[0]] > 0:
			extras.append("%d %s%s" % [plan[pair[0]], pair[1], "s" if plan[pair[0]] > 1 else ""])
	return "%d Tidecallers%s" % [total, (": " + ", ".join(extras)) if not extras.is_empty() else ""]

func send_raid() -> Array[Enemy]:
	## Raids grow: 2 raiders at first, one more every second raid, a priest every third.
	var party: Array[Enemy] = []
	if rival_throne_hp <= 0.0:
		return party
	raids_sent += 1
	var plan := raid_plan(raids_sent)
	var raiders: int = plan["raiders"]
	var priests: int = plan["priests"]
	var harpooners: int = plan["harpooners"]
	var breakers: int = plan["breakers"]
	var sirens: int = plan["sirens"]
	var riders: int = plan["riders"]
	for i in raiders + priests + harpooners + breakers + sirens + riders:
		var c: Vector2i = map.rival_throne_cells[_rng.randi() % map.rival_throne_cells.size()]
		var k := Enemy.Kind.RAIDER
		if i >= raiders + priests + harpooners + breakers + sirens:
			k = Enemy.Kind.RAIDER if Biomes.no_swim() else Enemy.Kind.RIDER   # nobody rides lava
		elif i >= raiders + priests + harpooners + breakers:
			k = Enemy.Kind.SIREN
		elif i >= raiders + priests + harpooners:
			k = Enemy.Kind.BREAKER
		elif i >= raiders + priests:
			k = Enemy.Kind.HARPOONER
		elif i >= raiders:
			k = Enemy.Kind.PRIEST
		var ne := spawn_enemy(k, c)
		if i == 0 and raids_sent >= Config.RAID_THIEVES_FROM:
			ne.thief = true
		elif i == 1 and renown() >= Config.DEFECT_RENOWN and _rng.randf() < minf(Config.DEFECT_MAX_CHANCE, renown() / 1000.0):
			ne.defector = true
		party.append(ne)
	if raids_sent % Config.POSEIDON_RAID_EVERY == 0 and poseidon and not poseidon.dead \
			and poseidon.hp >= poseidon.max_hp * 0.8:
		poseidon.guard = false
		party.append(poseidon)
		announce("Poseidon himself leads this raid!", Color(0.4, 0.8, 1.0), poseidon.position)
	return party

var _gate_warned_at := -100.0
var _rider_warned_at := -100.0

func gate_warning(by: Enemy) -> void:
	if stats["time"] - _gate_warned_at < 30.0:
		return
	_gate_warned_at = stats["time"]
	Sfx.ui("alarm", -4.0)
	announce("A Tide Priest is defiling your Pilgrim Gate! (J to look)", Color(1.0, 0.55, 0.35), by.position)

var _brawl_warned_at := -100.0

func brawl_warning(by: Follower) -> void:
	if stats["time"] - _brawl_warned_at < 40.0:
		return
	_brawl_warned_at = stats["time"]
	announce(Gods.line("brawl"), Color(1.0, 0.6, 0.35), by.position)

func rider_warning(by: Enemy) -> void:
	if stats["time"] - _rider_warned_at < 45.0:
		return
	_rider_warned_at = stats["time"]
	announce("A Hippocamp Rider is hunting your Acolytes! (J to look)", Color(1.0, 0.6, 0.35), by.position)

func desecrate_gate(by: Enemy) -> void:
	if not map.gate_owned:
		return
	map.gate_owned = false
	map._dirty = true
	Sfx.ui("alarm")
	event_ping = 3.0
	announce("A Tide Priest defiled your Pilgrim Gate! No pilgrims will come until an Acolyte reclaims it.", Color(1.0, 0.45, 0.35), by.position)

# ---------- room overlay (v0.4.97) ----------

var _overlay: Node3D = null
var _overlay_t := 0.0

func room_groups() -> Array:
	## Connected patches of the same room: [[type, cells], ...]
	var seen := {}
	var out := []
	for c in map.rooms:
		if seen.has(c):
			continue
		var r: int = map.rooms[c]
		if r == Rooms.DOOR or Rooms.is_trap(r):
			continue
		var cells: Array[Vector2i] = []
		var stack: Array[Vector2i] = [c]
		seen[c] = true
		while not stack.is_empty():
			var p: Vector2i = stack.pop_back()
			cells.append(p)
			for d in GameMap.DIRS:
				var n: Vector2i = p + d
				if not seen.has(n) and map.rooms.get(n, -99) == r:
					seen[n] = true
					stack.append(n)
		out.append([r, cells])
	return out

func toggle_room_overlay() -> void:
	## O: label every room with its efficiency, so you can see which to tidy up.
	if _overlay:
		_overlay.queue_free()
		_overlay = null
		return
	_overlay = Node3D.new()
	add_child(_overlay)
	_refresh_overlay()

func _refresh_overlay() -> void:
	if not _overlay:
		return
	for ch in _overlay.get_children():
		ch.queue_free()
	for g in room_groups():
		var cells: Array = g[1]
		var sum := Vector3.ZERO
		for c in cells:
			sum += GameMap.cell_to_world(c)
		var ei: Array = map.room_eff_info(cells[0])
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.font_size = 44
		l.pixel_size = 0.007
		l.outline_size = 12
		l.text = "%s %d%%\n%s" % [Rooms.INFO[g[0]].get("short", Rooms.INFO[g[0]]["label"]), roundi(ei[0] * 100.0), room_use_text(g[0])]
		l.modulate = Color(1.0, 0.4, 0.3).lerp(Color(0.5, 1.0, 0.5), clampf((ei[0] - Config.ROOM_EFF_MIN) / (Config.ROOM_EFF_MAX - Config.ROOM_EFF_MIN), 0.0, 1.0))
		l.position = sum / cells.size() + Vector3(0, 1.4, 0)
		_overlay.add_child(l)

func room_use_text(rr: int) -> String:
	## Who is using this kind of room right now (v0.4.96).
	if rr == Rooms.DORMITORY:
		return "%d of %d beds free" % [map.free_beds(), map.room_count(Rooms.DORMITORY)]
	if rr == Rooms.PRISON:
		var held := 0
		for e in enemies:
			if is_instance_valid(e) and e.cell_in_prison.x >= 0:
				held += 1
		return count_of(held, "prisoner")
	var n := 0
	for f in followers:
		if is_instance_valid(f) and f.state == Follower.State.WORKING and map.room_at(f.cell()) == rr:
			n += 1
	return "%d at work" % n if rr != Rooms.TREASURY and rr != Rooms.STATUE else ""

func raid_extras(party: Array) -> String:
	## Name the dangerous ones so the player can plan (v0.4.77).
	var names := {}
	for e in party:
		if e.kind == Enemy.Kind.SIREN or e.kind == Enemy.Kind.RIDER or e.kind == Enemy.Kind.BREAKER or e.kind == Enemy.Kind.HARPOONER or e.thief or e.kind == Enemy.Kind.POSEIDON:
			var n: String = e.kind_name()
			names[n] = names.get(n, 0) + 1
	if names.is_empty():
		return ""
	var parts: Array[String] = []
	for n in names:
		parts.append(n if names[n] == 1 else "%d %ss" % [names[n], n])
	return " With: " + ", ".join(parts) + "."

var wyrm_risen := false

func raise_wyrm() -> Enemy:
	## Poseidon's last guardian surfaces beside his cracked Throne (v0.4.93).
	wyrm_risen = true
	var w := spawn_enemy(Enemy.Kind.WYRM, map.rival_throne_cells[4] + Vector2i(0, 2), true)
	Sfx.ui("roar")
	Effects.ring(self, w.position, 3.0, Color(0.3, 0.8, 1.0, 0.9))
	announce("The Tidewyrm rises from the deep to guard Poseidon's cracked Throne!", Color(0.4, 0.85, 1.0), w.position)
	return w

var last_stand := false
var enslave := false   # Penitentiary order: false = convert captives to followers, true = enslave them as Bound Acolytes (Hya, v0.4.161)

func call_last_stand() -> int:
	## His Throne nearly broken, Poseidon recalls every raider to defend it (v0.4.125).
	last_stand = true
	RivalLines.say(self, "last_stand")
	var n := 0
	for e in enemies:
		if is_instance_valid(e) and not e.dead and not e.subdued and not e.guard and not e.fleeing \
				and e.kind != Enemy.Kind.DIGGER and e.kind != Enemy.Kind.MINOTAUR:
			e.fleeing = true
			e.foe = null
			e._route.clear()
			n += 1
	if poseidon and not poseidon.dead and not poseidon.guard:
		poseidon.guard = true
		poseidon.foe = null
	for i in Config.LAST_STAND_GUARDS:
		_add_guard()
	Sfx.ui("alarm")
	announce("Poseidon makes his last stand! He calls every Tidecaller home to defend his Throne.", Color(0.5, 0.8, 1.0), GameMap.cell_to_world(map.rival_center()))
	return n

func damage_rival_throne(n: float) -> void:
	if rival_throne_hp <= 0.0:
		return
	rival_throne_hp = maxf(0.0, rival_throne_hp - n)
	if not wyrm_risen and rival_throne_hp > 0.0 and rival_throne_hp < rival_throne_max() * Config.WYRM_AT:
		raise_wyrm()
	if not last_stand and rival_throne_hp > 0.0 and rival_throne_hp < rival_throne_max() * Config.LAST_STAND_AT:
		call_last_stand()
	if rival_throne_hp <= 0.0:
		announce("Poseidon's Throne is broken! No more raids will come.", Color(0.5, 1.0, 0.6))
		for child in _rival_throne_node.get_children():
			if child is MeshInstance3D and child.position.y > 0.3:
				child.visible = false
			elif child is OmniLight3D:
				child.light_energy = 0.3
			elif child.name == "Model" and child is Node3D:
				child.rotation.z = 0.5   # Hya's model topples over (v0.4.254)
				child.position.y = -0.2
		check_end()

func player_units_near(at: Vector3, radius: float) -> Array[Unit]:
	var out: Array[Unit] = []
	var pool: Array = [zeus]
	pool.append_array(acolytes)
	pool.append_array(followers)
	for u in pool:
		if is_instance_valid(u) and not u.dead and not hand.has(u) and u.position.distance_to(at) <= radius:
			out.append(u)
	return out

func nearest_player_unit(at: Vector3, radius: float) -> Unit:
	var best: Unit = null
	var best_d := radius
	var pool: Array = [zeus]
	pool.append_array(followers)
	pool.append_array(acolytes)
	for u in pool:
		if not is_instance_valid(u) or u.dead or hand.has(u) or not u.visible:
			continue
		var d: float = u.position.distance_to(at)
		if d <= best_d:
			best_d = d
			best = u
	return best

var _drop_shock_at := -100.0

func drop_shock(at: Vector3) -> int:
	## A follower hurled down from Zeus's hand lands with a thunderclap of its own (v0.4.82).
	if stats["time"] - _drop_shock_at < Config.DROP_SHOCK_COOLDOWN:
		return 0
	var n := 0
	for e in enemies:
		if is_instance_valid(e) and not e.dead and not e.subdued and e.position.distance_to(at) <= Config.DROP_SHOCK_RADIUS:
			e.stunned = maxf(e.stunned, Config.DROP_SHOCK_STUN)
			n += 1
	if n > 0:
		_drop_shock_at = stats["time"]
		Effects.ring(self, at, Config.DROP_SHOCK_RADIUS, Color(1.0, 0.9, 0.6, 0.9))
		Sfx.at("thunderclap", at, -8.0)
		Effects.pop(self, at + Vector3(0, 1.8, 0), Gods.line("yelp_drop"), Color(1.0, 0.85, 0.5), true)   # (v0.4.307)
	return n

func nearest_enemy(at: Vector3, radius: float) -> Unit:
	var best: Unit = null
	var best_d := radius
	var pool: Array = enemies.duplicate()
	if poseidon and not poseidon.dead:
		pool.append(poseidon)
	for e in pool:
		if not is_instance_valid(e) or e.dead:
			continue
		var d: float = e.position.distance_to(at)
		if d <= best_d:
			best_d = d
			best = e
	return best

## The nearest enemy that could actually come for you: in range and in sight, not behind rock
## or a wall, and not turned to stone (v0.4.215, Hya: Acolytes fled from a foe through the wall).
func threat_near(at: Vector3, radius: float) -> Unit:
	var best: Unit = null
	var best_d := radius
	var pool: Array = enemies.duplicate()
	if poseidon and not poseidon.dead:
		pool.append(poseidon)
	for e in pool:
		if not is_instance_valid(e) or e.dead or e.get("petrified"):
			continue
		var d: float = e.position.distance_to(at)
		if d <= best_d and in_sight(at, e.position):
			best_d = d
			best = e
	return best

## True when no rock, wall or other solid block stands on the straight line between two points.
func in_sight(a: Vector3, b: Vector3) -> bool:
	var steps := int(ceil(a.distance_to(b) / 0.4))
	for i in range(1, steps):
		var p := a.lerp(b, float(i) / steps)
		if Tiles.is_block(map.get_tile(GameMap.world_to_cell(p))):
			return false
	return true

func priority_enemy(at: Vector3, radius: float) -> Unit:
	## What an Archer would rather shoot (v0.4.114): healers and singers first, then whoever
	## is closest to falling. Only foes it can reach from where it stands.
	var best: Unit = null
	var best_score := INF
	for e in enemies:
		if not is_instance_valid(e) or e.dead or e.subdued:
			continue
		if e.position.distance_to(at) > radius:
			continue
		var score: float = e.hp / e.max_hp
		if e.kind == Enemy.Kind.PRIEST or e.kind == Enemy.Kind.SIREN:
			score -= 1.0
		if score < best_score:
			best_score = score
			best = e
	return best

func rival_throne_near(at: Vector3, radius: float) -> Vector2i:
	## The nearest rival Throne tile within reach, or (-1, -1).
	if rival_throne_hp <= 0.0:
		return Vector2i(-1, -1)
	var best := Vector2i(-1, -1)
	var best_d := radius
	for c in map.rival_throne_cells:
		var d := GameMap.cell_to_world(c).distance_to(at)
		if d <= best_d:
			best_d = d
			best = c
	return best

func _check_raid_repelled() -> void:
	if raid_party.is_empty():
		return
	for e in raid_party:
		if not is_instance_valid(e):
			continue
		if e == poseidon:
			if not poseidon.dead and not poseidon.guard:
				return
			continue
		if not e.dead and not e.subdued and not e.fleeing and not e.guard:
			return
	raid_party.clear()
	raid_repelled()

func rout() -> int:
	## Poseidon has fallen: his raiders in the field lose heart and run for home (v0.4.120).
	var n := 0
	for e in enemies:
		if is_instance_valid(e) and not e.dead and not e.subdued and not e.guard and not e.fleeing \
				and e.kind in Config.ENEMY_FLEE_KINDS:
			e.fleeing = true
			e.foe = null
			e._route.clear()
			n += 1
	if n > 0:
		announce("With Poseidon fallen, %d Tidecaller%s flee in panic!" % [n, "" if n == 1 else "s"], Color(0.6, 1.0, 0.6))
	return n

func raid_repelled() -> void:
	## Every raider of a raid slain or captured: the temple celebrates (v0.4.107).
	raids_repelled += 1
	var gain: int = Config.REPEL_FAITH + Config.REPEL_FAITH_STEP * (raids_repelled - 1)
	faith += gain
	for f in followers:
		if is_instance_valid(f):
			f.mood = minf(100.0, f.mood + Config.REPEL_MOOD)
	Sfx.ui("chime")
	announce("Raid repelled! Your followers rejoice. +%d Faith." % gain, Color(0.6, 1.0, 0.6))
	RivalLines.say(self, "raid_repelled")
	for f in followers:   # a little hop of joy (v0.4.289)
		if is_instance_valid(f) and not hand.has(f) and f.foe == null:
			f.cheer()

func _tick_rival(delta: float) -> void:
	_check_raid_repelled()
	if rival_throne_hp > 0.0:
		raid_in -= delta
		if raid_in <= 0.0:
			var party := send_raid()
			raid_party.clear()
			raid_party.append_array(party)
			Sfx.ui("alarm")
			Sfx.ui("raid_horn", -4.0)
			announce("A Tidecaller raid of %d has set out from Poseidon's temple!%s" % [party.size(), raid_extras(party)], Color(1.0, 0.5, 0.3), GameMap.cell_to_world(map.rival_center()))
			if raids_sent == 1 or randf() < 0.5:
				RivalLines.say(self, "raid")
			if Settings.pause_on_raid and not get_tree().paused and not watching:
				toggle_pause()   # Options: pause when a raid sets out (v0.4.235)
			raid_in = maxf(Config.RAID_INTERVAL_MIN, Config.RAID_INTERVAL - Config.RAID_INTERVAL_STEP * (raids_sent - 1)) / raid_speedup()
			raid_in = float(Challenges.rule("raid_every", raid_in))
		_digger_in -= delta
		if _digger_in <= 0.0:
			_digger_in = Config.RIVAL_DIGGER_RESPAWN
			if rival_diggers() < Config.RIVAL_DIGGERS:
				spawn_enemy(Enemy.Kind.DIGGER, map.rival_throne_cells[4] + Vector2i(-2, 0), true)
		_garrison_in -= delta
		if _garrison_in <= 0.0:
			_garrison_in = Config.GARRISON_INTERVAL
			if rival_guards() < Config.RIVAL_GUARDS_MAX:
				_add_guard()
	if poseidon_respawn_in >= 0.0:
		poseidon_respawn_in -= delta
		if poseidon_respawn_in <= 0.0:
			if rival_throne_hp > 0.0:
				poseidon_respawn_in = -1.0
				poseidon.guard = true
				poseidon.dead = false
				poseidon.hp = poseidon.max_hp
				poseidon._update_hp_bar()
				poseidon.position = GameMap.cell_to_world(map.rival_center())
				poseidon.visible = true
			else:
				poseidon_respawn_in = 0.0


# ---------- Zeus and the Throne ----------

func _zeus_died() -> void:
	if poseidon and not poseidon.dead and rival_throne_hp > 0.0:
		RivalLines.say(self, "zeus_down")
	announce("Zeus has fallen! Protect the Throne until he returns.", Color(1.0, 0.35, 0.3))
	zeus_deaths += 1
	zeus.selected = false
	zeus.visible = false
	zeus_respawn_in = minf(Config.RESPAWN_FIRST + Config.RESPAWN_STEP * (zeus_deaths - 1), Config.RESPAWN_MAX)
	if selected_power != Powers.SUMMON:
		select_power(-1)
	check_end()

func _respawn_zeus() -> void:
	zeus_respawn_in = -1.0
	zeus.dead = false
	zeus.hp = zeus.max_hp
	zeus._update_hp_bar()
	zeus.position = GameMap.cell_to_world(map.throne_cells[7])
	zeus.visible = true
	announce("Zeus returns to the Throne of Olympus.", Color(1.0, 0.9, 0.5))
	RivalLines.zeus_says(self, "return")

func zeus_alive() -> bool:
	return not zeus.dead

func damage_throne(n: float) -> void:
	if throne_hp <= 0.0:
		return
	if Blessings.has("aegis"):
		n *= 0.75
	var was_hp := throne_hp
	throne_hp = maxf(0.0, throne_hp - n)
	if was_hp >= throne_max() * 0.5 and throne_hp < throne_max() * 0.5 and rival_throne_hp > 0.0:
		RivalLines.say(self, "throne_hurt")
	rig.shake(clampf(n / 150.0, 0.03, 0.3), GameMap.cell_to_world(map.throne_cells[4]))
	if _throne_alarm <= 0.0:
		_throne_alarm = 15.0
		Sfx.ui("alarm")
		announce("Your Throne is under attack! (J to look)", Color(1.0, 0.35, 0.3), GameMap.cell_to_world(map.throne_cells[4]))
		defend_throne()
	if throne_hp <= 0.0:
		announce("The Throne of Olympus is broken!", Color(1.0, 0.2, 0.2))
		# Broken: the gold seat topples and the light goes out.
		for child in _throne_node.get_children():
			if child is MeshInstance3D and child.position.y > 0.3:
				child.visible = false
			elif child is OmniLight3D:
				child.light_energy = 0.3
			elif child.name == "Model" and child is Node3D:
				child.rotation.z = 0.5   # Hya's model topples over (v0.4.254)
				child.position.y = -0.2
		check_end()

func defend_throne() -> int:
	## Followers nearby drop what they're doing and rush to the Throne (v0.4.102).
	var n := 0
	var tc: Vector2i = map.throne_cells[4]
	for f in followers:
		if is_instance_valid(f) and not f.dead and not hand.has(f) and f.state != Follower.State.LEAVING \
				and f.muster_left <= 0.0 and f.fleeing <= 0.0 and f.hp > f.max_hp * 0.4 \
				and f.position.distance_to(GameMap.cell_to_world(tc)) <= Config.DEFEND_RADIUS:
			f.muster(tc)
			f.muster_left = Config.DEFEND_TIME
			n += 1
	# An idle Zeus close by comes too (v0.4.135); one you've given orders keeps to them.
	if zeus_alive() and zeus.path.is_empty() and zeus.foe == null and zeus.guard_post.x < 0 \
			and zeus.throne_target.x < 0 and not possessed \
			and zeus.position.distance_to(GameMap.cell_to_world(tc)) <= Config.DEFEND_RADIUS:
		var e := nearest_enemy(GameMap.cell_to_world(tc), 4.0)
		if e != null:
			zeus.order_attack(e)
			n += 1
	return n

## The Throne's full health: less in the Glass Throne challenge (v0.4.266).
func throne_max() -> float:
	return float(Challenges.rule("throne_hp", Config.THRONE_HP))

func check_end() -> void:
	## You lose only when Zeus is dead AND the Throne is destroyed (either order).
	if result != "":
		return
	if zeus.dead and throne_hp <= 0.0:
		_finish("lost")
	elif poseidon and poseidon.dead and rival_throne_hp <= 0.0:
		_finish("won")

func _apply_challenge() -> void:
	## A one-off challenge's rules (v0.4.266).
	if Challenges.current == "" or not Challenges.LIST.has(Challenges.current):
		return
	throne_hp = throne_max()
	offerings = int(Challenges.rule("offerings", offerings))
	faith = float(Challenges.rule("faith", faith))
	faith_earned = 0.0
	raid_in = float(Challenges.rule("raid_first", raid_in))
	announce.call_deferred("Challenge: %s. %s" % [Challenges.LIST[Challenges.current]["name"], Challenges.LIST[Challenges.current]["text"]], Color(1.0, 0.85, 0.5))

func _finish(r: String) -> void:
	result = r
	if r == "won" and Challenges.current != "" and get_tree().current_scene == self:
		Challenges.record_win(Challenges.record_key(self), stats["time"])
		if Challenges.LIST.has(Challenges.current):
			Achievements.unlock("challenger", self)
		if Challenges.LIST.keys().all(func(k): return Challenges.records().has(k)):
			Achievements.unlock("all_challenges", self)
	if r == "won" and get_tree().current_scene == self and custom_map.is_empty() and map_seed == 0:   # not in tests
		load("res://scripts/ui/title.gd").record_level_reached(level + 1)
	if get_tree().current_scene == self:   # real games only, not tests
		Achievements.finished(self, r == "won")
	Sfx.ui("victory" if r == "won" else "defeat")
	if r == "won":
		RivalLines.zeus_says(self, "win")
		for group in [followers, acolytes, [zeus]]:
			for u in group:
				if is_instance_valid(u) and not hand.has(u):
					u.cheer()
	Music.play_mood("victory" if r == "won" else "defeat", true)
	_show_end_screen()


# ---------- powers ----------

func power_base_cost(p: int) -> int:
	match p:
		Powers.LIGHTNING: return Config.LIGHTNING_COST
		Powers.SUMMON: return Config.SUMMON_COST + Config.SUMMON_COST_STEP * acolytes.size()
		Powers.FAVOR: return Config.FAVOR_COST
		Powers.THUNDERCLAP: return Config.THUNDERCLAP_COST
		Powers.CALL: return Config.CALL_COST
		Powers.POSSESS: return Config.POSSESS_COST
		Powers.SIGHT: return Config.SIGHT_COST
	return 0

func power_cost(p: int, at: Vector3) -> int:
	## Cheaper when cast close to Zeus.
	var cost := int(power_base_cost(p) * Biomes.mod("power_cost"))   # half price in a thunderstorm (v0.4.201)
	if zeus_alive() and Vector2(at.x - zeus.position.x, at.z - zeus.position.z).length() <= Config.POWER_NEAR_ZEUS:
		cost = int(cost * (1.0 - Config.POWER_NEAR_DISCOUNT))
	return cost

func power_unlocked(p: int) -> bool:
	return faith_earned >= float(Config.POWER_UNLOCK.get(p, 0))

func power_available(p: int) -> bool:
	return Gods.has_power(p) and power_unlocked(p) and (p == Powers.SUMMON or zeus_alive())

func select_power(p: int) -> void:
	if p >= 0 and not power_available(p):
		return
	selected_power = -1 if p == selected_power else p
	if selected_power >= 0:
		room_tool = -1
		if panel:
			panel.set_tool(-1)
	if panel:
		panel.set_power(selected_power)

func cast_power(p: int, c: Vector2i, target: Unit = null) -> bool:
	if result != "" or not power_available(p) or not map.in_bounds(c):
		return false
	if not map.is_revealed(c) and p != Powers.SIGHT:
		return false   # the gods can only strike what they can see
	var at := GameMap.cell_to_world(c)
	var cost := power_cost(p, at)
	if faith < cost:
		return false
	match p:
		Powers.LIGHTNING:
			for e in enemies_near(at, 1.6 if Blessings.has("thunder") else 0.9):
				e.take_damage(Config.LIGHTNING_DAMAGE, zeus if zeus_alive() else null)   # Zeus's bolt: his kill
			if map.rival_throne_cells.has(c):
				damage_rival_throne(Config.LIGHTNING_DAMAGE * Config.LIGHTNING_THRONE_FACTOR)
			Effects.lightning(self, at)
			Sfx.at("lightning", at)
			rig.shake(0.55, at)
		Powers.SUMMON:
			if not map.is_owned(c):
				return false
			spawn_acolyte(c)
			summons += 1
			Effects.sparkle(self, at, Color(1.0, 0.9, 0.6))
			Sfx.at("summon", at)
		Powers.FAVOR:
			if target == null or target.faction != 0 or target.dead:
				return false
			target.heal(target.max_hp)
			target.favor = Config.FAVOR_TIME
			Effects.sparkle(self, target.position, Color(0.6, 0.85, 1.0))
			Sfx.at("favor", target.position)
		Powers.THUNDERCLAP:
			for e in enemies_near(at, Config.THUNDERCLAP_RADIUS):
				e.stunned = Config.THUNDERCLAP_STUN
			Effects.ring(self, at, Config.THUNDERCLAP_RADIUS)
			Sfx.at("thunderclap", at)
		Powers.CALL:
			if not map.is_walkable(c):
				return false
			var n := 0
			for f in followers:
				if is_instance_valid(f) and not hand.has(f):
					f.muster(c)
					n += 1
			Effects.banner(self, at, Config.CALL_TIME)
			Sfx.ui("alarm", -8.0)
			announce("Call to Arms! %s on the way." % count_of(n, "follower", " is", " are"), Color(1.0, 0.8, 0.4))
		Powers.SIGHT:
			map.reveal_circle(c, Config.SIGHT_RADIUS)
			Effects.ring(self, at, Config.SIGHT_RADIUS, Color(0.9, 0.85, 0.5, 0.8))
			Sfx.ui("chime", -6.0)
			announce("Zeus's eagle circles overhead and the rock gives up its secrets.", Color(0.9, 0.85, 0.5))
		Powers.POSSESS:
			if not (target is Follower) or target.dead or hand.has(target):
				return false
			faith -= cost
			select_power(-1)
			start_possession(target)
			return true
	faith -= cost
	return true

# ---------- possession (v0.4.28) ----------

var possessed: Follower = null
var _possess_cam: Camera3D
var _crosshair: Label

func start_possession(f: Follower) -> void:
	if possessed:
		end_possession()
	possessed = f
	f.possessed = true
	f._end_activity()
	f.state = Follower.State.IDLE
	f.path.clear()
	f.foe = null
	_possess_cam = Camera3D.new()
	_possess_cam.fov = 70.0
	f.add_child(_possess_cam)
	# Just behind and above the follower's head, looking the way they face (+Z).
	_possess_cam.position = Vector3(0, 2.1, -2.0)
	_possess_cam.rotation = Vector3(deg_to_rad(-24.0), PI, 0)
	_possess_cam.current = true
	rig.set_process(false)
	rig.set_process_unhandled_input(false)
	zeus.selected = false
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_crosshair = Label.new()
	_crosshair.text = "+"
	_crosshair.add_theme_font_size_override("font_size", 28)
	_crosshair.add_theme_color_override("font_outline_color", Color.BLACK)
	_crosshair.add_theme_constant_override("outline_size", 4)
	_crosshair.anchor_left = 0.5
	_crosshair.anchor_top = 0.5
	_crosshair.anchor_right = 0.5
	_crosshair.anchor_bottom = 0.5
	_crosshair.position = Vector2(-8, -95)   # above the follower's head
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.get_parent().add_child(_crosshair)
	Sfx.ui("favor", -6.0)
	announce("You possess a %s. WASD walk, mouse turns, click strikes, Esc leaves." % [f.kind_name()], Color(0.8, 0.9, 1.0))

func end_possession() -> void:
	if possessed == null:
		return
	if is_instance_valid(possessed):
		possessed.possessed = false
		possessed.path.clear()
		rig.position = Vector3(possessed.position.x, 0, possessed.position.z)
	possessed = null
	if is_instance_valid(_possess_cam):
		_possess_cam.queue_free()
	_possess_cam = null
	if is_instance_valid(_crosshair):
		_crosshair.queue_free()
	_crosshair = null
	rig.camera.current = true
	rig.set_process(true)
	rig.set_process_unhandled_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _tick_possession(delta: float) -> void:
	var f := possessed
	if not is_instance_valid(f) or f.dead or not zeus_alive() or result != "":
		end_possession()
		return
	if Config.POSSESS_DRAIN > 0.0:
		faith -= Config.POSSESS_DRAIN * delta
	if Config.POSSESS_DRAIN > 0.0 and faith <= 0.0:
		faith = 0.0
		end_possession()
		announce("Your Faith ran out and the vision fades.", Color(1.0, 0.7, 0.5))
		return
	if f.stunned > 0.0:
		return
	var move := Vector2.ZERO
	if Keys.held("pan_up") or Input.is_physical_key_pressed(KEY_UP): move.y += 1
	if Keys.held("pan_down") or Input.is_physical_key_pressed(KEY_DOWN): move.y -= 1
	if Keys.held("pan_left") or Input.is_physical_key_pressed(KEY_LEFT): move.x += 1
	if Keys.held("pan_right") or Input.is_physical_key_pressed(KEY_RIGHT): move.x -= 1
	if Keys.held("turn_left"): f.rotation.y += 2.0 * delta
	if Keys.held("turn_right"): f.rotation.y -= 2.0 * delta
	if move != Vector2.ZERO:
		possess_step(move.normalized(), delta)

func possess_step(move: Vector2, delta: float) -> void:
	## move.y = forward, move.x = left, relative to where the follower faces.
	var f := possessed
	var fwd := Vector3(sin(f.rotation.y), 0, cos(f.rotation.y))
	var left := Vector3(fwd.z, 0, -fwd.x)
	var step := (fwd * move.y + left * move.x) * f.speed * 1.2 * delta
	f.walk_anim(delta)
	# Slide along walls: try each axis on its own.
	for d in [Vector3(step.x, 0, 0), Vector3(0, 0, step.z)]:
		var p: Vector3 = f.position + d
		var probe: Vector3 = p + d.normalized() * 0.25 if d.length() > 0.0 else p
		if map.is_walkable(GameMap.world_to_cell(probe)):
			f.position = p

func possess_strike() -> bool:
	## Attack the enemy most in front of the possessed follower, if one is in reach.
	var f := possessed
	if f == null or not is_instance_valid(f):
		return false
	var fwd := Vector3(sin(f.rotation.y), 0, cos(f.rotation.y))
	var best: Unit = null
	var best_score := -1.0
	for e in enemies_near(f.position, f.attack_range + 0.4):
		var to: Vector3 = e.position - f.position
		to.y = 0
		var facing := fwd.dot(to.normalized()) if to.length() > 0.01 else 1.0
		if facing > 0.5 and facing > best_score:
			best = e
			best_score = facing
	if best and f._attack_timer <= 0.0:
		var keep_yaw := f.rotation.y
		f.attack(best)
		f.rotation.y = keep_yaw
		return true
	# Hoplites can also hack at Poseidon's Throne.
	if f.kind == Follower.Kind.HOPLITE and f._attack_timer <= 0.0:
		var tc: Vector2i = rival_throne_near(f.position, 1.6)
		if tc.x >= 0:
			f._attack_timer = f.attack_cooldown
			damage_rival_throne(f.damage * f.strength() * Config.FOLLOWER_THRONE_FACTOR)
			Sfx.at("hit", f.position, -6.0)
			return true
	return false

func enemies_near(at: Vector3, radius: float) -> Array[Unit]:
	var out: Array[Unit] = []
	var pool: Array = enemies.duplicate()
	if poseidon:
		pool.append(poseidon)
	for e in pool:
		if is_instance_valid(e) and not e.dead and Vector2(e.position.x - at.x, e.position.z - at.z).length() <= radius:
			out.append(e)
	return out

# ---------- traps (v0.4.30) ----------

var trap_rearm := {}   # trap tile -> seconds until it can spring again
var _trap_announced := false

var fires := {}   # cell -> [seconds left, flame node] (Greek Fire, v0.4.85)

func _ignite(c: Vector2i) -> void:
	var flame := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = Config.FIRE_RADIUS
	sm.height = 0.8
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.5, 0.1, 0.55)
	sm.material = mat
	flame.mesh = sm
	flame.position = GameMap.cell_to_world(c) + Vector3(0, 0.3, 0)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.55, 0.2)
	light.light_energy = 2.5
	light.omni_range = 3.5
	flame.add_child(light)
	add_child(flame)
	if fires.has(c) and is_instance_valid(fires[c][1]):
		fires[c][1].queue_free()
	fires[c] = [Config.FIRE_TIME, flame]

func _tick_fires(delta: float) -> void:
	for c in fires.keys():
		var f: Array = fires[c]
		f[0] -= delta
		var at := GameMap.cell_to_world(c)
		for e in enemies_near(at, Config.FIRE_RADIUS):
			e.take_damage(Config.FIRE_DPS * delta)
		if is_instance_valid(f[1]):
			f[1].scale = Vector3.ONE * (0.85 + 0.15 * sin(stats["time"] * 17.0))
		if f[0] <= 0.0:
			if is_instance_valid(f[1]):
				f[1].queue_free()
			fires.erase(c)

var boulders: Array = []   # [node, from cell, dir, tiles rolled, hit dict, tiles to go]

func boulder_dir(c: Vector2i) -> Array:
	## The direction with the longest open run from the trap: [dir, tiles].
	var best := Vector2i.ZERO
	var best_n := 0
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n := 0
		while n < Config.BOULDER_RANGE and map.is_walkable(c + d * (n + 1)):
			n += 1
		if n > best_n:
			best_n = n
			best = d
	return [best, best_n]

func _roll_boulder(c: Vector2i) -> void:
	## Release the stone: it rolls down the longest open tunnel, crushing Tidecallers (v0.4.117).
	var bd: Array = boulder_dir(c)
	var stone := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.38
	sm.height = 0.76
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.58, 0.5)
	sm.material = TileArt.grit(mat, true)
	stone.mesh = sm
	add_child(stone)
	stone.position = GameMap.cell_to_world(c) + Vector3(0, 0.38, 0)
	boulders.append([stone, c, bd[0], 0.0, {}, float(bd[1])])
	Sfx.at("rock_break", stone.position, 0.0)
	Effects.pop(self, stone.position + Vector3(0, 0.8, 0), "Boulder!", Color(0.9, 0.85, 0.7))
	_crush(boulders.back())

func _crush(b: Array) -> void:
	var stone: MeshInstance3D = b[0]
	for e in enemies_near(stone.position, 0.75):
		if not b[4].has(e):
			b[4][e] = true
			e.take_damage(Config.BOULDER_DAMAGE)
			e.stunned = maxf(e.stunned, 0.8)

func _tick_boulders(delta: float) -> void:
	for b in boulders.duplicate():
		var stone: MeshInstance3D = b[0]
		var dir: Vector2i = b[2]
		b[3] = float(b[3]) + Config.BOULDER_SPEED * delta
		if not is_instance_valid(stone):
			boulders.erase(b)
			continue
		if float(b[3]) >= float(b[5]):
			b[3] = b[5]
		stone.position = GameMap.cell_to_world(b[1]) + Vector3(dir.x, 0, dir.y) * float(b[3]) + Vector3(0, 0.38, 0)
		stone.rotate(Vector3(dir.y, 0, -dir.x).normalized() if dir != Vector2i.ZERO else Vector3.RIGHT, -Config.BOULDER_SPEED * delta / 0.38)
		_crush(b)
		if float(b[3]) >= float(b[5]):
			Sfx.at("rock_break", stone.position, -4.0)
			stone.queue_free()
			boulders.erase(b)

func _tick_traps(delta: float) -> void:
	_tick_fires(delta)
	_tick_boulders(delta)
	for c in trap_rearm.keys():
		trap_rearm[c] -= delta
		if trap_rearm[c] <= 0.0:
			trap_rearm.erase(c)
	for e in enemies:
		if not is_instance_valid(e) or e.dead or e.subdued or e.carrier != null:
			continue
		var c: Vector2i = e.cell()
		var r := map.room_at(c)
		if not Rooms.is_trap(r) or trap_rearm.has(c):
			continue
		spring_trap(c, r)

func _leave_statue(at: Vector3) -> void:
	var st := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 0.2
	cm.height = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.6, 0.57)
	cm.material = TileArt.grit(mat, true)
	st.mesh = cm
	add_child(st)
	st.position = at + Vector3(0, 0.45, 0)

func spring_trap(c: Vector2i, r: int) -> void:
	var at := GameMap.cell_to_world(c)
	Sfx.at("trap", at, -4.0)
	match r:
		Rooms.SPIKES:
			trap_rearm[c] = Config.SPIKES_REARM
			for e in enemies_near(at, 0.75):
				e.take_damage(Config.SPIKES_DAMAGE)
			Sfx.at("hit", at, 0.0)
			Effects.pop(self, at + Vector3(0, 1.0, 0), "Spikes!", Color(0.9, 0.7, 0.4))
		Rooms.FIRE:
			trap_rearm[c] = Config.FIRE_REARM
			_ignite(c)
			Sfx.at("fire", at, -2.0)
		Rooms.BOULDER:
			trap_rearm[c] = Config.BOULDER_REARM
			_roll_boulder(c)
		Rooms.GAZE:
			trap_rearm[c] = Config.GAZE_REARM
			for e in enemies_near(at, Config.GAZE_RADIUS):
				e.stunned = maxf(e.stunned, Config.GAZE_STUN)
				if e is Enemy and e.hp < e.max_hp * Config.GAZE_PETRIFY_HP and e.kind != Enemy.Kind.POSEIDON \
						and e.kind != Enemy.Kind.WYRM and e.kind != Enemy.Kind.MINOTAUR:
					# The badly wounded can't look away: turned to stone (v0.4.142).
					Effects.pop(self, e.position + Vector3(0, 1.4, 0), "Turned to stone!", Color(0.75, 0.75, 0.7))
					_leave_statue(e.position)
					stats["petrified"] = int(stats.get("petrified", 0)) + 1
					e.petrified = true
					Sfx.at("petrify", e.position)
					e.take_damage(1e6)
			Effects.ring(self, at, Config.GAZE_RADIUS, Color(0.4, 1.0, 0.4, 0.9))
			Sfx.at("thunderclap", at, -6.0)
	if not _trap_announced:
		_trap_announced = true
		announce("A %s caught the Tidecallers!" % Rooms.INFO[r]["label"], Color(0.8, 1.0, 0.6), at)

# ---------- omens (v0.4.32) ----------

const OMENS := ["festival", "harvest", "calm_seas", "pilgrim", "storm_surge", "golden_rain", "eclipse"]
var eclipse_left := 0.0   # Bad omen (v0.4.286): followers' mood sinks a little faster
var omen_in := Config.OMEN_FIRST
var festival_left := 0.0

# ---------- trials of Zeus (v0.4.109) ----------

var trial := {}                   # the trial under way: kind, need, base, left, reward_faith, reward_gold
var trial_in := Config.TRIAL_FIRST
var trials_won := 0

func trial_progress() -> int:
	match str(trial.get("kind", "")):
		"slay": return int(stats["slain"]) - int(trial["base"])
		"gold": return int(stats["gold"]) - int(trial["base"])
		"convert": return int(stats["converted"]) - int(trial["base"])
		"build": return map.rooms.size() - int(trial["base"])
		"repel": return raids_repelled - int(trial["base"])
	return 0

func trial_text() -> String:
	if trial.is_empty():
		return ""
	var what := ""
	match str(trial["kind"]):
		"slay": what = "slay %d Tidecallers" % trial["need"]
		"gold": what = "mine %d gold" % trial["need"]
		"convert": what = "convert %d captive" % trial["need"]
		"build": what = "build %d new room tiles" % trial["need"]
		"repel": what = "repel the next raid"
	return "Trial of Zeus: %s (%d/%d), %ds left" % [what, mini(trial_progress(), trial["need"]), trial["need"], int(trial["left"])]

func start_trial(kind := "") -> void:
	if kind == "":
		var kinds: Array[String] = ["gold"]
		if raids_sent >= 1:
			kinds.append("slay")
		if map.room_count(Rooms.PRISON) > 0:
			kinds.append("convert")
		if offerings >= 600:
			kinds.append("build")
		if rival_throne_hp > 0.0 and raids_sent >= 1 and raid_in < Config.TRIAL_TIME["repel"] - 60.0:
			kinds.append("repel")
		kind = kinds[_rng.randi() % kinds.size()]
	var t := {"kind": kind, "left": Config.TRIAL_TIME[kind], "reward_faith": 0, "reward_gold": 0}
	match kind:
		"slay":
			t["need"] = 3 + raids_sent / 2
			t["base"] = stats["slain"]
			t["reward_faith"] = Config.TRIAL_FAITH
		"gold":
			t["need"] = Config.TRIAL_GOLD + 100 * trials_won
			t["base"] = stats["gold"]
			t["reward_faith"] = Config.TRIAL_FAITH
		"convert":
			t["need"] = 1
			t["base"] = stats["converted"]
			t["reward_gold"] = Config.TRIAL_REWARD_GOLD
		"build":
			t["need"] = 12
			t["base"] = map.rooms.size()
			t["reward_faith"] = Config.TRIAL_FAITH
		"repel":
			t["need"] = 1
			t["base"] = raids_repelled
			t["reward_gold"] = Config.TRIAL_REWARD_GOLD
	trial = t
	Sfx.ui("favor")
	announce(trial_text().replace(", %ds left" % int(t["left"]), "") + " within %d minutes. Reward: %s." % [int(t["left"]) / 60, trial_reward_text()], Color(1.0, 0.85, 0.4))

func trial_reward_text() -> String:
	if int(trial.get("reward_gold", 0)) > 0:
		return "%d Offerings" % trial["reward_gold"]
	return "%d Faith" % trial.get("reward_faith", 0)

var gift_in := Config.GIFT_EVERY

func _tick_gifts(delta: float) -> void:
	## Pilgrims passing a renowned temple leave gifts at the Gate (v0.4.134).
	gift_in -= delta
	if gift_in > 0.0:
		return
	gift_in = Config.GIFT_EVERY
	if not map.gate_owned:
		return
	var gold := mini(Config.GIFT_MAX, int(renown() * Config.GIFT_PER_RENOWN))
	if gold < 10:
		return
	var got := deposit(gold)
	if got > 0:
		Sfx.at("gold", GameMap.cell_to_world(map.gate_center()), -4.0)
		announce("Passing pilgrims leave %d gold at your Gate, drawn by your temple's renown." % got, Color(1.0, 0.85, 0.4), GameMap.cell_to_world(map.gate_center()))

func _tick_trials(delta: float) -> void:
	if trial.is_empty():
		trial_in -= delta
		if trial_in <= 0.0:
			if not _calm_ok():
				trial_in = 20.0
				return
			trial_in = Config.TRIAL_EVERY
			_mark_event()
			start_trial()
		return
	trial["left"] = float(trial["left"]) - delta
	if trial_progress() >= int(trial["need"]):
		trials_won += 1
		var msg := trial_reward_text()
		faith += int(trial["reward_faith"])
		if int(trial["reward_gold"]) > 0:
			deposit(int(trial["reward_gold"]))
		trial = {}
		Sfx.ui("chime")
		announce("Trial of Zeus passed! %s." % msg, Color(0.6, 1.0, 0.6))
	elif float(trial["left"]) <= 0.0:
		trial = {}
		announce("The Trial of Zeus has passed unmet. Another will come.", Color(0.8, 0.75, 0.6))

# ---------- research (v0.4.143) ----------

var researched := {}          # room type -> true once discovered
var shrine_research := 0.0    # points toward the Shrine's current discovery
var forge_research := 0.0     # forge work toward the current trap

func room_unlocked(r: int) -> bool:
	return r < 0 or Settings.unlock_all or r in Rooms.BASE or researched.has(r)

func _next_research(list: Array) -> Array:
	for item in list:
		if not room_unlocked(item[0]):
			return item
	return []

func shrine_target() -> Array:
	return _next_research(Rooms.SHRINE_RESEARCH)

func forge_target() -> Array:
	return _next_research(Rooms.FORGE_RESEARCH)

func add_research(points: float) -> void:
	var t := shrine_target()
	if t.is_empty():
		return
	shrine_research += points
	if shrine_research >= float(t[1]):
		shrine_research = 0.0
		_discover(t[0], "Your followers at the Shrine")

func _discover(r: int, who: String) -> void:
	researched[r] = true
	Sfx.ui("favor")
	announce("%s have discovered the %s!" % [who, Rooms.INFO[r]["label"]], Color(1.0, 0.9, 0.5))

func research_text() -> String:
	var lines: Array[String] = []
	var st := shrine_target()
	if not st.is_empty():
		lines.append("Shrine research: %s %d%%" % [Rooms.INFO[st[0]].get("short", Rooms.INFO[st[0]]["label"]), int(100.0 * shrine_research / float(st[1]))])
	var ft := forge_target()
	if not ft.is_empty() and room_unlocked(Rooms.FORGE):
		lines.append("Forge research: %s %d%%" % [Rooms.INFO[ft[0]].get("short", Rooms.INFO[ft[0]]["label"]), int(100.0 * forge_research / float(ft[1]))])
	return "\n".join(lines)

# ---------- the Forge (v0.4.72) ----------

var forge_progress := 0.0

func forge_work(amount: float) -> void:
	## A Cyclops hammering at the Forge. Every FORGE_ARMS_TIME of work arms one follower.
	## While traps remain undiscovered, half the work goes into working them out (v0.4.143).
	if Blessings.has("anvil"):
		amount *= 1.5
	var ft := forge_target()
	if not ft.is_empty():
		forge_research += amount * 0.5
		amount *= 0.5
		if forge_research >= float(ft[1]):
			forge_research = 0.0
			_discover(ft[0], "Your smiths at the Forge")
	var target := _next_unarmed()
	if target == null:
		forge_progress = minf(forge_progress + amount, Config.FORGE_ARMS_TIME)
		return
	forge_progress += amount
	if forge_progress >= Config.FORGE_ARMS_TIME:
		forge_progress -= Config.FORGE_ARMS_TIME
		target.give_arms()
		stats["armed"] = stats.get("armed", 0) + 1
		Sfx.at("hit", target.position)
		Effects.pop(self, target.position + Vector3(0, 1.5, 0), "Bronze Arms!", Color(0.95, 0.7, 0.35), true)
		announce("The Cyclopes forged Bronze Arms for %s." % _who(target), Color(0.95, 0.75, 0.45), target.position)

func _next_unarmed() -> Follower:
	## Hoplites first (they hold the line), then Archers, Oracles, Supplicants. Highest level first.
	var best: Follower = null
	var best_score := -INF
	const ORDER := {0: 400.0, 2: 300.0, 1: 200.0, 3: 100.0, 4: 0.0}
	for f in followers:
		if is_instance_valid(f) and not f.armed and f.state != Follower.State.LEAVING and not f.dead:
			var sc: float = ORDER.get(f.kind, 0.0) + f.level
			if sc > best_score:
				best_score = sc
				best = f
	return best

var wish := {}   # the current prayer (v0.4.305): {"who": Follower, "kind": String, "left": float}
var _wish_t := Config.WISH_EVERY

## Prayers (v0.4.305, was wishes): a follower begs for something. Answering costs you;
## ignoring it costs them a little mood, which is their problem.
const PRAYERS := {
	"feast":   {"ask": "prays for a feast", "cost": 150, "pay": "gold"},
	"healing": {"ask": "prays for healing", "cost": 100, "pay": "faith"},
	"courage": {"ask": "prays for courage", "cost": 120, "pay": "faith"},
	"wages":   {"ask": "prays for a pay rise", "cost": 200, "pay": "gold"},
}
func make_wish(who: Follower = null) -> bool:
	var pool: Array = followers.filter(func(f): return is_instance_valid(f) and not f.dead and f.state != Follower.State.LEAVING)
	if pool.is_empty():
		return false
	if who == null:
		who = pool[_rng.randi() % pool.size()]
	var k: String = PRAYERS.keys()[_rng.randi() % PRAYERS.size()]
	wish = {"who": who, "kind": k, "left": Config.WISH_TIME}
	who._show_need()
	announce("A %s %s. Answer it in the Temple tab (%s), or don't." % [who.kind_name(), PRAYERS[k]["ask"], prayer_cost_text()], Color(0.95, 0.85, 1.0), who.position)
	return true

func prayer_cost_text() -> String:
	if wish.is_empty():
		return ""
	var pr: Dictionary = PRAYERS[wish["kind"]]
	return "%d %s" % [pr["cost"], "gold" if pr["pay"] == "gold" else "Faith"]

func can_answer_prayer() -> bool:
	if wish.is_empty():
		return false
	var pr: Dictionary = PRAYERS[wish["kind"]]
	return offerings >= int(pr["cost"]) if pr["pay"] == "gold" else faith >= float(pr["cost"])

## Pays for the current prayer and grants it to the whole temple.
func answer_prayer() -> bool:
	if not can_answer_prayer():
		if not wish.is_empty():
			announce("You can't afford %s. Divine, but broke." % prayer_cost_text(), Color(1.0, 0.6, 0.4))
		return false
	var k: String = wish["kind"]
	var pr: Dictionary = PRAYERS[k]
	if pr["pay"] == "gold":
		offerings -= int(pr["cost"])
	else:
		faith -= float(pr["cost"])
	for f in followers:
		if not is_instance_valid(f) or f.dead:
			continue
		f.mood = minf(100.0, f.mood + Config.WISH_MOOD_ALL)
		match k:
			"feast":
				f.hunger = 0.0
			"healing":
				f.heal(f.max_hp)
			"courage":
				f.favor = maxf(f.favor, 20.0)
			"wages":
				f.mood = minf(100.0, f.mood + Config.WISH_MOOD_ALL)
	stats["wishes"] = int(stats.get("wishes", 0)) + 1
	var who = wish["who"]
	var at: Vector3 = who.position if is_instance_valid(who) else Vector3.INF
	if at != Vector3.INF:
		Effects.ring(self, at, 2.0, Color(1.0, 0.85, 1.0, 0.9))
		Sfx.at("chime", at)
	announce(Gods.line("prayer_" + k), Color(1.0, 0.85, 1.0), at)
	wish = {}
	if is_instance_valid(who):
		who._show_need()
	return true

func ignore_prayer() -> void:
	if not wish.is_empty():
		wish["left"] = 0.0
		_tick_wishes(0.0)

func _tick_wishes(delta: float) -> void:
	if wish.is_empty():
		_wish_t -= delta
		if _wish_t <= 0.0:
			if not _calm_ok():
				_wish_t = 20.0
				return
			_wish_t = Config.WISH_EVERY
			_mark_event()
			if followers.size() >= 3:
				make_wish()
		return
	var who = wish["who"]
	if not is_instance_valid(who) or who.dead:
		wish = {}
		return
	wish["left"] = float(wish["left"]) - delta
	if float(wish["left"]) <= 0.0:
		who.mood = maxf(1.0, who.mood - Config.WISH_SNUB)
		announce(Gods.line("ignored"), Color(0.7, 0.7, 0.75))
		wish = {}
		who._show_need()

var _roster: CanvasLayer = null

## Every follower by name, level, kills, mood and friend (v0.4.304). Click a name to find them.
func toggle_roster() -> void:
	if is_instance_valid(_roster):
		_roster.queue_free()
		_roster = null
		return
	_roster = CanvasLayer.new()
	_roster.layer = 65
	add_child(_roster)
	var panel := PanelContainer.new()
	panel.name = "Roster"
	var vs := get_viewport().get_visible_rect().size
	panel.position = Vector2(SidePanel.WIDTH + 20, 130)   # below the on-screen messages (v0.4.340)
	panel.custom_minimum_size = Vector2(minf(620, vs.x - SidePanel.WIDTH - 40), minf(560, vs.y - 190))
	_roster.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var title := Label.new()
	var alive: Array = followers.filter(func(f): return is_instance_valid(f) and not f.dead)
	var bill := 0
	for f in alive:
		bill += f.wage()
	title.text = "Roster  (%d followers, for now. Wages %d a payday)" % [alive.size(), bill]
	title.add_theme_font_size_override("font_size", 20)
	UiArt.titled(title)
	v.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	scroll.add_child(grid)
	for h in ["Follower", "Level", "Kills", "Mood", "Wage"]:
		var hl := Label.new()
		hl.text = h
		hl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
		grid.add_child(hl)
	var list: Array = followers.filter(func(f): return is_instance_valid(f) and not f.dead)
	list.sort_custom(func(a, b): return a.level > b.level or (a.level == b.level and a.kills > b.kills))
	for f in list:
		var nb := Button.new()
		nb.text = f.display_name()
		nb.flat = true
		nb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		nb.focus_mode = Control.FOCUS_NONE
		nb.tooltip_text = (f.quirk_text() + "\n" if f.quirk_text() != "" else "") + "Click to find it."
		nb.pressed.connect(func():
			if is_instance_valid(f):
				rig.position = Vector3(f.position.x, 0, f.position.z))
		grid.add_child(nb)
		var cols := [str(f.level) + (" (Hero)" if f.hero_name != "" else ""), str(f.kills), str(int(f.mood)), str(f.wage())]
		for ci in cols.size():
			var l := Label.new()
			l.text = cols[ci]
			if ci == 2 and f.mood < Config.NEED_ANGRY_MOOD:
				l.add_theme_color_override("font_color", Color(1.0, 0.45, 0.35))
			grid.add_child(l)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(toggle_roster)
	v.add_child(close)

func focus_wish() -> bool:
	if wish.is_empty() or not is_instance_valid(wish["who"]):
		return false
	var who: Follower = wish["who"]
	rig.position = Vector3(who.position.x, 0, who.position.z)
	Effects.ring(self, who.position, 1.2, Color(1.0, 0.85, 1.0, 0.9))
	return true

func wish_line() -> String:
	if wish.is_empty() or not is_instance_valid(wish["who"]):
		return ""
	var t := int(wish["left"])
	return fix_articles("Prayer: a %s %s (%d:%02d)" % [wish["who"].kind_name(), PRAYERS[wish["kind"]]["ask"], t / 60, t % 60])

var _friend_t := Config.FRIEND_EVERY

## Now and then two followers who spend time together become friends (v0.4.299).
func _tick_friends(delta: float) -> void:
	_friend_t -= delta
	if _friend_t > 0.0:
		return
	_friend_t = Config.FRIEND_EVERY
	if _rng.randf() >= Config.FRIEND_CHANCE:
		return
	try_befriend()

func try_befriend() -> bool:
	var lonely: Array = followers.filter(func(f): return is_instance_valid(f) and not f.dead and not is_instance_valid(f.friend) and f.state != Follower.State.LEAVING)
	lonely.shuffle()
	for a in lonely:
		for b in lonely:
			if a != b and a.position.distance_to(b.position) <= Config.FRIEND_RADIUS:
				a.friend = b
				b.friend = a
				note(Gods.line("friends"), Color(0.85, 0.95, 0.75))
				Effects.ring(self, (a.position + b.position) * 0.5, 1.0, Color(1.0, 0.75, 0.85, 0.8))
				return true
	return false

var _last_event_t := -1000.0
var _death_lines := {}   # kind name -> [last death line, time], so a bloodbath reads "(x3)"

## Trials, prayers and omens wait their turn (v0.4.326): never two within EVENT_GAP seconds,
## and not while raiders are inside your temple.
func _calm_ok() -> bool:
	if float(stats.get("time", 0.0)) - _last_event_t < Config.EVENT_GAP:
		return false
	return not raiders_inside()

## True while live raiders stand on your claimed floor (prisoners don't count).
func raiders_inside() -> bool:
	for e in enemies:
		if is_instance_valid(e) and not e.dead and not e.subdued and map.room_at(e.cell()) != Rooms.PRISON and map.get_tile(e.cell()) in [Tiles.CLAIMED, Tiles.THRONE]:
			return true
	return false

func _mark_event() -> void:
	_last_event_t = float(stats.get("time", 0.0))

func _tick_omens(delta: float) -> void:
	festival_left = maxf(0.0, festival_left - delta)
	eclipse_left = maxf(0.0, eclipse_left - delta)
	omen_in -= delta
	if omen_in > 0.0:
		return
	if not _calm_ok():
		omen_in = 20.0
		return
	_mark_event()
	omen_in = _rng.randf_range(Config.OMEN_INTERVAL[0], Config.OMEN_INTERVAL[1])
	var options: Array = OMENS.filter(func(o): return omen_possible(o))
	if not options.is_empty():
		trigger_omen(options[_rng.randi() % options.size()])

func omen_possible(id: String) -> bool:
	match id:
		"festival": return followers.size() > 0
		"harvest": return map.room_count(Rooms.GROVE) > 0
		"calm_seas", "storm_surge": return rival_throne_hp > 0.0 and raid_in > 90.0
		"pilgrim": return map.gate_owned and not eligible_kinds().is_empty()
		"golden_rain": return true
		"eclipse": return followers.size() > 2 and eclipse_left <= 0.0
	return false

func trigger_omen(id: String) -> void:
	var col := Color(0.95, 0.85, 1.0)
	match id:
		"festival":
			festival_left = Config.FESTIVAL_TIME
			for f in followers:
				if is_instance_valid(f):
					f.mood = minf(100.0, f.mood + Config.FESTIVAL_MOOD)
			announce("Omen: a Festival of Zeus! Followers rejoice and Oracles pray twice as hard for a minute.", col)
		"harvest":
			var groves := map.room_cells(Rooms.GROVE)
			for i in Config.HARVEST_OLIVES:
				var g: Vector2i = groves[_rng.randi() % groves.size()]
				map.spawn_olive(GameMap.cell_to_world(g) + Vector3(_rng.randf_range(-0.35, 0.35), 0, _rng.randf_range(-0.35, 0.35)), g)
			announce("Omen: a bountiful harvest! Olives fall from every tree.", col, GameMap.cell_to_world(groves[0]))
		"calm_seas":
			raid_in += Config.CALM_SEAS_DELAY
			announce("Omen: calm seas. Poseidon's next raid is delayed.", col)
		"storm_surge":
			raid_in = maxf(20.0, raid_in - Config.STORM_SURGE_HURRY)
			announce("Bad omen: a storm surge! Poseidon's next raid comes sooner.", Color(1.0, 0.65, 0.45))
		"pilgrim":
			var kinds := eligible_kinds()
			var f := spawn_follower(kinds[_rng.randi() % kinds.size()], map.gate_center())
			Sfx.at("chime", f.position)
			announce("Omen: %s, a wanderer, arrives unbidden at the Pilgrim Gate." % _who(f), col, f.position)
		"golden_rain":
			# Zeus showers gold on his temple: a few piles land on your floor (v0.4.286).
			for i in 5:
				var spot := map.random_owned_near(map.throne_cells[4], 7, _rng)
				if spot.x >= 0:
					drop_spoils(spot, 40)
					Effects.glint(self, GameMap.cell_to_world(spot) + Vector3(0, 0.6, 0))
			announce("Omen: a shower of gold falls on your temple! Acolytes will gather it up.", col, GameMap.cell_to_world(map.throne_cells[4]))
		"eclipse":
			eclipse_left = 60.0
			announce("Bad omen: the sun darkens over Olympus. Followers grow uneasy for a minute (Statues and Heroes help).", Color(1.0, 0.65, 0.45))
	Sfx.ui("chime", -6.0)

func _tick_alerts(delta: float) -> void:
	leap_cd = maxf(0.0, leap_cd - delta)
	_throne_alarm -= delta
	_intruder_alarm -= delta
	if raid_in > 16.0:
		_raid_warned = false
	if rival_throne_hp > 0.0 and raid_in <= 15.0 and raid_in > 10.0 and not _raid_warned:
		_raid_warned = true   # once per raid, however the timer steps (v0.4.348)
		Sfx.ui("alarm", -6.0)
		var guards := home_defenders()
		announce("The sea stirs: a raid comes in 15 seconds.%s" % ("" if guards > 0 or followers.is_empty() else " Your temple is unguarded: every fighter is far from the Throne! (Followers posted on a Sentry Post stay home.)"), Color(1.0, 0.7, 0.4), GameMap.cell_to_world(map.rival_center()))

var _raid_warned := false

var _help_called := {}   # attacker -> time, so one foe raises one alarm at a time

var _fight_alert_at := -100.0

## A fight you can't see (v0.4.248): when one of yours is struck far from the camera,
## say so (at most every 25 s) so J jumps there and the minimap flashes the spot.
func _fight_alert(victim: Unit, now: float) -> void:
	if now - _fight_alert_at < 25.0 or rig == null:
		return
	var d := Vector2(victim.position.x - rig.position.x, victim.position.z - rig.position.z).length()
	if d < rig.zoom * 0.9:
		return
	_fight_alert_at = now
	var who := "An Acolyte" if victim is Acolyte else ("Zeus" if victim == zeus else "Your followers")
	announce("%s %s under attack! (J to look)" % [who, "are" if who == "Your followers" else "is"], Color(1.0, 0.55, 0.35), victim.position)
	Sfx.ui("alarm")

func call_for_help(victim: Unit, attacker: Unit) -> int:
	## Your people stand together (v0.4.129): when one of yours is struck, idle or busy
	## followers within reach drop what they're doing and come to fight the attacker.
	var now: float = stats["time"]
	_fight_alert(victim, now)
	if now - float(_help_called.get(attacker, -100.0)) < Config.HELP_EVERY:
		return 0
	_help_called[attacker] = now
	var n := 0
	for f in followers:
		if not is_instance_valid(f) or f == victim or f.dead or f.foe != null or hand.has(f) or f.possessed:
			continue
		if f.state == Follower.State.LEAVING or (f.state == Follower.State.SLEEPING and f.hp < f.max_hp * 0.5):
			continue
		if f.fleeing > 0.0 or f.position.distance_to(victim.position) > Config.HELP_RADIUS:
			continue
		f.foe = attacker
		n += 1
	return n

var leap_cd := 0.0

func lightning_leap(c: Vector2i) -> bool:
	## Shift+right-click with Zeus selected: he strikes down as lightning on a tile he can see (v0.4.127).
	if not zeus_alive() or not map.is_walkable(c) or not map.is_revealed(c):
		return false
	if leap_cd > 0.0:
		announce("Zeus must gather his strength before leaping again (%ds)." % ceili(leap_cd), Color(0.8, 0.8, 0.9))
		return false
	if faith < Config.LEAP_COST:
		announce("Lightning Leap needs %d Faith." % Config.LEAP_COST, Color(0.8, 0.8, 0.9))
		return false
	faith -= Config.LEAP_COST
	leap_cd = Config.LEAP_COOLDOWN
	Effects.lightning(self, zeus.position)
	zeus.path.clear()
	zeus.foe = null
	zeus.guard_post = Vector2i(-1, -1)
	zeus.throne_target = Vector2i(-1, -1)
	zeus.position = GameMap.cell_to_world(c)
	Effects.lightning(self, zeus.position)
	Effects.ring(self, zeus.position, Config.LEAP_STUN_RADIUS, Color(0.7, 0.85, 1.0, 0.9))
	Sfx.at("lightning", zeus.position)
	for e in enemies_near(zeus.position, Config.LEAP_STUN_RADIUS):
		e.stunned = maxf(e.stunned, Config.LEAP_STUN)
	return true

func home_defenders() -> int:
	## Fighters within reach of your Throne (v0.4.126).
	var throne := GameMap.cell_to_world(map.throne_cells[4])
	var n := 0
	for f in followers:
		if is_instance_valid(f) and not f.dead and f.position.distance_to(throne) <= Config.HOME_GUARD_RADIUS:
			n += 1
	if zeus_alive() and zeus.position.distance_to(throne) <= Config.HOME_GUARD_RADIUS:
		n += 1
	return n

# ---------- objectives (v0.4.6) ----------

const OBJECTIVES := [
	"Dig out some gold (try the seam beside your temple)",
	"Tunnel to the Pilgrim Gate and claim it",
	"Build a Dormitory and a Barracks to attract Hoplites",
	"Gather 4 followers",
	"Build a Shrine of 9 tiles to attract Oracles",
	"Build a Penitentiary to capture raiders",
	"Explore your way to Poseidon's temple",
	"Slay Poseidon",
	"Destroy Poseidon's Throne",
]

func _objective_met(i: int) -> bool:
	match i:
		0: return stats["gold"] > 0 or map.get_tile(map.throne_cells[4] + Vector2i(5, 0)) != Tiles.GOLD
		1: return map.gate_owned
		2: return map.room_count(Rooms.DORMITORY) > 0 and map.room_count(Rooms.BARRACKS) > 0
		3: return followers.size() >= 4
		4: return map.room_count(Rooms.SHRINE) >= Config.ORACLE_SHRINE_MIN
		5: return map.room_count(Rooms.PRISON) > 0
		6: return map.is_revealed(map.rival_center() + Vector2i(-3, 0))
		7: return poseidon != null and poseidon.dead
		8: return rival_throne_hp <= 0.0
	return false

func _tick_objectives(delta: float) -> void:
	_objective_check -= delta
	if _objective_check > 0.0:
		return
	_objective_check = 1.0
	var done_now: Array[int] = []
	for i in OBJECTIVES.size():
		if not objectives_done.has(i) and _objective_met(i):
			objectives_done[i] = true
			if i < OBJECTIVES.size() - 1:   # the last one is announced as victory
				done_now.append(i)
	for j in done_now.size():
		var text := "Goal complete: %s." % OBJECTIVES[done_now[j]]
		if j == done_now.size() - 1:
			# The goal line lives in the Temple tab, so say what's next here too (v0.4.360).
			for k in OBJECTIVES.size():
				if not objectives_done.has(k):
					text += " Next: %s" % OBJECTIVES[k]
					if not text.ends_with("."):
						text += "."
					break
		Sfx.ui("chime", -6.0)
		announce(text, Color(0.75, 0.95, 0.75))

func advice() -> Array[String]:
	## Plain-language tips about problems the player may not have noticed.
	var tips: Array[String] = []
	var carrying := 0
	for a in acolytes:
		carrying += a.carrying
	if storage_space() <= 0 and carrying > 0:
		tips.append("Your Treasury is full and Acolytes are holding gold. Build more Treasury." if map.room_count(Rooms.TREASURY) > 0 else "Acolytes are holding gold with nowhere to put it. Build a Treasury.")
	var broke := 0
	for bf in followers:
		if is_instance_valid(bf) and bf.unpaid_training:
			broke += 1
	if broke > 0:
		tips.append("%s can't train: training costs Offerings and you have none. Dig more gold." % count_of(broke, "follower"))
	var hungry := 0
	for f in followers:
		if f.hunger >= Config.STARVING_AT:
			hungry += 1
	if hungry > 0:
		if map.room_count(Rooms.GROVE) == 0:
			tips.append("Your followers are starving. Build an Olive Grove.")
		elif map.ground_olives.size() == 0:
			tips.append("Your followers are starving. A bigger Olive Grove grows more olives.")
	var tired := 0
	for f in followers:
		if f.bed == Vector2i(-1, -1):
			tired += 1
	if tired > 0 and map.free_beds() == 0:
		tips.append("%s no bed and sleep on the floor. Build more Dormitory." % count_of(tired, "follower", " has", " have"))
	if map.gate_owned and eligible_kinds().is_empty():
		tips.append("Only Supplicants come for now. Build a Barracks, a 9-tile Shrine or a 6-tile Archery Range for stronger followers.")
	var unhappy := 0
	for f in followers:
		if f.mood < 30.0:
			unhappy += 1
	if unhappy > 0:
		tips.append("%s unhappy and may leave. Pay wages, feed them, or bring Zeus close." % count_of(unhappy, "follower", " is", " are"))
	if acolytes.size() <= 1 and faith >= power_base_cost(Powers.SUMMON):
		tips.append("You're short of Acolytes. Summon one on your floor (Powers tab).")
	if stats["followers_lost"] >= 2 and map.room_count(Rooms.RANGE) == 0:
		tips.append("Raids are costing you followers. A 6-tile Archery Range (=) brings Archers, who shoot from behind your Hoplites.")
	if raids_sent >= 2 and offerings >= 500 and map.room_count(Rooms.SPIKES) + map.room_count(Rooms.GAZE) == 0:
		tips.append("Raids keep coming through your tunnels. Paint a Spike Trap, a Gorgon's Gaze (turns badly wounded Tidecallers to stone) or a Rolling Boulder where they enter, from the Traps tab.")
	if rival_throne_hp > 0.0 and rival_diggers() > 0 and stats["time"] > 900.0:
		var rival_floor := 0
		for t in map.tiles:
			if t == Tiles.RIVAL_FLOOR:
				rival_floor += 1
		if rival_floor > 120:
			tips.append("Poseidon's Tide Diggers keep widening his temple. Send a few Hoplites to stop them, or capture one.")
	if faith >= 1500.0 and Blessings.active.size() < Blessings.INFO.size():
		tips.append("Faith is piling up. Spend it on Blessings in the Powers tab.")
	# Sprawling rooms (v0.4.59): point at the worst one big enough to matter.
	var worst_r := -1
	var worst_e := 0.8
	for rc in map.rooms:
		var rr: int = map.rooms[rc]
		if rr == Rooms.DOOR or Rooms.is_trap(rr):
			continue
		var ei: Array = map.room_eff_info(rc)
		if ei[1] >= 4 and ei[0] < worst_e:
			worst_e = ei[0]
			worst_r = rr
	if worst_r >= 0:
		tips.append("Your %s is only %d%% efficient. Square it off and wall it in (doors count as wall) to make it work harder." % [Rooms.INFO[worst_r]["label"], roundi(worst_e * 100.0)])
	# v0.4.77: point at the newer tools.
	var hop_n := 0
	for f in followers:
		if is_instance_valid(f) and f.kind == Follower.Kind.HOPLITE:
			hop_n += 1
	if hop_n >= 4 and map.room_count(Rooms.FORGE) == 0 and offerings >= 1200:
		tips.append("You have Hoplites and gold to spare. A 9-tile Forge brings Cyclopes, who forge Bronze Arms for them.")
	if map.room_count(Rooms.GROVE) >= 6 and map.room_count(Rooms.GROVE) < Config.CENTAUR_GROVE_MIN and offerings >= 600 and stats["time"] >= 480.0:
		tips.append("Grow your Olive Grove to %d tiles and Centaurs will come: fast lancers who charge into battle and tend the trees." % Config.CENTAUR_GROVE_MIN)
	if stats["acolytes_lost"] >= 2 and map.room_count(Rooms.SENTRY) == 0:
		tips.append("Raiders are picking off your Acolytes. A Sentry Post near your digging keeps followers on watch there.")
	if raids_sent >= Config.RAID_SIRENS_FROM and map.room_count(Rooms.RANGE) == 0:
		tips.append("Sirens freeze your followers from afar. Archers (from a 6-tile Range) or a Lightning Bolt deal with them.")
	if stats["time"] >= 600.0 and stats["time"] < 1200.0 and stats["relics"] == 0 and not map.relics.is_empty():
		tips.append("Legends tell of relics in forgotten chambers deep in the rock. Dig outwards to find them.")
	return tips

func _tick_advice(delta: float) -> void:
	_advice_in -= delta
	if _advice_in > 0.0:
		return
	_advice_in = 30.0
	var now: float = stats["time"]
	var gap := 0.0
	for t in _advice_given.values():
		gap = maxf(gap, float(t))
	if now - gap < 90.0:   # calmer (v0.4.325): one tip every 90 seconds at most
		return
	for tip in advice():
		var key := _advice_key(tip)   # "3 followers can't train" and "2 followers..." are the same tip
		if now - float(_advice_given.get(key, -1000.0)) >= 300.0:   # each tip at most every 5 minutes
			_advice_given[key] = now
			announce("Advisor: " + tip, Color(0.85, 0.8, 1.0))
			return   # one tip at a time

## Rooms, traps and powers have no keys by default (v0.4.344): drop old hints like "Dormitory (2)",
## "Spike Trap (T)" or "Forge (K)" from messages and tips.
static func strip_key_hints(text: String) -> String:
	var r := RegEx.create_from_string(" \\((?:[0-9A-Z]|[-=\\[\\]])\\)")
	return r.sub(text, "", true)

## "1 follower", "3 followers"; with verbs: count_of(n, "follower", " is", " are") (v0.4.330).
static func count_of(n: int, word: String, one := "", many := "") -> String:
	return "%d %s%s" % [n, word, one] if n == 1 else "%d %ss%s" % [n, word, many]

func _advice_key(tip: String) -> String:
	var r := RegEx.create_from_string("[0-9]+ [a-z]+")   # "1 follower has" and "3 followers have" are one tip
	return r.sub(tip, "#", true)

func current_objective() -> String:
	for i in OBJECTIVES.size():
		if not objectives_done.has(i):
			return "Goal %d/%d: %s" % [i + 1, OBJECTIVES.size(), OBJECTIVES[i]]
	return "All goals complete"

# ---------- capture and conversion (v0.4.2) ----------

func prison_space() -> int:
	var used := 0
	for e in enemies:
		if is_instance_valid(e) and e.subdued:
			used += 1   # imprisoned or waiting to be carried in
	return map.room_count(Rooms.PRISON) - used

func can_capture() -> bool:
	return prison_space() > 0

func preach_spot(from: Vector2i) -> Vector2i:
	## A free floor tile beside an imprisoned captive, for an Oracle to preach from (v0.4.112).
	for e in enemies:
		if not is_instance_valid(e) or not e.subdued or e.cell_in_prison.x < 0 or preached_to(e.cell_in_prison):
			continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var c: Vector2i = e.cell_in_prison + d
			if map.is_walkable(c) and map.is_owned(c) and not map.occupied.has(c):
				return c
	return Vector2i(-1, -1)

func preached_to(c: Vector2i) -> bool:
	for f in followers:
		if is_instance_valid(f) and f.preaching() and Vector2(f.cell() - c).length() <= 1.5:
			return true
	return false

func on_subdued(e: Enemy) -> void:
	announce("A %s is down. Acolytes will carry it to the Penitentiary." % e.kind_name(), Color(0.8, 0.8, 0.95))

func captive_lost(e: Enemy) -> void:
	note("A captive %s died before reaching a cell." % e.kind_name(), Color(0.8, 0.6, 0.6))

# ---------- spoils of war (v0.4.118) ----------

var spoils := {}   # cell -> [gold, node, reserved_by]

func drop_spoils(c: Vector2i, gold: int) -> void:
	## A slain Tidecaller leaves its trinkets behind; Acolytes gather them up.
	if gold <= 0 or not map.is_walkable(c) or map.get_tile(c) == Tiles.RIVAL_FLOOR:
		return
	if spoils.has(c):
		spoils[c][0] += gold
		return
	var pile := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.12
	bm.bottom_radius = 0.2
	bm.height = 0.12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.3)
	mat.metallic = 0.7
	mat.roughness = 0.35
	bm.material = mat
	pile.mesh = bm
	add_child(pile)
	pile.position = GameMap.cell_to_world(c) + Vector3(0.18, 0.06, 0.12)
	var own := Models.merged("spoils")   # Hya's spoils model (v0.4.229)
	if own:
		pile.mesh = own
		pile.position.y = 0.0
	spoils[c] = [gold, pile, null]

func find_spoils_job(a: Acolyte) -> Dictionary:
	var best := Vector2i(-1, -1)
	var best_d := INF
	for c in spoils:
		var r = spoils[c][2]
		if r != null and is_instance_valid(r) and r != a:
			continue
		var d: float = GameMap.cell_to_world(c).distance_to(a.position)
		if d < best_d and d <= Config.SPOILS_RANGE:
			best_d = d
			best = c
	if best.x < 0:
		return {}
	spoils[best][2] = a
	return {"type": "spoils", "target": best, "stand": best}

func take_spoils(c: Vector2i) -> int:
	if not spoils.has(c):
		return 0
	var gold: int = spoils[c][0]
	if is_instance_valid(spoils[c][1]):
		spoils[c][1].queue_free()
	spoils.erase(c)
	return gold

func release_spoils(c: Vector2i, a: Acolyte) -> void:
	if spoils.has(c) and spoils[c][2] == a:
		spoils[c][2] = null

## urgent: only captives about to die (Config.CAPTIVE_URGENT seconds left), which come before
## fortifying (v0.4.333). Otherwise Hya's order holds: dig > claim > fortify > carry.
func find_carry_job(a: Acolyte, urgent := false) -> Dictionary:
	var best: Enemy = null
	var best_d := INF
	for e in enemies:
		if is_instance_valid(e) and e.subdued and e.cell_in_prison.x < 0 and e.carrier == null and map.is_walkable(e.cell()) \
				and (not urgent or e.captive_left <= Config.CAPTIVE_URGENT):
			var d := e.position.distance_to(a.position)
			if d < best_d:
				best_d = d
				best = e
	if best == null or map.nearest_room_cell(Rooms.PRISON, best.cell(), true).x < 0:
		return {}
	best.carrier = a
	return {"type": "carry", "captive": best, "stand": best.cell()}

func defect(e: Enemy) -> Follower:
	## A raider awed by your temple's renown throws down its trident and joins you (v0.4.138).
	var kind := follower_kind_for(e)
	var c := e.cell()
	enemies.erase(e)
	raid_party.erase(e)
	hand.erase(e)
	var at := e.position
	e.queue_free()
	var f := spawn_follower(kind, c)
	f.position = at
	stats["converted"] += 1
	stats["converted_hearts"] = int(stats.get("converted_hearts", 0)) + 1
	Sfx.at("chime", at)
	Effects.sparkle(self, at + Vector3(0, 0.6, 0), Color(1.0, 0.9, 0.5))
	announce("Awed by your temple's renown, a %s defects to Zeus as a %s!" % [e.kind_name(), f.kind_name()], Color(0.6, 1.0, 0.6), at)
	return f

func follower_kind_for(e: Enemy) -> int:
	if e.kind == Enemy.Kind.PRIEST or e.kind == Enemy.Kind.SIREN:
		return Follower.Kind.ORACLE
	if e.kind == Enemy.Kind.HARPOONER:
		return Follower.Kind.ARCHER
	if e.kind == Enemy.Kind.BREAKER:
		return Follower.Kind.CYCLOPS
	if e.kind == Enemy.Kind.RIDER:
		return Follower.Kind.CENTAUR
	return Follower.Kind.HOPLITE

func toggle_enslave() -> void:
	enslave = not enslave
	Sfx.ui("click")
	announce("Penitentiary order: %s." % ("enslave captives as Bound Acolytes" if enslave else "convert captives to your faith"), Color(0.9, 0.8, 0.6))

func captive_rate() -> float:
	## How fast a cell works on its captive: enslaving breaks a will faster than winning a heart.
	return Config.CONVERT_TIME / Config.ENSLAVE_TIME if enslave else 1.0

func convert_prisoner(e: Enemy) -> void:
	var kind := follower_kind_for(e)   # a reformed Breaker swings a hammer as a Cyclops; a Rider becomes a Centaur
	var c := e.cell_in_prison
	if enslave:
		map.release_spot(c, e)
		enemies.erase(e)
		hand.erase(e)
		var at := GameMap.cell_to_world(c)
		e.queue_free()
		var b := spawn_acolyte(c)
		b.set_bound(true)
		stats["converted"] += 1
		stats["enslaved"] = int(stats.get("enslaved", 0)) + 1
		Sfx.at("hit", at, -6.0)
		announce("A %s has been broken in your Penitentiary and toils as a Bound Acolyte." % e.kind_name(), Color(0.85, 0.75, 0.6), at)
		return
	if e.kind == Enemy.Kind.DIGGER:
		# A converted Tide Digger becomes one of your Acolytes.
		map.release_spot(c, e)
		enemies.erase(e)
		hand.erase(e)
		e.queue_free()
		var a := spawn_acolyte(c)
		stats["converted"] += 1
		Sfx.at("convert", a.position)
		announce("A Tide Digger has turned to Zeus and joined you as an Acolyte!", Color(0.6, 1.0, 0.6), a.position)
		return
	map.release_spot(c, e)
	enemies.erase(e)
	hand.erase(e)
	e.queue_free()
	var f := spawn_follower(kind, c)
	stats["converted"] += 1
	Sfx.at("convert", f.position)
	announce("A %s has turned to Zeus and joined you as a %s!" % [e.kind_name(), f.kind_name()], Color(0.6, 1.0, 0.6), f.position)

func buy_blessing(id: String) -> bool:
	var info: Dictionary = Blessings.INFO[id]
	if Blessings.has(id) or faith < info["cost"]:
		return false
	faith -= info["cost"]
	Blessings.active[id] = true
	Sfx.ui("chime")
	announce("Zeus grants a blessing: %s. %s." % [info["label"], info["help"]], Color(1.0, 0.9, 0.5))
	return true

func prod(u: Unit) -> void:
	## Divine Prod: a jab from the heavens. Faster work for a while, at a small cost.
	if u.dead or hand.has(u):
		return
	u.prodded = Config.PROD_TIME
	u.take_damage(Config.PROD_DAMAGE)
	if u is Follower:
		u.mood = maxf(0.0, u.mood - Config.PROD_MOOD)
	Sfx.at("hit", u.position, -4.0)
	Effects.pop(self, u.position + Vector3(0, 1.6, 0), Gods.line("yelp_prod"), Color(1.0, 0.9, 0.4), true)
	_slap_squash(u)

## The slapped unit squashes flat, then springs back with a wobble (v0.4.378).
func _slap_squash(u: Node3D) -> void:
	if u.has_meta("squashing"):
		return
	u.set_meta("squashing", true)
	var s0 := u.scale
	var t := u.create_tween()
	t.tween_property(u, "scale", Vector3(s0.x * 1.3, s0.y * 0.55, s0.z * 1.3), 0.06)
	t.tween_property(u, "scale", s0, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): u.remove_meta("squashing"))
	Effects.hit(self, u.position + Vector3(0, 0.8, 0), 0.6, Vector3.DOWN)

func door_broken(c: Vector2i) -> void:
	map.sell_room(c)
	Sfx.at("rock_break", GameMap.cell_to_world(c))
	announce("Tidecallers smashed a Bronze Door! (J to look)", Color(1.0, 0.45, 0.3), GameMap.cell_to_world(c))

func intruder_alert(at := Vector3.INF) -> void:
	if _intruder_alarm <= 0.0:
		_intruder_alarm = 20.0
		Sfx.ui("alarm", -4.0)
		announce("Tidecallers have broken into your temple! (J to look)", Color(1.0, 0.35, 0.3), at)

var last_event_at := Vector3.INF   # where the latest important event happened (J jumps there)
var event_ping := 0.0              # seconds the minimap keeps flashing it

var _wall_alert_at := -1000.0

func wall_under_attack(c: Vector2i, secs := -1.0, breaker := false) -> void:
	## A raider has started hammering a fortified wall (v0.4.61). At most one warning a minute.
	var now: float = stats["time"]
	if now - _wall_alert_at < 60.0:
		return
	_wall_alert_at = now
	if secs < 0.0:
		secs = Config.ENEMY_FORTIFIED_DIG_TIME * (2.0 if Blessings.has("walls") else 1.0)
	var who := "A Wall Breaker is smashing" if breaker else "Tidecallers are breaking through"
	announce("%s a fortified wall! It holds for about %ds. Press J to look." % [who, int(secs)], Color(1.0, 0.6, 0.4), GameMap.cell_to_world(c))

static var _an_re: RegEx = null

## "a Oracle" -> "an Oracle" (v0.4.305).
static func fix_articles(text: String) -> String:
	if _an_re == null:
		_an_re = RegEx.create_from_string("\\b([Aa]) ([AEIOU])")
	return _an_re.sub(text, "$1n $2", true)

## A minor event (v0.4.319): kept in Message history (pause menu) but not shown on screen,
## so the screen stays calm, like Dungeon Keeper's one-thing-at-a-time advisor.
func note(text: String, color := Color.WHITE) -> void:
	text = strip_key_hints(fix_articles(text))
	message_log.append([float(stats.get("time", 0.0)), text, color])
	if message_log.size() > 300:
		message_log.pop_front()

func announce(text: String, color := Color.WHITE, at := Vector3.INF) -> void:
	text = strip_key_hints(fix_articles(text))
	if at != Vector3.INF:
		last_event_at = at
		event_ping = 6.0
	messages.append(text)
	message_log.append([float(stats.get("time", 0.0)), text, color])   # for Message history (v0.4.256)
	if message_log.size() > 300:
		message_log.pop_front()
	if panel:
		panel.add_message(text, color)

var game_speed := 1

func cycle_speed() -> void:
	game_speed = game_speed % 3 + 1
	Engine.time_scale = float(game_speed)
	if panel:
		panel.set_speed(game_speed)
	announce("Game speed x%d." % game_speed, Color(0.8, 0.9, 1.0))

func quicksave() -> void:
	if watching:
		return
	announce("Game saved (F9 to load)." if SaveGame.write(self) else "Could not save the game.", Color(0.8, 0.9, 1.0))

func to_title() -> void:
	end_possession()
	_save_on_leave()
	if NetSession.current and NetSession.current.is_online():
		NetSession.current.leave()
	var tree := get_tree()
	tree.paused = false
	Engine.time_scale = 1.0
	if editor_return:
		editor_return = false
		tree.change_scene_to_file("res://editor.tscn")   # test-playing a map: back to the Map Builder
		return
	custom_map = {}
	tree.change_scene_to_file("res://title.tscn")

func toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	if panel:
		panel.set_paused(get_tree().paused)
	if possessed and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if get_tree().paused else Input.MOUSE_MODE_CAPTURED

func promote_supplicant(s: Follower) -> bool:
	## A seasoned Supplicant takes up a proper calling once you have the room for it (v0.4.106).
	var kinds := eligible_kinds()
	if kinds.is_empty():
		return false
	var k: int = kinds[_rng.randi() % kinds.size()]
	var c := s.cell()
	var f := spawn_follower(k, c)
	f.position = s.position
	f.set_level(s.level, s.xp)
	f.mood = s.mood
	f.hunger = s.hunger
	f.energy = s.energy
	f.kills = s.kills
	f.quirk = s.quirk
	f.speed = Follower.KINDS[k]["speed"] * (1.1 if f.quirk == "swift" else 1.0)
	hand.erase(s)
	followers.erase(s)
	map.free_bed(s)
	s._release()
	s.queue_free()
	Sfx.at("chime", f.position, -4.0)
	announce("A devoted Supplicant has become a %s." % f.kind_name(), Color(0.8, 0.95, 0.7), f.position)
	return true

func _who(f: Follower) -> String:
	return f.hero_name if f.hero_name != "" else "a " + f.kind_name()

func follower_left(f: Follower) -> void:
	var pal := f.friend
	if is_instance_valid(pal) and not pal.dead and pal.friend == f:
		pal.friend = null
		if f.dead:
			pal.mood = maxf(pal.mood - Config.FRIEND_GRIEF, 1.0)
			pal.favor = maxf(pal.favor, Config.FRIEND_VENGEANCE)
			announce(Gods.line("mourn", [pal.kind_name()]), Color(0.8, 0.75, 0.95), pal.position)
	f.friend = null
	if f.dead and f.hero_name != "":   # only Heroes are worth remembering
		fallen.append(f.display_name())
	if not f.dead:
		announce(Gods.line("left", [f.kind_name()]), Color(1.0, 0.6, 0.4))
	elif f.hero_name == "":   # heroes get their own message
		# Several deaths in one fight read as one line, "(x3)", instead of a list (v0.4.327).
		var now: float = stats["time"]
		var prev: Array = _death_lines.get(f.kind_name(), ["", -100.0])
		var text: String = prev[0] if now - float(prev[1]) < 8.0 else Gods.line("died", [f.kind_name()])
		_death_lines[f.kind_name()] = [text, now]
		announce(text, Color(1.0, 0.4, 0.4))
		if _rng.randf() < 0.2:
			RivalLines.zeus_says(self, "fodder")
	hand.erase(f)
	followers.erase(f)
	map.free_bed(f)
	f.queue_free()


# ---------- economy ----------

func treasury_store() -> int:
	## Each Treasury tile holds 375 to 625 depending on how neat its room is (v0.4.58).
	var total := 0.0
	for c in map.room_cells(Rooms.TREASURY):
		total += Config.TREASURY_TILE_STORE * map.room_mult(c)
	return int(total)

func storage_capacity() -> int:
	return Config.THRONE_STORE + treasury_store()

func ransom(e: Enemy) -> int:
	## A captive laid on the Throne is ransomed back to Poseidon for gold (v0.4.89).
	var gold: int = int(Config.RANSOM_GOLD * enemy_scale()) + e.loot
	var got := deposit(gold)
	if e.cell_in_prison.x >= 0:
		map.release_spot(e.cell_in_prison, e)
	enemies.erase(e)
	hand.erase(e)
	var at := e.position
	e.queue_free()
	Sfx.at("gold", at)
	Effects.pop(self, at + Vector3(0, 1.4, 0), "+%d" % got, Color(1.0, 0.85, 0.3), true)
	announce("Poseidon paid %d gold to ransom a %s.%s" % [gold, e.kind_name(), "" if got == gold else " (storage full: %d kept)" % got], Color(1.0, 0.85, 0.4), at)
	return got

## Holding one of your own followers, press X: Zeus "cashes them in" for Faith (v0.4.306).
## Worth more the more seasoned they were. The others pretend not to notice (a small mood dip).
func sacrifice(f: Follower) -> int:
	if not is_instance_valid(f) or f.dead:
		return 0
	var gain := Config.SACRIFICE_FAITH * f.level
	faith += gain
	stats["sacrificed"] = int(stats.get("sacrificed", 0)) + 1
	var at: Vector3 = zeus.position if zeus and not zeus.dead else GameMap.cell_to_world(map.throne_cells[4])
	Effects.lightning(self, at)
	Sfx.at("thunderclap", at, -4.0)
	var pal: Follower = f.friend
	if is_instance_valid(pal):
		pal.friend = null
	hand.erase(f)
	followers.erase(f)
	map.free_bed(f)
	f._release()
	f.queue_free()
	for o in followers:
		if is_instance_valid(o):
			o.mood = maxf(1.0, o.mood - Config.SACRIFICE_MOOD)
	announce("%s  +%d Faith." % [Gods.line("sacrifice", [f.display_name()]), gain], Color(0.75, 0.85, 1.0), at)
	RivalLines.zeus_says(self, "sacrifice")
	return gain

func offer_captive(e: Enemy, c: Vector2i) -> int:
	## A captive laid on a Shrine is offered up to Zeus for Faith (v0.4.115).
	var gain: int = int(Config.OFFER_FAITH * enemy_scale())
	faith += gain
	if e.cell_in_prison.x >= 0:
		map.release_spot(e.cell_in_prison, e)
	enemies.erase(e)
	hand.erase(e)
	var at := GameMap.cell_to_world(c)
	e.queue_free()
	Effects.lightning(self, at)
	Sfx.at("lightning", at, -4.0)
	Effects.pop(self, at + Vector3(0, 1.4, 0), "+%d Faith" % gain, Color(0.6, 0.8, 1.0), true)
	announce("A %s was offered up to Zeus at the Shrine. +%d Faith." % [e.kind_name(), gain], Color(0.6, 0.8, 1.0), at)
	return gain

func storage_space() -> int:
	return maxi(0, storage_capacity() - offerings)

func deposit(n: int) -> int:
	## Stores up to n Offerings. Returns how many fit.
	var accepted := mini(n, storage_space())
	offerings += accepted
	stats["gold"] += accepted
	return accepted

func spend(n: int) -> bool:
	if offerings < n:
		return false
	offerings -= n
	return true

func place_room(c: Vector2i, r: int) -> bool:
	if not room_unlocked(r):
		return false
	if r == Rooms.BRIDGE:
		if not map.can_bridge(c) or not spend(Rooms.INFO[r]["cost"]):
			return false
		map.build_bridge(c)
		Sfx.at("claim", GameMap.cell_to_world(c), -4.0)
		return true
	if not map.can_place_room(c) or offerings < Rooms.INFO[r]["cost"]:
		return false
	spend(Rooms.INFO[r]["cost"])
	var ok := map.place_room(c, r)
	if ok:
		Sfx.at("build", GameMap.cell_to_world(c), -6.0)
		Effects.floor_puff(self, GameMap.cell_to_world(c))
	return ok

func sell_room(c: Vector2i) -> bool:
	var r := map.sell_room(c)
	if r < 0:
		return false
	offerings = mini(offerings + Rooms.INFO[r]["cost"] / 2, storage_capacity())
	Sfx.at("sell", GameMap.cell_to_world(c), -6.0)
	return true

var _payday_unpaid := 0
var _payday_report := 0.0

## Payday (v0.4.322, like Dungeon Keeper): followers stop what they're doing and walk to the
## Treasury to collect their wages, paid on arrival (or after WAGE_WALK_TIME wherever they are).
## walk = false pays everyone on the spot (no Treasury, or tests).
func payday(walk := true) -> void:
	if walk and map.room_count(Rooms.TREASURY) > 0 and not followers.is_empty() and not raiders_inside():   # mid-raid: paid on the spot, so nobody leaves the fight (v0.4.337)
		_payday_unpaid = 0
		_payday_report = Config.WAGE_WALK_TIME + 1.0
		for f in followers:
			if not is_instance_valid(f) or f.dead or hand.has(f):
				continue
			f.wage_due = Config.WAGE_WALK_TIME
			if f.state == Follower.State.IDLE or f.state == Follower.State.WORKING:
				f._end_activity()
		announce(Gods.line("payday"), Color(1.0, 0.85, 0.4))
		return
	var unpaid := 0
	for f in followers.duplicate():
		var ok := spend(f.wage())
		if not ok:
			unpaid += 1
		f.pay(ok)
	if unpaid > 0:
		announce(Gods.line("unpaid", [count_of(unpaid, "follower")]), Color(1.0, 0.5, 0.3))
	elif not followers.is_empty():
		note(Gods.line("paid"), Color(1.0, 0.85, 0.4))

## A follower collects their wage at the Treasury (or wherever they are when time runs out).
func collect_wage(f: Follower) -> void:
	if not is_instance_valid(f) or f.wage_due <= 0.0:
		return
	f.wage_due = 0.0
	var ok := spend(f.wage())
	if not ok:
		_payday_unpaid += 1
	elif not f.dead:
		Effects.pop(self, f.position + Vector3(0, 1.5, 0), "-%d" % f.wage(), Color(1.0, 0.82, 0.3))
		Sfx.at("gold", f.position, -10.0)   # the clink of a coin handed over (v0.4.337)
	f.pay(ok)

func _tick_payday_report(delta: float) -> void:
	if _payday_report <= 0.0:
		return
	_payday_report -= delta
	if raiders_inside():   # raiders broke in mid-queue: pay everyone where they stand and let them fight
		for f in followers.duplicate():
			if is_instance_valid(f) and f.wage_due > 0.0:
				collect_wage(f)
	if _payday_report <= 0.0:
		if _payday_unpaid > 0:
			announce(Gods.line("unpaid", [count_of(_payday_unpaid, "follower")]), Color(1.0, 0.5, 0.3))
		else:
			note(Gods.line("paid"), Color(1.0, 0.85, 0.4))

func eligible_kinds() -> Array[int]:
	var kinds: Array[int] = []
	if map.room_count(Rooms.BARRACKS) >= Config.HOPLITE_BARRACKS_MIN:
		kinds.append(Follower.Kind.HOPLITE)
	if map.room_count(Rooms.SHRINE) >= Config.ORACLE_SHRINE_MIN:
		kinds.append(Follower.Kind.ORACLE)
	if map.room_count(Rooms.RANGE) >= Config.ARCHER_RANGE_MIN:
		kinds.append(Follower.Kind.ARCHER)
	if map.room_count(Rooms.FORGE) >= Config.CYCLOPS_FORGE_MIN:
		kinds.append(Follower.Kind.CYCLOPS)
	if map.room_count(Rooms.GROVE) >= Config.CENTAUR_GROVE_MIN:
		kinds.append(Follower.Kind.CENTAUR)
	return kinds

func gate_status() -> String:
	if not map.gate_owned:
		return "not claimed"
	if eligible_kinds().is_empty():
		if supplicant_room():
			return "open to Supplicants"
		return "needs a Barracks, Shrine, Archery Range or Forge, or free temple floor"
	if map.free_beds() <= 0:
		return "needs free beds"
	return "open"

func supplicant_room() -> bool:
	## Supplicants come when no room attracts anyone else but there's free temple floor.
	if not map.gate_owned or not eligible_kinds().is_empty():
		return false
	var n := 0
	for f in followers:
		if is_instance_valid(f) and f.kind == Follower.Kind.SUPPLICANT:
			n += 1
	if n >= Config.SUPPLICANT_MAX:
		return false
	var free := 0
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if map.get_tile(c) == Tiles.CLAIMED and not map.rooms.has(c):
				free += 1
	return free >= Config.SUPPLICANT_SPACE * (n + 1)

func renown() -> int:
	## How famous your temple is (v0.4.123): rooms, statues, heroes and relics all count.
	var heroes := 0
	for f in followers:
		if is_instance_valid(f) and f.hero_name != "":
			heroes += 1
	return map.rooms.size() + Config.RENOWN_STATUE * map.room_count(Rooms.STATUE) \
		+ Config.RENOWN_HERO * heroes + Config.RENOWN_RELIC * int(stats.get("relics", 0)) \
		+ Config.RENOWN_PETRIFIED * int(stats.get("petrified", 0))

func arrival_level() -> int:
	return 1 + mini(Config.RENOWN_MAX_BONUS, renown() / Config.RENOWN_STEP)

func _seasoned(f: Follower) -> void:
	var lv := arrival_level()
	if lv > 1:
		f.set_level(lv, Config.LEVEL_XP[lv - 1])
		f.hp = f.max_hp

func try_arrival() -> Follower:
	## A follower walks in through your Pilgrim Gate if there's a free bed and a room that attracts them.
	var kinds := eligible_kinds()
	if supplicant_room():
		var s := spawn_follower(Follower.Kind.SUPPLICANT, map.gate_center())
		Sfx.at("chime", s.position)
		announce("A humble Supplicant has come through the Pilgrim Gate.", Color(0.7, 0.9, 1.0), s.position)
		return s
	if not map.gate_owned or kinds.is_empty() or map.free_beds() <= 0:
		return null
	# Pilgrims of the rarer kind come first, so a temple with both rooms gets a mix.
	var counts := {}
	for k in kinds:
		counts[k] = 0
	for fl in followers:
		if counts.has(fl.kind):
			counts[fl.kind] += 1
	var kind: int = kinds[_rng.randi() % kinds.size()]
	for k in kinds:
		if counts[k] < counts[kind]:
			kind = k
	var f := spawn_follower(kind, map.gate_center())
	_seasoned(f)
	Sfx.at("chime", f.position)
	announce("%s%s" % [Gods.line("arrived", [f.kind_name()]), (" Drawn by your temple's renown, they arrive at level %d." % f.level) if f.level > 1 else ""], Color(0.7, 0.9, 1.0), f.position)
	return f

func _tick_zeus(delta: float) -> void:
	if zeus_respawn_in >= 0.0:
		zeus_respawn_in -= delta
		if zeus_respawn_in <= 0.0:
			if throne_hp > 0.0:
				_respawn_zeus()
			else:
				zeus_respawn_in = 0.0

func _tick_economy(delta: float) -> void:
	var statue_k := 0.0
	for sc in map.room_cells(Rooms.STATUE):
		statue_k += map.room_mult(sc)
	faith += (Config.THRONE_FAITH_RATE + Config.STATUE_FAITH * statue_k) * delta
	payday_in -= delta
	if payday_in <= 0.0:
		payday_in = Config.PAYDAY_INTERVAL
		payday()
	_arrival_in -= delta
	if _arrival_in <= 0.0:
		_arrival_in = 12.0 if Blessings.has("pilgrims") else Config.ARRIVAL_INTERVAL
		try_arrival()
	var store := treasury_store()
	map.set_treasury_fill(0.0 if store == 0 else clampf(float(offerings - Config.THRONE_STORE) / store, 0.0, 1.0))

var history: Array = []   # [seconds, followers, enemies, offerings] every 30 s, for the end chart (v0.4.244)
var _history_in := 0.0
## Hold Alt (or turn on the option) to see every unit's health bar (v0.4.249).
func _tick_bars() -> void:
	var want: bool = Settings.always_bars or Input.is_physical_key_pressed(KEY_ALT)
	if want == Unit.show_all_bars:
		return
	Unit.show_all_bars = want
	for group in [acolytes, followers, enemies, [zeus, poseidon]]:
		for u in group:
			if u != null and is_instance_valid(u):
				u._update_hp_bar()

var _hover_ring: MeshInstance3D = null

## A ring under whoever the mouse is over (v0.4.268): gold for yours, red for foes,
## so you can see what a click will pick up or attack.
func _tick_hover_ring() -> void:
	if _hover_ring == null:
		_hover_ring = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.36
		tm.outer_radius = 0.44
		tm.rings = 24
		tm.ring_segments = 6
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true
		tm.material = mat
		_hover_ring.mesh = tm
		_hover_ring.scale = Vector3(1, 0.15, 1)
		_hover_ring.visible = false
		add_child(_hover_ring)
	var u: Unit = null
	if not photo_mode and get_viewport().gui_get_hovered_control() == null:
		u = _unit_under(get_viewport().get_mouse_position())
	if u == null or hand.has(u) or not u.visible:
		_hover_ring.visible = false
		return
	_hover_ring.visible = true
	_hover_ring.position = u.position + Vector3(0, 0.04, 0)
	var col := Color(1.0, 0.3, 0.25, 0.85) if u.faction != 0 else Color(1.0, 0.85, 0.35, 0.85)
	if Settings.colorblind and u.faction != 0:
		col = Color(1.0, 0.6, 0.0, 0.9)
	((_hover_ring.mesh as TorusMesh).material as StandardMaterial3D).albedo_color = col

var _drip_in := 4.0
var _glint_in := 1.0
var _ambient: AudioStreamPlayer = null

## Cave ambience (v0.4.264): a water drop now and then somewhere near the camera, and
## Hya's looping background at art/sounds/ambient_<biome>.ogg or ambient.ogg if there is one.
func _tick_ambience(delta: float) -> void:
	if _ambient == null:
		_ambient = AudioStreamPlayer.new()
		_ambient.name = "Ambience"
		add_child(_ambient)
		var st := Sfx.load_file("res://art/sounds/ambient_" + Biomes.current)
		if st == null:
			st = Sfx.load_file("res://art/sounds/ambient")
		if st:
			if "loop" in st:
				st.loop = true
			_ambient.stream = st
			_ambient.volume_db = Settings.volume_db() - 12.0
			_ambient.finished.connect(_ambient.play)
			_ambient.play()
	_glint_in -= delta
	if _glint_in <= 0.0:
		_glint_in = 0.25
		var gc := GameMap.world_to_cell(rig.position) + Vector2i(_rng.randi_range(-9, 9), _rng.randi_range(-6, 6))
		if map.in_bounds(gc) and map.is_revealed(gc):
			var gt := map.get_tile(gc)
			if gt == Tiles.GOLD or gt == Tiles.ORICHALCUM:
				var side := Vector3(_rng.randf_range(-0.45, 0.45), _rng.randf_range(0.2, Config.WALL_HEIGHT + 0.02), _rng.randf_range(-0.45, 0.45))
				if side.y < Config.WALL_HEIGHT:   # on a wall face: push it out to the edge
					if absf(side.x) > absf(side.z):
						side.x = signf(side.x) * 0.52
					else:
						side.z = signf(side.z) * 0.52
				Effects.glint(self, GameMap.cell_to_world(gc) + side, Color(1.0, 0.9, 0.5) if gt == Tiles.GOLD else Color(0.6, 1.0, 0.9))
	_drip_in -= delta
	if _drip_in > 0.0 or not Biomes.current in ["temple", "underwater", "snow"]:
		return
	_drip_in = _rng.randf_range(3.0, 9.0)   # a little more often (v0.4.363)
	var c := GameMap.world_to_cell(rig.position) + Vector2i(_rng.randi_range(-7, 7), _rng.randi_range(-5, 5))
	if map.in_bounds(c) and map.is_revealed(c) and not Tiles.is_block(map.get_tile(c)):
		Sfx.at("drip", GameMap.cell_to_world(c), -16.0)

var _vignette: TextureRect = null
var _vignette_t := 0.0

## Soft darkness round the edges of the view (v0.4.371+1), like a lantern-lit place: the eye
## goes to the lit middle. Under the interface, over the world only.
func _add_edge_shade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "EdgeShade"
	layer.layer = -1
	add_child(layer)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.0))
	g.set_color(1, Color(0.02, 0.01, 0.0, 0.55))
	g.add_point(0.55, Color(0, 0, 0, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 1.0)
	gt.width = 256
	gt.height = 256
	var r := TextureRect.new()
	r.name = "Shade"
	r.texture = gt
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.offset_left = SidePanel.WIDTH
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r)

## A red glow at the screen's edges that pulses while the Throne is badly hurt (v0.4.243).
func _tick_vignette(delta: float) -> void:
	if _vignette == null:
		var layer := CanvasLayer.new()
		layer.name = "DangerVignette"
		layer.layer = 2
		add_child(layer)
		var g := Gradient.new()
		g.set_color(0, Color(0.7, 0.05, 0.02, 0.0))
		g.set_color(1, Color(0.8, 0.06, 0.03, 0.95))
		g.add_point(0.5, Color(0.7, 0.05, 0.02, 0.0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.95, 0.95)
		gt.width = 256
		gt.height = 256
		_vignette = TextureRect.new()
		_vignette.texture = gt
		_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
		_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_vignette.stretch_mode = TextureRect.STRETCH_SCALE
		_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_vignette.modulate.a = 0.0
		layer.add_child(_vignette)
	var hurt := 1.0 - throne_hp / maxf(1.0, throne_max())
	var want := clampf((hurt - 0.65) / 0.35, 0.0, 1.0)   # starts below 35% health
	_vignette_t += delta / maxf(Engine.time_scale, 0.01)
	var pulse := 0.85 if Settings.calm_flashes else 0.75 + 0.25 * sin(_vignette_t * 4.0)
	_vignette.modulate.a = move_toward(_vignette.modulate.a, want * pulse, delta * 2.0)

func _process(delta: float) -> void:
	if watching:
		NetMirror.glide(self, delta)
		_update_hud(delta)
		return
	if result != "":
		return
	if get_tree().paused:
		_update_hud(0.0)
		return
	_tick_vignette(delta)
	_tick_bars()
	_tick_hover_ring()
	_tick_ambience(delta)
	Challenges.tick(self)
	_tick_economy(delta)
	if possessed:
		_tick_possession(delta)
	_tick_zeus(delta)
	_tick_rival(delta)
	_tick_alerts(delta)
	_tick_traps(delta)
	_tick_omens(delta)
	_tick_friends(delta)
	_tick_wishes(delta)
	_tick_payday_report(delta)
	_hand_full_note = maxf(0.0, _hand_full_note - delta)
	_tick_trials(delta)
	_tick_gifts(delta)
	_tick_objectives(delta)
	_tick_advice(delta)
	_tick_lost_bands(delta)
	_tick_music(delta)
	autosave_in -= delta
	if autosave_in <= 0.0:
		autosave_in = Config.AUTOSAVE_EVERY
		if get_tree().current_scene == self and possessed == null:
			SaveGame.write(self, SaveGame.AUTO_PATH)
	_achieve_in -= delta
	if _achieve_in <= 0.0:
		_achieve_in = 3.0
		if get_tree().current_scene == self:
			Achievements.tick(self)
	_tick_daylight(delta)
	_tick_weather(delta)
	if _overlay:
		_overlay_t -= delta
		if _overlay_t <= 0.0:
			_overlay_t = 1.0
			_refresh_overlay()
	var fresh: Array[String] = []   # several at once read as one message (v0.4.343)
	for p in Config.POWER_UNLOCK:
		if not _unlocked.has(p) and power_unlocked(p):
			_unlocked[p] = true
			fresh.append(Powers.INFO[p]["label"] + Keys.paren(Keys.power_action(p)))
	if not fresh.is_empty():
		Sfx.ui("chime", -4.0)
		if fresh.size() == 1:
			announce("Your growing faith unlocks a new power: %s." % fresh[0], Color(0.6, 0.85, 1.0))
		else:
			announce("Your growing faith unlocks new powers: %s and %s." % [", ".join(fresh.slice(0, -1)), fresh[-1]], Color(0.6, 0.85, 1.0))
	event_ping = maxf(0.0, event_ping - delta)
	stats["time"] += delta
	_history_in -= delta
	if _history_in <= 0.0:
		_history_in = 30.0
		history.append([stats["time"], followers.size(), enemies.size(), offerings])
	stats["most_followers"] = maxi(stats["most_followers"], followers.size())
	_update_hud(delta)
	var mp := get_viewport().get_mouse_position()
	var hit := _mouse_world(mp)
	_cursor_light.position = hit + Vector3(0, 2.2, 0)
	var c := _drop_cell(mp) if not hand.is_empty() and room_tool == -1 and selected_power < 0 else _mouse_cell(mp)
	# Held units dangle from the hand: they swing behind fast moves and wriggle (v0.4.365).
	var move := (hit - _hand_last) / maxf(delta, 0.001) if _hand_last != Vector3.INF and hit != Vector3.INF else Vector3.ZERO
	_hand_last = hit
	_hand_swing = _hand_swing.lerp(Vector3(clampf(move.z * 0.04, -0.6, 0.6), 0, clampf(-move.x * 0.04, -0.6, 0.6)), minf(1.0, delta * 8.0))
	var wt := Time.get_ticks_msec() / 1000.0
	for i in hand.size():
		hand[i].position = hit + Vector3(0.15 * i, 1.2 + 0.25 * i, 0)
		if hand[i] is Unit:
			hand[i].rotation.x = _hand_swing.x + 0.12 * sin(wt * 5.0 + i)
			hand[i].rotation.z = _hand_swing.z + 0.15 * sin(wt * 6.3 + i * 2.0)
	if _drag == Drag.PAINT and Input.is_key_pressed(KEY_SHIFT):
		_drag = Drag.RECT   # Shift at any point turns the drag into a rectangle.
	if _drag == Drag.PAINT and c != _last_paint:
		# Mark every tile between the last one and this one, so fast drags leave no gaps.
		var steps := maxi(absi(c.x - _last_paint.x), absi(c.y - _last_paint.y))
		for i in range(1, steps + 1):
			var t := float(i) / steps
			_apply_tool(Vector2i(roundi(lerpf(_last_paint.x, c.x, t)), roundi(lerpf(_last_paint.y, c.y, t))))
		_last_paint = c
	if _drag == Drag.RECT:
		var cells: Array[Vector2i] = []
		var r := _rect(_drag_start, c)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				cells.append(Vector2i(x, y))
		map.set_preview(cells)
		_preview_cells = cells
	elif c != _hover:
		_hover = c
		var one: Array[Vector2i] = []
		if map.in_bounds(c):
			one.append(c)
		map.set_preview(one)
		_preview_cells = one

func _unhandled_input(event: InputEvent) -> void:
	if photo_mode:
		# Photo mode (v0.4.234): only the camera, screenshots and leaving work.
		if event is InputEventKey and event.pressed and not event.echo:
			match event.physical_keycode:
				KEY_F10, KEY_ESCAPE:
					toggle_photo_mode()
				KEY_F12:
					take_screenshot()
				KEY_F11:
					Settings.toggle_fullscreen()
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
			_right_dragging = event.pressed
			if event.pressed:
				_grab_point = _ground_point(event.position)
			return
		if event is InputEventMouseMotion and _right_dragging:
			rig.pan_by(_grab_point - _ground_point(event.position))
		return
	if possessed:
		if event is InputEventMouseMotion:
			if not get_tree().paused:
				possessed.rotation.y -= event.relative.x * Config.POSSESS_TURN
			return
		if event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				possess_strike()
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				end_possession()
			return
		if event is InputEventKey and event.pressed and not event.echo:
			var act := Keys.action_for(event.physical_keycode)
			if event.physical_keycode == KEY_ESCAPE or act == "power_possess":
				end_possession()
			elif event.physical_keycode == KEY_SPACE or act == "pause":
				toggle_pause()
			elif act == "speed":
				cycle_speed()
			elif act == "mute":
				announce("Sound off." if sfx.toggle_mute() else "Sound on.")
		return
	if event is InputEventMouseButton and event.pressed and NetSession.current and NetSession.current.is_online() \
			and ((event.button_index == MOUSE_BUTTON_LEFT and event.alt_pressed) or (watching and event.button_index == MOUSE_BUTTON_MIDDLE)):
		NetSession.current.ping(_ground_point(event.position))   # LAN: show everyone this spot (v0.4.207)
		return
	if event is InputEventMouseButton:
		var c := _mouse_cell(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var unit := _unit_under(event.position)
				if selected_power >= 0:
					command({"do": "cast", "power": selected_power, "cell": c, "target": Net.id_of(unit)})
					return
				if unit == zeus:
					zeus.selected = true
					return
				if (unit is Acolyte or unit is Follower) and event.ctrl_pressed:
					command({"do": "prod", "unit": Net.id_of(unit)})
					return
				if unit is Acolyte or unit is Follower:
					command({"do": "pick", "unit": Net.id_of(unit)})
					return
				if unit is Enemy:
					if unit.subdued:
						command({"do": "pick", "unit": Net.id_of(unit)})
					return
				var olive := _olive_under(event.position)
				if olive:
					command({"do": "pick", "unit": Net.id_of(olive)})
					return
				zeus.selected = false
				if map.in_bounds(c):
					# Start on unmarked rock = mark; start on marked rock = unmark.
					_drag_start = c
					_last_paint = c
					_drag_mark = not map.marked.has(c)
					if room_tool == -1:
						_mark_undo.append([])
						if _mark_undo.size() > 20:
							_mark_undo.pop_front()
					if event.shift_pressed:
						_drag = Drag.RECT
					else:
						_drag = Drag.PAINT
						_apply_tool(c)
			elif _drag != Drag.NONE:
				if _drag == Drag.RECT:
					var r := _rect(_drag_start, c)
					for y in range(r.position.y, r.end.y):
						for x in range(r.position.x, r.end.x):
							_apply_tool(Vector2i(x, y))
				_drag = Drag.NONE
				_hover = Vector2i(-1, -1)
		elif event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
			var target := _unit_under(event.position)
			if target is Acolyte or target is Follower:
				command({"do": "prod", "unit": Net.id_of(target)})
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_right_down = true
				_right_dragging = false
				_right_press_pos = event.position
				_grab_point = _ground_point(event.position)
			else:
				# A short click (no drag) drops a held follower, or else moves Zeus.
				if _right_down and not _right_dragging:
					if selected_power >= 0:
						select_power(-1)   # right-click cancels a picked power (ian, v0.4.45)
					elif room_tool != -1:
						set_room_tool(-1)  # ...and a picked room, door, trap or Sell (v0.4.54)
					elif not hand.is_empty():
						var target := _unit_under(event.position)
						command({"do": "drop", "cell": _drop_cell(event.position), "onto": Net.id_of(target)})
					elif not zeus.selected and (_unit_under(event.position) is Acolyte or _unit_under(event.position) is Follower):
						# Empty hand, right-click one of yours: Divine Prod, Dungeon Keeper's slap (v0.4.366).
						command({"do": "prod", "unit": Net.id_of(_unit_under(event.position))})
					elif zeus.selected:
						var foe := _unit_under(event.position, true)
						if foe:
							command({"do": "zeus_attack", "unit": Net.id_of(foe)})
						elif map.rival_throne_cells.has(c):
							command({"do": "zeus_throne", "cell": c})
						elif map.is_walkable(c) and event.shift_pressed:
							command({"do": "leap", "cell": c})
						elif map.is_walkable(c):
							command({"do": "zeus_move", "cell": c})
				_right_down = false
				_right_dragging = false
	elif event is InputEventMouseMotion and _right_down:
		if not _right_dragging and event.position.distance_to(_right_press_pos) > 6.0:
			_right_dragging = true
		if _right_dragging:
			# Keep the grabbed ground point under the cursor.
			rig.pan_by(_grab_point - _ground_point(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_Z and (event.ctrl_pressed or event.meta_pressed):
			undo_marks()
			return
		match event.physical_keycode:   # fixed keys
			KEY_ENTER, KEY_KP_ENTER:
				if open_chat():
					get_viewport().set_input_as_handled()
				return
			KEY_F1:
				toggle_help()
				return
			KEY_ESCAPE:
				zeus.selected = false
				_drag = Drag.NONE
				set_room_tool(-1)
				select_power(-1)
				return
			KEY_SPACE:
				toggle_pause()
				return
			KEY_F5:
				quicksave()
				return
			KEY_F9:
				quickload()
				return
			KEY_F6, KEY_F7, KEY_F8:
				var slot: int = event.physical_keycode - KEY_F6 + 1
				if event.ctrl_pressed:
					rig.remember(slot)
					announce("View %d remembered. Press F%d to come back here." % [slot, slot + 5], Color(0.7, 0.9, 1.0))
				elif not rig.recall(slot):
					announce("No view %d yet. Press Ctrl+F%d to remember this one." % [slot, slot + 5], Color(0.8, 0.8, 0.8))
				return
			KEY_F11:
				Settings.toggle_fullscreen()
				return
			KEY_F12:
				take_screenshot()
				return
			KEY_F10:
				toggle_photo_mode()
				return
		var action := Keys.action_for(event.physical_keycode)
		if action.begins_with("room_") or action.begins_with("trap_"):
			for r in Rooms.INFO:
				if Keys.room_action(r) == action:
					set_room_tool(r)
			return
		if action.begins_with("power_"):
			for p in Powers.INFO:
				if Keys.power_action(p) == action:
					select_power(p)
			return
		match action:
			"home":
				rig.position = GameMap.cell_to_world(map.throne_cells[4])
			"zeus":
				if not zeus.dead:
					# Pressing it again while Zeus is selected makes the camera follow him (v0.4.279).
					if zeus.selected and rig.follow == null:
						rig.follow = zeus
						announce("The camera follows Zeus. Pan to stop.", Color(0.8, 0.9, 1.0))
					zeus.selected = true
					rig.position = Vector3(zeus.position.x, 0, zeus.position.z)
					rig._last_pos = rig.position
			"event":
				if last_event_at != Vector3.INF:
					rig.position = Vector3(last_event_at.x, 0, last_event_at.z)
			"guard":
				if zeus.selected and not zeus.dead:
					command({"do": "zeus_guard"})
					announce("Zeus stands guard here.", Color(1.0, 0.9, 0.5))
			"pause": toggle_pause()
			"speed":
				if watching:
					follow_host = true
					remove_meta("cam_set") if has_meta("cam_set") else null
					announce("Following the host's view.", Color(0.8, 0.9, 1.0))
				else:
					cycle_speed()
			"mute":
				announce("Sound off." if sfx.toggle_mute() else "Sound on.")
			"needy": focus_needy()
			"repeat":
				if last_room_tool >= 0 and room_tool != last_room_tool:
					set_room_tool(last_room_tool)
			"overlay": toggle_room_overlay()
			"sell":
				if not hand.is_empty() and hand.back() is Follower:
					sacrifice(hand.back())   # holding a follower, X "sells" them to Zeus (v0.4.306)
				else:
					set_room_tool(Rooms.SELL)

var last_room_tool := -1
var _achieve_in := 3.0
var autosave_in := Config.AUTOSAVE_EVERY

var photo_mode := false
var _photo_hidden: Array = []
var _photo_paused := false

## F10: hides the whole interface and pauses, so you can line up a clean shot (F12 saves it).
## The camera still pans, turns and zooms. F10 or Esc brings everything back.
func toggle_photo_mode() -> void:
	photo_mode = not photo_mode
	if photo_mode:
		_photo_hidden.clear()
		for c in get_children():
			if c is CanvasLayer and c.visible:
				c.visible = false
				_photo_hidden.append(c)
		_photo_paused = not get_tree().paused
		if _photo_paused:
			get_tree().paused = true
	else:
		for c in _photo_hidden:
			if is_instance_valid(c):
				c.visible = true
		_photo_hidden.clear()
		if _photo_paused and get_tree().paused:
			get_tree().paused = false
		_photo_paused = false

func take_screenshot() -> String:
	## F12: saves what's on screen to user://screenshots/ (v0.4.197).
	DirAccess.make_dir_recursive_absolute("user://screenshots")
	var t := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := "user://screenshots/temple_%s.png" % t
	var img := get_viewport().get_texture().get_image()
	if img == null or img.save_png(path) != OK:
		announce("Could not save the screenshot.", Color(1.0, 0.6, 0.5))
		return ""
	announce("Screenshot saved: %s" % ProjectSettings.globalize_path(path), Color(0.8, 0.9, 1.0))
	return path

func set_room_tool(t: int) -> void:
	if t >= 0 and not room_unlocked(t):
		var where := "Forge" if Rooms.FORGE_RESEARCH.any(func(it): return it[0] == t) else "Shrine"
		announce("The %s isn't discovered yet: followers working at the %s research it." % [Rooms.INFO[t]["label"], where], Color(0.85, 0.8, 0.7))
		return
	room_tool = -1 if t == room_tool else t
	if room_tool >= 0:
		last_room_tool = room_tool
	if room_tool != -1 and selected_power != -1:
		selected_power = -1
		if panel:
			panel.set_power(-1)
	if panel:
		panel.set_tool(room_tool)

var _mark_undo: Array = []   # one list of [cell, was marked] per drag, newest last (v0.4.252)
var _undoing := false

## Ctrl+Z: take back the last dig-marking drag.
func undo_marks() -> bool:
	while not _mark_undo.is_empty() and _mark_undo.back().is_empty():
		_mark_undo.pop_back()
	if _mark_undo.is_empty():
		announce("Nothing to undo.", Color(0.8, 0.8, 0.8))
		return false
	var group: Array = _mark_undo.pop_back()
	_undoing = true
	for e in group:
		command({"do": "mark", "cell": e[0], "on": e[1]})
	_undoing = false
	announce("Undid marking %d tile%s." % [group.size(), "" if group.size() == 1 else "s"], Color(0.8, 0.9, 1.0))
	return true

func _apply_tool(c: Vector2i) -> void:
	if room_tool == -1:
		command({"do": "mark", "cell": c, "on": _drag_mark})
	elif room_tool == Rooms.SELL:
		command({"do": "sell", "cell": c})
	else:
		command({"do": "room", "cell": c, "room": room_tool})

# ---------- commands (v0.4.182) ----------
# Every action a player takes on the game goes through command(): dig marks, rooms, powers,
# the hand and Zeus's orders. In a networked game the host runs the game and players send
# these dictionaries to it; units are named by Net ids. "by" is the player (0 for now).

var command_log: Array = []   # [game time, command, number], the newest COMMAND_LOG_MAX kept
var command_count := 0        # commands ever given this game

func tutorial_done() -> void:
	tutorial = false
	raid_in = minf(raid_in, Config.RAID_FIRST)
	announce("The tutorial is over. Poseidon stirs: raids begin in %d seconds." % int(raid_in), Color(1.0, 0.85, 0.5))

func command(cmd: Dictionary) -> bool:
	if watching:
		return false   # watchers look but don't touch (co-op will send these to the host)
	cmd["by"] = int(cmd.get("by", 0))
	command_count += 1
	command_log.append([stats["time"], cmd, command_count])
	if command_log.size() > Config.COMMAND_LOG_MAX:
		command_log.pop_front()
	var c: Vector2i = cmd.get("cell", Vector2i(-1, -1))
	var u: Node = Net.find(int(cmd.get("unit", 0)))
	match str(cmd.get("do", "")):
		"mark":
			var was_marked := map.marked.has(c)
			map.set_mark(c, bool(cmd.get("on", true)))
			if was_marked != map.marked.has(c) and not _mark_undo.is_empty() and not _undoing:
				_mark_undo.back().append([c, was_marked])
			return true
		"room":
			return place_room(c, int(cmd["room"]))
		"sell":
			return sell_room(c)
		"cast":
			return cast_power(int(cmd["power"]), c, Net.find(int(cmd.get("target", 0))) as Unit)
		"prod":
			if u is Unit:
				prod(u)
				return true
		"pick":
			if u is Node3D:
				pick_up(u)
				return hand.has(u)
		"drop":
			return drop_at(c, Net.find(int(cmd.get("onto", 0))) as Unit)
		"zeus_attack":
			if u is Unit and not zeus.dead:
				zeus.order_attack(u)
				return true
		"zeus_throne":
			if not zeus.dead:
				zeus.order_attack_throne(c)
				return true
		"zeus_move":
			if not zeus.dead:
				return zeus.order_move(c)
		"leap":
			return lightning_leap(c)
		"zeus_guard":
			if not zeus.dead:
				zeus.order_guard()
				return true
	return false

func _ground_point(screen_pos: Vector2) -> Vector3:
	var cam := rig.camera
	var o := cam.project_ray_origin(screen_pos)
	var d := cam.project_ray_normal(screen_pos)
	if absf(d.y) < 0.0001:
		return rig.position
	return o + d * (-o.y / d.y)

func _rect(a: Vector2i, b: Vector2i) -> Rect2i:
	var lo := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	var hi := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)

var _hand_full_note := 0.0

func pick_up(a: Node3D) -> void:
	if hand.has(a):
		return
	if hand.size() >= Config.HAND_MAX:   # Dungeon Keeper's hand holds eight (v0.4.323)
		if _hand_full_note <= 0.0:
			announce("Your hand is full (%d). Even a god has only so many fingers." % Config.HAND_MAX, Color(1.0, 0.8, 0.5))
			_hand_full_note = 4.0
		Sfx.ui("click", -8.0)
		return
	if a is Olive:
		map.ground_olives.erase(a)
		a.grove_cell = Vector2i(-1, -1)
	a.picked_up()
	hand.append(a)
	Sfx.ui("pickup", -6.0)
	if a is Unit:
		Sfx.unit(a, "pick", "", -4.0)   # Hya's yelp: art/sounds/<unit>_pick.ogg (v0.4.290)
		if (a is Follower or a is Acolyte) and _rng.randf() < 0.3:
			Effects.pop(self, a.position + Vector3(0, 1.6, 0), Gods.line("yelp_pick"), Color(1.0, 1.0, 0.85), true)   # (v0.4.307)

func can_drop(item: Node3D, c: Vector2i) -> bool:
	## Acolytes go on neutral floor or yours (not Poseidon's); olives on any open floor;
	## other followers only on yours.
	if not map.is_revealed(c):
		return false
	if item is Acolyte:
		return map.is_walkable(c) and not map.get_tile(c) in [Tiles.RIVAL_FLOOR, Tiles.RIVAL_THRONE]
	if item is Olive or item is Enemy:
		return map.is_walkable(c)
	if map.is_owned(c):
		return true
	# Divine presence: followers can be dropped on open floor right beside Zeus.
	return not zeus.dead and map.is_walkable(c) and GameMap.cell_to_world(c).distance_to(zeus.position) <= Config.DROP_NEAR_ZEUS

func drop_at(c: Vector2i, onto: Unit = null) -> bool:
	if hand.is_empty():
		return false
	var item: Node3D = hand.back()
	if item is Olive and onto is Follower:
		# Hand-feeding: the follower eats it straight away.
		hand.pop_back()
		var amb: bool = item.golden
		map.remove_olive(item)
		onto.feed(amb)
		onto.set_meta("hand_fed", true)   # for a "feed me" wish (v0.4.303)
		Sfx.at("favor", onto.position, -6.0)
		return true
	if item is Enemy and item.subdued and map.get_tile(c) == Tiles.THRONE:
		hand.pop_back()
		ransom(item)
		return true
	if item is Enemy and item.subdued and map.room_at(c) == Rooms.SHRINE:
		hand.pop_back()
		offer_captive(item, c)
		return true
	if not can_drop(item, c):
		return false
	hand.pop_back()
	item.dropped(GameMap.cell_to_world(c))
	Sfx.at("drop", GameMap.cell_to_world(c), -4.0)
	if item is Unit:
		Sfx.unit(item, "land", "", -4.0)   # art/sounds/<unit>_land.ogg (v0.4.290)
		_drop_fall(item)
	if item is Olive:
		map.ground_olives.append(item)
	return true

## A dropped unit falls the last bit from the hand and lands in a puff of dust (v0.4.376).
func _drop_fall(u: Node3D) -> void:
	var ground := u.position
	u.position = ground + Vector3(0, 0.9, 0)
	var t := u.create_tween()
	t.tween_property(u, "position:y", ground.y, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func(): Effects.floor_puff(self, ground, Color(0.55, 0.48, 0.4, 0.85)))

func _olive_under(screen_pos: Vector2) -> Olive:
	var cam := rig.camera
	var best: Olive = null
	var best_d := 16.0
	for o in map.ground_olives:
		if hand.has(o) or cam.is_position_behind(o.global_position):
			continue
		var d := cam.unproject_position(o.global_position).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = o
	return best

func _unit_under(screen_pos: Vector2, enemies_only := false) -> Unit:
	## The nearest unit within a few pixels of the click.
	var best: Unit = null
	var best_d := 28.0
	var cam := rig.camera
	var units: Array[Unit] = []
	if not enemies_only:
		if not zeus.dead:
			units.append(zeus)
		for a in acolytes:
			if not hand.has(a):
				units.append(a)
		for f in followers:
			if not hand.has(f):
				units.append(f)
	for e in enemies:
		if is_instance_valid(e) and e.visible and (not e.dead or (e.subdued and not enemies_only)):
			units.append(e)
	if poseidon and not poseidon.dead and poseidon.visible:
		units.append(poseidon)
	for u in units:
		var p := u.global_position + Vector3(0, 0.5, 0)
		if cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = u
	return best

func _clicked_zeus(screen_pos: Vector2) -> bool:
	var cam := rig.camera
	var p := zeus.global_position + Vector3(0, 0.7, 0)
	if cam.is_position_behind(p):
		return false
	return cam.unproject_position(p).distance_to(screen_pos) < 28.0

func _mouse_world(screen_pos: Vector2) -> Vector3:
	var cam := rig.camera
	var o := cam.project_ray_origin(screen_pos)
	var d := cam.project_ray_normal(screen_pos)
	if absf(d.y) < 0.0001:
		return Vector3.ZERO
	# Try the tops of blocks first, then the floor.
	var top := o + d * ((Config.WALL_HEIGHT - o.y) / d.y)
	# Unexplored open spaces are drawn as rock, so the cursor treats them as rock too (v0.4.314).
	if map.in_bounds(GameMap.world_to_cell(top)) and map.drawn_block(GameMap.world_to_cell(top)):
		return top
	# Then the side faces between the top and the floor, stepping down the ray.
	var steps := 6
	for i in range(1, steps + 1):
		var y := Config.WALL_HEIGHT * (1.0 - float(i) / steps)
		var p := o + d * ((y - o.y) / d.y)
		if map.in_bounds(GameMap.world_to_cell(p)) and map.drawn_block(GameMap.world_to_cell(p)):
			return p
	return o + d * ((0.0 - o.y) / d.y)

func _mouse_cell(screen_pos: Vector2) -> Vector2i:
	return GameMap.world_to_cell(_mouse_world(screen_pos))

## Where a held unit would land (Hya, v0.4.390): the cursor often sits on a wall's top or
## face right beside the open floor you mean. If the cell under the cursor can't take the
## drop, the nearest open neighbour that can (by on-screen distance from the cursor to the
## middle of its floor) wins, as long as it's within about a tile on screen.
func _drop_cell(screen_pos: Vector2) -> Vector2i:
	var c := _mouse_cell(screen_pos)
	if hand.is_empty():
		return c
	var item: Node3D = hand.back()
	if map.in_bounds(c) and can_drop(item, c):
		return c
	var cam := rig.camera
	var here := GameMap.cell_to_world(c)
	if cam.is_position_behind(here):
		return c
	var tile_px := cam.unproject_position(here).distance_to(cam.unproject_position(here + Vector3(1, 0, 0)))
	var best := c
	var best_d := tile_px * 1.1
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := c + Vector2i(dx, dy)
			if n == c or not map.in_bounds(n) or not can_drop(item, n):
				continue
			var w := GameMap.cell_to_world(n)
			if cam.is_position_behind(w):
				continue
			var d := cam.unproject_position(w).distance_to(screen_pos)
			if d < best_d:
				best_d = d
				best = n
	return best

func biome_now() -> String:
	## The title screen's pick, else the custom map's, else the campaign level's.
	if biome_override != "":
		return biome_override
	if not custom_map.is_empty():
		return str(custom_map.get("biome", "temple"))
	return Biomes.for_level(level)

func _build_environment() -> void:
	var bi := Biomes.info()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bi.get("bg", Color(0.02, 0.02, 0.03))
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = bi.get("ambient", Color(0.45, 0.45, 0.6))
	env.ambient_light_energy = bi.get("ambient_energy", 0.35)
	if not Settings.classic_view:
		env.ambient_light_energy *= DARK_AMBIENT   # darker, so the torches make pools of light (v0.4.363)
	if bi.has("fog"):
		env.fog_enabled = true
		env.fog_light_color = bi["fog"]
		env.fog_density = bi["fog_density"]
		env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true          # torch flames, lightning and glowing orbs bloom a little
	env.glow_intensity = 0.6
	env.glow_hdr_threshold = 0.9
	Settings.env = env
	Settings.apply_brightness()   # a little darker by default (v0.4.156)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	_sun = sun
	_env = env
	sun.rotation_degrees = Vector3(-60, 30, 0)
	sun.light_energy = bi.get("sun_energy", 0.45) * (1.0 if Settings.classic_view else DARK_SUN)
	sun.light_color = bi.get("sun", Color.WHITE)
	sun.shadow_enabled = true
	add_child(sun)
	# Real light from the wall torches nearest the camera (v0.4.363): warm pools in the dark,
	# like Dungeon Keeper. A small pool of lights moves to whichever torches are in view.
	for i in TORCH_LIGHTS:
		var tl := OmniLight3D.new()
		tl.light_color = Color(1.0, 0.62, 0.3)
		tl.omni_range = 4.2
		tl.omni_attenuation = 1.4
		tl.light_energy = 0.0
		tl.visible = false
		add_child(tl)
		_torch_lights.append(tl)
	for i in GLOW_LIGHTS:
		var gl := OmniLight3D.new()
		gl.omni_range = 3.6
		gl.omni_attenuation = 1.3
		gl.visible = false
		add_child(gl)
		_glow_lights.append(gl)
	# The "hand of god" light that follows the mouse.
	_cursor_light = OmniLight3D.new()
	_cursor_light.light_color = Color(1.0, 0.85, 0.6)
	_cursor_light.light_energy = 0.9 if Settings.matte else 1.6
	_cursor_light.omni_range = 6.0
	add_child(_cursor_light)

func _build_biome_particles() -> void:
	## Drifting dust, snow, embers, bubbles or leaves around the view (v0.4.180).
	var kind: String = Biomes.info().get("particles", "")
	if kind == "":
		return
	var p := GPUParticles3D.new()
	p.name = "BiomeParticles"
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16, 4, 12)
	var quad := QuadMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	p.draw_pass_1 = quad
	p.amount = 300
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.visibility_aabb = AABB(Vector3(-20, -6, -16), Vector3(40, 14, 32))
	var col := Color.WHITE
	match kind:
		"snow":
			pm.direction = Vector3(0.2, -1, 0)
			pm.gravity = Vector3(0.1, -0.4, 0)
			pm.initial_velocity_min = 0.5
			pm.initial_velocity_max = 1.0
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.4
			quad.size = Vector2(0.07, 0.07)
			col = Color(1, 1, 1, 0.85)
		"dust":
			pm.direction = Vector3(1, 0, 0.3)
			pm.gravity = Vector3(0, -0.02, 0)
			pm.initial_velocity_min = 0.3
			pm.initial_velocity_max = 0.8
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.6
			quad.size = Vector2(0.035, 0.035)
			col = Color(0.95, 0.8, 0.55, 0.5)
		"embers":
			pm.direction = Vector3(0, 1, 0)
			pm.gravity = Vector3(0, 0.15, 0)
			pm.initial_velocity_min = 0.2
			pm.initial_velocity_max = 0.6
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.8
			quad.size = Vector2(0.05, 0.05)
			col = Color(2.4, 0.9, 0.25, 0.9)   # over 1: it blooms
			p.amount = 160
		"bubbles":
			pm.direction = Vector3(0, 1, 0)
			pm.gravity = Vector3(0, 0.3, 0)
			pm.initial_velocity_min = 0.3
			pm.initial_velocity_max = 0.7
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.5
			pm.scale_min = 0.5
			pm.scale_max = 1.5
			quad.size = Vector2(0.06, 0.06)
			col = Color(0.75, 0.95, 1.0, 0.6)
			p.amount = 140
		"fireflies":
			pm.direction = Vector3(0, 0.2, 0)
			pm.gravity = Vector3.ZERO
			pm.initial_velocity_min = 0.05
			pm.initial_velocity_max = 0.2
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 1.0
			quad.size = Vector2(0.04, 0.04)
			col = Color(1.6, 2.0, 0.5, 0.9)   # glows
			p.amount = 90
			p.position = Vector3(0, 1.0, 0)
			pm.emission_box_extents = Vector3(16, 1.5, 12)
		"ash":
			pm.direction = Vector3(0.3, -1, 0)
			pm.gravity = Vector3(0.05, -0.2, 0)
			pm.initial_velocity_min = 0.2
			pm.initial_velocity_max = 0.5
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.5
			quad.size = Vector2(0.05, 0.05)
			col = Color(0.35, 0.33, 0.32, 0.8)
		"spray":
			pm.direction = Vector3(1, 0.1, 0.2)
			pm.gravity = Vector3(0, -0.05, 0)
			pm.initial_velocity_min = 0.6
			pm.initial_velocity_max = 1.2
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.4
			quad.size = Vector2(0.03, 0.03)
			col = Color(0.95, 1.0, 1.0, 0.55)
			p.amount = 120
		"pollen":
			pm.direction = Vector3(1, 0.2, 0.3)
			pm.gravity = Vector3.ZERO
			pm.initial_velocity_min = 0.2
			pm.initial_velocity_max = 0.5
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.8
			quad.size = Vector2(0.03, 0.03)
			col = Color(1.0, 0.95, 0.6, 0.7)
			p.amount = 80
		"leaves":
			pm.direction = Vector3(0.6, -0.5, 0.2)
			pm.gravity = Vector3(0.1, -0.15, 0)
			pm.initial_velocity_min = 0.3
			pm.initial_velocity_max = 0.6
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.7
			pm.angular_velocity_min = -90.0
			pm.angular_velocity_max = 90.0
			quad.size = Vector2(0.08, 0.05)
			col = Color(0.55, 0.75, 0.3, 0.9)
			p.amount = 60
	pm.color = col
	p.process_material = pm
	p.position = Vector3(0, 3, 0)
	rig.add_child(p)

## Hya's model for a big piece (v0.4.254): art/models/<name>.glb replaces the code-built
## shapes (lights, and anything marked "keep", stay). Centred on the piece, 1 unit = 1 tile.
func _swap_model(node: Node3D, model_name: String) -> bool:
	var m := Models.instance(model_name)
	if m == null:
		return false
	for c in node.get_children():
		if c is MeshInstance3D and not c.has_meta("keep"):
			c.visible = false
	node.add_child(m)
	return true

func _build_throne() -> void:
	var center := GameMap.cell_to_world(map.throne_cells[4])
	var throne := Node3D.new()
	_throne_node = throne
	throne.name = "Throne"
	throne.position = center
	add_child(throne)
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.9, 0.9, 0.86)
	TileArt.grit(marble, true)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.78, 0.25)
	gold.metallic = 0.7
	gold.roughness = 0.35
	TileArt.grit(gold)   # hammered gold
	# The seat stands at the back of the 3x3 so the Throne floor's centre picture shows (v0.4.155).
	var back := Vector3(0, 0, -0.85)
	_box(throne, Vector3(1.4, 0.14, 1.1), back + Vector3(0, 0.07, -0.05), marble)
	_box(throne, Vector3(1.0, 0.5, 0.9), back + Vector3(0, 0.45, 0), gold)
	_box(throne, Vector3(1.0, 1.6, 0.18), back + Vector3(0, 1.0, -0.4), gold)
	_box(throne, Vector3(0.15, 0.35, 0.8), back + Vector3(-0.45, 0.85, 0.0), gold)
	_box(throne, Vector3(0.15, 0.35, 0.8), back + Vector3(0.45, 0.85, 0.0), gold)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.5)
	light.light_energy = 1.4
	light.omni_range = 7.0
	light.position = Vector3(0, 2.5, 0.5)
	throne.add_child(light)
	_swap_model(throne, str(Gods.info()["art"]) + "_throne")

func _build_gate() -> void:
	## A small temple front: steps, six columns, an architrave and a pediment.
	var gate := Node3D.new()
	gate.name = "PilgrimGate"
	gate.position = GameMap.cell_to_world(map.gate_center())
	add_child(gate)
	var marble := StandardMaterial3D.new()
	marble.albedo_color = Color(0.88, 0.87, 0.82)
	# With Hya's gate floor art the floor shows (v0.4.162), and in the middle pilgrims climb out
	# of a glowing pit with a raised marble lip, like a Dungeon Keeper portal (v0.4.163).
	var open := TileArt.has("gate_floor")
	var base := 0.0 if open else 0.24
	var stone: StandardMaterial3D = TileArt.textured("gate_marble", marble.albedo_color, Vector3(0.6, 0.6, 0.6), true)
	var flutes: StandardMaterial3D = TileArt.textured("gate_column", marble.albedo_color, Vector3(2, 1, 1))
	if not open:
		_box(gate, Vector3(2.8, 0.12, 2.8), Vector3(0, 0.06, 0), stone)
		_box(gate, Vector3(2.5, 0.12, 2.5), Vector3(0, 0.18, 0), stone)
	# Open gate (v0.4.163): a temple front along the back edge, so the arrival pit in front
	# of it stays in view from the usual camera. Without floor art: the old closed temple.
	var cols: Array = []
	if open:
		for x in [-1.1, -0.37, 0.37, 1.1]:
			cols.append(Vector3(x, 0, -1.05))
	else:
		for x in [-1.0, 0.0, 1.0]:
			for z in [-0.9, 0.9]:
				cols.append(Vector3(x, 0, z))
	for cp in cols:
		var col := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.11
		cm.bottom_radius = 0.13
		cm.height = 1.5
		cm.radial_segments = 16
		cm.material = flutes
		col.mesh = cm
		col.position = Vector3(cp.x, base + 0.75, cp.z)
		gate.add_child(col)
		_box(gate, Vector3(0.3, 0.06, 0.3), Vector3(cp.x, base + 1.52, cp.z), stone)   # capital
		if open:
			_box(gate, Vector3(0.34, 0.1, 0.34), Vector3(cp.x, 0.05, cp.z), stone)   # plinth
	var top := base + 1.62
	if open:
		_box(gate, Vector3(2.75, 0.1, 0.5), Vector3(0, 0.05, -1.05), stone)   # stylobate
		_box(gate, Vector3(2.7, 0.2, 0.42), Vector3(0, top, -1.05), stone)   # architrave
		_box(gate, Vector3(2.85, 0.06, 0.5), Vector3(0, top + 0.13, -1.05), stone)   # cornice
		var gab := MeshInstance3D.new()
		var gm := PrismMesh.new()
		gm.size = Vector3(2.85, 0.55, 0.44)
		gm.material = stone
		gab.mesh = gm
		gab.position = Vector3(0, top + 0.43, -1.05)
		gate.add_child(gab)
		var before := gate.get_child_count()
		_build_gate_pit(gate, stone)
		for i in range(before, gate.get_child_count()):
			gate.get_child(i).set_meta("keep", true)   # the pit stays even with Hya's model
	else:
		_box(gate, Vector3(2.6, 0.18, 2.2), Vector3(0, 1.83, 0), stone)
		var ped := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(2.6, 0.5, 2.2)
		pm.material = stone
		ped.mesh = pm
		ped.position = Vector3(0, 2.17, 0)
		gate.add_child(ped)
	_gate_light = OmniLight3D.new()
	_gate_light.light_color = Color(0.6, 0.6, 0.6)
	_gate_light.light_energy = 0.4
	_gate_light.omni_range = 5.0
	_gate_light.position = Vector3(0, 1.2, 0)
	gate.add_child(_gate_light)
	_swap_model(gate, "pilgrim_gate")
	map.gate_claimed.connect(func():
		on_gate_claimed()
		announce("The Pilgrim Gate is yours. Followers can now find you.", Color(0.7, 0.9, 1.0)))

	map.relic_found.connect(on_relic_found)
	map.ruin_claimed.connect(on_ruin_claimed)

var _ruin_announced := {}

func on_ruin_claimed(c: Vector2i, r: int) -> void:
	## An Acolyte claimed a tile of an ancient room: it is yours, free (v0.4.113).
	Effects.sparkle(self, GameMap.cell_to_world(c) + Vector3(0, 0.4, 0), Color(0.9, 0.85, 0.6))
	if _ruin_announced.has(r):
		return
	_ruin_announced[r] = true
	Sfx.at("chime", GameMap.cell_to_world(c))
	announce("Your Acolytes reclaim an ancient %s! Each tile they claim there is yours for free." % Rooms.INFO[r]["label"], Color(0.95, 0.9, 0.6), GameMap.cell_to_world(c))

func on_relic_found(c: Vector2i, id: String) -> void:
	var at := GameMap.cell_to_world(c)
	match id:
		"fleece":
			offerings += Config.RELIC_GOLD
		"laurel":
			for f in followers:
				if is_instance_valid(f) and not f.dead and f.level < Config.LEVEL_XP.size():
					f.set_level(f.level + 1, Config.LEVEL_XP[f.level])
					f.hp = f.max_hp
		"amphora":
			for i in Config.RELIC_OLIVES:
				var spot := map.random_owned_near(map.throne_cells[4], 4, _rng)
				map.spawn_olive(GameMap.cell_to_world(spot) + Vector3(_rng.randf_range(-0.3, 0.3), 0, _rng.randf_range(-0.3, 0.3)))
		"sandals":
			map.reveal_all()
	stats["relics"] = stats.get("relics", 0) + 1
	var info: Dictionary = Config.RELICS[id]
	Sfx.at("chime", at, 0.0)
	Effects.ring(self, at, 2.5, Color(1.0, 0.85, 0.3))
	Effects.pop(self, at + Vector3(0, 1.5, 0), info["name"], Color(1.0, 0.85, 0.35), true)
	announce("Relic found: %s! (%s)" % [info["name"], info["text"]], Color(1.0, 0.85, 0.35), at)
	Toast.pop(self, "Relic: " + str(info["name"]), str(info["text"]).left(1).to_upper() + str(info["text"]).substr(1) + ".", UiArt.icon("relic_" + id))   # (v0.4.280)

static var pending_load := {}   # a save to apply when the next level starts

func quickload() -> void:
	var d := SaveGame.latest()
	if d.is_empty():
		announce("No saved game yet (F5 saves).", Color(1.0, 0.7, 0.5))
		return
	load_save(d)

## Save slots (v0.4.239): five named saves besides the quicksave and autosave.
func save_slot(i: int) -> void:
	if watching:
		return
	var ok := SaveGame.write(self, SaveGame.slot_path(i))
	announce(("Saved in slot %d." % i) if ok else "Could not save the game.", Color(0.8, 0.9, 1.0))

func load_slot(i: int) -> void:
	var d := SaveGame.read(SaveGame.slot_path(i))
	if d.is_empty():
		announce("Slot %d is empty." % i, Color(1.0, 0.7, 0.5))
		return
	load_save(d)

func load_save(d: Dictionary) -> void:
	pending_load = d
	level = int(d.get("level", 1))
	map_seed = int(d.get("map_seed", 0))
	custom_map = SaveGame.custom_map_of(d)
	biome_override = str(d.get("biome", ""))
	tutorial = false
	var tree := get_tree()
	tree.paused = false
	var was_current := tree.current_scene == self
	var fresh: Node = load("res://main.tscn").instantiate()
	var parent := get_parent()
	parent.remove_child(self)
	parent.add_child(fresh)
	if was_current:
		tree.current_scene = fresh
	queue_free()

func on_gate_claimed() -> void:
	_gate_light.light_color = Color(0.55, 0.75, 1.0)
	_gate_light.light_energy = 1.2 if _pit_glow else 2.0
	if _pit_glow:
		_pit_glow.emission_energy_multiplier = 0.45
		_pit_light.light_energy = 0.6

var _pit_glow: StandardMaterial3D
var _pit_light: OmniLight3D

func _build_pit_fog(gate: Node3D) -> void:
	## Dark fog curling out of the pit and creeping over its lip (Hya, v0.4.164): soft, dark,
	## see-through puffs that rise a little, spread out along the floor and fade.
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var d := Vector2(x - 15.5, y - 15.5).length() / 15.5
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	var puff := QuadMesh.new()
	puff.size = Vector2(0.7, 0.7)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	puff.material = m
	# Out over the lip: rises a little, creeps outward along the floor.
	gate.add_child(_fog_emitter(puff, "PitFog", 44, 5.0, Vector3(0.45, 0.05, 0.45), 0.12, 0.05, 0.12, 0.25, 0.4, 0.8))
	# Inside the shaft: a thick, slowly churning layer that newcomers rise out of.
	gate.add_child(_fog_emitter(puff, "PitFogInner", 22, 3.0, Vector3(0.3, 0.1, 0.3), -0.42, 0.02, 0.08, 0.0, 0.0, 0.8))

func _fog_emitter(puff: Mesh, fog_name: String, amount: int, life: float, box: Vector3, y: float,
		v_min: float, v_max: float, out_min: float, out_max: float, alpha: float) -> CPUParticles3D:
	var fog := CPUParticles3D.new()
	fog.name = fog_name
	fog.mesh = puff
	fog.amount = amount
	fog.lifetime = life
	fog.preprocess = life
	fog.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fog.emission_box_extents = box
	fog.position = Vector3(0, y, 0)
	fog.direction = Vector3(0, 1, 0)
	fog.spread = 80.0
	fog.initial_velocity_min = v_min
	fog.initial_velocity_max = v_max
	fog.gravity = Vector3(0, -0.04, 0)   # settles low, like heavy smoke
	fog.radial_accel_min = out_min
	fog.radial_accel_max = out_max
	fog.damping_min = 0.05
	fog.damping_max = 0.1
	fog.angle_min = -180.0
	fog.angle_max = 180.0
	fog.angular_velocity_min = -15.0
	fog.angular_velocity_max = 15.0
	fog.scale_amount_min = 0.7
	fog.scale_amount_max = 1.3
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 1.6))
	fog.scale_amount_curve = grow
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.04, 0.03, 0.05, 0.0))
	ramp.set_color(1, Color(0.04, 0.03, 0.05, 0.0))
	ramp.add_point(0.25, Color(0.05, 0.04, 0.06, alpha))
	ramp.add_point(0.7, Color(0.06, 0.05, 0.07, alpha * 0.6))
	fog.color_ramp = ramp
	return fog

var _music_t := 0.0

func music_mood() -> String:
	## battle: a rival is fighting on or next to your floor, or the Throne was just hit.
	## tense: a raid comes within 30 s, or rivals walk your floor without fighting.
	var on_floor := 0
	for e in enemies:
		if not is_instance_valid(e) or e.subdued or e.cell_in_prison.x >= 0 or e.hp <= 0.0:
			continue
		var c := GameMap.world_to_cell(e.position)
		if map.is_owned(c):
			on_floor += 1
			if is_instance_valid(e.foe):
				return "battle"
	if _throne_alarm > 10.0:
		return "battle"
	if on_floor > 0 or (raid_in > 0.0 and raid_in < 30.0):
		return "tense"
	return "calm"

func _tick_daylight(_delta: float) -> void:
	## Outdoors (v0.4.187): the sun crosses the sky and night falls, a full day every
	## Config.DAY_LENGTH seconds. Looks only; the rules don't change at night.
	if not Biomes.info().get("daylight", false) or _sun == null:
		return
	var t := fmod(stats["time"] / Config.DAY_LENGTH + 0.25, 1.0)   # starts mid-morning
	var height := sin(t * TAU)                # 1 noon, -1 midnight
	var day := clampf(height * 1.5 + 0.5, 0.0, 1.0)
	var bi := Biomes.info()
	_sun.rotation_degrees = Vector3(-20.0 - 50.0 * maxf(0.0, height), 30.0 + t * 360.0, 0)
	_sun.light_energy = lerpf(0.12, float(bi.get("sun_energy", 1.0)), day)
	_sun.light_color = Color(0.55, 0.6, 0.95).lerp(Color(1.0, 0.75, 0.5), clampf(1.0 - absf(height) * 3.0, 0.0, 1.0) * day).lerp(bi.get("sun", Color.WHITE), clampf(height, 0.0, 1.0))
	if _env:
		_env.ambient_light_energy = lerpf(0.25, float(bi.get("ambient_energy", 0.7)), day)
		_env.ambient_light_color = Color(0.35, 0.4, 0.7).lerp(bi.get("ambient", Color.WHITE), day)
		_env.background_color = Color(0.03, 0.04, 0.10).lerp(bi.get("bg", Color.BLACK), day)

var weather_in := 0.0     # seconds until the biome's next weather event (v0.4.190)
var weather_left := 0.0
var _weather_fx: GPUParticles3D

func _tick_weather(delta: float) -> void:
	var kinds: Array = Biomes.BIOME_WEATHER.get(Biomes.current, [])
	if kinds.is_empty() or (not Settings.weather_events and Biomes.weather == ""):
		return
	if Biomes.weather != "":
		weather_left -= delta
		if Biomes.WEATHER[Biomes.weather].get("bolts", false):
			_bolt_in -= delta
			if _bolt_in <= 0.0:
				_bolt_in = _rng.randf_range(Config.STORM_BOLT_EVERY[0], Config.STORM_BOLT_EVERY[1])
				storm_bolt()
		if weather_left <= 0.0:
			end_weather()
		return
	if weather_in <= 0.0:
		weather_in = _rng.randf_range(Config.WEATHER_INTERVAL[0], Config.WEATHER_INTERVAL[1])
		return
	weather_in -= delta
	if weather_in <= 0.0:
		start_weather(kinds[_rng.randi() % kinds.size()])

var _bolt_in := 5.0

## Thunderstorm: a stray bolt hits a raider somewhere in your temple, or the open ground.
func storm_bolt() -> Enemy:
	var pool: Array = enemies.filter(func(e): return is_instance_valid(e) and not e.dead and not e.guard and map.is_revealed(e.cell()))
	if pool.is_empty():
		return null
	var e: Enemy = pool[_rng.randi() % pool.size()]
	e.take_damage(Config.LIGHTNING_DAMAGE * Config.STORM_BOLT_DAMAGE)
	Effects.lightning(self, e.position)
	Sfx.at("lightning", e.position, -4.0)
	rig.shake(0.3, e.position)
	return e

func start_weather(w: String) -> void:
	Biomes.weather = w
	weather_left = _rng.randf_range(Config.WEATHER_TIME[0], Config.WEATHER_TIME[1])
	var info: Dictionary = Biomes.WEATHER[w]
	announce(info["about"], Color(0.85, 0.85, 0.7))
	if _env and _env.fog_enabled:
		_env.fog_density = float(Biomes.info().get("fog_density", 0.01)) * float(info.get("fog", 1.0))
	var bp := rig.get_node_or_null("BiomeParticles") as GPUParticles3D
	if bp:
		bp.amount_ratio = 1.0
		bp.speed_scale = float(info.get("particles", 1.0))
	if info.get("rain", false):
		_weather_fx = _rain_particles()
		rig.add_child(_weather_fx)

func end_weather() -> void:
	if Biomes.weather == "":
		return
	announce("The %s has passed." % str(Biomes.WEATHER[Biomes.weather]["name"]).to_lower(), Color(0.75, 0.8, 0.7))
	Biomes.weather = ""
	weather_in = _rng.randf_range(Config.WEATHER_INTERVAL[0], Config.WEATHER_INTERVAL[1])
	if _env and _env.fog_enabled:
		_env.fog_density = float(Biomes.info().get("fog_density", 0.01))
	var bp := rig.get_node_or_null("BiomeParticles") as GPUParticles3D
	if bp:
		bp.speed_scale = 1.0
	if is_instance_valid(_weather_fx):
		_weather_fx.queue_free()
	_weather_fx = null

func _rain_particles() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(16, 1, 12)
	pm.direction = Vector3(0.1, -1, 0)
	pm.spread = 3.0
	pm.initial_velocity_min = 9.0
	pm.initial_velocity_max = 11.0
	pm.gravity = Vector3(0, -4, 0)
	pm.color = Color(0.7, 0.8, 1.0, 0.5)
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.015, 0.25)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	p.draw_pass_1 = quad
	p.amount = 500
	p.lifetime = 1.0
	p.position = Vector3(0, 7, 0)
	p.visibility_aabb = AABB(Vector3(-20, -10, -16), Vector3(40, 14, 32))
	return p

func _tick_music(delta: float) -> void:
	_music_t -= delta
	if _music_t > 0.0:
		return
	_music_t = Config.MUSIC_CHECK
	Music.play_mood(music_mood())

func rise_from_pit(u: Unit) -> void:
	## A newcomer spins up out of the fog in the Gate's pit (Hya, v0.4.164).
	if _pit_glow == null:
		return
	u.position.y = -0.55
	Sfx.at("spawn", u.global_position if u.is_inside_tree() else u.position, -4.0)
	var tw := u.create_tween().set_parallel(true)
	tw.tween_property(u, "position:y", 0.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(u, "rotation:y", u.rotation.y + TAU * 2.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _build_gate_pit(gate: Node3D, stone: Material) -> void:
	## The arrival pit: a sunken shaft in the middle tile, walled in marble, with a glowing
	## floor (the centre of Hya's gate art) and a raised lip around the rim.
	const DEPTH := 0.5
	const LIP_H := 0.1
	const LIP_W := 0.12
	var half := 0.5
	var shaft: StandardMaterial3D = stone.duplicate()
	shaft.albedo_color = Color(0.55, 0.52, 0.48)   # the shaft is in shadow
	for side in [-1.0, 1.0]:   # shaft walls, just inside the tile edge
		_box(gate, Vector3(1.0, DEPTH, 0.04), Vector3(0, -DEPTH * 0.5, side * (half - 0.02)), shaft)
		_box(gate, Vector3(0.04, DEPTH, 1.0), Vector3(side * (half - 0.02), -DEPTH * 0.5, 0), shaft)
	for side in [-1.0, 1.0]:   # the lip: a raised kerb astride the rim
		_box(gate, Vector3(1.0 + LIP_W, LIP_H, LIP_W), Vector3(0, LIP_H * 0.5, side * half), stone)
		_box(gate, Vector3(LIP_W, LIP_H, 1.0 + LIP_W), Vector3(side * half, LIP_H * 0.5, 0), stone)
	_pit_glow = StandardMaterial3D.new()
	var img: Image = (load(TileArt.path("gate_floor")) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	var w := img.get_width() / 3
	var mid := ImageTexture.create_from_image(img.get_region(Rect2i(w, w, w, w)) if img.get_width() >= 96 else img)
	_pit_glow.albedo_texture = mid
	_pit_glow.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_pit_glow.emission_enabled = true
	_pit_glow.emission_texture = mid
	_pit_glow.emission = Color(0.9, 0.85, 0.6)
	_pit_glow.emission_energy_multiplier = 0.3
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(0.96, 0.96)
	pm.material = _pit_glow
	floor_mi.mesh = pm
	floor_mi.position.y = -DEPTH
	gate.add_child(floor_mi)
	_build_pit_fog(gate)
	_pit_light = OmniLight3D.new()
	_pit_light.light_color = Color(1.0, 0.92, 0.7)
	_pit_light.light_energy = 0.5
	_pit_light.omni_range = 1.6
	_pit_light.position = Vector3(0, -0.2, 0)
	gate.add_child(_pit_light)

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	b.material = mat
	mi.mesh = b
	mi.position = pos
	parent.add_child(mi)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	panel = SidePanel.new()
	layer.add_child(panel)
	panel.setup(self)
	_tooltip = Label.new()
	_tooltip.add_theme_font_size_override("font_size", 14)
	_tooltip.add_theme_color_override("font_outline_color", Color.BLACK)
	_tooltip.add_theme_constant_override("outline_size", 4)
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_tooltip)
	_raid_arrow = Label.new()
	_raid_arrow.add_theme_font_size_override("font_size", 18)
	_raid_arrow.add_theme_color_override("font_color", Color(1.0, 0.55, 0.35))
	_raid_arrow.add_theme_color_override("font_outline_color", Color.BLACK)
	_raid_arrow.add_theme_constant_override("outline_size", 5)
	_raid_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raid_arrow.visible = false
	layer.add_child(_raid_arrow)
	var help := Label.new()
	help.text = "Drag: dig or build (Shift: box)  |  Click: pick up  Right-click: drop, slap, or move/attack with Zeus  |  Right-drag/WASD: pan  Q/E: rotate  Wheel: zoom  |  P: pause  F: speed  |  F1: help"
	help.add_theme_font_size_override("font_size", 13)
	help.modulate = Color(1, 1, 1, 0.6)
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.position = Vector2(SidePanel.WIDTH + 16, -28)
	help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(help)

var _raid_arrow: Label

func raid_centre() -> Vector3:
	## Where the raid on its way is, on average (INF when there's none).
	var sum := Vector3.ZERO
	var n := 0
	for e in raid_party:
		if is_instance_valid(e) and not e.dead and not e.subdued and not e.guard and not e.fleeing:
			sum += e.position
			n += 1
	return Vector3.INF if n == 0 else sum / n

func _update_raid_arrow() -> void:
	## An arrow on the screen edge pointing at an incoming raid you can't see (v0.4.137).
	if _raid_arrow == null:
		return
	var at := raid_centre()
	if at == Vector3.INF or rig == null or rig.camera == null:
		_raid_arrow.visible = false
		return
	var vp := get_viewport().get_visible_rect().size
	var cam: Camera3D = rig.camera
	var on := not cam.is_position_behind(at)
	var sp := cam.unproject_position(at)
	var view := Rect2(Vector2(SidePanel.WIDTH, 0), Vector2(vp.x - SidePanel.WIDTH, vp.y))
	if on and view.grow(-20).has_point(sp):
		_raid_arrow.visible = false
		return
	var centre := view.get_center()
	var dir := (sp - centre).normalized() if on else (centre - sp).normalized()
	var arrows := ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"]
	var idx := int(round(fposmod(dir.angle(), TAU) / (TAU / 8.0))) % 8
	_raid_arrow.text = "%s Raid %s" % [arrows[idx], arrows[idx]]
	var half := view.size * 0.5 - Vector2(70, 30)
	var k := minf(half.x / maxf(absf(dir.x), 0.001), half.y / maxf(absf(dir.y), 0.001))
	_raid_arrow.position = centre + dir * k - Vector2(40, 12)
	_raid_arrow.visible = true

func _update_torch_lights(delta: float) -> void:
	## Every half second, move the torch lights to the torches nearest the middle of the view;
	## in between they flicker a little.
	if _torch_lights.is_empty() or map == null:
		return
	if Time.get_ticks_msec() >= _torch_pick_at:   # real time, so it works while paused too
		_torch_pick_at = Time.get_ticks_msec() + 500
		var focus: Vector3 = rig.position
		var spots: Array = map.torch_spots.duplicate()
		spots.sort_custom(func(a, b): return a.distance_squared_to(focus) < b.distance_squared_to(focus))
		var glows: Array = map.room_glows.duplicate()
		glows.sort_custom(func(a, b): return a[0].distance_squared_to(focus) < b[0].distance_squared_to(focus))
		for i in _glow_lights.size():
			var gl := _glow_lights[i]
			gl.visible = i < glows.size() and glows[i][0].distance_to(focus) < 16.0
			if gl.visible:
				gl.position = glows[i][0]
				gl.light_color = glows[i][1]
		for i in _torch_lights.size():
			var tl := _torch_lights[i]
			tl.visible = i < spots.size() and spots[i].distance_to(focus) < 16.0
			if tl.visible:
				tl.position = spots[i]
	var t := Time.get_ticks_msec() / 1000.0
	for i in _torch_lights.size():
		_torch_lights[i].light_energy = 1.5 + 0.12 * sin(t * 7.3 + i * 1.7) + 0.07 * sin(t * 13.1 + i * 2.9)
	for i in _glow_lights.size():
		var forge: bool = _glow_lights[i].light_color.g < 0.6
		_glow_lights[i].light_energy = (1.6 + 0.35 * sin(t * 9.0 + i) * sin(t * 3.1 + i * 2.0)) if forge else 1.0 + 0.1 * sin(t * 1.5 + i)

## The cursor is the hand of god (v0.4.363): open while empty, a fist while holding something.
## art/ui/cursor_hand.png and cursor_grab.png (32x32); Hya's own files replace them.
var _cursor_grabbing := -1
var _hand_last := Vector3.INF
var _hand_swing := Vector3.ZERO

func _update_hand_cursor() -> void:
	var want := 0 if hand.is_empty() else 1
	if want == _cursor_grabbing or DisplayServer.get_name() == "headless":
		return
	_cursor_grabbing = want
	var t: Texture2D = UiArt.tex("cursor_grab" if want == 1 else "cursor_hand")
	if t == null:
		Input.set_custom_mouse_cursor(null)
		return
	Input.set_custom_mouse_cursor(t, Input.CURSOR_ARROW, Vector2(12, 3) if want == 0 else Vector2(14, 10))

func _update_hud(delta: float) -> void:
	panel.refresh(delta)
	_update_hand_cursor()
	_update_torch_lights(delta)
	_update_raid_arrow()
	var mp := get_viewport().get_mouse_position()
	_tooltip.position = mp + Vector2(18, 14)
	_tooltip.text = "" if mp.x < SidePanel.WIDTH or result != "" else _describe_under(mp)
	if possessed and is_instance_valid(possessed):
		var size := get_viewport().get_visible_rect().size
		_tooltip.position = Vector2(SidePanel.WIDTH + 24, size.y - 80)
		_tooltip.text = "Possessing a %s (level %d)   hp %d / %d   Faith %d   |   WASD walk  mouse or Q/E turn  click strike  Esc leave" % [
			possessed.kind_name(), possessed.level, int(possessed.hp), int(possessed.max_hp), int(faith)]

var _preview_cells: Array[Vector2i] = []
var _preview_eff_key := ""
var _preview_eff_text := ""

func _room_preview_text() -> String:
	## With a room picked, the tooltip says how efficient the room would be (v0.4.60).
	if room_tool < 0 or room_tool == Rooms.DOOR or room_tool == Rooms.BRIDGE or Rooms.is_trap(room_tool) or _preview_cells.is_empty():
		return ""
	var key := "%d %s %d" % [room_tool, str(_preview_cells), map.rooms.size()]
	if key != _preview_eff_key:
		_preview_eff_key = key
		var info: Array = map.preview_efficiency(_preview_cells, room_tool)
		_preview_eff_text = "" if info.is_empty() else "%s here: %d tiles, %d%% efficient (shape %d%%, walls %d%%)" % [
			Rooms.INFO[room_tool]["label"], info[1], roundi(info[0] * 100.0), roundi(info[2] * 100.0), roundi(info[3] * 100.0)]
	return _preview_eff_text

func _describe_under(mp: Vector2) -> String:
	var u := _unit_under(mp)
	if u is Follower:
		return "%s (level %d%s): %s\nhp %d / %d   mood %d   hunger %d   energy %d   wage %d%s" % [u.display_name(), u.level, (", Bronze Arms" if u.armed else "") + (", shielded -%d%% damage" % roundi(100.0 - 100.0 * u.damage_taken_mult()) if u.damage_taken_mult() < 0.999 else ""), u.activity(), int(u.hp), int(u.max_hp), int(u.mood), int(u.hunger), int(u.energy), u.wage(), (("   kills %d" % u.kills) if u.kills > 0 else "") + (("\n" + u.quirk_text()) if u.quirk_text() != "" else "")]
	if u is Acolyte:
		return "Acolyte%s: %s" % [(" (rank %d, works %d%% faster)" % [u.rank, roundi(100.0 * (u.work_mult() - 1.0))]) if u.rank > 1 else "", u.activity()]
	if u is Enemy:
		return "%s: %s   hp %d / %d" % [u.kind_name(), u.activity(), int(u.hp), int(u.max_hp)]
	if u == zeus:
		return "Zeus" + (" level %d (%d kills)" % [zeus.level, zeus.kills] if zeus.level > 1 else "") + (" (guarding)" if zeus.guard_post.x >= 0 else "") + (" (selected: right-click to move, G to guard here)" if zeus.selected else " (click to select)")
	var c := _mouse_cell(mp)
	if not map.in_bounds(c):
		return ""
	var preview := _room_preview_text()
	if preview != "":
		return preview
	var t := map.get_tile(c)
	var text: String = Tiles.INFO[t]["name"].capitalize().replace("_", " ")
	if not map.is_revealed(c) and not Tiles.is_block(t):
		return "Rock" + ("   (marked for digging)" if map.marked.has(c) else "")
	if map.rooms.has(c):
		text = Rooms.INFO[map.rooms[c]]["label"]
		var rr: int = map.rooms[c]
		if rr != Rooms.DOOR and not Rooms.is_trap(rr):
			var ei: Array = map.room_eff_info(c)
			text += "   %d tiles, %d%% efficient (shape %d%%, walls %d%%)" % [ei[1], roundi(ei[0] * 100.0), roundi(ei[2] * 100.0), roundi(ei[3] * 100.0)]
			text += "   " + room_use_text(rr)
	elif t == Tiles.ORICHALCUM:
		text = "Orichalcum seam: never runs out. Mark it and Acolytes mine %d gold a chunk until you unmark it" % Config.ORICHALCUM_GOLD
	elif map.ruins.has(c) and map.is_revealed(c):
		text = "Ruins of an ancient %s. Claim the floor and the room is yours for free" % Rooms.INFO[map.ruins[c]]["label"]
	elif map.relics.has(c):
		var ri: Dictionary = Config.RELICS[map.relics[c]]
		text = "Relic: %s (%s). An Acolyte claiming this tile takes it" % [ri["name"], ri["text"]]
	elif t == Tiles.GATE:
		text = "Pilgrim Gate" + ("" if map.gate_owned else " (claim it to let followers in)")
	elif t == Tiles.RIVAL_THRONE:
		text = "Poseidon's Throne   %d / %d" % [int(rival_throne_hp), int(rival_throne_max())]
	elif t == Tiles.RIVAL_FLOOR:
		text = "Tidecaller temple floor (Acolytes can claim it)"
	elif t == Tiles.THRONE:
		text = "Throne of Olympus   %d / %d" % [int(throne_hp), int(throne_max())]
	elif t == Tiles.CLAIMED:
		text = ""   # your own bare floor needs no label under the hand (v0.4.364)
	if map.marked.has(c):
		text += " (marked for digging)"
	return text

func pick_up_next(kind_name: String) -> void:
	## Side panel: grab the next follower of this kind, idle ones first.
	var pool: Array = acolytes if kind_name == "Acolyte" else followers.filter(func(f): return f.kind_name() == kind_name)
	pool = pool.filter(func(u): return not hand.has(u))
	if pool.is_empty():
		return
	pool.sort_custom(func(a, b): return a.activity() == "Idle" and b.activity() != "Idle")
	pick_up(pool[0])

var _need_index := -1

func focus_needy() -> Follower:
	## N: jump the camera to the next follower with a word over their head (v0.4.91).
	var pool: Array = followers.filter(func(f): return is_instance_valid(f) and not hand.has(f) and f.need_text() != "")
	if pool.is_empty():
		announce(Gods.line("content"), Color(0.6, 1.0, 0.6))
		return null
	_need_index = (_need_index + 1) % pool.size()
	var f: Follower = pool[_need_index]
	rig.position = Vector3(f.position.x, 0, f.position.z)
	announce("%s: %s (%d of %d in need)" % [f.display_name(), f.need_text(), _need_index + 1, pool.size()], Color(1.0, 0.85, 0.6))
	return f

func focus_next(kind_name: String) -> void:
	## Side panel: jump the camera to followers of this kind, one after another.
	var pool: Array = acolytes if kind_name == "Acolyte" else followers.filter(func(f): return f.kind_name() == kind_name)
	if pool.is_empty():
		return
	_focus_index = (_focus_index + 1) % pool.size()
	rig.position = Vector3(pool[_focus_index].position.x, 0, pool[_focus_index].position.z)


func laurels() -> Dictionary:
	## Up to three honours for a win (v0.4.128): the victory itself, a swift one, an unbowed one.
	var swift: bool = stats["time"] < Config.LAUREL_SWIFT
	var unbowed: bool = zeus_deaths == 0 and throne_hp >= throne_max() * 0.5
	return {"swift": swift, "unbowed": unbowed, "count": 1 + int(swift) + int(unbowed)}

## The three followers with the most kills, for the end screen (v0.4.263).
func honours_text() -> String:
	var best: Array = followers.filter(func(f): return is_instance_valid(f) and f.kills > 0)
	best.sort_custom(func(a, b): return a.kills > b.kills)
	if best.is_empty():
		return ""
	var parts: Array[String] = []
	for f in best.slice(0, 3):
		parts.append("%s (level %d): %d kill%s" % [f.display_name(), f.level, f.kills, "" if f.kills == 1 else "s"])
	return "Honours:  " + "   ".join(parts)

## Followers who died this level, remembered on the end screen (v0.4.296).
func fallen_text() -> String:
	if fallen.is_empty():
		return ""
	var shown := fallen.slice(0, 6)
	var more := fallen.size() - shown.size()
	return "Fallen Heroes:  " + ",  ".join(shown) + ("  and %d more" % more if more > 0 else "")

func stats_text() -> String:
	var t := int(stats["time"])
	return Settings.DIFFICULTY_NAMES[Settings.difficulty] + "    Time %d:%02d    Gold mined %d    Tidecallers slain %d    Converted %d    Raids repelled %d    Trials passed %d\nMost followers %d    Followers lost %d    Acolytes lost %d    %s    Relics %d/%d" % [
		t / 60, t % 60, stats["gold"], stats["slain"], stats["converted"], raids_repelled, trials_won,
		stats["most_followers"], stats["followers_lost"], stats["acolytes_lost"], ("Zeus never fell" if zeus_deaths == 0 else ("Zeus fell once" if zeus_deaths == 1 else "Zeus fell %d times" % zeus_deaths)),
		stats["relics"], Config.RELICS.size()]

const HELP_TEXT := """[b]TEMPLE KEEPER: HOW TO PLAY[/b]   (F1 closes this)

[b]Goal[/b]  Slay Poseidon and break his Throne in the east. Once his Throne is half broken, the Tidewyrm rises to guard it. You lose only if Zeus is dead AND your Throne is broken.

[b]Digging[/b]  Left-drag over rock to mark it (Shift = rectangle). Acolytes dig, claim the floor, carry gold to the Throne or a Treasury, and fortify walls (raiders need 90s to break one; Acolytes shore up walls under attack). Drop an Acolyte on a job and it sticks to that kind of job. Acolytes rank up with practice and work faster (belt bronze, silver, gold).
[b]Followers[/b]  Dig to the Pilgrim Gate and claim it (Tide Priests may defile it; reclaim it with an Acolyte). With free beds (Dormitory), each room draws its own kind: a Barracks brings Hoplites, a 9-tile Shrine Oracles, a 6-tile Archery Range Archers, a 9-tile Forge Cyclopes, a 12-tile Olive Grove Centaurs. They eat olives from the Grove, sleep, work, rest by the Throne to heal, and come running when one of yours nearby is struck.

[b]Kinds[/b]  Hoplites side by side lock shields (-15% damage each, up to 30%). Oracles mend the most wounded friend within 3 tiles (Zeus too), shield everyone near them from Siren song, preach to captives, and while they pray the Temple tab shows the next raid. Archers shoot Priests and Sirens first. Archers and Oracles step back from foes. Cyclopes forge Bronze Arms (+25% damage, +20% health), then rebuild walls in Cyclopean masonry. Centaurs' first blow hits twice as hard, and their trees drop olives faster. A veteran 2+ levels higher nearby makes training 50% faster.

[b]Moods and pay[/b]  A word over a follower's head (Angry, Starving, No bed, No Offerings, Begging, Wages!, Leaving!) shows what they want. Very unhappy followers brawl. On payday they stop work and walk to the Treasury for their wage, like Dungeon Keeper. Wages rise 20% a level, and the Temple tab shows the next bill. Now and then one prays for a feast, healing, courage or a pay rise: pay with Answer in the Temple tab and everyone cheers up, or ignore it and they sulk. Friends cheer each other up, and one who loses a friend fights with Divine Favor for 12s.

[b]Renown and Heroes[/b]  Rooms, Statues, Heroes and relics give Renown (Followers tab). Renown brings seasoned pilgrims (a level higher every 120 Renown, up to level 3), gifts of gold at the Gate every few minutes, and from 150 Renown raiders may defect to you. Followers who reach level 6 become named Heroes (+10% might, steadier mood) and make followers within 3 tiles 10% better. If a Hero falls, followers within 8 tiles fight with Divine Favor for 20s.
[b]Research[/b]  You start with the Treasury, Dormitory, Olive Grove, Shrine and Barracks. Followers working in a Shrine discover the rest in turn (Penitentiary, Archery Range, Bronze Door, Sentry Post, Forge, Bridge, Statue), and Cyclopes at the Forge put half their work into the traps (Spikes, Greek Fire, Gorgon's Gaze, Rolling Boulder). The Temple tab shows what is being researched. Options can unlock everything at once.

[b]Working[/b]  Any follower can work any room, at full pace in their own (Hoplites: Barracks, Oracles: Shrine, Archers: Range, Cyclopes: Forge, Centaurs: Grove) and half pace elsewhere. Barracks training gives the most XP, the Range a little less, other rooms less still.

[b]Rooms[/b]  (Rooms tab) Treasury, Dormitory, Olive Grove, Shrine, Barracks, Penitentiary, Bronze Door, Archery Range, Forge, Sentry Post (idle followers stand guard, Archers on it shoot further; drop one on it to post them there), Statue of Zeus (cheers up followers nearby, a little Faith), Bridge (paint over water next to your floor to cross the lake; Tidecallers can use it too). Neat rectangles with walls (or Bronze Doors) all round work up to 25% better; hover a room to see. Sell (X) gives half the cost back.

[b]Traps[/b]  (Traps tab) Spike Trap, Gorgon's Gaze, Greek Fire (burns a spot for 6s), Rolling Boulder (rolls down the longest open tunnel, crushing every Tidecaller in its way).
[b]Zeus[/b]  Click to select, right-click to move or attack, right-click Poseidon's Throne to smash it. G = guard this spot. Shift+right-click = Lightning Leap: he strikes down on any floor you can see, stunning foes there (50 Faith, every 45s). Units near him work and fight harder, and followers near him march with him. He levels up from his own kills; from level 3 every third blow arcs to two foes nearby, and from level 5 followers near him take 15% less damage.
[b]The Minotaur[/b]  A Minotaur sleeps in a buried lair somewhere in the rock (two of them from temple level 3; level 2 onward also has a second, smaller lake). It wakes and fights anything that comes close, but never leaves its lair for long. Slay it (Zeus and a few Hoplites) for its hoard of gold and Faith. It can't be captured.

[b]Spoils of war[/b]  Slain Tidecallers drop a little gold where they fall (the Tidewyrm a lot). Idle Acolytes gather it up and carry it to storage.

[b]Raids and your Grove[/b]  Tidecallers marching through an Olive Grove trample the olives lying there. Keep raids away from your food.

[b]Harpooners[/b]  They throw harpoons from range, and every third throw hooks its target and reels it 1.5 tiles closer, out of your shield line (Zeus is too mighty to be reeled).

[b]Hippocamp Riders[/b]  Riders swim straight across the underground lake, faster than on land. Only Archers (and Zeus's lightning) can reach them on the water.

[b]Fleeing Tidecallers[/b]  Raiders, Priests, Harpooners, Sirens and Riders run home when badly hurt, then heal and stand guard there. Chase them down (or knock them out for your Penitentiary) before they get away. Breakers, Diggers and the Tidewyrm never flee.

[b]Trials of Zeus[/b]  Every few minutes Zeus sets a timed trial (mine gold, slay Tidecallers, convert a captive, build rooms, repel a raid). It shows in gold under the status lines; pass it for Faith or Offerings. Failing costs nothing.

[b]Hand[/b]  Left-click a unit or olive to pick it up, right-click to drop it (dropping a follower among Tidecallers stuns them for a moment) (right-click also cancels a picked room or power). Drop an olive on a follower to feed and heal them. A follower standing right beside Zeus takes 30% of every blow meant for him (meat shield). Holding one of your followers, press X to sacrifice them for Faith (40 per level; the others pretend not to notice). With an empty hand, right-click one of your units to slap it (Divine Prod; middle-click or Ctrl+click work too): it works 40% harder for 12s but loses a little health and mood.
[b]Relics[/b]  Four glowing relics lie in forgotten chambers in the rock. Dig to one and let an Acolyte claim its tile to take it. Two bands of lost pilgrims shelter in other chambers: reach them with a tunnel and they join you. Broken columns mark the ruins of an ancient Shrine and Barracks: claim their floor and the rooms are yours for free.
[b]World[/b]  Orange orichalcum never runs out: mark it and Acolytes keep mining. Traps spring on Tidecallers who step on them. Poseidon's Tide Diggers slowly grow his floor; from the 4th raid Sirens sing followers into a short trance and fast Hippocamp Riders hunt your Acolytes. Omens (good and bad) come every few minutes.
[b]Powers (Faith)[/b]  (Powers tab) Lightning, Summon Acolyte, Divine Favor, Thunderclap, Call to Arms, Possess, Eagle's Sight (reveal rock anywhere). Keys for rooms, traps and powers can be set in Options if you want them. Favor, Sight, Possess, Thunderclap and Call to Arms unlock as you earn Faith (150 / 200 / 250 / 400 / 700 in total). Possess puts you behind a follower's eyes: WASD walk, mouse or Q/E turn, click to strike, Esc to leave; it is free. Right-click cancels a picked power. Half price near Zeus. Only Summon works while Zeus is dead.
[b]Prisoners[/b]  With a Penitentiary, beaten raiders are knocked out. Acolytes carry them to a cell, and after 90s they join you. Or set the Penitentiary to Enslave (button in the Rooms tab): every captive is broken in 45s into a Bound Acolyte, who digs and claims like any Acolyte but 15% slower, and wears iron shackles. Or pick a captive up and drop it on your Throne to ransom it to Poseidon for gold, or on a Shrine to offer it up to Zeus for Faith.
[b]Camera[/b]  WASD / arrows / right-drag pan, hold Q/E rotate, wheel zoom, click the minimap (right-click it to send Zeus there). Hold Alt to see every health bar. Press Z twice to make the camera follow Zeus. Ctrl+Z takes back the last dig marking. Ctrl+F6/F7/F8 remembers a view, F6/F7/F8 jumps back to it.
[b]Blessings[/b]  Spare Faith buys permanent upgrades in the Powers tab: Blessed Walls, Bountiful Groves, Sharper Bronze, Swift Pilgrims, Hearth of Olympus, Tireless Anvil, Aegis, Thunder Lord.
[b]Other[/b]  H camera to your Throne   Z select Zeus and look at him   J jump to the latest event   N next follower in need   O room efficiency labels   R last room tool again   P or Space pause   F11 fullscreen   F game speed x1/x2/x3   M sound   F5 save   F9 load the newest save   F12 screenshot   F10 photo mode (hides the interface)   Gamepad: left stick cursor, A/B click, right stick pan, LB/RB zoom, LT/RT turn, Start pause   Options > Controls changes keys   LAN play: Enter chats, Alt+click pings"""

func toggle_help() -> void:
	if _help:
		_help.queue_free()
		_help = null
		return
	_help = CanvasLayer.new()
	_help.layer = 9
	add_child(_help)
	var bg := PanelContainer.new()
	# Fill the screen height and scroll if the guide outgrows it (v0.4.76).
	var vs := get_viewport().get_visible_rect().size
	bg.position = Vector2(SidePanel.WIDTH + 40, 20)
	bg.custom_minimum_size = Vector2(minf(1100.0, vs.x - SidePanel.WIDTH - 80.0), vs.y - 40.0)
	bg.size = bg.custom_minimum_size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.06, 0.09, 0.93)
	style.border_color = Color(0.85, 0.7, 0.3)
	style.set_border_width_all(2)
	style.set_content_margin_all(18)
	bg.add_theme_stylebox_override("panel", style)
	_help.add_child(bg)
	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = false
	text.scroll_active = true
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("normal_font_size", 16)
	text.add_theme_font_size_override("bold_font_size", 17)
	# Easier to read (v0.4.262): a gap between topics and gold topic names.
	var body := HELP_TEXT.replace("\n[b]", "\n\n[b]").replace("[b]", "[b][color=#ffd36a]").replace("[/b]", "[/color][/b]")
	while body.contains("\n\n\n"):
		body = body.replace("\n\n\n", "\n\n")
	text.text = body + "\n\n" + stats_text() + "\n\n[i]Every unit, room, trap and power with its numbers: Codex, in the pause menu.[/i]"
	text.add_theme_constant_override("line_separation", 3)
	bg.add_child(text)

func _show_end_screen() -> void:
	end_possession()
	if _tooltip:
		_tooltip.text = ""   # no map hover text over the end screen (v0.4.338)
	Effects.clear_pops()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.anchor_right = 1.0
	shade.anchor_bottom = 1.0
	layer.add_child(shade)
	var box := VBoxContainer.new()
	box.anchor_left = 0.5
	box.anchor_top = 0.5
	box.anchor_right = 0.5
	box.anchor_bottom = 0.5
	box.position = Vector2(-220, -150)
	box.custom_minimum_size = Vector2(440, 180)
	box.add_theme_constant_override("separation", 16)
	layer.add_child(box)
	var title := Label.new()
	title.text = "VICTORY" if result == "won" else "DEFEAT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	UiArt.titled(title)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35) if result == "won" else Color(0.9, 0.3, 0.25))
	box.add_child(title)
	var sub := Label.new()
	sub.text = "Poseidon is slain and his Throne lies broken." if result == "won" else "Zeus has fallen and the Throne of Olympus is broken."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	var st := Label.new()
	st.text = stats_text()
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_theme_color_override("font_color", Color(0.85, 0.85, 0.8))
	box.add_child(st)
	var honours := honours_text()
	if honours != "":
		var hl := Label.new()
		hl.text = honours
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
		box.add_child(hl)
	var lost_n := int(stats.get("followers_lost", 0)) + int(stats.get("sacrificed", 0))
	if lost_n > 0:   # (v0.4.310) a eulogy, of sorts
		var eu := Label.new()
		eu.text = Gods.line("eulogy", [lost_n])
		eu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		eu.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
		box.add_child(eu)
	var rem := fallen_text()
	if rem != "":
		var rl := Label.new()
		rl.text = rem
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.custom_minimum_size = Vector2(700, 0)
		rl.add_theme_color_override("font_color", Color(0.7, 0.72, 0.8))
		box.add_child(rl)
	if history.size() >= 2:
		history.append([stats["time"], followers.size(), enemies.size(), offerings])
		var chart := HistoryChart.new()
		chart.samples = history
		chart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(chart)
	if result == "won" and custom_map.is_empty():   # records are for the standard temples only
		var rec := Settings.submit_time(level, stats["time"])
		var rl := Label.new()
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var t := int(stats["time"])
		if rec["new"] and rec["best"] >= 0.0:
			var b := int(rec["best"])
			rl.text = "New record for level %d on %s! %d:%02d (was %d:%02d)" % [level, Settings.DIFFICULTY_NAMES[Settings.difficulty], t / 60, t % 60, b / 60, b % 60]
		elif rec["new"]:
			rl.text = "First win on level %d (%s): %d:%02d" % [level, Settings.DIFFICULTY_NAMES[Settings.difficulty], t / 60, t % 60]
		else:
			var b2 := int(rec["best"])
			rl.text = "Best on level %d (%s): %d:%02d" % [level, Settings.DIFFICULTY_NAMES[Settings.difficulty], b2 / 60, b2 % 60]
		rl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		box.add_child(rl)
		var won := laurels()
		var ll := Label.new()
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var names: Array[String] = []
		for pair in [["Victory", true], ["Swift (under %d min)" % (Config.LAUREL_SWIFT / 60), won["swift"]], ["Unbowed (Zeus never fell, Throne above half)", won["unbowed"]]]:
			names.append(("* " if pair[1] else "- ") + pair[0])
		var best := Settings.submit_laurels(level, won["count"])
		ll.text = "Honours %d/3%s\n%s" % [won["count"], ("" if best <= won["count"] else "   (best %d/3)" % best), "    ".join(names)]
		ll.add_theme_color_override("font_color", Color(0.75, 0.95, 0.6))
		box.add_child(ll)
	if result == "won" and custom_map.is_empty():
		var next := Button.new()
		next.text = "Next temple (level %d): tougher Tidecallers" % (level + 1)
		next.pressed.connect(next_temple)
		box.add_child(next)
	var again := Button.new()
	again.text = ("Play level %d again" % level) if level > 1 or result != "won" else "Play again"
	if result != "won":
		again.text = "Try again" if level == 1 else "Try level %d again" % level
	again.pressed.connect(func(): get_tree().reload_current_scene())
	box.add_child(again)
	var menu := Button.new()
	menu.text = "Title screen"
	menu.pressed.connect(to_title)
	box.add_child(menu)


func _build_rival() -> void:
	## Poseidon's coral-and-bronze throne, the sea god himself, and his temple guards.
	var throne := Node3D.new()
	_rival_throne_node = throne
	throne.name = "RivalThrone"
	throne.position = GameMap.cell_to_world(map.rival_center())
	add_child(throne)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.25, 0.5, 0.55)
	var coral := StandardMaterial3D.new()
	coral.albedo_color = Color(0.9, 0.45, 0.35)
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.8, 0.65, 0.3)
	bronze.metallic = 0.7
	for tm in [stone, coral, bronze]:
		TileArt.grit(tm)
	# The seat stands at the back (east) of the 3x3, on a small dais, so Hya's throne floor shows (v0.4.166).
	var back := Vector3(1.0, 0, 0) if TileArt.has("poseidon_throne") else Vector3.ZERO
	if back == Vector3.ZERO:
		_box(throne, Vector3(2.2, 0.2, 2.2), Vector3(0, 0.1, 0), stone)
	else:
		_box(throne, Vector3(0.9, 0.14, 1.4), back + Vector3(0.0, 0.07, 0), stone)
	_box(throne, Vector3(0.8 if back != Vector3.ZERO else 1.0, 0.5, 0.9), back + Vector3(0, 0.45, 0), coral)
	_box(throne, Vector3(0.18, 1.4, 1.0), back + Vector3(0.35, 0.9, 0), coral)
	for dz in [-0.35, 0.0, 0.35]:
		_box(throne, Vector3(0.06, 0.5, 0.06), back + Vector3(0.35, 1.85, dz), bronze)
	var light := OmniLight3D.new()
	light.light_color = Color(0.3, 0.8, 0.8)
	light.light_energy = 1.6
	light.omni_range = 7.0
	light.position = Vector3(0, 2.5, 0)
	throne.add_child(light)
	_swap_model(throne, "poseidon_throne")
	poseidon = Enemy.new()
	poseidon.kind = Enemy.Kind.POSEIDON
	poseidon.map = map
	poseidon.game = self
	poseidon.guard = true
	poseidon.home = map.rival_center() + Vector2i(-2, 0)
	poseidon.position = GameMap.cell_to_world(poseidon.home)
	add_child(poseidon)
	poseidon.died.connect(_on_unit_died)
	_scale_enemy(poseidon)
	for i in Config.RIVAL_DIGGERS:
		spawn_enemy(Enemy.Kind.DIGGER, map.rival_center() + Vector2i(-2 + i * 4, 2), true)
	for i in mini(Config.RIVAL_GUARDS + Config.LEVEL_EXTRA_GUARDS * (level - 1), Config.RIVAL_GUARDS_MAX):
		_add_guard()

const GUARD_POSTS := [Vector2i(-3, -2), Vector2i(-3, 2), Vector2i(2, -3), Vector2i(2, 3),
	Vector2i(-2, -3), Vector2i(-2, 3), Vector2i(3, -2), Vector2i(3, 2)]

func rival_guards() -> int:
	var n := 0
	for e in enemies:
		if is_instance_valid(e) and e.guard and not e.dead and e.kind != Enemy.Kind.DIGGER and e.kind != Enemy.Kind.MINOTAUR:
			n += 1
	return n

func rival_diggers() -> int:
	var n := 0
	for e in enemies:
		if is_instance_valid(e) and not e.dead and e.kind == Enemy.Kind.DIGGER:
			n += 1
	return n

func _add_guard() -> Enemy:
	var n := rival_guards()
	var post: Vector2i = map.rival_center() + GUARD_POSTS[n % GUARD_POSTS.size()]
	# Every fourth guard is a priest who heals the others.
	var kind := Enemy.Kind.PRIEST if n % 4 == 3 else Enemy.Kind.RAIDER
	return spawn_enemy(kind, post, true)
