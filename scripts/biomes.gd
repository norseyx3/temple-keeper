class_name Biomes
extends RefCounted
## Level biomes (v0.4.180, Hya): the same temple game in different places. A biome recolours
## the natural tiles (rock, dirt, bedrock, water), changes the light, fog and sky, and adds
## drifting particles. Built tiles (floors, walls, rooms) keep their art.
## Hya's own art wins: art/tiles/<biome>/rock_top.png (any natural tile name) replaces the
## recoloured one for that biome.
## Campaign levels pick a biome from CAMPAIGN; custom maps say "biome: snow" in the .tkmap.

const LIST := ["temple", "desert", "snow", "lava", "underwater", "outdoor",
	"mediterranean", "jungle", "beach", "volcano", "forest", "plains"]
const NAMES := {"temple": "Temple caverns", "desert": "Desert", "snow": "Snow", "lava": "Lava",
	"underwater": "Under the sea", "outdoor": "Outdoors", "mediterranean": "Mediterranean",
	"jungle": "Jungle", "beach": "Beach", "volcano": "Volcano", "forest": "Forest", "plains": "Plains"}
## Temple level -> biome. A design choice that is easy to change (v0.4.180): Poseidon's
## underwater home comes last in the first run, then it cycles.
## v0.4.192: all twelve, from Zeus's Greek home out to Poseidon's sea for the finale.
const CAMPAIGN := ["temple", "mediterranean", "plains", "forest", "desert", "beach",
	"jungle", "snow", "outdoor", "lava", "volcano", "underwater"]

