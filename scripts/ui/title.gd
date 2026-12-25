extends Control
## Title screen: new game, continue the quicksave, pick a temple level you have reached, quit.

const VERSION := "v0.4.379"
const PROGRESS_PATH := "user://progress.json"
const MAIN_SCRIPT := preload("res://scripts/main.gd")

var _level := 1
var _level_label: Label
var _best := 1


static func best_level() -> int:
	if not FileAccess.file_exists(PROGRESS_PATH):
		return 1
	var d = JSON.parse_string(FileAccess.get_file_as_string(PROGRESS_PATH))
	if d is Dictionary:
		return maxi(1, int(d.get("best_level", 1)))
	return 1

static func record_level_reached(n: int) -> void:
	## Called on victory: the next temple becomes selectable here.
	if n <= best_level():
		return
	var f := FileAccess.open(PROGRESS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"best_level": n}))


func _ready() -> void:
	Engine.time_scale = 1.0
	Settings.ensure_loaded()
	add_child(Sfx.new())   # the menu can click, and the Sound Test can play everything
	Music.ensure(get_tree())
	UiArt.apply(get_tree())
	UiArt.apply_window_icon()
	NetSession.ensure(get_tree())
	MAIN_SCRIPT.net_watch = false
	Music.play_mood("title", true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	anchor_right = 1.0
	anchor_bottom = 1.0
	_best = best_level()
	_level = _best
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.05)
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	add_child(bg)
	var glow := ColorRect.new()   # a warm band behind the title, like torchlight
	glow.color = Color(0.35, 0.22, 0.08, 0.35)
	glow.anchor_right = 1.0
	glow.anchor_top = 0.18
	glow.anchor_bottom = 0.38
	add_child(glow)
	var bg_art := UiArt.tex("title_bg")   # Hya's own title background (v0.4.195)
	if bg_art:
		var bgr := TextureRect.new()
		bgr.name = "TitleBackground"
		bgr.texture = bg_art
		bgr.anchor_right = 1.0
		bgr.anchor_bottom = 1.0
		bgr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bgr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bgr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(bgr)
		glow.visible = false
	var box := VBoxContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.2
	box.position = Vector2(-220, 0)
	box.custom_minimum_size = Vector2(440, 0)
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var title := Label.new()
	title.text = "TEMPLE KEEPER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	UiArt.titled(title)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.0))
	title.add_theme_constant_override("outline_size", 8)
	box.add_child(title)
	var logo_art := UiArt.tex("logo")   # Hya's logo replaces the words
	if logo_art:
		var logo := TextureRect.new()
		logo.name = "Logo"
		logo.texture = logo_art
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var w := logo_art.get_width()
		var k: float = maxi(1, 440 / w) if w <= 440 else 440.0 / w   # whole pixels keep pixel art crisp
		logo.custom_minimum_size = Vector2(440, logo_art.get_height() * k)
		box.add_child(logo)
		box.move_child(logo, title.get_index())
		title.visible = false
	var sub := Label.new()
	sub.text = "Zeus's temple beneath the earth. Poseidon's tide is rising."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.8, 0.75, 0.65))
	box.add_child(sub)
	box.add_child(_spacer(30))
	var new_row := HBoxContainer.new()
	new_row.add_theme_constant_override("separation", 10)
	var new_game := _button("New game")
	new_game.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_game.pressed.connect(func(): start(1))
	new_row.add_child(new_game)
	var tut := _button("Tutorial")
	tut.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tut.tooltip_text = "Temple level 1 with a guide that walks you through the basics."
	tut.pressed.connect(func():
		start(1)
		MAIN_SCRIPT.tutorial = true)
	new_row.add_child(tut)
	box.add_child(new_row)
	var cont := _button("Continue saved game")
	cont.disabled = SaveGame.latest().is_empty()
	cont.tooltip_text = "Carries on from your last save (F5) or the autosave, whichever is newer."
	cont.pressed.connect(continue_saved)
	box.add_child(cont)
	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	var bl := Label.new()
	bl.text = "Biome"
	brow.add_child(bl)
	var bopt := OptionButton.new()
	bopt.add_item("Campaign order")
	for b in Biomes.LIST:
		bopt.add_item(Biomes.NAMES[b])
	bopt.focus_mode = Control.FOCUS_NONE
	bopt.tooltip_text = "Each temple level has its own biome. Pick one here to play any level there instead."
	bopt.selected = 0 if MAIN_SCRIPT.biome_override == "" else Biomes.LIST.find(MAIN_SCRIPT.biome_override) + 1
	bopt.item_selected.connect(func(i):
		MAIN_SCRIPT.biome_override = "" if i == 0 else Biomes.LIST[i - 1]
		_change_level(0))
	brow.add_child(bopt)
	box.add_child(brow)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var prev := _button("<")
	prev.custom_minimum_size = Vector2(50, 0)
	prev.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	prev.pressed.connect(func(): _change_level(-1))
	row.add_child(prev)
	_level_label = Label.new()
	_level_label.custom_minimum_size = Vector2(320, 0)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_level_label)
	var next := _button(">")
	next.custom_minimum_size = Vector2(50, 0)
	next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next.pressed.connect(func(): _change_level(1))
	row.add_child(next)
	var go := _button("Play")
	go.custom_minimum_size = Vector2(90, 0)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func(): start(_level))
	row.add_child(go)
	box.add_child(row)
	row.visible = _best > 1   # only once you have won a temple
	_change_level(0)
	var maps_row := HBoxContainer.new()
	maps_row.add_theme_constant_override("separation", 10)
	var rnd := _button("Random map")
	rnd.name = "RandomMap"
	rnd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rnd.tooltip_text = "A new layout every time, as tough as the temple level shown above (level 1 until you've won one)."
	var seed_box := LineEdit.new()
	seed_box.name = "SeedBox"
	seed_box.placeholder_text = "seed"
	seed_box.custom_minimum_size = Vector2(90, 0)
	seed_box.tooltip_text = "Optional: type a seed someone shared to play their random map."
	rnd.pressed.connect(func():
		var typed := seed_box.text.strip_edges()
		start(_level, int(typed) if typed.is_valid_int() and int(typed) > 0 else randi_range(1, 999999)))
	maps_row.add_child(rnd)
	maps_row.add_child(seed_box)
	var custom := _button("Custom maps")
	custom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom.pressed.connect(func():
		box.visible = false
		add_child(_custom_maps_panel(func(): box.visible = true)))
	maps_row.add_child(custom)
	var builder := _button("Map Builder")
	builder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	builder.pressed.connect(func(): get_tree().change_scene_to_file("res://editor.tscn"))
	maps_row.add_child(builder)
	box.add_child(maps_row)
	var lan := _button("LAN play (early test)")
	lan.name = "LanButton"
	lan.tooltip_text = "Host a game friends on your network can watch live, or join one. Co-op comes next."
	lan.pressed.connect(func():
		box.visible = false
		add_child(lan_panel(func(): box.visible = true)))
	box.add_child(lan)
	var opts := _button("Options")
	opts.pressed.connect(func():
		box.visible = false
		add_child(Settings.make_panel(func(): box.visible = true)))
	box.add_child(opts)
	var test := _button("Sound Test")
	test.tooltip_text = "Hear every sound and music mood, and see which ones use your own files."
	test.pressed.connect(func():
		box.visible = false
		add_child(sound_test_panel(func(): box.visible = true)))
	box.add_child(test)
	var ach := _button("Achievements  (%d / %d)" % [Achievements.count(), Achievements.LIST.size()])
	ach.name = "AchievementsButton"
	ach.pressed.connect(func():
		box.visible = false
		add_child(achievements_panel(func(): box.visible = true)))
	box.add_child(ach)
	if FileAccess.file_exists(CHANGELOG):
		var news := _button("What's new")
		news.name = "WhatsNewButton"
		news.tooltip_text = "The latest changes, from CHANGELOG.md."
		news.pressed.connect(func():
			box.visible = false
			add_child(whats_new_panel(func(): box.visible = true)))
		box.add_child(news)
	# Sound Test, Achievements and What's new share one row so the menu fits on screen.
	var extras := HBoxContainer.new()
	extras.add_theme_constant_override("separation", 10)
	var art := _button("Art check")
	art.name = "ArtCheckButton"
	art.tooltip_text = "Every art slot the game looks for, and which ones use your own files."
	art.pressed.connect(func():
		box.visible = false
		add_child(art_check_panel(func(): box.visible = true)))
	box.add_child(art)
	var chal := _button("Challenges")
	chal.name = "ChallengesButton"
	chal.tooltip_text = "The first temple with a twist: hold out, race the clock, or win with nothing."
	chal.pressed.connect(func():
		box.visible = false
		add_child(challenges_panel(func(): box.visible = true)))
	new_row.add_child(chal)   # beside New game and Tutorial, so the menu fits
	chal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var codex := _button("Codex")
	codex.name = "CodexButton"
	codex.tooltip_text = "Every follower, Tidecaller, room, trap and power, with its numbers."
	codex.pressed.connect(func():
		box.visible = false
		add_child(Codex.panel(func(): box.visible = true)))
	box.add_child(codex)
	var credits := _button("Credits")
	credits.name = "CreditsButton"
	credits.pressed.connect(func():
		box.visible = false
		add_child(credits_panel(func(): box.visible = true)))
	box.add_child(credits)
	for b in [test, art, ach, box.find_child("WhatsNewButton", false, false), codex, credits]:
		if b:
			box.remove_child(b)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_theme_font_size_override("font_size", 15)
			extras.add_child(b)
	var lan_b: Control = box.find_child("LanButton", false, false)
	if lan_b:   # Options and LAN play side by side
		var orow := HBoxContainer.new()
		orow.add_theme_constant_override("separation", 10)
		box.add_child(orow)
		box.move_child(orow, opts.get_index())
		for b in [opts, lan_b]:
			box.remove_child(b)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			orow.add_child(b)
	ach.text = "Achievements %d/%d" % [Achievements.count(), Achievements.LIST.size()]
	box.add_child(extras)
	var quit := _button("Quit")
	quit.pressed.connect(func(): get_tree().quit())
	box.add_child(quit)
	box.add_child(_spacer(30))
	var hint := Label.new()
	hint.text = "F1 in game shows the controls."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.85, 0.82, 0.74))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))   # readable over a title picture (v0.4.320)
	hint.add_theme_constant_override("outline_size", 5)
	box.add_child(hint)
	var recs := Settings.load_records()
	var parts: Array[String] = []
	for lvl in range(1, 10):
		var key := Settings.record_key(lvl)
		if recs.has(key):
			var t := int(recs[key])
			var lau := int(recs.get("laurels_" + key, 0))
			parts.append("level %d  %d:%02d%s" % [lvl, t / 60, t % 60, ("  " + "*".repeat(lau)) if lau > 0 else ""])
	if not parts.is_empty():
		var rl := Label.new()
		rl.text = "Fastest wins (%s): %s" % [Settings.DIFFICULTY_NAMES[Settings.difficulty], "    ".join(parts)]
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.add_theme_color_override("font_color", Color(0.95, 0.8, 0.45))
		rl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		rl.add_theme_constant_override("outline_size", 5)
		box.add_child(rl)
	var ver := Label.new()
	ver.text = VERSION
	ver.anchor_left = 1.0
	ver.anchor_right = 1.0
	ver.anchor_top = 1.0
	ver.anchor_bottom = 1.0
	ver.position = Vector2(-90, -34)
	ver.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	add_child(ver)

