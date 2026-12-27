class_name Hud
extends Control
## Everything drawn over the arena: health bars, abilities, score, numbers, boon cards.
signal boon(i: int)
var sim: Sim
var view: View
var me := -1
var plates: Array[Rect2] = []    # where names and health bars are just now
var nums: Array = []             # {pos, text, col, t, v, size, id, kind, sum}
var feed: Array = []
var says: Array = []
var word := ""; var word_t := 0.0; var word_all := 1.0; var word_col := Look.GOLD
var ult := {}                    # {name, by, t, col, hero}
var hurt_t := 0.0
var marks: Array = []            # {by, foe, pos, t}: what friends called out
var lag := {}                    # id -> health a moment ago, for the bar that trails behind
var shift := {}                  # id -> how far their name and health have moved up to stay readable in a crowd
var ult_y := 0.0
var boon_t := 0.0; var lift := [0.0, 0.0, 0.0]   # the three cards: since when they lie there, and how far each has come up to the cursor
var show_score := false
var lessons: Lessons
var range_: PracticeRange                # practice only
var over_slot := -1; var over_t := 0.0   # the ability under the cursor, and for how long
var show_help := false
var cards: Array[Rect2] = []
var hover := -1
var deny := {}                   # slot -> flash when it can't be used
var ready_t := {}                # slot -> glow when it comes back
var hint := ""
var last_say := ""
const NAMES := {"watch": "Watchful", "prophecy": "Can't fall", "styx": "Mind the heel", "stun": "Stunned", "lift": "In the air", "brittle": "Brittle", "pact": "Signed", "blind": "Blindfolded", "reborn": "Will get up again", "glide": "Gliding", "sleep": "Asleep", "charm": "Charmed", "lure": "Lured", "fear": "Fleeing", "root": "Rooted", "silence": "Silenced", "slow": "Slowed", "wither": "Withered", "counter": "Countering", "aegis": "Throwing back", "ghost": "Untouchable", "steady": "Unstoppable", "hide": "Hidden", "block": "Blocking", "hunt": "Swift hands"}

var ink: CanvasItem = self      # what is being drawn on: the ability bar has a sheet of its own, so that it can fade as one
var bar_: Control; var veil := 1.0
var pen := StyleBoxFlat.new()   # one brush for every plate, frame and bar on the screen
func soft(r: Rect2, c: Color, full := true, line := 0) -> void:   # a rectangle with round corners
	var least := minf(r.size.x, r.size.y)
	if least < 0.5: return
	pen.set_corner_radius_all(int(minf(9.0, least * 0.32))); pen.draw_center = full; pen.bg_color = c; pen.border_color = c; pen.set_border_width_all(line); pen.anti_aliasing_size = 0.8; ink.draw_style_box(pen, r)

func setup(s: Sim, v: View, who: int) -> void:
	sim = s; view = v; me = who; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bar_ = Control.new(); bar_.show_behind_parent = true; add_child(bar_); bar_.set_anchors_and_offsets_preset(PRESET_FULL_RECT); bar_.mouse_filter = MOUSE_FILTER_IGNORE
	bar_.draw.connect(func(): if sim and view and view.cam and me >= 0 and me < sim.bodies.size(): ink = bar_; (_bar if _barred() else _down).call(); ink = self)
const DARK := Color(0.03, 0.035, 0.06)
var dusk := 0.0                # a round ends into the dark and the next one comes out of it, so nobody sees the jump
var dim := 0.0                 # how dark it is behind the boons
var dealt: Array = []; var took := ""; var took_t := 9.0   # the boons that lay there, and the one I took
func _between(dt: float) -> void:
	dusk = maxf(dusk, clampf(1.0 - sim.clock / 0.3, 0.0, 1.0)) if sim.state == Sim.OVER else maxf(0.0, dusk - dt / 0.45)
	dim = move_toward(dim, 0.45 if sim.state == Sim.BOON else 0.0, dt / 0.6)
	took_t += dt
	if me < 0: return
	var b := sim.bodies[me]
	if b.offer: dealt = b.offer.duplicate(); took_t = 9.0
	elif dealt and took_t > 8.0: took = b.boons.back() if b.boons else ""; took_t = 0.0
	if dealt and took_t < 8.0 and took_t > 0.45: dealt = []; took_t = 9.0
func _barred() -> bool: return sim.bodies[me].alive or sim.state not in [Sim.FIGHT, Sim.OVER]
func _behind() -> bool:   # somebody stands where the ability bar is
	if me < 0 or over_slot >= 0 or sim.state != Sim.FIGHT: return false
	var first := slot_rect(0); var r := Rect2(first.position.x - 90, first.position.y - 32, slot_rect(SHOW.size() - 1).end.x - first.position.x + 90, 160)
	return view.men.any(func(f): return _labelled(f.b) and r.intersects(Rect2(screen(f.position), Vector2.ZERO).expand(_head(f)).grow_individual(26, 0, 26, 0)))

func _process(dt: float) -> void:
	for n in nums: n.t += dt; n.age += dt; n.pos.y -= dt * (46.0 if n.t < 0.25 else 20.0)
	nums = nums.filter(func(n): return n.t < 0.9)
	for l in [feed, says, marks]:
		for x in l: x.t -= dt
	feed = feed.filter(func(x): return x.t > 0.0); says = says.filter(func(x): return x.t > 0.0); marks = marks.filter(func(x): return x.t > 0.0)
	boon_t = boon_t + dt if sim.state == Sim.BOON else 0.0
	for i in 3: lift[i] = lerpf(lift[i], 1.0 if hover == i else 0.0, 1.0 - exp(-dt * 18.0))
	_over_bar(dt); _between(dt); word_t -= dt; hurt_t = maxf(0.0, hurt_t - dt)
	if ult: ult.t -= dt; if ult.t <= 0.0: ult = {}
	var under := maxf(size.y * 0.2, 98.0 + feed.size() * 50.0); ult_y = lerpf(ult_y, under, 1.0 - exp(-dt * 12.0)) if ult else under   # a foe's plate waits below the list of falls
	for k in deny.keys(): deny[k] -= dt; if deny[k] <= 0.0: deny.erase(k)
	for k in ready_t.keys(): ready_t[k] -= dt; if ready_t[k] <= 0.0: ready_t.erase(k)
	for b in sim.bodies:
		var h: float = lag.get(b.id, b.hp); lag[b.id] = b.hp if b.hp > h else move_toward(h, b.hp, dt * maxf(40.0, (h - b.hp) * 3.0))
	if view and view.cam: veil = lerpf(veil, 0.4 if _behind() else 1.0, 1.0 - exp(-dt * 9.0)); bar_.modulate.a = veil
	queue_redraw(); bar_.queue_redraw()

