class_name Streak extends MeshInstance3D
## What a blow draws in the air before your own eyes: it follows the edge of the weapon, or the claws, exactly the way they went.
const LONG := 0.17    # seconds a stretch of it lasts
const FINE := 4       # smooth steps between two frames
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){ float edge = smoothstep(0.80, 0.93, UV.y) * (1.0 - smoothstep(0.985, 1.0, UV.y)); float body = pow(UV.y, 1.7) * (0.80 + 0.20 * sin(UV.y * 41.0)); vec3 pale = mix(COLOR.rgb, vec3(1.0), 0.75);
 ALBEDO = mix(COLOR.rgb, pale, edge); ALPHA = clamp(max(body * 0.85, edge) * COLOR.a, 0.0, 1.0); }"
var h: Hands
var c := Color.WHITE
var lines: Array = []      # one a blade: [node, its near end, its tip, path of [when, near, tip]]
var t := 0.0
var im := ImmediateMesh.new()

static func along(hands: Hands, sides: Array) -> void:
	if Fx.off: return
	var s := Streak.new(); s.h = hands; s.c = Gather.colour(hands.f)
	for g: String in sides:
		if not hands.arm.has(g): continue
		var w: Node3D = hands.arm[g].find_child("weapon", true, false)
		if w and w != hands.held: var far = Hands.point(w); if far != null: s.lines.append([w, far * 0.2, far, []]); continue
		if w and w == hands.held: s.lines.append([w, hands.end * 0.2, hands.end, []]); continue
		var hand: MeshInstance3D = hands.arm[g].find_child("hand_%s_m" % ("right" if g == "r" else "left"), true, false)
		if hand == null: continue
		var b := hand.get_aabb(); var m := b.get_center(); var claws := hands.move == "claw"
		for k in ([-1.0, 0.0, 1.0] if claws else [0.0]):
			var side := Vector3(b.size.x * 0.42 * k, 0, 0); var tall := Vector3(0, 0, b.size.z * (0.16 if claws else 0.55)); s.lines.append([hand, m + side + tall, m + side - tall, []])
	if s.lines.is_empty(): s.free(); return
	hands.get_parent().add_child(s)

## A punch goes straight away from you, so it leaves no line: the air jumps back from the knuckles instead.
const JOLT := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled; uniform vec3 col : source_color; uniform float u = 0.0;
void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x); float r = mix(0.30, 0.86, 1.0 - pow(1.0 - u, 2.5)); float wide = mix(0.16, 0.03, u); float ring = 1.0 - smoothstep(0.0, wide, abs(d - r));
 float rays = smoothstep(0.55, 1.0, sin(a * 9.0 + 0.7)) * smoothstep(r - 0.34, r, d) * (1.0 - smoothstep(r, r + 0.16, d)); float k = max(ring * 0.85, rays); ALBEDO = mix(col, vec3(1.0), 0.55 + 0.3 * rays); ALPHA = k * (1.0 - u * u) * (1.0 - smoothstep(0.92, 1.0, d)); }"
static func jolt(hands: Hands, on: Node3D = null, at := Vector3.ZERO, size := 0.62) -> void:   # on the left fist, or at a point of a weapon
	var hand := on
	if hand == null and hands.arm.has("l"): hand = hands.arm["l"].find_child("hand_left_m", true, false)
	if Fx.off or hand == null: return
	var q := QuadMesh.new(); q.size = Vector2.ONE * size; var m := ShaderMaterial.new(); m.shader = Fx._shader("jolt", JOLT); m.set_shader_parameter("col", Gather.colour(hands.f)); q.material = m
	var s := MeshInstance3D.new(); s.mesh = q; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hands.get_parent().add_child(s); var mid: Vector3 = at if on else (hand as MeshInstance3D).get_aabb().get_center()
	var run := func(x: float) -> void:   # it stays on the knuckles, which are still on their way
		m.set_shader_parameter("u", x)
		if is_instance_valid(hand): s.global_position = hand.global_transform * mid; s.position += Vector3(0.0, 0.0 if on else 0.03, -0.06)
	run.call(0.0); var tw := s.create_tween(); tw.tween_method(run, 0.0, 1.0, 0.24); tw.tween_callback(s.queue_free)

func _ready() -> void:
	mesh = im; process_priority = 80; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; extra_cull_margin = 6.0
	var m := ShaderMaterial.new(); m.shader = Fx._shader("streak", CODE); material_override = m

func _process(dt: float) -> void:
	t += dt
	if not is_instance_valid(h) or t > 1.2: queue_free(); return
	var going: bool = h.move != "" and h.move_t > h.land_at * 0.5 and h.move_t < minf(h.land_at + 0.16, 0.85) and h.visible
	if h.move == "" and t > 0.3 and lines.all(func(l): return l[3].is_empty()): queue_free(); return
	im.clear_surfaces(); var back := global_transform.affine_inverse()
	for l: Array in lines:
		var path: Array = l[3]
		if going and is_instance_valid(l[0]): var x: Transform3D = back * (l[0] as Node3D).global_transform; path.append([t, x * (l[1] as Vector3), x * (l[2] as Vector3)])
		while not path.is_empty() and t - float(path[0][0]) > LONG: path.pop_front()
		if path.size() < 3: continue
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := (path.size() - 1) * FINE
		for i in n + 1:
			var k := mini(i / FINE, path.size() - 2); var u := (i - k * FINE) / float(FINE); var a: Array = path[maxi(k - 1, 0)]; var b: Array = path[k]; var d: Array = path[k + 1]; var e: Array = path[mini(k + 2, path.size() - 1)]
			var low := (b[1] as Vector3).cubic_interpolate(d[1], a[1], e[1], u); var high := (b[2] as Vector3).cubic_interpolate(d[2], a[2], e[2], u)
			var young := clampf(1.0 - (t - lerpf(b[0], d[0], u)) / LONG, 0.0, 1.0); var fresh := i / float(n)
			low = high.lerp(low, sqrt(young))   # it closes towards the edge as it fades
			im.surface_set_color(Color(c, young * smoothstep(0.0, 0.25, fresh)))
			im.surface_set_uv(Vector2(fresh, 0)); im.surface_add_vertex(low); im.surface_set_color(Color(c, young * smoothstep(0.0, 0.25, fresh))); im.surface_set_uv(Vector2(fresh, 1)); im.surface_add_vertex(high)
		im.surface_end()
