extends SceneTree
## Writes the champions, runes and chains of the Godot game as one Luau module.
## In arena-brawler/: godot --headless --script ABSOLUTE/export.gd -- OUT hades,achilles,...
func lua(x) -> String:
	if x is Dictionary:
		var l := []
		for k in x: l.append("[%s] = %s" % [JSON.stringify(str(k)), lua(x[k])])
		return "{" + ", ".join(l) + "}"
	if x is Array:
		return "{" + ", ".join(x.map(lua)) + "}"
	if x is Color: return "{%.3f, %.3f, %.3f}" % [x.r, x.g, x.b]
	if x is Vector2: return "vector.create(%s, %s)" % [x.x, x.y]
	if x is String or x is StringName: return JSON.stringify(String(x), "", false).replace("\\/", "/")
	if x is float: return String.num(x, 5).trim_suffix(".0")
	if x == null: return "nil"
	return str(x)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var who := a[1].split(",")
	var out := "--!nocheck\n-- Made by tools/export.gd from the Godot game's heroes.gd, chains.gd and runes.gd. Do not edit: change it there and export again.\nreturn {\n"
	out += "\tORDER = %s,\n\tDATA = {\n" % lua(Array(who))
	for h in who:
		out += "\t\t[\"%s\"] = {\n" % h
		for k in Heroes.DATA[h]: out += "\t\t\t[\"%s\"] = %s,\n" % [k, lua(Heroes.DATA[h][k])]
		out += "\t\t},\n"
	out += "\t},\n\tCOMMON = %s,\n\tRUNES = %s,\n\tCHAIN = {\n" % [lua(Heroes.COMMON), lua(Runes.ROWS)]
	for h in who:
		if Chains.OF.has(h):
			var shape := []
			for b in Chains.OF[h]: shape.append(Chains.SHAPE.get(b, [1.0, 0.0]) if Chains.SHAPE is Dictionary else [1.0, 0.0])
			out += "\t\t[\"%s\"] = {blows = %s, shape = %s, fights = %s},\n" % [h, lua(Chains.OF[h]), lua(shape), Chains.fights(h)]
	out += "\t},\n\tARENAS = {\n"
	for m in MapData.ALL: out += "\t\t[\"%s\"] = %s,\n" % [m, lua(MapData.ALL[m])]
	out += "\t},\n\tWORDS = %s,\n}\n" % lua(Heroes.FX_WORDS)
	var f := FileAccess.open(a[0], FileAccess.WRITE); f.store_string(out); f.close(); quit()
