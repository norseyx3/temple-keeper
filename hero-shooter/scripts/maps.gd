class_name Maps
## Arenas drawn as text, one letter per 2 m square. Easy to redraw.
##   # wall   . floor   , second floor   p altar floor   ~ water   b low cover   c column   T statue
##   1 low step (0.9 m)   2 gallery (3 m)   ^ v < > ramps, pointing uphill   S spawn   A altar   h H healing ambrosia
##   B cover on the gallery (4.15 m)   J a spring that throws you up to the gallery beside it
## "turn" 2: the drawn half is spun half way round to make the other side.
## "turn" 1: used as drawn.
## "turn" 4: the drawn quarter is spun round four times.

const ALL := {
	"court": {
		"name": "The Broken Court", "turn": 2, "mode": "koth", "sky": "day", "theme": "olympus",
		"rows": [
			"#########################",
			"#######SSSSSSSSSSS#######",
			"####,,,SSSSSSSSSSS,,,####",
			"###,,,,####,,,####,,,,###",
			"##,,,,,,,,,,,,,,,,,,,,,##",
			"##,,h,,,,,,,T,,,,,,,h,,##",
			"##vvv,,c,,,,,,,,,c,,,,,##",
			"##vvv,,,,,,,,,,,,,,,,,,##",
			"##vvv...bb.....bb......##",
			"##2222.................##",
			"##2222.###..c..###..b..##",
			"##2222.###.....###.....##",
			"##2222.###.....###.....##",
			"##2222<<<........b...c.##",
			"##2222<<<...h..........##",
			"##2222.....vvv...~~~~~~##",
			"##..J.....11111..~~~~~~##",
			"##..b....>11111<.....b.##",
			"##.......>11A11<.......##",
		],
	},
	"ball_court": {
		"name": "The Ball Court of Xibalba", "turn": 2, "mode": "koth", "sky": "night", "theme": "xibalba",
		"rows": [
			"#########################",
			"########SSSSSSSSS########",
			"#####...SSSSSSSSS...#####",
			"###....###.....###....###",
			"##.....................##",
			"##..T......bbb......h..##",
			"##.....................##",
			"##.####...........####.##",
			"##.####..c.....c..####.##",
			"##.vv##...........##vv.##",
			"##.vv##..b.....b..##vv.##",
			"##.22222.........22222.##",
			"##.22222<<.....>>22222.##",
			"##.22222.........22222.##",
			"##.##222...ppp...222##.##",
			"##..#222..ppppp..222#..##",
			"##..J222..ppApp..222J..##",
		],
	},
	"asphodel": {
		"name": "Asphodel", "turn": 2, "mode": "koth", "sky": "dead", "theme": "asphodel",
		"rows": [
			"###########################",
			"#########SSSSSSSSS#########",
			"####.....SSSSSSSSS.....####",
			"##......###.....###......##",
			"##.......................##",
			"##..h...c....T....c...h..##",
			"##.......................##",
			"##..####....bbb....####..##",
			"##..#222<<.......>>222#..##",
			"##..#222...c...c...222#..##",
			"##..#222...........222#..##",
			"##...J.......b.......J...##",
			"##~~~~~~~..~~.~~..~~~~~~~##",
			"##~~~~~~~..~~p~~..~~~~~~~##",
			"##..b...~..ppppp..~...b..##",
			"##......~.ppppppp.~......##",
			"##..c.....pppAppp.....c..##",
		],
	},
	"two_truths": {   # where the heart is weighed, on the bank of the river
		"name": "The Hall of Two Truths", "turn": 2, "mode": "koth", "sky": "gold", "theme": "egypt",
		"rows": [
			"#########################",
			"########SSSSSSSSS########",
			"###.....SSSSSSSSS.....###",
			"##......,,,,,,,,,......##",
			"##..####..,,,,,..####..##",
			"##..####..,,T,,..####..##",
			"##..h.....,,,,,.....h..##",
			"##........c...c........##",
			"##222<<...........>>222##",
			"##222<<..b.....b..>>222##",
			"##2222.............2222##",
			"##2222.c..#####..c.2222##",
			"##2222.............2222##",
			"##.J.....c.....c.....J.##",
			"##~~~~~~..ppppp..~~~~~~##",
			"##~~~~~~.ppppppp.~~~~~~##",
			"##..b....pppAppp....b..##",
		],
	},
	"moon": {   # Chang'e's home: everyone falls slowly here
		"name": "The Moon Palace", "turn": 2, "mode": "koth", "sky": "moon", "theme": "moon", "pull": 0.55,
		"rows": [
			"#########################",
			"########SSSSSSSSS########",
			"######..SSSSSSSSS..######",
			"###...................###",
			"##....c...........c....##",
			"##..h.......T.......h..##",
			"##.....###.....###.....##",
			"##.....#22<<.>>22#.....##",
			"##.....#22.....22#.....##",
			"##.....222.....222.....##",
			"##..b...............b..##",
			"##....vv.........vv....##",
			"##....vv.........vv....##",
			"##....22..b...b..22....##",
			"##.h..22...ppp...22..h.##",
			"##....22<<ppppp>>22....##",
			"##...J22.pppAppp.22J...##",
		],
	},
	"five_altars": {
		"name": "The Five Altars", "turn": 4, "mode": "flash", "sky": "dusk",
		"names": ["The Grove", "The Forge", "The Temple", "The Sea Shrine", "The Ball Court"],
		"rows": [
			"#######################",
			"#################SSSSSS",
			"####..........####SSSSS",
			"###............###SSSSS",
			"##..22222J......##,,,,,",
			"##..22222..h.....#,,,,,",
			"##..22.....b...........",
			"##..^^...ppppp...#..b..",
			"##..^^...ppppp...###...",
			"##..^^b..ppApp...###...",
			"##.......ppppp...###...",
			"##..h....ppppp.....c...",
			"##..........b..........",
			"###..c...............~~",
			"####...####..b..###..~~",
			"####...####.....###....",
			"##.....####..........b.",
			"####...........c.......",
			"#SSS.........b.......vv",
			"#SSS...............1111",
			"#SSS......bb.......1111",
			"#SSS..............>1111",
			"A",
		],
	},
	"houses": {   # the test houses of the Popol Vuh, where the lords of Xibalba send their guests
		"name": "The Houses of Xibalba", "turn": 4, "mode": "flash", "sky": "night", "theme": "xibalba",
		"names": ["The Cold House", "The Jaguar House", "The Dark House", "The Bat House", "The Fire House"],
		"lamps": [Color(0.5, 0.85, 1.0), Color(1.0, 0.8, 0.3), Color(0.45, 1.0, 0.6), Color(0.75, 0.5, 1.0), Color(1.0, 0.42, 0.2)],
		"rows": [
			"#######################",
			"#################SSSSSS",
			"####..........###SSSSSS",
			"##.............##SSSSSS",
			"##..2222J..2222..#,,,,,",
			"##..2222...2222........",
			"##..22.......22....c...",
			"##..22..ppp..22........",
			"##.....ppppp......bb...",
			"##.....ppApp...........",
			"##.....ppppp......bb..T",
			"##..22..ppp..22........",
			"##..22.......22....c...",
			"##..2222...2222........",
			"##..2222...2222...b....",
			"##..^^.......^^...b....",
			"##..^^..h....^^........",
			"####^^.......^^..##....",
			"#SSS.............##..vv",
			"#SSS....bb.........1111",
			"#SSS...............1111",
			"#SSS..............>1111",
			"A",
		],
	},
	"training": {
		"name": "The Training Ground", "turn": 1, "mode": "range", "sky": "day", "theme": "olympus",
		"marks": {"10 m": 21, "20 m": 16, "30 m": 11, "40 m": 6},   # rows, counted from the line in front of your home
		"foes": [[11, 21], [8, 16], [14, 16], [11, 11], [4, 4]], "friends": [[4, 24], [7, 23]],
		"rows": [
			"#######################",
			"##########SSS##########",
			"##...................##",
			"##...................##",
			"##2222...........2222##",
			"##2222...........2222##",
			"##.^^.............^^.##",
			"##.^^.............^^.##",
			"##.^^.............^^.##",
			"##...................##",
			"##...................##",
			"##,,,,,,,,,,,,,,,,,,,##",
			"##...................##",
			"##.c...............c.##",
			"##...................##",
			"##...................##",
			"##,,,,,,,,,,,,,,,,,,,##",
			"##.................####",
			"##~~~~....bbb......####",
			"##~~~~.............####",
			"##~~~~.............####",
			"##,,,,,,,,,,,,,,,,,,,##",
			"##................2222#",
			"##..............>>2222#",
			"##..............>>2222#",
			"##...................##",
			"##,,,,,,,,,,,,,,,,,,,##",
			"##,,,,,,,SSSSS,,,,,,,##",
			"##,,h,,,,SSSSS,,,,h,,##",
			"##,,,,,,,SSSSS,,,,,,,##",
			"##A####################",
			"#######################",
		],
	},
	"yggdrasil": {   # five of the nine worlds in the branches of the ash: four altars up high, one among the roots
		"name": "Yggdrasil", "turn": 4, "mode": "flash", "sky": "aurora", "theme": "norse",
		"names": ["Asgard", "Alfheim", "Midgard", "Vanaheim", "Jotunheim"],
		"lamps": [Color(1.0, 0.8, 0.4), Color(0.85, 0.9, 1.0), Color(0.55, 1.0, 0.7), Color(0.6, 1.0, 0.55), Color(0.92, 0.96, 1.0)],
		"rows": [
			"#######################",
			"#################SSSSSS",
			"####...........##SSSSSS",
			"###............##SSSSSS",
			"##...............,,,,,,",
			"##...222222222....,,,,.",
			"##..J222222222.........",
			"##...22B222222....c....",
			"##...222222222.........",
			"##...2222A2222<<<....bb",
			"##...222222222<<<......",
			"##...222222B22.........",
			"##.h.222222222...J222..",
			"##...222222222....222..",
			"##......^^.......##22..",
			"##......^^.......##^^..",
			"####....^^.........^^..",
			"####.............b.^^..",
			"#SSS...............c...",
			"#SSS...c...b.......pppp",
			"#SSS..............ppppp",
			"#SSS..............ppppp",
			"A",
		],
	},
	"rivers": {   # the five rivers of the underworld, one round each altar
		"name": "The Five Rivers", "turn": 4, "mode": "flash", "sky": "dead", "theme": "asphodel",
		"names": ["The Styx", "The Acheron", "The Lethe", "The Cocytus", "The Phlegethon"],
		"rivers": [Color(0.25, 0.75, 0.5), Color(0.35, 0.45, 0.9), Color(0.9, 0.88, 1.0), Color(0.5, 0.9, 1.0), Color(1.0, 0.4, 0.15)],
		"lamps": [Color(0.4, 1.0, 0.65), Color(0.45, 0.6, 1.0), Color(0.95, 0.9, 1.0), Color(0.6, 0.95, 1.0), Color(1.0, 0.45, 0.2)],
		"rows": [
			"#######################",
			"#################SSSSSS",
			"####...........##SSSSSS",
			"##.............##SSSSSS",
			"##22J........b...#,,,,,",
			"##22.~~~...~~~....,,,,,",
			"##22.~.......~.........",
			"##22.~..ppp..~....c....",
			"##22...ppppp.....2222..",
			"##22...ppApp.....2222..",
			"##^^...ppppp.....^^....",
			"##^^.~..ppp..~...^^....",
			"##^^.~.......~...^^..T.",
			"##...~~~...~~~.........",
			"##...........~~~.......",
			"##..h.........~~~...b..",
			"####...........~~~~~...",
			"####..c........~#......",
			"#SSS...........~.....vv",
			"#SSS....bb.....~...1111",
			"#SSS...............1111",
			"#SSS..............>1111",
			"A",
		],
	},
}
const FLASH := ["yggdrasil", "five_altars", "houses", "rivers"]            # one per match
const KOTH := ["court", "ball_court", "asphodel", "two_truths", "moon"]   # one per round, in a random order

