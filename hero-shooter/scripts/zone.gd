class_name Zone
extends Node3D
## A place that does something every tick: Thundercloud, Vapours, the golden apple. It has a real shape, and what you see is what hits:
##   dome    half a ball on the ground        ball    a whole one, hanging in the air
##   column  straight up, h metres tall       low     hugs the ground, h metres deep: jump or fly over it
##   flat    only a mark on the ground
var match_: Match
var owner_: Fighter
var life := 4.0
var every := 0.5
var left := 0.0
var r := 3.0
var shape := "dome"
var h := 3.5
var act: Callable
var cause := ""

static func make(f: Fighter, at: Vector3, radius: float, secs: float, tick: float, fn: Callable, looks: Array = []) -> Zone:
	var z := Zone.new()
	z.match_ = f.match_; z.owner_ = f; z.r = radius; z.life = secs; z.every = tick; z.act = fn; z.left = tick; z.cause = Match.cause
	f.match_.add_child(z)
	z.global_position = at
	for l in looks:   # each look is [what, how big, ...]: see Fx.build
		if l[0] in Fx.SHAPES:
			z.shape = l[0]; z.h = l[2] if l.size() > 2 else radius
			Fx.volume(z, f, l[0], l[1], z.h)
		else: z.add_child(Fx.build(l))
	Net.track(z, "zone", [f, at, radius, secs, looks])
	return z

func _physics_process(dt: float) -> void:
	life -= dt; left -= dt
	if life <= 0.0 or not is_instance_valid(owner_): queue_free(); return
	if left <= 0.0:
		left += every
		Match.cause = cause; act.call(self)

func inside(f: Fighter) -> bool: return f.alive and holds(f.global_position, f.d.h, f.d.r * 0.5)

func holds(feet: Vector3, tall: float, wide: float) -> bool:   # does any part of a body of this size touch the shape
	var v := feet - global_position
	var flat := Vector2(v.x, v.z).length() - wide
	if shape in ["dome", "ball"]:
		var mid := h if shape == "ball" else 0.0
		return v.y + tall > -1.0 and Vector2(maxf(flat, 0.0), clampf(mid, v.y, v.y + tall) - mid).length() < r
	return flat < r and v.y < h and v.y + tall > -1.0

func caught(team: int) -> Array:   # foes of that team inside, nests and sentries too
	var out := []
	for f in match_.foes(team): if inside(f): out.append(f)
	for t in match_.things:
		if is_instance_valid(t) and t.alive and t.team != team and holds(t.global_position, t.tall, t.wide): out.append(t)
	return out
