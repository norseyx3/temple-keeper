extends Node
## Copies of the game playing each other on one machine: tools/net_test.sh. HUBRIS_NET="host:2" waits for two guests and
## starts, "guest:thoth" joins, "guest:thoth:8" joins eight seconds in. A bot presses everyone's buttons.
var main: Node
var net: Net
var a: PackedStringArray
var secs := 0.0
var worst := 0.0; var sum := 0.0; var n := 0; var big := 0
var saw := false; var began := false; var ended := 0; var boons := 0; var pics := 0; var late := 0.0
func _ready() -> void:
	Epic.file = ""   # never the real service: the stand-in puts its own here
	main = get_parent(); net = main.net; a = OS.get_environment("HUBRIS_NET").split(":"); Sfx.off = true; Settings.relay = OS.get_environment("HUBRIS_RELAY")
	Settings.name = a[0] + (a[1] if a[0] != "host" else ""); Settings.hero = (OS.get_environment("HUBRIS_AS") if OS.has_environment("HUBRIS_AS") else "raijin") if a[0] == "host" else a[1]; Settings.runes = [1, 1, 2] if a[0] == "guest" else [2, 0, 1]
	net.said.connect(func(t): print(Settings.name, " told: ", t)); net.left.connect(func(t): print(Settings.name, " left: ", t))
	if OS.has_environment("HUBRIS_EPIC"): load("res://tests/epic/stand_in.gd").install(get_tree().root, OS.get_environment("HUBRIS_EPIC"), Settings.name); await get_tree().process_frame; await get_tree().process_frame
	if a[0] == "queue": await get_tree().create_timer(float(a[2])).timeout; main.online.queue(); return   # queue:champion:seconds : asks for a casual match
	if a[0] == "host": print("hosting ", net.host(Net.PORT, OS.has_environment("HUBRIS_ROOM"))); main.lobby(); _tell()
	else:
		late = float(a[2]) if a.size() > 2 else 0.0; await get_tree().create_timer(1.0 + late).timeout; main._join(FileAccess.get_file_as_string(OS.get_environment("HUBRIS_ROOM")).strip_edges() if OS.has_environment("HUBRIS_ROOM") else OS.get_environment("HUBRIS_AT") if OS.has_environment("HUBRIS_AT") else "127.0.0.1")
func _tell() -> void:   # the room code, for the guests
	while OS.has_environment("HUBRIS_ROOM") and net.room == "": await get_tree().process_frame
	if net.room: print("room ", net.room); var f := FileAccess.open(OS.get_environment("HUBRIS_ROOM"), FileAccess.WRITE); f.store_string(net.room); f.close()
func _physics_process(dt: float) -> void:
	secs += dt
	if net.stage == "lobby" and a[0] == "host" and not began and net.people.size() > int(a[1]): net.pick()
	if net.stage == "pick" and net.people.has(main.online.me()) and not net.people[main.online.me()].locked and Engine.get_physics_frames() % 40 == 0: net.choose_hero(Settings.hero, true); print(Settings.name, " sees ", net.people.values().map(func(p): return p.name + "=" + p.hero))
	if main.page is Versus and not saw: saw = true; print(Settings.name, " is shown both sides")
	if late > 0.0 and not began and net.running and Engine.get_physics_frames() % 60 == 0: net.enter()
	if main.hud and not began:
		began = true; main.auto = Brain.new(main.sim.bodies[main.me], main.sim, 1)
		if a[0] == "host" and OS.has_environment("HUBRIS_SHORT"): main.sim.score = [2, 2]
	if main.hud == null: return
	var b: Body = main.sim.bodies[main.me]
	if a[0] == "host" and OS.has_environment("HUBRIS_FULL"): for x in main.sim.bodies: x.energy = x.full   # ultimates from the start
	if b.offer and Engine.get_physics_frames() % 90 == 0: boons += 1; main.choose(1)
	if main.over and ended == 0: ended = 1; print(Settings.name, " wrote down ", Profile.games.map(func(g): return [g.mode, g.won, g.score, g.hero, g.dmg, g.teams])); print("%s saw the end: %s, %s, tally %s" % [Settings.name, main.sim.score, b.boons, b.tally])
	if Net.role == Net.GUEST and net.off_by > 0.0: worst = maxf(worst, net.off_by); sum += net.off_by; n += 1; big += int(net.off_by > 0.3); (print("%s off %.2f move %s st %s cast %s at %.1f" % [Settings.name, net.off_by, b.move.get("kind", ""), b.st.keys(), b.cast.get("slot", ""), main.sim.clock]) if net.off_by > 0.3 and OS.has_environment("WHY") else null); net.off_by = 0.0
	if OS.has_environment("HUBRIS_OUT") and secs > 14.0 + pics * 6.0: get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [OS.get_environment("HUBRIS_OUT"), Settings.name, pics]); pics += 1
func _process(_d: float) -> void:
	if secs < float(OS.get_environment("HUBRIS_SECS")) + (1.5 if a[0] == "host" else 0.0): return
	if main.sim and main.hud:
		var s: Sim = main.sim; print("%s: state %d round %d score %s clock %.1f  boons %s  runes %s  most %s  hp %s" % [Settings.name, s.state, s.round_n, s.score, s.clock, s.bodies.map(func(b): return b.boons.size()), s.bodies.map(func(b): return b.runes), s.bodies.map(func(b): return roundi(b.max_hp)), s.bodies.map(func(b): return roundi(b.hp))])
		print(Settings.name, " heroes ", s.bodies.map(func(b): return b.hero), " drawn ", main.view.men.map(func(f): return f.model.name if f.model else ""))
	if n: print("%s corrections: mean %.3f m, worst %.2f, over 0.3 m: %d of %d, %.1f KB/s in" % [Settings.name, sum / n, worst, big, n, net.got / 1024.0 / secs])
	get_tree().quit()
