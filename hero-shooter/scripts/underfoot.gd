class_name Underfoot extends MeshInstance3D
## The soft dark patch where a fighter meets the ground, in sun or shade. In the air it stays on the ground below, smaller and fainter, and shows where they will land.
const LOOK := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float deep = 0.6;
void fragment(){ float d = length(UV * 2.0 - 1.0); ALBEDO = vec3(0.03, 0.03, 0.07); ALPHA = deep * pow(max(0.0, 1.0 - d), 1.1); }"
const FAR := 9.0          # how far below it still shows
static var flat: PlaneMesh
var body: FighterModel
var wide := 1.0

static func under(b: FighterModel, tall: float) -> Underfoot:
	if flat == null:
		flat = PlaneMesh.new(); flat.size = Vector2(2, 2)
		var m := ShaderMaterial.new(); m.shader = Fx._shader("underfoot", LOOK); m.render_priority = -8; flat.material = m
	var u := Underfoot.new(); u.name = "Underfoot"; u.body = b; u.wide = 0.34 + tall * 0.24; u.mesh = flat; u.top_level = true
	u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; u.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; u.visible = false; return u

func _process(_dt: float) -> void:
	visible = body.root != null and body.root.is_visible_in_tree() and not body.dead   # never the shadow of someone who can't be seen
	if not visible: return
	var from := body.get_global_transform_interpolated().origin + Vector3.UP * 0.5
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (FAR + 0.5), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty(): visible = false; return
	var up: float = clampf((from.y - 0.5 - hit.position.y) / FAR, 0.0, 1.0); var n: Vector3 = hit.normal
	var side := n.cross(Vector3.FORWARD if absf(n.z) < 0.9 else Vector3.RIGHT).normalized()
	global_transform = Transform3D(Basis(side, n, side.cross(n)).scaled_local(Vector3.ONE * wide * (1.0 - 0.45 * up)), hit.position + n * 0.07)   # the drawn stones stand a little proud of the ground
	set_instance_shader_parameter("deep", 0.7 * (1.0 - 0.75 * up))
