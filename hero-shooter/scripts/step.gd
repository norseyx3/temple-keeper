class_name Step
extends Node3D
## Something in the air that holds one team up: Sun Wukong's cloud, Heimdall's rainbow, Quetzalcoatl's pillar of wind.
## It is not a body: Fighter._move asks it where the floor is, so foes fall through and you can jump up into it from below.
const BIFROST := "shader_type spatial; render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 red : source_color; uniform float foe = 0.0; uniform float long = 10.0; uniform float out_to = 0.0; uniform float left = 1.0; varying float away;
vec3 band(float x){ x = clamp(x, 0.0, 0.999) * 6.0; vec3 c[6] = vec3[](vec3(0.88, 0.09, 0.10), vec3(1.0, 0.33, 0.06), vec3(1.0, 0.74, 0.12), vec3(0.14, 0.68, 0.24), vec3(0.10, 0.36, 1.0), vec3(0.42, 0.16, 0.90));
 int i = int(floor(x)); float f = smoothstep(0.72, 1.0, fract(x)); return mix(c[i], c[min(i + 1, 5)], f); }
void vertex(){ away = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment(){ float x = UV.x, y = UV.y; vec3 c = band(x); float rim = smoothstep(0.045, 0.0, min(x, 1.0 - x));
 float glint = pow(max(0.0, sin(y * 1.3 - TIME * 4.5 + sin(x * 9.0) * 0.7)), 14.0) * 0.45; float fine = 0.5 + 0.5 * sin(x * 113.0 + sin(y * 2.0 + TIME) * 0.8); vec2 cell = floor(vec2(x * 16.0, y * 5.0)); float star = fract(sin(dot(cell, vec2(12.99, 78.23))) * 43758.5);
 float d = length(fract(vec2(x * 16.0, y * 5.0)) - 0.5); star = step(0.93, star) * smoothstep(0.32, 0.05, d) * max(0.0, sin(TIME * 5.0 + star * 90.0));
 c = mix(c, red.rgb, foe); ALBEDO = mix(c * (0.86 + 0.16 * fine), vec3(1.0, 0.98, 0.9), clamp(glint + rim * 0.85 + star, 0.0, 1.0));
 float head = smoothstep(out_to, out_to - 1.0, y); ALPHA = head * left * mix(0.66, 0.95, clamp(rim + star, 0.0, 1.0)) * mix(0.35, 1.0, smoothstep(1.2, 5.0, away)) * smoothstep(0.0, 0.5, y) * smoothstep(0.0, 0.5, long - y); }"
const WIDE := 1.7                # half the width of the bridge
var match_: Match
var owner_: Fighter
var team := 0
var kind := "cloud"
var life := 7.0
var to := Vector3.ZERO           # bridge: the far end
var r := 2.4                     # cloud and wind: how wide
var h := 8.0                     # wind: how tall
var link := RID()                # bridge: the way over, for the bots
var arch := 0.0                  # bridge: how far its middle stands above a straight line
var spin: Node3D

static func make(f: Fighter, what: String, at: Vector3, end := Vector3.ZERO) -> Step:
	for s: Step in f.match_.steps.duplicate(): if s.owner_ == f and s.kind == what: s.gone()
	var s := Step.new(); f.match_.add_child(s); s.setup(f, what, at, end); Net.track(s, "step", [f, what, at, end])
	return s

func setup(f: Fighter, what: String, at: Vector3, end: Vector3) -> void:
	match_ = f.match_; owner_ = f; team = f.team; kind = what; position = at; to = end
	match_.steps.append(self)
	if kind == "bridge":
		life = 8.0; arch = 1.1 * clampf(1.0 - absf(to.y - at.y) / 2.5, 0.0, 1.0) * clampf(((to - at) * Vector3(1, 0, 1)).length() / 14.0, 0.3, 1.0)
		if absf(to.y - at.y) < 1.4: for i in range(2, 19):   # over whatever stands a step or two high in the way, never through it
			var k := i / 20.0; var under := match_.arena.floor_at(at.lerp(to, k) + Vector3.UP * (maxf(at.y, to.y) - lerpf(at.y, to.y, k) + 2.2)).y
			if under < maxf(at.y, to.y) + 1.9: arch = maxf(arch, (under + 0.3 - lerpf(at.y, to.y, clampf(k / 0.72, 0.0, 1.0))) / sin(PI * k))
		arch = minf(arch, ((to - at) * Vector3(1, 0, 1)).length() * 0.2)   # never too steep to walk
	if not Fx.off: _look()
	if kind == "bridge" and not match_.remote and match_.arena.nav_map.is_valid():
		link = NavigationServer3D.link_create(); NavigationServer3D.link_set_map(link, match_.arena.nav_map); NavigationServer3D.link_set_bidirectional(link, true)
		NavigationServer3D.link_set_start_position(link, at); NavigationServer3D.link_set_end_position(link, to); NavigationServer3D.link_set_navigation_layers(link, 2 << team)

func _exit_tree() -> void:
	if match_: match_.steps.erase(self)
	if link.is_valid(): NavigationServer3D.free_rid(link); link = RID()

func gone() -> void:
	if match_: match_.steps.erase(self)
	Fx.burst(match_, global_position, Color(1, 1, 1), 14, 3.0); queue_free()

func _physics_process(dt: float) -> void:
	life -= dt
	if spin: spin.rotation.y += dt * (4.0 if kind == "wind" else 0.12)
	if life <= 0.0 or not is_instance_valid(owner_): gone()

func rise(k: float) -> float:   # the bridge climbs first and runs level over the ledge
	return lerpf(global_position.y, to.y, clampf(k / 0.72, 0.0, 1.0)) + 0.06 + arch * sin(PI * clampf(k, 0.0, 1.0))

func top(p: Vector3) -> float:   # the floor under a point, or -INF
	if kind == "wind": return -INF
	var v := (p - global_position) * Vector3(1, 0, 1)
	if kind == "cloud": return global_position.y if v.length() < r else -INF
	var way := (to - global_position) * Vector3(1, 0, 1); var far := way.length(); var on := way / far
	var along := v.dot(on)
	if along < -0.3 or along > far + 0.3 or absf(v.cross(on).y) > WIDE: return -INF
	return rise(along / far)

func holds(p: Vector3) -> bool:   # is a point in the wind
	var v := p - global_position
	return kind == "wind" and Vector2(v.x, v.z).length() < r and v.y > -0.6 and v.y < h

# ---------------------------------------------------------------- looks
func _look() -> void:
	var foe := match_.me != null and team != match_.me.team
	match kind:
		"cloud":
			var puff := Art.prop("nimbus")
			if puff:
				var box := AABB(); for x: MeshInstance3D in puff.find_children("*", "MeshInstance3D", true, false): box = box.merge(x.transform * x.get_aabb())
				add_child(puff); puff.scale = Vector3.ONE * 0.02; create_tween().tween_property(puff, "scale", Vector3.ONE * r * 2.15 / maxf(box.size.x, 0.1), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); spin = puff
				for x: MeshInstance3D in puff.find_children("*", "MeshInstance3D", true, false): var soft_ := _soft(foe); var tall_ := x.get_aabb(); soft_.set_shader_parameter("low", tall_.position.y); soft_.set_shader_parameter("high", tall_.end.y); x.material_override = soft_
		"bridge":
			var way := to - global_position; var flat := Vector3(way.x, 0, way.z); var n := maxi(4, int(flat.length() / 0.9)); var side := flat.normalized().cross(Vector3.UP)
			var turn := Basis.looking_at(flat.normalized()); n = maxi(16, int(flat.length() * 2.0)); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in n + 1:
				var k := i / float(n); var on := flat * k + Vector3.UP * (rise(k) - global_position.y - 0.02)
				for s in [0.0, 1.0]: st.set_uv(Vector2(s, k * flat.length())); st.add_vertex(on + side * WIDE * (s * 2.0 - 1.0))
			for i in n: for q in [0, 1, 2, 1, 3, 2]: st.add_index(i * 2 + q)
			var ribbon := MeshInstance3D.new(); ribbon.mesh = st.commit(); ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ribbon)
			var light := ShaderMaterial.new(); light.shader = Fx._shader("bifrost", BIFROST); light.set_shader_parameter("foe", 0.6 if foe else 0.0); light.set_shader_parameter("red", Look.foe()); light.set_shader_parameter("long", flat.length()); ribbon.material_override = light
			create_tween().tween_method(func(v): light.set_shader_parameter("out_to", v), 0.0, flat.length() + 1.0, 0.35)
			var end := create_tween(); end.tween_interval(maxf(life - 1.2, 0.1)); end.tween_method(func(v): light.set_shader_parameter("left", v), 1.0, 0.0, 1.15)   # it pales before it goes, so nobody is dropped without a warning
			for s in [-1, 1]:
				var post := Fx.block(Vector3(0.12, 0.5, 0.12), Color(1, 0.95, 0.8), side * WIDE * s + Vector3.UP * 0.2, true); post.basis = turn; add_child(post)
		"wind":
			Fx.volume(self, owner_, "column", r, h)
			spin = Node3D.new(); add_child(spin)
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 0   # long strokes of wind, thin at both ends, climbing as they go round
			for i in 16:
				var a := i * 2.4; var y := 0.3 + i * (h - 0.8) / 16.0; var wide := r * (0.55 + 0.4 * fposmod(i * 0.618, 1.0)); var span := 1.3 + 0.9 * fposmod(i * 0.37, 1.0)
				for q in 17:
					var u := q / 16.0; var on := Vector3(cos(a + u * span), 0, -sin(a + u * span)) * wide + Vector3.UP * (y + u * 0.75); var fat := 0.075 * sin(PI * u)
					st.add_vertex(on + Vector3.UP * fat); st.add_vertex(on - Vector3.UP * fat)
				for q in 16: for v in [0, 1, 2, 1, 3, 2]: st.add_index(n + q * 2 + v)
				n += 34
			var strokes := MeshInstance3D.new(); strokes.mesh = st.commit(); strokes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := Fx.glow(Color(0.80, 1.0, 0.94), 0.8).duplicate() as StandardMaterial3D; m.cull_mode = BaseMaterial3D.CULL_DISABLED; strokes.material_override = m; spin.add_child(strokes)

