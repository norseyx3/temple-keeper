class_name RugTiles
extends RefCounted
## Rug floors that follow a room's outline (Hya, v0.4.169), cut at runtime from one PNG
## (art/tiles/room_dormitory.png), so redrawing that file updates every piece:
##   - the key-pattern band along its top edge (rows 0-6) runs along every side of the room's
##     outline, rotated to fit;
##   - the plain middle rows are the rug's field;
##   - a small closed square fills outside corners and inside (L-shaped) corners;
##   - a round medallion sits on every tile whose 8 neighbours are all the same room,
##     so a 3x3 rug has one in the middle and a 3x4 rug has two.

const BAND := 7
const N := 1
const E := 2
const S := 4
const W := 8
const NE := 16
const SE := 32
const SW := 64
const NW := 128
const CIRCLE := 256
const ROOMS := ["room_dormitory"]
## Framed rooms (v0.4.176): the PNG has its border drawn on all four sides, `width` px wide.
## Inside the room the game uses <art>_fill.png instead, and copies the PNG's own border only
## onto sides on the room's outline, so the frame goes round the room, not round every tile.
const FRAMED := {"room_grove": 7, "room_barracks": 3, "room_prison": 2, "room_statue": 6, "room_range": 3}

static var _base := {}
static var _cache := {}


static func available(art: String) -> bool:
	if FRAMED.has(art):
		return TileArt.has(art) and TileArt.has(art + "_fill")
	return art in ROOMS and TileArt.has(art)


static func mask_at(map, c: Vector2i) -> int:
	## Which neighbours are the same room, the open diagonals inside joined corners, and
	## whether all eight neighbours are (the medallion).
	var r: int = map.rooms.get(c, -1)
	var same := func(d: Vector2i) -> bool: return map.rooms.get(c + d, -2) == r
	var m := 0
	for d in [[Vector2i(0, -1), N], [Vector2i(1, 0), E], [Vector2i(0, 1), S], [Vector2i(-1, 0), W]]:
		if same.call(d[0]):
			m |= d[1]
	var all8 := m == (N | E | S | W)
	for d in [[Vector2i(1, -1), N, E, NE], [Vector2i(1, 1), S, E, SE], [Vector2i(-1, 1), S, W, SW], [Vector2i(-1, -1), N, W, NW]]:
		if not same.call(d[0]):
			all8 = false
			if (m & d[1]) and (m & d[2]):
				m |= d[3]
	if all8:
		m |= CIRCLE
	return m


static func texture(art: String, mask: int) -> ImageTexture:
	var key := "%s_%d" % [art, mask]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(build(art, mask))
	return _cache[key]


static func _load(art: String) -> Image:
	if not _base.has(art):
		var img: Image = (load(TileArt.path(art)) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		_base[art] = img
	return _base[art]


static func build(art: String, mask: int) -> Image:
	if FRAMED.has(art):
		return _build_framed(art, mask & 255)
	var b := _load(art)
	var gold := b.get_pixel(0, 1)
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	# Field: the plain middle rows (8-25), mirrored to fill the tile.
	var rows := range(BAND + 1, 32 - BAND)
	for y in 32:
		var i: int = y % (rows.size() * 2)
		var src: int = rows[i] if i < rows.size() else rows[rows.size() * 2 - 1 - i]
		for x in 32:
			img.set_pixel(x, y, b.get_pixel(x, src))
	# Bands on the outline (band row 0 is the outer edge).
	for r in BAND:
		for i in 32:
			var px := b.get_pixel(i, r)
			if not (mask & N): img.set_pixel(i, r, px)
			if not (mask & S): img.set_pixel(31 - i, 31 - r, px)
			if not (mask & E): img.set_pixel(31 - r, i, px)
			if not (mask & W): img.set_pixel(r, 31 - i, px)
	# Corner squares: outside corners and inside corners.
	for cn in [[N, E, NE, 32 - BAND, 0], [S, E, SE, 32 - BAND, 32 - BAND], [S, W, SW, 0, 32 - BAND], [N, W, NW, 0, 0]]:
		var outside: bool = not (mask & cn[0]) and not (mask & cn[1])
		if outside or (mask & cn[2]):
			_corner(img, b, gold, cn[3], cn[4])
	if mask & CIRCLE:
		_medallion(img, b, gold)
	return img


static func _corner(img: Image, b: Image, gold: Color, ox: int, oy: int) -> void:
	## A closed key square: field margin, gold frame, a gold dot in the middle.
	var field := b.get_pixel(0, 0)
	for y in BAND:
		for x in BAND:
			var p := field
			var ring := (x == 1 or x == BAND - 2 or y == 1 or y == BAND - 2) and x > 0 and y > 0 and x < BAND - 1 and y < BAND - 1
			if ring or (x == BAND / 2 and y == BAND / 2):
				p = gold
			img.set_pixel(ox + x, oy + y, p)


static func _medallion(img: Image, b: Image, gold: Color) -> void:
	## Round centrepiece: two gold rings, a darker field between, a gold boss in the middle,
	## and eight beads on the outer ring.
	var dark := b.get_pixel(0, 12).darkened(0.25)
	for y in 32:
		for x in 32:
			var d := Vector2(x - 15.5, y - 15.5).length()
			if d <= 12.0 and d > 10.6:
				img.set_pixel(x, y, gold)
			elif d <= 10.6 and d > 8.0:
				img.set_pixel(x, y, dark)
			elif d <= 8.0 and d > 6.8:
				img.set_pixel(x, y, gold)
			elif d <= 2.6:
				img.set_pixel(x, y, gold)
	for k in 8:
		var a := k * TAU / 8.0
		var p := Vector2(15.5, 15.5) + Vector2(cos(a), sin(a)) * 9.3
		img.set_pixel(int(round(p.x)), int(round(p.y)), gold)


static func _build_framed(art: String, mask: int) -> Image:
	var b := _load(art)
	var img: Image = _load(art + "_fill").duplicate()
	var w: int = FRAMED[art]
	for y in 32:
		for x in 32:
			var edge := (not (mask & N) and y < w) or (not (mask & S) and y > 31 - w) \
				or (not (mask & W) and x < w) or (not (mask & E) and x > 31 - w)
			# Inside corners (both sides joined, the diagonal open): the PNG's own corner piece.
			var inner := (mask & NE and x > 31 - w and y < w) or (mask & SE and x > 31 - w and y > 31 - w) \
				or (mask & SW and x < w and y > 31 - w) or (mask & NW and x < w and y < w)
			if inner:
				img.set_pixel(x, y, b.get_pixel(x, y))
			elif edge:
				# Along a straight run, take the border from the middle of the PNG's side, not its
				# corner, so there's no notch where two room tiles meet (Hya, v0.4.177).
				var sx := x
				var sy := y
				var horiz := (not (mask & N) and y < w) or (not (mask & S) and y > 31 - w)
				var vert := (not (mask & W) and x < w) or (not (mask & E) and x > 31 - w)
				if horiz and not vert:
					if x < w: sx = x + w
					elif x > 31 - w: sx = x - w
				elif vert and not horiz:
					if y < w: sy = y + w
					elif y > 31 - w: sy = y - w
				img.set_pixel(x, y, b.get_pixel(sx, sy))
	return img
