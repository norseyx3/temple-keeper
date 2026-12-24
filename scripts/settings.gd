class_name Settings
extends RefCounted
## Player options, kept in user://settings.json: sound volume, edge scrolling,
## camera speed and floating numbers. Changed from the Options panel (title screen or pause menu).

const PATH := "user://settings.json"

static var volume := 0.8          # 0 = silent, 1 = full
static var music_volume := 0.6    # background music (v0.4.178)
static var placeholder_music := true
static var matte := false         # "less shiny" lighting (v0.4.189)   # play the generated lyre loop for moods with no music file
static var edge_scroll := true    # move the camera when the mouse touches the screen edge
static var camera_speed := 1.0    # keyboard / edge panning speed multiplier
static var show_pops := true      # floating damage, gold and level-up numbers
static var fullscreen := false
static var vsync := true      # (v0.4.232)
static var show_fps := false  # (v0.4.232)
static var pause_on_raid := false  # (v0.4.235)
static var weather_events := true   # biome weather (v0.4.211)
static var ragdolls := true   # bodies fly and tumble on death (v0.4.226)
static var screen_shake := true   # (v0.4.227)
static var rival_lines := true    # Poseidon speaks at big moments (v0.4.250)
static var always_bars := false
static var calm_flashes := false
static var zoom_to_cursor := true   # the wheel zooms toward the mouse (v0.4.287)
static var classic_view := false   # v0.4.363: the old higher, further camera instead of the close, low one
static var colorblind := false     # blue for yours, orange for foes, on the minimap and health bars (v0.4.259)   # dimmer lightning, no pulsing or blinking (v0.4.258)   # every unit's health bar, not just hurt ones (v0.4.249)
static var pause_unfocused := true   # pause when you switch to another window (v0.4.210)
static var ui_scale := 1.0        # size of menus and the side panel (v0.4.193)
static var difficulty := 1        # 0 Gentle, 1 Normal, 2 Wrathful (v0.4.83)
static var unlock_all := false    # skip Shrine and Forge research: every room and trap from the start (v0.4.143)
const DIFFICULTY_NAMES := ["Gentle", "Normal", "Wrathful"]
const DIFFICULTY_ENEMY := [0.75, 1.0, 1.4]   # Tidecaller health and damage
const DIFFICULTY_RAIDS := [0.75, 1.0, 1.3]   # how much sooner raids come
const DIFFICULTY_THRONE := [0.8, 1.0, 1.4]   # Poseidon's Throne health
static var brightness := 0.7    # overall exposure: darker keeps the art's colours rich (v0.4.156, Hya)
static var env: Environment       # the game's environment, so the slider applies at once
static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary:
		volume = clampf(float(d.get("volume", volume)), 0.0, 1.0)
		music_volume = clampf(float(d.get("music_volume", music_volume)), 0.0, 1.0)
		placeholder_music = bool(d.get("placeholder_music", placeholder_music))
		matte = bool(d.get("matte", matte))
		edge_scroll = bool(d.get("edge_scroll", edge_scroll))
		camera_speed = clampf(float(d.get("camera_speed", camera_speed)), 0.25, 3.0)
		show_pops = bool(d.get("show_pops", show_pops))
		fullscreen = bool(d.get("fullscreen", fullscreen))
		vsync = bool(d.get("vsync", vsync))
		show_fps = bool(d.get("show_fps", show_fps))
		pause_on_raid = bool(d.get("pause_on_raid", pause_on_raid))
		difficulty = clampi(int(d.get("difficulty", difficulty)), 0, 2)
		unlock_all = bool(d.get("unlock_all", unlock_all))
		brightness = clampf(float(d.get("brightness", brightness)), 0.4, 1.3)
		ui_scale = clampf(float(d.get("ui_scale", ui_scale)), 0.75, 1.5)
		pause_unfocused = bool(d.get("pause_unfocused", pause_unfocused))
		weather_events = bool(d.get("weather_events", weather_events))
		ragdolls = bool(d.get("ragdolls", ragdolls))
		screen_shake = bool(d.get("screen_shake", screen_shake))
		always_bars = bool(d.get("always_bars", always_bars))
		rival_lines = bool(d.get("rival_lines", rival_lines))
		calm_flashes = bool(d.get("calm_flashes", calm_flashes))
		colorblind = bool(d.get("colorblind", colorblind))
		zoom_to_cursor = bool(d.get("zoom_to_cursor", zoom_to_cursor))
		classic_view = bool(d.get("classic_view", classic_view))
	apply_window()

