class_name Regions
## The look of each part of the world.
##   sky_top / sky_low: background gradient.  fog: what far things fade into.
##   ink: the ground's body.  rim: light along its edge.  grass, bloom: what grows on it.

const ALL := {
	"asphodel": {
		"id": "asphodel", "name": "The Asphodel Meadows",
		"sky_top": Color("0d1226"), "sky_low": Color("4b5a86"), "fog": Color("66769f"),
		"ink": Color("0a0c18"), "rim": Color("8fa3d6"), "grass": Color("39466e"), "bloom": Color("e9e6f7"),
		"mote": Color("cfd8ff"), "scene": "meadow", "music": "asphodel",
	},
	"pines": {
		"id": "pines", "name": "The Lapith Pines",
		"sky_top": Color("0a1418"), "sky_low": Color("3f6660"), "fog": Color("5c8a7e"),
		"ink": Color("070d0f"), "rim": Color("8fcdb4"), "grass": Color("26463f"), "bloom": Color("d9b36a"),
		"mote": Color("ffe3a6"), "scene": "pines", "music": "asphodel",
	},
	"moon": {
		"id": "moon", "name": "The Rabbit's Court",
		"sky_top": Color("1a0d22"), "sky_low": Color("8a3f55"), "fog": Color("b8646a"),
		"ink": Color("12080f"), "rim": Color("ffb08a"), "grass": Color("5a2438"), "bloom": Color("ff8fa3"),
		"mote": Color("ffd0a0"), "scene": "court", "music": "moon",
	},
	"lesbos": {
		"id": "lesbos", "name": "Lesbos, the Singing Isle",
		"sky_top": Color("1b1440"), "sky_low": Color("c46a8e"), "fog": Color("d98aa4"),
		"ink": Color("0f0a20"), "rim": Color("ffc6a8"), "grass": Color("4a3568"), "bloom": Color("c79bff"),
		"mote": Color("ffe0c8"), "scene": "isle", "music": "lesbos",
	},
	"leuke": {
		"id": "leuke", "name": "Leuke, the White Isle",
		"sky_top": Color("24406e"), "sky_low": Color("f2b8a0"), "fog": Color("f7dccb"),
		"ink": Color("1a2140"), "rim": Color("fff3d8"), "grass": Color("6d8fb0"), "bloom": Color("ffffff"),
		"mote": Color("ffffff"), "scene": "heights", "music": "leuke",
	},
	"lethe": {
		"id": "lethe", "name": "Lethe, the River That Forgets",
		"sky_top": Color("060b14"), "sky_low": Color("2c5c70"), "fog": Color("6f9fae"),
		"ink": Color("050a10"), "rim": Color("bfe6ee"), "grass": Color("2a4a58"), "bloom": Color("dff6fb"),
		"mote": Color("dff6fb"), "scene": "drowned", "music": "lethe",
	},
	"thread": {
		"id": "thread", "name": "The Thin Place",
		"sky_top": Color("241436"), "sky_low": Color("f0a860"), "fog": Color("ffd9a0"),
		"ink": Color("140c1e"), "rim": Color("ffd98a"), "grass": Color("6a4a8a"), "bloom": Color("a98bff"),
		"mote": Color("ffe9b0"), "scene": "meadow", "music": "thread",
	},
	"kur": {
		"id": "kur", "name": "Kurnugi, the Land of No Return",
		"sky_top": Color("120a10"), "sky_low": Color("7a4a34"), "fog": Color("a8704c"),
		"ink": Color("0e0809"), "rim": Color("e8b878"), "grass": Color("4a2f2a"), "bloom": Color("4f7fd0"),
		"mote": Color("e8c898"), "scene": "kur", "music": "kur",
	},
	"flower": {
		"id": "flower", "name": "Tamoanchan, House of Flowers",
		"sky_top": Color("062025"), "sky_low": Color("2f9a78"), "fog": Color("62c79a"),
		"ink": Color("04120f"), "rim": Color("ffd75e"), "grass": Color("1b6b4d"), "bloom": Color("ff5f8a"),
		"mote": Color("fff08a"), "scene": "garden", "music": "flower",
	},
}


static func of(id: String) -> Dictionary:
	return ALL.get(id, ALL["asphodel"])
