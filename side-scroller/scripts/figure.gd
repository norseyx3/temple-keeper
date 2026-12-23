class_name Figure
## Draws the people. Everyone shares one build, so a new character is mostly a
## line in CAST: skin, hair, clothes and a few extras.

const LINE := Color("120a18")

const CAST := {
	"hyacinth": {"skin": "b9774f", "hair": "7a5cff", "hair_kind": "hyacinth", "robe": "efe6d8", "trim": "ffcf6b", "cloak": "4b2f9e", "eyes": "ffe9b0"},
	"tiresias": {"skin": "a98a78", "hair": "e6e1ee", "hair_kind": "long", "robe": "54607f", "trim": "b8c4ea", "eyes": "", "extras": ["blindfold", "staff", "snakes"]},
	"caeneus": {"skin": "8a5a3c", "hair": "2b1a16", "hair_kind": "short", "robe": "8d3b2e", "trim": "e8b45a", "eyes": "fff0c0", "extras": ["bronze", "spear", "beard"], "size": 1.16},
	"tuershen": {"skin": "f0cfae", "hair": "1c1420", "hair_kind": "bun", "robe": "c23a4b", "trim": "ffd77a", "eyes": "fff4d8", "extras": ["rabbit_ears", "red_thread", "sash"]},
	"xochipilli": {"skin": "a5613c", "hair": "17120f", "hair_kind": "long", "robe": "1f9c86", "trim": "ffd23f", "eyes": "ffffff", "extras": ["feather_crown", "oyohualli", "flower_staff"], "size": 1.06},
	"sappho": {"skin": "c08a63", "hair": "3a1f3d", "hair_kind": "curls", "robe": "7a4fb0", "trim": "ffd9a0", "eyes": "fff2d0", "extras": ["violets", "lyre"]},
	"anactoria": {"skin": "8f5f45", "hair": "241410", "hair_kind": "bun", "robe": "d98a4a", "trim": "ffe9c0", "eyes": "fff2d0", "extras": ["sash"]},
	"atthis": {"skin": "d8a783", "hair": "a5552c", "hair_kind": "long", "robe": "4a8f8a", "trim": "e8f5d8", "eyes": "fff2d0", "extras": ["violets"]},
	"macuil": {"skin": "c4472f", "hair": "17120f", "hair_kind": "long", "robe": "19b089", "trim": "ffd23f", "eyes": "ffffff", "extras": ["feather_crown", "oyohualli"], "size": 1.16},
	"coyote": {"skin": "b9793f", "hair": "8a5a30", "robe": "c8364f", "trim": "ffd23f", "eyes": "ffffff"},
	"apollo": {"skin": "d99a5e", "hair": "ffc83a", "hair_kind": "curls", "robe": "fff3d6", "trim": "ffb02e", "eyes": "ffffff", "extras": ["sunrays", "lyre", "red_thread"], "size": 1.14},
	"narcissus": {"skin": "e2b08c", "hair": "f4e6b0", "hair_kind": "curls", "robe": "f7f2dc", "trim": "ffb03a", "eyes": "fff2d0", "extras": ["sash"]},
	"karpos": {"skin": "c98a60", "hair": "a8442c", "hair_kind": "curls", "robe": "e2563f", "trim": "8fcf7a", "eyes": "fff2d0", "extras": ["sash"]},
	"kalamos": {"skin": "8a5c40", "hair": "2c4a34", "hair_kind": "long", "robe": "5f9a5a", "trim": "e8dc9a", "eyes": "fff2d0", "extras": []},
	"zephyrus": {"skin": "c79a7a", "hair": "7ad0c8", "hair_kind": "long", "robe": "3f8fa8", "trim": "ffd98a", "eyes": "eaffff", "extras": ["wings"], "size": 1.12},
	"achilles": {"skin": "c08a5e", "hair": "e0a040", "hair_kind": "curls", "robe": "b8442f", "trim": "ffe0a0", "eyes": "f0ffe8", "extras": ["bronze", "lyre"], "size": 1.12},
	"patroclus": {"skin": "9a643f", "hair": "2a1a16", "hair_kind": "curls", "robe": "e8dcc4", "trim": "b8442f", "eyes": "fff0c0", "extras": ["beard", "sash"], "size": 1.1},
	"iphis": {"skin": "b97f58", "hair": "3a2018", "hair_kind": "short", "robe": "2f6f9a", "trim": "ffd98a", "eyes": "fff2d0", "extras": ["sash"], "size": 1.04},
	"ianthe": {"skin": "e0ac84", "hair": "6a2f1c", "hair_kind": "curls", "robe": "f0a63a", "trim": "fff2d0", "eyes": "fff2d0", "extras": ["violets"]},
	"hermaphroditus": {"skin": "b07a5c", "hair": "7a2f5a", "hair_kind": "long", "robe": "d65a9a", "trim": "7fe0e8", "eyes": "fff2d0", "extras": ["beard", "sash", "wares"], "size": 1.06},
	"orpheus": {"skin": "b88c78", "hair": "4a3a6a", "hair_kind": "curls", "robe": "ffffff", "trim": "ffffff", "eyes": "e8f0ff"},
	"thamyris": {"skin": "9c6844", "hair": "241a30", "hair_kind": "curls", "robe": "b03a5e", "trim": "ffd98a", "eyes": "", "extras": ["bandage", "lyre", "beard"], "size": 1.06},
	"callisto": {"skin": "8f5f42", "hair": "2e2230", "hair_kind": "long", "robe": "4f7a4a", "trim": "e8dcc0", "eyes": "fff6d0", "extras": ["bear_ears", "sash", "freckles"], "size": 1.1},
	"gilgamesh": {"skin": "a8714c", "hair": "1e1618", "hair_kind": "long", "robe": "a8452e", "trim": "ffcf5a", "eyes": "fff0c0", "extras": ["beard", "sash"], "size": 1.24},
	"enkidu": {"skin": "8a5a3c", "hair": "5a3520", "hair_kind": "curls", "robe": "7a5a3e", "trim": "d8b890", "eyes": "fff0c0", "extras": ["beard", "shaggy", "plumes"], "size": 1.22},
	"inspector": {"skin": "e6c3a0", "hair": "2a2430", "hair_kind": "bun", "robe": "37406b", "trim": "8a7a5a", "eyes": "fff4d8", "extras": ["beard"], "size": 1.08},
	"asushunamir": {"skin": "a8714c", "hair": "1a1420", "hair_kind": "bun", "robe": "2f5fc0", "trim": "ffc94a", "eyes": "fff2d0", "extras": ["sash", "beads", "star"], "size": 1.08},
	"kalais": {"skin": "9a6a50", "hair": "cfe8f5", "hair_kind": "short", "robe": "5a8fb0", "trim": "eaf6ff", "eyes": "f0fbff", "extras": ["wings"]},
}


