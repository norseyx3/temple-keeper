class_name Podium
extends Control
## The last page of a match: the three best of either side on three steps, the most valuable in the middle and highest.
const STEPS := [[0.0, 1.55, 1.5], [-3.35, 0.95, 1.35], [3.35, 0.72, 1.35]]   # where each stands: across, how high, how wide
const COMES := [1.5, 0.8, 0.2]   # third first, the best last
## What a match is worth. Mending counts for more than hurting because there is less of it; taking blows for your side counts a little.
const WORTH := {"kills": 60.0, "helps": 40.0, "falls": -35.0, "dmg": 0.12, "heal": 0.17, "taken": 0.05, "orbs": 30.0}
const WON := 60.0
var sim: Sim; var me := -1; var side := 0
var best: Array = []             # the bodies, best first
var men: Array = []; var tags: Array = []; var cam: Camera3D; var t := 0.0; var came := [false, false, false]; var world: Node3D; var sv: SubViewport
var next_show := 3.4; var blows := []

static func worth(b: Body, won: bool) -> float:
	var x := WON if won else 0.0
	for k in WORTH: x += float(b.tally.get(k, 0)) * WORTH[k]
	return maxf(x, 0.0)
static func ranked(s: Sim) -> Array:
	var win := -1 if s.state != Sim.DONE else 0 if s.score[0] > s.score[1] else 1; var l := s.bodies.duplicate()   # nobody has won before the end
	l.sort_custom(func(a, b): return worth(a, a.team == win) > worth(b, b.team == win)); return l
static func praise(s: Sim, b: Body) -> String:   # the one thing they did best in this match
	for x in [["kills", "Most takedowns"], ["heal", "Most healing"], ["dmg", "Most damage"], ["helps", "Most assists"], ["taken", "Most damage taken"], ["orbs", "Ambrosia thief"]]:
		if float(b.tally[x[0]]) > 0.0 and s.bodies.all(func(o): return o == b or float(o.tally[x[0]]) < float(b.tally[x[0]])): return x[1]
	return "Never fell" if b.tally.falls == 0 else "Always in the thick of it"

func setup(s: Sim, who: int) -> void:
	sim = s; me = who; side = s.bodies[me].team; best = ranked(s).slice(0, 3)
	set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sc := SubViewportContainer.new(); sc.set_anchors_preset(Control.PRESET_FULL_RECT); sc.stretch = true; sc.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(sc)
	sv = SubViewport.new(); sv.own_world_3d = true; sv.transparent_bg = true; var win := (Engine.get_main_loop() as SceneTree).root; sv.msaa_3d = win.msaa_3d; sv.scaling_3d_scale = win.scaling_3d_scale; sc.add_child(sv)
	world = Node3D.new(); sv.add_child(world); Look.light(world)
	var lamp := DirectionalLight3D.new(); lamp.light_color = Color(1, 0.93, 0.82); lamp.light_energy = 0.75; lamp.rotation = Vector3(-0.35, 0.3, 0); world.add_child(lamp)   # on their faces
	cam = Camera3D.new(); world.add_child(cam); cam.fov = 34.0; cam.look_at_from_position(Vector3(0, 4.3, 13.9), Vector3(0, 1.8, 0)); cam.make_current()
	_stone(ArenaView.drum(6.9, 0.5), Color(0.5, 0.46, 0.62), Vector3(0, -0.5, 0)); world.add_child(Fx.hoop(6.35, 0.1, Look.GOLD, Vector3(0, 0.0, 0), false)); world.add_child(Fx.hoop(5.95, 0.05, Look.GOLD, Vector3(0, 0.0, 0), false))
	for i in 4: var x := -5.6 + i * 3.73; _pillar(Vector3(x, 0, -3.4))
	_hall()
	var tall := 0.0
	for i in best.size():
		var b: Body = best[i]; var st: Array = STEPS[i]; var c := colour(b)
		_stone(ArenaView.drum(st[2], st[1]), Color(0.86, 0.8, 0.78) if i == 0 else Color(0.7, 0.68, 0.8), Vector3(st[0], 0, 0))
		world.add_child(Fx.hoop(st[2] - 0.16, 0.09, [Color(1, 0.76, 0.26), Color(0.74, 0.8, 0.9), Color(0.84, 0.5, 0.27)][i], Vector3(st[0], st[1], 0), false)); world.add_child(Fx.hoop(st[2] + 0.2, 0.1, c, Vector3(st[0], 0.03, 0)))
		var n := Label3D.new(); n.text = ["I", "II", "III"][i]; n.font = Look.title_font; n.font_size = 96; n.pixel_size = [0.0085, 0.0062, 0.0046][i]; n.modulate = Color(0.25, 0.2, 0.16); n.outline_size = 0; world.add_child(n); n.position = Vector3(st[0], st[1] * (0.66 if i == 0 else 0.5) + 0.02, st[2] * 0.97)
		var twin := Sim.new("olympus", 1).add(b.hero, 0); var f := Fighter.new(); world.add_child(f); f.setup(twin, world, c, true, true); f.marks.visible = false; f.position = Vector3(st[0], st[1] + 0.03, 0); f.visible = false
		f.cmd.yaw = PI + [0.0, -0.22, 0.22][i]; f.model.rotation.y = f.cmd.yaw; f.model.feet = f.cmd.yaw; if i == 0: f.scale = Vector3.ONE * 1.12
		men.append(f); tags.append(_tag(b, i)); tall = maxf(tall, st[1] + f._crown() * f.scale.y)
	var off := clampf((tall - 1.8) / 3.33, 1.0, 1.4); cam.look_at_from_position(Vector3(0, 1.8 + 2.5 * off, 13.9 * off), Vector3(0, 1.8, 0))   # far enough away that no hat stands in front of the word above them
	resized.connect(_seat)

