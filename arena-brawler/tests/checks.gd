extends SceneTree
## Every ability of every champion, pressed the way a player presses it, must do what its numbers say.
var bad := 0
func ok(c: bool, what: String) -> void: if not c: bad += 1; print("WRONG  ", what)
func arena(h: String) -> Sim:
	var s := Sim.new("olympus", 3); s.use_boons = false; s.practice = true
	s.add(h, 0); s.add("persephone", 0); s.add("raijin", 1); s.add("thoth", 1); s.begin(); s.state = Sim.FIGHT; s.clock = 1.0
	s.bodies[0].pos = Vector2(-6, 4); s.bodies[1].pos = Vector2(-7.5, 4); s.bodies[2].pos = Vector2(-4.2, 4); s.bodies[3].pos = Vector2(-1, 4)
	return s
func _init() -> void:
	for h in Heroes.every(): for sl in Body.SLOTS: ok(Signs.has(h + "_" + sl), h + " " + sl + " has no icon"); var lk: String = Heroes.DATA[h][sl].get("look", ""); ok(lk == "" or lk in Art.SHOTS or lk in Net.INK, h + " unknown look " + lk); ok(Heroes.DATA[h][sl].get("snd", "beat") in Sfx.names, h + " unknown sound " + str(Heroes.DATA[h][sl].get("snd")))
	for h in Heroes.every():
		for slot in Body.SLOTS:
			var s := arena(h); var b := s.bodies[0]; var a: Dictionary = b.abil[slot]; b.energy = b.full
			for o in s.bodies: o.hp = o.max_hp - 40.0
			if slot == "e" and h == "ah_puch": s.status(s.bodies[2], "rot", 3.0, 3.0, b)
			if a.kind == "recall": for k in 4: s.zone(b, Kits.BLADE, Vector2(-1.5, 4 + k * 0.2))
			var hp0 := s.bodies[2].hp + s.bodies[3].hp; var mine := b.hp + s.bodies[1].hp; var from := b.pos; var far := 0.0; var seen := {}
			for k in 200:
				b.cmd.aim = s.bodies[2].pos if a.kind != "friend" and a.kind != "fetch" else s.bodies[1].pos
				if a.kind in ["blink", "leap"] and a.has("leave") and not a.get("land", {}).has("fx"): b.cmd.aim = Vector2(-6, -1)   # off to the side, so nobody is jostled out of what is left behind
				if a.get("shape", "") == "ring": b.cmd.aim += Vector2(0, (a.rad + a.hole) * 0.5)   # its middle is empty
				if a.get("shape", "") == "lane" and a.has("heal"): b.cmd.aim = Vector2(-5.1, 4)   # a narrow one: between friend and foe
				if a.get("shape", "") == "roads" and a.has("heal"): b.cmd.aim = b.pos + (s.bodies[2].pos - b.pos).normalized() * 0.5   # you where they meet, the foe down one of them
				if k == 60 and a.get("leave", {}).get("trap", false): s.bodies[2].pos = from   # somebody has to walk into it
				b.cmd.press = 1 << Body.SLOTS.find(slot) if k == 2 else 0; s.step(); far = maxf(far, b.pos.distance_to(from))   # afterwards they drift clear of whoever they reached
				for o in s.bodies: for n in o.st: seen[str(o.team) + n] = true
				for e in s.ev: if e[0] == "loose": seen["loose"] = true
				s.ev.clear()
			var id := "%s %s %s" % [h, slot, a.name]
			if a.has("riposte"): ok(Ward.SIGNS.has(Heroes.base(h)) or Ward.SIGNS.has(h), id + ": nothing of their own goes round while they wait")
			ok(seen.has("loose"), id + ": never went off")
			var hurts: bool = a.kind != "join" and (a.get("dmg", 0.0) > 0.0 or a.get("land", {}).get("dmg", 0.0) > 0.0 or a.get("blade", {}).get("dmg", 0.0) > 0.0 or a.get("spit", {}).get("dmg", 0.0) > 0.0 or a.get("leave", {}).get("dmg", 0.0) > 0.0)
			ok(not hurts or s.bodies[2].hp + s.bodies[3].hp < hp0 - 2.0, id + ": no damage")
			ok(not (a.get("heal", 0.0) > 0.0 and not a.kind in ["seed", "shot"]) or b.hp + s.bodies[1].hp > mine + 1.0, id + ": mended nobody")
			ok(not a.kind in ["leap", "blink", "dash"] or far > 0.4, id + ": went nowhere")
			for x in a.get("fx", a.get("land", {}).get("fx", [])) + ([["root"]] if a.has("blade") else []): ok(seen.has("1" + x[0]), id + ": foe never had " + x[0])
			if a.has("lure"): ok(seen.has("1lure"), id + ": lured nobody")
			for x in a.get("gift", []) + a.get("own", []): ok(seen.has("0" + x[0]), id + ": friend never had " + x[0])
			if slot != "m1": ok(b.cd[slot] > 0.0 or a.get("cd", 0.0) < 3.3, id + ": no cooldown")
			if a.get("cost", 0.0) >= 100.0: ok(b.energy < 60.0, id + ": cost nothing")
	# counters, blocks, rebounds
	var s := arena("xochipilli"); var x := s.bodies[0]; s.status(x, "counter", 1.0); s.touch(s.bodies[2], x, {"dmg": 10.0}, Vector2.LEFT); ok(s.bodies[2].has("charm") and x.hp == x.max_hp, "Encore charms the attacker")
	s = arena("thoth"); x = s.bodies[0]; s.status(x, "aegis", 1.5); s.shot(s.bodies[2], s.bodies[3].abil.m1, Vector2.LEFT); for k in 60: s.step()
	ok(s.bodies[2].hp < s.bodies[2].max_hp and x.hp == x.max_hp, "Moon Disc throws shots back")
	s = arena("persephone"); x = s.bodies[0]; var home := x.pos; x.cmd.aim = Vector2(-14, 4); x.cmd.press = 4; for k in 60: s.step()
	ok(x.pos.distance_to(home) > 3.0, "Seed carries her away"); x.cmd.press = 4; for k in 30: s.step()
	ok(x.pos.distance_to(home) < 0.8, "Seed brings her back")
	# pairs, passengers, blades
	s = Sim.new("olympus", 3); s.use_boons = false; s.practice = true; for h in ["hou_yi", "chang_e", "charon", "achilles", "patroclus"]: s.add(h, 0)
	s.add("raijin", 1); s.begin(); s.state = Sim.FIGHT; s.clock = 1.0; for k in 6: s.bodies[k].pos = Vector2(-7 + k * 2.4, 5)
	s.step(); ok(s.bodies[0].has("pair") and s.bodies[1].has("pair"), "lovers together walk faster")
	s.bodies[1].pos = Vector2(8, 5); s.bodies[0].cmd.aim = Vector2(8, 5); s.bodies[0].cmd.press = 2; for k in 60: s.step()
	ok(s.bodies[0].pos.distance_to(s.bodies[1].pos) < 2.5 and s.bodies[1].has("shield"), "Cross the Sky reaches her")
	var rider := s.bodies[3]; s.bodies[2].pos = Vector2(-7, 4); rider.pos = Vector2(-7, 5.2); s.bodies[2].cmd.move = Vector2.RIGHT; s.bodies[2].cmd.press = 4; for k in 45: s.step()
	ok(rider.pos.x > -3.0, "Charon carries a friend: %s, boat %s" % [rider.pos, s.bodies[2].pos])
	s.bodies[4].hp = 1.0; s.hurt(s.bodies[4], 5.0, s.bodies[5]); ok(rider.has("fury"), "Achilles rages")
	# shapes and height
	var ring := {"shape": "ring", "rad": 3.0, "hole": 1.0}; ok(Form.out(ring, 3.0, Vector2.RIGHT, Vector2.ZERO) > 0.0 and Form.out(ring, 3.0, Vector2.RIGHT, Vector2(2, 0)) < 0.0, "a ring is empty in the middle")
	var every := arena("thor").bodies[0]; for n in Net.STATUS: every.st[n] = {"t": 1.0, "p": 1.0, "by": 0, "all": 1.0, "at": Vector2.ONE}
	var wire := StreamPeerBuffer.new(); Net._put_body(wire, every); wire.seek(0); var there := Net._get_body(wire); ok(there.st.size() == Net.STATUS.size() and wire.get_position() == wire.get_size(), "a friend's computer misreads statuses")
	var ways := {"shape": "roads", "rad": 4.0, "thin": 0.8}; ok(Form.out(ways, 4.0, Vector2.RIGHT, Vector2(3, 0)) < 0.0 and Form.out(ways, 4.0, Vector2.RIGHT, Vector2(-3, 0)) > 0.0 and Form.out(ways, 4.0, Vector2.RIGHT, Vector2.from_angle(TAU / 3.0) * 3.0) < 0.0, "three roads, with nothing between them")
	var sg := arena("mephisto"); var me_ := sg.bodies[0]; var him := sg.bodies[2]; sg.status(him, "pact", 0.5, 0.4, me_); sg.hurt(him, 50.0, me_); var owes := him.hp
	for k in 40: sg.step()
	ok(absf(owes - him.hp - 20.0) < 0.5, "a contract asks for %.1f instead of 20" % (owes - him.hp)); ok(not him.has("pact"), "a contract never ends")
	var w0 := me_.pos; var w1 := him.pos; me_.cmd.aim = w1; Kits.go(sg, me_, "ex2", me_.abil.ex2)
	for k in 20: sg.step()
	ok(me_.pos.distance_to(w1) < 1.2 and him.pos.distance_to(w0) < 1.2, "no trade was made")
	var bar := {"shape": "lane", "rad": 3.0, "thin": 0.5}; ok(Form.out(bar, 3.0, Vector2.DOWN, Vector2(0, 2.5)) < 0.0 and Form.out(bar, 3.0, Vector2.DOWN, Vector2(2.5, 0)) > 0.0, "a lane lies the way it is turned")
	for tall in [false, true]:
		s = arena("zeus"); x = s.bodies[2]; x.move = {"kind": "leap", "from": x.pos, "to": x.pos, "t": 0.0, "all": 9.0, "a": {}, "slot": ""}; s.zone(s.bodies[0], {"kind": "zone", "rad": 2.0, "delay": 0.1, "dmg": 10.0, "push": 3.0, "tall": tall}, x.pos)
		for k in 12: s.step()
		ok((x.hp < x.max_hp) == tall and x.move.get("kind", "") == "leap", "only tall storms reach leapers, and they do not stop them")
	for h in Heroes.every(): var fb := Body.new(); fb.setup(h); for sl in Body.SLOTS: ok(Form.of(fb.abil[sl].n).name == fb.abil[sl].name, "ability numbers")
	# recovery cap, boons
	s = arena("raijin"); x = s.bodies[0]; s.hurt(x, 150.0, s.bodies[2]); s.heal(x, 500.0, x); ok(absf(x.hp - (x.max_hp - 150.0 + Sim.RECOVER)) < 0.1, "old wounds stay")
	for h in Heroes.every():
		for l in [Heroes.DATA[h].boons, Heroes.COMMON]:
			for bn in l:
				var b := Body.new(); b.setup(h); var before := str(b.abil) + str([b.max_hp, b.dmg_mul, b.heal_mul, b.speed_mul, b.drain, b.energy]); Heroes.apply(b, {"do": bn[2]}); ok(before != str(b.abil) + str([b.max_hp, b.dmg_mul, b.heal_mul, b.speed_mul, b.drain, b.energy]), h + " boon does nothing: " + bn[0])
		for sl in Body.SLOTS: Heroes.facts(Heroes.DATA[h][sl])
	_calling_off(); _counters(); _brimming(); _sight(); _ground(); _walls(); _finding(); _changing(); _sweeps(); _woes(); _gifts(); _grounds(); _landings(); _presses(); _lessons(); _calls(); _chains(); _icons(); _rivers(); _again(); _ambrosia(); _watching(); _runes(); _codex(); _blame()
	print("checks done, %d wrong" % bad); quit()

