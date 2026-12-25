class_name Words
extends RefCounted
## What fighters say to their own side. Hold a key for the wheel, let go over a word. Bots listen, and now and then speak up themselves.
const ALL := ["heal", "here", "back", "thanks", "well", "hello", "ult", "go"]   # clockwise from the top
const SAID := {"heal": "I need healing", "here": "Gather with me", "back": "Fall back", "thanks": "Thank you", "well": "Well fought", "hello": "Hello", "go": "Going in"}
const SHORT := {"heal": "Need healing", "here": "Gather here", "back": "Fall back", "thanks": "Thanks", "well": "Well fought", "hello": "Hello", "ult": "My ultimate", "go": "Going in"}
const COL := {"heal": Color(0.5, 0.95, 0.6), "here": Color(0.5, 0.8, 1.0), "back": Color(1.0, 0.72, 0.42), "go": Color(1.0, 0.86, 0.45), "ult": Color(1.0, 0.82, 0.3)}   # anything not named here is cream
const LAST := 5.0                # how long bots act on it

var m: Match
var said: Array = []             # {f, what, n, t}: n is my ultimate in hundredths
var wait := {}                   # when each last spoke, so nobody can flood the view
var bots := [-99.0, -99.0]       # when a bot of each side last spoke of its own accord
var later: Array = []            # answers on their way: [seconds, fighter, word]
func _init(match_: Match) -> void: m = match_

func ask(f: Fighter, what: String) -> void:
	if m.remote: Net.one.want_word.rpc_id(1, ALL.find(what))
	else: speak(f, what)
func speak(f: Fighter, what: String) -> void:
	if not what in ALL or m.total - wait.get(f, -9.0) < 0.9: return
	wait[f] = m.total; var n := int(f.faith)
	Net.sure("word", [f, what, n]); show(f, what, n)
	if f.alive and what in ["hello", "here", "go"] and not f.cmd.fire: f.body.attack(0.9, "cast:call", 0.3)
	if f.human and what in ["hello", "thanks", "well"]:   # one of them answers
		var near := m.friends(f.team).filter(func(o): return o != f and not o.human)
		if near: later.append([randf_range(0.7, 1.5), near.pick_random(), "hello" if what == "hello" else "well"])
func show(f: Fighter, what: String, n: int) -> void:
	said = said.filter(func(x): return x.f != f); said.append({"f": f, "what": what, "n": n, "t": 0.0})
	if m.me and f.team == m.me.team and not m.watched: Sfx.ui("chime", -13.0, {"heal": 1.5, "back": 0.75, "ult": 1.25}.get(what, 1.0))
func run(dt: float) -> void:
	for x in said: x.t += dt
	said = said.filter(func(x): return x.t < LAST + 1.0 and is_instance_valid(x.f))
	for x in later: x[0] -= dt
	for x in later: if x[0] <= 0.0 and x[1].alive: speak(x[1], x[2])
	later = later.filter(func(x): return x[0] > 0.0)
func hint(f: Fighter, what: String) -> bool:   # a bot has something to say. Only now and then
	if m.total - bots[f.team] < 14.0: return false
	bots[f.team] = m.total; speak(f, what); return true
func heard(team: int, what: String, from: Fighter = null) -> Fighter:   # who of this side has just said so. Only a person is obeyed
	for x in said: if x.what == what and x.f.team == team and x.t < LAST and x.f.alive and (from == null or x.f == from) and (what == "heal" or x.f.human): return x.f
	return null
static func line(x: Dictionary) -> String:
	if x.what == "ult": return "My ultimate is ready" if x.n >= 100 else "My ultimate: %d%%" % x.n
	return SAID[x.what]
static func colour(what: String) -> Color: return COL.get(what, Look.CREAM)
