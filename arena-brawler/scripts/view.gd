class_name View
extends Node3D
## Shows a Sim: champions, shots, marks on the ground, the camera. It reads the match and never changes it.
const KIN := Color(0.3, 0.66, 1.0)      # the same colours as the hero shooter
const MINE := Color(0.42, 1.0, 0.55)   # you: the same green as your own health
const FOES := [["Red enemies", Color(1.0, 0.24, 0.18)], ["Yellow enemies", Color(1.0, 0.85, 0.15)], ["Magenta enemies", Color(1.0, 0.25, 0.85)]]
static var FOE: Color:
	get: return FOES[Settings.foes][1]
var sim: Sim
var me := -1                     # whose eyes; -1 watches
var arena: ArenaView
var cam: Camera3D
var men: Array[Fighter] = []
var shots := {}                  # id -> node
var zones := {}
var cups: Array[Node3D] = []
var orb: OrbView
var altars: Array[AltarView] = []
var orb_mark: MeshInstance3D
var flood: MeshInstance3D
var aim: MeshInstance3D; var spot := Node3D.new(); var spot_key := []; var far: MeshInstance3D
var focus := Vector3.ZERO
var kick := Vector3.ZERO; var kick_v := Vector3.ZERO   # the camera is knocked the way a heavy blow goes, and swings back
var sweep := 0.0
var last_at := Vector3.ZERO; var last_ms := -9999      # where the last fall of the round was, and when: the camera lingers there
var near_ := 1.0; var slowed := false
const LINGER := 900.0                                  # milliseconds
var shake := 0.0
var hud: Hud
var cursor := Vector2.ZERO       # on the ground
var showing := ""                # the ability being aimed
var streak := {"by": -1, "n": 0, "t": 0.0}
const NEAR := 14.0; const FAR := 32.0
var dist := 22.5
var fog: Fog
var arrivals := false
var seen := {}                   # id -> how long they stay drawn after slipping out of sight
var life := {}                   # id -> health as last seen
var still := false               # tests hold the camera

const GOBLET := [[0.24, 0.0], [0.24, 0.05], [0.1, 0.11], [0.065, 0.2], [0.065, 0.32], [0.2, 0.42], [0.31, 0.58], [0.34, 0.78], [0.29, 0.78], [0.28, 0.6]]   # a cup of ambrosia, seen from the side
var murmur: AudioStreamPlayer   # the stands, louder while they cheer
func _rehearse() -> void:   # shape everything these champions throw or call before the round, so that nothing stutters the first time
	var all := []; var seek := func(d: Dictionary, again: Callable) -> void:
		for k in d:
			if k in ["look", "throw"] and d[k] is String and not d[k] in all: all.append(d[k])
			elif d[k] is Dictionary: again.call(d[k], again)
	for b in sim.bodies: for n in Body.SLOTS: if b.d.get(n) is Dictionary: seek.call(b.d[n], seek)
	for l in all: Fx.shot(l).free()
	for k in HitMark.TINT: HitMark.shape(k)
func setup(s: Sim, who: int) -> void:
	sim = s; me = who
	arena = ArenaView.new(); add_child(arena); arena.build(sim.map)
	if me >= 0 or who >= 0: murmur = Sfx.crowd(self, "bed", -40.0)
	if me >= 0: _rehearse()
	cam = Camera3D.new(); cam.fov = 38.0; cam.far = 120.0; add_child(cam); cam.make_current()
	var ear := AudioListener3D.new(); add_child(ear); ear.make_current(); ear.name = "Ear"
	for b in sim.bodies:
		var f := Fighter.new(); add_child(f); f.setup(b, self, team_col(b.team) if b.id != me else MINE, b.id == me, kin(b.team)); men.append(f)
		if b.id == me: f.model.show_through()
	for c in sim.cups:
		var n := Art.prop("cup")
		if n == null:
			n = Node3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); ArenaView._sweep(st, ArenaView.ring(24), GOBLET, 0, GOBLET.size() - 1); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Fx.gleam(Color(0.9, 0.7, 0.3)); n.add_child(mi)
			var drink := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.29; cy.bottom_radius = 0.29; cy.height = 0.04; cy.radial_segments = 24; drink.mesh = cy; drink.position.y = 0.7; drink.material_override = Fx.glow(Color(0.5, 1.0, 0.6)); n.add_child(drink)
		n.position = Vector3(c.pos.x, 0, c.pos.y); add_child(n); cups.append(n)
	orb = OrbView.new()
	orb.position = v3(sim.orb.pos); add_child(orb)
	orb_mark = Fx.mark(1.15, Color(1, 0.84, 0.4)); add_child(orb_mark); orb_mark.position = v3(sim.orb.pos, 0.05)
	for a in sim.altars: var n := AltarView.new(); n.position = v3(a.pos); n.build(ArenaView.FIRE[MapData.ALL[sim.map.id].theme], arena.look); add_child(n); altars.append(n)
	flood = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(120, 120); flood.mesh = q; flood.position = v3(sim.map.orb, 0.16); var m := ShaderMaterial.new(); m.shader = Shader.new(); flood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform float r = 50.0; varying vec2 p; void vertex(){ p = VERTEX.xz; } void fragment(){ vec2 q = p; float a = atan(q.y, q.x); float d = length(q) + 0.18 * sin(a * 14.0 + TIME * 2.0); float w = step(0.8, sin(q.x * 2.0 + TIME * 1.6) + sin(q.y * 2.6 - TIME * 2.2)); ALBEDO = mix(vec3(0.38, 0.12, 0.42), vec3(0.75, 0.3, 0.6), w) + vec3(0.5, 0.35, 0.4) * step(d, r + 0.35); ALPHA = step(r, d) * (0.62 + 0.15 * w); }"
	flood.material_override = m; add_child(flood)
	aim = MeshInstance3D.new(); var ap := PlaneMesh.new(); ap.size = Vector2.ONE; aim.mesh = ap; aim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var am := ShaderMaterial.new(); am.shader = Shader.new()
	am.shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; uniform float power = 0.3; uniform vec4 col : source_color = vec4(1.0); void fragment(){ float side = step(0.38, abs(UV.x - 0.5)); ALBEDO = col.rgb; ALPHA = power * (0.28 + side * 0.6) * smoothstep(0.0, 0.12, UV.y) * mix(1.0, smoothstep(1.0, 0.88, UV.y), 0.0); }"
	aim.material_override = am; add_child(aim)
	if me >= 0: fog = Fog.new(); add_child(fog)
	add_child(spot); far = Fx.disc(1.0, Color(1, 1, 1, 0.35)); add_child(far); spot.visible = false; far.visible = false
	focus = v3(sim.bodies[me].pos if me >= 0 else sim.map.orb); _camera(0.0, true)

