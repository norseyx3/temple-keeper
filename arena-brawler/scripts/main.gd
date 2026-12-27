extends Node
## Menus, and the loop that joins the player, the bots, the rules and the picture.
const VERSION := "0.118.0"
var ui: CanvasLayer
var page: Control
var sim: Sim
var view: View
var hud: Hud
var brains: Array[Brain] = []
var range_: PracticeRange                # only in practice
var me := 0
var paused := false
var over := false
var pick := "hyacinthus"
var pressed := 0
var cancel := false
var pad_aim := Vector2.UP
var ground: View                 # the arena behind the menus
var net: Net
var auto: Brain                  # tests: a bot presses this player's buttons
var at_lobby := false
var online: Online               # the pages around a match with others
var note := ""                   # what the host said last

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	get_window().title = "Hubris " + VERSION
	Settings.load_all(); Profile.load_all(); Art.ready(); Look.ready(); Sfx.ready(self)
	var mu := Music.new(); add_child(mu); Music.one = mu
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui); Look.portraits(self); pick = Settings.hero
	net = Net.new(); net.name = "Net"; net.main = self; add_child(net)
	online = Online.new(); online.m = self; add_child(online); net.left.connect(func(why): if not online.lost(why): leave(); friends(why)); net.said.connect(_told); net.changed.connect(_net_changed)
	get_window().min_size = Vector2i(1024, 576)
	if OS.has_environment("HUBRIS_TEST"): add_child(load("res://tests/%s.gd" % OS.get_environment("HUBRIS_TEST")).new())
	else: title(); await get_tree().process_frame; await get_tree().process_frame; Web.ready()

# ------------------------------------------------------------------ pages
func show_page(p: Control) -> void:
	at_lobby = false; at_friends = false; online.at = ""
	var was := _heading(page); var old := page if page and is_instance_valid(page) else null
	page = p
	if old and p and _heading(p) == was: old.queue_free()
	elif old:   # the old page goes as the new one comes, over one darkness that glides from its depth to the new one's
		if p is ColorRect and old is ColorRect: var deep: float = p.color.a; p.color.a = old.color.a; old.color.a = 0.0; p.create_tween().tween_property(p, "color:a", deep, 0.18)
		old.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED; old.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED; old.name = "Gone"
		var t := old.create_tween(); t.tween_property(old, "modulate:a", 0.0, 0.18 if p else 0.12).set_ease(Tween.EASE_IN); t.tween_callback(old.queue_free)
	if p: ui.add_child(p)
	if p == null or _heading(p) == was: return      # the same page, drawn again: nothing moves
	for x in p.get_children(): if x is Control: x.modulate.a = 0.0; x.create_tween().tween_property(x, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)
func _heading(p: Node) -> String:                   # which page is this? The first words on it say so
	if p == null or not is_instance_valid(p): return ""
	for l in p.find_children("*", "Label", true, false): return l.text
	return "?"
var cloth: Tween                                    # the dark, on its way out
func curtain() -> void:                             # a match opens and closes out of the dark, never with a jump
	var c := ColorRect.new(); c.color = Color(0.03, 0.035, 0.06); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; var over_all := CanvasLayer.new(); over_all.layer = 9; add_child(over_all); over_all.add_child(c)
	if Web.here(): c.add_child(_wait())
	var t := c.create_tween(); cloth = t; t.tween_interval(0.06); t.tween_property(c, "color:a", 0.0, 0.4).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE); t.tween_callback(over_all.queue_free)
func _wait() -> Label:                              # a browser takes seconds over the first arena: say so
	var l := Look.label("Setting up the arena...", 24, Look.CREAM, Look.title_font); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; return l
const DUSK := 0.8                                   # how dark the fight behind a page is: the same on all of them
const HUSH := "shader_type canvas_item; uniform sampler2D behind : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment(){ vec2 e = SCREEN_PIXEL_SIZE; float soft = COLOR.a; vec3 b = vec3(0.0); float n = 0.0;
	for (int i = 0; i < 12; i++) { float a = float(i) * 2.399963; float r = sqrt((float(i) + 0.5) / 12.0) * 22.0 * soft; b += textureLod(behind, SCREEN_UV + vec2(cos(a), sin(a)) * r * e, 3.0 * soft).rgb; n += 1.0; } b /= n;
	float rim = smoothstep(0.35, 1.0, length((UV - vec2(0.5, 0.45)) * vec2(1.25, 1.1))); COLOR = vec4(mix(b, COLOR.rgb * (1.0 - 0.45 * rim), min(1.0, COLOR.a + 0.06 * rim)), 1.0); }"   # the fight behind goes out of focus as well as dark, deeper towards the edges
func blank(dark := 0.0) -> Control:
	var c := ColorRect.new(); c.color = Color(0.05, 0.06, 0.1, dark)
	if dark > 0.0: var m := ShaderMaterial.new(); m.shader = Fx._shader("hush", HUSH); c.material = m
	c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_STOP if dark > 0.0 else Control.MOUSE_FILTER_IGNORE; return c
func column(gap := 12) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
func row(gap := 12) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
func centre(c: Control, inside: Control) -> void:
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(cc); cc.add_child(inside)
func first_focus(b: Control) -> void: if Settings.pad: b.grab_focus.call_deferred()

func title() -> void:
	online.stop(); net.stop(); net.listen(false); leave(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Music.play("title"); backdrop()
	var c := blank(); var shade := TextureRect.new(); var gr := GradientTexture2D.new(); gr.gradient = Gradient.new(); gr.gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0]); gr.gradient.colors = PackedColorArray([Color(0.04, 0.05, 0.09, 0.82), Color(0.04, 0.05, 0.09, 0.68), Color(0.04, 0.05, 0.09, 0.0)]); gr.width = 512; gr.height = 4
	shade.texture = gr; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shade.set_anchors_preset(Control.PRESET_LEFT_WIDE); shade.offset_right = 820; shade.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(shade)
	var bg := Art.tex("ui", "title_bg")
	if bg: var t := TextureRect.new(); t.texture = bg; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; c.add_child(t); c.move_child(t, 0)
	var v := column(12); v.position = Vector2(80, 90); c.add_child(v)
	var logo := Art.tex("ui", "logo")
	if logo: var t := TextureRect.new(); t.texture = logo; t.custom_minimum_size = Vector2(420, 130); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT; v.add_child(t)
	else: v.add_child(Look.label("Hubris", 104, Look.GOLD, Look.title_font))
	v.add_child(Look.label("Arena fights between gods who should know better", 21, Look.CREAM)); var gap := Control.new(); gap.custom_minimum_size.y = 26; v.add_child(gap)
	var b := Look.chief(Look.button("Play", online.play, 30, 340)); v.add_child(b); first_focus(b)
	for x in [["Practice", func(): go(pick, true)], ["Codex", func(): Codex.open(self, title)], ["Profile", func(): ProfilePage.open(self, title)], ["How to play", how], ["Options", func(): options(title)], ["Your art", your_art], ["Quit", func(): get_tree().quit()]].filter(func(q): return not (Web.here() and q[0] in ["Your art", "Quit"])): v.add_child(Look.button(x[0], x[1], 24, 340))
	var l := Look.label("v" + VERSION, 16, Look.DIM); l.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); l.position = Vector2(80, -44); c.add_child(l); show_page(c)

func backdrop() -> void:   # bots fight behind the menu
	if ground: return
	curtain()
	var s := Sim.new(MapData.ALL.keys().pick_random()); s.use_boons = false; brains = []
	var bag := Heroes.ORDER.duplicate(); bag.shuffle()
	for i in 6: brains.append(Brain.new(s.add(bag[i], i % 2), s, 2))
	s.begin(); s.clock = 0.1
	for i in 60 * 12:   # the walk out is over and they have met
		for b in brains: b.tick(Sim.DT)
		s.step(); s.ev.clear()
		if s.state == Sim.FIGHT and s.bodies.any(func(o): return o.hp < o.max_hp * 0.95): break
	sim = s; me = -1; view = View.new(); add_child(view); view.setup(s, -1); ground = view; view.dist = 26.0