# ------------------------------------------------------------------ told by the view
func number(id: int, amt: float, kind: String, by := -1) -> void:
	if not Settings.numbers: return
	var own := me < 0 or id == me or by == me   # what others do to each other is written small
	var words := {"block": "Blocked", "counter": "Countered", "cracked": "Cracked", "cancel": "Cancelled"}
	var dot := kind in ["burn", "rot", "venom", "bleed", "ring", "heal"]
	if not own and kind != "heal": if words.has(kind): return   # between others only one running total of what they take, whatever does it
	if not own and kind != "heal": kind = "others"; dot = true
	var hue := kind; if own and id != me and kind in ["burn", "rot", "venom", "bleed"]: kind = "dot"   # all that goes on hurting a foe is one number too
	for n in nums:   # blows close together add up into one number
		if n.id == id and n.kind == kind and n.own == own and not words.has(kind) and n.t < (0.55 if dot else 0.4) and n.age < (0.9 if own else 2.0): n.sum += amt; n.text = ("+%d" if kind == "heal" else "%d") % roundi(n.sum); n.t = minf(n.t, 0.12); n.size = _size(id, n.sum, own); return
	if amt < 0.5 and not words.has(kind) and not dot: return
	var col: Color = {"heal": Color(0.5, 1, 0.55), "ward": Color(0.8, 0.9, 1), "block": Color(1, 0.9, 0.6), "counter": Color(1, 0.8, 0.4), "ring": Color(0.9, 0.5, 0.9), "burn": Color(1, 0.6, 0.3), "rot": Color(0.75, 0.95, 0.4)}.get(hue, Color(1, 0.45, 0.4) if id == me else Color(1, 0.95, 0.8))
	nums.append({"age": 0.0, "pos": Vector2(58 if kind != "heal" else -58, randf_range(-6, 14)), "text": words.get(kind, ("+%d" if kind == "heal" else "%d") % roundi(amt)), "col": col, "t": 0.0, "size": _size(id, amt, own) if not words.has(kind) else 22, "own": own, "id": id, "kind": kind, "sum": amt})
func _size(id: int, amt: float, own: bool) -> int: return clampi(18 + int(amt * 0.4), 18, 34 if id == me else 28) if own else 15
func big(t: String, secs: float, c := Look.GOLD) -> void: word = t; word_t = secs; word_all = secs; word_col = c
func notice(t: String, c: Color) -> void: says.append({"text": t, "col": c, "t": 2.6})
func call_out(b: Body, t: String) -> void: ult = {"name": t, "t": 1.7, "col": b.d.color, "hero": b.hero, "team": b.team}
var mine_by := []   # who felled me, and with what
func fell(b: Body, by: Body, via: String) -> void:
	marks = marks.filter(func(x): return x.foe != b.id)
	if b.id == me: mine_by = [by, via]
	feed.append({"who": b, "by": by, "via": via, "t": 6.0})
func rose(b: Body, by: Body, via: String) -> void: feed.append({"who": b, "by": by, "via": via, "t": 6.0, "back": true})
func round_start(n: int) -> void: marks.clear(); feed.clear(); nums.clear(); shift.clear(); dusk = 1.0; dealt = []; if not sim.practice: big("Round %d" % n if sim.labour == null else String(sim.labour.x.name), 1.6 if sim.labour == null else 3.4)
func called(by: Body, foe: int, at: Vector2) -> void:
	marks = marks.filter(func(x): return x.by != by); marks.append({"by": by, "foe": foe, "pos": at, "t": 3.6}); Sfx.ui("chime", -9, 0.8 if foe >= 0 else 1.3)
func won(team: int) -> void:
	if team < 0: big("Nobody left standing", 3.0, Look.CREAM)
	elif sim.labour: big("Labour done" if view.kin(team) else "Not this time", 3.0, View.KIN.lightened(0.3) if view.kin(team) else View.FOE.lightened(0.2))
	else: big("Round won" if view.kin(team) else "Round lost", 3.0, View.KIN.lightened(0.3) if view.kin(team) else View.FOE.lightened(0.2))

# ------------------------------------------------------------------ drawing
func txt(p: Vector2, t: String, sz: int, c: Color, align := 0, f: Font = null, edge := true) -> void:   # align: 0 centre, -1 left, 1 right
	var fo := f if f else Look.bold; var w := fo.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var at := Vector2(p.x - (w * 0.5 if align == 0 else (w if align == 1 else 0.0)), p.y)
	if edge: ink.draw_string_outline(fo, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, maxi(4, sz / 5), Color(0.05, 0.05, 0.09, 0.85 * c.a))
	ink.draw_string(fo, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
func para(p: Vector2, t: String, sz: int, c: Color, w: float, center := false) -> float:
	draw_multiline_string(Look.font, p, t, HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT, w, sz, -1, c); return Look.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w, sz).y

func _draw() -> void:
	if sim == null or view == null or view.cam == null: return
	_ambrosia()
	_spread(); _marks()
	for f in view.men: _over(f)
	_numbers(); _top(); _feed()
	if me >= 0:
		if _barred(): down_t = 0.0
		_edges(); _ways()
	_words()
	if dusk > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(DARK, smoothstep(0.0, 1.0, dusk)))
	if me >= 0 and dim > 0.0: _boons()
	if show_score: _score()
	if show_help and me >= 0: _help()
	elif over_slot >= 0 and over_t > 0.12: _card(over_slot)
	if hint and sim.state == Sim.FIGHT: var w := Look.font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x; soft(Rect2(size.x * 0.5 - w * 0.5 - 16, size.y - 252, w + 32, 36), Color(0.06, 0.07, 0.11, 0.85)); txt(Vector2(size.x * 0.5, size.y - 227), hint, 20, Look.CREAM, 0, Look.font, false)
	if me >= 0 and not show_score and sim.state in [Sim.FIGHT, Sim.READY] and not Settings.pad: _cursor()

func screen(p: Vector3) -> Vector2: return view.cam.unproject_position(p)

