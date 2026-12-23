class_name UI
extends CanvasLayer
## Everything on the glass: health, talk, map, satchel, menus.

const GOLD := Color("ffcf6b")
const PALE := Color("eee8ff")
const DIM := Color("a59fc4")
const PANEL := Color(0.035, 0.028, 0.075, 0.93)

var main: Node
var board: Control          # draws the interface
var glowb: Control          # and its glowing parts
var veil: ColorRect
var title_font: Font
var text_font: Font
var bold_font: FontVariation

var mode := "play"          # title, play, talk, tablet, found, map, satchel, pause, options, credits
var t := 0.0
var mode_t := 0.0
var hurt_flash := 0.0
var white := 0.0
var boss: Foe
var speaker := ""
var pick := 0
var back_to := "title"
var pad := false            # last input came from a gamepad

var lines: Array = []
var line_i := 0
var shown := 0.0
var on_done := Callable()
var talk_name := ""
var talk_text := ""
var card := {}
var small := ""
var small_t := 0.0
var region := ""
var region_t := 0.0
var boss_name := ""
var boss_sub := ""
var boss_t := 0.0
var shown_obols := 0.0
var shown_mem := 0.0
var hot: Array = []          # clickable rows: [Rect2, index]


func _ready() -> void:
	layer = 20
	title_font = load("res://fonts/CinzelDecorative-Bold.ttf")
	text_font = load("res://fonts/InterTight.ttf")
	bold_font = FontVariation.new()
	bold_font.base_font = text_font
	bold_font.variation_opentype = {"wght": 650}
	veil = ColorRect.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/vignette.gdshader")
	veil.material = m
	add_child(veil)
	board = Control.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_paint)
	add_child(board)
	glowb = Control.new()
	glowb.set_anchors_preset(Control.PRESET_FULL_RECT)
	glowb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gm := CanvasItemMaterial.new()
	gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glowb.material = gm
	glowb.draw.connect(_paint_glow)
	add_child(glowb)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F5:
		main.reload_art()
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		pad = true
	elif e is InputEventKey or e is InputEventMouseButton:
		pad = false
	if e is InputEventMouseMotion:
		for h: Array in hot:
			if (h[0] as Rect2).has_point(e.position) and pick != h[1]:
				pick = h[1]
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for h: Array in hot:
			if (h[0] as Rect2).has_point(e.position):
				pick = h[1]
				_choose()
				return


func paused() -> bool:
	return mode in ["map", "shop", "songs", "ending", "satchel", "pause", "options", "found", "tablet", "credits"] and main.playing


func talking() -> bool:
	return mode == "talk"


func lines_up() -> bool:
	return mode != "play"


var map_at := Vector2.ZERO     # what the map is centred on
var rumour := ""             # the last one bought


func set_mode(m: String) -> void:
	rumour = ""
	mode = m
	mode_t = 0.0
	pick = 0
	hot.clear()


func open_title() -> void:
	set_mode("title")


# ---- What the game asks for --------------------------------------------------

func talk(who: String, script: Array, done: Callable) -> void:
	lines = script
	line_i = -1
	on_done = done
	talk_name = who
	talk_up = main.room_id == "thin" or main.player.m.pos.y - main._cam_goal().y + 360.0 > 505.0
	set_mode("talk")
	_next_line()


func _next_line() -> void:
	line_i += 1
	while line_i < lines.size() and String(lines[line_i]).begins_with("!"):
		var cmd := String(lines[line_i]).substr(1).split(" ")
		match cmd[0]:
			"flag": G.set_flag(cmd[1])
			"map":
				G.has_map = true
				say_small("Press [map] to open the map")
			"gone":           # they leave as soon as you stop talking
				var o: Prop = null
				for q: Prop in main.props:
					if q.arg == cmd[1]: o = q
				var then_ := on_done
				on_done = func() -> void:
					then_.call()
					if is_instance_valid(o):
						o.gone = true
						main.fx.dust(o.pos, 14, main.pal.rim)
						Sfx.play("dash", 0.7, 0.6)
			"end":
				on_done = func() -> void: main.finale()
			"charm":
				var cid := cmd[1]
				var then := on_done
				on_done = func() -> void:
					then.call()
					main.gain_charm(cid)
			"power":
				var id := cmd[1]
				var after := on_done
				on_done = func() -> void:
					after.call()
					main.gain_power(id)
		line_i += 1
	if line_i >= lines.size():
		speaker = ""
		set_mode("play")
		G.save_game()
		on_done.call()
		return
	var s := String(lines[line_i])
	var cut := s.find(": ")
	talk_name = s.substr(0, cut)
	talk_text = keys(s.substr(cut + 2))
	speaker = ""
	for id: String in Story.NAMES:
		if Story.NAMES[id] == talk_name:
			speaker = id
	shown = 0.0


func tablet(text: String, src: String, done: Callable) -> void:
	card = {"text": keys(text), "src": src}
	on_done = done
	set_mode("tablet")
	Sfx.play("page", 0.6)


func found(name_: String, text: String, how: String, icon: String, done: Callable) -> void:
	card = {"name": name_, "text": text, "how": keys(how), "icon": icon}
	on_done = done
	set_mode("found")


func say_small(s: String) -> void:
	small = keys(s)
	small_t = 3.6


func region_card(s: String) -> void:
	region = s
	region_t = 4.2