func leave() -> void:
	for n in [view, hud]: if n and is_instance_valid(n): n.queue_free()
	view = null; hud = null; sim = null; brains = []; ground = null; paused = false; over = false; range_ = null

var at_friends := false
func friends(why := "") -> void:   # host a game or join one
	if Net.role != Net.OFF: net.stop()
	if hud: leave()
	backdrop(); note = why
	if net.ear == null and not Web.here(): net.listen(true)
	var typed := Settings.address
	if at_friends and page and page.has_meta("box") and is_instance_valid(page.get_meta("box")): typed = page.get_meta("box").text
	var c := blank(DUSK); var p := Look.panel(28); var v := column(14); v.custom_minimum_size.x = 720; p.add_child(v); centre(c, p); v.add_child(Look.label("Play with friends", 38, Look.GOLD, Look.title_font))
	if why: var w := Look.label(why, 18, Color(1, 0.65, 0.55)); w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(w)
	var r1 := row(); v.add_child(r1); r1.add_child(Look.label("Your name", 19)); var who := _box(Settings.name, 220); who.max_length = 16; who.text_changed.connect(func(t): Settings.name = t); r1.add_child(who)
	v.add_child(Look.label("Start a game", 22, Look.CREAM, Look.bold)); var r3 := row(); v.add_child(r3); var h := Look.button("Host a game", _host, 24, 260); r3.add_child(h); first_focus(h)
	if Net.online(): h.text = "Host on this network"; h.visible = not Web.here(); var o := Look.chief(Look.button("Host online", _host.bind(true), 24, 260)); r3.add_child(o); r3.move_child(o, 0); first_focus(o)
	v.add_child(Look.label("Join a game", 22, Look.CREAM, Look.bold))
	for a in net.found.keys().filter(func(q): return net.found[q][4] == 0):
		var f: Array = net.found[a]; v.add_child(Look.button("%s's game  ·  %d playing%s" % [f[0], f[1], "" if f[2] == VERSION else "  ·  version " + f[2]], func(): _join(a), 20, 460))
	if net.found.is_empty() and not Web.here(): v.add_child(Look.label("Looking for games on this network...", 17, Look.DIM))
	var r2 := row(); v.add_child(r2); r2.add_child(Look.label("Type a room code" if Net.online() else "Or type the host's address", 19)); var ad := _box(typed, 230); ad.placeholder_text = "BCDFG" if Net.online() else "192.168.1.20"; r2.add_child(ad); c.set_meta("box", ad); c.set_meta("who", who); ad.text_submitted.connect(func(_t): _join(ad.text)); r2.add_child(Look.button("Join", func(): _join(ad.text), 20, 110))
	var l := Look.label("The host gets a code of five letters. Send it to your friends: it works for everybody who plays in a browser, but not with the Windows version. You connect straight to each other, so the people in your room can find out your internet address." if Web.here() else "Friends on the same network appear in the list by themselves. A game hosted online gets a code of five letters. Send it to your friends, wherever they are: nobody has to change a router, and nobody sees anybody's address." if Net.online() else "Friends on the same network appear in the list by themselves. Over the internet, the host's router must send UDP port %d to the host's computer, or you can all join a private network such as Tailscale and use the host's address there." % Net.PORT, 16, Look.DIM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l)
	if Net.RELAY == "" and not Net.far():
		var r4 := row(); v.add_child(r4); r4.add_child(Look.label("Relay, if you run one", 17, Look.DIM)); var re := _box(Settings.relay, 230); re.placeholder_text = "relay.example.org"; r4.add_child(re); r4.add_child(Look.button("Use it", func(): Settings.relay = re.text; Settings.save(); at_friends = false; friends(), 18, 110))
	v.add_child(Look.button("Back", online.play, 20, 150)); show_page(c); at_friends = true

func _net_changed() -> void:
	if online.changed(): return
	if at_lobby: lobby()
	elif at_friends:       # another game was found: keep the cursor in the box being typed in
		var f := get_viewport().gui_get_focus_owner(); var which := "who" if f == page.get_meta("who") else ("box" if f == page.get_meta("box") else "")
		friends(note)
		if which: var e: LineEdit = page.get_meta(which); e.grab_focus(); e.caret_column = e.text.length()
func _host(online := false) -> void:
	Settings.save(); at_friends = false
	if net.host(Net.PORT, online): lobby()
	else: friends("Could not open the port. Is another copy of Hubris already hosting?")

func _box(t: String, wide: int) -> LineEdit:
	var e := LineEdit.new(); e.text = t; e.custom_minimum_size = Vector2(wide, 40); e.add_theme_font_override("font", Look.font); e.add_theme_font_size_override("font_size", 19)
	e.add_theme_stylebox_override("normal", Look.box(Color(0.06, 0.07, 0.11), Color(0.42, 0.4, 0.34), 2, 8)); e.add_theme_stylebox_override("focus", Look.box(Color(0.08, 0.09, 0.14), Look.GOLD, 2, 8)); return e

func _join(address: String) -> void:
	Settings.address = address; Settings.save()
	if not net.join(address): friends("That address can't be used."); return
	var c := blank(DUSK); var v := column(18); centre(c, v); v.add_child(Look.label("Calling the host...", 30, Look.GOLD, Look.title_font)); v.add_child(Look.button("Stop", func(): friends(), 20, 160)); show_page(c); at_lobby = true

func _told(t: String) -> void:
	note = t
	if hud: hud.notice(t, Look.CREAM)
	elif at_lobby: lobby()

