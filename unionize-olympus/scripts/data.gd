class_name Data
## Every number and word that shapes the game: followers, traits, enforcers, demands, places.
## Safe to tweak. After a change, run tests/bot.gd to see what it does to the balance.

const BPM := 104.0            # the work song's tempo; Zeus strikes on it too
const DAYS := 12              # the strike happens on this day at the latest
const STRIKE_FROM := 7        # first day you may call the strike
const START_SOLIDARITY := 20
const START_TRUST := 5
const DAY_TRUST := 5
const REROLL_COST := 1
const COPIES := 3             # copies that combine into the next rank
const BENCH := 8
const SHOP := 5
const SIZE_START := 3
const SIZE_MAX := 8
const GROW_COST := {3: 4, 4: 7, 5: 11, 6: 16, 7: 22}   # committee size now -> cost to add a seat
const GROW_DISCOUNT := 2      # a seat gets this much cheaper each day you wait

## How many copies of each follower exist, by cost, and the chance to meet each cost by size.
const POOL := {1: 18, 2: 14, 3: 11, 4: 8}
const ODDS := {
	3: [75, 25, 0, 0], 4: [60, 32, 8, 0], 5: [45, 37, 17, 1],
	6: [32, 38, 25, 5], 7: [22, 34, 32, 12], 8: [15, 28, 35, 22],
}

const RANKS := ["", "Member", "Steward", "Organizer"]
const RANK_STATS := [0.0, 1.0, 1.8, 3.2]
const RANK_POWER := [0.0, 1.0, 1.6, 2.6]

## kin = what they are, trade = what they do. range 1 is melee. speed = attacks per second.
## power is the ability's main number, scaled by rank.
const UNITS := {
	"ampelos": {"name": "Ampelos", "kin": "satyr", "trade": "grounds", "cost": 1,
		"hp": 620, "dmg": 48, "speed": 0.75, "range": 1, "armor": 15, "energy": 60, "power": 130,
		"ability": "Grapevine", "text": "Tangles the target in vines: {p} damage and it can't move or attack for 1.5s.",
		"grievance": "Planted every vine on the hill. Has never been offered a drink."},
	"skirtos": {"name": "Skirtos", "kin": "satyr", "trade": "porter", "cost": 1,
		"hp": 720, "dmg": 42, "speed": 0.65, "range": 1, "armor": 25, "energy": 70, "power": 240,
		"ability": "Heave", "text": "Braces behind a crate: a {p} shield, and enemies within 2 tiles attack Skirtos.",
		"grievance": "Carries offerings up four hundred steps. There is no lift. There was a lift."},
	"melia": {"name": "Melia", "kin": "nymph", "trade": "grounds", "cost": 1,
		"hp": 460, "dmg": 40, "speed": 0.7, "range": 3, "armor": 10, "energy": 60, "power": 190,
		"ability": "Ash Sap", "text": "Heals the most hurt ally for {p}.",
		"grievance": "Prunes the sacred ash trees. Lives in one of them. Pays rent."},
	"salmoneus": {"name": "Salmoneus", "kin": "shade", "trade": "smith", "cost": 1,
		"hp": 480, "dmg": 46, "speed": 0.7, "range": 3, "armor": 10, "energy": 70, "power": 170,
		"ability": "Borrowed Thunder", "text": "Bangs the bronze: lightning hits the 2 nearest enemies for {p}.",
		"grievance": "Struck down for doing a thunder impression. It was a good impression."},
	"echo": {"name": "Echo", "kin": "nymph", "trade": "choir", "cost": 2,
		"hp": 520, "dmg": 50, "speed": 0.75, "range": 4, "armor": 10, "energy": 70, "power": 210,
		"ability": "Chorus Line", "text": "A shout that bounces between 3 enemies: {p} damage, 25% less each bounce.",
		"grievance": "Took the blame for a cover-up upstairs. Hasn't had the first word since."},
	"arges": {"name": "Arges", "kin": "cyclops", "trade": "porter", "cost": 2,
		"hp": 900, "dmg": 55, "speed": 0.55, "range": 1, "armor": 30, "energy": 80, "power": 130,
		"ability": "Flash", "text": "Slams the block down: {p} damage to adjacent enemies and stuns them for 1.25s.",
		"grievance": "Helped make the first thunderbolt. Zeus signed it."},
	"ida": {"name": "Ida", "kin": "nymph", "trade": "smith", "cost": 2,
		"hp": 580, "dmg": 52, "speed": 0.7, "range": 2, "armor": 20, "energy": 70, "power": 140,
		"ability": "Temper", "text": "Arms the 2 strongest allies: +35% damage for 5s and a {p} shield.",
		"grievance": "Hid baby Zeus in a cave and banged shields to cover the crying. Unpaid childcare."},
	"ascalaphus": {"name": "Ascalaphus", "kin": "shade", "trade": "grounds", "cost": 2,
		"hp": 700, "dmg": 54, "speed": 0.7, "range": 1, "armor": 20, "energy": 60, "power": 240,
		"ability": "Bitter Seeds", "text": "Poisons the target: {p} damage over 4s, and it takes 25% more damage meanwhile.",
		"grievance": "Reported one pomegranate. Was buried under a rock, then turned into an owl."},
	"marsyas": {"name": "Marsyas", "kin": "satyr", "trade": "choir", "cost": 3,
		"hp": 600, "dmg": 62, "speed": 0.8, "range": 3, "armor": 15, "energy": 80, "power": 260,
		"ability": "Double Pipe", "text": "A note that bursts on the target: {p} damage to every enemy within 1 tile.",
		"grievance": "Won a music contest against management. You don't want to know."},
	"steropes": {"name": "Steropes", "kin": "cyclops", "trade": "smith", "cost": 3,
		"hp": 1000, "dmg": 82, "speed": 0.55, "range": 1, "armor": 30, "energy": 70, "power": 430,
		"ability": "Hammer Down", "text": "One huge blow: {p} damage and the target loses half its armour.",
		"grievance": "Forge temperature: volcanic. Protective equipment: an apron."},
	"sisyphus": {"name": "Sisyphus", "kin": "shade", "trade": "porter", "cost": 3,
		"hp": 1050, "dmg": 60, "speed": 0.6, "range": 1, "armor": 30, "energy": 90, "power": 280,
		"ability": "Let It Roll", "text": "Lets go of the boulder: {p} damage and a 0.75s stun to up to 4 enemies in its way.",
		"grievance": "The job has no end date. He has asked."},
	"brontes": {"name": "Brontes", "kin": "cyclops", "trade": "choir", "cost": 4,
		"hp": 1050, "dmg": 75, "speed": 0.6, "range": 2, "armor": 30, "energy": 100, "power": 230,
		"ability": "Work Song", "text": "Beats the thunder drum: {p} damage to every enemy, and allies attack 40% faster for 5s.",
		"grievance": "His name means Thunder. Zeus owns the trademark."},
}

