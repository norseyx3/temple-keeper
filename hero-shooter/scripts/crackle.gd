class_name Crackle extends MeshInstance3D
## Keeps a thunderbolt alive while somebody holds it or it flies: heat runs along it, and small arcs jump from bend to bend.
const HOT := "shader_type spatial; render_mode unshaded, shadows_disabled; varying vec3 p;
uniform float tall = 1.0;
void vertex(){ p = VERTEX / tall; }
void fragment(){ float face = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0); float run = 0.5 + 0.5 * sin((p.x + p.y + p.z) * 16.0 - TIME * 15.0); float k = face * 0.72 + run * 0.34;
 vec3 c = mix(vec3(1.0, 0.56, 0.05), vec3(1.0, 0.83, 0.28), smoothstep(0.15, 0.55, k)); ALBEDO = mix(c, vec3(1.0, 0.99, 0.90), smoothstep(0.62, 0.95, k)); }"
var on: Node3D              # what it runs along
var from := Vector3.ZERO; var to := Vector3.ZERO     # its two ends, seen from `on`
var wide := 1.0
var wait_ := 0.0

static func fire(node: Node3D, meshes: Array, much := 1.0, heat := true) -> Crackle:
	if Fx.off or meshes.is_empty(): return null
	var box := AABB(); var first := true
	for x: MeshInstance3D in meshes:
		if heat and not "core" in String(x.name): var m := ShaderMaterial.new(); m.shader = Fx._shader("hot", HOT); m.set_shader_parameter("tall", maxf(x.get_aabb().get_longest_axis_size(), 0.001)); x.material_override = m
		var way := x.transform; var up := x.get_parent()
		while up != node and up is Node3D: way = (up as Node3D).transform * way; up = up.get_parent()
		var b := way * x.get_aabb(); box = b if first else box.merge(b); first = false
	var c := Crackle.new(); c.on = node; c.wide = much; var i := box.size.max_axis_index(); c.from = box.get_center(); c.to = c.from; c.from[i] = box.position[i]; c.to[i] = box.end[i]
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.mesh = ImmediateMesh.new(); var a := ShaderMaterial.new(); a.shader = Fx._shader("arc", Fx.ARC); a.set_shader_parameter("down", 1.1); c.material_override = a; node.add_child(c); return c

func _process(dt: float) -> void:
	wait_ -= dt
	if wait_ > 0.0 or not is_visible_in_tree(): return
	wait_ = randf_range(0.04, 0.09); var im := mesh as ImmediateMesh; im.clear_surfaces()
	if randf() < 0.25: return
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var eye := to_local(cam.global_position); var long := from.distance_to(to); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in 2:
		var u := randf_range(0.0, 0.6); var a := from.lerp(to, u); var b := from.lerp(to, u + randf_range(0.25, 0.4)); var out := (b - a).normalized().cross(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5)).normalized() * long * 0.09
		var half := Fx._crook(a + out * 0.3, (a + b) * 0.5 + out, long * 0.07, 0.26); half.append_array(Fx._crook((a + b) * 0.5 + out, b + out * 0.3, long * 0.07, 0.26).slice(1)); Fx.thread(im, half, long * 0.011 * wide, eye)
	im.surface_end()
