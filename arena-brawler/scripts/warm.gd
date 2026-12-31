class_name Warm extends Node3D
## The first time a card draws a new kind of paint it stops to learn it, and the fight stops with it.
## So while a match is still dark, everything its champions can do is drawn once, under the floor, and the whole arena is looked at from above.
const DEEP := 9.0
static var skip := false         # pictures for a test, where nobody minds a late one
var view: View
var left := 5                    # pictures to go
var eye: Camera3D                # sees the whole arena
var done := Callable()
var shy := []                   # what the match keeps out of sight for now: shown once as well, and hidden again

static func go(v: View, bodies: Array, whole: bool, then := Callable()) -> void:
	if Fx.off or skip:
		if then.is_valid(): then.call()
		return
	var w := Warm.new(); w.view = v; w.done = then; v.add_child(w); w.process_mode = Node.PROCESS_MODE_ALWAYS
	var hold := Node3D.new(); w.add_child(hold); hold.process_mode = Node.PROCESS_MODE_DISABLED
	var at := Vector3(v.focus.x, 0, v.focus.z)
	if whole: w._common(hold, at)
	for b: Body in bodies:
		w._champion(hold, at, b)
		for f: String in Heroes.FORMS: if Heroes.FORMS[f] == b.hero: var o := Body.new(); o.setup(f); o.id = 999; w._champion(hold, at, o); hold.add_child(Art.model(o.d.model))   # and who they turn into
	hold.position.y = -DEEP
	for n: Node3D in hold.find_children("*", "Node3D", true, false): n.visible = true
	w._swarms(hold, v)
	if whole:
		w.shy = v.find_children("*", "Node3D", true, false).filter(func(n: Node3D) -> bool: return not n.visible); w._show(true)
		w.eye = Camera3D.new(); w.add_child(w.eye); w.eye.fov = 60.0; w.eye.far = 200.0; w.eye.position = at + Vector3(0, 62, 12); w.eye.look_at(at)

func _process(_dt: float) -> void:
	left -= 1
	if left >= 0:
		_show(true)
		if eye and left == 1: eye.make_current()   # first as in play, close enough for shadows, then all of it
		return
	_show(false)
	if eye: view.cam.make_current()
	if done.is_valid(): done.call()
	queue_free()

func _show(on: bool) -> void:
	for n in shy: if is_instance_valid(n): n.visible = on

func _swarms(m: Node3D, all: Node) -> void:   # sparks and dust are drawn as one swarm of little pictures, which counts as another paint; a swarm nobody has let go yet is empty, so each shows one here
	var had := {}
	for p: CPUParticles3D in all.find_children("*", "CPUParticles3D", true, false):
		var paint: Material = p.material_override if p.material_override else (p.mesh.surface_get_material(0) if p.mesh and p.mesh.get_surface_count() > 0 else null)
		if p.mesh == null or had.has([p.mesh, paint]): continue
		had[[p.mesh, paint]] = true
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = p.mesh; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY); mm.set_instance_color(0, Color.WHITE)
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = p.material_override; n.cast_shadow = p.cast_shadow; m.add_child(n); n.position = Vector3(view.focus.x, 0, view.focus.z)