func boss_card(a: String, b: String) -> void:
	boss_name = a
	boss_sub = b
	boss_t = 3.0


## Swaps [jump] and friends for the key or button that does it.
func keys(s: String) -> String:
	const PADS := {"left": "Left", "right": "Right", "up": "Up", "down": "Down", "jump": "A", "attack": "X", "dash": "RT", "focus": "B", "map": "Back", "satchel": "Y"}
	for a: String in PADS:
		if s.contains("[" + a + "]"):
			var n: String = PADS[a]
			if not pad:
				for e in InputMap.action_get_events(a):
					if e is InputEventKey:
						n = OS.get_keycode_string(e.physical_keycode)
						break
			s = s.replace("[" + a + "]", n)
	return s


# ---- Input -------------------------------------------------------------------

func _hit(a: String) -> bool:
	return Input.is_action_just_pressed(a)


func tick(dt: float) -> void:
	t += dt
	mode_t += dt
	hurt_flash = maxf(0.0, hurt_flash - dt * 1.8)
	white = maxf(0.0, white - dt * 1.4)
	if mode in ["play", "satchel", "shop"]:
		small_t = maxf(0.0, small_t - dt)
	region_t = maxf(0.0, region_t - dt)
	boss_t = maxf(0.0, boss_t - dt)
	shown_obols = move_toward(shown_obols, G.obols, dt * maxf(20.0, absf(G.obols - shown_obols) * 4.0))
	shown_mem = lerpf(shown_mem, G.memory, minf(1.0, dt * 9.0))
	var low := 0.35 if G.hp == 1 and main.playing else 0.0
	(veil.material as ShaderMaterial).set_shader_parameter("hurt", maxf(hurt_flash if G.settings.flash else hurt_flash * 0.4, low * (0.7 + 0.3 * sin(t * 4))))
	if mode_t > 0.12:
		_controls(dt)
	board.queue_redraw()
	glowb.queue_redraw()


func _controls(dt: float) -> void:
	match mode:
		"play":
			if not main.playing or main.busy or main.player.dead:
				return
			if _hit("pause"):
				set_mode("pause")
				Sfx.play("page", 0.5)
			elif _hit("map"):
				if G.has_map:
					set_mode("map")
					pick = maxi(0, main.benches().find(main.room_id))
					Sfx.play("page", 0.6)
				else:
					say_small("You don't have a map yet")
			elif _hit("satchel"):
				set_mode("satchel")
				Sfx.play("page", 0.6)
		"talk":
			var before := int(shown)
			shown += dt * 46.0
			if int(shown) != before and int(shown) < talk_text.length() and int(shown) % 3 == 0:
				Sfx.play("blip", 0.22, _voice(), 0.08)
			if _hit("yes") or _hit("attack") or _hit("jump") or _hit("up"):
				if shown < talk_text.length():
					shown = 9999.0
				else:
					_next_line()
		"tablet", "found":
			if mode_t > (0.35 if mode == "tablet" else 0.9) and (_hit("yes") or _hit("attack") or _hit("jump") or _hit("pause") or _hit("up")):
				set_mode("play")
				on_done.call()
		"map":
			var there: Array[String] = main.benches()
			if main.player.resting and there.size() > 1:
				if _hit("right") or _hit("down"): _move(1, there.size())
				if _hit("left") or _hit("up"): _move(-1, there.size())
				if _hit("yes") or _hit("jump") or _hit("attack"):
					set_mode("play")
					main.travel(there[clampi(pick, 0, there.size() - 1)])
					return
			if _hit("map") or _hit("pause"):
				set_mode("play")
		"songs":
			var n: int = main.songs().size()
			if _hit("down"): _move(1, n)
			if _hit("up"): _move(-1, n)
			if mode_t > 0.3 and (_hit("yes") or _hit("attack") or _hit("jump")): _choose()
			if _hit("pause"):
				set_mode("play")
				main.player.locked = false
		"shop":
			var n := _wares().size()
			if _hit("down"): _move(1, n)
			if _hit("up"): _move(-1, n)
			if mode_t > 0.3 and (_hit("yes") or _hit("attack") or _hit("jump")): _buy()
			if _hit("pause") or _hit("satchel"):
				set_mode("play")
				main.player.locked = false
		"satchel":
			var n := G.charms.size()
			if n > 0:
				if _hit("right"): _move(1, n)
				if _hit("left"): _move(-1, n)
				if _hit("down"): _move(8, n)
				if _hit("up"): _move(-8, n)
				if _hit("yes") or _hit("attack"): _choose()
			if _hit("satchel") or _hit("pause"):
				set_mode("play")
		"title", "pause", "options":
			var n := _rows().size()
			if _hit("down"): _move(1, n)
			if _hit("up"): _move(-1, n)
			if mode == "options":
				if _hit("left"): _adjust(-1)
				if _hit("right"): _adjust(1)
			if _hit("yes"): _choose()
			if _hit("pause"):
				if mode == "pause": set_mode("play")
				elif mode == "options": set_mode(back_to)
		"ending":
			if mode_t > 1.6 and (_hit("yes") or _hit("jump") or _hit("attack")):
				end_page += 1
				mode_t = 0.0
				Sfx.play("page", 0.5)
				if end_page >= Story.ENDING.size() + 1:
					main.after_ending()
		"credits":
			if mode_t > 0.3 and (_hit("yes") or _hit("pause")):
				set_mode("title")