func _sight() -> void:   # a cone ahead, blocked by what stands there; the darkness on the floor must agree
	for m in MapData.ALL:
		var av := ArenaView.new(); root.add_child(av); av.build(MapData.new(m)); var mp := av.map
		for r in mp.rows: for c in mp.cols: if mp.at(c, r) != " ": ok(Geometry2D.is_point_in_polygon(mp.pos(c, r), av.slab), "%s: no floor under %d %d" % [m, c, r])
		av.queue_free()
		var s := Sim.new(m, 3); var b := s.add("thoth", 0); var pal := s.add("raijin", 0); var foe := s.add("ra", 1); s.begin(); s.state = Sim.FIGHT; var rng := RandomNumberGenerator.new(); rng.seed = 7; var wrong := 0; var hidden := 0
		b.pos = s.map.orb + Vector2(0, 3.5 if m == "yggdrasil" else 5.0); b.face = Vector2.UP; foe.pos = b.pos + Vector2(0, -3); ok(s.shown(b, foe), m + ": a foe right ahead is hidden")
		foe.pos = b.pos + Vector2(0, 4); ok(not s.shown(b, foe), m + ": a foe behind is seen"); foe.pos = b.pos + Vector2(0, 1.5); ok(s.shown(b, foe), m + ": a foe at your back is not felt")
		foe.pos = b.pos + Vector2(0, 4); pal.pos = foe.pos + Vector2(2, 0); pal.face = Vector2.LEFT; ok(not s.shown(b, foe), m + ": friends share sight unasked"); s.shared = true; ok(s.shown(b, foe), m + ": shared sight does nothing"); s.shared = false
		b.alive = false; ok(s.shown(b, foe), m + ": the fallen do not watch through a friend"); b.alive = true
		for k in 1500:
			var p := s.map.orb + Vector2(rng.randf_range(-13, 13), rng.randf_range(-10.5, 10.5)); var q := s.map.orb + Vector2(rng.randf_range(-13, 13), rng.randf_range(-10.5, 10.5))
			if s.map.solid(p, 0.45) or s.map.solid(q, 0.05): continue
			var a := (q - p).angle(); var far := s.map.fan(p, a, TAU * 179.0 / 180.0, 180)[0]; var free := s.map.sight(p, q); hidden += int(not free)
			if free != (far > p.distance_to(q)): wrong += 1
		ok(wrong < 24, "%s: the darkness and the rules disagree %d times" % [m, wrong]); ok(hidden > 60, m + ": nothing hides anyone")
		b.pos = s.map.orb + Vector2(0, 5); b.face = Vector2.UP; foe.pos = b.pos + Vector2(0, 7)   # what a guest is told
		var net := Net.new(); net.sim = s; var one := net._snap(b); foe.pos += Vector2(1, 0.4); foe.hp -= 50; ok(one == net._snap(b), m + ": a guest is told about a foe out of sight"); foe.pos = b.pos + Vector2(0, -3); ok(one.size() < net._snap(b).size(), m + ": a guest is not told about a foe in sight"); net.free()

