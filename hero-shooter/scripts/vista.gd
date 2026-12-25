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
	for s in [[11.0, -0.9], [10.2, -0.6], [9.4, -0.3]]: _disc(s[0], s[1])
	for i in 7:
		var a := PI + (i - 3) * 0.42; var p := Vector3(sin(a) * 8.2, 0, cos(a) * 8.2)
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

func empty() -> void: for c in cast.get_children(): c.queue_free()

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