func _voice() -> float:
	return {"hyacinth": 1.12, "tiresias": 0.8, "caeneus": 0.62, "tuershen": 1.3, "xochipilli": 1.0, "sappho": 1.2, "anactoria": 1.05, "atthis": 1.35, "orpheus": 0.92, "inspector": 0.7, "apollo": 0.9, "narcissus": 1.15, "karpos": 1.2, "kalamos": 0.98, "zephyrus": 0.95, "achilles": 0.72, "patroclus": 0.66, "iphis": 0.88, "ianthe": 1.28, "hermaphroditus": 1.02, "kalais": 1.0, "macuil": 0.86, "coyote": 0.58, "asushunamir": 1.22, "thamyris": 0.88, "callisto": 0.98, "gilgamesh": 0.6, "enkidu": 0.55}.get(speaker, 1.0)


func _move(d: int, n: int) -> void:
	if n > 0:
		pick = posmod(pick + d, n) if absi(d) == 1 else clampi(pick + d, 0, n - 1)
		Sfx.play("tick", 0.4)


func _rows() -> Array:
	match mode:
		"title":
			var r := ["New game", "Options", "About", "Quit"]
			if G.has_save(): r.push_front("Continue")
			return r
		"pause": return ["Resume", "Options", "End the song"] if not main.song.is_empty() else ["Resume", "Options", "Save and quit to title"]
		"options":
			var s := G.settings
			return ["Music   %d" % roundi(s.music * 10), "Sound   %d" % roundi(s.sound * 10),
				"Screen shake   %s" % ("On" if s.shake else "Off"), "Bright hurt flash   %s" % ("On" if s.flash else "Off"),
				"Full screen   %s" % ("On" if s.full else "Off"),
				"Fights   %s" % ("Gentle" if s.gentle else "As written"), "Back"]
	return []


func _adjust(d: int) -> void:
	var s := G.settings
	match pick:
		0: s.music = clampf(s.music + d * 0.1, 0, 1)
		1: s.sound = clampf(s.sound + d * 0.1, 0, 1)
		2: s.shake = not s.shake
		3: s.flash = not s.flash
		5: s.gentle = not s.gentle
		4:
			s.full = not s.full
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if s.full else DisplayServer.WINDOW_MODE_WINDOWED)
	Sfx.refresh_volume()
	Sfx.play("tick", 0.6)
	G.save_settings()


func _choose() -> void:
	if mode == "shop":
		_buy()
		return
	if mode == "songs":
		var list: Array = main.songs()
		var ids: Array = list[clampi(pick, 0, list.size() - 1)][2]
		set_mode("play")
		main.start_song(ids)
		return
	if mode == "satchel":
		_toggle_charm()
		return
	var rows := _rows()
	if pick >= rows.size():
		return
	Sfx.play("select", 0.6)
	if mode == "options":
		if rows[pick] == "Back": set_mode(back_to)
		else: _adjust(1)
		return
	match String(rows[pick]):
		"Continue":
			set_mode("play")
			main.start_game(true)
		"New game":
			set_mode("play")
			main.start_game(false)
		"Options":
			back_to = mode
			set_mode("options")
		"About": set_mode("credits")
		"Quit": get_tree().quit()
		"Resume": set_mode("play")
		"End the song":
			set_mode("play")
			main.end_song(false)
		"Save and quit to title":
			G.save_game()
			main.playing = false
			main.player.visible = false
			main.enter_room(G.START_ROOM, Vector2(9, 13))
			Sfx.music("title")
			open_title()


func _toggle_charm() -> void:
	if pick >= G.charms.size():
		return
	if not main.player.resting:
		say_small("Rest at a bench to change keepsakes")
		return
	var id: String = G.charms[pick]
	if id in G.worn:
		G.worn.erase(id)
		Sfx.play("tick")
	elif _used() + int(Story.CHARMS[id].cost) <= G.notches:
		G.worn.append(id)
		Sfx.play("select")
	else:
		say_small("Not enough threads to tie it on")
	G.save_game()


func _used() -> int:
	var n := 0
	for id: String in G.worn:
		n += int(Story.CHARMS[id].cost)
	return n


# ---- Drawing -----------------------------------------------------------------

func text(p: Vector2, s: String, size: int, c: Color, align := 0, w := 0.0, font: Font = null) -> void:
	if font == null: font = text_font
	var width := w
	if align == 1 and w == 0.0:
		width = 1200.0
		p.x -= 600.0
	board.draw_string(font, p, s, [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][align], width if width > 0 else -1.0, size, c)


func para(p: Vector2, s: String, size: int, c: Color, w: float, align := 0, chars := -1, font: Font = null) -> void:
	if font == null: font = text_font
	# Wrap the whole text first, so words don't jump lines while typing out
	var tp := TextParagraph.new()
	tp.width = w
	tp.alignment = HORIZONTAL_ALIGNMENT_CENTER if align == 1 else HORIZONTAL_ALIGNMENT_LEFT
	tp.add_string(s, font, size)
	var left := chars if chars >= 0 else 999999
	var y := p.y
	for i in tp.get_line_count():
		var r := tp.get_line_range(i)
		var part := s.substr(r.x, mini(r.y - r.x, left))
		left -= r.y - r.x
		text(Vector2(p.x, y + size), part.strip_edges(), size, c, align, w, font)
		y += size * 1.42
		if left <= 0: break


