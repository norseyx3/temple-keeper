class_name Backdrop
extends Node2D
## Everything behind (and in front of) the ground: sky, far scenery, drifting motes.

class Layer:
	extends Node2D
	var depth := 0.5        # 0 = fixed to the ground, 1 = fixed to the screen
	var pal: Dictionary
	var index := 0
	var span := 0.0
	var base_y := 0.0
	var front := false

	func _draw() -> void:
		var fog: Color = pal.fog
		var ink: Color = pal.ink
		var c := ink.lerp(fog, 0.24 + 0.2 * index)
		if not front:
			var tex := Art.get_tex("backdrops/%s_%s" % [pal.id, ["near", "mid", "far"][index]])
			if tex:       # repeats sideways; its ground line is 600 down
				for i in range(-1, int((span + 1200.0) / 1280.0) + 1):
					draw_texture_rect(tex, Rect2(i * 1280.0, base_y - 600.0, 1280.5, 900), false)
				return
		if front:
			c = Color(ink.darkened(0.4), 0.93)
		var step := 150.0 + 50.0 * index
		if pal.scene == "court":
			step *= 2.3
		var n := int(span / step) + 8
		for i in range(-6, n):
			var r := Ink.h(i, index, 11)
			var x := (i + r * 0.8) * step
			if front:
				if r > 0.6:
					_front(x, c, i)
				continue
			_thing(x, c, i)
		if not front:
			# Rolling ground at the foot of the layer
			var pts := PackedVector2Array()
			var m := 40
			for i in m + 1:
				var x := lerpf(-1200.0, span + 1200.0, float(i) / m)
				pts.append(Vector2(x, base_y + 40.0 * sin(x * 0.0031 + index * 2.0) + 18.0 * sin(x * 0.009 + index)))
			pts.append(Vector2(span + 1200.0, base_y + 1400.0))
			pts.append(Vector2(-1200.0, base_y + 1400.0))
			draw_colored_polygon(pts, c)

	func _thing(x: float, c: Color, i: int) -> void:
		var r := Ink.h(i, index, 12)
		var y := base_y + 30.0
		match pal.scene:
			"meadow":
				if r < 0.28:
					_column(Vector2(x, y), 34.0 - 6.0 * index, 260.0 + 300.0 * Ink.h(i, 3, index), c, r < 0.14)
				else:
					for k in 4:
						var px := x + k * 26.0 - 40.0
						var tall := 120.0 + 170.0 * Ink.h(i, k, index)
						draw_line(Vector2(px, y), Vector2(px + 9, y - tall), c, 4.0, true)
						for q in 8:
							var f := 0.5 + 0.5 * q / 7.0
							draw_circle(Vector2(px + 9 * f + (6 if q % 2 else -6) * (1.2 - f), y - tall * f), 7.5 * (1.25 - f * 0.8), c, true, -1.0, true)
			"pines":
				var tall := 700.0 + 500.0 * r
				var w := 20.0 + 26.0 * Ink.h(i, 7, index)
				Ink.blob(self, PackedVector2Array([Vector2(x - w, y), Vector2(x - w * 0.5, y - tall), Vector2(x + w * 0.5, y - tall), Vector2(x + w, y)]), c)
				for k in 5:
					var by := y - tall * (0.35 + 0.14 * k)
					var side := 1.0 if (i + k) % 2 else -1.0
					var tip := Vector2(x + side * (110.0 + 60.0 * Ink.h(i, k, 4)), by - 30.0)
					Ink.limb(self, Vector2(x, by), tip, 7, 2, c)
					Ink.blob(self, Ink.oval(tip, 78, 20, -0.12 * side, 16), c)
					Ink.blob(self, Ink.oval(tip + Vector2(-34 * side, -16), 56, 16, 0.0, 16), c)
			"court":
				if r < 0.5:
					_pavilion(Vector2(x, y), 150.0 + 60.0 * r, c)
				else:
					draw_line(Vector2(x, y), Vector2(x, y - 380), c, 6.0, true)
					for k in 3:
						Ink.blob(self, Ink.oval(Vector2(x + 18, y - 340 + k * 66), 20, 25, 0.0, 18), c.lerp(Color("ffb067"), 0.55))
			"isle":
				if r < 0.3:
					_column(Vector2(x, y), 26.0, 240.0 + 160.0 * Ink.h(i, 3, index), c, true)
				else:  # olive trees leaning with the sea wind
					var tall := 170.0 + 140.0 * r
					var top := Vector2(x + 60, y - tall)
					Ink.limb(self, Vector2(x, y), top, 17, 7, c)
					for k in 6:
						Ink.blob(self, Ink.oval(top + Vector2(40 * cos(k * 1.1) + 24, 26 * sin(k * 1.9) - 16), 58, 32, 0.1 * k, 16), c)
			"drowned":
				if r < 0.35:      # statues up to the waist in the river, faces worn away
					var w := 40.0 + 16.0 * Ink.h(i, 5, index)
					var tall := 230.0 + 130.0 * Ink.h(i, 6, index)
					Ink.blob(self, Ink.smooth(PackedVector2Array([Vector2(x - w * 1.3, y), Vector2(x - w, y - tall * 0.5), Vector2(x - w * 1.1, y - tall * 0.72), Vector2(x - w * 0.3, y - tall * 0.8), Vector2(x + w * 0.3, y - tall * 0.8), Vector2(x + w * 1.1, y - tall * 0.72), Vector2(x + w, y - tall * 0.5), Vector2(x + w * 1.3, y)]), 1), c)
					Ink.blob(self, Ink.oval(Vector2(x + 5, y - tall * 0.92), w * 0.5, w * 0.62, 0.1, 18), c)
				else:             # willows trailing in the water
					var top := Vector2(x + 24, y - 330.0 - 170.0 * r)
					Ink.limb(self, Vector2(x, y), top, 18, 8, c)
					for k in 5:
						Ink.blob(self, Ink.oval(top + Vector2((k - 2) * 36.0, 12.0 * absf(k - 2)), 46, 34, 0.0, 16), c)
					for k in 17:
						var side := (k - 8) / 8.0
						var a := top + Vector2(side * 104.0, 6.0 + 26.0 * side * side)
						var l := 90.0 + 190.0 * Ink.h(i, k, index)
						var b := a + Vector2(side * 16.0 + 8.0 * sin(k * 2.0), l)
						draw_colored_polygon(PackedVector2Array([a + Vector2(-9, 0), a + Vector2(9, 0), a.lerp(b, 0.6) + Vector2(6 + side * 5, 0), b, a.lerp(b, 0.6) + Vector2(-6 + side * 5, 0)]), c)
			"heights":
				if r < 0.45:      # banks of cloud with sun on top
					var top := y - 90.0 - 260.0 * Ink.h(i, 5, index)
					for k in 6:
						Ink.blob(self, Ink.oval(Vector2(x + k * 52 - 130, top - 26 * sin(k * 0.63)), 66, 30 + 10 * sin(k * 1.3 + i), 0.0, 18), c.lerp(Color("fff4e8"), 0.35))
				elif r < 0.62:
					for k in 3:
						_column(Vector2(x + k * 78, y), 24.0, 330.0 + 60 * r, c, k == 2)
				else:             # trees the wind has combed flat
					var top := Vector2(x + 120, y - 190.0 - 120.0 * r)
					Ink.limb(self, Vector2(x, y), top, 15, 6, c)
					for k in 4:
						Ink.blob(self, Ink.oval(top + Vector2(k * 38 - 10, -k * 6), 74 - 9 * k, 17 - 2 * k, -0.12, 16), c)
			"kur":
				if r < 0.6:       # city towers with stepped battlements and a dark gate
					var w := 88.0 + 40.0 * r
					var tall := 330.0 + 330.0 * Ink.h(i, 5, index)
					draw_rect(Rect2(x - w, y - tall, w * 2, tall), c)
					for k in 5:
						var bx := x - w + (k + 0.5) * w * 0.4
						draw_rect(Rect2(bx - w * 0.14, y - tall - 20, w * 0.28, 22), c)
						draw_rect(Rect2(bx - w * 0.07, y - tall - 36, w * 0.14, 20), c)
					var gate := c.darkened(0.45)
					draw_rect(Rect2(x - w * 0.36, y - tall * 0.42, w * 0.72, tall * 0.42), gate)
					draw_circle(Vector2(x, y - tall * 0.42), w * 0.36, gate, true, -1.0, true)
					for k in 9:
						draw_circle(Vector2(x - w + (k + 0.5) * w * 2 / 9.0, y - tall + 26), 6.0, c.lerp(Color("4f7fd0"), 0.45), true, -1.0, true)
				else:             # the long wall between them
					draw_rect(Rect2(x - 190, y - 210, 380, 210), c)
					for k in 7:
						draw_rect(Rect2(x - 186 + k * 56, y - 232, 32, 24), c)
			"garden":
				var tall := 240.0 + 280.0 * r
				var stem := Ink.curve(Vector2(x, y), Vector2(x - 30, y - tall * 0.5), Vector2(x + 50, y - tall * 0.7), Vector2(x + 20, y - tall))
				draw_polyline(stem, c, 9.0, true)
				var head := stem[-1]
				var bl: Color = [Color("ff5f8a"), Color("ff9a3a"), Color("b45cff")][int(r * 97.0) % 3]
				bl = Color.from_hsv(bl.h, 0.62, minf(1.0, c.v * 1.05 + 0.12))
				for k in 10:
					Ink.blob(self, Ink.oval(head + Vector2.from_angle(TAU * k / 10) * 34, 26, 13, TAU * k / 10, 12), bl)
				draw_circle(head, 17, bl.lerp(Color("ffd75e"), 0.45), true, -1.0, true)
				for k in 3:
					Ink.blob(self, Ink.oval(stem[4 + k * 3] + Vector2(34 if k % 2 else -34, 0), 40, 13, -0.5 if k % 2 else 0.5, 14), c)

	func _column(p: Vector2, w: float, tall: float, c: Color, broken: bool) -> void:
		draw_rect(Rect2(p.x - w * 0.5, p.y - tall, w, tall), c)
		draw_rect(Rect2(p.x - w * 0.8, p.y - 18, w * 1.6, 18), c)
		if broken:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-w * 0.5, -tall), p + Vector2(-w * 0.2, -tall - 26), p + Vector2(w * 0.1, -tall - 8), p + Vector2(w * 0.5, -tall - 34), p + Vector2(w * 0.5, -tall)]), c)
		else:
			draw_rect(Rect2(p.x - w * 0.95, p.y - tall - 16, w * 1.9, 20), c)
		var groove := c.darkened(0.08)
		for k in 3:
			draw_line(Vector2(p.x - w * 0.25 + k * w * 0.25, p.y - 20), Vector2(p.x - w * 0.25 + k * w * 0.25, p.y - tall), groove, 2.0)

	func _pavilion(p: Vector2, w: float, c: Color) -> void:
		for k in 2:
			draw_rect(Rect2(p.x + (w * 0.7 if k else -w * 0.7) - 9, p.y - 300, 18, 300), c)
		for tier in 2:
			var y := p.y - 290.0 - tier * 92.0
			var s := 1.0 - 0.28 * tier
			Ink.blob(self, PackedVector2Array([Vector2(p.x - w * 1.35 * s, y - 24), Vector2(p.x - w * 0.95 * s, y - 14), Vector2(p.x - w * 0.55 * s, y - 66), Vector2(p.x + w * 0.55 * s, y - 66), Vector2(p.x + w * 0.95 * s, y - 14), Vector2(p.x + w * 1.35 * s, y - 24), Vector2(p.x + w * 1.0 * s, y + 8), Vector2(p.x - w * 1.0 * s, y + 8)]), c)
			draw_rect(Rect2(p.x - w * 0.5 * s, y - 100, w * s, 40), c)

	func _front(x: float, c: Color, i: int) -> void:
		var y := base_y + 60.0
		for k in 5:
			var tall := 90.0 + 130.0 * Ink.h(i, k, 9)
			var px := x + k * 32.0
			Ink.blob(self, PackedVector2Array([Vector2(px - 9, y + 200), Vector2(px + 20 * sin(i + k), y - tall), Vector2(px + 9, y + 200)]), c)


