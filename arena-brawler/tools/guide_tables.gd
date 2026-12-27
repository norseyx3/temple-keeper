extends SceneTree
## Prints what the art guide's tables need, as JSON. tools/guide.py writes them into ART_GUIDE.md.
func looks(a: Variant, name: String, out: Dictionary, snds: Dictionary) -> void:
	if not a is Dictionary: return
	if a.get("look", "") in Art.SHOTS and a.get("kind", "") in ["shot", "friend"]: out.get_or_add(a.look, []).append(name)
	if a.has("snd"): snds[a.snd] = true
	for k in a: looks(a[k], name, out, snds)
func _initialize() -> void:
	await process_frame   # before this, nothing knows where it stands
	var all := {"heroes": [], "shots": {}, "sizes": {}}
	for h in Heroes.every():
		var d: Dictionary = Heroes.DATA[h]; var snds := {}; var names := {}
		for s in Body.SLOTS: names[s] = d[s].name; var own: Dictionary = d[s].duplicate(true); Sfx.name_all(own, h + "_" + s); looks(own, d.name + "|" + d[s].name, all.shots, snds)
		if Chains.fights(h): for k in ["swing_" + h, "swing_" + h + "_end"]: snds[k] = true
		snds["ult_" + h] = true
		all.heroes.append({"id": h, "name": d.name, "role": d.role, "top": d.top, "eye": d.eye, "from": d.from, "names": names, "sounds": snds.keys()})
	for s in Art.SHOTS:   # width, height, length in Blockbench units
		var n := Summon.make(s); root.add_child(n); var box := AABB(); var first := true
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var b := m.global_transform * m.get_aabb(); box = b if first else box.merge(b); first = false
		all.sizes[s] = [maxi(1, roundi(box.size.x * 16)), maxi(1, roundi(box.size.y * 16)), maxi(1, roundi(box.size.z * 16))]; n.free()
	print("JSON" + JSON.stringify(all)); quit()
