class_name Motion
extends RefCounted
## How Hyacinth moves. Pure numbers in, numbers out: no nodes, no input events.
## tests/solve.gd searches with this same class to prove every room can be crossed.

const DT := 1.0 / 60.0
const HW := 13.0
const H := 56.0

const RUN := 345.0
const JUMP_V := 800.0
const G_UP := 1750.0
const G_CUT := 4600.0      # let go of jump early and you stop rising quickly
const G_DOWN := 2150.0
const FALL_MAX := 860.0
const COYOTE := 0.09
const BUFFER := 0.11
const DASH_V := 900.0
const DASH_T := 0.2
const DASH_CD := 0.42
const SLIDE_V := 150.0
const WALL_V := 760.0
const WALL_T := 0.15
const DOUBLE_V := 740.0
const SLAM_WAIT := 0.12
const SLAM_V := 1250.0
const LIFT := 5200.0
const LIFT_V := 540.0

# Input bits
const L := 1
const R := 2
const U := 4
const D := 8
const J := 16       # jump held
const JP := 32      # jump pressed this frame
const DP := 64      # dash pressed this frame

# Event bits, read after step()
const E_JUMP := 1
const E_LAND := 2
const E_DASH := 4
const E_WALLJUMP := 8
const E_DOUBLE := 16
const E_SLAM := 32
const E_SLAM_LAND := 64

# Ability bits
const A_DASH := 1
const A_CLIMB := 2
const A_DOUBLE := 4
const A_SLAM := 8

var pos := Vector2.ZERO
var vel := Vector2.ZERO
var face := 1
var grounded := false
var coyote := 0.0
var buffer := 0.0
var dash_t := 0.0
var dash_cd := 0.0
var air_dash := true
var air_jump := true
var wall := 0            # side of the wall being slid on
var wall_t := 0.0
var wall_dir := 0
var slam_t := 0.0        # > 0 hovering before the drop, < 0 dropping
var drop_t := 0.0
var push_t := 0.0
var push_v := 0.0
var rising := false      # rising from a jump, so letting go cuts it short
var wind := 0.0          # a sideways push from outside, in pixels a second
var events := 0
var broke: Array[Vector2i] = []


func copy() -> Motion:
	var m := Motion.new()
	m.pos = pos
	m.vel = vel
	m.face = face
	m.grounded = grounded
	m.coyote = coyote
	m.buffer = buffer
	m.dash_t = dash_t
	m.dash_cd = dash_cd
	m.air_dash = air_dash
	m.air_jump = air_jump
	m.wall = wall
	m.wall_t = wall_t
	m.wall_dir = wall_dir
	m.slam_t = slam_t
	m.drop_t = drop_t
	m.rising = rising
	return m


func push(v: float, t: float) -> void:
	push_v = v
	push_t = t


func bounce(v: float) -> void:
	vel.y = -v
	rising = false
	air_dash = true
	air_jump = true
	slam_t = 0.0
	dash_t = 0.0


func stop() -> void:
	vel = Vector2.ZERO
	dash_t = 0.0
	slam_t = 0.0
	wall_t = 0.0
	push_t = 0.0
	buffer = 0.0


