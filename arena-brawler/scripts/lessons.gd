class_name Lessons
## First steps on the practice range: six small things to do, ticked off as they are done. Settings.lessons turns them off once finished or skipped.
const ALL := [   # what it is called, what to do, how often, and which presses count (none: walking, or blows that land)
	["Walk", "Walk with {up} {left} {down} {right}. The mouse aims.", 6, []],
	["Attack", "Hold {m1} and hit the dummies three times.", 3, []],
	["Escape", "Get away with {space}.", 1, ["space"]],
	["Defend", "{m2} protects most champions, and most supports heal with it. Use it.", 1, ["m2"]],
	["Spend energy", "{r}, {ex1} and {ex2} each cost 25 energy, one mark on the gold bar. Use one. T fills the bar.", 1, ["r", "ex1", "ex2"]],
	["Ultimate", "{f} costs the whole bar. T fills it.", 1, ["f"]]]
const LINGER := 4.0
var at := 0
var got := 0.0
var glow := 0.0       # just ticked one off
var left := LINGER    # the last word stays this long
var from := Vector2.INF

func done() -> bool: return at >= ALL.size()
func words() -> String:
	if done(): return "That is all you need. {score} picks another champion, Esc leaves.".format(_keys())
	return String(ALL[at][1]).format(_keys())
static func _keys() -> Dictionary:
	var d := {}
	for k in Settings.DEFAULTS: d[k] = Settings.key_name(k)
	return d

func hear(ev: Array, b: Body, dt: float) -> bool:   # after every tick; true when a step was finished
	glow = maxf(0.0, glow - dt * 2.0)
	if done(): left -= dt; return false
	var x: Array = ALL[at]
	if at == 0:
		if from == Vector2.INF: from = b.pos
		got += minf(from.distance_to(b.pos), 0.3); from = b.pos
	for e in ev:
		if e[0] == "cast" and e[1] == b.id and e[2] in x[3]: got += 1.0
		if at == 1 and e[0] == "num" and e.size() > 4 and e[4] == b.id and e[1] != b.id and e[2] > 0.0: got += 1.0
	if got < x[2]: return false
	at += 1; got = 0.0; glow = 1.0; return true