func _common(m: Node3D, at: Vector3) -> void:   # what anybody's fight is full of
	var c := View.KIN
	Fx.ring(m, at, 1.0, c); Fx.blot(m, at, 1.0, c, 9.0); Fx.arc(m, at, 0.0, 2.0, 90.0, c); Fx.gust(m, at, 2.0, c); Fx.beam(m, at, at + Vector3.RIGHT, c); Fx.ray(m, at, at + Vector3.RIGHT, c, c, 1.0, 9.0); Fx.zap(m, at, at + Vector3.RIGHT); Fx.quake(m, at, 1.0, c)
	Shine.at(view, at, c, 9.0, 0.02, 1.0)   # whatever a lamp shines on is another paint
	Fx.burst(m, at, c); Fx.puff(m, at, 1.0, c); Fx.pop(m, at, c, 1.0); Fx.pop(m, at, c, 1.0, 4); Fx.petals(m, at, c); Fx.boom(m, at, 1.0, c); Fx.flame(m, at, 0.0, 2.0, 40.0)
	for i in 4: m.add_child(Fx.cumulus(Vector3.ONE, c, at, i))
	for i in 6: m.add_child(Fx.chip(Vector3.ONE, c, at, i))   # working out how a stone breaks takes a moment, too
	var ball := Fx.ball(Vector3.ONE, c, at); var own := Fx.ball(Vector3.ONE, c, at); own.material_override = Fx.spirit(c)
	var drop := Fx.ball(Vector3.ONE, c, at); drop.material_override = Fx.water(c, 0.5); var tail := Fx.comet(c, 0.4, 2.0)
	for n: Node3D in [ball, own, drop, tail, Fx.tell(c), Fx.mark(1.0, c), Fx.disc(1.0, c), Fx.streak(c, 0.5, 1.0), Fx.pillar(), Fx.feet(1.0, c, true), Volume.dome(1.0, 1.0, c, true), Volume.curtain(Volume.wedge(1.0, 60.0), 1.0, c, true), Fx.block(Vector3.ONE, c, at), Fx.block(Vector3.ONE, c, at, true)]: m.add_child(n); n.position = at
	for x: Material in [view.aim.material_override, view.flood.material_override, Fx.glow(c), Fx.glow(c, 0.5), Fx.gleam(c), Fx.plain(c), HitMark._paint()]:
		var n := Fx.ball(Vector3.ONE, c, at); n.material_override = x; m.add_child(n)
	var held := Node3D.new(); m.add_child(held); ball.reparent(held); Fx.outline(held, c)
	var ward := Ward.new(); m.add_child(ward)
	for k in Ward.LOOK.keys() + ["fury", "wind"]: ward._part(k)

func _champion(m: Node3D, at: Vector3, b: Body) -> void:
	for key: String in Guise.OF: if key.begins_with(b.hero + "."): var gu := Node3D.new(); m.add_child(gu); gu.position = at; Guise._make(gu, Guise.OF[key].what, Guise.OF[key].get("k", [])); var rm := ShaderMaterial.new(); rm.shader = Fx._shader("guise_rim", FighterModel.RIM); for x: MeshInstance3D in gu.find_children("*", "MeshInstance3D", true, false): x.material_overlay = rm if Guise.OF[key].how == "as" else null
	Volume.burst(m, at, {}, 1.0, 0.0, View.KIN, false, b.hero); Bursts.go(m, at, b.hero, 0, 1.0, true); Bursts.vanish(m, at, b.hero, false)
	Gait.scatter(m, at, b, 4, 9.0)
	if b.id < view.men.size(): Spectacle.use(m, view.men[b.id], view.men)
	if b.id < view.men.size() and view.men[b.id].model.mats:   # fallen, and half gone
		for thin in [false, true]:
			var skin := (view.men[b.id].model.mats[0] as BaseMaterial3D).duplicate() as BaseMaterial3D; var n := Fx.ball(Vector3.ONE, Color.WHITE, at); n.material_override = skin; skin.next_pass = null; skin.emission_enabled = thin; m.add_child(n)
			if thin: skin.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; skin.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	var marks := {}
	for s in Body.SLOTS:
		if not b.abil.get(s) is Dictionary: continue
		_read(b.abil[s], marks)
	for x in marks:
		if marks[x] == "look": m.add_child(view._ink({"a": {"look": x}, "rad": 1.0, "team": b.team, "by": b.id, "side": Vector2.RIGHT}))
		else: Fx.drop(m, at, 1.0, x, View.KIN)
func _read(d: Dictionary, marks: Dictionary) -> void:   # the ground it paints and what comes down on it, however deep it is written
	if d.get("look", "") is String and (d.get("kind", "") == "zone" or d.get("look", "") in Spectacle.GROUND) and d.get("look", "") != "": marks[d.look] = "look"
	if d.get("boom", "") is String and d.get("boom", "") != "": marks[d.boom] = "boom"
	for k in d: if d[k] is Dictionary: _read(d[k], marks)
