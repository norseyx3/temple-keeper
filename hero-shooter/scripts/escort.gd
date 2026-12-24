class_name Escort
extends Node3D
## Those who gather round a fighter: the dead round Hades while his ward stands, Hephaestus' golden handmaids for two seconds.
var f: Fighter
var secs := 2.0
var ward := false      # they stay for as long as the ward does
var turn := 0.0        # how fast they circle
var t := 0.0
var here := 0.0        # how much they are there, 0 to 1
var them: Array[Node3D] = []

static func gather(who: Fighter, what: String, n: int, for_: float, with_ward: bool, circling: float) -> void:
	for x in who.get_children(): if x is Escort: x.queue_free()
	var e := Escort.new(); e.f = who; e.secs = for_; e.ward = with_ward; e.turn = circling; who.add_child(e)
	for i in n:
		var p := Art.prop(what); if p == null: return
		e.add_child(p); e.them.append(p)
		for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transparency = 0.35 if what == "shade" else 0.0
	e._place()

func _process(dt: float) -> void:
	t += dt
	var stay := f.alive and t < secs and (not ward or f.ward > 0.0 or t < 0.3)
	here = move_toward(here, 1.0 if stay else 0.0, dt * (5.0 if stay else 3.5))
	if not stay and here <= 0.0: queue_free(); return
	visible = not f.body.own; rotation.y = f.cmd.yaw   # never before your own eyes
	_place()

func _place() -> void:
	var grown := here * here * (3.0 - 2.0 * here); var r: float = f.d.h * 0.5 + 0.25
	for i in them.size():
		var x := them[i]
		if turn > 0.0:   # circling, looking outwards
			var a := t * turn + TAU * i / them.size(); x.position = Vector3(sin(a) * r, 0.45 + sin(t * 2.6 + i * 2.1) * 0.14 - (1.0 - grown) * 0.8, cos(a) * r); x.rotation = Vector3(0, a + PI + 0.9, 0)
		else:   # one at each shoulder, half a step behind
			var s := 1.0 if i % 2 == 0 else -1.0; x.position = Vector3(s * r, sin(t * 9.0 + i * PI) * 0.03, 0.3 + (1.0 - grown) * 0.5); x.rotation = Vector3(0, -s * 0.18, s * 0.04)
		x.scale = Vector3.ONE * maxf(0.02, grown) * (0.62 if turn > 0.0 else 0.95)
