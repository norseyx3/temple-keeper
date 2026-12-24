class_name Fog
extends MeshInstance3D
## The part of the floor you cannot see, darkened. It asks the map the same question the rules do.
const RAYS := 180                # for each pair of eyes
const EYES := 3
func _init() -> void:
	var q := PlaneMesh.new(); q.size = Vector2(120, 120); mesh = q; position.y = 0.022; cast_shadow = SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.render_priority = -8; m.shader = Shader.new()
	m.shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform vec4 eye[3]; uniform vec4 far[135]; uniform float cone; uniform float near; varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){ vec2 p = (floor(w.xz * 8.0) + 0.5) / 8.0; float dark = 1.0;
	for (int i = 0; i < 3; i++) { if (eye[i].w < 0.5) continue; vec2 v = p - eye[i].xy; float d = length(v); float a = atan(v.y, v.x) - eye[i].z; a -= 6.2831853 * floor(a / 6.2831853); float t = a / 6.2831853 * 180.0;
		int k = int(t) % 180; float f = far[i * 45 + k / 4][k % 4]; float off = min(a, 6.2831853 - a); if (d < f + 0.05 && (off < cone * 0.5 || d < near)) dark = 0.0; }
	ALBEDO = vec3(0.012, 0.014, 0.03); ALPHA = dark * 0.66; }"
	m.set_shader_parameter("cone", Sim.CONE); m.set_shader_parameter("near", Sim.NEAR); material_override = m

func look(sim: Sim, who: Array, men: Array) -> void:
	var e := PackedVector4Array(); var far := PackedFloat32Array(); var m: ShaderMaterial = material_override
	for i in EYES:
		if i >= who.size() or not sim.state in [Sim.FIGHT, Sim.READY, Sim.OVER]: e.append(Vector4.ZERO); var no := PackedFloat32Array(); no.resize(RAYS); far.append_array(no); continue
		var f: Fighter = men[who[i].id]; var at := Vector2(f.position.x, f.position.z); var a: float = who[i].face.angle()
		var l: PackedFloat32Array = sim.map.fan(at, a, TAU * (RAYS - 1) / RAYS, RAYS)
		if who[i].has("blind"): for k in l.size(): l[k] = minf(l[k], Sim.BLIND)   # a cloth over the eyes
		e.append(Vector4(at.x, at.y, a, 1.0)); far.append_array(l)
	var pack := PackedVector4Array(); for k in range(0, far.size(), 4): pack.append(Vector4(far[k], far[k + 1], far[k + 2], far[k + 3]))
	m.set_shader_parameter("eye", e); m.set_shader_parameter("far", pack); visible = sim.state != Sim.BOON
