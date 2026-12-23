class_name Zone
extends Node3D
## A patch of ground that does something every tick: Thundercloud, Vapours, the golden apple.
var match_: Match
var owner_: Fighter
var life := 4.0
var every := 0.5
var left := 0.0
var r := 3.0
var act: Callable

static func make(f: Fighter, at: Vector3, radius: float, secs: float, tick: float, fn: Callable, looks: Array = []) -> Zone:
	var z := Zone.new()
	z.match_ = f.match_; z.owner_ = f; z.r = radius; z.life = secs; z.every = tick; z.act = fn; z.left = tick
	f.match_.add_child(z)
	z.global_position = at
	for l in looks:
		if l[0] == "disc": Fx.sided(z, f, l[1])   # friend or foe matters more than whose it is
		else: z.add_child(Fx.build(l))   # each look is [what, how big, ...]: see Fx.build
	Net.track(z, "zone", [f, at, radius, secs, looks])
	return z

func _physics_process(dt: float) -> void:
	life -= dt; left -= dt
	if life <= 0.0 or not is_instance_valid(owner_): queue_free(); return
	if left <= 0.0:
		left += every
		act.call(self)

func inside(f: Fighter) -> bool:
	var v := f.global_position - global_position
	return f.alive and Vector2(v.x, v.z).length() < r + f.d.r * 0.5 and absf(v.y) < 3.5
