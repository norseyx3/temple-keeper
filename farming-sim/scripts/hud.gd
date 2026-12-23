class_name Hud
extends Control
## Everything drawn flat on the screen: clock, bag, panels and messages.

var main: Main
var clock := Look.label("", 20)
var date := Look.heading("", 22)
var purse := Look.label("", 20, Look.GOLD)
var sky_line := Look.label("", 15, Look.DIM)
var energy := ProgressBar.new()
var energy_text := Look.label("", 15)
var bar := Look.row(5)
var held_name := Look.label("", 18)
var task_box := PanelContainer.new()
var task_title := Look.label("", 18, Look.GOLD)
var task_help := Look.label("", 15, Look.DIM, 270)
var toasts := Look.col(4)
var panel: Control = null
var _on_close := Callable()
var black := ColorRect.new()
var _pick := -1          # bag slot picked up for moving
var _hover_tip := Look.label("", 16)
var _minute := -1

func _ready() -> void:
	theme = Look.theme()
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_corner()
	_bottom()
	_task_card()
	toasts.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	toasts.position = Vector2(-300, -230)
	toasts.custom_minimum_size = Vector2(600, 90)
	toasts.alignment = BoxContainer.ALIGNMENT_END
	toasts.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(toasts)
	_hover_tip.add_theme_constant_override("outline_size", 6)
	_hover_tip.add_theme_color_override("font_outline_color", Color("120f1a"))
	add_child(_hover_tip)
	black.color = Color("0b0914")
	black.set_anchors_preset(PRESET_FULL_RECT)
	black.mouse_filter = MOUSE_FILTER_IGNORE
	black.z_index = 50
	add_child(black)
	create_tween().tween_property(black, "color:a", 0.0, .8)
	refresh()

func s() -> State: return main.s
func is_open() -> bool: return panel != null or black.color.a > .5

func _corner() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.BG, .88), Color("8a7440"), 8, 2, 12))
	p.position = Vector2(14, 14)
	add_child(p)
	var v := Look.col(2)
	v.custom_minimum_size.x = 230
	p.add_child(v)
	v.add_child(date)
	var r := Look.row(18)
	r.add_child(clock); r.add_child(purse)
	v.add_child(r)
	v.add_child(sky_line)

func _bottom() -> void:
	var v := Look.col(6)
	v.alignment = BoxContainer.ALIGNMENT_END
	v.mouse_filter = MOUSE_FILTER_IGNORE
	v.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	v.grow_vertical = GROW_DIRECTION_BEGIN
	v.offset_bottom = -12
	add_child(v)
	held_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	held_name.add_theme_constant_override("outline_size", 7)
	held_name.add_theme_color_override("font_outline_color", Color("120f1a"))
	v.add_child(held_name)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(bar)
	var e := Look.row(8)
	e.alignment = BoxContainer.ALIGNMENT_CENTER
	e.mouse_filter = MOUSE_FILTER_IGNORE
	energy.custom_minimum_size = Vector2(420, 14)
	energy.size_flags_vertical = SIZE_SHRINK_CENTER
	energy.show_percentage = false
	e.add_child(Look.label("Energy", 15, Look.DIM)); e.add_child(energy); e.add_child(energy_text)
	v.add_child(e)

func _task_card() -> void:
	task_box.add_theme_stylebox_override("panel", Look.box(Color(Look.BG, .88), Color("5d5570"), 8, 1, 12))
	task_box.position = Vector2(14, 128)
	add_child(task_box)
	var v := Look.col(4)
	task_box.add_child(v)
	task_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	task_title.custom_minimum_size.x = 270
	v.add_child(task_title); v.add_child(task_help)

func refresh() -> void:
	var st := s()
	date.text = "%s %d, Year %d" % [Data.SEASON_NAMES[st.season()], st.day_of_season(), st.year()]
	purse.text = "%d dr" % st.coins
	sky_line.text = "Deep fields" if st.here == "under" else {"clear": "Clear", "rain": "Rain", "storm": "Storm", "heat": "Heat", "snow": "Snow"}[st.weather]
	energy.max_value = st.max_energy()
	energy.value = st.energy
	energy_text.text = "%d" % st.energy
	energy.modulate = Color("ff8a6a") if st.energy < 20 else Color.WHITE
	task_box.visible = st.task < Data.TASKS.size()
	if task_box.visible:
		var t: Dictionary = Data.TASKS[st.task]
		task_title.text = "%s  (%d/%d)" % [t.text, mini(st.task_progress(), t.need), t.need]
		task_help.text = t.help
		task_box.reset_size()
	refresh_bar()