## Behind them: the evening sky with light going round behind the best one, and the stands, dark enough that nobody competes with the winners.
const SKY := "shader_type spatial; render_mode unshaded, fog_disabled, shadows_disabled; uniform vec4 low : source_color; uniform vec4 high : source_color; uniform vec4 ray : source_color;
void fragment(){ vec2 p = (UV - vec2(0.5, 0.52)) * vec2(2.4, 1.0); float d = length(p); vec3 c = mix(low.rgb, high.rgb, smoothstep(0.62, 0.05, UV.y)); float a = atan(p.y, p.x);
 float r = smoothstep(-0.15, 0.5, sin(a * 9.0 + TIME * 0.16)) * 0.6 + smoothstep(0.0, 0.6, sin(a * 14.0 - TIME * 0.11)) * 0.4; c = mix(c, ray.rgb, r * 0.3 * smoothstep(0.75, 0.1, d)); c = mix(c, ray.rgb, 0.55 * exp(-d * d * 22.0)); ALBEDO = c; }"
var crowd: ShaderMaterial
func _hall() -> void:
	var won: bool = sim.score[side] > sim.score[1 - side]
	var sky := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(60, 25); sky.mesh = q; sky.position = Vector3(0, 3.0, -17); world.add_child(sky)
	var m := ShaderMaterial.new(); m.shader = Fx._shader("evening", SKY); sky.material_override = m; m.set_shader_parameter("low", Color(0.3, 0.2, 0.36) if won else Color(0.2, 0.14, 0.22)); m.set_shader_parameter("high", Color(0.09, 0.09, 0.2) if won else Color(0.07, 0.06, 0.12)); m.set_shader_parameter("ray", Color(0.95, 0.66, 0.4) if won else Color(0.55, 0.3, 0.36))
	var stone := StandardMaterial3D.new(); stone.albedo_color = Color(0.2, 0.18, 0.3); stone.roughness = 1.0; stone.metallic_specular = 0.0; var at := []; var rng := RandomNumberGenerator.new(); rng.seed = 7
	for k in 4:
		var far := 10.5 + k * 1.7; var y := 0.1 + k * 0.72
		for part in [[-2.72, -1.98], [-1.93, -1.21], [-1.16, -0.42]]:   # stairs between them
			var t0 := MeshInstance3D.new(); t0.mesh = ArenaView.tier(part[0], part[1], 14, y, far, far * 0.86); t0.material_override = stone; world.add_child(t0)
			for i in 9: if rng.randf() < 0.85: var a := lerpf(part[0], part[1], (i + 0.5 + rng.randf_range(-0.2, 0.2)) / 9.0); at.append(Vector3(cos(a) * far, y, sin(a) * far * 0.86))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.instance_count = at.size(); mm.mesh = ArenaView._person(); var kin := View.team_of(true)
	for i in at.size():
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(at[i].x, at[i].z)).scaled(Vector3.ONE * 1.15), at[i])); mm.set_instance_color(i, Color(0.3, 0.27, 0.4).lerp(kin.darkened(0.45), rng.randf() * 0.6)); mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var c := MultiMeshInstance3D.new(); c.multimesh = mm; crowd = ShaderMaterial.new(); crowd.shader = Fx._shader("crowd", ArenaView.CROWD); crowd.set_shader_parameter("dim", 0.42); c.material_override = crowd; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(c)

func colour(b: Body) -> Color: return View.MINE if b.id == me else (View.team_of(b.team == side))
func _stone(line: Array, tint: Color, at: Vector3, grooves := -1) -> void:
	var m := ArenaView.turned(line, tint, "marble_plain", grooves); world.add_child(m); m.position = at
func _pillar(at: Vector3) -> void:   # the arena's own columns, taller
	_stone(ArenaView.COLUMN.map(func(x): return [x[0] * 0.72, x[1] if x[1] < 1.0 else x[1] + 1.9]), Color(0.42, 0.4, 0.56), at, 7)

