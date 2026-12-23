class_name Folk
extends Node3D
## Small blocky people in the style of Hya's Acolyte, built from boxes.
## art/models/<name>.glb replaces one, with the same animation names as the Acolyte
## (loop_idle, loop_walk, loop_work, attack).

var anim: AnimationPlayer
var limbs := {}
var _t := 0.0
var walking := false
var working := 0.0

static func make(kind: String) -> Folk:
	var f := Folk.new()
	var path := "res://art/models/%s.glb" % kind
	if ResourceLoader.exists(path):
		var m: Node3D = load(path).instantiate()
		f.add_child(m)
		f.anim = m.find_child("AnimationPlayer", true, false)
		for p in m.find_children("*", "Node3D", true, false): f.limbs[str(p.name)] = p
		if f.anim:
			for a in f.anim.get_animation_list():
				if a.begins_with("loop_"): f.anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	else: f._build(kind)
	return f

func _build(kind: String) -> void:
	var skin := Color("d9a066"); var cloth := Color("c98b3a"); var trim := Color("b8322c"); var hair := Color("4a2f1c")
	match kind:
		"sown": skin = Color("a9764a"); cloth = Color("b98237")
	var c := Art.mat("gate_marble", cloth, 2.0)
	var k := Art.mat("", skin)
	var body := Node3D.new(); add_child(body); limbs["body"] = body
	Art.box(body, Vector3(.3, .3, .2), Vector3(0, .38, 0), c)
	Art.box(body, Vector3(.32, .06, .22), Vector3(0, .26, 0), Art.mat("", trim))
	var head := Node3D.new(); head.position = Vector3(0, .54, 0); body.add_child(head); limbs["head"] = head
	Art.box(head, Vector3(.22, .24, .22), Vector3(0, .11, 0), k)
	for x in [-.05, .05]: Art.box(head, Vector3(.03, .04, .01), Vector3(x, .13, -.112), Art.mat("", Color("1c1418")))
	if kind == "sown":
		Art.box(head, Vector3(.26, .13, .26), Vector3(0, .22, 0), c)
		Art.box(head, Vector3(.03, .16, .04), Vector3(0, .1, -.12), c)
		Art.box(head, Vector3(.05, .1, .34), Vector3(0, .33, .02), Art.mat("", trim))
	else: Art.box(head, Vector3(.25, .1, .25), Vector3(0, .22, .02), Art.mat("", hair))
	for side in [-1, 1]:
		var arm := Node3D.new(); arm.position = Vector3(side * .2, .5, 0); body.add_child(arm)
		Art.box(arm, Vector3(.09, .24, .1), Vector3(0, -.1, 0), k)
		limbs["arm_right" if side < 0 else "arm_left"] = arm
		var leg := Node3D.new(); leg.position = Vector3(side * .08, .24, 0); add_child(leg)
		Art.box(leg, Vector3(.1, .24, .12), Vector3(0, -.12, 0), k)
		limbs["leg_right" if side < 0 else "leg_left"] = leg

func play(n: String, speed := 1.0) -> void:
	if anim and anim.has_animation(n) and (anim.current_animation != n or not anim.is_playing()): anim.play(n, .12, speed)

func _process(delta: float) -> void:
	_t += delta
	working = maxf(0, working - delta)
	if anim:
		play("attack" if working > 0 else "loop_walk" if walking else "loop_idle", 1.6 if working > 0 else 1.5 if walking else 1.0)
		return
	var s := sin(_t * 9) * .7 if walking else 0.0
	limbs.leg_left.rotation.x = s
	limbs.leg_right.rotation.x = -s
	limbs.arm_left.rotation.x = -s
	limbs.arm_right.rotation.x = -2.0 + sin(_t * 14) * .8 if working > 0 else s
	limbs.body.position.y = absf(sin(_t * 9)) * .03 if walking else sin(_t * 2) * .008

func turn_to(dir: Vector2, delta := 1.0) -> void:
	if dir.length() > .01: rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.y), minf(1, delta))
