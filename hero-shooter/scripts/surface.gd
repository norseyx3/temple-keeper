class_name Surface
## The painted surfaces shared by the games. Surface.mat("marble_wall") gives a material for any shape: it needs no UVs.
## Pictures come from art/surfaces: NAME.png (colour), NAME_n.png (bumps), NAME_orm.png (shade, roughness, metal).
static var dir := "res://art/surfaces/"
static var finder := Callable()   # optional: func(name) -> Texture2D or null, asked first, for art the player has swapped in
static var shader: Shader
static var made := {}
static var means := {}

static func pic(n: String) -> Texture2D:
	if finder.is_valid():
		var own = finder.call(n)
		if own: return own
	var f := dir + n + ".png"
	return load(f) if ResourceLoader.exists(f) else null

static func mean(n: String) -> Color:   # the average colour, for `quiet`
	if not finder.is_valid() and SurfaceMeans.ALL.has(n): return SurfaceMeans.ALL[n]
	if not means.has(n):
		var t := pic(n); var i: Image = t.get_image().duplicate() if t else null
		if i == null: return Color(0.5, 0.5, 0.5)
		if i.is_compressed(): i.decompress()
		i.clear_mipmaps(); i.convert(Image.FORMAT_RGB8); i.resize(16, 16, Image.INTERPOLATE_BILINEAR); i.resize(1, 1, Image.INTERPOLATE_BILINEAR); means[n] = i.get_pixel(0, 0)
	return means[n]

## Water that needs no UVs either: deep and light are its two colours, both see-through as their alpha says.
static func water(deep: Color, light: Color, flow := Vector2(0.05, 0.02), glow := 0.0) -> ShaderMaterial:
	var key := ["water", deep, light, flow, glow]
	if made.has(key): return made[key]
	var m := ShaderMaterial.new(); m.shader = load(dir + "water.gdshader"); m.set_shader_parameter("lines", pic("water_lines")); m.set_shader_parameter("bumps", pic("water_lines_n"))
	m.set_shader_parameter("deep", deep); m.set_shader_parameter("light_col", light); m.set_shader_parameter("flow", flow); m.set_shader_parameter("glow", glow); made[key] = m
	return m

## `more` sets anything in surface.gdshader, for example {"quiet": 0.3, "low_reach": 3.0}. A "band" and a "mark" (an emblem) are given by name.
static func mat(n: String, tint := Color.WHITE, more := {}) -> ShaderMaterial:
	var key := [n, tint, more]
	if made.has(key): return made[key]
	if shader == null: shader = load(dir + "surface.gdshader")
	var m := ShaderMaterial.new(); m.shader = shader
	m.set_shader_parameter("colour", pic(n)); m.set_shader_parameter("bumps", pic(n + "_n")); m.set_shader_parameter("orm", pic(n + "_orm"))
	m.set_shader_parameter("tint", tint); m.set_shader_parameter("flat_colour", mean(n))
	for k in more:
		if k == "band": m.set_shader_parameter("has_band", true); m.set_shader_parameter("band", pic(more[k])); m.set_shader_parameter("band_bumps", pic(more[k] + "_n"))
		elif k == "mark": m.set_shader_parameter("has_mark", true); m.set_shader_parameter("mark", pic(more[k]))
		else: m.set_shader_parameter(k, more[k])
	if more.has("moss"): m.set_shader_parameter("moss_pic", pic("grass"))
	made[key] = m
	return m
