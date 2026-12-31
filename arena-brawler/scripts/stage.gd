class_name Stage
extends SubViewportContainer
## A champion on a small turntable, for the page about them: they stand, walk a little, and show their main attack.
var f: Fighter; var t := 0.0; var at := -1; var blows := 0; var showing := 0.0; var eye: Camera3D

var plinth: Array = []
var span := 1.0                  # how far they reach to either side
func _init(hero: String, wide: int, tall: int) -> void:
	custom_minimum_size = Vector2(wide, tall); stretch = true; mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sv := SubViewport.new(); sv.own_world_3d = true; sv.transparent_bg = true; sv.size = Vector2i(wide, tall); sv.msaa_3d = Viewport.MSAA_4X; add_child(sv)
	var v := Node3D.new(); sv.add_child(v); Look.light(v)
	var b := Sim.new("olympus", 1).add(hero, 0); f = Fighter.new(); v.add_child(f); f.setup(b, v, b.d.color, true, true); f.marks.visible = false
	var big: float = maxf(b.d.h * Fighter.BIG, 2.4)
	for m in f.model.meshes:   # hats, crowns and drums count too
		var x := Transform3D(); var n: Node3D = m
		while n != f: x = n.transform * x; n = n.get_parent()
		var bb: AABB = x * m.get_aabb(); big = maxf(big, bb.end.y * 0.92); span = maxf(span, maxf(absf(bb.position.x), absf(bb.end.x)))
	var c := Camera3D.new(); v.add_child(c); eye = c
	c.look_at_from_position(Vector3(0, big * 0.5 + 1.3, 7.0), Vector3(0, big * 0.53, 0)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = big * 1.5
	var fill := DirectionalLight3D.new(); fill.rotation = Vector3(-0.35, -0.5, 0); fill.light_energy = 0.75; fill.light_color = Color(1, 0.95, 0.88); v.add_child(fill)   # light on the face
	if wide > 300: var base := ArenaView.turned(ArenaView.drum(big * 0.62, 0.34), Color(0.5, 0.48, 0.6)); base.position.y = -0.39; v.add_child(base); v.add_child(Fx.hoop(big * 0.55, 0.07, b.d.color.lightened(0.15), Vector3(0, -0.05, 0))); plinth = [base, v.get_child(-1)]   # a plinth, ringed in their colour
	f.cmd.yaw = PI - 0.45; f.model.rotation.y = f.cmd.yaw; f.model.feet = f.cmd.yaw; blows = maxi(1, f.model.chain.size())

func play(slot: String) -> void:   # the ability somebody is pointing at, there and then
	var a: Dictionary = f.b.abil[slot]; showing = maxf(1.6, f.b.cast_time(slot) + 1.2); f.velocity = Vector3.ZERO; at = -1
	if slot == "m1" and f.model.chain: f.model.blow(0, 0.26)
	else: f.model.act(slot, a, f.b.cast_time(slot))
func _process(dt: float) -> void:
	if showing > 0.0: showing -= dt; t = 0.0; f.cmd.yaw = PI - 0.45; return
	t += dt; f.cmd.yaw = PI - 0.45 + 0.35 * sin(t * 0.5); var turn := fposmod(t, 7.5)
	f.velocity = f.facing_yaw() * 4.4 if turn > 1.6 and turn < 4.4 else Vector3.ZERO
	var k := int((turn - 4.8) / 0.62) if turn > 4.8 else -1
	if k != at:
		at = k
		if k < 0 or k >= mini(blows, 3): return
		if f.model.chain: f.model.blow(k, 0.26)
		else: f.model.attack(0.6, f.b.d.m1.get("anim", "attack"))
