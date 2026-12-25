extends Node
## Screens: title, hero select, the match, and what shows over it.
const VERSION := "0.97.0"
const BOTS := ["Io", "Damon", "Thais", "Lykos", "Nyssa", "Orion", "Xoc", "Itzel", "Phaedra", "Kleon", "Chloe", "Balam"]
var ui: CanvasLayer
var page: Control
var m: Match
var player: Player
var hud: Hud
var over := false
var skip := false                # a key was pressed while the winners stand there
var pick := "hyacinthus"
var stage: Node3D                # the hero on show
var vista: Vista                 # the scene behind the menus
var turn := 0.0
var in_menu := true
var swapping := false
var net: Net
var reel: Reel
var kill_cam: KillCam
var picking := Callable()        # set while choosing a hero for a lobby
var force_map := ""              # play one named arena (tests, map making)

func _ready() -> void:
	Settings.load_all()
	Art.ready(); Look.ready(); Sfx.ready(self)
	Look.portraits(self)
	ui = CanvasLayer.new(); add_child(ui)
	pick = Settings.hero
	Music.one = Music.new(); add_child(Music.one)
	net = Net.new(); net.name = "Net"; net.main = self; add_child(net)
	net.left.connect(func(why): leave(); friends(why))
	if OS.has_environment("AGON_NET"): add_child(load("res://tests/net.gd").new()); return
	if OS.has_environment("AGON_HANDS"): add_child(load("res://tests/hands.gd").new()); title(); return
	if OS.has_environment("AGON_MOUSE"): add_child(load("res://tests/mouse.gd").new()); return
	if OS.has_environment("AGON_FLOWS"): add_child(load("res://tests/flows.gd").new()); return
	if OS.has_environment("AGON_SHOT"): add_child(load("res://tests/shots.gd").new()); return
	title()

func clear() -> void:
	if page: page.queue_free()
	page = Control.new(); page.mouse_filter = Control.MOUSE_FILTER_IGNORE   # or it swallows the mouse and the view cannot turn
	page.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(page)

func place(c: Control, preset: int, off := Vector2.ZERO) -> Control:
	page.add_child(c)
	c.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	c.position += off
	return c

func backdrop(dark := 1.0) -> void:
	if Art.tex("ui", "title_bg"):
		var pic := TextureRect.new(); pic.texture = Art.tex("ui", "title_bg"); pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; pic.modulate = Color(dark, dark, dark); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.set_anchors_preset(Control.PRESET_FULL_RECT); page.add_child(pic); return
	if not is_instance_valid(vista): vista = Vista.new(); ui.add_child(vista); ui.move_child(vista, 0)
	if dark < 1.0:
		var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.color = Color(0.05, 0.05, 0.12, 1.0 - dark); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; page.add_child(r)

func shade(from: Vector2, to: Vector2, dark := 0.62) -> void:   # darker towards one edge, so words can be read over the scene
	var g := Gradient.new(); g.set_color(0, Color(0.06, 0.05, 0.14, dark)); g.set_color(1, Color(0.06, 0.05, 0.14, 0.0)); var x := GradientTexture2D.new(); x.gradient = g; x.fill_from = from; x.fill_to = to; x.width = 128; x.height = 128
	var r := TextureRect.new(); r.texture = x; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; page.add_child(r)

func _drop_vista() -> void:
	if is_instance_valid(vista): vista.queue_free()
	vista = null

func friends(why := "") -> void:
	picking = Callable()
	var l := Lobby.open(self)
	if why: l.old = why; l.draw_all()
func lobby_pick(h: String) -> void:   # kept here: the lobby screen is gone by the time a hero is chosen
	var me: Dictionary = net.people.get(multiplayer.get_unique_id(), {})
	if me: net.ask(me.team, h)
func to_lobby() -> void:
	leave(); picking = Callable(); Lobby.open(self)