func _woes() -> void:   # whoever can hold somebody by the feet does it with something that exists, and every sign can be made
	for h: String in Woe.HOLDS: ok(h in Heroes.every() and Woe.TONES.has(Woe.HOLDS[h]), "%s holds people with something" % h)
	for w: String in Woe.TONES: var o := Woe._bond(w); ok(o.get_child_count() > 2, "%s has a shape" % w); o.free()
	for n: String in Woe.HEAD: var o := Woe._sign(n); ok(o.get_child_count() > 0, "%s has a sign" % n); o.free()
func _grounds() -> void:   # a look that nobody can send to the other players would show as nothing there; and no two champions leave the same patch, bar those who belong together
	var by := {}
	for h: String in Heroes.every(): for s: String in Body.SLOTS:
		var a: Dictionary = Heroes.DATA[h][s]; if a.get("kind", "") != "zone": continue
		var l: String = a.get("look", ""); ok(l in Net.INK, "%s.%s: %s can be sent" % [h, s, l]); if not by.has(l): by[l] = {}
		by[l][h] = true
	for l: String in ["pool", "vapour", "cloud", "fire", "flowers", "ink", "sand", "mist", "moon", "xibalba"]: ok(by.get(l, {}).size() < 2, "%s belongs to one champion" % l)
