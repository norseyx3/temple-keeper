extends SceneTree
## Writes the pieces the game makes by code (icons, portraits, sounds) as files an artist can open, and prints sizes. Args: -- OUT
func _initialize() -> void:
	var out := OS.get_cmdline_user_args()[0]
	for d in ["icons", "portraits", "sounds"]: DirAccess.make_dir_recursive_absolute(out.path_join(d))
	Look.ready(); Sfx.off = false; Sfx.ready(root); Look.portraits(root)
	var icons := 0
	for h in Heroes.ORDER: for s in Body.SLOTS:
		Icons._melt(Icons.ART[Heroes.DATA[h][s].icon]).get_image().save_png(out.path_join("icons/%s_%s.png" % [h, s])); icons += 1
	for role in Icons.ROLES:
		var i := Icons._melt(Icons.ROLES[role]).get_image(); i.clear_mipmaps(); var c: Color = Look.ROLE_COL[role]
		for y in i.get_height(): for x in i.get_width(): i.set_pixel(x, y, Color(c, i.get_pixel(x, y).a))
		i.save_png(out.path_join("icons/role_%s.png" % role.to_lower())); icons += 1
	for k in Sfx.lib: if Sfx.lib[k] is AudioStreamWAV: Sfx.lib[k].save_to_wav(out.path_join("sounds/%s.wav" % k))
	for f in DirAccess.get_files_at("res://sounds"): if f.ends_with(".ogg"): DirAccess.copy_absolute(ProjectSettings.globalize_path("res://sounds/" + f), out.path_join("sounds/" + f))
	for n in 5: await process_frame
	for h in Look.faces: Look.faces[h].get_image().save_png(out.path_join("portraits/%s.png" % h))
	for s in Art.SHOTS:   # width, height, length in Blockbench units
		var n := Summon.make(s); root.add_child(n); var box := AABB(); var first := true
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var b := m.global_transform * m.get_aabb(); box = b if first else box.merge(b); first = false
		print("size %s %d x %d x %d" % [s, roundi(box.size.x * 16), roundi(box.size.y * 16), roundi(box.size.z * 16)]); n.free()
	print("icons %d sounds %d portraits %d" % [icons, Sfx.lib.size(), Look.faces.size()]); quit()
