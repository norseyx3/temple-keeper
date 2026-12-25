class_name Hud
extends Control
## Everything drawn over the match. One canvas, redrawn every frame.
var m: Match
var p: Player
var f: Fighter
var feed: Array = []             # {by, to, how, up, t}: falls, and those who rise again
var notes: Array = []            # [text, team, time]
var cries: Array = []            # ultimates just called: [fighter, time, ability name, hero]
var ult_most := 0.0              # how long my own runs, while it runs
var nums: Array = []             # floating text: [pos, text, colour, age, big, key]
var hitm := 0.0
var hit_len := 0.22              # how long this mark lasts
var soothe := 0.0                # and how green, while a friend heals me
var sting := 0.0                 # how red the edges are from the last blows I took
var hit_hard := 0.0              # 0 a scratch, 1 a heavy blow
var above := 0.0                # my last blow was stronger, coming from high ground
var hit_kind := 0                # 0 hit, 1 crit, 2 blocked, 3 felled
var kill_t := 0.0
var kill_name := ""
var kill_how := ""
var fell_how := ""               # the ability I fell to
var up_t := 0.0                  # someone has just brought me back
var up_by: Fighter
var up_how := ""
var run := 0                     # falls in quick succession
var run_t := 0.0
var hint_on := 0.0; var rests := {}
var hint := ""                   # the lesson on show
var hint_t := 0.0
var hurts: Array = []            # [from, age, how hard]
var t := 0.0
var show_score := false
var gust := 0.0
var show_help := false           # F1: what my hero can do
var last_col := Color.WHITE
const RISE := Color(0.5, 0.95, 0.6)
const ROMAN := ["I", "II", "III"]
const ST := {"stun": "Stunned", "sleep": "Asleep", "stone": "Turned to stone", "charm": "Charmed", "lure": "Chasing the apple", "root": "Rooted", "slow": "Slowed", "ink": "Inked: you take more damage", "wither": "Withered: no healing", "rot": "Rotting", "burn": "Burning", "hidden": "Hidden", "immortal": "Cannot fall", "invuln": "Styx: guard your back", "hunt": "The Great Hunt", "sun": "Favour of the Sun", "fury": "Fury", "bond": "Together", "aboard": "Aboard the skiff: jump to get off", "float": "Flying", "watch": "High Watch: stronger against foes below"}

func setup(match_: Match, player: Player) -> void:
	m = match_; p = player; f = m.me
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	m.risen.connect(func(k, v, how): _tell(k, v, how, true); if v == f: up_t = 2.6; up_by = k; up_how = how)
	m.feed.connect(func(k, v, how):
		_tell(k, v, how, false); if v == f: fell_how = how
		if k == f and v != f: kill_t = 1.8; kill_name = v.d.name; kill_how = how; run = run + 1 if run_t > 0.0 else 1; run_t = 5.0; Sfx.ui("kill", -4.0, 1.0 + 0.12 * (run - 1)))
	m.notice.connect(func(s, team): notes.push_front([s, team, t]); if notes.size() > 3: notes.pop_back())
	m.unleashed.connect(func(who): cries.push_front([who, t, who.d.q.name, who.hero]); if cries.size() > 4: cries.pop_back())
	f.dealt.connect(_dealt)
	m.mended_by.connect(func(who, by, x):
		if who == f and by != f: soothe = minf(1.0, soothe + clampf(x / 70.0, 0.06, 0.8))
		elif by == f and who != f: _num([who], who.head_pos(), x, Color(0.5, 1, 0.55)))   # over the friend, wherever I look
	f.hurt_by.connect(_struck)
	Fx.numbers = func(at, s, c): nums.append([at, s, c, 0.0, false, null])

## Hints: name -> [words, when to show it, when it has been learned]. One at a time, in this order, each only until done once.
func _lessons() -> Dictionary:
	var key := func(a: String) -> String: return Settings.key_name(a)
	var ability: String = {"persephone": "Hold %s on a hurt friend to heal them", "ah_puch": "%s sends an owl to heal the friend you aim at", "pythia": "Your orbs heal friends you hit. %s wards one", "siren": "%s heals every friend around you"}.get(f.hero, "")
	var near := f.global_position.distance_to(m.altar_at())
	return {
		"help": ["%s shows what your hero can do" % key.call("help"), m.state == Match.READY or m.mode == "range", show_help],
		"go": ["Follow the beam of light to the altar", m.open and near > 14.0, m.open and near < 8.0],
		"hold": ["Stand in the ring to take the altar", m.open and near < 14.0 and m.owner_team != f.team, m.owner_team == f.team and near < 7.0],
		"heal": [ability % key.call("alt") if ability else "", ability != "" and m.friends(f.team).any(func(o): return o != f and o.hp < o.max_hp * 0.7), f.stats.heal > 80.0],
		"cup": ["Golden cups heal you. So does your home", f.hp < f.max_hp * 0.5 and f.since_hurt > 1.0, f.has_meta("cup")],
		"ult": ["Your ultimate is ready: press %s" % key.call("q"), f.faith >= 100.0, f.vars.get("ult_t", 0.0) > 0.0 or f.has_meta("ulted")],
		"fling": ["Press %s in a dash or a swing, or just after it, to fling yourself" % key.call("jump"), f.dash_v.length() > 12.0 and f.dash_t > -0.9, f.flings > 0],
		"hop": ["Hold %s as you land to keep your speed. Sidestep and turn in the air to gain more" % key.call("jump"), f.fast() > 0.1, f.hops > 3],
		"slide": ["Press %s while you run to slide under shots. Jump out of it to keep the speed" % key.call("slide"), m.open and f.grounded and f.fast() <= 0.0 and Vector2(f.velocity.x, f.velocity.z).length() > 4.0 and (near > 25.0 or m.mode == "range"), f.slides > 0],
		"kick": ["Jump at a wall, then press %s again to kick off it" % key.call("jump"), m.mode == "range" and f.flings + f.slides > 0 and not f.d.has("climb"), f.kicks > 0],
		"gap": ["Too wide to jump. Run, press %s at the very edge, then jump" % key.call("slide"), f.grounded and m.arena.has_pits and m.arena.pit(f.global_position + f.facing() * 3.0) and f.fast() <= 0.0, not f.grounded and m.arena.pit(f.global_position) and f.fast() > 0.05],
		"word": ["Hold %s to speak to your side, and your friends will listen" % key.call("say"), m.open and f.stats.deaths > 1, m.words.said.any(func(x): return x.f == f)],
		"ping": ["%s points things out to your side" % key.call("ping"), m.open and f.stats.deaths > 0, m.pings.any(func(p): return p.f == f)],
	}

func _teach(dt: float) -> void:
	hint_t -= dt
	if not Settings.hints or m.watched: hint = ""; return
	if f.faith >= 100.0: f.set_meta("full", true)
	elif f.has_meta("full") and f.faith < 50.0 and f.alive: f.set_meta("ulted", true)
	var l := _lessons()
	for k in l:
		if l[k][2] and not k in Settings.learned: Settings.learned.append(k); Settings.save()
	if hint and (hint in Settings.learned or not l[hint][1]): rests[hint] = t + (20.0 if hint_on > 1.5 else 0.0); hint = ""   # its moment has passed: it does not come back with every dash
	if hint:   # said for nine seconds, then left alone for a while: nobody wants the same line in their eyes all match
		hint_on += dt
		if hint_on > 9.0: rests[hint] = t + 45.0; hint = ""; hint_t = 6.0
	if hint == "" and hint_t <= 0.0:
		for k in l: if l[k][1] and not k in Settings.learned and t > rests.get(k, -1.0): hint = k; hint_t = 2.0; hint_on = 0.0; break

func _dealt(x: float, crit: bool, kill: bool, who) -> void:
	above = 0.4 if x > 0.0 and who is Fighter and is_instance_valid(who) and m.me and m.me.from_above(who) > 1.0 else 0.0
	var felled := kill and who is Fighter
	if not (hit_kind == 3 and hitm > 0.1 and not felled):   # the mark of a kill is not wiped out by the next pellet
		hit_kind = 3 if felled else 2 if x <= 0.0 else (1 if crit else 0); hit_len = 0.4 if felled else 0.22; hitm = hit_len; hit_hard = clampf(x / 70.0, 0.0, 1.0)
	if x > 3.0 or x <= 0.0: Sfx.ui("crit" if crit else "tick", -10.0 if x > 0 else -16.0, 1.0 if x > 0 else 0.6)
	if x > 0.0 and is_instance_valid(who): _num(who, who.head_pos() if who is Fighter else who.center(), x, Color(1, 0.82, 0.3) if crit else Color.WHITE, crit)

func _num(key, at: Vector3, x: float, c: Color, big := false) -> void:
	if not Settings.numbers: return
	for n in nums:   # add up quick hits on one target
		if typeof(n[5]) == typeof(key) and n[5] == key and n[3] < 0.35 and n.size() > 6:
			n[6] += x; n[1] = str(int(n[6])); n[3] = 0.05; n[0] = at; n[4] = n[4] or big
			if big: n[2] = c
			return
	nums.append([at + Vector3(0, 0.1, 0), str(maxi(1, int(x))), c, 0.0, big, key, x])

