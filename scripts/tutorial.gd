class_name Tutorial
extends CanvasLayer
## A short guided first level (v0.4.184, Hya: "the final product needs a short tutorial,
## voice-over or text box"). Text boxes step through the basics; each step waits until you
## have done it. A recording at res://art/voice/tutorial_<id>.ogg (or .wav/.mp3) plays with
## its box, so a voice-over drops in without code. Raids wait until the last step.
## docs/SOUND_SPEC.md lists every line to record.

## id, the words, and what finishes the step ("" = a Next button).
const STEPS := [
	["welcome", "Welcome, Zeus. Your temple lies deep beneath the mountain, and Poseidon's Tidecallers want it gone. Let's make it great first.", ""],
	["camera", "Move your view with W A S D, or hold the right mouse button and drag. Q and E turn the view, the wheel zooms.", "camera"],
	["dig", "Your Acolytes dig for you. Hold the left mouse button and drag over rock to mark it, and they will tunnel through.", "marked"],
	["gold", "Gold seams glitter in the rock. Mark one to dig: Acolytes carry the gold home as Offerings, which pay for rooms.", "gold"],
	["treasury", "Gold needs somewhere to go. Pick Treasury in the Rooms tab, then paint it on your claimed floor.", "treasury"],
	["gate", "Followers come through the Pilgrim Gate. Dig a tunnel to it, and your Acolytes will claim it.", "gate"],
	["rooms", "Pilgrims want a bed and food. Paint a Dormitory and an Olive Grove from the Rooms tab.", "rooms"],
	["barracks", "Build a Barracks. It draws Hoplites, your soldiers, and trains anyone who works there.", "barracks"],
	["followers", "Followers arrive on their own once they like your temple. Keep building while they come.", "followers"],
	["hand", "You are the hand of god. Click a follower to pick them up, and right-click to drop them where you need them.", "drop"],
	["zeus", "Zeus walks the temple himself. Click him, then right-click the floor to send him there, or right-click a foe to attack.", "zeus"],
	["powers", "Prayers become Faith, and Faith pays for powers. Pick Lightning Bolt in the Powers tab, then click a spot to strike it.", "cast"],
	["end", "Poseidon's raiders will come soon. Build defences, slay Poseidon and break his Throne to win. Press F1 any time for the full guide.", ""],
]

var main: Node
var step := 0
var _box: PanelContainer
var _text: Label
var _next: Button
var _count: Label
var _voice: AudioStreamPlayer
var _cam_start := Vector3.ZERO
var _log_start := 0
var _check := 0.0


func _ready() -> void:
	layer = 8
	process_mode = Node.PROCESS_MODE_ALWAYS
	_voice = AudioStreamPlayer.new()
	add_child(_voice)
	_box = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.06, 0.09, 0.92)
	style.border_color = Color(0.85, 0.7, 0.3)
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	_box.add_theme_stylebox_override("panel", style)
	_box.anchor_left = 0.5
	_box.anchor_right = 0.5
	_box.anchor_top = 1.0
	_box.anchor_bottom = 1.0
	_box.custom_minimum_size = Vector2(620, 0)
	_box.position = Vector2(-310 + SidePanel.WIDTH * 0.5, -190)
	add_child(_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_box.add_child(v)
	_count = Label.new()
	_count.add_theme_color_override("font_color", Color(0.85, 0.7, 0.3))
	v.add_child(_count)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(590, 0)
	_text.add_theme_font_size_override("font_size", 18)
	v.add_child(_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(row)
	var skip := Button.new()
	skip.text = "Skip tutorial"
	skip.focus_mode = Control.FOCUS_NONE
	skip.pressed.connect(finish)
	row.add_child(skip)
	_next = Button.new()
	_next.text = "Next"
	_next.focus_mode = Control.FOCUS_NONE
	_next.pressed.connect(advance)
	row.add_child(_next)
	_show()

func _show() -> void:
	var s: Array = STEPS[step]
	_count.text = "Tutorial %d / %d" % [step + 1, STEPS.size()]
	_text.text = s[1]
	_next.visible = s[2] == ""
	_next.text = "Start" if step == STEPS.size() - 1 else "Next"
	# Open the tab the step talks about (v0.4.361).
	var tab: int = {"treasury": 1, "rooms": 1, "barracks": 1, "powers": 3}.get(str(s[0]), -1)
	if tab >= 0 and main and main.panel and main.panel._tabs:
		main.panel._tabs.current_tab = tab
	_cam_start = main.rig.position if main and main.rig else Vector3.ZERO
	_log_start = main.command_count if main else 0
	_voice.stop()
	var v := Sfx.load_file("user://voice/tutorial_" + str(s[0]))
	if v == null:
		v = Sfx.load_file("res://art/voice/tutorial_" + str(s[0]))
	if v:
		_voice.stream = v
		_voice.volume_db = Settings.volume_db() - Config.SFX_VOLUME_DB
		_voice.play()

func advance() -> void:
	if step >= STEPS.size() - 1:
		if main and main.get_tree().current_scene == main:
			Achievements.unlock("tutorial", main)
		finish()
		return
	step += 1
	Sfx.ui("chime", -10.0)
	_show()

func finish() -> void:
	## The tutorial ends: raids start their clock again.
	if main:
		main.tutorial_done()
	queue_free()

func _process(delta: float) -> void:
	if main == null or main.get_tree().paused:
		return
	main.raid_in = maxf(main.raid_in, Config.TUTORIAL_RAID_HOLD)   # no raids while learning
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.3
	if met(str(STEPS[step][2])):
		advance()

func met(goal: String) -> bool:
	match goal:
		"camera": return main.rig.position.distance_to(_cam_start) > 3.0
		"marked": return main.map.marked.size() >= 4 or int(main.stats.get("dug", 0)) > 0
		"gold": return int(main.stats["gold"]) > 0
		"treasury": return main.map.room_count(Rooms.TREASURY) > 0
		"gate": return main.map.gate_owned
		"rooms": return main.map.room_count(Rooms.DORMITORY) > 0 and main.map.room_count(Rooms.GROVE) > 0
		"barracks": return main.map.room_count(Rooms.BARRACKS) > 0
		"followers": return main.followers.size() >= 2
		"drop": return _did("drop")
		"zeus": return _did("zeus_move") or _did("zeus_attack")
		"cast": return _did("cast")
	return false

func _did(what: String) -> bool:
	## Something the player has done since this step began (the command log, v0.4.182).
	for i in range(main.command_log.size() - 1, -1, -1):
		var entry: Array = main.command_log[i]
		if int(entry[2]) <= _log_start:
			break
		if entry[1].get("do", "") == what:
			return true
	return false
