class_name Hex
## The board: 7 columns by 8 rows of hexes, odd rows shifted right by half a tile.
## Rows 0-3 are the god's half, rows 4-7 are yours.

const COLS := 7
const ROWS := 8

static func inside(h: Vector2i) -> bool:
	return h.x >= 0 and h.x < COLS and h.y >= 0 and h.y < ROWS

static func neighbours(h: Vector2i) -> Array[Vector2i]:
	var s := h.y & 1
	var out: Array[Vector2i] = []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(s, -1), Vector2i(s - 1, -1), Vector2i(s, 1), Vector2i(s - 1, 1)]:
		if inside(h + d):
			out.append(h + d)
	return out

static func dist(a: Vector2i, b: Vector2i) -> int:
	var aq := a.x - (a.y - (a.y & 1)) / 2
	var bq := b.x - (b.y - (b.y & 1)) / 2
	var dq := aq - bq
	var dr := a.y - b.y
	return maxi(absi(dq), maxi(absi(dr), absi(dq + dr)))