func _labelled(b: Body) -> bool: return b.alive and sim.state != Sim.BOON and view.sees(b) and not (b.has("hide") and not view.kin(b.team))
func _head(f: Fighter) -> Vector2: return screen(f.position + Vector3.UP * (maxf(f.crown, f.b.d.h * Fighter.BIG) + 0.4 + f.woe.lift))
func _spread() -> void:                # names and health never lie on top of one another: mine stays, then whoever is nearest to the camera, and the rest make room upwards
	var all := view.men.filter(func(f): return _labelled(f.b)); var at := {}
	for f in all: at[f] = _head(f)
	all.sort_custom(func(a, c): return a.b.id == me or (c.b.id != me and at[a].y > at[c].y))
	var taken: Array[Rect2] = []; var dt := get_process_delta_time(); var over := Rect2(size.x * 0.5 - 340, 0, 680, 64)
	for f in all:
		var kin := view.kin(f.b.team); var mine: bool = f.b.id == me; var up := (18.0 if mine else 32.0) + (24.0 if _state(f.b) != "" else 0.0) + (30.0 if _pointed(f.b.id) else 0.0); var half := 56.0 if mine else maxf(56.0, Look.bold.get_string_size(f.b.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x * 0.5 + 3.0); var r := Rect2(at[f] + Vector2(-half, -up), Vector2(half * 2.0, up + (9.0 if kin else 4.0) + (10.0 if f.b.cast and f.b.cast.all > 0.15 else 0.0))); var from := r.position.y
		for turn in 6:
			var hit := taken.filter(func(t): return t.intersects(r)); if hit.is_empty(): break
			r.position.y = hit.map(func(t): return t.position.y).min() - r.size.y - 1.0
		if r.intersects(over) and at[f].y > -40.0: r.position.y = over.end.y + 3.0   # nor under the clock and the portraits
		var want := maxf(r.position.y - from, -130.0); taken.append(r)
		var now: float = shift.get(f.b.id, want); shift[f.b.id] = lerpf(now, want, 1.0 - exp(-dt * (14.0 + 0.6 * absf(want - now))))   # the further, the faster
	plates = taken

func _pointed(id: int) -> bool: return marks.any(func(x): return x.foe == id)
func _state(b: Body) -> String:   # the one word over a head
	for n in NAMES: if b.has(n) and (n != "slow" or b.id == me): return n
	return ""
func _over(f: Fighter) -> void:
	var b := f.b
	if not _labelled(b): return
	var at := _head(f) + Vector2(0, shift.get(b.id, 0.0)); var w := 108.0 if b.id == me else 92.0; var h := 13.0 if b.id == me else 11.0
	if at.x < -80 or at.x > size.x + 80 or at.y < -20 or at.y > size.y + 40: return
	var r := Rect2(at - Vector2(w * 0.5, h), Vector2(w, h)); var c := Color(0.45, 0.88, 0.45) if b.id == me else view.team_col(b.team)
	soft(r.grow(2), Color(0.04, 0.04, 0.07, 0.92)); var full: float = maxf(b.max_hp, b.hp + b.amount("shield"))
	var x := func(v: float) -> float: return w * clampf(v / full, 0, 1)
	soft(Rect2(r.position, Vector2(x.call(b.cap), h)), Color(0.33, 0.33, 0.38))                  # what can still be mended
	soft(Rect2(r.position, Vector2(x.call(lag.get(b.id, b.hp)), h)), Color(1, 0.92, 0.8))
	soft(Rect2(r.position, Vector2(x.call(b.hp), h)), c); soft(Rect2(r.position, Vector2(x.call(b.hp), h * 0.35)), c.lightened(0.25))
	if b.has("shield"): soft(Rect2(r.position + Vector2(x.call(b.hp), 0), Vector2(x.call(b.amount("shield")), h)), Color(0.85, 0.93, 1))
	for k in range(1, int(full / 50.0) + 1): draw_rect(Rect2(r.position + Vector2(x.call(k * 50.0), 0), Vector2(1.5, h * 0.55)), Color(0, 0, 0, 0.55))
	if view.kin(b.team): soft(Rect2(r.position + Vector2(-2, h + 2), Vector2(w + 4, 5)), Color(0.04, 0.04, 0.07, 0.92)); soft(Rect2(r.position + Vector2(0, h + 2), Vector2(w * b.energy / b.full, 3)), Color(1, 0.82, 0.35))
	if b.id != me: txt(at + Vector2(0, -h - 7), b.name, 15, c.lightened(0.55), 0, Look.font)
	if range_ and b.id != me and range_.line(b.id): txt(at + Vector2(0, -h - 27), range_.line(b.id), 17, Look.GOLD if not view.kin(b.team) else Color(0.6, 1, 0.65), 0, Look.bold)
	var y := at.y + 9.0 + (6.0 if view.kin(b.team) else 0.0)
	if b.cast and b.cast.all > 0.15:
		var cw := w * 0.86; soft(Rect2(at.x - cw * 0.5 - 1, y - 1, cw + 2, 7), Color(0.04, 0.04, 0.07, 0.9)); soft(Rect2(at.x - cw * 0.5, y, cw * (1.0 - b.cast.t / b.cast.all), 5), Color(1, 0.95, 0.75) if b.cast.slot != "f" else Color(1, 0.7, 0.3)); y += 12.0
	var n := _state(b)
	if n != "":
		var good: bool = n in ["counter", "aegis", "ghost", "steady", "hide", "block", "styx", "hunt", "prophecy", "watch", "reborn"]
		var col := Color(1, 0.92, 0.6) if good else Color(1, 0.62, 0.55); var top := at.y - h - (28 if b.id != me else 10)
		txt(Vector2(at.x, top), NAMES[n], 18, col); var sw := 56.0 * clampf(b.st[n].t / maxf(b.st[n].all, 0.01), 0, 1); soft(Rect2(at.x - sw * 0.5, top + 4, sw, 3), col)

func _ambrosia() -> void:   # its health, and what the last blows took
	var o := view.orb
	if not o.visible or not view.lit(sim.orb.pos, 0.6): return
	var at := screen(o.position + Vector3.UP * 2.1); var gold := Color(1, 0.82, 0.35); var r := Rect2(at - Vector2(44, 10), Vector2(88, 10)); var full := Sim.ORB_HP
	soft(r.grow(2), Color(0.04, 0.04, 0.07, 0.92)); soft(Rect2(r.position, Vector2(88.0 * o.lag / full, 10)), Color(1, 0.97, 0.9))
	soft(Rect2(r.position, Vector2(88.0 * o.hp / full, 10)), gold if o.hp > full * 0.34 else Color(1, 0.45, 0.3))
	for k in range(1, int(full / 20.0)): draw_rect(Rect2(r.position + Vector2(88.0 * k * 20.0 / full, 0), Vector2(1.5, 6)), Color(0, 0, 0, 0.55))
	if Settings.numbers and o.num_t < 0.9 and o.sum >= 0.5: txt(at + Vector2(62, 2 - o.num_t * 26.0), "%d" % roundi(o.sum), int(24 * (1.0 + maxf(0.0, 0.12 - o.num_t) * 4.0)), Color(gold.lightened(0.35), clampf((0.9 - o.num_t) * 3.0, 0, 1)), -1)

func _numbers() -> void:
	var taken: Array[Rect2] = []; var soon := 1.0 - exp(-get_process_delta_time() * 30.0); var l := nums.filter(func(n): return (n.sum >= (0.5 if n.own else 4.0) or n.kind in ["block", "counter", "cracked", "cancel"]) and view.sees(sim.bodies[n.id]))
	l.sort_custom(func(a, c): return a.own and not c.own or a.own == c.own and a.age < c.age)   # the newest that concerns me stays where it is; the others make room upwards, and nobody sits on a name or a health bar
	for n in l:
		var f := view.men[n.id]; var p: Vector2 = screen(f.position + Vector3.UP * f.b.d.h * 0.8) + n.pos + Vector2(0, shift.get(n.id, 0.0) * 0.5)
		var pop := 1.0 + maxf(0.0, 0.12 - n.t) * 4.0; var wide := Look.bold.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, n.size).x + 4.0; var box := Rect2(p.x - wide * 0.5, p.y - n.size * 0.8, wide, n.size * 0.92); var to := Vector2.ZERO; var way := -1.0 if n.kind == "heal" else 1.0
		for turn in 12:
			var hit := Rect2(box.position + to, box.size); var on := plates.filter(func(q): return q.intersects(hit)); var by := taken.filter(func(q): return q.intersects(hit))
			if on: to.x += on[0].end.x + 1.0 - hit.position.x if way > 0.0 else on[0].position.x - 1.0 - hit.end.x
			elif by: to.y += by[0].position.y - 1.0 - hit.end.y
			else: break
		taken.append(Rect2(box.position + to, box.size)); n.off = (n.off as Vector2).lerp(to, soon) if n.has("off") else to; p += n.off
		txt(p, n.text, int(n.size * pop), Color(n.col, clampf((0.9 - n.t) * 3.0, 0, 1) * (1.0 if n.own else 0.6)))

