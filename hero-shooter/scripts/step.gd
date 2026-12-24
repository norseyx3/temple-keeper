class_name Step
extends Node3D
## Something in the air that holds one team up: Sun Wukong's cloud, Heimdall's rainbow, Quetzalcoatl's pillar of wind.
## It is not a body: Fighter._move asks it where the floor is, so foes fall through and you can jump up into it from below.
const RAINBOW := [Color(0.95, 0.35, 0.35), Color(1, 0.62, 0.3), Color(1, 0.88, 0.4), Color(0.45, 0.85, 0.5), Color(0.4, 0.65, 1), Color(0.7, 0.45, 0.95)]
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
var spin: Node3D

static func make(f: Fighter, what: String, at: Vector3, end := Vector3.ZERO) -> Step:
	for s: Step in f.match_.steps.duplicate(): if s.owner_ == f and s.kind == what: s.gone()
	var s := Step.new(); f.match_.add_child(s); s.setup(f, what, at, end); Net.track(s, "step", [f, what, at, end])
	return s

func setup(f: Fighter, what: String, at: Vector3, end: Vector3) -> void:
	match_ = f.match_; owner_ = f; team = f.team; kind = what; position = at; to = end
	match_.steps.append(self)
	if kind == "bridge": life = 8.0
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
	if spin: spin.rotation.y += dt * 4.0
	if life <= 0.0 or not is_instance_valid(owner_): gone()

func rise(k: float) -> float:   # the bridge climbs first and runs level over the ledge
	return lerpf(global_position.y, to.y, clampf(k / 0.72, 0.0, 1.0)) + 0.06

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
			for i in 13:   # a flat bright top, shaded blocks under it, curls at the rim
				var a := i * TAU / 6.0; var q := [0.0, r * 0.66, r * 0.5][mini((i + 5) / 6, 2)] as float; var low := i > 6
				var c := Color(0.8, 0.86, 0.97) if not low else Color(0.56, 0.65, 0.84)
				if i % 2 and not low: c = Color(0.71, 0.79, 0.93)
				if foe: c = c.lerp(Color(1.0, 0.45, 0.4), 0.45)
				var size := Vector3(1.7, 0.34, 1.7) if i == 0 else (Vector3(1.5, 0.4 + 0.12 * (i % 3), 1.35) if not low else Vector3(1.25, 0.5 + 0.16 * (i % 2), 1.1))
				var b := Fx.block(size, c, Vector3(cos(a + (0.4 if low else 0.0)) * q, -0.22 - (0.38 if low else 0.0), sin(a + (0.4 if low else 0.0)) * q)); b.rotation.y = -a; add_child(b)
		"bridge":
			var way := to - global_position; var flat := Vector3(way.x, 0, way.z); var n := maxi(4, int(flat.length() / 0.9)); var side := flat.normalized().cross(Vector3.UP)
			var turn := Basis.looking_at(flat.normalized())
			for i in n:
				var a := flat * (i / float(n)) + Vector3.UP * (rise(i / float(n)) - global_position.y); var b := flat * ((i + 1.0) / n) + Vector3.UP * (rise((i + 1.0) / n) - global_position.y)
				for j in 6:
					var w := WIDE * 2.0 / 6.0
					var m := MeshInstance3D.new(); var box := BoxMesh.new(); box.size = Vector3(w, 0.07, a.distance_to(b) + 0.03); m.mesh = box
					m.material_override = _glass(RAINBOW[j].lerp(Look.foe(), 0.55) if foe else RAINBOW[j], 0.5 if foe else 0.72); add_child(m)
					m.basis = Basis.looking_at((b - a).normalized()); m.position = (a + b) * 0.5 + side * (-WIDE + w * (j + 0.5)) + Vector3.DOWN * 0.05
			for s in [-1, 1]:
				var post := Fx.block(Vector3(0.12, 0.5, 0.12), Color(1, 0.95, 0.8), side * WIDE * s + Vector3.UP * 0.2, true); post.basis = turn; add_child(post)
		"wind":
			Fx.volume(self, owner_, "column", r, h)
			spin = Node3D.new(); add_child(spin)
			for i in 14:
				var a := i * 1.9; var b := Fx.block(Vector3(0.1, 0.08, 1.1), Color(0.75, 1, 0.92), Vector3(cos(a) * r * 0.8, 0.4 + i * h / 15.0, sin(a) * r * 0.8), true); b.rotation.y = -a; spin.add_child(b)

static func _glass(c: Color, a: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(c, a); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m