## Per biome: three-stop colour ramps by brightness (dark, mid, light) for each natural tile
## group, plus how much of the original colour survives, and the scene settings.
const DEF := {
	"temple": {},
	"desert": {
		"rock_top": [Color(0.42, 0.28, 0.16), Color(0.74, 0.55, 0.33), Color(0.95, 0.82, 0.58)],
		"rock_side": [Color(0.36, 0.22, 0.12), Color(0.66, 0.45, 0.26), Color(0.88, 0.70, 0.46)],
		"dirt": [Color(0.55, 0.42, 0.25), Color(0.80, 0.66, 0.44), Color(0.96, 0.88, 0.66)],
		"bedrock": [Color(0.20, 0.12, 0.08), Color(0.40, 0.26, 0.16), Color(0.58, 0.40, 0.26)],
		"water": [Color(0.05, 0.30, 0.32), Color(0.12, 0.55, 0.52), Color(0.45, 0.85, 0.78)],
		"keep": 0.12,
		"bg": Color(0.10, 0.07, 0.04), "ambient": Color(0.75, 0.6, 0.45), "ambient_energy": 0.45,
		"sun": Color(1.0, 0.85, 0.6), "sun_energy": 0.7,
		"fog": Color(0.55, 0.42, 0.28), "fog_density": 0.007,
		"particles": "dust",
	},
	"snow": {
		"rock_top": [Color(0.55, 0.62, 0.72), Color(0.84, 0.89, 0.95), Color(1.0, 1.0, 1.0)],
		"rock_side": [Color(0.20, 0.24, 0.32), Color(0.42, 0.48, 0.58), Color(0.68, 0.74, 0.82)],
		"dirt": [Color(0.50, 0.58, 0.68), Color(0.76, 0.83, 0.90), Color(0.94, 0.97, 1.0)],
		"bedrock": [Color(0.08, 0.10, 0.16), Color(0.20, 0.24, 0.34), Color(0.36, 0.42, 0.54)],
		"water": [Color(0.45, 0.62, 0.78), Color(0.68, 0.84, 0.94), Color(0.90, 0.97, 1.0)],
		"water_still": true,   # frozen
		"keep": 0.1,
		"bg": Color(0.05, 0.07, 0.10), "ambient": Color(0.6, 0.7, 0.9), "ambient_energy": 0.5,
		"sun": Color(0.85, 0.92, 1.0), "sun_energy": 0.55,
		"fog": Color(0.7, 0.78, 0.9), "fog_density": 0.009,
		"particles": "snow",
	},
	"lava": {
		"rock_top": [Color(0.05, 0.04, 0.04), Color(0.20, 0.15, 0.14), Color(0.40, 0.30, 0.26)],
		"rock_side": [Color(0.04, 0.03, 0.03), Color(0.16, 0.11, 0.10), Color(0.34, 0.22, 0.18)],
		"dirt": [Color(0.10, 0.07, 0.06), Color(0.26, 0.19, 0.16), Color(0.45, 0.34, 0.28)],
		"bedrock": [Color(0.02, 0.01, 0.01), Color(0.10, 0.05, 0.04), Color(0.22, 0.10, 0.06)],
		"water": [Color(0.45, 0.05, 0.0), Color(0.95, 0.35, 0.05), Color(1.0, 0.85, 0.35)],
		"water_glow": 1.6,   # the lava shines
		"keep": 0.06,
		"bg": Color(0.08, 0.02, 0.01), "ambient": Color(0.8, 0.4, 0.3), "ambient_energy": 0.4,
		"sun": Color(1.0, 0.55, 0.35), "sun_energy": 0.35,
		"fog": Color(0.35, 0.1, 0.05), "fog_density": 0.012,
		"particles": "embers",
	},
	"underwater": {
		"rock_top": [Color(0.04, 0.16, 0.20), Color(0.14, 0.40, 0.42), Color(0.36, 0.66, 0.62)],
		"rock_side": [Color(0.03, 0.12, 0.16), Color(0.10, 0.32, 0.36), Color(0.28, 0.54, 0.54)],
		"dirt": [Color(0.40, 0.42, 0.36), Color(0.66, 0.68, 0.58), Color(0.86, 0.86, 0.74)],
		"bedrock": [Color(0.01, 0.05, 0.08), Color(0.04, 0.14, 0.20), Color(0.10, 0.26, 0.32)],
		"water": [Color(0.0, 0.05, 0.16), Color(0.02, 0.18, 0.38), Color(0.15, 0.40, 0.62)],
		"keep": 0.12,
		"bg": Color(0.0, 0.06, 0.10), "ambient": Color(0.35, 0.65, 0.8), "ambient_energy": 0.5,
		"sun": Color(0.55, 0.85, 1.0), "sun_energy": 0.45,
		"fog": Color(0.05, 0.3, 0.4), "fog_density": 0.03,
		"particles": "bubbles",
	},
	"outdoor": {
		"rock_top": [Color(0.10, 0.22, 0.08), Color(0.28, 0.48, 0.18), Color(0.55, 0.72, 0.32)],
		"rock_side": [Color(0.22, 0.16, 0.11), Color(0.44, 0.34, 0.24), Color(0.66, 0.56, 0.42)],
		"dirt": [Color(0.32, 0.26, 0.16), Color(0.55, 0.47, 0.32), Color(0.76, 0.70, 0.52)],
		"bedrock": [Color(0.10, 0.10, 0.10), Color(0.26, 0.26, 0.26), Color(0.45, 0.45, 0.44)],
		"water": [Color(0.05, 0.20, 0.35), Color(0.15, 0.42, 0.62), Color(0.55, 0.78, 0.92)],
		"keep": 0.15,
		"bg": Color(0.45, 0.65, 0.88), "ambient": Color(0.75, 0.82, 0.95), "ambient_energy": 0.7,
		"sun": Color(1.0, 0.95, 0.85), "sun_energy": 1.1,
		"fog": Color(0.7, 0.8, 0.92), "fog_density": 0.006,
		"particles": "leaves", "daylight": true,
	},
	# v0.4.187 (Hya): six more, for the gods to come. Mediterranean is the Greek homeland.
	"mediterranean": {
		"rock_top": [Color(0.24, 0.30, 0.14), Color(0.62, 0.64, 0.42), Color(0.96, 0.94, 0.84)],
		"rock_side": [Color(0.46, 0.38, 0.28), Color(0.76, 0.68, 0.54), Color(0.94, 0.89, 0.78)],
		"dirt": [Color(0.42, 0.22, 0.12), Color(0.68, 0.40, 0.24), Color(0.86, 0.60, 0.40)],
		"bedrock": [Color(0.18, 0.16, 0.14), Color(0.36, 0.33, 0.29), Color(0.52, 0.48, 0.42)],
		"water": [Color(0.02, 0.28, 0.50), Color(0.08, 0.55, 0.75), Color(0.45, 0.85, 0.92)],
		"keep": 0.12,
		"bg": Color(0.50, 0.72, 0.95), "ambient": Color(0.95, 0.88, 0.75), "ambient_energy": 0.75,
		"sun": Color(1.0, 0.94, 0.82), "sun_energy": 1.2,
		"fog": Color(0.80, 0.88, 0.95), "fog_density": 0.004,
		"particles": "dust", "daylight": true,
	},
	"jungle": {
		"rock_top": [Color(0.03, 0.14, 0.05), Color(0.12, 0.36, 0.12), Color(0.38, 0.62, 0.22)],
		"rock_side": [Color(0.08, 0.10, 0.05), Color(0.22, 0.26, 0.14), Color(0.40, 0.44, 0.26)],
		"dirt": [Color(0.12, 0.08, 0.04), Color(0.28, 0.20, 0.10), Color(0.46, 0.36, 0.20)],
		"bedrock": [Color(0.04, 0.06, 0.04), Color(0.12, 0.16, 0.10), Color(0.24, 0.28, 0.20)],
		"water": [Color(0.04, 0.16, 0.10), Color(0.12, 0.34, 0.24), Color(0.36, 0.56, 0.40)],
		"keep": 0.12,
		"bg": Color(0.08, 0.16, 0.08), "ambient": Color(0.55, 0.75, 0.5), "ambient_energy": 0.5,
		"sun": Color(0.95, 1.0, 0.8), "sun_energy": 0.7,
		"fog": Color(0.35, 0.5, 0.3), "fog_density": 0.014,
		"particles": "fireflies", "daylight": true,
	},
	"beach": {
		"rock_top": [Color(0.62, 0.54, 0.38), Color(0.88, 0.80, 0.62), Color(1.0, 0.96, 0.84)],
		"rock_side": [Color(0.44, 0.36, 0.26), Color(0.70, 0.60, 0.44), Color(0.88, 0.80, 0.64)],
		"dirt": [Color(0.70, 0.62, 0.46), Color(0.90, 0.84, 0.68), Color(1.0, 0.98, 0.88)],
		"bedrock": [Color(0.20, 0.18, 0.16), Color(0.40, 0.36, 0.32), Color(0.58, 0.54, 0.48)],
		"water": [Color(0.0, 0.35, 0.45), Color(0.10, 0.65, 0.72), Color(0.60, 0.92, 0.90)],
		"keep": 0.1,
		"bg": Color(0.55, 0.78, 0.95), "ambient": Color(0.9, 0.9, 0.85), "ambient_energy": 0.75,
		"sun": Color(1.0, 0.96, 0.88), "sun_energy": 1.2,
		"fog": Color(0.85, 0.92, 0.96), "fog_density": 0.005,
		"particles": "spray", "daylight": true,
	},
	"volcano": {
		"rock_top": [Color(0.04, 0.04, 0.04), Color(0.18, 0.17, 0.17), Color(0.38, 0.36, 0.35)],
		"rock_side": [Color(0.08, 0.03, 0.02), Color(0.24, 0.10, 0.06), Color(0.46, 0.22, 0.12)],
		"dirt": [Color(0.12, 0.12, 0.12), Color(0.30, 0.29, 0.28), Color(0.50, 0.48, 0.46)],
		"bedrock": [Color(0.02, 0.01, 0.01), Color(0.10, 0.05, 0.04), Color(0.22, 0.10, 0.06)],
		"water": [Color(0.45, 0.05, 0.0), Color(0.95, 0.35, 0.05), Color(1.0, 0.85, 0.35)],
		"water_glow": 1.6,
		"keep": 0.06,
		"bg": Color(0.14, 0.10, 0.09), "ambient": Color(0.7, 0.6, 0.55), "ambient_energy": 0.45,
		"sun": Color(1.0, 0.8, 0.65), "sun_energy": 0.65,
		"fog": Color(0.28, 0.25, 0.24), "fog_density": 0.01,
		"particles": "ash", "daylight": true,
	},
	"forest": {
		"rock_top": [Color(0.04, 0.12, 0.05), Color(0.14, 0.30, 0.14), Color(0.32, 0.50, 0.24)],
		"rock_side": [Color(0.14, 0.09, 0.05), Color(0.32, 0.22, 0.13), Color(0.50, 0.38, 0.24)],
		"dirt": [Color(0.20, 0.13, 0.06), Color(0.40, 0.28, 0.14), Color(0.60, 0.46, 0.26)],
		"bedrock": [Color(0.06, 0.06, 0.06), Color(0.18, 0.18, 0.16), Color(0.32, 0.32, 0.28)],
		"water": [Color(0.02, 0.12, 0.18), Color(0.08, 0.28, 0.36), Color(0.30, 0.52, 0.56)],
		"keep": 0.14,
		"bg": Color(0.30, 0.45, 0.55), "ambient": Color(0.65, 0.75, 0.6), "ambient_energy": 0.6,
		"sun": Color(1.0, 0.95, 0.8), "sun_energy": 0.9,
		"fog": Color(0.5, 0.6, 0.5), "fog_density": 0.009,
		"particles": "leaves", "daylight": true,
	},
	"plains": {
		"rock_top": [Color(0.30, 0.32, 0.10), Color(0.58, 0.62, 0.26), Color(0.84, 0.84, 0.48)],
		"rock_side": [Color(0.26, 0.18, 0.10), Color(0.48, 0.38, 0.24), Color(0.68, 0.58, 0.42)],
		"dirt": [Color(0.40, 0.32, 0.20), Color(0.64, 0.54, 0.36), Color(0.84, 0.76, 0.56)],
		"bedrock": [Color(0.12, 0.12, 0.12), Color(0.28, 0.28, 0.26), Color(0.46, 0.46, 0.42)],
		"water": [Color(0.05, 0.22, 0.38), Color(0.15, 0.45, 0.65), Color(0.55, 0.80, 0.92)],
		"keep": 0.14,
		"bg": Color(0.50, 0.70, 0.92), "ambient": Color(0.85, 0.85, 0.8), "ambient_energy": 0.75,
		"sun": Color(1.0, 0.96, 0.85), "sun_energy": 1.15,
		"fog": Color(0.80, 0.85, 0.90), "fog_density": 0.004,
		"particles": "pollen", "daylight": true,
	},
}