func _seat(hero: String, who: String, what: String, tint: Color, own: bool) -> Control:   # one place on a side: whose it is, and as whom
	var p := PanelContainer.new(); var look := Look.box(Color(0.14, 0.17, 0.26) if hero else Color(0.09, 0.11, 0.16), Look.GOLD if own else tint.darkened(0.45), 2, 8); look.set_corner_radius_all(12); p.add_theme_stylebox_override("panel", look); p.custom_minimum_size = Vector2(190, 132)
	var v := column(1); v.alignment = BoxContainer.ALIGNMENT_CENTER; p.add_child(v)
	if hero: var f := TextureRect.new(); f.texture = Look.faces.get(hero); f.custom_minimum_size = Vector2(84, 84); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(f)
	else: var g := Icons.sign_of("helm", 60, Color(0.38, 0.42, 0.54)); g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(g)
	for x in [[who, 18, Look.CREAM, Look.bold], [what, 15, Look.DIM, null]]: var l := Look.label(x[0], x[1], x[2], x[3]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; l.custom_minimum_size.x = 144; v.add_child(l)
	return p
func lobby() -> void:   # who is on which side
	if hud: leave()
	backdrop(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var mine := 1 if Net.role == Net.HOST else multiplayer.get_unique_id()
	if not net.people.has(mine): return
	var i: Dictionary = net.people[mine]; var hosting := Net.role == Net.HOST; var u: Dictionary = net.rules
	var c := blank(DUSK); var all := column(16); centre(c, all); all.add_child(Look.label("%s's game" % net.people[1].name, 38, Look.GOLD, Look.title_font))
	if net.room or net.line or net.epic: _room_line(all)
	var two := row(24); all.add_child(two)
	for t in 2:
		var tint: Color = [View.KIN, View.FOE][t]; var p := PanelContainer.new(); var look := Look.box(Color(0.08, 0.1, 0.16, 0.94), tint.darkened(0.25), 2, 16); look.set_corner_radius_all(14); p.add_theme_stylebox_override("panel", look); p.custom_minimum_size = Vector2(560, 214); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; two.add_child(p)
		var v := column(10); p.add_child(v); var head := row(12); head.custom_minimum_size.y = 46; v.add_child(head); head.add_child(Look.label(["First side", "Second side"][t], 22, tint.lightened(0.3), Look.bold))
		if i.team != t: var gap := Control.new(); gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(gap); head.add_child(Look.button("Join this side", func(): net.ask(t, i.hero), 17, 150))
		var seats := row(12); v.add_child(seats); var n := 0
		for q in net.people:
			var x: Dictionary = net.people[q]
			if x.team == t: n += 1; seats.add_child(_seat(x.hero, x.name, Heroes.DATA[x.hero].name, tint, q == mine))
		for k in maxi(0, u.size - n): seats.add_child(_seat("", "Bot", ["Gentle", "Fair", "Fierce"][u.diff], tint, false))
	all.add_child(Look.label("Everybody chooses a champion once the match is started.", 18, Look.DIM))
	var ru := row(12); all.add_child(ru)
	for x in [["size", [["1v1", 1], ["2v2", 2], ["3v3", 3]]], ["diff", [["Gentle bots", 0], ["Fair bots", 1], ["Fierce bots", 2]]], ["map", []], ["boons", [["Boons on", true], ["Boons off", false]]], ["shared", [["Own eyes only", false], ["Friends share sight", true]]]]:
		if x[0] == "map":
			var named: String = MapData.ALL[u.map].name if u.map in MapData.ALL else "Any arena"
			ru.add_child(Look.button(named, func(): arena_page(u.map, func(m): net.set_rule("map", m); lobby()), 19, 210) if hosting else Look.label(named, 19, Look.DIM)); continue
		var at := 0; for k in x[1].size(): if x[1][k][1] == u[x[0]]: at = k
		if hosting: ru.add_child(Look.button(x[1][at][0], func(): net.set_rule(x[0], x[1][(at + 1) % x[1].size()][1]), 19, 130))
		else: ru.add_child(Look.label(x[1][at][0], 19, Look.DIM))
	if hosting:
		var ads := Net.addresses(); if ads and not Web.here(): all.add_child(Look.label("Friends on your own network can type: " + ", ".join(ads.slice(0, 3)), 17, Look.DIM))
	if note: all.add_child(Look.label(note, 18, Color(1, 0.75, 0.55)))
	note = ""
	var foot := row(12); all.add_child(foot); foot.add_child(Look.button("Leave", func(): friends(), 22, 140)); foot.add_child(Look.button("Runes", func(): rune_page(lobby), 22, 140))
	if hosting: var b := Look.chief(Look.button("Start the match", func(): net.pick(), 26, 280)); foot.add_child(b); first_focus(b)
	elif net.running: foot.add_child(Look.button("Join the match under way", func(): net.enter(), 22, 320))
	else: foot.add_child(Look.label("Waiting for the host to start", 20, Look.CREAM))
	show_page(c); at_lobby = true

func _room_line(all: Container) -> void:   # the code, large, and a button that copies it
	var r := row(); r.alignment = BoxContainer.ALIGNMENT_CENTER; all.add_child(r)
	if net.room == "": r.add_child(Look.label("Asking for a room code...", 20, Look.DIM)); return
	if net.room == "-": r.add_child(Look.label("Not online: the server that hands out codes can't be reached." if Web.here() else "Not online: only friends on your own network can join.", 19, Color(1, 0.65, 0.55))); return
	r.add_child(Look.label("Room code", 22, Look.CREAM)); r.add_child(Look.label(net.room, 40, Look.GOLD, Look.bold)); r.add_child(Look.button("Copy", func(): DisplayServer.clipboard_set(net.room); note = "Copied. Paste it to your friends."; lobby(), 19, 110))

func select() -> void:
	var c := blank(DUSK); var all := column(14); all.set_anchors_preset(Control.PRESET_FULL_RECT); all.offset_left = 50; all.offset_right = -50; all.offset_top = 26; all.offset_bottom = -26; c.add_child(all)
	var mid := row(26); mid.size_flags_vertical = Control.SIZE_EXPAND_FILL; all.add_child(mid); var left := column(6); mid.add_child(left); var top := row(10); left.add_child(top); var head := Look.label("Choose your champion", 38, Look.GOLD, Look.title_font); head.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(head); var right := MarginContainer.new(); right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid.add_child(right)
	var tiles := {}; var find := Finder.new().setup(self, 280); left.add_child(find)
	var refresh := func():
		for h in tiles: Look.style(tiles[h], h == pick)
		for k in right.get_children(): k.queue_free()
		right.add_child(sheet(pick))
	for role in Heroes.ROLES:
		var nm := row(8); left.add_child(nm); nm.add_child(Icons.role_badge(role, 26)); nm.add_child(Look.label(role, 19, Look.ROLE_COL[role], Look.bold)); var r := HFlowContainer.new(); r.add_theme_constant_override("h_separation", 6); r.add_theme_constant_override("v_separation", 6); r.custom_minimum_size.x = 14 * 64; left.add_child(r); find.groups.append([nm, r])
		for h in Heroes.by_name():
			if Heroes.DATA[h].role != role: continue
			var b := _tile(h, 58); tiles[h] = b; r.add_child(b)
			b.pressed.connect(func(): pick = h; Settings.hero = h; refresh.call())
	var luck := Look.button("Surprise me", func(): pick = Heroes.ORDER.filter(func(h): return h != pick).pick_random(); Settings.hero = pick; refresh.call(), 17, 140); luck.size_flags_vertical = Control.SIZE_SHRINK_CENTER; find.tiles = tiles; top.add_child(luck)
	refresh.call(); first_focus(tiles[pick])
	var foot := row(12); all.add_child(foot); foot.add_child(Look.button("Back", online.play, 22, 130))
	foot.add_child(choice([["1v1", 1], ["2v2", 2], ["3v3", 3]], "size")); foot.add_child(choice([["Gentle", 0], ["Fair", 1], ["Fierce", 2]], "difficulty"))
	foot.add_child(Look.button(MapData.ALL[Settings.map].name if Settings.map in MapData.ALL else "Any arena", func(): arena_page(Settings.map, func(m): Settings.map = m; Settings.save(); select()), 19, 210)); foot.add_child(turner([["Boons on", true], ["Boons off", false]], "boons")); foot.add_child(turner([["Own eyes only", false], ["Friends share sight", true]], "shared")); foot.add_child(Look.button("Runes", func(): rune_page(select), 19, 100))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; foot.add_child(sp); foot.add_child(Look.chief(Look.button("Fight", func(): Settings.save(); go(pick, false, "", true), 28, 220))); show_page(c)

func choice(items: Array, key: String) -> Control:   # a row of buttons, one lit
	var r := row(4); var l := []; var me_ := Settings.new()
	for x in items:
		var b := Look.button(x[0], func(): Settings.new().set(key, x[1]), 19, 74); l.append(b); r.add_child(b); b.pressed.connect(func(): for i in l.size(): Look.style(l[i], items[i][1] == x[1])); Look.style(b, me_.get(key) == x[1])
	return r
func turner(items: Array, key: String) -> Button:   # one button that steps through its choices
	var at := [0]; for i in items.size(): if items[i][1] == Settings.new().get(key): at[0] = i
	var b := Look.button(items[at[0]][0], func(): pass, 19, 130); b.pressed.connect(func(): at[0] = (at[0] + 1) % items.size(); b.text = items[at[0]][0]; Settings.new().set(key, items[at[0]][1])); return b

func sheet(h: String) -> Control:   # a champion's page: who they are, large, and what they do
	var d: Dictionary = Heroes.DATA[h]; var v := column(6)
	var nm := row(12); nm.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(nm); nm.add_child(Icons.role_badge(d.role, 38)); nm.add_child(Look.label(d.name, 44, d.color.lightened(0.25), Look.title_font))
	var other: String = Heroes.FORMS.get(h, "")   # whoever their ultimate turns them into has a page too
	for f in Heroes.FORMS: if Heroes.FORMS[f] == h: other = f
	if other: nm.add_child(Look.button("Before the change" if h in Heroes.FORMS else "After the change", func(): var p := v.get_parent(); v.queue_free(); p.add_child(sheet(other)), 16, 170))
	var says := func(t: String, size: int, col: Color) -> Label: var l := Look.label(t, size, col); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; return l
	v.add_child(says.call("%s  ·  %s  ·  %d health" % [d.title, d.from, d.hp], 17, Look.GOLD)); v.add_child(says.call(d.about, 17, Look.CREAM))
	var show_ := Control.new(); show_.size_flags_vertical = Control.SIZE_EXPAND_FILL; show_.custom_minimum_size.y = 260; v.add_child(show_)
	var halo := ColorRect.new(); var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = HALO; hm.set_shader_parameter("col", d.color); halo.material = hm   # light going round behind them, in their own colour, as on the victory screen
	halo.set_anchors_preset(Control.PRESET_FULL_RECT); halo.mouse_filter = Control.MOUSE_FILTER_IGNORE; show_.add_child(halo)
	var st := Stage.new(h, 600, 390); st.set_anchors_preset(Control.PRESET_FULL_RECT); st.custom_minimum_size = Vector2.ZERO; show_.add_child(st)
	var bar := row(9); bar.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(bar); var box := Look.panel(16); box.custom_minimum_size.y = 128; v.add_child(box); var words := column(3); box.add_child(words); var on := [""]; var tiles := []
	var tell := func(s: String):   # the ability under the mouse, in full
		on[0] = s; for x in tiles: x.queue_redraw()
		for x in words.get_children(): x.queue_free()
		var a: Dictionary = d[s]; var hd := row(10); words.add_child(hd); hd.add_child(Look.label(a.name, 22, Look.CREAM, Look.bold)); hd.add_child(Look.label("[%s]" % Settings.key_name(s), 18, Look.GOLD, Look.bold))
		var fa := Look.label(Heroes.facts(a), 16, Look.DIM); fa.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; words.add_child(fa); var tx := Look.label(a.text, 17, Color(0.86, 0.86, 0.82)); tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; words.add_child(tx)
	for s in Body.SLOTS:
		var col := column(1); bar.add_child(col); var ic := Control.new(); ic.custom_minimum_size = Vector2(58, 60); ic.focus_mode = Control.FOCUS_ALL; tiles.append(ic); col.add_child(ic)
		ic.draw.connect(func(): Icons.tile(ic, h, s, Vector2(29, 30), 27))
		ic.draw.connect(func(): if on[0] == s: ic.draw_style_box(Look.box(Color(0, 0, 0, 0), Look.GOLD, 3), Rect2(-1, 0, 60, 60)))
		ic.mouse_entered.connect(func(): tell.call(s); st.play(s)); ic.focus_entered.connect(func(): tell.call(s); st.play(s))
		var ke := Look.label(Settings.key_name(s), 14, Look.DIM, Look.bold); ke.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ke.mouse_filter = Control.MOUSE_FILTER_IGNORE; col.add_child(ke)
	if d.has("passive"): v.add_child(says.call(d.passive, 16, Look.DIM))
	tell.call("m1"); return v

const HOW := [   # what about, its sign, the sign's colour, the words
	["The fight", "swords", Color("e8574a"), "Two sides, short rounds. Kill the whole enemy team to win a round. First to three rounds wins. You are green, allies are blue, enemies are red with a toothed ring."],
	["Aim everything", "bow", Color("f0a23c"), "WASD moves, the mouse aims, the wheel zooms. Most attacks can be sidestepped. {cancel} cancels an ability while you are casting it."],
	["Sight", "sight", Color("6fb7ff"), "You only see enemies in a wide cone toward your cursor, or very close to you. Walls block your view. Ground effects always show. {mark} marks a spot or an enemy for your team."],
	["Energy", "bolt", Color("ffd84a"), "Hitting and healing fill the gold bar. {r}, {ex1} and {ex2} cost a quarter of it. Your ultimate, {f}, costs all of it. You keep energy between rounds."],
	["Lasting damage", "bandage", Color("6fd97a"), "Healing only refills the grey part of your health bar. The rest is lasting damage and stays until the round ends. A few abilities can restore it."],
	["The ambrosia", "orb", Color("ffc93c"), "Break the golden orb in the middle. The team that lands the last hit is healed and gains energy. Small cups at the edges heal a little."],
	["Side altars", "brazier", Color("ffb84a"), "Stand on a side altar for two seconds with no enemy next to you to gain a quarter of your energy. It comes back after 25 seconds."],
	["The closing ring", "ring", Color("c98bff"), "After 75 seconds the arena closes in. Stay near the middle."],
	["Boons", "star", Color("ff9ed0"), "Before each round, pick one of three upgrades. It lasts the whole match."],
	["Look it up", "book", Color("9ad8d0"), "{help} lists what your abilities do, or rest the mouse on one. {score} shows the scores."]]
func _switched(on: bool, what: String) -> void:   # a switch in the options
	Settings.new().set(what, on)
	if what == "fullscreen": Settings.screen()
	elif what == "fine": Settings.picture()
func _process(dt: float) -> void: ease_off(dt)
var slow_t := 0.0
func ease_off(dt: float) -> void:   # a computer that can't keep up in a match gets the simpler picture by itself, once
	if not Settings.fine or Settings.eased or sim == null or sim.state != Sim.FIGHT or OS.has_environment("HUBRIS_TEST"): slow_t = 0.0; return
	slow_t = slow_t + dt if Engine.get_frames_per_second() < 40.0 else maxf(0.0, slow_t - dt)
	if slow_t > 6.0: Settings.fine = false; Settings.eased = true; Settings.save(); Settings.picture(); hud.notice("Simpler picture now, for a smoother fight. Fine picture is in Options.", Look.CREAM)

func labours() -> void:   # the Twelve Labours, and how far you are
	if hud: leave()
	backdrop(); var c := blank(DUSK); c.set_meta("back", title); var all := column(14); centre(c, all)
	var head := row(18); all.add_child(head); var t := Look.label("The Twelve Labours", 42, Look.GOLD, Look.title_font); head.add_child(t); var n := Labours.LIST.filter(func(l): return Labours.done(l.id) >= 0).size()
	var sub := Look.label("One round each, and each with a rule of its own.  %s" % ("%d of 12 done." % n if n else "Start anywhere."), 18, Color(0.82, 0.82, 0.78)); sub.size_flags_vertical = Control.SIZE_SHRINK_END; sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(sub)
	var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 12); all.add_child(grid); var first := true
	for i in Labours.LIST.size():
		var x: Dictionary = Labours.LIST[i]; var got := Labours.done(x.id); var b := Look.button("", func(): Settings.save(); go(pick, false, x.id), 18, 346); b.custom_minimum_size.y = 190; b.name = "labour_" + x.id; grid.add_child(b)
		if first and got < 0: first_focus(b); first = false
		var v := column(3); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.position = Vector2(16, 12); b.add_child(v); var nm := Look.label(x.name.trim_prefix("The "), 21, Look.CREAM, Look.bold); nm.custom_minimum_size.x = 262; nm.clip_text = true; v.add_child(nm)
		for q in [[x.about, 16, Color(0.84, 0.84, 0.8)], [x.aside, 15, Color(0.64, 0.66, 0.76)]]: var l := Look.label(q[0], q[1], q[2]); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 262; v.add_child(l)
		var w := Control.new(); w.mouse_filter = Control.MOUSE_FILTER_IGNORE; w.position = Vector2(308, 38); b.add_child(w); w.draw.connect(func(): Icons.laurel(w, Vector2.ZERO, 23, Labours.LAUREL[got] if got >= 0 else Color(0.36, 0.38, 0.46)); Icons.word(w, Vector2(0, 6), ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"][i], 14 if i != 7 else 12, Look.CREAM if got >= 0 else Look.DIM))
		var seen := []; for f in x.foes: if not f[0] in seen: seen.append(f[0])
		for k in seen.size(): var pic := TextureRect.new(); pic.texture = Look.faces.get(seen[k]); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.size = Vector2(44, 44); pic.position = Vector2(330 - 44 - (seen.size() - 1 - k) * 46, 136); b.add_child(pic)
		if got >= 0: var best := Look.label("Best: " + clock_of(Settings.labours[x.id][1]), 15, Labours.LAUREL[got]); best.position = Vector2(16, 160); b.add_child(best)
	var foot := row(12); all.add_child(foot); foot.add_child(Look.button("Back", title, 22, 130)); var who := Look.button("Fighting as " + Heroes.DATA[pick].name, func(): champion_page(labours), 19, 300); foot.add_child(who)
	foot.add_child(choice([["Gentle", 0], ["Fair", 1], ["Fierce", 2]], "difficulty")); foot.add_child(Look.button("Runes", func(): rune_page(labours), 19, 100))
	var key := row(6); key.size_flags_horizontal = Control.SIZE_EXPAND_FILL; key.alignment = BoxContainer.ALIGNMENT_END; foot.add_child(key)
	for i in 3: var w := Control.new(); w.custom_minimum_size = Vector2(34, 40); key.add_child(w); w.draw.connect(func(): Icons.laurel(w, Vector2(17, 20), 13, Labours.LAUREL[i])); key.add_child(Look.label(["Gentle", "Fair", "Fierce"][i], 16, Look.DIM))
	show_page(c)
static func clock_of(s: float) -> String: return "%d:%04.1f" % [int(s) / 60, fmod(s, 60.0)]
func champion_page(back: Callable) -> void:   # only the faces, for where the choice is a detail
	var c := blank(DUSK); c.set_meta("back", back); var p := Look.panel(24); var v := column(8); p.add_child(v); centre(c, p); v.add_child(Look.label("Choose your champion", 34, Look.GOLD, Look.title_font))
	for role in Heroes.ROLES:
		var nm := row(8); v.add_child(nm); nm.add_child(Icons.role_badge(role, 26)); nm.add_child(Look.label(role, 19, Look.ROLE_COL[role], Look.bold)); var r := HFlowContainer.new(); r.add_theme_constant_override("h_separation", 6); r.add_theme_constant_override("v_separation", 6); r.custom_minimum_size.x = 16 * 74; v.add_child(r)
		for h in Heroes.by_name(): if Heroes.DATA[h].role == role:
			var b := _tile(h, 68); r.add_child(b); Look.style(b, h == pick); b.pressed.connect(func(): pick = h; Settings.hero = h; Settings.save(); back.call()); if h == pick: first_focus(b)
	show_page(c)
func _labour_end(c: Control, head: Control, won: bool) -> void:
	var id: String = sim.labour.x.id; var better := won and Labours.keep(id, Settings.difficulty, sim.time_round); var next := Labours.after(id)
	var line := "%s, in %s" % [sim.labour.x.name, clock_of(sim.time_round)] if won else String(sim.labour.x.about)
	if better and won: line += ".  Your best so far."
	var l := Look.label(line, 20, Look.CREAM); var back := PanelContainer.new(); var dark := Look.box(Color(0.05, 0.05, 0.1, 0.72), Color(0, 0, 0, 0), 0, 6); dark.set_corner_radius_all(10); dark.content_margin_left = 16; dark.content_margin_right = 16; back.add_theme_stylebox_override("panel", dark); back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; back.add_child(l); head.add_child(back)
	var r := row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); r.grow_horizontal = Control.GROW_DIRECTION_BOTH; r.grow_vertical = Control.GROW_DIRECTION_BEGIN; r.offset_bottom = -20; c.add_child(r)
	var again := Look.button("Again" if won else "Try again", func(): go(pick, false, id), 24, 180)
	if won and next: var n := Look.chief(Look.button("Next: " + String(Labours.of(next).name).trim_prefix("The "), func(): go(pick, false, next), 24, 330)); r.add_child(n); first_focus(n)
	elif not won: Look.chief(again); first_focus(again)
	r.add_child(again); r.add_child(Look.button("All labours", labours, 22, 180)); r.add_child(Look.button("Title", title, 22, 140)); show_page(c)

func arena_page(now: String, chosen: Callable) -> void:   # a picture of each arena; a click takes it
	var c := blank(DUSK); c.set_meta("back", chosen.bind(now)); var p := Look.panel(28); var v := column(16); p.add_child(v); centre(c, p); var head := row(20); v.add_child(head); var t := Look.label("Choose the arena", 38, Look.GOLD, Look.title_font); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(t)
	var any := Look.button("Any arena", func(): chosen.call(""), 21, 190); Look.style(any, now == ""); any.size_flags_vertical = Control.SIZE_SHRINK_CENTER; head.add_child(any); if now == "": first_focus(any)
	var grid := GridContainer.new(); grid.columns = 3; grid.add_theme_constant_override("h_separation", 16); grid.add_theme_constant_override("v_separation", 16); v.add_child(grid)
	for m in MapData.ALL:
		var d: Dictionary = MapData.ALL[m]; var b := Look.button("", func(): chosen.call(m), 19, 420); b.custom_minimum_size.y = 322; Look.style(b, now == m); grid.add_child(b); b.name = "arena_" + m; if now == m: first_focus(b)
		var pic := TextureRect.new(); pic.texture = Art.tex("ui", "arena_" + m); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.position = Vector2(8, 8); pic.size = Vector2(404, 227); b.add_child(pic)
		var words := column(2); words.mouse_filter = Control.MOUSE_FILTER_IGNORE; words.position = Vector2(16, 242); b.add_child(words); words.add_child(Look.label(d.name, 21, Look.CREAM, Look.bold)); var l := Look.label(d.about, 16, Color(0.8, 0.8, 0.76)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 388; words.add_child(l)
	show_page(c)

func rune_page(back: Callable) -> void:   # three rows, one rune from each
	var c := blank(DUSK); var p := Look.panel(28); var v := column(16); p.add_child(v); centre(c, p); v.add_child(Look.label("Runes", 38, Look.GOLD, Look.title_font))
	v.add_child(Look.label("Pick one from each row. Every rune gives a little and takes a little. All of them are yours from the start, and they work for every champion.", 18, Color(0.82, 0.82, 0.78)))
	Settings.runes = Runes.fair(Settings.runes)
	for i in Runes.ROWS.size():
		var line: Dictionary = Runes.ROWS[i]; var cap := row(10); v.add_child(cap); cap.add_child(Look.label(line.name, 21, Look.CREAM, Look.bold)); cap.add_child(Look.label(line.about, 18, Look.DIM)); var r := row(14); v.add_child(r); var l := []
		for k in line.picks.size():
			var x: Array = line.picks[k]; var b := Look.button("", func(): Settings.runes[i] = k, 19, 360); b.custom_minimum_size.y = 104; l.append(b); r.add_child(b)
			var sign_ := Icons.sign_of(x[1], 52, Look.GOLD if k else Look.DIM); sign_.position = Vector2(16, 26); b.add_child(sign_)
			var words := column(2); words.mouse_filter = Control.MOUSE_FILTER_IGNORE; words.position = Vector2(84, 12); b.add_child(words); words.add_child(Look.label(x[0], 20, Look.CREAM, Look.bold)); var t := Look.label(x[2], 16, Color(0.8, 0.8, 0.76)); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 262; words.add_child(t)
			b.pressed.connect(func(): for q in l.size(): Look.style(l[q], q == k)); Look.style(b, Settings.runes[i] == k)
	var done := Look.button("Done", func(): Settings.save(); net.wear(); back.call(), 24, 180); done.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(done); first_focus(done); show_page(c)

func how() -> void:
	var c := blank(DUSK); var p := Look.panel(28); var v := column(16); p.add_child(v); centre(c, p); v.add_child(Look.label("How to play", 38, Look.GOLD, Look.title_font))
	var grid := GridContainer.new(); grid.columns = 2; grid.add_theme_constant_override("h_separation", 14); grid.add_theme_constant_override("v_separation", 12); v.add_child(grid)
	var keys := {}
	for k in ["cancel", "mark", "r", "ex1", "ex2", "f", "help", "score"]: keys[k] = Settings.key_name(k)
	for x in HOW:
		var card := PanelContainer.new(); var look := Look.box(Color(0.13, 0.15, 0.22), Color((x[2] as Color).darkened(0.35), 0.8), 2, 14); look.set_corner_radius_all(12); card.add_theme_stylebox_override("panel", look); grid.add_child(card)
		var r := row(16); card.add_child(r); var sign_ := Icons.sign_of(x[1], 62, x[2]); sign_.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(sign_)
		var t := column(2); r.add_child(t); t.add_child(Look.label(x[0], 22, Look.CREAM, Look.bold)); var l := Look.label(String(x[3]).format(keys), 17, Color(0.82, 0.82, 0.78)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(500, 0); t.add_child(l)
	var feet := row(12); v.add_child(feet); feet.add_child(Look.button("Back", title, 22, 160)); var b := Look.chief(Look.button("Try it in practice", func(): Settings.lessons = true; go(pick, true), 22, 260)); feet.add_child(b); first_focus(b); show_page(c)

func your_art() -> void:
	var c := blank(DUSK); var p := Look.panel(28); var v := column(10); p.add_child(v); centre(c, p); v.add_child(Look.label("Your art", 38, Look.GOLD, Look.title_font))
	var t := "Put pictures, models and sounds in the art folder beside the game, and they replace the built-in ones. The art guide lists every name and size." if Art.root == "" or Art.yours.is_empty() else "%d of your files are in use." % Art.yours.size()
	var l := Look.label(t, 19); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 820; v.add_child(l)
	for x in Art.yours.slice(0, 14): v.add_child(Look.label("✓  " + x, 16, Color(0.6, 0.95, 0.65)))
	for x in Art.wrong.slice(0, 10): v.add_child(Look.label("Not used: " + x, 16, Color(1, 0.6, 0.5)))
	var r := row(); v.add_child(r); r.add_child(Look.button("Load again", func(): Art.ready(); Look.faces.clear(); Look.portraits(self); Sfx.lib.clear(); Sfx.ready(self); your_art(), 20, 170)); var b := Look.button("Back", title, 20, 150); r.add_child(b); first_focus(b); show_page(c)

func options(back: Callable) -> void:
	if Web.here(): Settings.fullscreen = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var c := blank(DUSK); var p := Look.panel(26); var v := column(12); p.add_child(v); centre(c, p); v.add_child(Look.label("Options", 38, Look.GOLD, Look.title_font)); var two := row(50); v.add_child(two); var a := column(10); var k := column(6); two.add_child(a); two.add_child(k)
	for x in [["Sound", "volume", 0.0, 1.0], ["Music", "music", 0.0, 1.0], ["Camera leans to cursor", "ahead", 0.0, 0.7]]:
		a.add_child(Look.label(x[0], 18)); var s := HSlider.new(); s.min_value = x[2]; s.max_value = x[3]; s.step = 0.05; s.value = Settings.new().get(x[1]); Look.slider(s); s.custom_minimum_size = Vector2(320, 26); s.value_changed.connect(func(n): Settings.new().set(x[1], n); Sfx.vol = Settings.volume; Music.level()); a.add_child(s)
	for x in [["Screen shake", "shake"], ["Damage numbers", "numbers"], ["Aiming line", "aim_line"], ["Calm arena colours", "calm"], ["Sound of the crowd", "crowd"], ["Fine picture (off is faster)", "fine"], ["Show both sides before a match with bots", "intro"], ["Hints", "hints"], ["Fullscreen", "fullscreen"]]:
		var b := CheckButton.new(); Look.switch(b); b.text = x[0]; b.button_pressed = Settings.new().get(x[1]); b.add_theme_font_override("font", Look.font); b.add_theme_font_size_override("font_size", 18); b.toggled.connect(_switched.bind(x[1])); a.add_child(b)
	var fo := HBoxContainer.new(); fo.add_theme_constant_override("separation", 10); a.add_child(fo); var fl := Look.label("Enemy colour", 18); fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; fo.add_child(fl); var dots: Array[Button] = []
	var ring := func(): for n in dots.size(): for z in ["normal", "hover", "pressed"]: var q := Look.box(View.FOES[n][1], Look.CREAM if n == Settings.foes else (Look.DIM if z == "hover" else Color(0, 0, 0, 0.5)), 3, 2); q.set_corner_radius_all(16); dots[n].add_theme_stylebox_override(z, q)
	for n in View.FOES.size():
		var b := Button.new(); b.custom_minimum_size = Vector2(32, 32); b.tooltip_text = View.FOES[n][0]; b.focus_mode = Control.FOCUS_NONE; dots.append(b); fo.add_child(b); b.pressed.connect(func(): Settings.foes = n; Sfx.ui("click"); ring.call())
	ring.call()
	a.add_child(Look.label("Arena and enemy colours change with the next match.", 15, Look.DIM))
	k.add_child(Look.label("Keys (click, then press the new one)", 18, Look.GOLD)); var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 6); k.add_child(grid)
	for x in Settings.ACTIONS:
		grid.add_child(Look.label(x[1], 17)); var b := Look.button(Settings.key_name(x[0]), func(): pass, 17, 110); grid.add_child(b); b.pressed.connect(func(): waiting = [x[0], b]; b.text = "...")
	var r := row(); v.add_child(r); r.add_child(Look.button("Reset keys", func(): Settings.binds = Settings.DEFAULTS.duplicate(true); Settings.apply(); options(back), 20, 160)); var b := Look.button("Done", func(): Settings.save(); back.call(), 20, 160); r.add_child(b); first_focus(b); show_page(c)
var waiting := []

# ------------------------------------------------------------------ a match
var going := false; var last_map := ""
func go(hero: String, practice := false, labour := "", shown := false) -> void:   # the page goes dark first, and the arena is built behind that dark
	if going: return
	going = true; var over_all := CanvasLayer.new(); over_all.layer = 9; add_child(over_all); var c := ColorRect.new(); c.color = Color(0.03, 0.035, 0.06, 0.0); c.set_anchors_preset(Control.PRESET_FULL_RECT); over_all.add_child(c)
	if Web.here(): c.add_child(_wait())
	var t := c.create_tween(); t.tween_property(c, "color:a", 1.0, 0.13).set_trans(Tween.TRANS_SINE); await t.finished; await get_tree().process_frame
	over_all.queue_free(); going = false
	if not shown or not Settings.intro: begin(hero, practice, labour); return
	var p := plan(hero); online.show_all(p.roster, 0, p.map, "Against bots, %d against %d" % [Settings.size, Settings.size], func(): begin(hero, false, "", p))
func plan(hero: String) -> Dictionary:   # where the match will be, and who plays it
	var maps := MapData.ALL.keys(); if maps.size() > 1: maps.erase(last_map)   # any arena, but not the same one twice running
	var teams := cast_list(hero, Settings.size); var l := [[hero, 0, Net.clean(Settings.name)]]
	for t in 2: for h in teams[t]: l.append([h, t, Heroes.DATA[h].name])
	return {"map": Settings.map if MapData.ALL.has(Settings.map) else maps.pick_random(), "teams": teams, "roster": l}
func begin(hero: String, practice := false, labour := "", p := {}) -> void:
	curtain(); leave(); show_page(null); pick = hero
	if p.is_empty(): p = plan(hero)
	var which: String = p.map
	if labour: which = Labours.of(labour).map
	last_map = which; sim = Sim.new(which); sim.practice = practice; sim.use_boons = Settings.boons and not practice; sim.shared = Settings.shared
	var mine := sim.add(hero, 0, Heroes.DATA[hero].name); mine.human = true; Runes.wear(mine, Settings.runes); me = 0
	if practice:
		range_ = PracticeRange.new(); range_.setup(sim); _open(); range_.place(mine); _show_match(); if Settings.lessons: hud.lessons = Lessons.new()
		return
	if labour:
		for h in Labours.company(hero, labour).slice(1): brains.append(Brain.new(sim.add(h, 0), sim, maxi(1, Settings.difficulty)))
		var l := Labours.new(labour); l.enter(sim)
		for b in l.foes_: brains.append(Brain.new(b, sim, Settings.difficulty)); brains[-1].runs = l.x.get("rule", "") == "runs"
		_open(); _show_match(); return
	var teams: Array = p.teams
	for h in teams[0]: brains.append(Brain.new(sim.add(h, 0), sim, maxi(1, Settings.difficulty)))
	for h in teams[1]: brains.append(Brain.new(sim.add(h, 1), sim, Settings.difficulty))
	_open(); _show_match()

func pick_page() -> void:   # practice: another champion, without leaving the range
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; var c := blank(0.0); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_meta("picker", true)
	var p := Look.panel(16); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); p.grow_horizontal = Control.GROW_DIRECTION_BOTH; p.grow_vertical = Control.GROW_DIRECTION_BEGIN; p.offset_top = -150; p.offset_bottom = -150; c.add_child(p); var v := column(8); p.add_child(v)
	var top := row(12); v.add_child(top); top.add_child(Look.label("Switch champion", 24, Look.GOLD, Look.title_font)); var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(sp); var find := Finder.new().setup(self); top.add_child(find); top.add_child(Look.label("%s closes this" % Settings.key_name("score"), 16, Look.DIM))
	var r := HFlowContainer.new(); r.custom_minimum_size.x = 20 * 68; r.add_theme_constant_override("h_separation", 6); r.add_theme_constant_override("v_separation", 6); v.add_child(r)
	for h in Heroes.by_name(): var b := _tile(h, 62); find.tiles[h] = b; r.add_child(b); Look.style(b, h == pick); b.pressed.connect(switch_to.bind(h)); if h == pick: first_focus(b)
	show_page(c)
func switch_to(h: String) -> void:
	pick = h; Settings.hero = h; Settings.save(); show_page(null); Input.mouse_mode = Input.MOUSE_MODE_HIDDEN; pressed = 0
	range_.swap(sim.bodies[me], h); view.hear(sim.ev); sim.ev.clear(); view.recast(me); Warm.go(view, [sim.bodies[me]], false); hud.swapped()
func picking() -> bool: return page != null and page.has_meta("picker")
const HALO := "shader_type canvas_item; uniform vec4 col : source_color;
void fragment(){ vec2 p = (UV - vec2(0.5, 0.5)) * 2.0; float d = length(p * vec2(1.0, 1.05)); vec2 q = p * vec2(1.5, 1.0); float a = atan(q.y, q.x);
 float r = smoothstep(-0.15, 0.5, sin(a * 9.0 + TIME * 0.16)) * 0.6 + smoothstep(0.0, 0.6, sin(a * 14.0 - TIME * 0.11)) * 0.4;
 float s = smoothstep(1.0, 0.1, d); COLOR = vec4(mix(col.rgb, vec3(1.0), 0.12), s * s * (0.26 + 0.24 * r) + 0.25 * exp(-d * d * 9.0)); }"
func _tile(h: String, wide: int) -> Button:   # a champion's face and name
	var b := Look.button("", func(): pass, 16, wide); b.custom_minimum_size = Vector2(wide, wide + 4); b.name = "pick_" + h
	var t := TextureRect.new(); t.texture = Look.faces.get(h); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.offset_left = 3; t.offset_right = -3; t.offset_top = 3; t.offset_bottom = -19; t.clip_contents = true; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
	var l := Look.label(Heroes.DATA[h].name, 12, Look.CREAM, Look.bold); l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); l.clip_text = true; var fit := Look.bold.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x; l.offset_top = -20; l.offset_bottom = -3; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
	if fit > wide - 6:   # long names stand closer before they get smaller
		var k := maxf(0.72, (wide - 6) / fit); var px := mini(12, int(12.0 * (wide - 6) / (fit * k))); var over := (fit + 6.0 - wide) * 0.5
		l.add_theme_font_size_override("font_size", px); l.offset_left = -over; l.offset_right = over; l.pivot_offset = Vector2((fit + 6.0) * 0.5, 8); l.scale.x = k
	var ro := Icons.role_badge(Heroes.DATA[h].role, 20); ro.position = Vector2(-3, -3); b.add_child(ro)
	return b

func _open() -> void: sim.begin()
func _show_match() -> void:
	view = View.new(); add_child(view); view.setup(sim, me); hud = Hud.new(); ui.add_child(hud); hud.setup(sim, view, me); hud.range_ = range_; view.hud = hud; hud.boon.connect(choose)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN; Music.play(MapData.ALL[sim.map.id].music); pressed = 0
	if cloth and cloth.is_valid(): cloth.pause()
	Warm.go(view, sim.bodies, true, func() -> void: if cloth and cloth.is_valid(): cloth.play())
func choose(i: int) -> void:
	if Net.role != Net.OFF: net.choose(i)
	else: sim.choose(sim.bodies[me], i)

func muster(roster: Array, mine: int, map: String) -> void: online.show_all(roster, mine, map, online.kind())
func begin_net(roster: Array, mine: int, map: String, boons: bool, diff: int, humans: Array, shared := false) -> void:   # the same match on every computer: roster is [champion, side, name]
	curtain(); leave(); show_page(null); sim = Sim.new(map); sim.use_boons = boons; sim.shared = shared; me = mine
	for x in roster:
		var b := sim.add(x[0], x[1], x[2])
		if x.size() > 3: Runes.wear(b, x[3])
	if Net.role == Net.HOST:
		for b in sim.bodies:
			b.human = b.id in humans
			if not b.human: brains.append(Brain.new(b, sim, diff))
		sim.begin()
	net.attach(sim, mine); _show_match()

func cast_list(hero: String, n: int) -> Array:   # sides with one of each role where they can
	var out := [[], []]
	for t in 2:
		var need: Array = Heroes.PLAN.duplicate(); var used := []
		if t == 0: need.erase(Heroes.part(hero)); used = [hero]
		else: used = out[0] + [hero]   # nobody meets themselves: one of each reads better
		if n == 2: need = ["Support"] if t == 0 and Heroes.part(hero) != "Support" else (["Melee", "Ranged"] if t == 0 else ["Support", ["Melee", "Ranged"][randi() % 2]])
		elif n == 1: need = [Heroes.PLAN[randi() % 3]]
		need.shuffle()
		if n == 3 and t == 1: need = Heroes.PLAN.duplicate()
		for i in n - (1 if t == 0 else 0):
			var l := Heroes.ORDER.filter(func(h): return Heroes.part(h) == need[i % need.size()] and not h in used); if l.is_empty(): l = Heroes.ORDER.filter(func(h): return not h in used)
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
		if e.keycode == KEY_F11: Settings.fullscreen = not Settings.fullscreen; Settings.screen(); Settings.save()
		if e.physical_keycode == KEY_ESCAPE: esc()
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START: esc()
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B and (hud == null or paused): _back()
	if range_ and hud and not paused and e.is_action_pressed("score"):
		get_viewport().set_input_as_handled()
		if picking(): esc()
		elif page == null: pick_page()
		return
	if not playing(): return
	if range_ and (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_T or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_LEFT_STICK): range_.refill(sim.bodies[me]); Sfx.ui("altar_good", -10, 1.4)
	if range_ and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_Y: range_.free = not range_.free; hud.notice("Cooldowns and energy are %s" % ("off" if range_.free else "back on"), Look.CREAM)
	if hud.lessons and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_N: _taught()
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: view.zoom(0.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 0.92)
	if e is InputEventMagnifyGesture: view.zoom(1.0 / e.factor)
	if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_EQUAL, KEY_MINUS, KEY_KP_ADD, KEY_KP_SUBTRACT]: view.zoom(0.92 if e.physical_keycode in [KEY_EQUAL, KEY_KP_ADD] else 1.0 / 0.92)
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_RIGHT_STICK: Settings.zoom = 17.0 if Settings.zoom > 27.0 else (22.5 if Settings.zoom < 20.0 else 29.0)
	if sim.state == Sim.BOON:
		if e is InputEventMouseMotion: hud.point(e.position)
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: hud.press(e.position)
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_1, KEY_2, KEY_3]: choose(e.physical_keycode - KEY_1)
		if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_B]: choose([JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_B].find(e.button_index))
		return
	for i in Body.SLOTS.size():
		if e.is_action_pressed(Body.SLOTS[i]):
			pressed |= 1 << i; var b := sim.bodies[me]
			if i > 0 and not b.ready(Body.SLOTS[i]) and b.alive and hud and (b.cd[Body.SLOTS[i]] > 0.3 or b.energy < b.cost(Body.SLOTS[i])) or i > 0 and b.alive and hud and sim.crop(b, Body.SLOTS[i]) == 0: hud.deny[Body.SLOTS[i]] = 0.3; Sfx.ui("tick", -14, 0.5)   # no is only said when it is no: a press a little too soon still comes
	if e.is_action_pressed("mark"): pressed |= Sim.MARK
	if e.is_action_pressed("cancel"): cancel = true
	if e.is_action_pressed("help"): hud.show_help = not hud.show_help
	if e.is_action_pressed("score"): get_viewport().set_input_as_handled()