func _process(dt: float) -> void:
	if not is_instance_valid(m) or not is_instance_valid(f) or not f.is_inside_tree(): return
	t += dt; sting = maxf(0, sting - dt * 2.2); soothe = maxf(0, soothe - dt * 1.6); hitm = maxf(0, hitm - dt); kill_t = maxf(0, kill_t - dt); up_t = maxf(0, up_t - dt); run_t = maxf(0, run_t - dt); _teach(dt)
	for n in nums: n[3] += dt
	nums = nums.filter(func(n): return n[3] < 0.9)
	for h in hurts: h[1] += dt
	hurts = hurts.filter(func(h): return h[1] < 1.2)
	show_score = Input.is_action_pressed("score") or m.state == Match.BREAK
	var hunting := f.has("hunt")
	for o in m.fighters:
		if o.team != f.team and o.body.get_meta("x", false) != hunting: o.body.set_meta("x", hunting); o.body.set_see_through(hunting)
	queue_redraw()

func txt(at: Vector2, s: String, size: int, c: Color, align := 0, fnt: Font = null, shadow := true) -> void:   # align: 0 left, 1 centre, 2 right
	var ff := fnt if fnt else Look.bold
	var w := ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	at.x -= w * 0.5 * align
	if shadow:   # a soft dark edge all round: it reads on a white sleeve as well as on a night sky
		draw_string_outline(ff, at + Vector2(0, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, clampi(size / 5, 3, 7), Color(0.03, 0.04, 0.09, 0.5 * c.a))
		draw_string(ff, at + Vector2(1.5, 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.6 * c.a))
	draw_string(ff, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

static var cards := {}
func card(r: Rect2, bg: Color, edge := Color.TRANSPARENT, w := 2, round_ := 8) -> void: Hud.plate(self, r, bg, edge, w, round_)
static func plate(ci: CanvasItem, r: Rect2, bg: Color, edge := Color.TRANSPARENT, w := 2, round_ := 8) -> void:   # a rounded plate
	var k := [bg.to_rgba32(), edge.to_rgba32(), w, round_]
	if not cards.has(k):
		if cards.size() > 300: cards.clear()   # fading ones make many
		var b := StyleBoxFlat.new(); b.bg_color = bg; b.border_color = edge; b.set_border_width_all(w if edge.a > 0.0 else 0); b.set_corner_radius_all(round_); b.corner_detail = 5; cards[k] = b
	ci.draw_style_box(cards[k], r)
func slant(r: Rect2, c: Color, lean := 5.0) -> void:   # a leaning block, for health
	if r.size.x < 1.0 or r.size.y < 1.0: return
	draw_colored_polygon([r.position + Vector2(lean, 0), r.position + Vector2(r.size.x + lean, 0), r.end, r.position + Vector2(0, r.size.y)], c)

func side(team: int) -> Color: return Color(0.4, 0.7, 1.0) if team == f.team else Look.foe().lightened(0.12)

func _draw() -> void:
	if not is_instance_valid(m) or not is_instance_valid(f): return
	var again: bool = not f.alive and is_instance_valid(p.kill_cam) and p.kill_cam.visible
	if again: _replay(); _top(); _feed(); return
	if f.alive: _tint()
	_world()
	if f.alive: _aim(); _me()
	elif not show_help: _dead()
	if f.alive: _wind()
	_top(); _feed(); _cries()
	if f.alive: _notes(); _hurt()
	if m.state == Match.READY and m.mode != "range" and not show_help and not show_score: _opening()
	if hint and f.alive and not show_help and not show_score and kill_t <= 0.0 and not Fighter.HARM.any(func(n): return f.has(n)):   # lessons wait while there is something more pressing in that place
		var s: String = _lessons()[hint][0]; var w := Look.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 44
		var r := Rect2(size.x * 0.5 - w * 0.5, size.y * 0.76, w, 44)
		card(r, Color(0.06, 0.07, 0.11, 0.7), Color(Look.GOLD, 0.6), 2, 14); txt(Vector2(size.x * 0.5, r.position.y + 29), s, 21, Look.CREAM, 1)
	if tip_t > 0.0 and not show_help and not show_score:   # a word from the game itself
		tip_t -= get_process_delta_time(); var tw := Look.bold.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 40; var tr := Rect2(size.x * 0.5 - tw * 0.5, 128, tw, 36)
		card(tr, Color(0.06, 0.07, 0.11, 0.8), Color(Look.GOLD, 0.6), 2, 12); txt(Vector2(size.x * 0.5, tr.position.y + 24), tip, 18, Look.CREAM, 1)
	if Settings.rate: txt(Vector2(14, 24), "%d fps" % Engine.get_frames_per_second(), 16, Color(1, 1, 1, 0.8))
	_spoken()
	if p.wheel: _wheel()
	if show_help and not show_score and m.state != Match.OVER: _help()
	if show_score and m.state != Match.OVER: _scores(size * 0.5 - Vector2(520, 250))

var tip := ""
var tip_t := 0.0
func tell(s: String) -> void: tip = s; tip_t = 9.0

func _spot(at: Vector3) -> Vector2:   # INF when behind
	if p.cam.is_position_behind(at): return Vector2.INF
	return p.cam.unproject_position(at)

func _world() -> void:
	var cam := p.cam.global_position
	# the altar marker
	if m.mode != "range": _marker()
	_people(cam)
	_pings()

func _pings() -> void:
	for g in m.pings:
		if g.f.team != f.team: continue
		var foe: bool = g.foe != null and is_instance_valid(g.foe)
		var at: Vector3 = g.foe.get_global_transform_interpolated().origin + Vector3.UP * (g.foe.d.h + 1.0) if foe else g.at + Vector3.UP * 0.4
		var s := _spot(at)
		if s == Vector2.INF: continue
		s = s.clamp(Vector2(60, 110), size - Vector2(60, 160))
		var c := Color(1, 0.45, 0.35) if foe else Color(1, 0.88, 0.45); c.a = minf(1.0, g.t)
		var k := 1.0 + maxf(0.0, g.t - 4.6) * 3.0
		draw_colored_polygon(PackedVector2Array([s + Vector2(0, 0), s + Vector2(-9, -16) * k, s + Vector2(0, -26) * k, s + Vector2(9, -16) * k]), Color(0, 0, 0, 0.5 * c.a))
		draw_polyline(PackedVector2Array([s, s + Vector2(-9, -16) * k, s + Vector2(0, -26) * k, s + Vector2(9, -16) * k, s]), c, 3)
		txt(s + Vector2(0, -34), g.foe.d.name if foe else "%s: here" % (g.f.label if g.f != f else "You"), 15, c, 1)
		txt(s + Vector2(0, 18), "%d m" % int(f.global_position.distance_to(at)), 13, c, 1)

func _spoken() -> void:   # what friends say: over their heads, and as lines above my own portrait
	var y := size.y - 164.0
	for i in range(m.words.said.size() - 1, -1, -1):
		var x: Dictionary = m.words.said[i]; var o: Fighter = x.f
		if o.team != f.team: continue
		var s := Words.line(x); var c := Words.colour(x.what); var a := clampf(5.0 - x.t, 0.0, 1.0) * clampf(x.t * 8.0, 0.0, 1.0)
		if a <= 0.0: continue
		if not show_score:
			var who: String = "You" if o == f else o.label if o.human else o.d.name; var w := Look.bold.get_string_size(who, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			txt(Vector2(44, y), who, 17, Color(0.62, 0.84, 1.0, a)); txt(Vector2(54 + w, y), s, 17, Color(c, a)); y -= 25.0
		if o == f or not o.alive or x.t > 3.4: continue
		var q := _spot(o.get_global_transform_interpolated().origin + Vector3.UP * (o.d.h + 0.45))
		if q == Vector2.INF or not Rect2(Vector2(120, 130), size - Vector2(240, 300)).has_point(q): continue
		var b := clampf(3.4 - x.t, 0.0, 1.0) * minf(1.0, x.t * 8.0); var wide := Look.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 26.0; var pop := maxf(0.0, 1.0 - x.t * 7.0) * 8.0
		q.y -= 66.0 - pop; var r := Rect2(q - Vector2(wide * 0.5, 0), Vector2(wide, 30))
		draw_colored_polygon(PackedVector2Array([q + Vector2(-7, 29), q + Vector2(7, 29), q + Vector2(0, 38)]), Color(0.06, 0.07, 0.11, 0.82 * b))
		card(r, Color(0.06, 0.07, 0.11, snappedf(0.82 * b, 0.05)), Color(c, snappedf(0.8 * b, 0.05)), 2, 11); txt(q + Vector2(0, 21), s, 17, Color(c, b), 1, null, false)

func _wheel() -> void:
	var o := size * 0.5; var n := Words.ALL.size(); var on := p.word(); var step := TAU / n
	for i in n:
		var a := i * step - PI * 0.5; var k: String = Words.ALL[i]; var mine := k == on; var c := Words.colour(k); var pts := PackedVector2Array(); var far := 214.0 if mine else 204.0
		for j in 9: pts.append(o + Vector2.from_angle(a - step * 0.48 + step * 0.96 * j / 8.0) * far)
		for j in 9: pts.append(o + Vector2.from_angle(a + step * 0.46 - step * 0.92 * j / 8.0) * 78.0)
		draw_colored_polygon(pts, Color(c.darkened(0.45), 0.9) if mine else Color(0.06, 0.07, 0.11, 0.74))
		draw_arc(o, far, a - step * 0.48, a + step * 0.48, 12, Color(c, 0.95 if mine else 0.4), 4.0 if mine else 2.0, true)
		var at := o + Vector2.from_angle(a) * 146.0; var words := String(Words.SHORT[k]).split(" ")
		if k == "ult": words = ["Ultimate", "%d%%" % int(f.faith)]
		if words.size() > 2: words = [words[0], " ".join(words.slice(1))]
		for j in words.size(): txt(at + Vector2(0, 6 + (j - (words.size() - 1) * 0.5) * 20.0), words[j], 17, Color.WHITE if mine else Color(c, 0.92), 1)
	draw_circle(o + p.picked * 0.72, 5.0, Color(Look.GOLD, 0.95), true, -1.0, true)

func _marker() -> void:
	var a := m.altar_at() + Vector3.UP * 3.2
	var s := _spot(a)
	var edge := Rect2(Vector2(60, 110), size - Vector2(120, 260))
	if s == Vector2.INF or not edge.has_point(s):
		var v := (p.cam.global_transform.affine_inverse() * a)
		var d := Vector2(v.x, -v.y); if v.z > 0: d = d if absf(d.x) > 1 else Vector2(1, 0); d.y = absf(d.y)
		d = d.normalized(); s = size * 0.5 + Vector2(d.x * edge.size.x * 0.5, d.y * edge.size.y * 0.5)
	var c := side(m.owner_team) if m.owner_team >= 0 else (Look.CREAM if m.open else Look.DIM)
	_altar_icon(s, 15.0, c, 0.85)
	var dist := f.global_position.distance_to(m.altar_at())
	if dist > 8.0: txt(s + Vector2(0, 34), "%d m" % int(dist), 14, c, 1)

func _people(cam: Vector3) -> void:
	var near: Fighter = null; var best := 110.0   # only whoever you look at is named, so names never pile up
	for o in m.fighters:
		if o == f or not o.alive: continue
		var q := _spot(o.center())
		if q != Vector2.INF and q.distance_to(size * 0.5) < best: best = q.distance_to(size * 0.5); near = o
	for o in m.fighters:
		if o == f or not o.alive: continue
		var friend: bool = o.team == f.team
		var head: Vector3 = o.get_global_transform_interpolated().origin + Vector3.UP * (o.d.h + 0.45)
		if not friend and (o.has("hidden") or not (m.sees(cam, o.head_pos()) or m.sees(cam, o.center()) or f.has("hunt"))): continue
		var q := _spot(head)
		if q == Vector2.INF: continue
		var r := cam.distance_to(head)
		if not friend and r > 40.0 and not f.has("hunt"): continue
		var w := clampf(900.0 / maxf(r, 6.0), 34.0, 96.0)
		var aimed: bool = o == near
		if friend:
			var low: bool = o.hp / o.max_hp < 0.5
			if (f.d.role == "Support" and o.hp < o.max_hp) or aimed or low: _bar(q - Vector2(w * 0.5, 0), Vector2(w, 6), o, Color(0.45, 0.85, 1) if not low else Color(1, 0.75, 0.3))
			var tri := PackedVector2Array([q + Vector2(-6, -9), q + Vector2(6, -9), q + Vector2(0, -2)])
			if Rect2(Vector2.ZERO, size).grow(200).has_point(q): draw_colored_polygon(tri, Color(0.4, 0.75, 1, 0.9))
			if aimed: txt(q + Vector2(0, -14), o.d.name, 14, Color(0.75, 0.9, 1), 1)
			if r < 32.0: _signs(q + Vector2(0, -42 if aimed else -24), o, r)
		else:
			if aimed or o.hp < o.max_hp: _bar(q - Vector2(w * 0.5, 0), Vector2(w, 7), o, Look.foe())
			if aimed: txt(q + Vector2(0, -8), o.d.name, 14, Color(1, 0.75, 0.7), 1)
			_signs(q + Vector2(0, -36 if aimed else -16), o, r)
	for z in m.get_children():   # Persephone's way back
		if z is Zone and f.vars.get("seed") == z: var q := _spot(z.global_position + Vector3.UP); if q != Vector2.INF: txt(q, "Return  %.0f" % z.life, 14, Color(1, 0.55, 0.65), 1)
	for n in nums:
		var of = n[5][0] if n[5] is Array and n[5] else n[5]
		if is_instance_valid(of) and of is Fighter and of.alive: n[0] = of.get_global_transform_interpolated().origin + Vector3.UP * (of.d.h + 0.1)   # it stays with whoever it belongs to
		var q := _spot(n[0] + Vector3.UP * n[3] * 0.9)
		if q == Vector2.INF: continue
		var col: Color = n[2]; col.a = clampf((0.9 - n[3]) * 3.0, 0, 1)
		q.x += 58.0   # beside the head: never over the health bar or the crosshair
		txt(q, n[1], (26 if n[4] else 19) + int(roundf(9.0 * maxf(0.0, 1.0 - n[3] / 0.1))), col, 1)   # each new one jumps out, then settles

const HOLD := {"stone": Color(0.72, 0.74, 0.78), "stun": Color(1, 0.86, 0.35), "sleep": Color(0.62, 0.6, 1), "charm": Color(1, 0.5, 0.75), "lure": Color(1, 0.8, 0.3), "root": Color(0.5, 0.85, 0.45)}   # what takes the controls out of your hands
var held_most := {}
static var rim_: GradientTexture2D
var thin_: GradientTexture2D       # the same, only at the very edge: for what lasts long
func _rim(c: Color, thin := false) -> void:   # colour creeping in from the edges of the view
	if thin:
		if thin_ == null:
			thin_ = GradientTexture2D.new(); thin_.width = 160; thin_.height = 90; thin_.fill = GradientTexture2D.FILL_RADIAL; thin_.fill_from = Vector2(0.5, 0.5); thin_.fill_to = Vector2(1.16, 0.5)
			var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color.WHITE); g.set_offset(0, 0.74); g.set_offset(1, 1.0); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC; thin_.gradient = g
		draw_texture_rect(thin_, Rect2(Vector2.ZERO, size), false, c); return
	if rim_ == null:
		rim_ = GradientTexture2D.new(); rim_.width = 160; rim_.height = 90; rim_.fill = GradientTexture2D.FILL_RADIAL; rim_.fill_from = Vector2(0.5, 0.5); rim_.fill_to = Vector2(1.12, 0.5)
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color.WHITE); g.set_offset(0, 0.55); g.set_offset(1, 1.0); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC; rim_.gradient = g
	draw_texture_rect(rim_, Rect2(Vector2.ZERO, size), false, c)
func _held(c: Vector2, y: float) -> float:   # stunned, asleep and so on: large, with a ring that runs out, so you know at once why nothing answers
	var shown := false
	for n: String in HOLD:
		if not f.has(n): held_most.erase(n); continue
		var left: float = f.st[n][0]; held_most[n] = maxf(held_most.get(n, 0.0), left)
		if shown: continue
		shown = true; var tone: Color = HOLD[n]; _rim(Color(tone, (0.25 if n == "root" else 0.42) * clampf(left * 4.0, 0.0, 1.0)))
		var say: String = ST[n]; var wide: float = Look.bold.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x; var o := c + Vector2(-wide * 0.5 - 14, y + 62)
		card(Rect2(o + Vector2(-32, -30), Vector2(wide + 96, 60)), Color(0.06, 0.06, 0.12, 0.8), Color.TRANSPARENT, 0, 30)
		draw_arc(o, 24, 0, TAU, 40, Color(tone, 0.22), 5, true); draw_arc(o, 24, -PI * 0.5, -PI * 0.5 + TAU * left / maxf(held_most[n], 0.05), 40, tone, 5, true)
		Icons.one(self, "st_" + n, o, 13.0, tone); txt(o + Vector2(38, 10), say, 28, tone.lerp(Color.WHITE, 0.55))
	return y + 66.0 if shown else y

func _blot(at: Vector2, r: float, n: int, left: float) -> void:   # thrown ink: a ragged splash with a few loose drops, running down as it dries
	var c := Color(0.06, 0.05, 0.13, 0.86 * minf(1.0, left * 1.4)); var edge := PackedVector2Array(); var many := 120; var run := clampf(3.0 - left, 0.0, 3.0) * 16.0
	for i in many:
		var a := i * TAU / many; var spike := pow(absf(sin(a * 2.5 + n * 1.7)), 3.0) * 0.34 + pow(absf(sin(a * 4.0 + n * 2.9)), 4.0) * 0.26
		var p := Vector2(cos(a), sin(a)) * r * (0.72 + spike + 0.03 * sin(a * 9.0 + n))
		if sin(a) > 0.0: p.y += run * pow(sin(a), 3.0) * (0.5 + absf(sin(a * 7.0 + n)))
		edge.append(at + p)
	draw_colored_polygon(edge, c)
	for i in 5:
		var a := i * 1.31 + n * 2.1; draw_circle(at + Vector2(cos(a), sin(a)) * r * (1.35 + 0.35 * sin(i * 5.0 + n)), r * (0.07 + 0.05 * absf(sin(i * 3.0 + n))), c, true, -1.0, true)
	draw_circle(at + Vector2(-0.28, -0.3) * r, r * 0.13, Color(0.45, 0.42, 0.7, c.a * 0.35), true, -1.0, true)

const HURTS := ["stone", "stun", "sleep", "charm", "lure", "root", "wither", "rot", "burn", "ink", "slow"]
const HELPS := ["invuln", "immortal", "fury", "guard"]
func _signs(at: Vector2, o: Fighter, r: float) -> void:   # what someone is under, as at most three icons: violet hurts them, gold helps them
	var on: Array = HURTS.filter(func(n): return o.has(n)) + HELPS.filter(func(n): return o.has(n)); on = on.slice(0, 3)
	var s := clampf(170.0 / maxf(r, 8.0), 8.0, 13.0)
	for i in on.size():
		var c := at + Vector2((i - (on.size() - 1) * 0.5) * (s * 2.0 + 5.0), 0)
		card(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), Color(0.06, 0.07, 0.13, 0.8), Color.TRANSPARENT, 0, 6); Icons.one(self, "st_" + on[i], c, s - 2.5, Color(0.85, 0.66, 1) if on[i] in HURTS else Color(1, 0.86, 0.4))