## Traits count different followers on the board, not copies. Each tier replaces the last.
const TRAITS := {
	"satyr": {"name": "Satyr", "kind": "kin", "at": [2, 3], "v": [30, 60],
		"text": "Satyrs attack {v}% faster."},
	"nymph": {"name": "Nymph", "kind": "kin", "at": [2, 3], "v": [1.0, 2.0],
		"text": "Your whole team heals {v}% of max health each second."},
	"cyclops": {"name": "Cyclops", "kind": "kin", "at": [2, 3], "v": [25, 50],
		"text": "Cyclopes gain {v}% max health, and their first hit stuns for 1s."},
	"shade": {"name": "Shade", "kind": "kin", "at": [2, 3], "v": [35, 70],
		"text": "The first time a Shade is worn out, it clocks back in with {v}% health."},
	"porter": {"name": "Porter", "kind": "trade", "at": [2, 3], "v": [18, 35],
		"text": "Porters and allies next to them start with a shield worth {v}% of max health."},
	"smith": {"name": "Smith", "kind": "trade", "at": [2, 3], "v": [20, 45],
		"text": "Your whole team gains {v} armour."},
	"grounds": {"name": "Groundskeeper", "kind": "trade", "at": [2, 3], "v": [20, 45],
		"text": "Groundskeepers heal for {v}% of the damage they deal."},
	"choir": {"name": "Choir", "kind": "trade", "at": [2, 3], "v": [2.0, 4.0],
		"text": "Your whole team gains {v} energy each second."},
}

