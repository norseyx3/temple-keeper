class_name Codex
extends RefCounted
## The Codex (v0.4.257): every follower, Tidecaller, room, trap and power, with its numbers,
## on the title screen and in the pause menu. Numbers come from Config so they stay right.

static func _stats(s: Array) -> String:
	return "Health %d   Damage %d   Reach %.1f tiles   Swing every %.1fs" % [int(s[0]), int(s[1]), s[2], s[3]]

static func sections() -> Array:
	## [[section title, [[name, details, text], ...]], ...]
	var followers := [
		["Zeus", _stats(Config.ZEUS_STATS), "King of the Gods walks the temple himself. Select him and right-click to move or attack. He grows mightier with kills, returns to the Throne after falling, and you only lose once he is dead and your Throne is broken."],
		["Acolyte", _stats(Config.ACOLYTE_STATS), "Your workers. They dig, claim floor, carry gold, fortify walls and haul captives. Summon more with Faith. They rank up with practice and work faster."],
		["Hoplite", _stats(Config.HOPLITE_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.HOPLITE]["wage"], "Spearmen drawn by a Barracks. Side by side they lock shields and take less damage."],
		["Oracle", _stats(Config.ORACLE_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.ORACLE]["wage"], "Drawn by a 9-tile Shrine. They mend the wounded, shield friends from Siren song, foresee raids and research new rooms."],
		["Archer", _stats(Config.ARCHER_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.ARCHER]["wage"], "Drawn by a 6-tile Archery Range. Fragile, but they shoot Priests and Sirens first and can hit Riders on the water."],
		["Cyclops", _stats(Config.CYCLOPS_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.CYCLOPS]["wage"], "Drawn by a 9-tile Forge. They hammer out Bronze Arms for your followers, work out traps, and rebuild walls in Cyclopean masonry."],
		["Centaur", _stats(Config.CENTAUR_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.CENTAUR]["wage"], "Drawn by a 12-tile Olive Grove. Fast lancers whose first blow hits twice as hard. They tend the trees too."],
		["Quirks", "About half of your followers have one (hover a follower to see)", ", ".join(Follower.QUIRKS.values().map(func(q): return "%s: %s" % q)) + "."],
		["Names", "Every follower has one; F2 over them renames", "Followers arrive with a Greek name. Messages and the end screen use it, and the fallen are remembered by name."],
		["Friends", "Close followers may befriend each other", "Near a friend, mood rises a little. If a friend dies, the other mourns (-%d mood) but fights with Divine Favor for %ds." % [int(Config.FRIEND_GRIEF), int(Config.FRIEND_VENGEANCE)]],
		["Wishes", "One at a time, every few minutes", "A visit from Zeus, more gold, a bigger Grove, a new Statue, an olive from your hand or a level of training. Grant it within %d minutes: +%d Faith, everyone's mood +%d." % [int(Config.WISH_TIME / 60.0), Config.WISH_FAITH, int(Config.WISH_MOOD_ALL)]],
		["Supplicant", _stats(Config.SUPPLICANT_STATS) + "   Wage %d" % Follower.KINDS[Follower.Kind.SUPPLICANT]["wage"], "Humble walk-ins who come when you have only temple floor. They need no bed and pray beside the Throne, and can be promoted."],
	]
	var foes := [
		["Tide Raider", _stats(Config.RAIDER_STATS), "The backbone of every raid."],
		["Tide Priest", _stats(Config.PRIEST_STATS), "Defiles your Pilgrim Gate so no pilgrims come until an Acolyte reclaims it."],
		["Harpooner", _stats(Config.HARPOONER_STATS), "Throws from range; every third throw reels its target out of your shield line."],
		["Wall Breaker", _stats(Config.BREAKER_STATS), "Tough and slow. Smashes through fortified walls. Never flees."],
		["Siren", _stats(Config.SIREN_STATS), "Sings your followers into a short trance. Oracles nearby block the song."],
		["Hippocamp Rider", _stats(Config.RIDER_STATS), "Swims across the lake and hunts your Acolytes."],
		["Tide Digger", _stats(Config.DIGGER_STATS), "Poseidon's workers. They slowly grow his floor and barely fight."],
		["Tidewyrm", _stats(Config.WYRM_STATS), "Rises once to guard Poseidon's Throne when it is half broken. Drops a heap of gold."],
		["Minotaur", _stats(Config.MINOTAUR_STATS), "Not a Tidecaller: a beast sleeping in a buried lair. Slay it for its hoard. Can't be captured."],
		["Poseidon", _stats(Config.POSEIDON_STATS), "Your rival. He returns while his Throne stands, and sometimes leads a raid himself."],
	]
	var rooms := []
	var traps := []
	for r in Rooms.INFO:
		var info: Dictionary = Rooms.INFO[r]
		var row := [info["label"], "Cost %d gold   Key %s" % [int(info["cost"]), info["key"]], ROOM_TEXT.get(r, "")]
		if info.get("trap", false):
			traps.append(row)
		else:
			rooms.append(row)
	var powers := []
	for p in Powers.INFO:
		powers.append([Powers.INFO[p]["label"], "Key %s" % Powers.INFO[p]["key"], Powers.INFO[p]["help"] + "."])
	return [["Followers", followers], ["Tidecallers", foes], ["Rooms", rooms], ["Traps", traps], ["Powers", powers]]

