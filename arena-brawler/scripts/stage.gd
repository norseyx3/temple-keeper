class_name Stage
extends SubViewportContainer
## A champion on a small turntable, for the page about them: they stand, walk a little, and show their main attack.
var f: Fighter; var t := 0.0; var at := -1; var blows := 0

func _init(hero: String, wide: int, tall: int) -> void:
	custom_minimum_size = Vector2(wide, tall); stretch = true; mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sv := SubViewport.new(); sv.own_world_3d = true; sv.transparent_bg = true; sv.size = Vector2i(wide, tall); sv.msaa_3d = Viewport.MSAA_4X; add_child(sv)
	var v := Node3D.new(); sv.add_child(v); Look.light(v)
	var b := Sim.new("olympus", 1).add(hero, 0); f = Fighter.new(); v.add_child(f); f.setup(b, v, b.d.color, true, true); f.marks.visible = false
	var big: float = maxf(b.d.h * Fighter.BIG, 2.4); var c := Camera3D.new(); v.add_child(c)
	c.look_at_from_position(Vector3(0, big * 0.95, 7.0), Vector3(0, big * 0.54, 0)); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = big * 1.24; f.cmd.yaw = PI - 0.45; f.model.rotation.y = f.cmd.yaw; f.model.feet = f.cmd.yaw; blows = maxi(1, f.model.chain.size())

func _process(dt: float) -> void:
	t += dt; f.cmd.yaw = PI - 0.45 + 0.35 * sin(t * 0.5); var turn := fposmod(t, 7.5)
	f.velocity = f.facing_yaw() * 4.4 if turn > 1.6 and turn < 4.4 else Vector3.ZERO
	var k := int((turn - 4.8) / 0.62) if turn > 4.8 else -1
	if k != at:
		at = k
		if k < 0 or k >= mini(blows, 3): return
		if f.model.chain: f.model.blow(k, 0.26)
		else: f.model.attack(0.6, f.b.d.m1.get("anim", "attack"))