## The god's enforcers. Same stats as followers; "budget" is what one costs when a day's
## opposition is put together.
const FOES := {
	"guard": {"name": "Temple Guard", "hp": 560, "dmg": 46, "speed": 0.65, "range": 1, "armor": 25,
		"energy": 80, "power": 160, "budget": 10, "ability": "Shield Wall", "text": "Raises its shield: absorbs {p} damage."},
	"overseer": {"name": "Overseer", "hp": 480, "dmg": 38, "speed": 0.65, "range": 3, "armor": 10,
		"energy": 70, "power": 90, "budget": 12, "ability": "Back to Work", "text": "Cracks the whip: allies within 2 tiles attack 40% faster for 4s."},
	"eagle": {"name": "Eagle", "hp": 460, "dmg": 58, "speed": 0.9, "range": 1, "armor": 5,
		"energy": 60, "power": 150, "budget": 13, "ability": "Dive", "text": "Starts the fight by diving at your farthest follower. Its talons rake for {p}."},
	"gale": {"name": "Storm Wind", "hp": 500, "dmg": 42, "speed": 0.65, "range": 4, "armor": 10,
		"energy": 80, "power": 150, "budget": 15, "ability": "Gust", "text": "Hits everyone within 1 tile of the target for {p} and slows them for 3s."},
	"automaton": {"name": "Strikebreaker", "hp": 1150, "dmg": 72, "speed": 0.45, "range": 1, "armor": 50,
		"energy": 90, "power": 200, "budget": 24, "ability": "Overclock", "text": "Stamps: {p} damage to adjacent followers."},
	"kratos": {"name": "Kratos", "hp": 2100, "dmg": 100, "speed": 0.55, "range": 1, "armor": 40,
		"energy": 80, "power": 260, "budget": 55, "ability": "Brute Force", "text": "Slams for {p} damage and stuns everyone adjacent for 1.5s."},
	"bia": {"name": "Bia", "hp": 1450, "dmg": 78, "speed": 0.85, "range": 2, "armor": 25,
		"energy": 70, "power": 280, "budget": 45, "ability": "In Chains", "text": "Chains your strongest follower: {p} damage and a 2.5s stun."},
	"zeus": {"name": "Zeus", "hp": 8000, "dmg": 95, "speed": 0.7, "range": 99, "armor": 40,
		"energy": 9999, "power": 230, "budget": 0, "ability": "Thunderbolt", "text": "Marks tiles on the beat, then strikes them for {p}."},
}

## Each day's opposition: budget, plus who is around. "elite" days are fixed.
const DAY_PLAN := [
	{},
	{"budget": 20, "mult": 0.8, "from": ["guard"]},
	{"budget": 30, "mult": 0.9, "from": ["guard", "overseer"]},
	{"budget": 54, "from": ["guard", "overseer", "eagle"]},
	{"budget": 80, "from": ["guard", "overseer", "eagle"], "name": "The Aviary"},
	{"budget": 106, "from": ["guard", "overseer", "eagle", "gale"]},
	{"budget": 118, "from": ["guard", "overseer"], "with": ["kratos"], "name": "Kratos, Head of Security"},
	{"budget": 130, "from": ["guard", "gale", "automaton", "overseer"]},
	{"budget": 150, "from": ["eagle", "gale", "guard", "automaton"], "name": "Bad Weather"},
	{"budget": 162, "from": ["guard", "overseer", "gale"], "with": ["kratos", "bia"], "name": "Kratos and Bia"},
	{"budget": 176, "from": ["automaton", "overseer", "gale"], "name": "The Strikebreakers"},
	{"budget": 196, "from": ["automaton", "eagle", "gale", "guard"]},
	{"budget": 220, "from": ["automaton", "eagle", "gale", "guard"]},
]
const DAY_STATS := 0.085      # enforcers get this much stronger each day after the first
const WRATH_STATS := 0.03     # and this much per point of Wrath

## The strike. Waiting makes Zeus angrier, but so does everything you demand.
const ZEUS_DAY := 0.09        # Zeus's health and damage per day after STRIKE_FROM
const ZEUS_WRATH := 0.035     # and per point of Wrath
const DEMAND_DAYS := [2, 5, 8]

