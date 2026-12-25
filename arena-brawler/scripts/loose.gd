class_name Loose
extends RefCounted
## Whatever hangs from a champion or stands up on them (capes, locks, beards, ears, plumes) comes a moment late, swings past and settles.
## Wings fold when they run, beat in the air and spring open behind a blow; tails follow a turn; Medusa's snakes never keep still.
## Only looks. The clips know nothing about it: it is laid over them, each part on a spring of its own.
const PARTS := {   # name: [hangs or stands, how far it goes, how stiff]
	"cape": ["hang", 1.0, 70.0], "cloak": ["hang", 0.8, 70.0], "train": ["hang", 0.8, 60.0], "veil": ["hang", 0.9, 70.0], "drape": ["hang", 0.7, 80.0], "tabard": ["hang", 0.5, 90.0],
	"hair_long": ["hang", 0.7, 90.0], "lock": ["hang", 0.9, 100.0], "lock_l": ["hang", 0.9, 100.0], "lock_r": ["hang", 0.9, 100.0], "braid": ["hang", 1.0, 100.0], "plait_l": ["hang", 1.0, 100.0], "plait_r": ["hang", 1.0, 100.0], "beard": ["hang", 0.55, 120.0],
	"lappet": ["hang", 0.6, 120.0], "kilt_flap": ["hang", 1.1, 90.0], "loin_flap": ["hang", 1.1, 90.0], "skirt_flap": ["hang", 1.1, 90.0], "flap": ["hang", 1.0, 90.0], "pelt_flap": ["hang", 1.0, 90.0], "skirt_front": ["hang", 0.8, 90.0], "tassel": ["hang", 1.3, 80.0],
	"sash_end": ["hang", 1.2, 80.0], "sash_tail": ["hang", 1.2, 80.0], "scarf_tail": ["hang", 1.4, 60.0], "ribbon": ["hang", 1.2, 60.0], "chain_hang": ["hang", 1.2, 90.0], "lantern": ["hang", 1.2, 60.0], "horse_tail": ["hang", 1.2, 70.0], "tail_skirt": ["hang", 0.5, 90.0],
	"apron": ["hang", 0.7, 90.0], "panel": ["hang", 1.1, 90.0], "sash": ["hang", 1.1, 90.0], "gown_front": ["hang", 0.35, 110.0], "robe_front": ["hang", 0.35, 110.0], "fold": ["hang", 0.35, 110.0],
	"gown": ["skirt", 0.28, 110.0], "robe": ["skirt", 0.24, 110.0], "skirt": ["skirt", 0.3, 110.0], "kilt": ["skirt", 0.26, 120.0], "straw_skirt": ["skirt", 0.35, 110.0], "overskirt": ["skirt", 0.32, 110.0],
	"ear": ["stand", 1.5, 130.0], "ear_in": ["stand", 1.5, 130.0], "ear_l": ["stand", 0.5, 150.0], "ear_r": ["stand", 0.5, 150.0], "plume": ["stand", 0.7, 100.0], "feather": ["stand", 0.55, 110.0], "petal": ["stand", 0.4, 120.0], "mane": ["stand", 0.5, 120.0], "feeler": ["stand", 1.1, 70.0],
	"crest": ["stand", 0.4, 130.0], "pinion": ["stand", 0.35, 160.0], "tuft": ["stand", 0.6, 120.0], "helmet": ["", 0, 0], "topknot": ["stand", 0.5, 130.0], "fringe": ["hang", 0.8, 100.0]}
var parts := []      # [node, its rest, where it is held, which kind, how far, which side is out, spring]
var wings := []      # [node, 1 right or -1 left, where a wing without a joint is held (or null), its rest]
var tails: Array[Node3D] = []; var snakes := []
var fold := Spring.new(2, 95.0, 0.42)   # wings: how far folded back, how high; both sides alike
var wag := Spring.new(1, 60.0, 0.3)
var clock := 0.0; var was_yaw := 0.0; var fresh := true

