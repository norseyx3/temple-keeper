extends Node
## Two or more copies of the game playing each other on one machine. See tools/net_test.sh.
## AGON_NET="host:2:koth" waits for 2 guests and starts; "guest:medusa:1" joins. A bot brain presses the guests' buttons.
var main: Node
var net: Net
var a: PackedStringArray
var m: Match
var secs := 0.0
var worst := 0.0
var sum := 0.0
var n := 0
var shots := 0
var gap := 0.0
var spoke := false
var heard := false
func _ready() -> void:
	main = get_parent(); net = main.net; a = OS.get_environment("AGON_NET").split(":"); Sfx.off = true
	if DisplayServer.get_name() == "headless": Fx.off = true
	Settings.name = "T-" + a[0] + (a[1] if a.size() > 1 else "")
	net.said.connect(func(t): print(Settings.name, " told: ", t))
	net.left.connect(func(t): print(Settings.name, " left: ", t); get_tree().quit())
	if a[0] == "host":
		if a.size() > 4: get_tree().create_timer(float(a[4])).timeout.connect(func(): m._point_won(0))   # end a round early
		print("hosting ", net.host()); net.rules.mode = a[2]; net.rules.map = a[3] if a.size() > 3 else ""
	else:
		Settings.hero = a[1]; await get_tree().create_timer(float(a[3]) if a.size() > 3 else 1.0).timeout; print("joining ", net.join(OS.get_environment("AGON_AT") if OS.has_environment("AGON_AT") else "127.0.0.1"))
func _physics_process(dt: float) -> void:
	secs += dt
	if m == null and main.m:
		m = main.m; main.player.set_physics_process(false)
		var b := Brain.new(); b.setup(m.me, 1); m.me.add_child(b); secs = 0.0
		if a[0] == "host": m.clock = 6.0
	if a[0] == "host" and m == null and net.people.size() > int(a[1]): net.start()
	if a.size() > 3 and a[0] == "guest" and m == null and net.running and Engine.get_physics_frames() % 60 == 0: net.enter()
	if m == null: return
	if not is_instance_valid(m): return
	if a[0] == "guest" and secs > 8.0 and not spoke: spoke = true; m.words.ask(m.me, "go")
	for x in m.words.said: if x.what == "go" and x.f != m.me and not heard: heard = true; print("ok    ", Settings.name, " hears a guest over the network")
	if m.me.alive: main.player.yaw = m.me.cmd.yaw; main.player.pitch = m.me.cmd.pitch
	if m.remote: worst = maxf(worst, net.off_by); sum += net.off_by; n += 1
	var life := float(OS.get_environment("AGON_SECS")) if OS.has_environment("AGON_SECS") else 30.0
	if OS.has_environment("AGON_OUT") and secs > 12.0 + shots * 6.0:
		get_viewport().get_texture().get_image().save_png("%s/net_%s_%d.png" % [OS.get_environment("AGON_OUT"), a[1], shots]); shots += 1
	if secs > life + (2.0 if a[0] == "host" else 0.0) and not heard: print("FAIL  ", Settings.name, " never heard a guest speak")
	if secs > life + (2.0 if a[0] == "host" else 0.0):
		print("%s  hero %s  state %d open %s owner %d score %s wins %s  kills %s  deaths %s dmg %d things %d" % [Settings.name, m.me.hero, m.state, m.open, m.owner_team, m.score, m.wins, m.fighters.map(func(f): return f.stats.kills), m.me.stats.deaths, m.me.stats.dmg, m.get_child_count()])
		if m.remote: print("  correction: mean %.3f worst %.2f, redone %d of %d ticks, %.1f KB/s in" % [sum / n, worst, net.fixes, n, net.got / 1024.0 / secs])
		get_tree().quit()