func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c

func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 22)
	b.custom_minimum_size = Vector2(0, 46)
	return b

func _change_level(d: int) -> void:
	_level = clampi(_level + d, 1, _best)
	var b: String = MAIN_SCRIPT.biome_override if MAIN_SCRIPT.biome_override != "" else Biomes.for_level(_level)
	_level_label.text = "Temple level %d: %s" % [_level, Biomes.NAMES[b]]

func start(level: int, seed_value := 0) -> void:
	MAIN_SCRIPT.level = level
	MAIN_SCRIPT.map_seed = seed_value
	MAIN_SCRIPT.tutorial = false
	MAIN_SCRIPT.custom_map = {}
	Challenges.current = ""
	get_tree().change_scene_to_file("res://main.tscn")

func start_challenge(id: String) -> void:
	start(1)
	Challenges.current = id

## One-off challenges (v0.4.266): the first temple with a twist, and your best time for each.
func challenges_panel(on_close: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "ChallengesPanel"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	panel.offset_left = -330
	panel.offset_right = 330
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "Challenges"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	outer.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	# Today's temple (v0.4.269): a random map that's the same for everyone today.
	var day := Time.get_date_dict_from_system()
	var day_seed: int = int(day["year"]) * 10000 + int(day["month"]) * 100 + int(day["day"])
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 12)
	var dcol := VBoxContainer.new()
	dcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var dn := Label.new()
	var rec := Challenges.records()
	var dkey := "day_%d" % day_seed
	dn.text = "Today's temple" + ("   (won in %d:%02d)" % [int(rec[dkey]) / 60, int(rec[dkey]) % 60] if rec.has(dkey) else "")
	dn.add_theme_font_size_override("font_size", 18)
	dn.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if rec.has(dkey) else Color(0.9, 0.88, 0.8))
	UiArt.titled(dn)
	dcol.add_child(dn)
	var dd := Label.new()
	dd.text = "A random map that's the same all day (seed %d). Share the seed and compare times with friends." % day_seed
	dd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dcol.add_child(dd)
	drow.add_child(dcol)
	var dplay := Button.new()
	dplay.text = "Play"
	dplay.custom_minimum_size = Vector2(90, 40)
	dplay.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dplay.pressed.connect(func():
		start(1, day_seed)
		Challenges.current = "day")
	drow.add_child(dplay)
	list.add_child(drow)
	for id in Challenges.LIST:
		var info: Dictionary = Challenges.LIST[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var n := Label.new()
		n.text = info["name"] + ("   (won in %d:%02d)" % [int(rec[id]) / 60, int(rec[id]) % 60] if rec.has(id) else "")
		n.add_theme_font_size_override("font_size", 18)
		n.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if rec.has(id) else Color(0.9, 0.88, 0.8))
		UiArt.titled(n)
		col.add_child(n)
		var d := Label.new()
		d.text = info["text"]
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(d)
		row.add_child(col)
		var play := Button.new()
		play.text = "Play"
		play.custom_minimum_size = Vector2(90, 40)
		play.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		play.pressed.connect(func(): start_challenge(id))
		row.add_child(play)
		list.add_child(row)
	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	outer.add_child(back)
	return panel

