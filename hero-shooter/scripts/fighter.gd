class_name Fighter
extends CharacterBody3D
## A god, hero or monster in the arena. Reads its Cmd every physics tick; Kits holds what each one can do.

signal hurt_by(amount: float, from: Vector3, crit: bool)
signal dealt(amount: float, crit: bool, kill: bool, target)
signal healed_other(amount: float)
signal died(killer)

const GRAVITY := 17.5
const JUMP := 6.5
const HOP_MAX := 1.9                 # times my speed: as fast as turning in the air can make me
const FLING_MAX := 16.0              # metres a second out of a dash or a swing
const FLING_LATE := 0.25             # how long after a dash or a swing Space still flings me
const LATE := 0.12    # seconds past an edge in which a jump still counts
const EAGER := 0.12   # and seconds before landing
const HARM := ["stun", "sleep", "stone", "charm", "slow", "lure", "root", "ink", "wither", "rot", "burn"]

var hero := "zeus"
var d: Dictionary                # Heroes.DATA[hero]
var match_: Match
var team := 0
var label := ""
var is_player := false           # sits at this computer
var aloft := false               # stands on a cloud or a rainbow
var human := false               # is not a bot
var pilot = null                 # ticks of input waiting, for a guest's fighter on the host
var ack := 0                     # the last of them that was used
var heard := 0
var starved := 0.0
var slip := Vector3.ZERO         # a correction from the host, eased away by the camera
var grounded := false
var cmd := Cmd.new()
var last := {}                   # what was held last tick, to spot fresh presses

var hp := 100.0
var max_hp := 100.0
var ward := 0.0                  # extra health from wards; fades
var alive := true
var respawn_in := 0.0
var time_dead := 99.0
var fell_at := Vector3.ZERO

var cds := {"alt": 0.0, "shift": 0.0, "e": 0.0}
var faith := 0.0
var fire_cd := 0.0
var ammo := 0
var reloading := 0.0
var melee_cd := 0.0
var draw := 0.0                  # bow draw, 0..1
var vars := {}                   # free space for Kits
var st := {}                     # status name -> [seconds left, strength, extra]

var impulse := Vector3.ZERO      # knockback, dies away
var dash_v := Vector3.ZERO
var dash_t := -1.0                   # below nought: how long ago it ended
var off_floor := 0.0                # seconds since the ground was under me
var eager := 0.0                    # a jump asked for in the air counts for this long, if I land in time
var slide_t := -1.0                  # seconds of slide left; below nought: how long ago it ended
var flings := 0
var slides := 0
var indoors := false               # in a room where a team starts, and not yet clear of its door
var footing := Vector3.ZERO           # the last solid ground I stood on
var last_how := ""                   # what a foe last hurt me with
var crouch := false                 # down on my haunches: slower, quieter, and less of me to hit
var kicks := 0
var hops := 0                        # landings jumped out of at speed
var in_water := false
var since_hurt := 99.0
var cut_until := -1.0                # until then healing does less
var assists := {}                # fighter -> time of last damage to me
var stats := {"kills": 0, "deaths": 0, "assists": 0, "dmg": 0.0, "heal": 0.0, "blocked": 0.0, "point": 0.0, "ults": 0}
var streak := 0
var last_kill := -99.0

var body: FighterModel
var time := 0.0

func setup(m: Match, id: String, t: int, who: String) -> void:
	match_ = m; team = t; label = who
	become(id)

func become(id: String) -> void:   # also used to change hero mid-match
	for c in get_children():
		if c is CollisionShape3D or c is FighterModel or c.name == "Shield": c.free()
	hero = id
	d = Heroes.DATA[id]
	st.clear(); faith *= 0.3
	max_hp = d.hp; hp = max_hp
	ammo = d.fire.get("ammo", 0)
	collision_layer = 2
	collision_mask = 1 | Match.barrier_bit(1 - team)
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.5
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = minf(d.r, 0.6); s.height = d.h
	c.shape = s; c.position.y = d.h * 0.5
	add_child(c)
	body = FighterModel.new()
	add_child(body)
	body.setup(d.model, d.h, float(d.top) / 16.0)
	if is_inside_tree() and match_ and match_.total > 0.5: body.who = self; body.arrive()
	Kits.reset(self)

