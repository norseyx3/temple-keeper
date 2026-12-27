class_name ProfilePage
## A player's own page: who they are, how they have done, every match, and how each champion has gone.
static func open(m: Node, back: Callable, mode := "", tab := "matches") -> void:
	if m.hud: m.leave()
	m.backdrop(); var c: Control = m.blank(m.DUSK); c.set_meta("back", back); var again := func(mo: String, ta: String): ProfilePage.open(m, back, mo, ta)
	var all: HBoxContainer = m.row(24); all.set_anchors_preset(Control.PRESET_FULL_RECT); all.offset_left = 50; all.offset_right = -50; all.offset_top = 34; all.offset_bottom = -34; c.add_child(all)
	_self(m, all, back, mode, tab); var right: VBoxContainer = m.column(12); right.size_flags_horizontal = Control.SIZE_EXPAND_FILL; all.add_child(right)
	var top: HBoxContainer = m.row(8); right.add_child(top)
	for x in [["matches", "Match history"], ["champions", "Champions"]]: var b := Look.button(x[1], func(): again.call(mode, x[0]), 21, 180); Look.style(b, tab == x[0]); top.add_child(b); b.name = "tab_" + x[0]
	var gap := Control.new(); gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(gap)
	for x in [["", "All"]] + Profile.MODES.keys().map(func(k): return [k, Profile.MODES[k]]): var b := Look.button(x[1], func(): again.call(x[0], tab), 17, 90); Look.style(b, mode == x[0]); top.add_child(b); b.name = "mode_" + (x[0] if x[0] else "all")
	var ranked := Look.button("Ranked", func(): pass, 17, 90); ranked.disabled = true; ranked.focus_mode = Control.FOCUS_NONE; ranked.tooltip_text = "Ranked opens later."; top.add_child(ranked)
	_sums(m, right, mode)
	var p := Look.panel(14); p.size_flags_vertical = Control.SIZE_EXPAND_FILL; right.add_child(p); var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; p.add_child(sc); var l: VBoxContainer = m.column(8); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(l)
	if tab == "matches": _matches(m, l, mode)
	else: _champions(m, l, mode)
	m.show_page(c)

static func _self(m: Node, all: Container, back: Callable, mode: String, tab: String) -> void:
	var p := Look.panel(22); p.custom_minimum_size.x = 330; all.add_child(p); var v: VBoxContainer = m.column(10); p.add_child(v)
	v.add_child(Look.label("Profile", 40, Look.GOLD, Look.title_font)); var h := Profile.favourite(mode); var hero: String = h if h else Settings.hero
	var st := Stage.new(hero, 286, 300); v.add_child(st)
	var e: LineEdit = m._box(Settings.name, 286); e.max_length = 16; e.alignment = HORIZONTAL_ALIGNMENT_CENTER; e.name = "name"; e.tooltip_text = "Click to change your name"; v.add_child(e)
	e.text_changed.connect(func(t): Settings.name = t); e.focus_exited.connect(func(): Settings.name = Net.clean(Settings.name); Settings.save()); e.text_submitted.connect(func(_t): e.release_focus())
	for x in [["Plays %s the most" % Heroes.DATA[h].name if h else "No matches yet", 18, Look.CREAM], ["Here since " + Profile.day(Profile.since), 16, Look.DIM]]: var l := Look.label(x[0], x[1], x[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var gap := Control.new(); gap.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(gap)
	var w := Look.label("Your account was made by itself and is kept on this computer.", 15, Look.DIM); w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; w.custom_minimum_size.x = 286; v.add_child(w)
	var s := Look.button("Sign in with Epic", func(): pass, 18, 286); s.disabled = true; s.focus_mode = Control.FOCUS_NONE; s.tooltip_text = "Comes later: it will carry your profile to another computer."; v.add_child(s)
	var b := Look.button("Back", back, 22, 286); v.add_child(b); m.first_focus(b)

static func _sums(m: Node, to: Container, mode: String) -> void:   # six numbers that sum it up
	var t := Profile.total(mode); var n: float = maxf(1.0, t.games); var k := Profile.streak(mode); var r: HBoxContainer = m.row(10); to.add_child(r)
	for x in [["Matches", "%d" % t.games], ["Won", "%d%%" % Profile.rate(t) if t.games else "-"], ["Wins and losses", "%d / %d" % [t.wins, t.games - t.wins]], ["In a row", "-" if k == 0 else "%d %s" % [absi(k), ("win" if k > 0 else "loss") if absi(k) == 1 else ("wins" if k > 0 else "losses")]], ["Takedowns a match", "%.1f" % (t.kills / n) if t.games else "-"], ["MVP", "%d" % t.mvp]]:
		var p := Look.panel(10); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(p); var v: VBoxContainer = m.column(0); p.add_child(v)
		for y in [[x[1], 30, Look.CREAM, Look.bold], [x[0], 15, Look.DIM, null]]: var l := Look.label(y[0], y[1], y[2], y[3]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)

static func _face(h: String, wide: int, edge := Color.TRANSPARENT) -> Control:
	var p := PanelContainer.new(); var s := Look.box(Color(0.1, 0.12, 0.18), edge, 2, 2); p.add_theme_stylebox_override("panel", s); p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.tooltip_text = Heroes.DATA[h].name
	var f := TextureRect.new(); f.texture = Look.faces.get(h); f.custom_minimum_size = Vector2(wide, wide); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(f); return p
static func _cell(r: Container, wide: int, lines: Array) -> void:   # [words, size, colour, font] one above the other
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.custom_minimum_size.x = wide; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v)
	for y in lines: var l := Look.label(y[0], y[1], y[2], y[3] if y.size() > 3 else null); l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; l.custom_minimum_size.x = wide; v.add_child(l)
static func _line(l: Container, edge: Color) -> HBoxContainer:
	var p := PanelContainer.new(); var s := Look.box(Color(0.12, 0.14, 0.21, 0.9), Color.TRANSPARENT, 0, 8); s.border_color = edge; s.border_width_left = 5; s.content_margin_left = 16; s.set_corner_radius_all(9); p.add_theme_stylebox_override("panel", s); l.add_child(p)
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 14); p.add_child(r); return r
static func _empty(l: Container, t: String) -> void: var w := Look.label(t, 20, Look.DIM); w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_child(w)