static func col(who: Dictionary, key: String) -> Color:
	return Color(String(who.get(key, "ffffff")))


## Someone standing still: long robe, small idle movement. Feet at (0, 0).
static func stand(ci: CanvasItem, id: String, t: float, face: float, talking := false) -> void:
	if Art.person(ci, id, t, face, talking):
		return
	var who: Dictionary = CAST.get(id, CAST["tiresias"])
	var s: float = who.get("size", 1.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(face * s, s))
	var extras: Array = who.get("extras", [])
	var robe := col(who, "robe")
	var trim := col(who, "trim")
	var skin := col(who, "skin")
	var br := sin(t * 1.7) * 1.1
	var nod := sin(t * 5.0) * 1.3 if talking else 0.0
	if "wings" in extras:
		for k: int in [-1, 1]:
			var flap := sin(t * 2.0) * 0.12
			for q in 4:
				var a := -PI * 0.5 + k * (0.55 + 0.28 * q + flap)
				var root := Vector2(k * 5, -48 + br)
				Ink.blob(ci, Ink.oval(root + Vector2.from_angle(a) * (22 + 3 * q), 21 - 2 * q, 5.5, a, 14), Color("dff1fb").darkened(0.07 * q), LINE)
	if "staff" in extras:
		ci.draw_line(Vector2(19, 0), Vector2(16, -84), LINE, 6.0, true)
		ci.draw_line(Vector2(19, 0), Vector2(16, -84), Color("8a6b52"), 3.4, true)
	if "spear" in extras:
		ci.draw_line(Vector2(22, 0), Vector2(20, -104), LINE, 5.5, true)
		ci.draw_line(Vector2(22, 0), Vector2(20, -104), Color("7a5a3c"), 3.0, true)
		Ink.blob(ci, PackedVector2Array([Vector2(16, -102), Vector2(20, -124), Vector2(24, -102)]), Color("e8b45a"), LINE)
	if "flower_staff" in extras:
		ci.draw_line(Vector2(21, 0), Vector2(19, -88), LINE, 5.5, true)
		ci.draw_line(Vector2(21, 0), Vector2(19, -88), Color("2f7a4a"), 3.2, true)
		for k in 8:
			Ink.blob(ci, Ink.oval(Vector2(19, -92) + Vector2.from_angle(TAU * k / 8 + t * 0.2) * 9, 6.5, 4, TAU * k / 8 + t * 0.2, 10), Color("ff5f8a"), LINE, 1.0)
		ci.draw_circle(Vector2(19, -92), 5, Color("ffd23f"), true, -1.0, true)
	if who.get("hair_kind", "") == "long": _long_hair(ci, Vector2(1, -65 + br + nod), col(who, "hair"), t)
	# Robe
	var sway := sin(t * 1.1) * 1.8
	var body := Ink.smooth(PackedVector2Array([
		Vector2(-9, -52 + br), Vector2(9, -52 + br), Vector2(13, -30 + br * 0.5), Vector2(17 + sway, -2),
		Vector2(9 + sway, 1), Vector2(0 + sway, -2), Vector2(-9 + sway, 1), Vector2(-17 + sway, -2), Vector2(-13, -30 + br * 0.5)]), 2)
	Ink.blob(ci, body, robe, LINE, 2.0)
	for k: float in [-7.0, 0.5, 8.0]:
		ci.draw_line(Vector2(k * 0.5, -32 + br), Vector2(k * 1.4 + sway, -5), robe.darkened(0.22), 1.5, true)
	ci.draw_polyline(PackedVector2Array([Vector2(-15 + sway, -5), Vector2(-7 + sway, -3), Vector2(1 + sway, -5), Vector2(8 + sway, -3), Vector2(15 + sway, -5)]), trim, 2.4, true)
	if "bronze" in extras:
		Ink.blob(ci, Ink.smooth(PackedVector2Array([Vector2(-10, -52 + br), Vector2(10, -52 + br), Vector2(12, -34 + br), Vector2(0, -29 + br), Vector2(-12, -34 + br)]), 1), Color("c98a3f"), LINE)
		ci.draw_arc(Vector2(-4.5, -44 + br), 4.5, 0.2, PI - 0.2, 10, Color("8a5a24"), 1.4, true)
		ci.draw_arc(Vector2(4.5, -44 + br), 4.5, 0.2, PI - 0.2, 10, Color("8a5a24"), 1.4, true)
	else:
		ci.draw_line(Vector2(-11, -34 + br), Vector2(12, -33 + br), trim, 3.0, true)
	if "sash" in extras:
		ci.draw_line(Vector2(-9, -50 + br), Vector2(12, -35 + br), trim, 4.0, true)
	if "oyohualli" in extras:
		ci.draw_arc(Vector2(0, -52 + br), 8, 0.2, PI - 0.2, 12, trim, 1.6, true)
		Ink.blob(ci, PackedVector2Array([Vector2(0, -46 + br), Vector2(4, -38 + br), Vector2(0, -35 + br), Vector2(-4, -38 + br)]), Color("f4f0e6"), LINE, 1.2)
	if "shaggy" in extras:
		for row in 4:
			for k in 5:
				var p := Vector2(-10 + k * 5 + (row % 2) * 2, -28 + row * 7)
				ci.draw_line(p, p + Vector2(-1 + sway * 0.3, 6), robe.lightened(0.22), 1.8, true)
	if "plumes" in extras:
		for k in 5:
			var a := PI * 0.5 + 0.5 + k * 0.16
			Ink.blob(ci, Ink.oval(Vector2(-8, -48 + br) + Vector2.from_angle(a) * 15, 15 - k, 4.6, a, 12), Color("8a5f48").lightened(0.06 * k), LINE, 1.4)
	# Arm
	var hand := Vector2(15, -33 + br + (sin(t * 6.0) * 3.0 if talking else 0.0))
	if "staff" in extras or "spear" in extras or "flower_staff" in extras:
		hand = Vector2(19, -40 + br)
	Ink.limb(ci, Vector2(6, -47 + br), hand, 5.0, 3.6, robe.lightened(0.06), LINE)
	ci.draw_circle(hand, 3.6, skin, true, -1.0, true)
	if "lyre" in extras:
		_lyre(ci, hand + Vector2(4, -4), t)
	if "wares" in extras:   # a pedlar's tray
		ci.draw_line(Vector2(-8, -50 + br), Vector2(26, -30 + br), LINE, 2.0, true)
		Ink.blob(ci, PackedVector2Array([Vector2(2, -30 + br), Vector2(38, -30 + br), Vector2(35, -22 + br), Vector2(5, -22 + br)]), Color("8a5a34"), LINE, 2.0)
		for k in 4:
			ci.draw_circle(Vector2(9 + k * 8, -33 + br), 3.4, [Color("ff5a72"), Color("c69bff"), Color("ffd23f"), Color("7fe0e8")][k], true, -1.0, true)
	if "red_thread" in extras:
		var line := PackedVector2Array()
		for i in 15:
			var f := i / 14.0
			line.append(hand + Vector2(f * 46, 10 * sin(f * 5.0 + t * 1.6) + 16 * f * f))
		ci.draw_polyline(line, Color("ff3b52"), 2.0, true)
	if "snakes" in extras:
		for k: int in [-1, 1]:
			var sn := PackedVector2Array()
			for i in 13:
				var f := i / 12.0
				sn.append(Vector2(17.5 + k * 5 * sin(f * 9.0 + t), -34 - f * 44))
			ci.draw_polyline(sn, Color("7fae7a") if k > 0 else Color("c9a75a"), 2.6, true)
	head(ci, who, Vector2(1, -65 + br + nod), t, talking, true)
	if "beads" in extras:     # lapis, carnelian and gold, in rows
		for row in 3:
			for k in 7:
				var a := PI * (0.12 + 0.76 * k / 6.0)
				ci.draw_circle(Vector2(0, -53 + br) + Vector2(cos(a) * (6.5 + row * 2.6), sin(a) * (4.5 + row * 3.4)), 1.7, [Color("ff6a3a"), Color("ffd76a"), Color("5fc8e8")][row], true, -1.0, true)
	ci.draw_set_transform(Vector2.ZERO)