# --- where things are ---
func chest() -> Vector3: return global_position + Vector3.UP * tall() * 0.58
func center() -> Vector3: return global_position + Vector3.UP * tall() * 0.5
func head_pos() -> Vector3: return global_position + Vector3.UP * head_h()
func tall() -> float: return d.h * (0.58 if sliding() else 0.72 if crouch else 1.0)
func sliding() -> bool: return slide_t > 0.0
func head_h() -> float: return tall() * d.eye / d.top
func facing() -> Vector3: return Vector3(-sin(cmd.yaw), 0, -cos(cmd.yaw))
func right() -> Vector3: return Vector3(cos(cmd.yaw), 0, -sin(cmd.yaw))
func muzzle() -> Vector3:
	if d.model in ["atalanta", "hou_yi"]: return head_pos() + Vector3.DOWN * 0.15 + right() * 0.1 + facing() * 0.8   # off the bow
	return head_pos() + Vector3.DOWN * 0.22 + right() * 0.28 + facing() * 0.45
func aim_dir() -> Vector3:
	var v := cmd.aim_at - muzzle()
	if v.length() < 1.2: return (Vector3(-sin(cmd.yaw) * cos(cmd.pitch), sin(cmd.pitch), -cos(cmd.yaw) * cos(cmd.pitch)))
	return v.normalized()
func move_dir() -> Vector3:
	var v := right() * cmd.move.x + facing() * cmd.move.y
	return v.limit_length(1.0)

# --- statuses ---
func give(n: String, secs: float, power := 1.0, extra = null) -> void:
	if match_.remote: return
	if n in HARM:
		if match_.state == Match.READY: return   # nobody is harmed before the gates open
		if has("invuln") or not alive: return
		if n in ["stun", "sleep", "stone", "charm", "lure"]:
			dash_t = -1.0; draw = 0.0
			Kits.interrupt(self)
	if st.has(n) and st[n][0] > secs and st[n][1] >= power: return
	st[n] = [secs, power, extra]
	body.status(n, true)
func has(n: String) -> bool: return st.has(n)
func power(n: String, none := 0.0) -> float: return st[n][1] if st.has(n) else none
func drop(n: String) -> void:
	if st.erase(n): body.status(n, false)
func helpless() -> bool: return has("stun") or has("sleep") or has("stone")
func can_act() -> bool: return alive and not helpless() and not has("charm") and not has("lure")

# --- being hurt and healed ---
func hurt(amount: float, src = null, info := {}) -> float:
	if match_.remote: return 0.0   # only the host decides
	if not alive or amount <= 0.0: return 0.0
	if match_.state != Match.PLAY: return 0.0
	var from: Vector3 = info.get("from", src.global_position if src is Node3D else global_position)
	if src is Fighter and src.team != team and not src.indoors and match_.mode != "range" and match_.arena.in_spawn(global_position, team) and not match_.sees(src.center(), center()): return 0.0   # nothing gets through the door, but standing on the threshold is no shelter
	if src is Fighter: amount *= src.power("fury", 1.0) * src.from_above(self)
	if has("ink"): amount *= 1.25
	amount *= Match.PACE
	if has("stone"): amount *= 1.4
	if has("guard"): amount *= 1.0 - power("guard")
	if has("bond"): amount *= 0.9
	if has("invuln"):
		var back := facing().dot((from - global_position).normalized() * Vector3(1, 0, 1)) < -0.35
		if hero == "achilles" and back: amount *= 1.0
		else:
			if src is Fighter: src.dealt.emit(0.0, false, false, self)
			Fx.text(match_, head_pos(), "Styx" if hero == "achilles" else "Untouched", Color(0.6, 0.8, 1))
			return 0.0
	amount = Kits.block(self, amount, from)
	if amount <= 0.0:
		if src is Fighter: src.dealt.emit(0.0, false, false, self)
		return 0.0
	if has("sleep") and st.sleep[0] < st.sleep[1] - 0.3: drop("sleep")
	var soak := minf(ward, amount)
	ward -= soak
	var real := minf(hp, amount - soak)
	hp -= amount - soak
	since_hurt = 0.0
	if (has("immortal") or match_.spared(self)) and hp < 1.0: hp = 1.0
	var done := real + soak
	hurt_by.emit(done, from, info.get("crit", false))
	body.flash()
	if done >= 8.0 and Net.tell("flinch", [self, from, done]): body.flinch(from, done)
	if src is Fighter and src != self:
		assists[src] = time; last_how = Match.cause
		src.stats.dmg += done
		src.gain_faith(done * (0.6 if d.role == "Tank" else 1.0))   # tanks are big and easy to hit: less towards an ultimate
		if src.d.role == "Damage": cut_until = time + 3.0
		src.dealt.emit(done, info.get("crit", false), hp <= 0.0, self)
	if hp <= 0.0:
		if src is Fighter: info = info.merged({"cause": Match.cause})
		die(src, info)
	return done

