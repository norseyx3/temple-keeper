class_name Bursts
## What goes off around a champion. Two things tell one from another: what it is made of (whose it is) and how it moves (what it does to you).
## A shove races outwards, fear looms up and leans in, a stun runs through the floor, silence closes in, charm winds round, and so on.
## champion -> [what (Gifts.piece), colour, second colour]; whoever is in Gifts.OF and not here uses the same as for their gifts
const OF := {
	"asag": ["rock", Color("8c8a84"), Color("b8f04a")], "geb": ["rock", Color("6a4a2e"), Color("4f8a3a")], "polyphemus": ["rock", Color("a08a70"), Color("c8b89a")], "fafnir": ["coin", Color("f2c23d"), Color("fff0b0")],
	"xiuhtecuhtli": ["flame", Color("ff7a2d"), Color("40e0d8")], "raijin": ["bolt", Color("8fdcff"), Color("ffffff")], "thor": ["bolt", Color("9fc4ff"), Color("fff2b0")], "zeus": ["bolt", Color("ffe14d"), Color("ffffff")],
	"wukong": ["cloud", Color("ffe9b8"), Color("ff9a4a")], "eitri": ["flame", Color("ff8a3d"), Color("ffe08a")], "hephaestus": ["flame", Color("ff6a2d"), Color("ffd257")], "uriel": ["flame", Color("ffc13d"), Color("ffffff")],
	"itztlacoliuhqui": ["shard", Color("bfe8ff"), Color("ffffff")], "itzpapalotl": ["shard", Color("4a3a5c"), Color("ff6a4a")], "lilith": ["feather", Color("5a3a5c"), Color("d64a6a")], "ishtar": ["star", Color("ffd257"), Color("4a7bff")],
	"tiamat": ["drop", Color("2f6af0"), Color("8fd6ff")], "poseidon": ["drop", Color("3aa8e8"), Color("d6f4ff")], "barbatos": ["feather", Color("4a4038"), Color("c89a5a")], "zurvan": ["star", Color("ffe9a0"), Color("ffffff")],
	"ah_puch": ["bone", Color("efe6cc"), Color("8a5ab8")], "tuer_shen": ["petal", Color("ff6a7d"), Color("ffe9b8")], "hades": ["flame", Color("37c8b8"), Color("1c3a40")], "achilles": ["shard", Color("e8b64a"), Color("fff2c8")],
	"camazotz": ["shard", Color("6a2a3a"), Color("d64a4a")], "medusa": ["leaf", Color("5cc05a"), Color("e8e04a")], "patroclus": ["ribbon", Color("fff4e0"), Color("ffffff")], "hou_yi": ["shard", Color("ff9a3d"), Color("ffe08a")],
	"ne_zha": ["flame", Color("ff5a3a"), Color("ff9ac0")], "set": ["rock", Color("d6a84a"), Color("e84a3a")], "horus": ["feather", Color("ffd257"), Color("4aa3e0")], "heimdall": ["star", Color("ffffff"), Color("ff8ad0")],
	"ra": ["sun", Color("ffd64a"), Color("fff2b0")], "freya": ["coin", Color("ffd257"), Color("ffefaf")], "baba_yaga": ["bone", Color("e8dcc0"), Color("d65a3a")], "charon": ["cloud", Color("6a8a94"), Color("a8c8cc")],
	"loki": ["shard", Color("5ad67a"), Color("f0e04a")], "dullahan": ["flame", Color("7dff5a"), Color("eaffc0")], "ek_chuah": ["coin", Color("8a5a35"), Color("ffd257")], "skadi": ["shard", Color("dff2ff"), Color("7ab8f0")],
	"mephisto": ["flame", Color("e8303a"), Color("ffb04a")], "chang_e": ["star", Color("cfe0ff"), Color("ffffff")], "thoth": ["petal", Color("2a3a6a"), Color("ffd257")], "hun_batz": ["petal", Color("ff8a3d"), Color("3a2a20")], "atalanta": ["leaf", Color("6ab04a"), Color("d6b64a")],
	"arthur": ["star", Color("ffd257"), Color("fff6d0")], "galahad": ["star", Color("fff2d8"), Color("e8404a")], "lancelot": ["shard", Color("8fc0ff"), Color("ffffff")], "mordred": ["shard", Color("a01c2c"), Color("38303a")], "gawain": ["leaf", Color("5cb84a"), Color("ffd257")],
	"bastet": ["ankh", Color("2fc8bc"), Color("ffd257")], "merlin": ["star", Color("7a9aff"), Color("fff2a8")], "morgan": ["feather", Color("243038"), Color("5ce08a")], "guinevere": ["petal", Color("ff5a72"), Color("ffe0b0")], "lakapati": ["leaf", Color("8cd04a"), Color("ffe08a")],
	"cu_chulainn": ["shard", Color("c8323c"), Color("ffd257")], "riastrad": ["needle", Color("e01e2c"), Color("ffb03a")],
	"dionysus": ["leaf", Color("5a9a3c"), Color("b45af0")], "caeneus": ["shard", Color("4ad0dc"), Color("e0a050")], "gilgamesh": ["star", Color("ffb43c"), Color("3a5ad0")], "enkidu": ["rock", Color("b8623a"), Color("b8dc5a")], "zephyrus": ["petal", Color("7cf0bc"), Color("ffb4d6")],
	"antinous": ["petal", Color("ff5a72"), Color("ffe08a")], "hermaphroditus": ["drop", Color("5ab4ff"), Color("ffc8f0")], "ganymede": ["drop", Color("ffc83c"), Color("fff6c0")], "tiresias": ["feather", Color("6ad69a"), Color("c08af0")], "asushunamir": ["star", Color("ff72d2"), Color("ffe08a")],
}
const WAYS := ["cut", "shove", "loom", "slam", "settle", "wind", "hush", "veil", "sprout", "fountain", "pull"]
static func way(a: Dictionary) -> int:   # by what it does to whoever is in it, the worst first
	var does := []; for x in a.get("fx", []): does.append(x[0])
	if a.get("push", 0.0) < 0.0 or a.has("pull"): return 10
	for p in [["fear", 2], ["lift", 3], ["stun", 3], ["charm", 5], ["silence", 6], ["blind", 7], ["ink", 7], ["root", 8]]: if p[0] in does: return p[1]
	if a.get("push", 0.0) > 0.0: return 1
	if "slow" in does: return 4
	return 0 if a.get("dmg", 0.0) > 0.0 else 9