func title() -> void:
	picking = Callable()
	in_menu = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	clear(); backdrop()
	if vista: vista.line_up()
	shade(Vector2(0, 0.5), Vector2(0.55, 0.5), 0.8)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); v.alignment = BoxContainer.ALIGNMENT_CENTER
	if Art.tex("ui", "logo"):
		var pic := TextureRect.new(); pic.texture = Art.tex("ui", "logo"); pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; pic.custom_minimum_size = Vector2(700, 190); v.add_child(pic)
	else:
		var t := Look.label("Agon", 150, Color(1.0, 0.9, 0.62), Look.title_font); t.add_theme_constant_override("outline_size", 14); t.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.2, 0.55)); v.add_child(t)
	v.add_child(Look.label("Gods, heroes and monsters. Five against five.", 23, Look.CREAM, Look.bold))
	var gap := Control.new(); gap.custom_minimum_size.y = 22; v.add_child(gap)
	for k in ["koth", "flash", "siege", "range"]:
		var b := Look.button(Match.RULES[k].name, func(): Settings.mode = k; select(), 27 if k != "range" else 22, 440); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.tooltip_text = Match.RULES[k].text; b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(b)
		var l := Look.label("  " + Match.RULES[k].text, 16, Color(0.96, 0.93, 0.88)); v.add_child(l)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	for x in [["Play with friends", friends], ["Options", func(): options(title)], ["Quit", func(): get_tree().quit()]]: h.add_child(Look.button(x[0], x[1], 20))
	place(v, Control.PRESET_CENTER_LEFT, Vector2(84, 0))
	if Art.root and (Art.yours or Art.wrong):
		place(Look.button("Your art: %d in use%s" % [Art.yours.size(), ", %d not usable" % Art.wrong.size() if Art.wrong else ""], your_art, 16), Control.PRESET_BOTTOM_RIGHT, Vector2(-20, -14))
	place(Look.label("v" + VERSION + "  prototype", 15, Look.DIM), Control.PRESET_BOTTOM_LEFT, Vector2(20, -14))

func your_art() -> void:   # what was found in the art folder beside the game
	clear(); backdrop(0.5)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12)
	v.add_child(Look.label("Your art", 44, Look.GOLD, Look.title_font)); v.add_child(Look.label(Art.root, 15, Look.DIM))
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(860, 470); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var l := VBoxContainer.new(); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(l)
	for x in Art.wrong: l.add_child(Look.label("Not usable   " + x, 18, Color(1, 0.6, 0.5)))
	for x in Art.yours: l.add_child(Look.label("In use   " + x, 18, Color(0.65, 0.95, 0.7)))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h)
	h.add_child(Look.button("Load again", func(): reload_art(); your_art(), 20)); h.add_child(Look.button("Open the folder", func(): OS.shell_open(Art.root), 20)); h.add_child(Look.button("Back", title, 20))
	var p := Look.panel(26); p.add_child(v); place(p, Control.PRESET_CENTER)

func reload_art() -> void:
	Art.ready(); Arena.tex_cache.clear(); Icons.cache.clear(); Look.faces.clear(); Look.portraits(self); Sfx.lib.clear(); Sfx.ready(self)
	Music.one.playing = ""; Music.play("title")