func _bar(at: Vector2, sz: Vector2, o: Fighter, c: Color) -> void:
	draw_rect(Rect2(at - Vector2(1, 1), sz + Vector2(2, 2)), Color(0, 0, 0, 0.6))
	var full := maxf(o.max_hp, o.hp + o.ward)
	var w := sz.x * o.hp / full
	draw_rect(Rect2(at, Vector2(w, sz.y)), c)
	if o.ward > 0: draw_rect(Rect2(at + Vector2(w, 0), Vector2(sz.x * o.ward / full, sz.y)), Color(0.85, 0.75, 1))
	if o.has("rot"): draw_rect(Rect2(at + Vector2(0, sz.y - 2), Vector2(w, 2)), Color(0.6, 0.85, 0.3))

func _altar_icon(at: Vector2, r: float, c: Color, a := 1.0) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), Color(0.08, 0.09, 0.14, 0.75 * a))
	if m.take > 0.0 and m.taking >= 0:
		var h := r * 2.0 * m.take
		var pts := PackedVector2Array(); var y := r - h    # fill from the bottom
		if y > 0: pts = [at + Vector2(-(r - y), y), at + Vector2(r - y, y), at + Vector2(0, r)]
		else: pts = [at + Vector2(-(r + y), y), at + Vector2(r + y, y), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]
		if pts.size() > 2 and m.take > 0.03 and m.take < 0.97 and absf(y) > 0.5: draw_colored_polygon(pts, Color(side(m.taking), 0.85))
	draw_polyline(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0), at + Vector2(0, -r)]), Color(c, a), 2.5)
	# a small flame
	var k := r * 0.42
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -k * 1.2), at + Vector2(k * 0.8, k * 0.3), at + Vector2(k * 0.4, k), at + Vector2(-k * 0.4, k), at + Vector2(-k * 0.8, k * 0.3)]), Color(c if m.open else Color(0.4, 0.4, 0.4), a))

