class_name Versus
extends Control
## Before the first round: your side walks on, then the other side, then both face each other. Every computer plays it by itself, for LASTS seconds.
signal done
const LASTS := 7.2
const CUTS := [0.0, 2.3, 4.6]          # when each of the three pictures begins
const APART := 5.3                     # how far each side stands from the middle
const STEP := 2.65                     # and how far from each other
const HALF := 3.0
var men := [[], []]; var tags := [[], []]; var cam: Camera3D; var world: Node3D; var sv: SubViewport; var t := 0.0; var shot := -1; var own_side := 0; var mine := -1; var came := {}
var flash: ColorRect; var vs: Control; var says: Label; var over := false; var sky: ShaderMaterial; var sizes := [0, 0]; var where := ""; var can_skip := false

## roster: [champion, side, name] for everybody; me: which of them is this player
func setup(roster: Array, me: int, map: String, kind: String, skips := false) -> void:
	own_side = roster[me][1]; mine = me; can_skip = skips; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP
	var under := ColorRect.new(); under.color = Color(0.03, 0.035, 0.06); under.set_anchors_preset(Control.PRESET_FULL_RECT); under.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(under)
	var sc := SubViewportContainer.new(); sc.set_anchors_preset(Control.PRESET_FULL_RECT); sc.stretch = true; sc.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(sc)
	sv = SubViewport.new(); sv.own_world_3d = true; var win := (Engine.get_main_loop() as SceneTree).root; sv.msaa_3d = win.msaa_3d; sv.scaling_3d_scale = win.scaling_3d_scale; sc.add_child(sv); world = Node3D.new(); sv.add_child(world); Look.light(world)
	var lamp := DirectionalLight3D.new(); lamp.light_color = Color(1, 0.94, 0.84); lamp.light_energy = 0.75; lamp.rotation = Vector3(-0.35, 0.2, 0); world.add_child(lamp)
	cam = Camera3D.new(); world.add_child(cam); cam.fov = 30.0; cam.make_current(); _place(map)
	for x in roster: sizes[0 if x[1] == own_side else 1] += 1
	var n := [0, 0]
	for i in roster.size():
		var side := 0 if roster[i][1] == own_side else 1; _champion(roster[i], side, n[side], i == me); n[side] += 1
	_words(MapData.ALL[map].name, kind)

const SKY := "shader_type spatial; render_mode unshaded, fog_disabled, shadows_disabled; uniform sampler2D pic : source_color, filter_linear_mipmap; uniform vec4 left : source_color; uniform vec4 right : source_color;
void fragment(){ vec2 p = (UV - vec2(0.5)) * vec2(2.4, 1.0); vec3 c = textureLod(pic, vec2(UV.x, 0.12 + UV.y * 0.76), 2.2).rgb; float g = dot(c, vec3(0.3, 0.6, 0.1)); vec3 tint = mix(left.rgb, right.rgb, smoothstep(-0.05, 0.05, p.x - p.y * 0.35));
 c = mix(c, vec3(g), 0.55) * tint * 0.85; float s = p.x - p.y * 0.35; float d = length(p); float a = atan(p.y, p.x);
 float r = smoothstep(-0.15, 0.5, sin(a * 9.0 + TIME * 0.2)) * 0.6 + smoothstep(0.0, 0.6, sin(a * 14.0 - TIME * 0.15)) * 0.4; c += tint * r * 0.12 * smoothstep(1.2, 0.1, d);
 c += vec3(1.0, 0.8, 0.45) * (0.7 * exp(-s * s * 2600.0) + 0.22 * exp(-s * s * 90.0)); ALBEDO = c * (1.0 - 0.35 * smoothstep(0.2, 0.55, UV.y)); }"
