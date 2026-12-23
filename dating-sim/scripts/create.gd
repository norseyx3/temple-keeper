extends Control
## Name and pronouns.

var main: Control
var field := LineEdit.new()
var chosen := "they/them"
var buttons := {}


func _ready() -> void:
	add_child(Ui.backdrop("gate"))
	var panel := PanelContainer.new()
	add_child(Ui.place(panel, 300 if Ui.big else 400, 60 if Ui.big else 170, 1000 if Ui.big else 800))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	panel.add_child(v)
	v.add_child(Ui.title("Who comes to the gate?", 40))
	v.add_child(Ui.label("Your name"))
	field.placeholder_text = "Acolyte"
	field.max_length = 18
	v.add_child(field)
	Ui.focus(field)
	v.add_child(Ui.label("Your pronouns"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	for p in Game.PRONOUNS:
		var b := Ui.button(p, _choose.bind(p))
		buttons[p] = b
		row.add_child(b)
	_choose(chosen)
	v.add_child(Ui.label("Everyone and everything here can love you, whoever you are.", Ui.DIM, 22))
	var go := HBoxContainer.new()
	go.add_theme_constant_override("separation", 14)
	go.add_child(Ui.button("Walk in", _start))
	go.add_child(Ui.button("Back", func(): main.go("title")))
	v.add_child(go)
	field.text_submitted.connect(func(_t): _start())


func _choose(p: String) -> void:
	chosen = p
	for k in buttons:
		buttons[k].text = ("• " if k == p else "") + k


func _start() -> void:
	Game.reset()
	Game.s.name = field.text.strip_edges().replace("[", "(").replace("{", "(") if field.text.strip_edges() != "" else "Acolyte"
	Game.s.pronouns = chosen
	Game.save()
	main.talk("", "prologue")