static func team_of(friend: bool) -> Color: return KIN if friend else FOE
static func v3(p: Vector2, y := 0.0) -> Vector3: return Vector3(p.x, y, p.y)
func recast(id: int) -> void:   # practice: another champion in the same place
	var b := sim.bodies[id]; var old := men[id]; old.queue_free(); var f := Fighter.new(); add_child(f); f.setup(b, self, team_col(b.team) if id != me else MINE, id == me, kin(b.team)); men[id] = f; for s in get_children(): if s is Spectacle and s.man == old: s.man = f
	showing = ""; spot_key = []
	if id == me: f.model.show_through()
	Fx.burst(self, v3(b.pos, 1.0), b.d.color, 24, 5.0, 0.15); Sfx.at(self, "blink", v3(b.pos, 1.0))
func zoom(by: float) -> void: Settings.zoom = clampf(Settings.zoom * by, NEAR, FAR)
func sees(b: Body) -> bool: return (me < 0 or kin(b.team) or seen.get(b.id, 0.0) > 0.0)
func lit(p: Vector2, r := 0.0) -> bool: return me < 0 or sim.lit(sim.bodies[me], p, r)
func _look(dt: float) -> void:   # who is in sight
	for f in men:
		var b := f.b; seen[b.id] = 0.12 if me < 0 or not b.hid and sim.shown(sim.bodies[me], b) else seen.get(b.id, 0.0) - dt
		var on := sees(b); f.visible = on and not (f.foe and b.has("hide"))   # not even the ring at their feet
		if on or sim.state != Sim.FIGHT: life[b.id] = b.hp / b.max_hp
	if fog: fog.look(sim, sim.eyes(sim.bodies[me]), men)
	arena.part(cam, men.filter(func(f): return f.visible and f.b.alive and (me < 0 or f.b.id == me or f.foe)), lit if me >= 0 else Callable(), dt)
func side() -> int: return sim.bodies[me].team if me >= 0 else 0
func kin(team: int) -> bool: return team == side()
func team_col(team: int) -> Color: return KIN if kin(team) else FOE

func ground_at(screen: Vector2) -> Vector2:
	var o := cam.project_ray_origin(screen); var d := cam.project_ray_normal(screen)
	var t := -o.y / d.y if absf(d.y) > 0.001 else 0.0
	return Vector2(o.x + d.x * t, o.z + d.z * t)

func _exit_tree() -> void: Engine.time_scale = 1.0
var quake := 0.0
func _camera(dt: float, snap := false) -> void:
	if still: return
	var to := v3(sim.map.orb)
	if me >= 0:
		dist = Settings.zoom if snap else lerpf(dist, Settings.zoom, 1.0 - exp(-dt * 10.0))
		to = men[me].position; to.y = 0.0
		if sim.bodies[me].alive: to += (v3(cursor) - to).limit_length(9.0) * Settings.ahead
		elif sim.watched(sim.bodies[me]): to = men[sim.watched(sim.bodies[me]).id].position * Vector3(1, 0, 1)
	else:
		var n := 0; var c := Vector3.ZERO
		for f in men: if f.b.alive: c += f.position; n += 1
		if n: to = c / n
	if me >= 0 and sweep > 0.0 and not snap:   # a round begins with a look at the whole arena, and then at you
		sweep = maxf(0.0, sweep - dt / 1.9); var k := smoothstep(0.0, 0.75, sweep); to = to.lerp(v3(sim.map.orb), 0.85 * k); dist = Settings.zoom * (1.0 + 0.3 * k)
	var close := clampf(1.0 - (Time.get_ticks_msec() - last_ms) / LINGER, 0.0, 1.0); close = smoothstep(0.0, 0.35, close)
	if close > 0.0: to = to.lerp(last_at, 0.75 * close)
	focus = to if snap else focus.lerp(to, 1.0 - exp(-dt * ((7.0 if me >= 0 else 2.0) if close <= 0.0 else 14.0)))
	kick_v += (-kick * 260.0 - kick_v * 20.0) * minf(dt, 0.033); kick += kick_v * minf(dt, 0.033)
	near_ = lerpf(near_, 1.0 - 0.2 * close, 1.0 - exp(-dt * 9.0)); if Net.role == Net.OFF and slowed: Engine.time_scale = lerpf(1.0, 0.3, close); slowed = close > 0.0
	shake = maxf(0.0, shake - dt * 2.6)
	quake += dt; var off := Vector3(sin(quake * 83.0) + sin(quake * 57.0 + 1.0), sin(quake * 71.0 + 2.0) + sin(quake * 47.0), 0) * shake * shake * 0.16 + kick if Settings.shake else Vector3.ZERO   # a tremble of its own rhythm, the same on every screen
	cam.position = focus + Vector3(0, sin(deg_to_rad(56)), cos(deg_to_rad(56))) * dist * near_ + off; cam.rotation = Vector3(-deg_to_rad(56), 0, 0)
	if me >= 0: cam.position -= cam.basis.y * dist * near_ * 0.035   # the ability bar takes the foot of the screen, so the fight sits a little higher
	else: cam.position -= cam.basis.x * dist * near_ * 0.16   # behind the menu: the fight goes on beside the buttons
	var ear := get_node_or_null("Ear"); if ear: ear.position = focus + Vector3(0, 6, 3)

func _process(dt: float) -> void:
	if murmur: murmur.volume_db = lerpf(murmur.volume_db, linear_to_db(maxf(Sfx.vol, 0.001)) - (21.0 - 7.0 * minf(1.0, arena.cheer)) - (60.0 if not Settings.crowd else 0.0), minf(1.0, dt * 2.5))
	if sim == null: return
	var k := Engine.get_physics_interpolation_fraction() if not get_tree().paused else 1.0
	for f in men: f.follow(k, dt)
	_camera(dt); _look(dt)
	_shots(k, dt); _marks(dt); _aim()
	for i in cups.size(): cups[i].visible = sim.cups[i].t <= 0.0; cups[i].rotation.y += dt
	for i in altars.size(): var a: Dictionary = sim.altars[i]; altars[i].follow(a, team_col(a.by) if a.by >= 0 else Color.WHITE, sim.state == Sim.FIGHT, men.any(func(f): return f.visible and absf(f.position.x - a.pos.x) < 1.8 and f.position.z - a.pos.y > -3.4 and f.position.z - a.pos.y < 1.8), dt)
	orb.follow(sim.orb.hp, lit(sim.orb.pos, 0.6), sim.time, dt)
	(orb_mark.material_override as ShaderMaterial).set_shader_parameter("prog", 1.0 if sim.orb.hp > 0.0 else clampf(1.0 - sim.orb.t / 20.0, 0.0, 1.0)); orb_mark.visible = sim.state == Sim.FIGHT
	flood.visible = sim.clock > sim.close_at - 0.1 and sim.state in [Sim.FIGHT, Sim.OVER]; (flood.material_override as ShaderMaterial).set_shader_parameter("r", sim.ring)

