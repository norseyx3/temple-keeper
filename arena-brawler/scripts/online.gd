class_name Online
extends Node
## The pages around a match with other people: what to play, the queue, choosing a champion against the clock, and the showing of both sides.
var m: Node                            # main.gd, whose page builders these use
var want := ""                         # "casual" from the moment somebody asks for a match until they give up or it ends
var since := 0.0                       # how long they have waited
var retry := 0.0
var at := ""                           # which of these pages is up: queue or pick
var bits := {}                         # the parts of it that change
var told := ""                         # why the last attempt failed, shown on the play page

# ------------------------------------------------------------------ what to play
func play(why := "") -> void:
	stop(); if Net.role != Net.OFF: m.net.stop()
	if m.hud: m.leave()
	m.net.listen(false); m.backdrop(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Music.play("title")
	var c: Control = m.blank(m.DUSK); c.set_meta("back", m.title); var v: VBoxContainer = m.column(18); m.centre(c, v); v.add_child(Look.label("Play", 46, Look.GOLD, Look.title_font))
	if why: var w := Look.label(why, 19, Color(1, 0.7, 0.55)); w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(w)
	var r: HBoxContainer = m.row(20); v.add_child(r)
	for x in [["Casual", "swords", "Three against three with whoever is waiting. Bots take the places nobody fills.", queue, Color(0.55, 0.78, 1.0)], ["Ranked", "star", "Matches that count toward a rank. Not open yet.", null, Look.DIM], ["Against bots", "helm", "Your own rules: sides of one to three, any arena, gentle to fierce.", m.select, Color(0.62, 0.9, 0.62)], ["With friends", "sight", "Open a room or join one, and mix friends and bots as you like.", func(): m.friends(), Color(1.0, 0.76, 0.42)]]:
		if Web.here() and not Net.far() and x[0] in ["Casual", "With friends"]: x[2] = "This page is not allowed to reach other players. The Windows version can."; x[3] = null
		r.add_child(_card(x[0], x[1], x[2], x[3], x[4]))
	m.first_focus(r.get_child(2 if Web.here() and not Net.far() else 0))
	if Web.here() and Net.far(): v.add_child(Look.label("In a browser, players connect straight to each other, so they can find out each other's internet address.", 16, Look.DIM))
	v.add_child(_whom()); var foot: HBoxContainer = m.row(12); v.add_child(foot)
	for x in [["Back", m.title], ["Runes", func(): m.rune_page(play)], ["Profile", func(): ProfilePage.open(m, play)]]: foot.add_child(Look.button(x[0], x[1], 22, 150))
	m.show_page(c)
func _card(what: String, sign_: String, about: String, act, tint: Color) -> Button:
	var b := Look.button("", act if act else func(): pass, 20, 300); b.custom_minimum_size.y = 300; b.name = "mode_" + what.to_lower().replace(" ", "_"); b.disabled = act == null
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 22; v.offset_right = -22; v.offset_top = 26; v.offset_bottom = -20; v.add_theme_constant_override("separation", 12); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
	var s := Icons.sign_of(sign_, 92, tint); s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(s)
	var h := Look.label(what, 30, Look.CREAM, Look.title_font); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(h)
	var l := Look.label(about, 17, Color(0.82, 0.82, 0.78)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.custom_minimum_size.x = 250; v.add_child(l)
	if b.disabled: v.modulate = Color(0.6, 0.6, 0.62, 0.75); b.focus_mode = Control.FOCUS_NONE; b.tooltip_text = "%s opens later." % what
	return b
func _whom() -> Control:               # who is about to play, and how it has gone so far
	var t := Profile.total(); var r: HBoxContainer = m.row(12); var f := TextureRect.new(); f.texture = Look.faces.get(Settings.hero); f.custom_minimum_size = Vector2(52, 52); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.add_child(f)
	r.add_child(Look.label("%s   ·   %s" % [Net.clean(Settings.name), "%d matches, %d%% won" % [t.games, Profile.rate(t)] if t.games else "no matches yet"], 20, Look.CREAM, Look.bold)); return r

# ------------------------------------------------------------------ the queue
func queue() -> void:
	told = ""; want = "casual"; since = 0.0; retry = 0.0
	if m.hud: m.leave()
	m.backdrop(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Settings.save(); m.net.seek(); _queue_page()
func _queue_page() -> void:
	bits = {}; var c: Control = m.blank(m.DUSK); c.set_meta("back", func(): play()); var p := Look.panel(34); var v: VBoxContainer = m.column(18); v.custom_minimum_size.x = 760; p.add_child(v); m.centre(c, p)
	var head := Look.label("Looking for a match", 40, Look.GOLD, Look.title_font); head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(head)
	bits.time = Look.label("", 24, Look.CREAM, Look.bold); bits.time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(bits.time)
	bits.seats = m.row(12); bits.seats.alignment = BoxContainer.ALIGNMENT_CENTER; bits.seats.custom_minimum_size.y = 132; v.add_child(bits.seats)
	bits.word = Look.label("", 18, Color(0.82, 0.82, 0.78)); bits.word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bits.word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bits.word.custom_minimum_size = Vector2(700, 48); v.add_child(bits.word)
	var r: HBoxContainer = m.row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r); r.add_child(Look.button("Cancel", func(): play(), 22, 160))
	bits.now = Look.chief(Look.button("Start with bots now", func(): m.net.pick(), 22, 280)); r.add_child(bits.now); m.show_page(c); at = "queue"; _queue_news()
func _queue_news() -> void:
	var l: Array = m.net.people.values(); var n := maxi(1, l.size()); var row_: HBoxContainer = bits.seats
	for k in row_.get_children(): row_.remove_child(k); k.queue_free()
	for i in Net.MOST:
		var x: Dictionary = l[i] if i < l.size() else {"name": Net.clean(Settings.name), "hero": Settings.hero} if i == 0 else {}
		var s: Control = m._seat(x.get("hero", ""), x.get("name", "Open"), "", Color(0.5, 0.56, 0.7), x.get("name", "") == Net.clean(Settings.name)); s.custom_minimum_size = Vector2(112, 128); row_.add_child(s)
	bits.now.visible = Net.role == Net.HOST
	bits.word.text = "%d here. Bots take the empty places when the clock runs out." % n if n > 1 else "Nobody else is waiting yet. The match begins when somebody comes, or you can start now against bots." if Net.far() else "Online play is not switched on in this copy yet, so only players on your own network can be found. You can also start now against bots."
func _clock() -> void:
	var s := int(since); bits.time.text = "%d:%02d" % [s / 60, s % 60]
	if m.net.people.size() > 1: bits.time.text = "Begins in %d" % ceili(m.net.left_t)

# ------------------------------------------------------------------ choosing a champion
func pick_page() -> void:
	bits = {"tiles": {}, "shown": ""}; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; m.backdrop()
	var c: Control = m.blank(m.DUSK); c.set_meta("back", func(): pass)
	var all: VBoxContainer = m.column(10); all.set_anchors_preset(Control.PRESET_FULL_RECT); all.offset_left = 50; all.offset_right = -50; all.offset_top = 18; all.offset_bottom = -20; c.add_child(all)
	var top: HBoxContainer = m.row(12); top.custom_minimum_size.y = 104; all.add_child(top); bits.kin = m.row(8); top.add_child(bits.kin)
	var mid: VBoxContainer = m.column(0); mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(mid); bits.say = Look.label("Choose your champion", 24, Look.GOLD, Look.title_font); bits.time = Look.label("", 50, Look.CREAM, Look.bold); for l in [bits.say, bits.time]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mid.add_child(l)
	bits.foes = m.row(8); top.add_child(bits.foes)
	var body: HBoxContainer = m.row(26); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; all.add_child(body); var left: VBoxContainer = m.column(4); body.add_child(left); bits.right = MarginContainer.new(); bits.right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_child(bits.right)
	var find: Finder = Finder.new().setup(m); find.tiles = bits.tiles
	for role in Heroes.ROLES:
		var nm: HBoxContainer = m.row(8); left.add_child(nm); nm.add_child(Icons.role_badge(role, 24)); nm.add_child(Look.label(role, 18, Look.ROLE_COL[role], Look.bold)); var r := HFlowContainer.new(); r.add_theme_constant_override("h_separation", 6); r.add_theme_constant_override("v_separation", 5); r.custom_minimum_size.x = 12 * 64; left.add_child(r); find.groups.append([nm, r])
		for h in Heroes.by_name(): if Heroes.DATA[h].role == role: var b: Button = m._tile(h, 58); bits.tiles[h] = b; r.add_child(b); b.pressed.connect(func(): m.net.choose_hero(h, false))
	var foot: HBoxContainer = m.row(12); foot.alignment = BoxContainer.ALIGNMENT_END; left.add_child(foot); foot.add_child(find)
	bits.luck = Look.button("Surprise me", func(): m.net.choose_hero(Heroes.ORDER.filter(_open).pick_random(), false), 19, 150); foot.add_child(bits.luck); bits.lock = Look.chief(Look.button("Lock in", func(): m.net.choose_hero(m.net.people[me()].hero, true), 26, 260)); foot.add_child(bits.lock)
	m.show_page(c); at = "pick"; _pick_news(); m.first_focus(bits.tiles[m.net.people[me()].hero])
func me() -> int: return 1 if Net.role == Net.HOST else m.multiplayer.get_unique_id()
func _open(h: String) -> bool: return m.net.fits(me(), m.net.people[me()].team, h)
func _pick_news() -> void:
	var net: Net = m.net; if not net.people.has(me()): return
	var i: Dictionary = net.people[me()]; var size: int = net.rules.size
	for t in 2: size = maxi(size, net.people.values().filter(func(p): return p.team == t).size())
	for side in 2:
		var r: HBoxContainer = [bits.kin, bits.foes][side]; for k in r.get_children(): r.remove_child(k); k.queue_free()
		var l := net.people.keys().filter(func(p): return (net.people[p].team == i.team) == (side == 0)); var tint := View.team_of(side == 0)
		for k in size:
			var x: Dictionary = net.people[l[k]] if k < l.size() else {"name": "Bot", "hero": "", "locked": true}
			var word: String = "" if k >= l.size() else ("Ready" if x.locked else "Choosing"); if side == 0 and x.hero and x.locked: word = Heroes.DATA[x.hero].name
			r.add_child(_chip(x.hero, x.name, word, tint, k < l.size() and l[k] == me(), x.locked))
	for h in bits.tiles: var b: Button = bits.tiles[h]; b.disabled = i.locked and h != i.hero or not _open(h); b.modulate = Color(1, 1, 1, 0.3 if b.disabled else 1.0); Look.style(b, h == i.hero)
	bits.lock.disabled = i.locked or not _open(i.hero); bits.lock.text = "Locked in" if i.locked else "Lock in"; bits.luck.disabled = i.locked; bits.say.text = "Waiting for the others" if i.locked else "Choose your champion"
	if bits.shown != i.hero:
		bits.shown = i.hero; m.pick = i.hero; Settings.hero = i.hero
		for k in bits.right.get_children(): k.queue_free()
		bits.right.add_child(m.sheet(i.hero))
func _chip(hero: String, who: String, word: String, tint: Color, own: bool, sure: bool) -> Control:   # one place on a side, small
	var p := PanelContainer.new(); var look := Look.box(Color(0.12, 0.15, 0.22, 0.95), Look.GOLD if own else tint.darkened(0.1 if sure and word else 0.5), 2, 6); look.set_corner_radius_all(12); p.add_theme_stylebox_override("panel", look); p.custom_minimum_size = Vector2(150, 100)
	var v: VBoxContainer = m.column(0); v.alignment = BoxContainer.ALIGNMENT_CENTER; p.add_child(v)
	if hero: var f := TextureRect.new(); f.texture = Look.faces.get(hero); f.custom_minimum_size = Vector2(50, 50); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; f.modulate.a = 1.0 if sure else 0.6; v.add_child(f)
	else: var g := Icons.sign_of("helm", 42, tint.darkened(0.35)); g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(g)
	for x in [[who, 16, Look.CREAM, Look.bold], [word, 14, Look.GOLD if sure else Look.DIM, null]]: var l := Look.label(x[0], x[1], x[2], x[3]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; l.custom_minimum_size.x = 134; v.add_child(l)
	return p

# ------------------------------------------------------------------ everybody is shown
func show_all(roster: Array, mine: int, map: String, kind: String, then := Callable()) -> Versus:   # `then`: only for a match on this computer, which may also be skipped
	at = ""; m.leave(); m.curtain(); Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if then.is_null() else Input.MOUSE_MODE_VISIBLE
	var v := Versus.new(); v.set_meta("back", v.skip); m.show_page(v); v.setup(roster, mine, map, kind, then.is_valid())
	if then.is_valid(): v.done.connect(then, CONNECT_ONE_SHOT)
	return v
func kind() -> String:
	var n := 0; for t in 2: n = maxi(n, m.net.people.values().filter(func(p): return p.team == t).size())
	n = maxi(n, m.net.rules.size); return "%s, %d against %d" % ["Casual" if m.net.queue else "With friends", n, n]

# ------------------------------------------------------------------ what the network says
func stop() -> void: want = ""; at = ""
func changed() -> bool:                # true: one of these pages has dealt with it
	if m.hud or Net.role == Net.OFF and at != "queue": return false
	match m.net.stage:
		"pick":
			if at == "pick" and m.page and is_instance_valid(m.page): _pick_news()
			elif m.net.people.has(me()): pick_page()
			return true
		"queue":
			if at == "queue": _queue_news()
			elif want: _queue_page()
			return true
		"intro": return true
	return false
func lost(why: String) -> bool:        # the line is gone. true: dealt with
	if want == "": return false
	if m.over: want = ""; return true    # the match had ended: the last page stays
	if m.hud: want = ""; m.leave(); play("%s This match does not count." % why); return true
	if m.net.hopeless: want = ""; play(why); return true
	retry = 1.0; m.net.stage = "queue"; m.net.queue = want
	if at != "queue": since = 0.0; m.backdrop(); _queue_page()
	bits.word.text = "That one fell through. Looking for another."; return true
func _process(dt: float) -> void:
	if want and m.hud == null: since += dt
	if retry > 0.0: retry -= dt; if retry <= 0.0 and want: m.net.seek()
	if at == "" or m.page == null or not is_instance_valid(m.page): return
	if at == "queue": _clock()
	elif at == "pick" and bits.has("time"):
		var s := ceili(m.net.left_t); if bits.time.text != str(s): bits.time.text = str(s); bits.time.modulate = Color(1, 0.6, 0.5) if s <= 10 else Color.WHITE; if s <= 5 and s > 0: Sfx.ui("tick", -10.0)
