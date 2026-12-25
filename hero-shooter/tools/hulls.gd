extends SceneTree
## Bakes the one-piece shapes that carry each fighter's shadow and outline into art/hulls, so nobody waits for them in a match.
## godot --headless --script res://tools/hulls.gd     Run it after changing a fighter's model (release.sh does).
func _init() -> void: go.call_deferred()
func go() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/hulls")
	for who in Heroes.ORDER:
		var n: Node = (load("res://art/models/%s.glb" % who) as PackedScene).instantiate(); Elbow.on(n); var lib := MeshLibrary.new(); var i := 0
		var parts := {}
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var on := Elbow.gather(m.get_parent())
			if not parts.has(on): parts[on] = []
			parts[on].append(m)
		for on: Node in parts: lib.create_item(i); lib.set_item_name(i, str(n.get_path_to(on))); lib.set_item_mesh(i, FighterModel._hull(parts[on], on)); i += 1
		ResourceSaver.save(lib, "res://art/hulls/%s.res" % who, ResourceSaver.FLAG_COMPRESS); n.free()
	quit()
