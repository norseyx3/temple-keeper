class_name Shine extends OmniLight3D
## Light that abilities throw on the ground and on whoever stands near: a flash where something lands, and a glow that goes along with an ultimate.
## There are only a few lamps (MOST), used again and again; the dimmest gives way to a brighter one.
const MOST := 6
var most := 0.0                  # how bright at its best
var age := 0.0
var life := 0.0                  # seconds in all
var rise := 0.05                 # of which this long to come up
var with: Node3D                 # goes along with this one
var up := 1.5

static func at(m: Node3D, p: Vector3, c: Color, reach: float, power := 1.0, secs := 0.35, along: Node3D = null, slow := 0.05) -> Shine:
	if Fx.off or not Settings.fine: return null
	var l: Shine = null; var all := []
	for x in m.get_children(): if x is Shine: all.append(x)
	for x: Shine in all: if x.life <= 0.0: l = x; break
	if l == null and all.size() < MOST: l = Shine.new(); l.shadow_enabled = false; l.omni_attenuation = 0.85; l.light_specular = 0.0; m.add_child(l)
	if l == null:
		all.sort_custom(func(a, b): return a.light_energy < b.light_energy)
		if all[0].light_energy > power: return null
		l = all[0]
	l.most = power; l.age = 0.0; l.life = secs; l.rise = slow; l.with = along; l.up = clampf(reach * 0.35, 1.2, 2.6); l.light_color = c.lerp(Color.WHITE, 0.12); l.omni_range = reach; l.position = p + Vector3.UP * l.up; l.light_energy = 0.01; l.visible = true
	return l
func _process(dt: float) -> void:
	if life <= 0.0: return
	age += dt
	if age >= life: life = 0.0; visible = false; with = null; return
	if with and is_instance_valid(with): position = with.position + Vector3.UP * up
	var k := age / rise if age < rise else 1.0 - (age - rise) / maxf(0.01, life - rise)
	light_energy = most * k * k * (3.0 - 2.0 * k)
