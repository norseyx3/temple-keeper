class_name Lobby
extends Control
## The screens for playing with friends: host or join, then who is on which side.
var main: Node
var net: Net
var note: Label
var found: VBoxContainer
var ear: PacketPeerUDP
var hosts := {}                  # address -> [name, players, when, version]
var old := ""

static func open(main_: Node) -> Lobby:
	main_.in_menu = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	main_.clear(); main_.backdrop(0.5)
	var l := Lobby.new(); l.main = main_; l.net = main_.net
	l.set_anchors_preset(PRESET_FULL_RECT); main_.page.add_child(l)
	return l

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	net.changed.connect(draw_all)
	net.said.connect(func(t): old = t; if is_instance_valid(note): note.text = t; note.visible = true)
	draw_all()

func draw_all() -> void:
	for c in get_children(): c.queue_free()
	note = Look.label(old, 19, Color(1, 0.75, 0.55)); note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if Net.role == Net.OFF or net.people.is_empty(): _door()
	else: _room()

func _put(c: Control, preset: int, off := Vector2.ZERO) -> void:
	add_child(c); c.set_anchors_and_offsets_preset(preset, PRESET_MODE_MINSIZE); c.position += off

func _door() -> void:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12)
	v.add_child(Look.label("Play with friends", 48, Look.GOLD, Look.title_font))
	var name_ := _field("Your name", Settings.name if Settings.name != "You" else "", 16); v.add_child(name_[0])
	name_[1].text_changed.connect(func(t): Settings.name = t.strip_edges() if t.strip_edges() else "You"; Settings.save())
	v.add_child(Look.button("Host a match", func():
		if net.host(): old = ""
		else: note.text = "Could not open port %d. Is another copy already hosting?" % Net.PORT, 26, 520))
	v.add_child(Look.label("Friends on the same network see your match in their list. Empty places are filled by bots.", 16, Look.CREAM))
	var a := _field("Host's address", Settings.address, 64); v.add_child(a[0])
	v.add_child(Look.button("Join", func(): _join(a[1].text), 26, 520))
	v.add_child(Look.label("Matches on this network", 20, Look.CREAM, Look.bold))
	found = VBoxContainer.new(); v.add_child(found); _list()
	v.add_child(note)
	v.add_child(Look.button("Back", func(): net.stop(); main.title(), 20, 200))
	var p := Look.panel(30); p.add_child(v); _put(p, PRESET_CENTER)
	if ear == null:
		ear = PacketPeerUDP.new()
		if ear.bind(Net.FIND) != OK: ear.close()

func _field(text: String, now: String, most: int) -> Array:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14)
	var l := Look.label(text, 19); l.custom_minimum_size.x = 160; h.add_child(l)
	var e := LineEdit.new(); e.text = now; e.max_length = most; e.custom_minimum_size = Vector2(346, 42); e.size_flags_horizontal = SIZE_EXPAND_FILL; e.add_theme_font_override("font", Look.font); e.add_theme_font_size_override("font_size", 19)
	var b := Look.box(Color(0.07, 0.08, 0.13), Color(0.42, 0.4, 0.34), 2, 8); b.content_margin_left = 14; b.content_margin_right = 14; e.add_theme_stylebox_override("normal", b); e.add_theme_stylebox_override("focus", Look.box(Color(0, 0, 0, 0), Look.GOLD, 2, 8)); h.add_child(e)
	return [h, e]

func _join(address: String) -> void:
	if address.strip_edges() == "": note.text = "Type the address the host sees on their screen."; return
	Settings.address = address.strip_edges(); Settings.save()
	note.text = "Knocking at %s" % Settings.address if net.join(Settings.address) else "That address does not work."

func _list() -> void:
	if not is_instance_valid(found): return
	for c in found.get_children(): c.queue_free()
	if hosts.is_empty(): found.add_child(Look.label("None yet. They appear here by themselves.", 16, Look.DIM))
	for ip in hosts: found.add_child(Look.button("%s's match   %d of 10 players%s" % [hosts[ip][0], hosts[ip][1], "" if hosts[ip][3] == main.VERSION else "   (version %s)" % hosts[ip][3]], _join.bind(ip), 18, 520))

func _process(_dt: float) -> void:
	if ear == null or not ear.is_bound() or Net.role == Net.HOST: return
	var seen := hosts.duplicate(); var now := Time.get_ticks_msec()
	while ear.get_available_packet_count() > 0:
		var x = bytes_to_var(ear.get_packet())
		if x is Array and x.size() == 4 and x[0] is String and x[0] == "agon" and x[1] is String and x[2] is String and x[3] is int: hosts[ear.get_packet_ip()] = [x[2].left(16), x[3], now, x[1].left(12)]
	for ip in hosts.keys(): if now - hosts[ip][2] > 4000: hosts.erase(ip)
	if hosts.keys() != seen.keys() or hosts.values().map(func(h): return h[1]) != seen.values().map(func(h): return h[1]): _list()