## Demands are won for the whole run. wrath = how much each one angers Zeus.
const DEMANDS := {
	"hours": {"name": "Shorter Hours", "wrath": 1, "text": "Your team starts every fight with 30 energy.",
		"clause": "No shift shall exceed one passage of the sun, including on the solstice."},
	"hazard": {"name": "Hazard Pay", "wrath": 1, "text": "+1 Trust after every fight, +4 if you lose it.",
		"clause": "Work near thunderbolts shall be paid at double the rate."},
	"rails": {"name": "Handrails", "wrath": 1, "text": "Your team gains 20 armour.",
		"clause": "There shall be handrails. On Olympus. A mountain."},
	"rest": {"name": "The Right to Rest", "wrath": 1, "text": "Restore 2 Solidarity after every fight you win.",
		"clause": "Eternal labour is hereby limited to weekdays."},
	"olives": {"name": "Olive Break", "wrath": 2, "text": "Your team heals 1.5% of max health each second.",
		"clause": "A break of not less than twelve olives shall be observed at noon."},
	"seat": {"name": "A Seat at the Table", "wrath": 3, "text": "+1 committee size.",
		"clause": "One chair on the council of Olympus. With a back."},
	"retaliation": {"name": "No Retaliation", "wrath": 2, "text": "The first follower worn out in each fight gets back up with half health.",
		"clause": "No worker shall be turned into a cow, tree, spider or constellation for organizing."},
	"equal": {"name": "Equal Shares", "wrath": 2, "text": "Followers who cost 1 Trust gain 35% health and damage.",
		"clause": "The smoke of the offering, and also some of the meat."},
	"grievance": {"name": "Grievance Box", "wrath": 1, "text": "Your first two rerolls each day are free.",
		"clause": "The box shall be emptied weekly and not into the sea."},
	"cross": {"name": "Cross-Trade Solidarity", "wrath": 2, "text": "+5% damage for each active trait.",
		"clause": "An injury to one is an injury to all, immortals included."},
	"roses": {"name": "Bread and Roses", "wrath": 2, "text": "+15% healing and shields, and abilities are 20% stronger.",
		"clause": "Bread. Also roses."},
	"wages": {"name": "Paid in Full", "wrath": 2, "text": "+2 Trust every day.",
		"clause": "Wages are payable in coin and not in \"the honour of it\"."},
}

## Where you can spend the morning. trade/kin = who you will meet there.
const PLACES := {
	"forge": {"name": "The Forge", "tile": "room_forge", "meet": "smith", "text": "Meet Smiths today.", "trust": 0},
	"grove": {"name": "The Olive Grove", "tile": "room_grove", "meet": "grounds", "text": "Meet Groundskeepers today.", "trust": 0},
	"gate": {"name": "The Pilgrim Gate", "tile": "gate_floor", "meet": "porter", "text": "Meet Porters today.", "trust": 0},
	"shrine": {"name": "The Shrine", "tile": "room_shrine", "meet": "choir", "text": "Meet the Choir today.", "trust": 0},
	"dormitory": {"name": "The Dormitory", "tile": "room_dormitory", "heal": 2, "text": "Listen to people. Restore 2 Solidarity.", "trust": 0},
	"treasury": {"name": "The Treasury", "tile": "room_treasury", "text": "Read the books out loud. +3 Trust, +1 Wrath.", "trust": 3, "wrath": 1},
	"prison": {"name": "The Penitentiary", "tile": "room_prison", "meet": "shade", "text": "Meet Shades today.", "trust": 0},
	"barracks": {"name": "The Barracks", "tile": "room_barracks", "drill": 15, "text": "Practise the picket line. +15% damage in today's fight.", "trust": 0},
	"statue": {"name": "The Hall of Statues", "tile": "room_statue", "calm": 1, "text": "Dust Zeus's statue very visibly. -1 Wrath.", "trust": 0},
}

static func info(id: String) -> Dictionary:
	return UNITS[id] if UNITS.has(id) else FOES[id]

static func ability_text(id: String, star := 1, mult := 1.0) -> String:
	var d := info(id)
	return d.text.replace("{p}", str(roundi(d.power * RANK_POWER[star] * mult)))

static func trait_text(t: String, tier: int) -> String:
	## tier 0 = not active yet: show every step, like "30/60".
	var d: Dictionary = TRAITS[t]
	if tier > 0:
		return d.text.replace("{v}", _num(d.v[tier - 1]))
	return d.text.replace("{v}", "/".join(d.v.map(func(x): return _num(x))))

static func _num(x) -> String:
	return str(int(x)) if float(x) == floorf(float(x)) else str(x)

static func trait_tier(t: String, count: int) -> int:
	var tier := 0
	for need in TRAITS[t].at:
		if count >= need:
			tier += 1
	return tier

static func count_traits(ids: Array) -> Dictionary:
	## Different followers only: two copies of Echo count once.
	var seen := {}
	var out := {}
	for id in ids:
		if seen.has(id) or not UNITS.has(id):
			continue
		seen[id] = true
		for t in [UNITS[id].kin, UNITS[id].trade]:
			out[t] = out.get(t, 0) + 1
	return out