var lines := {}                  # shot id -> Leash
func _lines(dt: float) -> void:
	for id in lines.keys():
		var o: Leash = lines[id]; var who := men[o.by]; var hand := who.chest() + who.facing() * 0.55
		if shots.has(id) and sim.shots.any(func(s): return s.id == id): o.tip = (shots[id] as Node3D).position; o.lay(hand); o.visible = o.visible and (shots[id].visible or sees(who.b)); continue
		if o.held < 0 and o.loose == 0.0:   # it has just struck: whoever is being dragged from here is on it
			for b in sim.bodies: if b.id != o.by and b.has("shove") and v3(b.pos, 0.95).distance_to(o.tip) < 2.2: o.held = b.id
		if o.held >= 0 and sim.bodies[o.held].has("shove") and men[o.held].visible: o.tip = men[o.held].chest(); o.lay(hand); continue
		o.held = -2 if o.held >= 0 else o.held; o.loose += dt; o.tip = o.tip.lerp(hand, 1.0 - exp(-dt * 22.0)); o.lay(hand)
		if o.loose > 0.2 or not who.visible: o.queue_free(); lines.erase(id)

func _shots(k: float, dt: float) -> void:
	_lines(dt)
	for s in sim.shots:
		var n: Node3D = shots.get(s.id)
		if n == null:
			n = Node3D.new(); add_child(n); shots[s.id] = n; n.add_child(Summon.make(s.look)); n.set_meta("look", s.look); n.set_meta("born", Time.get_ticks_msec()); n.set_meta("way", s.dir); n.set_meta("from", s.was)
			if Leash.OF.has(s.look): lines[s.id] = Leash.make(s.look, s.by, v3(s.pos, 0.95)); add_child(lines[s.id])
			if sim.bodies.any(func(o): return o.alive and o.team == s.team and o.pos.distance_to(s.pos) < 1.8) and (me < 0 or kin(s.team) or lit(s.pos, 0.4)): Fx.pop(self, v3(s.pos, 0.95), Fx.tint(s.look), 0.9, Bursts.stuff(s.look))   # it leaves the hand with a flash
		var age := (Time.get_ticks_msec() - int(n.get_meta("born"))) / 1000.0; n.scale = Vector3.ONE * minf(1.0, 0.35 + age * 8.0); n.set_meta("way", s.dir)   # and grows out of it
		if n.get_meta("team", -1) != s.team:   # new, or thrown back at them
			for x in n.get_children(): if x != n.get_child(0): x.queue_free()
			var c := team_col(s.team); n.set_meta("team", s.team); Fx.outline(n.get_child(0), c); n.add_child(Fx.streak(c, maxf(s.rad, 0.24), 1.7 if kin(s.team) else 2.4))
			var g := Fx.disc(maxf(s.rad, 0.25) + 0.14, Color(c, 0.6 if kin(s.team) else 1.0)); g.position.y = -0.88; n.add_child(g)
			if not Leash.OF.has(s.look) and s.rad < 1.0: var tail := Node3D.new(); tail.name = "Tail"; n.add_child(tail); tail.add_child(Fx.comet(Fx.tint(s.look), clampf(s.rad * 0.85, 0.2, 0.62), clampf(1.9 + s.rad * 2.8, 2.3, 4.0), Bursts.stuff(s.look)))
		var p: Vector2 = s.was.lerp(s.pos, k); n.position = v3(p, 0.95)
		if n.has_node("Tail"): n.get_node("Tail").scale.z = clampf(p.distance_to(n.get_meta("from")) / 3.0, 0.05, 1.0)   # no longer than the way it has come
		n.visible = me < 0 or kin(s.team) or lit(p, 0.4)
		var yaw := Fighter.yaw_of(s.dir)
		if s.look in ["discus", "sun", "ring", "moon", "hammer", "coin"]: (n.get_child(0) as Node3D).rotation.y += dt * 20.0
		n.rotation.y = yaw
		if n.get_child(0) is Summon: n.get_child(0).step(dt, s.id)