func panel(r: Rect2, edge := GOLD) -> void:
	var tex := Art.get_tex("ui/panel")
	if tex:
		var pic := StyleBoxTexture.new()
		pic.texture = tex
		pic.set_texture_margin_all(tex.get_width() / 4.0)       # the outer quarter is border
		board.draw_set_transform(r.position, 0.0, Vector2.ONE * 48.0 / tex.get_width())
		board.draw_style_box(pic, Rect2(Vector2.ZERO, r.size * tex.get_width() / 48.0))
		board.draw_set_transform(Vector2.ZERO)
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_corner_radius_all(10)
	sb.set_border_width_all(2)
	sb.border_color = Color(edge, 0.55)
	board.draw_style_box(sb, r)


func _paint() -> void:
	hot.clear()
	if main.playing:
		_hud()
		_prompt()
	var f: float = main.fade
	if f > 0.0 and mode != "title":
		board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.01, 0.03, f))
	if white > 0.0 and G.settings.flash:
		board.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.97, 0.9, white * 0.8))
	_cards()
	match mode:
		"title": _title()
		"talk": _talk()
		"tablet": _tablet()
		"found": _found()
		"map": _map()
		"songs": _songs()
		"shop": _shop()
		"satchel": _satchel()
		"pause", "options": _menu()
		"credits": _credits()
		"ending": _ending()


func _hud() -> void:
	if main.murk > 0.01:      # the river, up to the eyes
		var m: float = main.murk
		board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.10, 0.28, 0.36, 0.42 * m))
		for k in 5:
			var pts := PackedVector2Array()
			for i in 33:
				pts.append(Vector2(i * 40.0, 90.0 + k * 140.0 + 16.0 * sin(i * 0.5 + t * (1.0 + 0.2 * k) + k * 2.0)))
			board.draw_polyline(pts, Color(0.8, 0.96, 1.0, 0.12 * m), 3.0, true)
	# Memory: an amphora that fills
	var c := Vector2(62, 62)
	board.draw_circle(c, 33, Foe.LINE, true, -1.0, true)
	board.draw_circle(c, 30, Color("1b1636"), true, -1.0, true)
	var k := shown_mem / G.MEMORY_MAX
	if k > 0.01:
		var pts := PackedVector2Array()
		var y := lerpf(28.0, -28.0, k)
		var a0 := asin(clampf(y / 28.0, -1, 1))
		for i in 25:
			var a := a0 + (PI - 2 * a0) * i / 24.0
			pts.append(c + Vector2(cos(a), sin(a)) * 28.0)
		for i in range(1, 12):
			var f := (i / 12.0) * 2.0 - 1.0
			pts.append(c + Vector2(f * cos(a0) * 28.0, y + sin(t * 3 + f * 4) * 1.6))
		if Geometry2D.triangulate_polygon(pts).size() > 0:
			board.draw_colored_polygon(pts, Color("a884ff") if G.memory >= G.CAST_COST else Color("6d5aa8"))
	for i: int in [1, 2]:
		var y2 := c.y + 28 - 56 * i / 3.0
		var half := sqrt(28.0 * 28.0 - (y2 - c.y) * (y2 - c.y))
		board.draw_line(Vector2(c.x - half, y2), Vector2(c.x + half, y2), Color(1, 1, 1, 0.16), 1.0)
	board.draw_arc(c, 31, 0, TAU, 48, GOLD, 2.4, true)
	for i in G.max_hp:
		var p := Vector2(122 + i * 34, 52)
		if i < G.hp:
			var beat := 1.0 + (0.08 * sin(t * 6) if G.hp == 1 else 0.0)
			if not Art.icon(board, "ui/petal", p, 48 * beat): Prop.petal_icon(board, p, 0.92 * beat, Color("b28cff"))
		else:
			if not Art.icon(board, "ui/petal_empty", p, 48): Prop.petal_icon(board, p, 0.8, Color("2b2446"))
	if not Art.icon(board, "ui/obol", Vector2(116, 90), 32): Ink.blob(board, Ink.oval(Vector2(116, 90), 7, 7, 0, 16), Color("e8c66a"), Foe.LINE, 1.6)
	text(Vector2(130, 97), str(roundi(shown_obols)), 20, PALE, 0, 0.0, bold_font)


func _prompt() -> void:
	var o: Prop = main.near
	if o == null or mode != "play" or main.player.resting:
		return
	var p: Vector2 = o.pos - main.cam.position + Vector2(640, 360) + Vector2(0, -128 if o.kind == "person" else -104)
	var s := "%s   %s" % [keys("[up]"), o.prompt()]
	var w := bold_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 28
	panel(Rect2(p.x - w * 0.5, p.y - 16, w, 32), DIM)
	text(Vector2(p.x, p.y + 7), s, 18, PALE, 1, 0.0, bold_font)


func _cards() -> void:
	if region_t > 0.0 and mode == "play":
		var a := clampf(region_t, 0, 1) * clampf((4.2 - region_t) * 1.5, 0, 1)
		text(Vector2(640, 218), region, 46, Color(PALE, a), 1, 0.0, title_font)
		board.draw_line(Vector2(640 - 190 * a, 240), Vector2(640 + 190 * a, 240), Color(GOLD, a), 2.0, true)
	if boss_t > 0.0:
		var a := clampf(boss_t, 0, 1) * clampf((3.0 - boss_t) * 3.0, 0, 1)
		text(Vector2(640, 580), boss_name, 54, Color(PALE, a), 1, 0.0, title_font)
		text(Vector2(640, 616), boss_sub, 22, Color(GOLD, a), 1)
	if small_t > 0.0 and mode == "play":
		var a := clampf(small_t, 0, 1)
		text(Vector2(640, 676), small, 20, Color(PALE, a), 1)


