extends SceneTree
## Samples how each champion moves (walk, idle, blows, one gesture per ability, falling) into a JSON for tools/models.py.
## In arena-brawler/: godot --headless --script ABSOLUTE/clips.gd -- OUT.json hades,achilles,...
const LOOPS := {"idle": 14, "walk": 14, "jump": 8, "die": 14}
func _init() -> void: go()
func sample(an: Animation, n: int, names: Array) -> Dictionary:
	var used := []; var tr := []; var up := -1
	for k in an.get_track_count():
		var p := an.track_get_path(k); var leaf := String(p.get_name(p.get_name_count() - 1)); var j := names.find(leaf)
		if j < 0: continue
		if an.track_get_type(k) == Animation.TYPE_ROTATION_3D: used.append(j); tr.append(k)
		elif an.track_get_type(k) == Animation.TYPE_POSITION_3D and j == 0: up = k
	var q := []; var move := []
	for f in n:
		var t := an.length * f / (n - 1)
		for k in tr: var r := an.rotation_track_interpolate(k, t); q.append_array([r.x, r.y, r.z, r.w].map(func(v): return roundi(v * 127)))
		if up >= 0: var v := an.position_track_interpolate(up, t); move.append_array([v.x, v.y, v.z].map(func(x): return clampi(roundi(x * 200), -127, 127)))
	return {"len": an.length, "n": n, "joints": used, "q": q, "move": move}
func go() -> void:
	var a := OS.get_cmdline_user_args(); var out := {}
	for h in a[1].split(","):
		var d: Dictionary = Heroes.DATA[h]; var m := FighterModel.new(); m.hero = h; root.add_child(m); m.setup(d.model, d.h, d.top)
		var one := {"clips": {}, "left": m.held != null and m.held.get_parent() == m.arm_l}; var names := []; 
		var scan := func(n: Node, again: Callable) -> void:
			if n is Node3D and not n is MeshInstance3D: names.append(String(n.name))
			for c in n.get_children(): again.call(c, again)
		var src: Node3D = (load("res://art/models/%s.glb" % d.model) as PackedScene).instantiate(); scan.call(src, scan); names.remove_at(0); one["names"] = names
		var where := m._where()
		for c in LOOPS: if m.clip(c): one.clips[c] = sample(m.ap.get_animation(m.clip(c)), LOOPS[c], names)
		for i in Chains.size(h): if Chains.OF.has(h): var x := sample(Chains.clip(Chains.OF[h][i], where, one.left), 16, names); x["hit"] = Chains.HIT; one.clips["blow%d" % i] = x
		for s in Body.SLOTS:
			if s == "m1": continue
			var y: Dictionary = d[s]; var g := Gestures.of(h, s); if not Gestures.knows(g): g = "whirl"
			var beat := float(y.stream[1]) if y.has("stream") else 0.0; var hold := beat * float(y.stream[0]) if y.has("stream") else 0.0; var cast: float = y.get("cast", 0.0)
			if y.kind == "dash" and y.has("speed"): hold = float(y.range) / float(y.speed); beat = hold * 4.0
			elif y.kind == "leap": hold = maxf(0.0, float(y.get("time", 0.45)) - 0.12); beat = hold * 4.0
			var an := Gestures.clip(g, cast, hold, maxf(beat, 0.2), where, one.left)
			var x := sample(an, clampi(ceili(an.length * 14.0), 8, 44), names); x["hit"] = maxf(cast, 0.09) / an.length; one.clips[s] = x
		out[h] = one; m.queue_free(); src.free()
	var f := FileAccess.open(a[0], FileAccess.WRITE); f.store_string(JSON.stringify(out)); f.close(); quit()