static func tint(hero: String) -> Color:   # the light it gives
	var c: Color = OF[hero][1] if OF.has(hero) else (Gifts.OF[hero][3] if Gifts.OF.has(hero) else Heroes.DATA[hero].color)
	c.v = maxf(c.v, 0.9); return c
static func go(m: Node3D, at: Vector3, hero: String, w: int, rad: float, few := false) -> void:
	if Fx.off: return
	var g: Array = Gifts.OF.get(hero, []); var o: Array = OF.get(hero, [g[0], g[3], g[4]] if g else ["rock", Color("b0a890"), Color("e8e0c8")]); var how: String = WAYS[clampi(w, 0, 10)]
	var n := clampi(int(rad * 3.4) + 6, 10, 22); if few: n = n / 2
	if how == "wind": o = ["heart", o[1].lerp(Color("ff5d9a"), 0.55), o[2]]
	var size := 1.25 if o[0] in ["petal", "leaf", "drop", "star", "bolt"] else 1.0; if o[0] == "sun": size = 0.75
	size *= clampf(rad / 3.0, 1.0, 1.2) * 1.05
	for i in n:
		var p := Gifts.piece(o[0], o[1], o[2]); m.add_child(p); p.visible = false; var a := TAU * i / n; var out := Vector3(cos(a), 0, sin(a)); var one := i % 2 * 2 - 1; var yaw := atan2(out.x, out.z)
		var wait := 0.0; var secs := 0.42; var go_: Callable; var e := Tween.EASE_OUT; var gone := func(k: float) -> float: return minf(1.0, (1.0 - k) * 4.0) * size
		match how:
			"cut":       # round once, fast, at the edge of it
				secs = 0.36; go_ = func(k: float): var b := a + k * 3.4; p.position = at + Vector3(cos(b), 0, sin(b)) * rad * (0.55 + 0.4 * k) + Vector3.UP * 0.7; p.rotation = Vector3(0, -b, k * 9.0); p.scale = Vector3.ONE * gone.call(k)
			"shove":     # everything flies out along the floor, points first
				secs = 0.34; go_ = func(k: float): p.position = at + out * rad * (0.2 + 0.8 * k) + Vector3.UP * (0.45 + 0.35 * sin(k * PI)); p.rotation = Vector3(0, yaw, 0); p.scale = Vector3(1, 1, 1.9 - 0.9 * k) * gone.call(k) * 1.15
			"loom":      # teeth: up at the edge, bending over whoever is inside
				secs = 0.55; go_ = func(k: float): p.position = at + out * rad * (0.95 - 0.12 * k) + Vector3.UP * (-0.6 + 2.0 * minf(k * 3.0, 1.0)); p.rotation = Vector3(-1.15 + 0.5 * k, yaw, 0); p.scale = Vector3(1, 1, 2.3) * gone.call(k)
			"slam":      # the floor jumps, ring after ring
				var ring := i % 3; wait = ring * 0.07; secs = 0.34; go_ = func(k: float): p.position = at + out * rad * (0.34 + 0.31 * ring) + Vector3.UP * (sin(k * PI) * 1.15 - 0.1); p.rotation = Vector3(k * 2.6 * one, yaw, 0); p.scale = Vector3.ONE * gone.call(k) * (0.85 if o[0] == "rock" else 1.3)
			"settle":    # thrown up in the middle, and it comes down everywhere and lies there
				var r := rad * sqrt((i + 0.6) / n); var b := i * 2.4; secs = 0.75; go_ = func(k: float): var q := minf(k * 1.8, 1.0); p.position = at + Vector3(cos(b), 0, sin(b)) * r * q + Vector3.UP * (0.12 + sin(q * PI) * 1.7); p.rotation = Vector3(q * 6.0 * one, b, 0) if q < 1.0 else Vector3(0, b, 0); p.scale = Vector3.ONE * gone.call(k)
			"wind":      # a slow spiral from the edge to the one in the middle
				wait = i * 0.012; secs = 0.62; e = Tween.EASE_IN_OUT; go_ = func(k: float): var b := a + k * 2.6; p.position = at + Vector3(cos(b), 0, sin(b)) * rad * (1.0 - 0.8 * k) + Vector3.UP * (0.5 + 1.3 * k); p.rotation = Vector3(-0.8, 0, 0); p.scale = Vector3.ONE * gone.call(k) * 1.2
			"hush":      # two rings that close, one after the other
				wait = (i % 2) * 0.12; secs = 0.4; e = Tween.EASE_IN; go_ = func(k: float): p.position = at + out * rad * (1.0 - 0.72 * k) + Vector3.UP * (0.9 - 0.3 * k); p.rotation = Vector3(0, yaw, 0); p.scale = Vector3(1.5 - k, 1, 0.8) * minf(k * 8.0, 1.0) * gone.call(k)
			"veil":      # a curtain of it goes up and round
				wait = (i % 4) * 0.04; secs = 0.6; go_ = func(k: float): var b := a + k * 1.5 * one; p.position = at + Vector3(cos(b), 0, sin(b)) * rad * (0.35 + 0.15 * (i % 4)) + Vector3.UP * (0.2 + k * 2.3); p.rotation = Vector3(k * 5.0, b, k * 3.0); p.scale = Vector3.ONE * gone.call(k) * 1.2
			"sprout":    # it comes up and holds
				var r := rad * sqrt((i + 0.6) / n); var b := i * 2.4; wait = r / rad * 0.14; secs = 0.7; go_ = func(k: float): p.position = at + Vector3(cos(b), 0, sin(b)) * r + Vector3.UP * 0.5 * minf(k * 4.0, 1.0); p.rotation = Vector3(PI * 0.5, b, 0); p.scale = Vector3(1, 1, 1.7) * gone.call(k) * minf(k * 4.0, 1.0)
			"fountain":  # up in the middle and gently down round everybody
				wait = (i % 3) * 0.05; secs = 0.66; go_ = func(k: float): p.position = at + out * lerpf(0.75, rad * (0.5 + 0.2 * (i % 3)), k) + Vector3.UP * (0.3 + sin(minf(k * 1.15, 1.0) * PI) * 1.7); p.rotation = Vector3(k * 4.0, yaw + k * 3.0, 0); p.scale = Vector3.ONE * 0.68 * gone.call(k) * smoothstep(-0.1, 0.4, k)
			"pull":      # all of it drawn in at once
				secs = 0.4; e = Tween.EASE_IN; go_ = func(k: float): var b := a + k * 1.4; p.position = at + Vector3(cos(b), 0, sin(b)) * rad * (1.0 - 0.85 * k) + Vector3.UP * 0.6; p.rotation = Vector3(0, -b, 0); p.scale = Vector3.ONE * minf(1.0, (1.0 - k) * 5.0) * size * 1.1
		if o[0] == "cloud":
			var whole := go_; go_ = func(k: float): whole.call(k); p.rotation.x *= 0.1; p.rotation.z *= 0.1
		var t := p.create_tween(); if wait > 0.0: t.tween_interval(wait)
		t.tween_callback(p.show); t.tween_method(go_, 0.0, 1.0, secs).set_trans(Tween.TRANS_QUAD if how in ["cut", "shove", "hush", "pull", "wind"] else Tween.TRANS_LINEAR).set_ease(e); t.tween_callback(p.queue_free)

