extends Node
## Menus, and the loop that joins the player, the bots, the rules and the picture.
const VERSION := "0.1.0"
var ui: CanvasLayer
var page: Control
var sim: Sim
var view: View
var hud: Hud
var brains: Array[Brain] = []
var me := 0
var paused := false
var over := false
var pick := "hyacinthus"
var pressed := 0
var cancel := false
var pad_aim := Vector2.UP
var ground: View                 # the arena behind the menus
var learned := {}

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	get_window().title = "Hubris " + VERSION
	Settings.load_all(); Art.ready(); Look.ready(); Sfx.ready(self)
	var mu := Music.new(); add_child(mu); Music.one = mu
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui); Look.portraits(self); pick = Settings.hero
	get_window().min_size = Vector2i(1024, 576)
	if OS.has_environment("HUBRIS_TEST"): add_child(load("res://tests/%s.gd" % OS.get_environment("HUBRIS_TEST")).new())
	else: title()

# ------------------------------------------------------------------ pages
func show_page(p: Control) -> void:
	if page: page.queue_free()
	page = p
	if p: ui.add_child(p)
func blank(dark := 0.0) -> Control:
	var c := ColorRect.new(); c.color = Color(0.05, 0.06, 0.1, dark); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_STOP if dark > 0.0 else Control.MOUSE_FILTER_IGNORE; return c
func column(gap := 12) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
func row(gap := 12) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
func centre(c: Control, inside: Control) -> void:
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(cc); cc.add_child(inside)
func first_focus(b: Control) -> void: if Settings.pad: b.grab_focus.call_deferred()

func title() -> void:
	leave(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Music.play("title"); backdrop()
	var c := blank(); var shade := ColorRect.new(); shade.color = Color(0.04, 0.05, 0.09, 0.72); shade.size = Vector2(560, 4000); c.add_child(shade)
	var bg := Art.tex("ui", "title_bg")
	if bg: var t := TextureRect.new(); t.texture = bg; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; c.add_child(t); c.move_child(t, 0)
	var v := column(14); v.position = Vector2(80, 110); c.add_child(v)
	var logo := Art.tex("ui", "logo")
	if logo: var t := TextureRect.new(); t.texture = logo; t.custom_minimum_size = Vector2(420, 130); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT; v.add_child(t)
	else: v.add_child(Look.label("Hubris", 104, Look.GOLD, Look.title_font))
	v.add_child(Look.label("Arena fights between gods who should know better", 21, Look.CREAM)); var gap := Control.new(); gap.custom_minimum_size.y = 26; v.add_child(gap)
	var b := Look.button("Play", select, 30, 340); v.add_child(b); first_focus(b)
	for x in [["Practice", func(): select(true)], ["How to play", how], ["Options", func(): options(title)], ["Your art", your_art], ["Quit", func(): get_tree().quit()]]: v.add_child(Look.button(x[0], x[1], 24, 340))
	var l := Look.label("v" + VERSION, 16, Look.DIM); l.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); l.position = Vector2(80, -44); c.add_child(l); show_page(c)

func backdrop() -> void:   # bots fight behind the menu
	if ground: return
	var s := Sim.new(MapData.ALL.keys()[randi() % 3]); s.use_boons = false; brains = []
	var bag := Heroes.ORDER.duplicate(); bag.shuffle()
	for i in 6: brains.append(Brain.new(s.add(bag[i], i % 2), s, 2))
	s.begin(); s.clock = 0.1; sim = s; me = -1; view = View.new(); add_child(view); view.setup(s, -1); ground = view; view.dist = 26.0

func leave() -> void:
	for n in [view, hud]: if n and is_instance_valid(n): n.queue_free()
	view = null; hud = null; sim = null; brains = []; ground = null; paused = false; over = false