func refresh_bar() -> void:
	for c in bar.get_children():
		bar.remove_child(c)
		c.queue_free()
	for i in Data.HOTBAR:
		var b := _slot(i, i == main.held)
		b.pressed.connect(func(): main.select(i))
		bar.add_child(b)
	var it = s().slots[main.held]
	held_name.text = "" if it == null else Data.item_name(it.id) + (" %d/%d" % [s().water, s().jug_size()] if it.id == "jug" else "")

func _slot(i: int, lit := false, size := 54) -> Button:
	var it = s().slots[i]
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = FOCUS_NONE
	b.clip_contents = true
	var bx := Look.box(Color("332e40") if lit else Color(Look.BG, .9), Look.GOLD if lit else Color("5d5570"), 6, 2 if lit else 1)
	for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, bx)
	if it:
		var pic := Look.picture(Art.icon(it.id), size - 12)
		pic.position = Vector2(6, 6)
		b.add_child(pic)
		b.tooltip_text = Data.item_name(it.id) + "\n" + Data.describe(it.id)
		if it.n > 1: _tag(b, str(it.n), Vector2(0, size - 21), size - 5, HORIZONTAL_ALIGNMENT_RIGHT)
		if Data.quality(it.id): _tag(b, ["", "★", "★★"][Data.quality(it.id)], Vector2(4, size - 21), size, HORIZONTAL_ALIGNMENT_LEFT, Look.GOLD)
		if it.id == "jug":
			var w := ColorRect.new()
			w.color = Color("5fb8d8")
			w.mouse_filter = MOUSE_FILTER_IGNORE
			w.position = Vector2(6, size - 8)
			w.size = Vector2((size - 12) * float(s().water) / s().jug_size(), 4)
			b.add_child(w)
	if i < Data.HOTBAR: _tag(b, str((i + 1) % 10), Vector2(5, 0), 20, HORIZONTAL_ALIGNMENT_LEFT, Look.DIM, 12)
	return b

func _tag(b: Control, text: String, at: Vector2, w: float, al: int, c := Look.TEXT, size := 15) -> void:
	var l := Look.label(text, size, c)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color("120f1a"))
	l.position = at
	l.size = Vector2(w, 18)
	l.horizontal_alignment = al
	b.add_child(l)

func tick() -> void:
	var m := int(s().minute) / 10
	if m != _minute:
		_minute = m
		clock.text = s().clock()
		clock.add_theme_color_override("font_color", Color("ff9a7a") if s().minute >= 24 * 60 else Look.TEXT)
		if s().minute >= 24 * 60 and m == 144 and s().rank("dionysus") < 3: toast("It's midnight. You'll drop where you stand at 02:00.")
	_tip()

func _tip() -> void:
	## A line about whatever the mouse is over.
	var t := ""
	if not is_open() and s().map().inside(main.hover):
		var c := main.hover
		var th := main.thing_at(c)
		var so = s().map().soil.get(c)
		if th: t = {"house": "Your house: sleep", "hermes": "Hermes: buy and sell", "gate": "The Gate" + ("" if s().gate_open() or s().here == "under" else " (shut)"), "altar": ""}[th.t]
		if th and th.t == "altar": t = "Altar of " + Data.GODS[th.god].name
		elif so and so.crop:
			var crop: Dictionary = Data.CROPS[so.crop]
			t = crop.name + (": withered" if so.dead else ": ripe" if s().crop_ripe(so) else ": %d of %d days%s" % [so.age, crop.days, "" if so.wet else ", needs water"])
	_hover_tip.text = t
	if t:
		_hover_tip.reset_size()
		_hover_tip.position = get_local_mouse_position() + Vector2(20, 14)


# ---------- messages ----------

func toast(text: String) -> void:
	for c in toasts.get_children():
		if c.has_meta("t") and c.get_meta("t") == text: return
	while toasts.get_child_count() > 3:
		var old := toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	var l := Look.label(text, 20)
	l.set_meta("t", text)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color("120f1a"))
	toasts.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(2.6)
	tw.tween_property(l, "modulate:a", 0.0, .6)
	tw.tween_callback(l.queue_free)