func from_above(who: Node3D) -> float:   # those who love high ground hit harder from it
	if global_position.y - who.global_position.y < Match.ABOVE: return 1.0
	return d.get("high", 1.0) * (1.15 if has("watch") else 1.0)

func heal(amount: float, src = null) -> float:
	if src is Fighter and src != self and src.hero == "quetzalcoatl": amount *= src.from_above(self)
	if match_.remote or not alive or has("wither"): return 0.0
	if time < cut_until: amount *= 0.85 if d.role == "Tank" else 0.7   # Damage fighters' blows make wounds slow to close
	var real := minf(max_hp - hp, amount)
	if real <= 0.0: return 0.0
	hp += real
	if src is Fighter:
		src.stats.heal += real
		if src != self:
			src.gain_faith(real * (0.6 if d.role == "Tank" else 1.0))
			src.healed_other.emit(real)
		_mending(src, real)
	return real

var mend_sum := 0.0
var mend_at := -1.0
func _mending(by: Fighter, x: float) -> void:   # healing trickles in every tick: it is shown in handfuls, five times a second at most
	mend_sum = (mend_sum if time - mend_at < 1.0 else 0.0) + x
	if mend_sum < 5.0 or time - mend_at < 0.2: return
	Fx.mend(self, by, mend_sum); mend_sum = 0.0; mend_at = time

func gain_faith(x: float) -> void:
	if vars.get("ult_t", 0.0) > 0.0: return
	faith = minf(100.0, faith + 100.0 * x / float(d.faith))

func die(killer, info := {}) -> void:
	alive = false; hp = 0.0; ward = 0.0; time_dead = 0.0; fell_at = global_position
	stats.deaths += 1; streak = 0
	Kits.interrupt(self); Kits.reset(self)
	for n in st.keys(): drop(n)
	dash_t = -1.0; slide_t = -1.0; eager = 0.0; off_floor = 0.0; crouch = false
	collision_layer = 0
	body.die(impulse + info.get("push", Vector3.ZERO))
	Sfx.at(match_, "death", global_position)
	died.emit(killer)
	match_.on_death(self, killer, info)

func revive(at: Vector3, yaw: float) -> void:
	alive = true; hp = max_hp; ward = 0.0
	velocity = Vector3.ZERO; impulse = Vector3.ZERO
	global_position = at
	reset_physics_interpolation()
	cmd.yaw = yaw
	ammo = d.fire.get("ammo", 0); reloading = 0.0; fire_cd = 0.0; draw = 0.0
	for k in cds: cds[k] = 0.0
	assists.clear(); since_hurt = 99.0
	collision_layer = 2
	body.revive()
	Kits.reset(self)

# --- the tick ---
func _physics_process(dt: float) -> void:
	time += dt
	if match_.remote: _shown(dt); return
	if not alive:
		time_dead += dt
		return
	since_hurt += dt
	for n in st.keys():
		st[n][0] -= dt
		if st[n][0] <= 0.0: drop(n)
	for k in cds: cds[k] = maxf(0.0, cds[k] - dt)
	fire_cd = maxf(0.0, fire_cd - dt); melee_cd = maxf(0.0, melee_cd - dt)
	if ward > 0.0: ward = maxf(0.0, ward - dt * 6.0)
	if match_.state == Match.PLAY and match_.open: faith = minf(100.0, faith + dt * 100.0 / 150.0)
	if since_hurt > (2.5 if d.role == "Support" else 5.0) and hp < max_hp: heal(dt * 20.0)
	if pilot == null: _move(dt)
	else: _piloted(dt)
	_act(dt)
	Kits.tick(self, dt)
	body.animate(self, dt)
	for k in ["fire", "alt", "shift", "e", "q", "jump", "melee", "slide"]: last[k] = cmd.held(k)