func select(practice := false) -> void:
	var c := blank(0.9); var all := column(14); all.set_anchors_preset(Control.PRESET_FULL_RECT); all.offset_left = 50; all.offset_right = -50; all.offset_top = 26; all.offset_bottom = -26; c.add_child(all)
	all.add_child(Look.label("Practice" if practice else "Choose your champion", 38, Look.GOLD, Look.title_font))
	var mid := row(30); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; all.add_child(mid); var left := column(10); mid.add_child(left); var right := Look.panel(20); right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid.add_child(right)
	var tiles := {}
	var refresh := func():
		for h in tiles: Look.style(tiles[h], h == pick)
		for k in right.get_children(): k.queue_free()
		right.add_child(sheet(pick))
	for role in Heroes.ROLES:
		left.add_child(Look.label(role, 19, Look.ROLE_COL[role], Look.bold)); var r := row(10); left.add_child(r)
		for h in Heroes.ORDER:
			if Heroes.DATA[h].role != role: continue
			var b := Look.button("", func(): pass, 16, 146); b.custom_minimum_size = Vector2(146, 146); b.name = "pick_" + h; tiles[h] = b; r.add_child(b)
			var t := TextureRect.new(); t.texture = Look.faces.get(h); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.offset_left = 6; t.offset_right = -6; t.offset_top = 4; t.offset_bottom = -28; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
			var l := Look.label(Heroes.DATA[h].name, 16, Look.CREAM, Look.bold); l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = -27; l.offset_bottom = -5; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
			b.pressed.connect(func(): pick = h; Settings.hero = h; refresh.call())
	refresh.call(); first_focus(tiles[pick])
	var foot := row(12); all.add_child(foot); foot.add_child(Look.button("Back", title, 22, 130))
	if not practice:
		foot.add_child(choice([["1v1", 1], ["2v2", 2], ["3v3", 3]], "size")); foot.add_child(choice([["Gentle", 0], ["Fair", 1], ["Fierce", 2]], "difficulty"))
		var maps := [["Any arena", ""]]
		for m in MapData.ALL: maps.append([MapData.ALL[m].name, m])
		foot.add_child(turner(maps, "map")); foot.add_child(turner([["Boons on", true], ["Boons off", false]], "boons"))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp); foot.add_child(Look.button("Practice" if practice else "Fight", func(): Settings.save(); begin(pick, practice), 28, 220)); show_page(c)

func choice(items: Array, key: String) -> Control:   # a row of buttons, one lit
	var r := row(4); var l := []; var me_ := Settings.new()
	for x in items:
		var b := Look.button(x[0], func(): Settings.new().set(key, x[1]), 19, 74); l.append(b); r.add_child(b); b.pressed.connect(func(): for i in l.size(): Look.style(l[i], items[i][1] == x[1])); Look.style(b, me_.get(key) == x[1])
	return r
func turner(items: Array, key: String) -> Button:   # one button that steps through its choices
	var at := [0]; for i in items.size(): if items[i][1] == Settings.new().get(key): at[0] = i
	var b := Look.button(items[at[0]][0], func(): pass, 19, 130); b.pressed.connect(func(): at[0] = (at[0] + 1) % items.size(); b.text = items[at[0]][0]; Settings.new().set(key, items[at[0]][1])); return b

func sheet(h: String) -> Control:   # a champion's page: who they are and what they do
	var d: Dictionary = Heroes.DATA[h]; var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; var v := column(7); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(v)
	v.add_child(Look.label(d.name, 36, d.color.lightened(0.2), Look.title_font)); v.add_child(Look.label("%s  ·  %s  ·  %s  ·  %d health" % [d.title, d.from, d.role, d.hp], 18, Look.GOLD))
	var ab := Look.label(d.about, 18, Look.CREAM); ab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(ab)
	if d.has("passive"): var p := Look.label(d.passive, 17, Look.DIM); p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(p)
	for s in Body.SLOTS:
		var a: Dictionary = d[s]; var r := row(14); v.add_child(r); var ic := Control.new(); ic.custom_minimum_size = Vector2(44, 44); ic.draw.connect(func(): ic.draw_rect(Rect2(0, 2, 42, 42), Color(0.13, 0.14, 0.2)); Icons.draw(ic, h, s, Vector2(21, 23), 16, d.color.lightened(0.25))); r.add_child(ic)
		var t := column(0); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(t); var hd := row(10); t.add_child(hd); hd.add_child(Look.label(a.name, 18, Look.CREAM, Look.bold)); hd.add_child(Look.label("[%s]" % Settings.key_name(s), 16, Look.GOLD, Look.bold)); hd.add_child(Look.label(Heroes.facts(a), 14, Look.DIM))
		var tx := Look.label(a.text, 16, Color(0.82, 0.82, 0.78)); tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.add_child(tx)
	return sc