func got(id: String, n: int, at: Vector3) -> void:
	## The picked crop hops up out of the ground.
	var r := Look.row(4)
	r.add_child(Look.picture(Art.icon(id), 36))
	var l := Look.label("%s%s" % ["" if n == 1 else "x%d " % n, ["", "Fine", "Divine"][Data.quality(id)]], 20, Look.GOLD if Data.quality(id) else Look.TEXT)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color("120f1a"))
	r.add_child(l)
	r.position = main.cam.unproject_position(at + Vector3(0, .8, 0)) - Vector2(18, 18)
	add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "position:y", r.position.y - 56, .7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(r, "modulate:a", 0.0, .3).set_delay(.45)
	tw.tween_callback(r.queue_free)

func banner(text: String) -> void:
	var l := Look.heading(text, 52)
	l.add_theme_constant_override("outline_size", 12)
	l.add_theme_color_override("font_outline_color", Color("120f1a"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	l.offset_top = 150
	add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)

func task_done(t: Dictionary) -> void:
	var gifts := PackedStringArray()
	if t.get("coins", 0): gifts.append("%d drachmas" % t.coins)
	for id in t.get("gift", {}): gifts.append("%d %s" % [t.gift[id], Data.item_name(id)])
	toast("Done: %s%s" % [t.text, ".  You receive " + " and ".join(gifts) + "." if gifts else "."])
	if s().won and t.test == "gods_full": _won.call_deferred()

func fade(mid: Callable) -> void:
	var tw := create_tween()
	tw.tween_property(black, "color:a", 1.0, .35)
	tw.tween_callback(mid)
	tw.tween_property(black, "color:a", 0.0, .5)


# ---------- panels ----------

func open(title: String, w: int, on_close := Callable()) -> VBoxContainer:
	close(true)
	_on_close = on_close
	var c := CenterContainer.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.z_index = 10
	var p := PanelContainer.new()
	p.custom_minimum_size.x = w
	c.add_child(p)
	var v := Look.col(10)
	p.add_child(v)
	var top := Look.row()
	var h := Look.heading(title, 30)
	h.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(h)
	top.add_child(Look.button("Close", close))
	v.add_child(top)
	panel = c
	add_child(c)
	return v

func close(silent := false) -> void:
	if panel == null: return
	panel.queue_free()
	remove_child(panel)
	panel = null
	_pick = -1
	var f := _on_close
	_on_close = Callable()
	if not silent and f.is_valid(): f.call()
	refresh()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or black.color.a > .5: return
	match e.physical_keycode:
		KEY_ESCAPE:
			if panel: close()
			else: open_menu()
		KEY_TAB, KEY_I:
			if panel: close()
			else: open_bag()
		KEY_B:
			if panel: close()
			else: open_almanac()
		KEY_G:
			if panel: close()
			else: open_gods()
		KEY_F1:
			if panel: close()
			else: open_help()
		_: return
	get_viewport().set_input_as_handled()

func bag_grid(on_click: Callable, lit := -1) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 10
	for i in Data.SLOTS:
		var b := _slot(i, i == lit)
		b.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
				on_click.call(i, e.button_index == MOUSE_BUTTON_RIGHT))
		g.add_child(b)
	return g

func open_bag(pick := -1) -> void:
	var v := open("Bag", 640)
	_pick = pick
	v.add_child(Look.label("Click an item, then a place to move it. The top row is your hotbar. Right-click food to eat it.", 15, Look.DIM, 600))
	v.add_child(bag_grid(func(i, right):
		if right:
			var r := s().eat(i)
			if r.msg: toast(r.msg)
			if r.sfx: Sfx.play(r.sfx)
			open_bag()
		elif _pick < 0:
			if s().slots[i]: open_bag(i)
		else:
			if _pick != i: s().swap(_pick, i)
			open_bag()
			main.select(main.held), pick))
	var r := Look.row()
	for b in [["Almanac (B)", open_almanac], ["Gods (G)", open_gods], ["Help (F1)", open_help]]: r.add_child(Look.button(b[0], b[1]))
	v.add_child(r)