func _lessons() -> void:   # the first steps can be done from one end to the other, by every champion
	for h in Heroes.every():
		var s := Sim.new("olympus", 1); var b := s.add(h, 0); s.add("asag", 1); s.state = Sim.FIGHT; b.pos = s.map.orb + Vector2(0, 5); var foe: Body = s.bodies[1]; var l := Lessons.new(); var t := 0
		while not l.done() and t < 4000:
			t += 1; b.energy = b.full; b.hp = b.max_hp; foe.hp = foe.max_hp; foe.pos = b.pos + Vector2(2.0, 0); b.cmd.aim = foe.pos; b.cmd.move = Vector2(0, 1 if t % 60 < 30 else -1) if l.at == 0 else Vector2.ZERO
			b.cmd.hold = 1 if l.at == 1 else 0; b.cmd.press = 0
			if l.at > 1 and t % 10 == 0: b.cmd.press = 1 << Body.SLOTS.find(Lessons.ALL[l.at][3][0])
			s.step(); l.hear(s.ev, b, 1.0 / 60.0); s.ev.clear()
		ok(l.done(), "%s gets through the first steps (stopped at %d)" % [h, l.at])

func _presses() -> void:   # no press is lost while the hands are full, and none comes back long after
	var s := Sim.new("olympus", 1); var b := s.add("achilles", 0); s.add("asag", 1); s.state = Sim.FIGHT; b.pos = s.map.orb + Vector2(0, 4); s.bodies[1].pos = b.pos + Vector2(6, 0)
	var press := func(slot: String): b.cmd.press = 1 << Body.SLOTS.find(slot)
	b.cmd.aim = b.pos + Vector2(4, 0); press.call("q"); s.step(); ok(b.cast.get("slot", "") == "q", "the spear is being thrown"); press.call("space"); var went := false
	for i in 50: s.step(); went = went or b.cd.space > 0.0
	ok(went, "a leap asked for early in the throw comes after it")
	for i in 900: s.step()
	b.st["stun"] = {"t": 0.15, "p": 1.0, "by": 1, "all": 0.15}; press.call("q"); went = false
	for i in 20: s.step(); went = went or b.cast.get("slot", "") == "q"
	ok(went, "a throw asked for as the stun ends happens")
	for i in 900: s.step()
	b.st["stun"] = {"t": 1.0, "p": 1.0, "by": 1, "all": 1.0}; press.call("q"); went = false
	for i in 80: s.step(); went = went or b.cast.get("slot", "") == "q"
	ok(not went, "but not one asked for long before")
func _landings() -> void:   # what stands where an ability came down belongs to one champion, and the game knows how to send it
	var by := {}
	for h: String in Heroes.every(): for s: String in Body.SLOTS: for a: Dictionary in [Heroes.DATA[h][s], Heroes.DATA[h][s].get("leave", {})]:
		var l: String = a.get("boom", ""); if not Holds.SECS.has(l): continue
		ok(l in Sim.LANDS, "%s.%s: %s is a landing" % [h, s, l]); if not by.has(l): by[l] = {}
		by[l][h] = true
	for l: String in by: ok(l in ["frost", "roots", "hands", "coils", "net"] or by[l].size() < 2, "%s belongs to one champion" % l)
func _gifts() -> void:   # a gift of its own belongs to an ability that sends one across, and there is a shape for it
	var s := Sim.new("olympus", 1)
	for k: String in Gifts.OWN:
		var h := k.get_slice(".", 0); ok(h in Heroes.every(), "%s is somebody's" % k); var b: Body = s.add(h, 0); var a: Dictionary = b.abil.get(k.get_slice(".", 1), {})
		ok(a.get("kind", "") == "friend" and not a.has("speed") and Sim._which(b, a) == k.get_slice(".", 1), "%s goes across to a friend" % k)
		var o := Gifts.piece(Gifts.OWN[k][0], Color.RED, Color.BLUE); ok(o.get_child_count() > 0, "%s has a shape" % k); o.free()
func _finding() -> void:   # everybody has a number of their own and can be found by name and by pantheon
	ok(Heroes.ADDED.size() == Heroes.ORDER.size(), "the numbered list and the roster differ")
	for h in Heroes.ORDER: ok(Heroes.number(h) > 0 and Heroes.ADDED.count(h) == 1, h + " has no number"); ok(Heroes.DATA[h].from in Heroes.PANTHEON, h + " has no pantheon"); ok(Finder.fits(h, Heroes.DATA[h].name), h + " is not found by name")
	ok(Finder.fits("thoth", "egypt") and Finder.fits("tuer_shen", "tuer") and not Finder.fits("thoth", "greek") and Finder.fits("arthur", "camelot tank"), "searching finds the wrong champions")
func _changing() -> void:   # Cú Chulainn's ultimate makes somebody else of him, with the same boons and runes, until the match is over
	var s := arena("cu_chulainn"); var b := s.bodies[0]; Runes.wear(b, [1, 1, 1]); b.boons = ["Sharp Point"]; b.hp = b.max_hp * 0.5; b.energy = 100.0; ok(not b.ready("f"), "his ultimate costs no more than others")
	b.energy = b.full; b.cmd.press = 1 << 8; for i in 70: s.step(); b.cmd.press = 0
	ok(b.hero == "riastrad" and b.energy < 20.0 and absf(b.hp / b.max_hp - 0.5) < 0.12, "the change went wrong: %s %.0f %.0f/%.0f" % [b.hero, b.energy, b.hp, b.max_hp]); ok(b.abil.m1.dmg > Heroes.DATA.riastrad.m1.dmg, "boons are lost in the change")
	b.fresh(); ok(b.hero == "riastrad", "the change wears off between rounds"); ok(Heroes.base(b.hero) == "cu_chulainn", "nobody knows who he was")
