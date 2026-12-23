extends SceneTree
## Checks every story file, then plays the whole game with a random player.
##   godot --headless --script res://tests/check.gd [-- runs]

const OPS := ["say", "menu", "jump", "unless", "goto", "bg", "show", "hide", "sound", "shake", "place", "finish", "end", "set", "ending", "needs", "game"]
var bad := 0
var story: Node
var game: Node


func fail(t: String) -> void:
	bad += 1
	printerr("FAIL  ", t)


func _initialize() -> void:
	await process_frame
	story = root.get_node("Story")
	game = root.get_node("Game")
	game.slot = 99
	for e in story.errors:
		fail(e)
	lint()
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() else 300
	for kind in ["love", "friend", "spurned"]:
		reach(kind, runs)
	extras()
	saves()
	var words := 0
	for id in story.scenes:
		for st in story.scenes[id].steps:
			if st.op == "say":
				words += st.text.split(" ").size()
	print("%d people to date, %d scenes, %d words, %d problems" % [story.daters().size(), story.scenes.size(), words, bad])
	quit(1 if bad else 0)


func lint() -> void:
	var known := {}
	for sc in story.scenes.values():
		for st in sc.steps:
			if st.op == "set":
				known[st.args[0]] = true
	var texts := []
	for id in story.scenes:
		var sc: Dictionary = story.scenes[id]
		if sc.steps.is_empty():
			fail(id + " is empty")
		for st in sc.steps:
			if not (st.op in OPS or st.op in story.EFFECTS or st.op in story.VIRTUES):
				fail("%s: unknown command @%s" % [st.at, st.op])
			match st.op:
				"say":
					texts.append([st.at, st.text])
					if st.text.length() > 420:
						fail("%s: line is too long for the box (%d letters)" % [st.at, st.text.length()])
				"goto":
					if not story.scenes.has(st.args[0]):
						fail("%s: no scene '%s'" % [st.at, st.args[0]])
				"bg", "place":
					if not story.PLACES.has(st.args[0]):
						fail("%s: no place '%s'" % [st.at, st.args[0]])
				"show", "hide":
					if not story.people.has(st.args[0]):
						fail("%s: nobody called '%s'" % [st.at, st.args[0]])
				"ending":
					if not st.args[0] in ["love", "friend", "spurned"]:
						fail("%s: no ending '%s'" % [st.at, st.args[0]])
				"game":
					if not ResourceLoader.exists("res://scripts/games/%s.gd" % st.args[0]):
						fail("%s: no game '%s'" % [st.at, st.args[0]])
				"needs": condition(" ".join(st.args), st.at, known)
				"unless": condition(st.cond, st.at, known)
				"menu":
					var free := false
					for o in st.options:
						texts.append([st.at, o.text])
						if o.need == "":
							free = true
						else:
							condition(o.need, st.at, known)
					if not free:
						fail("%s: every choice has a condition, so the player could get stuck" % st.at)
	for t in texts:
		var left: String = game.fill(t[1])
		if "{" in left or "[" in left:
			fail("%s: leftover bracket: %s" % [t[0], left])
		if t[1].count("*") % 2:
			fail("%s: odd number of * marks" % t[0])
	for p in story.people.values():
		for m in story.MOODS:
			if not ResourceLoader.exists("res://art/portraits/%s_%s.png" % [p.id, m]):
				fail("%s has no %s portrait" % [p.id, m])
	for p in story.daters():
		for k in ["name", "title", "kind", "pronouns", "place", "spot", "color", "glimpse", "blurb", "likes"]:
			if not p.has(k):
				fail("%s has no '%s:' line" % [p.id, k])
		if not story.PLACES.has(p.place):
			fail("%s lives in unknown place '%s'" % [p.id, p.place])
		for g in String(p.get("likes", "")).split(" "):
			if not game.GIFTS.has(g):
				fail("%s likes unknown gift '%s'" % [p.id, g])
		for part in ["gift_like", "gift_other"]:
			if not story.scenes.has("%s.%s" % [p.id, part]) or not play("%s.%s" % [p.id, part], p.id):
				fail("%s.%s is missing or never ends" % [p.id, part])
		for kind in ["love", "friend", "spurned"]:
			if not story.scenes.has("%s.%s_1" % [p.id, kind]):
				fail("%s has no scene for after the %s ending" % [p.id, kind])