static func _lyre(ci: CanvasItem, p: Vector2, t: float) -> void:
	var gold := Color("e8b45a")
	ci.draw_arc(p + Vector2(0, 3), 8, 0, PI, 14, LINE, 6.0, true)
	ci.draw_arc(p + Vector2(0, 3), 8, 0, PI, 14, gold, 3.6, true)
	for k: int in [-1, 1]:
		ci.draw_line(p + Vector2(8 * k, 3), p + Vector2(10 * k, -14), gold, 3.0, true)
	ci.draw_line(p + Vector2(-12, -13), p + Vector2(12, -13), gold, 3.0, true)
	for k in 4:
		ci.draw_line(p + Vector2(-5 + k * 3.4, -12), p + Vector2(-4 + k * 2.8 + sin(t * 30 + k) * 0.4, 9), Color("fff6d8", 0.9), 1.0, true)


## Long hair falls behind the shoulders, so it goes on before the robe.
static func _long_hair(ci: CanvasItem, c: Vector2, hair: Color, t: float, l := 1.0) -> void:
	var sw := sin(t * 1.2) * 1.5
	Ink.blob(ci, Ink.smooth(PackedVector2Array([c + Vector2(-13, -8), c + Vector2(0, -16), c + Vector2(12, -8), c + Vector2(12, 6), c + Vector2(6, 22 * l + sw), c + Vector2(-10, 36 * l + sw), c + Vector2(-19 * minf(1.0, l + 0.35), 27 * l + sw), c + Vector2(-16, 8)]), 2), hair, LINE, 1.8)


