extends Node2D


func _draw():
	for i in 180:
		draw_rect(Rect2(0, i * 4, 1280, 4), Color("38204d").lerp(Color("ff8843"), i / 140.0))
	draw_circle(Vector2(865, 240), 133, Color("ffe49b"))
	for j in 3:
		var ink = Color("763451").lerp(Color("171428"), j * 0.5)
		for i in 10:
			var p = Vector2(i * 150 + j * 38, 350 + j * 64 + sin(i * 32 + j) * 59)
			draw_rect(Rect2(p, Vector2(105, 400)), ink)
			for k in 3:
				var q = p + Vector2(52, -30 * k)
				draw_colored_polygon(
					PackedVector2Array(
						[q + Vector2(-85, 0), q + Vector2(0, -52), q + Vector2(85, 0)]
					),
					ink
				)
	draw_rect(Rect2(0, 540, 1280, 180), Color("101022"))
	for i in 24:
		draw_line(Vector2(i * 60, 540), Vector2(i * 120 - 640, 720), Color("342843"), 3)
	draw_line(Vector2(0, 540), Vector2(1280, 540), Color.GOLD, 4)