static func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"volume": volume, "music_volume": music_volume, "placeholder_music": placeholder_music, "matte": matte, "edge_scroll": edge_scroll,
			"camera_speed": camera_speed, "show_pops": show_pops, "fullscreen": fullscreen, "difficulty": difficulty, "unlock_all": unlock_all, "brightness": brightness, "ui_scale": ui_scale, "pause_unfocused": pause_unfocused, "weather_events": weather_events, "ragdolls": ragdolls, "screen_shake": screen_shake, "vsync": vsync, "show_fps": show_fps, "pause_on_raid": pause_on_raid, "always_bars": always_bars, "rival_lines": rival_lines, "calm_flashes": calm_flashes, "colorblind": colorblind, "zoom_to_cursor": zoom_to_cursor, "classic_view": classic_view}))

static func apply_brightness() -> void:
	if env:
		# Colour adjustment, not light: everything darkens evenly, and a touch more
		# saturation keeps the art's colours rich.
		env.adjustment_enabled = true
		env.adjustment_brightness = brightness
		env.adjustment_saturation = 1.0 + (1.0 - brightness) * 0.4
		env.glow_intensity = 0.3 if matte else 0.6

static func apply_ui_scale() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		tree.root.content_scale_factor = ui_scale

static func apply_window() -> void:
	apply_ui_scale()
	FpsCounter.ensure()
	Gamepad.ensure()
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

static func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply_window()
	save()

# ---------- best times (v0.4.84) ----------

const RECORDS_PATH := "user://records.json"

static func record_key(level: int) -> String:
	return "%d_%d" % [level, difficulty]

static func load_records() -> Dictionary:
	if not FileAccess.file_exists(RECORDS_PATH):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(RECORDS_PATH))
	return d if d is Dictionary else {}

static func submit_time(level: int, secs: float, path := RECORDS_PATH) -> Dictionary:
	## Returns {"best": previous best or -1, "new": true if this beat it}. Saves new records.
	var recs := load_records() if path == RECORDS_PATH else {}
	if path != RECORDS_PATH and FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			recs = d
	var key := record_key(level)
	var best := float(recs.get(key, -1.0))
	var is_new := best < 0.0 or secs < best
	if is_new:
		recs[key] = secs
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(recs))
	return {"best": best, "new": is_new}

static func submit_laurels(level: int, n: int, path := RECORDS_PATH) -> int:
	## Keeps the most laurels won on a level and difficulty (v0.4.128). Returns the best so far.
	var recs := {}
	if FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			recs = d
	var key := "laurels_" + record_key(level)
	var best := int(recs.get(key, 0))
	if n > best:
		recs[key] = n
		best = n
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(recs))
	return best

static func volume_db() -> float:
	## Extra volume for every sound. -80 dB is silence.
	return -80.0 if volume <= 0.01 else linear_to_db(volume) + Config.SFX_VOLUME_DB

static func music_db() -> float:
	return -80.0 if music_volume <= 0.01 else linear_to_db(music_volume) + Config.MUSIC_VOLUME_DB