var sky: ColorRect
var sky_pic: TextureRect
var sky_layer: CanvasLayer
var layers: Array[Layer] = []
var front: Layer
var motes: Node2D
var pal: Dictionary
var size := Vector2.ZERO
var clock := 0.0
var centre := Vector2.ZERO


func setup(palette: Dictionary, room_size: Vector2, front_parent: Node2D) -> void:
	pal = palette
	size = room_size
	if sky == null:
		sky_layer = CanvasLayer.new()
		sky_layer.layer = -10
		add_child(sky_layer)
		sky = ColorRect.new()
		sky.set_anchors_preset(Control.PRESET_FULL_RECT)
		sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/sky.gdshader")
		sky.material = m
		sky_layer.add_child(sky)
		sky_pic = TextureRect.new()
		sky_pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		sky_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sky_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sky_layer.add_child(sky_pic)
		motes = Node2D.new()
		var am := CanvasItemMaterial.new()
		am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		motes.material = am
		motes.draw.connect(_draw_motes)
		front_parent.add_child(motes)
	var mat: ShaderMaterial = sky.material
	sky_pic.texture = Art.get_tex("backdrops/%s_sky" % pal.id)
	mat.set_shader_parameter("top", pal.sky_top)
	mat.set_shader_parameter("low", pal.sky_low)
	mat.set_shader_parameter("fog", pal.fog)
	for l in layers:
		l.queue_free()
	layers.clear()
	for i: int in [2, 1, 0]:
		var l := Layer.new()
		l.index = i
		l.depth = 0.28 + 0.2 * i
		l.pal = pal
		l.span = size.x + 1400.0
		l.base_y = 0.0
		add_child(l)
		layers.append(l)
	if front:
		front.queue_free()
	front = Layer.new()
	front.front = true
	front.pal = pal
	front.depth = -0.35
	front.span = size.x * 1.4 + 1400.0
	front_parent.add_child(front)