# ---------------------------------------------------------------- hero select
func select(change := false) -> void:
	swapping = change
	in_menu = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player: player.locked = false
	if not pick in Heroes.pool() and not change: pick = "hyacinthus"
	clear(); backdrop(); shade(Vector2(0.5, 1), Vector2(0.5, 0.68), 0.92); shade(Vector2(0.5, 0), Vector2(0.5, 0.2), 0.7)
	place(Look.label("Pick your fighter", 44, Look.GOLD, Look.title_font), Control.PRESET_TOP_LEFT, Vector2(50, 34))
	if vista: vista.empty()
	var words := VBoxContainer.new(); words.name = "Words"; words.custom_minimum_size.x = 690; words.add_theme_constant_override("separation", 5)
	var card := Look.panel(22); card.add_child(words); place(card, Control.PRESET_TOP_LEFT, Vector2(545, 40))
	# the roster, by role
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 34); row.name = "Row"
	for role in Heroes.ROLES:
		var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 6); row.add_child(col)
		col.add_child(Look.label("%s   %d" % [role, Heroes.NEED[role]], 18, Look.ROLE_COL[role], Look.bold))
		var h := GridContainer.new(); h.columns = {"Tank": 4, "Damage": 8, "Support": 5}[role]; h.add_theme_constant_override("h_separation", 6); h.add_theme_constant_override("v_separation", 6); col.add_child(h)
		for id in Heroes.pool():
			if Heroes.DATA[id].role != role: continue
			var b := Look.button("", func(): pick = id; show_hero(), 14); b.custom_minimum_size = Vector2(70, 70); b.name = id; b.set_meta("tight", true); Look.style(b)
			b.icon = Look.faces.get(id); b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.tooltip_text = Heroes.DATA[id].name
			if change and m:
				b.disabled = Heroes.DATA[id].role != m.me.d.role and m.mode != "range"
				for o in m.fighters:
					if m.mode != "range" and o != m.me and o.team == m.me.team and o.hero == id: b.disabled = true
			elif picking.is_valid(): b.disabled = not net.fits(multiplayer.get_unique_id(), net.people[multiplayer.get_unique_id()].team, id)
			h.add_child(b)
	place(row, Control.PRESET_CENTER_BOTTOM, Vector2(0, -34))
	var side := VBoxContainer.new(); side.add_theme_constant_override("separation", 10)
	side.add_child(Look.lead(Look.button("Change to this hero" if change else ("Take this hero" if picking.is_valid() else "Fight"), _go, 30 if not change else 24, 250)))
	if not change and not picking.is_valid():
		var d := Look.button("", func(): pass, 18, 250)
		var name_it := func(): d.text = "Bots: " + ["Easy", "Normal", "Hard"][Settings.difficulty]
		d.pressed.connect(func(): Settings.difficulty = (Settings.difficulty + 1) % 3; name_it.call()); name_it.call(); side.add_child(d)
		if Settings.mode != "range":
			var ids: Array = [""] + Maps.of(Settings.mode)
			if not Settings.map in ids: Settings.map = ""
			var mb := Look.button("", func(): pass, 18, 250)
			var name_map := func(): mb.text = "Map: " + ("Any" if Settings.map == "" else String(Maps.ALL[Settings.map].name).trim_prefix("The "))
			mb.pressed.connect(func(): Settings.map = ids[(ids.find(Settings.map) + 1) % ids.size()]; name_map.call()); name_map.call(); side.add_child(mb)
	side.add_child(Look.button("Back", func(): (resume() if change else (to_lobby() if picking.is_valid() else title())), 18, 250))
	place(side, Control.PRESET_TOP_RIGHT, Vector2(-40, 40))
	if change and m.mode != "range" and Heroes.DATA[pick].role != m.me.d.role: pick = m.me.hero
	show_hero()

func _show_off(ap: AnimationPlayer) -> void:   # each fighter does the thing they do, every few seconds
	var idle := ""; var habit := ""
	for a in ap.get_animation_list():
		if "idle" in a: idle = a
		if "habit" in a: habit = a
	if habit == "": return
	ap.animation_finished.connect(func(_n): ap.play(idle, 0.45))
	var tm := Timer.new(); tm.wait_time = 6.5; ap.add_child(tm); tm.timeout.connect(func(): ap.play(habit, 0.45)); tm.start()
	var still: WeakRef = weakref(ap); get_tree().create_timer(1.6).timeout.connect(func(): if still.get_ref(): still.get_ref().play(habit, 0.45))

func show_hero() -> void:
	var d: Dictionary = Heroes.DATA[pick]
	for b in page.find_child("Row", true, false).find_children("*", "Button", true, false): Look.style(b, b.name == pick)
	if stage: stage.queue_free()
	stage = vista.fighter(pick, Vector3(-2.75, 0, 1.6)) if is_instance_valid(vista) else null
	turn = PI + 0.35
	if stage: _show_off(stage.find_child("AnimationPlayer", true, false))
	var w := page.find_child("Words", true, false)
	for c in w.get_children(): c.queue_free()
	w.add_child(Look.label(d.name, 50, d.color.lightened(0.25), Look.title_font))
	w.add_child(Look.label("%s.  %s %s, %s.  %d health" % [d.title, d.pantheon, String(d.kind).to_lower(), d.role.to_lower(), d.hp], 18, Look.CREAM))
	for s in ["fire", "alt", "shift", "e", "q", "passive"]:
		if not d.has(s): continue
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); w.add_child(h)
		var k := Look.label("Passive" if s == "passive" else Settings.key_name(s), 16, Look.GOLD, Look.bold); k.custom_minimum_size.x = 66; k.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(k)
		var pic := TextureRect.new(); pic.texture = Art.tex("icons", "%s_%s" % [pick, s]); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; pic.custom_minimum_size = Vector2(38, 38); pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; pic.modulate = d.color.lightened(0.45); h.add_child(pic)   # the same sign as in the fight
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -2); h.add_child(v)
		var cd := "" if not d[s].has("cd") or d[s].cd <= 0 else "   %d s" % d[s].cd
		v.add_child(Look.label(d[s].name + cd, 18, d.color.lightened(0.4), Look.bold))
		var t := Look.label(d[s].text, 16, Look.CREAM); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 556; v.add_child(t)
	var gift := Look.label(Heroes.ROLE_GIFT[d.role], 16, Look.ROLE_COL[d.role].lightened(0.3)); gift.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gift.custom_minimum_size.x = 690; w.add_child(gift)

