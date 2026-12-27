extends SceneTree
## Every ability that makes a sound: name, the kind of sound it asks for, which hero. For tools/sounds.py.
func _initialize() -> void:
	for h in Heroes.every(): for s in Body.SLOTS: _of(Heroes.DATA[h][s], h, h + "_" + s, s)
	quit()
func _of(a: Dictionary, h: String, n: String, s: String) -> void:
	if a.has("snd") and a.snd != "ult": print("SOUND %s %s %s %s" % [n, a.snd, h, s])
	for k in ["land", "spit", "crash"]: if a.get(k) is Dictionary: _of(a[k], h, n + "_" + k, s)