func condition(cond: String, at: String, known: Dictionary) -> void:
	for m in game._word.search_all(cond):
		var w: String = m.get_string()
		if w in ["and", "or", "not", "true", "false", "day", "lamps", "nectar", "loves", "friends", "loved", "friended", "result"] or w in story.VIRTUES or w in story.EFFECTS or known.has(w):
			continue
		if "." in w and story.people.has(w.get_slice(".", 0)) and w.get_slice(".", 1) in ["met", "loved", "friend", "close", "spurned", "love", "trust", "spite", "step"]:
			continue
		fail("%s: unknown name '%s' in condition" % [at, w])


## Plays one scene choosing at random; returns false if it never ends.
func play(id: String, owner: String, want := "") -> bool:
	var steps: Array = story.scenes[id].steps
	var at := 0
	for guard in 5000:
		if at >= steps.size():
			return true
		var st: Dictionary = steps[at]
		at += 1
		match st.op:
			"menu":
				var open: Array = st.options.filter(func(o): return o.need == "" or game.test(o.need, owner))
				var pick: Dictionary = open.pick_random()
				for o in open:
					for k in range(o.goto, steps.size()):
						if steps[k].op == "jump":
							break
						if want != "" and steps[k].op == "ending" and steps[k].args[0] == want:
							pick = o
				at = pick.goto
			"jump": at = st.to
			"unless":
				if not game.test(st.cond, owner):
					at = st.to
			"goto":
				steps = story.scenes[st.args[0]].steps
				at = 0
			"end": return true
			"say", "bg", "show", "hide", "sound", "shake", "place", "finish", "needs": pass
			"game": game.s.flags["result"] = randi() % 3
			_: game.apply(st.op, st.args, owner)
	return false


## Every ending of every person must be reachable by somebody playing at random.
func reach(kind: String, runs: int) -> void:
	for p in story.daters():
		var hits := 0
		for r in runs:
			game.reset()
			for n in 40:
				if game.person(p.id).ending != "":
					break
				var id: String = game.next_scene(p.id)
				if id == "":
					fail("%s runs out of scenes with no ending" % p.id)
					return
				game.begin_talk(p.id)
				if not play(id, p.id, kind):
					fail(id + " never ends")
					return
				if game.person(p.id).ending == "":
					game.person(p.id).step += 1
			if game.person(p.id).ending == kind:
				hits += 1
		if hits * 20 < runs:
			fail("%s: %s ending reached in only %d of %d random games" % [p.id, kind, hits, runs])
		if game.person(p.id).ending != "":
			for n in 9:
				if story.scenes.has("%s.date_%d" % [p.id, n]) and not play("%s.date_%d" % [p.id, n], p.id):
					fail("%s.date_%d never ends" % [p.id, n])
				game.person(p.id).after = n
				if game.next_scene(p.id) == "" or not play(game.next_scene(p.id), p.id):
					fail(p.id + " afterwards scene is broken")
	for id in story.scenes:
		if story.scenes[id].owner == "" and not play(id, ""):
			fail(id + " never ends")


## Every overheard scene and letter must turn up in a game where everyone ends up close.
func extras() -> void:
	game.reset()
	game.s.day = 60
	for p in story.daters():
		game.person(p.id).merge({"talked": 1, "step": 6, "ending": "love"}, true)
	for id in story.scenes:
		if not (id.begins_with("heard.") or id.begins_with("letter.") or id.begins_with("event.")):
			continue
		var part: String = id.get_slice(".", 1)
		if id.begins_with("heard.") and not story.PLACES.has(part):
			fail("%s: no place '%s'" % [id, part])
		var found := false
		for n in 200:
			var next: String = game.waiting(id.get_slice(".", 0) + "." + (part + "." if id.begins_with("heard.") else ""))
			if next == "":
				break
			game.s.flags["seen " + next] = 1
			if next == id:
				found = true
				break
		if not found:
			fail(id + " never turns up")
		game.s.flags.clear()


func saves() -> void:
	game.reset()
	game.s.name = "Test"
	game.person("pyle").love = 3
	game.save()
	game.reset()
	if not game.load_slot(99) or game.s.name != "Test" or int(game.person("pyle").love) != 3:
		fail("saving and loading loses things")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.path(99)))