func _title() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.38))
	var bg := Art.get_tex("ui/title_bg")
	if bg: board.draw_texture_rect(bg, Rect2(0, 0, 1280, 720), false)
	var logo := Art.get_tex("ui/logo")
	if logo: board.draw_texture_rect(logo, Rect2(240, 60, 800, 200), false)
	else: text(Vector2(640, 232), "Bloom Below", 92, PALE, 1, 0.0, title_font)
	text(Vector2(640, 280), "a story of the ones the poets called friends", 22, Color("cbb8ff"), 1)
	_list(Vector2(640, 392), 27, 46)
	text(Vector2(1156, 700), "v" + G.VERSION, 15, DIM, 2, 100.0)
	text(Vector2(24, 700), "Arrows or WASD, Enter to choose", 15, DIM)


func _list(p: Vector2, size: int, gap: float) -> void:
	var rows := _rows()
	for i in rows.size():
		var y := p.y + i * gap
		var on := i == pick
		text(Vector2(p.x, y), rows[i], size, GOLD if on else PALE, 1, 0.0, bold_font)
		var w := bold_font.get_string_size(rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if on:
			for k: int in [-1, 1]:
				Prop.petal_icon(board, Vector2(p.x + k * (w * 0.5 + 26), y - size * 0.34), 0.5, Color("b28cff"))
		hot.append([Rect2(p.x - w * 0.5 - 30, y - size, w + 60, gap - 4), i])


func _menu() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.72))
	text(Vector2(640, 190), "Options" if mode == "options" else "Paused", 52, PALE, 1, 0.0, title_font)
	_list(Vector2(640, 290), 26, 48)
	if mode == "options":
		text(Vector2(640, 620), "Left and right to change", 17, DIM, 1)
	else:
		para(Vector2(340, 520), "Move %s %s   Jump %s   Strike %s   Dash %s   Heal or throw %s   Map %s   Satchel %s" % ([keys("[left]"), keys("[right]"), keys("[jump]"), keys("[attack]"), keys("[dash]"), keys("[focus]"), keys("[map]"), keys("[satchel]")]), 17, DIM, 600, 1)


func _talk() -> void:
	# Where the words would cover the people talking, they go above
	var o := -396.0 if talk_up else 0.0
	var r := Rect2(190, 500 + o, 900, 176)
	panel(r)
	if speaker != "":
		board.draw_circle(Vector2(272, 588 + o), 62, Color("1d1740"), true, -1.0, true)
		board.draw_arc(Vector2(272, 588 + o), 62, 0, TAU, 60, GOLD, 2.0, true)
		if not Art.icon(board, "portraits/" + speaker, Vector2(272, 588 + o), 192):
			board.draw_set_transform(Vector2(270, 594 + o), 0.0, Vector2(2.35, 2.35))
			var who: Dictionary = Figure.CAST[speaker]
			if speaker == "coyote": Prop.coyote_head(board, Vector2(-5, 2))
			else: Figure.head(board, who, Vector2.ZERO, t, shown < talk_text.length())
		board.draw_set_transform(Vector2.ZERO)
	text(Vector2(364, 540 + o), talk_name, 25, GOLD, 0, 0.0, title_font)
	para(Vector2(364, 554 + o), talk_text, 21, PALE, 690, 0, int(minf(shown, 9999)))
	if shown >= talk_text.length():
		var y := 652 + o + sin(t * 5) * 3
		board.draw_colored_polygon(PackedVector2Array([Vector2(1050, y), Vector2(1066, y), Vector2(1058, y + 10)]), GOLD)


func _tablet() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.5))
	panel(Rect2(290, 250, 700, 210), Color("9fb2ff"))
	para(Vector2(340, 292), card.text, 26, PALE, 600, 1)
	if card.src != "":
		text(Vector2(640, 436), card.src, 17, Color("9fb2ff"), 1)


func _found() -> void:
	var a := clampf(mode_t * 2.0, 0, 1)
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.8 * a))
	if card.icon == "petal":
		Prop.petal_icon(board, Vector2(640, 196), 2.6, Color("c69bff"), true)
	elif card.icon == "notch":
		board.draw_arc(Vector2(626, 196), 24, 0, TAU, 40, Color("ff5a72"), 8, true)
		board.draw_arc(Vector2(654, 196), 24, 0, TAU, 40, Color("ff8a9a"), 8, true)
	elif card.icon != "":
		Prop.charm_icon(board, card.icon, Vector2(640, 196), 44, t)
	text(Vector2(640, 326), card.name, 48, Color(GOLD, a), 1, 0.0, title_font)
	para(Vector2(340, 352), card.text, 23, Color(PALE, a), 600, 1)
	para(Vector2(340, 452), card.how, 22, Color("cbb8ff"), 600, 1, -1, bold_font)
	if mode_t > 0.9:
		text(Vector2(640, 640), keys("[jump]") + " to go on", 17, Color(DIM, 0.6 + 0.4 * sin(t * 4)), 1)