func _room() -> void:
	var me := multiplayer.get_unique_id(); var mine: Dictionary = net.people.get(me, {})
	if mine.is_empty(): return
	var hosting := Net.role == Net.HOST
	_put(Look.label("Lobby", 52, Look.GOLD, Look.title_font), PRESET_TOP_LEFT, Vector2(54, 30))
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 24)
	for t in 2:
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.custom_minimum_size.x = 430
		v.add_child(Look.label(Match.TEAM_NAMES[t], 34, Arena.TEAM_COL[t].lightened(0.2), Look.title_font))
		v.size_flags_vertical = SIZE_SHRINK_CENTER
		for role in Heroes.ROLES:
			var here := net.people.keys().filter(func(p): return net.people[p].team == t and Heroes.DATA[net.people[p].hero].role == role)
			for i in Heroes.NEED[role]:
				var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); h.custom_minimum_size.y = 58
				var pic := TextureRect.new(); pic.custom_minimum_size = Vector2(54, 54); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				var seat := PanelContainer.new(); seat.add_theme_stylebox_override("panel", Look.box(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.1), 1, 8)); seat.add_child(pic); h.add_child(seat)
				var r := Look.label(role, 15, Look.ROLE_COL[role]); r.custom_minimum_size.x = 74; r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.size_flags_vertical = SIZE_EXPAND_FILL
				h.add_child(r)
				var text := "Bot"; var col := Look.DIM
				if i < here.size():
					var p: Dictionary = net.people[here[i]]
					pic.texture = Look.faces.get(p.hero); text = "%s  as %s" % [p.name, Heroes.DATA[p.hero].name]; col = Look.GOLD if here[i] == me else Look.CREAM
				var l := Look.label(text, 21, col, Look.bold if i < here.size() else null); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.size_flags_vertical = SIZE_EXPAND_FILL; h.add_child(l)
				v.add_child(h)
		var pan := Look.panel(24); pan.add_child(v); row.add_child(pan)
	_put(row, PRESET_CENTER_LEFT, Vector2(50, 10))
	var side := VBoxContainer.new(); side.add_theme_constant_override("separation", 10)
	if hosting: side.add_child(Look.lead(Look.button("Start the match", net.start, 28, 380)))
	elif net.running: side.add_child(Look.button("Join the fight", net.enter, 28, 380))
	else: side.add_child(Look.label("The host starts the match.", 20, Look.CREAM))
	side.add_child(Look.button("Change hero", func(): main.pick = mine.hero; main.picking = main.lobby_pick; main.select(), 20, 380))
	side.add_child(Look.button("Switch sides", _switch.bind(mine), 20, 380))
	var ids: Array = [""] + Maps.of(net.rules.mode)
	var opts := [
		["Mode: " + Match.RULES[net.rules.mode].name, func(): net.rules.mode = {"koth": "flash", "flash": "siege"}.get(net.rules.mode, "koth"); net.rules.map = ""],
		["Map: " + ("Any" if net.rules.map == "" else String(Maps.ALL[net.rules.map].name).trim_prefix("The ")), func(): net.rules.map = ids[(ids.find(net.rules.map) + 1) % ids.size()]],
		["Bots: " + ["Easy", "Normal", "Hard"][net.rules.diff], func(): net.rules.diff = (net.rules.diff + 1) % 3]]
	for o in opts:
		var b := Look.button(o[0], func(): o[1].call(); net._tell_lobby(), 18, 380); b.disabled = not hosting; side.add_child(b)
	if hosting:
		var ips := Net.addresses() if not OS.has_environment("AGON_SHOT") else ["192.168.1.24"]
		side.add_child(Look.label("Your address, for friends to type" if ips else "This computer is on no network", 16, Look.CREAM))
		for ip: String in ips.slice(0, 3):
			var h := HBoxContainer.new(); var l := Look.label(ip, 24, Look.GOLD, Look.bold); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l); side.add_child(h)
			h.add_child(Look.button("Copy", func(): DisplayServer.clipboard_set(ip); note.visible = true; note.text = "%s is copied." % ip, 16, 90))
		var t := Look.label("Friends elsewhere can join if your router sends UDP port %d to this computer, or over a shared private network such as Tailscale." % Net.PORT, 15, Look.CREAM.darkened(0.25))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 380; side.add_child(t)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; note.custom_minimum_size.x = 380; note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.visible = old != ""; side.add_child(note)
	side.add_child(Look.button("Leave", func(): net.stop(); main.friends(), 18, 380))
	var box := Look.panel(24); box.add_child(side); _put(box, PRESET_CENTER_RIGHT, Vector2(-50, 10))
	await get_tree().process_frame   # wrapped words know their height only now
	if is_instance_valid(box): box.set_anchors_and_offsets_preset(PRESET_CENTER_RIGHT, PRESET_MODE_MINSIZE); box.position += Vector2(-50, 10)

func _switch(mine: Dictionary) -> void:   # keep the hero if it is free over there, else the nearest thing
	var id := multiplayer.get_unique_id(); var t: int = 1 - mine.team
	var role: String = Heroes.DATA[mine.hero].role
	var order := [mine.hero] + Heroes.pool().filter(func(h): return Heroes.DATA[h].role == role) + Heroes.ORDER
	for h in order: if net.fits(id, t, h): net.ask(t, h); return
	note.visible = true; note.text = "That side is full."