const HOW := [
	["The fight", "Two sides, short rounds. When a whole side has fallen, the other takes the round. First to three rounds wins."],
	["Aim everything", "WASD to walk, the mouse to aim. Nothing homes in for you unless it says so, so step aside and it misses you too. Press C to take back a cast and fool someone."],
	["Energy", "Hitting foes and mending friends fills the gold bar. A quarter pays for a stronger ability on R, 1 or 2. All of it pays for your ultimate on F. You keep energy between rounds."],
	["Old wounds", "Healing only reaches the grey part of your bar. The rest of the damage stays until the round ends."],
	["The ambrosia", "The golden orb in the middle mends your side and gives energy to whoever strikes it last. Small cups at the edges mend a little."],
	["The closing ring", "After 75 seconds the arena closes in. Be near the middle."],
	["Boons", "Before each round, choose one of three boons. It lasts the whole match."]]
func how() -> void:
	var c := blank(0.88); var p := Look.panel(28); var v := column(12); p.add_child(v); centre(c, p); v.add_child(Look.label("How to play", 38, Look.GOLD, Look.title_font))
	for x in HOW: v.add_child(Look.label(x[0], 21, Look.CREAM, Look.bold)); var l := Look.label(x[1], 18, Color(0.82, 0.82, 0.78)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 860; v.add_child(l)
	var b := Look.button("Back", title, 22, 160); v.add_child(b); first_focus(b); show_page(c)

func your_art() -> void:
	var c := blank(0.88); var p := Look.panel(28); var v := column(10); p.add_child(v); centre(c, p); v.add_child(Look.label("Your art", 38, Look.GOLD, Look.title_font))
	var t := "Put pictures, models and sounds in the art folder beside the game, and they replace the built-in ones. The art guide lists every name and size." if Art.root == "" or Art.yours.is_empty() else "%d of your files are in use." % Art.yours.size()
	var l := Look.label(t, 19); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 820; v.add_child(l)
	for x in Art.yours.slice(0, 14): v.add_child(Look.label("✓  " + x, 16, Color(0.6, 0.95, 0.65)))
	for x in Art.wrong.slice(0, 10): v.add_child(Look.label("Not used: " + x, 16, Color(1, 0.6, 0.5)))
	var r := row(); v.add_child(r); r.add_child(Look.button("Load again", func(): Art.ready(); ArenaView.mats.clear(); Look.faces.clear(); Look.portraits(self); Sfx.lib.clear(); Sfx.ready(self); your_art(), 20, 170)); var b := Look.button("Back", title, 20, 150); r.add_child(b); first_focus(b); show_page(c)

func options(back: Callable) -> void:
	var c := blank(0.88); var p := Look.panel(26); var v := column(12); p.add_child(v); centre(c, p); v.add_child(Look.label("Options", 38, Look.GOLD, Look.title_font)); var two := row(50); v.add_child(two); var a := column(10); var k := column(6); two.add_child(a); two.add_child(k)
	for x in [["Sound", "volume", 0.0, 1.0], ["Music", "music", 0.0, 1.0], ["Camera leans to cursor", "ahead", 0.0, 0.7]]:
		a.add_child(Look.label(x[0], 18)); var s := HSlider.new(); s.min_value = x[2]; s.max_value = x[3]; s.step = 0.05; s.value = Settings.new().get(x[1]); s.custom_minimum_size = Vector2(320, 26); s.value_changed.connect(func(n): Settings.new().set(x[1], n); Sfx.vol = Settings.volume; Music.level()); a.add_child(s)
	for x in [["Screen shake", "shake"], ["Damage numbers", "numbers"], ["Aiming line", "aim_line"], ["Hints", "hints"], ["Fullscreen", "fullscreen"]]:
		var b := CheckButton.new(); b.text = x[0]; b.button_pressed = Settings.new().get(x[1]); b.add_theme_font_override("font", Look.font); b.add_theme_font_size_override("font_size", 18); b.toggled.connect(func(on): Settings.new().set(x[1], on); if x[1] == "fullscreen": Settings.apply()); a.add_child(b)
	k.add_child(Look.label("Keys (click, then press the new one)", 18, Look.GOLD)); var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 6); k.add_child(grid)
	for x in Settings.ACTIONS:
		grid.add_child(Look.label(x[1], 17)); var b := Look.button(Settings.key_name(x[0]), func(): pass, 17, 110); grid.add_child(b); b.pressed.connect(func(): waiting = [x[0], b]; b.text = "...")
	var r := row(); v.add_child(r); r.add_child(Look.button("Reset keys", func(): Settings.binds = Settings.DEFAULTS.duplicate(true); Settings.apply(); options(back), 20, 160)); var b := Look.button("Done", func(): Settings.save(); back.call(), 20, 160); r.add_child(b); first_focus(b); show_page(c)