func playing() -> bool: return sim != null and hud != null and page == null and not paused

func _back() -> bool:   # Esc or B on a menu page: whatever its way out is
	if page == null or not is_instance_valid(page) or not page.visible: return false
	if page.has_meta("back"): (page.get_meta("back") as Callable).call(); return true
	for b: Button in page.find_children("*", "Button", true, false): if b.text in ["Back", "Done"] and not b.disabled: b.pressed.emit(); return true
	return false
func esc() -> void:
	if page is Versus: (page as Versus).skip(); return
	if not picking() and _back(): return
	if sim == null or hud == null or over: return
	if picking(): show_page(null); Input.mouse_mode = Input.MOUSE_MODE_HIDDEN; return
	if paused: resume(); return
	paused = true; get_tree().paused = Net.role == Net.OFF;   # a match with friends goes on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; pause_page()
func pause_page() -> void:
	var c := blank(0.6); var p := Look.panel(30); var v := column(12); p.add_child(v); centre(c, p); v.add_child(Look.label("Paused" if Net.role == Net.OFF else "The fight goes on", 38, Look.GOLD, Look.title_font)); var b := Look.button("Go on", resume, 24, 300); v.add_child(b); first_focus(b)
	if Net.role != Net.OFF:
		for x in [["Options", func(): options(pause_page)]] + ([["End the match", func(): resume(); net.finish(); lobby()]] if Net.role == Net.HOST and net.queue == "" else []) + [["Leave", func(): resume(); quit_match()]]: v.add_child(Look.button(x[0], x[1], 22, 300))
		show_page(c); return
	for x in [["Options", func(): options(pause_page)], ["Start over", func(): var pr := sim.practice; var la: String = sim.labour.x.id if sim.labour else ""; resume(); go(pick, pr, la)], (["All labours", func(): resume(); labours()] if sim.labour else ["Change champion", _change]), ["Leave", func(): resume(); title()]]: v.add_child(Look.button(x[0], x[1], 22, 300))
	show_page(c)