func _process(dt: float) -> void:
	if m == null: Music.play("title")
	elif m.state == Match.OVER: Music.play("title" if reel == null else m.arena.info.get("music", m.arena.info.get("theme", "olympus")))
	else: Music.play("overtime" if m.overtime else m.arena.info.get("music", m.arena.info.get("theme", "olympus")))
	if is_instance_valid(stage): turn += dt * 0.35; stage.rotation.y = turn
	_pace(dt)

var slow := 0.0        # seconds in a row below forty pictures a second
var told_slow := false
func _pace(dt: float) -> void:   # say once where to make it lighter, and change nothing unasked
	if told_slow or m == null or hud == null or in_menu or over or m.state != Match.PLAY or not DisplayServer.window_is_focused(): slow = 0.0; return
	slow = slow + dt if Engine.get_frames_per_second() < 40.0 else 0.0
	if slow < 8.0 or not (Settings.soft or Settings.sharp > 0.75): return
	told_slow = true; hud.tell("Running slowly? In Options, turn off Shadows and glow or lower Picture sharpness")

func _go() -> void:
	if picking.is_valid() and not swapping:
		var fn := picking
		Settings.hero = pick; Settings.save(); to_lobby(); fn.call(pick); return
	if swapping:
		if m.remote and m.me.hero != pick: net.swap(pick)
		elif m.me.hero != pick and not m.swap(m.me, pick): m.notice.emit("You can only change hero at home or while fallen", -1)
		resume(); return
	Settings.hero = pick; Settings.save()
	begin(pick)

# ---------------------------------------------------------------- match
static func make_roster(hero: String) -> Array:
	var out := []; var names := BOTS.duplicate(); names.shuffle()
	var want: Dictionary = Heroes.DATA[hero]
	out.append([hero, 0, Settings.name])
	if Settings.mode == "range": return out + [["zeus", 1, "Dummy"], ["loki", 1, "Dummy"], ["hyacinthus", 1, "Dummy"], ["hades", 1, "Dummy"], ["atalanta", 1, "Dummy"], ["achilles", 0, "Dummy"], ["persephone", 0, "Dummy"]]
	for t in 2:
		var taken := [hero] if t == 0 else []
		for role in Heroes.ROLES:
			for id in Heroes.draw(role, Heroes.NEED[role] - (1 if t == 0 and want.role == role else 0), taken): taken.append(id); out.append([id, t, names.pop_back()])
	return out

func begin(hero: String, spectate := false) -> void:
	if Net.role != Net.OFF: net.stop()
	leave()
	clear(); _drop_vista(); in_menu = false; over = false
	m = Match.new(); add_child(m)
	m.start(make_roster(hero), -1 if spectate else 0, Settings.difficulty, Settings.mode, force_map if force_map != "" else (Settings.map if Settings.mode != "range" else ""))
	net.attach(m)
	if spectate: return
	_take_part()

func begin_net(roster: Array, mine: int, mode: String, map: String, diff: int, seats: Dictionary) -> void:
	leave(false)
	clear(); _drop_vista(); in_menu = false; over = false
	m = Match.new(); add_child(m); m.remote = Net.role == Net.GUEST
	for p in seats: if seats[p] != mine: m.guests[seats[p]] = true
	m.start(roster, mine, diff, mode, map)
	net.attach(m)
	_take_part()