## What a sweep looks like when it is more than a blow: a wall of water, a voice, a stare, a gust, or something flung off an oar.
## champion.slot -> how; an ability that isn't here is a plain cut through the air.
const SWEEPS := {"tiresias.ex1": "whirl", "enkidu.e": "bash", "asushunamir.q": "voice", "hyacinthus.q": "gust", "poseidon.e": "wave", "heimdall.q": "voice", "heimdall.ex1": "voice", "hun_batz.q": "voice", "hun_batz.ex1": "voice", "camazotz.e": "voice",
	"medusa.q": "stare", "medusa.ex1": "stare", "dullahan.q": "stare", "charon.e": "fling", "skadi.q": "fling", "itztlacoliuhqui.q": "fling", "caer_ibormeith.ex1": "fling", "itzpapalotl.f": "fling", "lilith.ex2": "fling",
	"achilles.e": "bash", "gawain.ex1": "bash", "guinevere.q": "gust", "lancelot.e": "whirl", "lancelot.f": "thrust", "mordred.q": "thrust", "mordred.ex1": "thrust"}
## Their own stuff, where what a champion is usually made of doesn't fit.
const STUFF := {"enkidu.e": ["rock", Color("c4744c"), Color("f0c090")], "asushunamir.q": ["note", Color("ff72d2"), Color("8ae8ff")], "charon.e": ["drop", Color("4f9fb0"), Color("c8f0f0")], "itztlacoliuhqui.q": ["needle", Color("e0b84a"), Color("bfe8ff")], "caer_ibormeith.ex1": ["feather", Color("ffffff"), Color("cfe2f5")], "itzpapalotl.f": ["shard", Color("4a3a5c"), Color("ff6a4a")],
	"mordred.q": ["", Color("c2283c"), Color("ffc0b8")], "mordred.ex1": ["", Color("c2283c"), Color("ffc0b8")], "lancelot.f": ["", Color("9ac4f0"), Color("ffffff")],
	"skadi.q": ["flake", Color("ffffff"), Color("a8d8ff")], "camazotz.e": ["", Color("c23a5a"), Color("ffb0b8")], "hun_batz.q": ["", Color("ff9a3d"), Color("fff0c0")], "hun_batz.ex1": ["", Color("ff9a3d"), Color("fff0c0")], "heimdall.q": ["", Color("ffd257"), Color("ffffff")], "heimdall.ex1": ["", Color("ffd257"), Color("ffffff")],
	"medusa.q": ["", Color("9af03a"), Color("f4ffb0")], "medusa.ex1": ["", Color("9af03a"), Color("f4ffb0")], "dullahan.q": ["", Color("7dff5a"), Color("eaffc0")], "poseidon.e": ["drop", Color("3aa8e8"), Color("e6faff")], "set.q": ["cloud", Color("cfa050"), Color("e8c888")]}
