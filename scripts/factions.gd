class_name Factions
extends RefCounted
## Who owns what (v0.4.171, Hya): each side's fortified walls wear its own colours.
## 0 is you (Zeus), 1 is Poseidon's Tidecallers. 2 and 3 are spare sides for later
## (more players in PvP, other gods): until they have their own art, their walls are
## Zeus's art recoloured with the side's tint.

const LIST := [
	{"name": "Zeus", "god": "zeus", "tint": Color(0.85, 0.8, 0.65)},
	{"name": "Poseidon", "god": "poseidon", "tint": Color(0.3, 0.6, 0.65)},
	{"name": "Crimson", "god": "", "tint": Color(0.8, 0.3, 0.26)},
	{"name": "Violet", "god": "", "tint": Color(0.58, 0.42, 0.82)},
]
const PLAYER := 0
const POSEIDON := 1
const ALLY := 2   # co-op player two (Crimson until they pick their own god)


static func wall_god(owner: int) -> String:
	## The god whose wall art this side uses, or "" to recolour Zeus's.
	var g: String = LIST[clampi(owner, 0, LIST.size() - 1)]["god"]
	if g == "zeus" or (g != "" and TileArt.has(g + "_wall_top") and TileArt.has(g + "_wall_side")):
		return g
	return ""


static func tint(owner: int) -> Color:
	return LIST[clampi(owner, 0, LIST.size() - 1)]["tint"]


static func recolour(img: Image, c: Color) -> Image:
	## Zeus's art in another side's colours: brightness kept, hue and saturation from the tint,
	## gold trim left gold so the sides still look like one set.
	var out: Image = img.duplicate()
	out.convert(Image.FORMAT_RGBA8)
	for y in out.get_height():
		for x in out.get_width():
			var p := out.get_pixel(x, y)
			if p.s > 0.35 and p.h > 0.08 and p.h < 0.17:
				continue   # gold
			var l := p.get_luminance()
			var q := Color(c.r * l * 1.9, c.g * l * 1.9, c.b * l * 1.9, p.a)
			out.set_pixel(x, y, p.lerp(q, 0.75))
	return out