func _take_part() -> void:
	player = Player.new(); m.add_child(player); player.setup(m)
	hud = Hud.new(); page.add_child(hud); hud.setup(m, player)
	if DisplayServer.get_name() != "headless": kill_cam = KillCam.new(); add_child(kill_cam); kill_cam.setup(self); player.kill_cam = kill_cam
	m.ended.connect(_ended)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func leave(quit_net := false) -> void:
	Engine.time_scale = 1.0
	if quit_net and Net.role != Net.OFF: net.stop()
	if is_instance_valid(reel): reel.queue_free()
	if is_instance_valid(kill_cam): kill_cam.queue_free()
	kill_cam = null
	reel = null; net.m = null
	if hud and is_instance_valid(hud): hud.queue_free()
	Fx.numbers = Callable()
	if m:
		if m.is_inside_tree(): m.queue_free()
		else: m.free()
	m = null; player = null; hud = null
	get_tree().paused = false

func resume() -> void:
	in_menu = false; clear(); _drop_vista()   # or the menus' terrace stays in front of the fight
	hud = Hud.new(); page.add_child(hud); hud.setup(m, player); player.locked = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func pause() -> void:
	in_menu = true; player.locked = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10)
	var t := Look.label("Paused", 44, Look.GOLD, Look.title_font); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	for x in [["Back to the fight", resume], ["Change hero", func(): select(true)], ["Options", func(): options(func(): clear(); pause())], ["Leave match", func(): (net.finish() if Net.role == Net.HOST else null); leave(true); title()]]: v.add_child(Look.button(x[0], x[1], 24, 340))
	var p := Look.panel(28); p.add_child(v)
	place(p, Control.PRESET_CENTER)
	v.process_mode = Node.PROCESS_MODE_ALWAYS

func _ended(win: int) -> void:
	over = true; player.locked = false
	var good := win == m.me.team
	Sfx.ui("win" if good else "lose", 0.0)
	await get_tree().create_timer(2.0).timeout
	if m == null: return
	clear(); _drop_vista(); hud = null   # whatever stood open when the match ended: the pause, the options, the hero choice
	in_menu = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var h_ := net.highlight()
	if h_:
		await _show_again(h_, m.fighters.map(func(f): return [f.hero, f.team, f.label]))
		if m == null: return
	await _podium(win, good)
	if m == null: return
	var b: Control = load("res://scripts/end_board.gd").new(); b.set("mm", m); page.add_child(b)
	var t := Look.label("Victory" if good else "Defeat", 76, Look.GOLD if good else Color(0.9, 0.5, 0.45), Look.title_font); place(t, Control.PRESET_CENTER_TOP, Vector2(0, 36))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16)
	if Net.role == Net.HOST: h.add_child(Look.button("Back to the lobby", func(): net.finish(); to_lobby(), 26, 300))
	elif Net.role == Net.GUEST: h.add_child(Look.label("Waiting for the host", 24, Look.CREAM)); h.add_child(Look.button("Leave", func(): leave(true); title(), 22, 160))
	else: h.add_child(Look.lead(Look.button("Fight again", func(): begin(m.me.hero), 26, 240))); h.add_child(Look.button("Change hero", func(): leave(); select(), 26, 240)); h.add_child(Look.button("Title", func(): leave(); title(), 26, 160))
	place(h, Control.PRESET_CENTER_BOTTOM, Vector2(0, -50))

func _podium(win: int, good: bool) -> void:   # the five who won, and the name of whoever did most. A few seconds, or any key
	var five: Array = m.fighters.filter(func(f): return f.team == win); var worth := func(f): return f.stats.kills + f.stats.assists * 0.5 + (f.stats.dmg + f.stats.heal * 1.2) / 450.0 + f.stats.blocked / 900.0 + f.stats.point / 30.0
	var best := 0
	for i in five.size(): if worth.call(five[i]) > worth.call(five[best]): best = i
	var mine := m; var who: Fighter = five[best]; var s: Dictionary = who.stats
	for c in page.get_children(): if c != hud: c.queue_free()
	m.visible = false; backdrop(); vista.winners(five.map(func(f): return f.hero), best); shade(Vector2(0.5, 1), Vector2(0.5, 0.6), 0.9); shade(Vector2(0.5, 0), Vector2(0.5, 0.25), 0.6)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2)
	var did: Array = [["%d kills" % s.kills, s.kills], ["%d healed" % s.heal, s.heal / 300.0], ["%d damage" % s.dmg, s.dmg / 400.0], ["%d blocked" % s.blocked, s.blocked / 500.0]]; did.sort_custom(func(p, q): return p[1] > q[1])
	for l in [Look.label("Best of the match", 19, Look.CREAM, Look.bold), Look.label(who.d.name, 54, who.d.color.lightened(0.35), Look.title_font), Look.label("%s.  %s, %s" % [who.label, did[0][0], did[1][0]], 21, Look.CREAM)]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	place(v, Control.PRESET_CENTER_BOTTOM, Vector2(0, -46))
	var t := Look.label("Victory" if good else "Defeat", 84, Look.GOLD.lightened(0.2) if good else Color(1.0, 0.6, 0.52), Look.title_font); place(t, Control.PRESET_CENTER_TOP, Vector2(0, 24))
	var left := 5.5; skip = false
	while left > 0.0 and not skip and m == mine: await get_tree().process_frame; left -= minf(get_process_delta_time(), 0.1)   # time that was seen: a stall while the scene loads doesn't eat it
	if m != mine: return
	v.queue_free(); t.queue_free()

