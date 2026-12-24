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
}
const WAYS := ["cut", "shove", "loom", "slam", "settle", "wind", "hush", "veil", "sprout", "fountain", "pull"]
static func way(a: Dictionary) -> int:   # by what it does to whoever is in it, the worst first
	var does := []; for x in a.get("fx", []): does.append(x[0])
	if a.get("push", 0.0) < 0.0 or a.has("pull"): return 10
	for p in [["fear", 2], ["stun", 3], ["charm", 5], ["silence", 6], ["blind", 7], ["ink", 7], ["root", 8]]: if p[0] in does: return p[1]
	if a.get("push", 0.0) > 0.0: return 1
	if "slow" in does: return 4
	return 0 if a.get("dmg", 0.0) > 0.0 else 9

static func go(m: Node3D, at: Vector3, hero: String, w: int, rad: float, few := false) -> void:
	if Fx.off: return
	var g: Array = Gifts.OF.get(hero, []); var o: Array = OF.get(hero, [g[0], g[3], g[4]] if g else ["rock", Color("b0a890"), Color("e8e0c8")]); var how: String = WAYS[clampi(w, 0, 10)]
	var n := clampi(int(rad * 3.4) + 6, 10, 22); if few: n = n / 2
	if how == "wind": o = ["heart", o[1].lerp(Color("ff5d9a"), 0.55), o[2]]
	var size := 1.25 if o[0] in ["petal", "leaf", "drop", "star", "bolt"] else 1.0; if o[0] == "sun": size = 0.75
	size *= clampf(rad / 3.0, 1.0, 1.7) * 1.1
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
				wait = (i % 3) * 0.05; secs = 0.66; go_ = func(k: float): p.position = at + out * rad * (0.5 + 0.2 * (i % 3)) * k + Vector3.UP * (0.6 + sin(minf(k * 1.15, 1.0) * PI) * 1.6); p.rotation = Vector3(k * 4.0, yaw + k * 3.0, 0); p.scale = Vector3.ONE * gone.call(k)
			"pull":      # all of it drawn in at once
				secs = 0.4; e = Tween.EASE_IN; go_ = func(k: float): var b := a + k * 1.4; p.position = at + Vector3(cos(b), 0, sin(b)) * rad * (1.0 - 0.85 * k) + Vector3.UP * 0.6; p.rotation = Vector3(0, -b, 0); p.scale = Vector3.ONE * minf(1.0, (1.0 - k) * 5.0) * size * 1.1
		var t := p.create_tween(); if wait > 0.0: t.tween_interval(wait)
		t.tween_callback(p.show); t.tween_method(go_, 0.0, 1.0, secs).set_trans(Tween.TRANS_QUAD if how in ["cut", "shove", "hush", "pull", "wind"] else Tween.TRANS_LINEAR).set_ease(e); t.tween_callback(p.queue_free)
