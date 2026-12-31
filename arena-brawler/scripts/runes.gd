class_name Runes
## Four small choices made outside the match, open to everybody from the start. Each gives a little and takes a little,
## so a set of runes is a way to play and never a head start. Plain runes change nothing.
const ROWS := [
	{"name": "Stance", "about": "How you carry yourself", "picks": [
		["Level Ground", "level", "Nothing changes.", []],
		["Heavy Stone", "heavy", "15 more health, but 3% slower.", ["hp+15", "speed*0.97"]],
		["Light Feather", "feather", "4% faster, but 15 less health.", ["speed*1.04", "hp-15"]]]},
	{"name": "Hand", "about": "What your touch does", "picks": [
		["Steady Hand", "steady", "Nothing changes.", []],
		["Closed Fist", "fist", "4% more damage, but 10 less health.", ["dmg*1.04", "hp-10"]],
		["Open Palm", "palm", "Heal 8% more, but 4% less damage.", ["heal*1.08", "dmg*0.96"]]]},
	{"name": "Breath", "about": "When you spend and when you save", "picks": [
		["Even Breath", "even", "Nothing changes.", []],
		["Quick Breath", "quick", "Space is ready 10% sooner, but the main attack gives a little less energy.", ["space.cd*0.9", "m1.gain*0.9"]],
		["Deep Breath", "deep", "The main attack gives 10% more energy, but Space takes 10% longer.", ["m1.gain*1.1", "space.cd*1.1"]]]},
	{"name": "Cup", "about": "How much your ultimate waits for", "picks": [
		["Plain Cup", "plain", "Nothing changes.", []],
		["Second Cup", "second", "A second energy bar. Filling both makes your ultimate far stronger and everything else ready. Main attack gives 8% less energy.", ["second+1", "m1.gain*0.92"]],
		["Small Cup", "small", "Your ultimate costs 12% less energy, but does 12% less.", ["f.cost*0.88", "f.dmg*0.88", "f.heal*0.88"]]]}]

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
