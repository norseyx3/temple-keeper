class_name Gather extends Node3D
## Light drawn back into an empty weapon: motes come in from round about, wind towards its tip, and it flashes when it is ready.
const MANY := 22
const GLOW := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled; uniform vec3 col : source_color;
void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float d = length(p); float a = atan(p.y, p.x); float ray = 0.5 + 0.5 * sin(a * 6.0 + TIME * 3.0); float halo = pow(max(1.0 - d, 0.0), 1.5) * (0.95 + 0.35 * ray); float core = smoothstep(0.34, 0.16, d); ALBEDO = mix(col, vec3(1.0), core * 0.8); ALPHA = clamp(halo + core, 0.0, 1.0); }"   # its own, because the shared pictures thin out this close to the eye
var h: Hands
var col := Color.WHITE
var motes := MultiMesh.new()
var u := 0.0
var done := false
var heart: Node3D   # the light that swells at the tip

static func colour(f: Fighter) -> Color:
	var look: String = MoreKits.SHOTS[f.hero][0] if MoreKits.SHOTS.has(f.hero) else {"zeus": "bolt", "hades": "soul", "pythia": "orb", "ah_puch": "rot", "persephone": "thorn"}.get(f.hero, "")
	return Fx.CAST.get(look, f.d.color.lerp(Color.WHITE, 0.3))

static func into(hands: Hands) -> Gather:
	var g := Gather.new(); g.h = hands; g.col = colour(hands.f); hands.add_child(g); return g

func _ready() -> void:
	motes.transform_format = MultiMesh.TRANSFORM_3D; var b := SphereMesh.new(); b.radius = 0.013; b.height = 0.026; b.radial_segments = 8; b.rings = 4; motes.mesh = b; motes.instance_count = MANY
	var m := MultiMeshInstance3D.new(); m.multimesh = motes; m.material_override = Fx.glow(col.lerp(Color.WHITE, 0.25)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 5.0; m.set_meta("fp", true); add_child(m)
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.30; var lit := ShaderMaterial.new(); lit.shader = Fx._shader("gathered", GLOW); lit.set_shader_parameter("col", col); q.material = lit
	var s := MeshInstance3D.new(); s.mesh = q; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; heart = s; add_child(s); run(0.0, h.tip())

func run(at: float, tip: Vector3) -> void:   # at: how far the reload has come. tip: where it all goes, in the world
	u = at; var c := h.to_local(tip)
	var swell := smoothstep(0.2, 0.8, at) * (1.0 - smoothstep(0.84, 0.92, at)); var eye := get_viewport().get_camera_3d(); heart.position = c.lerp(h.to_local(eye.global_position), 0.16) if eye else c; heart.visible = swell > 0.01; heart.scale = Vector3.ONE * maxf(swell * (1.0 + 0.08 * sin(at * 60.0)), 0.01)
	for i in MANY:
		var a := fposmod(i * 0.618, 1.0); var b := fposmod(i * 0.754 + 0.3, 1.0); var start := 0.10 + 0.42 * a; var k := clampf((u - start) / 0.30, 0.0, 1.0)
		var size := sin(PI * minf(k * 1.02, 1.0)) if k < 1.0 else 0.0; var far := (0.18 + 0.26 * b) * (1.0 - k * k); var ang := TAU * b * 3.0 + k * 5.0 + i
		motes.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(size * (0.7 + 0.7 * b), 0.001)), c + Vector3(cos(ang) * far, sin(ang) * far * 0.9 - (1.0 - k) * 0.05, 0.05 * sin(ang * 1.7))))
	if u > 0.84 and not done:
		done = true; Fx.blink(h.held if is_instance_valid(h.held) and h.held.visible else h, tip, col, 0.34); h.body.v[1] += 0.5
