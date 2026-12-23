class_name Grid
extends RefCounted
## The tiles of one room, and box-against-tile movement. No engine physics, so
## the same code runs in the game and in the route checker (tests/solve.gd).

const T := 48.0
const EMPTY := 0
const SOLID := 1
const PLANK := 2   # one-way platform
const THORN := 3   # hurts, sends you back to safe ground
const CRACK := 4   # solid until slammed from above
const WEAK := 5    # solid until struck (secret walls)
const LETHE := 6   # river water: hurts like thorns
const WIND := 8    # rising air that carries you up
const GATE := 7    # solid while a boss fight is on

var w := 0
var h := 0
var cells := PackedByteArray()
var gate_shut := false

# Results of the last move_box call.
var hit_x := 0
var hit_y := 0


func setup(width: int, height: int) -> void:
	w = width
	h = height
	cells.resize(w * h)
	cells.fill(EMPTY)


func at(cx: int, cy: int) -> int:
	# Outside the room, the edge tiles carry on, so exits stay open.
	return cells[clampi(cy, 0, h - 1) * w + clampi(cx, 0, w - 1)]


func put(cx: int, cy: int, v: int) -> void:
	if cx >= 0 and cy >= 0 and cx < w and cy < h:
		cells[cy * w + cx] = v


func solid(cx: int, cy: int) -> bool:
	var c := at(cx, cy)
	return c == SOLID or c == CRACK or c == WEAK or (c == GATE and gate_shut)


func solid_px(px: float, py: float) -> bool:
	return solid(floori(px / T), floori(py / T))


func box_hits_solid(x: float, y: float, hw: float, height: float) -> bool:
	for cy in range(floori((y - height) / T), floori((y - 0.01) / T) + 1):
		for cx in range(floori((x - hw) / T), floori((x + hw - 0.01) / T) + 1):
			if solid(cx, cy):
				return true
	return false


## True if the box (feet at x, y) overlaps a hazard. Hazards are a little
## smaller than their tile, to be kind.
func box_hits_hazard(x: float, y: float, hw: float, height: float) -> bool:
	var m := 9.0
	for cy in range(floori((y - height) / T), floori((y - 0.01) / T) + 1):
		for cx in range(floori((x - hw) / T), floori((x + hw - 0.01) / T) + 1):
			var c := at(cx, cy)
			if c == THORN or c == LETHE:
				if x + hw > cx * T + m and x - hw < (cx + 1) * T - m \
						and y > cy * T + m and y - height < (cy + 1) * T - m:
					return true
	return false


## Moves a box whose feet are at pos. Sets hit_x and hit_y to the side that was hit.
func move_box(pos: Vector2, hw: float, height: float, delta: Vector2, use_planks := true) -> Vector2:
	hit_x = 0
	hit_y = 0
	var x := pos.x + delta.x
	var y := pos.y
	if delta.x != 0.0:
		var side := x + hw - 0.01 if delta.x > 0.0 else x - hw
		var cx := floori(side / T)
		for cy in range(floori((y - height) / T), floori((y - 0.01) / T) + 1):
			if solid(cx, cy):
				if delta.x > 0.0:
					x = cx * T - hw
					hit_x = 1
				else:
					x = (cx + 1) * T + hw
					hit_x = -1
				break
	var old_y := y
	y += delta.y
	var x0 := floori((x - hw) / T)
	var x1 := floori((x + hw - 0.01) / T)
	if delta.y >= 0.0:
		var cy := floori((y - 0.01) / T)
		for cx in range(x0, x1 + 1):
			var top := cy * T
			if solid(cx, cy) or (use_planks and at(cx, cy) == PLANK and old_y <= top + 0.02):
				y = top
				hit_y = 1
				break
	else:
		var cy := floori((y - height) / T)
		for cx in range(x0, x1 + 1):
			if solid(cx, cy):
				y = (cy + 1) * T + height
				hit_y = -1
				break
	return Vector2(x, y)


func on_ground(pos: Vector2, hw: float) -> bool:
	var cy := floori((pos.y + 1.0) / T)
	for cx in range(floori((pos.x - hw) / T), floori((pos.x + hw - 0.01) / T) + 1):
		if solid(cx, cy) or (at(cx, cy) == PLANK and pos.y <= cy * T + 1.0):
			return true
	return false


## Clear line between two points (for foes noticing you).
func sees(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, int(a.distance_to(b) / 20.0))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if solid_px(p.x, p.y):
			return false
	return true