func _map() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.025, 0.02, 0.06, 0.95))
	text(Vector2(640, 62), "Tiresias's Map", 34, PALE, 1, 0.0, title_font)
	var here: Dictionary = World.rooms[main.room_id]
	var s := 6.0
	# Centre on what has been seen; shrink if it doesn't fit
	var box := Rect2(here.x, here.y, here.w, here.h)
	for id: String in G.visited:
		if World.rooms.has(id):
			var r: Dictionary = World.rooms[id]
			box = box.merge(Rect2(r.x, r.y, r.w, r.h))
	# Never so small that rooms can't be told apart: past that, the map follows you
	s = maxf(2.5, minf(s, minf(1180.0 / box.size.x, 560.0 / box.size.y)))
	var focus: Vector2 = Vector2(here.x, here.y) + main.player.m.pos / Grid.T
	var stops: Array[String] = main.benches()
	if main.player.resting and stops.size() > 1:
		var b: Dictionary = World.rooms[stops[clampi(pick, 0, stops.size() - 1)]]
		focus = Vector2(b.x + b.w * 0.5, b.y + b.h * 0.5)
	for a in 2:
		var half := [590.0, 280.0][a] / s as float
		if box.size[a] <= half * 2.0: focus[a] = box.get_center()[a]
		else: focus[a] = clampf(focus[a], box.position[a] + half, box.end[a] - half)
	map_at = focus if mode_t < 0.05 else map_at.lerp(focus, 0.18)
	var off := Vector2(640, 390) - map_at * s
	for id: String in G.visited:
		if not World.rooms.has(id):
			continue
		var r: Dictionary = World.rooms[id]
		var p: Dictionary = Regions.of(r.region)
		var fill := (p.sky_low as Color).lerp(p.fog, 0.3)
		if id == main.room_id: fill = fill.lightened(0.18)
		for y: int in r.h:
			var row: String = r.rows[y]
			var x := 0
			while x < r.w:
				if row[x] in ["#", "X", "%"]:
					x += 1
					continue
				var x0 := x
				while x < r.w and not row[x] in ["#", "X", "%"]:
					x += 1
				board.draw_rect(Rect2(off + Vector2(r.x + x0, r.y + y) * s, Vector2(x - x0, 1) * s + Vector2(0.4, 0.4)), fill)
		for th: Dictionary in r.things:
			var q := off + Vector2(r.x + th.x + 0.5, r.y + th.y + 0.3) * s
			if th.k == "bench":
				board.draw_circle(q, 6, Foe.LINE, true, -1.0, true)
				board.draw_circle(q, 4.4, GOLD, true, -1.0, true)
			elif th.k == "person" and G.flag("met_" + String(th.v)):
				board.draw_circle(q, 5, Color("ff8fa3"), true, -1.0, true)
	if G.lost_obols > 0 and World.rooms.has(G.lost_room):
		var r: Dictionary = World.rooms[G.lost_room]
		var q := off + Vector2(r.x, r.y) * s + G.lost_pos / Grid.T * s
		board.draw_circle(q, 5 + sin(t * 4), Color("c69bff"), true, -1.0, true)
	var me: Vector2 = off + Vector2(here.x, here.y) * s + main.player.m.pos / Grid.T * s + Vector2(0, -3)
	board.draw_circle(me, 8.5, Foe.LINE, true, -1.0, true)
	board.draw_circle(me, 6.0 + sin(t * 5) * 0.8, PALE, true, -1.0, true)
	var there: Array[String] = main.benches()
	if main.player.resting and there.size() > 1:
		var id := there[clampi(pick, 0, there.size() - 1)]
		var r: Dictionary = World.rooms[id]
		var q: Vector2 = off + (Vector2(r.x, r.y) + main._bench_in(id) + Vector2(0.5, 0.3)) * s
		board.draw_arc(q, 13 + sin(t * 5) * 2, 0, TAU, 28, GOLD, 3.0, true)
		text(Vector2(640, 96), "Follow the roots to %s:  %s" % [r.name, "you are here" if id == main.room_id else keys("[jump]")], 19, GOLD, 1)
	var x := 380.0
	for e: Array in [[GOLD, "Bench"], [Color("ff8fa3"), "Someone you know"], [Color("c69bff"), "What you dropped"], [PALE, "You"]]:
		board.draw_circle(Vector2(x, 694), 5, e[0], true, -1.0, true)
		text(Vector2(x + 13, 700), e[1], 16, DIM)
		x += 40 + text_font.get_string_size(e[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x


## What Hermaphroditus has on the tray: name, what it does, price, picture.
func _wares() -> Array:
	var out := []
	for k in 3:
		if not G.flag("bought:petal%d" % k):
			out.append(["petal%d" % k, "Torn Petal", "Three make you hardier.", [80, 140, 220][k], "petal"])
			break
	if not G.flag("bought:thread"):
		out.append(["thread", "Red Thread", "One more knot to tie a keepsake to.", 240, "notch"])
	if not "mirror" in G.charms:
		var c: Dictionary = Story.CHARMS["mirror"]
		out.append(["mirror", c.name, c.text, 160, "mirror"])
	out.append(["rumour", "A Rumour", "Where something is hidden.", 25, ""])
	return out


func _buy() -> void:
	var list := _wares()
	var w: Array = list[clampi(pick, 0, list.size() - 1)]
	if G.obols < int(w[3]):
		say_small("Not enough obols")
		Sfx.play("clink", 0.5, 0.6)
		return
	G.obols -= int(w[3])
	Sfx.play("coin", 0.8)
	Sfx.play("select")
	var id: String = w[0]
	if id == "rumour":
		rumour = main.rumour()
	elif id == "thread":
		G.set_flag("bought:thread")
		G.notches += 1
		say_small("Tied on")
	elif id == "mirror":
		G.charms.append("mirror")
		say_small("It's in your satchel")
	else:
		G.set_flag("bought:" + id)
		G.petals += 1
		say_small("%d of 3" % G.petals)
		if G.petals >= 3:
			G.petals = 0
			G.max_hp += 1
			G.hp = G.max_hp
			say_small("Three together. You have one more petal to lose")
	pick = clampi(pick, 0, _wares().size() - 1)
	G.save_game()


func _shop() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.72))
	panel(Rect2(290, 90, 700, 520))
	text(Vector2(330, 150), "The Tray", 36, GOLD, 0, 0.0, title_font)
	board.draw_circle(Vector2(864, 138), 8, GOLD, true, -1.0, true)
	text(Vector2(882, 145), str(G.obols), 22, PALE)
	var list := _wares()
	for i in list.size():
		var w: Array = list[i]
		var y := 190.0 + i * 82.0
		var r := Rect2(312, y, 656, 74)
		if i == pick: board.draw_rect(r, Color(GOLD, 0.14))
		hot.append([r, i])
		match String(w[4]):
			"petal": Prop.petal_icon(board, Vector2(350, y + 38), 1.2, Color("c69bff"), true)
			"notch":
				board.draw_arc(Vector2(344, y + 37), 11, 0, TAU, 24, Color("ff5a72"), 4, true)
				board.draw_arc(Vector2(357, y + 37), 11, 0, TAU, 24, Color("ff8a9a"), 4, true)
			"": text(Vector2(350, y + 50), "?", 36, GOLD, 1, 0.0, title_font)
			_: Prop.charm_icon(board, w[4], Vector2(350, y + 37), 21, t)
		var can := G.obols >= int(w[3])
		text(Vector2(392, y + 32), w[1], 21, PALE if can else DIM, 0, 0.0, bold_font)
		text(Vector2(392, y + 57), w[2], 16, DIM)
		text(Vector2(930, y + 44), str(w[3]), 22, GOLD if can else DIM, 1)
	if rumour != "":
		para(Vector2(330, 530), "\"" + rumour + "\"", 19, Color("cbb8ff"), 620, 1)
	text(Vector2(640, 660), small if small_t > 0.0 else keys("[jump]") + " to buy, Esc to leave", 17, PALE if small_t > 0.0 else DIM, 1)