func _custom_maps_panel(on_close: Callable) -> PanelContainer:
	## Every map made in the Map Builder (and any shipped with the game), ready to play.
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.2
	panel.position = Vector2(-280, 0)
	panel.custom_minimum_size = Vector2(560, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var t := Label.new()
	t.text = "Custom maps"
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var paths := MapFile.list()
	if paths.is_empty():
		var none := Label.new()
		none.text = "No maps yet. Make one in the Map Builder, or put .tkmap files a friend sent you\ninto the maps folder (the Map Builder's \"Maps folder\" button opens it)."
		box.add_child(none)
	for p in paths:
		var md := MapFile.load_path(p)
		var b := _button("%s%s  (level %d)" % [md.get("name", p.get_file()), ("  by " + str(md["author"])) if str(md.get("author", "")) != "" else "", int(md.get("level", 1))])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var errs: Array = md.get("errors", [])
		b.disabled = not errs.is_empty()
		b.tooltip_text = str(md.get("about", "")) if errs.is_empty() else "Can't play this map:\n" + "\n".join(errs)
		b.pressed.connect(func(): play_custom(md))
		box.add_child(b)
	var close := _button("Back")
	close.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	box.add_child(close)
	return panel

const CHANGELOG := "res://CHANGELOG.md"
const NEWS_ENTRIES := 12

## The newest CHANGELOG entries as BBCode for a RichTextLabel (v0.4.200).
static func changelog_bbcode(md: String, entries := NEWS_ENTRIES) -> String:
	var out := []
	var seen := 0
	var bold := RegEx.create_from_string("\\*\\*(.+?)\\*\\*")
	var code := RegEx.create_from_string("`([^`]+)`")
	for line in md.split("\n"):
		if line.begins_with("## "):
			seen += 1
			if seen > entries:
				break
			out.append("\n[font_size=20][color=#ffd060]%s[/color][/font_size]" % line.substr(3).replace(" (iteration)", "").replace("[", "[lb]"))
		elif seen > 0 and line.strip_edges() != "":
			var l := line.replace("[", "[lb]")
			l = bold.sub(l, "[b]$1[/b]", true)
			l = code.sub(l, "[color=#a0d0ff]$1[/color]", true)
			var indent := line.length() - line.lstrip(" ").length()
			l = l.strip_edges()
			if l.begins_with("- "):
				l = "    ".repeat(indent / 2) + "• " + l.substr(2)
			out.append(l)
	return "\n".join(out).strip_edges()

func whats_new_panel(on_close: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "WhatsNewPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.05
	panel.anchor_bottom = 0.95
	panel.position = Vector2(-380, 0)
	panel.custom_minimum_size = Vector2(760, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "What's new"
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(t)
	var rt := RichTextLabel.new()
	rt.name = "News"
	rt.bbcode_enabled = true
	rt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rt.text = changelog_bbcode(FileAccess.get_file_as_string(CHANGELOG))
	outer.add_child(rt)
	var back := _button("Back")
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	outer.add_child(back)
	return panel

func lan_panel(on_close: Callable) -> PanelContainer:
	## LAN play (v0.4.205): host or join, see who's here, chat, and the host starts the game.
	var net := NetSession.current if NetSession.current else NetSession.ensure(get_tree())
	var panel := PanelContainer.new()
	panel.name = "LanPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.08
	panel.anchor_bottom = 0.92
	panel.position = Vector2(-320, 0)
	panel.custom_minimum_size = Vector2(640, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "LAN play  (early test)"
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(t)
	var about := Label.new()
	about.text = "For now, friends watch the host's game live on their own screen. Co-op, where each of you builds an allied temple, is the next step. Everyone needs the same game version."
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	outer.add_child(about)
	var name_row := HBoxContainer.new()
	var nl := Label.new()
	nl.text = "Your name"
	nl.custom_minimum_size = Vector2(110, 0)
	name_row.add_child(nl)
	var name_box := LineEdit.new()
	name_box.text = net.my_name
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.text_changed.connect(func(s): net.my_name = s.left(24))
	name_row.add_child(name_box)
	outer.add_child(name_row)
	var host_row := HBoxContainer.new()
	var host_b := _button("Host")
	host_b.name = "HostButton"
	host_b.pressed.connect(func(): net.host())
	host_row.add_child(host_b)
	var addr := LineEdit.new()
	addr.placeholder_text = "host's address, e.g. 192.168.1.20"
	addr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host_row.add_child(addr)
	var join_b := _button("Join")
	join_b.pressed.connect(func():
		if addr.text.strip_edges() != "":
			net.join(addr.text.strip_edges()))
	host_row.add_child(join_b)
	outer.add_child(host_row)
	var status := Label.new()
	status.name = "Status"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	outer.add_child(status)
	var roster := Label.new()
	roster.name = "Roster"
	outer.add_child(roster)
	var log := RichTextLabel.new()
	log.name = "Chat"
	log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log.scroll_following = true
	outer.add_child(log)
	var chat_row := HBoxContainer.new()
	var chat_box := LineEdit.new()
	chat_box.placeholder_text = "say something, Enter to send"
	chat_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_box.text_submitted.connect(func(s):
		net.say(s)
		chat_box.text = "")
	chat_row.add_child(chat_box)
	outer.add_child(chat_row)
	var start_b := _button("Start: temple level %d (host only)" % _level)
	start_b.name = "StartButton"
	start_b.tooltip_text = "Starts the level picked on the title screen, in the biome picked there. Everyone connected watches."
	start_b.pressed.connect(func(): start(_level))
	outer.add_child(start_b)
	var back := _button("Back")
	outer.add_child(back)
	var refresh := func():
		var names := []
		for id in net.players:
			names.append(str(net.players[id]) + (" (host)" if int(id) == 1 else ""))
		roster.text = "Here: " + (", ".join(names) if not names.is_empty() else "nobody yet")
		start_b.disabled = net.role != "host"
		host_b.disabled = net.is_online()
		join_b.disabled = net.is_online()
	var on_status := func(s: String): status.text = s
	var on_chat := func(who: String, text: String):
		log.append_text(("[color=#ffd060]%s:[/color] " % who.replace("[", "[lb]") if who != "" else "") + text.replace("[", "[lb]") + "\n")
	net.roster_changed.connect(refresh)
	net.status_changed.connect(on_status)
	net.chat_received.connect(on_chat)
	panel.tree_exiting.connect(func():
		net.roster_changed.disconnect(refresh)
		net.status_changed.disconnect(on_status)
		net.chat_received.disconnect(on_chat))
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	refresh.call()
	return panel

func art_check_panel(on_close: Callable) -> PanelContainer:
	## Every art slot with your file's picture, or "built-in" where the game still draws it (v0.4.208).
	var list := ArtCheck.entries()
	var counts := ArtCheck.counts(list)
	var panel := PanelContainer.new()
	panel.name = "ArtCheckPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.04
	panel.anchor_bottom = 0.96
	panel.position = Vector2(-420, 0)
	panel.custom_minimum_size = Vector2(840, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "Art check"
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(t)
	var sum := []
	for sec in counts:
		sum.append("%s %d / %d" % [sec, counts[sec][0], counts[sec][1]])
	var note := Label.new()
	note.text = "Yours so far: " + "   ".join(sum) + "\nGold names are your files; grey ones still use the built-in look. See docs/ART_SPEC.md."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	outer.add_child(note)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	var grid: GridContainer = null
	var section := ""
	for e in list:
		if e[0] != section:
			section = e[0]
			var h := Label.new()
			h.text = section
			h.add_theme_font_size_override("font_size", 18)
			h.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
			col.add_child(h)
			grid = GridContainer.new()
			grid.columns = 4
			grid.add_theme_constant_override("h_separation", 12)
			col.add_child(grid)
		var cell := HBoxContainer.new()
		cell.custom_minimum_size = Vector2(195, 36)
		var pic := TextureRect.new()
		pic.custom_minimum_size = Vector2(32, 32)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.texture = e[3]
		cell.add_child(pic)
		var l := Label.new()
		l.text = str(e[1])
		l.clip_text = true
		l.custom_minimum_size = Vector2(155, 0)
		l.tooltip_text = str(e[1])
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if e[2] else Color(0.5, 0.5, 0.5))
		cell.add_child(l)
		grid.add_child(cell)
	var back := _button("Back")
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	outer.add_child(back)
	return panel

const CREDITS := """[font_size=22][color=#ffd060]Temple Keeper[/color][/font_size]

[b]Created by[/b] Hyacinth (Hya): game design, pixel art, direction
[b]Code[/b] written with Claude (Anthropic), from Hya's designs
[b]Playtesting[/b] Hya and friends

Made with the Godot Engine (godotengine.org).
Fonts: Cinzel Decorative by Natanael Gama and Inter Tight by The Inter Project Authors, both under the SIL Open Font License 1.1 (full text in fonts/).
"""

## Credits and licences (v0.4.209). Godot's MIT licence asks that its notice ship with the game,
## so the full text and the third-party notices are here.
func credits_panel(on_close: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "CreditsPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.05
	panel.anchor_bottom = 0.95
	panel.position = Vector2(-380, 0)
	panel.custom_minimum_size = Vector2(760, 0)
	var outer := VBoxContainer.new()
	panel.add_child(outer)
	var rt := RichTextLabel.new()
	rt.name = "CreditsText"
	rt.bbcode_enabled = true
	rt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var text := CREDITS + "\n[color=#ffd060]Godot Engine licence[/color]\n" + Engine.get_license_text().replace("[", "[lb]")
	text += "\n[color=#ffd060]Third-party notices (parts of Godot)[/color]\n"
	for info in Engine.get_copyright_info():
		var parts: Array = info.get("parts", [])
		var lic := ""
		if not parts.is_empty():
			lic = str(parts[0].get("license", ""))
		text += "%s (%s)\n" % [str(info.get("name", "")).replace("[", "[lb]"), lic]
	rt.text = text
	outer.add_child(rt)
	var back := _button("Back")
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	outer.add_child(back)
	return panel

func achievements_panel(on_close: Callable) -> PanelContainer:
	## Every achievement: earned ones in gold, the rest greyed out with how to earn them (v0.4.196).
	var panel := PanelContainer.new()
	panel.name = "AchievementsPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.05
	panel.anchor_bottom = 0.95
	panel.position = Vector2(-300, 0)
	panel.custom_minimum_size = Vector2(600, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "Achievements  %d / %d" % [Achievements.count(), Achievements.LIST.size()]
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(t)
	var tot := Label.new()
	tot.name = "Totals"
	var parts := []
	for row in Achievements.TOTALS:
		parts.append("%s %d" % [row[1], int(Achievements.totals.get(row[0], 0))])
	tot.text = "   ".join(parts)
	tot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tot.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	outer.add_child(tot)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for id in Achievements.LIST:
		var got := Achievements.has(id)
		var row := HBoxContainer.new()
		var icon := TextureRect.new()   # art/ui/icons/achievement_<id>.png if Hya draws them
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = UiArt.icon("achievement_" + id)
		icon.modulate = Color.WHITE if got else Color(0.3, 0.3, 0.3)
		row.add_child(icon)
		var l := Label.new()
		l.text = "%s\n%s" % [Achievements.LIST[id][0], Achievements.LIST[id][1]]
		l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4) if got else Color(0.55, 0.55, 0.55))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		list.add_child(row)
	var back := _button("Back")
	back.pressed.connect(func():
		panel.queue_free()
		on_close.call())
	outer.add_child(back)
	return panel

func sound_test_panel(on_close: Callable) -> PanelContainer:
	## Every sound and music mood with a Play button, and whether it's your file or the
	## generated stand-in (v0.4.178). Files go in art/sounds/ and art/music/ (docs/SOUND_SPEC.md).
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.05
	panel.anchor_bottom = 0.95
	panel.position = Vector2(-340, 0)
	panel.custom_minimum_size = Vector2(680, 0)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var t := Label.new()
	t.text = "Sound Test"
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(t)
	var note := Label.new()
	note.text = "Drop a file named like the left column into art/sounds/ (sounds) or art/music/ (music).\n.ogg, .wav or .mp3. name_2, name_3 ... add variants. Restart the game to hear new files.\nOr click Rec, make the sound into your microphone, and click Stop: it plays at once. x deletes a recording."
	note.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	outer.add_child(note)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # long lines wrap instead (v0.4.294)
	outer.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var head := Label.new()
	head.text = "Music"
	head.add_theme_font_size_override("font_size", 20)
	UiArt.titled(head)
	list.add_child(head)
	for m in Music.MOODS:
		list.add_child(_test_row(m, Music.ABOUT[m], Music.has_file(m), func(): Music.play_mood(m, true)))
	var head2 := Label.new()
	head2.text = "Sounds"
	head2.add_theme_font_size_override("font_size", 20)
	UiArt.titled(head2)
	list.add_child(head2)
	for n in Sfx.NAMES:
		var mine: int = Sfx.current.custom.get(n, 0) if is_instance_valid(Sfx.current) else 0
		var row := _test_row(n, Sfx.ABOUT.get(n, ""), mine > 0, func(): Sfx.ui(n), mine)
		var rec := Button.new()   # record your own with a microphone (v0.4.292)
		rec.text = "Rec"
		rec.focus_mode = Control.FOCUS_NONE
		rec.tooltip_text = "Record this sound with your microphone (up to 6 seconds). Click again to stop."
		rec.add_theme_color_override("font_color", Color(1.0, 0.55, 0.5))
		rec.pressed.connect(func():
			var r := Recorder.ensure(self)
			if r.recording == n:
				var saved := r.stop()
				rec.text = "Rec"
				note.text = ("Saved %s. Press Play to hear it." % saved) if saved != "" else "Nothing was recorded. Is a microphone plugged in and allowed?"
			elif r.recording == "":
				if r.start(n):
					rec.text = "Stop"
					note.text = "Recording \"%s\"... click Stop when done (6 seconds at most)." % n)
		row.add_child(rec)
		row.move_child(rec, 1)
		row.add_child(_clear_button(n, "sounds", note))
		row.move_child(row.get_child(row.get_child_count() - 1), 2)
		list.add_child(row)
	# Voice lines (v0.4.293): read the line, record it, hear it back.
	var head3 := Label.new()
	head3.text = "Voice lines"
	head3.add_theme_font_size_override("font_size", 20)
	UiArt.titled(head3)
	list.add_child(head3)
	var lines: Array = []
	for ev in RivalLines.LINES:
		for i in RivalLines.LINES[ev].size():
			lines.append(["poseidon_%s_%d" % [ev, i + 1], "Poseidon: " + RivalLines.LINES[ev][i]])
	for ev in RivalLines.ZEUS:
		for i in RivalLines.ZEUS[ev].size():
			lines.append(["zeus_%s_%d" % [ev, i + 1], "Zeus: " + RivalLines.ZEUS[ev][i]])
	for st in Tutorial.STEPS:
		lines.append(["tutorial_" + str(st[0]), "Tutorial: " + str(st[1])])
	for ln in lines:
		var vname: String = ln[0]
		var have := Sfx.load_file("user://voice/" + vname) != null or Sfx.load_file("res://art/voice/" + vname) != null
		var vrow := _test_row(vname, ln[1], have, func():
			var st := Sfx.load_file("user://voice/" + vname)
			if st == null:
				st = Sfx.load_file("res://art/voice/" + vname)
			if st:
				var pl := AudioStreamPlayer.new()
				pl.stream = st
				add_child(pl)
				pl.finished.connect(pl.queue_free)
				pl.play())
		if not have:
			(vrow.get_child(2) as Label).text = "not yet"   # no stand-in voice exists
		var vl: Label = vrow.get_child(vrow.get_child_count() - 1)
		vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vl.custom_minimum_size = Vector2(300, 0)
		var vrec := Button.new()
		vrec.text = "Rec"
		vrec.focus_mode = Control.FOCUS_NONE
		vrec.add_theme_color_override("font_color", Color(1.0, 0.55, 0.5))
		vrec.tooltip_text = "Read the line into your microphone (up to 20 seconds). Click again to stop."
		vrec.pressed.connect(func():
			var r := Recorder.ensure(self)
			if r.recording == vname:
				var saved := r.stop()
				vrec.text = "Rec"
				note.text = ("Saved %s." % saved) if saved != "" else "Nothing was recorded. Is a microphone plugged in and allowed?"
			elif r.recording == "":
				if r.start(vname, "voice"):
					vrec.text = "Stop"
					note.text = "Recording \"%s\"... click Stop when done." % vname)
		vrow.add_child(vrec)
		vrow.move_child(vrec, 1)
		vrow.add_child(_clear_button(vname, "voice", note))
		vrow.move_child(vrow.get_child(vrow.get_child_count() - 1), 2)
		list.add_child(vrow)
	var close := _button("Back")
	close.pressed.connect(func():
		Music.play_mood("title", true)
		panel.queue_free()
		on_close.call())
	outer.add_child(close)
	return panel

func _clear_button(n: String, kind: String, note: Label) -> Button:
	## Undo a recording (v0.4.294). Needs two clicks so one slip doesn't lose it.
	var b := Button.new()
	b.text = "x"
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "Delete your recording of this (click twice)"
	var armed := [false]
	b.pressed.connect(func():
		if not armed[0]:
			armed[0] = true
			b.text = "sure?"
			get_tree().create_timer(2.5).timeout.connect(func():
				if is_instance_valid(b):
					armed[0] = false
					b.text = "x")
			return
		armed[0] = false
		b.text = "x"
		note.text = ("Deleted your recording of \"%s\"." % n) if Recorder.clear(n, kind) else ("There's no recording of \"%s\" to delete (only .wav files can be deleted here)." % n))
	return b

func _test_row(n: String, about: String, mine: bool, play: Callable, variants := 0) -> HBoxContainer:
	var row := HBoxContainer.new()
	var b := Button.new()
	b.text = "Play"
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(play)
	row.add_child(b)
	var name_l := Label.new()
	name_l.text = n
	name_l.custom_minimum_size = Vector2(120, 0)
	row.add_child(name_l)
	var src := Label.new()
	src.text = ("yours" + (" x%d" % variants if variants > 1 else "")) if mine else "stand-in"
	src.custom_minimum_size = Vector2(80, 0)
	src.add_theme_color_override("font_color", Color(0.5, 0.9, 0.5) if mine else Color(0.6, 0.6, 0.6))
	row.add_child(src)
	var a := Label.new()
	a.text = about
	a.add_theme_color_override("font_color", Color(0.8, 0.75, 0.65))
	row.add_child(a)
	return row

func play_custom(md: Dictionary) -> void:
	MAIN_SCRIPT.custom_map = md
	MAIN_SCRIPT.editor_return = false
	MAIN_SCRIPT.tutorial = false
	MAIN_SCRIPT.map_seed = 0
	Challenges.current = str(md.get("rules", ""))   # a challenge map (v0.4.275)
	get_tree().change_scene_to_file("res://main.tscn")

func continue_saved() -> void:
	var d := SaveGame.latest()
	if d.is_empty():
		return
	MAIN_SCRIPT.level = int(d.get("level", 1))
	MAIN_SCRIPT.map_seed = int(d.get("map_seed", 0))
	MAIN_SCRIPT.pending_load = d
	MAIN_SCRIPT.biome_override = str(d.get("biome", ""))   # a save comes back in the biome it was played in
	MAIN_SCRIPT.custom_map = SaveGame.custom_map_of(d)
	Challenges.current = str(d.get("challenge", ""))
	get_tree().change_scene_to_file("res://main.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		Settings.toggle_fullscreen()
