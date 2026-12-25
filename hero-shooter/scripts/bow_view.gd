class_name BowView
extends Node3D
## A bow seen from behind it: held out in the left hand, an arrow on the string, the right hand drawing it back to the cheek.
## Works on any model whose left arm holds a "weapon" with the meshes "bow_m" and "bowstring_m".
const GRIP_UP := Vector3(0.06, -0.2, -0.9)      # where the bow is held to shoot, seen from the eye
const GRIP_REST := Vector3(-0.2, -0.36, -0.8)
const NOCK_FULL := Vector3(0.16, -0.19, -0.54)  # the string hand at full draw
var h: Hands
var weapon: Node3D
var bow: MeshInstance3D
var trim: Array = []              # rings and tips on the bow
var ends: Array[Vector3] = []     # of the string, in the weapon's own space
var strings: Array[MeshInstance3D] = []
var arrow: Node3D
var up := 0.0                     # how far the bow is raised
var hold := 0.0                   # how surely the right hand has the string
var pull := 0.0
var since := 9.0                  # the last shot
var hum := 0.0
var knuckles := Vector3(-0.005, -0.185, -0.015)   # the string hand, seen from its shoulder

static func fits(arm: Node3D) -> bool: return arm != null and arm.find_child("bowstring_m", true, false) != null and arm.find_child("bow_m", true, false) != null

func setup(hands: Hands) -> void:
	h = hands; var l: Node3D = h.arm.l
	var hand := (h.arm.r as Node3D).find_child("hand_right_m", true, false) as MeshInstance3D
	if hand: knuckles = hand.get_aabb().get_center()
	weapon = l.find_child("weapon", true, false); bow = l.find_child("bow_m", true, false)
	var s := l.find_child("bowstring_m", true, false) as MeshInstance3D; var box := s.get_aabb(); s.visible = false
	trim = weapon.find_children("*", "MeshInstance3D", true, false).filter(func(o): return o != bow and o != s and o.get_parent() == bow.get_parent())
	for y in [box.end.y, box.position.y]: ends.append(Vector3(box.get_center().x, y, box.get_center().z))
	for i in 2:
		var b := Fx.block(Vector3(0.007, 0.007, 1.0), Color(0.93, 0.9, 0.82)); b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(b); strings.append(b)
	arrow = Node3D.new(); add_child(arrow)
	var a := Art.prop("shot_sunarrow" if h.f.hero == "hou_yi" else "shot_arrow")
	if a:   # the same arrow that flies, its end on the string
		var long := AABB(); var first := true
		for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; long = m.get_aabb() if first else long.merge(m.get_aabb()); first = false
			if m.name.begins_with("feathers"):   # this close, light has to fall on them
				var lit := StandardMaterial3D.new(); lit.albedo_color = Color(0.95, 0.42, 0.32) if h.f.hero == "hou_yi" else Color(0.62, 0.86, 0.45); lit.roughness = 0.8; m.set_surface_override_material(0, lit)
		var k := 0.86 / long.size.z; a.scale = Vector3(k * 0.5, k * 0.5, k); a.position.z = -long.end.z * k; arrow.add_child(a)

func loosed() -> void: since = 0.0; hum = 1.0

func run(dt: float) -> void:   # after the hands have been placed
	var f := h.f; since += dt; hum = maxf(0.0, hum - dt * 3.2)
	var busy: bool = h.move not in ["", "loose", "look"] or f.reloading > 0.0
	var want := f.draw   # a bow drawn by hand
	var drawing: bool = f.draw > 0.0
	if not f.d.fire.has("draw"):   # one that shoots by itself: he draws again between shots, and keeps the string back while there is fighting
		drawing = since < 1.8 and since > 0.16; want = smoothstep(0.16, float(f.d.fire.rate) * 0.95, since) * 0.85
	if busy: drawing = false
	var on := drawing or (since < 0.7 and not busy)
	up = lerpf(up, 1.0 if on else 0.0, 1.0 - exp(-dt * (15.0 if on else 6.0)))
	hold = lerpf(hold, 1.0 if drawing else 0.0, 1.0 - exp(-dt * (24.0 if drawing else 13.0)))
	pull = lerpf(pull, want if drawing else 0.0, 1.0 - exp(-dt * (30.0 if drawing else 70.0)))
	var eased := pull * pull * (3.0 - 2.0 * pull)
	# --- the bow, leaning out of the way of the crosshair
	var l: Node3D = h.arm.l; var p: Hands.Spring = h.pose.l; var a := l.get_child(0) as Node3D
	var shake := sin(h.t * 31.0) * 0.002 * float(f.draw >= 1.0)
	var grip := GRIP_REST.lerp(GRIP_UP - (Vector3(-0.02, 0.05, 0.0) if f.hero == "hou_yi" else Vector3.ZERO), up) + Vector3(p.x[0], p.x[1], p.x[2]) + Vector3(0, shake, -0.05 * hum * hum) + h.drift
	var yaw := deg_to_rad(lerpf(-14.0, -30.0, up) + p.x[4]); l.rotation = Vector3(deg_to_rad(p.x[3]), yaw, deg_to_rad(p.x[5]))
	weapon.rotation = Vector3.ZERO
	var great: bool = f.hero == "hou_yi"   # his bow is taller than he is: seen from behind it is kept low and flat, so the middle of the view stays free
	var lean := deg_to_rad(lerpf(64.0, 60.0, up) if great else lerpf(58.0, 45.0, up))
	weapon.basis = ((l.transform.basis * a.transform.basis.orthonormalized()).inverse() * Basis.from_euler(Vector3(deg_to_rad(p.x[3] + 5.0 * hum), 0, lean))).orthonormalized()
	l.position += grip - (l.transform * a.transform) * weapon.position
	bow.scale = Vector3(1, 1.0 - 0.07 * eased, 1.0 + 0.3 * eased) * (0.78 if great else 1.0)
	for o in trim: o.scale = bow.scale   # its gold bends with it
	# --- the string and the hand on it
	var w := l.transform * a.transform * weapon.transform; var tips: Array[Vector3] = []
	for e in ends: tips.append(w * (e * bow.scale))
	var still := (tips[0] + tips[1]) * 0.5; var nock := still.lerp(NOCK_FULL + h.drift * 0.6 + Vector3(0, shake, 0), eased)
	nock += w.basis.x.normalized() * sin(h.t * 95.0) * 0.022 * hum * hum * (1.0 - hold)
	for i in 2: _span(strings[i], tips[i], nock)
	var r: Node3D = h.arm.r; var ra := r.get_child(0) as Node3D
	var at := Quaternion.from_euler(r.rotation).slerp(Quaternion.from_euler(Vector3(deg_to_rad(6.0), deg_to_rad(38.0), deg_to_rad(-14.0))), hold)
	r.quaternion = at
	var fist := Basis(at) * (ra.transform * knuckles)
	r.position = r.position.lerp(nock - fist + Vector3(0.012, -0.012, 0.03), hold)
	# --- the arrow, from the string past the bow towards the crosshair
	arrow.visible = hold > 0.35 and drawing
	if arrow.visible: arrow.look_at_from_position(h.global_transform * nock, h.global_transform * Vector3(0.0, 0.0, -14.0), h.global_basis.y)

func _span(b: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var v := to - from; b.position = (from + to) * 0.5
	b.basis = Basis.looking_at(v, Vector3.RIGHT if absf(v.normalized().y) > 0.9 else Vector3.UP) * Basis.from_scale(Vector3(1, 1, v.length()))
