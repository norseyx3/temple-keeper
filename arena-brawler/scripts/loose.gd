class_name Loose
extends RefCounted
## Whatever hangs from a champion or stands up on them (capes, locks, beards, ears, plumes) comes a moment late, swings past and settles.
## Only looks. The clips know nothing about it: it is laid over them, each part on a spring of its own.
const PARTS := {   # name: [hangs or stands, how far it goes, how stiff]
	"cape": ["hang", 1.0, 70.0], "cloak": ["hang", 0.8, 70.0], "train": ["hang", 0.8, 60.0], "veil": ["hang", 0.9, 70.0], "drape": ["hang", 0.7, 80.0], "tabard": ["hang", 0.5, 90.0],
	"hair_long": ["hang", 0.7, 90.0], "lock": ["hang", 0.9, 100.0], "lock_l": ["hang", 0.9, 100.0], "lock_r": ["hang", 0.9, 100.0], "braid": ["hang", 1.0, 100.0], "plait_l": ["hang", 1.0, 100.0], "plait_r": ["hang", 1.0, 100.0], "beard": ["hang", 0.55, 120.0],
	"lappet": ["hang", 0.6, 120.0], "kilt_flap": ["hang", 1.1, 90.0], "loin_flap": ["hang", 1.1, 90.0], "skirt_flap": ["hang", 1.1, 90.0], "flap": ["hang", 1.0, 90.0], "pelt_flap": ["hang", 1.0, 90.0], "skirt_front": ["hang", 0.8, 90.0], "tassel": ["hang", 1.3, 80.0],
	"sash_end": ["hang", 1.2, 80.0], "sash_tail": ["hang", 1.2, 80.0], "scarf_tail": ["hang", 1.4, 60.0], "ribbon": ["hang", 1.2, 60.0], "chain_hang": ["hang", 1.2, 90.0], "lantern": ["hang", 1.2, 60.0], "horse_tail": ["hang", 1.2, 70.0], "tail_skirt": ["hang", 0.5, 90.0],
	"gown": ["skirt", 0.28, 110.0], "robe": ["skirt", 0.24, 110.0], "skirt": ["skirt", 0.3, 110.0], "kilt": ["skirt", 0.26, 120.0], "straw_skirt": ["skirt", 0.35, 110.0], "overskirt": ["skirt", 0.32, 110.0],
	"ear": ["stand", 1.5, 130.0], "ear_in": ["stand", 1.5, 130.0], "ear_l": ["stand", 0.5, 150.0], "ear_r": ["stand", 0.5, 150.0], "plume": ["stand", 0.7, 100.0], "feather": ["stand", 0.55, 110.0], "petal": ["stand", 0.4, 120.0], "mane": ["stand", 0.5, 120.0], "feeler": ["stand", 1.1, 70.0],
	"crest": ["stand", 0.4, 130.0], "pinion": ["stand", 0.35, 160.0], "tuft": ["stand", 0.6, 120.0], "helmet": ["", 0, 0], "topknot": ["stand", 0.5, 130.0], "fringe": ["hang", 0.8, 100.0]}
var parts := []      # [node, its rest, where it is held, which kind, how far, which side is out, spring]
var clock := 0.0; var was_yaw := 0.0; var fresh := true

func _init(root: Node3D) -> void:
	var digits := RegEx.create_from_string("_(right|left|\\d+)(?=_|$)")
	for m: MeshInstance3D in root.find_children("*_m", "MeshInstance3D", true, false):
		var how: Array = PARTS.get(digits.sub(String(m.name).trim_suffix("_m"), "", true), ["", 0.0, 0.0]); if how[0] == "": continue
		var box := m.get_aabb(); var mid := box.get_center(); var at := Vector3(mid.x, box.end.y, mid.z)
		if how[0] == "stand": at = Vector3(clampf(0.0, box.position.x, box.end.x), box.position.y, clampf(0.0, box.position.z, box.end.z))   # held at the corner nearest the head
		parts.append([m, m.transform, at, how[0], how[1], signf(mid.z) if absf(mid.z) > 0.04 else 0.0, Spring.new(3, how[2] * (1.0 + 0.12 * (parts.size() % 3)), 0.3)])

func run(dt: float, flow: Vector3, push: Vector3, up: float, yaw: float, walk: float) -> void:
	if parts.is_empty() or dt <= 0.0: return
	var turn := clampf(wrapf(yaw - was_yaw, -PI, PI) / dt, -9.0, 9.0); was_yaw = yaw; clock += dt
	if fresh: fresh = false; turn = 0.0
	var back := clampf(flow.z, -9, 9) * 0.05 + clampf(push.z, -60, 60) * 0.006; var side := clampf(-flow.x, -9, 9) * 0.045 + clampf(-push.x, -60, 60) * 0.005 + turn * 0.03
	var lift := clampf(-up, -4.0, 12.0) * 0.05 + absf(turn) * 0.025
	for i in parts.size():
		var p: Array = parts[i]; var s: Spring = p[6]; var g: float = p[4]; var hang: bool = p[3] != "stand"; var one := 1.0 if hang else -1.0
		s.goal[0] = clampf(back * one * g + sin(clock * 9.0 + i) * 0.05 * walk * g + sin(clock * 1.3 + i * 0.7) * 0.02 * g, -0.9, 0.9); s.goal[2] = clampf(side * one * g + sin(clock * 4.5 + i * 0.6) * 0.06 * walk * g, -0.7, 0.7); s.goal[1] = -turn * 0.025 * g
		if p[3] == "hang" and p[5] != 0.0: s.goal[0] = clampf(s.goal[0] - p[5] * lift * g, -1.1, 1.1)
		s.run(dt); var x: float = s.x[0]
		if p[3] == "hang" and p[5] != 0.0: x = minf(x, 0.05) if p[5] > 0.0 else maxf(x, -0.05)   # out from the body, never into it
		var m: MeshInstance3D = p[0]; var b := Basis.from_euler(Vector3(x, s.x[1], clampf(s.x[2], -0.8, 0.8))); m.transform = p[1] * Transform3D(b, p[2] - b * p[2])
