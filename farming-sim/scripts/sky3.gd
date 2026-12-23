class_name Sky3
extends Node3D
## Sun, sky colour, lamps and weather.

const KEYS := [  # minute, sun colour, sun strength, ambient colour, ambient strength
	[0, "5a6fb8", .22, "3a4378", .75], [330, "7a7fc0", .3, "4c5086", .8], [400, "ffc79a", .85, "a99ab0", .75], [540, "fff0d8", 1.15, "b9c4d8", .72],
	[960, "fff0d0", 1.15, "b9c4d8", .72], [1090, "ffb070", 1.0, "c09a98", .7], [1180, "b07ab0", .45, "6a5c98", .75], [1290, "5a6fb8", .25, "3a4378", .75], [1600, "5a6fb8", .22, "3a4378", .75]]

var sun := DirectionalLight3D.new()
var env := Environment.new()
var rain := CPUParticles3D.new()
var night := 0.0

func _ready() -> void:
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.light_specular = 0
	sun.directional_shadow_max_distance = 45
	add_child(sun)
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true
	env.glow_intensity = .35
	we.environment = env
	add_child(we)
	rain.amount = 420
	rain.lifetime = .9
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(14, .5, 11)
	rain.position.y = 9
	rain.emitting = false
	add_child(rain)

func set_time(minute: float, weather: String, where: String) -> void:
	if where == "under":
		sun.light_color = Color("8f86e0")
		sun.light_energy = .5
		env.ambient_light_color = Color("8078c0")
		env.ambient_light_energy = .75
		env.background_color = Color("0b0914")
		sun.rotation_degrees = Vector3(-70, 25, 0)
		night = 1.0
		_weather("clear")
		return
	var a: Array = KEYS[0]
	var b: Array = KEYS[-1]
	for i in KEYS.size() - 1:
		if minute >= KEYS[i][0] and minute <= KEYS[i + 1][0]:
			a = KEYS[i]
			b = KEYS[i + 1]
	var t := clampf((minute - a[0]) / float(b[0] - a[0]), 0, 1)
	var dull := .55 if weather in ["rain", "storm"] else .85 if weather == "snow" else 1.1 if weather == "heat" else 1.0
	sun.light_color = Color(a[1]).lerp(Color(b[1]), t)
	sun.light_energy = lerpf(a[2], b[2], t) * dull
	env.ambient_light_color = Color(a[3]).lerp(Color(b[3]), t)
	env.ambient_light_energy = lerpf(a[4], b[4], t)
	env.background_color = env.ambient_light_color.darkened(.35)
	var day := clampf((minute - 360) / 840.0, 0, 1)
	sun.rotation_degrees = Vector3(-38 - sin(day * PI) * 27, lerpf(65, -65, day), 0)
	night = clampf((minute - 1050) / 150.0, 0, 1) + clampf((400 - minute) / 60.0, 0, 1)
	_weather(weather)

func _weather(w: String) -> void:
	var on := w in ["rain", "storm", "snow"]
	if rain.emitting == on: return
	rain.emitting = on
	var b := BoxMesh.new()
	var snow := w == "snow"
	b.size = Vector3(.06, .06, .06) if snow else Vector3(.02, .4, .02)
	b.material = Art.mat("", Color("ffffff") if snow else Color("a9c8e0"))
	rain.mesh = b
	rain.lifetime = 4.0 if snow else .9
	rain.gravity = Vector3(.3, -.6, 0) if snow else Vector3(0, -9, 0)
	rain.initial_velocity_min = 1.5 if snow else 8.0
	rain.initial_velocity_max = 2.5 if snow else 10.0
	rain.direction = Vector3.DOWN
	rain.spread = 12 if snow else 2