func _ways() -> void:   # small signs at the edge of the screen: where the ambrosia and the burning altars are, while they are out of view
	if sim.state != Sim.FIGHT or not sim.bodies[me].alive: return
	var all := sim.altars.filter(func(a): return a.t <= 0.0).map(func(a): return [a.pos, "bolt", view.team_col(a.by) if a.k > 0.0 else Color(1, 0.82, 0.35)])
	if sim.orb.hp > 0.0: all.append([sim.orb.pos, "orb", Color(1, 0.82, 0.35)])
	var room := Rect2(40, 120, size.x - 80, size.y - 330)
	for x in all:
		var at := screen(View.v3(x[0], 0.8))
		if Rect2(Vector2.ZERO, size).grow(10).has_point(at) or sim.map.orb.distance_to(x[0]) > sim.ring: continue
		var held := at.clamp(room.position, room.end)
		if says and held.x < 420.0: held.y = maxf(held.y, 96.0 + says.size() * 38.0 + 18.0)   # below the news on the left
		if feed and held.x > size.x - 200.0: held.y = maxf(held.y, 98.0 + feed.size() * 50.0 + 18.0)
		var spot := Rect2(held - Vector2(34, 34), Vector2(68, 68)); var a := 0.3 if plates.any(func(q): return q.intersects(spot)) else 1.0   # it steps back behind a name
		var way := (at - held).normalized(); var s := way.orthogonal()
		draw_colored_polygon(PackedVector2Array([held + way * 31, held + way * 15 + s * 12, held + way * 15 - s * 12]), Color(x[2], 0.85 * a))
		draw_circle(held, 19, Color(0.05, 0.05, 0.08, 0.85 * a), true, -1.0, true); draw_arc(held, 18, 0, TAU, 32, Color(x[2], 0.85 * a), 2.5, true); Icons.glyph(self, x[1], held, 11, Color(x[2], a))

func _marks() -> void:   # a pin where a friend pointed; at the edge of the screen when that is out of view
	for x in marks:
		var foe: bool = x.foe >= 0; var c := View.FOE if foe else (Color(0.45, 0.88, 0.45) if x.by.id == me else view.team_col(x.by.team)); c.a = clampf(x.t * 2.0, 0, 1)
		var seen: bool = foe and _labelled(sim.bodies[x.foe]) and view.sees(sim.bodies[x.foe])   # it goes with a foe in sight, above the name; or stays where they were last
		if seen: x.pos = sim.bodies[x.foe].pos
		if seen:   # everyone can see who is meant: two arrows over the name will do
			var over := _head(view.men[x.foe]) + Vector2(0, shift.get(x.foe, 0.0) - (56.0 if _state(sim.bodies[x.foe]) != "" else 34.0) - 26.0 * maxf(0.0, x.t - 3.3) / 0.3 - 3.0 * absf(sin(x.t * 5.0)))
			if Rect2(Vector2.ZERO, size).has_point(over):
				for k in 2:
					var y := over + Vector2(0, -11.0 * k)
					for w in [8.0, 4.5]: draw_polyline([y + Vector2(-12, -9), y, y + Vector2(12, -9)], Color(0.05, 0.05, 0.08, c.a) if w > 5.0 else c.lightened(0.2 * k), w, true)
				continue
		var tip := screen(View.v3(x.pos)); var at := tip - Vector2(0, (118 if foe else 62) + 14.0 * maxf(0.0, x.t - 3.3) / 0.3); var room := Rect2(70, 130, size.x - 140, size.y - 330); var held := at.clamp(room.position, room.end)
		var way := Vector2.DOWN if held.distance_to(at) < 1.0 else (tip - held).normalized(); var s := way.orthogonal()
		draw_colored_polygon(PackedVector2Array([held + way * 44, held + way * 20 + s * 17, held + way * 20 - s * 17]), Color(0.05, 0.05, 0.08, c.a)); draw_colored_polygon(PackedVector2Array([held + way * 39, held + way * 20 + s * 12, held + way * 20 - s * 12]), c)
		var r := Rect2(held - Vector2(20, 20), Vector2(40, 40)); soft(r.grow(5), Color(0.05, 0.05, 0.08, c.a)); soft(r.grow(3), c); face(sim.bodies[x.foe].hero if foe else x.by.hero, r)
		var words := held + (Vector2(0, -30) if way.y > -0.3 else Vector2(0, 42)); if plates.any(func(q): return q.intersects(Rect2(words - Vector2(56, 16), Vector2(112, 20)))): continue   # a name matters more
		txt(words, "%s: %s" % ["You" if x.by.id == me else x.by.name, "enemy" if foe else "here"], 15, c.lightened(0.5), 0, Look.font)

func face(hero: String, r: Rect2, dim := false, a := 1.0) -> void:
	soft(r, Color(Heroes.DATA[hero].color.darkened(0.6), a) if not dim else Color(0.12, 0.12, 0.14, a))
	if Look.faces.has(hero): ink.draw_texture_rect(Look.faces[hero], r, false, Color(0.35, 0.35, 0.38, a) if dim else Color(1, 1, 1, a))

func _lessons() -> void:   # the first steps, down the left side
	var n := Lessons.ALL.size(); var w := 330.0; var a := clampf(lessons.left, 0.0, 1.0); var at := Vector2(24, 200); var tall := 0.0; var body := lessons.words()
	var para_ := Look.font.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, w - 32, 17).y
	soft(Rect2(at, Vector2(w, 60 + n * 30 + para_ + (30 if lessons.done() else 16))), Color(0.05, 0.06, 0.1, 0.8 * a)); txt(at + Vector2(16, 36), "First steps", 24, Color(Look.GOLD, a), -1, Look.title_font, false); tall = 58.0
	for i in n:
		var now := i == lessons.at; var past := i < lessons.at; var c := Look.CREAM if now else (Color(0.5, 0.86, 0.5) if past else Look.DIM); var y := at.y + tall + 14
		if i == lessons.at - 1 and lessons.glow > 0.0: soft(Rect2(at.x + 8, y - 15, w - 16, 28), Color(0.5, 0.9, 0.5, 0.35 * lessons.glow))
		var dot := Vector2(at.x + 28, y - 1); draw_circle(dot, 8.0, Color(c, (0.9 if past else 0.25) * a), true, -1, true); draw_arc(dot, 8.0, 0, TAU, 24, Color(c, a), 2.0, true)
		if past: draw_polyline([dot + Vector2(-4, 0), dot + Vector2(-1, 3.5), dot + Vector2(4.5, -3.5)], Color(0.06, 0.1, 0.08, a), 2.5, true)
		elif now and lessons.got > 0.0: draw_arc(dot, 8.0, -PI / 2, -PI / 2 + TAU * clampf(lessons.got / Lessons.ALL[i][2], 0.0, 1.0), 24, Color(Look.GOLD, a), 4.0, true)
		txt(Vector2(at.x + 48, y + 5), Lessons.ALL[i][0], 18, Color(c, a), -1, Look.bold if now else Look.font, false); tall += 30.0
		if now: para(Vector2(at.x + 48, y + 28), body, 16, Color(0.82, 0.82, 0.78, a), w - 64); tall += para_ + 4.0
	if lessons.done(): para(Vector2(at.x + 16, at.y + tall + 14), body, 17, Color(Look.CREAM, a), w - 32)
	else: txt(Vector2(at.x + w - 16, at.y + 34), "N skips", 14, Look.DIM, 1, Look.font, false)

