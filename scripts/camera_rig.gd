class_name CameraRig
extends Node3D
## Tilted overhead camera. WASD / arrow keys / screen edge to pan, hold Q or E to rotate,
## mouse wheel to zoom.

var camera: Camera3D
var zoom := Config.CAMERA_ZOOM_DEFAULT if Settings.classic_view else Config.CAMERA_ZOOM_CLOSE
var _yaw := 0.0
var bounds := Rect2(0, 0, Config.MAP_W, Config.MAP_H)
var trauma := 0.0      # screen shake, 0..1, fades out (v0.4.227)
var _shake_t := 0.0

## Shakes the view: amount 0..1, weaker the further `at` is from what you're looking at.
func shake(amount: float, at := Vector3.INF) -> void:
	if not Settings.screen_shake:
		return
	if at != Vector3.INF:
		var d := Vector2(at.x - position.x, at.z - position.z).length()
		amount *= clampf(1.0 - d / (zoom * 1.6), 0.0, 1.0)
	trauma = minf(1.0, trauma + amount)


## Camera bookmarks (v0.4.247): Ctrl+F6/F7/F8 remembers the view, F6/F7/F8 jumps back.
var bookmarks := {}
var follow: Node3D = null   # the camera glides after this unit until you pan (v0.4.279)
var _last_pos := Vector3.INF

func remember(slot: int) -> void:
	bookmarks[slot] = [position, _yaw, zoom]

func recall(slot: int) -> bool:
	if not bookmarks.has(slot):
		return false
	var b: Array = bookmarks[slot]
	position = b[0]
	_yaw = b[1]
	rotation.y = _yaw
	zoom = b[2]
	_place_camera()
	return true


func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 50.0
	add_child(camera)
	camera.current = true
	_place_camera()

func _process(delta: float) -> void:
	delta /= maxf(Engine.time_scale, 0.01)   # camera ignores game speed
	var move := Vector2.ZERO
	if Keys.held("pan_up") or Input.is_physical_key_pressed(KEY_UP):
		move.y -= 1
	if Keys.held("pan_down") or Input.is_physical_key_pressed(KEY_DOWN):
		move.y += 1
	if Keys.held("pan_left") or Input.is_physical_key_pressed(KEY_LEFT):
		move.x -= 1
	if Keys.held("pan_right") or Input.is_physical_key_pressed(KEY_RIGHT):
		move.x += 1
	if Settings.edge_scroll and DisplayServer.window_is_focused():
		var mp := get_viewport().get_mouse_position()
		var size := get_viewport().get_visible_rect().size
		var m := Config.EDGE_SCROLL_MARGIN
		if mp.x >= 0 and mp.y >= 0 and mp.x <= size.x and mp.y <= size.y:
			if mp.x < m: move.x -= 1
			elif mp.x > size.x - m: move.x += 1
			if mp.y < m: move.y -= 1
			elif mp.y > size.y - m: move.y += 1
	if move != Vector2.ZERO:
		follow = null   # panning takes the camera back
	elif follow != null:
		if not is_instance_valid(follow) or follow.get("dead") == true or not follow.visible \
				or (_last_pos != Vector3.INF and position.distance_to(_last_pos) > 0.01):
			follow = null   # gone, or moved some other way (minimap, drag, a jump)
		else:
			var want := Vector3(follow.position.x, 0, follow.position.z)
			position = position.lerp(want, minf(1.0, delta * 6.0))
	_last_pos = position
	if move != Vector2.ZERO:
		move = move.normalized()
		var right := Vector3(cos(_yaw), 0, -sin(_yaw))
		var forward := Vector3(-sin(_yaw), 0, -cos(_yaw))
		var speed := Config.CAMERA_PAN_SPEED * Settings.camera_speed * (zoom / Config.CAMERA_ZOOM_DEFAULT)
		pan_by((right * move.x - forward * move.y) * speed * delta)
	var turn := 0.0
	if Keys.held("turn_left"):
		turn += 1.0
	if Keys.held("turn_right"):
		turn -= 1.0
	_yaw += turn * deg_to_rad(Config.CAMERA_ROTATE_SPEED) * delta
	rotation.y = _yaw
	trauma = maxf(0.0, trauma - delta * 1.6)
	_shake_t += delta
	_place_camera()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			# Zoom toward the spot under the mouse, like a map app (v0.4.287).
			var before := _ground(event.position)
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom = maxf(Config.CAMERA_ZOOM_MIN, zoom * 0.9)
			else:
				zoom = minf(Config.CAMERA_ZOOM_MAX, zoom * 1.1)
			_place_camera()
			var after := _ground(event.position)
			if Settings.zoom_to_cursor and before != Vector3.INF and after != Vector3.INF:
				pan_by(before - after)
				_last_pos = position

## Where a screen point meets the floor (y = 0), or INF.
func _ground(screen: Vector2) -> Vector3:
	if camera == null or not camera.is_inside_tree():
		return Vector3.INF
	var o := camera.project_ray_origin(screen)
	var d := camera.project_ray_normal(screen)
	if absf(d.y) < 0.001:
		return Vector3.INF
	var t := -o.y / d.y
	return o + d * t if t > 0.0 else Vector3.INF

func pan_by(offset: Vector3) -> void:
	position += Vector3(offset.x, 0, offset.z)
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.z = clampf(position.z, bounds.position.y, bounds.end.y)

func _place_camera() -> void:
	var pitch := deg_to_rad(Config.CAMERA_PITCH_DEG if Settings.classic_view else Config.CAMERA_PITCH_CLOSE)
	camera.position = Vector3(0, sin(pitch) * zoom, cos(pitch) * zoom)
	camera.rotation = Vector3(-pitch, 0, 0)
	if trauma > 0.0:
		var k := trauma * trauma * 0.025 * zoom
		camera.position += Vector3(sin(_shake_t * 47.0) * k, sin(_shake_t * 53.0 + 1.3) * k * 0.6, 0)
		camera.rotation.z = sin(_shake_t * 41.0 + 0.7) * trauma * trauma * 0.02
