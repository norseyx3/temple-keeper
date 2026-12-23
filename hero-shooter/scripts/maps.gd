class_name Maps
## Arenas drawn as text, one letter per 2 m square. Easy to redraw.
##   # wall   . floor   , second floor   p altar floor   ~ water   b low cover   c column   T statue
##   1 low step (0.9 m)   2 gallery (3 m)   ^ v < > ramps, pointing uphill   S spawn   A altar   h H healing ambrosia
## "turn" 2: the drawn half is spun half way round to make the other side.
## "turn" 4: the drawn quarter is spun round four times.

const ALL := {
	"court": {
		"name": "The Broken Court", "turn": 2, "mode": "koth", "sky": "day",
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
			"##........11111..~~~~~~##",
			"##..b....>11111<.....b.##",
			"##.......>11A11<.......##",
		],
	},
	"five_altars": {
		"name": "The Five Altars", "turn": 4, "mode": "flash", "sky": "dusk",
		"rows": [
			"#######################",
			"#################SSSSSS",
			"####..........####SSSSS",
			"###............###SSSSS",
			"##..22222.......##,,,,,",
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
}
const TURN := {"^": ">", ">": "v", "v": "<", "<": "^"}

static func grid(id: String) -> Array:   # -> rows of single letters
	var m: Dictionary = ALL[id]
	var src: Array = m.rows
	var out := []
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