func _top() -> void:
	var cx := size.x * 0.5
	if range_ and lessons: _lessons()
	if range_: soft(Rect2(cx - 330, 8, 660, 68), Color(0.05, 0.06, 0.1, 0.72)); txt(Vector2(cx, 40), "Practice", 26, Look.GOLD, 0, Look.title_font); txt(Vector2(cx, 64), "%s switches champion   ·   T refills everything   ·   Y turns cooldowns %s" % [Settings.key_name("score"), "on" if range_.free else "off"], 17, Look.CREAM, 0, Look.font); return
	if sim.labour: _labour(cx); return
	for k in 2: soft(Rect2(cx + (-56 - 26 * Sim.TO_WIN - 8 if k == 0 else 50), 17, 26 * Sim.TO_WIN + 14, 36), Color(0.06, 0.07, 0.11, 0.7))   # the rounds won read against anything that walks behind them
	soft(Rect2(cx - 54, 10, 108, 50), Color(0.06, 0.07, 0.11, 0.88))
	var left := Sim.CLOSE_AT - sim.clock; var fight := sim.state == Sim.FIGHT
	txt(Vector2(cx, 45), ("%d:%02d" % [int(ceilf(left)) / 60, int(ceilf(left)) % 60] if left > 0 else "Closing") if fight else "Round %d" % sim.round_n, 28 if fight and left > 0 else 20, Color(1, 0.55, 0.5) if fight and left < 10.0 else Look.CREAM)
	for side in 2:
		var team := view.side() if side == 0 else 1 - view.side(); var s := -1.0 if side == 0 else 1.0
		for k in Sim.TO_WIN:
			var p := Vector2(cx + s * (76 + k * 26), 35); var on: bool = sim.score[team] > k
			draw_set_transform(p, PI / 4, Vector2.ONE); draw_rect(Rect2(-9, -9, 18, 18), Color(0.05, 0.05, 0.08, 0.9)); draw_rect(Rect2(-7, -7, 14, 14), view.team_col(team) if on else Color(0.24, 0.25, 0.3)); draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		var i := 0
		for b in sim.bodies:
			if b.team != team: continue
			_who(b, Rect2(cx + s * (168 + i * 58) - (50 if side == 0 else 0), 10, 50, 50))
			i += 1

func _labour(cx: float) -> void:   # the Twelve Labours: how long, how many are left, and the big ones have a bar of their own
	var l := sim.labour; soft(Rect2(cx - 54, 10, 108, 50), Color(0.06, 0.07, 0.11, 0.88)); var left: float = l.x.get("limit", sim.close_at if is_finite(sim.close_at) else 0.0) - sim.clock; var down := l.x.has("limit") or l.x.has("ring"); var s := maxf(left, 0.0) if down else sim.clock
	s = (ceilf(s) if down else floorf(s)) if sim.state != Sim.READY else (l.x.get("limit", l.x.get("ring", 0.0)) as float)
	txt(Vector2(cx, 45), "%d:%02d" % [int(s) / 60, int(s) % 60] if not (l.x.has("ring") and left <= 0.0) else "Closing", 28 if not (l.x.has("ring") and left <= 0.0) else 20, Color(1, 0.55, 0.5) if down and left < 10.0 else Look.CREAM)
	for side in 2:
		var i := 0
		for b in sim.bodies:
			if b.team != side or b.away or i > 4 or (side == 1 and not b.alive and l.x.get("more", 0) > 0): continue
			_who(b, Rect2(cx + (-1.0 if side == 0 else 1.0) * (70 + i * 58) - (50 if side == 0 else 0), 10, 50, 50)); i += 1
	if l.x.get("big", 1.0) > 1.0 or l.x.get("rule", "") == "one":
		var b := l.foes_[0]; var r := Rect2(cx - 210, 74, 420, 14); soft(r.grow(3), Color(0.05, 0.05, 0.08, 0.85)); soft(Rect2(r.position, Vector2(420.0 * clampf(b.hp / b.max_hp, 0.0, 1.0), 14)), view.team_col(1)); txt(Vector2(cx, 108), b.name, 17, Look.CREAM, 0, Look.bold)
	else: var t := l.stands(); var w := Look.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x; soft(Rect2(cx - w * 0.5 - 14, 66, w + 28, 28), Color(0.06, 0.07, 0.11, 0.8)); txt(Vector2(cx, 86), t, 18, Look.GOLD, 0, Look.bold)
func _who(b: Body, r: Rect2) -> void:   # a face at the top, and how they are
	soft(r.grow(2), view.team_col(b.team) if b.alive else Color(0.15, 0.15, 0.18)); face(b.hero, r, not b.alive)
	if b.alive: soft(Rect2(r.position + Vector2(0, 45), Vector2(50, 5)), Color(0, 0, 0, 0.8)); soft(Rect2(r.position + Vector2(0, 45), Vector2(50.0 * view.life.get(b.id, 1.0), 5)), Color(0.5, 0.95, 0.5))
	if b.alive and b.energy >= b.full and view.kin(b.team): soft(Rect2(r.position + Vector2(38, 2), Vector2(10, 10)), Color(1, 0.8, 0.3))

