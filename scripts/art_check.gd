class_name ArtCheck
extends RefCounted
## Art check (v0.4.208): every art slot the game looks for, and whether Hya's file is there.
## Shown on the title screen, like the Sound Test is for sounds.

const TILES := ["rock_top", "rock_side", "bedrock_top", "bedrock_side", "dirt", "water",
	"gold_top", "gold_side", "orichalcum_top", "orichalcum_side", "claimed", "throne_floor",
	"fortified_top", "fortified_side", "rival_floor", "rival_throne_floor", "poseidon_wall_top",
	"poseidon_wall_side", "gate_floor"]

## [section, file name shown to Hya, true if present, texture or null]
static func entries() -> Array:
	var out := []
	var tiles: Array = TILES.duplicate()
	for r in Rooms.INFO:
		if not tiles.has(Rooms.INFO[r]["art"]):
			tiles.append(Rooms.INFO[r]["art"])
	for t in tiles:
		var p := TileArt.path(t)
		out.append(["Tiles", p.get_file() if p != "" else _shown_name(t) + ".png", p != "", load(p) if p != "" else null])
	for n in _model_names():
		var have := ResourceLoader.exists(Models.path_for(n)) or FileAccess.file_exists(Models.path_for(n))
		out.append(["3D models", n + ".glb", have, null])
	for n in ["panel", "button", "button_hover", "button_pressed", "button_disabled", "tab", "tab_off",
			"tab_hover", "bar", "bar_fill", "tooltip", "logo", "title_bg", "icon", "check_on", "check_off"]:
		var t := UiArt.tex(n)
		out.append(["Interface", n + ".png", t != null, t])
	for n in UiArt.icon_names():
		var t := UiArt.icon(n)
		out.append(["Icons", "icons/" + n + ".png", t != null, t])
	for n in ["lightning", "stone"]:   # (v0.4.277-278)
		var t := Effects.fx_tex(n)
		out.append(["Effects", "effects/" + n + ".png", t != null, t])
	for id in Achievements.LIST:   # (v0.4.276)
		var t := UiArt.icon("achievement_" + id)
		out.append(["Achievement icons", "icons/achievement_" + id + ".png", t != null, t])
	return out

static func _shown_name(key: String) -> String:
	for old in TileArt.GOD_FILES:
		if key == old or key.begins_with(old + "_"):
			return TileArt.GOD_FILES[old] + key.substr(old.length())
	return key

static func _model_names() -> Array:
	var out := ["zeus", "acolyte"]
	for k in Follower.KINDS:
		out.append(Models.snake(Follower.KINDS[k]["name"]))
	for k in Enemy.KINDS:
		out.append(Models.snake(Enemy.KINDS[k]["name"]))
	for r in Rooms.PROP_MODELS:
		if not out.has(Rooms.PROP_MODELS[r]):
			out.append(Rooms.PROP_MODELS[r])
	for k in SurfaceDecor.KINDS:
		out.append("decor_" + k)
	out.append_array(Models.PICKUPS)
	out.append_array(["zeus_throne", "poseidon_throne", "pilgrim_gate"])   # big pieces (v0.4.254)
	return out

static func counts(list: Array) -> Dictionary:
	var c := {}
	for e in list:
		if not c.has(e[0]):
			c[e[0]] = [0, 0]
		c[e[0]][1] += 1
		if e[2]:
			c[e[0]][0] += 1
	return c
