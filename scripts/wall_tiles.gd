class_name WallTiles
extends RefCounted
## Joins fortified wall tops to their neighbours (v0.4.55, ian's ask).
## Everything is cut from ian's one art/tiles/zeus_wall_top.png at runtime, so redrawing
## that single file updates every piece:
##   - the decorated band along its top edge (rows 0-4) is drawn on every side that faces
##     something other than wall, rotated to fit;
##   - the dark spine line runs toward every side that joins another wall;
##   - the gold medallion stays in the middle;
##   - a small gold square fills inside corners, where two joined sides meet around an open diagonal;
##   - ivy creeps in from the banded edges, more of it for the leafier wall variants.

const BAND := 5
const N := 1
const E := 2
const S := 4
const W := 8
const NE := 16
const SE := 32
const SW := 64
const NW := 128

const STEM := Color8(78, 108, 52)
const LEAF := Color8(135, 173, 85)
const LEAF_HI := Color8(175, 193, 104)
const LEAF_DK := Color8(98, 132, 62)
const FLOWER := Color8(205, 183, 95)

static var _base: Image
static var _fill: Image
static var _bases := {}   # god -> top image (v0.4.171: each side's walls have their own art)
static var _fills := {}
static var _cache := {}

static func clear_cache() -> void:
	## A new biome: wall tops rebuild with its rock.
	_bases.clear()
	_fills.clear()
	_cache.clear()


static func available() -> bool:
	return TileArt.has("fortified_top")


static func mask_at(map, c: Vector2i) -> int:
	## Which neighbours are fortified wall too, plus open diagonals inside joined corners.
	var m := 0
	var dirs := [[Vector2i(0, -1), N], [Vector2i(1, 0), E], [Vector2i(0, 1), S], [Vector2i(-1, 0), W]]
	var own: int = map.wall_owner.get(c, 0)
	var same := func(o: Vector2i) -> bool: return map.get_tile(o) == Tiles.FORTIFIED and map.wall_owner.get(o, 0) == own
	for d in dirs:
		if same.call(c + d[0]):
			m |= d[1]
	var diags := [[Vector2i(1, -1), N, E, NE], [Vector2i(1, 1), S, E, SE], [Vector2i(-1, 1), S, W, SW], [Vector2i(-1, -1), N, W, NW]]
	for d in diags:
		if (m & d[1]) and (m & d[2]) and not same.call(c + d[0]):
			m |= d[3]
	return m


static func texture(mask: int, ivy: int, god := "zeus", tint := Color.TRANSPARENT) -> ImageTexture:
	## god: whose wall art; "" with a tint recolours Zeus's for a side with no art yet.
	var key := "%d_%d_%s_%s" % [mask, ivy, god, tint.to_html()]
	if _cache.has(key):
		return _cache[key]
	var img := build(mask, ivy, god if god != "" else "zeus")
	if god == "":
		img = Factions.recolour(img, tint)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _load_base(god := "zeus") -> void:
	if _bases.has(god):
		_base = _bases[god]
		_fill = _fills[god]
		return
	var tex: Texture2D = load(TileArt.path("fortified_top" if god == "zeus" else god + "_wall_top"))
	_base = tex.get_image()
	if _base.is_compressed():
		_base.decompress()
	_base.convert(Image.FORMAT_RGBA8)
	_bases[god] = _base
	_load_fill(god)
	_fills[god] = _fill


static func _load_fill(god: String) -> void:
	# The stone inside the frame is ian's rock top, pixel for pixel, so the cobbles line up
	# with the uncut rock next to the wall (v0.4.57). Every side's walls share it (Hya, v0.4.173).
	if TileArt.has("rock_top"):
		var rt: Texture2D = Biomes.texture(TileArt.path("rock_top"))   # the biome's rock (v0.4.180)
		_fill = rt.get_image()
		if _fill.is_compressed():
			_fill.decompress()
		_fill.convert(Image.FORMAT_RGBA8)
		return
	# No rock art: a clean fill from the plain rows of the wall top.
	_fill = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var rows := [7, 8, 9, 10, 11, 20, 21, 22, 23, 24, 25]
	for y in 32:
		var src: int = rows[y % rows.size()]
		var flip := (y / rows.size()) % 2 == 1
		for x in 32:
			_fill.set_pixel(x, y, _base.get_pixel(31 - x if flip else x, src))


