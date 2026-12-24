class_name Runes
## Three small choices made outside the match, open to everybody from the start. Each gives a little and takes a little,
## so a set of runes is a way to play and never a head start. Plain runes change nothing.
const ROWS := [
	{"name": "Stance", "about": "How you carry yourself", "picks": [
		["Level Ground", "gate", "Nothing changes.", []],
		["Heavy Stone", "volcano", "15 more health, but 3% slower.", ["hp+15", "speed*0.97"]],
		["Light Feather", "wings_out", "4% faster, but 15 less health.", ["speed*1.04", "hp-15"]]]},
	{"name": "Hand", "about": "What your touch does", "picks": [
		["Steady Hand", "arms", "Nothing changes.", []],
		["Closed Fist", "claw", "4% more damage, but 10 less health.", ["dmg*1.04", "hp-10"]],
		["Open Palm", "loom", "Mend 8% more, but 4% less damage.", ["heal*1.08", "dmg*0.96"]]]},
	{"name": "Breath", "about": "When you spend and when you save", "picks": [
		["Even Breath", "sunmoon", "Nothing changes.", []],
		["Quick Breath", "three_leaps", "Space is ready 10% sooner, but the main attack gives a little less energy.", ["space.cd*0.9", "m1.gain*0.9"]],
		["Deep Breath", "tornado", "The main attack gives 10% more energy, but Space takes 10% longer.", ["m1.gain*1.1", "space.cd*1.1"]]]}]

static func fair(l) -> Array:   # one whole number for each row, whatever was sent
	var out := []
	for i in ROWS.size(): out.append(clampi(l[i], 0, ROWS[i].picks.size() - 1) if l is Array and i < l.size() and l[i] is int else 0)
	return out

static func wear(b: Body, l: Array) -> void:   # right after they are set up, before the first round
	b.runes = fair(l)
	for i in ROWS.size(): Heroes.apply(b, {"do": ROWS[i].picks[b.runes[i]][3]})
	b.hp = b.max_hp; b.cap = b.max_hp

static func summary(l: Array) -> String:
	var n := []; var f := fair(l)
	for i in ROWS.size(): if f[i] > 0: n.append(ROWS[i].picks[f[i]][0])
	return ", ".join(n) if n else "all plain"