func _star(who: Fighter, did: String) -> void:   # whose moment it was, before it is shown. A few seconds, or any key
	var mine := m; m.visible = false; backdrop(); vista.star(who.hero); shade(Vector2(0, 0.5), Vector2(0.62, 0.5), 0.85); Sfx.ui("horn", -4.0)
	var c: Color = who.d.color; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0)
	v.add_child(Look.label("Highlight of the match", 30, Look.GOLD.lightened(0.2), Look.bold)); v.add_child(Look.label(who.d.name, 92, c.lightened(0.4), Look.title_font))
	var bar := ColorRect.new(); bar.color = c.lightened(0.15); bar.custom_minimum_size = Vector2(0, 5); v.add_child(bar)
	v.add_child(Look.label("Played by %s" % who.label, 26, Look.CREAM, Look.bold)); v.add_child(Look.label(did, 24, Look.CREAM))
	place(v, Control.PRESET_CENTER_LEFT, Vector2(90, 0)); v.modulate.a = 0.0
	var tw := v.create_tween().set_parallel(); tw.tween_property(v, "modulate:a", 1.0, 0.25); tw.tween_property(v, "position:x", v.position.x, 0.5).from(v.position.x - 90.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var left := 3.8; skip = false
	while left > 0.0 and not skip and m == mine: await get_tree().process_frame; left -= minf(get_process_delta_time(), 0.1)
	if is_instance_valid(v): v.queue_free()

func _show_again(h: Dictionary, roster: Array) -> void:   # the highlight, then back to the board
	var who: Fighter = m.fighters[h.who]; var mine := m
	var did: Array = []   # what it was that made the moment
	if h.n > 0: did.append("%d felled" % h.n)
	if h.raised > 0: did.append("%d brought back" % h.raised)
	if h.mended >= 150: did.append("%d health mended" % h.mended)
	await _star(who, " and ".join(did) if did.size() < 3 else ", ".join(did))
	if m != mine: return
	clear(); _drop_vista()
	if is_instance_valid(kill_cam): kill_cam.queue_free()
	kill_cam = null; net.m = null; remove_child(m)      # the old fight must not share the ground with the recording
	page.visible = true
	reel = Reel.new(); add_child(reel); reel.play(h, roster, m.me.team)
	var v: Container = VBoxContainer.new(); v.add_theme_constant_override("separation", 0)
	v.add_child(Look.label("Highlight of the match", 40, Look.GOLD, Look.title_font))
	v.add_child(Look.label("%s as %s: %s" % [who.label, who.d.name, ", ".join(did)], 24, Look.CREAM, Look.bold))
	v.add_child(Look.label("%s to skip" % Settings.key_name("jump"), 16, Look.CREAM))
	var pan := Look.panel(16); pan.add_child(v); v = pan
	place(v, Control.PRESET_BOTTOM_LEFT, Vector2(60, -50))
	var r := reel
	await r.over
	if is_instance_valid(v): v.queue_free()
	if m != mine: return
	var bg := ColorRect.new(); bg.color = Color(0.07, 0.07, 0.12); bg.set_anchors_preset(Control.PRESET_FULL_RECT); page.add_child(bg)
	r.queue_free()

func _unhandled_input(e: InputEvent) -> void:
	if is_instance_valid(kill_cam) and kill_cam.showing and not in_menu and e.is_action_pressed("jump"): kill_cam.stop(); return
	if is_instance_valid(reel) and not reel.ended and (e.is_action_pressed("jump") or e.is_action_pressed("ui_cancel")): reel.stop_now(); return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F11: Settings.fullscreen = not Settings.fullscreen; Settings.apply(); Settings.save()
		if e.keycode == KEY_ESCAPE and m and not over:
			if in_menu: resume()
			elif hud and hud.show_help: hud.show_help = false
			else: pause()
	if m and m.mode == "range" and not in_menu:
		if e.is_action_pressed("drill"): DrillMenu.open(self); get_viewport().set_input_as_handled(); return
		if e.is_action_pressed("fill"): m.me.faith = 100.0
	elif m and m.mode == "range" and e.is_action_pressed("drill") and page.get_children().any(func(c): return c is DrillMenu): resume(); return
	if m and not over and not in_menu and e.is_action_pressed("help") and hud: hud.show_help = not hud.show_help
	if m and not over and not in_menu and e.is_action_pressed("swap"):
		if not m.me.alive or m.mode == "range" or m.arena.in_spawn(m.me.global_position, m.me.team): select(true)
		else: m.notice.emit("You can change hero at home or while fallen", -1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and m and not in_menu and not over and player and not OS.has_environment("AGON_SHOT"): pause()

# ---------------------------------------------------------------- options
func options(back: Callable) -> void:
	clear()
	if m == null: backdrop(0.5)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9)
	v.add_child(Look.label("Options", 44, Look.GOLD, Look.title_font))
	var slide := func(text: String, k: String, lo: float, hi: float, step: float, show: Callable):
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14)
		var l := Look.label(text, 19); l.custom_minimum_size.x = 230; h.add_child(l)
		var s := HSlider.new(); s.min_value = lo; s.max_value = hi; s.step = step; s.custom_minimum_size = Vector2(300, 28); s.value = Settings.new().get(k); h.add_child(s)
		var n := Look.label(show.call(s.value), 19, Look.GOLD); n.custom_minimum_size.x = 70; h.add_child(n)
		s.value_changed.connect(func(x): Settings.new().set(k, x); n.text = show.call(x); Sfx.vol = Settings.volume; Music.level(); get_tree().root.scaling_3d_scale = clampf(Settings.sharp, 0.5, 1.0))
		v.add_child(h)
	slide.call("Mouse speed", "sens", 0.1, 4.0, 0.05, func(x): return "%.2f" % x)
	slide.call("Controller aim speed", "stick", 0.3, 2.5, 0.05, func(x): return "%.2f" % x)
	slide.call("Field of view", "fov", 75, 115, 1, func(x): return "%d" % x)
	slide.call("Music", "music", 0, 1, 0.05, func(x): return "%d%%" % roundi(x * 100))
	slide.call("Volume", "volume", 0, 1, 0.05, func(x): return "%d%%" % roundi(x * 100))
	slide.call("Picture sharpness", "sharp", 0.5, 1, 0.05, func(x): return "%d%%" % roundi(x * 100))
	var two := GridContainer.new(); two.columns = 2; two.add_theme_constant_override("h_separation", 26); two.add_theme_constant_override("v_separation", 7); v.add_child(two)
	for o in [["Flip up and down", "invert"], ["Toggle crouch", "stay_low", "Press once to go down, again to stand"], ["Screen shake", "shake"], ["Damage numbers", "numbers"], ["Quiet floors and walls", "calm"], ["Show how you fell", "replays"], ["Hints", "hints", "For new players. Turning it on again teaches it all again"], ["Fullscreen (F11)", "fullscreen"], ["Shadows and glow", "soft", "Off runs faster. Shadows change with the next map"], ["Vertical sync", "vsync", "Off feels quicker, but the picture can tear"], ["Show frame rate", "rate"]]:
		var c := CheckButton.new(); c.text = o[0]; c.button_pressed = Settings.new().get(o[1]); c.add_theme_font_override("font", Look.font); c.add_theme_font_size_override("font_size", 18); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if o.size() > 2: c.tooltip_text = o[2]
		for w in [["checked", true], ["unchecked", false]]: c.add_theme_icon_override(w[0], Look.switch_(w[1]))
		c.toggled.connect(func(on):
			Settings.new().set(o[1], on); Settings.apply()
			if o[1] == "hints" and on: Settings.learned = [])   # teach it all again
		two.add_child(c)
	var fc := HBoxContainer.new(); fc.add_theme_constant_override("separation", 14); var fl := Look.label("Foes are marked in", 19); fl.custom_minimum_size.x = 230; fc.add_child(fl); v.add_child(fc)
	for i in Look.FOES.size():
		var b := Look.button(Look.FOES[i][0], func(): pass, 17, 96); b.add_theme_color_override("font_color", Look.FOES[i][1]); b.toggle_mode = true; b.button_pressed = i == Settings.foe_col; fc.add_child(b)
		b.pressed.connect(func():
			Settings.foe_col = i
			for o in fc.get_children(): if o is Button: o.button_pressed = o == b
			if m: for x in m.fighters: m.paint(x))
	var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 6)
	var both := HBoxContainer.new(); both.add_theme_constant_override("separation", 50); both.add_child(v)
	var keys := VBoxContainer.new(); keys.add_theme_constant_override("separation", 12); keys.add_child(Look.label("Keys", 24, Look.GOLD, Look.bold)); keys.add_child(g); both.add_child(keys)
	for a in Settings.ACTIONS:
		g.add_child(Look.label(a[1], 17))
		var b := Look.button(Settings.key_name(a[0]), func(): pass, 16, 130)
		b.pressed.connect(func(): b.text = "Press a key"; _rebind(a[0], b)); g.add_child(b)
	_marks(keys)
	v.add_child(Look.button("Done", func(): Settings.save(); back.call(), 24, 200))
	var p := Look.panel(26); p.add_child(both); place(p, Control.PRESET_CENTER)