func _piloted(dt: float) -> void:   # use up what the guest has sent: one tick for one tick, two when they pile up
	if pilot.is_empty():
		starved += dt
		if starved > 0.25: cmd.move = Vector2.ZERO; cmd.jump = false; _move(dt)
		return
	starved = 0.0
	var any := {}
	for i in (2 if pilot.size() > 3 else 1):
		if i: last["jump"] = cmd.jump; last["slide"] = cmd.slide
		cmd = pilot.pop_front(); ack = cmd.seq
		_move(dt)
		for k in Heroes.SLOTS + ["q", "fire", "melee"]: any[k] = any.get(k, false) or cmd.get(k)
	for k in any: if any[k]: cmd.set(k, true)

func _shown(dt: float) -> void:   # on a guest's screen
	if not alive: time_dead += dt; return
	since_hurt += dt
	for n in st: st[n][0] -= dt
	for k in cds: cds[k] = maxf(0.0, cds[k] - dt)
	fire_cd = maxf(0.0, fire_cd - dt); melee_cd = maxf(0.0, melee_cd - dt)
	if is_player and not Net.led(self): _move(dt)
	body.animate(self, dt)
	last["jump"] = cmd.jump; last["slide"] = cmd.slide

func stamina() -> float: return d.get("fly", d.get("climb", 1.2))   # seconds of climbing or flying

func pressed(k: String) -> bool:
	return cmd.held(k) and not last.get(k, false)

func speed() -> float:
	var s: float = d.speed
	if has("slow"): s *= 1.0 - power("slow")
	if has("haste"): s *= 1.0 + power("haste")
	if has("bond"): s *= 1.08
	if crouch: s *= 0.55
	if in_water: s *= 1.15 if hero in ["poseidon", "siren"] else 0.78
	s *= Kits.speed_mult(self)
	if cmd.move.y < -0.1: s *= 0.9
	return s

func _ride(dt: float) -> bool:   # aboard Charon's skiff: carried along until I jump, leap away or he falls
	var by = st.aboard[2]
	if match_.remote: return true
	if pressed("jump") or dash_t > 0.0 or not is_instance_valid(by) or not by.alive:
		drop("aboard"); velocity.y = maxf(velocity.y, JUMP * 0.8); return false
	var at: Vector3 = by.global_position - by.facing() * 1.15 + Vector3.UP * 0.25
	if match_.wall(by.center(), at + Vector3.UP * d.h * 0.6) or match_.wall(by.center(), at + Vector3.UP * 0.2): at = by.global_position + Vector3.UP * 0.3
	var was := global_position
	global_position = global_position.move_toward(at, dt * 40.0)
	velocity = ((global_position - was) / dt).limit_length(12.0); impulse = Vector3.ZERO; grounded = by.grounded
	return true