var waiting := []

# ------------------------------------------------------------------ a match
func begin(hero: String, practice := false) -> void:
	leave(); show_page(null); pick = hero
	var maps := MapData.ALL.keys(); var which: String = Settings.map if Settings.map in maps else maps[randi() % maps.size()]
	sim = Sim.new(which); sim.practice = practice; sim.use_boons = Settings.boons and not practice
	var mine := sim.add(hero, 0, Heroes.DATA[hero].name); mine.human = true; me = 0; var n := 1 if practice else Settings.size
	var teams := cast_list(hero, n)
	for h in teams[0]: brains.append(Brain.new(sim.add(h, 0), sim, maxi(1, Settings.difficulty)))
	for h in teams[1]: brains.append(Brain.new(sim.add(h, 1), sim, Settings.difficulty))
	if practice: for h in ["raijin", "persephone"]: brains.append(Brain.new(sim.add(h, 1), sim, 1))
	sim.begin()
	if practice:
		for b in brains: b.stay = true
		for i in range(1, sim.bodies.size()): sim.bodies[i].pos = sim.map.spot(sim.map.orb + Vector2(5, (i - 2) * 4), 0.5)
	view = View.new(); add_child(view); view.setup(sim, me); hud = Hud.new(); ui.add_child(hud); hud.setup(sim, view, me); view.hud = hud; hud.boon.connect(func(i): sim.choose(sim.bodies[me], i))
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN; Music.play(MapData.ALL[which].music); pressed = 0

func cast_list(hero: String, n: int) -> Array:   # sides with one of each role where they can
	var out := [[], []]
	for t in 2:
		var need: Array = Heroes.ROLES.duplicate(); var used := []
		if t == 0: need.erase(Heroes.DATA[hero].role); used = [hero]
		if n == 2: need = ["Support"] if t == 0 and Heroes.DATA[hero].role != "Support" else (["Melee", "Ranged"] if t == 0 else ["Support", ["Melee", "Ranged"][randi() % 2]])
		elif n == 1: need = [Heroes.ROLES[randi() % 3]]
		need.shuffle()
		if n == 3 and t == 1: need = Heroes.ROLES.duplicate()
		for i in n - (1 if t == 0 else 0):
			var l := Heroes.ORDER.filter(func(h): return Heroes.DATA[h].role == need[i % need.size()] and not h in used); if l.is_empty(): l = Heroes.ORDER.filter(func(h): return not h in used)
			var h: String = l[randi() % l.size()]; used.append(h); out[t].append(h)
	return out

func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5): Settings.pad = true
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 3.0): Settings.pad = false
	if waiting and e.is_pressed() and (e is InputEventKey or e is InputEventMouseButton):
		var a: String = waiting[0]
		if not (e is InputEventKey and e.physical_keycode == KEY_ESCAPE):
			Settings.binds[a] = ["key", e.physical_keycode] if e is InputEventKey else ["mouse", e.button_index]; Settings.apply()
		waiting[1].text = Settings.key_name(a); waiting = []; get_viewport().set_input_as_handled(); return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F11: Settings.fullscreen = not Settings.fullscreen; Settings.apply(); Settings.save()
		if e.physical_keycode == KEY_ESCAPE: esc()
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START: esc()
	if not playing(): return
	if sim.state == Sim.BOON:
		if e is InputEventMouseMotion: hud.point(e.position)
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: hud.press(e.position)
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_1, KEY_2, KEY_3]: sim.choose(sim.bodies[me], e.physical_keycode - KEY_1)
		if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_B]: sim.choose(sim.bodies[me], [JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_B].find(e.button_index))
		return
	for i in Body.SLOTS.size():
		if e.is_action_pressed(Body.SLOTS[i]):
			pressed |= 1 << i; var b := sim.bodies[me]
			if i > 0 and not b.ready(Body.SLOTS[i]) and b.alive and hud: hud.deny[Body.SLOTS[i]] = 0.3; if b.cd[Body.SLOTS[i]] > 0.35 or b.energy < b.cost(Body.SLOTS[i]): Sfx.ui("tick", -14, 0.5)
	if e.is_action_pressed("cancel"): cancel = true
	if e.is_action_pressed("help"): hud.show_help = not hud.show_help
	if e.is_action_pressed("score"): get_viewport().set_input_as_handled()

