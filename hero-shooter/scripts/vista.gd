class_name Vista
extends SubViewportContainer
## The place behind the menus: a terrace in the evening, mountains beyond, and fighters standing about on it.
const LINE := [["hades", 2.35, -1.3], ["persephone", 1.05, 0.3], ["hyacinthus", 3.3, 0.3], ["hun_batz", -0.25, -0.7], ["ah_puch", 4.6, -0.7]]
var view := SubViewport.new()
var world := Node3D.new()
var cast := Node3D.new()          # who stands there now
var cam := Camera3D.new()
var home := Vector3(0, 1.75, 7.4)
var look := Vector3(0, 1.45, 0)
var t := 0.0

func _init() -> void:
	stretch = true; stretch_shrink = 1 if Settings.soft else 2; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_preset(Control.PRESET_FULL_RECT)
	view.own_world_3d = true; view.msaa_3d = Viewport.MSAA_4X if Settings.soft else Viewport.MSAA_DISABLED; add_child(view); view.add_child(world); world.add_child(cast)
	cam.fov = 42.0; cam.far = 420.0; world.add_child(cam); cam.position = home

func _ready() -> void:
	var was: String = Arena.look; Arena.look = "olympus"; Arena.heavens(world, "dusk"); Arena.beyond(world, "olympus", 24.0, 24.0, 4, 0.42)
	for x: Node in world.get_children(): if x is Node3D and x.position.z < 0.0 and x.position.length() < 90.0 and absf(x.position.x) < 40.0 and x.find_child("roof*", true, false): x.queue_free()   # made for the horizon, and too plain this near
	_temple(Vector3(3.4, -1.3, -26.0))
	for s in [[11.0, -0.9], [10.2, -0.6], [9.4, -0.3]]: _disc(s[0], s[1])
	for i in 7:
		var a := PI + (i - 3) * 0.42; var p := Vector3(sin(a), 0, cos(a)) * (8.2 if absi(i - 3) < 3 else 10.5)
		if i != 3: _column(p, 4.3 if i != 1 else 1.7)
	Arena.put(world, "altar", Vector3(0.4, 0, -5.4), 0.0, 1.25)
	var f := Fx.fire(); Fx.fire_col(f, Color(1, 0.66, 0.3)); f.position = Vector3(0.4, 1.55, -5.4); world.add_child(f)
	var l := OmniLight3D.new(); l.position = Vector3(0.4, 2.8, -4.6); l.omni_range = 9.0; l.light_energy = 1.6; l.light_color = Color(1, 0.66, 0.36); world.add_child(l)
	var face := DirectionalLight3D.new(); face.rotation = Vector3(-0.45, 0.5, 0); face.light_energy = 0.55; face.light_color = Color(1, 0.88, 0.78); world.add_child(face)   # so faces are never in the dark
	for x in [[-9.6, -10.5, 1.0], [9.9, -11.5, 1.1], [13.0, -8.0, 0.9]]: Arena.put(world, "cypress", Vector3(x[0], -1.4, x[1]), 0.0, x[2])
	for i in 9: Arena.put(world, ["bloom_pink", "bloom_white", "bloom_violet"][i % 3], Vector3(-4.6 + i * 1.25 + sin(i * 7.0) * 0.3, 0, -4.4 + cos(i * 3.0) * 0.8), i * 1.3, 0.8)
	Arena.look = was   # a match may be waiting behind the menu

func _disc(r: float, y: float) -> void:
	var c := MeshInstance3D.new(); c.mesh = Round.turned([[0.0, 0.0], [r - 0.2, 0.0], [r, 0.08], [r, 0.22], [r - 0.08, 0.3], [0.0, 0.3]], 72); c.position.y = y; c.material_override = Surface.mat("marble_floor", Color(0.86, 0.84, 0.86)); world.add_child(c)