## What a dash or a leap kicks up behind it, where that isn't what the champion is usually made of.
const RUNS := {"charon": ["drop", Color("4f9fb0"), Color("c8f0f0")], "siren": ["drop", Color("3ad0d8"), Color("d6ffff")], "sequana": ["drop", Color("5ac8e8"), Color("e6faff")], "skadi": ["flake", Color("ffffff"), Color("a8d8ff")], "khione": ["flake", Color("ffffff"), Color("a8d8ff")],
	"achilles": ["feather", Color("e8402f"), Color("ffd9a0")], "patroclus": ["leaf", Color("7fc05a"), Color("fff4e0")], "set": ["cloud", Color("d98a4a"), Color("f0c080")], "ra": ["flame", Color("ffb52d"), Color("fff2b0")], "heimdall": ["star", Color("ff5d5d"), Color("ffffff")],
	"barbatos": ["leaf", Color("5a9a44"), Color("c8a050")], "eitri": ["flame", Color("ff8a3d"), Color("ffe08a")], "ek_chuah": ["coin", Color("8a5a35"), Color("ffd257")], "hephaestus": ["cloud", Color("e8e4e0"), Color("ffffff")], "caer_ibormeith": ["feather", Color("ffffff"), Color("cfe2f5")]}
static func run(m: Node3D, f: Node3D, hero: String, secs: float) -> void:   # it falls behind them for as long as they fly along
	if Fx.off: return
	var o := _own(hero)
	var big := 1.3 if o[0] in ["cloud", "coin", "rock", "flame", "feather", "bone"] else 1.05 if o[0] == "sun" else 1.45 if o[0] == "star" else 2.0; var n := maxi(3, int(secs / 0.035)); var t := f.create_tween(); var was := [f.position]
	for i in n:
		t.tween_callback(func():
			if not f.visible: was[0] = f.position; return
			if f.position.distance_to(was[0]) < 0.3 + 0.12 * big: return   # by the way gone, not by the clock: a slow leap leaves as open a trail as a quick dash
			var way: Vector3 = (f.position - was[0]).normalized(); was[0] = f.position; var c: Color = Color.from_hsv(fmod(i * 0.17, 1.0), 0.65, 1.0) if hero == "heimdall" else o[1]
			var p := Gifts.piece(o[0], c, o[2]); m.add_child(p); var from := f.position + Vector3(way.z, 0, -way.x) * (0.34 * (i % 3 - 1)) + Vector3.UP * (0.25 + 0.35 * fmod(i * 0.62, 1.0)); var spin := float(i % 2 * 2 - 1); var tum := 0.12 if o[0] == "cloud" else 1.0   # a cloud does not tumble like a stone
			var q := p.create_tween(); q.tween_method(func(k: float): p.position = from - way * 0.5 * k + Vector3.UP * (0.7 * sin(k * PI) - 0.25 * k); p.rotation = Vector3(k * 3.0 * spin * tum, atan2(-way.x, -way.z), k * 2.0 * tum); p.scale = Vector3.ONE * big * (1.0 - 0.9 * k * k * k), 0.0, 1.0, 0.55); q.tween_callback(p.queue_free))
		t.tween_interval(0.035)
