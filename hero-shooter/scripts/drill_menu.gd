class_name DrillMenu
extends PanelContainer
## The training menu: who the dummies are, what they do, and which rules are off.
var main: Node
var m: Match
var who: Fighter = null          # null: all the foes
const RULES := [["ult", "Ultimate always ready"], ["cool", "No cooldowns"], ["ammo", "Endless ammo"], ["safe", "I can't fall"], ["tough", "Dummies never fall"], ["slow", "Slow motion"]]

static func open(main_: Node) -> void:
	var m_: Match = main_.m
	var aimed := Kits.aimed(m_.me, 70.0, 0.985, 1)
	if aimed == null: aimed = Kits.aimed(m_.me, 70.0, 0.985, 0)
	main_.in_menu = true; main_.player.locked = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d := DrillMenu.new(); d.main = main_; d.m = m_; d.who = aimed
	d.add_theme_stylebox_override("panel", Look.box(Color(0.06, 0.07, 0.11, 0.94), Color(0.42, 0.4, 0.34), 2, 22))
	main_.page.add_child(d); d.fill()

func them() -> Array: return [who] if who else m.dummies(1)

func fill() -> void:
	for c in get_children(): c.queue_free()
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); add_child(v)
	v.add_child(Look.label("Training menu", 38, Look.GOLD, Look.title_font))
	# who
	var r := _row(v, "Dummy")
	_pick(r, "All foes", who == null, func(): who = null; fill())
	for f in m.dummies():
		_pick(r, "%s, %s" % [f.d.name, "friend" if f.team == 0 else "%d m" % int(f.global_position.distance_to(m.me.global_position))], who == f, func(): who = f; fill(), 15)
	# as which hero
	r = _row(v, "Hero")
	for id in Heroes.pool():
		var b := Look.button("", func(): _all(func(f): m.set_dummy(f, id)); fill()); b.custom_minimum_size = Vector2(56, 56); b.set_meta("tight", true); Look.style(b); b.icon = Look.faces.get(id); b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.tooltip_text = Heroes.DATA[id].name; b.name = "as_" + id
		Look.style(b, them().all(func(f): return f.hero == id)); r.add_child(b)
	r = _row(v, "It should")
	for k in Match.DUTIES: _pick(r, Match.DUTIES[k], them().all(func(f): return f.get_meta("duty", "still") == k), func(): _all(func(f): m.set_duty(f, k)); fill())
	r = _row(v, "Use now")
	var one: Fighter = them()[0]
	for s in ["fire", "alt", "shift", "e", "q"]:
		var same: bool = them().all(func(f): return f.hero == one.hero)
		_pick(r, one.d[s].name if same else {"fire": "Attack", "alt": "Second ability", "shift": "Movement ability", "e": "Third ability", "q": "Ultimate"}[s], false, func(): _all(func(f): m.use(f, s)); main.resume())
	# rules
	r = _row(v, "Rules")
	for x in RULES: _pick(r, x[1], m.drill[x[0]], func(): m.drill[x[0]] = not m.drill[x[0]]; Engine.time_scale = 0.3 if m.drill.slow else 1.0; fill())
	r = _row(v, "Me")
	_pick(r, "Fill my ultimate", false, func(): m.me.faith = 100.0; main.resume())
	_pick(r, "Half my health", false, func(): m.me.hp = m.me.max_hp * 0.5; m.me.since_hurt = 0.0; main.resume())
	_pick(r, "Full health", false, func(): m.me.hp = m.me.max_hp; main.resume())
	_pick(r, "Change hero", false, func(): main.select(true))
	_pick(r, "Everyone back in place", false, func(): m.tidy(); main.resume())
	v.add_child(Look.button("Back to training", main.resume, 22, 300))
	reset_size(); set_anchors_and_offsets_preset(PRESET_CENTER, PRESET_MODE_MINSIZE)

func _all(fn: Callable) -> void: for f in them(): fn.call(f)
func _row(v: Control, t: String) -> HFlowContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); v.add_child(h)
	var l := Look.label(t, 18, Look.GOLD, Look.bold); l.custom_minimum_size.x = 110; h.add_child(l)
	var r := HFlowContainer.new(); r.custom_minimum_size.x = 1080; r.add_theme_constant_override("h_separation", 8); r.add_theme_constant_override("v_separation", 8); h.add_child(r)
	return r
func _pick(r: Control, t: String, on: bool, act: Callable, size_ := 17) -> void:
	var b := Look.button(t, act, size_); Look.style(b, on); r.add_child(b)