const ROOM_TEXT := {
	Rooms.TREASURY: "Stores gold beyond what the Throne holds.",
	Rooms.DORMITORY: "One bed per tile. Followers need a bed to stay.",
	Rooms.GROVE: "Olive trees drop food for your followers. 12 tiles draw Centaurs.",
	Rooms.SHRINE: "Followers pray here for Faith and research new rooms. 9 tiles draw Oracles.",
	Rooms.BARRACKS: "Training ground. Draws Hoplites, and followers gain experience faster here.",
	Rooms.PRISON: "Holds knocked-out Tidecallers, to convert or enslave as Acolytes.",
	Rooms.DOOR: "Only your people pass. Raiders have to break it down.",
	Rooms.RANGE: "Draws Archers once it has 6 tiles.",
	Rooms.FORGE: "Draws Cyclopes once it has 9 tiles; they forge Bronze Arms and work out traps.",
	Rooms.SENTRY: "Idle followers stand guard here; Archers on it shoot further.",
	Rooms.BRIDGE: "Paint over water next to your floor to cross the lake. Tidecallers can use it too.",
	Rooms.STATUE: "Cheers up followers nearby and gives a little Faith.",
	Rooms.SPIKES: "Stabs Tidecallers who step on it.",
	Rooms.FIRE: "Burns a spot for 6 seconds.",
	Rooms.BOULDER: "Rolls down the longest open tunnel, crushing every Tidecaller in its way.",
	Rooms.GAZE: "Turns a Tidecaller to stone.",
}

static func panel(on_close: Callable) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "CodexPanel"
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.05
	p.anchor_bottom = 0.95
	p.offset_left = -360
	p.offset_right = 360
	if UiArt.box("panel") == null:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.06, 0.05, 0.96)
		sb.border_color = Color(0.75, 0.6, 0.3)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(14)
		p.add_theme_stylebox_override("panel", sb)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	p.add_child(outer)
	var t := Label.new()
	t.text = "Codex"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 26)
	UiArt.titled(t)
	outer.add_child(t)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(tabs)
	for sec in sections():
		var scroll := ScrollContainer.new()
		scroll.name = sec[0]
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 10)
		scroll.add_child(list)
		for e in sec[1]:
			var name_l := Label.new()
			name_l.text = e[0]
			name_l.add_theme_font_size_override("font_size", 18)
			name_l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
			UiArt.titled(name_l)
			list.add_child(name_l)
			var num := Label.new()
			num.text = e[1]
			num.add_theme_font_size_override("font_size", 13)
			num.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
			list.add_child(num)
			if e[2] != "":
				var body := Label.new()
				body.text = e[2]
				body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				body.add_theme_font_size_override("font_size", 15)
				list.add_child(body)
	var back := Button.new()
	back.text = "Back"
	back.focus_mode = Control.FOCUS_NONE
	back.pressed.connect(func():
		p.queue_free()
		on_close.call())
	outer.add_child(back)
	return p