func tick(dt: float, cam: Vector2) -> void:
	clock += dt
	centre = cam
	for l in layers:
		# Each layer's foot sits near the bottom of the screen, drifting with height.
		var low := size.y - 360.0
		l.position = Vector2(cam.x * l.depth - 640.0 * l.depth, cam.y + 230.0 - l.index * 70.0 + (low - cam.y) * (1.0 - l.depth) * 0.5)
	front.position = Vector2((cam.x - 640.0) * front.depth, size.y + 20.0 + (cam.y - (size.y - 360.0)) * front.depth)
	(sky.material as ShaderMaterial).set_shader_parameter("cam", cam)
	motes.queue_redraw()


func _draw_motes() -> void:
	var c: Color = pal.mote
	for i in 46:
		var sp := 8.0 + 18.0 * Ink.h(i, 1)
		var px := fposmod(Ink.h(i, 2) * 1500.0 + clock * sp * (1.0 if i % 3 else -0.6) - centre.x * (0.7 + 0.5 * Ink.h(i, 5)), 1500.0) - 750.0
		var py := fposmod(Ink.h(i, 3) * 900.0 - clock * sp * 0.8 - centre.y * (0.7 + 0.5 * Ink.h(i, 5)) + 14.0 * sin(clock * 0.7 + i), 900.0) - 450.0
		var tw := 0.45 + 0.55 * sin(clock * (0.6 + Ink.h(i, 4)) + i * 2.0)
		Ink.glow(motes, centre + Vector2(px, py), 5.0 + 11.0 * Ink.h(i, 6), Color(c, 0.5 * tw))
