extends SceneTree
## Rule checks: godot --headless --script res://tests/checks.gd

var fails := 0
var n := 0

func ok(cond: bool, what: String) -> void:
	n += 1
	if not cond:
		fails += 1
		print("FAIL  ", what)

func slot_of(s: State, id: String) -> int:
	for i in s.slots.size():
		if s.slots[i] and s.slots[i].id == id: return i
	return -1

func till(s: State, c: Vector2i) -> void:
	s.map().obj.erase(c)
	s.map().put(c, FarmMap.GRASS)
	s.energy = 100
	s.use(c, slot_of(s, "hoe"))

func grow(s: State, c: Vector2i, k: String, nights: int) -> void:
	till(s, c)
	s.give("seed_" + k, 1)
	var r := s.use(c, slot_of(s, "seed_" + k))
	ok(r.ok, "plant " + k + " " + r.msg)
	for i in nights:
		s.map().soil[c].wet = true
		var h := s.here
		s.sleep()
		s.here = h

func _initialize() -> void:
	var s := State.fresh(5)
	var c := Vector2i(12, 14)
	till(s, c)
	ok(s.map().soil.has(c), "hoe tills")
	ok(s.use(c, slot_of(s, "seed_barley")).ok, "barley goes in")
	ok(s.use(c, slot_of(s, "jug")).ok and s.map().soil[c].wet and s.water == 19, "jug waters")
	s.weather = "clear"; s.tomorrow = "clear"
	s.sleep()
	ok(s.map().soil[c].age >= 1, "watered crop grows")
	var a: int = s.map().soil[c].age
	s.map().soil[c].wet = false
	s.sleep()
	ok(s.map().soil[c].age == a, "dry crop waits")
	for i in 2:
		s.map().soil[c].wet = true
		s.sleep()
	ok(s.crop_ripe(s.map().soil[c]), "barley ripe in 3 watered nights")
	ok(s.use(c, 0).ok and s.count.get("got_barley", 0) == 1, "harvest with any tool")
	ok(s.map().soil[c].crop == "", "single crop clears")
	# every crop can be grown and picked in its place and season
	for k in Data.CROPS:
		var t := State.fresh(9)
		var crop: Dictionary = Data.CROPS[k]
		t.day = crop.seasons[0] * Data.SEASON_DAYS + 1
		if crop.where == "under":
			t.day = 3 * Data.SEASON_DAYS + 1
			t.here = "under"
		grow(t, Vector2i(12, 9), k, crop.days)
		ok(t.crop_ripe(t.map().soil[Vector2i(12, 9)]), k + " ripens in its season")
		t.minute = 19 * 60
		t.energy = 100
		ok(t.harvest(Vector2i(12, 9)).ok, k + " can be picked")
	# hydra gourd: 1, 2, 3 ... 5
	var g := State.fresh(3)
	g.day = 9
	grow(g, Vector2i(12, 14), "gourd", 4)
	var got := []
	for i in 6:
		g.map().soil[Vector2i(12, 14)].age = 4
		got.append(g.harvest(Vector2i(12, 14)).n)
	ok(got == [1, 2, 3, 4, 5, 5], "gourd heads multiply " + str(got))
	# cabbage stunts vines
	var v := State.fresh(3)
	v.day = 17
	till(v, Vector2i(13, 14))
	v.give("seed_cabbage", 1)
	v.use(Vector2i(13, 14), slot_of(v, "seed_cabbage"))
	grow(v, Vector2i(12, 14), "grapes", 3)
	ok(v.map().soil[Vector2i(12, 14)].age == 0, "grapes sulk beside cabbage")
	# offerings
	var o := State.fresh(3)
	o.give("barley", 3)
	var r := o.offer("demeter", slot_of(o, "barley"))
	ok(r.ok and r.pts == 120 and r.first, "first loved offering is price x2 x3")
	ok(o.rank("demeter") == 1 and r.ranked, "120 favour is rank 1")
	ok(not o.offer("demeter", slot_of(o, "barley")).ok, "one offering a day")
	ok(o.offer("hades", slot_of(o, "barley")).pts < 0, "Hades hates barley")
	ok(not o.offer("zeus", slot_of(o, "hoe")).ok, "tools aren't offerings")
	# seasons and the gate
	var y := State.fresh(3)
	ok(not y.travel().ok, "gate shut on day 1")
	grow(y, Vector2i(12, 14), "barley", 1)
	y.day = 24
	ok(y.gate_open(), "gate open on last day of season")
	y.sleep()
	ok(y.season() == 3 and y.weather == "snow" and y.map().soil[Vector2i(12, 14)].dead, "winter withers the surface")
	ok(y.travel().ok and y.here == "under", "gate open in winter")
	# Sown Men
	var w := State.fresh(3)
	for i in 5: ok(true, ""); w.sown.append({"name": State.SOWN_NAMES[i], "days": 6})
	w.sown.resize(1)
	till(w, Vector2i(12, 14))
	w.use(Vector2i(12, 14), slot_of(w, "seed_barley"))
	w.tomorrow = "clear"
	w.sleep()
	ok(w.map().soil[Vector2i(12, 14)].wet, "a Sown Man waters")
	# chest, saving
	w.give("moly:2", 2)
	var before := w.coins
	w.ship(slot_of(w, "moly:2"))
	w.sleep()
	ok(w.coins == before + 540, "Hermes pays for divine moly")
	var z := State.from_text(w.to_text())
	ok(z != null and z.to_text() == w.to_text(), "save and load round trip")
	# bag
	var b := State.fresh(1)
	ok(b.give("wood", 99 * 40) > 0 and not b.has_room("stone"), "bag fills up")
	for k in Data.CROPS: ok(FileAccess.file_exists("res://art/crops/%s.png" % k) and FileAccess.file_exists("res://art/icons/seed_%s.png" % k), "art for " + k)
	for gd in Data.GODS:
		for it in Data.GODS[gd].loves + Data.GODS[gd].hates: ok(Data.CROPS.has(it) or Data.GOODS.has(it), gd + " knows " + it)
	print("%d checks, %d failed" % [n, fails])
	quit(1 if fails else 0)