func playing() -> bool: return sim != null and hud != null and page == null and not paused

func esc() -> void:
	if sim == null or hud == null or over: return
	if paused: resume(); return
	paused = true; get_tree().paused = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; pause_page()
func pause_page() -> void:
	var c := blank(0.6); var p := Look.panel(30); var v := column(12); p.add_child(v); centre(c, p); v.add_child(Look.label("Paused", 38, Look.GOLD, Look.title_font)); var b := Look.button("Go on", resume, 24, 300); v.add_child(b); first_focus(b)
	for x in [["Options", func(): options(pause_page)], ["Start over", func(): var pr := sim.practice; resume(); begin(pick, pr)], ["Change champion", func(): var pr := sim.practice; resume(); leave(); backdrop(); select(pr)], ["Leave", func(): resume(); title()]]: v.add_child(Look.button(x[0], x[1], 22, 300))
	show_page(c)
func resume() -> void: paused = false; get_tree().paused = false; show_page(null); Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func finish() -> void:
	over = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.visible = false
	var won: bool = sim.score[0] > sim.score[1]; Sfx.ui("win" if won else "lose"); Music.play("title")
	var c := blank(0.7); var v := column(16); centre(c, v); var l := Look.label("Victory" if won else "Defeat", 84, Look.GOLD if won else Color(0.9, 0.5, 0.45), Look.title_font); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var s := Look.label("%d to %d" % [sim.score[0], sim.score[1]], 28); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(s)
	var t: Hud = load("res://scripts/board.gd").new(); t.sim = sim; t.view = view; t.me = me; var board := Control.new(); board.custom_minimum_size = Vector2(860, 60 + sim.bodies.size() * 48); v.add_child(board); board.add_child(t)
	var r := row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r); var b := Look.button("Again", func(): begin(pick), 26, 200); r.add_child(b); first_focus(b); r.add_child(Look.button("Change champion", func(): leave(); backdrop(); select(), 22, 220)); r.add_child(Look.button("Title", title, 22, 140)); show_page(c)

func read_player() -> void:
	var b := sim.bodies[me]; var mv := Input.get_vector("left", "right", "up", "down") if page == null else Vector2.ZERO
	b.cmd.move = mv
	if Settings.pad:
		var st := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if st.length() > 0.3: pad_aim = st
		elif mv.length() > 0.3 and pad_aim.length() < 0.3: pad_aim = mv
		view.cursor = b.pos + pad_aim.limit_length(1.0) * 8.0
	else: view.cursor = view.ground_at(get_viewport().get_mouse_position())
	b.cmd.aim = view.cursor; b.cmd.press = int(b.cmd.press) | pressed; pressed = 0; b.cmd.cancel = cancel; cancel = false; var hold := 0; view.showing = ""
	if page == null: for i in Body.SLOTS.size(): if Input.is_action_pressed(Body.SLOTS[i]): hold |= 1 << i; if i > 0: view.showing = Body.SLOTS[i]
	b.cmd.hold = hold; hud.show_score = Input.is_action_pressed("score")

func _physics_process(dt: float) -> void:
	if sim == null or paused or over: return
	var was := {}
	if me >= 0 and hud: read_player(); was = sim.bodies[me].cd.duplicate()
	for b in brains: b.tick(dt)
	sim.step(); view.hear(sim.ev)
	var done := sim.ev.any(func(e): return e[0] == "done"); sim.ev.clear()
	if hud:
		for s in was: if was[s] > 0.0 and sim.bodies[me].cd[s] <= 0.0 and s != "m1": hud.ready_t[s] = 0.3
		_hints()
	if done:
		if hud: finish()
		else: leave(); backdrop()

func _hints() -> void:
	hud.hint = ""
	if not Settings.hints or sim.state != Sim.FIGHT: return
	var b := sim.bodies[me]
	if not b.alive: return
	if b.tally.dmg <= 0.0: hud.hint = "Hold %s to attack toward the cursor. Walk with %s %s %s %s." % [Settings.key_name("m1"), Settings.key_name("up"), Settings.key_name("left"), Settings.key_name("down"), Settings.key_name("right")]
	elif b.energy >= 100.0: hud.hint = "Your ultimate is ready: %s" % Settings.key_name("f")
	elif sim.orb.hp > 0.0 and b.tally.orbs == 0 and sim.round_n == 1: hud.hint = "Strike the golden orb in the middle. Whoever hits it last mends their side."