const WON := Color(0.45, 0.88, 0.55)
const LOST := Color(0.93, 0.48, 0.42)
static func _matches(_m: Node, l: Container, mode: String) -> void:
	var some := Profile.games.filter(func(g): return mode == "" or g.mode == mode)
	if some.is_empty(): _empty(l, "Nothing yet. Every match you finish is written down here."); return
	for g in some.slice(0, 60):
		var tint := WON if g.won else LOST; var r := _line(l, tint); r.add_child(_face(g.hero, 58, tint.darkened(0.2)))
		_cell(r, 160, [[("Victory" if g.won else ("Left" if g.get("left", false) else "Defeat")) + "  %d - %d" % [g.score[0], g.score[1]], 20, tint, Look.bold], [Heroes.DATA[g.hero].name, 17, Look.CREAM], ["MVP" if g.mvp else "", 14, Look.GOLD, Look.bold]])
		_cell(r, 190, [[Profile.MODES[g.mode], 17, Look.CREAM], [MapData.ALL[g.map].name if MapData.ALL.has(g.map) else "", 16, Look.DIM], ["%s  ·  %d min" % [Profile.ago(g.at), maxi(1, roundi(g.secs / 60.0))], 15, Look.DIM]])
		_cell(r, 180, [["%d / %d / %d" % [g.kills, g.falls, g.helps], 20, Look.CREAM, Look.bold], ["takedowns, falls, assists", 14, Look.DIM]])
		_cell(r, 130, [["%d damage" % g.dmg, 16, Look.CREAM], ["%d taken" % g.taken if g.has("taken") else "", 16, Look.DIM], ["%d healed" % g.heal, 16, Look.CREAM]])
		var both := HBoxContainer.new(); both.add_theme_constant_override("separation", 5); both.size_flags_vertical = Control.SIZE_SHRINK_CENTER; both.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END; r.add_child(both)
		for t in 2:
			if t: both.add_child(Look.label("against", 14, Look.DIM))
			for x in g.teams[t]:
				if not Heroes.DATA.has(x[0]): continue
				var f := _face(x[0], 36, View.team_of(t == 0).darkened(0.2)); both.add_child(f)
				if x[1]: f.tooltip_text += ", played by " + str(x[1])
static func _champions(_m: Node, l: Container, mode: String) -> void:
	var s := Profile.by_hero(mode); var k := s.keys().filter(func(h): return s[h].games > 0); k.sort_custom(func(a, b): return s[a].games > s[b].games or s[a].games == s[b].games and s[a].wins > s[b].wins)
	if k.is_empty(): _empty(l, "Nothing yet. Every champion you play is counted here."); return
	for h in k:
		var x: Dictionary = s[h]; var q := Profile.rate(x); var tint := WON if q >= 50 else LOST; var r := _line(l, Heroes.DATA[h].color); r.add_child(_face(h, 52)); var n: float = x.games
		_cell(r, 170, [[Heroes.DATA[h].name, 20, Look.CREAM, Look.bold], [Heroes.DATA[h].role, 15, Look.ROLE_COL[Heroes.DATA[h].role]]])
		_cell(r, 110, [["%d%% won" % q, 20, tint, Look.bold], ["%d of %d" % [x.wins, n], 15, Look.DIM]])
		var bar := ProgressBar.new(); bar.custom_minimum_size = Vector2(170, 12); bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER; bar.show_percentage = false; bar.value = q; bar.add_theme_stylebox_override("background", Look.box(Color(0.06, 0.07, 0.11), Color.TRANSPARENT, 0, 0)); bar.add_theme_stylebox_override("fill", Look.box(tint.darkened(0.1), Color.TRANSPARENT, 0, 0)); r.add_child(bar)
		_cell(r, 170, [["%.1f / %.1f / %.1f" % [x.kills / n, x.falls / n, x.helps / n], 18, Look.CREAM, Look.bold], ["takedowns, falls, assists", 14, Look.DIM]])
		_cell(r, 150, [["%d damage" % (x.dmg / n), 16, Look.CREAM], ["%d healed a match" % (x.heal / n), 16, Look.CREAM]])
		_cell(r, 100, [["%d MVP" % x.mvp, 17, Look.GOLD if x.mvp else Look.DIM]])