func _feed() -> void:
	var y := 90.0
	for x in feed:
		var a := clampf(x.t, 0, 1); var r := Rect2(size.x - 176, y, 160, 44); soft(r, Color(0.06, 0.07, 0.11, 0.8 * a))
		if x.by: face(x.by.hero, Rect2(r.position + Vector2(6, 4), Vector2(36, 36)), false, a)
		var via: PackedStringArray = x.via.split("."); var ic := r.position + Vector2(80, 22); soft(Rect2(ic - Vector2(18, 18), Vector2(36, 36)), Color(0.15, 0.16, 0.23, a))   # what did it
		if via.size() == 2: Icons.tile(self, via[0], via[1], ic, 18, true, a)
		else: Icons.glyph(self, "tide", ic, 14, Color(0.95, 0.55, 0.95, a))
		face(x.who.hero, Rect2(r.position + Vector2(118, 4), Vector2(36, 36)), not x.has("back"), a); if x.has("back"): soft(Rect2(r.position + Vector2(116, 2), Vector2(40, 40)), Color(0.45, 1, 0.5, a), false, 3)   # up again, not down
		soft(Rect2(r.position, Vector2(3, 44)), view.team_col(x.by.team if x.by else 1 - x.who.team)); y += 50
	y = 96.0
	for x in says:
		var a := clampf(x.t, 0, 1) * clampf((2.6 - x.t) * 8.0, 0, 1); var w := Look.bold.get_string_size(x.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 40.0; var r := Rect2(16 - 24.0 * (1.0 - a), y - 6, w, 32)   # on the left, as the fallen are on the right: the middle belongs to the fight
		soft(r, Color(0.06, 0.07, 0.11, 0.8 * a)); soft(Rect2(r.position, Vector2(4, 32)), Color(x.col, a)); txt(r.get_center() + Vector2(2, 7), x.text, 19, Color(x.col.lightened(0.45), a), 0, Look.bold, false); y += 38

func _words() -> void:
	if word_t > 0.0 and sim.state != Sim.BOON:
		var a := clampf(word_t * 3.0, 0, 1); var k := 1.0 + maxf(0.0, word_t - word_all + 0.12) * 3.0
		var mid := Vector2(size.x * 0.5, size.y * 0.21); var open := clampf((word_all - word_t) * 7.0, 0.0, 1.0); open = 1.0 - (1.0 - open) * (1.0 - open); var small := word.length() < 6
		var over := sim.state == Sim.OVER and not sim.practice; var wide := (210.0 if small else 520.0) * open; var tall := 52.0 if not over else 76.0; var at := mid + Vector2(0, -20.0 if not over else 4.0)
		for s in [-1.0, 1.0]:   # a dark ribbon that fades out at both ends, so the word reads on any floor
			var dark := Color(0.04, 0.05, 0.09, 0.74 * a); var none := Color(dark, 0.0); var line := Color(word_col, 0.7 * a)
			draw_polygon([at + Vector2(0, -tall), at + Vector2(wide * s, -tall), at + Vector2(wide * s, tall), at + Vector2(0, tall)], [dark, none, none, dark])
			for y: float in [-tall, tall]: draw_polygon([at + Vector2(0, y - 1.5), at + Vector2(wide * 0.8 * s, y - 0.5), at + Vector2(wide * 0.8 * s, y + 0.5), at + Vector2(0, y + 1.5)], [line, Color(line, 0.0), Color(line, 0.0), line])
		txt(mid, word, int(64 * k), Color(word_col, a), 0, Look.title_font)
		if sim.labour and not over: txt(mid + Vector2(0, 30), sim.labour.x.about, 21, Color(Look.CREAM, a), 0, Look.font)
		if over and me >= 0 and sim.labour == null:   # how the match stands
			var side := sim.bodies[me].team; var won: int = sim.score[side]; var lost: int = sim.score[1 - side]
			txt(mid + Vector2(0, 52), "%d  to  %d" % [won, lost], 30, Color(Look.CREAM, a))
	if ult:
		var a := clampf(ult.t * 3.0, 0, 1); var slide := maxf(0.0, ult.t - 1.55) * 900.0; var mine := view.kin(ult.team); var wide := maxf(360.0, 104.0 + Look.bold.get_string_size(ult.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x); var x := 30.0 - slide if mine else size.x - wide - 30.0 + slide; var y := size.y * 0.2 if mine else ult_y
		soft(Rect2(x, y, wide, 74), Color(0.06, 0.07, 0.11, 0.86 * a)); soft(Rect2(x, y, wide, 3), Color(view.team_col(ult.team), a)); face(ult.hero, Rect2(x + 6, y + 8, 60, 60), false, a)
		txt(Vector2(x + 80, y + 32), Heroes.DATA[ult.hero].name, 17, Color(Look.DIM, a), -1, Look.font); txt(Vector2(x + 80, y + 58), ult.name, 25, Color(ult.col.lightened(0.3), a), -1)

const SHOW := ["m1", "m2", "space", "q", "e", "r", "ex1", "ex2", "f"]
func slot_rect(i: int) -> Rect2:
	var s := 62.0; var gap := 10.0; var w := SHOW.size() * s + (SHOW.size() - 1) * gap + 28.0
	return Rect2(size.x * 0.5 - w * 0.5 + i * (s + gap) + (14.0 if i >= 6 else 0.0) + (14.0 if i >= 8 else 0.0), size.y - 104, s, s)

func _bar() -> void:
	var b := sim.bodies[me]; var first := slot_rect(0); var last := slot_rect(SHOW.size() - 1); var w := last.end.x - first.position.x
	# health and energy
	var hy := first.position.y - 46.0; var r := Rect2(first.position.x, hy, w, 20); soft(r.grow(3), Color(0.05, 0.05, 0.08, 0.9))
	var full := maxf(b.max_hp, b.hp + b.amount("shield")); soft(Rect2(r.position, Vector2(w * b.cap / full, 20)), Color(0.33, 0.33, 0.38)); soft(Rect2(r.position, Vector2(w * b.hp / full, 20)), Color(0.4, 0.8, 0.42) if b.hp > b.max_hp * 0.3 else Color(0.95, 0.4, 0.35))
	if b.has("shield"): soft(Rect2(r.position + Vector2(w * b.hp / full, 0), Vector2(w * b.amount("shield") / full, 20)), Color(0.85, 0.93, 1))
	txt(r.get_center() + Vector2(0, 7), "%d / %d" % [ceili(b.hp), roundi(b.max_hp)], 17, Color.WHITE)
	var ey := hy + 26.0; soft(Rect2(first.position.x - 3, ey - 1, w + 6, 12), Color(0.05, 0.05, 0.08, 0.9))
	for k in ceili(b.full / 25.0): var seg := (w - 3.0 * (ceili(b.full / 25.0) - 1)) / ceili(b.full / 25.0); var x := first.position.x + k * (seg + 3.0); soft(Rect2(x, ey + 1, seg, 8), Color(0.2, 0.18, 0.14)); soft(Rect2(x, ey + 1, seg * clampf(b.energy / 25.0 - k, 0, 1), 8), Color(1, 0.8, 0.32) if b.energy < b.full else Color(1, 0.93, 0.6))
	for s: String in deny: if b.energy < b.cost(s): soft(Rect2(first.position.x, ey + 1, w * minf(b.cost(s) / b.full, 1.0), 8), Color(1, 0.3, 0.22, deny[s] * 2.4)); break   # this much it would have cost
	for i in SHOW.size():
		var s: String = SHOW[i]; var q := slot_rect(i); var a: Dictionary = b.abil[s]; var ok := b.ready(s) and b.alive and not (s != "m1" and b.has("silence")); var crop := sim.crop(b, s); ok = ok and crop != 0
		var poor: bool = b.energy < b.cost(s); var lit: bool = view.showing == s or b.cast.get("slot", "") == s
		soft(q.grow(3), Look.GOLD if lit or (s == "f" and ok) else Color(0.05, 0.05, 0.08, 0.95)); Icons.tile(ink, b.hero, s, q.get_center(), q.size.x * 0.5, ok)
		if b.want == s and s != "m1" and b.want_t > 0.0 and b.alive: soft(q.grow(5), Color(1, 0.95, 0.75, 0.55 + 0.35 * sin(Time.get_ticks_msec() * 0.02)), false, 3)   # asked for, and coming
		var cd: float = b.cd[s]
		if cd > 0.0 and s != "m1" and not (a.kind == "seed" and b.seed_at != Vector2.INF):
			var part := clampf(cd / maxf(a.get("cd", 1.0), 0.01), 0, 1); soft(Rect2(q.position + Vector2(0, q.size.y * (1.0 - part)), Vector2(q.size.x, q.size.y * part)), Color(0.02, 0.02, 0.05, 0.5)); txt(q.get_center() + Vector2(0, 9), str(ceili(cd)) if cd > 1.0 else "%.1f" % maxf(cd, 0.1), 26, Color.WHITE)
		if ready_t.has(s): soft(q, Color(1, 1, 0.9, ready_t[s] * 1.6))
		if deny.has(s): soft(q, Color(1, 0.25, 0.2, deny[s] * 1.6))
		if b.cost(s) > 0.0 and s != "f": txt(q.position + Vector2(q.size.x - 5, 16), str(int(b.cost(s))), 14, Color(1, 0.8, 0.35) if not poor else Color(0.95, 0.45, 0.4), 1)
		if crop > 0: draw_crop(q.position + Vector2(9, 9), crop)
		var key := Settings.key_name(s); soft(Rect2(q.position.x, q.end.y + 6, q.size.x, 20), Color(0.05, 0.05, 0.08, 0.85)); txt(Vector2(q.get_center().x, q.end.y + 21), key, 15, Look.CREAM, 0, Look.bold, false)
	var bx := first.position.x - 86.0; face(b.hero, Rect2(bx, hy - 2, 74, 74), not b.alive); soft(Rect2(bx, hy - 2, 74, 74), b.d.color, false, 2)
	if b.boons: txt(Vector2(last.end.x + 16, first.position.y - 20), "Boons", 15, Look.GOLD, -1, Look.bold); for k in b.boons.size(): txt(Vector2(last.end.x + 16, first.position.y + 2 + k * 20), b.boons[k], 15, Look.CREAM, -1, Look.font)

func draw_crop(at: Vector2, n: int) -> void:   # how many blades lie about, how many foes carry the rot
	ink.draw_circle(at, 13.0, Color(0.05, 0.05, 0.08), true, -1.0, true); ink.draw_circle(at, 11.0, Look.GOLD, true, -1.0, true); txt(at + Vector2(0, 6), str(n), 16, Color(0.13, 0.09, 0.04), 0, Look.bold, false)
var down_t := 0.0
func _down() -> void:   # fallen: who did it, and whose eyes I am looking through
	down_t += get_process_delta_time(); var b := sim.bodies[me]; var o := sim.watched(b); var w := 620.0; var rise := smoothstep(0.0, 0.35, down_t); var r := Rect2(size.x * 0.5 - w * 0.5, size.y - 142 + 60 * (1.0 - rise), w, 104); var c := Color(1, 1, 1, rise)
	soft(r, Color(0.06, 0.07, 0.11, 0.9 * rise)); soft(Rect2(r.position, Vector2(w, 3)), Color(View.FOE, rise)); face(b.hero, Rect2(r.position + Vector2(14, 15), Vector2(74, 74)), true)
	txt(r.position + Vector2(104, 40), "You fell", 26, Look.CREAM * c, -1, Look.title_font, false)
	var by: Body = mine_by[0] if mine_by else null; var via: PackedStringArray = mine_by[1].split(".") if mine_by else PackedStringArray()
	if by and by.id != me: face(by.hero, Rect2(r.position + Vector2(104, 54), Vector2(34, 34))); txt(r.position + Vector2(186 if via.size() == 2 else 148, 77), by.name, 18, View.FOE.lightened(0.35) * c, -1, Look.bold, false)
	else: txt(r.position + Vector2(104, 76), "The closing ring" if via and via[0] == "ring" else "By your own hand" if by else "", 18, Color(0.8, 0.78, 0.74) * c, -1, Look.font, false)
	if by and via.size() == 2: Icons.tile(ink, via[0], via[1], r.position + Vector2(161, 71), 17, true, rise)
	if o == null: return
	var x := r.position.x + 334; ink.draw_rect(Rect2(x - 16, r.position.y + 18, 1.5, 68), Color(1, 1, 1, 0.12 * rise)); face(o.hero, Rect2(x, r.position.y + 15, 74, 74)); var col := view.team_col(o.team); soft(Rect2(x, r.position.y + 15, 74, 74), Color(col, rise), false, 2)
	txt(Vector2(x + 88, r.position.y + 32), "Watching", 15, Color(0.75, 0.74, 0.7) * c, -1, Look.font, false); txt(Vector2(x + 88, r.position.y + 54), o.name, 20, Look.CREAM * c, -1, Look.bold, false)
	var h := Rect2(x + 88, r.position.y + 63, 172, 9); soft(h.grow(2), Color(0.03, 0.03, 0.05, rise)); soft(Rect2(h.position, Vector2(h.size.x * o.cap / o.max_hp, 9)), Color(0.33, 0.33, 0.38, rise)); soft(Rect2(h.position, Vector2(h.size.x * o.hp / o.max_hp, 9)), Color(col, rise))
	if sim.friends(b).size() > 1: txt(Vector2(x + 88, r.position.y + 91), "%s: next ally" % Settings.key_name("m1"), 14, Look.GOLD * c, -1, Look.font, false)

func _edges() -> void:   # struck, or badly hurt
	var b := sim.bodies[me]
	if b.alive and b.poke_t > 0.0 and not sim.lit(b, b.poke):   # a blow from out of sight: which way it came from
		var way := screen(view.men[me].position + View.v3(b.poke - b.pos).normalized() * 2.0) - screen(view.men[me].position); var mid := screen(view.men[me].position + Vector3.UP * 0.8); var c := Color(1, 0.35, 0.25, clampf(b.poke_t * 1.5, 0, 1)); var n := way.normalized()
		draw_colored_polygon(PackedVector2Array([mid + n * 128, mid + n * 96 + n.orthogonal() * 24, mid + n * 104, mid + n * 96 - n.orthogonal() * 24]), c)
	var a := hurt_t * 0.9 + (0.16 + 0.08 * sin(sim.time * 5.0) if b.alive and b.hp < b.max_hp * 0.25 else 0.0)
	if sim.state == Sim.FIGHT and b.pos.distance_to(sim.map.orb) > sim.ring: a = 0.45
	if a <= 0.0: return
	for k in 5: draw_rect(Rect2(Vector2.ONE * k * 9, size - Vector2.ONE * k * 18), Color(0.85, 0.15, 0.12, a * (1.0 - k * 0.2)), false, 9)
	for f in view.men:   # arrows to foes off the screen are left out on purpose: you hear them instead
		pass

func _cursor() -> void:
	var p := get_local_mouse_position(); var c := Look.CREAM
	for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(p + v * 6, p + v * 15, Color(0, 0, 0, 0.8), 5); draw_line(p + v * 7, p + v * 14, c, 2)
	soft(Rect2(p - Vector2.ONE * 2, Vector2.ONE * 4), Look.GOLD)

func _boons() -> void:
	var b := sim.bodies[me]; cards.clear(); draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.03, 0.06, dim))
	if sim.state == Sim.BOON: txt(Vector2(size.x * 0.5, size.y * 0.2), "Choose a boon" if b.offer else "Waiting for the others", 44, Look.GOLD, 0, Look.title_font); txt(Vector2(size.x * 0.5, size.y * 0.2 + 34), "It lasts for the whole match  ·  %d s" % ceili(sim.clock), 19, Look.CREAM, 0, Look.font)
	var w := 320.0; var n := dealt.size(); var gone := clampf(took_t / 0.45, 0.0, 1.0) if not b.offer else 0.0
	for i in n:
		var r := Rect2(size.x * 0.5 - (n * w + (n - 1) * 24) * 0.5 + i * (w + 24), size.y * 0.32, w, 220); var on := hover == i
		if b.offer: cards.append(r)
		var q := clampf((boon_t - i * 0.07) / 0.22, 0.0, 1.0); var big_: float = (1.0 - pow(1.0 - q, 3.0)) * (1.0 + 0.05 * sin(q * PI)) + 0.035 * lift[i]; if q <= 0.0 and b.offer: continue
		var a := 1.0
		if gone > 0.0:   # the one I took comes forward, the others fall away
			on = dealt[i].name == took; a = 1.0 - (smoothstep(0.45, 1.0, gone) if on else smoothstep(0.0, 0.5, gone)); big_ = 1.0 + 0.12 * sqrt(gone) if on else 1.0 - 0.15 * gone
			if a <= 0.01: continue
		draw_set_transform(r.get_center() * (1.0 - big_), 0.0, Vector2.ONE * big_); _boon_card(dealt[i], r, i, on, a)   # dealt one after the other
	draw_set_transform(Vector2.ZERO)
	if sim.state == Sim.BOON: _sides()
