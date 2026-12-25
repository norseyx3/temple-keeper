class_name NetMirror
extends RefCounted
## LAN watch (v0.4.205), the first multiplayer step: the host's game is captured a few times a
## second and a watching player's game copies it. The watcher runs no simulation of its own:
## its units are puppets placed where the host says. Co-op builds on this (design doc,
## "Multiplayer plan"): the same snapshots, plus the watcher's commands sent to the host.

const RESOURCES := ["offerings", "faith_earned", "throne_hp", "rival_throne_hp", "raid_in", "payday_in", "zeus_deaths"]

## Units: [net id, type, x, z, turn, health share, level].
static func capture_units(g: Node) -> Array:
	var out := []
	var all: Array = [g.zeus]
	all.append_array(g.acolytes)
	all.append_array(g.followers)
	all.append_array(g.enemies)
	for u in all:
		if not is_instance_valid(u) or u.dead:
			continue
		var t := "zeus"
		if u is Acolyte:
			t = "acolyte"
		elif u is Follower:
			t = "F%d" % u.kind
		elif u is Enemy:
			t = "E%d" % u.kind
		out.append([Net.id_of(u), t, snappedf(u.position.x, 0.01), snappedf(u.position.z, 0.01),
			snappedf(u.rotation.y, 0.01), snappedf(u.hp / maxf(1.0, u.max_hp), 0.01), int(u.get("level") if u.get("level") != null else 1)])
	return out

static func capture_map(g: Node) -> Dictionary:
	var m: GameMap = g.map
	var rooms := []
	for c in m.rooms:
		rooms.append([c.x, c.y, m.rooms[c]])
	return {"tiles": m.tiles, "revealed": m.revealed, "rooms": rooms, "gate": m.gate_owned}

static func capture(g: Node, with_map: bool) -> Dictionary:
	var d := {"units": capture_units(g), "res": {}, "faith": float(g.faith), "weather": Biomes.weather,
		"weather_left": float(g.weather_left), "result": g.result,
		"cam": [g.rig.position.x, g.rig.position.z, g.rig._yaw, g.rig.zoom]}
	for k in RESOURCES:
		d["res"][k] = g.get(k)
	if with_map:
		d["map"] = capture_map(g)
	return d

static func pack(d: Dictionary) -> PackedByteArray:
	var raw := var_to_bytes(d)
	var out := PackedByteArray()
	out.resize(4)
	out.encode_u32(0, raw.size())   # zstd needs the original size to unpack
	out.append_array(raw.compress(FileAccess.COMPRESSION_ZSTD))
	return out

static func unpack(b: PackedByteArray) -> Dictionary:
	if b.size() < 4:
		return {}
	var n := b.decode_u32(0)
	if n <= 0 or n > 64 << 20:
		return {}
	var v = bytes_to_var(b.slice(4).decompress(n, FileAccess.COMPRESSION_ZSTD))
	return v if v is Dictionary else {}

# ---------- the watcher's side ----------

## A watching game starts empty: the host's units arrive with the first snapshot.
static func clear_units(g: Node) -> void:
	for arr in [g.acolytes, g.followers, g.enemies]:
		for u in arr:
			if is_instance_valid(u):
				u.queue_free()
		arr.clear()
	g.zeus.process_mode = Node.PROCESS_MODE_DISABLED
	g.mirror.clear()
	g.mirror[-1] = g.zeus   # Zeus is matched by type, not id

static func apply(g: Node, d: Dictionary) -> void:
	if d.has("map"):
		_apply_map(g.map, d["map"])
	for k in d.get("res", {}):
		g.set(k, d["res"][k])
	g.faith = float(d.get("faith", g.faith))
	g.weather_left = float(d.get("weather_left", 0.0))
	Biomes.weather = str(d.get("weather", ""))
	if d.has("cam"):
		g.set_meta("cam_to", d["cam"])
	var seen := {}
	for row in d.get("units", []):
		var id: int = row[0]
		var t: String = row[1]
		var u: Node = g.zeus if t == "zeus" else g.mirror.get(id)
		if u == null or not is_instance_valid(u):
			u = _spawn(g, t, Vector3(row[2], 0, row[3]))
			if u == null:
				continue
			g.mirror[id] = u
		seen[u] = true
		u.set_meta("mirror_to", Vector3(row[2], u.position.y, row[3]))
		u.rotation.y = row[4]
		u.hp = float(row[5]) * u.max_hp
		u._update_hp_bar()
	for id in g.mirror.keys():
		var u = g.mirror[id]
		if id == -1:
			continue
		if not is_instance_valid(u) or not seen.has(u):
			if is_instance_valid(u):
				g.acolytes.erase(u)
				g.followers.erase(u)
				g.enemies.erase(u)
				u.queue_free()
			g.mirror.erase(id)
	if str(d.get("result", "")) != "" and g.result == "":
		g._finish(str(d["result"]))

static func _spawn(g: Node, t: String, at: Vector3) -> Node:
	var c := GameMap.world_to_cell(at)
	var u: Node = null
	if t == "acolyte":
		u = g.spawn_acolyte(c)
	elif t.begins_with("F"):
		u = g.spawn_follower(int(t.substr(1)), c)
	elif t.begins_with("E"):
		u = g.spawn_enemy(int(t.substr(1)), c)
	if u:
		u.process_mode = Node.PROCESS_MODE_DISABLED   # a puppet: the host thinks for it
		u.position = at
	return u

static func _apply_map(m: GameMap, md: Dictionary) -> void:
	m.tiles = md["tiles"]
	m.revealed = md["revealed"]
	m.rooms.clear()
	m.room_counts.clear()
	for r in md["rooms"]:
		var c := Vector2i(r[0], r[1])
		m.rooms[c] = r[2]
		m.room_counts[r[2]] = int(m.room_counts.get(r[2], 0)) + 1
	m.gate_owned = md["gate"]
	m._dirty = true
	m._eff_dirty = true

## Every frame: puppets glide to where the host last put them, and the camera follows the
## host's view until the watcher moves it themselves (F follows again).
static func glide(g: Node, delta: float) -> void:
	if g.follow_host and g.has_meta("cam_to"):
		var rig = g.rig
		if g.has_meta("cam_set") and (rig.position.distance_to(g.get_meta("cam_set")[0]) > 0.05 or absf(rig._yaw - g.get_meta("cam_set")[1]) > 0.01 or absf(rig.zoom - g.get_meta("cam_set")[2]) > 0.01):
			g.follow_host = false
			g.announce("Free camera. Press F to follow the host's view again.", Color(0.8, 0.9, 1.0))
		else:
			var c: Array = g.get_meta("cam_to")
			var k := minf(1.0, delta * 6.0)
			rig.position = rig.position.lerp(Vector3(c[0], 0, c[1]), k)
			rig._yaw = lerp_angle(rig._yaw, c[2], k)
			rig.rotation.y = rig._yaw
			rig.zoom = lerpf(rig.zoom, c[3], k)
			g.set_meta("cam_set", [rig.position, rig._yaw, rig.zoom])
	for u in g.mirror.values():
		if is_instance_valid(u) and u.has_meta("mirror_to"):
			var to: Vector3 = u.get_meta("mirror_to")
			var was: Vector3 = u.position
			u.position = u.position.lerp(to, minf(1.0, delta * 10.0))
			if was.distance_to(u.position) > 0.002 and u.has_method("walk_anim"):
				u.walk_anim(delta)