## The mark in the middle: each hero's own, or the one shape, size and colour picked in Options.
const RETICLES := ["Hero's own", "Cross", "Dot", "Ring", "Ring and dot"]
const RETICLE_COLS := [["White", Color.WHITE], ["Green", Color(0.35, 1.0, 0.45)], ["Yellow", Color(1.0, 0.92, 0.3)], ["Cyan", Color(0.35, 0.95, 1.0)], ["Pink", Color(1.0, 0.5, 0.95)]]
const WIDE := ["poseidon", "hun_batz", "polyphemus", "achilles", "horus", "set", "thor", "loki", "ne_zha", "xiuhtecuhtli"]
static func reticle(ci: CanvasItem, c: Vector2, hero: String, pulled := 0.0) -> void:
	var k := Settings.cross_size; var col := Color(RETICLE_COLS[Settings.cross_col][1], 0.95); var dk := Color(0, 0, 0, 0.55); var fine := maxf(1.5, 2.0 * k); var kind := Settings.cross
	var dot := func(r: float) -> void: ci.draw_circle(c, r + 1.0, dk, true, -1.0, true); ci.draw_circle(c, r, col, true, -1.0, true)
	var arm := func(v: Vector2, from: float, to: float, paint: Color) -> void: ci.draw_line(c + v * (from - 1), c + v * (to + 1), dk, fine + 2); ci.draw_line(c + v * from, c + v * to, paint, fine)
	var ring := func(r: float, from: float, to: float, paint: Color) -> void: ci.draw_arc(c, r, from, to, 28, dk, fine + 2, true); ci.draw_arc(c, r, from, to, 28, paint, fine, true)
	var gold := Color(1, 0.8, 0.3)
	if kind == 0 and hero in WIDE:
		var r := (11.0 if hero in ["hun_batz", "horus"] else 16.0) * k
		for i in 4: ring.call(r + 1, PI * 0.5 * i + PI * 0.25 - 0.45, PI * 0.5 * i + PI * 0.25 + 0.45, col)
		dot.call(1.6 * k)
	elif kind == 0 and hero == "atalanta":
		var gap := lerpf(16, 4, pulled) * k; dot.call(1.6 * k)
		for v in [Vector2.LEFT, Vector2.RIGHT]: arm.call(v, gap, gap + 9.0 * k, gold if pulled >= 1.0 else col)
	elif kind <= 1:
		for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: arm.call(v, 5.0 * k, 11.0 * k, col)
		if kind == 0: dot.call(1.2 * k)
	else:
		if kind != 2: ring.call(12.0 * k, 0.0, TAU, col)
		if kind != 3: dot.call(2.6 * k if kind == 2 else 1.7 * k)
	if kind > 0 and pulled > 0.05: ring.call(17.0 * k, -PI * 0.5, -PI * 0.5 + TAU * pulled, gold if pulled >= 1.0 else col)   # how far the bow is drawn

var had := 0; var had_who := ""; var filled := 0.0   # the shots left when last looked, and the moment after a reload
func _shots(c: Vector2) -> void:   # under the crosshair: a reload running, and the last few shots
	var most: int = f.d.fire.ammo; var few := maxi(2, int(most * 0.25)); var r := 25.0 * maxf(1.0, Settings.cross_size); var amber := Color(1.0, 0.74, 0.3); var dk := Color(0, 0, 0, 0.5)
	filled = maxf(0.0, filled - get_process_delta_time())
	if had_who != f.hero: had_who = f.hero; had = f.ammo; filled = 0.0
	if f.ammo < had and f.ammo <= few and most > 2 and f.reloading <= 0.0: Sfx.ui("chisel", -17.0, 0.75 + 0.5 * float(f.ammo) / few)   # a drier sound as it runs out
	elif f.ammo > had and had < most and f.alive: filled = 0.28
	had = f.ammo
	var from := PI * 0.8; var span := -PI * 0.6   # left to right along the bottom
	if f.reloading > 0.0:
		var u := clampf(1.0 - f.reloading / maxf(f.d.fire.get("reload", 1.0), 0.05), 0.0, 1.0)
		draw_arc(c, r, from, from + span, 28, dk, 6, true); draw_arc(c, r, from, from + span, 28, Color(1, 1, 1, 0.22), 3, true)
		if u > 0.02: draw_arc(c, r, from, from + span * u, 28, Color.WHITE, 3, true)
	elif filled > 0.0:
		var k := filled / 0.28; draw_arc(c, r + 5.0 * (1.0 - k), from, from + span, 28, Color(1.0, 0.93, 0.65, k), 4, true)
	elif f.ammo <= few and most > 2:
		for i in f.ammo:
			var a := PI * 0.5 - (i - (f.ammo - 1) * 0.5) * minf(0.24, 1.9 / f.ammo); draw_circle(c + Vector2(cos(a), sin(a)) * r, 3.6, dk, true, -1.0, true); draw_circle(c + Vector2(cos(a), sin(a)) * r, 2.4, amber, true, -1.0, true)