func clock(sec: float) -> String:
	return "%d:%04.1f" % [int(sec) / 60, fmod(sec, 60.0)]


## Thamyris's list: fights already won, to be fought again.
func _songs() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.72))
	panel(Rect2(290, 60, 700, 580))
	text(Vector2(330, 118), "Songs of Your Battles", 34, GOLD, 0, 0.0, title_font)
	var list: Array = main.songs()
	for i in list.size():
		var w: Array = list[i]
		var y := 146.0 + i * 59.0
		var r := Rect2(312, y, 656, 53)
		if i == pick: board.draw_rect(r, Color(GOLD, 0.14))
		hot.append([r, i])
		text(Vector2(336, y + 24), w[0], 21, PALE, 0, 0.0, bold_font)
		text(Vector2(336, y + 45), w[1], 15, DIM)
		var best := float(G.flags.get("best:" + String(w[3]), 0.0))
		text(Vector2(900, y + 34), clock(best) if best > 0.0 else "not sung yet", 18 if best > 0.0 else 15, GOLD if best > 0.0 else DIM, 1)
	text(Vector2(640, 680), keys("[jump]") + " to begin, Esc to leave. Falling here costs you nothing.", 17, DIM, 1)


var end_page := 0
var talk_up := false


func _ending() -> void:
	var a := clampf(mode_t * 0.8, 0, 1)
	board.draw_rect(Rect2(0, 0, 1280, 720), Color("fff1d6"))
	var dark := Color("3a2358")
	# Hyacinths grow up from the bottom, more with every page
	for k in 7 + end_page * 5:
		var x := 40.0 + fposmod(k * 191.0, 1200.0)
		var tall := (60.0 + 90.0 * Ink.h(k, 4)) * (1.0 if k < 2 + end_page * 5 else a)
		board.draw_line(Vector2(x, 722), Vector2(x, 722 - tall), Color("5f9a6a"), 4.0, true)
		for i in 12:
			var f := i / 11.0
			board.draw_circle(Vector2(x + (8.0 - 4 * f) * (1 if i % 2 else -1) + 2 * sin(t * 1.5 + k), 722 - tall * (0.45 + 0.65 * f)), 6.4 - 2 * f, Color("7a5cff").lerp(Color("d49bff"), Ink.h(k, i)), true, -1.0, true)
	if end_page < Story.ENDING.size():
		var pg: Array = Story.ENDING[end_page]
		para(Vector2(290, 230), pg[0], 30, Color(dark, a), 700, 1)
		text(Vector2(640, 470), pg[1], 17, Color(dark, a * 0.65), 1)
	else:
		text(Vector2(640, 110), "Bloom Below", 54, Color(dark, a), 1, 0.0, title_font)
		var met: Array[String] = []
		for id: String in Story.NAMES:
			if id == "hyacinth" or G.flag("met_" + id):
				met.append(Story.NAMES[id])
		para(Vector2(240, 160), "with " + ", ".join(met), 23, Color(dark, a), 800, 1)
		text(Vector2(640, 420), "%d:%02d on the road, %d falls, %d keepsakes of %d" % [int(G.play_time) / 3600, int(G.play_time) / 60 % 60, G.deaths, G.charms.size(), Story.CHARMS.size()], 20, Color(dark, a), 1)
		text(Vector2(640, 462), "Game by Hya. Code, drawing and sound made with Claude, an AI.", 18, Color(dark, a * 0.8), 1)
		text(Vector2(640, 500), "The road stays open. You can go back and visit everyone.", 18, Color(dark, a * 0.8), 1)
	if mode_t > 1.6:
		text(Vector2(640, 560), keys("[jump]"), 16, Color(dark, 0.5 + 0.3 * sin(t * 4)), 1)


