class_name SaveGame
extends RefCounted
## Quicksave / quickload (F5 / F9). Saves the map, rooms, resources, timers and every
## unit's place, health, level and needs to user://quicksave.json.
## Jobs, paths, carried gold, olives on the floor and captives are not saved: units
## simply pick new jobs after loading.

const PATH := "user://quicksave.json"
const VERSION := 1


static func capture(g) -> Dictionary:
	var m: GameMap = g.map
	var rooms := []
	for c in m.rooms:
		rooms.append([c.x, c.y, m.rooms[c]])
	var marked := []
	for c in m.marked:
		marked.append([c.x, c.y])
	var acolytes := []
	for a in g.acolytes:
		if is_instance_valid(a) and not g.hand.has(a):
			acolytes.append({"x": a.position.x, "z": a.position.z, "hp": a.hp, "skill": a.skill, "bound": a.bound})
	var followers := []
	for f in g.followers:
		if is_instance_valid(f):
			var p: Vector3 = f.position
			if g.hand.has(f):
				p = g.zeus.position if not g.zeus.dead else GameMap.cell_to_world(m.throne_cells[7])
			followers.append({"kind": f.kind, "x": p.x, "z": p.z, "hp": f.hp, "xp": f.xp, "level": f.level,
				"hunger": f.hunger, "energy": f.energy, "mood": f.mood, "armed": f.armed, "post": [f.post.x, f.post.y], "hero": f.hero_name, "kills": f.kills, "quirk": f.quirk, "name": f.given_name})
	var saved_f: Array = g.followers.filter(func(f): return is_instance_valid(f))
	for i in followers.size():   # friends by place in the list (v0.4.299)
		followers[i]["friend"] = saved_f.find(saved_f[i].friend) if is_instance_valid(saved_f[i].friend) else -1
	var enemies := []
	for e in g.enemies:
		if is_instance_valid(e) and not e.dead:
			enemies.append({"kind": e.kind, "x": e.position.x, "z": e.position.z, "hp": e.hp, "guard": e.guard,
				"home": [e.home.x, e.home.y], "raid": g.raid_party.has(e), "fleeing": e.fleeing, "defector": e.defector})
	var done := []
	for i in g.objectives_done:
		done.append(i)
	return {
		"version": VERSION,
		"tiles": Array(m.tiles),
		"map_seed": g.map_seed,
		"god": Gods.current,
		"revealed": Array(m.revealed),
		"gate_owned": m.gate_owned,
		"level": g.level,
		"biome": Biomes.current,
		"custom_map": MapFile.to_text(g.custom_map) if not g.custom_map.is_empty() else "",
		"relics": m.relics.keys().map(func(c): return [c.x, c.y, m.relics[c]]),
		"relics_found": g.stats.get("relics", 0),
		"ruins": m.ruins.keys().map(func(c): return [c.x, c.y, m.ruins[c]]),
		"cyclopean": m.cyclopean.keys().map(func(c): return [c.x, c.y]),
		"wall_owner": m.wall_owner.keys().map(func(c): return [c.x, c.y, m.wall_owner[c]]),
		"lost_bands": g.waiting.keys().map(func(c): return [c.x, c.y]),
		"rooms": rooms,
		"marked": marked,
		"offerings": g.offerings, "faith": g.faith, "faith_earned": g.faith_earned, "payday_in": g.payday_in,
		"summons": g.summons, "zeus_deaths": g.zeus_deaths, "fallen": g.fallen,
		"throne_hp": g.throne_hp, "rival_throne_hp": g.rival_throne_hp,
		"raid_in": g.raid_in, "raids_sent": g.raids_sent, "raids_repelled": g.raids_repelled, "trials_won": g.trials_won, "trial_in": g.trial_in, "forge_progress": g.forge_progress, "wyrm_risen": g.wyrm_risen, "researched": g.researched.keys(), "shrine_research": g.shrine_research, "forge_research": g.forge_research, "last_stand": g.last_stand, "enslave": g.enslave,
		"zeus": {"x": g.zeus.position.x, "z": g.zeus.position.z, "hp": g.zeus.hp, "dead": g.zeus.dead,
			"respawn_in": g.zeus_respawn_in, "level": g.zeus.level, "kills": g.zeus.kills},
		"poseidon": {"x": g.poseidon.position.x, "z": g.poseidon.position.z, "hp": g.poseidon.hp,
			"dead": g.poseidon.dead, "respawn_in": g.poseidon_respawn_in},
		"acolytes": acolytes, "followers": followers, "enemies": enemies,
		"objectives_done": done,
		"blessings": Blessings.active.keys(),
		"camera": [g.rig.position.x, g.rig.position.z],
		"play_time": float(g.stats.get("time", 0.0)),
	}

const AUTO_PATH := "user://autosave.json"   # written every few minutes (v0.4.197)

