class_name Body
extends Node3D
## A simple figure made of shapes, shared by Zeus, foes and allies. Swap for real models later.

var hp := 1.0
var max_hp := 1.0
var dead := false
var stun := 0.0
var radius := 0.3
var push := Vector3.ZERO      # knockback, fades quickly
var _mats: Array[StandardMaterial3D] = []
var _flash := 0.0
var _lean := 0.0
var _walk := 0.0
var _rig := Node3D.new()

func build(color: Color, r: float, h: float) -> void:
	radius = r
	add_child(_rig)
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	part(c, Vector3(0, h / 2.0, 0), color)

func part(mesh: Mesh, at: Vector3, color: Color, rot := Vector3.ZERO, shiny := false) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.35 if shiny else 0.9
	m.metallic = 0.6 if shiny else 0.0
	m.emission_enabled = true
	m.emission = Color.BLACK
	_mats.append(m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	mi.rotation_degrees = rot
	_rig.add_child(mi)
	return mi

static func cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	return c

static func box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b

static func prism(s: Vector3) -> PrismMesh:
	var p := PrismMesh.new()
	p.size = s
	return p

func face(dir: Vector3) -> void:
	if dir.length_squared() > 0.001:
		rotation.y = atan2(dir.x, dir.z)

func flash() -> void:
	_flash = 1.0

func lean() -> void:
	_lean = 1.0

func animate(delta: float, moving: bool) -> void:
	_flash = maxf(0.0, _flash - delta * 7.0)
	for m in _mats:
		m.emission = Color(_flash, _flash, _flash) if stun <= 0.0 else Color(0.15, 0.25, 0.1) + Color(_flash, _flash, _flash)
	_lean = maxf(0.0, _lean - delta * 5.0)
	_rig.rotation.x = 0.55 * sin(_lean * PI)
	_walk = _walk + delta * 13.0 if moving else 0.0
	_rig.rotation.z = sin(_walk) * 0.09
	_rig.position.y = absf(sin(_walk)) * 0.06
