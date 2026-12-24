class_name AltarView extends Node3D
## A side altar: a low stone step anyone can walk over, with a golden bolt above it while it burns.
## The ring on the floor fills in the colour of the side that is claiming it.
const STEP := [[1.25, 0.0], [1.25, 0.05], [1.18, 0.09], [0.98, 0.09], [0.94, 0.06], [0.0, 0.06]]
const GOLD := Color(1.0, 0.8, 0.3)
var ring: MeshInstance3D
var sign_ := Node3D.new()
var fire: CPUParticles3D
var up := 0.0        # 1 while it burns
var spin := 0.0
var pop := 0.0
var high := 0.0     # it lifts out of the way of whoever stands under it

func build(flame: Color, look: Dictionary) -> void:
	var step := ArenaView.turned(STEP, (look.wall_tint as Color) * 0.55); step.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(step)
	ring = Fx.mark(Sim.ALTAR_R, GOLD); ring.position.y = 0.11; add_child(ring)
	var own := Art.prop("altar")
	if own: sign_.add_child(own)
	else: var bolt := Fx.cut("bolt", Vector3(1.35, 0.3, 1.9), GOLD); bolt.rotation.x = 0.65; sign_.add_child(bolt)
	add_child(sign_)
	if not Fx.off: fire = Effect.fire(0.9); Effect.paint(fire, flame); fire.position.y = 0.1; add_child(fire)

func taken() -> void: pop = 1.0

func follow(a: Dictionary, side: Color, fighting: bool, dt: float) -> void:
	var lit: bool = a.t <= 0.0 and fighting
	up = move_toward(up, 1.0 if lit else 0.0, dt * (3.0 if lit else 6.0)); pop = maxf(0.0, pop - dt * 3.0); spin += dt * (1.4 + a.k * 7.0)
	sign_.visible = up > 0.01; high = move_toward(high, 1.0 if a.k > 0.0 else 0.0, dt * 4.0); sign_.position.y = 1.7 + high * 2.1 + sin(spin * 1.3) * 0.08 + pop * 0.8; sign_.rotation.y = sin(spin) * 0.35; sign_.scale = Vector3.ONE * maxf(0.01, up)
	if fire: fire.emitting = lit
	var m := ring.material_override as ShaderMaterial; ring.visible = fighting
	m.set_shader_parameter("col", Color(side if a.k > 0.0 else GOLD, 1.0 if lit else 0.35)); m.set_shader_parameter("prog", a.k if lit else 1.0 - a.t / Sim.ALTAR_BACK)
