class_name Art
## Loads pictures and makes materials. Anything missing falls back to a plain colour,
## so a picture can be added or removed without breaking the game.

static var _tex := {}
static var _mat := {}
static var _font := {}

static func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		var full := "res://art/%s.png" % path
		_tex[path] = load(full) if ResourceLoader.exists(full) else null
	return _tex[path]

static func icon(id: String) -> Texture2D: return tex("icons/" + Data.base(id))

static func mat(tile: String, tint := Color.WHITE, scale := 1.0) -> StandardMaterial3D:
	var key := "%s%s%s" % [tile, tint, scale]
	if not _mat.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = tint
		m.albedo_texture = tex("tiles/" + tile) if tile else null
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		m.roughness = 1.0
		if scale != 1.0 or tile.begins_with("leaves") or tile == "bark":
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * scale
		_mat[key] = m
	return _mat[key]

static func glow(c: Color, e := 1.5) -> StandardMaterial3D:
	var key := "glow%s%s" % [c, e]
	if not _mat.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = e
		_mat[key] = m
	return _mat[key]

static func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

static func title_font() -> Font: return load("res://fonts/CinzelDecorative-Bold.ttf")
static func text_font(weight := 400) -> Font:
	if not _font.has(weight):
		var f := FontVariation.new()
		f.base_font = load("res://fonts/InterTight.ttf")
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		_font[weight] = f
	return _font[weight]