static func prow(_m: Node3D, f: Fighter, hero: String, _way: Vector3, secs: float) -> void:   # the air a charge pushes ahead of it: it stands before them, and peels away to both sides
	if Fx.off: return
	var o := _own(hero)
	var kind: int = Chains.EDGE.get(hero, {"flame": 2, "drop": 3, "bolt": 4, "rock": 5, "bone": 5, "star": 6, "sun": 6, "coin": 6, "cloud": 7, "feather": 7, "ribbon": 7, "note": 7, "leaf": 8, "petal": 8, "sprout": 8, "heart": 8, "flake": 11}.get(o[0], 0))
	for i in 2:   # the front of it, in the same stuff as the champion's blows, held before them all the way
		var tw := f.create_tween(); tw.tween_interval(secs * 0.4 * i); tw.tween_callback(func(): if f.visible: Fx.arc(f.hilt, Vector3.DOWN * 0.2, 0.0, 2.1 + 0.3 * i, 150.0 - 24.0 * i, (o[1] as Color).lerp(o[2], 0.3 * i), secs * 0.6 + 0.16, 2, Color.TRANSPARENT, kind))
static var whose := {}
static func maker(look: String) -> String:   # who throws things that look like this
	if whose.is_empty(): for h in Heroes.every(): for s in Body.SLOTS: for a in [Heroes.DATA[h][s], Heroes.DATA[h][s].get("spit", {})]: if a.has("look") and not whose.has(a.look): whose[a.look] = h
	return whose.get(look, "")