func _boon_card(x: Dictionary, r: Rect2, i: int, on: bool, a: float) -> void:
	var b := sim.bodies[me]; var w := r.size.x; var slot: String = str(x.do[0]).get_slice(".", 0)
	soft(r.grow(3), Color(Look.GOLD if on else Color(0.42, 0.4, 0.34), a)); soft(r, Color(Color(0.17, 0.19, 0.28) if on else Color(0.1, 0.12, 0.18), a))
	if b.abil.has(slot): Icons.tile(self, b.hero, slot, r.position + Vector2(w * 0.5, 50), 34, true, a)
	else: Icons.draw(self, "hyacinthus", "f", r.position + Vector2(w * 0.5, 52), 27, Color(Look.GOLD, a))
	txt(r.position + Vector2(w * 0.5, 116), x.name, 25, Color(Look.CREAM, a), 0, Look.bold, false); para(r.position + Vector2(18, 146), x.text, 19, Color(Look.DIM.lightened(0.2), a), w - 36, true); txt(r.position + Vector2(w * 0.5, 206), str(i + 1), 17, Color(Look.GOLD, a), 0, Look.bold, false)

func _sides() -> void:   # who stands with you and who against you, while there is time to look
	var mid := Vector2(size.x * 0.5, size.y * 0.655); var q := clampf((boon_t - 0.25) / 0.35, 0.0, 1.0); var off := pow(1.0 - q, 3.0) * 160.0
	if q <= 0.0: return
	txt(mid + Vector2(0, 12), "against", 24, Color(Look.GOLD, q), 0, Look.title_font)
	for side in [-1, 1]:
		var them := sim.bodies.filter(func(o): return (o.team == sim.bodies[me].team) == (side < 0)); var i := 0
		for o in them:
			var c: Color = View.MINE if o.id == me else view.team_col(o.team); c.a = q; var at := mid + Vector2(side * (122.0 + i * 112.0 + off), -14); var r := Rect2(at - Vector2(38, 38), Vector2(76, 76)); i += 1
			soft(r.grow(4), c); face(o.hero, r); Icons.role(self, Heroes.DATA[o.hero].role, r.position + Vector2(2, 2), 13, q)
			txt(at + Vector2(0, 62), Heroes.DATA[o.hero].name, 17, Color(Look.CREAM, q), 0, Look.bold); if o.id == me: txt(at + Vector2(0, 80), "you", 15, c, 0, Look.font)