## How each letter looks. Lists are picked from at random, so repeat a name to see it more often.
const THEMES := {
	"olympus": {".": ["room_prison_fill"], ",": ["room_statue_fill"], "2": ["gate_marble"], "ramp": ["gate_marble"], "p": ["room_shrine"], "wall": ["zeus_wall_side", "zeus_wall_side", "zeus_wall_side_2", "zeus_wall_side_3", "zeus_wall_side_4", "zeus_wall_side_5"], "top": "zeus_wall_top", "low": "gate_marble", "water": Color(1, 1, 1), "statues": ["zeus", "hades"]},
	"xibalba": {".": ["room_prison_fill", "room_prison_fill", "room_prison_fill", "rock_top_3"], ",": ["dirt"], "2": ["gate_marble", "gate_marble", "rock_top_3"], "ramp": ["room_prison_fill"], "p": ["room_barracks_fill"], "wall": ["rock_side_4", "rock_side_3", "rock_side_2", "rock_side"], "top": "rock_top_3", "low": "gate_marble", "water": Color(0.85, 0.2, 0.2), "statues": ["ah_puch", "hun_batz"]},
	"asphodel": {".": ["room_statue_fill", "room_statue_fill", "gate_marble"], ",": ["room_statue_fill"], "2": ["bedrock_top"], "ramp": ["gate_marble"], "p": ["room_treasury"], "wall": ["bedrock_side", "bedrock_side", "bedrock_side", "orichalcum_side"], "top": "bedrock_top", "low": "bedrock_side", "water": Color(0.45, 0.4, 0.75), "statues": ["hades", "persephone"]},
	"egypt": {".": ["room_prison_fill", "room_prison_fill", "dirt"], ",": ["room_treasury"], "2": ["gate_marble"], "ramp": ["gate_marble"], "p": ["room_barracks_fill"], "wall": ["gate_marble", "gate_marble", "gate_marble", "gate_marble", "gate_marble"], "top": "gate_marble", "low": "gate_marble", "water": Color(0.45, 0.85, 0.8), "statues": ["horus", "set"], "tint": Color(1.1, 1.05, 0.95), "ground_tint": Color(1.12, 1.08, 1.02)},
	"norse": {".": ["room_prison_fill"], ",": ["room_statue_fill"], "2": ["gate_marble"], "ramp": ["gate_marble"], "p": ["room_statue_fill"], "wall": ["rock_side", "rock_side_2", "rock_side_3"], "top": "room_statue_fill", "low": "rock_side", "water": Color(0.6, 0.85, 1), "statues": ["thor", "freya"], "tint": Color(0.94, 1.0, 1.08), "ground_tint": Color(0.98, 1.04, 1.12)},
	"moon": {".": ["room_statue_fill"], ",": ["room_statue_fill"], "2": ["gate_marble"], "ramp": ["gate_marble"], "p": ["room_shrine"], "wall": ["poseidon_wall_side"], "top": "gate_marble", "low": "gate_marble", "water": Color(0.7, 0.8, 1), "statues": ["chang_e", "hou_yi"], "tint": Color(0.85, 0.9, 1.12)},
}
const SKIES := {   # top, horizon, sun colour, sun strength, ambient colour, ambient strength
	"day": [Color(0.28, 0.5, 0.78), Color(0.78, 0.86, 0.9), Color(1, 0.95, 0.85), 0.8, Color(0.72, 0.76, 0.85), 0.42],
	"dusk": [Color(0.25, 0.25, 0.48), Color(0.95, 0.62, 0.45), Color(1, 0.8, 0.62), 0.75, Color(0.62, 0.6, 0.74), 0.42],
	"night": [Color(0.03, 0.06, 0.1), Color(0.1, 0.24, 0.24), Color(0.75, 0.92, 0.95), 0.95, Color(0.62, 0.8, 0.76), 0.85],
	"gold": [Color(0.24, 0.42, 0.62), Color(0.98, 0.8, 0.55), Color(1, 0.86, 0.6), 0.95, Color(0.8, 0.72, 0.66), 0.45],
	"aurora": [Color(0.05, 0.12, 0.26), Color(0.42, 0.6, 0.66), Color(0.92, 0.97, 1), 0.7, Color(0.72, 0.8, 0.88), 0.72],
	"moon": [Color(0.03, 0.03, 0.12), Color(0.2, 0.2, 0.42), Color(0.95, 0.96, 1), 0.75, Color(0.6, 0.64, 0.95), 0.6],
	"dead": [Color(0.16, 0.13, 0.24), Color(0.5, 0.45, 0.6), Color(0.85, 0.8, 1), 0.6, Color(0.62, 0.58, 0.78), 0.45],
}
const TURN := {"^": ">", ">": "v", "v": "<", "<": "^"}

static func grid(id: String) -> Array:   # -> rows of single letters
	var m: Dictionary = ALL[id]
	var src: Array = m.rows
	var out := []
	if m.turn == 1: return src.map(func(r): return Array(String(r).split("")))
	if m.turn == 2:
		for r in src: out.append(Array(String(r).split("")))
		for i in range(src.size() - 2, -1, -1):
			var row := Array(String(src[i]).reverse().split(""))
			out.append(row.map(func(c): return TURN[TURN[c]] if TURN.has(c) else c))
		return out
	var half: int = src.size() - 1
	var n := half * 2 + 1
	for r in n:
		var row := []; row.resize(n); row.fill("."); out.append(row)
	for r in half:
		for c in half + 1:
			var ch: String = src[r][c]
			var y := r; var x := c
			for k in 4:
				out[y][x] = ch
				ch = TURN.get(ch, ch)
				var ny := x; var nx := n - 1 - y
				y = ny; x = nx
	out[half][half] = src[half]
	return out