func _move(dt: float) -> void:
	if has("aboard") and _ride(dt): return
	var want := Vector3.ZERO
	if match_.state != Match.OVER:
		if has("charm") or has("lure"):
			var k := "charm" if has("charm") else "lure"
			var goal = st[k][2]
			var to: Vector3 = (goal.global_position if is_instance_valid(goal) else global_position) - global_position
			to.y = 0
			if to.length() > 1.5: want = to.normalized() * d.speed * 0.62
			cmd.yaw = lerp_angle(cmd.yaw, atan2(-to.x, -to.z), 0.2) if not human else cmd.yaw
		elif not helpless() and not has("root"): want = move_dir() * speed()
	in_water = match_.arena.is_water(global_position)
	if grounded: footing = global_position
	off_floor = 0.0 if grounded else minf(off_floor + dt, 1.0)
	eager = 0.0 if has("root") else (EAGER if pressed("jump") and not grounded else maxf(eager - dt, 0.0))
	if dash_t > 0.0:
		dash_t -= dt
		velocity = dash_v
		if can_fling() and pressed("jump"): _fling()
		elif dash_t <= 0.0:
			dash_t = 0.0; velocity = dash_v.limit_length(speed()) if dash_v.y <= 0.5 else (dash_v * 0.6 * Vector3(1, 0, 1)).limit_length(12.0) + Vector3.UP * dash_v.y * 0.6
		if dash_t <= 0.0 and vars.erase("to_her"): velocity = dash_v.limit_length(1.5)   # he lands beside her, not past her
	elif can_fling() and pressed("jump"): _fling()
	else:
		dash_t = maxf(dash_t - dt, -1.0)
		if slide_t <= 0.0: slide_t = maxf(slide_t - dt, -1.0)
		var flat := Vector3(velocity.x, 0, velocity.z)
		var hop: bool = grounded and (cmd.jump or eager > 0.0) and can_act() and not has("root")   # jumping the moment I land loses nothing
		if slide_t > 0.0 and (hop or not grounded): slide_t = 0.0
		var low_: bool = cmd.slide and grounded and not hop and can_act() and not has("float")   # held at a stand or a walk, or when a slide runs out
		if (hop or not grounded) and not has("float") and flat.length() > speed() * 0.97: flat = _air(flat, want, dt)
		elif _slide(flat, dt): flat = Vector3(velocity.x, 0, velocity.z); low_ = false
		else: flat = flat.move_toward(want, dt * ((70.0 if flat.length() < speed() * 1.1 else 34.0) if grounded else (45.0 if has("float") else 22.0)))
		crouch = low_
		velocity.x = flat.x; velocity.z = flat.z
		if has("float") and not grounded: velocity.y = move_toward(velocity.y, 5.5 if cmd.jump else -0.6, dt * (24.0 if velocity.y > 0.0 else 45.0))
		else: velocity.y -= GRAVITY * match_.arena.pull * dt
		if can_act() and not has("root"):
			if grounded:
				vars["air"] = 3
				if match_.arena.spring(global_position):   # up to the gallery
					velocity.y = 12.5 * sqrt(match_.arena.pull); grounded = false; Sfx.at(match_, "jump", global_position, -6, 0.6)
				elif cmd.jump or eager > 0.0:
					if fast() > 0.1: hops += 1
					velocity.y = JUMP; eager = 0.0; Sfx.at(match_, "jump", global_position, -12, 1.0 + 0.35 * fast())
			elif has("float"): pass
			elif off_floor < LATE and velocity.y <= 0.0 and pressed("jump"):   # a step past the edge still jumps
				velocity.y = JUMP; off_floor = 1.0; eager = 0.0; Sfx.at(match_, "jump", global_position, -12, 1.0 + 0.35 * fast())
			elif d.has("climb") and is_on_wall() and cmd.jump and vars.get("climb", stamina()) > 0.0:
				velocity.y = 6.0; vars["climb"] = vars.get("climb", stamina()) - dt; vars["cling"] = d.get("cling", 0.0)
			elif vars.get("cling", 0.0) > 0.0 and is_on_wall() and cmd.move.y > 0.1:
				velocity.y = 0.0; vars["cling"] -= dt
			elif human and pressed("jump") and not d.has("climb") and int(vars.get("air", 3)) & 2 and _kick(): pass
			elif d.has("leaps") and pressed("jump") and int(vars.get("air", 3)) & 1:
				vars["air"] = int(vars.get("air", 3)) & 2; velocity.y = JUMP; eager = 0.0; Sfx.at(match_, "jump", global_position, -10, 1.3)
			elif d.has("fly") and cmd.jump:   # wings: up while they last, then a glide
				if vars.get("climb", stamina()) > 0.0:
					if velocity.y < 4.6: velocity.y = move_toward(velocity.y, 4.6, dt * 60.0)
					vars["climb"] = vars.get("climb", stamina()) - dt
				else: velocity.y = maxf(velocity.y, -2.2)
			if grounded: vars["climb"] = stamina()
	var keep := velocity
	velocity += impulse
	var air := not grounded
	floor_snap_length = 0.0 if aloft else 0.5   # a rainbow is no floor to the engine, so don't let it pull me down to the real one
	move_and_slide()
	grounded = is_on_floor()
	velocity -= impulse
	_stand(dt, air, keep.y)
	if grounded and velocity.y < 0.0: velocity.y = 0.0
	if is_on_ceiling() and velocity.y > 0.0: velocity.y = 0.0
	if air and grounded and keep.y < -7.0: Sfx.at(match_, "land", global_position, -10)
	impulse = impulse.move_toward(Vector3.ZERO, dt * (30.0 if grounded else 14.0))
	match_.arena.guard_spawns(self, dt)
	if global_position.y < -7.0 and alive: _lost()
	# fighters nudge each other apart instead of blocking doorways
	for o: Fighter in match_.fighters:
		if o == self or not o.alive or o.has("aboard"): continue
		var v := global_position - o.global_position
		if absf(v.y) > 2.0: continue
		v.y = 0
		var gap: float = d.r + o.d.r - v.length()
		if gap > 0.0: move_and_collide((v.normalized() if v.length() > 0.01 else Vector3.RIGHT) * gap * (0.5 if o.team == team else 0.35))

