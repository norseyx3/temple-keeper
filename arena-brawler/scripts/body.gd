class_name Body
extends RefCounted
## One champion in the arena: numbers only. Fighter (fighter.gd) is what you see.
const SLOTS := ["m1", "m2", "space", "q", "e", "r", "ex1", "ex2", "f"]
const HARD := ["stun", "lift", "sleep", "charm", "lure", "fear"]        # you lose control
const BAD := ["stun", "lift", "sleep", "charm", "lure", "fear", "root", "slow", "silence", "ink", "wither", "burn", "rot", "venom", "bleed", "brittle", "pact", "blind"]
var id := 0
var team := 0
var hero := ""
var name := ""
var d: Dictionary
var abil := {}                  # this champion's own copy: boons change it
var boons: Array = []
var runes: Array = [0, 0, 0, 0]  # chosen before the match (runes.gd)
var offer: Array = []           # boons to choose from
var human := false
var pos := Vector2.ZERO
var slip := Vector2.ZERO        # a guest's correction, still being smoothed out
var was := Vector2.ZERO         # a tick ago, for smooth drawing
var vel := Vector2.ZERO
var face := Vector2.UP
var r := 0.45
var hp := 200.0
var cap := 200.0                # healing stops here
var max_hp := 200.0
var energy := 0.0
var turn := ""                 # who they become with the next tick, once everybody has seen the ultimate go off
var full := 100.0              # what their ultimate costs: more for a stronger one
var second := false            # a rune: a second bar above the first, for an ultimate with more behind it
const SECOND := 0.75           # how much of the first bar the second one holds
var alive := true
var watch := -1                 # once fallen: whose eyes to look through (a friend's id)
var cd := {}
var cast := {}                  # {slot, t, all}
var rest := 0.0
var move := {}                  # a leap or dash under way
var swipe := {}                 # a blow still in the air: it goes where its owner goes
var stream := {}                # an ability that keeps going
var st := {}                    # status -> {t, p, by, all}
var let_go := 0                 # buttons that were down when a cast was taken back: they count again once released
var trace := []                  # [place, health, how much can be mended], ten a second, for whoever can go back
var seed_at := Vector2.INF
var combo := 0                  # which blow of the chain comes next
var combo_t := 0.0              # until the chain starts over
var want := ""; var want_t := 0.0
var cmd := {"move": Vector2.ZERO, "aim": Vector2.ZERO, "press": 0, "hold": 0, "cancel": false}
var tally := {"dmg": 0.0, "heal": 0.0, "kills": 0, "falls": 0, "taken": 0.0, "orbs": 0, "helps": 0}
var sore := {}                  # who hurt them lately: id -> until when; for assists
var kept := {}                  # and who mended them lately
var hard_t := 0.0               # since the last loss of control: a second one soon after is shorter
var poke := Vector2.ZERO; var poke_t := 0.0   # where the last blow came from, and how fresh that is
var mark_t := 0.0               # until they may call out again
var hid := false                # a guest only: the host does not say where they are
var last_via := ""              # and with which ability, as champion.slot
var last_hit := -1              # who hurt them last
var dmg_mul := 1.0; var heal_mul := 1.0; var speed_mul := 1.0; var drain := 0.0

func setup(h: String) -> void:
	_become(h); boons = []; offer = []; energy = 0.0
	fresh()

func _become(h: String) -> void:
	hero = h; d = Heroes.DATA[h]; r = d.get("wide", 0.45); full = d.f.cost; second = false
	abil = {}
	for s in SLOTS: abil[s] = d[s].duplicate(true)
	Form.stamp(abil, h)
	for s in SLOTS: _via(abil[s], h + "." + s); Sfx.name_all(abil[s], h + "_" + s)
	max_hp = d.hp; dmg_mul = 1.0; heal_mul = 1.0; speed_mul = 1.0; drain = 0.0

func change(h: String) -> void:   # another shape for the rest of the match: health in the same proportion, the same runes and boons, everything ready
	var part := hp / max_hp; var scar := cap / max_hp; var had := energy; var worn: Array = boons
	_become(h)
	for i in Runes.ROWS.size(): Heroes.apply(self, {"do": Runes.ROWS[i].picks[runes[i]][3]})
	for n in worn: for x in d.boons + Heroes.COMMON: if x[0] == n: Heroes.apply(self, {"do": x[2]}); break
	turn = ""; hp = maxf(1.0, max_hp * part); cap = max_hp * scar; energy = minf(had, room()); combo = 0; combo_t = 0.0; want = ""; stream = {}; swipe = {}
	for s in SLOTS: cd[s] = 0.0

static func _via(a: Dictionary, n: String) -> void:   # every part of an ability knows which ability it is
	for k in a: if a[k] is Dictionary: _via(a[k], n)
	a["via"] = n

func fresh() -> void:           # the start of a round
	hp = max_hp; cap = max_hp; alive = true; cast = {}; move = {}; stream = {}; swipe = {}; st = {}; rest = 0.0; combo = 0; combo_t = 0.0
	sore = {}; kept = {}; trace = []; seed_at = Vector2.INF; vel = Vector2.ZERO; want = ""; last_hit = -1; last_via = ""; hard_t = 9.0; poke_t = 0.0
	for s in SLOTS: cd[s] = 0.0

func has(n: String) -> bool: return st.has(n)
func amount(n: String) -> float: return st[n].p if st.has(n) else 0.0
func helpless() -> bool:
	for n in HARD: if st.has(n): return true
	return false
func aloft() -> bool: return move.get("kind", "") in ["leap", "blink"]
func leaping() -> bool: return move.get("kind", "") == "leap" and not st.has("ghost") and not move.get("safe", false)
func untouchable() -> bool: return st.has("ghost") or aloft() or move.get("safe", false)
func aim_dir() -> Vector2:
	var v: Vector2 = cmd.aim - pos
	return v.normalized() if v.length() > 0.05 else face
func speed() -> float:
	if st.has("root") or st.has("stun") or st.has("lift") or st.has("sleep"): return 0.0
	var s: float = d.speed * speed_mul * (1.0 + amount("haste")) * (1.0 - (0.0 if st.has("steady") else amount("slow")))
	if st.has("fury"): s *= 1.25
	if st.has("pair"): s *= 1.1
	if stream and stream.a.get("puff", false): s *= 0.75   # one walks on while breathing, a little slower
	if cast and not st.has("glide"): s *= abil[cast.slot].get("move", 0.55)
	return s
func cost(s: String) -> float: return abil[s].get("cost", 0.0)
func room() -> float: return full * (1.0 + SECOND) if second else full   # as much energy as fits
func brimming() -> bool: return second and energy >= room() - 0.01
func chance(s: String) -> bool: return st.has("chance") and SLOTS[int(st.chance.p)] == s   # a counter that worked: the same key does something else for a moment
func now(s: String) -> Dictionary:   # the ability a key stands for at this moment
	if chance(s): return abil[s].riposte.then
	return Heroes.mighty(abil[s]) if s == "f" and brimming() else abil[s]
func flag(s: String) -> int: return 1 if chance(s) else (2 if s == "f" and brimming() else 0)
func ready(s: String) -> bool:
	if chance(s): return true
	if abil[s].kind == "seed" and seed_at != Vector2.INF: return true
	return cd[s] <= 0.0 and energy >= cost(s) - 0.01
func cast_time(s: String) -> float:
	if abil[s].kind == "seed" and seed_at != Vector2.INF: return 0.0
	var t: float = (abil[s].riposte.then if chance(s) else abil[s]).get("cast", 0.0)
	if s == "m1" and st.has("hunt"): t *= 0.42
	return t
