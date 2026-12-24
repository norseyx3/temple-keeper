class_name Models
extends RefCounted
## Loads Hya's 3D models from art/models/<name>.glb (v0.4.179). docs/ART_SPEC.md "3D models".
## A unit or prop with a model hides its code-built shapes and shows the model instead.
## Imported files load normally; a .glb Godot hasn't imported yet (dropped in without opening
## the editor) is read straight from disk, so a new export can be tested by restarting the game.
## Blockbench faces models north (-Z); the game's units face +Z, so models are turned 180°.

const DIR := "res://art/models/"
const ANIMS := ["idle", "walk", "work", "attack", "die", "claim", "steal", "fortify"]   # claim/steal/fortify: Acolytes (v0.4.345)

static var _cache := {}   # name -> PackedScene, or null when there's no file
static var dir_override := ""   # tests point this at a scratch folder


static func path_for(n: String) -> String:
	return (dir_override if dir_override != "" else DIR) + n + ".glb"

static func has(n: String) -> bool:
	return _scene(n) != null

static func instance(n: String) -> Node3D:
	## A fresh copy of the model, turned to face +Z, or null when there's no file.
	var ps: PackedScene = _scene(n)
	if ps == null:
		return null
	var root := Node3D.new()
	root.name = "Model"
	var m: Node = ps.instantiate()
	root.add_child(m)
	if m is Node3D:
		m.rotation.y = PI
	return root

static func clear_cache() -> void:
	_cache.clear()
	_merged.clear()

static var _merged := {}

## Small pickups (v0.4.229): olive, spoils, gold_pile. The whole model merged into one mesh,
## so it can be drawn many times cheaply, or null when there's no file.
const PICKUPS := ["olive", "spoils", "gold_pile"]

static func merged(n: String) -> Mesh:
	if _merged.has(n):
		return _merged[n]
	var m: Mesh = null
	if has(n):
		var parts := []
		var root := instance(n)
		Rooms._collect(root, Transform3D.IDENTITY, parts)
		root.free()
		if parts.size() > 0:
			m = SurfaceDecor._merge_models(parts)
	_merged[n] = m
	return m

static func snake(display_name: String) -> String:
	## "Tide Raider" -> "tide_raider", "Hippocamp Rider" -> "hippocamp_rider".
	return display_name.to_lower().replace(" ", "_").replace("'", "")

static func _scene(n: String) -> PackedScene:
	if _cache.has(n):
		return _cache[n]
	var path := path_for(n)
	var ps: PackedScene = null
	if ResourceLoader.exists(path):
		var r = load(path)
		if r is PackedScene:
			ps = r
	if ps == null and FileAccess.file_exists(path):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(path, state) == OK:
			var node := doc.generate_scene(state)
			if node:
				ps = PackedScene.new()
				_own(node, node)
				ps.pack(node)
				node.free()
	if ps:
		_add_reset(ps)
	_cache[n] = ps
	return ps

static func _add_reset(ps: PackedScene) -> void:
	var inst := ps.instantiate()
	var p := find_player(inst)
	if p and not p.has_animation("RESET"):
		var base: Node = p.get_node(p.root_node)
		var reset := Animation.new()
		reset.length = 0.001
		var todo: Array = base.get_children()
		while not todo.is_empty():
			var part: Node = todo.pop_back()
			todo.append_array(part.get_children())
			if not (part is Node3D) or part is Skeleton3D:
				continue
			var path := NodePath(String(base.get_path_to(part)))
			var i := reset.add_track(Animation.TYPE_POSITION_3D)
			reset.track_set_path(i, path)
			reset.position_track_insert_key(i, 0.0, part.position)
			i = reset.add_track(Animation.TYPE_ROTATION_3D)
			reset.track_set_path(i, path)
			reset.rotation_track_insert_key(i, 0.0, part.quaternion)
		if p.has_animation_library(""):
			p.get_animation_library("").add_animation("RESET", reset)
	inst.free()

static func _own(n: Node, owner: Node) -> void:
	## PackedScene.pack keeps only nodes owned by the root.
	for c in n.get_children():
		c.owner = owner
		_own(c, owner)

static func find_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var p := find_player(c)
		if p:
			return p
	return null

static func anim_names(p: AnimationPlayer) -> Dictionary:
	## Maps idle/walk/work/attack/die to the clip names in the file. Blockbench may export
	## "animation.acolyte.walk" or "walk": anything that ends with the name counts.
	var out := {}
	if p == null:
		return out
	for clip in p.get_animation_list():
		var low := String(clip).to_lower()
		for a in ANIMS:
			if not out.has(a) and (low == a or low.ends_with("." + a) or low.ends_with("_" + a) or low.ends_with("/" + a)):
				out[a] = clip
	return out