func _temple(at: Vector3) -> void:   # six columns and a gable, with a lamp burning behind them
	var n := Node3D.new(); n.position = at; world.add_child(n); var stone := Surface.mat("marble_plain", Color(0.93, 0.90, 0.88)); var wall := Surface.mat("marble_wall", Color(0.80, 0.72, 0.74)); var tile := Surface.mat("roof_tile", Color(2.3, 0.98, 0.62)); var gold := Surface.mat("gold")
	var add := func(mesh: Mesh, m: Material, p: Vector3) -> void: var c := MeshInstance3D.new(); c.mesh = mesh; c.material_override = m; c.position = p; n.add_child(c)
	for i in 3: add.call(Round.box(Vector3(19.4 - i * 1.1, 0.42, 11.4 - i * 1.1)), stone, Vector3(0, 0.21 + i * 0.42, -4.0))
	for i in 6:
		var x := -7.5 + i * 3.0
		for z: float in [0.0, -8.0]:
			add.call(Round.turned([[0.86, 0.0], [0.92, 0.1], [0.84, 0.24], [0.70, 0.32], [0.72, 0.42]]), stone, Vector3(x, 1.26, z)); add.call(Round.pillar(5.4, 0.70, 0.58, 16), stone, Vector3(x, 1.6, z))
			add.call(Round.turned([[0.58, 0.0], [0.66, 0.08], [0.60, 0.17], [0.78, 0.33], [0.94, 0.42]]), stone, Vector3(x, 6.95, z)); add.call(Round.box(Vector3(2.0, 0.34, 2.0)), stone, Vector3(x, 7.5, z))
	for s: float in [-1.0, 1.0]: add.call(Round.box(Vector3(5.6, 6.4, 0.5)), wall, Vector3(s * 4.6, 4.4, -2.6)); add.call(Round.box(Vector3(0.5, 6.4, 5.4)), wall, Vector3(s * 7.2, 4.4, -5.2))
	add.call(Round.box(Vector3(3.8, 1.5, 0.5)), wall, Vector3(0, 6.9, -2.6)); add.call(Round.box(Vector3(14.0, 6.4, 0.5)), wall, Vector3(0, 4.4, -7.4))
	add.call(Round.box(Vector3(17.6, 0.8, 10.0)), stone, Vector3(0, 8.05, -4.0)); add.call(Round.box(Vector3(17.2, 0.75, 9.6)), Surface.mat("marble_plain", Color(0.52, 0.56, 0.78)), Vector3(0, 8.8, -4.0)); add.call(Round.box(Vector3(18.4, 0.36, 10.8)), stone, Vector3(0, 9.32, -4.0))
	for i in 12: add.call(Round.box(Vector3(0.72, 0.62, 0.2)), stone, Vector3(-7.7 + i * 1.4, 8.8, 0.85))
	var face := SurfaceTool.new(); face.begin(Mesh.PRIMITIVE_TRIANGLES); face.set_normal(Vector3.BACK); for v in [Vector3(-8.7, 0, 0), Vector3(0, 2.9, 0), Vector3(8.7, 0, 0)]: face.set_uv(Vector2(v.x, v.y)); face.add_vertex(v)
	add.call(face.commit(), Surface.mat("marble_plain", Color(0.62, 0.62, 0.80)), Vector3(0, 9.5, 0.7))
	var sun := MeshInstance3D.new(); sun.mesh = Round.turned([[0.0, 0.0], [0.8, 0.0], [0.86, 0.08], [0.7, 0.2], [0.5, 0.16], [0.42, 0.26], [0.0, 0.32]], 40); sun.material_override = gold; sun.rotation.x = PI * 0.5; sun.position = Vector3(0, 10.55, 0.72); n.add_child(sun)
	for s: float in [-1.0, 1.0]:   # the two slopes, each with its marble edge
		var up := atan2(3.1, 9.4); var long := 9.9
		for k: Array in [[Vector3(long, 0.28, 11.2), tile, -4.0, 0.30], [Vector3(long, 0.5, 0.45), stone, 1.42, 0.18]]:
			var c := MeshInstance3D.new(); c.mesh = Round.box(k[0]); c.material_override = k[1]; c.rotation.z = -s * up; c.position = Vector3(s * 4.7, 9.55 + 1.55 + k[3], k[2]); n.add_child(c)
	var glow := OmniLight3D.new(); glow.position = Vector3(0, 4.0, -4.6); glow.omni_range = 9.0; glow.light_energy = 2.4; glow.light_color = Color(1, 0.62, 0.32); n.add_child(glow)

func _column(p: Vector3, tall: float) -> void:
	var m := Surface.mat("marble_plain")
	for e in [[Round.turned([[0.74, 0.0], [0.80, 0.1], [0.74, 0.22], [0.60, 0.28], [0.62, 0.38]]), 0.0], [Round.pillar(tall, 0.6, 0.5, 14), 0.3]]:
		var c := MeshInstance3D.new(); c.mesh = e[0]; c.material_override = m; c.position = p + Vector3.UP * e[1]; world.add_child(c)
	if tall < 3.0: return   # a broken one
	var top := MeshInstance3D.new(); top.mesh = Round.turned([[0.5, 0.0], [0.56, 0.07], [0.52, 0.15], [0.66, 0.29], [0.82, 0.37]]); top.material_override = m; top.position = p + Vector3.UP * (tall + 0.25); world.add_child(top)
	var cap := MeshInstance3D.new(); cap.mesh = Round.box(Vector3(1.75, 0.34, 1.75)); cap.material_override = m; cap.position = p + Vector3.UP * (tall + 0.78); world.add_child(cap)

func fighter(hero: String, at: Vector3, yaw := PI) -> Node3D:
	var d: Dictionary = Heroes.DATA[hero]; var x := Art.prop(d.model)
	if x == null: return null
	x.scale = Vector3.ONE * d.h / (d.top / 16.0); x.position = at; x.rotation.y = yaw; cast.add_child(x); Sway.wear(x); Stance.take(x, hero)
	return x