func _place(map: String) -> void:      # the arena they are about to enter, out of focus, in the colours of the two sides
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(52, 24); q.mesh = m; q.position = Vector3(0, 4.0, -13); world.add_child(q)
	sky = ShaderMaterial.new(); sky.shader = Fx._shader("versus", SKY); q.material_override = sky
	var pic := Art.tex("ui", "arena_" + map)
	if pic:
		var im := pic.get_image()
		if im.is_compressed(): im.decompress()
		im.generate_mipmaps(); sky.set_shader_parameter("pic", ImageTexture.create_from_image(im))
	sky.set_shader_parameter("left", View.KIN.lightened(0.15)); sky.set_shader_parameter("right", View.FOE.lightened(0.15))
	for side in 2:
		var at := Vector3(APART * (side * 2 - 1), 0, 0); var c := View.team_of(side == 0)
		var base := ArenaView.turned(ArenaView.drum(4.7, 0.5), Color(0.55, 0.52, 0.66), "marble_plain"); world.add_child(base); base.position = at - Vector3(0, 0.5 + side * 0.004, 0)
		world.add_child(Fx.hoop(4.3, 0.12, c, at + Vector3(0, 0.02 + side * 0.004, 0))); world.add_child(Fx.hoop(3.95, 0.05, Look.GOLD, at + Vector3(0, 0.02, 0), false))
		for k in 2: var p := ArenaView.turned(ArenaView.COLUMN.map(func(x): return [x[0] * 0.8, x[1] if x[1] < 1.0 else x[1] + 2.6]), c.lerp(Color(0.42, 0.4, 0.56), 0.72), "marble_plain", 7); world.add_child(p); p.position = at + Vector3(-3.2 + k * 6.4, 0, -4.2)

func _spot(side: int, k: int) -> Vector3:   # the first stands in front, the others half a step behind
	var n: int = sizes[side]; var x: float = [0.0, -1.0, 1.0][k] if n == 3 else (k - (n - 1) * 0.5)
	return Vector3(APART * (side * 2 - 1) + x * STEP * (1.0 if side == 0 else -1.0), 0.0, 0.5 if n == 3 and k == 0 else -0.35)
func _champion(x: Array, side: int, k: int, own: bool) -> void:
	var c := View.MINE if own else View.team_of(side == 0); var f := Fighter.new(); world.add_child(f); f.setup(Sim.new("olympus", 1).add(x[0], 0), world, c, true, true); f.marks.visible = false; f.position = _spot(side, k); f.visible = false
	_turn(f, 0.16 * (side * 2 - 1), true); men[side].append(f)
	var d: Dictionary = Heroes.DATA[x[0]]; var p := PanelContainer.new(); var look := Look.box(Color(0.05, 0.06, 0.1, 0.9), c.darkened(0.1), 2, 10); look.set_corner_radius_all(12); p.add_theme_stylebox_override("panel", look); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.visible = false; p.custom_minimum_size.x = 210; add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); p.add_child(v); var top := HBoxContainer.new(); top.alignment = BoxContainer.ALIGNMENT_CENTER; top.add_theme_constant_override("separation", 8); v.add_child(top); top.add_child(Icons.role_badge(d.role, 26)); top.add_child(Look.label(d.name, 23, Look.CREAM, Look.bold))
	var who := Look.label("You" if own else "Bot" if x[2] == d.name else x[2], 17, c.lightened(0.35), Look.bold); who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(who)
	var ti := Look.label(d.title, 15, Look.DIM); ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ti.name = "title"; v.add_child(ti); tags[side].append(p)
func _turn(f: Fighter, by: float, now := false) -> void:
	f.cmd.yaw = PI + by
	if now: f.model.rotation.y = f.cmd.yaw; f.model.feet = f.cmd.yaw

func _words(place: String, kind: String) -> void:
	where = place
	for y in 2:                        # dark above and below, as in a film
		var b := ColorRect.new(); b.color = Color(0.02, 0.025, 0.045); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if y else Control.PRESET_TOP_WIDE); b.grow_vertical = Control.GROW_DIRECTION_BEGIN if y else Control.GROW_DIRECTION_END; b.custom_minimum_size.y = 64; add_child(b); move_child(b, 2)
	says = Look.label("", 34, Look.GOLD, Look.title_font); says.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); says.grow_horizontal = Control.GROW_DIRECTION_BOTH; says.offset_top = 9; add_child(says)
	var l := Look.label("%s  ·  %s" % [where, kind], 20, Look.CREAM, Look.bold); l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); l.grow_vertical = Control.GROW_DIRECTION_BEGIN; l.offset_left = 40; l.offset_bottom = -18; add_child(l)
	if can_skip: var s := Look.label("Click to skip", 17, Look.DIM); s.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); s.grow_horizontal = Control.GROW_DIRECTION_BEGIN; s.grow_vertical = Control.GROW_DIRECTION_BEGIN; s.offset_right = -40; s.offset_bottom = -20; add_child(s)
	vs = Control.new(); vs.set_anchors_preset(Control.PRESET_CENTER); vs.visible = false; vs.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(vs)
	var w := Look.label("VS", 104, Look.GOLD, Look.title_font); w.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.04)); w.add_theme_constant_override("outline_size", 22); w.reset_size(); w.position = Vector2(-w.get_minimum_size().x * 0.5, -230); vs.add_child(w)
	flash = ColorRect.new(); flash.color = Color(1, 0.96, 0.86, 0.0); flash.set_anchors_preset(Control.PRESET_FULL_RECT); flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(flash)