const SHAPE := {"flame": 0, "sun": 0, "bolt": 1, "drop": 2, "shard": 3, "needle": 3, "petal": 4, "leaf": 4, "feather": 4, "ribbon": 4, "note": 4, "heart": 4, "sprout": 4, "rock": 5, "bone": 5, "coin": 5, "cloud": 6, "star": 7, "flake": 7, "ankh": 7}
static func stuff(look: String) -> int: return 3 if maker(look) in ["barbatos", "atalanta", "achilles", "patroclus"] else SHAPE.get(_own(maker(look))[0], 0)   # how a shot's tail and its flashes are shaped
static func chips(m: Node3D, at: Vector3, way: Vector3, look: String, c: Color) -> void:   # what a shot was made of comes off whoever it hit, on past them and to the sides
	if Fx.off: return
	var o := _own(maker(look)); var tum := 0.12 if o[0] == "cloud" else 1.0; var size := 0.85 if o[0] in ["cloud", "coin", "rock", "flame", "feather", "bone", "sun"] else 1.2
	for i in 5:
		var p := Gifts.piece(o[0], c, o[2]); m.add_child(p); p.position = at; var out := way.rotated(Vector3.UP, (i - 2) * 0.52) * (1.5 if i % 2 else 2.1); var up := 0.55 + 0.35 * (i % 3); var one := i % 2 * 2 - 1
		var t := p.create_tween(); t.tween_method(func(k: float): p.position = at + out * (1.0 - (1.0 - k) * (1.0 - k)) + Vector3.UP * (up * sin(k * PI) - 0.7 * k * k); p.rotation = Vector3(k * 5.0 * one * tum, atan2(-out.x, -out.z), k * 3.0 * tum); p.scale = Vector3.ONE * size * (1.0 - k * k * k), 0.0, 1.0, 0.38 + 0.05 * (i % 3)); t.tween_callback(p.queue_free)
static func _own(hero: String) -> Array:
	var o: Array = RUNS.get(hero, OF.get(hero, [])); if o.is_empty(): var g: Array = Gifts.OF.get(hero, ["cloud", "", 0, Color("d8d0c0"), Color.WHITE]); o = [g[0], g[3], g[4]]
	return o
static func vanish(m: Node3D, at: Vector3, hero: String, back: bool) -> void:   # gone from here in a twist of their own stuff, and it opens again where they come out
	if Fx.off: return
	var o := _own(hero); var n := 11; var big := 1.05 if o[0] in ["cloud", "coin", "rock", "flame", "feather", "bone"] else 1.5
	for i in n:
		var p := Gifts.piece(o[0], o[1], o[2]); m.add_child(p); var a := TAU * i / n; var up := 0.3 + 1.5 * fmod(i * 0.618, 1.0); var t := p.create_tween()
		t.tween_method(func(k: float):
			var b := a + k * (2.2 if back else 4.5); var r := (0.35 + 1.25 * k) if back else 1.15 * (1.0 - k); p.position = at + Vector3(cos(b) * r, up + (0.0 if back else 0.9 * k), sin(b) * r); p.rotation = Vector3(0, -b, k * 5.0); p.scale = Vector3.ONE * big * maxf(0.02, 1.0 - k * k * k if back else minf(1.0, 0.4 + k * 3.0) * (1.0 - 0.7 * k)), 0.0, 1.0, 0.42 if back else 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT if back else Tween.EASE_IN)
		t.tween_callback(p.queue_free)