func _gui_input(_e: InputEvent) -> void: pass
func point(p: Vector2) -> void:
	hover = -1
	for i in cards.size(): if cards[i].has_point(p): hover = i
func press(p: Vector2) -> bool:
	if me < 0 or sim.state != Sim.BOON or sim.bodies[me].offer.is_empty(): return false
	point(p)
	if hover < 0: return false
	Sfx.ui("click"); boon.emit(hover); return true

func _score() -> void:
	var w := 1122.0; var at := Vector2(size.x * 0.5 - w * 0.5, size.y * 0.2); soft(Rect2(at, Vector2(w, 90 + sim.bodies.size() * 46)), Color(0.06, 0.07, 0.11, 0.94)); table(at + Vector2(24, 20), w - 48)

func table(at: Vector2, w: float) -> void:
	var cols := [["Takedowns", "kills"], ["Assists", "helps"], ["Falls", "falls"], ["Damage", "dmg"], ["Taken", "taken"], ["Healed", "heal"], ["Orbs", "orbs"], ["Points", ""]]; var star: Body = Podium.ranked(sim)[0] if sim.time > 20.0 else null
	for i in cols.size(): txt(at + Vector2(w - 704 + i * 94, 22), cols[i][0], 16, Look.DIM, 0, Look.font, false)
	var y := 36.0
	for t in 2:
		var team := view.side() if t == 0 else 1 - view.side()
		for b in sim.bodies:
			if b.team != team: continue
			soft(Rect2(at + Vector2(0, y), Vector2(w, 42)), Color(view.team_col(team), 0.2 if b.id != me else 0.38)); face(b.hero, Rect2(at + Vector2(6, y + 3), Vector2(36, 36))); Icons.role(self, b.d.role, at + Vector2(62, y + 21), 13.0); txt(at + Vector2(84, y + 28), b.name + ("  (you)" if b.id == me else ""), 19, Look.CREAM, -1, Look.bold, false)
			for i in cols.size(): txt(at + Vector2(w - 704 + i * 94, y + 28), str(roundi(b.tally[cols[i][1]] if cols[i][1] else Podium.worth(b, sim.state == Sim.DONE and sim.score[b.team] > sim.score[1 - b.team]))) + ("  MVP" if b == star and cols[i][1] == "" else ""), 19, Look.CREAM if cols[i][1] else Look.GOLD, 0, Look.font, false)
			y += 46
		y += 8

func swapped() -> void: lag.erase(me); deny.clear(); ready_t.clear(); nums = nums.filter(func(n): return n.id != me)

func _over_bar(dt: float) -> void:
	var now := -1
	if me >= 0 and not Settings.pad and sim.state in [Sim.FIGHT, Sim.READY, Sim.OVER] and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): for i in SHOW.size(): if slot_rect(i).grow_individual(4, 4, 4, 26).has_point(get_local_mouse_position()): now = i
	over_t = over_t + dt if now == over_slot else 0.0; over_slot = now

func _card(i: int) -> void:      # what the ability under the cursor does
	var b := sim.bodies[me]; var a: Dictionary = b.abil[SHOW[i]]; var w := 470.0; var tall := Look.font.get_multiline_string_size(a.text, HORIZONTAL_ALIGNMENT_LEFT, w - 32, 17).y; var small := Heroes.facts(a); var tall2 := Look.font.get_multiline_string_size(small, HORIZONTAL_ALIGNMENT_LEFT, w - 32, 15).y if small else 0.0
	var h := 48.0 + tall + (tall2 + 8.0 if small else 0.0) + 12.0; var q := slot_rect(i); var at := Vector2(clampf(q.get_center().x - w * 0.5, 12, size.x - w - 12), slot_rect(0).position.y - 58.0 - h)
	soft(Rect2(at, Vector2(w, h)).grow(2), Look.GOLD.darkened(0.35)); soft(Rect2(at, Vector2(w, h)), Color(0.06, 0.07, 0.11, 0.97))
	txt(at + Vector2(16, 29), a.name, 21, Look.CREAM, -1, Look.bold, false); txt(at + Vector2(w - 16, 28), Settings.key_name(SHOW[i]), 17, Look.GOLD, 1, Look.bold, false)
	para(at + Vector2(16, 54), a.text, 17, Color(0.86, 0.86, 0.82), w - 32)
	if small: para(at + Vector2(16, 54 + tall + 8), small, 15, Look.GOLD, w - 32)

func _help() -> void:
	var b := sim.bodies[me]; var w := 760.0; var at := Vector2(24, 84); soft(Rect2(at, Vector2(w, 44 + SHOW.size() * 70)), Color(0.06, 0.07, 0.11, 0.93)); txt(at + Vector2(18, 32), b.d.name, 26, Look.GOLD, -1, Look.title_font, false)
	for i in SHOW.size():
		var a: Dictionary = b.abil[SHOW[i]]; var y := 46.0 + i * 70; Icons.tile(self, b.hero, SHOW[i], at + Vector2(40, y + 28), 26)
		txt(at + Vector2(76, y + 18), "%s  [%s]" % [a.name, Settings.key_name(SHOW[i])], 18, Look.CREAM, -1, Look.bold, false); txt(at + Vector2(w - 16, y + 18), Heroes.facts(a), 14, Look.GOLD, 1, Look.font, false); para(at + Vector2(76, y + 40), a.text, 16, Look.DIM.lightened(0.2), w - 96)