func ask_sleep() -> void:
	var v := open("Home", 460)
	var late := s().minute > 24 * 60
	v.add_child(Look.label("Sleep until morning?" + (" It's past midnight, so you'll wake a little tired." if late else ""), 18, Look.TEXT, 420))
	v.add_child(Look.label("Tomorrow: " + ("snow" if s().season() == 3 else {"clear": "clear skies", "rain": "rain", "storm": "a storm", "heat": "heat", "snow": "snow"}[s().tomorrow]) + "." if s().day_of_season() < Data.SEASON_DAYS else "The season turns tonight. Crops that don't belong to the next one will wither.", 16, Look.DIM, 420))
	var r := Look.row()
	r.add_child(Look.button("Sleep", func():
		close()
		main.sleep_now(), 200))
	r.add_child(Look.button("Not yet", close, 200))
	v.add_child(r)

func open_hermes() -> void:
	var v := open("Hermes, at the Crossroads", 980)
	v.add_child(Look.label("\"Seeds, bread, no refunds. Leave what you've grown in the chest and I'll carry it to market tonight.\"", 16, Look.DIM, 900))
	var cols := Look.row(22)
	v.add_child(cols)
	var buy := Look.col(5)
	buy.custom_minimum_size.x = 400
	cols.add_child(buy)
	buy.add_child(Look.label("Buy    (you have %d dr)" % s().coins, 18, Look.GOLD))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(400, 440)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	buy.add_child(sc)
	var list := Look.col(5)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	sc.add_child(list)
	for it in s().shop():
		var r := Look.row(8)
		var pic := Look.picture(Art.icon(it.id), 38)
		r.add_child(pic)
		var n := Look.label(Data.item_name(it.id).trim_suffix(" Seeds"), 16)
		n.size_flags_horizontal = SIZE_EXPAND_FILL
		n.mouse_filter = MOUSE_FILTER_PASS
		n.tooltip_text = Data.describe(it.id)
		r.add_child(n)
		r.add_child(Look.label("%d" % it.price, 16, Look.GOLD))
		for k in [1, 5]:
			var b := Look.button("+%d" % k, func():
				var res := s().buy(it.id, it.price, k)
				if res.msg: toast(res.msg)
				Sfx.play(res.sfx)
				var keep := sc.scroll_vertical
				open_hermes()
				_scroll_to(keep), 48)
			b.disabled = s().coins < it.price
			b.tooltip_text = Data.describe(it.id)
			r.add_child(b)
		list.add_child(r)
	sc.name = "shop"
	sc.set_meta("shop", true)
	var sell := Look.col(6)
	cols.add_child(sell)
	sell.add_child(Look.label("Sell: click to put a stack in the chest, right-click for one", 16, Look.GOLD))
	var g := bag_grid(func(i, right):
		var res := s().ship(i, 1 if right else 9999)
		if res.msg: toast(res.msg)
		Sfx.play(res.sfx)
		open_hermes())
	g.columns = 8
	sell.add_child(g)
	sell.add_child(Look.label("In the chest: %d drachmas in the morning" % s().chest_value(), 18, Look.GOLD))
	var inside := HFlowContainer.new()
	inside.custom_minimum_size = Vector2(460, 80)
	for c in s().chest:
		inside.add_child(Look.picture(Art.icon(c.id), 32))
		inside.add_child(Look.label("%d" % c.n, 15))
	sell.add_child(inside)
	var back := Look.button("Take the last one back", func():
		s().unship()
		open_hermes())
	back.disabled = s().chest.is_empty()
	sell.add_child(back)

func _scroll_to(y: int) -> void:
	await get_tree().process_frame
	if panel:
		for n in panel.find_children("*", "ScrollContainer", true, false): n.scroll_vertical = y

func god_card(g: String, w: int) -> VBoxContainer:
	var d: Dictionary = Data.GODS[g]
	var v := Look.col(5)
	var pts: int = s().favour[g]
	var rk := s().rank(g)
	var next: int = Data.RANKS[mini(rk, 2)]
	var pb := ProgressBar.new()
	pb.max_value = next
	pb.value = pts
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(w, 14)
	pb.add_theme_stylebox_override("fill", Look.box(Color(d.color), Color(d.color), 5, 0))
	v.add_child(Look.label("Favour %d%s" % [pts, " / %d" % next if rk < 3 else ", complete"], 16, Color(d.color)))
	v.add_child(pb)
	for i in 3: v.add_child(Look.label(("✓ " if rk > i else "%d: " % Data.RANKS[i]) + d.ranks[i], 15, Look.TEXT if rk > i else Look.DIM, w))
	return v