const CLOUD := "shader_type spatial; render_mode unshaded, shadows_disabled, depth_prepass_alpha;
uniform vec4 rim : source_color; uniform float foe = 0.0; uniform float low = -0.3; uniform float high = 0.3; varying vec3 n; varying vec3 at; varying float up; varying vec3 heart;
void vertex(){ heart = MODEL_MATRIX[3].xyz; n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = clamp((VERTEX.y - low) / max(high - low, 0.001), 0.0, 1.0); }
void fragment(){ vec3 m = normalize(n); float light = m.y * 0.42 + dot(m, normalize(vec3(0.5, 0.2, 0.6))) * 0.42 + (up - 0.62) * 0.55; light += 0.04 * sin(at.x * 5.0 + TIME) * sin(at.z * 5.0);
 vec3 c = mix(vec3(0.40, 0.52, 0.82), vec3(0.68, 0.79, 0.97), smoothstep(-0.55, -0.05, light)); c = mix(c, vec3(0.90, 0.94, 1.0), smoothstep(-0.05, 0.22, light)); c = mix(c, vec3(1.0, 0.985, 0.95), smoothstep(0.26, 0.52, light)); float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
 vec3 eye = CAMERA_POSITION_WORLD - at; float over = smoothstep(0.45, 0.8, normalize(eye).y) * mix(smoothstep(0.7, 1.4, eye.y), smoothstep(2.2, 4.0, eye.y), foe);   // whoever looks through it, from above or from beneath, sees the fight beyond, the one who stands on it above all
 ALBEDO = mix(c - edge * 0.10 * (1.0 - foe), rim.rgb, edge * foe * 0.9); vec2 mid = at.xz - heart.xz; float curl = smoothstep(0.80, 0.97, sin(length(mid) * 5.0 - atan(mid.y, mid.x) * 2.0 + TIME * 0.8)); float under = smoothstep(0.30, 0.65, -normalize(eye).y); ALPHA = mix(mix(1.0, 0.34 + 0.12 * curl + 0.4 * edge, under), 0.20 + 0.14 * curl + 0.45 * edge, over); }"   # lit from above in soft steps, darker in its folds, as in a painted scroll. Whose it is shows at the rim
static func _soft(foe: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Fx._shader("nimbus", CLOUD); m.set_shader_parameter("foe", 1.0 if foe else 0.0); m.set_shader_parameter("rim", Look.foe()); return m