func _stand(dt: float, air: bool, fall: float) -> void:   # on a cloud or a rainbow, or carried by the wind
	aloft = false
	for s: Step in match_.steps:
		if s.team != team: continue
		if s.holds(global_position):
			velocity.y = move_toward(velocity.y, 7.5, dt * 60.0); grounded = false; continue
		if velocity.y > 0.1 or dash_t > 0.0: continue
		var y := s.top(global_position)
		if global_position.y <= y + (0.05 if air else 0.25) and global_position.y >= y - maxf(0.35, 0.25 - fall * dt * 1.5):
			global_position.y = y; velocity.y = 0.0; grounded = true; aloft = true
			if s.kind == "bridge" and not match_.remote: give("haste", 0.3, 0.3)

## At a run or faster, and off the ground: speed is kept, not braked, and I can still bend the flight.
## Keep turning into a sidestep and it even grows, up to HOP_MAX.
func _air(flat: Vector3, want: Vector3, dt: float) -> Vector3:
	var was := flat.length()
	if want.length() < 0.1: return flat.move_toward(Vector3.ZERO, dt * 5.0)
	var off := flat.angle_to(want)
	if off > 2.3: return flat.move_toward(want, dt * 24.0)   # pulling back stops me
	if was < speed() * HOP_MAX and off > 0.5 and off < 1.75: was = minf(was + dt * 3.2, speed() * HOP_MAX)
	elif was > speed(): was = maxf(was - dt * 0.7, speed())
	return flat.move_toward(want.normalized() * was, dt * 24.0).normalized() * was

func fast() -> float:   # 0 at a run, 1 at a full fling
	return clampf((Vector2(velocity.x, velocity.z).length() / maxf(d.speed, 1.0) - 1.15) / 1.2, 0.0, 1.0)

## Down on one side and along the ground: a burst from a run, less to hit, and a jump out of it keeps the speed.
func _slide(flat: Vector3, dt: float) -> bool:
	if not grounded or has("float") or has("root") or not can_act() or not cmd.slide: slide_t = minf(slide_t, 0.0); return false
	var v := flat.length()
	if slide_t <= 0.0:
		var again: bool = pressed("slide") or v > d.speed * 1.1   # held in the air, it starts on landing
		if slide_t > -0.6 or not again or v < d.speed * 0.6 or cmd.move.y < -0.1: return false
		slide_t = 0.75; v = maxf(v, speed() * 1.55); slides += 1
		if not match_.replaying: Sfx.at(match_, "slither", global_position, -8, 1.3)
	slide_t -= dt; v -= dt * 7.0
	var way := flat.normalized(); var to := want_dir()
	if way.dot(to) > 0.2: way = way.slerp(to, 1.0 - exp(-dt * 2.2)).normalized()
	velocity.x = way.x * v; velocity.z = way.z * v
	return true

func _lost() -> void:   # into the dark. Whoever hurt or threw me last gets the credit
	if match_.remote: return
	if match_.state != Match.PLAY: global_position = match_.post(self); velocity = Vector3.ZERO; impulse = Vector3.ZERO; reset_physics_interpolation(); return
	var how := "fall"
	for a in assists: if time - assists[a] < 6.0: how = last_how   # thrown in counts as beaten
	die(null, {"cause": how})