func plinth(at: Vector3) -> void:
	var b := MeshInstance3D.new(); b.name = "Plinth"; b.mesh = Round.turned([[0.0, 0.0], [1.08, 0.0], [1.12, 0.05], [1.0, 0.11], [1.0, 0.17], [1.08, 0.22], [1.02, 0.25], [0.0, 0.25]], 48); b.material_override = Surface.mat("marble_plain"); b.position = at; cast.add_child(b)

func shown(hero: String) -> Node3D:   # the one being chosen: on a plinth, clear of the portraits below
	var at := Vector3(-3.25, 0, 0.3)
	if not cast.has_node("Plinth"): plinth(at)
	return fighter(hero, at + Vector3.UP * 0.25)

func empty() -> void: for c in cast.get_children(): cast.remove_child(c); c.queue_free()

func line_up() -> void:   # the title: five together
	empty(); home = Vector3(0, 1.75, 7.4); look = Vector3(0, 1.45, 0)
	for l in LINE: fighter(l[0], Vector3(l[1], 0, l[2]), PI - (l[1] - 1.5) * 0.09)

func winners(five: Array, best: int) -> void:   # the end of a match: the side that won, and the one who did most a step ahead and higher
	empty(); home = Vector3(0, 1.7, 8.2); look = Vector3(0, 1.75, 0)
	var spots := [[-1.75, -0.9], [1.75, -0.9], [-3.4, -1.9], [3.4, -1.9]]; var k := 0
	for i in five.size():
		var on: float = 0.55 if i == best else 0.0; var at: Array = [0.0, 0.5] if i == best else spots[k]; k += int(i != best)
		var x := fighter(five[i], Vector3(at[0], on, at[1]), PI - at[0] * 0.06)
		if x == null: continue
		if i == best:
			var b := MeshInstance3D.new(); b.mesh = Round.turned([[0.0, 0.0], [1.2, 0.0], [1.25, 0.1], [1.1, 0.2], [1.1, 0.42], [1.2, 0.5], [1.12, 0.55], [0.0, 0.55]], 48); b.material_override = Surface.mat("marble_plain"); b.position = Vector3(at[0], 0, at[1]); cast.add_child(b)
		var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false); var idle := ""; var show_ := ""
		for a in ap.get_animation_list():
			if "idle" in a: idle = a
			if "habit" in a or show_ == "" and "cast" in a: show_ = a
		if show_: ap.animation_finished.connect(func(_n): ap.play(idle, 0.4)); get_tree().create_timer(0.5 if i == best else 0.9 + k * 0.45, true, false, true).timeout.connect(func(): if is_instance_valid(ap): ap.play(show_, 0.3))
	var fall := Effect.burst("fx_petal", Color(1, 0.8, 0.45), 60, 2.0, 0.22, 5.0); fall.one_shot = false; fall.explosiveness = 0.0; fall.gravity = Vector3(0, -1.1, 0); fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; fall.emission_box_extents = Vector3(6, 0.3, 2); fall.position = Vector3(0, 5.2, 0.5); cast.add_child(fall)

func star(hero: String) -> void:   # one fighter alone, seen from below while the picture closes in: whose moment it was
	empty(); home = Vector3(-0.9, 0.75, 6.0); look = Vector3(-0.55, 1.5, 0)
	var x := fighter(hero, Vector3(1.15, 0.3, 0.4), PI - 0.32)
	if x == null: return
	var tall: float = Heroes.DATA[hero].h; look.y = 0.35 + tall * 0.58
	var b := MeshInstance3D.new(); b.mesh = Round.turned([[0.0, 0.0], [1.3, 0.0], [1.35, 0.08], [1.25, 0.24], [1.15, 0.3], [0.0, 0.3]], 48); b.material_override = Surface.mat("marble_plain"); b.position = Vector3(1.15, 0, 0.4); cast.add_child(b)
	var ap: AnimationPlayer = x.find_child("AnimationPlayer", true, false); var idle := ""; var show_ := ""
	for a in ap.get_animation_list():
		if "idle" in a: idle = a
		if "habit" in a or show_ == "" and "cast" in a: show_ = a
	if show_: ap.animation_finished.connect(func(_n): ap.play(idle, 0.4)); get_tree().create_timer(0.7).timeout.connect(func(): if is_instance_valid(ap): ap.play(show_, 0.25))
	create_tween().tween_property(self, "home", Vector3(-0.5, 0.95, 3.1 + tall * 0.55), 3.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _process(dt: float) -> void:
	t += dt; cam.position = home + Vector3(sin(t * 0.16) * 0.35, sin(t * 0.11) * 0.08, 0); cam.look_at(look + Vector3(sin(t * 0.16) * 0.12, 0, 0))