static func head(ci: CanvasItem, who: Dictionary, c: Vector2, t: float, _talking := false, hair_done := false) -> void:
	var skin := col(who, "skin")
	var hair := col(who, "hair")
	var kind: String = who.get("hair_kind", "short")
	var extras: Array = who.get("extras", [])
	# Behind the head
	if "feather_crown" in extras:
		for k in 9:
			var a := -PI * 0.5 + (k - 4) * 0.27 + sin(t * 1.5 + k) * 0.02
			var fc := [Color("19b089"), Color("ffd23f"), Color("ff5f8a")][k % 3] as Color
			Ink.blob(ci, Ink.oval(c + Vector2.from_angle(a) * 25, 15, 4.6, a, 12), fc, LINE, 1.4)
	if "sunrays" in extras:
		for k in 14:
			var a := TAU * k / 14 + t * 0.15
			var l := 27.0 + 5.0 * (k % 2) + 1.5 * sin(t * 3 + k)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a - 0.09) * 18, c + Vector2.from_angle(a) * l, c + Vector2.from_angle(a + 0.09) * 18]), Color("ffd96a"))
	if "rabbit_ears" in extras:
		for k: int in [-1, 1]:
			var a := -PI * 0.5 + k * 0.24 + sin(t * 1.3 + k) * 0.05
			Ink.blob(ci, Ink.oval(c + Vector2(k * 6, -9) + Vector2.from_angle(a) * 15, 17, 5.4, a, 16), Color("f7ece2"), LINE, 1.8)
			Ink.blob(ci, Ink.oval(c + Vector2(k * 6, -9) + Vector2.from_angle(a) * 15, 12, 2.6, a, 12), Color("f29aa5"))
	match kind:
		"long":
			if not hair_done: _long_hair(ci, c, hair, t, 0.5)
		"curls":
			for k in 6:
				ci.draw_circle(c + Vector2.from_angle(PI * 0.72 + k * 0.42) * 13.5, 6.6, LINE, true, -1.0, true)
			for k in 6:
				ci.draw_circle(c + Vector2.from_angle(PI * 0.72 + k * 0.42) * 13.5, 5.2, hair.lightened(0.05 * (k % 2)), true, -1.0, true)
		"bun":
			ci.draw_circle(c + Vector2(-4, -17), 7.6, LINE, true, -1.0, true)
			ci.draw_circle(c + Vector2(-4, -17), 6.2, hair, true, -1.0, true)
	if "bear_ears" in extras:
		for k: int in [-1, 1]:
			ci.draw_circle(c + Vector2(k * 10, -12), 6.4, LINE, true, -1.0, true)
			ci.draw_circle(c + Vector2(k * 10, -12), 4.8, Color("6a4a34"), true, -1.0, true)
			ci.draw_circle(c + Vector2(k * 10, -11), 2.4, Color("c99a78"), true, -1.0, true)
	# Face
	Ink.blob(ci, Ink.smooth(PackedVector2Array([c + Vector2(-11, -8), c + Vector2(0, -13), c + Vector2(11, -8), c + Vector2(12, 3), c + Vector2(4, 12), c + Vector2(-4, 12), c + Vector2(-11, 5)]), 2), skin, LINE, 2.0)
	if "beard" in extras:
		Ink.blob(ci, Ink.smooth(PackedVector2Array([c + Vector2(-11, 2), c + Vector2(-6, 6), c + Vector2(3, 6), c + Vector2(12, 2), c + Vector2(9, 12), c + Vector2(3, 17), c + Vector2(-5, 14)]), 1), hair.lightened(0.1), LINE, 1.4)
		ci.draw_line(c + Vector2(1, 9), c + Vector2(6, 8.6), skin.lightened(0.15), 1.8, true)
	if "freckles" in extras:      # the seven stars of the Bear, across her cheeks
		for q: Vector2 in [Vector2(-9, 2), Vector2(-8, 4), Vector2(-6, 5.4), Vector2(-3.5, 6), Vector2(-3, 8.2), Vector2(-0.4, 8.6), Vector2(0, 6.4)]:
			ci.draw_circle(c + q, 0.75, Color("ffe7a0"), true, -1.0, true)
	# Eyes
	var blink := fmod(t + c.x, 3.7) < 0.12
	var eye := String(who.get("eyes", ""))
	if "blindfold" in extras:
		ci.draw_line(c + Vector2(-11, -1), c + Vector2(12, 0), Color("6a5cae"), 7.0, true)
	elif "bandage" in extras:
		ci.draw_line(c + Vector2(-11, 0), c + Vector2(12, 1), Color("e8dcc4"), 6.0, true)
		ci.draw_line(c + Vector2(-11, 1), c + Vector2(12, 2), Color("b9a98a"), 1.2, true)
	elif blink:
		for k: float in [0.0, 8.0]:
			ci.draw_line(c + Vector2(k - 1.5, 1), c + Vector2(k + 1.5, 1), LINE, 1.6, true)
	elif eye != "":
		for k: float in [0.0, 8.0]:
			Ink.blob(ci, Ink.oval(c + Vector2(k, 0.6), 2.5, 4.2, 0.0, 12), LINE)
			ci.draw_circle(c + Vector2(k + 0.6, -0.8), 1.7, Color(eye), true, -1.0, true)
	# Fringe
	match kind:
		"hyacinth":
			hyacinth_hair(ci, c, hair, t)
		"curls":
			for pass_n in 2:
				for k in 9:
					var a := -PI * 1.02 + k * 0.4
					var q := c + Vector2(cos(a) * 12.5, sin(a) * 11.5 - 1.5)
					ci.draw_circle(q, 5.8 if pass_n == 0 else 4.5, LINE if pass_n == 0 else hair.lightened(0.10 * (k % 3)), true, -1.0, true)
			for k in 4:
				ci.draw_circle(c + Vector2(-7 + k * 5, -8.5 + (k % 2) * 2), 4.2, hair.lightened(0.06 + 0.10 * (k % 2)), true, -1.0, true)
		"short":
			Ink.blob(ci, Ink.smooth(PackedVector2Array([c + Vector2(-13, 2), c + Vector2(-13, -10), c + Vector2(-2, -17), c + Vector2(10, -13), c + Vector2(13, -5), c + Vector2(4, -8), c + Vector2(-5, -5), c + Vector2(-9, 1)]), 2), hair, LINE, 1.6)
		_:
			Ink.blob(ci, Ink.smooth(PackedVector2Array([c + Vector2(-13, 1), c + Vector2(-12, -10), c + Vector2(0, -16), c + Vector2(12, -9), c + Vector2(13, -3), c + Vector2(3, -9), c + Vector2(-8, -4)]), 2), hair, LINE, 1.6)
	if "star" in extras:      # Ishtar's eight-pointed star on a band, and long earrings
		ci.draw_arc(c + Vector2(0, 1), 13.0, -PI * 0.92, -PI * 0.08, 16, Color("ffc94a"), 3.4, true)
		for k in 8:
			var a := TAU * k / 8.0
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(2, -13) + Vector2.from_angle(a - 0.5) * 2.6, c + Vector2(2, -13) + Vector2.from_angle(a) * 8.0, c + Vector2(2, -13) + Vector2.from_angle(a + 0.5) * 2.6]), Color("fff0b0"))
		var er := c + Vector2(-10, 6)
		ci.draw_line(er, er + Vector2(sin(t * 1.6), 9), Color("ffc94a"), 2.2, true)
		ci.draw_circle(er + Vector2(sin(t * 1.6), 10), 2.6, Color("5fc8e8"), true, -1.0, true)
	if "violets" in extras:
		for k in 5:
			var p := c + Vector2.from_angle(-PI * 0.93 + k * 0.42) * 14.0
			for q in 4:
				ci.draw_circle(p + Vector2.from_angle(TAU * q / 4 + k) * 2.3, 2.3, Color("b98cff"), true, -1.0, true)
			ci.draw_circle(p, 1.3, Color("ffe08a"), true, -1.0, true)