## Small rule changes per biome (v0.4.183, Claude's first pick, easy to change):
## hunger, tire (follower rates), enemy (Tidecaller strength), faith (Oracle prayer).
const MODS := {
	"desert": {"tire": 1.2, "about": "The heat tires followers 20% faster."},
	"snow": {"hunger": 1.25, "ice": 1.0, "about": "The cold makes followers 25% hungrier, and the lakes are frozen: anyone can walk (and slide, 40% faster) across the ice, raiders too."},
	"lava": {"enemy": 0.9, "faith": 1.1, "no_swim": 1.0, "about": "The heat saps the sea-born Tidecallers (10% weaker), prayers burn 10% brighter, and standing beside the lava scorches anyone."},
	"underwater": {"enemy": 1.15, "about": "Poseidon's home waters: Tidecallers are 15% stronger."},
	"outdoor": {"faith": 1.15, "about": "Under the open sky, Oracles pray 15% better."},
	"mediterranean": {"faith": 1.1, "about": "Zeus's own homeland: prayers are 10% stronger."},
	"jungle": {"hunger": 0.85, "tire": 1.1, "about": "Fruit everywhere: followers get hungry 15% slower, but the damp heat tires them 10% faster."},
	"beach": {"enemy": 1.1, "about": "Poseidon's shore: Tidecallers are 10% stronger."},
	"volcano": {"tire": 1.15, "no_swim": 1.0, "about": "Ash and heat tire followers 15% faster, nobody swims the lava, and standing beside it scorches."},
	"forest": {"hunger": 0.9, "about": "Nuts and berries: followers get hungry 10% slower."},
	"plains": {"tire": 0.9, "about": "Open, easy ground: followers tire 10% slower."},
}