func _spent(n: Node3D, go: Vector2) -> void:   # it falls and is gone, without a sound
	var x := n.get_child(0) as Node3D; if x == null: return
	x.reparent(self); if x is Summon: x.set_process(false)
	var t := x.create_tween().set_parallel(); t.tween_property(x, "position", Vector3(x.position.x + go.x, 0.1, x.position.z + go.y), 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_property(x, "scale", x.scale * 0.15, 0.22).set_ease(Tween.EASE_IN); t.chain().tween_callback(x.queue_free)

func _ink(z: Dictionary) -> Node3D:   # how a lasting patch of ground looks
	var a: Dictionary = z.a; var o := Node3D.new(); var c := KIN if kin(z.team) else FOE
	if a.get("look", "") in Spectacle.GROUND: o.add_child(Spectacle.ground(a.look, z.rad)); o.add_child(Fx.edge_of(z.rad, team_col(z.team), not kin(z.team), a)); return o
	match a.get("look", ""):
		"flowers": o.add_child(Fx.flowers(z.rad, int(z.rad * z.rad * 4.0), [Color(0.7, 0.6, 1.0), Color(1, 0.6, 0.75), Color(1, 0.7, 0.4)][sim.bodies[z.by].id % 3]))
		"ink", "vapour", "xibalba", "moon", "pool", "cloud", "mist", "fire", "sand":
			var tint: Color = {"ink": Color(0.1, 0.12, 0.3), "vapour": Color(0.3, 0.36, 0.2), "xibalba": Color(0.2, 0.1, 0.24), "moon": Color(0.95, 0.9, 0.7), "pool": Color(0.15, 0.45, 0.6), "cloud": Color(0.22, 0.25, 0.36), "mist": Color(0.45, 0.75, 0.65), "fire": Color(0.75, 0.28, 0.08), "sand": Color(0.7, 0.5, 0.28)}[a.look].lerp(c, 0.55)
			var m := ShaderMaterial.new(); m.shader = Fx._shader("pool", "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform vec4 col : source_color; " + Fx.SHAPE + "void fragment(){ vec2 q = UV * 2.0 - 1.0; float a = atan(q.y, q.x); float d = 1.0 + edge(q) + 0.05 * sin(a * 9.0 + TIME * 1.5); float w = step(0.75, sin(q.x * 11.0 + TIME) * sin(q.y * 11.0 - TIME * 1.3)); ALBEDO = col.rgb * (1.0 + w * 0.9); ALPHA = step(d, 0.97) * (0.2 + 0.22 * w); }"); m.set_shader_parameter("col", tint); Fx.shaped(m, a, z.rad); o.add_child(Fx._flat(z.rad, m))
			if not a.look in ["ink", "pool"]: o.add_child(Fx.vapour(z.rad, tint.lightened(0.35), a.get("thin", 0.0)))
		"rainbow":   # seven stripes along the bridge, glinting
			var m := ShaderMaterial.new(); m.shader = Fx._shader("rainbow", "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform float across = 0.2; void fragment(){ vec2 q = UV * 2.0 - 1.0; float k = (q.y / across + 1.0) * 0.5; if (k < 0.0 || k > 1.0) discard; float b = k * 6.0; float s = floor(b); float f = fract(b); vec3 all[6] = vec3[6](vec3(0.92, 0.22, 0.2), vec3(0.97, 0.52, 0.18), vec3(0.98, 0.82, 0.28), vec3(0.36, 0.76, 0.36), vec3(0.24, 0.55, 0.92), vec3(0.52, 0.34, 0.82)); int n = int(s); float e = fwidth(b); vec3 c = mix(all[n], all[min(n + 1, 5)], smoothstep(1.0 - e, 1.0, f));
 float run = fract(q.x * 1.6 - TIME * (0.5 + 0.09 * sin(s * 2.4)) + s * 0.37); float tail = smoothstep(0.35, 0.93, run) * (1.0 - smoothstep(0.93, 1.0, run)); float w = tail * smoothstep(0.42 * tail + 0.04, 0.42 * tail - 0.12, abs(f - 0.5));   // a drop of light runs along every stripe
 float rim = smoothstep(0.90, 0.98, abs(k * 2.0 - 1.0)); ALBEDO = mix(c, vec3(1.0), 0.06 + 0.62 * w + 0.3 * rim); ALPHA = 0.44 + 0.34 * w + 0.3 * rim; }"); m.set_shader_parameter("across", a.get("thin", 1.0) / z.rad); o.add_child(Fx._flat(z.rad, m))
		"slag": var q := Art.prop("slag"); o.add_child(q if q else Fx.slag())
		"drift": o.add_child(Fx.drift(z.rad)); o.rotation.y = -z.side.angle()
		"forest": o.add_child(Fx.forest(z.rad)); o.rotation.y = -z.side.angle()
		"hill": o.add_child(Fx.hill(z.rad)); o.rotation.y = -z.side.angle()
		"stones": o.add_child(Fx.stones(z.rad)); o.rotation.y = -z.side.angle()
		"packs": o.add_child(Fx.packs(z.rad)); o.rotation.y = -z.side.angle()
		"henge": o.add_child(Fx.henge(z.rad)); o.rotation.y = -z.side.angle()
		"snare":   # two rows of iron teeth, half under leaves
			for i in 12: var w := TAU * i / 12.0; var q := Fx.cone(Vector3(0.14, 0.4, 0.14), Color(0.72, 0.74, 0.8), Vector3(cos(w), 0, sin(w)) * z.rad * 0.62 + Vector3.UP * 0.16); q.rotation = Vector3(0.5 * sin(w), 0, -0.5 * cos(w)); o.add_child(q)
			for i in 9: var w := i * 2.4; var q := Fx.cut("leaf", Vector3(0.26, 0.06, 0.42), Color(0.45, 0.5, 0.2).lightened(0.08 * (i % 3)), Vector3(cos(w), 0.06, sin(w)) * z.rad * 0.4, false); q.rotation.y = i * 1.7; o.add_child(q)
			o.add_child(Fx.disc_of(0.18, 0.09, Color(c, 1), Vector3(0, 0.08, 0))); o.add_child(Fx.disc(z.rad * 0.8, Color(c, 0.5)))
		"scorpion": var q := Beasts.make("scorp"); q.position.y = 0.95; q.scale = Vector3.ONE * 1.15; o.add_child(q); o.add_child(Fx.disc(0.8, Color(c, 0.6))); o.name = "Guard"
		"doll":   # straw, ribbons, no face
			var st := Color(0.92, 0.76, 0.4); o.add_child(Fx.cone(Vector3(0.7, 0.95, 0.6), st, Vector3(0, 0.45, 0))); o.add_child(Fx.ball(Vector3(0.44, 0.46, 0.42), st.lightened(0.1), Vector3(0, 1.16, 0), false)); var arms := Fx.rod(Vector3(0.18, 1.2, 0.18), st, Vector3(0, 0.82, 0)); arms.rotation.z = PI * 0.5; o.add_child(arms)
			for x in [[0.42, 0.29], [0.68, 0.22], [0.96, 0.14]]: o.add_child(Fx.hoop(x[1], 0.09, Color(0.95, 0.25, 0.3), Vector3(0, x[0], 0)))
			o.add_child(Fx.disc(0.5, Color(c, 0.6)))
		"ice": o.add_child(Fx.ice(z.rad))
		"wall": o.add_child(Fx.wall(z.rad)); o.rotation.y = -z.side.angle()
		"bats": o.add_child(Fx.bats(z.rad)); o.name = "Bats"
		"turret": var q := Art.prop("turret"); o.add_child(q if q else Fx.turret()); o.name = "Turret"
		"web": var q := Art.prop("web"); o.add_child(q if q else Fx.web(z.rad))
		"webbing": o.add_child(Fx.web(z.rad))
		"blade":
			var q := Art.prop("blade")
			if q == null: q = Fx.shot("moon")
			q.position.y = 0.25; q.rotation.y = z.id * 1.7
			o.add_child(q); o.add_child(Fx.disc(0.4, Color(c, 0.7)))
		"jorm": var j := Fx.jorm(); j.name = "Turret"; o.add_child(j)
		"nest": var q := Art.prop("nest"); o.add_child(q if q else Fx.nest())
		"bulb":
			var p := Art.prop("bulb")
			if p == null: p = Node3D.new(); p.add_child(Fx.ball(Vector3(0.46, 0.4, 0.46), Color(0.56, 0.38, 0.6), Vector3(0, 0.17, 0), false)); p.add_child(Fx.cone(Vector3(0.16, 0.42, 0.16), Color(0.4, 0.65, 0.35), Vector3(0, 0.5, 0)))
			o.add_child(p)
		"decoy":
			var p := Art.prop("decoy")
			if p == null:
				var fm := FighterModel.new(); o.add_child(fm); var d: Dictionary = sim.bodies[z.by].d; fm.setup(d.model, d.h, d.top / 16.0); fm.set_rim(c); fm.rotation.y = Fighter.yaw_of(sim.bodies[z.by].face); fm.status("ink", true)
			else: o.add_child(p)
	if a.get("seed", false) and sim.bodies[z.by].hero == "mephisto":   # the door he came in by: a lit arch, half in the floor
		var dark := Color(0.2, 0.09, 0.13); var way := Node3D.new(); way.rotation.x = -0.35; o.add_child(way)
		var arch := []; for i in 9: var w := PI * i / 8.0; arch.append([-cos(w) * 0.46, 0.5 + sin(w) * 0.5, 0, 0.12, 0.12])
		way.add_child(Fx.limb([[-0.46, 0, 0, 0.15, 0.15]] + arch + [[0.46, 0, 0, 0.15, 0.15]], dark)); var lit := Fx.ball(Vector3(0.84, 1.75, 0.1), Color(1, 0.36, 0.16), Vector3(0, 0.1, 0.05)); way.add_child(lit)
		for x in [-1, 1]: var horn := Fx.cone(Vector3(0.13, 0.34, 0.13), Color(0.92, 0.84, 0.7), Vector3(0.27 * x, 1.1, 0)); horn.rotation.z = -0.45 * x; way.add_child(horn)
	elif a.get("seed", false):
		var p := Art.prop("seed"); o.add_child(p if p else Fx.drip(Vector3(0.3, 0.3, 0.44), Color(0.85, 0.15, 0.25), Vector3(0, 0.3, 0)))
	return o

func _stand(n: Node3D, z: Dictionary) -> void:   # the see-through part of a lasting mark
	if z.a.get("look", "") in Spectacle.GROUND: return   # a scene of its own
	var foe := not kin(z.team); var w := Volume.lasting(z.a, z.rad, team_col(z.team), foe); n.add_child(w); Volume.strong(w, 0.85 if foe else 0.55)

const HEAVY := ["wall", "drift", "forest", "hill", "stones", "packs", "henge", "nest", "jorm", "turret", "scorpion"]
func _close(n: Node3D) -> void:   # what lay on the ground draws together, what stood on it sinks, and a mark whose blow has landed fades under it
	if not n.visible: n.queue_free(); return
	var t := n.create_tween().set_parallel(); var mk := n.get_node_or_null("Mark") as MeshInstance3D
	if n.get_meta("look", "") in HEAVY: t.tween_property(n, "position:y", n.position.y - 2.2, 0.34).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); if mk: mk.hide()
	elif n.has_meta("up"): t.tween_property(n, "scale", Vector3(0.05, 0.4, 0.05), 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	else:
		var mm: ShaderMaterial = mk.material_override if mk else null; var was: float = mm.get_shader_parameter("strong") if mm and mm.get_shader_parameter("strong") is float else 0.5
		for x in ["Coming", "Wall"]: if n.has_node(x): n.get_node(x).hide()
		t.tween_method(func(k: float): if mm: mm.set_shader_parameter("strong", was * k), 1.0, 0.0, 0.16)
	t.chain().tween_callback(n.queue_free)
func _open_up(o: Node3D) -> void:   # a patch spreads out over its first moments
	o.scale = Vector3(0.55, 1.0, 0.55); o.create_tween().tween_property(o, "scale", Vector3.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func _marks(_dt: float) -> void:
	for z in sim.zones:
		var n: Node3D = zones.get(z.id)
		if n == null:
			n = Node3D.new(); add_child(n); zones[z.id] = n; n.set_meta("look", z.a.get("look", ""))
			if not (z.a.get("trap", false) and not kin(z.team)) and not z.a.get("look", "") in ["wall", "drift", "forest", "hill", "stones", "packs", "henge", "scorpion", "nest", "jorm", "turret", "blade", "slag"]:   # their traps are for you to find... almost: see below
				var c := team_col(z.team); var foe := not kin(z.team); var g := Fx.mark(z.rad, c, foe, z.a); g.name = "Mark"; n.add_child(g)
				if z.a.get("shape", "") != "": n.rotation.y = -Vector2(z.side).angle()
				if z.delay > 0.0 and z.a.get("look", "") != "decoy":
					var w := Volume.wall(z.a, z.rad, 0.2, c, foe); w.name = "Wall"; n.add_child(w); Volume.strong(w, 1.0 if foe else 0.5)
					var o := Volume.coming(z.a, z.rad, (v3(men[z.by].b.pos - z.pos) if sees(men[z.by].b) else Vector3(0, 0, -0.1)).rotated(Vector3.UP, -n.rotation.y), c, sim.bodies[z.by].hero); o.name = "Coming"; n.add_child(o)
				elif not z.a.get("trap", false) and not z.a.get("seed", false) and z.a.get("look", "") != "decoy": _stand(n, z)
			if z.delay <= 0.0 or z.a.get("look", "") == "decoy": n.add_child(_ink(z)); n.set_meta("up", true)
		n.position = v3(z.pos, 0.03 + 0.004 * (z.id % 9)); n.visible = me < 0 or not sim.secret(sim.bodies[me], z) or lit(z.pos, 0.5)
		if z.a.get("look", "") in ["turret", "jorm"] and n.find_child("Turret", true, false):   # the head follows whoever is nearest
			var best: Body = null
			for b in sim.bodies: if b.alive and b.team != z.team and (best == null or b.pos.distance_to(z.pos) < best.pos.distance_to(z.pos)): best = b
			var hd := n.find_child("Turret", true, false).find_child("Head", true, false) as Node3D
			if best and hd: hd.rotation.y = lerp_angle(hd.rotation.y, Fighter.yaw_of((best.pos - z.pos).normalized()), minf(1.0, _dt * 8.0))
		var mk := n.get_node_or_null("Mark")
		if mk:
			var mm := (mk as MeshInstance3D).material_override as ShaderMaterial
			mm.set_shader_parameter("prog", clampf(1.0 - z.delay / z.wait, 0.0, 1.0) if z.delay > 0.0 else 1.0); mm.set_shader_parameter("strong", (1.0 if z.delay > 0.0 else 0.6) if not kin(z.team) else (0.55 if z.delay > 0.0 else 0.4))
		if z.delay > 0.0 and n.has_node("Coming"):
			var k := clampf(1.0 - z.delay / z.wait, 0.0, 1.0); Volume.fall(n.get_node("Coming"), k); Volume.rise(n.get_node("Wall"), (0.3 + 0.9 * k) * (2.0 if z.a.get("tall", false) else 1.0))
		if z.delay <= 0.0 and not n.has_meta("up"):
			var o := _ink(z); n.add_child(o); n.set_meta("up", true); _open_up(o)
			for x in ["Coming", "Wall"]: if n.has_node(x): n.get_node(x).queue_free()
			if not z.a.get("trap", false) and z.a.get("look", "") != "decoy": _stand(n, z)

func _aim() -> void:   # your reach, and where an ability will land
	aim.visible = false; spot.visible = false; far.visible = false
	if me < 0 or not sim.bodies[me].alive or not sim.state in [Sim.FIGHT, Sim.READY]: return
	var b := sim.bodies[me]; var s := showing if showing else str(b.cast.get("slot", ""))
	var strong := s != ""
	if s == "": s = "m1"
	if not strong and not Settings.aim_line: return
	var a := b.now(s); var at := men[me].position; at.y = 0.09
	if a.kind in ["shot", "dash", "swing"]:
		var long: float = a.get("range", a.get("reach", 5.0)); var w: float = a.get("rad", 0.3) * 2.0
		if a.kind == "swing" and a.cone > 20.0:
			far.visible = true; far.position = at; far.scale = Vector3.ONE * a.reach; return
		aim.visible = true; aim.scale = Vector3(maxf(w, 0.45), 1, long); aim.rotation.y = Fighter.yaw_of(b.face); aim.position = at + v3(b.face) * long * 0.5
		(aim.material_override as ShaderMaterial).set_shader_parameter("power", 0.55 if strong else 0.16)
	elif a.has("range") and strong:
		far.visible = a.range > 0.5; far.position = at; far.scale = Vector3.ONE * a.range
		var r: float = a.get("rad", a.get("land", {}).get("rad", 0.6))
		if a.range > 0.5: _spot(a if a.has("rad") else a.get("land", {}), r, b.pos + (Vector2(b.cmd.aim) - b.pos).limit_length(a.range), b.face)
	elif a.has("rad") and strong: _spot(a, a.rad, men_at(me), b.face)

func men_at(i: int) -> Vector2: return Vector2(men[i].position.x, men[i].position.z)
func _spot(a: Dictionary, r: float, at: Vector2, face: Vector2) -> void:   # the shape it will have, standing where it will land
	var key := [a.get("shape", ""), r, a.get("tall", false)]
	if key != spot_key:
		spot_key = key; var c := Color(1, 0.95, 0.8)
		for x in spot.get_children(): x.queue_free()
		spot.add_child(Fx.mark(r, c, false, a)); var w := Volume.wall(a, r, 2.4 if a.get("tall", false) else 0.7, c, false); Volume.strong(w, 0.6); spot.add_child(w)
	spot.visible = true; spot.position = v3(at, 0.1); spot.rotation.y = -Form.turned(a, face).angle()

# ------------------------------------------------------------------ what just happened
const OVER := Color(0.8, 0.62, 1.0)   # the second bar, and what it is spent on
func told(e: Array, i: int) -> Dictionary:   # the ability an event speaks of: the usual one, what follows a counter that worked, or an ultimate with both bars behind it
	var a: Dictionary = sim.bodies[e[1]].abil[e[2]]; var how: int = e[i] if e.size() > i else 0
	return a.riposte.then if how == 1 and a.has("riposte") and a.riposte.has("then") else (Heroes.mighty(a) if how == 2 else a)
func hear(events: Array) -> void:
	for e in events:
		if me >= 0 and Net.role != Net.GUEST: e = sim.noticed(sim.bodies[me], e); if e == null: continue
		match e[0]:
			"snd": Sfx.at(self, e[1], v3(e[2], 1.0))
			"fx": _fx(e[1], v3(e[2], 0.1), e[3])
			"num": if hud: hud.number(e[1], e[2], e[3], e[4] if e.size() > 4 else -1); _hurt(e); if Net.role == Net.GUEST and e.size() > 4 and e[4] >= 0 and e[3] != "heal": sim.bodies[e[1]].last_hit = e[4]   # so that a guest sees which way they fall
			"cast":
				var a := told(e, 5)
				if e[2] == "m1" and men[e[1]].model.chain: men[e[1]].model.blow(e[4], e[3])
				elif e[3] > 0.0: men[e[1]].model.act(e[2], a, e[3], e[5] if e.size() > 5 else 0)
			"cancel":
				var f := men[e[1]]; f.model.quit(); Guise.drop(f); if breaths.has(e[1]) and is_instance_valid(breaths[e[1]]): breaths[e[1]].left = 0.0
				if e[2] == "f": for n in get_children(): if n is Spectacle and n.man == f: n.wind_down()
				if e[3] in ["dash", "leap"] and f.visible: Fx.burst(self, v3(f.b.pos, 0.1), Color(0.8, 0.76, 0.68), 12, 4.0, 0.16)
				if hud and e[1] == me: Sfx.ui("tick", -4, 0.7); hud.number(e[1], 0.0, "cancel", e[1])
			"riposte":   # the counter worked: whose it was can be seen
				var f := men[e[1]]; f.model.quit(); if f.b.alive: f.model.blow(0, 0.1)   # the wait is over: they strike out
				if sees(f.b): Bursts.go(self, v3(f.b.pos), sim.bodies[e[3]].hero, 11, 3.0, true); Shine.at(self, v3(f.b.pos), Color(1, 0.75, 0.35), 5.0, 3.0, 0.35, f)
			"loose":
				var b := sim.bodies[e[1]]; var how: int = e[3] if e.size() > 3 else 0; var a := told(e, 3)
				if a.get("cast", 0.0) <= 0.0 and e[2] != "m1": men[e[1]].model.act(e[2], a, 0.0, how)
				if how == 1 and sees(b): Bursts.go(self, v3(b.pos), b.hero, 5, 1.8, true)
				if e[2] == "f":
					Spectacle.use(self, men[e[1]], men, how == 2); if sees(b): Shine.at(self, v3(b.pos), Bursts.tint(b.hero), 9.0, 4.0, 1.3, men[e[1]], 0.12); arena.dusk()
					Sfx.at(self, "ult_" + b.hero, v3(b.pos if sees(b) else (b.pos / 3.0).round() * 3.0, 1.0), 4.0)
					shake = maxf(shake, 0.6); arena.cheer = 1.2; if sees(b): Fx.ring(self, v3(b.pos, 0.1), 3.0, team_col(b.team))
					if how == 2 and sees(b):   # both bars went into it
						for k in 3: Fx.ring(self, v3(b.pos, 0.1 + k * 0.05), 2.4 + k * 1.6, OVER)
						Fx.beam(self, v3(b.pos, 9.0), v3(b.pos, 0.1), OVER, 1.1, 0.7); Fx.burst(self, v3(b.pos, 1.2), OVER, 40, 9.0, 0.2); Shine.at(self, v3(b.pos), OVER, 12.0, 7.0, 0.9, men[e[1]]); shake = 1.0
					if hud: hud.call_out(b, a.name, how == 2)
				elif a.has("cost") and sees(b): Shine.at(self, v3(b.pos), Bursts.tint(b.hero), 5.0, 2.2, 0.5, men[e[1]])
				if a.has("riposte") and a.kind == "self" and how == 0 and sees(b): Bursts.go(self, v3(b.pos), b.hero, 7, 2.2, true); Fx.ring(self, v3(b.pos, 0.1), 1.9, Color(1.0, 0.55, 0.15)); Fx.pop(self, v3(b.pos, 1.1), Color(1.0, 0.7, 0.3), 1.6)   # up goes the guard
				Guise.wear(self, men[e[1]], "%s.%s" % [b.hero, e[2]] if e[2] != "m2" or how == 1 or a.kind != "self" else "")
				if a.kind in ["dash", "leap"]: Fx.trail(men[e[1]], 0.4, team_col(b.team)); Bursts.run(self, men[e[1]], b.hero, 0.4)
				if a.kind == "dash" and men[e[1]].visible: Bursts.prow(self, men[e[1]], b.hero, v3(b.face).normalized(), clampf(a.get("range", 4.0) / a.get("speed", 16.0), 0.16, 0.4))
				if a.has("stream") and a.kind == "nova": men[e[1]].model.dance = a.stream[0] * a.stream[1] if a.get("icon", "") == "spin" else 0.0
			"swing":
				var f := men[e[1]]; var y := Fighter.yaw_of(f.b.face); var at := v3(f.b.pos, 0.85)
				var own: String = "%s.%s" % [f.b.hero, e[6]] if e[5] < 0 and e.size() > 6 else ""
				if Bursts.SWEEPS.has(own): Bursts.sweep(self, at, own, y, e[2], e[3])
				elif e[3] < 20.0: Fx.thrust(f.hilt, Vector3.ZERO, 0.0, e[2], team_col(f.b.team))
				else:
					var blow := Chains.blow(f.b.hero, e[5]) if e[5] >= 0 else "cut"; var c := Fx.vivid(Bursts.tint(f.b.hero)).lerp(Color.WHITE, 0.15)
					Fx.arc(f.hilt, Vector3.ZERO, 0.0, e[2] + 0.2, e[3], c, 0.34 if e[4] else 0.27, Chains.WAY.get(blow, 1), team_col(f.b.team), Chains.EDGE.get(f.b.hero, 0))
					if blow in ["slam", "chop", "beat_both"]: Fx.ring(self, v3(f.b.pos + f.b.face * e[2] * 0.75, 0.1), 0.8, c)   # it comes down on the floor
					if e[4] and e[1] == me: shake = maxf(shake, 0.22)
			"hop": if shots.has(e[1]) and shots[e[1]].visible: Summon.bite(self, "troupe", shots[e[1]].position)
			"spar": men[e[1]].model.attack(0.5, "melee")
			"pop":
				if shots.has(e[1]) and shots[e[1]].visible:
					var n: Node3D = shots[e[1]]; var x: Node = n.get_child(0); var way: Vector2 = n.get_meta("way"); var look: String = n.get_meta("look")
					if not x is Summon or not Summon.bite(self, x.kind, n.position):
						if sim.bodies.any(func(o): return o.alive and o.pos.distance_to(e[2]) < 1.3): var c := Fx.vivid(Fx.tint(look)); Bursts.chips(self, n.position, v3(way, 0.0), look, c); Fx.burst(self, n.position, c, 5, 4.5, 0.1); Fx.pop(self, n.position, c, 1.2, Bursts.stuff(look))
						elif sim.map.solid(e[2] + way * 0.5, 0.1): Fx.pop(self, n.position + v3(way, 0.0) * 0.2, Fx.tint(look), 1.3, Bursts.stuff(look)); Fx.spark(self, n.position, Fx.tint(look)); _spent(n, -way * 0.9)   # it glances off the stone
						else: _spent(n, way * 0.8)   # its strength is gone
				if shots.has(e[1]): shots[e[1]].queue_free(); shots.erase(e[1])
			"quit":
				if shots.has(e[1]): shots[e[1]].queue_free(); shots.erase(e[1])
			"gone":
				if zones.has(e[1]): _close(zones[e[1]]); zones.erase(e[1])
			"fall":
				var b := sim.bodies[e[1]]; arena.cheer = 1.6; shake = maxf(shake, 0.8 if e[1] == me else 0.45); if sees(b): Gait.farewell(self, v3(b.pos, 0.0), b)
				last_at = v3(b.pos) if sees(b) else Vector3.INF
				if hud: hud.fell(b, sim.bodies[e[2]] if e[2] >= 0 else null, e[3])
				if me >= 0: Sfx.crowd(self, "gasp" if kin(b.team) else "cheer", -11.0)
				if e[2] == me: Sfx.ui("kill")
			"come":   # somebody who is up again
				var b := sim.bodies[e[1]]; seen[b.id] = 0.12; Fx.petals(self, v3(b.pos, 0.4), b.d.color, 26, 4.0); Fx.ring(self, v3(b.pos, 0.1), 1.8, team_col(b.team)); Fx.beam(self, v3(b.pos, 5.0), v3(b.pos, 0.2), b.d.color.lightened(0.4), 0.35, 0.45)
			"change": recast(e[1]); if e[1] == me and hud: hud.swapped()
			"reborn":
				var b := sim.bodies[e[1]]; if sees(b): Fx.petals(self, v3(b.pos, 0.4), Color(1, 0.6, 0.7), 40, 5.0); Fx.ring(self, v3(b.pos, 0.1), 2.0, Color(0.6, 1, 0.5)); Fx.beam(self, v3(b.pos, 5.0), v3(b.pos, 0.2), Color(0.8, 1, 0.6), 0.4, 0.5)
				if hud: hud.rose(b, sim.bodies[e[2]], e[3])
			"orb":
				if e[1] >= 0 and hud: hud.notice("%s took the ambrosia" % ("Your side" if kin(e[1]) else "The other side"), team_col(e[1]))
			"altar":
				if e[2] >= 0:
					var b := sim.bodies[e[2]]; altars[e[1]].taken()
					if sees(b): Fx.ring(self, v3(b.pos, 0.1), 1.9, Color(1, 0.82, 0.35)); Fx.beam(self, v3(b.pos, 3.0), v3(b.pos, 0.6), Color(1, 0.82, 0.35), 0.3, 0.35); Fx.burst(self, v3(b.pos, 1.0), Color(1, 0.86, 0.45), 14, 4.0, 0.12)
					if hud: hud.notice("%s claimed a side altar" % ("You" if e[2] == me else b.name), team_col(b.team))
			"mark": if hud and kin(sim.bodies[e[1]].team): hud.called(sim.bodies[e[1]], e[2], e[3])
			"round":
				_clear(); arrivals = true; last_ms = -99999; if me >= 0: focus = v3(sim.bodies[me].pos)   # out of the dark at your own side, not in a rush across the arena
				if hud: hud.round_start(e[1])
			"count":
				if arrivals: arrivals = false; sweep = 1.0 if e[1] >= 3 and sim.round_n <= 1 and not sim.practice else 0.0; for f in men: _arrive(f, 0.85 if sweep > 0.0 and me >= 0 else 0.0)   # you come in when the look at the arena has found you
				Sfx.ui("count" if e[1] else "fight"); if hud: hud.big("Fight" if e[1] == 0 else ("Round %d" % sim.round_n if e[1] == 3 and not sim.practice else str(e[1])), 0.7 if e[1] < 3 else 0.95)
			"closing":
				Music.play("overtime"); Sfx.ui("horn", -6, 0.8); if hud: hud.big("The arena closes", 1.6)
			"won":
				arena.cheer = 3.0; if me >= 0: Sfx.crowd(self, "roar" if e[1] >= 0 and kin(e[1]) else "cheer", -8.0)
				if me >= 0 and last_at.is_finite(): last_ms = Time.get_ticks_msec(); slowed = Net.role == Net.OFF   # alone, time itself slows for a moment
				var glad := create_tween(); glad.tween_interval(0.55); glad.tween_callback(func(): for f in men: if f.b.alive and f.b.team == e[1]: f.model.show_off())
				if hud: hud.won(e[1])
				Sfx.ui("altar_good" if e[1] >= 0 and kin(e[1]) else "altar_bad"); Music.play(MapData.ALL[sim.map.id].music)

func _hurt(e: Array) -> void:
	if e[3] != "hit" or e[2] < 1.0: return
	men[e[1]].model.flash(); var by: int = e[4] if e.size() > 4 else -1
	if e[2] >= 16.0 and by >= 0 and by != e[1] and sees(sim.bodies[e[1]]): Shine.at(self, v3(sim.bodies[e[1]].pos), Bursts.tint(sim.bodies[by].hero), 2.6 + e[2] * 0.04, 1.6 + e[2] * 0.04, 0.24)
	if e[2] >= 15.0 and by >= 0 and by != e[1]:   # a heavy one: both stand still for the blink in which it lands
		var secs := clampf(e[2] / 400.0, 0.04, 0.1); men[e[1]].model.hold(secs)
		var a := v3(sim.bodies[by].pos); var b := v3(sim.bodies[e[1]].pos)
		if a.distance_to(b) < 4.5: men[by].model.hold(secs)
		if me in [by, e[1]]: kick_v += (b - a).normalized() * clampf(e[2] * 0.11, 1.8, 5.0)
	if e[1] == me: shake = maxf(shake, clampf(e[2] / 40.0, 0.2, 0.8)); if hud: hud.hurt_t = 0.3

func _fx(n: String, at: Vector3, x) -> void:
	match n:
		"hit":
			for f in men: if f.b.pos.distance_to(Vector2(at.x, at.z)) < 0.05: f.model.flinch(at - v3(x[0]), x[1] * 1.6)
			var stuff: String = x[2] if x.size() > 2 else "blunt"; var c: Color = HitMark.TINT.get(stuff, Color(1, 0.9, 0.7))
			Fx.burst(self, at + Vector3.UP, c.lightened(0.2), 3 + int(x[1] * 0.2), 4.5, 0.1); HitMark.put(self, at + Vector3.UP * 1.1, Vector2(x[0]), stuff, x[1])
		"spark": Fx.spark(self, at + Vector3.UP, x)
		"burst": Fx.burst(self, at + Vector3.UP, x)
		"petals":
			if x is Array: Fx.drop(self, at, x[0], n, x[1])
			else: Fx.petals(self, at + Vector3.UP * 0.4, x)
		"mend":
			if x is Array and sees(men[x[1]].b): Gifts.send(self, men[x[1]].b.hero, v3(x[0], 1.3), at + Vector3.UP * 1.1, x[2], x[3])
			else:
				Fx.heal(self, at + Vector3.UP)
				if x is int and sees(men[x].b): Bursts.go(self, at, men[x].b.hero, 9, 1.5)   # mending oneself: a little of one's own stuff goes up and settles
		"dust":
			if x is Array: Fx.drop(self, at, x[0], n, x[1])
			else: Fx.burst(self, at, Color(0.8, 0.76, 0.68), 12, 4.0, 0.16)
		"nova": _burst(at, x)
		"gust": Fx.gust(self, at, x[0], team_col(x[1]))
		"paid": Spectacle.bill(self, at)
		"flame": breathe(men[x[3]], x[0], x[1])
		"crack": Fx.burst(self, at + Vector3.UP, x, 30, 8.0, 0.2); Fx.ring(self, at, 1.3, x)
		"beam" when x.size() > 3 and x[3] > 0.0:   # the whole sun in one line: gold, edged in its side's colour
			Fx.ray(self, v3(x[0], 0.9), at + Vector3.UP * 0.9, owned(x), Color(1, 0.8, 0.26), x[3] * 1.35, 0.34)
		"beam": Fx.ray(self, v3(x[0], 1.0), at + Vector3.UP, owned(x), (x[1] as Color).lightened(0.15), 0.42, 0.32)
		"zap": Fx.zap(self, at + Vector3.UP, v3(x, 1.1)); Shine.at(self, v3(x), Color(0.6, 0.8, 1.0), 5.0, 2.6, 0.3)
		"stonefall", "siege", "greenchapel", "starfallen", "hawthorn", "glamour", "mantlefire", "gauntlet", "winejar", "pinefall", "cedarfall", "newstar", "embrace", "fountain", "sevenyears", "dazzle", "boom", "strike", "slag", "abyss", "wine", "roots", "frost", "glyph", "written", "sunfall", "pillar", "tapestry", "noon", "sunrise", "peak", "stars", "quake", "blood", "splashdown", "gate", "starfall", "ribs", "eruption", "newfire", "glassfall", "copal", "tail", "clockfall", "dawn", "swans", "vintage", "vines", "hands", "coils", "net", "brick", "inksplash", "thunderwall", "heat", "whirl", "molten", "omen", "oldskin", "shards", "trick", "steam", "etna", "drumfall", "whetstone", "goldapple", "winter", "blackfrost":
			var a := Form.of(x[3]) if x.size() > 3 else {}
			if a.get("shape", "") == "" or n == "coils": Fx.drop(self, at, x[0], n, x[1])
			elif n == "pillar": Volume.lay(self, at, x[0], x[4]); Fx.burst(self, at + Vector3.UP * 0.3, Color(0.75, 0.7, 0.62), 22, 6.0, 0.2)
			elif n == "written": Spectacle.land(self, at, x[0], n)
			else:
				Fx.no_ring = true
				for p: Vector2 in Form.along(a, x[0]): Fx.drop(self, at + v3(p.rotated(x[4])), Form.thick(a, x[0]), n, x[1])
				Fx.no_ring = false
			_burst(at, x); shake = maxf(shake, 0.25 + x[0] * 0.09)

var breaths := {}                # who -> Breath
func breathe(f: Fighter, reach: float, cone: float) -> void:   # each gust keeps the same breath going
	if Fx.off: return
	var o: Breath = breaths.get(f.b.id) if is_instance_valid(breaths.get(f.b.id)) else null
	if o == null or absf(o.reach - reach) > 0.05: o = Breath.make(f, reach, cone, team_col(f.b.team)); breaths[f.b.id] = o; add_child(o)
	o.left = f.b.stream.gap + 0.1 if f.b.stream else 0.34

func _burst(at: Vector3, x: Array) -> void:
	Shine.at(self, at, Bursts.tint(sim.bodies[x[5]].hero) if x.size() > 6 else x[1], x[0] * 1.7 + 1.6, 2.4 + x[0] * 0.35, 0.42)
	if x.size() > 6: Bursts.go(self, at, sim.bodies[x[5]].hero, x[6] % 100, x[0], x[6] >= 100)
	var a := Form.of(x[3]) if x.size() > 3 else {}; var foe: bool = x.size() > 2 and not kin(x[2])
	if a.get("shape", "") == "": Fx.ring(self, at, x[0], owned(x))
	Volume.burst(self, at, a, x[0], x[4] if x.size() > 4 else 0.0, owned(x), foe, sim.bodies[x[5]].hero if x.size() > 6 else "")

func owned(x: Array) -> Color:   # whose doing it was matters more than whose colour it is
	return team_col(x[2]) if x.size() > 2 else x[1]

func _arrive(f: Fighter, late := 0.0) -> void:
	f.model.arrive(late); if not sees(f.b): return
	var how := f.model.coming; var at := v3(f.b.pos); var tw := f.create_tween(); tw.tween_interval(late + 0.01)
	if how == "flash": tw.tween_callback(func(): Fx.beam(self, at + Vector3.UP * 7.0, at + Vector3.UP * 0.2, f.b.d.color.lightened(0.4), 0.3, 0.35))
	tw.tween_interval(0.05 if how == "rise" else FighterModel.COME * 0.95); tw.tween_callback(func(): Gait.scatter(self, at, f.b, 14, 0.7); if how == "drop": Fx.ring(self, at + Vector3.UP * 0.1, 1.3, team_col(f.b.team)))

func _clear() -> void:
	for d in [shots, zones]:
		for k in d: d[k].queue_free()
		d.clear()