func _marks(on: Control) -> void:   # the mark in the middle of the view, shown as it will be
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 22); on.add_child(row)
	var see := Control.new(); see.custom_minimum_size = Vector2(104, 104); see.name = "Mark"; row.add_child(see)
	see.draw.connect(func(): Hud.plate(see, Rect2(Vector2.ZERO, see.size), Color(0.36, 0.42, 0.52), Color(Look.GOLD, 0.5), 2, 12); Hud.reticle(see, see.size * 0.5, Settings.hero))
	var side := VBoxContainer.new(); side.add_theme_constant_override("separation", 7); row.add_child(side); side.add_child(Look.label("Crosshair", 20, Look.GOLD, Look.bold))
	var line := func(names: Array, k: String, tints: Array) -> void:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); side.add_child(h)
		for i in names.size():
			var b := Look.button(names[i], func(): pass, 15, 0); b.toggle_mode = true; b.button_pressed = Settings.new().get(k) == i; h.add_child(b)
			if tints: b.add_theme_color_override("font_color", tints[i])
			b.pressed.connect(func():
				Settings.new().set(k, i); see.queue_redraw()
				for o in h.get_children(): o.button_pressed = o == b)
	line.call(Hud.RETICLES, "cross", []); line.call(Hud.RETICLE_COLS.map(func(x): return x[0]), "cross_col", Hud.RETICLE_COLS.map(func(x): return x[1]))
	var s := HSlider.new(); s.min_value = 0.6; s.max_value = 2.0; s.step = 0.05; s.value = Settings.cross_size; s.custom_minimum_size = Vector2(300, 24); s.tooltip_text = "Size"
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 12); h2.add_child(Look.label("Size", 17)); h2.add_child(s); side.add_child(h2)
	s.value_changed.connect(func(x): Settings.cross_size = x; see.queue_redraw())

var binding := ""
var bind_button: Button
func _rebind(a: String, b: Button) -> void:
	await get_tree().process_frame
	binding = a; bind_button = b
func _input(e: InputEvent) -> void:
	if over and (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed(): skip = true
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.4): Settings.pad = true
	elif e is InputEventMouseMotion or e is InputEventKey or e is InputEventMouseButton: Settings.pad = false
	if Settings.pad and in_menu and page and get_viewport().gui_get_focus_owner() == null:   # give the controller somewhere to start
		for b: Button in page.find_children("*", "Button", true, false): if not b.disabled and b.is_visible_in_tree(): b.grab_focus(); break
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START and m and not over:
		if in_menu: resume()
		else: pause()
	if binding == "": return
	if e is InputEventKey and e.pressed: Settings.binds[binding] = ["key", e.physical_keycode if e.physical_keycode else e.keycode]
	elif e is InputEventMouseButton and e.pressed: Settings.binds[binding] = ["mouse", e.button_index]
	else: return
	get_viewport().set_input_as_handled()
	Settings.apply(); bind_button.text = Settings.key_name(binding); binding = ""