## Weather (v0.4.190): a biome's passing event, a minute or so at a time. Same keys as MODS,
## plus "move" (walking speed for everyone).
const WEATHER := {
	"sandstorm": {"name": "Sandstorm", "move": 0.75, "fog": 3.0, "particles": 3.0,
		"about": "A sandstorm! Everyone walks 25% slower until it passes."},
	"blizzard": {"name": "Blizzard", "move": 0.8, "hunger": 1.5, "fog": 3.0, "particles": 3.0,
		"about": "A blizzard! Everyone walks 20% slower and followers grow hungry fast."},
	"ashfall": {"name": "Ashfall", "tire": 1.5, "fog": 2.0, "particles": 3.0,
		"about": "Ash rains from the mountain. Followers tire 50% faster."},
	"rain": {"name": "Rain", "hunger": 0.7, "faith": 1.1, "fog": 1.6, "rain": true,
		"about": "Warm rain: the land is generous (hunger 30% slower) and prayers rise 10%."},
	"thunderstorm": {"name": "Thunderstorm", "power_cost": 0.5, "fog": 1.5, "rain": true, "bolts": true,
		"about": "A thunderstorm: Zeus's own sky! Powers cost half as much, and stray bolts strike raiders."},
	"heatwave": {"name": "Heatwave", "tire": 1.3, "enemy": 0.9, "fog": 1.3,
		"about": "A heatwave: followers tire 30% faster, and the sea-born Tidecallers wilt (10% weaker)."},
}
const BIOME_WEATHER := {
	"desert": ["sandstorm", "heatwave"], "snow": ["blizzard"], "lava": ["ashfall"],
	"volcano": ["ashfall"], "jungle": ["rain"], "forest": ["rain", "thunderstorm"], "plains": ["rain", "heatwave", "thunderstorm"],
	"outdoor": ["rain", "thunderstorm"], "mediterranean": ["heatwave", "rain", "thunderstorm"], "beach": ["rain", "heatwave"],
}