## Hair made of hyacinth florets.
static func hyacinth_hair(ci: CanvasItem, c: Vector2, hair: Color, t: float, blow := 0.0) -> void:
	var spots: Array[Vector2] = [
		Vector2(-13, 7), Vector2(-15, 0), Vector2(-14, -7), Vector2(-9, -13), Vector2(-2, -16),
		Vector2(5, -15), Vector2(11, -11), Vector2(-10, -4), Vector2(-4, -10), Vector2(4, -11), Vector2(-17, 12)]
	for i in spots.size():
		var p := c + spots[i] + Vector2(-blow * (0.3 + 0.07 * i), sin(t * 2.0 + i) * 0.7)
		var tone := hair.lightened(0.16 * (i % 3)).lerp(Color("d49bff"), 0.18 * (i % 2))
		ci.draw_circle(p, 5.4, LINE, true, -1.0, true)
		for k in 5:
			ci.draw_circle(p + Vector2.from_angle(TAU * k / 5 + i) * 2.7, 2.3, tone, true, -1.0, true)
		ci.draw_circle(p, 1.3, Color("f3e4ff"), true, -1.0, true)


## The discus: bronze, with a sun on it.
static func discus(ci: CanvasItem, p: Vector2, r: float, spin: float, tilt := 1.0) -> void:
	var tex := Art.get_tex("shots/discus")
	if tex:       # the picture's disc is 15 across from the middle
		ci.draw_set_transform(p, spin, Vector2.ONE * r / 15.0)
		ci.draw_texture_rect(tex, Rect2(-32, -32, 64, 64), false)
		ci.draw_set_transform(Vector2.ZERO)
		return
	Ink.blob(ci, Ink.oval(p, r, r * tilt, 0.0, 24), Color("d8963c"), LINE, 2.0)
	Ink.blob(ci, Ink.oval(p, r * 0.72, r * 0.72 * tilt, 0.0, 20), Color("f4c766"))
	for k in 6:
		var a := spin + TAU * k / 6
		ci.draw_line(p + Vector2(cos(a) * r * 0.25, sin(a) * r * 0.25 * tilt), p + Vector2(cos(a) * r * 0.62, sin(a) * r * 0.62 * tilt), Color("a8601f"), 1.6, true)