func _sweeps() -> void:   # every sweep that has a look of its own is a sweep somebody has, and none that isn't a plain cut is forgotten
	for k: String in Bursts.SWEEPS: ok(Heroes.DATA.get(k.get_slice(".", 0), {}).get(k.get_slice(".", 1), {}).get("kind", "") == "swing", k + " is no sweep")
	for h in Heroes.every():
		for s in Heroes.DATA[h]:
			var a: Variant = Heroes.DATA[h][s]
			if a is Dictionary and a.get("kind", "") == "swing" and s != "m1" and a.cone > 20.0 and not (a.has("puff") or a.has("silent") or a.has("beam")): ok(Bursts.SWEEPS.has("%s.%s" % [h, s]), "%s.%s looks like any other sweep" % [h, s])
func _walls() -> void:   # they always stand, and fade only for what the player can see
	var av := ArenaView.new(); root.add_child(av); av.build(MapData.new("olympus")); var cam := Camera3D.new(); root.add_child(cam)
	var x: Dictionary = av.blocks.filter(func(b): return not b.floor.is_empty())[0]
	var go := func(men: Array, lit: Callable): for i in 60: av.part(cam, men, lit, 1.0 / 60)
	go.call([], func(_p): return false); ok(av.blocks.all(func(b): return b.a == 1.0), "a wall fades though nothing in sight is behind it")
	go.call([], func(q): return q in x.floor); ok(is_equal_approx(x.a, ArenaView.THIN) and x.node.position.y == 0.0, "a wall doesn't fade for ground in sight")
	go.call([], func(_p): return false); ok(x.a == 1.0 and x.skins.all(func(s): return s[1] >= 0 or s[0].material_override == s[2]), "a wall doesn't come back")
	x = av.blocks.filter(func(b): return b.spots.size() == 1)[0]; var q0: Vector2 = x.spots[0]; var eye := Vector3(q0.x, 15, q0.y + 9)
	ok(av.hides(x, Vector3(q0.x, 0, q0.y - x.wide - 0.5), eye) and not av.hides(x, Vector3(q0.x, 0, q0.y + x.wide + 0.5), eye), "a wall doesn't know who is behind it"); cam.free(); av.free()
func _ground() -> void:   # fair ground, rooms that hide each other, and what an altar gives
	for id in MapData.ALL:
		var m := MapData.new(id); ok(m.altars.size() == 2 and m.spawns[0].size() == 9 and m.spawns[1].size() == 9, id + ": altars or rooms are missing")
		for r in m.rows: for c in m.cols:
			var here := m.at(c, r); var there := m.at(m.cols - 1 - c, m.rows - 1 - r); ok(there == {"1": "2", "2": "1", ",": there, ".": there}.get(here, here) and (here in ",.") == (there in ",."), "%s: %d %d gives one side better ground" % [id, c, r])
		for i in 3: for j in 3: ok(not m.sight(m.spawns[0][i], m.spawns[1][j]), id + ": the rooms see each other")
		for a in m.altars: ok(not m.blocked(a, 0.6) and m.astar.get_id_path(Vector2i(m.spawns[0][0].round()), Vector2i(a.round())).size() > 1, id + ": an altar out of reach")
	var s := arena("thor"); var b := s.bodies[0]; var foe := s.bodies[2]; var pal := s.bodies[1]; var a: Dictionary = s.altars[0]
	for x in s.bodies: x.pos = s.map.orb + Vector2(x.id, 6); x.energy = 0.0
	a.t = 0.0; b.pos = a.pos; foe.pos = a.pos + Vector2(1.2, 0)
	for k in 200: s._altars(Sim.DT)
	ok(a.k == 0.0 and b.energy == 0.0, "an altar is claimed with a foe on it"); foe.pos = s.map.orb
	for k in 130: s._altars(Sim.DT)
	ok(is_equal_approx(b.energy, 25.0) and pal.energy == 0.0 and a.t > 20.0, "an altar gave %.0f energy" % b.energy)

func _ambrosia() -> void:   # a blow on the ambrosia shows, once, and only to those who look
	var o := OrbView.new(); o.follow(60.0, true, 0.0, 0.016); ok(o.visible and o.num_t > 1.0, "fresh ambrosia looks struck")
	o.follow(46.0, true, 0.0, 0.016); ok(o.hp == 46.0 and o.num_t < 0.1 and o.flash.albedo_color.a > 0.5 and o.lag > 46.0, "a blow on the ambrosia does not show")
	o.follow(40.0, true, 0.0, 0.016); ok(is_equal_approx(o.sum, 20.0), "blows on the ambrosia do not add up")
	for k in 60: o.follow(40.0, true, 0.0, 0.016)
	o.follow(20.0, false, 0.0, 0.016); ok(o.hp == 40.0 and o.num_t > 0.5, "blows on the ambrosia show out of sight")
	o.follow(20.0, true, 0.0, 0.016); ok(o.hp == 20.0, "the ambrosia stays wrong when looked at"); o.follow(0.0, false, 0.0, 0.016); ok(not o.visible, "broken ambrosia is still there"); o.free()

func _icons() -> void:   # at a glance: no two abilities of a champion share a colour, or a drawing
	for h in Heroes.every():
		var pics := Body.SLOTS.map(func(sl): var i := Signs.picture(h + "_" + sl); i.resize(24, 24, Image.INTERPOLATE_LANCZOS); return i)
		for i in Body.SLOTS.size():
			for j in i:
				var p: String = Body.SLOTS[i]; var q: String = Body.SLOTS[j]; ok(Icons.hue(h, p) != Icons.hue(h, q), "%s: %s and %s have one colour" % [h, p, q])
				var x: Image = pics[i]; var y: Image = pics[j]; var both := 0; var any := 0
				for v in 24: for u in 24: var e := x.get_pixel(u, v).a > 0.5; var o := y.get_pixel(u, v).a > 0.5; both += int(e and o); any += int(e or o)
				ok(both < any * 0.8, "%s: %s and %s look alike" % [h, p, q])