static var current := "temple"
static var weather := ""   # the event happening now, or ""


static func frozen() -> bool:
	return MODS.get(current, {}).has("ice")

static func no_swim() -> bool:
	## Lava: nobody swims, not even Hippocamp Riders.
	return MODS.get(current, {}).has("no_swim")

static func mod(key: String) -> float:
	var m := float(MODS.get(current, {}).get(key, 1.0))
	if weather != "":
		m *= float(WEATHER[weather].get(key, 1.0))
	return m

static func about() -> String:
	return str(MODS.get(current, {}).get("about", ""))
static var _cache := {}   # "biome|path" -> ImageTexture


static func for_level(level: int) -> String:
	return CAMPAIGN[(maxi(1, level) - 1) % CAMPAIGN.size()]

static func set_biome(b: String) -> void:
	if not (b in LIST):
		b = "temple"
	if b == current:
		return
	current = b
	weather = ""
	WallTiles.clear_cache()
	SurfaceDecor.clear_cache()

static func info() -> Dictionary:
	return DEF.get(current, {})

static func group(file_path: String) -> String:
	## Which natural tile group a PNG belongs to ("" for built tiles that keep their art).
	var f := file_path.get_file().get_basename()
	for g in ["rock_top", "rock_side", "bedrock", "dirt", "water"]:
		if f == g or f.begins_with(g + "_"):
			return g
	return ""

static func texture(p: String) -> Texture2D:
	## The tile texture at path p, as this biome shows it.
	var g := group(p)
	if current == "temple" or g == "":
		return load(p)
	var key := current + "|" + p
	if _cache.has(key):
		return _cache[key]
	var own := "res://art/tiles/%s/%s" % [current, p.get_file()]
	var tex: Texture2D
	if ResourceLoader.exists(own):
		tex = load(own)
	else:
		var img: Image = (load(p) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		tex = ImageTexture.create_from_image(recolour(img, g))
	_cache[key] = tex
	return tex

static func recolour(img: Image, g: String, biome := "") -> Image:
	var d: Dictionary = DEF.get(biome if biome != "" else current, {})
	var ramp_key := "bedrock" if g == "bedrock" else g
	if g == "bedrock" and not d.has("bedrock"):
		ramp_key = "rock_side"
	if not d.has(ramp_key):
		return img
	var ramp: Array = d[ramp_key]
	var keep: float = d.get("keep", 0.1)
	var out := img.duplicate() as Image
	# Stretch the tile's own brightness range over the ramp so contrast survives.
	var lo := 1.0
	var hi := 0.0
	for y in img.get_height():
		for x in img.get_width():
			var l := img.get_pixel(x, y).get_luminance()
			lo = minf(lo, l)
			hi = maxf(hi, l)
	var span := maxf(0.05, hi - lo)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var t := clampf((c.get_luminance() - lo) / span, 0.0, 1.0)
			var r: Color = ramp[0].lerp(ramp[1], t * 2.0) if t < 0.5 else ramp[1].lerp(ramp[2], t * 2.0 - 1.0)
			var mixed := r.lerp(c, keep)
			mixed.a = c.a
			out.set_pixel(x, y, mixed)
	return out