func open_altar(g: String) -> void:
	var d: Dictionary = Data.GODS[g]
	var v := open(d.name, 720)
	v.add_child(Look.label("\"%s\"" % d.hello, 17, Look.DIM, 670))
	v.add_child(god_card(g, 670))
	v.add_child(Look.label("In a feud with %s, who loses a little when you give here." % Data.GODS[d.rival].name, 15, Look.DIM, 670))
	if g == "zeus" and s().rank("zeus") >= 3:
		v.add_child(Look.button("Pray for rain tomorrow", func():
			var r := s().pray_for_rain()
			toast(r.msg)
			Sfx.play(r.sfx)
			close()))
	if s().offered_today.has(g):
		v.add_child(Look.label("The fire is burning. Come back tomorrow.", 18, Look.GOLD))
		return
	v.add_child(Look.label("Offer one thing. The first time a god gets something, it counts three times.", 17, Look.GOLD, 670))
	var grid := HFlowContainer.new()
	grid.custom_minimum_size = Vector2(670, 60)
	var any := false
	for i in s().slots.size():
		var it = s().slots[i]
		if it == null: continue
		var b := Data.base(it.id)
		if Data.TOOLS.has(b) or Data.is_seed(it.id) or b == "ash": continue
		any = true
		var c := Look.col(0)
		var bt := _slot(i)
		bt.pressed.connect(func(): _give(g, i))
		c.add_child(bt)
		var val := s().offer_value(g, it.id)
		var seen: bool = s().known.has(g + "/" + b)
		var l := Look.label("?" if not seen else "%+d" % val, 15, Look.DIM if not seen else Color("ff8a6a") if val < 0 else Look.GOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		grid.add_child(c)
	v.add_child(grid if any else Look.label("You have nothing to offer. Grow something first.", 16, Look.DIM))

func _give(g: String, i: int) -> void:
	var r := s().offer(g, i)
	Sfx.play(r.sfx)
	toast(r.msg)
	if not r.ok: return
	close()
	if r.ranked:
		banner("A blessing of %s" % Data.GODS[g].name.get_slice(" ", 0))
		toast(Data.GODS[g].ranks[s().rank(g) - 1])
		for c in s().map().obj:
			if s().map().obj[c].get("god", "") == g: main.world.redo_object(c)
	main.world.refresh()
	main._tasks()
	refresh()

func open_gods() -> void:
	var v := open("The Six", 1060)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 16)
	v.add_child(g)
	for k in Data.GOD_ORDER:
		var c := Look.col(4)
		c.add_child(Look.heading(Data.GODS[k].name, 19, Color(Data.GODS[k].color)))
		c.add_child(god_card(k, 320))
		var likes := PackedStringArray()
		for it in Data.GODS[k].loves: likes.append(Data.item_name(it) if s().known.has(k + "/" + it) else "?")
		c.add_child(Look.label("Loves: " + ", ".join(likes), 15, Look.TEXT, 320))
		g.add_child(c)

func open_almanac(page := -1) -> void:
	if page < 0: page = 4 if s().here == "under" else s().season()
	var v := open("Almanac", 900)
	var tabs := Look.row(6)
	for i in 5:
		var b := Look.button((Data.SEASON_NAMES + ["Deep fields"])[i], open_almanac.bind(i))
		b.disabled = i == page
		tabs.add_child(b)
	v.add_child(tabs)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(850, 500)
	v.add_child(sc)
	var list := Look.col(12)
	sc.add_child(list)
	if page == 3: list.add_child(Look.label("Nothing grows above in winter. Go through the Gate: the deep fields grow at full speed while Persephone is home.", 17, Look.TEXT, 800))
	for k in Data.CROPS:
		var c: Dictionary = Data.CROPS[k]
		if (page == 4) != (c.where == "under") or (page < 4 and not c.seasons.has(page)): continue
		var r := Look.row(14)
		r.add_child(Look.picture(Art.icon(k), 52))
		var t := Look.col(1)
		t.add_child(Look.label("%s    seed %d, sells for %s, %d days%s" % [c.name, c.seed, c.price if c.price else "nothing", c.days, ", then every %d" % c.regrow if c.regrow else ""], 17, Look.GOLD))
		if c.has("rule"): t.add_child(Look.label(c.rule, 16, Look.TEXT, 740))
		t.add_child(Look.label(c.myth, 15, Look.DIM, 740))
		r.add_child(t)
		list.add_child(r)

