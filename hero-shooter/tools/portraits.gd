extends SceneTree
## Photographs every fighter's head into art/portraits, for buttons and the HUD, so the game need not do it each time it starts.
## xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --script res://tools/portraits.gd [-- hero ...]     Run it after changing a fighter's model.
const BIG := 768; const OUT := 192
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/portraits")
	var who: Array = OS.get_cmdline_user_args(); if who.is_empty(): who = Heroes.ORDER
	await process_frame
	for h: String in who:
		var v := SubViewport.new(); v.size = Vector2i(BIG, BIG); v.own_world_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.msaa_3d = Viewport.MSAA_4X; root.add_child(v)
		var x := Art.prop(Heroes.DATA[h].model); v.add_child(x); Look.light(v)
		for s in v.get_children(): if s is DirectionalLight3D and s.shadow_enabled: s.shadow_opacity = 0.45
		var head := x.find_child("head", true, false) as Node3D; var face := AABB(); var all := AABB(); var first := true
		for m: MeshInstance3D in head.find_children("*", "MeshInstance3D", true, false):
			var b := m.global_transform * m.get_aabb(); all = b if first else all.merge(b); first = false
			if String(m.name).begins_with("head_m"): face = b
		if face.size == Vector3.ZERO: face = AABB(all.get_center() - Vector3.ONE * 0.1, Vector3.ONE * 0.2)
		if h == "horus": face = AABB(Vector3(-0.12, Heroes.DATA[h].eye / 16.0 - 0.13, all.get_center().z - 0.12), Vector3(0.24, 0.26, 0.24))   # his wig is one piece with his head
		var tall := face.size.y; var top := minf(all.end.y, face.end.y + tall * 0.55); var foot := face.position.y - tall * 0.42   # a little of the shoulders, and most of whatever they wear
		var c := Camera3D.new(); v.add_child(c); c.fov = 14.0; var mid := Vector3(face.get_center().x, (top + foot) * 0.5, face.get_center().z); var size := maxf(top - foot, tall * 1.7)
		c.look_at_from_position(mid + Vector3(-0.42, 0.10, -1.0).normalized() * size * 0.5 / tan(deg_to_rad(7.0)), mid); c.current = true
		for i in 4: await process_frame
		var pic := v.get_texture().get_image(); pic.convert(Image.FORMAT_RGBA8); pic.fix_alpha_edges(); pic.resize(OUT, OUT, Image.INTERPOLATE_LANCZOS); pic.save_png("res://art/portraits/%s.png" % h); v.queue_free()
	quit()