var guard_on := 0.0
func _aim() -> void:
	var c := size * 0.5; var dk := Color(0, 0, 0, 0.55)
	Hud.reticle(self, c, f.hero, f.draw)
	if f.d.fire.has("ammo"): _shots(c)
	if hitm > 0.0:
		var hc: Color = [Color.WHITE, Color(1, 0.35, 0.2), Color(0.65, 0.65, 0.7), Color(1, 0.22, 0.2)][hit_kind]; var on := hitm / hit_len; hc.a = minf(1.0, on * 1.8)
		var snap := pow(maxf(0.0, (on - 0.7) / 0.3), 2.0); var g := 8.0 + 9.0 * snap; var arm_: float = 7.0 + 5.0 * hit_hard + 3.0 * snap + [0, 2, 0, 5][hit_kind]; var thick := 4.0 if hit_kind == 3 else 3.0 if hit_kind == 1 else 2.5   # it starts wide and snaps in
		for v in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var d := (v as Vector2).normalized(); draw_line(c + d * (g - 1.0), c + d * (g + arm_ + 1.0), Color(0.03, 0.04, 0.09, 0.6 * hc.a), thick + 2.5, true); draw_line(c + d * g, c + d * (g + arm_), hc, thick, true)
	if above > 0.0:   # two chevrons pointing down
		above -= get_process_delta_time()
		for i in 2: draw_polyline([c + Vector2(-9, 22 + i * 7), c + Vector2(0, 28 + i * 7), c + Vector2(9, 22 + i * 7)], Color(1, 0.86, 0.4, clampf(above / 0.25, 0, 1)), 3)
	if kill_t > 0.0: _with(c + Vector2(0, 96), kill_how, kill_name, 22 + int(roundf(14.0 * pow(maxf(0.0, (kill_t - 1.65) / 0.15), 2.0))), Color(1, 0.5, 0.4, minf(1, kill_t * 2)))
	if up_t > 0.0 and is_instance_valid(up_by): _with(c + Vector2(0, -110), up_how, up_by.d.name, 26, Color(RISE, minf(1, up_t * 2)))
	if kill_t > 0.0 and run > 1: txt(c + Vector2(0, 128), ["Two", "Three", "Four", "All five"][mini(run, 5) - 2] + " in a row!", 28, Color(1, 0.85, 0.4, minf(1, kill_t * 2)), 1)
	if (f.d.has("fly") or f.has("float") and f.st.float[0] < 9.0) and not f.grounded:   # how much flight is left in the wings
		var k: float = clampf(f.vars.get("climb", 0.0) / f.stamina() if not f.has("float") else f.st.float[0] / 3.0, 0.0, 1.0)
		draw_rect(Rect2(c + Vector2(-35, 44), Vector2(70, 5)), dk); draw_rect(Rect2(c + Vector2(-35, 44), Vector2(70 * k, 5)), f.d.color)
	if f.d.alt.has("block"):
		var w := 90.0; var k: float = f.vars.get("shield", 0.0) / f.d.alt.block; var broke: bool = f.vars.get("broken", 0.0) > 0.0
		guard_on = move_toward(guard_on, 1.0 if k < 0.995 or broke or f.vars.get("blocking", false) else 0.0, get_process_delta_time() * 5.0)   # a whole shield, lowered, says nothing
		if guard_on > 0.01: draw_rect(Rect2(c + Vector2(-w * 0.5, 44), Vector2(w, 5)), Color(dk, dk.a * guard_on)); draw_rect(Rect2(c + Vector2(-w * 0.5, 44), Vector2(w * k, 5)), Color(Color(0.8, 0.3, 0.2) if broke else Color(1, 0.8, 0.45), guard_on))
	var y := 70.0 + (0.0 if kill_t <= 0.0 else 80.0 if run > 1 else 48.0)   # below the name of whoever I just felled
	y = _held(c, y)
	for n in ST:
		if n in HOLD or not f.has(n) or (f.st[n][0] <= 0.7 and not n in Fighter.HARM): continue
		var say: String = ST[n]
		if n == "hunt": say = {"camazotz": "Echoes", "horus": "Eye of Horus"}.get(f.hero, say)
		elif n == "invuln" and f.hero != "achilles": say = "Untouched"
		if f.st[n][0] > 0.7: say += "  %.1f" % f.st[n][0]
		var tone := Color(0.85, 0.66, 1) if n in Fighter.HARM else Color(1, 0.86, 0.4)
		var wide: float = Look.bold.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x; card(Rect2(c + Vector2(-wide * 0.5 - 18, y + 42), Vector2(wide + 32, 23)), Color(0.06, 0.06, 0.12, 0.6), Color.TRANSPARENT, 0, 11); var known := Icons.ART.has("st_" + n)
		if known: Icons.one(self, "st_" + n, c + Vector2(-wide * 0.5 - 1, y + 54), 9.0, tone)   # the same icons as over everyone's head
		txt(c + Vector2(12 if known else 0, y + 60), say, 17, tone.lerp(Color.WHITE, 0.35), 1); y += 27
	if f.has("ink"):
		var left: float = f.st.ink[0]
		for i in 7:
			var a := i * TAU / 7.0 + 0.4; _blot(size * Vector2(0.5 + cos(a) * 0.43, 0.5 + sin(a) * 0.42), 50.0 + 26.0 * sin(i * 7.0), i, left)

func _me() -> void:
	var o := Vector2(44, size.y - 50)
	# face and health
	card(Rect2(o + Vector2(-4, -82), Vector2(84, 84)), Color(f.d.color.darkened(0.5), 0.92), f.d.color.lightened(0.2), 3, 16)
	if Look.faces.has(f.hero): draw_texture_rect(Look.faces[f.hero], Rect2(o + Vector2(0, -78), Vector2(76, 76)), false)
	var full := maxf(f.max_hp, f.hp + f.ward); var w := 300.0; var n := ceili(full / 25.0); var bw := w / n
	var weak := f.hp / f.max_hp < 0.35
	slant(Rect2(o + Vector2(84, -29), Vector2(w + 6, 28)), Color(0.04, 0.05, 0.1, 0.5))
	for i in n:
		var r := Rect2(o + Vector2(88 + i * bw, -26), Vector2(bw - 2, 22))
		slant(r, Color(0.04, 0.05, 0.1, 0.6))
		var k := clampf((f.hp - i * 25.0) / 25.0, 0, 1)
		if k > 0: slant(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), Color(1, 0.4, 0.32) if weak else Color(0.95, 0.96, 0.98))
		var u := clampf((f.hp + f.ward - i * 25.0) / 25.0, 0, 1)
		if u > k: slant(Rect2(r.position + Vector2(r.size.x * k, 0), Vector2(r.size.x * (u - k), r.size.y)), Color(0.78, 0.65, 1))
	txt(o + Vector2(88, -36), str(ceili(f.hp + f.ward)), 34, Color(1, 0.55, 0.45) if weak else Color.WHITE)
	txt(o + Vector2(88 + Look.bold.get_string_size(str(ceili(f.hp + f.ward)), 0, -1, 34).x + 6, -36), "/ %d" % f.max_hp, 18, Look.DIM)
	# ultimate
	var c := Vector2(size.x * 0.5, size.y - 74)
	var full_f := f.faith >= 100.0
	draw_circle(c, 38, Color(0.08, 0.09, 0.14, 0.8))
	draw_arc(c, 36, -PI * 0.5, -PI * 0.5 + TAU * f.faith / 100.0, 48, f.d.color if not full_f else Color(1, 0.88, 0.45), 6)
	if full_f:
		draw_circle(c, 29 + sin(t * 6) * 2, Color(f.d.color, 0.35)); txt(c + Vector2(0, 10), Settings.key_name("q"), 28, Color(1, 0.94, 0.7), 1)
		txt(c + Vector2(0, -48), f.d.q.name, 16, Color(1, 0.9, 0.6), 1)
	else: txt(c + Vector2(0, 8), "%d" % int(f.faith), 24, Look.CREAM, 1)
	# abilities and ammo
	var x := size.x - 50.0
	if f.d.fire.has("ammo"):
		var s := "%d" % (f.ammo if f.reloading <= 0.0 else int(f.d.fire.ammo * clampf(1.0 - f.reloading / maxf(f.d.fire.get("reload", 1.0), 0.05), 0.0, 1.0)))
		txt(Vector2(x, size.y - 58), "/%d" % f.d.fire.ammo, 20, Look.DIM, 2); txt(Vector2(x - 42, size.y - 58), s, 42, Color(1, 1, 1, 0.55) if f.reloading > 0.0 else Color(1, 0.74, 0.3) if f.ammo <= f.d.fire.ammo * 0.25 else Color.WHITE, 2)
	x -= 118
	for slot in ["alt", "e", "shift"]:
		var a: Dictionary = f.d[slot]; var r := Rect2(Vector2(x - 58, size.y - 112), Vector2(58, 58))
		var cd: float = f.cds[slot]; var on := cd <= 0.0
		if a.has("block"): on = f.vars.get("broken", 0.0) <= 0.0; cd = f.vars.get("broken", 0.0)
		var again := Kits.again(f, slot)
		card(r, Color(0.1, 0.12, 0.2, 0.85) if not on else Color(f.d.color.darkened(0.45), 0.92), Color(1, 0.6, 0.7) if again else (f.d.color.lightened(0.2) if on else Color(0.4, 0.42, 0.5, 0.6)), 3 if on or again else 2, 14)
		if not on and not again: var k := clampf(1.0 - cd / maxf(a.cd, 0.5), 0, 1); draw_arc(r.get_center(), 24, -PI * 0.5, -PI * 0.5 + TAU * k, 40, Color(f.d.color.lightened(0.3), 0.85), 4, true)
		Icons.draw(self, f.hero, slot, r.get_center(), 21, Color.WHITE if on or again else Color(0.55, 0.55, 0.6))
		if not on and not again: txt(r.get_center() + Vector2(0, 9), "%d" % ceili(cd), 26, Color.WHITE, 1)
		txt(r.get_center() + Vector2(0, 50), Settings.key_name(slot), 14, Look.CREAM, 1)
		x -= 72
	if m.mode != "range" and m.arena.in_spawn(f.global_position, f.team): txt(Vector2(size.x * 0.5, size.y - 142), "%s  Change hero      %s  Abilities" % [Settings.key_name("swap"), Settings.key_name("help")], 17, Look.CREAM, 1)

func _meter() -> void:   # the training ground: keys, and how hard I am hitting
	var key := func(a: String) -> String: return Settings.key_name(a)
	txt(Vector2(size.x * 0.5, 44), "%s  Training menu      %s  Fill ultimate      %s  Change hero      %s  Abilities" % [key.call("drill"), key.call("fill"), key.call("swap"), key.call("help")], 18, Look.CREAM, 1)
	var on := []
	for x in [["ult", "ultimate always ready"], ["cool", "no cooldowns"], ["ammo", "endless ammo"], ["tough", "dummies never fall"], ["slow", "slow motion"]]: if m.drill[x[0]]: on.append(x[1])
	if on: txt(Vector2(size.x * 0.5, 70), ", ".join(on), 15, Look.GOLD, 1)
	var sum := 0.0; var crits := 0
	for h in m.struck: sum += h[1]; crits += int(h[2])
	var heal := 0.0
	for h in m.mended: heal += h[1]
	var o := Vector2(size.x - 262, 96)
	card(Rect2(o, Vector2(232, 177)), Color(0.06, 0.07, 0.11, 0.8), Color(0.42, 0.4, 0.34), 2)
	var hit := m.last_hit
	var rows := [["Damage a second", "%d" % (sum / 5.0)], ["Healing a second", "%d" % (heal / 5.0)], ["Critical hits", "%d%%" % (100.0 * crits / m.struck.size()) if m.struck else "-"], ["Last hit", ("%d at %d m" % [hit.x, hit.m]) if hit else "-"], ["Aiming at", _aimed_m()], ["Your speed", "%.1f m/s" % Vector2(f.velocity.x, f.velocity.z).length()]]
	for i in rows.size():
		txt(o + Vector2(14, 28 + i * 27), rows[i][0], 15, Look.CREAM, 0, Look.font); txt(o + Vector2(218, 28 + i * 27), rows[i][1], 17, Color.WHITE, 2)