static func write(g, path := PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	var d := capture(g)
	d["saved_at"] = int(Time.get_unix_time_from_system())
	d["challenge"] = Challenges.current   # (v0.4.266)
	f.store_string(JSON.stringify(d))
	return true

const SLOTS := 5

static func slot_path(i: int) -> String:
	return "user://save_slot_%d.json" % i

## One line about a slot for the Save/Load list, or "Empty".
static func slot_label(i: int) -> String:
	var d := read(slot_path(i))
	if d.is_empty():
		return "Slot %d: empty" % i
	var when := ""
	if d.has("saved_at"):
		when = Time.get_datetime_string_from_unix_time(int(d["saved_at"]) + int(Time.get_time_zone_from_system().get("bias", 0)) * 60, true).substr(0, 16)
	var mins := int(float(d.get("play_time", 0.0)) / 60.0)
	var where := "custom map" if str(d.get("custom_map", "")) != "" else "level %d" % int(d.get("level", 1))
	return "Slot %d: %s, %d min in   %s" % [i, where, mins, when]

## The newest save, or {}.
static func latest() -> Dictionary:
	## The newest of the quicksave, the autosave and the five slots (v0.4.240).
	var best := {}
	var best_t := -1
	var paths := [PATH, AUTO_PATH]
	for i in range(1, SLOTS + 1):
		paths.append(slot_path(i))
	for p in paths:
		if not FileAccess.file_exists(p):
			continue
		var t := FileAccess.get_modified_time(p)
		if t > best_t:
			var d := read(p)
			if not d.is_empty():
				best = d
				best_t = t
	return best

static func read(path := PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and int(parsed.get("version", 0)) == VERSION:
		return parsed
	return {}

static func apply(g, d: Dictionary) -> void:
	Challenges.current = str(d.get("challenge", ""))
	Gods.current = str(d.get("god", "zeus")) if Gods.LIST.has(str(d.get("god", "zeus"))) else "zeus"
	## Load onto a freshly started level (main.gd's starting units are replaced).
	var m: GameMap = g.map
	for list in [g.acolytes, g.followers, g.enemies]:
		for u in list:
			if is_instance_valid(u):
				u.queue_free()
		list.clear()
	g.hand.clear()
	m.tiles = PackedInt32Array(d["tiles"])
	m.bridge_count = 0
	for t in m.tiles:
		if t == Tiles.BRIDGE:
			m.bridge_count += 1
	m.revealed = PackedByteArray(d["revealed"])
	m.gate_owned = d["gate_owned"]
	if d.has("lost_bands"):
		var keep := {}
		for lb in d["lost_bands"]:
			keep[Vector2i(int(lb[0]), int(lb[1]))] = true
		for c in g.waiting.keys():
			if not keep.has(c):
				for f in g.waiting[c]:
					f.queue_free()
				g.waiting.erase(c)
				m.lost_bands.erase(c)
	m.cyclopean.clear()
	for cc in d.get("cyclopean", []):
		m.cyclopean[Vector2i(int(cc[0]), int(cc[1]))] = true
	m.wall_owner.clear()
	for wo in d.get("wall_owner", []):
		m.wall_owner[Vector2i(int(wo[0]), int(wo[1]))] = int(wo[2])
	if d.has("ruins"):
		m.ruins.clear()
		for r in d["ruins"]:
			m.ruins[Vector2i(int(r[0]), int(r[1]))] = int(r[2])
	if d.has("relics"):
		m.relics.clear()
		for r in d["relics"]:
			m.relics[Vector2i(int(r[0]), int(r[1]))] = str(r[2])
		g.stats["relics"] = int(d.get("relics_found", 0))
	m.rooms.clear()
	m.room_counts.clear()
	m.marked.clear()
	m.reserved.clear()
	m.diggers.clear()
	m.dig_progress.clear()
	m.occupied.clear()
	m.bed_owner.clear()
	m._rebuild_astar()
	for r in d["rooms"]:
		m.place_room(Vector2i(int(r[0]), int(r[1])), int(r[2]))
	for c in d["marked"]:
		m.set_mark(Vector2i(int(c[0]), int(c[1])), true)
	m._dirty = true
	if m.gate_owned:
		g.on_gate_claimed()
	g.offerings = int(d["offerings"])
	g.faith = float(d["faith"])
	g.faith_earned = float(d.get("faith_earned", 1e6))
	for p in Config.POWER_UNLOCK:
		if g.power_unlocked(p):
			g._unlocked[p] = true   # no repeat announcements after loading
	g.payday_in = float(d["payday_in"])
	g.summons = int(d["summons"])
	g.zeus_deaths = int(d["zeus_deaths"])
	g.fallen.clear()
	for fname in d.get("fallen", []):
		g.fallen.append(str(fname))
	g.raid_in = float(d["raid_in"])
	g.raids_sent = int(d["raids_sent"])
	g.raids_repelled = int(d.get("raids_repelled", 0))
	g.enslave = bool(d.get("enslave", false))
	g.trials_won = int(d.get("trials_won", 0))
	g.trial_in = float(d.get("trial_in", Config.TRIAL_FIRST))
	Blessings.active.clear()
	for id in d.get("blessings", []):
		Blessings.active[str(id)] = true
	g.objectives_done.clear()
	for i in d["objectives_done"]:
		g.objectives_done[int(i)] = true
	# Thrones: re-apply damage so a broken throne looks broken.
	g.throne_hp = g.throne_max()
	g.rival_throne_hp = g.rival_throne_max()
	var th := float(d["throne_hp"])
	if th < g.throne_max():
		g._throne_alarm = 999.0
		g.throne_hp = th + 0.001 if th > 0.0 else 0.001
		g.damage_throne(0.001 if th > 0.0 else 1.0)
	g.forge_progress = float(d.get("forge_progress", 0.0))
	g.wyrm_risen = bool(d.get("wyrm_risen", false))
	g.researched.clear()
	for r in d.get("researched", Rooms.SHRINE_RESEARCH.map(func(it): return it[0]) + Rooms.FORGE_RESEARCH.map(func(it): return it[0])):
		g.researched[int(r)] = true   # saves from before research had everything open
	g.shrine_research = float(d.get("shrine_research", 0.0))
	g.forge_research = float(d.get("forge_research", 0.0))
	g.last_stand = bool(d.get("last_stand", false))
	var rth := float(d["rival_throne_hp"])
	if rth <= 0.0:
		g.rival_throne_hp = 0.001
		g.damage_rival_throne(1.0)
	else:
		g.rival_throne_hp = rth
	for a in d["acolytes"]:
		var u: Acolyte = g.spawn_acolyte(Vector2i.ZERO)
		u.position = Vector3(float(a["x"]), 0, float(a["z"]))
		u.hp = float(a["hp"])
		u.add_skill(float(a.get("skill", 0.0)), true)
		u.set_bound(bool(a.get("bound", false)))
	var loaded_f: Array = []
	for f in d["followers"]:
		var u: Follower = g.spawn_follower(int(f["kind"]), Vector2i.ZERO)
		loaded_f.append(u)
		if f.has("name"):
			u.given_name = str(f["name"])
		if f.has("quirk"):
			u.quirk = str(f["quirk"])
			u.speed = Follower.KINDS[u.kind]["speed"] * (1.1 if u.quirk == "swift" else 1.0)
		u.position = Vector3(float(f["x"]), 0, float(f["z"]))
		var fp: Array = f.get("post", [-1, -1])
		u.post = Vector2i(int(fp[0]), int(fp[1]))
		if f.get("armed", false):
			u.give_arms()
		u.set_level(int(f["level"]), float(f["xp"]))
		if str(f.get("hero", "")) != "":
			u.become_hero(str(f["hero"]))
		u.kills = int(f.get("kills", 0))
		u.hp = minf(float(f["hp"]), u.max_hp)
		u.hunger = float(f["hunger"])
		u.energy = float(f["energy"])
		u.mood = float(f["mood"])
	for i in loaded_f.size():
		var fi := int(d["followers"][i].get("friend", -1))
		if fi >= 0 and fi < loaded_f.size() and fi != i:
			loaded_f[i].friend = loaded_f[fi]
	g.raid_party.clear()
	for e in d["enemies"]:
		var h: Array = e["home"]
		var u: Enemy = g.spawn_enemy(int(e["kind"]), Vector2i(int(h[0]), int(h[1])), bool(e["guard"]))
		u.position = Vector3(float(e["x"]), 0, float(e["z"]))
		u.hp = float(e["hp"])
		u.fleeing = bool(e.get("fleeing", false))
		u.defector = bool(e.get("defector", false))
		if bool(e.get("raid", false)):
			g.raid_party.append(u)
	var z: Dictionary = d["zeus"]
	g.zeus.position = Vector3(float(z["x"]), 0, float(z["z"]))
	g.zeus.path.clear()
	g.zeus.level = int(z.get("level", 1))
	g.zeus.kills = int(z.get("kills", 0))
	var zk := pow(1.0 + Config.ZEUS_LEVEL_GAIN, g.zeus.level - 1)
	g.zeus.max_hp = Config.ZEUS_STATS[0] * zk
	g.zeus.damage = Config.ZEUS_STATS[1] * zk
	g.zeus.hp = float(z["hp"])
	g.zeus.dead = bool(z["dead"])
	g.zeus.visible = not g.zeus.dead
	g.zeus_respawn_in = float(z["respawn_in"])
	var p: Dictionary = d["poseidon"]
	g.poseidon.position = Vector3(float(p["x"]), 0, float(p["z"]))
	g.poseidon.hp = float(p["hp"])
	g.poseidon.dead = bool(p["dead"])
	g.poseidon.visible = not g.poseidon.dead
	g.poseidon_respawn_in = float(p["respawn_in"])
	for u in g.acolytes + g.followers + g.enemies + [g.zeus, g.poseidon]:
		u._update_hp_bar()
	var cam: Array = d["camera"]
	g.rig.position = Vector3(float(cam[0]), 0, float(cam[1]))


static func custom_map_of(d: Dictionary) -> Dictionary:
	## The Map Builder map a save was played on, or {} for a standard temple.
	var text := str(d.get("custom_map", ""))
	return {} if text == "" else MapFile.parse(text)