func _again() -> void:   # who falls under Morana's care gets up once, and once only
	var s := arena("morana"); var b := s.bodies[0]; var f := s.bodies[1]; var foe := s.bodies[2]; s.status(f, "reborn", 6.0, 70.0, b); s.hurt(f, 9999.0, foe)
	ok(f.alive and f.hp > 30.0 and not f.has("reborn"), "reborn: did not get up"); ok(s.ev.any(func(e): return e[0] == "reborn"), "reborn: nobody was told")
	for k in 90: s.step()
	s.hurt(f, 9999.0, foe); ok(not f.alive, "reborn: got up twice")
func _rivers() -> void:   # a river carries foes, a broom clears the floor, a blindfold shortens sight, skis keep you moving
	var s := arena("sequana"); var b := s.bodies[0]; var x := s.bodies[2]; b.pos = Vector2(-2, 0) + s.map.orb + Vector2(0, 5); x.pos = b.pos + Vector2(2, 0); b.face = Vector2.RIGHT; b.cmd.aim = x.pos; x.cmd.move = Vector2.ZERO
	var from := x.pos; var z := s.zone(b, b.abil.e, x.pos)
	for k in 60: s.step()
	ok(x.pos.x > from.x + 0.8 or s.map.solid(from + Vector2(1.0, 0), 0.5), "the current carried a foe %.1f m" % (x.pos.x - from.x))
	s = arena("itztlacoliuhqui"); b = s.bodies[0]; x = s.bodies[2]; s.zone(x, x.abil.m1.merged({"kind": "zone", "rad": 1.0, "life": 9.0, "look": "fire"}, true), b.pos + b.face * 1.5); var n := s.zones.size(); Kits.go(s, b, "q", b.abil.q); ok(n == 1 and s.zones.is_empty(), "the broom left something on the floor")
	x.pos = b.pos + b.face * 5.0; var saw := s.shown(b, x); s.status(b, "blind", 1.0, 0.0, x); ok(not s.shown(b, x) and (saw or not s.map.sight(b.pos, x.pos)), "a blindfold hides nothing")
	b = Body.new(); b.setup("skadi"); b.alive = true; b.cast = {"slot": "m1", "t": 1.0, "all": 1.0}; var slow := b.speed(); b.st["glide"] = {"t": 1.0, "p": 0.0, "by": 0, "all": 1.0}; ok(b.speed() > slow * 1.5, "skis do not help")

func _chains() -> void:   # blows in order, each one lands; dear abilities are ready again at once; every sound exists
	for h in Heroes.every():
		ok(Chains.OF.has(h), h + " has no way of attacking"); ok(Chains.fights(h) == (Heroes.DATA[h].m1.kind == "swing"), h + " swings what is thrown")
		var s := arena(h); var b := s.bodies[0]; var foe := s.bodies[2]; s.bodies[3].pos = Vector2(9, -5); foe.max_hp = 9999.0; foe.hp = 9999.0; var steps := []; var hit := 0
		for k in 400:
			foe.pos = b.pos + Vector2(1.6, 0); foe.st.clear(); b.cmd.aim = foe.pos; b.cmd.hold = 1; var was := foe.hp; s.step()
			for e in s.ev: if e[0] == "swing": steps.append(e[5]); hit += int(foe.hp < was)
			s.ev.clear()
		if Chains.fights(h):
			ok(steps.size() >= 5 and hit == steps.size(), "%s: %d blows, %d land" % [h, steps.size(), hit])
			for k in steps.size(): ok(steps[k] == k % Chains.size(h), h + ": blows out of order"); 
			b.cmd.hold = 0
			for k in 100: s.step()
			ok(b.combo == 0, h + ": the chain does not start over")
		for sl in Body.SLOTS:
			var a: Dictionary = b.abil[sl]; var long: float = a.stream[0] * a.stream[1] if a.has("stream") else 0.0
			if a.get("cost", 0.0) > 0.0 and a.cost < 100.0: ok(a.get("cd", 0.0) <= maxf(1.0, long + 0.3), "%s %s costs energy and still makes you wait" % [h, sl])
			if a.has("snd"): ok(ResourceLoader.exists("res://sounds/%s.ogg" % a.snd), "no sound " + a.snd)
			ok(ResourceLoader.exists("res://sounds/%s.ogg" % Sfx.impact(h, a).trim_suffix("+")), "no impact for " + h)
		ok(ResourceLoader.exists("res://sounds/ult_%s.ogg" % h), "no theme for " + h)
		if Chains.fights(h): ok(ResourceLoader.exists("res://sounds/swing_%s_end.ogg" % h), "no swing for " + h)
	var s := arena("hun_batz"); s.bodies[3].pos = Vector2(-2.6, 6); s.bodies[0].energy = 100.0; s.bodies[0].cmd.aim = s.bodies[2].pos; var hops := 0
	for k in 200:
		s.bodies[0].cmd.press = 1 << Body.SLOTS.find("f") if k == 2 else 0; s.step(); hops += s.ev.filter(func(e): return e[0] == "hop").size(); s.ev.clear()
	ok(hops >= 3, "the howlers do not leap on")