func _aimed_m() -> String: return "%d m" % int(f.head_pos().distance_to(f.cmd.aim_at)) if f.head_pos().distance_to(f.cmd.aim_at) < 85.0 else "-"

func _top() -> void:
	if m.mode == "range": _meter(); return
	var c := Vector2(size.x * 0.5, 54)
	_altar_icon(c, 30, side(m.owner_team) if m.owner_team >= 0 else Look.CREAM)
	for s in [-1, 1]:
		var team: int = f.team if s < 0 else 1 - f.team
		var col := side(team); var w := 200.0
		var r := Rect2(Vector2(c.x + (42 if s > 0 else -42 - w), 42), Vector2(w, 20))
		card(r.grow(3), Color(0.05, 0.06, 0.12, 0.75), Color.TRANSPARENT, 0, 12)
		var k: float = m.score[team] / 100.0
		if k > 0.02: card(Rect2(r.position + Vector2(0 if s > 0 else w * (1 - k), 0), Vector2(w * k, 20)), col, Color.TRANSPARENT, 0, 9)
		txt(Vector2(c.x + s * (54 + w), 60), "%d%%" % int(m.score[team]), 22, col, 0 if s > 0 else 2)
		for i in m.rules.goal:
			var q := Vector2(c.x + s * (52 + i * 22), 76); var on: bool = i < m.wins[team]
			var d := PackedVector2Array([q + Vector2(0, -7), q + Vector2(7, 0), q + Vector2(0, 7), q + Vector2(-7, 0)])
			draw_colored_polygon(d, col if on else Color(0.05, 0.06, 0.1, 0.8)); d.append(d[0]); draw_polyline(d, col, 1.5)
		var i := 0
		for o in m.fighters:
			if o.team != team: continue
			var b := Rect2(Vector2(c.x + s * (330 + i * 46) - 20, 34), Vector2(40, 40))
			card(b.grow(1), Color(o.d.color.darkened(0.55) if o.alive else Color(0.08, 0.09, 0.14), 0.85), col if o.alive else Color(0.3, 0.3, 0.3), 2, 9)
			if Look.faces.has(o.hero): draw_texture_rect(Look.faces[o.hero], b, false, Color.WHITE if o.alive else Color(0.3, 0.3, 0.3, 0.8))
			if not o.alive: txt(b.get_center() + Vector2(0, 7), "%d" % ceili(o.respawn_in), 20, Color.WHITE, 1)
			elif team == f.team and o.faith >= 100.0: draw_circle(b.position + Vector2(20, 44), 4, Color(1, 0.88, 0.45))
			i += 1
	var s := ""
	var siege := m.mode == "siege"; var ours := siege and m.attack == f.team
	if siege and m.state == Match.READY: s = ("Attack %s in %d" if ours else "Defend %s in %d") % [m.arena.point_name(m.point).replace("The ", "the "), ceili(m.rules.ready - m.clock)]
	elif siege and m.state == Match.BREAK: s = "The sides change places"
	elif m.state == Match.READY: s = "Gates open in %d" % ceili(m.rules.ready - m.clock)
	elif not m.open and m.state == Match.PLAY: s = "%s lights in %d" % [m.arena.point_name(m.point), ceili(m.unlock)]
	elif m.overtime: s = "Overtime"
	elif m.busy == 2: s = "Contested"
	elif m.busy >= 0: s = "Taking the altar" if m.busy == f.team else "They are taking the altar"
	elif siege and m.open: s = ("Attack %s" if ours else "Defend %s") % m.arena.point_name(m.point).replace("The ", "the ")
	if siege and m.open and not m.overtime: var left := ceili(m.unlock); txt(Vector2(c.x, 146), "%d:%02d" % [left / 60, left % 60], 24, Color(1, 0.6, 0.4) if left <= 30 else Look.CREAM, 1)
	if s and cries.any(func(n): return is_instance_valid(n[0]) and n[0] == f and t - n[1] < 1.7): s = ""   # the name of my ultimate stands here for a moment
	if s: txt(Vector2(c.x, 118), s, 22, Color(1, 0.8, 0.35) if m.overtime or m.busy == 2 else Look.CREAM, 1)
	if m.overtime:
		draw_rect(Rect2(c.x - 100, 126, 200, 5), Color(0, 0, 0, 0.6)); draw_rect(Rect2(c.x - 100, 126, 200 * m.fuse / Match.FUSE, 5), Color(1, 0.7, 0.25))

func _tell(by, to, how: String, up: bool) -> void:
	feed.push_front({"by": by, "to": to, "how": how, "up": up, "t": t}); if feed.size() > 5: feed.pop_back()

func _with(at: Vector2, how: String, s: String, big: int, c: Color) -> void:   # an ability's icon and a name, centred
	var w := Look.bold.get_string_size(s, 0, -1, big).x; var r := big * 0.7
	var x := at.x - (w + r * 2.0 + 10.0) * 0.5
	Icons.how(self, how, Vector2(x + r + 1.5, at.y - big * 0.35 + 2), r, Color(0, 0, 0, 0.7 * c.a))
	Icons.how(self, how, Vector2(x + r, at.y - big * 0.35), r, c)
	txt(Vector2(x + r * 2.0 + 10.0, at.y), s, big, c)

func _blow(at: Vector2, r: float) -> void:   # the ability I fell to, in a frame
	var k = p.killer
	var c: Color = k.d.color if is_instance_valid(k) else Look.DIM
	var b := Rect2(at - Vector2(r, r) * 1.4, Vector2(r, r) * 2.8)
	card(b, Color(c.darkened(0.65), 0.92), c, 3); Icons.how(self, fell_how, at, r, Color.WHITE)

func _feed() -> void:   # who, with what, to whom
	var y := 120.0 if m.mode != "range" else 304.0
	for e in feed:
		var a := clampf(7.0 - (t - e.t), 0, 1)
		if a <= 0.0 or not is_instance_valid(e.to): continue
		var by: Fighter = e.by if is_instance_valid(e.by) else null
		var x := size.x - 30.0
		var w := Look.bold.get_string_size(e.to.d.name, 0, -1, 17).x
		var kw := Look.bold.get_string_size(by.d.name, 0, -1, 17).x if by else -10.0
		var r := Rect2(x - w - kw - 72, y - 24, w + kw + 82, 34); var mine: bool = by == f or e.to == f
		var tint: Color = RISE if e.up else Color(1, 0.93, 0.8)
		card(r, Color(0.06, 0.07, 0.13, snappedf((0.85 if mine else 0.55) * a, 0.05)), Color(tint if e.up else Color(1, 0.9, 0.6), snappedf(a, 0.1)) if by == f or (e.up and e.to == f) else Color.TRANSPARENT, 2, 8)
		txt(Vector2(x, y), e.to.d.name, 17, Color(side(e.to.team), a), 2)
		Icons.how(self, e.how, Vector2(x - w - 26, y - 7), 13, Color(tint, a))
		if by: txt(Vector2(x - w - 52, y), by.d.name, 17, Color(side(by.team), a), 2)
		y += 39

func _cries() -> void:   # an ultimate is announced: your own large in the middle, everyone else's as a banner
	var y := 176.0 if f.alive or f.time_dead > 3.0 else size.y * 0.30 + 66.0   # below how I fell
	for n in cries:
		var who = n[0]; var age: float = t - n[1]
		if not is_instance_valid(who): continue
		if who == f:
			if age > 1.7 or not f.alive: continue
			var land := clampf(age / 0.16, 0, 1); var a := clampf((1.7 - age) / 0.4, 0, 1); var tint: Color = f.d.color.lightened(0.25)
			var w := Look.bold.get_string_size(n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x; var c := Vector2(size.x * 0.5, 128); var r := lerpf(90.0, 27.0, land * land)   # up under the score, so it never hides what I aim at
			var half := (w * 0.5 + 58.0) * clampf(age / 0.22, 0, 1)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-half - 14, 22), c + Vector2(half, 22), c + Vector2(half + 14, -22), c + Vector2(-half, -22)]), Color(0.05, 0.05, 0.09, 0.7 * a))
			draw_line(c + Vector2(-half - 14, 23), c + Vector2(half, 23), Color(tint, a), 3.0)
			var ic := c + Vector2(-w * 0.5 - 14, 0); Icons.draw(self, n[3], "q", ic + Vector2(2, 2), r, Color(0, 0, 0, 0.6 * a * land)); Icons.draw(self, n[3], "q", ic, r, Color(tint, a * land))
			if age > 0.1: txt(c + Vector2(22, 11), n[2], 32, Color(1, 0.96, 0.86, a), 1)
			continue
		if age > 2.8: continue
		var foe: bool = who.team != f.team; var a := clampf((2.8 - age) / 0.4, 0, 1); var tint := side(who.team).lightened(0.1); var size_ := 27 if foe else 21
		var words := "%s   %s" % [Heroes.DATA[n[3]].name, n[2]]; var w := Look.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
		var h := 46.0 if foe else 34.0; var x := size.x * 0.5 + lerpf(60.0, 0.0, clampf(age / 0.15, 0, 1))
		card(Rect2(x - w * 0.5 - h - 12, y, w + h + 34, h), Color(0.06, 0.05, 0.12, snappedf(0.8 * a, 0.05)), Color(tint, snappedf(a, 0.1)), 2, 12)
		Icons.draw(self, n[3], "q", Vector2(x - w * 0.5 - h * 0.5, y + h * 0.5), h * 0.36, Color(tint, a)); txt(Vector2(x + 10, y + h * 0.5 + size_ * 0.36), words, size_, Color(tint.lightened(0.35), a), 1)
		y += h + 6
	var left: float = f.vars.get("ult_t", 0.0)
	if left <= 0.05 or not f.alive: ult_most = 0.0; return
	ult_most = maxf(ult_most, left)
	var e: Color = f.d.color if absf(wrapf(f.d.color.h + 0.02, -0.5, 0.5)) > 0.055 or f.d.color.s < 0.35 else Color(1.0, 0.76, 0.28); var k := 0.42 + 0.06 * sin(t * 5.0)   # a glow at the edges of the view for as long as it runs; never red, which means being hurt
	_rim(Color(e, k), true)
	if ult_most > 1.5:
		var o := Vector2(size.x * 0.5, size.y - 74); draw_circle(o, 38, Color(0.08, 0.09, 0.14, 0.9)); draw_arc(o, 36, -PI * 0.5, -PI * 0.5 + TAU * left / ult_most, 48, e.lightened(0.3), 8); txt(o + Vector2(0, 9), str(ceili(left)), 28, Look.CREAM, 1)

