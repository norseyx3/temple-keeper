class_name Spring
extends RefCounted
## Damped springs, for weight in poses and the camera.
var x: Array[float] = []; var v: Array[float] = []; var goal: Array[float] = []
var k: float; var c: float
func _init(n: int, stiff: float, damp: float) -> void:
	k = stiff; c = 2.0 * sqrt(stiff) * damp
	x.resize(n); v.resize(n); goal.resize(n)
func run(dt: float) -> void:
	var n := ceili(dt / 0.005); var h := dt / n
	for s in n:
		for i in x.size(): v[i] += ((goal[i] - x[i]) * k - v[i] * c) * h; x[i] += v[i] * h