func _calls() -> void:   # call-outs: who hears them, and what bots make of them
	var s := Sim.new("olympus", 5); var b := s.add("thoth", 0); var pal := s.add("raijin", 0); var foe := s.add("ra", 1); s.begin(); s.state = Sim.FIGHT; b.human = true
	b.pos = s.map.orb + Vector2(0, 5); b.face = Vector2.UP; foe.pos = b.pos + Vector2(0, -3); b.cmd.aim = foe.pos; b.cmd.press = Sim.MARK; s.ev.clear(); s.step()
	var l := s.ev.filter(func(e): return e[0] == "mark"); ok(l.size() == 1 and l[0][2] == foe.id, "a call-out does not mark the foe pointed at"); ok(b.want == "", "a call-out presses an ability")
	if l: ok(s.noticed(pal, l[0]) != null and s.noticed(foe, l[0]) == null, "call-outs reach the wrong side")
	b.cmd.press = Sim.MARK; s.ev.clear(); s.step(); ok(not s.ev.any(func(e): return e[0] == "mark"), "call-outs can be spammed")
	foe.pos = b.pos + Vector2(0, 5); ok(not s.shown(b, foe), "seen from behind"); s.status(b, "watch", 1.0, 0.0, b); ok(s.shown(b, foe), "the watchman's friends do not see behind them"); b.st.erase("watch")
	b.mark_t = 0.0; foe.pos = b.pos + Vector2(0, 5); b.cmd.aim = foe.pos; b.face = Vector2.UP; s.mark(b, foe.pos); ok(s.marks[0].foe == -1, "a call-out gives away a foe out of sight")
	var br := Brain.new(pal, s, 1); pal.pos = b.pos + Vector2(6, 0); pal.face = Vector2.UP; s.marks[0].pos = b.pos + Vector2(-5, 0); foe.pos = s.map.spawns[1][0]; pal.poke_t = 0.0; br._look(); ok(br.trail == s.marks[0].pos, "a bot ignores a person's call-out")
	s.marks = [{}, {}]; pal.mark_t = 0.0; foe.pos = b.pos + Vector2(0, 4); pal.pos = b.pos + Vector2(0, 7); pal.face = Vector2.UP; b.face = Vector2.UP; br._look(); ok(s.marks[0].get("foe", -1) == foe.id, "a bot does not warn of a foe behind you")

func _watching() -> void:   # the fallen look through a friend, and can choose which
	var s := Sim.new("olympus", 5); var b := s.add("thoth", 0); var x := s.add("raijin", 0); var y := s.add("ra", 0); s.add("loki", 1); s.begin(); s.state = Sim.FIGHT; s.hurt(b, 9999.0, s.bodies[3], "hit")
	ok(s.watched(b) == x, "the fallen do not watch a friend"); b.cmd.press = 1; s.step(); ok(s.watched(b) == y and s.eyes(b) == [y], "a press does not move on to the next friend"); s.step(); ok(s.watched(b) == y, "one press moves on twice")
	s.hurt(y, 9999.0, s.bodies[3], "hit"); ok(s.watched(b) == x, "still watching somebody who has fallen")

func _calling_off() -> void:   # C takes back whatever is under way, and it rests three seconds
	for h in Heroes.every():
		for slot: String in Body.SLOTS:
			var a: Dictionary = Heroes.DATA[h][slot]; if slot == "m1" or a.kind in ["harvest", "recall"]: continue
			var begun: bool = a.has("stream") or a.kind in ["dash", "leap"]
			if a.get("cast", 0.0) <= 0.05 and not begun: continue
			for late in [false, true]:
				if late and not begun or not late and a.get("cast", 0.0) <= 0.05: continue
				var s := arena(h); var b := s.bodies[0]; b.energy = b.full; b.cmd.aim = b.pos + Vector2(6, 0); b.cmd.press = 1 << Body.SLOTS.find(slot); s.step()
				if late:
					for i in 60:
						if b.stream or b.move: break
						s.step()
				var was := b.energy; if late and not (b.stream or b.move): ok(false, "%s.%s never got going" % [h, slot]); continue
				b.cmd.cancel = true; s.step()
				ok(b.cast.is_empty() and b.stream.is_empty() and b.move.is_empty(), "%s.%s goes on after C" % [h, slot]); ok(b.cd[slot] > 2.9, "%s.%s is ready at once after C" % [h, slot]); ok(late or b.energy >= b.full - 0.5, "%s.%s costs energy though it was taken back" % [h, slot])
				ok(s.ev.any(func(e): return e[0] == "cancel" and e[2] == slot), "%s.%s: nobody is told" % [h, slot]); ok(not s.map.solid(b.pos, b.r * 0.7), "%s.%s ends inside a wall" % [h, slot]); if was < 0.0: pass