var told := -1
func _opening() -> void:   # where you are and what you came for, then the last seconds before the gates
	var x := size.x * 0.5; var y := size.y * 0.25; var left: float = m.rules.ready - m.clock
	var a := smoothstep(0.2, 0.8, m.clock) * smoothstep(5.0, 4.3, m.clock)
	if a > 0.0:
		var mine := m.attack == f.team; var turn := "" if m.mode == "siege" or m.round_no == 0 else "Round %d.  " % (m.round_no + 1)
		var todo: String = ("You attack. Take both altars before the time runs out" if mine else "You defend. Keep them off the altars") if m.mode == "siege" else turn + m.rules.text
		var wide := 330.0 * (1.0 - pow(1.0 - clampf(m.clock / 1.4, 0.0, 1.0), 3.0))
		txt(Vector2(x, y - 58), m.rules.name, 24, Color(Look.CREAM, a), 1)
		txt(Vector2(x, y + 12), m.arena.info.name, 72, Color(Look.GOLD.lightened(0.15), a), 1, Look.title_font)
		for s in [-1, 1]: draw_colored_polygon(PackedVector2Array([Vector2(x, y + 31), Vector2(x + s * wide, y + 32.5), Vector2(x, y + 34)]), Color(Look.GOLD, 0.8 * a))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 7, y + 32), Vector2(x, y + 25), Vector2(x + 7, y + 32), Vector2(x, y + 39)]), Color(Look.GOLD, a))
		txt(Vector2(x, y + 70), todo, 24, Color((Look.CREAM if m.mode != "siege" else m_col(mine)), a), 1)
	elif left < 5.0 and left > 0.0:
		var n := ceili(left); var part := n - left
		if n != told: Sfx.ui("tick", -4.0, 1.0 + (5 - n) * 0.06)
		txt(Vector2(x, y + 26 + 22 * (1.0 - minf(part * 6.0, 1.0))), str(n), 84 + int(40 * pow(1.0 - minf(part * 4.0, 1.0), 2.0)), Color(Look.GOLD.lightened(0.2), 1.0 - 0.7 * part * part), 1, Look.title_font)
		told = n
func m_col(mine: bool) -> Color: return Color(1.0, 0.78, 0.5) if mine else Color(0.62, 0.84, 1.0)

func _notes() -> void:
	var y := 200.0 + 48.0 * cries.filter(func(n): return is_instance_valid(n[0]) and n[0] != f and t - n[1] < 2.8).size()
	if cries.any(func(n): return is_instance_valid(n[0]) and n[0] == f and t - n[1] < 1.7): y = maxf(y, 206.0)   # below the name of my own ultimate
	for n in notes:
		var a := clampf(4.0 - (t - n[2]), 0, 1)
		if a <= 0.0: continue
		txt(Vector2(size.x * 0.5, y), n[0], 24, Color(side(n[1]).lightened(0.25) if n[1] >= 0 else Look.CREAM, a), 1); y += 32

func _wind() -> void:   # streaks at the edge of the view when I move faster than I can run. The middle stays clear
	var now := f.fast(); gust = lerpf(gust, now, 1.0 - exp(-get_process_delta_time() * (24.0 if now > gust else 7.0)))
	if gust < 0.06 or not Settings.shake: return
	var c := size * 0.5; var v := f.velocity; var ahead := _spot(p.cam.global_position + v.normalized() * 20.0) if v.length() > 1.0 else c
	if ahead != Vector2.INF: c = c.lerp(ahead.clamp(size * 0.25, size * 0.75), 0.6)
	var dye: Color = f.d.color.lerp(Color.WHITE, 0.45); var dashing := clampf((gust - 0.35) * 2.0, 0.0, 1.0)   # in the fighter's own colour, wedges that widen towards you
	for i in 30:
		var a := i * 2.399; var u := fposmod(i * 0.37 + t * (1.6 + 0.6 * (i % 3)), 1.0); var d := Vector2(cos(a), sin(a)); var side_ := d.orthogonal().normalized()
		var edge := 1.0 / maxf(absf(d.x) / (size.x * 0.5), absf(d.y) / (size.y * 0.5)); var from := c + d * edge * (1.0 - (0.14 + 0.16 * gust) * (1.35 - u) - 0.04 * (i % 4)); var to := from + d * edge * (0.12 + 0.22 * u) * (0.6 + gust); var w := (2.0 + 4.0 * u) * (0.7 + 0.9 * dashing); var see := clampf(gust * 1.3, 0.0, 1.0) * sin(u * PI)
		var col := Color(Color.WHITE.lerp(dye, 0.35 + 0.65 * dashing) if i % 3 else Color.WHITE, 0.75 * see)
		draw_polygon(PackedVector2Array([from, to + side_ * w, to - side_ * w]), PackedColorArray([Color(col, 0.0), col, col]))

const MOOD := {"hidden": Color(0.10, 0.08, 0.24, 0.85), "invuln": Color(0.45, 0.95, 0.85, 0.5), "immortal": Color(1.0, 0.86, 0.45, 0.5), "hunt": Color(1.0, 0.62, 0.25, 0.4), "sun": Color(1.0, 0.8, 0.35, 0.4), "fury": Color(1.0, 0.72, 0.38, 0.4)}   # what I have on me, told by the edge of the view for as long as it lasts
var mood := Color(0, 0, 0, 0)
var ward_was := 0.0
var glint := 0.0
func _tint() -> void:   # the edges of the view: red for a blow, green for a friend's healing, a slow red beat when I am nearly gone. Under everything else on the screen
	if soothe > 0.0 and sting < 0.3: _rim(Color(0.35, 1.0, 0.5, soothe * 0.24))
	var to := Color(mood, 0.0)
	if f.alive and f.vars.get("ult_t", 0.0) <= 0.05:   # an ultimate has its own glow
		for n: String in MOOD:
			if f.has(n): to = MOOD[n]; to.a *= clampf(f.st[n][0] * 2.5, 0.0, 1.0); break
	if mood.a < 0.02: mood = Color(to, mood.a)
	mood = mood.lerp(to, 1.0 - exp(-get_process_delta_time() * 9.0))
	if mood.a > 0.02: _rim(Color(mood, mood.a * (0.94 + 0.06 * sin(t * 3.0))), true)
	var over := f.ward   # a shield just gained glints once round the edge
	if over > ward_was + 20.0: glint = 1.0
	ward_was = over; glint = maxf(0.0, glint - get_process_delta_time() * 2.2)
	if glint > 0.0 and f.alive: _rim(Color(0.72, 0.6, 1.0, glint * 0.55), true)
	if sting > 0.0: _rim(Color(0.95, 0.1, 0.08, sting * 0.34))
	var weak := 1.0 - f.hp / f.max_hp
	if f.alive and weak > 0.6:
		var k := (weak - 0.6) * 1.6 * (0.8 + 0.2 * sin(t * 6))
		_rim(Color(0.85, 0.08, 0.06, k * 0.7))

func _struck(x: float, from: Vector3, _crit: bool) -> void:   # blows from one side are one mark that grows, not six on top of each other
	sting = minf(1.0, sting + clampf(x / 90.0, 0.08, 0.7))
	for h in hurts:
		if h[1] < 0.8 and (h[0] - f.global_position).normalized().dot((from - f.global_position).normalized()) > 0.93: h[0] = from; h[1] = 0.0; h[2] = minf(1.0, h[2] + x / 120.0); return
	hurts.append([from, 0.0, clampf(x / 120.0, 0.1, 1.0)]); if hurts.size() > 6: hurts.pop_front()

func _hurt() -> void:
	var c := size * 0.5
	for h in hurts:
		var v: Vector3 = (h[0] - f.global_position) * Vector3(1, 0, 1)
		if v.length() < 0.2: continue
		var a := atan2(v.x, -v.z) + p.yaw - PI * 0.5
		var fade := clampf((1.2 - h[1]) * 1.6, 0.0, 1.0); var kick := 14.0 * pow(maxf(0.0, 1.0 - h[1] / 0.12), 2.0)
		for layer in 2: _crescent(c, 150.0 + kick, a, 0.2 + 0.13 * h[2] + 0.012 * (1 - layer), 7.0 + 9.0 * h[2] + 4.0 * (1 - layer), Color(0.1, 0.0, 0.02, 0.45 * fade) if layer == 0 else Color(1, 0.24, 0.2, 0.92 * fade))

