class_name CameraRig
extends Node3D
## Tilted overhead camera. WASD / arrow keys / screen edge to pan, hold Q or E to rotate,
## mouse wheel to zoom.

var camera: Camera3D
var zoom := Config.CAMERA_ZOOM_DEFAULT
var _yaw := 0.0
var bounds := Rect2(0, 0, Config.MAP_W, Config.MAP_H)


func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 50.0
	add_child(camera)
	camera.current = true
	_place_camera()

func _process(delta: float) -> void:
	delta /= maxf(Engine.time_scale, 0.01)   # camera ignores game speed
	var move := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		move.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		move.y += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		move.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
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
		move = move.normalized()
		var right := Vector3(cos(_yaw), 0, -sin(_yaw))
		var forward := Vector3(-sin(_yaw), 0, -cos(_yaw))
		var speed := Config.CAMERA_PAN_SPEED * Settings.camera_speed * (zoom / Config.CAMERA_ZOOM_DEFAULT)
		pan_by((right * move.x - forward * move.y) * speed * delta)
	var turn := 0.0
	if Input.is_physical_key_pressed(KEY_Q):
		turn += 1.0
	if Input.is_physical_key_pressed(KEY_E):
		turn -= 1.0
	_yaw += turn * deg_to_rad(Config.CAMERA_ROTATE_SPEED) * delta
	rotation.y = _yaw
	_place_camera()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(Config.CAMERA_ZOOM_MIN, zoom * 0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(Config.CAMERA_ZOOM_MAX, zoom * 1.1)

func pan_by(offset: Vector3) -> void:
	position += Vector3(offset.x, 0, offset.z)
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.z = clampf(position.z, bounds.position.y, bounds.end.y)

func _place_camera() -> void:
	var pitch := deg_to_rad(Config.CAMERA_PITCH_DEG)
	camera.position = Vector3(0, sin(pitch) * zoom, cos(pitch) * zoom)
	camera.rotation = Vector3(-pitch, 0, 0)