static func build(mask: int, ivy: int, god := "zeus") -> Image:
	_load_base(god)
	var img: Image = _fill.duplicate()
	var spine := _base.get_pixel(0, 15)
	# Spine arms toward joined sides.
	for i in 16:
		if mask & E:
			for t in [15, 16]: img.set_pixel(16 + i, t, spine)
		if mask & W:
			for t in [15, 16]: img.set_pixel(i, t, spine)
		if mask & N:
			for t in [15, 16]: img.set_pixel(t, i, spine)
		if mask & S:
			for t in [15, 16]: img.set_pixel(t, 16 + i, spine)
	# Bands on open sides (band row 0 is the outer edge).
	for r in BAND:
		for i in 32:
			var px := _base.get_pixel(i, r)
			if not (mask & N): img.set_pixel(i, r, px)
			if not (mask & S): img.set_pixel(31 - i, 31 - r, px)
			if not (mask & E): img.set_pixel(31 - r, i, px)
			if not (mask & W): img.set_pixel(r, 31 - i, px)
	# Corner squares close the gold frame: outside corners (both sides open) and inside
	# corners (both sides joined around an open diagonal) get the same closed 5x5 piece.
	var corners := [[N, E, NE, 32 - BAND, 0], [S, E, SE, 32 - BAND, 32 - BAND], [S, W, SW, 0, 32 - BAND], [N, W, NW, 0, 0]]
	for cn in corners:
		var outside: bool = not (mask & cn[0]) and not (mask & cn[1])
		if outside or (mask & cn[2]):
			_corner_piece(img, cn[3], cn[4])
	# Medallion: the non-stone pixels of the tile's centre.
	for y in range(12, 20):
		for x in range(13, 19):
			var p := _base.get_pixel(x, y)
			if _is_trim(p):
				img.set_pixel(x, y, p)
	if ivy > 0:
		_add_ivy(img, mask, ivy)
	return img


static func _corner_piece(img: Image, ox: int, oy: int) -> void:
	## A closed square: the band's edge line all round, its gold pattern (rows 1-3) inside.
	var line := _base.get_pixel(0, 0)
	for y in BAND:
		for x in BAND:
			var p := line
			if x > 0 and y > 0 and x < BAND - 1 and y < BAND - 1:
				p = _base.get_pixel(x - 1, y)
			img.set_pixel(ox + x, oy + y, p)


static func _is_trim(p: Color) -> bool:
	## Gold, cream and the light grey-brown outline of ian's trim (not the dark stone).
	return p.get_luminance() > 0.35


static func _add_ivy(img: Image, mask: int, level: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("ivy %d %d" % [mask, level])
	var starts := []   # vines creep in from banded (open) edges, or from anywhere on a fully joined top
	for i in 32:
		if not (mask & N): starts.append([Vector2i(i, 1), Vector2i(0, 1)])
		if not (mask & S): starts.append([Vector2i(i, 30), Vector2i(0, -1)])
		if not (mask & E): starts.append([Vector2i(30, i), Vector2i(-1, 0)])
		if not (mask & W): starts.append([Vector2i(1, i), Vector2i(1, 0)])
	if starts.is_empty():
		for i in 8:
			starts.append([Vector2i(rng.randi_range(2, 29), rng.randi_range(2, 29)), [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][i % 4]])
	var vines: int = [0, 2, 4, 7][level]
	var leafy: float = [0.0, 0.45, 0.6, 0.8][level]
	for v in vines:
		var st: Array = starts[rng.randi() % starts.size()]
		var p: Vector2i = st[0]
		var dir: Vector2i = st[1]
		var length := rng.randi_range([0, 6, 9, 13][level], [0, 10, 15, 22][level])
		for k in length:
			_put(img, p, STEM)
			if rng.randf() < leafy:
				var side := Vector2i(dir.y, dir.x) * (1 if rng.randf() < 0.5 else -1)
				_put(img, p + side, [LEAF, LEAF, LEAF_HI, LEAF_DK][rng.randi() % 4])
				if rng.randf() < 0.4:
					_put(img, p + side * 2, LEAF_DK)
			if rng.randf() < 0.06:
				_put(img, p + Vector2i(dir.y, dir.x), FLOWER)
			p += dir
			var r := rng.randf()
			if r < 0.2:
				p += Vector2i(dir.y, dir.x)
			elif r < 0.4:
				p -= Vector2i(dir.y, dir.x)
			if p.x < 0 or p.y < 0 or p.x > 31 or p.y > 31:
				break
	if level == 3:
		# Overgrown: a leafy fringe along the open edges.
		for s in starts:
			if rng.randf() < 0.5:
				_put(img, s[0], [LEAF, LEAF_HI, LEAF_DK][rng.randi() % 3])


static func _put(img: Image, p: Vector2i, c: Color) -> void:
	if p.x >= 0 and p.y >= 0 and p.x < 32 and p.y < 32:
		img.set_pixel(p.x, p.y, c)