static var bows := {}
static func _bow(cone: float, thick: float, high: float) -> Mesh:   # a bent strip one step out from the middle, thin at both ends, looking north
	var key := Vector3(cone, thick, high)
	if not bows.has(key):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 20; var half := deg_to_rad(cone) * 0.5
		var at := func(i: int, k: int) -> Vector3:
			var a := lerpf(-half, half, float(i) / n); var fat := sqrt(maxf(0.0, 1.0 - pow(absf(2.0 * i / n - 1.0), 7.0))); var r: float = 1.0 + float([-thick, 0.0, -thick * 0.25][k]) * fat; return Vector3(sin(a) * r, float([0.0, 0.0, high * fat][k]), -cos(a) * r)
		for i in n: for q in [[0, 1], [1, 2]]: for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			if high == 0.0 and q[0] == 1: continue
			st.add_vertex(at.call(i + c[0], q[c[1]]))
		bows[key] = st.commit()
	return bows[key]
static func _run(m: Node3D, at: Vector3, yaw: float, mesh: Mesh, c: Color, alpha: float, wait: float, secs: float, move: Callable) -> void:   # move(node, k), and it fades towards the end
	var mi := MeshInstance3D.new(); mi.mesh = mesh; var mm := Fx.glow(c, 0.99).duplicate() as StandardMaterial3D; mi.material_override = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(mi); mi.position = at; mi.rotation.y = yaw; mi.visible = false
	var t := mi.create_tween(); if wait > 0.0: t.tween_interval(wait)
	t.tween_callback(mi.show); t.tween_method(func(k: float): move.call(mi, k); mm.albedo_color.a = alpha * minf(1.0, (1.0 - k) * 6.0), 0.0, 1.0, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_callback(mi.queue_free)
static func sweep(m: Node3D, at: Vector3, what: String, yaw: float, reach: float, cone: float) -> void:
	if Fx.off: return
	var hero := what.get_slice(".", 0); var o: Array = STUFF.get(what, OF.get(hero, [])); if o.is_empty(): var g: Array = Gifts.OF.get(hero, ["star", "", 0, Color.WHITE, Color.WHITE]); o = [g[0], g[3], g[4]]
	var half := deg_to_rad(cone) * 0.5; var ahead := func(a: float) -> Vector3: return Vector3(-sin(yaw - a), 0, -cos(yaw - a))   # a: to the right of where it looks
	var out := func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * (0.22 + 0.78 * k)
	match SWEEPS[what]:
		"voice":    # rings of sound, cut to the width of the mouth
			for i in 4: _run(m, at + Vector3.UP * 0.25, yaw, _bow(cone, 0.13, 0.0), o[1 + i % 2], 0.85, i * 0.06, 0.34, out)
		"stare":    # light from the eyes, that stands for a moment
			_run(m, at, yaw, _bow(cone, 0.96, 0.0), o[1], 0.4, 0.0, 0.5, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * minf(1.0, 0.5 + k * 3.0))
			for a: float in [-0.5, 0.5]: _run(m, at + Vector3.UP * 0.3, yaw - half * a, _bow(cone * 0.16, 0.97, 0.0), o[2], 0.8, 0.0, 0.4, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * minf(1.0, 0.4 + k * 4.0))
		"wave":     # a crest that rolls to the end of its reach and drops
			for i in 2: _run(m, at + Vector3.DOWN * 0.8, yaw, _bow(cone, 0.4, 0.42), o[1 + i], 0.72 - 0.1 * i, i * 0.09, 0.42, func(mi: Node3D, k: float): mi.scale = Vector3(1, 0.35 + 1.0 * sin(minf(k * 1.1, 1.0) * PI), 1) * reach * (0.25 + 0.75 * k) * (1.0 - 0.12 * i))
		"bash":     # one hard edge, straight ahead
			_run(m, at, yaw, _bow(cone, 0.34, 0.3), o[1], 0.8, 0.0, 0.2, out); _run(m, at + Vector3.UP * 0.1, yaw, _bow(cone * 0.7, 0.16, 0.0), o[2], 0.9, 0.05, 0.22, out)
		"thrust":   # a point that runs out to the end of its reach and leaves its line behind
			var lean := sin(Time.get_ticks_msec() * 0.013) * half * 0.6 if cone > 40.0 else 0.0; var slim := minf(cone, 26.0)   # several thrusts one after another never go the same way
			_run(m, at, yaw - lean, _bow(slim * 0.55, 0.96, 0.0), o[1], 0.75, 0.0, 0.3, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * minf(1.0, 0.25 + k * 3.4))
			_run(m, at + Vector3.UP * 0.12, yaw - lean, _bow(slim * 0.16, 0.99, 0.0), o[2], 1.0, 0.03, 0.26, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * minf(1.05, 0.2 + k * 3.6))
			_run(m, at + Vector3.UP * 0.06, yaw - lean, _bow(slim, 0.12, 0.0), o[2], 0.9, 0.09, 0.2, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * (0.94 + 0.1 * k))
		"whirl":    # the whole length of the weapon, round and round
			for i in 3: _run(m, at + Vector3.UP * 0.14 * i, yaw + half * 0.7 - i * half * 0.7, _bow(cone * 0.42, 0.62 - 0.14 * i, 0.0), o[1 + i % 2], 0.75, i * 0.055, 0.28, func(mi: Node3D, k: float): mi.scale = Vector3.ONE * reach * (0.82 + 0.2 * k))
		"gust":     # streaks of air under what it carries
			_run(m, at + Vector3.DOWN * 0.3, yaw, _bow(cone, 0.3, 0.0), o[2], 0.4, 0.0, 0.36, out)
			for i in 5: var a := lerpf(-half, half, (i + 0.5) / 5.0) * 0.9; _run(m, at + Vector3.UP * (0.2 * (i % 3)), yaw - a, _bow(9.0, 0.35, 0.0), o[2], 0.6, 0.04 * (i * 2 % 5), 0.32, out)
	if o[0] == "" or SWEEPS[what] == "stare": return
	var flung: bool = SWEEPS[what] == "fling"; var n := clampi(int(cone * reach / 24.0), 8, 18) if SWEEPS[what] != "bash" else 6; var size := clampf(reach / 3.4, 0.9, 1.3) * 0.95
	for i in n:
		var p := Gifts.piece(o[0], o[1], o[2]); m.add_child(p); p.visible = false; var u := (i + 0.5) / n; var a := lerpf(half, -half, u) if flung else lerpf(-half, half, fmod(i * 0.618 + 0.3, 1.0)) * 0.92; var far := reach * (0.72 + 0.3 * fmod(i * 0.37, 1.0)); var d: Vector3 = ahead.call(a); var side := i % 2 * 2 - 1
		var wait := u * 0.13 if flung else 0.09 * fmod(i * 0.77, 1.0); var t := p.create_tween(); t.tween_interval(wait + 0.001); t.tween_callback(p.show)
		t.tween_method(func(k: float): p.position = at + d * lerpf(reach * 0.3, far, k) + Vector3.UP * (0.1 + (0.9 if flung else 0.4) * sin(k * PI) - 0.4 * k); p.rotation = Vector3(-0.4 + k * 2.0 * side if flung else 0.0, atan2(-d.x, -d.z), k * 3.0 * side); p.scale = Vector3.ONE * size * minf(1.0, (1.0 - k) * 11.0 + 0.01), 0.0, 1.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_callback(p.queue_free)
