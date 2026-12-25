extends SceneTree
## Looks for limbs that jump instead of moving: one frame with a large turn or shift between calm ones, through a real bot match.
## godot --headless --fixed-fps 60 --script res://tests/snaps.gd   SECS=40 of play. Prints the worst kinds, with what the fighter was doing.
const PARTS := ["head", "torso", "body", "arm_left", "arm_right", "leg_left", "leg_right"]
var seen := {}      # node -> [quaternion, place, last turn, last shift]
var kinds := {}     # "part doing" -> [count, worst, who]
var frames := 0
var line := {}      # node -> the last turns, and how many more to note
var back := {}      # how long since each came back to life
var tales := {}     # kind -> the turns round its worst moment
var looked := 0; var moved := 0.0

func _initialize() -> void: run()

func run() -> void:
	Sfx.off = true; await process_frame; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7)
	OS.set_environment("ON_MAP", "court"); var m := Match.new(); root.add_child(m); var team := []
	for h: String in range(10).map(func(i): return Heroes.ORDER[(int(OS.get_environment("PART")) * 10 + i) % Heroes.ORDER.size()]): team.append(h)   # PART=0..3: ten fighters at a time
	var who := []
	for i in 10: who.append([team[i], i / 5, "bot%d" % i])
	m.start(who, -1, 1, "koth"); m.state = Match.PLAY; m.open = true
	var parts := {}
	for f: Fighter in m.fighters:
		parts[f] = []
		for n: Node in f.body.find_children("*", "Node3D", true, false):
			if String(n.name) in PARTS: parts[f].append(n)
	print("parts of the first: ", parts[m.fighters[0]].map(func(n): return n.name))
	for i in int(float(OS.get_environment("SECS")) if OS.has_environment("SECS") else 40.0) * 60:
		await process_frame; frames += 1
		for f: Fighter in m.fighters:
			for n: Node3D in parts[f]:
				if not is_instance_valid(n): continue
				var q := n.transform.basis.get_rotation_quaternion(); var p := n.transform.origin * n.get_parent_node_3d().global_basis.get_scale().x
				if f.alive and seen.has(n) and seen[n][4] == f.body.get_instance_id():
					var turn := rad_to_deg(seen[n][0].angle_to(q)); var shift := p.distance_to(seen[n][1]) * 100.0; var was: Array = seen[n]
					looked += 1; moved += minf(turn, 90.0); var leap: float = turn - was[2]; var slip: float = shift - was[3]
					if not line.has(n): line[n] = [[], "", 0]
					line[n][0].append(int(turn)); if line[n][0].size() > 12: line[n][0].pop_front()
					if line[n][2] > 0:
						line[n][2] -= 1
						if line[n][2] == 0: tales[line[n][1]] = line[n][0].duplicate()
					back[f] = back.get(f, 99) + 1
					if back[f] > 100 and (leap > 14.0 or slip > 9.0):
						var g: String = f.body.gest if f.body.gest else ("blow" if f.body.blow_t < f.body.blow_long else "")
						var key := "%-10s %s%s%s%s" % [n.name, "slide " if f.sliding() else "", "crouch " if f.crouch else "", "air " if not f.grounded else "", g]
						if not kinds.has(key): kinds[key] = [0, 0.0, "", 0.0]
						kinds[key][0] += 1
						if leap > kinds[key][1]: kinds[key][1] = leap; kinds[key][2] = f.hero; line[n][1] = key; line[n][2] = 6
						kinds[key][3] = maxf(kinds[key][3], slip)
					seen[n] = [q, p, turn, shift, f.body.get_instance_id()]
				else: back[f] = 0; seen[n] = [q, p, 180.0, 1000.0, f.body.get_instance_id()]
	var keys := kinds.keys(); keys.sort_custom(func(a, b): return kinds[a][1] > kinds[b][1])
	for k in keys.slice(0, 25): print("%-44s %4d times, worst +%3d degrees +%3d cm in one frame (%s)  %s" % [k, kinds[k][0], kinds[k][1], kinds[k][3], kinds[k][2], tales.get(k, [])])
	var worst: float = kinds[keys[0]][1] if keys else 0.0; var bad := int(worst > 34.0) + int(looked < 1000)   # it was 63 before v0.82.0
	print("ok  " if bad == 0 else "FAIL", " no limb starts at full speed: worst +%d degrees in a frame, %d looks" % [worst, looked]); print("fails: ", bad)
	print("looked ", looked, " times, turning ", moved / maxf(looked, 1.0), " degrees a frame. frames ", frames, ", jumps ", keys.reduce(func(a, k): return a + kinds[k][0], 0)); quit()