func open_help() -> void:
	var v := open("How to farm", 700)
	for l in [["Move", "WASD, or right-click the ground"], ["Work", "Left-click, or hold and drag to paint many tiles"], ["Stop", "Right-click, or just walk"], ["Choose an item", "1 to 0, or the mouse wheel"],
		["Open things", "Click them, or F when close"], ["Eat", "Hold food and right-click or press F"], ["Turn the view", "Q and E"], ["Zoom", "Shift + wheel, or + and -"], ["Bag, Almanac, Gods", "Tab, B, G"], ["Menu", "Esc"]]:
		var r := Look.row()
		r.add_child(Look.label(l[0], 17, Look.GOLD, 190))
		r.add_child(Look.label(l[1], 17, Look.TEXT, 450))
		v.add_child(r)
	v.add_child(Look.label("Time stands still while a panel is open. The farm is saved every night and when you leave.", 16, Look.DIM, 660))

func open_menu() -> void:
	var v := open("Rest a while", 460)
	for o in [["Sound", "sound", 0.0, 1.0], ["Music", "music", 0.0, 1.0], ["Speed of the day", "day_speed", .4, 1.6]]:
		var r := Look.row()
		r.add_child(Look.label(o[0], 17, Look.TEXT, 160))
		var sl := HSlider.new()
		sl.min_value = o[2]; sl.max_value = o[3]; sl.step = .1
		sl.value = {"sound": Prefs.sound, "music": Prefs.music, "day_speed": Prefs.day_speed}[o[1]]
		sl.custom_minimum_size = Vector2(230, 26)
		sl.value_changed.connect(func(x):
			match o[1]:
				"sound": Prefs.sound = x
				"music": Prefs.music = x
				"day_speed": Prefs.day_speed = x
			Prefs.store())
		r.add_child(sl)
		v.add_child(r)
	v.add_child(Look.button("Full screen: " + ("on" if Prefs.fullscreen else "off"), func():
		Prefs.fullscreen = not Prefs.fullscreen
		Prefs.store()
		open_menu()))
	v.add_child(Look.button("Help", open_help))
	v.add_child(Look.button("Save and go to title", func():
		Prefs.save_game(s())
		get_tree().change_scene_to_file("res://title.tscn")))

func morning(r: Dictionary) -> void:
	var v := open("%s %d" % [Data.SEASON_NAMES[s().season()], s().day_of_season()], 620)
	for l in r.lines: v.add_child(Look.label(l, 17, Look.TEXT, 570))
	if r.sold:
		v.add_child(Look.label("Hermes sold:", 18, Look.GOLD))
		var tot := {}
		for x in r.sold:
			if not tot.has(x.id): tot[x.id] = [0, 0]
			tot[x.id][0] += x.n
			tot[x.id][1] += x.value
		for id in tot:
			var h := Look.row(8)
			h.add_child(Look.picture(Art.icon(id), 30))
			var n := Look.label("%d %s" % [tot[id][0], Data.item_name(id)], 16)
			n.size_flags_horizontal = SIZE_EXPAND_FILL
			h.add_child(n)
			h.add_child(Look.label("%d" % tot[id][1], 16, Look.GOLD))
			v.add_child(h)
		v.add_child(Look.label("Total: %d drachmas" % r.earned, 18, Look.GOLD))
	v.add_child(Look.button("Get up", close))
	if s().season() != r.from: banner(Data.SEASON_NAMES[s().season()])

func _won() -> void:
	var v := open("First Fruits", 680)
	v.add_child(Look.label("Six fires burn at once. Demeter and Hades stand on the same marble and do not argue. Zeus says it was his idea.\n\nPersephone sits down on the edge of your field, takes the first thing you ever grew, and eats it.\n\n\"This one,\" she says, \"can stay.\"\n\nThe farm is yours for as long as you want it.", 19, Look.TEXT, 630))
