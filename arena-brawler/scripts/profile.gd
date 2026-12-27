class_name Profile
## Who this player is and every match they have played, kept in user://profile.json on their own computer.
## Nobody has to sign up: the account is made the first time the game starts. `epic` is where a sign-in with Epic will be remembered, once there is one.
## Whoever can open the file can change it, so nothing that matters to other people may rest on it: a ranked queue needs its results kept by a server.
const PATH := "user://profile.json"
const KEEP := 200                      # matches in the history; the sums below count all of them
const MODES := {"casual": "Casual", "friends": "With friends", "bots": "Against bots"}
const SUMS := ["games", "wins", "kills", "helps", "falls", "dmg", "heal", "mvp", "secs"]
static var id := ""
static var since := 0
static var epic := ""
static var games: Array = []           # the newest first: see record()
static var sums := {}                  # mode -> champion -> SUMS

static func load_all() -> void:
	id = ""; since = 0; epic = ""; games = []; sums = {}
	if FileAccess.file_exists(PATH):
		var x = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if x is Dictionary: _take(x)
		else: DirAccess.copy_absolute(PATH, PATH + ".broken")   # never throw somebody's history away without a copy
	if id == "":
		var c := Crypto.new(); id = c.generate_random_bytes(12).hex_encode(); since = int(Time.get_unix_time_from_system()); save()
	if Settings.name.strip_edges() in ["", "You"]: Settings.name = "Mortal %d" % (1000 + id.hash() % 9000); Settings.save()
static func _take(x: Dictionary) -> void:   # what the file says, as far as it makes sense
	id = str(x.get("id", "")); since = int(x.get("since", 0)); epic = str(x.get("epic", ""))
	var l = x.get("games", []); if l is Array: games = l.filter(func(g): return g is Dictionary and Heroes.DATA.has(g.get("hero", "")) and MODES.has(g.get("mode", "")) and g.get("teams") is Array and g.teams.size() == 2)
	var s = x.get("sums", {})
	if s is Dictionary: for m in s: if MODES.has(m) and s[m] is Dictionary: for h in s[m]: if Heroes.DATA.has(h) and s[m][h] is Dictionary: var o := _row(m, h); for k in SUMS: o[k] = float(s[m][h].get(k, 0))
static func _row(mode: String, hero: String) -> Dictionary:
	var m: Dictionary = sums.get_or_add(mode, {})
	if not m.has(hero):
		m[hero] = {}; for k in SUMS: m[hero][k] = 0.0
	return m[hero]
static func save() -> void:            # first beside the old one, so that a crash halfway costs nothing
	var f := FileAccess.open(PATH + ".new", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"id": id, "since": since, "epic": epic, "games": games, "sums": sums})); f.close(); DirAccess.rename_absolute(PATH + ".new", PATH)

static func record(s: Sim, me: int, mode: String, left := false) -> Dictionary:   # a match has ended for this player
	var b := s.bodies[me]; var t: Dictionary = b.tally; var won: bool = not left and s.score[b.team] > s.score[1 - b.team]
	var teams := [[], []]; for o in s.bodies: teams[0 if o.team == b.team else 1].append([Heroes.base(o.hero), "" if o.name == o.d.name else o.name])
	var g := {"at": int(Time.get_unix_time_from_system()), "mode": mode, "won": won, "left": left, "score": [s.score[b.team], s.score[1 - b.team]], "map": s.map.id, "hero": Heroes.base(b.hero), "teams": teams, "secs": roundi(s.time), "mvp": not left and Podium.ranked(s)[0] == b,
		"kills": int(t.kills), "helps": int(t.helps), "falls": int(t.falls), "dmg": roundi(t.dmg), "taken": roundi(t.taken), "heal": roundi(t.heal)}
	games.push_front(g); games.resize(mini(games.size(), KEEP)); var o := _row(mode, Heroes.base(b.hero))
	o.games += 1; o.wins += int(won); o.mvp += int(g.mvp)
	for k in ["kills", "helps", "falls", "dmg", "heal", "secs"]: o[k] += g[k]
	save(); return g

static func by_hero(mode := "") -> Dictionary:   # champion -> sums, over one kind of match or all of them
	var o := {}
	for m in sums:
		if mode and m != mode: continue
		for h in sums[m]: var x: Dictionary = o.get_or_add(h, {}); for k in SUMS: x[k] = x.get(k, 0.0) + sums[m][h][k]
	return o
static func total(mode := "") -> Dictionary:
	var o := {}; for k in SUMS: o[k] = 0.0
	var l := by_hero(mode); for h in l: for k in SUMS: o[k] += l[h][k]
	return o
static func rate(x: Dictionary) -> int: return roundi(100.0 * x.wins / x.games) if x.games > 0 else 0
static func favourite(mode := "") -> String:
	var l := by_hero(mode); var k := l.keys(); k.sort_custom(func(a, b): return l[a].games > l[b].games or l[a].games == l[b].games and l[a].wins > l[b].wins); return k[0] if k else ""
static func streak(mode := "") -> int:   # wins in a row, or losses in a row as a number below nothing
	var n := 0
	for g in games:
		if mode and g.mode != mode: continue
		if n == 0: n = 1 if g.won else -1
		elif (n > 0) == bool(g.won): n += signi(n)
		else: break
	return n
static func ago(at: float) -> String:
	var s := maxi(0, int(Time.get_unix_time_from_system() - at))
	for x in [[86400, "day"], [3600, "hour"], [60, "minute"]]: if s >= x[0]: var n: int = s / x[0]; return "%d %s%s ago" % [n, x[1], "" if n == 1 else "s"]
	return "just now"
static func day(at: float) -> String: var d := Time.get_datetime_dict_from_unix_time(int(at) + int(Time.get_time_zone_from_system().bias) * 60); return "%d %s %d" % [d.day, ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][d.month - 1], d.year]