func step(inp: int, grid: Grid, abil: int) -> void:
	events = 0
	if not broke.is_empty():
		broke.clear()
	var dir := (1 if inp & R else 0) - (1 if inp & L else 0)
	coyote = maxf(0.0, coyote - DT)
	buffer = maxf(0.0, buffer - DT)
	dash_cd = maxf(0.0, dash_cd - DT)
	wall_t = maxf(0.0, wall_t - DT)
	drop_t = maxf(0.0, drop_t - DT)
	push_t = maxf(0.0, push_t - DT)
	if inp & JP:
		buffer = BUFFER

	# Slam: down and dash in the air.
	if (inp & DP) and (inp & D) and (abil & A_SLAM) and not grounded and slam_t == 0.0:
		slam_t = SLAM_WAIT
		dash_t = 0.0
		events |= E_SLAM
	elif (inp & DP) and (abil & A_DASH) and dash_cd <= 0.0 and slam_t == 0.0 and (grounded or air_dash):
		if wall != 0:
			face = -wall
		elif dir != 0:
			face = dir
		dash_t = DASH_T
		dash_cd = DASH_CD
		if not grounded:
			air_dash = false
		wall = 0
		wall_t = 0.0
		events |= E_DASH

	if slam_t != 0.0:
		vel.x = 0.0
		if slam_t > 0.0:
			vel.y = 0.0
			slam_t -= DT
			if slam_t <= 0.0:
				slam_t = -1.0
		else:
			vel.y = SLAM_V
	elif dash_t > 0.0:
		dash_t = maxf(0.0, dash_t - DT)
		vel = Vector2(DASH_V * face, 0.0)
	else:
		if wall_t > 0.0:
			vel.x = wall_dir * RUN
		else:
			vel.x = dir * RUN
			if dir != 0:
				face = dir
		if push_t > 0.0:
			vel.x = push_v + vel.x * 0.25
		# Jumps
		if buffer > 0.0:
			if (grounded or coyote > 0.0) and (inp & D) and _on_plank_only(grid):
				buffer = 0.0
				drop_t = 0.16
				grounded = false
				coyote = 0.0
			elif grounded or coyote > 0.0:
				_leap(JUMP_V, E_JUMP)
			elif wall != 0:
				wall_dir = -wall
				face = wall_dir
				wall_t = WALL_T
				vel.x = wall_dir * RUN
				_leap(WALL_V, E_WALLJUMP)
			elif (abil & A_DOUBLE) and air_jump:
				air_jump = false
				_leap(DOUBLE_V, E_DOUBLE)
		# Gravity
		if vel.y < 0.0:
			var cut := rising and not (inp & J)
			vel.y += (G_CUT if cut else G_UP) * DT
		else:
			rising = false
			vel.y += G_DOWN * DT
		var cap := SLIDE_V if wall != 0 and vel.y > 0.0 else FALL_MAX
		vel.y = minf(vel.y, cap)
		vel.x += wind
		if grid.at(floori(pos.x / Grid.T), floori((pos.y - 28.0) / Grid.T)) == Grid.WIND and vel.y > -LIFT_V:
			vel.y = maxf(vel.y - LIFT * DT, -LIFT_V)
			rising = false

	var was_grounded := grounded
	var fall := vel.y
	pos = grid.move_box(pos, HW, H, vel * DT, drop_t <= 0.0)
	var hx := grid.hit_x
	var hy := grid.hit_y
	grounded = false
	if hy == 1:
		if slam_t < 0.0:
			if _break_under(grid):
				grounded = false
			else:
				slam_t = 0.0
				vel.y = 0.0
				grounded = true
				events |= E_SLAM_LAND
		else:
			vel.y = 0.0
			grounded = true
			if not was_grounded and fall > 200.0:
				events |= E_LAND
	elif hy == -1 and vel.y < 0.0:
		vel.y = 0.0
	if hx != 0 and dash_t > 0.0:
		dash_t = 0.0
	if grounded:
		air_dash = true
		air_jump = true
		wall = 0
		coyote = COYOTE
	else:
		if was_grounded and vel.y < 0.0:
			coyote = 0.0
		wall = 0
		if (abil & A_CLIMB) and slam_t == 0.0 and dash_t <= 0.0 and wall_t <= 0.0:
			if dir != 0 and _wall_at(grid, dir):
				wall = dir
				if vel.y >= 0.0:
					air_dash = true
					air_jump = true


func _leap(v: float, ev: int) -> void:
	vel.y = -v
	rising = true
	buffer = 0.0
	coyote = 0.0
	grounded = false
	wall = 0
	events |= ev


func _wall_at(grid: Grid, side: int) -> bool:
	var px := pos.x + side * (HW + 2.0)
	return grid.solid_px(px, pos.y - 12.0) and grid.solid_px(px, pos.y - H + 8.0)


func _on_plank_only(grid: Grid) -> bool:
	var cy := floori((pos.y + 1.0) / Grid.T)
	var any := false
	for cx in range(floori((pos.x - HW) / Grid.T), floori((pos.x + HW - 0.01) / Grid.T) + 1):
		if grid.solid(cx, cy):
			return false
		if grid.at(cx, cy) == Grid.PLANK:
			any = true
	return any


func _break_under(grid: Grid) -> bool:
	var cy := floori((pos.y + 1.0) / Grid.T)
	var found := false
	for cx in range(floori((pos.x - HW) / Grid.T), floori((pos.x + HW - 0.01) / Grid.T) + 1):
		if grid.at(cx, cy) == Grid.CRACK:
			found = true
	if not found:
		return false
	# The whole patch gives way at once.
	var todo: Array[Vector2i] = []
	for cx in range(floori((pos.x - HW) / Grid.T), floori((pos.x + HW - 0.01) / Grid.T) + 1):
		todo.append(Vector2i(cx, cy))
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if c.x < 0 or c.y < 0 or c.x >= grid.w or c.y >= grid.h or grid.at(c.x, c.y) != Grid.CRACK:
			continue
		grid.put(c.x, c.y, Grid.EMPTY)
		broke.append(c)
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			todo.append(c + d)
	return true
