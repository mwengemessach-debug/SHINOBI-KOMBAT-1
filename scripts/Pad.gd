extends Node2D
const ORIGIN = Vector2(166, 557)
const KEYS = {
	5: [1005, 610, 68, "LIGHT", "ffad46"],
	6: [1162, 575, 68, "HEAVY", "ff6344"],
	7: [1069, 445, 58, "SPECIAL", "45e6ff"],
	4: [859, 620, 52, "GUARD", "b3d5fa"],
	8: [942, 473, 51, "KAMEO", "b995ff"],
	9: [1187, 412, 52, "FATAL", "ff4674"],
	10: [327, 609, 47, "BREAK", "68ecd5"]
}
var game
var pointers = {}
var stick = -1
var offset = Vector2.ZERO
var active = {}


func reset():
	pointers.clear()
	active.clear()
	stick = -1
	offset = Vector2.ZERO
	queue_redraw()


func _input(e):
	if not visible or not game.running or get_tree().paused:
		return
	if e is InputEventScreenTouch:
		touch(e.index, e.position, e.pressed, false)
	elif e is InputEventScreenDrag:
		touch(e.index, e.position, true, true)
	elif e is InputEventMouseButton and e.device != -1 and e.button_index == 1:
		touch(1000, e.position, e.pressed, false)
	elif e is InputEventMouseMotion and e.device != -1 and (e.button_mask & 1):
		touch(1000, e.position, true, true)


func touch(id, p, pressed, moving):
	if moving and id != stick and not pointers.has(id):
		return
	if not pressed:
		if id == stick:
			stick = -1
			offset = Vector2.ZERO
		pointers.erase(id)
	elif id == stick or (not moving and stick == -1 and p.distance_to(ORIGIN) < 145):
		stick = id
		offset = (p - ORIGIN).limit_length(82)
	else:
		var key = 0
		var best = 12.0
		for k in KEYS:
			var b = KEYS[k]
			var d = p.distance_to(Vector2(b[0], b[1])) - b[2]
			if d < best:
				key = k
				best = d
		if key or moving:
			pointers[id] = key
	var next = {}
	for k in pointers.values():
		if k:
			next[k] = true
	if offset.x < -22:
		next[1] = true
	if offset.x > 22:
		next[2] = true
	if offset.y < -38:
		next[3] = true
	if offset.y > 42:
		next[4] = true
	for k in range(1, 11):
		if next.has(k) != active.has(k):
			game.set_key(k, next.has(k))
	active = next
	queue_redraw()


func text(p, s, n, c):
	draw_string(
		ThemeDB.fallback_font, p - Vector2(80, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 160, n, c
	)


func _draw():
	if not game.running:
		return
	var white = Color("eaf4ff")
	var dark = Color("081122dc")
	draw_circle(ORIGIN, 119, Color("050e1d99"))
	draw_arc(ORIGIN, 118, 0, TAU, 96, Color("c1d9ff99"), 3, true)
	draw_arc(ORIGIN, 76, 0, TAU, 80, Color("b1d2ff5a"), 2, true)
	for i in 4:
		var u = Vector2.RIGHT.rotated(i * PI / 2)
		var p = ORIGIN + u * 103
		draw_polyline(
			PackedVector2Array(
				[p - u * 12 + u.orthogonal() * 12, p, p - u * 12 - u.orthogonal() * 12]
			),
			white,
			5,
			true
		)
	var center = ORIGIN + offset
	draw_circle(center, 48, dark)
	draw_circle(center, 43, Color("42607ad0"))
	draw_arc(center, 46, 0, TAU, 64, white, 3, true)
	draw_circle(center, 9, white)
	text(ORIGIN - Vector2(0, 132), "JUMP", 16, white)
	for k in KEYS:
		var b = KEYS[k]
		var p = Vector2(b[0], b[1])
		var r = b[2]
		var c = Color(b[4])
		var lock = (
			(k == 9 and (game.a.hp >= 30 or game.a.used))
			or (k == 10 and game.a.meter < 100)
			or (k == 7 and game.a.energy < 35)
			or (k == 8 and game.wait > 0)
		)
		if lock:
			c = c.lerp(Color("686f82"), 0.72)
		if k == 9 and not lock:
			draw_circle(p, r + 9 + sin(Time.get_ticks_msec() * 0.012) * 4, Color(c, 0.48))
		draw_circle(p + Vector2(0, 4), r + 3, Color("040817aa"))
		draw_circle(p, r, dark)
		draw_circle(p, r - 6, Color(c, 0.68 if game.down(k) else 0.16))
		draw_arc(p, r, 0, TAU, 64, c, 3, true)
		draw_arc(p, r - 6, 3.45, 5.85, 40, Color(c, 0.65), 2, true)
		var title = b[3]
		var icon = ["", "", "", "", "◆", "A", "B", "✦", "+", "!", "×"][k]
		if k == 8 and game.wait > 0:
			icon = str(ceili(game.wait))
		if k == 9 and game.a.used:
			icon = "—"
		text(p + Vector2(0, 4), icon, 40 if r > 60 else 31, c)
		text(
			p + Vector2(0, 29 if r > 60 else 23),
			title,
			18 if r > 60 else 15,
			white if not lock else Color("bdc2cc")
		)