func _tag(b: Body, i: int) -> Control:   # who, and what for
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _card(colour(b))); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.modulate.a = 0.0; add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); p.add_child(v)
	if i == 0: _line(v, "MVP", 34, Look.GOLD, Look.title_font)
	var top := HBoxContainer.new(); top.alignment = BoxContainer.ALIGNMENT_CENTER; top.add_theme_constant_override("separation", 8); v.add_child(top); top.add_child(Icons.role_badge(b.d.role, 26)); top.add_child(Look.label(b.name + ("  (you)" if b.id == me else ""), 24 if i == 0 else 20, Look.CREAM, Look.bold))
	if b.name != b.d.name: _line(v, b.d.name, 15, Look.DIM)
	_line(v, praise(sim, b), 17, colour(b).lightened(0.3), Look.bold)
	_line(v, "  ·  ".join([[b.tally.kills, "takedown"], [b.tally.helps, "assist"], [b.tally.falls, "fall"]].map(func(x): return "%d %s%s" % [x[0], x[1], "" if x[0] == 1 else "s"])), 15, Look.CREAM)
	_line(v, "%d damage  ·  %d taken  ·  %d healed" % [roundi(b.tally.dmg), roundi(b.tally.taken), roundi(b.tally.heal)], 15, Look.CREAM)
	_line(v, "%d points" % roundi(worth(b, sim.score[b.team] > sim.score[1 - b.team])), 17, Look.GOLD, Look.bold); return p
func _card(c: Color) -> StyleBoxFlat:
	var b := Look.box(Color(0.05, 0.06, 0.1, 0.88), c.darkened(0.1), 2, 12); b.set_corner_radius_all(14); return b
func _line(v: Control, s: String, size_: int, c: Color, f: Font = null) -> void:
	var l := Look.label(s, size_, c, f); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)

func _seat() -> void:   # the cards stand under their champions
	if size.x < 10.0 or not cam.is_inside_tree(): return
	for i in tags.size():
		var at := cam.unproject_position(Vector3(STEPS[i][0], 0.0, 1.6)) * size / Vector2(sv.size); var p: Control = tags[i]; p.reset_size(); p.position = Vector2(at.x - p.size.x * 0.5 + [0.0, -40.0, 40.0][i], minf(at.y + 4.0, size.y - p.size.y - 84.0))

func _process(dt: float) -> void:
	t += dt; _seat(); if crowd: crowd.set_shader_parameter("cheer", clampf((t - COMES[0]) * 1.5, 0.0, 1.0) * (0.75 + 0.25 * sin(t * 0.7)))
	for i in men.size():
		if not came[i] and t > COMES[i]:
			came[i] = true; var f: Fighter = men[i]; f.visible = true; f.model.arrive(); var b: Body = f.b; var at := f.position; var tw := create_tween(); tw.tween_interval(FighterModel.COME * 0.9)
			tw.tween_callback(func(): Gait.scatter(world, at, b, 24 if i == 0 else 12, 1.0); Sfx.ui("altar_good" if i == 0 else "count", -4.0 if i == 0 else -8.0, 1.0 if i else 1.1); if i == 0: _confetti())
			tw.tween_property(tags[i], "modulate:a", 1.0, 0.25)
	if blows and t >= blows[0][0]: men[0].model.blow(blows.pop_front()[1], 0.25)
	if t > next_show and men:   # the best one goes on showing off; the others join in now and then
		next_show = t + 2.6; var f: Fighter = men[0]; var n := f.model.chain.size()
		if int(t / 2.6) % 3 == 0: for x in men: x.model.show_off()
		elif n > 0: for k in mini(n, 3): blows.append([t + k * 0.55, k])
		else: f.model.attack(0.8, "cast")
func _confetti() -> void:
	for k in 3:
		var p := CPUParticles3D.new(); var m := QuadMesh.new(); m.size = Vector2(0.13, 0.19); var paint := Fx.glow([Color(1, 0.82, 0.35), colour(best[0]).lightened(0.15), Color(1, 0.96, 0.88)][k]).duplicate() as StandardMaterial3D; paint.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material = paint; p.set_particle_flag(CPUParticles3D.PARTICLE_FLAG_ROTATE_Y, true)   # slips of paper that turn as they fall
		p.mesh = m; p.amount = 26; p.lifetime = 4.5; p.preprocess = 0.0; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(6.5, 0.2, 1.8)
		p.direction = Vector3.DOWN; p.spread = 25.0; p.initial_velocity_min = 0.6; p.initial_velocity_max = 1.4; p.gravity = Vector3(0, -0.5, 0); p.angle_max = 360.0; p.angular_velocity_min = -260.0; p.angular_velocity_max = 260.0; p.scale_amount_min = 0.7; p.scale_amount_max = 1.15; world.add_child(p); p.position = Vector3(0, 7.2, 0.4)