func _satchel() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.025, 0.02, 0.06, 0.95))
	text(Vector2(640, 72), "Satchel", 40, PALE, 1, 0.0, title_font)
	# Powers on the left
	text(Vector2(90, 140), "What you carry", 22, GOLD, 0, 0.0, bold_font)
	var y := 176.0
	for id: String in Story.POWERS:
		if G.flag("power:" + id):
			text(Vector2(90, y), Story.POWERS[id].name, 20, PALE, 0, 0.0, bold_font)
			para(Vector2(90, y + 5), keys(Story.POWERS[id].how), 16, DIM, 350)
			y += 75
	if y < 180.0:
		para(Vector2(90, 156), "A bronze discus, and a wound that glows when it rains.", 18, DIM, 340)
	text(Vector2(90, 640), "Torn petals   %d of 3" % G.petals, 18, PALE)
	text(Vector2(90, 666), "Time   %d:%02d" % [int(G.play_time) / 3600, int(G.play_time) / 60 % 60], 18, PALE)
	# Keepsakes on the right
	text(Vector2(520, 140), "Keepsakes", 22, GOLD, 0, 0.0, bold_font)
	for i in G.notches:
		var on := i < _used()
		board.draw_circle(Vector2(660 + i * 24, 133), 7, Color("ff5a72") if on else Color("3a2f55"), true, -1.0, true)
	if G.charms.is_empty():
		para(Vector2(520, 156), "Nothing yet. Lovers leave things behind; keep an eye out.", 18, DIM, 560)
		return
	for i in G.charms.size():
		var p := Vector2(550 + (i % 8) * 80, 204 + (i / 8) * 73)
		if i == pick:
			board.draw_circle(p, 37, Color(GOLD, 0.25), true, -1.0, true)
		Prop.charm_icon(board, G.charms[i], p, 26, t)
		if G.charms[i] in G.worn:
			board.draw_circle(p + Vector2(22, 22), 7, Color("ff5a72"), true, -1.0, true)
		hot.append([Rect2(p - Vector2(36, 36), Vector2(72, 72)), i])
	pick = clampi(pick, 0, G.charms.size() - 1)
	var c: Dictionary = Story.CHARMS[G.charms[pick]]
	panel(Rect2(510, 400, 680, 240))
	text(Vector2(536, 442), c.name, 27, GOLD, 0, 0.0, title_font)
	text(Vector2(1070, 442), "Threads   %d" % c.cost, 17, Color("ff8a9a"))
	para(Vector2(536, 456), c.text + ("  " + c.pair if c.pair != "" else ""), 19, PALE, 620)
	para(Vector2(536, 526), c.myth, 17, Color("cbb8ff"), 620)
	text(Vector2(536, 618), c.src, 15, DIM)
	if small_t > 0.0:
		text(Vector2(640, 690), small, 18, PALE, 1)
	else:
		text(Vector2(640, 690), "Rest at a bench to tie keepsakes on or off" if not main.player.resting else keys("[jump]") + " to tie on or take off", 16, DIM, 1)


func _credits() -> void:
	board.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.015, 0.05, 0.86))
	text(Vector2(640, 120), "About", 48, PALE, 1, 0.0, title_font)
	para(Vector2(290, 160), "Everyone in this game was already in the old stories. Where a stone or a keepsake quotes a myth, it says which ancient text it comes from. Where the myths disagree, we chose, and where they are silent, we made it up.", 20, PALE, 700, 1)
	para(Vector2(290, 320), "Everyone here is an adult.", 20, PALE, 700, 1)
	para(Vector2(290, 380), "Game by Hya. Code, drawing and sound made with Claude, an AI. Fonts: Cinzel Decorative and Inter Tight, under the SIL Open Font License.", 18, DIM, 700, 1)
	text(Vector2(640, 620), "Enter to go back", 17, DIM, 1)


func _paint_glow() -> void:
	if main.playing and mode == "play" and G.memory >= G.CAST_COST:
		Ink.glow(glowb, Vector2(62, 62), 62, Color(0.6, 0.45, 1.0, 0.32 + 0.08 * sin(t * 3)))
	if mode == "title":
		Ink.glow(glowb, Vector2(640, 210), 460, Color(0.5, 0.35, 0.9, 0.22 + 0.03 * sin(t)))
	if mode == "found":
		Ink.glow(glowb, Vector2(640, 210), 300, Color(1.0, 0.8, 0.5, 0.25 * clampf(mode_t, 0, 1)))