func _cut(k: int) -> void:
	shot = k; flash.color.a = 0.0 if k == 0 else 0.75; flash.create_tween().tween_property(flash, "color:a", 0.0, 0.3); Sfx.ui("horn", -9.0, [1.0, 0.88, 0.76][k])
	says.text = ["Your side", "Their side", where][k]
	for side in 2: for i in tags[side].size():
		tags[side][i].visible = false; tags[side][i].find_child("title", true, false).visible = k < 2
		if k == 2: came[Vector2i(side, i)] = true; men[side][i].visible = true; tags[side][i].custom_minimum_size.x = 0; _turn(men[side][i], -0.75 if side else 0.75, true)
	if k == 2:
		vs.visible = true; vs.scale = Vector2.ONE * 2.2; vs.modulate.a = 0.0; var tw := vs.create_tween().set_parallel(); tw.tween_property(vs, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(vs, "modulate:a", 1.0, 0.16); Sfx.ui("altar_good", -4.0, 0.8)

func _process(dt: float) -> void:
	if over: return
	t += minf(dt, 0.1); var k := 2 if t >= CUTS[2] else (1 if t >= CUTS[1] else 0)
	if k != shot: _cut(k)
	var u: float = t - CUTS[k]
	if k < 2:                          # along one side, slowly coming closer
		var x := APART * (k * 2 - 1); var way := 1.0 - k * 2.0; cam.look_at_from_position(Vector3(x + way * (1.5 - u * 0.5), 2.5, 13.6 - u * 0.35), Vector3(x, 1.15, 0))
		for i in men[k].size():
			var key := Vector2i(k, i)
			if not came.has(key) and u > 0.1 + i * 0.32:
				came[key] = true; var f: Fighter = men[k][i]; f.visible = true; f.model.arrive(); var p: Control = tags[k][i]; p.visible = true; p.modulate.a = 0.0; p.create_tween().tween_property(p, "modulate:a", 1.0, 0.22); Sfx.ui("count", -8.0, 1.1 + i * 0.12)
				get_tree().create_timer(FighterModel.COME + 0.15).timeout.connect(func(): if is_instance_valid(f) and f.is_inside_tree(): f.model.show_off())
	else:
		cam.look_at_from_position(Vector3(0, 3.0, [18.0, 20.5, 23.2][mini(maxi(sizes[0], sizes[1]), 3) - 1] - 1.2 * (1.0 - exp(-u * 1.6))), Vector3(0, 1.3, 0))
		for side in 2: for p in tags[side]: p.visible = true; p.modulate.a = minf(1.0, u * 4.0)
	_seat(k)
	if t >= LASTS - 0.2: _end()
func _seat(k: int) -> void:            # each card stands below its champion
	if size.x < 10.0 or not cam.is_inside_tree(): return
	for side in 2:
		if k < 2 and side != k: continue
		for i in tags[side].size():
			var p: Control = tags[side][i]; var spot := _spot(side, i); var at := cam.unproject_position(Vector3(spot.x, 0.0, 1.0)) * size / Vector2(sv.size); p.reset_size(); p.position = Vector2(at.x - p.size.x * 0.5, minf(at.y + (10.0 if k < 2 else 14.0), size.y - 74.0 - p.size.y))
func _end() -> void:
	if over: return
	over = true; done.emit()
func _gui_input(e: InputEvent) -> void: if can_skip and e is InputEventMouseButton and e.pressed: _end()
func skip() -> void: if can_skip: _end()
