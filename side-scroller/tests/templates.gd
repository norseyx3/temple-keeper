extends SceneTree
## Starts templates_work.gd once the game's own nodes exist.

func _initialize() -> void:
	(func() -> void: root.add_child(load("res://tests/templates_work.gd").new())).call_deferred()
