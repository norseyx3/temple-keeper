extends SceneTree
## Writes the pieces the game makes by code (icons, portraits, sounds) as files an artist can open. Args: -- OUT
func _initialize() -> void:
	var out := OS.get_cmdline_user_args()[0]
	for d in ["icons", "portraits", "sounds"]: DirAccess.make_dir_recursive_absolute(out.path_join(d))
	Look.ready(); Sfx.off = false; Sfx.ready(root); Look.portraits(root)
	for k in Icons.ART: DirAccess.copy_absolute("res://art/icons/%s.png" % k, out.path_join("icons/%s.png" % k))
	for k in Sfx.lib: if Sfx.lib[k] is AudioStreamWAV: Sfx.lib[k].save_to_wav(out.path_join("sounds/%s.wav" % k))
	for n in 5: await process_frame
	for h in Look.faces: Look.faces[h].get_image().save_png(out.path_join("portraits/%s.png" % h))
	print("icons %d sounds %d portraits %d" % [Icons.ART.size(), Sfx.lib.size(), Look.faces.size()]); quit()