func _kick() -> bool:   # off a wall within reach, once in every leap
	for i in 8:
		var to := Vector3(sin(i * PI / 4), 0, cos(i * PI / 4)); var w := match_.wall(center(), center() + to * (d.r + 0.4))
		if w.is_empty() or absf(w.normal.y) > 0.3: continue
		var n: Vector3 = (w.normal * Vector3(1, 0, 1)).normalized(); var flat := velocity * Vector3(1, 0, 1); flat -= n * flat.dot(n)
		velocity = (flat + n * 6.5 + want_dir() * 1.5).limit_length(maxf(speed() * 1.35, flat.length())) + Vector3.UP * JUMP * 0.88
		vars["air"] = int(vars.get("air", 3)) & 1; eager = 0.0; kicks += 1
		if match_.replaying: return true
		Sfx.at(match_, "jump", global_position, -6, 1.45); body.gesture(hero, "kick")
		if not Fx.off: Fx.burst(match_, w.position, Color(0.8, 0.76, 0.66), 8, 3.0, 0.1)
		return true
	return false

func can_fling() -> bool: return dash_t > -FLING_LATE and dash_v.length() > 12.0 and can_act() and not has("root")

func _fling() -> void:   # Space in a dash, or just after it: out I go, the way I am looking or running
	var way := dash_v * Vector3(1, 0, 1); var to := want_dir()
	way = (way.normalized() * 0.5 + to).normalized() if way.length() > 1.0 else to
	velocity = way * clampf(dash_v.length() * 0.55, speed() * 1.3, FLING_MAX) + Vector3.UP * (JUMP + clampf(dash_v.y * 0.25, 0.0, 3.5))
	dash_t = -1.0; vars.erase("to_her"); vars["air"] = 3; slide_t = -1.0; eager = 0.0; off_floor = 1.0; grounded = false; flings += 1
	if match_.replaying: return
	Sfx.at(match_, "swing_big", global_position, -5, 1.5); body.gesture(hero, "fling")
	if not Fx.off: Fx.trail(self, 0.5, d.color); Fx.ring(match_, global_position, 1.6, d.color)

func want_dir() -> Vector3:
	var v := move_dir() * Vector3(1, 0, 1); return v.normalized() if v.length() > 0.1 else (facing() * Vector3(1, 0, 1)).normalized()

func dash(v: Vector3, secs: float) -> void:
	dash_v = v; dash_t = secs

func knock(v: Vector3) -> void:
	if match_.remote or match_.state == Match.READY: return
	if has("invuln"): return
	impulse += v * (0.6 if max_hp >= 450.0 else 1.0)
	if v.y > 0.0:
		velocity.y = maxf(velocity.y, v.y); impulse.y = 0.0

func _act(dt: float) -> void:
	var f: Dictionary = d.fire
	if reloading > 0.0:
		reloading -= dt
		if reloading <= 0.0: ammo = f.ammo
	if not can_act() or match_.state not in [Match.PLAY, Match.READY]: return   # try your hand while the gates are shut
	if has("hidden") and (cmd.fire or pressed("alt") or pressed("e") or pressed("q") or pressed("melee")): drop("hidden")
	if pressed("q") and faith >= 100.0 and Kits.ready(self, "q"):
		faith = 0.0; stats.ults += 1
		Kits.cast(self, "q")
		body.attack(1.0, "ult", 0.3)
		match_.on_ult(self)
		return
	for slot in Heroes.SLOTS:
		if d[slot].get("hold", false): continue
		if pressed(slot) and (cds[slot] <= 0.0 or Kits.again(self, slot)) and Kits.ready(self, slot):
			if Kits.cast(self, slot):
				cds[slot] = maxf(cds[slot], d[slot].cd)
				body.gesture(hero, slot)
				if slot != "shift": fire_cd = maxf(fire_cd, 0.25)
	if pressed("melee") and melee_cd <= 0.0 and not vars.get("blocking", false): Kits.melee(self)
	if f.has("ammo") and reloading <= 0.0 and (ammo <= 0 or (cmd.reload and ammo < f.ammo)):
		reloading = f.reload
		Sfx.at(match_, "reload", global_position, -8)
	Kits.fire(self, dt)

func use_ammo() -> bool:
	if not d.fire.has("ammo"): return true
	if reloading > 0.0 or ammo <= 0: return false
	ammo -= 1
	return true