func _crescent(c: Vector2, r: float, a: float, half: float, thick: float, col: Color) -> void:   # a sliver of a ring, thickest in the middle and pointed at both ends
	var pts := PackedVector2Array(); const N := 14
	for i in N + 1: var u := float(i) / N; pts.append(c + Vector2.from_angle(a + lerpf(-half, half, u)) * (r + thick * 0.5 * sin(u * PI)))
	for i in range(N - 1, 0, -1): var u := float(i) / N; pts.append(c + Vector2.from_angle(a + lerpf(-half, half, u)) * (r - thick * 0.5 * sin(u * PI)))
	draw_colored_polygon(pts, col)

func _replay() -> void:   # over the pictures of how you fell
	var k: Fighter = m.fighters[p.kill_cam.by]
	draw_rect(Rect2(0, 0, size.x, 92), Color(0.05, 0.03, 0.06, 0.55)); _strip("Through the eyes of ", k, true)

func _strip(lead: String, k, skip: bool) -> void:   # along the foot of the view, out of the way of the fight
	draw_rect(Rect2(0, size.y - 92, size.x, 92), Color(0.05, 0.03, 0.06, 0.55))
	_blow(Vector2(84, size.y - 46), 25)
	txt(Vector2(136, size.y - 48), Heroes.deed(fell_how), 36, Look.GOLD, 0, Look.title_font)
	if is_instance_valid(k): txt(Vector2(136, size.y - 20), "%s%s%s" % [lead, k.d.name, ", with %d health left" % ceili(k.hp) if k.alive else "" if skip else ", who went down too"], 18, Look.CREAM)
	txt(Vector2(size.x - 50, size.y - 48), "Back in %d" % ceili(f.respawn_in), 28, Color.WHITE, 2)
	txt(Vector2(size.x - 50, size.y - 20), ("%s  Skip     " % Settings.key_name("jump") if skip else "") + "%s  Change hero" % Settings.key_name("swap"), 17, Look.CREAM, 2)

func _dead() -> void:
	var k = p.killer; var early := clampf((3.6 - f.time_dead) / 0.6, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.02, 0.05, lerpf(0.12, 0.3, early)))
	if early <= 0.0: _strip("", k, false); return
	var mid_ := Vector2(size.x * 0.5, size.y * 0.30); var dim := Color(0.05, 0.02, 0.05, 0.62); var clear := Color(dim, 0.0)   # a band that fades out to both sides, so flames behind cannot swallow the words
	for s in [-1.0, 1.0]: draw_polygon([mid_ + Vector2(0, -28), mid_ + Vector2(s * 330, -28), mid_ + Vector2(s * 330, 52), mid_ + Vector2(0, 52)], [dim, clear, clear, dim])
	_blow(Vector2(size.x * 0.5, size.y * 0.30 - 78), 34)
	txt(Vector2(size.x * 0.5, size.y * 0.30 + 12), Heroes.deed(fell_how), 40, Look.CREAM, 1, Look.title_font)
	if is_instance_valid(k): txt(Vector2(size.x * 0.5, size.y * 0.30 + 40), ("%s, with %d health left" % [k.d.name, ceili(k.hp)]) if k.hp > 0.0 else "%s, who went down too" % k.d.name, 20, Color(1, 0.7, 0.62), 1)
	txt(Vector2(size.x * 0.5, size.y * 0.86), "Back in %d" % ceili(f.respawn_in), 32, Color.WHITE, 1)
	txt(Vector2(size.x * 0.5, size.y * 0.86 + 30), "%s  Change hero" % Settings.key_name("swap"), 17, Look.DIM, 1)

func _help() -> void:
	var slots := ["fire", "alt", "shift", "e", "q", "passive"].filter(func(s): return f.d.has(s))
	var w := 760.0; var row := 74.0; var tall := 222.0 + row * slots.size()
	var o := (size - Vector2(w, tall)) * 0.5 - Vector2(0, 10)
	card(Rect2(o, Vector2(w, tall)), Color(0.06, 0.07, 0.11, 0.9), f.d.color, 2)
	txt(o + Vector2(28, 52), f.d.name, 38, f.d.color.lightened(0.25), 0, Look.title_font)
	txt(o + Vector2(w - 28, 46), "%s  Close" % Settings.key_name("help"), 16, Look.CREAM, 2)
	txt(o + Vector2(w - 28, 80), "%s  Speak    %s  Ask for healing" % [Settings.key_name("say"), Settings.key_name("ask")], 16, Look.CREAM, 2)
	txt(o + Vector2(28, 80), "%s, %s. %d health" % [f.d.title, f.d.role.to_lower(), f.d.hp], 17, Look.CREAM, 0, Look.font)
	txt(o + Vector2(28, tall - 98), Heroes.ROLE_GIFT[f.d.role], 17, Look.ROLE_COL[f.d.role].lightened(0.3), 0, Look.font)
	txt(o + Vector2(28, tall - 72), "%s  Crouch, or slide at a run" % Settings.key_name("slide"), 17, Look.CREAM, 0, Look.font)
	txt(o + Vector2(28, tall - 46), "%s  Fling out of a dash, kick off a wall, or hold it to land without slowing" % Settings.key_name("jump"), 17, Look.CREAM, 0, Look.font)
	txt(o + Vector2(28, tall - 20), "%s  Quick melee: %s, %d damage" % [Settings.key_name("melee"), Heroes.MELEE[f.hero], roundi(Kits.JAB.dmg * Match.PACE)], 17, Look.GOLD)
	var y := o.y + 100
	for s in slots:
		var a: Dictionary = f.d[s]
		var r := Rect2(Vector2(o.x + 28, y), Vector2(56, 56))
		card(r, Color(f.d.color.darkened(0.6), 0.9), f.d.color, 2)
		if s != "passive": Icons.draw(self, f.hero, s, r.get_center() - Vector2(0, 6), 17, Color.WHITE); txt(r.get_center() + Vector2(0, 24), Settings.key_name(s), 13, Look.GOLD, 1)
		else: txt(r.get_center() + Vector2(0, 7), "Always", 14, Look.GOLD, 1)
		txt(Vector2(o.x + 102, y + 17), a.name, 20, f.d.color.lightened(0.4))
		var note := "ultimate" if s == "q" else ("%s s" % String.num(a.cd, 1).trim_suffix(".0") if a.get("cd", 0.0) > 0.0 else "")
		if note: txt(Vector2(o.x + w - 28, y + 17), note, 15, Look.CREAM, 2)
		draw_multiline_string(Look.font, Vector2(o.x + 102, y + 38), a.text, HORIZONTAL_ALIGNMENT_LEFT, w - 130, 16, 2, Look.CREAM)
		y += row

func _scores(o: Vector2) -> void:
	board(self, o, m, f)

static func board(ci: Hud, o: Vector2, m: Match, f: Fighter) -> void:
	plate(ci, Rect2(o, Vector2(1040, 500)), Color(0.06, 0.07, 0.11, 0.92), Color(0.42, 0.4, 0.34), 2)
	var heads := ["Kills", "Assists", "Deaths", "Damage", "Healing", "Blocked", "On altar"]
	var y := o.y + 34; var done := m.state == Match.OVER; const KEYS := ["kills", "assists", "", "dmg", "heal", "blocked", "point"]; var most := {}
	for k: String in KEYS: if k: for x in m.fighters: most[k] = maxf(most.get(k, 1.0), int(x.stats[k]))
	for team in [f.team, 1 - f.team]:
		ci.txt(Vector2(o.x + 24, y), "Your side" if team == f.team else "Their side", 20, ci.side(team))
		for i in heads.size(): ci.txt(Vector2(o.x + 500 + i * 84, y), heads[i], 14, Look.DIM, 2)
		y += 14
		for x in m.fighters:
			if x.team != team: continue
			if x == f: ci.draw_rect(Rect2(o.x + 8, y, 1024, 36), Color(1, 0.9, 0.6, 0.12))
			if Look.faces.has(x.hero): ci.draw_texture_rect(Look.faces[x.hero], Rect2(o.x + 20, y + 2, 32, 32), false, Color.WHITE if x.alive or done else Color(0.4, 0.4, 0.4))
			ci.txt(Vector2(o.x + 62, y + 25), x.label, 18, Look.CREAM); ci.txt(Vector2(o.x + 235, y + 25), x.d.name if done else x.d.role, 14, Look.ROLE_COL[x.d.role])
			var s: Dictionary = x.stats
			var vals := [s.kills, s.assists, s.deaths, int(s.dmg), int(s.heal), int(s.blocked), "%d s" % int(s.point)]
			for i in vals.size(): ci.txt(Vector2(o.x + 500 + i * 84, y + 25), str(vals[i]), 18, Color(1, 0.84, 0.42) if KEYS[i] and int(s[KEYS[i]]) >= most[KEYS[i]] else Color.WHITE if int(s[KEYS[i]] if KEYS[i] else 1) > 0 else Look.DIM, 2)   # the best of the ten in gold, a nought out of the way
			if not done and (x.is_player or team == f.team): ci.txt(Vector2(o.x + 385, y + 25), "%d%%" % int(x.faith), 15, Color(1, 0.88, 0.45), 2)
			y += 39
		y += 38
