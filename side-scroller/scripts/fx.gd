class_name Fx
extends Node2D
## Sparks, petals, dust and slashes. One node draws them all.

class Bit:
	var p: Vector2
	var v: Vector2
	var life: float
	var t := 0.0
	var size: float
	var c: Color
	var kind: int      # 0 dot, 1 petal, 2 streak, 3 ring, 4 slash
	var g: float
	var drag: float
	var rot: float
	var spin: float
	var dir := Vector2.RIGHT

var bits: Array[Bit] = []
var add_layer: Node2D   # draws the glowing half


func _ready() -> void:
	add_layer = Node2D.new()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_layer.material = m
	add_child(add_layer)
	add_layer.draw.connect(_draw_glow)


func spawn(p: Vector2, v: Vector2, life: float, size: float, c: Color, kind := 0, g := 0.0, drag := 0.0) -> Bit:
	var b := Bit.new()
	b.p = p
	b.v = v
	b.life = life
	b.size = size
	b.c = c
	b.kind = kind
	b.g = g
	b.drag = drag
	b.rot = randf() * TAU
	b.spin = randf_range(-6, 6)
	if bits.size() < 500:
		bits.append(b)
	return b


func burst(p: Vector2, n: int, speed: float, c: Color, kind := 0, size := 4.0, life := 0.5, g := 500.0) -> void:
	for i in n:
		spawn(p, Vector2.from_angle(randf() * TAU) * speed * randf_range(0.3, 1.0), life * randf_range(0.6, 1.2), size * randf_range(0.6, 1.3), c, kind, g, 2.0)


func dust(p: Vector2, n: int, c: Color) -> void:
	for i in n:
		spawn(p + Vector2(randf_range(-12, 12), 0), Vector2(randf_range(-90, 90), randf_range(-70, -10)), randf_range(0.3, 0.6), randf_range(4, 9), Color(c, 0.35), 0, 0.0, 3.0)


func ring(p: Vector2, size: float, c: Color, life := 0.3) -> void:
	spawn(p, Vector2.ZERO, life, size, c, 3)


func streak(p: Vector2, dir: Vector2, c: Color, size := 40.0) -> void:
	var b := spawn(p, dir * 60.0, 0.16, size, c, 2)
	b.dir = dir


func slash(p: Vector2, dir: Vector2, size: float, c: Color) -> void:
	var b := spawn(p, dir * 40.0, 0.15, size, c, 4)
	b.dir = dir


func tick(dt: float) -> void:
	var i := 0
	while i < bits.size():
		var b := bits[i]
		b.t += dt
		if b.t >= b.life:
			bits[i] = bits[-1]
			bits.pop_back()
			continue
		b.v.y += b.g * dt
		b.v *= maxf(0.0, 1.0 - b.drag * dt)
		b.p += b.v * dt
		b.rot += b.spin * dt
		i += 1
	queue_redraw()
	add_layer.queue_redraw()


func _draw() -> void:
	for b in bits:
		var k := 1.0 - b.t / b.life
		var c := Color(b.c, b.c.a * minf(1.0, k * 2.0))
		match b.kind:
			0:
				draw_circle(b.p, b.size * (0.4 + 0.6 * k), c, true, -1.0, true)
			1:
				Ink.blob(self, Ink.oval(b.p, b.size * 1.5, b.size * (0.35 + 0.4 * absf(sin(b.rot * 1.7))), b.rot, 10), c)


func _draw_glow() -> void:
	for b in bits:
		var k := 1.0 - b.t / b.life
		match b.kind:
			2:
				var n := b.dir.orthogonal() * b.size * 0.09 * k
				var l := b.dir * b.size * (1.4 - k * 0.6)
				Ink.blob(add_layer, PackedVector2Array([b.p - l, b.p + n, b.p + l, b.p - n]), Color(b.c, k))
			3:
				add_layer.draw_arc(b.p, b.size * (1.0 - k * k * 0.8), 0, TAU, 40, Color(b.c, b.c.a * k), 2.0 + 5.0 * k, true)
			4:
				_draw_slash(b, k)


func _draw_slash(b: Bit, k: float) -> void:
	var pts := PackedVector2Array()
	var a0 := b.dir.angle()
	var reach := b.size
	var thick := b.size * 0.55 * (0.35 + 0.65 * k)
	for i in 15:
		var a := a0 - 1.15 + 2.3 * i / 14.0
		pts.append(b.p + Vector2.from_angle(a) * reach)
	for i in range(14, -1, -1):
		var a := a0 - 1.15 + 2.3 * i / 14.0
		var mid := 1.0 - absf(i / 7.0 - 1.0)
		pts.append(b.p + Vector2.from_angle(a) * (reach - 0.5 - thick * mid))
	Ink.blob(add_layer, pts, Color(b.c, 0.9 * k))