func _init(root: Node3D) -> void:
	var digits := RegEx.create_from_string("_(right|left|\\d+)(?=_|$)")
	for m: MeshInstance3D in root.find_children("*_m", "MeshInstance3D", true, false):
		var how: Array = PARTS.get(digits.sub(String(m.name).trim_suffix("_m"), "", true), ["", 0.0, 0.0]); if how[0] == "": continue
		var box := m.get_aabb(); var mid := box.get_center(); var at := Vector3(mid.x, box.end.y, mid.z)
		if String(m.name).get_slice("_", 0) in ["sash", "fold", "panel", "apron"] and (mid.z > -0.04 or box.size.y < 0.13): continue   # a belt, or a fold of the bellows
		if how[0] == "stand": at = Vector3(clampf(0.0, box.position.x, box.end.x), box.position.y, clampf(0.0, box.position.z, box.end.z))   # held at the corner nearest the head
		parts.append([m, m.transform, at, how[0], how[1], signf(mid.z) if absf(mid.z) > 0.04 else 0.0, Spring.new(3, how[2] * (1.0 + 0.12 * (parts.size() % 3)), 0.3)])
	for q in [["wing_right", 1.0], ["wing_left", -1.0]]:
		var n := root.find_child(q[0], true, false) as Node3D; var m := root.find_child(q[0] + "_m", true, false) as MeshInstance3D
		if n: wings.append([n, q[1], null, null])
		elif m: var b := m.get_aabb(); wings.append([m, q[1], Vector3(b.position.x if q[1] > 0.0 else b.end.x, b.get_center().y, b.position.z), m.transform])
	for n in ["tail", "tail_mid", "tail_tip"]: var x := root.find_child(n, true, false) as Node3D; if x: tails.append(x)
	var nest := root.find_child("snakes", true, false)
	if nest: for m in nest.get_children(): if m is MeshInstance3D: snakes.append([m, m.transform, (m as MeshInstance3D).get_aabb().get_center() * Vector3(0.45, 0.2, 0.45)])

func burst(hard := 1.0) -> void: fold.v[0] -= 9.0 * hard; fold.v[1] += 7.0 * hard   # wings thrown open
func run(dt: float, flow: Vector3, push: Vector3, up: float, yaw: float, walk: float) -> void:
	if dt <= 0.0: return
	var turn := clampf(wrapf(yaw - was_yaw, -PI, PI) / dt, -9.0, 9.0); was_yaw = yaw; clock += dt
	if fresh: fresh = false; turn = 0.0
	var back := clampf(flow.z, -9, 9) * 0.05 + clampf(push.z, -60, 60) * 0.006; var side := clampf(-flow.x, -9, 9) * 0.045 + clampf(-push.x, -60, 60) * 0.005 + turn * 0.03
	var lift := clampf(-up, -4.0, 12.0) * 0.05 + absf(turn) * 0.025
	if wings:
		var air := clampf(absf(up) * 0.25, 0.0, 1.0); var fast := clampf(Vector2(flow.x, flow.z).length() / 6.0, 0.0, 1.6)
		fold.goal[0] = 0.16 + 0.3 * fast * (1.0 - air) + sin(clock * 1.7) * 0.05; fold.goal[1] = sin(clock * 1.7 + 0.6) * 0.04 + sin(clock * 9.0) * 0.06 * walk + sin(clock * 17.0) * 0.45 * air - 0.08 * fast
		fold.run(dt); var a := clampf(fold.x[0], -0.35, 1.0); var z := clampf(fold.x[1], -0.6, 0.7)
		for w in wings:
			var b := Basis.from_euler(Vector3(0, -a * w[1], z * w[1]))
			if w[2] == null: w[0].quaternion = w[0].quaternion * b.get_rotation_quaternion()
			else: w[0].transform = w[3] * Transform3D(b, w[2] - b * w[2])
	if tails:
		wag.goal[0] = clampf(turn * 0.05 - side * 0.8, -0.6, 0.6) + sin(clock * 2.1) * 0.07 + sin(clock * 9.0) * 0.12 * walk; wag.run(dt)
		for i in tails.size(): tails[i].quaternion = tails[i].quaternion * Quaternion(Vector3.UP, clampf(wag.x[0], -0.8, 0.8) * (0.6 + 0.3 * i))
	for i in snakes.size():
		var q: Array = snakes[i]; var b := Basis.from_euler(Vector3(sin(clock * 2.3 + i * 1.9), sin(clock * 1.7 + i * 2.7), sin(clock * 2.9 + i * 1.1)) * (0.13 + 0.08 * walk)); q[0].transform = q[1] * Transform3D(b, q[2] - b * q[2])
	for i in parts.size():
		var p: Array = parts[i]; var s: Spring = p[6]; var g: float = p[4]; var hang: bool = p[3] != "stand"; var one := 1.0 if hang else -1.0
		s.goal[0] = clampf(back * one * g + sin(clock * 9.0 + i) * 0.05 * walk * g + sin(clock * 1.3 + i * 0.7) * 0.02 * g, -0.9, 0.9); s.goal[2] = clampf(side * one * g + sin(clock * 4.5 + i * 0.6) * 0.06 * walk * g, -0.7, 0.7); s.goal[1] = -turn * 0.025 * g
		if p[3] == "hang" and p[5] != 0.0: s.goal[0] = clampf(s.goal[0] - p[5] * lift * g, -1.1, 1.1)
		s.run(dt); var x: float = s.x[0]
		if p[3] == "hang" and p[5] != 0.0: x = minf(x, 0.05) if p[5] > 0.0 else maxf(x, -0.05)   # out from the body, never into it
		var m: MeshInstance3D = p[0]; var b := Basis.from_euler(Vector3(x, s.x[1], clampf(s.x[2], -0.8, 0.8))); m.transform = p[1] * Transform3D(b, p[2] - b * p[2])