func _change() -> void:
	resume()
	if range_: pick_page()
	else: leave(); backdrop(); select()
func resume() -> void: paused = false; get_tree().paused = false; show_page(null); Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func mode() -> String:   # what kind of match this is, for the profile
	if Net.role == Net.OFF: return "bots"
	return "bots" if net.people.size() < 2 else ("casual" if net.queue else "friends")
func quit_match() -> void:   # walking out of the queue's match counts as a loss: others were in it
	if net.queue and mode() == "casual" and not over: Profile.record(sim, me, "casual", true)
	online.play()
func finish() -> void:
	if sim.labour == null and not sim.practice: Profile.record(sim, me, mode())
	curtain(); over = true; paused = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.visible = false
	var won: bool = sim.score[sim.bodies[me].team] > sim.score[1 - sim.bodies[me].team]; Sfx.ui("win" if won else "lose"); Music.play("title")
	var c := blank(DUSK); var pod := Podium.new(); c.add_child(pod); pod.setup(sim, me)
	var head := column(0); head.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); head.grow_horizontal = Control.GROW_DIRECTION_BOTH; head.offset_top = 14; c.add_child(head)
	var l := Look.label(("Victory" if won else "Defeat") if sim.labour == null else ("Labour done" if won else "Not this time"), 72, Look.GOLD if won else Color(0.9, 0.5, 0.45), Look.title_font); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; head.add_child(l)
	if sim.labour: _labour_end(c, head, won); return
	var s := Look.label("%d to %d" % [sim.score[sim.bodies[me].team], sim.score[1 - sim.bodies[me].team]], 24); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; s.add_theme_font_override("font", Look.bold); s.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); s.offset_left = 200; s.offset_right = 330; s.offset_top = 44; c.add_child(s)   # beside the word: below it stand the tall ones
	var hold := Look.panel(18); hold.set_anchors_and_offsets_preset(Control.PRESET_CENTER); hold.grow_horizontal = Control.GROW_DIRECTION_BOTH; hold.grow_vertical = Control.GROW_DIRECTION_BOTH; hold.visible = false; hold.name = "scores"; c.add_child(hold)
	var t: Hud = load("res://scripts/board.gd").new(); t.sim = sim; t.view = view; t.me = me; var board := Control.new(); board.custom_minimum_size = Vector2(1080, 50 + sim.bodies.size() * 48); hold.add_child(board); board.add_child(t)
	var r := row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); r.grow_horizontal = Control.GROW_DIRECTION_BOTH; r.grow_vertical = Control.GROW_DIRECTION_BEGIN; r.offset_bottom = -20; c.add_child(r)
	var scores := Look.button("Scores", func(): hold.visible = not hold.visible, 22, 140)
	if net.queue:
		var q := Look.chief(Look.button("Find another match", online.queue, 26, 290)); r.add_child(q); first_focus(q); r.add_child(scores); r.add_child(Look.button("Profile", func(): online.stop(); net.stop(); ProfilePage.open(self, online.play), 22, 140)); r.add_child(Look.button("Leave", online.play, 22, 140))
		show_page(c); return
	if Net.role != Net.OFF:
		if Net.role == Net.HOST: r.add_child(Look.button("Back to the lobby", func(): net.finish(); lobby(), 26, 280))
		else: r.add_child(Look.label("Waiting for the host", 22)); r.add_child(Look.button("Leave", online.play, 22, 140))
		r.add_child(scores)
		show_page(c); return
	var b := Look.chief(Look.button("Again", func(): go(pick, false, "", true), 26, 200)); r.add_child(b); first_focus(b); r.add_child(Look.button("Change champion", func(): leave(); backdrop(); select(), 22, 220)); r.add_child(scores); r.add_child(Look.button("Title", title, 22, 140)); show_page(c)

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
	b.cmd.hold = hold; hud.show_score = Input.is_action_pressed("score") and range_ == null

