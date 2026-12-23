extends SceneTree
## Quick rule checks: godot --headless --fixed-fps 60 --script res://tests/checks.gd
var fails := 0
func ok(what: String, good: bool) -> void:
	print(("ok    " if good else "FAIL  ") + what); if not good: fails += 1
func ticks(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void: run()
func run() -> void:
	Fx.off = true; Sfx.off = true
	await process_frame
	Settings.new().set("sens", 2.5); ok("options can be set", Settings.sens == 2.5)
	Settings.binds = Settings.DEFAULTS.duplicate(true)
	for a in Settings.binds: InputMap.add_action(a) if not InputMap.has_action(a) else null
	OS.set_environment("AGON_SHOT", "1")
	for id in Heroes.ORDER:   # the player presses every button of every hero against a still foe
		var m := Match.new(); root.add_child(m)
		m.start([[id, 0, "me"], ["polyphemus", 1, "foe"], ["zeus", 0, "pal"]], 0, 1, "koth")
		for f in m.fighters:
			for c in f.get_children():
				if c is Brain: c.free()
		var p := Player.new(); m.add_child(p); p.setup(m)
		await ticks(3)
		m.state = Match.PLAY; m.open = true
		var me := m.me; var foe := m.fighters[1]; var pal := m.fighters[2]
		var spot := m.arena.points[0]
		me.revive(spot + Vector3(0, 0, 4), 0.0); foe.revive(spot + Vector3(0, 0, 0.8), PI); pal.revive(spot + Vector3(1.8, 0, 3.0), 0.0)
		p.was_alive = true; p.yaw = 0.0; p.pitch = -0.02
		await ticks(5)
		var used := []
		for k in ["fire", "alt", "e", "q", "shift"]:
			foe.hp = 500.0; pal.hp = 60.0; me.hp = me.max_hp * 0.5; me.faith = 100.0; me.global_position = spot + Vector3(0, 0, 4); foe.global_position = spot + Vector3(0, 0, 0.8); p.yaw = 0.0
			if k == "alt" and id in ["persephone", "pythia", "ah_puch"]: var v: Vector3 = pal.global_position - me.global_position; p.yaw = atan2(-v.x, -v.z)
			var b := [foe.hp, pal.hp, me.hp, me.ward + pal.ward, me.st.size(), me.global_position, m.get_child_count(), foe.st.size()]
			Input.action_press(k); await ticks(6)
			if k in ["fire", "alt"]: await ticks(30)
			Input.action_release(k); await ticks(45)
			if [foe.hp, pal.hp, me.hp, me.ward + pal.ward, me.st.size(), me.global_position, m.get_child_count(), foe.st.size()] != b: used.append(k)
			for f in m.fighters:
				f.alive = true; for n in f.st.keys(): f.drop(n)
		ok("%s: %s" % [id, used], used.size() == 5)
		foe.alive = true; foe.hp = 500.0; me.fire_cd = 0.0; me.melee_cd = 0.0; me.velocity = Vector3.ZERO; me.global_position = spot + Vector3(0, 0, 4); foe.global_position = spot + Vector3(0, 0, 2.2); p.yaw = 0.0; await ticks(3)
		for f in m.fighters: for n in f.st.keys(): f.drop(n)
		foe.hp = 500.0; Input.action_press("melee"); await ticks(20); Input.action_release("melee")
		ok("%s melee: %.0f" % [id, 500.0 - foe.hp], foe.hp <= 500.0 - 20.0)
		if id == "camazotz":   # wings: up, then a glide, and rested again on the ground
			me.vars.ult_t = 0.0; me.global_position = spot + Vector3(0, 0.1, 4); me.velocity = Vector3.ZERO; await ticks(20)
			var top := 0.0; var low := 0.0; var y0 := me.global_position.y; Input.action_press("jump")
			for i in 260:
				await ticks(1); top = maxf(top, me.global_position.y - y0)
				if i > 130: low = minf(low, me.velocity.y)
			ok("camazotz flies %.1f m up and glides down at %.1f m/s" % [top, -low], top > 5.0 and top < 11.0 and low > -2.6 and low < -1.0)
			Input.action_release("jump"); await ticks(150); ok("his wings rest on the ground", me.grounded and me.vars.climb == me.stamina())
		m.queue_free(); await ticks(2)
	print("fails: ", fails); quit(1 if fails else 0)
