extends Node2D


func box(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func roof(x, y, r, c):
	var points = PackedVector2Array()
	for i in range(-20, 21):
		var t = i / 20.0
		points.append(Vector2(x + r * t, y + r * (0.52 * abs(t) - 0.29 * pow(t, 6))))
	for i in range(20, -21, -1):
		var t = i / 20.0
		points.append(Vector2(x + r * t, y + r * (0.43 - 0.2 * pow(t, 6))))
	draw_colored_polygon(points, c)
	for i in range(1, 40, 2):
		draw_line(points[i], points[81 - i], c.lightened(0.085), 1.3, true)
	draw_polyline(points.slice(41), Color("eb9364"), 1.6, true)


func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 453
	for i in 270:
		var c = Color("28214a").lerp(Color("ee746e"), min(i / 93.0, 1.0)).lerp(
			Color("ffca78"), clamp((i - 93) / 64.0, 0, 1)
		)
		box(0, i * 2, 1280, 2, c)
	for i in 30:
		draw_circle(Vector2(654, 248), 95 + i * 4, Color(1, 0.65, 0.2, 0.025))
	draw_circle(Vector2(654, 248), 94, Color("fff2be"))
	for i in 75:
		box(
			rng.randf_range(-80, 1250),
			rng.randf_range(95, 294),
			rng.randf_range(24, 205),
			rng.randf_range(1, 5),
			Color(1, 0.83, 0.68, 0.19)
		)
	for j in 3:
		var pts = PackedVector2Array([Vector2(0, 540)])
		for i in 161:
			pts.append(
				Vector2(
					i * 8,
					(
						262
						+ j * 48
						+ sin(i * 0.08 + j) * 34
						+ sin(i * 0.21 + j) * 16
						+ rng.randf_range(-6, 6)
					)
				)
			)
		pts.append(Vector2(1280, 540))
		draw_colored_polygon(pts, Color("cb6464").lerp(Color("553556"), j * 0.32))
	for i in 8:
		var p = Vector2(735 + i * 19, 185 + sin(i) * 13 - i * 4)
		draw_polyline(
			PackedVector2Array([p + Vector2(-8, -4), p, p + Vector2(7, -5)]),
			Color("562949"),
			2,
			true
		)
	for j in 3:
		var ink = Color("743750").lerp(Color("19182f"), j * 0.5)
		for i in 12:
			var x = i * 121 + j * 35 - 60
			var y = rng.randi_range(350, 411) + j * 52
			var tower = j == 1 and i in [1, 8]
			if tower:
				y = 240
				box(x - 2, y - 99, 4, 110, ink)
				for k in 5:
					draw_circle(Vector2(x, y - 87 + k * 8), 6, ink)
			box(x - 59, y, 118, 330, ink)
			for row in 6:
				for col in 10:
					if rng.randf() > 0.33:
						box(
							x - 55 + col * 11,
							y + row * 34 + 5,
							7,
							15,
							Color("ffb358").lerp(ink, rng.randf() * 0.83)
						)
			for k in 5 if tower else 1:
				roof(x, y - 50 + k * 53, 76 + k * 6, ink)
	var dark = Color("201329")
	for x in range(0, 1300, 84):
		box(x, 465, 12, 75, dark)
	for y in [470, 499, 523]:
		box(0, y, 1280, 9, dark)
		box(0, y, 1280, 2, Color("c45137"))
	for side in [0, 1]:
		for i in 4:
			var x = abs(side * 1280 - (24 + i * 72))
			var y = 235 - i * 28
			box(x - 2, 0, 4, y, dark)
			for k in 12:
				draw_circle(Vector2(x, y), 25 + k * 3, Color(1, 0.33, 0.05, 0.026))
			box(x - 12, y - 33, 24, 66, dark)
			box(x - 1, y, 3, 58, Color("ed5734"))
			for k in range(-4, 5):
				draw_line(
					Vector2(x - 20 + abs(k) * 2, y + k * 6),
					Vector2(x + 20 - abs(k) * 2, y + k * 6),
					Color("ff5228").lerp(Color("ffdd77"), 1 - abs(k) / 4.0),
					5.7,
					true
				)
	box(0, 540, 1280, 180, Color("211c35"))
	for i in range(-18, 19):
		var p = Vector2(640 + i * 39, 540)
		draw_line(p, p + Vector2(i * 41, 180), Color("4c394b"), 9, true)
	for y in [540, 558, 589, 633, 694]:
		box(0, y, 1280, 6, dark)
		box(0, y, 1280, 2, Color("e79c66") if y == 540 else Color("805664"))