func _physics_process(dt: float) -> void:
	if sim == null or over or (paused and Net.role == Net.OFF): return
	var was := {}
	if me >= 0 and hud: read_player(); was = sim.bodies[me].cd.duplicate(); if auto: auto.tick(dt)
	for b in brains: b.tick(dt)
	if Net.role == Net.HOST and hud: net.host_before(); sim.step(); net.host_after()
	elif Net.role == Net.GUEST and hud: net.guest_tick()
	elif range_: range_.before(dt, sim.bodies[me]); sim.step(); range_.after(dt)
	else: sim.step()
	if hud and hud.lessons:
		if hud.lessons.hear(sim.ev, sim.bodies[me], dt): Sfx.ui("altar_good", -8, 1.0 + 0.06 * hud.lessons.at)
		if hud.lessons.left <= 0.0: _taught()
	view.hear(sim.ev); var done := sim.ev.any(func(e): return e[0] == "done"); sim.ev.clear()
	if hud:
		for s in was: if was[s] > 0.0 and sim.bodies[me].cd[s] <= 0.0 and s != "m1": hud.ready_t[s] = 0.3
		_hints()
	if done:
		if hud: finish()
		else: leave(); backdrop()

func _taught() -> void: hud.lessons = null; Settings.lessons = false; Settings.save()
func _hints() -> void:
	hud.hint = ""
	if hud.lessons or not Settings.hints or sim.state != Sim.FIGHT: return
	var b := sim.bodies[me]
	if not b.alive: return
	if b.tally.dmg <= 0.0: hud.hint = "Hold %s to attack toward the cursor. Walk with %s %s %s %s." % [Settings.key_name("m1"), Settings.key_name("up"), Settings.key_name("left"), Settings.key_name("down"), Settings.key_name("right")]
	elif b.energy >= 100.0: hud.hint = "Your ultimate is ready: %s" % Settings.key_name("f")
	elif sim.round_n <= 2 and b.energy <= 75.0 and sim.altars.any(func(a): return a.t <= 0.0 and a.pos.distance_to(b.pos) < 9.0): hud.hint = "Stand on the side altar for two seconds: a quarter of your energy."
	elif sim.orb.hp > 0.0 and b.tally.orbs == 0 and sim.round_n == 1: hud.hint = "Hit the golden orb in the middle. The last hit heals your whole team."