func _counters() -> void:   # every counter that works does something of its own
	var kinds := {}
	for h in Heroes.every():
		for slot: String in Body.SLOTS:
			var a: Dictionary = Heroes.DATA[h][slot]; if not a.has("riposte"): continue
			var r: Dictionary = a.riposte; var sign_ := ""
			for k in ["jump", "blast", "spray", "leave", "owe", "drink", "bank", "then", "trade", "back", "throw", "energy", "sap", "hold_up", "rush", "ready", "dull", "keep", "ring"]: if r.has(k): sign_ += k + (str(r[k].get("look", r[k].get("kind", ""))) if r[k] is Dictionary else "") + " "
			for x in r.get("own", []): if x[0] in ["ghost", "hide"]: sign_ += x[0] + " "
			for x in r.get("fx", r.get("blast", {}).get("fx", [])): sign_ += x[0] + " "
			ok(not kinds.has(sign_), "%s's counter does the same as %s's: %s" % [h, kinds.get(sign_, ""), sign_]); kinds[sign_] = h
			var s := arena(h); var b := s.bodies[0]; var foe: Body = s.foes(b)[0]; foe.pos = b.pos + Vector2(1.8, 0); b.energy = b.full; b.cmd.aim = foe.pos; b.cmd.press = 1 << Body.SLOTS.find(slot)
			for i in 40:
				s.step()
				if b.has("counter"): break
			ok(b.has("counter"), "%s.%s puts no guard up" % [h, slot]); var hp := b.hp; s.ev.clear(); s.touch(foe, b, {"dmg": 12.0, "kind": "swing"}, Vector2.LEFT, 1.0, true)
			ok(b.hp >= hp and s.ev.any(func(e): return e[0] == "riposte"), "%s's counter does not work" % h)
			if r.has("then"):
				ok(b.has("chance") and b.ready(slot), "%s: no second half" % h); var before := foe.hp; for i in 12: s.step()
				foe.pos = b.pos + Vector2(2.0, 0); b.cmd.aim = foe.pos; b.cmd.press = 1 << Body.SLOTS.find(slot); for i in 50: s.step()
				ok(not b.has("chance"), "%s: the second half does not go off" % h); ok(foe.hp < before or r.then.get("use", "") == "escape", "%s: the second half does nothing" % h)
			for i in 60: s.step()
func _brimming() -> void:   # a second bar, for an ultimate with more behind it
	for h in Heroes.every():
		var s := arena(h); var b := s.bodies[0]; Runes.wear(b, [0, 0, 0, 1]); s.gain(b, 999.0); ok(absf(b.energy - b.full * 1.75) < 0.1, "%s: the second bar holds %.0f" % [h, b.energy]); ok(b.brimming(), h + " never brims")
		var a: Dictionary = b.abil.f; var m := b.now("f"); ok(m.get("mighty", false) and m.cost > a.cost and (m.get("dmg", 0.0) > a.get("dmg", 0.0) or m.get("heal", 0.0) > a.get("heal", 0.0) or m.get("own", []) != a.get("own", [])), h + ": both bars do no more than one"); ok(a.cost == Heroes.DATA[h].f.cost, h + ": the usual one has changed")
		for k in ["q", "e"]: b.cd[k] = 9.0
		b.cmd.aim = b.pos + Vector2(3, 0); b.cmd.press = 1 << 8
		for i in 60:
			s.step()
			if b.energy < 60.0: break
		ok(b.energy < 60.0 and b.cd.q < 1.0, "%s: it leaves %.0f energy" % [h, b.energy]); for i in 120: s.step()
		b.energy = b.full + 10.0; ok(not b.brimming() and not b.now("f").has("mighty"), h + ": half a second bar counts")
func _runes() -> void:
	for x in [["hp-15", -15.0], ["hp+15", 15.0]]: var w := Body.new(); w.setup("zeus"); var hp := w.max_hp; Heroes.apply(w, {"do": [x[0]]}); ok(w.max_hp == hp + x[1], x[0] + " does something else")
	ok(Runes.fair([9, -4, "x"]) == [2, 0, 0, 0] and Runes.fair(null) == [0, 0, 0, 0], "runes from outside are not checked")
	for h in Heroes.every(): for i in 4: for k in 3:
		var a := Body.new(); a.setup(h); var b := Body.new(); b.setup(h); var l := [0, 0, 0, 0]; l[i] = k; Runes.wear(b, l)
		var same: bool = a.max_hp == b.max_hp and a.speed_mul == b.speed_mul and a.dmg_mul == b.dmg_mul and a.heal_mul == b.heal_mul and a.abil.space.cd == b.abil.space.cd and a.abil.m1.gain == b.abil.m1.gain and a.room() == b.room()
		ok(same == (k == 0), "%s: rune %d.%d %s" % [h, i, k, "changes something" if k == 0 else "does nothing"]); ok(b.hp == b.max_hp, "a rune leaves %s hurt" % h)

func _codex() -> void:   # everybody has a story, and it has an end and a source
	var b := Codex.read()
	for h in Heroes.ORDER:
		ok(b.has(h), "%s has no story in codex.txt" % h)
		if b.has(h): var n: int = b[h].text.split(" ").size(); ok(n > 70 and n < 200 and b[h].from != "", "%s: a story of %d words from '%s'" % [h, n, b[h].from])
	for h in b: ok(h in Heroes.ORDER, "codex.txt tells of %s, who is not in the game" % h)

func _blame() -> void:   # every way to fall names the ability that did it
	for h in Heroes.every():
		for slot in Body.SLOTS:
			var s := arena(h); var b := s.bodies[0]; var a: Dictionary = b.abil[slot]; b.energy = b.full; s.bodies[3].pos = Vector2(8, -4)
			if a.kind == "recall": for k in 4: s.zone(b, Kits.BLADE, Vector2(-1.5, 4 + k * 0.2))
			if slot == "e" and h == "ah_puch": s.status(s.bodies[2], "rot", 3.0, 0.1, b)
			s.bodies[2].hp = 1.0
			for k in 200:
				b.cmd.aim = s.bodies[2].pos; b.cmd.press = 1 << Body.SLOTS.find(slot) if k == 2 else 0; s.step()
				for e in s.ev: if e[0] == "fall": ok(e[3] == h + "." + slot, "%s %s: the fall is put down to '%s'" % [h, slot, e[3]])
				if not s.bodies[2].alive: break
				s.ev.clear()

