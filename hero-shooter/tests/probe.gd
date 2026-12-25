extends Node
## Two of these, one before and one after everybody else, time what all the scripts take in a frame.
static var began := 0; static var ph_began := 0; static var sum := 0.0; static var ph_sum := 0.0; static var n := 0; static var ph_n := 0; static var worst := 0.0
var last := false
func _process(_d: float) -> void:
	if not last: began = Time.get_ticks_usec()
	else: var t := (Time.get_ticks_usec() - began) / 1000.0; sum += t; n += 1; worst = maxf(worst, t)
func _physics_process(_d: float) -> void:
	if not last: ph_began = Time.get_ticks_usec()
	else: ph_sum += (Time.get_ticks_usec() - ph_began) / 1000.0; ph_n += 1
static func clear() -> void: sum = 0.0; ph_sum = 0.0; n = 0; ph_n = 0; worst = 0.0
static func said() -> Array: return [sum / maxi(n, 1), ph_sum / maxi(ph_n, 1), worst]
