class_name KillCam
extends CanvasLayer
## How you fell, seen by whoever did it: the last seconds played again in a small world of their own while the fight goes on.
const BEFORE := 200              # ticks shown before the blow, and after it
const AFTER := 28
const WAIT := 1.45                # first the place you fell, then this
var main: Node
var reel: Reel                   # kept between falls: building an arena takes a moment
var pane: SubViewportContainer
var view: SubViewport
var fell_tick := -1
var by := -1
var showing := false
var settle := 0                   # pictures drawn unseen first: everyone takes their place in them
var seen := false                # this fall was shown or skipped

func setup(m_: Node) -> void:
	main = m_; layer = -1; visible = false
	pane = SubViewportContainer.new(); pane.stretch = true; pane.mouse_filter = Control.MOUSE_FILTER_IGNORE; pane.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(pane)
	view = SubViewport.new(); view.own_world_3d = true; view.audio_listener_enable_3d = false; view.handle_input_locally = false; view.render_target_update_mode = SubViewport.UPDATE_DISABLED; view.msaa_3d = main.get_viewport().msaa_3d; pane.add_child(view)
	var f: Fighter = main.m.me
	f.died.connect(func(k):
		seen = false; fell_tick = main.net.tape[-1][0] if main.net.tape else -1
		by = main.m.fighters.find(k) if k is Fighter and k != f else -1)

func _process(_dt: float) -> void:
	var m: Match = main.m
	if m == null or not is_instance_valid(m): return
	var f := m.me
	if showing:
		if settle > 0: settle -= 1; visible = settle == 0
		if f.alive or reel == null or reel.ended or m.state == Match.OVER or not Settings.replays: stop()
	elif not f.alive and not seen and by >= 0 and fell_tick >= 0 and Settings.replays and f.time_dead > WAIT and f.respawn_in > 1.0 and m.state == Match.PLAY: _begin()

func _begin() -> void:
	seen = true
	var m: Match = main.m
	var part: Array = main.net.tape.filter(func(x): return x[0] >= fell_tick - BEFORE and x[0] <= fell_tick + AFTER)
	if part.size() < 40: return
	if reel == null or not is_instance_valid(reel) or reel.m.arena.id != m.arena.id:
		if is_instance_valid(reel): reel.free()
		reel = Reel.new(); reel.live = true; view.add_child(reel)
		reel.play({"who": by, "map": m.arena.id, "tape": part, "at": fell_tick}, m.fighters.map(func(x): return [x.hero, x.team, x.label]), m.me.team)
	else: reel.again(by, part, fell_tick)
	reel.process_mode = Node.PROCESS_MODE_INHERIT
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; showing = true; settle = 4

func stop() -> void:
	showing = false; visible = false; view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(reel): reel.process_mode = Node.PROCESS_MODE_DISABLED