static func make_panel(on_close: Callable) -> PanelContainer:
	## A small Options window. Changes apply at once and are saved when it closes.
	ensure_loaded()
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.06
	panel.anchor_bottom = 0.94
	panel.position = Vector2(-230, 0)
	panel.custom_minimum_size = Vector2(460, 0)
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	if UiArt.box("panel") == null:   # solid, so the game behind doesn't show through the text (v0.4.260)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.06, 0.05, 0.96)
		sb.border_color = Color(0.75, 0.6, 0.3)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(14)
		panel.add_theme_stylebox_override("panel", sb)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var title := Label.new()
	title.text = "Options"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	UiArt.titled(title)
	outer.add_child(title)
	var scroll := ScrollContainer.new()   # scrolls if the window is short or the Interface size big
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	box.add_child(_header("Sound"))
	box.add_child(_slider_row("Sound volume", 0.0, 1.0, 0.05, volume, func(v): volume = v))
	box.add_child(_slider_row("Music volume", 0.0, 1.0, 0.05, music_volume, func(v): music_volume = v))
	box.add_child(_check("Stand-in music where no track exists yet", placeholder_music, func(on):
		placeholder_music = on
		if is_instance_valid(Music.current):
			var m := Music.current.mood
			Music.current.mood = ""
			Music.current.set_mood(m, true)))
	box.add_child(_header("Display"))
	box.add_child(_slider_row("Brightness", 0.4, 1.3, 0.05, brightness, func(v): brightness = v; apply_brightness()))
	box.add_child(_check("Less shiny (matte lighting)", matte, func(on):
		matte = on
		apply_brightness()
		if on and Engine.get_main_loop() is SceneTree:
			Matte.apply_all((Engine.get_main_loop() as SceneTree).root)))
	box.add_child(_slider_row("Interface size", 0.75, 1.5, 0.25, ui_scale, func(v): ui_scale = v; apply_ui_scale()))
	box.add_child(_check("Fullscreen (F11)", fullscreen, func(on):
		fullscreen = on
		apply_window()))
	box.add_child(_check("VSync (smoother, may add a little delay)", vsync, func(on):
		vsync = on
		apply_window()))
	box.add_child(_check("Show FPS", show_fps, func(on): show_fps = on))

	box.add_child(_check("Floating numbers", show_pops, func(on): show_pops = on))
	box.add_child(_header("Camera"))
	box.add_child(_slider_row("Camera speed", 0.25, 3.0, 0.05, camera_speed, func(v): camera_speed = v))
	box.add_child(_check("Scroll at the screen edge", edge_scroll, func(on): edge_scroll = on))
	box.add_child(_check("Zoom toward the mouse", zoom_to_cursor, func(on): zoom_to_cursor = on))
	box.add_child(_check("Classic camera (higher and further out)", classic_view, func(on): classic_view = on))
	box.add_child(_check("Screen shake", screen_shake, func(on): screen_shake = on))
	box.add_child(_header("Game"))
	var drow := HBoxContainer.new()
	var dl := Label.new()
	dl.text = "Difficulty"
	dl.custom_minimum_size = Vector2(150, 0)
	drow.add_child(dl)
	var dopt := OptionButton.new()
	for n in DIFFICULTY_NAMES:
		dopt.add_item(n)
	dopt.selected = difficulty
	dopt.focus_mode = Control.FOCUS_NONE
	dopt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dopt.tooltip_text = "Gentle: weaker Tidecallers, slower raids, a weaker Throne to break. Wrathful: tougher, sooner, and a sturdier Throne."
	dopt.item_selected.connect(func(i): difficulty = i)
	drow.add_child(dopt)
	box.add_child(drow)
	box.add_child(_check("Unlock all rooms and traps (skip research)", unlock_all, func(on): unlock_all = on))
	box.add_child(_check("Weather events (storms, heatwaves...)", weather_events, func(on): weather_events = on))
	box.add_child(_check("Pause when the game isn't the active window", pause_unfocused, func(on): pause_unfocused = on))
	box.add_child(_check("Pause when a raid sets out", pause_on_raid, func(on): pause_on_raid = on))
	box.add_child(_check("Ragdolls (bodies fly from big hits)", ragdolls, func(on): ragdolls = on))
	box.add_child(_check("Gods speak (Poseidon taunts, Zeus answers)", rival_lines, func(on): rival_lines = on))
	box.add_child(_header("Accessibility"))
	box.add_child(_check("Colour-blind friendly (blue = yours, orange = foes)", colorblind, func(on): colorblind = on))
	box.add_child(_check("Reduce flashing (softer lightning, no blinking)", calm_flashes, func(on): calm_flashes = on))
	box.add_child(_check("Always show health bars (or hold Alt)", always_bars, func(on): always_bars = on))
	var keys := Button.new()
	keys.text = "Controls..."
	keys.name = "Controls"
	keys.focus_mode = Control.FOCUS_NONE
	keys.pressed.connect(func():
		var cp := ControlsPanel.new()
		panel.visible = false
		cp.on_close = func():
			if is_instance_valid(panel):
				panel.visible = true
		panel.get_parent().add_child(cp))
	outer.add_child(keys)
	var done := Button.new()
	done.text = "Done"
	done.focus_mode = Control.FOCUS_NONE
	done.pressed.connect(func():
		save()
		panel.queue_free()
		if on_close.is_valid():
			on_close.call())
	outer.add_child(done)
	return panel

static func _header(text: String) -> Label:
	## A section title in Options (v0.4.260).
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Color(1.0, 0.82, 0.4))
	UiArt.titled(l)
	return l

static func _slider_row(label: String, lo: float, hi: float, step: float, value: float, setter: Callable) -> Control:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(150, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(setter)
	row.add_child(s)
	return row

static func _check(label: String, on: bool, setter: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.text = label
	c.button_pressed = on
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(setter)
	return c
